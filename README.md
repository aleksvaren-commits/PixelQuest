# Pixel Quest

Clean starter project for a 2D pixel-art platformer built with Godot 4.3.

## Project contents

- `project.godot` — Godot project configuration.
- `export_presets.cfg` — Android ARM64 debug export preset.
- `scenes/main.tscn` — main game scene.
- `scripts/game.gd` — worlds, platforms, coins, enemies, HUD and touch controls.
- `scripts/player.gd` — player physics, jumping and camera.
- `scripts/coin.gd` — collectible coins.
- `scripts/enemy.gd` — platform-aware enemy AI for slimes, zombies and skeleton archers.
- `.github/workflows/android.yml` — automatic Android APK build on every push to `main`.

## Controls

- Keyboard: A / D or arrow keys to move; Space / Up to jump; Esc to pause.
- Gamepad: D-pad left/right; button 0 to jump, button 2 to use the sword, button 3 to shoot an arrow, button 1 to throw a bomb.
- Touch: left/right, jump, sword, bow and bomb buttons; movement and attacks can be combined with multiple fingers.
- Keyboard: F — sword, G — bow, H — bomb.
- Android remote: the remote must send standard arrow/Enter/Space key events or be mapped in the Godot Input Map.

## Build locally

1. Install Godot 4.3.
2. Install matching Godot export templates.
3. Open this folder in Godot.
4. Run the project with F6 or F5.

## GitHub Actions Android build

The workflow runs automatically on each push to `main`.

1. Create an empty GitHub repository named `PixelQuest`.
2. Upload the **contents** of this folder to the repository root (do not upload the enclosing `PixelQuest_Clean` folder as a nested directory).
3. Confirm that `project.godot`, `export_presets.cfg`, `scenes/`, `scripts/` and `.github/` are at the repository root.
4. Set the default branch to `main`.
5. Open the Actions tab and enable workflows if GitHub prompts you.
6. Push a commit. The workflow should start automatically.
7. When the workflow succeeds, open the run and download the APK from Artifacts.

The workflow creates a temporary debug keystore on the GitHub runner. It is not a release signing key and is not stored in the repository.

## Important

This archive is a clean source project and CI configuration. The GitHub Actions workflow has not been run against the user's repository in this conversation. The first run is the validation step; if it fails, share the complete log from the failed step.


## Pixel Quest — боевое обновление

В этой версии добавлены:
- ближняя атака мечом (клавиша F и экранная кнопка «МЕЧ»);
- здоровье персонажа на 10 единиц и краткая неуязвимость после попадания;
- три вида противников: слизень, зомби и скелет;
- здоровье противников и награда за победу;
- многослойный параллакс-фон;
- русские подписи HUD и кнопок.

Управление: A/D или стрелки — движение, Space — прыжок, F — атака, Esc/Back — пауза.

Сборка Godot 4.3 / Android выполняется прежним workflow GitHub Actions. После загрузки файлов в репозиторий проверьте сборку и игровой баланс на устройстве.


## Weapon system

- Sword: short-range attack, unlimited use, cooldown.
- Bow: up to 10 arrows, fired in the direction the player faces. Arrows damage enemies and disappear when they hit a target or the environment.
- Bomb: up to 3 bombs. A bomb bounces on the ground, then explodes after a short fuse and damages enemies within its blast radius.
- Ammo is displayed in the HUD. A new life/world load starts with the default ammo supply.
- Touch controls use independent finger tracking, so one finger can hold movement while another activates a weapon.


## Enemy roles

- Slime: basic ground patrol enemy.
- Zombie: tougher enemy that detects and chases the player at close range.
- Skeleton: ranged enemy that stops to fire aimed arrows when the player is within range.
- Enemies display a small health bar and flash when hit. Defeating tougher enemies awards more coins.


## Enemy testing and world progression

The first world is now a flat training arena with all three enemy types placed close to the starting area. This makes it possible to test melee attacks, arrows, bombs and enemy projectiles without completing the campaign first.

- Slimes patrol and turn back at platform edges.
- Zombies pursue the player but stop rather than walk off a ledge.
- Skeleton archers hold their position and shoot at the player from range.
- The previous three campaign worlds follow the training arena; the HUD shows the current world and total count.


## Visual style update

- PixelQuest voxel-inspired hero and enemy rendering pass.
- Block-style main menu and custom SVG application icon.
- Android build verification for the current visual update is tracked in GitHub Actions.
