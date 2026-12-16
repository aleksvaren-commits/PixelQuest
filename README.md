# Pixel Quest — Android Platformer

A small, offline 2D pixel-art platformer starter project built with Godot 4.x.

## Included in this first playable build
- Android landscape layout (960×540 logical viewport)
- Three short worlds with scrolling camera
- Player movement, jumping and collision
- Coins, patrolling enemies and a level exit
- Lives, score and simple victory/game-over states
- On-screen touch controls
- Keyboard and common gamepad/D-pad input actions
- Procedurally drawn pixel-style artwork (no external asset dependencies)

## Controls
- Keyboard: A/D or arrows to move, Space/Up to jump, Esc to pause
- Gamepad: D-pad left/right, button 0 to jump
- Touch: left/right and JUMP buttons on screen
- Android remote: map its D-pad and OK/Enter keys to `move_left`, `move_right`, and `jump` in Godot's Input Map if the remote sends non-standard key codes.

## Open and run
1. Install Godot 4.x (4.3 or newer recommended).
2. Import this folder's `project.godot`.
3. Press F6/F5 to run the project.

## Android APK export
1. Install Android Studio / Android SDK and configure the Android SDK paths in Godot Editor > Editor Settings > Export > Android.
2. Install the matching export templates from Godot Editor > Manage Export Templates.
3. Add an Android export preset (Project > Export).
4. Set package name, version and signing configuration.
5. Export a debug APK for device testing.

This archive contains the Godot source project, not a prebuilt APK. The APK must be exported using a configured Godot Android toolchain.

## Current prototype limitations / next development pass
- Enemy collision is intentionally simple and should be tested on-device.
- Levels are currently defined in `scripts/game.gd`; next pass should move them into editable scene/resources.
- Add sound, settings, persistent save data, checkpoints, and a proper title/pause menu.
- Tune touch UI sizing and remote key mapping on the target Geckotouch panel.

## Automated GitHub Actions build

The repository includes `.github/workflows/android.yml`.

- Every push to `main` starts an Android debug APK build.
- A manual `workflow_dispatch` trigger is also available in the Actions tab.
- The resulting APK is uploaded as a workflow artifact for 14 days.
- A temporary debug signing key is generated during the run; repository secrets are not required.
- The export preset targets Android ARM64, minimum API 23 and target API 34.

After pushing the project to GitHub:
1. Open the repository's **Actions** tab and enable workflows if prompted.
2. Push a commit to `main`.
3. Open the completed **Build Android APK** run.
4. Download `PixelQuest-Android-<run number>` under **Artifacts**.

This is the initial CI configuration and has not yet been executed against your GitHub repository. If the run fails, share the failed Actions log so the export configuration can be corrected.
