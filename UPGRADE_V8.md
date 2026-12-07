# YaHUaH YaHUsHa Scripture Adventure — V8

## World and Exploration
Made by YaHUsHa Minded Productions

V8 is an overlay for the working V7 project, not a standalone Godot project or an APK. Upload all seven files to the root of the existing repository. Replace garden_life.gd and retain the other V7 and earlier resources. Keep the known working V7 APK as a fallback.

- Two original broadleaf 3D crown GLBs with folded geometry, normals, vertex colors and double-sided materials (8,832 triangles per variant). The script detects existing tree bases; old foliage remains if crown resources are absent or placement fails. Existing branches and tree collisions are retained.
- A walkable western hill/viewpoint (approx. x=-9, z=7), continuous slope with triangle-mesh collision, stone markers.
- A shallow decorative eastern stream (approx. x=12, z=-6 to 9), animated water shader, rocky banks, bridge with solid deck, ramps and railings. It is not a swimming system or physically simulated water.
- Quiet synthetic loop of water ambience, spatial audio near the bridge. Existing Torah narration and its settings are unchanged; no new human narration is included.
- Adjusted sky, sun and fog; V7 character, animation, controls, five scrolls, progress and golden gate retained unchanged.
- Additional geometry may cost FPS on Android. No Godot import, runtime test, visual preview or APK build was performed locally.

## Checks
The GLB files were reopened and structurally checked with Python. Ogg audio is 11.75 seconds, mono Vorbis. ZIP integrity and the references to the shipped files were checked. The supplied verify_v8.gd is optional and has not been run. The existing CI workflow may not run it automatically. After importing on a fresh user profile, run `godot --headless --path . --script res://verify_v8.gd` to check scene initialization. A successful export alone is not proof of correct rendering or gameplay. Device testing is required.

## Still not implemented
A professional artist-authored character and environment, human studio voices, full open world, villages, climbing, swimming, 120+ books, extended quest/cinematic systems. This is another incremental development version.
