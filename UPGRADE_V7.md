# YaHUaH YaHUsHa Scripture Adventure — V7
Made by YaHUsHa Minded Productions

## Installation (existing V6 project)
Extract the ZIP and upload all six files directly into the repository root. Replace `character_visual.gd` and `garden_life.gd`. Keep all V6 files, the existing game and controls, audio, project.godot, and Android workflow. The new character falls back to V6 if its model, skeleton or required animation clips cannot load. The mountains fall back to V6 if their new resource is absent. Do not remove the earlier GLB models.

## New
- One original glTF 2.0 skinned character (18 joints, 42,082 vertices, 81,240 triangles, 15 material primitives). Four embedded clips (idle, walk, run, airborne) with 72 total tracks, blended by the game script. Continuous shoulder-to-wrist cloth, weighted joints, torso and hip weights, smaller eyes with eyelids, adult body proportions, separate fringe bundles, detailed sandals and bound Torah. Includes a 1024x1024 woven purple/gold texture. Motion is still procedural keyframe animation, not motion capture.
- New three-layer textured mountain scenery, 109,056 triangles with weathered ridges and gullies. Updated lighting and ground color. These are decorative distant mountains, not new playable terrain.
- Keeps the working V6 chapter, pickups, quiz, saved progress, touchscreen controls, and V5 audio choice. No new human narration is included.

## Validation
Checked both GLB headers, embedded PNGs, buffer ranges, geometry and normals, skin weights, 18 inverse bind matrices, unit rotation quaternions, and all four animation timelines. A local static mesh preview was inspected; it was not a Godot render. The ZIP was checked for integrity. Godot 4.4.1 is unavailable in this environment and the game has NOT been imported, run, exported or tested on Android for V7. Previous V6 import preview texture errors occurred in Godot's dummy renderer; the V6 phone screenshot showed the scene running. V7 must be checked independently.

The included `verify_v7.gd` is an optional runtime smoke test after editor import, on a fresh user profile: `godot --headless --path . --script res://verify_v7.gd`. It checks the imported skeleton, four animations, scene, player, journal, gate and scroll count. The current Android workflow does not invoke this script automatically. A green build alone cannot certify correct rendering or gameplay. Keep the existing working V6 APK as fallback.

## Remaining work
This is generated stylized art with a real skeletal rig, not a fully hand-sculpted professional character, and the animations are not mocap. The 120+ book campaign, human voice recordings, villages and dialogue, climbing, advanced puzzles, full open world and cinematic scenes are not implemented by this update.
