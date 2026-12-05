<p align="center">
  <img src="assets/banner.svg" alt="MM2 Universal — PC and mobile controls" width="100%">
</p>

<p align="center">
  <a href="https://github.com/ObsidianWorkss/Murder-Mystery-2/actions/workflows/validate.yml"><img src="https://github.com/ObsidianWorkss/Murder-Mystery-2/actions/workflows/validate.yml/badge.svg?branch=main" alt="Validate script"></a>
  <img src="https://img.shields.io/badge/version-1.0.0--rc.88-7499ff" alt="Version 1.0.0-rc.88">
  <img src="https://img.shields.io/badge/status-release%20candidate-f0bc63" alt="Release candidate">
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="docs/FEATURES.md">Feature guide</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="docs/SUPPORT.md">Support</a> ·
  <a href="CONTRIBUTING.md">Contributing</a>
</p>

# MM2 Universal

A Luau toolkit for Murder Mystery 2 with a bundled WindUI menu, adaptive PC and phone controls, combat assistance, role visuals and movement tools.

**Current build: v1.0.0-rc.88.** **Sheriff → Gun Aim** now offers three distinct gun-trigger behaviors: **Center FOV** (current default, 0–600 px), **Full screen** (any eligible visible opponent), and **Crosshair ray** (only when a real camera-center ray intersects an exposed eligible body part). Every automatic request still uses the original gun path, prediction, bystander and server-timing validation. An optional lightweight **Show gun trigger FOV** setting draws a non-interactive circle aligned with the camera viewport, without adding any render-loop work. Trigger diagnostics now include measured selection cost, scan counts and an estimated frame rate. Existing **semicolon (;)** camera tracking, first-person and shift-lock support, key access, gun cooldowns and emergency stop remain unchanged. See [changelog](CHANGELOG.md).

## Quick start

Run the latest script in a compatible client scripting environment:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/ObsidianWorkss/Murder-Mystery-2/refs/heads/main/main.lua"))()
```

1. Enter your access key when prompted. Keys are supplied by the repository owner; never post them in issues.
2. Equip your gun or knife through the native inventory.
3. Open the menu with **Right Shift** on PC (always available, even when another menu shortcut is saved) or **MM2** on a phone. On phones, **Pages** switches sections.
4. Choose the features you need. Use **End** on PC or **Stop** on a phone to cancel active actions.

The loader follows `main`, so re-run it to receive updates. [`loader.lua`](loader.lua) adds clearer download, compilation and startup errors. For a fixed offline copy, use `main.lua` from a [versioned release](https://github.com/ObsidianWorkss/Murder-Mystery-2/releases).

### Combined PC loader (optional)

Use this single command to load MM2 Universal and the owner's separate keyboard extras without altering the standard `main.lua` loader:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/ObsidianWorkss/Murder-Mystery-2/refs/heads/main/combined.lua"))()
```

Once the normal access-key prompt completes, the combined loader installs **F3** fake death/stand up. The main hub itself supplies **F9** dynamic reach on/off and **F10** hitbox reach on/off with the same native ON/OFF toast as its other hotkeys. The controller only operates with the murderer's knife and an eligible nearby target; its dynamic radius is 5.5–8 studs. It starts OFF until F10 is pressed. **H** remains unchanged, and the main hub menu is on **Right Shift**. Repair Camera is still available from the menu but no longer occupies F10 by default.

The main hub also includes **F2** fake lag walk: it plays your character's normal R15 **run** animation in place rather than the slower walk asset, matching the normal arm motion and playback rate. You can toggle it under **Animations**, where a **0.5x–2x speed multiplier** adjusts animation playback without changing actual movement speed, physics or network conditions. It switches off on death, respawn, emergency stop or unload, and starts OFF with the usual ON/OFF toast. Whether another player sees it depends on animation replication and asset permissions.

**F1** toggles **Sheriff shot dodge** in **Murderer → Sheriff Dodge**. When you are the **Murderer in Classic mode**, it anticipates danger from a living Sheriff/Hero with an **equipped gun**, within 48 studs, facing your character across a clear line of sight. It then asks the existing collision-tested **Auto Juke** controller for an evasive move. It pauses for menus, lost focus, conflicting movement, or cooldowns, and stops on Emergency Stop, unload, or settings reset. This **does not detect a bullet being fired** or guarantee evasion: character facing is an imperfect proxy for the opponent's actual camera aim.

To remove just the combined extras without unloading the main hub, run `getgenv().MM2CombinedExtras.Stop()`. To turn the hub's reach controller off, use F10 or `getgenv().MM2Assist.ReachControl.SetEnabled(false)`.

### If the menu does not appear

Use the full [`loader.lua`](loader.lua) rather than a partial script or an old 11 KB combined hub. The console should say `MM2 Universal ... ready` after the menu initializes. `MM2: waiting for access key` means the key dialog must be completed first; a closed dialog does not load the features. If it says `ready` but the menu is hidden, use **Right Shift** or call `getgenv().MM2Assist.ShowMenu()` explicitly. Inspect `getgenv().MM2Assist.GetStartupDiagnostics()` to distinguish an initialized UI, a destroyed menu, and a superseded script instance. Console messages from other hubs do not prove that MM2 Universal loaded or failed.

### Requirements

| Capability | Purpose |
| --- | --- |
| Compatible Luau client environment | Runs the bundled script; support varies by device and executor. |
| `loadstring` and HTTP access | Required by the online loader. |
| Local file APIs | Optional; remember a valid key and save settings. |
| Clipboard and simulated touch APIs | Optional; availability appears in the support report. |

## Features at a glance

For a separate script with no UI, see the [standalone currency farm](docs/AUTO_FARM.md). Ground paths are the default; a separate loader selects experimental prone/noclip underground tweens with 48 studs/second travel and slower pickup stages. Includes pickup retries, role-opponent avoidance, server-confirmed full-bag resets and unlimited reconnect retries with increasing delays when resume APIs are supported. The buyer discovers the active event's collectible currency and crate prices: the current Halloween box costs 600 Candy. It can spend the existing selected currency balance with no session-time, spending, crate-count or godly cap. It never buys premium currency or substitutes keys/Gems/Robux. An optional [low-graphics loader](docs/AUTO_FARM.md#low-graphics-farming) requests 3D-off and a restorable 20 FPS cap where supported. It does not launch clients or establish a 99-player capacity. There are 171 farm checks alongside the main script's 1,114. Long native sessions remain unverified; movement can still trigger position rejection.

| Area | Included |
| --- | --- |
| Combat | Gun aim, predicted knife throws, separate gun/knife triggerbots, aura, explicit Kill all actions and result counters. |
| Phone controls | Default Invis, Speed, Trigger and Aura shortcuts; More and Stop; draggable controls and compact landscape layouts. |
| Visuals | Role ESP, dropped-gun ESP, X-ray, optional status cards and display presets. |
| Halloween modes | Zombie/Survivor and Freezer/Runner role colors, mode-aware weapon targeting, event guidance and shared round detection. |
| Streamer mode | Experimental Windows companion mirrors supported 2D UI into a separate capture-excluded overlay; manual setup and clip verification required. |
| Movement | Speed, jump, fly, noclip, knife dodge, anti-fling and animation packs. |
| Session tools | Protected-player lists, saved preferences, equip recovery, repair controls and support reports. |

The [feature guide](docs/FEATURES.md) documents exact settings, default states, pause conditions, cooldowns and experimental behavior.

**Server outcomes are not guaranteed.** The server decides whether damage, range, movement and other requests are accepted. Sent requests and observed eliminations are reported separately. Passing local tests does not establish live device compatibility or server acceptance.

## Controls

| Action | PC default | Phone |
| --- | --- | --- |
| Open / close menu | Right Shift | MM2 |
| Equip / holster | 1, native inventory | Native weapon icon |
| Fire / stab | Left click | Fire / Stab |
| Throw knife | E or right click | Throw |
| Emergency stop | End | Stop |
| Universal triggerbot | T | Trigger |
| Camera lock on murderer | Semicolon (;) | PC only |
| Invisibility | F8 | Invis |
| Speed boost | G | Speed |
| Kill aura | K | Aura |
| Knife dodge | Unbound; Settings → Combat keys | More → Dodge |
| Streamer mode | F4; Windows companion required | Windows only |

Keys can be changed in **Settings**. See [all controls and reserved keys](docs/FEATURES.md#controls).

### Designed for phones

The full menu starts closed, and the instruction card is hidden by default to leave the inventory clear. The shortcut dock is visible without enabling invisibility, speed, triggerbot or aura. **More** contains Fly, Noclip, Dodge and Kill all.

Use **Settings → General** to reset button positions or change phone startup preferences. Instructions can be enabled under **Visuals → HUD & Alerts**. Layout geometry is tested in portrait and landscape; actual touch rendering is still a live check.

## Documentation

| Resource | What it covers |
| --- | --- |
| [Feature guide](docs/FEATURES.md) | Full behavior, requirements, controls and troubleshooting. |
| [Windows streamer setup](docs/STREAMER_MODE.md) | Companion build/start, OBS source settings, recovery and known capture limits. |
| [Support](docs/SUPPORT.md) | Recovery steps and reproducible bug reports. |
| [Changelog](CHANGELOG.md) | Version-by-version changes. |
| [Validation](tests/VALIDATION.md) | Automated results and specific live observations. |
| [Release checklist](docs/RELEASE_CHECKLIST.md) | Checks still required before a stable release. |
| [Contributing](CONTRIBUTING.md) | Repository layout, development workflow and pull requests. |

## Development

Python 3 and Luau **0.739** are used for local validation:

```sh
luau-compile --null main.lua loader.lua
python tests/run.py --luau /path/to/luau
python tools/package.py --output dist
```

GitHub Actions compiles both scripts, runs the regression suites and verifies the release archive. A separate Windows job builds and tests the companion without opening its window. The workflow pins the Luau source revision. Packaging uses an explicit file list and produces `MANIFEST.json` and `SHA256SUMS.txt`; local keys, generated connection tokens and repository metadata are excluded.

## Support and attribution

[Report a bug](https://github.com/ObsidianWorkss/Murder-Mystery-2/issues/new?template=bug_report.yml) or [suggest an improvement](https://github.com/ObsidianWorkss/Murder-Mystery-2/issues/new?template=feature_request.yml). Include the build, device and reproduction steps. **Settings → Copy support report** collects diagnostics without access keys or player identities.

The bundled WindUI and Footages Icons copyright and license notices are preserved. See [third-party notices](THIRD_PARTY_NOTICES.md) before redistributing the bundle.
