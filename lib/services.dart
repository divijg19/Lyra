import 'package:dio/dio.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'engine.dart';
import 'imports.dart';

const spotify = 'Spotify', youtube = 'YouTube';
const services = [spotify, youtube];
const _spotifyId = String.fromEnvironment('SPOTIFY_CLIENT_ID');
const _googleId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
const _redirect = 'com.divijg19.lyra:/oauth';
const _config = AuthorizationServiceConfiguration(
  authorizationEndpoint: 'https://accounts.spotify.com/authorize',
  tokenEndpoint: 'https://accounts.spotify.com/api/token',
);
const _storage = FlutterSecureStorage();
const _auth = FlutterAppAuth();
const _scope = ['https://www.googleapis.com/auth/youtube.force-ssl'];

class Accounts {
  Future<void>? _init;
  GoogleSignInAccount? _account;
  String? _access;
  DateTime? _expiry;

  Future<String> token(String service) async {
    if (service == youtube) {
      if (_googleId.isEmpty) {
        throw const FormatException(
          'Configure GOOGLE_SERVER_CLIENT_ID for YouTube.',
        );
      }
      final google = GoogleSignIn.instance;
      await (_init ??= google.initialize(serverClientId: _googleId));
      _account ??= await google.attemptLightweightAuthentication();
      final user = _account ??= await google.authenticate(scopeHint: _scope);
      final client = user.authorizationClient;
      final grant =
          await client.authorizationForScopes(_scope) ??
          await client.authorizeScopes(_scope);
      return grant.accessToken;
    }
    if (_spotifyId.isEmpty) {
      throw const FormatException('Configure SPOTIFY_CLIENT_ID for Spotify.');
    }
    if (_access != null &&
        _expiry?.isAfter(DateTime.now().add(const Duration(minutes: 1))) ==
            true) {
      return _access!;
    }
    final refresh = await _storage.read(key: 'spotify.refresh');
    final TokenResponse response = refresh == null
        ? await _auth.authorizeAndExchangeCode(
            AuthorizationTokenRequest(
              _spotifyId,
              _redirect,
              serviceConfiguration: _config,
              scopes: [
                'playlist-read-private',
                'playlist-modify-private',
                'user-library-read',
              ],
            ),
          )
        : await _auth.token(
            TokenRequest(
              _spotifyId,
              _redirect,
              refreshToken: refresh,
              serviceConfiguration: _config,
            ),
          );
    if (response.refreshToken != null) {
      await _storage.write(
        key: 'spotify.refresh',
        value: response.refreshToken,
      );
    }
    _expiry = response.accessTokenExpirationDateTime;
    return _access = response.accessToken!;
  }

  Future<void> invalidate(String service, String access) async {
    if (service == spotify) {
      _access = null;
    } else {
      await _account?.authorizationClient.clearAuthorizationToken(
        accessToken: access,
      );
    }
  }

  Future<void> forget(String service) async {
    if (service == spotify) {
      _access = null;
      await _storage.delete(key: 'spotify.refresh');
    } else if (_googleId.isNotEmpty) {
      await (_init ??= GoogleSignIn.instance.initialize(
        serverClientId: _googleId,
      ));
      _account = null;
      await GoogleSignIn.instance.signOut();
    }
  }
}

typedef Collection = ({String id, String name});

class Catalog {
  final String service;
  final Accounts accounts;
  final Dio http;
  Catalog(this.service, this.accounts, {Dio? client})
    : http =
          client ??
          Dio(
            BaseOptions(
              baseUrl: service == spotify
                  ? 'https://api.spotify.com/v1/'
                  : 'https://www.googleapis.com/youtube/v3/',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              followRedirects: false,
            ),
          );
  bool get isSpotify => service == spotify;

  Future<Json> request(
    String path, {
    Json? query,
    Json? body,
    int attempt = 0,
  }) async {
    final token = await accounts.token(service);
    try {
      final response = await http.request<Json>(
        path,
        queryParameters: query,
        data: body,
        options: Options(
          method: body == null ? 'GET' : 'POST',
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.data!;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await accounts.invalidate(service, token);
      }
      // Writes are reconciled against the remote playlist before a manual retry.
      final status = e.response?.statusCode;
      if (body == null && attempt < 2) {
        final delay = status == 429
            ? int.tryParse(e.response?.headers.value('retry-after') ?? '')
            : status == 401 && attempt == 0
            ? 0
            : [502, 503, 504].contains(status)
            ? 1 << attempt
            : null;
        if (delay != null && delay >= 0 && delay <= 10) {
          await Future<void>.delayed(Duration(seconds: delay));
          return request(path, query: query, attempt: attempt + 1);
        }
      }
      rethrow;
    }
  }

  Future<String> owner() async {
    if (isSpotify) return (await request('me'))['id'];
    final data = await request('channels', query: {'mine': true, 'part': 'id'});
    if ((data['items'] as List).isEmpty) {
      throw const FormatException('Create a YouTube channel first.');
    }
    return data['items'][0]['id'];
  }

  Stream<Json> pages(String path, Json query) async* {
    var offset = 0;
    String? next;
    while (true) {
      final page = await request(
        path,
        query: {
          ...query,
          if (isSpotify) ...{
            'limit': 50,
            'offset': offset,
          } else ...{
            'maxResults': 50,
            'pageToken': ?next,
          },
        },
      );
      final items = page['items'] as List;
      yield* Stream.fromIterable(items.whereType<Json>());
      if (isSpotify) {
        offset += items.length;
        if (items.isEmpty || page['next'] == null) break;
      } else {
        next = page['nextPageToken'];
        if (next == null) break;
      }
    }
  }

  Future<List<Collection>> playlists({bool privateOnly = false}) async {
    final list = <Collection>[];
    if (isSpotify && !privateOnly) list.add((id: 'saved', name: 'Liked Songs'));
    final user = isSpotify ? await owner() : null;
    await for (final p in pages(
      isSpotify ? 'me/playlists' : 'playlists',
      isSpotify ? {} : {'mine': true, 'part': 'snippet,status'},
    )) {
      if (isSpotify && p['owner']?['id'] != user) continue;
      if (privateOnly &&
          (isSpotify
              ? p['public'] != false
              : p['status']?['privacyStatus'] != 'private')) {
        continue;
      }
      list.add((
        id: p['id'] as String,
        name: (isSpotify ? p['name'] : p['snippet']['title']) as String,
      ));
    }
    return list;
  }

  Entry? entry(Json row) {
    if (isSpotify) {
      final item = row.containsKey('item')
          ? row['item']
          : row.containsKey('track')
          ? row['track']
          : row;
      if (item == null ||
          item['id'] == null ||
          item['type'] != 'track' ||
          item['is_local'] == true) {
        return null;
      }
      return Entry(
        item['name'],
        (item['artists'] as List).map((a) => a['name']).join(', '),
        seconds: (item['duration_ms'] ?? 0) ~/ 1000,
        spotify: item['id'],
        source: spotify,
      );
    }
    final s = row['snippet'];
    final id =
        s['resourceId']?['videoId'] ??
        (row['id'] is Map ? row['id']['videoId'] : null);
    if (id == null || ['Deleted video', 'Private video'].contains(s['title'])) {
      return null;
    }
    return Entry(
      s['title'],
      s['videoOwnerChannelTitle'] ?? s['channelTitle'] ?? '',
      youtube: id,
      source: youtube,
    );
  }

  Future<List<Entry?>> tracks(String id) => pages(
    isSpotify
        ? (id == 'saved'
              ? 'me/tracks'
              : 'playlists/${Uri.encodeComponent(id)}/items')
        : 'playlistItems',
    isSpotify ? {} : {'playlistId': id, 'part': 'snippet'},
  ).map(entry).toList();

  Future<List<Entry>> search(String query) async {
    final data = await request(
      'search',
      query: isSpotify
          ? {'q': query, 'type': 'track', 'limit': 6}
          : {
              'q': query,
              'type': 'video',
              'part': 'snippet',
              'maxResults': 6,
              'videoCategoryId': '10',
            },
    );
    final results =
        (isSpotify ? data['tracks']['items'] : data['items']) as List;
    return results.cast<Json>().map(entry).whereType<Entry>().toList();
  }

  Future<String> create(String title) async {
    final data = await request(
      isSpotify ? 'me/playlists' : 'playlists',
      query: isSpotify ? null : {'part': 'snippet,status'},
      body: isSpotify
          ? {'name': title, 'public': false}
          : {
              'snippet': {'title': title},
              'status': {'privacyStatus': 'private'},
            },
    );
    return data['id'];
  }

  Future<void> append(String id, List<String> ids) async {
    if (isSpotify) {
      await request(
        'playlists/${Uri.encodeComponent(id)}/items',
        body: {'uris': ids.map((v) => 'spotify:track:$v').toList()},
      );
    } else {
      await request(
        'playlistItems',
        query: {'part': 'snippet'},
        body: {
          'snippet': {
            'playlistId': id,
            'resourceId': {'kind': 'youtube#video', 'videoId': ids.single},
          },
        },
      );
    }
  }
}

String providerError(Object error) {
  if (error is FormatException) return error.message;
  if (error is DioException) {
    final wait = error.response?.headers.value('retry-after');
    return switch (error.response?.statusCode) {
      401 => 'Session expired. Retry or reconnect in Settings.',
      403 => 'Permission denied or daily quota reached.',
      429 =>
        wait == null
            ? 'Rate limited. Retry later.'
            : 'Rate limited. Retry after $wait seconds.',
      null => 'Connection failed. Check your network and retry.',
      final status => 'Service returned $status. Check access and retry.',
    };
  }
  return 'Could not complete this action. Check your account, file or connection.';
}

String playlistLink(String service, String id) => service == spotify
    ? 'https://open.spotify.com/playlist/$id'
    : 'https://music.youtube.com/playlist?list=$id';
