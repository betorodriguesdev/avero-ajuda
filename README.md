# Avero Ajuda

Avero Ajuda is a **modified version of [RustDesk](https://github.com/rustdesk/rustdesk) 1.5.5**
(upstream commit `c8fcee54fa301850cbe22190e0c2dc38ba4f67bf`, with `hbb_common` at
`4aa4ed26519b15ede45ca3fa5b955c687b4cd3ae` copied into `libs/hbb_common`).
It was changed by Innova Flow on 2026-12-26 for Avero Audio's support team.
It is not RustDesk and is not made or endorsed by the RustDesk authors.

License: **GNU AGPL-3.0**, the same as RustDesk (see `LICENCE`). All original copyright
notices are kept. This repository is the complete corresponding source of what we distribute.

## What was changed (2026-12-26)
- `libs/base/src/avero.rs` (new): rules compiled in. Accept on screen every session, one-time
  8-digit code, no fixed password, no install, no service, no start with the computer, no file
  transfer, terminal, tunnel, camera, clipboard, recording or remote restart, idle disconnect after
  10 minutes, our own ID/relay server only, and a local access record (`acessos.jsonl`).
- `flutter/lib/avero/painel.dart` (new): the only window the user sees (chat with the support team,
  accept/decline card, end button). Text from the other side is shown as plain text.
- `src/common.rs`, `src/core_main.rs`, `src/server/connection.rs`, `flutter/lib/main.dart`,
  `flutter/lib/common.dart`, `flutter/lib/desktop/...`: wire the rules and the window; no software
  update offer and no reporting to an API/management server; blocked command-line options.
- `libs/hbb_common/src/webrtc.rs`: public STUN servers replaced by ours (`AVERO_STUN`).
- `build.py`: passes `AVERO_DART_DEFINES` to `flutter build`.
- Icons in `res/` and `flutter/windows/runner/resources/`.
- `.github/workflows`: only the bridge workflow and `avero.yml` (Windows portable .exe, macOS .app).

Build-time settings (no secrets): `AVERO_SERVER`, `AVERO_SERVER_KEY` (the server's *public* key),
`AVERO_STUN`, `AVERO_DART_DEFINES` (chat address).
- `flutter/lib/avero/painel.dart`: a one-time invite in the downloaded file name
  (`AveroAjuda_<invite>.exe`, `Avero Ajuda-<invite>.app`) fills the name and church and calls by itself.
  The screen is still only shown after the person clicks Accept.
