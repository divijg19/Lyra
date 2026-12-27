import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

class Songs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get identity => text().unique()();
  TextColumn get title => text()();
  TextColumn get artist => text()();
  TextColumn get genres => text().withDefault(const Constant(''))();
  TextColumn get moods => text().withDefault(const Constant(''))();
  IntColumn get seconds => integer().withDefault(const Constant(0))();
  BoolColumn get excluded => boolean().withDefault(const Constant(false))();
  TextColumn get spotify => text().nullable()();
  TextColumn get youtube => text().nullable()();
  DateTimeColumn get matchExpiry => dateTime().nullable()();
  TextColumn get source => text().withDefault(const Constant('local'))();
  DateTimeColumn get expires => dateTime().nullable()();
}

class Plays extends Table {
  IntColumn get song =>
      integer().references(Songs, #id, onDelete: KeyAction.cascade)();
  TextColumn get timestamp => text()();
  @override
  Set<Column> get primaryKey => {song, timestamp};
}

@DataClassName('Mix')
class Mixes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get items => text()();
  TextColumn get locks => text().withDefault(const Constant('[]'))();
  TextColumn get recipe => text().nullable()();
  DateTimeColumn get updated => dateTime().withDefault(currentDateAndTime)();
}

class Jobs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get service => text()();
  TextColumn get name => text()();
  TextColumn get items => text()();
  TextColumn get remote => text().nullable()();
  TextColumn get owner => text().nullable()();
  TextColumn get baseline => text().withDefault(const Constant('[]'))();
  DateTimeColumn get created => dateTime().withDefault(currentDateAndTime)();
  IntColumn get progress => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('Queued'))();
}

List<int> ids(String value) => (jsonDecode(value) as List).cast<int>();

class Preferences extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {name};
}

@DriftDatabase(tables: [Songs, Plays, Mixes, Jobs, Preferences])
class Library extends _$Library {
  Library([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'lyra'));
  @override
  int get schemaVersion => 1;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA secure_delete = ON');
    },
  );

  Future<void> purge({String? service}) => transaction(() async {
    final now = DateTime.now();
    await (delete(jobs)..where(
          (j) => j.created.isSmallerOrEqualValue(
            now.subtract(const Duration(days: 29)),
          ),
        ))
        .go();
    await (update(
      songs,
    )..where((s) => s.matchExpiry.isSmallerOrEqualValue(now))).write(
      const SongsCompanion(youtube: Value(null), matchExpiry: Value(null)),
    );
    final removed =
        await (delete(songs)..where(
              (s) => service == null
                  ? s.expires.isSmallerOrEqualValue(DateTime.now())
                  : s.source.equals(service),
            ))
            .goAndReturn();
    final gone = removed.map((s) => s.id).toSet();
    if (service != null) {
      await (delete(jobs)..where((j) => j.service.equals(service))).go();
      await update(songs).write(
        service == 'Spotify'
            ? const SongsCompanion(spotify: Value(null))
            : const SongsCompanion(youtube: Value(null)),
      );
    }
    if (gone.isEmpty) return;
    for (final m in await select(mixes).get()) {
      final list = ids(m.items);
      if (list.any(gone.contains)) {
        await update(mixes).replace(
          m.copyWith(
            items: jsonEncode(list.where((i) => !gone.contains(i)).toList()),
            locks: jsonEncode(
              ids(m.locks).where((i) => !gone.contains(i)).toList(),
            ),
          ),
        );
      }
    }
    for (final j in await select(jobs).get()) {
      if (ids(j.items).any(gone.contains)) await delete(jobs).delete(j);
    }
  });

  Future<void> bindAccount(String service, String owner) => transaction(
    () async {
      final stored = await (select(
        preferences,
      )..where((p) => p.name.equals(service))).getSingleOrNull();
      if (stored != null && stored.value != owner) {
        throw const FormatException(
          'Account changed. Disconnect the previous account in Settings first.',
        );
      }
      await set(service, owner);
    },
  );

  Future<void> clearAll() => transaction(() async {
    await delete(preferences).go();
    await delete(jobs).go();
    await delete(mixes).go();
    await delete(songs).go();
  });

  Future<int> set(String name, String value) => into(preferences)
      .insertOnConflictUpdate(
        PreferencesCompanion.insert(name: name, value: value),
      );

  Stream<List<Mix>> watchMixes() =>
      (select(mixes)..orderBy([(m) => OrderingTerm.desc(m.updated)])).watch();

  Stream<Map<int, int>> watchCounts() {
    final count = plays.timestamp.count();
    return (selectOnly(plays)
          ..addColumns([plays.song, count])
          ..groupBy([plays.song]))
        .watch()
        .map(
          (rows) => {for (final r in rows) r.read(plays.song)!: r.read(count)!},
        );
  }
}
