<p align="center">
  <img src="docs/assets/banner.svg" alt="DVFA - Damn Vulnerable Flutter App" width="100%">
</p>

<p align="center">
  <a href="https://github.com/Schmiemandev/dvfa/releases/latest"><img src="https://img.shields.io/github/v/release/Schmiemandev/dvfa?style=flat-square&color=415A77" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Schmiemandev/dvfa?style=flat-square&color=415A77" alt="MIT license"></a>
  <img src="https://img.shields.io/badge/Flutter-3.41-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.41">
  <img src="https://img.shields.io/badge/OWASP-Mobile%20Top%2010%202024-0D1B2A?style=flat-square" alt="OWASP Mobile Top 10 2024">
  <img src="https://img.shields.io/badge/MASVS-v2-0D1B2A?style=flat-square" alt="MASVS v2">
</p>

<p align="center">
  A deliberately vulnerable banking app for learning Flutter security testing.
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="#challenges">Challenges</a> ·
  <a href="solutions/README.md">Solutions</a> ·
  <a href="docs/SETUP.md">Setup</a> ·
  <a href="CHANGELOG.md">Changelog</a>
</p>

> [!WARNING]
> DVFA is insecure on purpose. Only install it on test devices you control, and don't copy its code into real apps.

## Quick start

1. Download `app-release.apk` from the [latest release](https://github.com/Schmiemandev/dvfa/releases/latest) and install it with `adb install app-release.apk`.
2. Log in with account `88888888`. The PIN is yours to find (Challenge 1).
3. Pick a challenge below. Go black-box with only the APK, or read the source in `lib/` for white-box testing.

Challenges 3, 13 and 14 need a small mock backend, and some challenges need root or Frida. See [docs/SETUP.md](docs/SETUP.md).

## Challenges

Click a challenge for its objective and hints. Everything past the objective is collapsed, so you only see what you open.

| ID | Challenge | OWASP Mobile Top 10 (2024) | MASVS | Difficulty |
|:---|:---|:---|:---|:---|
| 1 | [Insecure Authentication](solutions/01-insecure-authentication.md) | M3: Insecure Authentication/Authorization | MASVS-AUTH | Intermediate |
| 2 | [Insecure Local Storage](solutions/02-insecure-local-storage.md) | M9: Insecure Data Storage | MASVS-STORAGE | Beginner |
| 3 | [Insecure Communication](solutions/03-insecure-communication.md) | M5: Insecure Communication | MASVS-NETWORK | Intermediate |
| 4 | [Client-Side SQL Injection](solutions/04-client-side-sql-injection.md) | M4: Insufficient Input/Output Validation | MASVS-CODE | Intermediate |
| 5 | [Insecure Deep Link Handling](solutions/05-insecure-deep-link-handling.md) | M4: Insufficient Input/Output Validation | MASVS-PLATFORM | Advanced |
| 6 | [Security Misconfiguration](solutions/06-security-misconfiguration.md) | M8: Security Misconfiguration | MASVS-CODE | Advanced |
| 7 | [Insufficient Cryptography](solutions/07-insufficient-cryptography.md) | M10: Insufficient Cryptography | MASVS-CRYPTO | Advanced |
| 8 | [Inadequate Privacy Controls](solutions/08-inadequate-privacy-controls.md) | M6: Inadequate Privacy Controls | MASVS-STORAGE | Beginner |
| 9 | [Insecure Authorization](solutions/09-insecure-authorization.md) | M3: Insecure Authentication/Authorization | MASVS-AUTH | Intermediate |
| 10 | [Insecure Data Leakage](solutions/10-insecure-data-leakage.md) | M9: Insecure Data Storage | MASVS-PLATFORM | Beginner |
| 11 | [Biometric Authentication Bypass](solutions/11-biometric-authentication-bypass.md) | M3: Insecure Authentication/Authorization | MASVS-AUTH | Advanced |
| 12 | [Device Integrity Check Bypass](solutions/12-device-integrity-check-bypass.md) | M7: Insufficient Binary Protections | MASVS-RESILIENCE | Advanced |
| 13 | [Broken Object Level Authorization (IDOR)](solutions/13-broken-object-level-authorization.md) | M3: Insecure Authentication/Authorization | MASVS-AUTH | Intermediate |
| 14 | [Forged Session Token](solutions/14-forged-session-token.md) | M1: Improper Credential Usage | MASVS-CRYPTO | Intermediate |
| 15 | [Dart Reverse Engineering](solutions/15-dart-reverse-engineering.md) | M7: Insufficient Binary Protections | MASVS-RESILIENCE | Advanced |

**Beginner:** the app and `adb`. **Intermediate:** a proxy or a small script. **Advanced:** reverse engineering or Frida.

The challenges are also mapped to [OWASP MASWE](solutions/MASWE.md) weaknesses (contains spoilers).

## Contributing

Found a bug, solved a challenge a different way, or have an idea for a new one? Open an issue or a pull request.

## License

[MIT](LICENSE)
