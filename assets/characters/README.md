# Main character model

The playable character loader expects the rigged GLB at:

`assets/characters/spider_alone_hero.glb`

Copy the supplied `avengers_doomsday_spiderman__rigged.glb` into this folder and rename it to `spider_alone_hero.glb`. Godot imports it as a scene at startup. The main character script scales the imported model to approximately human height, attaches the gameplay collision capsule, and starts the first embedded animation if an AnimationPlayer is present.

The GLB currently supplied to the chat was inspected: glTF 2.0, one skin/skeleton, three meshes, and four embedded animation clips. The binary itself still needs to be added to this repository at the exact path above; this note and loader do not contain the model bytes.

Only distribute the model in builds if you have the rights/permission to redistribute its character design and source asset.
