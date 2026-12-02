# Challenge 15: Dart Reverse Engineering

M7: Insufficient Binary Protections | MASVS-RESILIENCE | Advanced

Unlock **Premium** on the Dashboard by working out a valid activation code for your account. `strings` won't help here, because the app calculates the code instead of storing it. Patching the check out doesn't count. Get a code the unmodified app accepts.

<details>
<summary>Hint 1</summary>

Run blutter on `libapp.so` and open `asm/dvfa/premium_screen.dart` in its output. One class in there doesn't draw anything on screen.

</details>

<details>
<summary>Hint 2</summary>

Two of the numbers in `_expectedValue` are well-known constants. Search the web for `2166136261`.

</details>

<details>
<summary>Solution</summary>

1. Unzip the APK and run blutter on the arm64 library:
   ```
   python3 blutter.py app-release/lib/arm64-v8a out
   ```
   blutter only supports arm64, but the analysis is static, so it doesn't matter what device you play on.
2. Open `out/asm/dvfa/premium_screen.dart`. Next to the screen classes is `PremiumLicense` with two static methods, `verify` and `_expectedValue`. `_PremiumScreenState::_activate` calls `verify` with the account number (loaded from the `account_id` preference, and also shown on the screen) and the code you typed.
3. Read `verify`. You don't need every instruction, just the calls and constants:
   - `trim()`, a call that uppercases the string, then a split on `"-"`
   - a check for 3 parts, with the first part equal to `"PRM"`
   - the second and third parts are joined with `+()` and passed to `tryParse()` with a `radix` argument. The `r16 = 32` just before it is the value 16, because Dart stores small integers shifted left by one bit, so the code is hexadecimal.
   - the result is compared with `_expectedValue()` and turned into `true` or `false`

   So the format is `PRM-XXXX-XXXX`, where the 8 hex digits must equal `_expectedValue(accountId)`.
4. Read `_expectedValue`:
   ```
   r5 = 2166136261                 ; 0x811c9dc5, starting value
   loop over the characters of the account number:
     eor  x7, x4, x6               ; hash ^= char
     r16 = 16777619                ; 0x01000193
     mul  x6, x7, x16              ; hash *= 16777619
     ubfx x6, x6, #0, #0x20        ; keep the low 32 bits
   r16 = 539416570                 ; 0x2026d7fa
   eor  x0, x5, x16                ; return hash ^ 0x2026d7fa
   ```
   `0x811c9dc5` and `0x01000193` are the offset basis and prime of **FNV-1a**, a common 32-bit hash. Recognizing a known algorithm from its constants saves you from reverse engineering it instruction by instruction.
5. Write the keygen:
   ```python
   def activation_code(account_id: str) -> str:
       h = 0x811C9DC5
       for c in account_id.encode():
           h ^= c
           h = (h * 0x01000193) & 0xFFFFFFFF
       v = f"{h ^ 0x2026D7FA:08X}"
       return f"PRM-{v[:4]}-{v[4:]}"

   print(activation_code("88888888"))   # PRM-DF0C-5B1F
   ```
6. Enter `PRM-DF0C-5B1F` on the Premium screen. Premium is activated.

You could also flip the `csel` at the end of `verify`, or hook it with Frida using the offsets in blutter's `blutter_frida.js`. That unlocks your own copy of the app. A keygen works for every account without modifying anything, which is why cracked "license generators" are so much more damaging than patched apps.

</details>

<details>
<summary>Cause and fix</summary>

The app decides by itself whether a code is valid, so the whole algorithm ships inside the APK. Compiling to native code doesn't hide it. blutter recovers class and function names, calls and constants. Building with `--obfuscate` would rename the classes and functions, but the constants and the logic stay exactly the same, and the FNV constants would still give the algorithm away.

```dart
// lib/premium_screen.dart
static bool verify(String accountId, String code) {
  ...
  return value == _expectedValue(accountId);
}
```

Fix: make the server the only place that knows which codes are valid, and the only place that enforces what Premium unlocks.

- Generate random activation codes on the server, store them, and mark each one as used once it's redeemed. Then there's no algorithm to reverse.
- The app sends the code to `POST /v1/premium/activate` and the server records the upgrade on the account.
- The server checks the account's Premium status whenever a Premium feature is used (zero-fee transfers, higher limits). A flag in the app, or a screen that says "Premium activated", should never be what grants access.

Obfuscation and anti-tampering (Challenge 12) can slow attackers down, but they're an extra layer and can't replace server-side checks.

</details>
