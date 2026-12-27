# ARCHITECTURE

Flutter renders Material screens from Riverpod streams backed by Drift and SQLite.
The UI can start without a provider session. The schema starts at version 1.

| Module | Responsibility |
| --- | --- |
| `database.dart` | Tracks, events, mixes, transfers, preferences and expiry |
| `imports.dart` | File parsing, identity resolution and transactional ingestion |
| `engine.dart` | Seeded selection using local tags, limits and listening counts |
| `services.dart` | Native OAuth and provider requests through Dio |
| `transfers.dart` | Interactive resolution, checkpoints and remote reconciliation |
| `backup.dart` | Authenticated portable backup and transactional restore |
| `common.dart` | Shared state, dialogs and navigation |
| `main.dart`, `library.dart`, `playlist.dart` | Screens and user actions |

Playlists store ordered arrays of local IDs to preserve duplicates. A transfer
captures its own order. Each confirmed batch advances a durable checkpoint.
Retries compare the actual destination prefix with the intended sequence
before adding more items. Generation never requires provider access.
