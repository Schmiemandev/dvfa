# MASWE mapping

Which [OWASP MASWE](https://mas.owasp.org/MASWE/) weaknesses each challenge contains. The IDs follow the MASWE numbering of December 2026.

**Spoilers:** the reasons below give away what's wrong in each challenge.

<details>
<summary>Show the mapping</summary>

| Challenge | MASWE | Why |
|:---|:---|:---|
| 1 | 0008, 0020 | The PIN is stored as a plain SHA-256 hash and checked in the app, with no limit on attempts |
| 2 | 0001, 0006 | The PIN is unencrypted in private storage and isn't excluded from backups |
| 3 | 0026 | The balance is requested over plain HTTP |
| 4 | 0050 | Search input is pasted into a SQL query |
| 5 | 0018, 0023, 0029 | A link from any app starts a transfer, without a login or confirmation |
| 6 | 0004, 0061 | A debug menu and an API key are left in the release build |
| 7 | 0003, 0007 | The AES key is hardcoded and the IV never changes |
| 8 | 0005, 0061 | Debug logging in the release build prints the PIN |
| 9 | 0020, 0057 | VIP status is decided in the app, from a file the user can edit |
| 10 | 0038 | The app switcher snapshot shows the balance and account number |
| 11 | 0020 | The fingerprint check is only a callback and doesn't unlock a key |
| 12 | 0004, 0051, 0053, 0056, 0065 | The root and emulator checks depend on one method, the app doesn't notice Frida or repackaging, and the recovery phrase is in the APK |
| 13 | none | The flaw is on the server, and MASWE only covers the app |
| 14 | 0003, 0004 | The key that signs session tokens is in the app |
| 15 | 0059 | The activation logic is readable in blutter's output |

Not part of a challenge: **0024**. After logging out, the PIN is still filled in and the old session token keeps working until it expires.

0051 and 0053 are called "Not Implemented", but they also cover checks that are easy to bypass, which is the case in Challenge 12.

</details>
