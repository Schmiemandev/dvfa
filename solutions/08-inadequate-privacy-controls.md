# Challenge 8: Inadequate Privacy Controls

M6: Inadequate Privacy Controls | MASVS-STORAGE | Beginner

Catch the app leaking credentials and transaction details in the system log.

<details>
<summary>Hint 1</summary>

Keep `adb logcat` running while you use the app.

</details>

<details>
<summary>Hint 2</summary>

Log in and make a transfer, then search the log for `DEBUG`.

</details>

<details>
<summary>Solution</summary>

1. Connect the device and run:
   ```
   adb logcat | grep DEBUG
   ```
2. Log in. You'll see something like:
   ```
   DEBUG [Auth]: Attempting login for account 88888888 with PIN: 1234
   ```
3. Tap **Transfer** on the Dashboard, send $50 to `12345678`, and the recipient and amount show up too:
   ```
   DEBUG [Transfer]: Executing transfer of $50 to 12345678
   ```

</details>

<details>
<summary>Cause and fix</summary>

The app uses `print()` for debug messages. `print()` isn't stripped from release builds: it goes to Logcat on Android and the system log on iOS, where anyone with ADB access, a bug report or a log-collecting tool can read it.

Don't log credentials or personal data. For everything else, keep logging out of release builds. `debugPrint()` also prints in release builds by default, so either wrap calls in `kDebugMode` or turn `debugPrint` off in release:

```dart
import 'package:flutter/foundation.dart';

void main() {
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }
  runApp(const DVFAApp());
}
```

The `avoid_print` lint flags stray `print()` calls. It's switched off in this project on purpose.

</details>
