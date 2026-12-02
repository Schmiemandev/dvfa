# Challenge 10: Insecure Data Leakage

M9: Insecure Data Storage | MASVS-PLATFORM | Beginner

Get the account balance and number from the screenshot the OS takes when the app goes to the background.

<details>
<summary>Hint 1</summary>

Open the Dashboard, then look at the app in the recent apps screen.

</details>

<details>
<summary>Hint 2</summary>

Android saves those thumbnails to disk. Look under `/data/system_ce/0/snapshots/` (you'll need root).

</details>

<details>
<summary>Solution</summary>

1. Log in and stay on the Dashboard.
2. Go to the home screen, then open recent apps. The DVFA preview shows the account number and balance.
3. To show it's stored on disk and not just displayed, get a root shell and list the snapshot folder:
   ```
   adb root
   adb shell ls /data/system_ce/0/snapshots/
   ```
4. Pull the newest image (the file is named after the task ID) and open it. It's a full screenshot of the Dashboard.

There's no specific line of code to find for this one. What's missing is code that hides the screen.

</details>

<details>
<summary>Cause and fix</summary>

Both Android and iOS take a snapshot of the app when it goes to the background, for the app switcher. If sensitive data is on screen at that moment, it ends up in an image file on the device.

On Android, set `FLAG_SECURE` on the window. It blocks screenshots, screen recording and the recent apps thumbnail. Covering the UI from Flutter isn't reliable on Android, because the OS can take the snapshot before Flutter draws the next frame.

```kotlin
// MainActivity.kt
import android.os.Bundle
import android.view.WindowManager

override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    window.setFlags(
        WindowManager.LayoutParams.FLAG_SECURE,
        WindowManager.LayoutParams.FLAG_SECURE,
    )
}
```

On Android 13 and later you can call `setRecentsScreenshotEnabled(false)` instead if you only want to hide the thumbnail and still allow screenshots.

On iOS, cover the screen when the app becomes inactive:

```dart
@override
void didChangeAppLifecycleState(AppLifecycleState state) {
  setState(() {
    _isScreenObscured = state != AppLifecycleState.resumed;
  });
}
```

</details>
