# YaHUaH YaHUsHa Scripture Adventure — V6 | Mesh & Materials
Made by YaHUsHa Minded Productions

## Upload
Extract ScriptureAdventure-V6-Mesh-Upgrade.zip and upload **all 13 files directly into the root of the existing V5 GitHub repository** (not a folder). Replace character_visual.gd and garden_life.gd. Keep all other V5 files including game.gd, player.gd, touch_controls.gd, environment.gd, project.godot, v5_icon.png, existing textures, scroll audio, and .github/workflows/android.yml.

## New
- Seven original glTF 2.0 binary model files: sculpted head with shaped jaw, nose and ears, individual coiled hair details, beard and eyes; textured fitted robe; two folded sleeve meshes; separate left and right hands with fingers; three-layer mountain landscape.
- Embroidered 1024 x 1024 woven robe texture embedded in the GLB and two separate 512 x 512 seamless terrain textures.
- Existing elbow and knee animations, four independent tzitzit, Torah and protection effects retained. Added mild body sway while walking.
- The distant ridge geometry is replaced only if the new mountain asset loads successfully. Existing world floor and collisions remain unchanged.
- All added visual assets use dynamic resource loading so missing optional models or ground textures fall back to earlier graphics rather than prevent the game script from loading.
- Existing V5 audio choice, five rolls, quiz, save and touchscreen controls are not replaced. No new human narration is included.

## Validation
The seven GLB files have been loaded with trimesh, checked for valid glTF 2.0 headers, finite geometry, and vertex normals. Both PNGs were decoded and checked. The ZIP was checked for completeness and CRC integrity. The V5 source used for the two replacements is the prior delivered V5 package. Godot is not installed here and network access to its releases is unavailable, so V6 has NOT been imported, run, compiled to APK or tested on Android. Existing workflow exports after upload. Inspect the logs for SCRIPT ERROR / Parse Error / Failed to load script and test on phone; success alone does not prove scene initialization. For an optional headless import/scene check after editor import, run `godot --headless --path . --script res://verify_v6.gd` in a clean user profile (no saved scroll progress). This script is included but the existing workflow does not automatically invoke it.

## Remaining work
These are generated art assets, not manually sculpted and fully skeletal- or facial-rigged studio-grade character assets. Animation still uses the existing articulated nodes. Distant mountains are decorative, not new playable terrain. Full 120+ book campaign, professionally acted voice-over, villages and dialogue, extensive puzzle and climbing systems, and polished mobile gameplay remain unfinished.
