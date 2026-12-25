# Spider'Alone

**Spider'Alone** is a standalone Android-focused 3D action-game project. It is separate from Spiderme and is not based on Xenia or emulator logs.

## Engine and target
- Godot 4.5+
- GDScript
- Android export target
- Mobile renderer

## Current direction
- Main menu with an explicit **Play** button
- Third-person hero movement prototype
- Modern, very large city map divided into districts
- Downtown City MegaKit and Low Poly City Kit selected as licensed web asset sources
- Touch-friendly Android controls
- Character models, skins, animations, and audio added only when their licenses permit use and redistribution

## City assets
See [ASSET_SOURCES.md](ASSET_SOURCES.md) for the selected CC0 packs, import folders, and Android optimization plan. The binary packs are not included yet; download and import selected GLB/glTF files into `assets/city/`.

## Run
1. Install Godot 4.5 or newer.
2. Import this repository folder.
3. Open `project.godot`.

## Asset policy
Use original or properly licensed GLB/glTF models, textures, animations, and audio. Keep the relevant license files. This repository does not include Spider-Man-owned characters, trademarks, or copyrighted game assets.

## Android APK build

An Android export preset and GitHub Actions workflow are included:
- Export preset: `export_presets.cfg` (Android API target 37, minimum API 23, ARM64 and x86_64).
- Workflow: `.github/workflows/android-apk.yml`.
- Run it from **GitHub → Actions → Build Android APK → Run workflow**.
- When the job succeeds, download `SpiderAlone-Android-APK` from the workflow run's **Artifacts** section.

The workflow currently exports a **debug APK** for testing. A signed release APK/AAB requires a private release keystore and GitHub Actions secrets. The APK build has not yet been run or device-tested; Android 17 compatibility must be confirmed by installing and testing on an Android 17 device/emulator.
