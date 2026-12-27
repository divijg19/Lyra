import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'backup.dart';
import 'common.dart';
import 'database.dart';
import 'library.dart';
import 'playlist.dart';
import 'services.dart';
import 'transfers.dart';

void main() => runApp(const ProviderScope(child: Lyra()));

class Lyra extends ConsumerStatefulWidget {
  const Lyra({super.key});
  @override
  ConsumerState<Lyra> createState() => _LyraState();
}

class _LyraState extends ConsumerState<Lyra> {
  late final Library db = ref.read(database);
  late final AppLifecycleListener lifecycle;
  late final Timer cleanup;
  late final Future<void> startup;
  @override
  void initState() {
    super.initState();
    startup = db.purge();
    lifecycle = AppLifecycleListener(onResume: db.purge);
    cleanup = Timer.periodic(const Duration(hours: 1), (_) => db.purge());
  }

  @override
  void dispose() {
    lifecycle.dispose();
    cleanup.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(preferences).value?['theme'];
    ThemeData theme(Brightness brightness) {
      final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xff7761d9),
        brightness: brightness,
      );
      return ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surface,
        appBarTheme: AppBarThemeData(
          backgroundColor: scheme.surface,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: scheme.onSurface,
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
        inputDecorationTheme: InputDecorationThemeData(
          filled: true,
          fillColor: scheme.surfaceContainer,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Lyra',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == mode,
        orElse: () => ThemeMode.system,
      ),
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: FutureBuilder(
        future: startup,
        builder: (c, s) {
          if (s.hasError) {
            return const Scaffold(
              body: Center(
                child: Text(
                  'Could not open your library. Check device storage.',
                ),
              ),
            );
          }
          if (s.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return const Shell();
        },
      ),
    );
  }
}

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int tab = 0;
  bool importing = false;
  Future<void> add() async {
    if (importing) return;
    setState(() => importing = true);
    await guard(context, () => importMusic(context, ref));
    if (mounted) setState(() => importing = false);
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(database);
    final all = ref.watch(mixes).value ?? [];
    final librarySize = ref.watch(library).value?.length ?? 0;
    ref.watch(counts);
    final scheme = Theme.of(context).colorScheme;
    const titles = ['Lyra', 'Library', 'Create', 'Playlists', 'Settings'];
    const icons = [
      Icons.home_rounded,
      Icons.library_music_outlined,
      Icons.add_circle,
      Icons.queue_music,
      Icons.tune,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[tab]),
        actions: [
          if (tab == 0 || tab == 1)
            IconButton(
              tooltip: 'Add music',
              onPressed: importing ? null : add,
              icon: const Icon(Icons.add),
            ),
          if (tab == 3)
            IconButton(
              tooltip: 'New playlist',
              onPressed: () async {
                final name = await prompt(context, 'Playlist name');
                if (name == null) return;
                final id = await createMix(db, name, []);
                if (context.mounted) await push(context, Playlist(id));
              },
              icon: const Icon(Icons.add),
            ),
          IconButton(
            tooltip: 'Transfers',
            onPressed: () => push(context, const Transfers()),
            icon: const Icon(Icons.swap_vert_rounded),
          ),
        ],
        bottom: importing
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: SafeArea(
        child: IndexedStack(
          index: tab,
          children: [
            ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.graphic_eq_rounded,
                        size: 48,
                        color: scheme.onPrimaryContainer,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        librarySize == 0
                            ? 'Start with your music'
                            : 'What are you in the mood for?',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: scheme.onPrimaryContainer,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        librarySize == 0
                            ? 'Add a track or bring a playlist. No account needed.'
                            : '$librarySize tracks · ${all.length} playlists',
                        style: TextStyle(color: scheme.onPrimaryContainer),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: librarySize == 0
                            ? add
                            : () => setState(() => tab = 2),
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(
                          librarySize == 0 ? 'Add music' : 'Create a playlist',
                        ),
                      ),
                    ],
                  ),
                ),
                const Section('Quick mixes'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final mood in [
                      'Focus',
                      'Relaxed',
                      'Upbeat',
                      'Nostalgic',
                    ])
                      ActionChip(
                        label: Text(mood),
                        onPressed: () => push(
                          context,
                          Scaffold(
                            appBar: AppBar(title: Text(mood)),
                            body: Create(mood: mood),
                          ),
                        ),
                      ),
                  ],
                ),
                const Section('Bring your music'),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.file_download_outlined),
                  title: const Text('Import music or history'),
                  subtitle: const Text('Files, Spotify and YouTube'),
                  onTap: add,
                ),
                if (all.isNotEmpty) ...[
                  const Section('Recently edited'),
                  for (final m in all.take(4)) MixTile(m),
                ],
              ],
            ),
            const CollectionView(),
            const Create(),
            const PlaylistList(),
            const Settings(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        labelBehavior: MediaQuery.sizeOf(context).width < 400
            ? NavigationDestinationLabelBehavior.onlyShowSelected
            : NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (final (i, label) in ['Home', ...titles.skip(1)].indexed)
            NavigationDestination(
              icon: Icon(
                icons[i],
                size: i == 2 ? 34 : 24,
                color: i == 2 ? scheme.primary : null,
              ),
              label: label,
            ),
        ],
      ),
    );
  }
}

class MixTile extends StatelessWidget {
  final Mix mix;
  const MixTile(this.mix, {super.key});
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(
      child: Icon(mix.recipe == null ? Icons.queue_music : Icons.auto_awesome),
    ),
    title: Text(mix.name),
    subtitle: Text('${ids(mix.items).length} tracks'),
    onTap: () => push(context, Playlist(mix.id)),
    trailing: mix.recipe == null
        ? const Icon(Icons.chevron_right)
        : IconButton(
            tooltip: 'Reuse settings',
            onPressed: () => push(
              context,
              Scaffold(
                appBar: AppBar(title: Text(mix.name)),
                body: Create(preset: jsonDecode(mix.recipe!)),
              ),
            ),
            icon: const Icon(Icons.tune),
          ),
  );
}

class PlaylistList extends ConsumerStatefulWidget {
  const PlaylistList({super.key});
  @override
  ConsumerState<PlaylistList> createState() => _PlaylistListState();
}

class _PlaylistListState extends ConsumerState<PlaylistList> {
  String query = '';
  bool alphabetic = false;
  @override
  Widget build(BuildContext context) {
    final rows = (ref.watch(mixes).value ?? [])
        .where((m) => m.name.toLowerCase().contains(query))
        .toList();
    if (alphabetic) {
      rows.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => query = v.toLowerCase()),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Find playlists',
              suffixIcon: IconButton(
                tooltip: alphabetic ? 'Recent first' : 'Sort by name',
                onPressed: () => setState(() => alphabetic = !alphabetic),
                icon: Icon(alphabetic ? Icons.schedule : Icons.sort_by_alpha),
              ),
            ),
          ),
          Expanded(
            child: rows.isEmpty
                ? const Center(
                    child: Text('No playlists here yet. Use + to start.'),
                  )
                : ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (c, i) => MixTile(rows[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class Settings extends ConsumerStatefulWidget {
  const Settings({super.key});
  @override
  ConsumerState<Settings> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<Settings> {
  bool busy = false;
  void run(Future<void> Function() operation) async {
    if (busy) return;
    setState(() => busy = true);
    await guard(context, operation);
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(database);
    final auth = ref.watch(accounts);
    final prefs = ref.watch(preferences).value ?? {};
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      children: [
        if (busy) const LinearProgressIndicator(),
        const Section('Appearance'),
        Wrap(
          spacing: 8,
          children: [
            for (final m in ThemeMode.values)
              ChoiceChip(
                label: Text(m.name),
                selected: (prefs['theme'] ?? 'system') == m.name,
                onSelected: (_) => db.set('theme', m.name),
              ),
          ],
        ),
        const Section('Accounts'),
        for (final service in services)
          ListTile(
            title: Text(
              service == youtube ? 'YouTube / YouTube Music' : service,
            ),
            subtitle: Text(
              prefs.containsKey(service)
                  ? 'Connected · tap to check'
                  : 'Tap to connect',
            ),
            onTap: () => run(() async {
              final owner = await Catalog(service, auth).owner();
              await db.bindAccount(service, owner);
              if (context.mounted) notify(context, 'Connected to $service');
            }),
            trailing: IconButton(
              tooltip: 'Disconnect $service',
              icon: const Icon(Icons.link_off),
              onPressed: () => run(() async {
                if (!await confirm(
                  context,
                  'Disconnect $service?',
                  'Remove credentials, provider tracks and related transfers from this device?',
                )) {
                  return;
                }
                await auth.forget(service);
                await db.purge(service: service);
                await (db.delete(
                  db.preferences,
                )..where((p) => p.name.equals(service))).go();
              }),
            ),
          ),
        const Section('Local data'),
        const Text(
          'Backups contain personal tracks, listening events and playlists. Provider copies, connections and transfers are excluded. Keep your password safe.',
        ),
        ListTile(
          title: const Text('Encrypted backup'),
          leading: const Icon(Icons.lock_outline),
          onTap: () => run(() async {
            final password = await prompt(
              context,
              'Backup password',
              secret: true,
            );
            if (password != null) {
              await saveFile('lyra.lyra', await backup(db, password));
            }
          }),
        ),
        ListTile(
          title: const Text('Restore backup'),
          leading: const Icon(Icons.restore),
          onTap: () => run(() async {
            final file = await FilePicker.pickFile();
            if (file == null || !context.mounted) return;
            final password = await prompt(
              context,
              'Backup password',
              secret: true,
            );
            if (password == null || !context.mounted) return;
            if (await confirm(
              context,
              'Replace library?',
              'Replaces all local playlists, tracks, history and transfers.',
              action: 'Replace',
            )) {
              await restore(db, await file.readAsBytes(), password);
              if (context.mounted) notify(context, 'Library restored');
            }
          }),
        ),
        ListTile(
          title: const Text('Erase local data'),
          leading: const Icon(Icons.delete_forever_outlined),
          onTap: () => run(() async {
            if (!await confirm(
              context,
              'Erase Lyra data?',
              'All tracks, history, playlists, transfers and local accounts will be removed. This cannot be undone.',
              action: 'Erase',
            )) {
              return;
            }
            for (final service in services) {
              await auth.forget(service);
            }
            await db.clearAll();
          }),
        ),
        const AboutListTile(
          applicationName: 'Lyra',
          applicationVersion: '0.5.0',
          icon: Icon(Icons.info_outline),
        ),
      ],
    );
  }
}
