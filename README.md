# Spider'Alone

**Spider'Alone** is a standalone Android-focused 3D action-game project. It is separate from Spiderme and is not based on Xenia or emulator logs.

## Engine and target
- Godot 4.7.2
- GDScript
- Android export target (Android 17 / API 37)
- Mobile renderer

## Current direction
- Main menu with an explicit **Play** button
- Third-person hero movement prototype
- Modern, very large city map divided into districts
- Downtown City MegaKit and Low Poly City Kit selected as licensed web asset sources
- Touch-friendly Android controls
- Character models, skins, animations, and audio added only when their licenses permit use and redistribution

## Main character model

The main playable character loader expects `assets/characters/spider_alone_hero.glb`. Copy the supplied rigged GLB there with that exact filename; see [assets/characters/README.md](assets/characters/README.md). The loader falls back to a placeholder if the binary model is absent. Confirm you have redistribution rights before including the model in public builds.

## City assets
See [ASSET_SOURCES.md](ASSET_SOURCES.md) for the selected CC0 packs, import folders, and Android optimization plan. The binary packs are not included yet; download and import selected GLB/glTF files into `assets/city/`.

## Run
1. Install Godot 4.7.2 or newer.
2. Import this repository folder.
3. Open `project.godot`.

## Asset policy
Use original or properly licensed GLB/glTF models, textures, animations, and audio. Keep the relevant license files. This repository does not include Spider-Man-owned characters, trademarks, or copyrighted game assets.

## Android APK build and releases

The GitHub Actions workflow `.github/workflows/android-apk.yml` now:
- Installs Godot 4.7.2 and its matching Android export templates.
- Installs Java 17 and Android SDK API 37 / Build Tools 36.
- Exports a debug APK for every run and uploads it as `SpiderAlone-Android-APK`.
- Can export a signed release APK and publish a GitHub Release automatically on pushes to `main` or version tags (`v*`) when signing secrets are configured.

### Required GitHub signing secrets

Create a private Android release keystore, encode the keystore file as Base64, then add these repository Actions secrets under **Settings → Secrets and variables → Actions**:

- `ANDROID_KEYSTORE_BASE64`: Base64 content of the keystore file.
- `ANDROID_KEYSTORE_PASSWORD`: keystore password.
- `ANDROID_KEY_ALIAS`: key alias.
- `ANDROID_KEY_PASSWORD`: key password.

Never commit the keystore or passwords into this repository. Without all four secrets, CI still uploads the debug APK artifact, but it deliberately does not publish an unsigned APK as a release.

### Download
- Debug/test APK: GitHub → Actions → latest successful run → Artifacts → `SpiderAlone-Android-APK`.
- Signed release APK: GitHub → Releases, after signing secrets are configured and a push to `main` or a `v*` tag succeeds.

The workflow setup has not yet been proven by a successful run or device test. Install and test the resulting APK on a real Android 17 device before treating Android 17 compatibility as verified. GitHub Releases uploads the APK; it does not silently install updates on players' phones. In-game update delivery or a store-managed update channel needs a separate updater/distribution implementation.
