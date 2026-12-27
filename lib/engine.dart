import 'dart:math';

import 'database.dart';

Set<String> tags(String text) => text
    .toLowerCase()
    .split(RegExp('[,;]'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toSet();

typedef Json = Map<String, dynamic>;

/// Required genres are alternatives. Missing metadata never satisfies a hard
/// filter. Remote catalog data is for manual selection/transfer only.
List<int> generate(
  Iterable<Song> songs,
  Map<int, int> plays,
  Json recipe, {
  List<int> locked = const [],
  Set<int> avoid = const {},
}) {
  final required = tags(recipe['required'] ?? '');
  final preferred = tags(recipe['preferred'] ?? '');
  final excluded = tags(recipe['excluded'] ?? '');
  final moods = tags(recipe['mood'] ?? '');
  final preferredArtists = tags(recipe['artists'] ?? '');
  final blockedArtists = tags(recipe['blockedArtists'] ?? '');
  final source = (recipe['sourceIds'] as List?)?.cast<int>().toSet();
  final random = Random(recipe['seed']);
  final int limit = recipe['count'] ?? 25;
  final int seconds = (recipe['minutes'] ?? 0) * 60;
  final int perArtist = recipe['artistLimit'] ?? 2;
  final double familiarity = (recipe['familiarity'] ?? 0.5).toDouble();
  final result = [...locked];
  final used = locked.toSet();
  final artists = <String, int>{};
  var duration = 0;
  void include(Song s) {
    final key = s.artist.trim().toLowerCase();
    if (key.isNotEmpty) artists[key] = (artists[key] ?? 0) + 1;
    duration += s.seconds;
  }

  final byId = {for (final song in songs) song.id: song};
  for (final id in locked) {
    include(byId[id]!);
  }
  final candidates = <(Song, double)>[];
  for (final s in byId.values) {
    if (s.source != 'local' || s.excluded || used.contains(s.id)) continue;
    if (source != null && !source.contains(s.id)) continue;
    final artist = s.artist.trim().toLowerCase();
    if (blockedArtists.contains(artist)) continue;
    final genres = tags(s.genres);
    if (required.isNotEmpty && !genres.any(required.contains)) continue;
    if (genres.any(excluded.contains)) continue;
    final count = plays[s.id] ?? 0;
    if (recipe['historyOnly'] == true && count == 0) continue;
    final score =
        random.nextDouble() +
        (tags(s.moods).any(moods.contains) ? 3 : 0) +
        (genres.any(preferred.contains) ? 2 : 0) +
        (preferredArtists.contains(artist) ? 2 : 0) +
        (2 * familiarity - 1) * min(3, log(1 + count)) -
        (avoid.contains(s.id) ? 12 : 0);
    candidates.add((s, score));
  }
  candidates.sort((a, b) => b.$2.compareTo(a.$2));
  for (final (s, _) in candidates) {
    if (result.length >= limit) break;
    if (seconds > 0 && (s.seconds <= 0 || duration + s.seconds > seconds)) {
      continue;
    }
    if ((artists[s.artist.trim().toLowerCase()] ?? 0) >= perArtist) continue;
    include(s);
    result.add(s.id);
  }
  return result;
}
