# Scripture Adventure V9 — Torah review and Barashyt 2
Made by YaHUsHa Minded Productions

Upload all eight files to the root of the current V8.1 repository. Replace game.gd; keep all existing files. The five b2_scroll files are new chapter-specific offline Dutch synthesized fallback audio, not professional voice recordings. The existing Android TTS preference remains available, and optional human recordings can later be added as voice_b2_1.ogg through voice_b2_5.ogg.

- Five different questions per chapter, each linked to its own scroll. The review button opens the correct passage summary and offers repeat audio without collecting it again. Wrong answers do not erase correct answers already given.
- The Torah journal is a fixed-size scaled panel with a scrollable contents area.
- Walking through the unlocked chapter 1 gate saves completion and loads chapter 2. Existing completed saves show a Begin Barashyt 2 button. Each chapter saves independently. Chapter 2 has five new pickups, summaries, marker locations, and questions, using the existing V8 garden and character; this is not yet a new open world or a complete literal translation. Chapter 3 is not implemented.
- Existing V8.1 graphics and controls are unchanged.
- Optional smoke test: on Linux run `XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --script res://verify_v9.gd` after importing the project. Test is included but has not been executed in this environment. It must not be used on a real player profile.

Validation: archive and audio files checked; no Godot executable available locally. Android compilation and runtime are not verified. Build via existing GitHub Actions. The existing build workflow does not automatically invoke the optional smoke test.
