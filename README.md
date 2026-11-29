# Trying Osaifu-Keitai on my US Pixel 11 Pro

[한국어](README.ko.md)

## Result

On my US Pixel 11 Pro, Osaifu-Keitai stopped at the SKU check with the original US code (`G7SWN`). I switched the SKU to global version (`GM45K`), but the region check still shows that I'm outside Japan. With Airplane mode on, I stayed connected to a Japanese VPN over Wi-Fi for about two minutes. Then I cleared Pixel System Service storage again, restarted the service and the app started working properly.

After I disconnected the VPN and switched back to US cellular, Osaifu-Keitai still opened and [Mobile Suica showed up in the app](screenshots/osaifu-transit-catalog.png).

I haven’t issued a card, topped it up or tried it at a gate yet. I’ll try it on my next trip to Japan. If you’ve used it there already, I’d love to hear how it went.

<img src="screenshots/osaifu-my-services.png" alt="Osaifu-Keitai My Services tab open with Add a service available" width="240">

## Method

These are the steps I used on my US phone after switching it to `GM45K`. If yours still has the US SKU (`G7SWN`), follow a separate Pixel 11 Pro SKU conversion guide first. If it’s already `GM45K`, start here.

### 1. Prepare the phone

1. Install these three apps from Google Play or another app source: [Osaifu-Keitai](https://play.google.com/store/apps/details?id=com.felicanetworks.mfm.main), [Osaifu-Keitai Settings](https://play.google.com/store/apps/details?id=com.felicanetworks.mfs) and [Mobile FeliCa Client](https://play.google.com/store/apps/details?id=com.felicanetworks.mfc).
2. Turn on **Airplane mode**, then turn **Wi-Fi** back on. In the phone’s VPN app, connect to a **server in Japan**. I left the GPS override off.

### 2. Run the helper on a Windows PC

1. Download and unzip [Android Platform-Tools for Windows](https://developer.android.com/tools/releases/platform-tools). Save the [launcher](start-pixel-felica.cmd) and [helper](pixel-felica.cmd) using **Download raw file (↓)** on each page. Put both files in the folder containing `adb.exe`.
2. On the phone, open **Settings → About phone**, tap **Build number** seven times, then turn on **Settings → System → Developer options → USB debugging**.
3. Connect the phone to the PC with a USB data cable. Double-click **`start-pixel-felica.cmd`**. If the phone asks to allow USB debugging, tap **Allow**. If the PC window has already stopped, close it and double-click the launcher again.
4. When the PC asks `[Y/N]?`, check that the phone’s Japanese VPN is connected and press **Y**. This clears Pixel System Service storage and requests a service restart.

### 3. Check the phone

The first time I opened Osaifu-Keitai, I got a region error. I rebooted the phone and reconnected the Japanese VPN, but got the same message. I left the VPN connected for about two minutes, cleared Pixel System Service storage once more and restarted the service.

The next time I opened the app, I got the **My Services (マイサービス)** screen in the photo above.

<details>
<summary>ADB commands and how to read the logs</summary>

On my phone, the region check logged `Result='2'` when it put me outside Japan. On the successful run I saw `Result='1'` and `ISO=jp`. If you’ve tried a few times, use the timestamps to find your latest attempt. [My logs](logs/logcat.txt)

<img src="screenshots/pixel-system-service-app-info.png" alt="Pixel System Service app info" width="240"> <img src="screenshots/pixel-system-service-storage.png" alt="Pixel System Service storage cleared by the helper" width="240">

These commands show the SKU, Verified Boot state and bootloader lock status. I got `GM45K`, `green` and `1`, respectively.

```sh
adb shell getprop ro.boot.hardware.sku
adb shell getprop ro.boot.verifiedbootstate
adb shell getprop ro.boot.flash.locked
```

Open App info

```sh
adb shell am start -a android.settings.APPLICATION_DETAILS_SETTINGS -d package:com.google.android.pixelsystemservice
```

Clear storage and restart the service

```sh
adb shell pm clear --user 0 com.google.android.pixelsystemservice
adb shell am crash --user 0 com.google.android.pixelsystemservice
```

Read the network country and logs

```sh
adb shell getprop gsm.operator.iso-country
adb logcat -d -s CountryDetectionService:D PixelNfc:I
```

</details>

## Test setup

- PC: Windows 11, PowerShell. I ran `.\adb.exe` from the Platform-Tools folder. [Download Platform-Tools](https://developer.android.com/tools/releases/platform-tools)
- Device and location: one US-bought Pixel 11 Pro, tested in the US
- Software: Android 17 `CD1A.260618.001.C2`, stock boot image restored and bootloader relocked
- VPN: Surfshark’s Tokyo server. It worked with GPS location override turned off.

## Why I tried a Japanese VPN

I’d heard that Japan gets the global model starting with the Pixel 11 series. While looking into Suica, I came across a post saying the phone had to pick up a Japanese cell signal. That made me wonder what it would check in Airplane mode with only Wi-Fi on. [Original forum post (Korean)](https://gall.dcinside.com/mgallery/board/view/?id=googlephone&no=27277)

I rooted the phone to look at the system app. When the mobile network country code is empty, the app reads a country value that Google Play services derives from the IP address. That’s why I tried the VPN. After Osaifu-Keitai opened, I found `COUNTRY_DETECTION_SOURCE_IP_COUNTRY` in the log. [My logs](logs/logcat.txt)
