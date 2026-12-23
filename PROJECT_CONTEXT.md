# ANTON HORROR — PROJECT HANDOFF

Last updated: 2026-12-23 (maintenance pass 4)

## Purpose
A first-person 3D horror/sandbox game for Android, made with Godot 4.3. Working title: **АНТОН: БАБУШКА И ДЕД**. The player controls Anton in a two-storey family house. Household interactions increase chaos/anger; grandparents react and can chase the player. Hiding is part of the loop.

## Canonical repository
- GitHub: https://github.com/fanatzrya-hash/Anton.horror
- Default branch: `main`
- Godot project directory: `Anton-Horror/`
- Main scene: `Anton-Horror/scenes/main.tscn`
- Main gameplay script: `Anton-Horror/scripts/game.gd`
- Player controller: `Anton-Horror/scripts/player.gd`
- Grandparent NPC: `Anton-Horror/scripts/grandparent.gd`
- Procedural audio: `Anton-Horror/scripts/audio_manager.gd`
- Android export preset: `Anton-Horror/export_presets.cfg`
- CI workflow: `.github/workflows/anton-horror-apk.yml`

The previous repository was `fanatzrya-hash/abysside`. Only the Anton-Horror folder and its workflow were removed there; unrelated content in that repository was intentionally left alone. Do not move the game back there.

## Engine and build configuration
- Godot 4.3 stable, GDScript, 3D, GL Compatibility renderer.
- Android target: ARM64 only; package ID: `org.openai.antonhorror`.
- Android CI uses Java 17, Android platform 34, Build Tools 34.0.0, NDK 23.2.8568313, CMake 3.10.2.4988404, and Godot 4.3 export templates.
- Workflow exports a debug APK to `Anton-Horror/build/Anton.apk` and uploads it as artifact `ANTON-Android-APK`.
- Run CI from GitHub Actions → **Build ANTON Android APK** → Run workflow, or push a change under `Anton-Horror/**`.

## Current gameplay implemented
- Procedurally generated two-storey house with living room, kitchen, dining area, stairs, upstairs bedroom, windows, lamps, furniture and decorations.
- First-person camera and movement; keyboard and touch movement controls.
- Grandma and grandpa NPCs with idle wandering, anger response and direct pursuit.
- Interactable vase, cabinet, hiding place, faucet, TV and drawer.
- Anger/chaos HUD, prompts, spreading-water visual, caught/game-over overlay.
- Procedural ambient audio using AudioStreamGenerator.
- Main menu and basic settings dialog.
- Keyboard E interaction and H hide controls are present. H and the mobile hide button now require proximity to a hiding prop; exiting a hiding place is allowed from inside.

## Current known limitations / quality status
This is still a playable prototype, not a finished production game. The house, NPCs and props are mostly primitive/procedural meshes. There are **no imported third-party character models, environment packs, or PBR texture packs yet**. Do not claim otherwise. Visual quality needs a deliberate art pass: coherent materials/textures, stronger lighting/post-processing, better character silhouettes/animations, audio cues, UI scaling and mobile performance testing.

NPC pursuit currently uses direct movement toward the player, not a full NavigationAgent/pathfinding system. Test whether they get blocked by walls/furniture. Touch controls use fixed screen positions and need testing across aspect ratios/resolutions. The game has not yet been verified on a physical Android device. The upper floor was previously blocked by a continuous collision floor; it has now been split around the staircase. This layout change still needs an in-game navigation test.

## CI history and active issue
Latest inspected workflow run before the current maintenance commit:
- Run ID: `51393409287`
- URL: https://github.com/fanatzrya-hash/Anton.horror/actions/runs/51393409287
- Android toolchain setup: passed.
- Godot template installation: passed.
- Project import: passed.
- Headless main-scene smoke test: passed.
- APK export on run 51394057261: failed because `gradle_build/min_sdk` and `gradle_build/target_sdk` were set while `gradle_build/use_gradle_build=false`. Godot reported that these SDK overrides are only valid when Gradle Build is enabled.
- The debug-keystore fields are now all empty together, avoiding the earlier mixed-configuration error.

Maintenance fixes in this pass: removed unsupported SDK override fields; added the Java/Android SDK paths to a correctly structured `EditorSettings` resource in CI; added explicit checks for the debug/release Android export templates. The export still failed with a blank Godot configuration error. Investigation found a Godot Android export validation issue associated with ETC2/ASTC texture import being disabled; `rendering/textures/vram_compression/import_etc2_astc=true` has now been enabled in `project.godot`. **This diagnosis and fix must be validated by a new Actions run; do not state that APK export works until the workflow succeeds and the artifact is visible.**

## Safe asset sourcing
Potential sources for future assets:
- https://polyhaven.com/ — CC0 textures/HDRIs.
- https://kenney.nl/assets — inspect the specific pack's license.
- https://godotengine.org/asset-library/ — inspect each asset's license and compatibility.

Before importing any asset, verify license, keep the license/attribution file in the repo, note the asset's origin in a credits file, and confirm Godot 4.3 compatibility. Do not download random models from unverified sources or assume all assets are free for redistribution.

## Working rules for the next assistant/session
1. Read this file first, then inspect the latest commit and current workflow status; this note can become stale.
2. Work only in `fanatzrya-hash/Anton.horror` unless the owner explicitly changes the target.
3. Before editing a file, fetch its latest contents and SHA. Use the current SHA for GitHub updates.
4. After every build-related change, inspect the GitHub Actions run and logs. Fix the actual first failing step; do not guess.
5. Do not report a successful APK until a successful workflow run and uploaded artifact are confirmed.
6. Do not describe procedural placeholder meshes as imported/ready-made assets. Prioritize a stable build, then improve art and gameplay in small testable commits.
7. Preserve the game's first-person horror/sandbox concept and the two-grandparent premise.

## Immediate next steps
1. Verify the debug-keystore configuration fix by running the Android workflow.
2. If export passes, download/inspect the APK artifact and record its size/build run here.
3. Test keyboard interaction/hide and touch controls; fix input/layout issues.
4. Add proper NPC navigation and collision-aware pursuit.
5. Plan a licensed art pass (materials, textures, models, animations) and include asset licenses/credits.
6. Test on a real Android device and profile performance before calling the game release-ready.
