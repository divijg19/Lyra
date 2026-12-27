# INTEGRATIONS

Local features work without OAuth configuration. For provider development,
pass the public client IDs at build time:

```sh
flutter run --dart-define=SPOTIFY_CLIENT_ID=... --dart-define=GOOGLE_SERVER_CLIENT_ID=...
```

Never package a client secret, refresh token or signing key.

## SPOTIFY

Register `com.divijg19.lyra:/oauth` as the exact redirect URI and enable Web
API access. Add development users in the dashboard as required. AppAuth uses
authorization code with PKCE. Scopes cover private playlist reads and writes
and saved tracks. Import supports owned playlists and Liked Songs. Local files,
episodes and unavailable results are skipped.

Check [access modes](https://developer.spotify.com/documentation/web-api/concepts/quota-modes)
and [policy](https://developer.spotify.com/policy) before distribution. Developer
access alone does not establish public availability.

## YOUTUBE

Enable YouTube Data API v3 and configure the Google consent screen and test users.
Create an Android client for `com.divijg19.lyra` and the signing SHA-1. Use the
same project's **web** OAuth client ID for `GOOGLE_SERVER_CLIENT_ID`.
On iOS register the bundle ID, set `GIDClientID` and add the reversed iOS client
ID as another URL scheme in `ios/Runner/Info.plist`.

The Google sign-in plugin requests `youtube.force-ssl` for playlist management.
A YouTube channel is required. Search and inserts consume quota. There is no
dedicated YouTube Music API or watch-history sync. Only eligible music videos
appear on [YouTube Music](https://support.google.com/youtubemusic/answer/7205933).
Review [developer policies](https://developers.google.com/youtube/terms/developer-policies)
and Google verification requirements before distribution.

## TRANSFERS

Export queues a snapshot. Tap the job online, review missing matches and confirm
publication. Choose a new private playlist or append to an existing private
playlist. Matching sends a title and artist to the destination. Choose a
recording, refine the query or skip the track. The destination is private.
Retry interrupted jobs manually. If a create response was lost, inspect the
destination for an empty playlist first. An unexpected remote edit stops retry.
Removing a job never deletes a remote playlist.
