SPIDER'ALONE MAIN CHARACTER MODEL

Exact required path:
res://assets/characters/spider_alone_hero.glb

Copy the supplied spider_alone_hero.glb file into this folder in the repository root. Godot 4.7.2 imports GLB files automatically when the project is opened/headless-imported. The main scene loader already references this exact path and displays a fallback capsule if the GLB is missing.

IMPORTANT: The APK contains the actual 3D character only when the binary GLB is committed to GitHub before the Android export job starts. A text-only commit or a missing file cannot package the 3D model. After adding the GLB, push to main and let Build Android APK finish; then inspect the APK in-game on a device.
