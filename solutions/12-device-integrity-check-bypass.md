# Challenge 12: Device Integrity Check Bypass

M7: Insufficient Binary Protections | MASVS-RESILIENCE | Advanced

The Crypto Wallet won't open on rooted devices, emulators, or with USB debugging turned on. Get past the check and read the 12-word recovery phrase. You don't need root for this one.

<details>
<summary>Hint 1</summary>

The check isn't in the Dart code. Search for the string `com.schmiemandev.dvfa/security` in jadx.

</details>

<details>
<summary>Hint 2</summary>

There are several checks, but they all feed into one method that returns a boolean. Hooking one of the individual checks won't be enough. You can hook the method with Frida, or change it in the APK and reinstall.

</details>

<details>
<summary>Solution</summary>

1. Open Crypto Wallet and you get "Security Policy Violation". Since you're using `adb`, USB debugging is on, so this happens on any device.
2. In jadx, the channel name leads to `MainActivity`. It registers a Flutter platform channel and answers `isDeviceCompromised` by calling `SecurityChecks.isDeviceCompromised(context)`. That method returns true if any of these do:
   - `isDeviceRooted()`: `test-keys` in the build tags, a list of `su` paths, `which su`
   - `isUsbDebuggingEnabled()`: the `adb_enabled` system setting
   - `isEmulator()`: emulator values in `Build.FINGERPRINT`, `Build.HARDWARE` and `Build.PRODUCT`

   Hooking `isDeviceRooted()` alone does nothing if USB debugging is on. Go for `isDeviceCompromised()`.

**Option A: Frida**

3. Save this as `integrity_bypass.js`:
   ```javascript
   Java.perform(() => {
     const SecurityChecks = Java.use('com.schmiemandev.dvfa.SecurityChecks');

     SecurityChecks.isDeviceCompromised.implementation = function (context) {
       console.log('[+] isDeviceCompromised() -> false');
       return false;
     };
   });
   ```
4. With `frida-server` on a rooted device or emulator:
   ```
   frida -U -f com.schmiemandev.dvfa -l integrity_bypass.js
   ```
   Without root, patch the Frida gadget into the APK first:
   ```
   objection patchapk --source app-release.apk
   adb uninstall com.schmiemandev.dvfa
   adb install app-release.objection.apk
   ```
   Start the app. It waits on a blank screen for Frida to connect. Then run:
   ```
   frida -U -n Gadget -l integrity_bypass.js
   ```
5. Open Crypto Wallet. The balance and recovery phrase are there.

**Option B: patch the APK (no root, no Frida)**

3. Decode it with a current version of [apktool](https://apktool.org/). Version 2.7.0, which some Linux distributions still package, can't rebuild this APK. 3.0.3 works.
   ```
   apktool d app-release.apk -o dvfa
   ```
4. Find `SecurityChecks.smali` (it's in one of the `smali*` folders under `com/schmiemandev/dvfa/`) and replace the `isDeviceCompromised` method with:
   ```smali
   .method public final isDeviceCompromised(Landroid/content/Context;)Z
       .locals 1
       const/4 v0, 0x0
       return v0
   .end method
   ```
5. Rebuild, align, sign with your own key and install. Uninstall the original first, because the signature changes:
   ```
   apktool b dvfa -o dvfa-patched.apk
   zipalign -p -f 4 dvfa-patched.apk dvfa-aligned.apk
   apksigner sign --ks my.keystore dvfa-aligned.apk
   adb install dvfa-aligned.apk
   ```
6. The app never checks its own signature, so the patched version runs fine and the wallet opens.

</details>

<details>
<summary>Cause and fix</summary>

Checks on the device only slow attackers down. Whatever the app decides locally, someone who controls the device can change. This app makes it especially easy: one method, one boolean, no check that the APK is unmodified, and the secret it protects is already inside the APK.

What works better:

- **Let the server decide.** Use the Play Integrity API (Android) or App Attest (iOS). The app asks for a signed verdict and sends it to your backend, and the backend checks it before returning sensitive data. The decision is never made on the device.
- **Don't ship the secret.** A recovery phrase has no business being in the app. Keep it on the server or encrypt it with a Keystore/Keychain key (see Challenge 11).
- **If you do check locally, spread it out.** Use several checks (root, Frida, debugger, emulator, app signature) in different places, and don't let them all depend on one function. A maintained library like freeRASP or RootBeer covers much more than a hardcoded list of paths.

```dart
// Rough shape of the server-side approach.
final integrityToken = await requestPlayIntegrityToken(nonce: serverNonce);

final response = await client.post(
  Uri.parse('https://api.dvfa.local/v1/wallet'),
  headers: {'Authorization': 'Bearer $jwtToken'},
  body: jsonEncode({'integrityToken': integrityToken}),
);
// The server verifies the token with Google and only returns wallet data
// for an unmodified app on a device that passes the integrity check.
```

</details>
