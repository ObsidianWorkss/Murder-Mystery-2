# Feature guide

[Overview](../Readme.md) · [Support](SUPPORT.md) · [Validation](../tests/VALIDATION.md)

Detailed behavior and controls for **v1.0.0-rc.90**. Experimental actions remain subject to server validation.

## Halloween and event modes

The shared game context reads the actual `GameMode`, current player data and character state. It recognizes Classic, Infection and FreezeTag instead of treating every knife holder as a murderer. Limited-time modes leave `GameMode` on Classic, so the `CustomGameMode` value inside the round map is read as well. Round maps can use Base or Map geometry, Spawns, SpawnPoints or team spawns, and bounded nested containers. Lobby/character models are excluded, removed geometry stops qualifying immediately and bounds are cached rather than recomputed for each target.

| Mode | Roles and colors | Automatic weapon eligibility |
| --- | --- | --- |
| Classic | Murderer red, Sheriff/Hero blue, Innocent green | Owned gun targets the known murderer; murderer knife targets eligible opponents. |
| Infection | Zombie lime, Survivor blue | Survivor gun targets zombies; zombie knife targets survivors. A replicated Zombie conversion immediately overrides an older Survivor row. |
| FreezeTag | Freezer ice blue, Runner green | A Freezer's owned gun/knife targets runners. Known frozen runners are excluded from new attacks; frozen state alone does not hide a living character from ESP. |
| Snowball Fight | Red Team red, Blue Team blue | Owned knife or gun targets the other team only. ESP marks the other team only. Kill aura starts off and reaches 30 studs. |
| Toy Shop | Murderer red, Innocent green | Same as Classic. The pads also offer the same map as a normal round. |
| New limited-time modes | By the roles the server sends | Two teams play like Snowball Fight, a Murderer plays like Classic. Other roles are not guessed. |
| Unknown | Neutral gray | Script weapon takeover/automation is refused until a supported role is known; native handlers are retained or restored. No Classic target policy is guessed. |

The same context feeds role ESP, gun ESP visibility, threat warnings, aim and triggerbots, aura/contact reporting, Kill all eligibility, HUD status, loaded-map teleport selection, fling bounds and tactical map destinations. Automatic weapon targeting rejects same-team event players and rechecks conversion before contacts/shots. This does not make an unarmed Runner able to shoot or grant another role's weapon.

Triggerbot control safeguards: a gun shot's cooldown remains in force even if its local weapon handler is recreated, including native manual pass-through shots. Disabling knife triggerbot, switching away from the game, opening menu/chat input, or unloading permanently cancels the pending automatic blade-contact window; rapid re-enabling cannot revive that old swing, while a new manual stab retains its own path. The gun trigger FOV indicator is hidden while P-mode ignores the normal Center FOV restriction. An absent crosshair anchor refuses selection without a raycast. These are local opt-out and input checks, not stronger server hit registration.

**Zombies cannot throw knives:** the native knife client explicitly blocks that action, and this script follows it. Use the existing stab path when you own the knife; server acceptance of aura/reach remains separate. Freeze Tag freezes are not treated as confirmed kills. Existing extended-range and damage limitations still apply.

Event ESP labels keep the actual role, including in clean and companion views. Living rigs with a head or torso can remain visible during incomplete root replication; stale combat death flags do not hide a healthy rig. Combat still requires its root, current eligibility and the normal readiness checks. Weapon synchronization, player ESP, threats, gun ESP and pickup update independently so an error in one does not prevent the others from refreshing.

When the MM2 Ghost/Invisibility perk makes a living player's body fully transparent, ordinary Roblox Highlights may vanish. **Player ESP** now adds an always-on-top colored root outline for that temporarily invisible rig while retaining the name label and role color. It removes the extra outline when visibility returns, when ESP is disabled, during Streamer Mode or after the character disappears. This is a visual fallback for replicated character parts, not a way to locate characters the game has stopped replicating.

The Home session line includes the mode. Support diagnostics expose aggregate map/row readiness and your role, `Visuals` counts for eligible rigs and attached visuals, and `Updates` health/error counters for each guarded feature. Rule guidance handles event opponents/threats; the Classic-trained Sheriff actor is not run for event modes. Existing Murderer/Sheriff controls remain the knife/gun settings pages.

Role-based fling groups map Murderer/Sheriff to Zombie/Survivor or Freezer/Runner, and Opponent selects the opposite group. The role-reveal preview uses bounded event team lists while preserving protected/local-player exclusions and its manual send button/cooldown. No chat is sent automatically.

The previous rc.43 build initialized in a live **Classic** round with seven attached player visuals and automatic gun requests. The rc.44 aim improvements and rc.45 triggerbot rejected-scan optimization pass offline checks; rc.45 live hit accuracy and real FPS impact have not been measured. Automated fixtures cover the two event modes and multiple map layouts, but live Infection/FreezeTag rendering and combat checks are still required. Unsupported modes and mode-specific server rules are not claimed compatible.

## Windows streamer mode

The optional Windows companion mirrors supported 2D HUD into its own capture-excluded window while preserving the original controls' input hitboxes. It requires manual startup and a private generated connection file; a saved recording has not yet been verified. F4 toggles the mode, including while the menu is open, unless an existing saved binding already uses F4. Rebind under Settings → Visual keys. Typing and processed input remain guarded.

The mode suppresses native script ESP in favor of projected companion boxes/labels, and suspends X-ray/tactical hints without changing their preferences. Character invisibility is unchanged. World UI, 3D previews and some styling cannot be mirrored; do not assume every HUD element or crosshair disappears. See [setup, recovery and capture limits](STREAMER_MODE.md).

## Combat assistance

| Setting | Behavior |
| --- | --- |
| Aim assist | Master switch for weapon assistance. Enabled by default. |
| Gun aim | Redirects a shot toward a clear body point on an eligible opponent for the current mode, including targets outside the camera view. Fully transparent or non-queryable body parts are excluded, consistent with native MM2 weapon raycasts. Valid opaque center-body targets take precedence over narrow limbs. If no assist target qualifies, a manually initiated gun click still follows the native cursor; excluded-player protections remain active. |
| Hybrid gun raycast | Enabled by default. Confirms the proposed aim ray intersects a **current, queryable body part**, not just that the map ray is clear. An endpoint outside the box cannot qualify merely because a validation ray reaches 0.15 studs farther. For stale or missed samples, a bounded scan tries valid interior torso/head/limb points. For moving targets, it prefers meaningfully deeper hitbox points, including central depth when a near-face shot is shallow, and retains a safe original if correction is worse. Refined trigger shots respect the original Center FOV boundary. Before either a **custom or native intercepted real-muzzle shot** is sent, Hybrid checks the wider cover corridor even with Conservative Gun off, re-samples moving bystanders and held equipment after any aim correction, rejects final points outside current body bounds, and requires an exact hit on the chosen body part rather than a descendant. A locally rejected path is a held shot, not a server miss. Virtual P-mode origins and manual cursor shots retain their existing rules. Status separates local body intersections, deep scans, retained points and corrections; no counter proves a server hit. |
| Conservative gun shots | Requires the nominal aim ray and five bounded timing samples centered on estimated server arrival to intersect target geometry. Skips uncertain automatic shots; enabled by default. An explicitly clicked P-mode shot may instead select a current, queryable torso/head ray when the predictive solver rejects every candidate; automatic P triggerbot still requires predicted timing evidence. This fallback verifies local path and body contact but does not verify motion timing or a server hit. Manual cursor fallback remains available outside P-mode for explicit clicks. |
| Gun triggerbot | **With P-mode OFF**, **Center FOV** selects clear on-screen opponents within a chosen pixel radius (0 = all visible); **Full screen** ignores that radius; **Crosshair ray** requires a real camera-center ray to hit a valid exposed eligible body part; **Expanded hitbox** also accepts a near miss up to **0–48 pixels** outside the projected visible torso/head rectangle (default 16), then strictly checks the real target through the gun solver. Expanded mode never enlarges server hitboxes or sends a shot through an obstructed camera/muzzle path; it refuses foreground cover and innocent avatars under the crosshair. **With P-mode ON**, gun triggerbot overrides all four screen/crosshair acquisition modes and selects eligible opponents at any camera angle, even behind the camera. A free mouse cursor leaving the game viewport still pauses automatic firing. Wall, target, player-path and exclusion checks remain. Optional **Show gun trigger FOV** applies to Center FOV only when P is off. Requires Aim assist and Gun aim, retains the 1.5-second gun-ready interval and server-controlled results, and starts off by default. |
| Camera lock on opponent | Press **semicolon (;)** with a gun or knife you may use to smoothly turn the native camera toward the nearest visible opponent: the murderer in Classic mode, the other team in team rounds. Press again to release. Available in first-person and native shift-lock; no automatic firing or cursor movement. Adjustable FOV, speed, and bounded predicted lead. **Initial acquisition and every tracking frame** check clear camera-to-body and gun-to-body paths; partially exposed opaque torso/head samples can replace an unavailable upper torso. When a predicted point is obstructed, aims at the currently visible body. Pauses through cover and while menus/chat are open, cancels on loss of focus, invalid role, death, or missing weapon. Sheriff → Gun Aim includes a tuning-reset button and aggregate visibility/fallback counters. |
| Insane triggerbot | On by default, used while a triggerbot is on. The gun fires as soon as the server accepts the next shot. With nobody in reach of a stab, the knife triggerbot throws. With magic bullet (P) or magic throw (M) on, the nearest opponent in any direction is chosen, through walls too; with them off, walls count. |
| Follow-up shots | On by default. If the target survives your click, up to two more shots or throws go out by themselves, each as soon as the weapon is ready. Through walls only with P or M on. |
| Knife triggerbot | Automatically stabs a clear on-screen opponent within 6.5 studs while you are murderer. No crosshair contact or dwell needed. Independent of gun triggerbot; off by default. |
| Knife throw prediction | Predicts movement when you explicitly throw. Refreshes the solution after charging. M-mode includes close targets and target-rear origins if the actual knife handle's route is blocked, while preserving ordinary front/side/overhead choices when unobstructed. When the torso is covered, the search checks a bounded set of queryable head/major-limb routes instead of rejecting exposed arms and shoulders before the solver runs. M alone gives major limbs lower aim priority than torso/head; ordinary knife targeting still rejects limbs, and tiny hands/feet remain excluded. A shared short time/solve budget bounds roster scanning. Future origins remember the torso position at forecast time instead of double-counting subsequent movement. At release, assisted throws require an exact current-body part intersection and a clear blade-width path through **both physical and queryable map geometry**. Sweeps longer than 1,023 studs are checked as consecutive engine-safe segments, not automatically considered clear or impossible. Weapon source movement, role, exclusions, and automatic action eligibility are rechecked immediately before dispatch. The **FinalBodyRejections** diagnostic counts locally held stale-aim requests, not confirmed server misses. Mouse aiming accounts for the viewport inset, and cursor-only fallback stays manual. Supports large height differences and bounded intercept lead. Outgoing paths, virtual sources and combat eligibility still require local checks; the server may reject displaced sources, full cover or targets outside the real round. A sent request does not guarantee damage. Diagnostics separately count living avatars outside the **client-detected** round area without asserting server status. |
| All-direction knife aim | Includes clear offscreen targets, with visible targets ranked first. Enabled by default. |
| Lock assisted throw target | When a clear assisted target is chosen, keep it through release instead of silently switching or falling back to the cursor. Normal E/right-click throws without a target still use the cursor. Enabled by default. |
| Clicked stab assist | When you click to stab, the nearest clear opponent within reach is hit. Enabled by default. |
| Hitbox extension | F10. Your own stabs and the knife triggerbot reach 30 studs instead of 6.5, adjustable from 7 to 300. Walls still count. Enabled by default. |
| Stab sweep | Checks blade overlaps and movement during a stab. |
| Quick juke | B. Crazy style: five fast dashes with hard turns, ending behind the target as murderer and away from it otherwise. Adaptive, Fast and Smooth are plain side steps. |
| Trickshot | Y. Crazy style: a flip or multi-spin that shoots or throws on the way. Auto trickshot only flips when you jump. |
| Kill aura | Stabs everyone in range from where you stand, through walls and at any distance. Disabled by default. |

**Hitbox-aware prediction:** The gun hybrid solver scores how far an aim point lies from the edges of the *actual rotated and scaled* body part, independently on each local axis. Initial body evidence must hit that exact part. The gun and knife full-body samplers use proportional inner margins for legitimately smaller avatar parts rather than erasing narrow hitboxes with a fixed inset. Knife prediction also checks inward body points when a torso center just exceeds the flight limit; on a fast turn, it searches for an earlier reachable interception. Full-body knife corrections refresh the motion model for each new body part. These are local geometric safeguards; animation, network replication and server hit validation still prevent any 100% accuracy guarantee.

The size-aware fallback tests a bounded number of sample points, including points that start farther away but may be reachable after movement. Conservative gun timing evidence must strike the selected part itself, not an attached descendant. Complex knife interception searches stop at their scan deadline rather than blocking the client indefinitely.

Clicking with a knife stabs; it does not automatically throw. Press **E or right-click** to throw. Knife prediction helps when a clear target is available, but a manual throw without a target still follows your cursor. With **Lock assisted throw target** enabled, a previously selected assisted target must remain valid through release; automatic attacks always require a valid target. Excluded-player checks still apply.

Assistance does not move the camera or cursor. Gun shots retain wall, player-path, and exclusion checks. Nearby stab assistance respects range, exclusions, and line of sight. Target death, character replacement, weapon changes, or lost visibility can cancel a charged throw.

**Best start point (always on):** ordinary gun and knife aim, magic bullet and magic throw choose their start point and aim together. They compare lines through the places the target could reach before the attack lands, weighted by how that player moved in the last five seconds, and use the one that covers the most. If cover blocks the best side, the other sides are searched too. Coin bots and gliding players, for whom the game reports no speed, are aimed at by how far they really travelled, and so is anybody whose reported speed is faked. Nothing waits for a better moment: a click fires at once, or the moment the gun has reloaded, and a throw leaves as soon as its charge is over. Somebody in plain view is a target even when a hat, a coin, another player or an invisible part spoils the line from your weapon. A throw you make by hand is not cancelled when the assisted line fails a late check; it then flies from your hand at the target, or where you point. Protected players still stop it. A throw also reports a contact as it leaves your hand; without magic throw you have to see them and your maximum range applies. Map cover, other players and protected accounts still block a bullet, and so do coins and invisible parts, so a line without them is preferred.

**Hits and kills are not guaranteed.** The server decides damage, range, cooldowns, and whether an attack is accepted. Prediction cannot know future movement or eliminate network delay. A sent attack or reported ray hit is not proof of a kill.

### Using the triggerbot

1. Equip your weapon. Enable **Sheriff → Gun Aim → Gun triggerbot** or **Murderer → Knife Aim → Knife triggerbot**. Keep **Aim assist** on; the gun also needs **Gun aim**.
2. Close the menu. With P off, keep your gun opponent visible on screen and adjust **Gun trigger FOV (pixels)** to limit automatic selection near the reticle; **0** permits any visible body part on screen. With P on, the gun instead considers eligible opponents at any camera angle, including offscreen; keep your mouse inside the game viewport. Knife triggerbot still selects a clear on-screen opponent within 6.5 studs. Neither ordinary FOV gun mode nor knife triggerbot needs your cursor directly on the player, a crosshair dwell, or mobile mouse lock.
3. Press **T** to toggle both triggerbot modes together. Rebind **Universal triggerbot** in **Settings → Combat keys**. Independent gun and knife keys remain available and start unbound. Read **Triggerbot status** in either aim card for missing settings, cooldowns, blocked paths, or rejected shot predictions.

The triggerbot does not turn other settings on. Each mode switches off on normal reload and with **Emergency stop**. Menus, chat, lost window focus, invisibility transitions or incomplete restoration, fling, kill aura, and selected-player automatic attacks pause it. Stable invisibility uses the ordinary weapon checks without revealing your character; turning off **Knife while invisible** still pauses invisible knife attacks. When resuming, both modes select fresh targets; only P-mode gun selection can include offscreen opponents. Missed manual clicks are never queued.

Automatic gun requests respect a **2.35-second** readiness interval, the measured server reload. Manual assisted clicks have a separate minimum request interval and are not paced by the triggerbot's 2.35-second gate. An outstanding request may wait up to **750 ms** before another automatic request is considered; the normal gun-ready interval still applies. These are client request limits, not a guaranteed server fire rate. Knife requests retain stab and throw cooldowns; aura range does not extend knife triggerbot reach. Gun prediction, timing, wall, player-path and exclusion checks remain; the on-screen target check applies only when P-mode is off. **Triggerbot checks every heartbeat with no added polling delay.** Actual reaction depends on frame rate, selection cost and network delay. Request counters are not hit or kill counters.

### Using kill aura

Enable **Murderer → Kill Aura → Kill aura** or press **K**. The server accepts a knife contact at any distance, through walls and without a swing before it, so the aura reports everyone in range in the same moment. You stay where you are, and it does not matter how the targets move. The swing is played along whenever the knife is ready.

**Aura range** is unlimited at 1,000, the end of the slider and the default. Lower values limit it to that many studs. **Aura targets** limits it to the player chosen under **Players → Specific player**. Protected players are always skipped. **Equip knife for aura** takes the knife out by itself.

It keeps working while the menu is open, while you type and while the window is in the background. It waits while you have no knife, are dead or fling somebody, and stays on for the next round.

In team rounds such as Snowball Fight everybody has a knife, so the aura goes off when the round starts and waits for you to press **K**. It then reaches **Aura range in team rounds**, 30 studs by default, instead of the whole map. Somebody the server keeps alive after six contacts is tried every two seconds.

### Kill all

**Kill all** does the same once for every opponent, whatever the aura range is. It ends when everyone is out, or after 8 seconds, and shows how many were killed.

### Combat results

Open **Home → Combat results** for the shots, stabs, throws, contacts and kills of this session. A kill of the aura counts only once the server reports that player as out.

## Auto knife dodge

**Innocent → Knife Dodge → Dodge incoming knives** starts enabled on every load. Old saved Off values and a previous session's Emergency stop do not disable the next load. You can turn it off for the current session; Emergency stop also switches it off.

**Dodge mode → Side teleport** is the new default. It tries 4, 6, then 8 studs perpendicular to an incoming knife's path, preferring the shortest supported route. It checks both sides, swept body clearance, endpoint space and floor support, then checks the route again immediately before moving. Other tracked knife paths, vertical falls and your continued walking input can rule out a destination. Teleports have a 300 ms request cooldown; blocked or unavailable teleports fall back to the existing jump/sidestep attempt.

Select **Jump / sidestep** to use ordinary movement only. Your mode choice is saved. Tracked knives can use direction attributes, physics velocity or successive position samples; faster knives are checked from farther away. Side teleport considers threats up to 0.55 seconds ahead, while ordinary movement keeps its 0.38-second horizon. These are prediction windows, not measured reaction times or survival rates.

It does not counter knife stabs or guarantee survival. Menus, typing, lost focus, missing/dead characters, controlled movement and invisibility pause it. Invisibility preparation cancels the current sidestep without permanently removing the dodge loop; it resumes when the character becomes available again. Map/lobby teleports also cancel the old sidestep without switching the feature off. Dodge never turns invisibility off to make a teleport.

**Auto dodge status** shows the waiting/pause reason and teleport/jump/sidestep counts. Teleport counts mean client movement requests, not confirmed server positions or survived attacks; the server may correct the movement. Explicit Off removes the frame hook and On rebinds it. Unload removes it permanently for that script instance. Unexpected frame errors stop the feature with a visible retry status. Support reports include mode, enabled/bound/focus state, tracked motion and action counters, without raw errors. Live incoming-throw behavior remains a pending compatibility check.

## Gun pickup and invisibility

Picking up, equipping and firing a gun keep invisibility active. Owning a gun also allows invisibility activation. Weapon input waits during invisibility preparation or incomplete restoration without dismantling the invisible assembly. Turning off **Knife while invisible** pauses knife input while invisible instead of revealing you. Manual **Restore character**, Emergency stop and normal character cleanup remain available.

**Invisibility** hides you from other players. If a round teleport or a correction ends it, the script puts it back up to twice, each after a 0.75-second pause.

## Map voting

Turn on **Movement → Map Voting → Vote again and again** and step on the pad of your map while voting is open. The server counts one vote for every new character that stands on a pad and keeps it when that character is gone. So the script stands on the pad for 0.12 seconds, respawns, goes straight back and repeats until the vote closes.

One voting round is 15 seconds long and a respawn takes about 0.55 seconds, so **about 20 votes** is the most one account can get. Less time on the pad loses votes: 0.06 seconds gave 10 votes in 21 respawns.

It stays ready for the next vote until you switch it off. It never respawns you during a round, while you are invisible or while you fling. The toggle starts off after a reload. Its optional key is in **Settings → Movement keys**.

## Phone shortcuts

The shortcut dock is enabled by default: **Invis**, **Speed**, **Trigger**, **Aura**, **More** and **Stop**. Green text and a dot mean a feature is on. Tap again to turn it off. **Trigger** toggles gun and knife triggerbot together; it keeps their existing aim, role and weapon requirements. **Aura** uses the existing Kill aura toggle. Adding the buttons does not enable invisibility, speed, triggerbot or aura automatically.

**More** holds **Fly**, **Noclip**, **Dodge** and **Kill all**. Kill all starts only when tapped; tap again during a run to stop it. While More is open, the overlapping weapon/fly controls hide. **Stop** remains directly accessible on the main dock. It is the existing Emergency stop, including character restoration when applicable.

The instruction card and persistent status strip are hidden on phones by default so they cannot cover the native inventory. You can opt in through **Visuals → HUD & Alerts → Show instructions on phone**. The desktop HUD is unchanged. Short toast messages fit the phone width and disappear automatically.

Drag the small grips to move the dock, weapon controls or fly controls; drag **MM2** to move the menu button. Default positions leave the bottom native-control area clear at the tested phone sizes. Rotation rearranges the dock on short landscape screens and reflows controls you have not moved. **Settings → General → Reset mobile button positions** restores the defaults. That page also holds **Phone shortcut dock** and **Start phone menu closed**; these preferences are saved. Touch layouts still need verification on a real phone.

## Controls

| Action | PC | Mobile |
| --- | --- | --- |
| Open / close menu | Right Shift (rebindable) | Draggable MM2 button |
| Equip / holster weapon | 1 (native MM2 slot 1) | Native weapon icon |
| Fire gun / stab | Left click | Fire / Stab |
| Throw knife | E or right click | Throw |
| Stop active actions / return | End (rebindable) | Stop |
| Fly up / down | E, Space or jump / Q or Ctrl | Jump or Up / Down |
| Toggle aim assistance | F6 (rebindable) | Aim assist setting |
| Toggle gun aim | F7 (rebindable) | Gun aim setting |
| Toggle both triggerbots | T (rebindable) | Trigger shortcut |
| Toggle invisibility | F8 (rebindable) | Invis shortcut |
| Toggle speed | G (rebindable) | Speed shortcut |
| Toggle Kill aura | K (rebindable) | Aura shortcut |
| Toggle knife dodge | Bind in Settings → Combat keys | More → Dodge |
| Repair camera input | Unbound (rebindable) | Repair camera input button |

### PC keybinds

Settings → **Keybinds**, **Combat keys**, **Movement keys**, **Visual keys** and **Action keys** give every menu toggle and action its own key, including the menu and emergency-stop keys (these can move but never be cleared). Click a key box and press a new key; Esc cancels and Backspace clears it; a key already in use moves to the new action. Keys never fire while you type, while the menu is open, or in the mobile layout, and a short message confirms each press.

Settings are saved automatically to `MM2Universal/settings.json` in your executor's folder: toggles, sliders, keybinds, protected players and the menu theme return after a rejoin or in a new server. To avoid executor file-write freezes during combat, automatic saves now queue until intermission and rapid changes are combined. **Save all settings now** writes immediately even during a round; use it before leaving if settings are still queued. Features the script always starts off (invisibility, kill aura, triggerbots, movement) still start off. **Settings → Reset settings** returns everything to defaults and keeps protected players. **Saved settings** reports queued/complete status; on an executor without file access the script runs normally without saving.

| Action | Default |
| --- | --- |
| Aim assist / Gun aim / Invisibility / Hitbox extension | F6 / F7 / F8 / F10 |
| Fly / Noclip / Speed boost / Infinite jump | F / N / G / J |
| Coin autofarm (start and stop) | C |
| Sheriff kill aura | L |
| Kill aura / Player ESP / X-ray | K / V / X |
| Universal triggerbot (gun + knife) | T |
| Open menu / Emergency stop | Right Shift / End |
| Every other toggle and action (jump boost, animation pack, reveal roles, teleports, fling actions, HUD and ESP options, unload and more) | Unbound |

Movement keys, Space, Left Shift, Ctrl, number keys, Tab, `/`, I, O, arrows, E, F9, F11 and F12 stay reserved for Roblox and MM2.

The layout follows the active input device. Touch-capable PCs can continue using mouse and keyboard controls.

## Other tools

- Menu tabs follow your role: Murderer, Sheriff and Innocent, then Fling, Movement, Visuals, Players and Settings.
- Movement: speed boost, jump boost, infinite jump, noclip and fly (Space or jump to rise, Ctrl to sink; on mobile, hold the Up and Down buttons that appear while flying). Each switches off cleanly, pauses while you fling or are invisible, and stops with End. The server can still kick for movement it rejects.
- Fling: Spin contact with **Track fast / flying targets** aims where a running, turning, jumping or flying player already is after network delay, and one touch is enough to launch them. A manual selected-player spin continues in bounded bursts until you stop it, the target is eliminated, or a safety guard intervenes; Fling all has bounded time and burst limits per target. Your own noclip is temporarily suspended for physical contact and resumes afterward. If the other character has no collidable body parts (for example while noclipping), the report says contact is unavailable: a client cannot guarantee a physical fling or server-accepted launch against a collisionless player.
- Anti-fling (Movement → Anti-fling, on by default): players stay solid, but anyone at fling speed stops colliding with you on your screen before the hit lands, along with their tools and any loose part they throw. Hard bumps cannot trip or ragdoll you. If you are launched or spun anyway, you are put back where you stood in the same frame. It stands aside while your own fling needs to hit someone. Its key starts unbound (Settings → Movement keys).
- Movement → Animations → **Animation pack** swaps your whole movement set (idle, walk, run, jump, fall, climb, swim) to one of 17 Roblox catalog packs: Astronaut, Bubbly, Cartoony, Elder, Knight, Levitation, Mage, Ninja, Pirate, Robot, Rthro, Stylish, Superhero, Toy, Vampire, Werewolf or Zombie. Needs an R15 avatar; your choice is kept on respawn and reload.
- Visuals → X-ray makes walls and the map see-through on your screen only, with a strength slider. Players, tools, coins and the dropped gun stay solid, and switching it off restores the map.
- Toasts: a short message with a colored dot confirms every toggle and key press and announces your role, picking up the gun, elimination and a dropped gun. Visuals → HUD & Alerts → Toasts turns them off.
- Role and dropped-gun ESP, threat warnings, and compact combat status.
- Player exclusions shared by script-controlled targeting and player actions.
- Players → Chat → **Reveal roles** posts the round's roles in chat, for example `🔪 Murderer: @name • 🔫 Sheriff: @name`, or `🔪 Murderer: @name • 💀 Sheriff: dead • 🦸 Hero: @name` once someone picks up the gun. It previews the message first, never names you, skips protected players, and waits 4 seconds between messages.
- Default-on knife dodge; optional gun pickup, tactical hints, selected-player attacks, teleports, and fling attempts.
- R15 animation options, display presets, camera repair, and unload controls.

Experimental actions can be rejected or corrected by the server. Use **Stop all player actions**, **Emergency stop / return**, or **Unload and restore** as appropriate. **Repair character (respawns)** resets your character.

## Troubleshooting

- **No clear target:** confirm you are in an active round, equip the weapon, and move to an unobstructed position. Gun aim requires an identified murderer.
- **Timing checks skip a shot:** reposition or wait for steadier movement, then click again. Conservative mode checks a wider timing range and may reject shots that the previous mode would attempt. Skipped clicks are not queued for automatic firing.
- **Triggerbot does nothing:** check its status card, close the menu, equip the weapon, and enable Aim assist and Gun aim. With P-mode off, the gun target and predicted aim point must be visible on screen with a clear firing path. With P-mode on, offscreen opponents are eligible, but conservative automatic shots still need validated timing rays and a clear firing path. Knife triggerbot needs a visible opponent within 6.5 studs. Neither requires a direct cursor hit. Both reset to off after reload; press T or tap the phone's Trigger shortcut to enable them. Kill aura pauses triggerbot while aura runs.
- **Knife won't throw:** check cooldown and clear-target protection. A cancelled charge releases its local cooldown; press throw again after repositioning.
- **Stab misses:** the opponent must be nearby and unobstructed. Server validation can still reject contact attempts.
- **Aura does nothing:** read its status under **Murderer → Kill Aura**. It needs a knife role, and it waits while you fling or while you are dead.
- **1 does not equip:** check Settings → General → Weapon equip status. The native hotbar may not have delivered the equip, the tool may be unavailable, or an input/character transition may have cancelled it. The recovery only retries unchanged backpack weapons; normal holstering remains native.
- **Controls stop responding:** close the menu and any focused text box. Try camera repair or unload and reload.
- **Optional feature unavailable:** check the feature's status in the menu; required executor functionality may be missing.

