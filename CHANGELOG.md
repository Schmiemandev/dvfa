# Changelog

All notable changes to DVFA are documented in this file.

## [1.2.1] - 2026-12-28

### Added
- **Transfer** button on the Dashboard. The transfer screen could only be opened through the deep link from Challenge 5, but the Challenge 8 write-up told players to make a transfer.
- [MASWE mapping](solutions/MASWE.md) for all challenges.
- Widget tests for logging out and for the Transfer button.

### Fixed
- Logging out from the Dashboard left a black screen. It now returns to the login screen. Thanks to saulvh for reporting it.
- `docs/SETUP.md` and Challenge 12 now say that apktool 2.7.0 can't rebuild the APK.

## [1.2.0] - 2026-12-02

### Added
- **Challenge 13: Broken Object Level Authorization (IDOR)** (M3 / MASVS-AUTH). Read the CEO's transactions through an API endpoint that checks the token but not who owns the account. The login endpoint also has no rate limiting.
- **Challenge 14: Forged Session Token** (M1 / MASVS-CRYPTO). Pull the JWT signing key out of the app and sign an admin token to reach the customer list.
- **Challenge 15: Dart Reverse Engineering** (M7 / MASVS-RESILIENCE). Recover the Premium activation algorithm from the compiled Dart code with blutter and write a keygen. The code isn't stored in the app, so `strings` doesn't help.
- New *History*, *Premium* and admin-only *Bank Admin* screens.
- The mock backend now has token-based login (`POST /v1/auth/login`), per-account transactions and an admin endpoint. `/v1/balance` for Challenge 3 is unchanged.

### Changed
- The app starts an API session in the background after login. Challenge 1's local PIN check is unchanged.

## [1.1.0] - 2026-12-02

### Added
- **Challenge 11: Biometric Authentication Bypass** (M3 / MASVS-AUTH). Reveal the card details in the new *Card Vault* by hooking the event-based `local_auth` check with Frida.
- **Challenge 12: Device Integrity Check Bypass** (M7 / MASVS-RESILIENCE). Defeat the native root, emulator and USB-debugging checks behind the new *Crypto Wallet*, exposed to Dart through a platform channel. Can be solved without root.
- MASVS v2 column in the challenge table.
- "Live balance" indicator on the Dashboard showing whether the mock backend is reachable.
- `DVFA_API_BASE` build option (`--dart-define`) to point the app at a different backend.
- `CHANGELOG.md`.
- README banner and badges. Setup instructions moved to `docs/SETUP.md`.
- Setup guide covers getting root on an emulator and running Frida without root.

### Changed
- Challenge mappings updated to the **OWASP Mobile Top 10 (2024)**. Challenges 5, 9 and 10 were labelled with outdated or mismatched categories.
- Challenge 5 renamed from "Improper Platform Usage" (a 2016 category) to **Insecure Deep Link Handling**.
- Challenge 3 now talks to the backend at `http://127.0.0.1:5000`, reachable from any device or emulator via `adb reverse`. The write-up covers interception both with and without reFlutter.
- Solutions split into one file per challenge under `solutions/`, each with two hints. Corrected mitigation examples: real certificate pinning (Challenge 3), AES-GCM (Challenge 7), `debugPrint` behaviour in release builds (Challenge 8), and `FLAG_SECURE` without an unmaintained package (Challenge 10).
- Upgraded `app_links` to 7.x and `local_auth` to 3.x.
- App name shown as "DVFA" on Android and iOS (was "dvfa" / "Dvfa").
- Mock backend: Flask pinned, debug mode disabled, port bound to localhost only.

### Fixed
- Release APK was missing the `INTERNET` permission, so Challenge 3's request never left the device.
- Challenge 3's backend hostname (`api.dvfa.local`) did not resolve on devices or emulators.
- iOS: added the `dvfa://` URL scheme so Challenge 5 works on iOS.
- Flutter's built-in deep-link router is disabled so only `app_links` handles `dvfa://` links.

### Removed
- Unused dependencies: `sqflite_common_ffi`, `sqlite3_flutter_libs` (end-of-life) and `cupertino_icons`.

## [1.0.0] - 2026-03-22

### Added
- Initial public release with 10 challenges mapped to the OWASP Mobile Top 10.
