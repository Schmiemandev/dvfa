# Challenge 1: Insecure Authentication

M3: Insecure Authentication/Authorization | MASVS-AUTH | Intermediate

Get past the login screen for account `88888888` by brute-forcing the 4-digit PIN.

<details>
<summary>Hint 1</summary>

A 4-digit PIN has 10,000 possible values. What happens after you get it wrong a few times?

</details>

<details>
<summary>Hint 2</summary>

Nothing happens. There's no lockout and no delay, so you can just try them all. The PIN check also runs entirely inside the app, which means whatever it compares against is in the binary too.

</details>

<details>
<summary>Solution</summary>

You can attack this online or offline.

**Online:** script the UI with `adb shell input` (tap the PIN field, type a PIN, tap login, repeat). It's slow but it works, because the app never locks you out.

**Offline (faster):** the app hashes the PIN with SHA-256 and compares it to a hardcoded hash. Dump the strings from `lib/arm64-v8a/libapp.so` in the APK and you'll find a 64-character hex string:

```
03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4
```

Hashing all 10,000 PINs takes well under a second:

```python
import hashlib

target = "03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4"
for i in range(10000):
    pin = f"{i:04d}"
    if hashlib.sha256(pin.encode()).hexdigest() == target:
        print(pin)
        break
```

The PIN is `1234`.

</details>

<details>
<summary>Cause and fix</summary>

Two problems. A 4-digit PIN is a tiny keyspace and the app doesn't limit attempts. On top of that, the check happens on the device, so hashing the PIN doesn't help much: an unsalted hash of a 4-digit number is cracked instantly.

The real fix is to verify the PIN on the server and rate-limit there, per account and per IP. A client-side lockout makes casual guessing harder, but someone can reset it by clearing app data or patching the app, so treat it as extra friction only.

```dart
int _failedAttempts = 0;
DateTime? _lockoutUntil;

void _handleLogin() {
  if (_lockoutUntil != null && DateTime.now().isBefore(_lockoutUntil!)) {
    // Show "Too many attempts, try again later."
    return;
  }

  if (isCorrect) {
    _failedAttempts = 0;
    // Go to the dashboard
  } else {
    _failedAttempts++;
    if (_failedAttempts >= 3) {
      _lockoutUntil = DateTime.now().add(const Duration(minutes: 15));
    }
  }
}
```

</details>
