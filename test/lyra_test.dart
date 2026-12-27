import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyra/backup.dart';
import 'package:lyra/common.dart';
import 'package:lyra/database.dart';
import 'package:lyra/engine.dart';
import 'package:lyra/imports.dart';
import 'package:lyra/main.dart';
import 'package:lyra/playlist.dart';
import 'package:lyra/services.dart';
import 'package:lyra/transfers.dart';
import 'package:material_ui/material_ui.dart';

class FakeCatalog extends Catalog {
  FakeCatalog() : super(youtube, Accounts());
  final written = <String>[];
  var interrupt = true;
  @override
  Future<String> owner() async => 'me';
  @override
  Future<String> create(String title) async => 'private';
  @override
  Future<List<Entry?>> tracks(String id) async => [
    for (final s in written) Entry('', '', youtube: s),
  ];
  @override
  Future<void> append(String id, List<String> ids) async {
    written.addAll(ids);
    if (interrupt) {
      interrupt = false;
      throw const SocketException('interrupted');
    }
  }
}

void main() {
  late Library db;
  setUp(() => db = Library(NativeDatabase.memory()));
  tearDown(() async => db.close());
  test('history formats, event deduplication and playlist order', () async {
    final rows = parseFile(
      'plays.json',
      jsonEncode([
        {
          'trackName': 'North',
          'artistName': 'West',
          'endTime': '2024-01-02 11:00',
        },
        {
          'master_metadata_track_name': 'North',
          'master_metadata_album_artist_name': 'West',
          'ts': '2024-01-02T14:00:00Z',
        },
        {
          'title': 'Watched South',
          'titleUrl': 'https://www.youtube.com/watch?v=ABCDEFGHIJK',
          'time': '2024-01-03T12:00Z',
        },
        {'title': 'Searched for North', 'header': 'YouTube'},
      ]),
    );
    final list = await ingest(db, rows, name: 'Import');
    await ingest(db, rows);
    expect(list, [1, 1, 2]);
    expect(await db.watchCounts().first, {1: 2, 2: 1});
    expect(ids((await db.select(db.mixes).getSingle()).items), list);
    expect((await db.select(db.songs).get()).last.title, 'South');
  });
  test('CSV and JSON preserve tags; M3U8 preserves display data', () async {
    await ingest(
      db,
      parseFile(
        'music.csv',
        'title,artist,genres,moods,seconds\n"One, two",Example,"Jazz, Soul",Focus,123',
      ),
    );
    final rows = await db.select(db.songs).get();
    for (final format in ['csv', 'json', 'm3u8']) {
      final entry = parseFile(
        'playlist.$format',
        exportFile(rows, format),
      ).single;
      expect(entry.title, 'One, two');
      expect(entry.artist, 'Example');
      expect(entry.seconds, 123);
      if (format != 'm3u8') expect(entry.genres, 'Jazz, Soul');
    }
  });
  test(
    'generation enforces eligibility, length, genre, artist cap and locks',
    () async {
      await ingest(db, const [
        Entry('A', 'X', genres: 'Jazz', seconds: 120, moods: 'Focus'),
        Entry('B', 'X', genres: 'jazz', seconds: 90),
        Entry('C', 'Y', genres: 'Jazz, Metal', seconds: 60),
        Entry(
          'D',
          'Z',
          genres: 'Jazz',
          seconds: 120,
          source: spotify,
          spotify: 'D',
        ),
        Entry('E', 'Y', seconds: 90),
        Entry('F', 'V', genres: 'Jazz'),
      ]);
      final songs = await db.select(db.songs).get();
      final recipe = {
        'required': 'jazz',
        'excluded': 'metal',
        'artistLimit': 1,
        'mood': 'focus',
        'minutes': 3,
        'seed': 7,
      };
      expect(generate(songs, {}, recipe), [1]);
      expect(generate(songs, {}, recipe, locked: [2]), [2]);
      expect(generate(songs, {2: 3}, {...recipe, 'historyOnly': true}), [2]);
      expect(generate(songs, {}, recipe, avoid: {1}), [2]);
    },
  );
  test(
    'disconnect purges provider entries and invalidates pending transfers',
    () async {
      await ingest(db, const [
        Entry('Local', 'Artist'),
        Entry('Remote', 'Artist', source: youtube, youtube: 'abcdefghijk'),
      ], name: 'Mix');
      await db
          .into(db.jobs)
          .insert(
            JobsCompanion.insert(service: spotify, name: 'mix', items: '[1,2]'),
          );
      await db.purge(service: youtube);
      expect((await db.select(db.mixes).getSingle()).items, '[1]');
      expect(await db.select(db.jobs).get(), isEmpty);
    },
  );
  test('confirmed remote prefix survives a lost write response', () async {
    final api = FakeCatalog();
    await db
        .into(db.jobs)
        .insert(
          JobsCompanion.insert(service: youtube, name: 'mix', items: '[1,1,2]'),
        );
    const target = ['a', 'a', 'b'];
    await expectLater(
      publish(db, api, await db.select(db.jobs).getSingle(), target),
      throwsA(isA<SocketException>()),
    );
    final job = await db.select(db.jobs).getSingle();
    expect(job.progress, 0);
    expect(job.remote, 'private');
    await publish(db, api, job, target);
    expect(api.written, target);
    expect((await db.select(db.jobs).getSingle()).status, 'Complete');
    expect(() => resumeAt(target, ['a', 'b'], 1), throwsFormatException);
    expect(() => resumeAt(target, [], 1), throwsFormatException);
  });
  test(
    'encrypted backup rejects damage before replacing existing data',
    () async {
      await ingest(db, const [
        Entry('West', 'X', timestamp: 'yesterday'),
        Entry('Remote', '', source: youtube, youtube: 'abcdefghijk'),
      ], name: 'Example');
      const password = 'long example passphrase';
      final bytes = await backup(db, password);
      await db.clearAll();
      await restore(db, bytes, password);
      expect((await db.select(db.mixes).getSingle()).items, '[1]');
      expect(await db.watchCounts().first, {1: 1});
      bytes.last ^= 1;
      await expectLater(restore(db, bytes, password), throwsA(anything));
      expect((await db.select(db.songs).getSingle()).title, 'West');
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
  test('local library survives database reopen', () async {
    await db.close();
    final dir = await Directory.systemTemp.createTemp('lyra-test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/music.db');
    final first = Library(NativeDatabase(file));
    await ingest(first, const [Entry('North', 'West')]);
    await createMix(first, 'Offline', [1, 1]);
    await first.close();
    final reopened = Library(NativeDatabase(file));
    expect((await reopened.select(reopened.mixes).getSingle()).items, '[1,1]');
    await reopened.close();
  });
  test(
    'append reconciles the existing prefix and checks account identity',
    () async {
      final api = FakeCatalog()..interrupt = false;
      api.written.add('old');
      await db
          .into(db.jobs)
          .insert(
            JobsCompanion.insert(
              service: youtube,
              name: 'append',
              items: '[1]',
              remote: const Value('dest'),
              baseline: const Value('["old"]'),
            ),
          );
      final job = await db.select(db.jobs).getSingle();
      await publish(db, api, job, ['new']);
      expect(api.written, ['old', 'new']);
      expect((await db.select(db.jobs).getSingle()).progress, 1);
      await expectLater(
        db.bindAccount(youtube, 'another'),
        throwsFormatException,
      );
    },
  );
  test('large import preserves track order, IDs and play counts on reimport', () async {
    final watch = Stopwatch()..start();
    final rows = List.generate(
      10000,
      (i) => Entry(
        'Song ${i % 2500}',
        'Artist ${i % 100}',
        timestamp: '$i',
        genres: 'Soul',
      ),
    );
    final first = await ingest(db, rows);
    final second = await ingest(db, rows);
    expect(first, second);
    final plays = await db.watchCounts().first;
    expect(plays.length, 2500);
    expect(plays.values.every((n) => n == 4), isTrue);
    final songs = await db.select(db.songs).get();
    final selected = generate(songs, plays, {
      'sourceIds': first.take(50).toList(),
      'blockedArtists': 'Artist 0',
      'count': 50,
    });
    expect(selected.length, 49);
    expect(selected, isNot(contains(first.first)));
    // ignore: avoid_print
    print(
      '10,000 events, reimport and generation: ${watch.elapsedMilliseconds} ms',
    );
  });
  test('provider matches expire while personal songs survive', () async {
    await ingest(db, const [Entry('title', 'artist', youtube: 'ABCDEFGHIJK')]);
    await db
        .update(db.songs)
        .write(SongsCompanion(matchExpiry: Value(DateTime(2000))));
    await db.purge();
    expect((await db.select(db.songs).getSingle()).youtube, isNull);
  });
  testWidgets('compact layout supports every tab with enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [database.overrideWithValue(db)],
        child: const Lyra(),
      ),
    );
    await tester.pumpAndSettle();
    for (final icon in [
      Icons.library_music_outlined,
      Icons.add_circle,
      Icons.queue_music,
      Icons.tune,
      Icons.home_rounded,
    ]) {
      await tester.tap(find.byIcon(icon).last);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  testWidgets('offline launch, add music and navigate without credentials', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [database.overrideWithValue(db)],
        child: const Lyra(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Start with your music'), findsOneWidget);
    await tester.tap(find.text('Add music'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('New track'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byType(TextFormField).first, 'North');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('North'), findsOneWidget);
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 local tracks'), findsOneWidget);
    await tester.ensureVisible(find.text('Generate playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use these'));
    await tester.pumpAndSettle();
    expect(find.text('North'), findsOneWidget);
    await tester.tap(find.text('Export'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spotify'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Queued'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
