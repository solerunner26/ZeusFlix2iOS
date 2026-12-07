# ZeusFlix for iPadOS & iOS (`ZeusFlixIOS`)

Native Swift + SwiftUI v1 app for **iPad mini (8.3", A17 Pro)** and **iPhone** styled with the **Soft / System** design language (Ivory `#F3F0EA`, Cobalt `#1456E8`, Sky `#5B9BF2`, Mist `#D7DCE3`, Charcoal `#24262B`), with English, Hindi (`hi`), and Gujarati (`gu`) localization.

## Build Without a Mac (Windows + GitHub Actions + Sideloadly)
1. Push this `ZeusFlixIOS` folder to a GitHub repository from Windows (make sure `.github/workflows/build-ios.yml` is included).
2. Open the **Actions** tab on GitHub — the **Build ZeusFlix iOS/iPadOS (.ipa)** workflow automatically runs on a cloud macOS runner, generates the Xcode project with `xcodegen`, resolves `KeychainAccess` and `Nuke`, and outputs **`ZeusFlixIOS.ipa`**.
3. Download **`ZeusFlixIOS-ipa`** from the completed workflow's **Artifacts** section on Windows and unzip it to get `ZeusFlixIOS.ipa`.
4. Open **Sideloadly** on Windows, connect your iPad mini via USB-C, drag in `ZeusFlixIOS.ipa`, enter your Apple ID (Sideloadly signs the unsigned `.ipa` for you), and click **Start**.
5. On your iPad mini:
   - Enable **Settings → Privacy & Security → Developer Mode** (once, then restart).
   - Trust your Apple ID under **Settings → General → VPN & Device Management**.
