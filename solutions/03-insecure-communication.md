# Challenge 3: Insecure Communication

M5: Insecure Communication | MASVS-NETWORK | Intermediate

Intercept the balance request the Dashboard sends to the backend and read it in plaintext. Start the mock backend first, see [Mock backend](../docs/SETUP.md#mock-backend).

<details>
<summary>Hint 1</summary>

Setting a proxy in the device's Wi-Fi settings won't catch anything. Flutter apps ignore it.

</details>

<details>
<summary>Hint 2</summary>

The app sends its request to `127.0.0.1:5000` on the device, and `adb reverse` decides where that port actually goes on your machine. Look up Burp's "invisible proxying" option.

</details>

<details>
<summary>Solution</summary>

Dart's HTTP client doesn't use the system proxy, so you have to redirect the connection itself. There are two ways.

**Option A: `adb reverse` (no patching)**

1. In Burp, go to *Proxy > Proxy settings > Proxy listeners*, edit the listener on `127.0.0.1:8080` and turn on **Support invisible proxying** under *Request handling*. The app doesn't know it's talking to a proxy, so Burp has to work out the destination from the `Host` header.
2. Point the device's port 5000 at Burp instead of the backend:
   ```
   adb reverse tcp:5000 tcp:8080
   ```
3. Open the Dashboard. Burp catches `GET /v1/balance` with `Host: 127.0.0.1:5000` and forwards it to the backend on your machine. The Dashboard still says "Live balance".
4. The request and the JSON response with the balance are in *Proxy > HTTP history*, all plaintext.

**Option B: reFlutter**

1. Run `reflutter app-release.apk`, pick traffic monitoring and interception, and enter your machine's IP. Sign the `release.RE.apk` it produces (`uber-apk-signer` works) and install it.
2. In Burp, add a listener on port `8083`, bound to all interfaces, with invisible proxying turned on.
3. Open the Dashboard. The patched engine sends the connection to Burp, which forwards it to `127.0.0.1:5000` on your machine.

reFlutter only works with Flutter engine versions it has patches for. If it doesn't support this build yet, use option A.

</details>

<details>
<summary>Cause and fix</summary>

The request goes over plain HTTP, so anyone between the app and the server can read or change it. Flutter ignoring the system proxy makes interception less convenient, but it isn't a security feature.

Use HTTPS. For an app handling money, also pin the server's certificate so a CA installed on the device (or a compromised one) can't be used to intercept traffic. With `withTrustedRoots: false`, the only CA the client trusts is the one you load:

```dart
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:http/io_client.dart';

final uri = Uri.parse('https://api.dvfa.local/v1/balance');

final certBytes = (await rootBundle.load('assets/api_ca.pem')).buffer.asUint8List();
final securityContext = SecurityContext(withTrustedRoots: false)
  ..setTrustedCertificatesBytes(certBytes);

final client = IOClient(HttpClient(context: securityContext));
final response = await client.get(uri);
```

</details>
