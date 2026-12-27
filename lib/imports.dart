import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:csv/csv.dart';
import 'package:drift/drift.dart';

import 'database.dart';
import 'engine.dart';

String clean(String? s) => s?.trim() ?? '';
String? videoId(String? url) {
  final uri = Uri.tryParse(url ?? '');
  if (uri == null) return null;
  final id = uri.host == 'youtu.be'
      ? uri.pathSegments.firstOrNull
      : (uri.host == 'youtube.com' || uri.host.endsWith('.youtube.com'))
      ? uri.queryParameters['v']
      : null;
  return id != null && RegExp(r'^[\w-]{11}$').hasMatch(id) ? id : null;
}

class Entry {
  final String title, artist, genres, moods, source;
  final int seconds;
  final String? timestamp, spotify, youtube;
  const Entry(
    this.title,
    this.artist, {
    this.genres = '',
    this.moods = '',
    this.seconds = 0,
    this.timestamp,
    this.spotify,
    this.youtube,
    this.source = 'local',
  });
  String get key => jsonEncode([
    source,
    source == 'Spotify'
        ? spotify
        : source == 'YouTube'
        ? youtube
        : [title.trim().toLowerCase(), artist.trim().toLowerCase()],
  ]);
}

List<Entry> parseFile(String name, String text) {
  final extension = name.toLowerCase().split('.').last;
  if (extension == 'm3u' || extension == 'm3u8') {
    final entries = <Entry>[];
    String? info;
    for (final raw in const LineSplitter().convert(text)) {
      final line = raw.trim();
      if (line.startsWith('#EXTINF:')) info = line;
      if (line.isEmpty || line.startsWith('#')) continue;
      final label = info?.split(',').skip(1).join(',') ?? '';
      final delimiter = label.indexOf(' - ');
      final title = label.isEmpty
          ? line.split('/').last
          : delimiter < 0
          ? label
          : label.substring(delimiter + 3);
      if (title.isNotEmpty) {
        entries.add(
          Entry(
            title,
            delimiter < 0 ? '' : label.substring(0, delimiter),
            seconds:
                (int.tryParse(info?.split(',').first.substring(8) ?? '') ?? 0)
                    .clamp(0, 86400),
            youtube: videoId(line),
            spotify: spotifyId(line),
          ),
        );
      }
      info = null;
    }
    return entries;
  }
  Iterable<dynamic> rows;
  if (extension == 'csv') {
    final data = csv.decode(text);
    if (data.isEmpty) return [];
    final headers = data.first
        .map((e) => e.toString().trim().toLowerCase())
        .toList();
    rows = data
        .skip(1)
        .map(
          (r) => <String, dynamic>{
            for (var i = 0; i < r.length && i < headers.length; i++)
              headers[i]: r[i].toString(),
          },
        );
  } else {
    rows = jsonDecode(text) as List;
  }
  final result = <Entry>[];
  for (final row in rows.whereType<Json>()) {
    final takeout = row.containsKey('titleUrl') || row['header'] == 'YouTube';
    final yt = videoId(row['titleUrl']);
    if (takeout && yt == null) continue;
    final rawTitle = clean(
      row['master_metadata_track_name'] ?? row['trackName'] ?? row['title'],
    );
    final title = takeout
        ? rawTitle.replaceFirst(RegExp(r'^Watched '), '')
        : rawTitle;
    if (title.isEmpty) continue;
    final artist = clean(
      row['master_metadata_album_artist_name'] ??
          row['artistName'] ??
          row['artist'] ??
          (row['subtitles'] as List?)?.firstOrNull?['name'],
    );
    final time = row['ts'] ?? row['endTime'] ?? row['time'] ?? row['timestamp'];
    result.add(
      Entry(
        title,
        artist,
        genres: clean(row['genres']),
        moods: clean(row['moods']),
        timestamp: DateTime.tryParse('$time')?.toUtc().toIso8601String(),
        seconds: (int.tryParse('${row['seconds']}') ?? 0).clamp(0, 86400),
        spotify: spotifyId(row['spotify_track_uri']),
        youtube: yt,
      ),
    );
  }
  return result;
}

String? spotifyId(String? uri) => RegExp(
  r'^(?:spotify:track:|https://open.spotify.com/track/)([a-zA-Z0-9]{22})(?:\?.*)?$',
).firstMatch(uri ?? '')?.group(1);

Future<List<int>> ingest(
  Library db,
  List<Entry> rows, {
  String? name,
}) => db.transaction(() async {
  final entries = <String, Entry>{};
  final keys = <String>[];
  for (final e in rows) {
    if (e.title.trim().isEmpty) continue;
    final key = e.key;
    keys.add(key);
    entries.putIfAbsent(key, () => e);
  }
  Future<Map<String, Song>> readSongs() async {
    final existing = <String, Song>{};
    for (final part in entries.keys.toList().slices(500)) {
      final found = await (db.select(
        db.songs,
      )..where((s) => s.identity.isIn(part))).get();
      for (final s in found) {
        existing[s.identity] = s;
      }
    }
    return existing;
  }

  final existing = await readSongs();
  final result = <int>[];
  final events = <PlaysCompanion>[];
  await db.batch((b) {
    for (final MapEntry(key: key, value: e) in entries.entries) {
      final old = existing[key];
      final song = SongsCompanion.insert(
        identity: key,
        title: e.title.trim(),
        artist: e.artist.trim(),
        source: Value(e.source),
        genres: Value(old?.genres.isNotEmpty == true ? old!.genres : e.genres),
        moods: Value(old?.moods.isNotEmpty == true ? old!.moods : e.moods),
        seconds: Value(e.seconds > 0 ? e.seconds : old?.seconds ?? 0),
        spotify: Value(e.spotify ?? old?.spotify),
        youtube: Value(e.youtube ?? old?.youtube),
        expires: Value(
          e.source == 'local'
              ? null
              : DateTime.now().add(const Duration(days: 29)),
        ),
      );
      if (old == null) {
        b.insert(db.songs, song);
      } else {
        b.update(db.songs, song, where: (s) => s.id.equals(old.id));
      }
    }
  });
  final saved = await readSongs();
  var index = 0;
  for (final e in rows) {
    if (e.title.trim().isEmpty) continue;
    final id = saved[keys[index++]]!.id;
    result.add(id);
    if (e.timestamp != null) {
      events.add(PlaysCompanion.insert(song: id, timestamp: e.timestamp!));
    }
  }
  await db.batch(
    (b) => b.insertAll(db.plays, events, mode: InsertMode.insertOrIgnore),
  );
  if (name != null && result.isNotEmpty) {
    await db
        .into(db.mixes)
        .insert(MixesCompanion.insert(name: name, items: jsonEncode(result)));
  }
  return result;
});

String exportFile(List<Song> songs, String format) {
  final rows = [
    for (final s in songs)
      {
        'title': s.title,
        'artist': s.artist,
        'genres': s.genres,
        'moods': s.moods,
        'seconds': s.seconds,
      },
  ];
  if (format == 'json') return jsonEncode(rows);
  if (format == 'csv') {
    String safe(Object v) =>
        RegExp(r'^\s*[=+@-]').hasMatch('$v') ? "'$v" : '$v';
    return csv.encode([
      ['title', 'artist', 'genres', 'moods', 'seconds'],
      for (final r in rows) r.values.map(safe).toList(),
    ]);
  }
  final lines = ['#EXTM3U'];
  for (final s in songs) {
    final label = [
      if (s.artist.isNotEmpty) s.artist,
      s.title,
    ].join(' - ').replaceAll(RegExp(r'[\r\n]'), ' ');
    lines.add('#EXTINF:${s.seconds},$label');
    lines.add(
      s.spotify != null
          ? 'https://open.spotify.com/track/${s.spotify}'
          : s.youtube != null
          ? 'https://music.youtube.com/watch?v=${s.youtube}'
          : 'urn:lyra:${Uri.encodeComponent(label)}',
    );
  }
  return lines.join('\n');
}
