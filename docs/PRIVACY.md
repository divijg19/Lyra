# PRIVACY

Lyra stores playlists, imported events, preferences, tags and queued transfers
in the app's SQLite database. It relies on device storage protection. The live
database is not separately encrypted. Keep a device lock enabled.

Use only personal files you are permitted to process. Imports are parsed on
device. No audio is fetched or stored. Network calls occur during provider
operations. Manual matching sends search terms to the selected service.
Published playlists remain in that account after local deletion.

Spotify refresh credentials use platform secure storage. Google handles its
own sign-in session. Disconnect removes local provider data. To revoke grants,
use [Spotify Apps](https://www.spotify.com/account/apps/) or
[Google connections](https://myaccount.google.com/connections).

Cached provider tracks, transfer records and YouTube matches expire after 29 days. Cleanup runs at startup, on resume
and periodically while active. Loss of a referenced track also removes it from
local playlists and invalidates related transfers. Refresh before expiry.

Password-protected backups use AES-256-GCM and PBKDF2-HMAC-SHA256 with a random
salt. They include personal tracks, listening events and local playlists, excluding
provider copies and credentials. There is no password recovery. Exported CSV,
JSON and M3U files are plaintext. Erasing local data does not remove external files.
