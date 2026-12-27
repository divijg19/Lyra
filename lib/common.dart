import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'database.dart';
import 'services.dart';

final database = Provider((ref) {
  final db = Library();
  ref.onDispose(db.close);
  return db;
});
final accounts = Provider((ref) => Accounts());
final preferences = StreamProvider((ref) {
  final db = ref.watch(database);
  return db
      .select(db.preferences)
      .watch()
      .map((rows) => {for (final row in rows) row.name: row.value});
});
final library = StreamProvider((ref) {
  final db = ref.watch(database);
  return db
      .select(db.songs)
      .watch()
      .map((rows) => {for (final s in rows) s.id: s});
});
final mixes = StreamProvider((ref) => ref.watch(database).watchMixes());
final counts = StreamProvider((ref) => ref.watch(database).watchCounts());
final jobs = StreamProvider((ref) {
  final db = ref.watch(database);
  return db.select(db.jobs).watch();
});

void notify(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<T?> guard<T>(BuildContext context, Future<T> Function() action) async {
  try {
    return await action();
  } catch (e) {
    notify(context, providerError(e));
    return null;
  }
}

Future<void> openLink(BuildContext context, String url) async {
  await guard(context, () async {
    if (!await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    )) {
      throw const FormatException('Could not open link.');
    }
  });
}

Future<T?> push<T>(BuildContext context, Widget child) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => child));

Future<bool> confirm(
  BuildContext context,
  String title,
  String body, {
  String action = 'Continue',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

Future<String?> prompt(
  BuildContext context,
  String label, {
  String initial = '',
  bool secret = false,
}) async {
  var text = initial;
  return showDialog<String>(
    context: context,
    builder: (c) {
      void submit() {
        if (text.trim().isNotEmpty && (!secret || text.length >= 10)) {
          Navigator.pop(c, secret ? text : text.trim());
        }
      }

      return AlertDialog(
        title: Text(label),
        content: TextFormField(
          initialValue: initial,
          autofocus: true,
          obscureText: secret,
          decoration: InputDecoration(
            helperText: secret ? 'At least 10 characters' : null,
          ),
          onChanged: (v) => text = v,
          onFieldSubmitted: (_) => submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed: submit, child: const Text('Continue')),
        ],
      );
    },
  );
}

Future<T?> choose<T>(
  BuildContext context,
  String title,
  List<T> values,
  String Function(T) label,
) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  showDragHandle: true,
  builder: (c) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(title, style: Theme.of(c).textTheme.titleLarge),
      Flexible(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: values.length,
          itemBuilder: (_, i) => ListTile(
            title: Text(label(values[i])),
            onTap: () => Navigator.pop(c, values[i]),
          ),
        ),
      ),
    ],
  ),
);

class Section extends StatelessWidget {
  final String title;
  const Section(this.title, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    ),
  );
}

class TrackTile extends StatelessWidget {
  final Song song;
  final VoidCallback? onTap;
  final Widget? trailing, leading;
  const TrackTile(
    this.song, {
    this.onTap,
    this.trailing,
    this.leading,
    super.key,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading:
        leading ??
        CircleAvatar(
          child: Icon(
            song.source == youtube
                ? Icons.ondemand_video
                : Icons.music_note_rounded,
          ),
        ),
    title: Text(song.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      [
        song.artist,
        song.source,
        song.genres,
        song.moods,
      ].where((v) => v.isNotEmpty).join(' · '),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: trailing,
    onTap: onTap,
  );
}
