# Setup

## What you need

| Tool | Needed for |
|:---|:---|
| Android device or emulator, plus `adb` | All challenges |
| Docker | Challenges 3, 13, 14 (mock backend) |
| Burp Suite or OWASP ZAP | Challenges 3, 13, 14 |
| Python 3 with [PyJWT](https://pypi.org/project/PyJWT/) (`pip install pyjwt`) | Challenge 14 |
| Root access | Challenges 2, 9 and the last step of 10 |
| [Frida](https://frida.re/) (works without root, see below) | Challenges 11, 12 |
| [blutter](https://github.com/worawit/blutter) / [reFlutter](https://github.com/Impact-I/reFlutter) | Challenges 3, 6, 7, 15 |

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

The patched app waits on a blank screen at startup until you connect with `frida -U -n Gadget -l <script>.js`. objection needs `apktool`, `zipalign` and `apksigner` on your PATH. Use a current apktool: version 2.7.0, which some Linux distributions still package, can't rebuild this APK, and objection may still report success. 3.0.3 works.

## Mock backend

Challenges 3, 13 and 14 need the mock backend. Start it with Docker:

```bash
docker compose up -d
```

It listens on `127.0.0.1:5000` on your machine. The app calls `http://127.0.0.1:5000` on the device, so forward that port:

```bash
adb reverse tcp:5000 tcp:5000
```

If it works, the Dashboard says **Live balance** under the balance. If it says **Offline**, run `adb reverse` again (it resets when the device reconnects or the emulator restarts). The iOS Simulator shares your machine's network, so it doesn't need this step.

After pulling a new version of DVFA, rebuild the backend with `docker compose up -d --build`. Stop it with `docker compose down`.

## Building from source

```bash
flutter build apk --release
```

To use a different backend address:

```bash
flutter build apk --release --dart-define=DVFA_API_BASE=http://192.168.1.50:5000
```

Don't build with `--obfuscate`. Challenges 6, 7 and 15 rely on blutter and reFlutter being able to recover class names and strings.

blutter only works on the arm64 library (`lib/arm64-v8a/libapp.so`), which is in every APK built this way. The analysis is static, so you can still play on an x86_64 emulator.

`android/app/proguard-rules.pro` keeps the Java/Kotlin classes for Challenges 11 and 12 readable in release builds. Delete those rules if you want a harder version.

Note that Challenge 12 blocks the Crypto Wallet whenever USB debugging is on, which includes your own testing with `flutter run`.

## iOS

There's no prebuilt `.ipa` because of Apple's code-signing requirements. Build it on a Mac:

```bash
flutter build ios --no-codesign
```

- Challenge 7 on iOS needs a decrypted app binary from a jailbroken device.
- On iOS, Challenge 12 only checks for a jailbreak, and the Simulator always passes. Use a jailbroken device for that one.
- The Challenge 15 write-up uses the Android APK, because blutter only analyses Android arm64 builds.
