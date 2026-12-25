# Feature guide

[Overview](../Readme.md) · [Support](SUPPORT.md) · [Validation](../tests/VALIDATION.md)

Detailed behavior and controls for **v1.0.0-rc.90**. Experimental actions remain subject to server validation.

## Halloween and event modes

The shared game context reads the actual `GameMode`, current player data and character state. It recognizes Classic, Infection and FreezeTag instead of treating every knife holder as a murderer. Round maps can use Base or Map geometry, Spawns or SpawnPoints, and bounded nested containers. Lobby/character models are excluded, removed geometry stops qualifying immediately and bounds are cached rather than recomputed for each target.

| Mode | Roles and colors | Automatic weapon eligibility |
| --- | --- | --- |
| Classic | Murderer red, Sheriff/Hero blue, Innocent green | Owned gun targets the known murderer; murderer knife targets eligible opponents. |
| Infection | Zombie lime, Survivor blue | Survivor gun targets zombies; zombie knife targets survivors. A replicated Zombie conversion immediately overrides an older Survivor row. |
| FreezeTag | Freezer ice blue, Runner green | A Freezer's owned gun/knife targets runners. Known frozen runners are excluded from new attacks; frozen state alone does not hide a living character from ESP. |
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
| Camera lock on murderer | Press **semicolon (;)** while a gun is equipped as Sheriff/Hero in Classic mode to smoothly turn the native camera toward the nearest visible murderer. Press again to release. Available in first-person and native shift-lock; no automatic firing or cursor movement. Adjustable FOV, speed, and bounded predicted lead. **Initial acquisition and every tracking frame** check clear camera-to-body and gun-to-body paths; partially exposed opaque torso/head samples can replace an unavailable upper torso. When a predicted point is obstructed, aims at the currently visible body. Pauses through cover and while menus/chat are open, cancels on loss of focus, invalid role, death, or missing weapon. Sheriff → Gun Aim includes a tuning-reset button and aggregate visibility/fallback counters. |
| Insane triggerbot | On by default, used while a triggerbot is on. The gun fires as soon as the server accepts the next shot. With nobody in reach of a stab, the knife triggerbot throws. With magic bullet (P) or magic throw (M) on, the nearest opponent in any direction is chosen, through walls too; with them off, walls count. |
| Follow-up shots | On by default. If the target survives your click, up to two more shots or throws go out by themselves, each as soon as the weapon is ready. Through walls only with P or M on. |
| Knife triggerbot | Automatically stabs a clear on-screen opponent within 6.5 studs while you are murderer. No crosshair contact or dwell needed. Independent of gun triggerbot; off by default. |
| Knife throw prediction | Predicts movement when you explicitly throw. Refreshes the solution after charging. M-mode includes close targets and target-rear origins if the actual knife handle's route is blocked, while preserving ordinary front/side/overhead choices when unobstructed. When the torso is covered, the search checks a bounded set of queryable head/major-limb routes instead of rejecting exposed arms and shoulders before the solver runs. M alone gives major limbs lower aim priority than torso/head; ordinary knife targeting still rejects limbs, and tiny hands/feet remain excluded. A shared short time/solve budget bounds roster scanning. Future origins remember the torso position at forecast time instead of double-counting subsequent movement. At release, assisted throws require an exact current-body part intersection and a clear blade-width path through **both physical and queryable map geometry**. Sweeps longer than 1,023 studs are checked as consecutive engine-safe segments, not automatically considered clear or impossible. Weapon source movement, role, exclusions, and automatic action eligibility are rechecked immediately before dispatch. The **FinalBodyRejections** diagnostic counts locally held stale-aim requests, not confirmed server misses. Mouse aiming accounts for the viewport inset, and cursor-only fallback stays manual. Supports large height differences and bounded intercept lead. Outgoing paths, virtual sources and combat eligibility still require local checks; the server may reject displaced sources, full cover or targets outside the real round. A sent request does not guarantee damage. Diagnostics separately count living avatars outside the **client-detected** round area without asserting server status. |
| All-direction knife aim | Includes clear offscreen targets, with visible targets ranked first. Enabled by default. |
| Lock assisted throw target | When a clear assisted target is chosen, keep it through release instead of silently switching or falling back to the cursor. Normal E/right-click throws without a target still use the cursor. Enabled by default. |
| Clicked stab assist | Attempts contact with the nearest clear opponent within 6.5 studs when the murderer clicks to stab. Enabled by default. |
| Stab sweep | Checks blade overlaps and movement during a stab. |
| Kill aura | Automatically swings/reports contact for an eligible owned knife role and opponent; physical blade overlap is not required. Disabled by default. |

**Hitbox-aware prediction:** The gun hybrid solver scores how far an aim point lies from the edges of the *actual rotated and scaled* body part, independently on each local axis. Initial body evidence must hit that exact part. The gun and knife full-body samplers use proportional inner margins for legitimately smaller avatar parts rather than erasing narrow hitboxes with a fixed inset. Knife prediction also checks inward body points when a torso center just exceeds the flight limit; on a fast turn, it searches for an earlier reachable interception. Full-body knife corrections refresh the motion model for each new body part. These are local geometric safeguards; animation, network replication and server hit validation still prevent any 100% accuracy guarantee.

The size-aware fallback tests a bounded number of sample points, including points that start farther away but may be reachable after movement. Conservative gun timing evidence must strike the selected part itself, not an attached descendant. Complex knife interception searches stop at their scan deadline rather than blocking the client indefinitely.

Clicking with a knife stabs; it does not automatically throw. Press **E or right-click** to throw. Knife prediction helps when a clear target is available, but a manual throw without a target still follows your cursor. With **Lock assisted throw target** enabled, a previously selected assisted target must remain valid through release; automatic attacks always require a valid target. Excluded-player checks still apply.

Assistance does not move the camera or cursor. Gun shots retain wall, player-path, and exclusion checks. Nearby stab assistance respects range, exclusions, and line of sight. Target death, character replacement, weapon changes, or lost visibility can cancel a charged throw.

**Sure shot (on by default):** ordinary gun and knife aim, magic bullet and magic throw choose their start point and aim together. They compare lines through the places the target could reach before the attack lands, weighted by how that player moved in the last five seconds, and use the one that covers the most. A click may wait up to half a second for a surer moment. Map cover, other players and protected accounts still block a line.

**Hits and kills are not guaranteed.** The server decides damage, range, cooldowns, and whether an attack is accepted. Prediction cannot know future movement or eliminate network delay. A sent attack or reported ray hit is not proof of a kill.

### Using the triggerbot

1. Equip your weapon. Enable **Sheriff → Gun Aim → Gun triggerbot** or **Murderer → Knife Aim → Knife triggerbot**. Keep **Aim assist** on; the gun also needs **Gun aim**.
2. Close the menu. With P off, keep your gun opponent visible on screen and adjust **Gun trigger FOV (pixels)** to limit automatic selection near the reticle; **0** permits any visible body part on screen. With P on, the gun instead considers eligible opponents at any camera angle, including offscreen; keep your mouse inside the game viewport. Knife triggerbot still selects a clear on-screen opponent within 6.5 studs. Neither ordinary FOV gun mode nor knife triggerbot needs your cursor directly on the player, a crosshair dwell, or mobile mouse lock.
3. Press **T** to toggle both triggerbot modes together. Rebind **Universal triggerbot** in **Settings → Combat keys**. Independent gun and knife keys remain available and start unbound. Read **Triggerbot status** in either aim card for missing settings, cooldowns, blocked paths, or rejected shot predictions.

The triggerbot does not turn other settings on. Each mode switches off on normal reload and with **Emergency stop**. Menus, chat, lost window focus, invisibility transitions or incomplete restoration, fling, kill aura, and selected-player automatic attacks pause it. Stable invisibility uses the ordinary weapon checks without revealing your character; turning off **Knife while invisible** still pauses invisible knife attacks. When resuming, both modes select fresh targets; only P-mode gun selection can include offscreen opponents. Missed manual clicks are never queued.

Automatic gun requests respect a **2.35-second** readiness interval, the measured server reload. Manual assisted clicks have a separate minimum request interval and are not paced by the triggerbot's 2.35-second gate. An outstanding request may wait up to **750 ms** before another automatic request is considered; the normal gun-ready interval still applies. These are client request limits, not a guaranteed server fire rate. Knife requests retain stab and throw cooldowns; aura range does not extend knife triggerbot reach. Gun prediction, timing, wall, player-path and exclusion checks remain; the on-screen target check applies only when P-mode is off. **Triggerbot checks every heartbeat with no added polling delay.** Actual reaction depends on frame rate, selection cost and network delay. Request counters are not hit or kill counters.

### Using kill aura

Kill Aura does not require the normal **Aim assist** toggle to remain on. When the managed KnifeClient cannot be installed, Aura can use an already-enabled native KnifeClient for short-range contacts (up to 6.5 studs) only. These are contact requests, not confirmed kills. All combat selection respects built-in protected accounts, including @Chikasid (UserId `5245130667`), as well as saved custom exclusions.

Enable **Murderer → Kill Aura → Kill aura**, or press **K** from gameplay or from an open menu. Pressing K in the menu closes it when Aura turns on, unless you are typing in a text field. The K notification reports whether Aura is checking for your knife/targets or waiting for a knife-capable role; enabling it is not an instant kill. **Equip knife for aura** equips your knife automatically. An equipped knife with a missing handler is re-registered through the normal weapon setup path. While you are murderer, aura selects a clear body part, swings, and sends its contact report without waiting for a physical blade touch. It checks alternative body parts when the target's center is behind cover.

**Aura range** controls the active attempted radius from **1–1,000 studs, default 1,000**. Previous default ranges of 6 or 60 and the old 200-stud maximum upgrade once; other custom active ranges are preserved. This is a client selection radius, not a measured server damage limit. Distant aura contacts can still be rejected.

The aura stays enabled while waiting through normal death, respawn, or innocent rounds, and resumes when you have a ready murderer knife. It pauses for menus, typing, lost focus, fling, and unavailable weapon states. Emergency stop, unload/reload, and actions that explicitly stop aura turn it off. Its status distinguishes a successful contact request from a swing with no contact report; neither proves a kill.

### Kill all

**Murderer → Kill Aura → Kill all** supports three saved modes:

- **Stationary hybrid** (new default): without moving the local character, one swing handles eligible **visible** opponents within 6.5 studs; targets farther away are attempted with **one target-locked predicted knife throw at a time**. The **Aura / stationary Kill all range** slider (1–1,000 studs) always bounds the queue in this mode, even when global Unlimited combat range is on. It uses the current weapon charge and cooldowns, retries unresolved players, and holds throws when eligibility changes. When optional M-mode is enabled, distant blocked candidates can be considered, but the M solver must still validate the release; a wall or server check can reject them. A selected radius of 1,000 studs is **not** a 1,000-stud melee hitbox or a promise that a knife projectile reaches that far.
- **Burst** (legacy): one native swing sends contact attempts for all eligible players in the same frame, including off-screen or obstructed players. Range, protection, role and character checks remain. The server may reject distant or obstructed contacts, and sent requests are not kills.
- **Aimed throws**: attacks one player at a time, using ordinary assisted stabs within 6.5 studs and target-locked predicted throws farther away. Requires a clear path and Knife throw prediction for ranged attacks. Native charge and cooldown times apply. This mode does not guarantee damage.

Starting Kill all from its menu button closes the menu automatically. Previously saved Burst/Aimed throws choices are retained; select **Stationary hybrid** in the Kill all mode dropdown to switch an existing installation. Changing mode stops the current queue and cancels its pending automatic throw. Survivors can receive up to three attempts each. Burst and Aimed throws keep the 30-active-second cap; Stationary hybrid has a bounded **30–120-active-second** cap based on the number of initial targets so a larger round gets enough time for normal charge/recovery windows. When all remaining retry budgets are spent, Burst finishes after a 1.25-second feedback grace instead of sitting idle until the deadline. Ranged throws allow bounded charge/flight feedback time before completion. **Stop Kill all**, **Emergency stop**, stopping aura, losing the murderer role, or respawning cancels the action. Menu/focus pauses also pause the deadline. Existing ordinary aura resumes afterward; otherwise it switches off. Optional action keys are in **Settings → Combat keys**, initially unbound.

**Target priority**, in the same Kill Aura section, offers **Nearest**, **Sheriff first** (including the current hero), and **Selected player**. Select that player in **Players → Player Actions → Specific player**. Missing, protected or unavailable preferred players fall back to eligible nearby players. Priority selects the next player for ordinary aura and aimed mode; in Burst it orders contact delivery without excluding other eligible targets.

### Combat results

Open **Home → Combat results** for session weapon totals and the last Kill all run: gun requests, matched replies, target ray hits, unanswered requests, knife swings, sent throws and contacts, bursts, throws started, observed eliminations, unresolved targets, skips and the current status. A throw that only started charging is counted separately from one actually sent. Observed deaths are not attributed kills; unmatched requests have an unknown outcome. The panel does not label contact reports as confirmed damage. Unresolved targets have reason counts such as out of range, character loading, missing knife, blocked aimed path, disabled prediction, unavailable contact report or spent retry budget. Reasons are observations of client state, not server rejection codes.

**Retry unresolved**, in Kill Aura and Combat results, starts a new bounded pass only for eligible survivors of the last run. It filters fresh protection, departure, elimination and character changes; own respawn and round end clear retry eligibility. Refused retries never fall back to attacking everyone. Successful retries close the menu automatically. Its optional Combat key starts unbound.

**Recent runs** retains up to five session summaries with mode, active duration, sent contacts, observed eliminations and unresolved counts. Changing a returned snapshot does not modify the live counters. History clears when the script reloads.

### Performance preset

For freezes that persist under **Low effects**, run `getgenv().MM2Assist.StartLagTrace(30)` from a supported console, then read `getgenv().MM2Assist.GetLagTrace()` after 30 seconds. This opt-in trace records the slowest callbacks in the hub rather than blaming every frame stall on the script. It automatically expires and does not persist a preference. Long frame gaps with no correspondingly slow callbacks can be caused by game rendering, the executor, disk paging or other applications. Reloading the hub no longer blocks on a full behavior archive; explicit manual export and save still write synchronously.

Choose **Settings → General → Performance preset → Low effects** to suppress the aim marker, nearby threat notice, stable body fills and tactical/learned guidance, while using clean labels and a compact HUD. Role/body and dropped-gun ESP refresh every 0.5 seconds in Balanced mode or every 1 second in Low effects. Threat checks remain at 0.2/0.4 seconds; menu/HUD updates take 0.3/0.6 seconds; visual aim previews can be reused for 0.5/1 second. Actual assisted attacks still calculate fresh aim. Only automatic gun scans costing at least 8 ms receive a 35–120 ms adaptive rest; manual shots, knife triggerbot, cooldowns, protection and damage checks are unchanged.

Contact reports for a locked target use a direct player lookup rather than fetching and scanning the full roster for each contact. When ordinary aura has no clear target, idle ray checks back off to 50 ms (100 ms under Low effects), with fresh validation on the next attempt. Triggerbot remains per heartbeat.

**Balanced** restores these visual settings to their defaults. Mode, target priority and performance preset are saved between runs. Selected player identity is session-only. Performance gains depend on the client and enabled features; no frame-rate improvement is guaranteed.

### Weapon equip recovery

MM2 uses its own hotbar for **1**; the script keeps that key reserved and does not replace the native equip/holster action. **Settings → General → Slot 1 equip recovery**, on by default, observes the key and gives the native handler 120 ms to equip. It retries once only if one owned, tagged knife or gun stayed in the backpack without a parent-state transition. It uses `Humanoid:EquipTool` and does not grant weapons.

Normal equips and holsters, rapid toggles, consumed UI input, menus, chat, focus loss, multiple weapons, missing handles, character/tool replacement and unload prevent or cancel recovery. Processed input requires an observed native slot action. Weapon firing cooldown does not incorrectly prevent equipping. The preference is saved.

**Weapon equip status**, next to the setting, retains the outcome and press/recovery/skip/failure counts. **Copy support report** includes these counters, native-action/input observations and the last weapon location without raw errors or player identities. If 1 fails again, use that status to distinguish a missing owned tool, inactive hotbar, consumed input or failed local equip. The reported intermittent failure has not yet been reproduced during an active weapon round.

## Auto knife dodge

**Innocent → Knife Dodge → Dodge incoming knives** starts enabled on every load. Old saved Off values and a previous session's Emergency stop do not disable the next load. You can turn it off for the current session; Emergency stop also switches it off.

**Dodge mode → Side teleport** is the new default. It tries 4, 6, then 8 studs perpendicular to an incoming knife's path, preferring the shortest supported route. It checks both sides, swept body clearance, endpoint space and floor support, then checks the route again immediately before moving. Other tracked knife paths, vertical falls and your continued walking input can rule out a destination. Teleports have a 300 ms request cooldown; blocked or unavailable teleports fall back to the existing jump/sidestep attempt.

Select **Jump / sidestep** to use ordinary movement only. Your mode choice is saved. Tracked knives can use direction attributes, physics velocity or successive position samples; faster knives are checked from farther away. Side teleport considers threats up to 0.55 seconds ahead, while ordinary movement keeps its 0.38-second horizon. These are prediction windows, not measured reaction times or survival rates.

It does not counter knife stabs or guarantee survival. Menus, typing, lost focus, missing/dead characters, controlled movement and invisibility pause it. Invisibility preparation cancels the current sidestep without permanently removing the dodge loop; it resumes when the character becomes available again. Map/lobby teleports also cancel the old sidestep without switching the feature off. Dodge never turns invisibility off to make a teleport.

**Auto dodge status** shows the waiting/pause reason and teleport/jump/sidestep counts. Teleport counts mean client movement requests, not confirmed server positions or survived attacks; the server may correct the movement. Explicit Off removes the frame hook and On rebinds it. Unload removes it permanently for that script instance. Unexpected frame errors stop the feature with a visible retry status. Support reports include mode, enabled/bound/focus state, tracked motion and action counters, without raw errors. Live incoming-throw behavior remains a pending compatibility check.

## Gun pickup and invisibility

Picking up, equipping and firing a gun keep invisibility active. Owning a gun also allows invisibility activation. Weapon input waits during invisibility preparation or incomplete restoration without dismantling the invisible assembly. Turning off **Knife while invisible** pauses knife input while invisible instead of revealing you. Manual **Restore character**, Emergency stop and normal character cleanup remain available. Invisibility on other clients and accepted shots while invisible still require live verification.

**Invisibility uses an experimental local physics-seat technique, not a server-approved hide setting.** An active local seat cannot establish whether other players see your avatar. The status now says "Local seat active; other players' visibility unverified" rather than asserting that you are invisible. If a round teleport or local rig correction disconnects that seat, the client restores its temporary parts and attempts no more than two automatic reactivations, each after a 0.75-second stabilization delay. Active retry is shown as pending rather than success. Manual Off, emergency stop, death, replacing the character and failed cleanup stop recovery. Further server-side corrections can still make you visible; another client's observation is required to verify actual concealment.

## Experimental map voting

Under **Movement → Map Voting**, enable **Repeat chosen map vote**, close the menu, and vote on your chosen map's pad during an active vote. The reader recognizes current `Lobby.VotePads.VotePad1–3.Pad` models and their `VoteInfoGui` boards, plus older direct boards and `RegularLobby` detector layouts. A current voting container takes precedence while its boards load or close. Board visibility, map name and displayed count take priority over obsolete `VoteIcons` values, which can remain false/nil/zero during an active vote. Standing inside the trigger also works if a fresh touch event was missed. It follows **vote → reset → wait for a new living character → return that character to the same voting pad → vote again**, with up to **three resets** per activation.

This remains **unverified vote duplication**. The reset requests humanoid death and breaks that character's joints; after respawn the character physically returns to the detector. The executor touch API supplements the normal contact when available, but is optional. Map geometry is not moved. Status separates reset requests, re-vote attempts and the observed total increase, which can also come from other players. No count increase within two seconds after the repeat contact stops further resets; no new character within 12 seconds also stops the attempt.

Voting ending, map/pad changes, conflicting character actions, opening menus, Emergency stop, switching off and unloading cancel the run and clean up pending touches. The toggle always starts off and is never saved. Its optional key is unbound in **Settings → Movement keys**.

**Map vote status** distinguishes closed voting, unavailable pads, an open vote awaiting your choice, and input/character conflicts such as an open menu or active invisibility. While enabled, the support snapshot includes detected-pad count, layout, active-pad count, metadata source and whether a touch or position detected your choice. A disabled current board is treated as closed voting even if legacy flags are stale. A read-only native probe found all three current pads; repeated server vote attribution remains unverified.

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
| Repair camera input | F10 (rebindable) | Repair camera input button |

### PC keybinds

Settings → **Keybinds**, **Combat keys**, **Movement keys**, **Visual keys** and **Action keys** give every menu toggle and action its own key, including the menu and emergency-stop keys (these can move but never be cleared). Click a key box and press a new key; Esc cancels and Backspace clears it; a key already in use moves to the new action. Keys never fire while you type, while the menu is open, or in the mobile layout, and a short message confirms each press.

Settings are saved automatically to `MM2Universal/settings.json` in your executor's folder: toggles, sliders, keybinds, protected players and the menu theme return after a rejoin or in a new server. To avoid executor file-write freezes during combat, automatic saves now queue until intermission and rapid changes are combined. **Save all settings now** writes immediately even during a round; use it before leaving if settings are still queued. Features the script always starts off (invisibility, kill aura, triggerbots, movement) still start off. **Settings → Reset settings** returns everything to defaults and keeps protected players. **Saved settings** reports queued/complete status; on an executor without file access the script runs normally without saving.

| Action | Default |
| --- | --- |
| Aim assist / Gun aim / Invisibility / Repair camera | F6 / F7 / F8 / F10 |
| Fly / Noclip / Speed boost / Infinite jump | F / N / G / J |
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
- **Aura does nothing:** press K while not typing (inside the MM2 menu is now supported) and read the resulting status; confirm that your current mode allows a knife and that you actually own a usable Knife. Aura may temporarily wait for a round, respawn, weapon cooldown, handler setup, unobstructed opponent or menu closure. If a destroyed Knife was rejected during recovery, the support report's `Stats.WeaponRestoreFailures` counter increases without breaking the remaining weapon update. **Aura range is a client selection radius, not guaranteed damage range**; an extended-range contact attempt may be rejected by the server. Teleports and stop controls can still switch Aura off.
- **1 does not equip:** check Settings → General → Weapon equip status. The native hotbar may not have delivered the equip, the tool may be unavailable, or an input/character transition may have cancelled it. The recovery only retries unchanged backpack weapons; normal holstering remains native.
- **Controls stop responding:** close the menu and any focused text box. Try camera repair or unload and reload.
- **Optional feature unavailable:** check the feature's status in the menu; required executor functionality may be missing.

