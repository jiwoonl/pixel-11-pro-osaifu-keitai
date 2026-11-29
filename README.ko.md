# 미국판 픽셀 11 프로에서 오사이후케타이 활성화

[English](README.md)

## 결과

미국판 픽셀 11 프로의 원래 SKU(`G7SWN`)에서는 오사이후케타이가 SKU 확인 단계에서 막혔습니다. 같은 폰을 글로벌 SKU(`GM45K`)로 바꾼 뒤에도 처음엔 일본 밖으로 판정됐습니다. 비행기 모드에서 Wi-Fi로 일본 VPN에 연결한 채 2분쯤 기다렸다가 Pixel System Service의 저장공간을 다시 지우고 서비스를 재시작하니 앱이 정상적으로 열렸습니다.

VPN을 끄고 미국 셀룰러로 돌아온 뒤에도 앱은 잘 열렸고, [모바일 스이카 앱도 정상 작동했습니다](screenshots/osaifu-transit-catalog.png).

실제 사용은 아직 해보지는 않았으며, 귀국하고 일본에 가면 직접 써보려고 합니다. 먼저 써보신 분이 계시면 의견 주시면 감사하겠습니다.

<img src="screenshots/osaifu-my-services.png" alt="오사이후케타이 화면" width="240">

## 방법

아래 방법들은 미국에서 구입한 픽셀 11 프로를 `GM45K`로 바꾼 뒤에 시도해본 방법입니다. 아직 `G7SWN`이라면 픽셀 11 프로용 SKU 변경 글을 먼저 참고하시면 될 것 같습니다. 이미 `GM45K`라면 바로 1번부터 시작하시면 됩니다.

### 1. 휴대폰 준비

1. Play 스토어 또는 외부에서 [오사이후케타이](https://play.google.com/store/apps/details?id=com.felicanetworks.mfm.main), [오사이후케타이 설정 앱](https://play.google.com/store/apps/details?id=com.felicanetworks.mfs), [모바일 FeliCa 클라이언트](https://play.google.com/store/apps/details?id=com.felicanetworks.mfc)를 우선 설치해주세요.
2. **비행기 모드**를 켜고 **Wi-Fi**만 다시 켜주세요. 휴대폰 VPN 앱에서 **일본 서버**에 연결해줍니다. (저는 GPS 위치 변경 관련 기능은 사용하진 않았습니다)

### 2. Windows PC에서 실행

1. [Android Platform-Tools](https://developer.android.com/tools/releases/platform-tools)에서 **Windows용 ZIP**을 받아 압축을 풀어줍니다. [실행 파일](start-pixel-felica.cmd)과 [보조 파일](pixel-felica.cmd)도 각각 **Download raw file (↓)** 버튼으로 다운받아서 `adb.exe`가 있는 폴더에 넣어주세요.
2. 휴대폰 **설정 → 휴대전화 정보 → 빌드 번호**를 여러 번 누른 뒤, **설정 → 시스템 → 개발자 옵션 → USB 디버깅**을 켜주세요.
3. 데이터 전송이 되는 USB 케이블로 폰과 PC를 연결하고, PC에서 **`start-pixel-felica.cmd`를 실행**해주세요. 폰에 USB 디버깅 허용 창이 뜨면 **허용**을 누르세요.
4. PC에 `[Y/N]?`이 뜨면 폰이 일본 VPN에 연결돼 있는지 확인한 뒤 **Y**를 눌러주세요. 이때 실행 파일이 Pixel System Service의 저장공간을 지우고 서비스 재시작을 요청합니다.

### 3. 휴대폰에서 결과 확인

처음 오사이후케타이 앱을 열었을 때는 지역 제한 에러가 발생했습니다. 휴대폰을 재부팅하고 일본 VPN에 다시 연결해도 마찬가지였는데, 그대로 2분쯤 기다렸다가 Pixel System Service의 저장공간을 한 번 더 지우고 서비스를 재시작했습니다.

그 뒤 앱을 다시 열었더니 위 사진처럼 앱이 정상적으로 실행되는 것을 확인했습니다.

<details>
<summary>직접 실행한 ADB 명령어 및 로그 확인 방법</summary>

당시 로그에서 `Result='2'`는 일본 외, `Result='1'`과 `ISO=jp`는 일본으로 판정됐을 때 찍혔습니다. 여러 번 시도하셨다면, 마지막 실행 시각 이후의 줄을 확인하시면 됩니다. [실행 로그](logs/logcat.txt)

<img src="screenshots/pixel-system-service-app-info.png" alt="Pixel System Service 앱 정보" width="240"> <img src="screenshots/pixel-system-service-storage.png" alt="실행 파일이 지우는 Pixel System Service 저장공간" width="240">

SKU, Verified Boot, 부트로더 잠금 상태를 확인합니다. 제 폰에서는 차례로 `GM45K`, `green`, `1`이 나왔습니다.

```sh
adb shell getprop ro.boot.hardware.sku
adb shell getprop ro.boot.verifiedbootstate
adb shell getprop ro.boot.flash.locked
```

앱 정보 화면 열기

```sh
adb shell am start -a android.settings.APPLICATION_DETAILS_SETTINGS -d package:com.google.android.pixelsystemservice
```

저장공간 삭제 후 서비스 재시작

```sh
adb shell pm clear --user 0 com.google.android.pixelsystemservice
adb shell am crash --user 0 com.google.android.pixelsystemservice
```

국가 코드 및 로그 확인

```sh
adb shell getprop gsm.operator.iso-country
adb logcat -d -s CountryDetectionService:D PixelNfc:I
```

</details>

## 실험 환경

- PC: Windows 11, PowerShell. Platform-Tools 폴더에서 `.\adb.exe`로 실행 [adb(Platform-Tools) 다운로드](https://developer.android.com/tools/releases/platform-tools)
- 사용한 기기와 장소: 미국에서 구입한 픽셀 11 프로, 미국 현지
- 소프트웨어: Android 17 `CD1A.260618.001.C2`, 순정 부팅 이미지 복원 후 부트로더 재잠금
- VPN: Surfshark 도쿄 서버. Override GPS location은 활성화하지 않음.

## 일본 VPN을 써본 이유?

픽셀 11 시리즈부터는 일본에서도 글로벌 모델을 판다길래 스이카 얘기를 찾아보다가, 일본 기지국 신호를 잡아야 한다는 [글](https://gall.dcinside.com/mgallery/board/view/?id=googlephone&no=27277)을 봤습니다.

그럼 비행기 모드를 켜서 기지국 신호를 못 잡으면 뭘 보고 일본인지 판단할까 싶었습니다.

루팅해서 시스템 앱을 확인해보았는데, 망 국가 코드가 비어 있으면 Google Play 서비스에서 IP로 판단한 국가를 읽어오는걸 확인했습니다.
그래서 일본 VPN을 써보았고, 앱이 열린 뒤 로그를 보니 `COUNTRY_DETECTION_SOURCE_IP_COUNTRY`가 찍혀있는걸 확인했습니다. [당시 로그](logs/logcat.txt)
