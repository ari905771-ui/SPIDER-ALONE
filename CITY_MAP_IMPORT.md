# Supplied city map — import and material compatibility report

## File inspected
- Uploaded file: `map_-_streets_of_crime_car_thief_3d.glb`
- GLB 2.0, approximately 31.4 MiB
- 6,237 nodes, 3,232 meshes, 69 materials, 62 embedded PNG textures
- The GLB embeds its own texture images and references them through its own glTF material table.
- Source metadata inside the GLB:
  - Title: Map - Streets of Crime: Car thief 3D
  - Author: Villanueva-Jonatan-32621
  - Source: https://sketchfab.com/3d-models/map-streets-of-crime-car-thief-3d-2afcafcc677843ffbfb75bc6609425b0
  - License: CC BY 4.0

## Texture conflict prevention
The map should be imported as one GLB scene, not unpacked into the project's global material folder. This keeps its 69 materials and 62 embedded textures attached to the imported scene and avoids replacing or renaming the starter character's materials. Do not assign a project-wide material override to the imported map. If materials are extracted later, keep them in a dedicated subfolder and use unique names.

## Install path
Copy the uploaded file into the project at:

`assets/maps/map_streets_of_crime.glb`

Godot 4 will import the GLB as a scene. The project loader checks for that exact path and instantiates the map as a child of `CityMap`.

## Android performance warning
This is a substantial scene (3,232 meshes and 6,237 nodes). Its 31.4 MiB source size is not the final Android memory cost: imported textures and mesh resources can use more memory at runtime. Before shipping, profile on a real Android device, reduce texture sizes where needed, create LODs, disable unnecessary shadows, and split distant districts into streamable chunks. Do not assume this full scene is mobile-ready until it is tested.

## Attribution
Credit the original creator and include the CC BY 4.0 license notice in the game's credits. If the asset is modified, indicate that changes were made. The original license and source URL are embedded above for traceability.

## Status
The GLB was inspected in this conversation. The project loader and import instructions are committed separately. The binary GLB itself is not committed to GitHub by this change; it must be copied into the install path above before the map appears in-game.
