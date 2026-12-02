# Setup

## What you need

| Tool | Needed for |
|:---|:---|
| Android device or emulator, plus `adb` | All challenges |
| Docker | Challenge 3 (mock backend) |
| Burp Suite or OWASP ZAP | Challenge 3 |
| Root access | Challenges 2, 9 and the last step of 10 |
| [Frida](https://frida.re/) (works without root, see below) | Challenges 11, 12 |
| [blutter](https://github.com/worawit/blutter) / [reFlutter](https://github.com/Impact-I/reFlutter) | Challenges 3, 6, 7 |

## Root without a rooted phone

You don't need to root a real phone. Android Studio emulators that use a **Google APIs** system image (not **Google Play**) give you root with one command:

```bash
adb root
```

To run `frida-server` on that emulator, download the `frida-server-<version>-android-x86_64` build matching your Frida version from the [Frida releases](https://github.com/frida/frida/releases), unpack it and run:

```bash
adb push frida-server /data/local/tmp/
adb shell chmod 755 /data/local/tmp/frida-server
adb shell "/data/local/tmp/frida-server &"
```

## Frida without root

On a phone or emulator without root, you can build Frida into the app instead. [objection](https://github.com/sensepost/objection) does this for you:

```bash
objection patchapk --source app-release.apk
adb uninstall com.schmiemandev.dvfa
adb install app-release.objection.apk
```

The patched app waits on a blank screen at startup until you connect with `frida -U -n Gadget -l <script>.js`. objection needs `apktool`, `zipalign` and `apksigner` on your PATH.

## Mock backend

Challenge 3 needs the mock backend. Start it with Docker:

```bash
docker compose up -d
```

It listens on `127.0.0.1:5000` on your machine. The app calls `http://127.0.0.1:5000` on the device, so forward that port:

```bash
adb reverse tcp:5000 tcp:5000
```

If it works, the Dashboard says **Live balance** under the balance. If it says **Offline**, run `adb reverse` again (it resets when the device reconnects or the emulator restarts). The iOS Simulator shares your machine's network, so it doesn't need this step.

Stop the backend with `docker compose down`.

## Building from source

```bash
flutter build apk --release
```

To use a different backend address:

```bash
flutter build apk --release --dart-define=DVFA_API_BASE=http://192.168.1.50:5000
```

Don't build with `--obfuscate`. Challenges 6 and 7 rely on blutter and reFlutter being able to recover class names and strings.

`android/app/proguard-rules.pro` keeps the Java/Kotlin classes for Challenges 11 and 12 readable in release builds. Delete those rules if you want a harder version.

Note that Challenge 12 blocks the Crypto Wallet whenever USB debugging is on, which includes your own testing with `flutter run`.

## iOS

There's no prebuilt `.ipa` because of Apple's code-signing requirements. Build it on a Mac:

```bash
flutter build ios --no-codesign
```

- Challenge 7 on iOS needs a decrypted app binary from a jailbroken device.
- On iOS, Challenge 12 only checks for a jailbreak, and the Simulator always passes. Use a jailbroken device for that one.
