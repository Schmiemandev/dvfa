# Challenge 2: Insecure Local Storage

M9: Insecure Data Storage | MASVS-STORAGE | Beginner

Find where the app stores your credentials after you log in, and read the Account ID and PIN in plaintext.

<details>
<summary>Hint 1</summary>

Log in, close the app and open it again. Anything already filled in?

</details>

<details>
<summary>Hint 2</summary>

Flutter's `shared_preferences` plugin saves data as a plain XML file in the app's data directory. You need root to read it.

</details>

<details>
<summary>Solution</summary>

1. Log in once so the app saves your credentials.
2. Get a root shell. On a Google APIs emulator, `adb root` then `adb shell` is enough. On a Magisk device, run `su` inside `adb shell`.
3. Read the preferences file:
   ```
   cat /data/data/com.schmiemandev.dvfa/shared_prefs/FlutterSharedPreferences.xml
   ```
4. The Account ID and PIN are right there as `flutter.account_id` and `flutter.pin`.

</details>

<details>
<summary>Cause and fix</summary>

`shared_preferences` is fine for settings like a theme choice. It isn't encrypted: Android uses an XML file and iOS uses a plist. The app sandbox keeps other apps out, but anyone with root or a device backup can read it.

Don't store the PIN at all. If you need to keep the user signed in, store a session token the server can revoke, and put it in `flutter_secure_storage`, which uses the Android Keystore and the iOS Keychain.

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const storage = FlutterSecureStorage();

await storage.write(key: 'session_token', value: token);
final String? sessionToken = await storage.read(key: 'session_token');
```

</details>
