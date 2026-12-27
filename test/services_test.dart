import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyra/services.dart';

class _Accounts extends Accounts {
  @override
  Future<String> token(String service) async => 'test';
}

Catalog fixture(
  String service,
  List<Map<String, dynamic>> responses,
  List<RequestOptions> calls,
) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        calls.add(options);
        handler.resolve(
          Response(requestOptions: options, data: responses.removeAt(0)),
        );
      },
    ),
  );
  return Catalog(service, _Accounts(), client: dio);
}

void main() {
  test('Spotify paginates by offset, handles missing items and writes private playlists', () async {
    final calls = <RequestOptions>[];
    final api = fixture(spotify, [
      {
        'items': [
          {
            'item': {
              'id': 'a',
              'name': 'Track',
              'type': 'track',
              'artists': [
                {'name': 'Artist'},
              ],
            },
          },
        ],
        'next': 'ignored',
      },
      {
        'items': [
          {'item': null},
        ],
        'next': null,
      },
      {'id': 'new'},
      {'snapshot_id': 'snap'},
    ], calls);
    final rows = await api.tracks('id');
    expect(rows.first!.artist, 'Artist');
    expect(rows.last, isNull);
    expect(calls[1].queryParameters['offset'], 1);
    final id = await api.create('Test');
    await api.append(id, ['a', 'a']);
    expect(calls[2].path, 'me/playlists');
    expect(calls[2].data['public'], false);
    expect(calls.last.path, 'playlists/new/items');
    expect(calls.last.data['uris'], ['spotify:track:a', 'spotify:track:a']);
  });
  test('YouTube paginates by token, skips unavailable items and writes video references', () async {
    final calls = <RequestOptions>[];
    final api = fixture(youtube, [
      {
        'items': [
          {
            'snippet': {
              'title': 'Video',
              'resourceId': {'videoId': 'v'},
            },
          },
        ],
        'nextPageToken': 'next',
      },
      {
        'items': [
          {
            'id': 'private',
            'snippet': {'title': 'Private video'},
          },
        ],
      },
      {'id': 'new'},
      {'id': 'added'},
    ], calls);
    final rows = await api.tracks('id');
    expect(rows.first!.youtube, 'v');
    expect(rows.last, isNull);
    expect(calls[1].queryParameters['pageToken'], 'next');
    final id = await api.create('Test');
    await api.append(id, ['v']);
    expect(calls[2].data['status']['privacyStatus'], 'private');
    expect(calls.last.data['snippet']['resourceId']['videoId'], 'v');
  });
}
