import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show compute;

import 'database.dart';
import 'engine.dart';

final _cipher = AesGcm.with256bits();
Future<SecretKey> _key(String password, List<int> salt) => Pbkdf2(
  macAlgorithm: Hmac.sha256(),
  iterations: 600000,
  bits: 256,
).deriveKeyFromPassword(password: password, nonce: salt);

/// Only back up personal records. Provider credentials, caches and jobs stay
/// on this installation.
Future<Uint8List> backup(Library db, String password) async {
  final data = await db.transaction(() async {
    final songs = await (db.select(
      db.songs,
    )..where((s) => s.source.equals('local'))).get();
    final local = songs.map((s) => s.id).toSet();
    String filter(String list) =>
        jsonEncode(ids(list).where(local.contains).toList());
    return jsonEncode({
      'songs': [
        for (final s in songs)
          s
              .copyWith(spotify: const Value(null), youtube: const Value(null))
              .toJson(),
      ],
      'plays': [
        for (final p in await db.select(db.plays).get())
          if (local.contains(p.song)) p.toJson(),
      ],
      'mixes': [
        for (final m in await db.select(db.mixes).get())
          m.copyWith(items: filter(m.items), locks: filter(m.locks)).toJson(),
      ],
    });
  });
  return compute(_encrypt, (data, password));
}

Future<Uint8List> _encrypt((String, String) input) async {
  final (data, password) = input;
  final random = Random.secure();
  final salt = List.generate(16, (_) => random.nextInt(256));
  final box = await _cipher.encrypt(
    utf8.encode(data),
    secretKey: await _key(password, salt),
  );
  return Uint8List.fromList([
    ...utf8.encode('Lyra1'),
    ...salt,
    ...box.concatenation(),
  ]);
}

Future<void> restore(Library db, Uint8List bytes, String password) async {
  if (bytes.length < 49 ||
      ascii.decode(bytes.take(5).toList(), allowInvalid: true) != 'Lyra1') {
    throw const FormatException('Choose a Lyra backup.');
  }
  final data = await compute(_decrypt, (bytes, password));
  final songs = (data['songs'] as List)
      .cast<Json>()
      .map(Song.fromJson)
      .toList();
  final available = songs.map((s) => s.id).toSet();
  final mixes = (data['mixes'] as List).cast<Json>().map(Mix.fromJson).toList();
  for (final m in mixes) {
    if (!ids(m.items).every(available.contains) ||
        !ids(m.locks).every(available.contains)) {
      throw const FormatException('Incomplete playlist in backup.');
    }
  }
  await db.transaction(() async {
    await db.delete(db.jobs).go();
    await db.delete(db.mixes).go();
    await db.delete(db.songs).go();
    await db.batch((b) {
      b.insertAll(db.songs, songs);
      b.insertAll(
        db.plays,
        (data['plays'] as List).cast<Json>().map(Play.fromJson),
      );
      b.insertAll(db.mixes, mixes);
    });
  });
}

Future<Json> _decrypt((Uint8List, String) input) async {
  final (bytes, password) = input;
  final box = SecretBox.fromConcatenation(
    bytes.sublist(21),
    nonceLength: 12,
    macLength: 16,
  );
  final content = await _cipher.decrypt(
    box,
    secretKey: await _key(password, bytes.sublist(5, 21)),
  );
  return jsonDecode(utf8.decode(content)) as Json;
}
