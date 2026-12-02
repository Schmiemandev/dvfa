# Challenge 7: Insufficient Cryptography

M10: Insufficient Cryptography | MASVS-CRYPTO | Advanced

Export the encrypted bank statement from the Dashboard, pull the AES key out of the app and decrypt it.

<details>
<summary>Hint 1</summary>

The app encrypts the statement on the device. So where does the key have to be?

</details>

<details>
<summary>Hint 2</summary>

Running `strings` on `libapp.so` is enough here. Look for something 32 characters long and something 16 characters long.

</details>

<details>
<summary>Solution</summary>

1. Tap the download icon on the Dashboard and copy the Base64 ciphertext.
2. Unzip the APK and dump the strings from `lib/arm64-v8a/libapp.so`, either with blutter or plain `strings`. Two of them stand out:
   - `DVFA_STATIC_KEY_8899001122334455` (32 bytes, so an AES-256 key)
   - `DVFA_STATIC_IV__` (16 bytes, the AES block size, so an IV)
3. Decrypt it. In CyberChef, use *From Base64* followed by *AES Decrypt* with mode CBC, and enter the key and IV as UTF-8. Or in Python:
   ```python
   import base64
   from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
   from cryptography.hazmat.primitives import padding

   ct = base64.b64decode("<paste ciphertext>")
   d = Cipher(algorithms.AES(b"DVFA_STATIC_KEY_8899001122334455"),
              modes.CBC(b"DVFA_STATIC_IV__")).decryptor()
   u = padding.PKCS7(128).unpadder()
   print((u.update(d.update(ct) + d.finalize()) + u.finalize()).decode())
   ```
4. Out comes `Account: 88888888, Balance: $12,450.00, Type: Savings`.

</details>

<details>
<summary>Cause and fix</summary>

The key and IV are string constants in the code. Flutter compiles Dart to native code, but string constants stay readable in `libapp.so`. A fixed IV also means the same statement always encrypts to the same ciphertext.

Generate the key at runtime, keep it in the Keystore/Keychain, use a fresh IV every time, and use an authenticated mode like GCM so tampering is detected:

```dart
import 'dart:convert';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const storage = FlutterSecureStorage();
final key = enc.Key.fromSecureRandom(32);
await storage.write(key: 'stmt_encryption_key', value: key.base64);

final iv = enc.IV.fromSecureRandom(12);
final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
final encrypted = encrypter.encrypt(plainText, iv: iv);

// Store the IV with the ciphertext; it isn't secret.
final payload = base64.encode([...iv.bytes, ...encrypted.bytes]);
```

</details>
