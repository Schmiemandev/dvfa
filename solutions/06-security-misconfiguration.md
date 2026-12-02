# Challenge 6: Security Misconfiguration

M8: Security Misconfiguration | MASVS-CODE | Advanced

Find the developer menu someone left in the release build and grab the API key from it.

<details>
<summary>Hint 1</summary>

Run blutter on `libapp.so` and look through the class names. Anything that doesn't belong in a banking app?

</details>

<details>
<summary>Hint 2</summary>

Something on the Dashboard reacts if you tap it several times quickly.

</details>

<details>
<summary>Solution</summary>

1. Extract `lib/arm64-v8a/libapp.so` from the APK and run blutter on it. Among the classes you'll find `DevMenuScreen`.
2. Look at what opens it. In `DashboardScreen` there's a `_handleDevMenuTap` method with a tap counter, attached to the balance text. It opens the menu after 5 taps, as long as each tap comes within 2 seconds of the previous one.
3. Log in and tap the balance 5 times quickly. The Developer Options screen opens and shows the debug API key `AKIA-MOCK-DEV-9982`.

You can also just find it by playing around, but blutter tells you it exists before you start tapping.

</details>

<details>
<summary>Cause and fix</summary>

Hiding a debug menu behind a gesture isn't access control. Anything compiled into the release build can be found.

Wrap debug-only features in `kDebugMode`. It's a compile-time constant, so the code is removed from release builds completely:

```dart
import 'package:flutter/foundation.dart';

Widget buildBalance() {
  final balance = Text(_balance);
  if (kDebugMode) {
    return GestureDetector(onTap: _handleDevMenuTap, child: balance);
  }
  return balance;
}
```

The API key is a separate problem. Anything shipped in the app can be extracted, including values passed with `--dart-define` and builds made with `--obfuscate`. Keep keys on the server and give the app short-lived tokens instead.

</details>
