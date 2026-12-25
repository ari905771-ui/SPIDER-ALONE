# Spider'Alone — City Asset Plan (Godot 4 / Android)

## Target look
Modern metropolitan downtown, designed as a very large open-world map split into districts. The intended art direction is a stylized modern city (not photorealistic yet), with tall downtown towers, mid-rise commercial streets, residential neighborhoods, parks, industrial edges, bridges and traffic routes.

## Selected web asset packs

### 1) Quaternius — Downtown City MegaKit (primary downtown architecture)
- Page/download: https://quaternius.itch.io/downtown-city-megakit
- License: CC0 1.0; commercial use and modification permitted.
- 300+ modular city/environment pieces; GLB/glTF, FBX and OBJ formats.
- Includes seven example buildings. The creator lists Godot 4.5 for the source project.
- The standard ZIP is about 223 MB. The larger source ZIP is about 918 MB and is optional; do not add the full source archive to this game repository.
- Use this pack for the central business district, skyscraper silhouettes, street blocks and landmark buildings.

### 2) Kayque Rotondo — Low Poly City Kit (roads, services and district props)
- Page: https://kkyqr.itch.io/low-poly-city-kit
- Source repository: https://github.com/kayquer/kit-cidade-lowpoly
- License: CC0 1.0; commercial use, modification and redistribution permitted.
- 207 GLB models, 18 categories; each model is at most 1,500 triangles and 150 KB.
- Includes modular roads, avenues, bridges, shops, office towers, public services, parks, vehicles, street furniture and vegetation.
- Use selectively for roads, intersections, parks, service buildings and traffic props. Keep the visual style consistent when combining it with the primary pack.

## Import into this repository

1. Download the two packs from their official pages. The assets are not bundled in this repository yet.
2. In Godot 4, copy only the needed GLB/glTF models and their required textures into:
   - `assets/city/downtown_megakit/`
   - `assets/city/low_poly_city_kit/`
3. Keep each pack's license file and author/source information beside the imported assets.
4. Open `project.godot` in Godot 4.5 or newer and allow the editor to import the models.
5. Use the imported GLB scenes as reusable building/prop scenes. Do not import the full 223 MB or 918 MB ZIP into the Android build; select only the models used in the current districts.

## Large-map and Android rules

- Split the world into districts/chunks; load nearby chunks and release distant ones.
- Use LODs or simpler distant building variants; disable small-prop shadows.
- Prefer shared materials and texture atlases; avoid many unique materials.
- Use collision only on walkable surfaces and important obstacles, not every decorative detail.
- Keep traffic and pedestrians limited by distance to the player.
- Test on an actual Android phone; desktop draw-call or FPS results do not prove mobile performance.
- Build a small vertical slice first (downtown + one residential district) before expanding the full map.

## Current status

This file is an asset acquisition and integration plan. The binary asset packs have **not** been downloaded or committed to the repository, and the game has **not** yet been built or tested on Android.
