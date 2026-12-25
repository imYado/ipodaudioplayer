# Retro iPod — iPhone app (xtool)

This folder turns the web player in `../ipod-pwa.v3` into a real iPhone app
you can sideload without the App Store. It's a small SwiftUI app with a
full-screen web view that loads the bundled player, so every change to the
web player ships in the app too.

What the native app adds over "Add to Home Screen":

- Music keeps playing in the background, on the lock screen and with the
  silent switch on.
- Real Taptic Engine haptics for the click wheel.
- Rotates to landscape for the CarPlay-style view.
- Your library is stored in the app (IndexedDB on an `ipod://app` origin).

## Easiest path: let GitHub build it, install from Windows

You don't need Swift or Xcode. GitHub builds the `.ipa` on a Mac for you.

1. On GitHub, open **Actions → iOS app**, open the latest green run, and
   download the **RetroIPod-ipa** artifact. Unzip it to get `RetroIPod.ipa`.
   (No run yet? Click **Run workflow**.)
2. Install WSL (Ubuntu) on Windows: `wsl --install` in PowerShell as admin,
   then restart.
3. Plug in your iPhone and pass it into WSL with
   [usbipd](https://learn.microsoft.com/en-us/windows/wsl/connect-usb):
   ```powershell
   winget install usbipd
   usbipd list                       # find your iPhone's BUSID
   usbipd bind --busid <BUSID>       # once, as admin
   usbipd attach --wsl --busid <BUSID>
   ```
4. In the Ubuntu (WSL) terminal:
   ```bash
   sudo apt-get update && sudo apt-get install -y usbmuxd libfuse2
   curl -fL "https://github.com/xtool-org/xtool/releases/latest/download/xtool-$(uname -m).AppImage" -o xtool
   chmod +x xtool && sudo mv xtool /usr/local/bin/
   xtool auth login        # pick "Password" for a free Apple ID
   xtool devices           # your iPhone should be listed; tap "Trust" on the phone
   xtool install /mnt/c/Users/<you>/Downloads/RetroIPod.ipa
   ```
5. On the iPhone: **Settings → General → VPN & Device Management**, tap your
   Apple ID and **Trust** it. iOS 16+ also needs **Settings → Privacy &
   Security → Developer Mode** turned on (the phone restarts).

If `xtool devices` shows nothing or you get `AFCClient.Error.muxError`, see
the workaround in xtool's
[Linux/Windows install guide](https://xtool.sh/documentation/xtooldocs/installation-linux).

### Free Apple ID limits

With a free Apple ID the app's signature lasts **7 days**. After that it
won't open until you run `xtool install RetroIPod.ipa` again (your music
stays). A paid Apple Developer account ($99/year) makes it last a year.

## Building it yourself

If you'd rather build locally, follow xtool's
[install guide](https://xtool.sh/documentation/xtooldocs/installation-linux)
(Swift toolchain plus an `Xcode.xip` download for the iOS SDK, then
`xtool setup`). Then:

```bash
cd ios
xtool dev            # builds, signs and installs to the connected iPhone
```

## Files

```
ios/
├── Package.swift                       SwiftPM package (one library = the app)
├── xtool.yml                           bundle ID, icon, and bundles ../ipod-pwa.v3
├── Info.plist                          name, orientations, background audio
└── Sources/RetroIPod/
    ├── RetroIPodApp.swift              app entry, audio session
    └── PlayerWebView.swift             web view, ipod:// file server, haptics bridge
```

If signing says the bundle ID is taken, change `bundleID` in `xtool.yml` to
something unique, like `com.yourname.retroipod`.
