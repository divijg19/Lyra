import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'common.dart';
import 'database.dart';
import 'engine.dart';
import 'imports.dart';
import 'services.dart';
import 'transfers.dart';

Future<void> saveFile(String name, Uint8List bytes) async {
  await FilePicker.saveFile(fileName: name, bytes: bytes);
}

Future<int> createMix(
  Library db,
  String name,
  List<int> list, {
  Json? recipe,
}) => db
    .into(db.mixes)
    .insert(
      MixesCompanion.insert(
        name: name,
        items: jsonEncode(list),
        recipe: Value(recipe == null ? null : jsonEncode(recipe)),
      ),
    );

Future<void> appendTracks(
  BuildContext context,
  WidgetRef ref,
  List<int> selection,
) async {
  final db = ref.read(database);
  final all = ref.read(mixes).value ?? [];
  final index = await choose(context, 'Add to playlist', [
    -1,
    ...all.asMap().keys,
  ], (i) => i < 0 ? 'New playlist' : all[i].name);
  if (index == null || !context.mounted) return;
  if (index < 0) {
    final name = await prompt(context, 'Playlist name');
    if (name == null) return;
    await createMix(db, name, selection);
  } else {
    final mix = all[index];
    await db
        .update(db.mixes)
        .replace(
          mix.copyWith(
            items: jsonEncode([...ids(mix.items), ...selection]),
            updated: DateTime.now(),
          ),
        );
  }
  if (context.mounted) notify(context, 'Added ${selection.length} tracks');
}

class Playlist extends ConsumerWidget {
  final int id;
  const Playlist(this.id, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(database);
    final mix = ref.watch(mixes).value?.where((m) => m.id == id).firstOrNull;
    final songs = ref.watch(library).value;
    final plays = ref.watch(counts).value ?? {};
    if (mix == null || songs == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final list = ids(mix.items);
    final locks = ids(mix.locks).toSet();
    Future<void> save({String? name, Json? recipe}) async {
      locks.retainAll(list);
      await db
          .update(db.mixes)
          .replace(
            mix.copyWith(
              name: name,
              items: jsonEncode(list),
              locks: jsonEncode(locks.toList()),
              updated: DateTime.now(),
              recipe: recipe == null
                  ? const Value.absent()
                  : Value(jsonEncode(recipe)),
            ),
          );
    }

    Future<void> action(String value) async {
      switch (value) {
        case 'Rename':
          final name = await prompt(
            context,
            'Playlist name',
            initial: mix.name,
          );
          if (name != null) await save(name: name);
        case 'Duplicate':
          await createMix(
            db,
            '${mix.name} copy',
            list,
            recipe: mix.recipe == null ? null : jsonDecode(mix.recipe!),
          );
          if (context.mounted) notify(context, 'Playlist duplicated');
        case 'Merge':
          final other = ref
              .read(mixes)
              .requireValue
              .where((m) => m.id != id)
              .toList();
          if (other.isEmpty) {
            notify(context, 'Create another playlist first.');
            return;
          }
          final pick = await choose(
            context,
            'Append playlist',
            other,
            (m) => m.name,
          );
          if (pick == null) return;
          list.addAll(ids(pick.items));
          await save();
        case 'Remove duplicates':
          final seen = <int>{};
          list.retainWhere(seen.add);
          await save();
        case 'Delete':
          if (!await confirm(
            context,
            'Delete playlist?',
            'This removes the local copy only.',
            action: 'Delete',
          )) {
            return;
          }
          await db.delete(db.mixes).delete(mix);
          if (context.mounted) Navigator.pop(context);
        case 'Add track':
          if (songs.isEmpty) {
            notify(context, 'Add a track in Library first.');
            return;
          }
          final s = await choose(
            context,
            'Add track',
            songs.values.toList(),
            (s) => '${s.title} · ${s.artist}',
          );
          if (s == null) return;
          list.add(s.id);
          await save();
        case 'Regenerate':
          final recipe = jsonDecode(mix.recipe!) as Json;
          recipe['seed'] = DateTime.now().microsecondsSinceEpoch;
          final fresh = generate(
            songs.values,
            plays,
            recipe,
            locked: list.where(locks.contains).toList(),
            avoid: list.toSet(),
          );
          if (fresh.isEmpty) {
            notify(context, 'No eligible tracks.');
            return;
          }
          list
            ..clear()
            ..addAll(fresh);
          await save(recipe: recipe);
        case 'Export':
          final option = await choose(context, 'Export playlist', [
            ...services,
            'json',
            'csv',
            'm3u8',
          ], (s) => s == youtube ? 'YouTube / YouTube Music' : s);
          if (option == null || !context.mounted) return;
          if (services.contains(option)) {
            await db
                .into(db.jobs)
                .insert(
                  JobsCompanion.insert(
                    service: option,
                    name: mix.name,
                    items: mix.items,
                  ),
                );
            if (context.mounted) await push(context, const Transfers());
          } else {
            final rows = list.map((i) => songs[i]!).toList();
            final data = exportFile(rows, option);
            await saveFile('playlist.$option', utf8.encode(data));
          }
      }
    }

    final minutes =
        list.fold(0, (total, i) => total + (songs[i]?.seconds ?? 0)) ~/ 60;
    return Scaffold(
      appBar: AppBar(
        title: Text(mix.name),
        actions: [
          IconButton(
            tooltip: 'Add track',
            onPressed: () => action('Add track'),
            icon: const Icon(Icons.add),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => guard(context, () => action(v)),
            itemBuilder: (_) => [
              for (final v in [
                'Rename',
                'Duplicate',
                'Merge',
                'Remove duplicates',
                'Delete',
              ])
                PopupMenuItem(value: v, child: Text(v)),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            ListTile(
              title: Text(
                '${list.length} tracks${minutes > 0 ? ' · $minutes min known' : ''}',
              ),
              subtitle: Text(
                mix.recipe == null
                    ? 'Hold and drag to reorder'
                    : 'Lock favourites before regenerating',
              ),
              trailing: FilledButton.icon(
                onPressed: list.isEmpty
                    ? null
                    : () => guard(context, () => action('Export')),
                icon: const Icon(Icons.ios_share),
                label: const Text('Export'),
              ),
            ),
            if (mix.recipe != null)
              OutlinedButton.icon(
                onPressed: () => action('Regenerate'),
                icon: const Icon(Icons.shuffle),
                label: const Text('Regenerate unlocked'),
              ),
            Expanded(
              child: ReorderableListView.builder(
                itemCount: list.length,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                onReorderItem: (from, to) {
                  list.insert(to, list.removeAt(from));
                  save();
                },
                itemBuilder: (c, i) {
                  final s = songs[list[i]];
                  if (s == null) return SizedBox.shrink(key: ValueKey(i));
                  return TrackTile(
                    s,
                    key: ValueKey(i),
                    leading: mix.recipe == null
                        ? ReorderableDragStartListener(
                            index: i,
                            child: const Icon(Icons.drag_handle),
                          )
                        : IconButton(
                            tooltip: locks.contains(s.id) ? 'Unlock' : 'Lock',
                            icon: Icon(
                              locks.contains(s.id)
                                  ? Icons.lock
                                  : Icons.lock_open_outlined,
                            ),
                            onPressed: () {
                              if (!locks.add(s.id)) locks.remove(s.id);
                              save();
                            },
                          ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'Remove') {
                          list.removeAt(i);
                        } else {
                          final replacement = await choose(
                            context,
                            'Replace with',
                            songs.values.toList(),
                            (s) => '${s.title} · ${s.artist}',
                          );
                          if (replacement == null) return;
                          list[i] = replacement.id;
                        }
                        await save();
                      },
                      itemBuilder: (_) => [
                        for (final v in ['Replace', 'Remove'])
                          PopupMenuItem(value: v, child: Text(v)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Create extends ConsumerStatefulWidget {
  final String mood;
  final Json? preset;
  const Create({this.mood = '', this.preset, super.key});
  @override
  ConsumerState<Create> createState() => _CreateState();
}

class _CreateState extends ConsumerState<Create> {
  late final settings = <String, dynamic>{
    'mood': widget.mood,
    'artistLimit': 2,
    'count': 25,
    'minutes': 0,
    'historyOnly': false,
    'familiarity': 0.5,
    ...?widget.preset,
  };
  final form = GlobalKey<FormState>();
  String name = '';
  Future<void> buildMix() async {
    if (!form.currentState!.validate()) return;
    final db = ref.read(database);
    final songs = ref.read(library).requireValue;
    final plays = ref.read(counts).value ?? {};
    settings['seed'] = DateTime.now().microsecondsSinceEpoch;
    final result = generate(songs.values, plays, settings);
    if (result.isEmpty) {
      notify(context, 'No matches. Add local tracks or relax the filters.');
      return;
    }
    final mood = tags(settings['mood']);
    final warnings = [
      if (result.length < settings['count'])
        'Adjust required genres, duration or artist limits for more results.',
      if (mood.isNotEmpty &&
          !result.any((id) => tags(songs[id]!.moods).any(mood.contains)))
        'None of these tracks have the requested mood. Add mood tags in Library for a closer match.',
    ];
    if (warnings.isNotEmpty &&
        !await confirm(
          context,
          '${result.length} eligible tracks',
          warnings.join('\n\n'),
          action: 'Use these',
        )) {
      return;
    }
    final id = await createMix(
      db,
      name.trim().isEmpty
          ? (mood.isEmpty ? 'My mix' : '${settings['mood']} mix')
          : name.trim(),
      result,
      recipe: settings,
    );
    if (mounted) await push(context, Playlist(id));
  }

  @override
  Widget build(BuildContext context) {
    final available =
        ref
            .watch(library)
            .value
            ?.values
            .where((s) => s.source == 'local' && !s.excluded)
            .length ??
        0;
    final lists = ref.watch(mixes).value ?? [];
    return Form(
      key: form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$available local tracks · Provider copies are for manual playlists only.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Playlist name'),
              onChanged: (v) => name = v,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.queue_music),
              title: Text(settings['sourceName'] ?? 'All local tracks'),
              trailing: const Icon(Icons.expand_more),
              onTap: () async {
                final index = await choose(context, 'Choose source', [
                  -1,
                  ...lists.asMap().keys,
                ], (i) => i < 0 ? 'All local tracks' : lists[i].name);
                if (index == null || !mounted) return;
                setState(() {
                  if (index < 0) {
                    settings.remove('sourceIds');
                    settings.remove('sourceName');
                  } else {
                    settings['sourceIds'] = ids(lists[index].items);
                    settings['sourceName'] = lists[index].name;
                  }
                });
              },
            ),
            const Section('Mood & genres'),
            for (final (key, label) in [
              ('mood', 'Mood'),
              ('preferred', 'Preferred genres'),
              ('required', 'Require any of these genres'),
              ('excluded', 'Exclude genres'),
              ('artists', 'Preferred artists'),
              ('blockedArtists', 'Exclude artists'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  initialValue: settings[key],
                  decoration: InputDecoration(
                    labelText: label,
                    hintText: 'Comma-separated tags',
                  ),
                  onChanged: (v) => settings[key] = v,
                ),
              ),
            const Section('Listening history'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Only previously played tracks'),
              value: settings['historyOnly'],
              onChanged: (v) => setState(() => settings['historyOnly'] = v),
            ),
            const Row(
              children: [
                Expanded(child: Text('Less played')),
                Expanded(child: Text('Familiar', textAlign: TextAlign.end)),
              ],
            ),
            Slider(
              value: settings['familiarity'],
              onChanged: (v) => setState(() => settings['familiarity'] = v),
            ),
            const Section('Limits'),
            for (final (key, label) in [
              ('count', 'Tracks'),
              ('artistLimit', 'Tracks per artist'),
              ('minutes', 'Maximum minutes (0 = no limit)'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: TextFormField(
                  initialValue: '${settings[key]}',
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: label),
                  onChanged: (v) => settings[key] = int.tryParse(v),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    return n == null ||
                            n < (key == 'minutes' ? 0 : 1) ||
                            n > 10000
                        ? 'Enter a valid limit'
                        : null;
                  },
                ),
              ),
            const Text('A duration limit skips tracks with unknown lengths.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => guard(context, buildMix),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generate playlist'),
            ),
          ],
        ),
      ),
    );
  }
}
