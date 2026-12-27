# PLAYLISTS

## IMPORT

Choose **Add music → Import file**. Use uncompressed UTF-8 files:

- Spotify streaming history or extended streaming history JSON arrays.
- Google Takeout YouTube watch history in JSON format. Review your export first:
  watch history can include non-music videos.
- Lyra JSON arrays or CSV with the following header and example row:

```csv
title,artist,genres,moods,seconds
First Light,Example,"Jazz, Soul",Focus,215
```

- M3U or M3U8 with `#EXTINF:215,Example - First Light` and a location on the next
  line. Export uses provider links where known and Lyra identifiers otherwise.
  These files contain references, not playable audio.

Local tracks use the trimmed, case-insensitive title and artist as identity.
Versions with identical names may combine. Repeated plays at the same timestamp
are counted once. Imports containing listening events populate the library;
other imports also create an ordered playlist.

## GENERATION

Use comma-separated tags. Select several local tracks and tap the label icon
to tag them together. Choose a playlist to limit the candidate set to a snapshot
of its local tracks. Preferred artists increase rank; excluded artists are skipped.
A required genre must match at least one of the
listed tags. Exclusions win. Missing duration disqualifies a track when there is
a time limit. Mood and preferred genre matches improve rank. Familiarity adjusts
the influence of play counts. The generator caps repeat artists, varies ties
with a seed and reports shortfalls. Manually locked tracks take priority during
regeneration. Use the tune button on a generated playlist to reuse its settings.
