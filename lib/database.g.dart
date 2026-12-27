// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SongsTable extends Songs with TableInfo<$SongsTable, Song> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _identityMeta = const VerificationMeta(
    'identity',
  );
  @override
  late final GeneratedColumn<String> identity = GeneratedColumn<String>(
    'identity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genresMeta = const VerificationMeta('genres');
  @override
  late final GeneratedColumn<String> genres = GeneratedColumn<String>(
    'genres',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _moodsMeta = const VerificationMeta('moods');
  @override
  late final GeneratedColumn<String> moods = GeneratedColumn<String>(
    'moods',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _excludedMeta = const VerificationMeta(
    'excluded',
  );
  @override
  late final GeneratedColumn<bool> excluded = GeneratedColumn<bool>(
    'excluded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("excluded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _spotifyMeta = const VerificationMeta(
    'spotify',
  );
  @override
  late final GeneratedColumn<String> spotify = GeneratedColumn<String>(
    'spotify',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _youtubeMeta = const VerificationMeta(
    'youtube',
  );
  @override
  late final GeneratedColumn<String> youtube = GeneratedColumn<String>(
    'youtube',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matchExpiryMeta = const VerificationMeta(
    'matchExpiry',
  );
  @override
  late final GeneratedColumn<DateTime> matchExpiry = GeneratedColumn<DateTime>(
    'match_expiry',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _expiresMeta = const VerificationMeta(
    'expires',
  );
  @override
  late final GeneratedColumn<DateTime> expires = GeneratedColumn<DateTime>(
    'expires',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    identity,
    title,
    artist,
    genres,
    moods,
    seconds,
    excluded,
    spotify,
    youtube,
    matchExpiry,
    source,
    expires,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'songs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Song> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('identity')) {
      context.handle(
        _identityMeta,
        identity.isAcceptableOrUnknown(data['identity']!, _identityMeta),
      );
    } else if (isInserting) {
      context.missing(_identityMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('genres')) {
      context.handle(
        _genresMeta,
        genres.isAcceptableOrUnknown(data['genres']!, _genresMeta),
      );
    }
    if (data.containsKey('moods')) {
      context.handle(
        _moodsMeta,
        moods.isAcceptableOrUnknown(data['moods']!, _moodsMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('excluded')) {
      context.handle(
        _excludedMeta,
        excluded.isAcceptableOrUnknown(data['excluded']!, _excludedMeta),
      );
    }
    if (data.containsKey('spotify')) {
      context.handle(
        _spotifyMeta,
        spotify.isAcceptableOrUnknown(data['spotify']!, _spotifyMeta),
      );
    }
    if (data.containsKey('youtube')) {
      context.handle(
        _youtubeMeta,
        youtube.isAcceptableOrUnknown(data['youtube']!, _youtubeMeta),
      );
    }
    if (data.containsKey('match_expiry')) {
      context.handle(
        _matchExpiryMeta,
        matchExpiry.isAcceptableOrUnknown(
          data['match_expiry']!,
          _matchExpiryMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('expires')) {
      context.handle(
        _expiresMeta,
        expires.isAcceptableOrUnknown(data['expires']!, _expiresMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Song map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Song(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      identity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identity'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      )!,
      genres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genres'],
      )!,
      moods: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moods'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      excluded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}excluded'],
      )!,
      spotify: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spotify'],
      ),
      youtube: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}youtube'],
      ),
      matchExpiry: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}match_expiry'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      expires: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires'],
      ),
    );
  }

  @override
  $SongsTable createAlias(String alias) {
    return $SongsTable(attachedDatabase, alias);
  }
}

class Song extends DataClass implements Insertable<Song> {
  final int id;
  final String identity;
  final String title;
  final String artist;
  final String genres;
  final String moods;
  final int seconds;
  final bool excluded;
  final String? spotify;
  final String? youtube;
  final DateTime? matchExpiry;
  final String source;
  final DateTime? expires;
  const Song({
    required this.id,
    required this.identity,
    required this.title,
    required this.artist,
    required this.genres,
    required this.moods,
    required this.seconds,
    required this.excluded,
    this.spotify,
    this.youtube,
    this.matchExpiry,
    required this.source,
    this.expires,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['identity'] = Variable<String>(identity);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    map['genres'] = Variable<String>(genres);
    map['moods'] = Variable<String>(moods);
    map['seconds'] = Variable<int>(seconds);
    map['excluded'] = Variable<bool>(excluded);
    if (!nullToAbsent || spotify != null) {
      map['spotify'] = Variable<String>(spotify);
    }
    if (!nullToAbsent || youtube != null) {
      map['youtube'] = Variable<String>(youtube);
    }
    if (!nullToAbsent || matchExpiry != null) {
      map['match_expiry'] = Variable<DateTime>(matchExpiry);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || expires != null) {
      map['expires'] = Variable<DateTime>(expires);
    }
    return map;
  }

  SongsCompanion toCompanion(bool nullToAbsent) {
    return SongsCompanion(
      id: Value(id),
      identity: Value(identity),
      title: Value(title),
      artist: Value(artist),
      genres: Value(genres),
      moods: Value(moods),
      seconds: Value(seconds),
      excluded: Value(excluded),
      spotify: spotify == null && nullToAbsent
          ? const Value.absent()
          : Value(spotify),
      youtube: youtube == null && nullToAbsent
          ? const Value.absent()
          : Value(youtube),
      matchExpiry: matchExpiry == null && nullToAbsent
          ? const Value.absent()
          : Value(matchExpiry),
      source: Value(source),
      expires: expires == null && nullToAbsent
          ? const Value.absent()
          : Value(expires),
    );
  }

  factory Song.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Song(
      id: serializer.fromJson<int>(json['id']),
      identity: serializer.fromJson<String>(json['identity']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      genres: serializer.fromJson<String>(json['genres']),
      moods: serializer.fromJson<String>(json['moods']),
      seconds: serializer.fromJson<int>(json['seconds']),
      excluded: serializer.fromJson<bool>(json['excluded']),
      spotify: serializer.fromJson<String?>(json['spotify']),
      youtube: serializer.fromJson<String?>(json['youtube']),
      matchExpiry: serializer.fromJson<DateTime?>(json['matchExpiry']),
      source: serializer.fromJson<String>(json['source']),
      expires: serializer.fromJson<DateTime?>(json['expires']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'identity': serializer.toJson<String>(identity),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'genres': serializer.toJson<String>(genres),
      'moods': serializer.toJson<String>(moods),
      'seconds': serializer.toJson<int>(seconds),
      'excluded': serializer.toJson<bool>(excluded),
      'spotify': serializer.toJson<String?>(spotify),
      'youtube': serializer.toJson<String?>(youtube),
      'matchExpiry': serializer.toJson<DateTime?>(matchExpiry),
      'source': serializer.toJson<String>(source),
      'expires': serializer.toJson<DateTime?>(expires),
    };
  }

  Song copyWith({
    int? id,
    String? identity,
    String? title,
    String? artist,
    String? genres,
    String? moods,
    int? seconds,
    bool? excluded,
    Value<String?> spotify = const Value.absent(),
    Value<String?> youtube = const Value.absent(),
    Value<DateTime?> matchExpiry = const Value.absent(),
    String? source,
    Value<DateTime?> expires = const Value.absent(),
  }) => Song(
    id: id ?? this.id,
    identity: identity ?? this.identity,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    genres: genres ?? this.genres,
    moods: moods ?? this.moods,
    seconds: seconds ?? this.seconds,
    excluded: excluded ?? this.excluded,
    spotify: spotify.present ? spotify.value : this.spotify,
    youtube: youtube.present ? youtube.value : this.youtube,
    matchExpiry: matchExpiry.present ? matchExpiry.value : this.matchExpiry,
    source: source ?? this.source,
    expires: expires.present ? expires.value : this.expires,
  );
  Song copyWithCompanion(SongsCompanion data) {
    return Song(
      id: data.id.present ? data.id.value : this.id,
      identity: data.identity.present ? data.identity.value : this.identity,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      genres: data.genres.present ? data.genres.value : this.genres,
      moods: data.moods.present ? data.moods.value : this.moods,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      excluded: data.excluded.present ? data.excluded.value : this.excluded,
      spotify: data.spotify.present ? data.spotify.value : this.spotify,
      youtube: data.youtube.present ? data.youtube.value : this.youtube,
      matchExpiry: data.matchExpiry.present
          ? data.matchExpiry.value
          : this.matchExpiry,
      source: data.source.present ? data.source.value : this.source,
      expires: data.expires.present ? data.expires.value : this.expires,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Song(')
          ..write('id: $id, ')
          ..write('identity: $identity, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('genres: $genres, ')
          ..write('moods: $moods, ')
          ..write('seconds: $seconds, ')
          ..write('excluded: $excluded, ')
          ..write('spotify: $spotify, ')
          ..write('youtube: $youtube, ')
          ..write('matchExpiry: $matchExpiry, ')
          ..write('source: $source, ')
          ..write('expires: $expires')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    identity,
    title,
    artist,
    genres,
    moods,
    seconds,
    excluded,
    spotify,
    youtube,
    matchExpiry,
    source,
    expires,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Song &&
          other.id == this.id &&
          other.identity == this.identity &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.genres == this.genres &&
          other.moods == this.moods &&
          other.seconds == this.seconds &&
          other.excluded == this.excluded &&
          other.spotify == this.spotify &&
          other.youtube == this.youtube &&
          other.matchExpiry == this.matchExpiry &&
          other.source == this.source &&
          other.expires == this.expires);
}

class SongsCompanion extends UpdateCompanion<Song> {
  final Value<int> id;
  final Value<String> identity;
  final Value<String> title;
  final Value<String> artist;
  final Value<String> genres;
  final Value<String> moods;
  final Value<int> seconds;
  final Value<bool> excluded;
  final Value<String?> spotify;
  final Value<String?> youtube;
  final Value<DateTime?> matchExpiry;
  final Value<String> source;
  final Value<DateTime?> expires;
  const SongsCompanion({
    this.id = const Value.absent(),
    this.identity = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.genres = const Value.absent(),
    this.moods = const Value.absent(),
    this.seconds = const Value.absent(),
    this.excluded = const Value.absent(),
    this.spotify = const Value.absent(),
    this.youtube = const Value.absent(),
    this.matchExpiry = const Value.absent(),
    this.source = const Value.absent(),
    this.expires = const Value.absent(),
  });
  SongsCompanion.insert({
    this.id = const Value.absent(),
    required String identity,
    required String title,
    required String artist,
    this.genres = const Value.absent(),
    this.moods = const Value.absent(),
    this.seconds = const Value.absent(),
    this.excluded = const Value.absent(),
    this.spotify = const Value.absent(),
    this.youtube = const Value.absent(),
    this.matchExpiry = const Value.absent(),
    this.source = const Value.absent(),
    this.expires = const Value.absent(),
  }) : identity = Value(identity),
       title = Value(title),
       artist = Value(artist);
  static Insertable<Song> custom({
    Expression<int>? id,
    Expression<String>? identity,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? genres,
    Expression<String>? moods,
    Expression<int>? seconds,
    Expression<bool>? excluded,
    Expression<String>? spotify,
    Expression<String>? youtube,
    Expression<DateTime>? matchExpiry,
    Expression<String>? source,
    Expression<DateTime>? expires,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (identity != null) 'identity': identity,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (genres != null) 'genres': genres,
      if (moods != null) 'moods': moods,
      if (seconds != null) 'seconds': seconds,
      if (excluded != null) 'excluded': excluded,
      if (spotify != null) 'spotify': spotify,
      if (youtube != null) 'youtube': youtube,
      if (matchExpiry != null) 'match_expiry': matchExpiry,
      if (source != null) 'source': source,
      if (expires != null) 'expires': expires,
    });
  }

  SongsCompanion copyWith({
    Value<int>? id,
    Value<String>? identity,
    Value<String>? title,
    Value<String>? artist,
    Value<String>? genres,
    Value<String>? moods,
    Value<int>? seconds,
    Value<bool>? excluded,
    Value<String?>? spotify,
    Value<String?>? youtube,
    Value<DateTime?>? matchExpiry,
    Value<String>? source,
    Value<DateTime?>? expires,
  }) {
    return SongsCompanion(
      id: id ?? this.id,
      identity: identity ?? this.identity,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      genres: genres ?? this.genres,
      moods: moods ?? this.moods,
      seconds: seconds ?? this.seconds,
      excluded: excluded ?? this.excluded,
      spotify: spotify ?? this.spotify,
      youtube: youtube ?? this.youtube,
      matchExpiry: matchExpiry ?? this.matchExpiry,
      source: source ?? this.source,
      expires: expires ?? this.expires,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (identity.present) {
      map['identity'] = Variable<String>(identity.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (genres.present) {
      map['genres'] = Variable<String>(genres.value);
    }
    if (moods.present) {
      map['moods'] = Variable<String>(moods.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (excluded.present) {
      map['excluded'] = Variable<bool>(excluded.value);
    }
    if (spotify.present) {
      map['spotify'] = Variable<String>(spotify.value);
    }
    if (youtube.present) {
      map['youtube'] = Variable<String>(youtube.value);
    }
    if (matchExpiry.present) {
      map['match_expiry'] = Variable<DateTime>(matchExpiry.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (expires.present) {
      map['expires'] = Variable<DateTime>(expires.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongsCompanion(')
          ..write('id: $id, ')
          ..write('identity: $identity, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('genres: $genres, ')
          ..write('moods: $moods, ')
          ..write('seconds: $seconds, ')
          ..write('excluded: $excluded, ')
          ..write('spotify: $spotify, ')
          ..write('youtube: $youtube, ')
          ..write('matchExpiry: $matchExpiry, ')
          ..write('source: $source, ')
          ..write('expires: $expires')
          ..write(')'))
        .toString();
  }
}

class $PlaysTable extends Plays with TableInfo<$PlaysTable, Play> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _songMeta = const VerificationMeta('song');
  @override
  late final GeneratedColumn<int> song = GeneratedColumn<int>(
    'song',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES songs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<String> timestamp = GeneratedColumn<String>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [song, timestamp];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plays';
  @override
  VerificationContext validateIntegrity(
    Insertable<Play> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('song')) {
      context.handle(
        _songMeta,
        song.isAcceptableOrUnknown(data['song']!, _songMeta),
      );
    } else if (isInserting) {
      context.missing(_songMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {song, timestamp};
  @override
  Play map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Play(
      song: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}song'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timestamp'],
      )!,
    );
  }

  @override
  $PlaysTable createAlias(String alias) {
    return $PlaysTable(attachedDatabase, alias);
  }
}

class Play extends DataClass implements Insertable<Play> {
  final int song;
  final String timestamp;
  const Play({required this.song, required this.timestamp});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['song'] = Variable<int>(song);
    map['timestamp'] = Variable<String>(timestamp);
    return map;
  }

  PlaysCompanion toCompanion(bool nullToAbsent) {
    return PlaysCompanion(song: Value(song), timestamp: Value(timestamp));
  }

  factory Play.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Play(
      song: serializer.fromJson<int>(json['song']),
      timestamp: serializer.fromJson<String>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'song': serializer.toJson<int>(song),
      'timestamp': serializer.toJson<String>(timestamp),
    };
  }

  Play copyWith({int? song, String? timestamp}) =>
      Play(song: song ?? this.song, timestamp: timestamp ?? this.timestamp);
  Play copyWithCompanion(PlaysCompanion data) {
    return Play(
      song: data.song.present ? data.song.value : this.song,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Play(')
          ..write('song: $song, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(song, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Play &&
          other.song == this.song &&
          other.timestamp == this.timestamp);
}

class PlaysCompanion extends UpdateCompanion<Play> {
  final Value<int> song;
  final Value<String> timestamp;
  final Value<int> rowid;
  const PlaysCompanion({
    this.song = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaysCompanion.insert({
    required int song,
    required String timestamp,
    this.rowid = const Value.absent(),
  }) : song = Value(song),
       timestamp = Value(timestamp);
  static Insertable<Play> custom({
    Expression<int>? song,
    Expression<String>? timestamp,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (song != null) 'song': song,
      if (timestamp != null) 'timestamp': timestamp,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaysCompanion copyWith({
    Value<int>? song,
    Value<String>? timestamp,
    Value<int>? rowid,
  }) {
    return PlaysCompanion(
      song: song ?? this.song,
      timestamp: timestamp ?? this.timestamp,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (song.present) {
      map['song'] = Variable<int>(song.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<String>(timestamp.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaysCompanion(')
          ..write('song: $song, ')
          ..write('timestamp: $timestamp, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MixesTable extends Mixes with TableInfo<$MixesTable, Mix> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MixesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemsMeta = const VerificationMeta('items');
  @override
  late final GeneratedColumn<String> items = GeneratedColumn<String>(
    'items',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locksMeta = const VerificationMeta('locks');
  @override
  late final GeneratedColumn<String> locks = GeneratedColumn<String>(
    'locks',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _recipeMeta = const VerificationMeta('recipe');
  @override
  late final GeneratedColumn<String> recipe = GeneratedColumn<String>(
    'recipe',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedMeta = const VerificationMeta(
    'updated',
  );
  @override
  late final GeneratedColumn<DateTime> updated = GeneratedColumn<DateTime>(
    'updated',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    items,
    locks,
    recipe,
    updated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mixes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Mix> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('items')) {
      context.handle(
        _itemsMeta,
        items.isAcceptableOrUnknown(data['items']!, _itemsMeta),
      );
    } else if (isInserting) {
      context.missing(_itemsMeta);
    }
    if (data.containsKey('locks')) {
      context.handle(
        _locksMeta,
        locks.isAcceptableOrUnknown(data['locks']!, _locksMeta),
      );
    }
    if (data.containsKey('recipe')) {
      context.handle(
        _recipeMeta,
        recipe.isAcceptableOrUnknown(data['recipe']!, _recipeMeta),
      );
    }
    if (data.containsKey('updated')) {
      context.handle(
        _updatedMeta,
        updated.isAcceptableOrUnknown(data['updated']!, _updatedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Mix map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mix(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      items: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}items'],
      )!,
      locks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locks'],
      )!,
      recipe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe'],
      ),
      updated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated'],
      )!,
    );
  }

  @override
  $MixesTable createAlias(String alias) {
    return $MixesTable(attachedDatabase, alias);
  }
}

class Mix extends DataClass implements Insertable<Mix> {
  final int id;
  final String name;
  final String items;
  final String locks;
  final String? recipe;
  final DateTime updated;
  const Mix({
    required this.id,
    required this.name,
    required this.items,
    required this.locks,
    this.recipe,
    required this.updated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['items'] = Variable<String>(items);
    map['locks'] = Variable<String>(locks);
    if (!nullToAbsent || recipe != null) {
      map['recipe'] = Variable<String>(recipe);
    }
    map['updated'] = Variable<DateTime>(updated);
    return map;
  }

  MixesCompanion toCompanion(bool nullToAbsent) {
    return MixesCompanion(
      id: Value(id),
      name: Value(name),
      items: Value(items),
      locks: Value(locks),
      recipe: recipe == null && nullToAbsent
          ? const Value.absent()
          : Value(recipe),
      updated: Value(updated),
    );
  }

  factory Mix.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mix(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      items: serializer.fromJson<String>(json['items']),
      locks: serializer.fromJson<String>(json['locks']),
      recipe: serializer.fromJson<String?>(json['recipe']),
      updated: serializer.fromJson<DateTime>(json['updated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'items': serializer.toJson<String>(items),
      'locks': serializer.toJson<String>(locks),
      'recipe': serializer.toJson<String?>(recipe),
      'updated': serializer.toJson<DateTime>(updated),
    };
  }

  Mix copyWith({
    int? id,
    String? name,
    String? items,
    String? locks,
    Value<String?> recipe = const Value.absent(),
    DateTime? updated,
  }) => Mix(
    id: id ?? this.id,
    name: name ?? this.name,
    items: items ?? this.items,
    locks: locks ?? this.locks,
    recipe: recipe.present ? recipe.value : this.recipe,
    updated: updated ?? this.updated,
  );
  Mix copyWithCompanion(MixesCompanion data) {
    return Mix(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      items: data.items.present ? data.items.value : this.items,
      locks: data.locks.present ? data.locks.value : this.locks,
      recipe: data.recipe.present ? data.recipe.value : this.recipe,
      updated: data.updated.present ? data.updated.value : this.updated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mix(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('items: $items, ')
          ..write('locks: $locks, ')
          ..write('recipe: $recipe, ')
          ..write('updated: $updated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, items, locks, recipe, updated);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mix &&
          other.id == this.id &&
          other.name == this.name &&
          other.items == this.items &&
          other.locks == this.locks &&
          other.recipe == this.recipe &&
          other.updated == this.updated);
}

class MixesCompanion extends UpdateCompanion<Mix> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> items;
  final Value<String> locks;
  final Value<String?> recipe;
  final Value<DateTime> updated;
  const MixesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.items = const Value.absent(),
    this.locks = const Value.absent(),
    this.recipe = const Value.absent(),
    this.updated = const Value.absent(),
  });
  MixesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String items,
    this.locks = const Value.absent(),
    this.recipe = const Value.absent(),
    this.updated = const Value.absent(),
  }) : name = Value(name),
       items = Value(items);
  static Insertable<Mix> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? items,
    Expression<String>? locks,
    Expression<String>? recipe,
    Expression<DateTime>? updated,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (items != null) 'items': items,
      if (locks != null) 'locks': locks,
      if (recipe != null) 'recipe': recipe,
      if (updated != null) 'updated': updated,
    });
  }

  MixesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? items,
    Value<String>? locks,
    Value<String?>? recipe,
    Value<DateTime>? updated,
  }) {
    return MixesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      items: items ?? this.items,
      locks: locks ?? this.locks,
      recipe: recipe ?? this.recipe,
      updated: updated ?? this.updated,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (items.present) {
      map['items'] = Variable<String>(items.value);
    }
    if (locks.present) {
      map['locks'] = Variable<String>(locks.value);
    }
    if (recipe.present) {
      map['recipe'] = Variable<String>(recipe.value);
    }
    if (updated.present) {
      map['updated'] = Variable<DateTime>(updated.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MixesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('items: $items, ')
          ..write('locks: $locks, ')
          ..write('recipe: $recipe, ')
          ..write('updated: $updated')
          ..write(')'))
        .toString();
  }
}

class $JobsTable extends Jobs with TableInfo<$JobsTable, Job> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serviceMeta = const VerificationMeta(
    'service',
  );
  @override
  late final GeneratedColumn<String> service = GeneratedColumn<String>(
    'service',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemsMeta = const VerificationMeta('items');
  @override
  late final GeneratedColumn<String> items = GeneratedColumn<String>(
    'items',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteMeta = const VerificationMeta('remote');
  @override
  late final GeneratedColumn<String> remote = GeneratedColumn<String>(
    'remote',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baselineMeta = const VerificationMeta(
    'baseline',
  );
  @override
  late final GeneratedColumn<String> baseline = GeneratedColumn<String>(
    'baseline',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<DateTime> created = GeneratedColumn<DateTime>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Queued'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    service,
    name,
    items,
    remote,
    owner,
    baseline,
    created,
    progress,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Job> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('service')) {
      context.handle(
        _serviceMeta,
        service.isAcceptableOrUnknown(data['service']!, _serviceMeta),
      );
    } else if (isInserting) {
      context.missing(_serviceMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('items')) {
      context.handle(
        _itemsMeta,
        items.isAcceptableOrUnknown(data['items']!, _itemsMeta),
      );
    } else if (isInserting) {
      context.missing(_itemsMeta);
    }
    if (data.containsKey('remote')) {
      context.handle(
        _remoteMeta,
        remote.isAcceptableOrUnknown(data['remote']!, _remoteMeta),
      );
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    }
    if (data.containsKey('baseline')) {
      context.handle(
        _baselineMeta,
        baseline.isAcceptableOrUnknown(data['baseline']!, _baselineMeta),
      );
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Job map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Job(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      service: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      items: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}items'],
      )!,
      remote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote'],
      ),
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      ),
      baseline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baseline'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $JobsTable createAlias(String alias) {
    return $JobsTable(attachedDatabase, alias);
  }
}

class Job extends DataClass implements Insertable<Job> {
  final int id;
  final String service;
  final String name;
  final String items;
  final String? remote;
  final String? owner;
  final String baseline;
  final DateTime created;
  final int progress;
  final String status;
  const Job({
    required this.id,
    required this.service,
    required this.name,
    required this.items,
    this.remote,
    this.owner,
    required this.baseline,
    required this.created,
    required this.progress,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['service'] = Variable<String>(service);
    map['name'] = Variable<String>(name);
    map['items'] = Variable<String>(items);
    if (!nullToAbsent || remote != null) {
      map['remote'] = Variable<String>(remote);
    }
    if (!nullToAbsent || owner != null) {
      map['owner'] = Variable<String>(owner);
    }
    map['baseline'] = Variable<String>(baseline);
    map['created'] = Variable<DateTime>(created);
    map['progress'] = Variable<int>(progress);
    map['status'] = Variable<String>(status);
    return map;
  }

  JobsCompanion toCompanion(bool nullToAbsent) {
    return JobsCompanion(
      id: Value(id),
      service: Value(service),
      name: Value(name),
      items: Value(items),
      remote: remote == null && nullToAbsent
          ? const Value.absent()
          : Value(remote),
      owner: owner == null && nullToAbsent
          ? const Value.absent()
          : Value(owner),
      baseline: Value(baseline),
      created: Value(created),
      progress: Value(progress),
      status: Value(status),
    );
  }

  factory Job.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Job(
      id: serializer.fromJson<int>(json['id']),
      service: serializer.fromJson<String>(json['service']),
      name: serializer.fromJson<String>(json['name']),
      items: serializer.fromJson<String>(json['items']),
      remote: serializer.fromJson<String?>(json['remote']),
      owner: serializer.fromJson<String?>(json['owner']),
      baseline: serializer.fromJson<String>(json['baseline']),
      created: serializer.fromJson<DateTime>(json['created']),
      progress: serializer.fromJson<int>(json['progress']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'service': serializer.toJson<String>(service),
      'name': serializer.toJson<String>(name),
      'items': serializer.toJson<String>(items),
      'remote': serializer.toJson<String?>(remote),
      'owner': serializer.toJson<String?>(owner),
      'baseline': serializer.toJson<String>(baseline),
      'created': serializer.toJson<DateTime>(created),
      'progress': serializer.toJson<int>(progress),
      'status': serializer.toJson<String>(status),
    };
  }

  Job copyWith({
    int? id,
    String? service,
    String? name,
    String? items,
    Value<String?> remote = const Value.absent(),
    Value<String?> owner = const Value.absent(),
    String? baseline,
    DateTime? created,
    int? progress,
    String? status,
  }) => Job(
    id: id ?? this.id,
    service: service ?? this.service,
    name: name ?? this.name,
    items: items ?? this.items,
    remote: remote.present ? remote.value : this.remote,
    owner: owner.present ? owner.value : this.owner,
    baseline: baseline ?? this.baseline,
    created: created ?? this.created,
    progress: progress ?? this.progress,
    status: status ?? this.status,
  );
  Job copyWithCompanion(JobsCompanion data) {
    return Job(
      id: data.id.present ? data.id.value : this.id,
      service: data.service.present ? data.service.value : this.service,
      name: data.name.present ? data.name.value : this.name,
      items: data.items.present ? data.items.value : this.items,
      remote: data.remote.present ? data.remote.value : this.remote,
      owner: data.owner.present ? data.owner.value : this.owner,
      baseline: data.baseline.present ? data.baseline.value : this.baseline,
      created: data.created.present ? data.created.value : this.created,
      progress: data.progress.present ? data.progress.value : this.progress,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Job(')
          ..write('id: $id, ')
          ..write('service: $service, ')
          ..write('name: $name, ')
          ..write('items: $items, ')
          ..write('remote: $remote, ')
          ..write('owner: $owner, ')
          ..write('baseline: $baseline, ')
          ..write('created: $created, ')
          ..write('progress: $progress, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    service,
    name,
    items,
    remote,
    owner,
    baseline,
    created,
    progress,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Job &&
          other.id == this.id &&
          other.service == this.service &&
          other.name == this.name &&
          other.items == this.items &&
          other.remote == this.remote &&
          other.owner == this.owner &&
          other.baseline == this.baseline &&
          other.created == this.created &&
          other.progress == this.progress &&
          other.status == this.status);
}

class JobsCompanion extends UpdateCompanion<Job> {
  final Value<int> id;
  final Value<String> service;
  final Value<String> name;
  final Value<String> items;
  final Value<String?> remote;
  final Value<String?> owner;
  final Value<String> baseline;
  final Value<DateTime> created;
  final Value<int> progress;
  final Value<String> status;
  const JobsCompanion({
    this.id = const Value.absent(),
    this.service = const Value.absent(),
    this.name = const Value.absent(),
    this.items = const Value.absent(),
    this.remote = const Value.absent(),
    this.owner = const Value.absent(),
    this.baseline = const Value.absent(),
    this.created = const Value.absent(),
    this.progress = const Value.absent(),
    this.status = const Value.absent(),
  });
  JobsCompanion.insert({
    this.id = const Value.absent(),
    required String service,
    required String name,
    required String items,
    this.remote = const Value.absent(),
    this.owner = const Value.absent(),
    this.baseline = const Value.absent(),
    this.created = const Value.absent(),
    this.progress = const Value.absent(),
    this.status = const Value.absent(),
  }) : service = Value(service),
       name = Value(name),
       items = Value(items);
  static Insertable<Job> custom({
    Expression<int>? id,
    Expression<String>? service,
    Expression<String>? name,
    Expression<String>? items,
    Expression<String>? remote,
    Expression<String>? owner,
    Expression<String>? baseline,
    Expression<DateTime>? created,
    Expression<int>? progress,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (service != null) 'service': service,
      if (name != null) 'name': name,
      if (items != null) 'items': items,
      if (remote != null) 'remote': remote,
      if (owner != null) 'owner': owner,
      if (baseline != null) 'baseline': baseline,
      if (created != null) 'created': created,
      if (progress != null) 'progress': progress,
      if (status != null) 'status': status,
    });
  }

  JobsCompanion copyWith({
    Value<int>? id,
    Value<String>? service,
    Value<String>? name,
    Value<String>? items,
    Value<String?>? remote,
    Value<String?>? owner,
    Value<String>? baseline,
    Value<DateTime>? created,
    Value<int>? progress,
    Value<String>? status,
  }) {
    return JobsCompanion(
      id: id ?? this.id,
      service: service ?? this.service,
      name: name ?? this.name,
      items: items ?? this.items,
      remote: remote ?? this.remote,
      owner: owner ?? this.owner,
      baseline: baseline ?? this.baseline,
      created: created ?? this.created,
      progress: progress ?? this.progress,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (service.present) {
      map['service'] = Variable<String>(service.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (items.present) {
      map['items'] = Variable<String>(items.value);
    }
    if (remote.present) {
      map['remote'] = Variable<String>(remote.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (baseline.present) {
      map['baseline'] = Variable<String>(baseline.value);
    }
    if (created.present) {
      map['created'] = Variable<DateTime>(created.value);
    }
    if (progress.present) {
      map['progress'] = Variable<int>(progress.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobsCompanion(')
          ..write('id: $id, ')
          ..write('service: $service, ')
          ..write('name: $name, ')
          ..write('items: $items, ')
          ..write('remote: $remote, ')
          ..write('owner: $owner, ')
          ..write('baseline: $baseline, ')
          ..write('created: $created, ')
          ..write('progress: $progress, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, Preference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preference(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class Preference extends DataClass implements Insertable<Preference> {
  final String name;
  final String value;
  const Preference({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(name: Value(name), value: Value(value));
  }

  factory Preference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preference(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  Preference copyWith({String? name, String? value}) =>
      Preference(name: name ?? this.name, value: value ?? this.value);
  Preference copyWithCompanion(PreferencesCompanion data) {
    return Preference(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preference(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preference &&
          other.name == this.name &&
          other.value == this.value);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<Preference> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferencesCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PreferencesCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Library extends GeneratedDatabase {
  _$Library(QueryExecutor e) : super(e);
  $LibraryManager get managers => $LibraryManager(this);
  late final $SongsTable songs = $SongsTable(this);
  late final $PlaysTable plays = $PlaysTable(this);
  late final $MixesTable mixes = $MixesTable(this);
  late final $JobsTable jobs = $JobsTable(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    songs,
    plays,
    mixes,
    jobs,
    preferences,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'songs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plays', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SongsTableCreateCompanionBuilder = SongsCompanion Function({
  Value<int> id,
  required String identity,
  required String title,
  required String artist,
  Value<String> genres,
  Value<String> moods,
  Value<int> seconds,
  Value<bool> excluded,
  Value<String?> spotify,
  Value<String?> youtube,
  Value<DateTime?> matchExpiry,
  Value<String> source,
  Value<DateTime?> expires,
});
typedef $$SongsTableUpdateCompanionBuilder = SongsCompanion Function({
  Value<int> id,
  Value<String> identity,
  Value<String> title,
  Value<String> artist,
  Value<String> genres,
  Value<String> moods,
  Value<int> seconds,
  Value<bool> excluded,
  Value<String?> spotify,
  Value<String?> youtube,
  Value<DateTime?> matchExpiry,
  Value<String> source,
  Value<DateTime?> expires,
});

final class $$SongsTableReferences
    extends BaseReferences<_$Library, $SongsTable, Song> {
  $$SongsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlaysTable, List<Play>> _playsRefsTable(
    _$Library db,
  ) => MultiTypedResultKey.fromTable(
    db.plays,
    aliasName: 'songs__id__plays__song',
  );

  $$PlaysTableProcessedTableManager get playsRefs {
    final manager = $$PlaysTableTableManager(
      $_db,
      $_db.plays,
    ).filter((f) => f.song.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_playsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SongsTableFilterComposer extends Composer<_$Library, $SongsTable> {
  $$SongsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get identity => $composableBuilder(
    column: $table.identity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moods => $composableBuilder(
    column: $table.moods,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get excluded => $composableBuilder(
    column: $table.excluded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spotify => $composableBuilder(
    column: $table.spotify,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get youtube => $composableBuilder(
    column: $table.youtube,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get matchExpiry => $composableBuilder(
    column: $table.matchExpiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expires => $composableBuilder(
    column: $table.expires,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> playsRefs(
    Expression<bool> Function($$PlaysTableFilterComposer f) f,
  ) {
    final $$PlaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plays,
      getReferencedColumn: (t) => t.song,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaysTableFilterComposer(
            $db: $db,
            $table: $db.plays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SongsTableOrderingComposer extends Composer<_$Library, $SongsTable> {
  $$SongsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get identity => $composableBuilder(
    column: $table.identity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moods => $composableBuilder(
    column: $table.moods,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get excluded => $composableBuilder(
    column: $table.excluded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spotify => $composableBuilder(
    column: $table.spotify,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get youtube => $composableBuilder(
    column: $table.youtube,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get matchExpiry => $composableBuilder(
    column: $table.matchExpiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expires => $composableBuilder(
    column: $table.expires,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongsTableAnnotationComposer extends Composer<_$Library, $SongsTable> {
  $$SongsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get identity =>
      $composableBuilder(column: $table.identity, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get genres =>
      $composableBuilder(column: $table.genres, builder: (column) => column);

  GeneratedColumn<String> get moods =>
      $composableBuilder(column: $table.moods, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<bool> get excluded =>
      $composableBuilder(column: $table.excluded, builder: (column) => column);

  GeneratedColumn<String> get spotify =>
      $composableBuilder(column: $table.spotify, builder: (column) => column);

  GeneratedColumn<String> get youtube =>
      $composableBuilder(column: $table.youtube, builder: (column) => column);

  GeneratedColumn<DateTime> get matchExpiry => $composableBuilder(
    column: $table.matchExpiry,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get expires =>
      $composableBuilder(column: $table.expires, builder: (column) => column);

  Expression<T> playsRefs<T extends Object>(
    Expression<T> Function($$PlaysTableAnnotationComposer a) f,
  ) {
    final $$PlaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plays,
      getReferencedColumn: (t) => t.song,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaysTableAnnotationComposer(
            $db: $db,
            $table: $db.plays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SongsTableTableManager
    extends
        RootTableManager<
          _$Library,
          $SongsTable,
          Song,
          $$SongsTableFilterComposer,
          $$SongsTableOrderingComposer,
          $$SongsTableAnnotationComposer,
          $$SongsTableCreateCompanionBuilder,
          $$SongsTableUpdateCompanionBuilder,
          (Song, $$SongsTableReferences),
          Song,
          PrefetchHooks Function({bool playsRefs})
        > {
  $$SongsTableTableManager(_$Library db, $SongsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> identity = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artist = const Value.absent(),
                Value<String> genres = const Value.absent(),
                Value<String> moods = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<bool> excluded = const Value.absent(),
                Value<String?> spotify = const Value.absent(),
                Value<String?> youtube = const Value.absent(),
                Value<DateTime?> matchExpiry = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime?> expires = const Value.absent(),
              }) => SongsCompanion(
                id: id,
                identity: identity,
                title: title,
                artist: artist,
                genres: genres,
                moods: moods,
                seconds: seconds,
                excluded: excluded,
                spotify: spotify,
                youtube: youtube,
                matchExpiry: matchExpiry,
                source: source,
                expires: expires,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String identity,
                required String title,
                required String artist,
                Value<String> genres = const Value.absent(),
                Value<String> moods = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<bool> excluded = const Value.absent(),
                Value<String?> spotify = const Value.absent(),
                Value<String?> youtube = const Value.absent(),
                Value<DateTime?> matchExpiry = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime?> expires = const Value.absent(),
              }) => SongsCompanion.insert(
                id: id,
                identity: identity,
                title: title,
                artist: artist,
                genres: genres,
                moods: moods,
                seconds: seconds,
                excluded: excluded,
                spotify: spotify,
                youtube: youtube,
                matchExpiry: matchExpiry,
                source: source,
                expires: expires,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SongsTable, Song>(table),
                  $$SongsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (playsRefs) db.plays],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (playsRefs)
                    await $_getPrefetchedDataByColumns<
                      Song,
                      $SongsTable,
                      Play,
                      $PlaysTable
                    >(
                      currentTable: table,
                      referencedTable: $$SongsTableReferences._playsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$SongsTableReferences(db, table, p0).playsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'song',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SongsTableProcessedTableManager =
    ProcessedTableManager<
      _$Library,
      $SongsTable,
      Song,
      $$SongsTableFilterComposer,
      $$SongsTableOrderingComposer,
      $$SongsTableAnnotationComposer,
      $$SongsTableCreateCompanionBuilder,
      $$SongsTableUpdateCompanionBuilder,
      (Song, $$SongsTableReferences),
      Song,
      PrefetchHooks Function({bool playsRefs})
    >;
typedef $$PlaysTableCreateCompanionBuilder = PlaysCompanion Function({
  required int song,
  required String timestamp,
  Value<int> rowid,
});
typedef $$PlaysTableUpdateCompanionBuilder = PlaysCompanion Function({
  Value<int> song,
  Value<String> timestamp,
  Value<int> rowid,
});

final class $$PlaysTableReferences
    extends BaseReferences<_$Library, $PlaysTable, Play> {
  $$PlaysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SongsTable _songTable(_$Library db) =>
      db.songs.createAlias('plays__song__songs__id');

  $$SongsTableProcessedTableManager get song {
    final $_column = $_itemColumn<int>('song')!;

    final manager = $$SongsTableTableManager(
      $_db,
      $_db.songs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_songTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaysTableFilterComposer extends Composer<_$Library, $PlaysTable> {
  $$PlaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  $$SongsTableFilterComposer get song {
    final $$SongsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.song,
      referencedTable: $db.songs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongsTableFilterComposer(
            $db: $db,
            $table: $db.songs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaysTableOrderingComposer extends Composer<_$Library, $PlaysTable> {
  $$PlaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  $$SongsTableOrderingComposer get song {
    final $$SongsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.song,
      referencedTable: $db.songs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongsTableOrderingComposer(
            $db: $db,
            $table: $db.songs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaysTableAnnotationComposer extends Composer<_$Library, $PlaysTable> {
  $$PlaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  $$SongsTableAnnotationComposer get song {
    final $$SongsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.song,
      referencedTable: $db.songs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongsTableAnnotationComposer(
            $db: $db,
            $table: $db.songs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaysTableTableManager
    extends
        RootTableManager<
          _$Library,
          $PlaysTable,
          Play,
          $$PlaysTableFilterComposer,
          $$PlaysTableOrderingComposer,
          $$PlaysTableAnnotationComposer,
          $$PlaysTableCreateCompanionBuilder,
          $$PlaysTableUpdateCompanionBuilder,
          (Play, $$PlaysTableReferences),
          Play,
          PrefetchHooks Function({bool song})
        > {
  $$PlaysTableTableManager(_$Library db, $PlaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> song = const Value.absent(),
            Value<String> timestamp = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PlaysCompanion(song: song, timestamp: timestamp, rowid: rowid),
          createCompanionCallback:
              ({
                required int song,
                required String timestamp,
                Value<int> rowid = const Value.absent(),
              }) => PlaysCompanion.insert(
                song: song,
                timestamp: timestamp,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaysTable, Play>(table),
                  $$PlaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({song = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (song) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.song,
                        referencedTable: $$PlaysTableReferences._songTable(db),
                        referencedColumn: $$PlaysTableReferences
                            ._songTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlaysTableProcessedTableManager =
    ProcessedTableManager<
      _$Library,
      $PlaysTable,
      Play,
      $$PlaysTableFilterComposer,
      $$PlaysTableOrderingComposer,
      $$PlaysTableAnnotationComposer,
      $$PlaysTableCreateCompanionBuilder,
      $$PlaysTableUpdateCompanionBuilder,
      (Play, $$PlaysTableReferences),
      Play,
      PrefetchHooks Function({bool song})
    >;
typedef $$MixesTableCreateCompanionBuilder = MixesCompanion Function({
  Value<int> id,
  required String name,
  required String items,
  Value<String> locks,
  Value<String?> recipe,
  Value<DateTime> updated,
});
typedef $$MixesTableUpdateCompanionBuilder = MixesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> items,
  Value<String> locks,
  Value<String?> recipe,
  Value<DateTime> updated,
});

class $$MixesTableFilterComposer extends Composer<_$Library, $MixesTable> {
  $$MixesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get items => $composableBuilder(
    column: $table.items,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locks => $composableBuilder(
    column: $table.locks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updated => $composableBuilder(
    column: $table.updated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MixesTableOrderingComposer extends Composer<_$Library, $MixesTable> {
  $$MixesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get items => $composableBuilder(
    column: $table.items,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locks => $composableBuilder(
    column: $table.locks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updated => $composableBuilder(
    column: $table.updated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MixesTableAnnotationComposer extends Composer<_$Library, $MixesTable> {
  $$MixesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get items =>
      $composableBuilder(column: $table.items, builder: (column) => column);

  GeneratedColumn<String> get locks =>
      $composableBuilder(column: $table.locks, builder: (column) => column);

  GeneratedColumn<String> get recipe =>
      $composableBuilder(column: $table.recipe, builder: (column) => column);

  GeneratedColumn<DateTime> get updated =>
      $composableBuilder(column: $table.updated, builder: (column) => column);
}

class $$MixesTableTableManager
    extends
        RootTableManager<
          _$Library,
          $MixesTable,
          Mix,
          $$MixesTableFilterComposer,
          $$MixesTableOrderingComposer,
          $$MixesTableAnnotationComposer,
          $$MixesTableCreateCompanionBuilder,
          $$MixesTableUpdateCompanionBuilder,
          (Mix, BaseReferences<_$Library, $MixesTable, Mix>),
          Mix,
          PrefetchHooks Function()
        > {
  $$MixesTableTableManager(_$Library db, $MixesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MixesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MixesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MixesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> items = const Value.absent(),
                Value<String> locks = const Value.absent(),
                Value<String?> recipe = const Value.absent(),
                Value<DateTime> updated = const Value.absent(),
              }) => MixesCompanion(
                id: id,
                name: name,
                items: items,
                locks: locks,
                recipe: recipe,
                updated: updated,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String items,
                Value<String> locks = const Value.absent(),
                Value<String?> recipe = const Value.absent(),
                Value<DateTime> updated = const Value.absent(),
              }) => MixesCompanion.insert(
                id: id,
                name: name,
                items: items,
                locks: locks,
                recipe: recipe,
                updated: updated,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MixesTable, Mix>(table),
                  BaseReferences<_$Library, $MixesTable, Mix>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MixesTableProcessedTableManager =
    ProcessedTableManager<
      _$Library,
      $MixesTable,
      Mix,
      $$MixesTableFilterComposer,
      $$MixesTableOrderingComposer,
      $$MixesTableAnnotationComposer,
      $$MixesTableCreateCompanionBuilder,
      $$MixesTableUpdateCompanionBuilder,
      (Mix, BaseReferences<_$Library, $MixesTable, Mix>),
      Mix,
      PrefetchHooks Function()
    >;
typedef $$JobsTableCreateCompanionBuilder = JobsCompanion Function({
  Value<int> id,
  required String service,
  required String name,
  required String items,
  Value<String?> remote,
  Value<String?> owner,
  Value<String> baseline,
  Value<DateTime> created,
  Value<int> progress,
  Value<String> status,
});
typedef $$JobsTableUpdateCompanionBuilder = JobsCompanion Function({
  Value<int> id,
  Value<String> service,
  Value<String> name,
  Value<String> items,
  Value<String?> remote,
  Value<String?> owner,
  Value<String> baseline,
  Value<DateTime> created,
  Value<int> progress,
  Value<String> status,
});

class $$JobsTableFilterComposer extends Composer<_$Library, $JobsTable> {
  $$JobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get items => $composableBuilder(
    column: $table.items,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remote => $composableBuilder(
    column: $table.remote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseline => $composableBuilder(
    column: $table.baseline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JobsTableOrderingComposer extends Composer<_$Library, $JobsTable> {
  $$JobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get items => $composableBuilder(
    column: $table.items,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remote => $composableBuilder(
    column: $table.remote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseline => $composableBuilder(
    column: $table.baseline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JobsTableAnnotationComposer extends Composer<_$Library, $JobsTable> {
  $$JobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get service =>
      $composableBuilder(column: $table.service, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get items =>
      $composableBuilder(column: $table.items, builder: (column) => column);

  GeneratedColumn<String> get remote =>
      $composableBuilder(column: $table.remote, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get baseline =>
      $composableBuilder(column: $table.baseline, builder: (column) => column);

  GeneratedColumn<DateTime> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<int> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$JobsTableTableManager
    extends
        RootTableManager<
          _$Library,
          $JobsTable,
          Job,
          $$JobsTableFilterComposer,
          $$JobsTableOrderingComposer,
          $$JobsTableAnnotationComposer,
          $$JobsTableCreateCompanionBuilder,
          $$JobsTableUpdateCompanionBuilder,
          (Job, BaseReferences<_$Library, $JobsTable, Job>),
          Job,
          PrefetchHooks Function()
        > {
  $$JobsTableTableManager(_$Library db, $JobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> service = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> items = const Value.absent(),
                Value<String?> remote = const Value.absent(),
                Value<String?> owner = const Value.absent(),
                Value<String> baseline = const Value.absent(),
                Value<DateTime> created = const Value.absent(),
                Value<int> progress = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => JobsCompanion(
                id: id,
                service: service,
                name: name,
                items: items,
                remote: remote,
                owner: owner,
                baseline: baseline,
                created: created,
                progress: progress,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String service,
                required String name,
                required String items,
                Value<String?> remote = const Value.absent(),
                Value<String?> owner = const Value.absent(),
                Value<String> baseline = const Value.absent(),
                Value<DateTime> created = const Value.absent(),
                Value<int> progress = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => JobsCompanion.insert(
                id: id,
                service: service,
                name: name,
                items: items,
                remote: remote,
                owner: owner,
                baseline: baseline,
                created: created,
                progress: progress,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JobsTable, Job>(table),
                  BaseReferences<_$Library, $JobsTable, Job>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JobsTableProcessedTableManager =
    ProcessedTableManager<
      _$Library,
      $JobsTable,
      Job,
      $$JobsTableFilterComposer,
      $$JobsTableOrderingComposer,
      $$JobsTableAnnotationComposer,
      $$JobsTableCreateCompanionBuilder,
      $$JobsTableUpdateCompanionBuilder,
      (Job, BaseReferences<_$Library, $JobsTable, Job>),
      Job,
      PrefetchHooks Function()
    >;
typedef $$PreferencesTableCreateCompanionBuilder =
    PreferencesCompanion Function({
      required String name,
      required String value,
      Value<int> rowid,
    });
typedef $$PreferencesTableUpdateCompanionBuilder =
    PreferencesCompanion Function({
      Value<String> name,
      Value<String> value,
      Value<int> rowid,
    });

class $$PreferencesTableFilterComposer
    extends Composer<_$Library, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferencesTableOrderingComposer
    extends Composer<_$Library, $PreferencesTable> {
  $$PreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferencesTableAnnotationComposer
    extends Composer<_$Library, $PreferencesTable> {
  $$PreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$PreferencesTableTableManager
    extends
        RootTableManager<
          _$Library,
          $PreferencesTable,
          Preference,
          $$PreferencesTableFilterComposer,
          $$PreferencesTableOrderingComposer,
          $$PreferencesTableAnnotationComposer,
          $$PreferencesTableCreateCompanionBuilder,
          $$PreferencesTableUpdateCompanionBuilder,
          (
            Preference,
            BaseReferences<_$Library, $PreferencesTable, Preference>,
          ),
          Preference,
          PrefetchHooks Function()
        > {
  $$PreferencesTableTableManager(_$Library db, $PreferencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PreferencesCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTable, Preference>(table),
                  BaseReferences<_$Library, $PreferencesTable, Preference>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$Library,
      $PreferencesTable,
      Preference,
      $$PreferencesTableFilterComposer,
      $$PreferencesTableOrderingComposer,
      $$PreferencesTableAnnotationComposer,
      $$PreferencesTableCreateCompanionBuilder,
      $$PreferencesTableUpdateCompanionBuilder,
      (Preference, BaseReferences<_$Library, $PreferencesTable, Preference>),
      Preference,
      PrefetchHooks Function()
    >;

class $LibraryManager {
  final _$Library _db;
  $LibraryManager(this._db);
  $$SongsTableTableManager get songs =>
      $$SongsTableTableManager(_db, _db.songs);
  $$PlaysTableTableManager get plays =>
      $$PlaysTableTableManager(_db, _db.plays);
  $$MixesTableTableManager get mixes =>
      $$MixesTableTableManager(_db, _db.mixes);
  $$JobsTableTableManager get jobs => $$JobsTableTableManager(_db, _db.jobs);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
}
