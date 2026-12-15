# PawSD

PawSD puts your Android notifications in a Dynamic Island. A small black pill drops in at the top of the screen, opens to show who sent what, then folds away. The SD stands for System Dynamic.

PawSD is free. The only official place to get it is this GitHub repository. If you found an APK anywhere else, delete it and download it here instead.

## What you get

- Notifications appear as a pill that expands to the app, the title and the message.
- Tap the island to open the notification. Swipe it up to dismiss it.
- Plugging in or unplugging a charger shows the battery level.
- You choose where the island sits by dragging it on a phone outline inside the app.
- A Preview button shows a sample notification so you can check position and size without waiting for a real one.
- You can change how long the island stays, how big it is, hide message text, and mute individual apps.

## Download

1. Open the [Releases page](https://github.com/BugHeadGit/PawSD-App/releases).
2. Under the latest version, download `app-arm64-v8a-release.apk`. Almost every phone from the last several years uses this one.
3. If Android says the app can't be installed, try `app-armeabi-v7a-release.apk` instead. That one is for older 32-bit phones.

PawSD needs Android 8.0 or newer.

## Install and set up

1. Open the downloaded file. Android will ask you to allow installs from your browser or file manager. Allow it for this one install.
2. Open PawSD and read the welcome pages.
3. Tap **Notification access** and switch PawSD on.
4. Tap **Display over other apps** and switch PawSD on.
5. Come back to PawSD and tap **Preview**.

If Notification access is greyed out and Android says the setting is restricted, that is normal for apps installed from a file on Android 13 and newer. Go to Settings, Apps, PawSD, tap the three dots in the corner and choose **Allow restricted settings**. Then try step 3 again. The app has an **Open App info** button on the home screen that takes you to the right page.

## Using it

**Position.** Drag anywhere on the phone outline. The island snaps to the middle when you get close. Reset puts it back at the default spot.

**Behavior.** Display time runs from 2 to 10 seconds. Size runs from 80% to 125%. Hide message text shows only the app name, which is useful if people glance at your screen. Charger events can be turned off here.

**Apps.** Every app that has a launcher icon is listed. Switch an app off and its notifications will never use the island.

## Good to know

- PawSD does not remove the normal Android notification. You will still get the usual pop-up and the status bar icon. The island is drawn on top as an extra.
- Silent notifications and ongoing ones, such as music players, downloads and navigation, are skipped on purpose.
- PawSD has no internet permission. Notification content is read and drawn on the phone and goes nowhere else.
- The layout is made for portrait.
- Some phones stop background apps to save battery. If the island stops showing up after a while, set PawSD's battery usage to Unrestricted in the system settings for the app.

## Problems

**Nothing shows when a message arrives, but Preview works.** Notification access was probably switched off by the system. Open PawSD, and if the home screen asks for permissions again, grant them. Also check that the app isn't muted under Apps.

**Preview says to allow display over other apps.** Grant that permission from the home screen. Preview can't draw without it.

**The island sits on top of the camera.** Open Position and drag it where you want it.

**The pill looks too small or too large.** Change Size under Behavior.

## Building from source

The repository holds the Flutter code and the Android parts that are specific to PawSD. The rest of the Android project is generated for you.

```
flutter create --platforms=android --org com.bugheadgit --project-name pawsd .
flutter pub get
flutter build apk --release --split-per-abi
```

The workflow in `.github/workflows/build.yml` does exactly this. Push a tag such as `v0.0.1` and it publishes the APKs as a release.

The app is Dart and Flutter. The island itself is an HTML page driven by JavaScript, drawn in an overlay window by a small Kotlin service. The files for the island are in `android/app/src/main/assets/island`.

## Developer

Made by Muhammad Al Farid Saputra.

- GitHub: https://github.com/BugHeadGit/PawSD-App.git
- TikTok: https://www.tiktok.com/@kepalabug?_r=1&_t=ZS-9CF5nqtMy0O

Version 0.0.1
