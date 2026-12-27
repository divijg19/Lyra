import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'common.dart';
import 'database.dart';
import 'imports.dart';
import 'services.dart';

Future<void> importService(
  BuildContext context,
  WidgetRef ref,
  String service,
) async {
  final db = ref.read(database);
  final api = Catalog(service, ref.read(accounts));
  await db.bindAccount(service, await api.owner());
  final lists = await api.playlists();
  if (!context.mounted) return;
  if (lists.isEmpty) {
    notify(context, 'No accessible playlists.');
    return;
  }
  final selection = await choose(
    context,
    'Import from $service',
    lists,
    (v) => v.name,
  );
  if (selection == null) return;
  final rows = await api.tracks(selection.id);
  final found = rows.whereType<Entry>().toList();
  if (!context.mounted) return;
  if (found.isEmpty) {
    notify(context, 'No available tracks.');
    return;
  }
  if (!await confirm(
    context,
    selection.name,
    '${found.length} tracks · ${rows.length - found.length} unavailable\n\n'
    'For browsing and transfer. Provider copies expire in 29 days, including references in playlists. Refresh by importing again before expiry.',
    action: 'Import',
  )) {
    return;
  }
  await ingest(db, found, name: selection.name);
  if (context.mounted) notify(context, 'Imported ${selection.name}');
}

String? remoteId(Song s, String service) =>
    service == spotify ? s.spotify : s.youtube;

/// A timeout may mean a successful write. Re-read and verify the entire
/// remote prefix before resuming, including duplicate items.
int resumeAt(List<String> intended, List<String?> actual, int checkpoint) {
  if (actual.length < checkpoint ||
      actual.length > intended.length ||
      actual.indexed.any((pair) => intended[pair.$1] != pair.$2)) {
    throw const FormatException(
      'Destination changed. Review it before starting a new transfer.',
    );
  }
  return actual.length;
}

Future<void> publish(
  Library db,
  Catalog api,
  Job job,
  List<String> target, {
  bool Function()? paused,
}) async {
  final user = await api.owner();
  await db.bindAccount(job.service, user);
  if (job.owner != null && user != job.owner) {
    throw const FormatException('Reconnect the original account.');
  }
  var current = job.copyWith(owner: Value(user));
  Future<void> save(String state) async {
    current = current.copyWith(status: state);
    if (!await db.update(db.jobs).replace(current)) {
      throw const FormatException('Transfer cancelled.');
    }
  }

  var at = 0;
  if (current.remote == null) {
    if (current.status == 'Creating') {
      throw const FormatException(
        'Check the destination for an existing playlist first.',
      );
    }
    await save('Creating');
    final remote = await api.create(job.name);
    current = current.copyWith(remote: Value(remote));
    await save('Publishing');
  } else {
    final rows = await api.tracks(current.remote!);
    final baseline = (jsonDecode(job.baseline) as List).cast<String>();
    at =
        resumeAt(
          [...baseline, ...target],
          [for (final e in rows) api.isSpotify ? e?.spotify : e?.youtube],
          current.progress + baseline.length,
        ) -
        baseline.length;
  }
  while (at < target.length) {
    if (paused?.call() == true) {
      await save('Paused');
      return;
    }
    final end = min(at + (api.isSpotify ? 100 : 1), target.length);
    await api.append(current.remote!, target.sublist(at, end));
    at = end;
    current = current.copyWith(progress: at);
    await save('Publishing');
  }
  current = current.copyWith(progress: at);
  await save('Complete');
}

class Transfers extends ConsumerStatefulWidget {
  const Transfers({super.key});
  @override
  ConsumerState<Transfers> createState() => _TransfersState();
}

class _TransfersState extends ConsumerState<Transfers> {
  int? busy;
  bool paused = false;
  Future<void> run(Job job) async {
    final api = Catalog(job.service, ref.read(accounts));
    final db = ref.read(database);
    final owner = await api.owner();
    await db.bindAccount(job.service, owner);
    if (!mounted) return;
    final songs = ref.read(library).requireValue;
    final list = ids(job.items);
    final unresolved = list
        .toSet()
        .where((id) => remoteId(songs[id]!, job.service) == null)
        .length;
    if (unresolved > 0 &&
        !await confirm(
          context,
          'Review $unresolved matches?',
          'Send titles and artists to ${job.service} to search for each missing track. You choose the recording.',
          action: 'Search',
        )) {
      return;
    }
    final chosen = <int, String>{};
    final skipped = <int>{};
    for (final id in list.toSet()) {
      final song = songs[id]!;
      var match = remoteId(song, job.service);
      if (match == null && job.remote != null) {
        throw const FormatException('Match missing. Start a new transfer.');
      }
      var query = '${song.title} ${song.artist}'.trim();
      while (match == null) {
        final options = await api.search(query);
        if (!mounted || paused) return;
        final index = await choose(
          context,
          'Match ${song.title}',
          [...options.asMap().keys, -1, -2],
          (i) => i == -1
              ? 'Change search'
              : i == -2
              ? 'Skip this track'
              : '${options[i].title} · ${options[i].artist}',
        );
        if (index == null) return;
        if (index == -2) {
          skipped.add(id);
          break;
        }
        if (index == -1) {
          if (!mounted) return;
          final next = await prompt(
            context,
            'Search ${job.service}',
            initial: query,
          );
          if (next == null) return;
          query = next;
          continue;
        }
        match = api.isSpotify ? options[index].spotify : options[index].youtube;
        await (db.update(db.songs)..where((s) => s.id.equals(id))).write(
          api.isSpotify
              ? SongsCompanion(spotify: Value(match))
              : SongsCompanion(
                  youtube: Value(match),
                  matchExpiry: Value(
                    DateTime.now().add(const Duration(days: 29)),
                  ),
                ),
        );
      }
      if (match != null) chosen[id] = match;
    }
    final included = list.where((id) => !skipped.contains(id)).toList();
    if (!mounted) return;
    if (included.isEmpty) {
      notify(context, 'No tracks selected.');
      return;
    }
    if (job.status == 'Creating') {
      if (!await confirm(
        context,
        'Check ${job.service}',
        'A previous request may have created an empty playlist. Check your account and remove any empty copy before retrying.',
        action: 'I checked',
      )) {
        return;
      }
    }
    var destination = job.remote;
    var baseline = job.baseline;
    var label = 'Resume transfer?';
    if (destination == null) {
      if (!mounted) return;
      final mode = await choose(context, 'Destination', [
        'New private playlist',
        'Append to a private playlist',
      ], (v) => v);
      if (mode == null) return;
      label = 'Create private playlist?';
      if (mode.startsWith('Append')) {
        final lists = await api.playlists(privateOnly: true);
        if (!mounted) return;
        if (lists.isEmpty) {
          notify(context, 'No private playlists available.');
          return;
        }
        final pick = await choose(context, 'Append to', lists, (p) => p.name);
        if (pick == null) return;
        final rows = await api.tracks(pick.id);
        final prefix = [
          for (final row in rows) api.isSpotify ? row?.spotify : row?.youtube,
        ];
        if (prefix.contains(null)) {
          throw const FormatException(
            'Cannot verify unavailable items. Choose another destination.',
          );
        }
        destination = pick.id;
        baseline = jsonEncode(prefix);
        label = 'Append to ${pick.name}?';
      }
    }
    if (!mounted ||
        !await confirm(
          context,
          label,
          '${job.name} · ${included.length} tracks · ${list.length - included.length} skipped\n${job.service}'
          '${api.isSpotify ? '' : '\nOnly eligible music videos appear in YouTube Music.'}',
          action: 'Publish',
        )) {
      return;
    }
    final next = job.copyWith(
      items: jsonEncode(included),
      status: 'Ready',
      owner: Value(owner),
      remote: Value(destination),
      baseline: baseline,
    );
    if (!await db.update(db.jobs).replace(next)) {
      throw const FormatException('Transfer expired.');
    }
    if (paused) return;
    await publish(
      db,
      api,
      next,
      included.map((id) => chosen[id]!).toList(),
      paused: () => paused,
    );
    if (mounted && !paused) notify(context, 'Playlist published');
  }

  @override
  Widget build(BuildContext context) {
    final queue = ref.watch(jobs).value?.reversed.toList() ?? [];
    return PopScope(
      canPop: busy == null,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Transfers'),
          actions: [
            if (busy != null)
              IconButton(
                tooltip: 'Pause after current request',
                icon: const Icon(Icons.pause),
                onPressed: paused ? null : () => setState(() => paused = true),
              ),
          ],
        ),
        body: queue.isEmpty
            ? const Center(child: Text('Export a playlist to start.'))
            : ListView.builder(
                itemCount: queue.length,
                itemBuilder: (c, i) {
                  final j = queue[i];
                  final done = j.status == 'Complete';
                  return ListTile(
                    title: Text(j.name),
                    subtitle: Text(
                      '${j.service} · ${j.status} · ${j.progress}/${ids(j.items).length}',
                    ),
                    leading: busy == j.id
                        ? const CircularProgressIndicator()
                        : Icon(
                            done
                                ? Icons.open_in_new
                                : Icons.cloud_upload_outlined,
                          ),
                    onTap: busy != null
                        ? null
                        : () async {
                            if (done) {
                              await openLink(
                                context,
                                playlistLink(j.service, j.remote!),
                              );
                              return;
                            }
                            setState(() {
                              busy = j.id;
                              paused = false;
                            });
                            await guard(context, () => run(j));
                            if (mounted) setState(() => busy = null);
                          },
                    trailing: IconButton(
                      tooltip: 'Remove transfer',
                      icon: const Icon(Icons.close),
                      onPressed: busy != null
                          ? null
                          : () async {
                              final db = ref.read(database);
                              if (await confirm(
                                context,
                                'Remove transfer?',
                                'Any published tracks stay on ${j.service}.',
                              )) {
                                await db.delete(db.jobs).delete(j);
                              }
                            },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
