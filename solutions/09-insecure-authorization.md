# Challenge 9: Insecure Authorization

M3: Insecure Authentication/Authorization | MASVS-AUTH | Intermediate

Give yourself VIP status and get into the Platinum Lounge.

<details>
<summary>Hint 1</summary>

Tap the credit card icon on the Dashboard. Who decides you're not VIP, the server or the app?

</details>

<details>
<summary>Hint 2</summary>

It's the same file as Challenge 2. Booleans in it look like `<boolean name="..." value="..." />`, and every key starts with `flutter.`.

</details>

<details>
<summary>Solution</summary>

1. Tap the credit card icon and you get "Access Denied. VIP status required."
2. With root (`adb root` on a Google APIs emulator), pull the preferences file:
   ```
   adb pull /data/data/com.schmiemandev.dvfa/shared_prefs/FlutterSharedPreferences.xml
   ```
3. Add this line inside `<map>`:
   ```xml
   <boolean name="flutter.is_vip" value="true" />
   ```
4. Force-stop the app so it doesn't overwrite your change. Then copy your version over the original. Writing into the existing file with `cat` keeps its owner and SELinux label, which a direct `adb push` into the app folder can mess up:
   ```
   adb shell am force-stop com.schmiemandev.dvfa
   adb push FlutterSharedPreferences.xml /data/local/tmp/
   adb shell "cat /data/local/tmp/FlutterSharedPreferences.xml > /data/data/com.schmiemandev.dvfa/shared_prefs/FlutterSharedPreferences.xml"
   ```
5. Start the app, log in and tap the credit card icon. Welcome to the Platinum Lounge.

</details>

<details>
<summary>Cause and fix</summary>

The app reads `is_vip` from local storage and trusts it. Anything on the device is under the user's control, so a client-side flag can't grant access to anything.

The server has to make the decision. The app sends its token, the server checks the user's role, and only then sends the VIP content. The app just shows what it receives:

```dart
final response = await http.get(
  Uri.parse('https://api.dvfa.local/v1/user/profile'),
  headers: {'Authorization': 'Bearer $jwtToken'},
);

if (response.statusCode == 200) {
  final data = json.decode(response.body);
  if (data['is_vip'] == true) {
    _showPlatinumLounge(data['lounge_details']);
  }
}
```

The `is_vip` check in the app is now only for the UI. The lounge details come from the server, which won't send them to a non-VIP user.

</details>
