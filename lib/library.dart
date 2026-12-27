import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'database.dart';
import 'engine.dart';
import 'imports.dart';
import 'playlist.dart';
import 'services.dart';
import 'transfers.dart';

Future<void> editTrack(BuildContext context, Library db, [Song? song]) async {
  var title = song?.title ?? '',
      artist = song?.artist ?? '',
      genres = song?.genres ?? '',
      moods = song?.moods ?? '';
  var seconds = song?.seconds ?? 0;
  var excluded = song?.excluded ?? false;
  final form = GlobalKey<FormState>();
  final saved = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => AlertDialog(
        title: Text(song == null ? 'New track' : 'Track preferences'),
        content: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (song == null) ...[
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Title'),
                    onChanged: (v) => title = v,
                    validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Artist'),
                    onChanged: (v) => artist = v,
                  ),
                ] else
                  Text(song.title),
                TextFormField(
                  initialValue: genres,
                  decoration: const InputDecoration(
                    labelText: 'Genres',
                    hintText: 'Jazz, Soul',
                  ),
                  onChanged: (v) => genres = v,
                ),
                TextFormField(
                  initialValue: moods,
                  decoration: const InputDecoration(
                    labelText: 'Moods',
                    hintText: 'Focus, Relaxed',
                  ),
                  onChanged: (v) => moods = v,
                ),
                TextFormField(
                  initialValue: '$seconds',
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Duration in seconds',
                  ),
                  validator: (v) => (int.tryParse(v!) ?? -1) < 0
                      ? 'Use zero if unknown'
                      : null,
                  onChanged: (v) => seconds = int.tryParse(v) ?? 0,
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Exclude from generation'),
                  value: excluded,
                  onChanged: (v) => setState(() => excluded = v!),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(c, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  if (saved != true) return;
  if (song == null) {
    final entry = Entry(
      title,
      artist,
      genres: genres,
      moods: moods,
      seconds: seconds,
    );
    await db.transaction(() async {
      final id = (await ingest(db, [entry])).single;
      if (excluded) {
        await (db.update(db.songs)..where((s) => s.id.equals(id))).write(
          const SongsCompanion(excluded: Value(true)),
        );
      }
    });
  } else {
    await db
        .update(db.songs)
        .replace(
          song.copyWith(
            genres: genres,
            moods: moods,
            seconds: seconds,
            excluded: excluded,
          ),
        );
  }
}

List<Entry> _decode((String, Uint8List) data) =>
    parseFile(data.$1, utf8.decode(data.$2));

Future<void> importMusic(BuildContext context, WidgetRef ref) async {
  final choice = await choose(context, 'Add music', [
    'New track',
    'Import file',
    ...services,
  ], (s) => s == youtube ? 'YouTube / YouTube Music' : s);
  if (choice == null || !context.mounted) return;
  final db = ref.read(database);
  if (choice == 'New track') {
    await editTrack(context, db);
    return;
  }
  if (services.contains(choice)) {
    notify(context, 'Opening $choice…');
    await guard(context, () => importService(context, ref, choice));
    return;
  }
  final file = await FilePicker.pickFile();
  if (file == null) return;
  final entries = await compute(_decode, (file.name, await file.readAsBytes()));
  if (!context.mounted) return;
  if (entries.isEmpty) {
    notify(context, 'No compatible tracks found.');
    return;
  }
  final history = entries.where((s) => s.timestamp != null).length;
  final accepted = await confirm(
    context,
    'Import ${entries.length} entries?',
    '${entries.take(3).map((s) => s.title).join('\n')}\n\n$history listening events. Only import files you may use for local playlist generation. Data stays on this device until you export it.',
    action: 'Import',
  );
  if (!accepted) return;
  final result = await ingest(
    db,
    entries,
    name: history > 0 ? null : file.name,
  );
  if (context.mounted) {
    notify(context, 'Imported ${result.toSet().length} tracks');
  }
}

class CollectionView extends ConsumerStatefulWidget {
  const CollectionView({super.key});
  @override
  ConsumerState<CollectionView> createState() => _CollectionViewState();
}

class _CollectionViewState extends ConsumerState<CollectionView> {
  String query = '', source = 'All';
  final selection = <int>{};
  Future<void> tagSelection() async {
    final db = ref.read(database);
    final selected = ref
        .read(library)
        .requireValue
        .values
        .where((s) => selection.contains(s.id) && s.source == 'local')
        .toList();
    if (selected.isEmpty) {
      notify(context, 'Select local tracks to edit their tags.');
      return;
    }
    final field = await choose(context, 'Tag ${selected.length} local tracks', [
      'Genres',
      'Moods',
    ], (s) => s);
    if (field == null || !mounted) return;
    final value = await prompt(context, 'Add ${field.toLowerCase()}');
    if (value == null) return;
    String merge(String old) => {...tags(old), ...tags(value)}.join(', ');
    await db.batch((b) {
      for (final song in selected) {
        b.update(
          db.songs,
          field == 'Genres'
              ? SongsCompanion(genres: Value(merge(song.genres)))
              : SongsCompanion(moods: Value(merge(song.moods))),
          where: (s) => s.id.equals(song.id),
        );
      }
    });
    if (mounted) setState(selection.clear);
  }

  void toggle(int id) => setState(() {
    if (!selection.add(id)) selection.remove(id);
  });
  @override
  Widget build(BuildContext context) {
    final db = ref.watch(database);
    final data = ref.watch(library).value ?? {};
    final history = ref.watch(counts).value ?? {};
    selection.retainAll(data.keys);
    final terms = query.trim().toLowerCase().split(RegExp(r'\s+'));
    final rows = data.values
        .where(
          (s) =>
              (source == 'All' ||
                  source == s.source ||
                  source == 'History' && history.containsKey(s.id)) &&
              terms.every(
                '${s.title} ${s.artist} ${s.genres} ${s.moods}'
                    .toLowerCase()
                    .contains,
              ),
        )
        .toList();
    rows.sort(
      (a, b) => source == 'History'
          ? history[b.id]!.compareTo(history[a.id]!)
          : a.title.compareTo(b.title),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Title, artist, genre or mood',
            ),
            onChanged: (v) => setState(() => query = v),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final s in ['All', 'local', 'History', ...services])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(s == 'local' ? 'Local' : s),
                      selected: source == s,
                      onSelected: (_) => setState(() => source = s),
                    ),
                  ),
              ],
            ),
          ),
          if (selection.isNotEmpty)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: () => setState(selection.clear),
                  child: const Text('Clear'),
                ),
                IconButton(
                  tooltip: 'Add tags',
                  onPressed: tagSelection,
                  icon: const Icon(Icons.label_outline),
                ),
                FilledButton(
                  onPressed: () async {
                    await appendTracks(context, ref, selection.toList());
                    if (mounted) setState(selection.clear);
                  },
                  child: Text('Add ${selection.length} to playlist'),
                ),
              ],
            ),
          Expanded(
            child: rows.isEmpty
                ? Center(
                    child: Text(
                      data.isEmpty
                          ? 'Add a track or import a file with +'
                          : 'No matching tracks',
                    ),
                  )
                : ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (c, i) {
                      final song = rows[i];
                      return TrackTile(
                        song,
                        leading: Checkbox(
                          value: selection.contains(song.id),
                          onChanged: (_) => toggle(song.id),
                        ),
                        onTap: () => toggle(song.id),
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) {
                            switch (v) {
                              case 'Edit tags':
                                editTrack(context, db, song);
                              case spotify:
                                openLink(
                                  context,
                                  'https://open.spotify.com/track/${song.spotify}',
                                );
                              case youtube:
                                openLink(
                                  context,
                                  'https://music.youtube.com/watch?v=${song.youtube}',
                                );
                              case 'Add to playlist':
                                appendTracks(context, ref, [song.id]);
                            }
                          },
                          itemBuilder: (_) => [
                            if (history.containsKey(song.id))
                              PopupMenuItem(
                                enabled: false,
                                child: Text('${history[song.id]} plays'),
                              ),
                            for (final v in [
                              'Add to playlist',
                              if (song.source == 'local') 'Edit tags',
                              if (song.spotify != null) spotify,
                              if (song.youtube != null) youtube,
                            ])
                              PopupMenuItem(value: v, child: Text(v)),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
