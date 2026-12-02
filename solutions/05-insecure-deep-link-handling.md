# Challenge 5: Insecure Deep Link Handling

M4: Insufficient Input/Output Validation | MASVS-PLATFORM | Advanced

Craft a link that makes the app send money without the user confirming anything.

<details>
<summary>Hint 1</summary>

Decode the APK with apktool or jadx and look at the intent filters in `AndroidManifest.xml`. Which URLs does the app open?

</details>

<details>
<summary>Hint 2</summary>

The app handles `dvfa://app/...` links. Guess the path for a transfer, and which query parameters it might need for a recipient and an amount. `adb shell am start` can open a link for you.

</details>

<details>
<summary>Solution</summary>

1. The manifest registers the `dvfa` scheme with host `app`. In the Dart code (or by guessing), you'll find that a path containing `transfer` opens the transfer screen with the `to` and `amount` parameters.
2. Build the link:
   ```
   dvfa://app/transfer?to=Attacker_1337&amount=9999
   ```
3. Open it on Android:
   ```
   adb shell am start -W -a android.intent.action.VIEW -d "'dvfa://app/transfer?to=Attacker_1337&amount=9999'"
   ```
   The inner single quotes matter. Without them, the shell on the device cuts the URL off at the `&`.

   On the iOS Simulator:
   ```
   xcrun simctl openurl booted "dvfa://app/transfer?to=Attacker_1337&amount=9999"
   ```
4. The app opens the transfer screen and sends the money immediately. No button press needed.

In a real attack, this link would sit on a web page or in a message, and one tap would be enough.

</details>

<details>
<summary>Cause and fix</summary>

Any app or website can open a custom-scheme link, so everything in it is attacker-controlled. The app treats the link as an instruction to move money instead of just a way to open a screen.

Deep links should only navigate or prefill. Anything that changes state needs the user to confirm it, ideally with their PIN or biometrics for a payment:

```dart
void _handleDeepLink(Uri uri) {
  if (uri.path.contains('transfer')) {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (context) => TransferScreen(
          recipient: uri.queryParameters['to'],
          amount: uri.queryParameters['amount'],
          autoExecute: false, // the user has to press Transfer
        ),
      ),
    );
  }
}
```

Validate the parameters too: a known recipient format and an amount that's a positive number within limits.

</details>
