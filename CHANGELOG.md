# Changelog

## 1.0.0-rc.129 — 2026-12-28

- **Flinging should no longer reset you.** One bounce off a player covers hundreds of studs in a frame. If it went down, you ended up below the void and Roblox removed your body. In a live MM2 client, 7 of 30 local test bodies were removed that way at a height of 300; with the fall check off 0 of 30. It is off only while a fling runs and back on once you stand on your spot again. Not tried in a real fling yet.
- The fling report counts your own deaths while flinging.

## 1.0.0-rc.128 — 2026-12-28

- **The game no longer freezes when somebody joins or leaves.** The menu set the font of every label it ever made again for each new one, and rebuilt all four player lists twice on every join and leave. Measured live in rc.127: freezes of 3.1 to 4.6 s, 15.05 of 15.33 s of them in that one function, growing with every round. A label now sets only its own font, deleted rows are forgotten, and the lists are built only while the menu is open.
- **Coin autofarm teleports to a coin, then waits below the floor** for 2 seconds before the next one. Nonstop teleporting got you removed with "Invalid position" after about 10 s, and nonstop sliding at 100 studs/s after about 19 s. Players who teleport every 2 s or more and stand still in between stayed for whole rounds.
- **It also waits after a teleport it did not make itself,** for example when the round puts you on the map or another feature moves you. Switched off right after a teleport you stand up at that coin; it never jumps back.
- **Settings in the Movement menu:** "Teleport to coins", "Seconds between teleports" (2 to 6) and "Slide speed" (16 to 40, used when teleporting is off). In a copy of the server's check, 1 second was removed after 10 s and 48 studs/s after 40 s, so both can no longer be chosen. What is left lasted 10 minutes there.
- **Put back by the server, it slows down by itself:** 20 percent for each time, down to 40 percent, until the next map.
- **Sliding wastes less time:** it leaves a coin right after touching it instead of waiting for the server, and switches when a closer coin appears.
- **It stays under the floor** and comes up only to touch a coin. "Farm under the floor" in the Movement menu switches this off.
- **It keeps away from whoever can kill you:** 30 studs by default (0 to 80 in the menu). Coins beside them and ways past them are left alone, and it moves away when they come closer. As murderer it avoids the sheriff.
- In one real round at 27 studs/s it collected 22 coins in 55 s without a kick. Teleporting with the pause is not tried in a real round yet.

## 1.0.0-rc.127 — 2026-12-27

- **Magic bullet reaches a murderer who hides inside or tightly between solid parts.** Before, it refused with "No locally clear origin around an eligible target". In one recorded round that refusal came 0.67 s before that murderer killed everybody from the lobby.
- **Sheriff kill aura (L) shoots the moment the server allows it.** One shot too early, which the server ignores, made the aura wait a full reload of 2.35 s. For the first 20 s with a gun it now repeats a shot the server did not answer after 0.4 s.
- Not tried in a real round yet.

## 1.0.0-rc.126 — 2026-12-27

- **Sheriff kill aura, key L.** With a gun in your hand or backpack it draws it and shoots the murderer the moment the gun is ready, through walls and at any distance. It switches magic bullet (P) on. Press L again or End to stop. With auto gun pickup on it also shoots as soon as you get the dropped gun. It is always off after loading.
- Not tried in a real round yet.

## 1.0.0-rc.125 — 2026-12-27

- **Coin autofarm is faster:** 100 studs/s instead of 22. The slider in the Movement menu now goes from 16 to 200.
- Not tried at this speed in a real round yet.

## 1.0.0-rc.123 — 2026-12-27

- **Coin bots and gliding players are led like everybody else.** They move their body directly, so the game reports speed 0 for them, and the script aimed as if they stood still. In one live server this was 6 of 8 players, five of them travelling at 17 to 22 studs/s. The sixth hopped along at about 90. Their speed now comes from how far they travelled in the last fifth of a second. In 1,875 comparisons on those players the old aim was 2.8 studs off after 0.12 s and this method 0.5.
- Used by gun aim, knife throws, magic bullet, magic throw and both triggerbots. Players whose speed is reported are aimed at as before.
- **Fast fliers and faked speeds.** Steady flight up to 200 studs/s is led. Somebody hopping from spot to spot is aimed at where they are, because the next hop cannot be known. A reported speed no player can have is ignored and replaced by real travel.
- **Coin autofarm, key C.** Glides to every coin through walls at 22 studs/s (16 to 30 in the Movement menu). Press C again to stop; End and unloading stop it too. It lets you walk when there is no coin, the bag is full or the round is over, pauses while you fly, fling, are invisible or run kill all, and never leaves you inside a wall. It is always off after loading.
- Not tried in a whole real round yet.

## 1.0.0-rc.122 — 2026-12-27

- **Cover beside the target no longer ends the search for a start point.** The script tried its 14 best lines, which mostly come from one side, and gave up when that side was blocked. In a live server this happened for 2 of 10 targets that had 28 and 53 of 72 other sides open. It now moves on to the other sides. In tests with cover on the best side it finds a line in 48 of 48 cases, 31 of 48 before.
- **Gun shots prepare for a later arrival.** One recorded hit met its target 0.27 s after the shot although the script aimed 0.08 s ahead. Lines are now also compared for arriving 0.14 and 0.19 s later than expected, so a start point along the way somebody runs is preferred.
- **Saved rounds record the timing of every gun shot the server answers:** how far ahead it aimed, how fast the answer came and, when a hit shows it, the real delay.
- How far ahead a shot aims is unchanged. One measured hit is not enough to change it.
- Not tried in a real round yet.

## 1.0.0-rc.121 — 2026-12-27

- **Gun shots use the start point beside the target again.** What the target wears or holds counted as an obstacle, so the search for a start point threw out nearly every line and the shot left from your gun across the whole distance. On real characters it was used in 0 of 72 tries before and in 25 of 72 now; the rest keep the line from the gun. In the recorded rounds all 27 bullets that met a target's hat, hair or held item were kills.
- **Throws by hand** go at whoever is in plain view. A hat, another player, a low crate or an invisible part in between made the script see nobody, and the knife then flew at your cursor. In the last two days 18 of 19 throws with a target killed and 1 of 33 at the cursor.
- **Knife triggerbot** takes somebody in plain view the same way.
- A **click during the reload** is no longer sent. The server drops it, and it restarted the script's own wait for the next shot. The click now leaves the moment the gun is ready.
- **Coins and invisible parts** stop the server's bullet, so a line without them is preferred.
- The shot result now says whether a bullet stopped before the target or flew past.
- Without magic bullet and magic throw, walls still protect. Protected players are never attacked.
- Not tried in a real round yet.

## 1.0.0-rc.120 — 2026-12-26

- **Sure shot** is gone. It held a click back for up to a second to wait for a better moment, and when the target slipped out of sight in that time the click was lost. Nothing waits any more: a gun click fires at once and a throw leaves as soon as its charge is over.
- What Sure shot switched on is now always used: the best start point beside the target, the contact that goes out with a throw, magic aim straight at the nearest opponent, and the insane triggerbot. If you had Sure shot off, you were playing without all of it.
- **Throws made by hand** are no longer cancelled after the charge because the blade might graze cover or the predicted line moved. The knife then flies from your hand at the target if it is in the open, or where you point. Automatic throws stay strict, and protected players still stop every throw.
- The contact that goes out with a throw uses the target the throw already chose, and only goes out when the knife really leaves.
- Checked with the send code and mocked remotes only. Not tried in a real round yet.

## 1.0.0-rc.119 — 2026-12-26

- **Kill aura** has no range limit at 1,000, the end of the **Aura range** slider and the default. It also reaches people with a role who are further away than that, such as far outside the map. Lower values limit it as before. Kills were measured up to 1,000 studs; further is not tried on the live server yet.
- Team rounds keep their own range of 30 studs. **Aura range in team rounds** has no limit at 1,000 either.

## 1.0.0-rc.118 — 2026-12-26

- **Team rounds** such as Snowball Fight: kill aura no longer wipes the other team by itself. An aura left on from an earlier round goes off when a team round starts and tells you; press K to use it there. It then reaches 30 studs instead of the whole map, adjustable with **Aura range in team rounds**. Normal rounds are unchanged, and Kill all still reaches everyone when you press it.
- **ESP** in team rounds shows the enemy team only. Your own team is no longer marked.
- **Camera lock** (;) works with a knife too, so it also works in team rounds. The quick juke ends behind your opponent whenever you may use a knife, not only as murderer.
- **Knife throws** now also report a contact as the knife leaves your hand, the same way kill aura does. The server has counted that contact at any distance, so a target who turns, jumps or stops afterwards should already be hit; the blade still flies. Without magic throw the way from your knife to them must be clear, and the knife stays raised for up to half a second until it is. Not yet tried on the live server together with a throw.
- **Gun aim** waits for a surer moment, up to one second instead of half a second, and asks for more certainty when your delay is short. In a simulation of the hardest movement, random turns and jumps, hits went from 92 to 94 of 100 at 100 ms of delay, from 84 to 91 at 150 ms and from 81 to 84 at 200 ms. Strafing went from 91 to 94 at 200 ms and stayed at 92 at 100 ms. Shots that are already sure still leave at once. While a triggerbot shot is held it is recalculated 25 times a second instead of on every frame.
- A gun shot cannot be made certain: the server traces the bullet when your click arrives, and until then the target can still turn. Follow-up shots cover most of what is left.
- The knife wall tests and the send test for throws existed but were never run. They run with every check now, and so does the repaired test for the magic bullet's direct shot.

## 1.0.0-rc.117 — 2026-12-25

- **Kill aura** works again and uses the stab. It reports everyone in range at once from where you stand, through walls and however they move. Measured on the live server: kills at 57 studs, 145 studs through a wall and 1,000 studs, each in under 0.1 s and without moving you.
- **Kill all** does the same for every opponent and stops after 8 seconds. It took 0.11 s live. The old Kill all modes, target priority and retry are gone.
- New **Hitbox extension** (F10), on by default. Your own stabs and the knife triggerbot reach 30 studs, adjustable from 7 to 300. It replaces the old reach extra on F9 and F10.
- **Map voting** now gives about 20 votes for one step on a pad (16 to 22 in eleven votes), before it stopped after 3. About 20 is the most one account can get: voting is open for 15 seconds and every vote needs a respawn.
- The **Christmas modes** are supported: Snowball Fight with its two teams, and Toy Shop. Before, the script took Snowball Fight for a normal round and everyone in it for the murderer. New limited-time modes are recognised by the roles the server sends.
- **Quick juke** (B) never moved you unless you were already walking, because the walk command came too late in the frame. Fixed.
- New **Crazy** style for juke and trickshot, on by default. The juke is five dashes in 0.55 seconds at 62 studs per second with hard turns, and as murderer you end up behind them. The trickshot (Y) is one of eight flips and spins, up to 13 studs high, that shoots or throws on the way. The automatic versions keep the switch you had.
- Removed **Downward contact** (fling) and **Stable body colors**. Invisibility is no longer called experimental. K no longer closes the menu.

## 1.0.0-rc.116 — 2026-12-25

- New **Follow-up shots**, on by default. A shot cannot be steered once it left, so a late turn can still dodge it. If the target survives your click, the next shot or throw goes out by itself as soon as the weapon is ready, two more at most. Stabbing, putting the weapon away or attacking somebody else stops it.
- Thrown knives now account for the target moving while the blade is in the air, and prefer to fly the way the target runs. The blade is checked in steps, one per frame, so somebody running towards it could step over it: 6 of 41 timings in the test, against none from behind.
- Magic bullet (P) and magic throw (M) go straight for the nearest opponent, in any direction and through walls. The old, slower search is only used when no line beside them is open.
- With P and M off, walls count. The start point of an ordinary shot or throw must have a clear way from the gun or knife in your hand, so nothing goes around or through cover. Follow-ups and the triggerbot obey the same rule.
- New **Insane triggerbot** option, on by default and used while a triggerbot is on. It fires as soon as the server accepts the next shot, and the knife triggerbot also throws. With P or M on it picks the nearest opponent anywhere.
- Measured on the live server by firing into the sky: a second gun shot is refused 2.2 s after the first and accepted after 2.3 s, a second throw is refused after 1.7 s and accepted after 1.85 s. Several shots or throws at once count as one. The script waited 1.5 s for the gun, so its next automatic shot was often refused; it now waits 2.35 s.
- Moving dummies in the game client at about 100 ms of delay, 18 each for seven movements, knife from 40 studs: 121 of 126 hit by the first throw, all 126 within three. Offline simulation of six movements: 1,200 of 1,200 within three throws.
- Not a guarantee: the server decides every hit, and somebody who reaches cover or leaves in time still gets away.

## 1.0.0-rc.115 — 2026-12-25

- Players outside the map now keep their role. Anyone who still has a role this round and is not dead is shown by ESP and can be targeted, on a roof, under the map or in the lobby. Before, leaving the map area made them invisible to the script.
- ESP and gun ESP also work while you are in the lobby or far away from the map yourself.
- Still not targets: people who died this round, spectators, and people without a role. Roles left over from the last round do not count while nobody is inside a map.
- Lobby NPCs are not targets because the server does not let them die: a thrown knife reached one and stopped on it, and its health stayed at 100.
- Measured how far a player on your screen is behind the server, with two players in Roblox Studio at almost no ping: 44 to 84 ms has to be aimed ahead, plus your own ping. The delay the script already uses is inside that range, so it was not changed.
- Aim on moving dummies in the game client at that delay (about 100 ms). Ordinary gun aim: 112 of 112 shots hit, 16 for each of seven movements. Ordinary knife throws from 40 studs, about 13 each: 100% standing, running, zigzag, jumping and running jumps, 92% strafing, 77% fully random (23 to 85% before for the moving ones).
- Not a guarantee: someone who turns after the shot has left can still get away, and the server decides every hit.

## 1.0.0-rc.114 — 2026-12-25

- Fixed being stuck in one place after a fling. The script kept retrying while the target was out of reach and put you back on your starting spot every frame, with no time limit. The fling now ends as soon as the target is launched, after three seconds without a reachable target, or when you press a movement key.
- New **Sure shot** option, on by default. Ordinary gun and knife aim keep their own choice of target, then start the shot beside that target on the line that covers most of their possible moves. Before, only magic bullet (P) and magic throw (M) did this.
- The possible moves are now played out from how that player has moved in the last five seconds: how long they hold a direction, which way they turn, how soon they jump again. A turn that is already under way is followed to its end, and places behind a wall are left out.
- If the line is not certain enough, a click or a raised knife waits for up to half a second, because a target who has just turned rarely turns again at once.
- Measured on moving dummies in the game client, before and after. Ordinary gun aim with 166 ms of delay, 16 shots each: zigzag 69 to 100%, running and jumping 62 to 88%, jumping 94 to 100%, random 88 to 88%, strafing 100 to 88%. Ordinary knife throws from 40 studs with 180 ms of delay, about 10 each: zigzag 0 to 100%, jumping 20 to 100%, running and jumping 9 to 80%, strafing 44 to 89%, random 10 to 90%.
- Not a guarantee: the server still decides every hit, and small samples can be off by 10 points or more.

## 1.0.0-rc.113 — 2026-12-25

- Magic bullet (P) and magic throw (M) no longer bet on one predicted point. They list where the target could be when the attack lands (early, late, stopped, reversed, strafed, jumped) and use the single line that passes through the most of those places. It is still one shot or throw per request.
- They also learn from the target: the last three seconds of movement show how this player surprises you, and those surprises are covered first. Only movement seen in the current session is used, and nothing is saved.
- Your own clicks still fire at once. The gun trigger may wait up to 0.35 seconds for a surer line.
- Magic bullet, measured on moving dummies in the game client with 166 ms of delay, two runs of 44 shots each, before and after: jumping 64 to 77% became 100%, zigzag 68 to 73% became 89 to 100%, running and jumping 68 to 82% became 86 to 89%, strafing 68 to 93% became 80 to 93%, fully random movement 66 to 73% became 77 to 80%.
- Magic throw, same method with 180 ms of delay plus the knife's flight: jumping 48 to 52% became 98%, zigzag 41 to 52% became 98%, running and jumping 41 to 45% became 68 to 73%, strafing 36 to 73% became 45 to 89%. Fully random movement did not improve (about 40% before and after).
- Not a guarantee: a turn that has not happened yet cannot be known, and the server still decides every hit. Ordinary gun aim (P off) is unchanged, because the same idea did not help from a distant muzzle.

## 1.0.0-rc.112 — 2026-12-25

- Fixed a risk added in rc.111: aiming ahead of a target who dives or falls could carry you into the void with them. The aimed spot is now checked too, and the fling stays on the visible target if it is too low, too far or invalid.

## 1.0.0-rc.111 — 2026-12-25

- Fixed spin fling barely working. Contact was written before physics, so by the time your position was sent you were on average 24 studs past the target. It is now written after physics, right behind the target and driving into them.
- One touch is enough: contact speed went from 2,200 to 50,000 studs/s. On a real second account standing still, rc.110 needed 6 seconds for a 65-stud push at 260 studs/s. This version launched it in 5 of 5 attempts, in 0.9 to 3.9 seconds, four at 16,000 to 58,000 studs/s and one weaker at 1,300.
- Moving targets are aimed at where they really are, not where you see them. The fling sweeps every spot the network delay allows and follows running, turning, jumps and landings, repeated jumping and flying.
- The fling no longer interrupts itself because of its own speed, and each burst lasts 2 seconds instead of 1.
- In a simulation with 150 and 250 ms of delay each way, dummies that walked, ran, zigzagged, jumped, run-jumped, circled, flew or stood still were launched in 48 of 48 attempts: usually within 1 second, 2 to 3 for flying at high delay, 4.6 at worst. A real moving player is still unverified.

## 1.0.0-rc.110 — 2026-12-25

- Players are solid again. rc.109 let every player pass through you all the time; now only someone at fling speed (over 150 studs/s or 40 rad/s) does, until 3 seconds after they calm down.
- Flingers are checked right before every physics step instead of 20 times a second, so the hit is gone before it can land. If one gets through anyway, you are put back in the same frame and whoever was within 15 studs passes through you for 3 seconds, so there is no second hit.
- A hard bump can no longer trip or ragdoll you while anti-fling is on. Switching it off gives back the states the game had set.
- Fly handles like Infinite Yield: W/S/A/D push along the camera at full speed and stop at once, diagonals add up, E lifts, Q sinks, and your body points where you look. Space, Ctrl, the jump button and the mobile Up/Down buttons still work. E keeps throwing while a knife is in hand.
- Flicking the camera while flying is no longer mistaken for a fling.
- In a live MM2 client, simulated flingers (contact, one-frame spikes, tool drawn mid-attack, thrown loose part, speed hidden until physics) moved a character dummy 0.0 studs on screen, and a calm player walking into it stayed solid in all 458 measured frames. A real flinger on a public server is still unverified.

## 1.0.0-rc.109 — 2026-12-25

- Fixed anti-fling not stopping flings. The shield only switched on after it had seen a player at fling speed, so the first contact always landed, and the single rewind that followed was used up before the next hit. Every other player now passes through you on your screen from the first physics step, whether or not they look like they are flinging.
- Tools and parts a player gains mid-attack are passable at once instead of up to a second later, and collision that the game turns back on is off again on the next step.
- Loose parts within 7 studs of you at fling speed (over 150 studs/s or 60 rad/s) are passable before they can hit, until 3 seconds after they calm down.
- The shield now stays on while you are invisible, seated or on a fling spot flight. It only steps aside while your own fling needs to hit someone.
- In a live MM2 client, a character dummy hit by simulated flingers was thrown 5,967 to 30,048 studs with rc.108 and moved 0.0 studs with this version (contact, one-frame speed spikes, tool drawn mid-attack, thrown loose part). A real flinger on a public server is still unverified.
- Removed the built-in protection for the NotroFable account. It can still be excluded by hand like any other player.

## 1.0.0-rc.108 — 2026-12-12

- Reverted the two unverified rc.107 behavioral changes after reports of repeated aim-without-release. Restored the original precharge target sampling and 550 ms automatic retry gate; Astra's read-only comparison found the 180 ms retry could make an existing charge/cancel failure recur more visibly, while removal of the first sample was not demonstrated to improve real hit acceptance.
- Fixed an independently reproducible manual-throw bug: with M-mode enabled, an unsuccessful alternate-origin search would force a target-assisted fallback even for explicit E/right-click inputs, cancelling a throw rather than allowing the native cursor path. Manual throws can now fall back to the cursor; selected-player automation and bystander exclusion remain protected.
- Corrected diagnostic reporting: a native cursor request is not described as an assisted shot, and a request already dispatched before a sound/animation failure is not labelled as cancelled before dispatch.
- Expanded regression coverage: full production Luau knife lifecycle tests confirm M/manual cursor fallback, protected-player rejection, and strict M no-fallback. Source-extracted charge/cancel tests verify actual retry timing boundaries, role exclusion, stale tokens and post-dispatch status. Actual in-game hit rate remains unmeasured.

## 1.0.0-rc.107 — 2026-12-12

- Fixed a wasted precharge full-body target solve for explicitly selected, valid M-mode knife targets. Their first prediction is now made from the fresh release-time pose; ordinary knife aim and automatic target-eligibility guards remain unchanged.
- A charged knife that must cancel for a temporarily lost predicted body ray, rapid target movement, cover change or drifting muzzle can attempt a new independently checked throw after 180 ms instead of a blanket 550 ms delay. Stale tokens, manual throws, exclusions, role changes and unexpected failures retain their prior guards and longer retry intervals.
- Added read-only LastKnifeThrowCancel diagnostic metadata with reason and next eligible retry time to distinguish a cancelled charge from a dispatched knife.
- Added 14 source-extracted charge/cancellation regression tests, including live production cancel wiring, normal/manual mode isolation, excluded targets, stale tokens and post-dispatch cooldown preservation. No accuracy multiplier or inevitable-hit claim is made for unpredictable future movement.

## 1.0.0-rc.106 — 2026-12-12

- Hardened Sheriff gun and knife selection against missing screen projections, NaN and infinite cursor/viewport coordinates. The scorer now fails closed for invalid samples instead of throwing or contaminating the rank ordering, preserving all valid ordinary and P/M scores.
- Hardened the shared P/M alternate-origin candidate engine against NaN/infinite target and muzzle coordinates, and degenerate nonfinite travel. It exits before direction normalization, CFrame.lookAt, or integer coordinate hashing can produce invalid geometry or an exception.
- Removed repeated vector-length and direction computations inside each alternate-origin candidate search without changing its validated origin set, range/corridor checks, mode isolation or server-authoritative outcome.
- Added source-extracted, red-to-green malformed-geometry/aim-score regression coverage. Strengthened the test that ordinary alternate-origin candidates require their muzzle and body corridor validations; it previously asserted merely that some test path had been checked.
- Astra independently reviewed mathematical limits: no client-only method can prove a guaranteed server-accepted hit when authoritative state, collision or latency remains unknown.

## 1.0.0-rc.105 — 2026-12-12

- Corrected M-mode knife targeting's mixed-coordinate ranking: previously visible opponents were scored by pixels to the mouse, while offscreen opponents received a 1,000,000-point penalty plus world distance. Unrestricted M-mode now compares both using actual world distance even without a usable cursor. Normal knife modes, regular reticle selection and P-mode gun scoring remain unchanged.
- Hardened gun/knife selection against unavailable screen or mouse coordinates by skipping a candidate with no valid score instead of throwing an exception or assuming a hit.
- Added source-extracted Luau regression assertions for M-mode offscreen/no-cursor scoring, normal knife mode isolation, malformed visible-screen input, and production behind-camera body sampling. No claims of guaranteed hits or server authority changes.

## 1.0.0-rc.104 — 2026-12-12

- Fixed Full-screen gun Triggerbot wrongly treating the free mouse being outside the viewport as an aiming failure. Full-screen mode uses visible-body world-distance ranking without a pointer, substitutes a valid viewport-center selection anchor only for its on-screen solver, and allows that automatic request through the firing input check. Center FOV, Crosshair ray, Expanded hitbox and manual gun clicks continue to require their usual cursor input.
- Improved Kill Aura focus recovery: native Roblox InputBegan restores an outdated focus latch when WindowFocused was missed; menu/chat, eligibility, exclusions and ready-weapon checks still block invalid requests.
- Eliminated repeated Kill Aura touch-cleanup work on every heartbeat while waiting for the same paused condition. One pause cancels active contacts; fresh pause transitions still cancel.
- Bounded failed single-target Kill Aura stab/throw retries to a 50 ms scan interval (100 ms in Low effects) rather than re-solving an unready ranged knife target at 144–240 Hz. Accepted attacks still use native cooldowns.
- Reduced passive performance spikes by skipping the redundant, expensive gun/knife HUD target solve while a corresponding Triggerbot or Kill Aura is already running its own independently validated combat selection. Actual manual clicks and automated shots continue using fresh target queries; switching the automation off resumes normal status previews.
- Cut idle/lobby/spectator full-roster motion-history sampling from up to 50 Hz to at most 10 Hz when no weapon is managed; live weapon/camera-lock/dodge sampling and forced fire-time updates retain their original fast paths. Added PreviewScansAvoided and IdleMotionScansAvoided counters to support diagnostics.
- Added red-to-green source-extracted regression coverage for full-screen gun sends, no-pointer screen policy, aura window focus, paused cleanup and rejected-throw retry backpressure. P/M modes are still experiments; no client can promise server-accepted hits or never miss.

## 1.0.0-rc.103 — 2026-12-12

- Fixed gun Triggerbot's stale mode-switch backpressure: switching P mode, the gun trigger mode, or its FOV immediately clears a previous expensive-scan rejection and evaluates the new mode, while preserving gun cooldown and other eligibility guards.
- Fixed knife-only triggerbot requiring the gun Aim assist switch. The knife trigger now remains independent of gun aim and Magic Bullet; gun firing still requires its usual aim switches.
- Corrected knife negative-scan tracking: an eligible knife target's movement now invalidates the short rejection cache even when gun triggerbot is off; the old cache only tracked gun-eligible opponents.
- Fixed same-server hot reload dropping the Knife Triggerbot ON preference: old-client cleanup disables both trigger flags, but the previous startup snapshot previously restored only the gun flag. Both preferences are now preserved before cleanup, with explicit regression assertions.
- Added a safe recovery path for missed Roblox WindowFocused events after alt-tab/executor transitions: fresh native InputBegan input can restore trigger focus and invalidate the previous scan delay. Engine input only arrives in the foreground; chat/menu safeguards and cancelled-knife-contact safeguards remain active.
- Expanded source-extracted Triggerbot tests to cover mode/FOV switches after expensive scans, independent knife controls, moving knife targets, focus recovery and the existing 240 Hz negative-cache workload. No guarantee of hit registration or a specific FPS multiplier.

## 1.0.0-rc.102 — 2026-12-12

- Cut redundant physics work from experimental P/M origin generation: P-mode now checks the actual muzzle-to-virtual-source corridor **once for its selected origin**, not separately for every candidate around every opponent. Normal muzzle-only shots still check every required path, and a blocked real muzzle cannot silently invalidate an otherwise clear experimental P source. Verified with source-extracted candidate, screen-policy and final gun-send tests; no unverified FPS multiplier claimed.
- Fixed knife blade-sweep crashes and stale sweep timestamps when the local character disappears, its HumanoidRootPart streams out or its handle is unequipped during an active stab. The next valid weapon pose resumes with a fresh sweep origin.
- Fixed an exception when a delayed GunFired reply arrives after the weapon handler's animation tracks have already been cleared. The server-correlated response now enters the shot log whether or not the animation remains available.
- Unconfirmed/expired gun requests now preserve origin mode (including P experimental origin), target/shooter movement and selection timing. Unknown responses remain distinct from actual reported misses.
- Restored the complete Luau regression suite, including the previously broken P gun-send integration fixture, active knife-sweep fixture and 36 updated P-shot checks. Added isolated tests for respawn/unequip blade safety and delayed gun-reply safety. Also included candidate generation regressions in the standard runner.
- Advanced CI's pinned Luau compiler from 0.739 to the 0.749 release used for local verification: the older compiler exhausted its local-register allocator compiling the existing large entrypoint, before tests could run. Keep a fixed audited source commit rather than following an unpinned moving branch.
- Server-side acceptance of displaced-origin shots remains unverified without a connected live game client; no client-side script can guarantee that the game server registers every hit.

## 1.0.0-rc.101 — 2026-12-12

- Fixed a camera-lock acquisition/track discrepancy: a murderer could be visibly unobstructed to the camera but physically covered from the equipped gun's actual muzzle. Camera lock now checks both camera and muzzle paths at acquisition and on each tracking update, while still trying exposed lower-body parts. A temporarily missing muzzle pauses tracking; a missing muzzle at acquisition refuses the lock instead of binding to an unusable target.
- Fixed Expanded Hitbox auto-acquisition of locally invisible opponent body geometry: the enlargement remains restricted to visible, queryable and plausibly sized body parts, with no change to ordinary gun aiming, server authority or excluded-player protections.
- Repaired outdated exact-source regression fixtures and extraction boundaries for Sheriff Dodge, gun camera lock, fake-lag animation, mode/role authority, gun and knife policy, crosshair acquisition and the current Smart Normal/trigger solver. Added independent focused test runners for the Sheriff Dodge, camera-lock, fake-walk and crosshair pipelines.
- Confirmed these targeted tests pass, while the complete historical suite still contains an outdated full target-side gun-send fixture requiring further migration to current runtime dependencies. No claim of guaranteed server hits or zero frame stalls.

## 1.0.0-rc.100 — 2026-12-12

- Fixed a gun triggerbot/Smart Normal routing defect found in live rc.99 diagnostics: automatic on-screen trigger calls were incorrectly going through the manual Smart Normal solver, producing more than 1,000 repeated offscreen/cover rejections and up to 51.7 ms per gun scan. Smart Normal now applies only to an ordinary manual, non-P, non-locked click; the automatic trigger uses its own viewport/FOV-constrained body solver.
- Reverted the rc.98 offscreen P-mode real-muzzle preference that caused an additional expensive full-body scan for every otherwise clear offscreen P request. The previous fallback to the real gun muzzle when the displaced origin is blocked remains, as do P's 360-degree acquisition and separate input policy.
- Corrected rc.99 backpressure ordering: refreshing actual gun/knife ownership and expiring pending shot feedback is no longer postponed by a late frame, slow settings/learning save or periodic network-ping collection. Deferral remains limited to nonessential visuals, persistence and pickup work.
- Added source-extracted Luau tests for automatic versus manual Smart Normal routing, P-mode selection, and the background scheduler's critical weapon synchronization ordering. Changes improve response and prevent a confirmed wrong solver path; game-server hit acceptance is not guaranteed.

## 1.0.0-rc.99 — 2026-12-12

- Reproduced persistent lag in a live rc.98 client: a historical 5.9-second frame gap, 327 ms peak settings write, 158 ms peak behavior-archive write and several 126–249 ms spectator frame stalls. Windows had about 1.36 GB free physical memory. No claim of eliminating Windows, GPU, server or third-party stalls.
- Automatic settings saves now also defer while spectating an ongoing round; previously a death caused the active-round guard to turn off and could permit a synchronous settings write in the spectator camera.
- Learning saves no longer force an immediate disk write when the player dies; pending model changes are retained across hot reload and flushed after the recorder reaches idle. Manual save/unload still persists explicitly. A disabled recorder cannot leave the phase guard stuck.
- Spread the expensive Player ESP and dropped-gun ESP passes across different periodic callbacks instead of combining them every 0.5 seconds; manual menu updates still refresh both immediately.
- Staggered periodic ping collection away from the 0.2-second weapon/visual work pass. After a major late frame, nonessential periodic work backs off temporarily but is allowed to run at least every 750 ms during sustained low FPS.
- A settings or learning file operation exceeding 8 ms yields the remainder of that background refresh instead of immediately stacking weapon/UI/visual work onto the same slow frame. Added separate performance counters and isolated regression tests for visual scheduling, spectator persistence and slow-frame backpressure.

## 1.0.0-rc.98 — 2026-12-12

- Fixed a P-mode 360-degree gun-trigger mismatch: the actual firing handler still rejected shots whenever the mouse was outside the Roblox viewport, even though the P target selector correctly allowed offscreen opponents. P no longer requires an input anchor for manual or automatic selection; F7 without P keeps its normal reticle/viewport policy.
- If P-mode selects an opponent outside the camera frame and a strict, timing-verified shot is also available directly from the actual gun muzzle, prefer that real-muzzle ray rather than a speculative target-side origin. Keep the selected opponent, wall/other-avatar checks, protected-player exclusion and gun cooldown. If the real muzzle is blocked or no verified body solution exists, retain the original alternate-origin path. Skip the extra prediction scan entirely when the direct muzzle-to-body ray is blocked.
- Added standalone Luau regression coverage for offscreen manual and trigger targeting, original F7 behavior, protected cover, strict identity, conservative timing and avoiding unnecessary prediction scans. These changes improve eligible client-side requests but cannot force the game server to accept a displaced shot or guarantee hits through cover.

## 1.0.0-rc.97 — 2026-12-12

- Confirmed rc.96 still exhibited a 5,188 ms peak and an 859 ms freeze in a seven-second live sample while actually playing, even though its slowest logged background job was a one-off 131 ms visual update. The PC also had roughly 1 GB of available RAM, about 2 GB in Windows memory compression and frequent paging. Script changes alone cannot guarantee elimination of GPU, system-memory or server stalls.
- Reload now calls the previous script's cleanup with an explicit same-session flag. When supported, it skips forced, synchronous settings/learning writes and the full behavior-log export because these records are transferred into the replacement instance. Manual Unload and explicit Export/Save still persist normally. The first upgrade from an older build may still run its old cleanup logic.
- Completed-round export jobs detect an unloaded owner and stop before file writes. The new script resumes inherited queued jobs only while its own recorder is idle, preventing orphaned old workers from writing during later gameplay.
- Replaced repeatedly removing 150 leading entries from a large pending event archive with a linear `table.move` and tail clear.
- Added a bounded, disabled-by-default per-frame callback timer: `getgenv().MM2Assist.StartLagTrace(30)`, then `getgenv().MM2Assist.GetLagTrace()` to list script callbacks by maximum execution time. It does not change combat settings.
- Tested archive preservation and worker transfer, lag tracer behavior, and compiled Luau. On heavily memory-constrained systems, closing unused programs after saving their work may still be necessary to eliminate long paging stalls.

## 1.0.0-rc.96 — 2026-12-12

- Investigated a live MM2 client running rc.94: observed a 6,278 ms frame stall, a 6,410 ms settings-save peak and 45 ms automatic gun scans. Settings JSON encoding measured under 1 ms. Executor file writes are synchronous and can stall the Roblox scheduler.
- Defer automatic settings writes during a live round, coalesce changes, debounce for 0.75 seconds, space automatic writes by 8 seconds and back off failed writes for 30 seconds. Pending changes flush in intermission. Explicit **Save all settings now**, reset and unload remain immediate and may still block if executor storage is slow.
- Update visual threats every 0.2 seconds, while body ESP and dropped-gun adornments refresh every 0.5 seconds (twice as slowly in Low effects). Menu changes refresh immediately. Stop reassigning unchanged invisible-body adornment properties.
- After an automatic gun scan lasting at least 8 ms, delay further automatic scans for 35–120 ms depending on measured cost, even during rapid camera motion. Inexpensive checks, manual shots, knife triggerbot and weapon cooldowns are unchanged. Include per-background-job peaks and settings file-write timing in diagnostics.
- Add source-extracted Luau tests for queued writes, visual update intervals and expensive-scan pacing. Other game scripts, executor or server behavior can still cause freezes.

## 1.0.0-rc.95 — 2026-12-12

- Permanently protect Roblox account `5245130667` (@Chikasid) alongside existing NotroFable account. Shared combat-target checks reject protected accounts across roles, including lookalike display-name cases. Built-in exclusions survive clearing custom exclusions.
- Repair ordinary Kill Aura when a managed knife controller could not take over. If the native KnifeClient is active, Aura can send one short-range stab and body-contact request, without modifying the normal controller. The fallback is limited to 6.5 studs and respects roles, cover, focus, input blocking, cooldown, and exclusions.
- Keep Kill Aura independent of Aim assist; enabling it no longer changes the user's Aim preference. Kill all burst and ranged throws explicitly require the managed controller rather than crashing without it. Existing hybrid P/M shots and full-body knife prediction are unchanged.
- Add source-extracted Luau regressions for permanent exclusions, native fallback, range, cooldown, and failed requests. **Actual Roblox server damage remains unverified without a live match.**

## 1.0.0-rc.94 — 2026-12-06

- **Independent solver-review hardening:** ensure conservative gun timing rays intersect the *exact chosen part*, not an included child; correct knife intercepts that converged on a later valid crossing instead of the earliest; independently test a bounded number of samples that start farther away but become reachable during a turn; avoid duplicate failed offset solves and enforce an absolute deadline inside the body-part intercept loop. Preserve existing gun cooldowns, protected-player checks, and actual collision bounds. Tests cover a 33 ms versus 50 ms crossing, a longer-at-acquisition body point that becomes reachable, wrong-body timing samples and expired scan budgets.
- **Hitbox shape and movement corrections:** normalize hybrid gun confidence by each current body part's own rotated X/Y/Z dimensions rather than the shortest overall axis, avoiding falsely "safe" long-edge points on wide/thin rigs. Initial gun/knife sample probes must intersect their exact intended body part, not another part admitted by a character-wide filter. Gun/knife interior insets now scale down for genuinely miniature parts without inflating the actual hitbox; tiny/invalid parts remain guarded. For knife flight, recover physically reachable inward torso samples even when the center slightly exceeds the flight limit; detect abrupt trajectory changes before accepting an analytic late intercept, and prefer earlier supported intercept windows. Full-body knife correction now resamples each replacement part's own motion anchor using the equipped tool instead of mixing an old model with a new body snapshot; extra candidate solves remain bounded. Add source-extracted nonuniform/rotated R6/R15, narrow hitbox, off-center intercept, sharp-turn and fresh-part-motion tests. No local calculation guarantees a real server hit or predicts unobserved future turns.
- Final review follow-up: apply post-hybrid blocker refresh, the wider cover corridor and in-bounds body samples to **native gun interception** as well as custom gun shots. Both gun controllers now require the final body-only ray to strike the exact selected part, not an included descendant. Keep the original physical blade collision sweep while adding a separate queryable-width sweep for noncollidable map cover; split each into consecutive 1,023-stud segments so valid long-range checks cannot trip Roblox's 1,024-stud Spherecast limit. Add source-extracted tests for late native blockers, out-of-bounds samples, exact ray identity, long swept routes, and physical/queryable cover. These checks hold uncertain requests; they do not override server hit registration.
- Reduce locally avoidable gun and knife misses without claiming server-guaranteed hits. Hybrid gunfire now requires the conservative 0.16-stud cover-corridor proof even when Conservative Gun is OFF, checks that the final predicted body sample remains inside its current queryable part, and refreshes bystander/equipment blockers after the final hybrid scan. Assisted knife throws must retain a body-only intersection and a clean full-blade swept path from the actual validated source; no unchecked torso shot can survive a failed full-body correction. Recheck automatic-release eligibility, protected-player identity and knife-handle drift immediately before dispatch. M future-origin seeds retain their creation-time torso pose and refuse stale seeds; cursor-only fallback is classified as manual, and knife cursor ranking uses viewport coordinates, not unadjusted GUI screen coordinates. Add source-extracted final-ray, body, sweep, forecast, dispatch, manual-fallback and viewport regressions plus live client-local geometry verification. Real server damage, future target movement, and unknown gun replies remain unverified.
- Add **Stationary hybrid** Kill all mode after reviewing public MM2 aura techniques: keep the local character in place, make one near-body burst for eligible visibly clear targets within native stab reach, and use the existing strict, predicted charged-throw path for farther targets. Only the optional M-mode throw may defer a blocked distant path to its final trajectory checks; nearby melee never bypasses cover. Preserve Burst and Aimed throws for existing saved preferences, make the hybrid mode the new default, and use a bounded 30–120-second target-count deadline. Separate real local contact requests, attempted knife charges, and observed eliminations; never label requests as confirmed kills. Add source-extracted aura regression coverage including simultaneous near/far candidates and unchanged local position. Server-side range and damage validation remain authoritative.
- Harden triggerbot opt-out and input safety: disabling knife triggerbot, losing focus, blocking input, or unloading permanently cancels the current automatic knife-contact window, even after a quick off/on or focus recovery; a new manual stab resets that marker. Preserve the last gun send's cooldown when a handler is recreated, including successful native manual pass-through calls, without counting held/failed/unrelated requests. Hide the Center FOV circle while experimental P-mode ignores that radius. Fail closed on transient UI-state failures. Add source-extracted opt-out, native cooldown, manual-stab reset, missing-crosshair-anchor and effective-overlay regressions; no client-side change guarantees damage.
- Improve enabled Hybrid Gun aim when a nominal shot has a clear **map** ray but no current-body intersection. Validate original queryable hitbox geometry before skipping correction, including near-endpoint ray tolerances; scan bounded interior points for invalid, moving edge and near-face shots, preserving a better original. Keep corrected Center FOV shots within the input-time radius. Native gun interception now repeats the ordinary final body-ray validation, and crossfire broad-phase covers the full swept-motion horizon; target-held equipment is checked separately from the intended body. Expose local intersections, scans, retained points and corrections in the menu and split shooter/target movement miss counts. Add source-extracted hybrid/path/redirect regressions and Roblox-native dummy geometry tests. Actual damage remains server-controlled.
- Harden opt-in M knife selection against partially occluded avatars: when the knife handle-to-torso ray is obstructed, probe a bounded set of queryable major body parts as candidate sources and keep bounded projectile-width, origin-overlap, player-exclusion and predicted-body checks. Enable low-priority arm/leg body samples only for explicit covered-origin M solves, preserving ordinary knife targeting and previews and excluding transparent/tiny limbs. Apply one shared deadline/solve budget across the opponent roster, including late prediction results, and report incomplete scans separately from proven geometry rejection. Preserve late torso routes when adding future and limb candidates, and require live limb position/queryability and swept-width evidence before release. Exclude explicit spectator rows even within detected map geometry. Report origin seed separately from final aim part; neither local geometry nor dispatch verifies server damage. Add source-extracted head/shoulder/full-cover, spectator, limb priority/release and deadline regressions plus native head-above-cover geometry tests.
- Expand opt-in M knife source search to the target's rear side when the entire avatar is hidden from the shooter; test 240-stud height differences and locally clear rear paths behind an occluding wall. Keep strict projectile/swept-width, origin cover, protected-player and server-authority checks. Distinguish physically alive out-of-round avatars from eligible round opponents in M scan diagnostics, without sending requests at lobby spectators or assuming a living Humanoid is server-damageable.
- P/M targeting fixes: when P-mode's otherwise clear alternate-origin shot fails speculative timing checks, try a directly verified opaque/queryable current-body ray without claiming it predicts motion or guarantees a server hit. M-mode now searches near targets within six studs, permits separately validated alternate origins behind the real-handle corridor, and forecasts fast moving/jumping targets from the actual intercept lead. Maintain one request per attempted shot, bounded scans, target identity and exclusion checks, map cover and swept knife-width validation. Source-extracted and client-local Roblox geometry tests cover close targets, 280–470-stud/s motion, walls and non-queryable parts; live opponent hits remain server-controlled.
- Improve selected-player fling persistence and movement tracking. Remove the ordinary running-speed start refusal, update spin approach direction from observed target movement/reversals, and continue manual spin bursts until stopped or the target is eliminated; Fling all retains bounded attempts. Own noclip yields to fling contact and restores afterward. Collisionless/noclipping targets are diagnosed instead of claimed as successful physical flings. Verify with isolated Roblox physics dummies; live server replication remains unconfirmed.
- Fix P-mode failing to send offscreen gun requests when a wall blocks the real muzzle-to-virtual-origin corridor. The P-only virtual-origin search now checks the outgoing shot geometry without requiring that connecting corridor; when the real muzzle has a valid shot, prefer it to the displaced origin. Ordinary gun and knife searches keep their original checks. Server acceptance of alternate origins remains unverified.
- Add **Smart normal Sheriff shots**, enabled by default. With experimental P-mode OFF, manual clicks use the existing predictive gun solver against the visible, eligible murderer while firing from the genuine character gun muzzle. The choice uses conservative timing and valid body exposure; it does not teleport the gun or invent server damage.
- Hold the shot rather than using an unvalidated wall/cursor fallback when no safe normal-shot solution exists. A separate switch restores normal cursor behavior on demand. Automatic triggerbot and experimental P-mode remain independent.
- Add a live normal-shot status indicator and debug snapshot diagnostics. Validate real-muzzle selection, no-waste rejection, screen/cover exclusions, protected-player filtering, legacy cursor fallback and settings persistence in source-extracted tests.
- Real server accuracy still depends on latency, replication and hit registration; this update does not guarantee a kill or a 100% hit rate.

## 1.0.0-rc.93 — 2026-12-06

- Fix Knife Triggerbot being forcibly disabled during startup despite a saved ON preference. A loaded preference now remains ON until the user disables it or an intentional stop action runs; normal game-role, input, line-of-sight and cooldown checks remain in force.
- Add a source-extracted regression covering saved Knife Triggerbot restoration. Preserve all rc.92 Sheriff Dodge, Fake Lag Walk and other feature autosave fixes.

## 1.0.0-rc.92 — 2026-12-06

- Persist Sheriff Shot Dodge through the same configuration path as other menu toggles and F1, including a saved 12–250-stud reaction radius. Prefer the equipped Sheriff's actual gun-ray attachment direction over root-body facing when available; keep role, clear-path, protected-player, juke cooldown and movement guards.
- Preserve the live Sheriff Dodge state when upgrading an older running hub, and avoid turning saved dodge off when the previous instance unloads. The Dodge page now uses the standard toggle and status UI.
- Persist Fake Lag Walk and its movement animation speed, the chosen auto-knife-dodge state, Knife Triggerbot's saved ON/OFF preference and opt-in experimental gun/knife targeting preferences. Temporary fake-death poses remain session-only and never automatically reactivate after respawning.
- Add a **Fake death (F3)** button and current status to the Dodge page for the existing combined loader, and a **Save all settings now** button under General Settings. Regular menu toggles save immediately in addition to the existing periodic autosave.
- Add source-backed Sheriff Dodge and save/load regression checks, including first-person muzzle direction and unload preservation. No feature guarantees a shot dodge or server-accepted damage.

## 1.0.0-rc.91 — 2026-12-06

- Add **Unlimited combat target range**, enabled by default, to remove the former 1,000-stud *selection* cap for eligible Sheriff shots, knife aim and Kill Aura. All physics queries remain finite and limited to 14,000 studs, below the Roblox 15,000-stud raycast ceiling.
- Test short, close-to-target alternate origins before large experimental offsets. Keep protected-player filtering, shooter cooldowns, cover checks, predicted-body checks and the single-request-per-shot policy.
- Extend the optional swept-collision knife-origin test up to the engine-safe range when unlimited mode is enabled. The old 1,200-stud swept-trajectory restriction remains in effect when the option is off.
- Fix a common invisible-Aura case: the local-seat technique can displace the native knife position by thousands of studs, formerly outside Aura's target-selection radius. Prefer the already available magic-throw route while invisible when separately opted in, rather than relying on distant stab contact reports.
- Enabling Kill Aura from its own menu closes the menu so menu-input suppression does not silently block it. Retain the current K keybind, weapon-role requirements and cleanup behavior.
- Add source-extracted geometry and Aura regression cases covering 4,200–14,001-stud distances, finite cast bounds, protected players and remote-free firing tests. **Server hit registration and 100% accuracy are not guaranteed.**

## 1.0.0-rc.90 — 2026-12-06

- Add **Expanded hitbox** as a fourth, opt-in Sheriff/Hero gun-trigger mode. The crosshair may be up to **0–48 screen pixels** outside the projected visible torso/head bounding rectangle (default **16 px**) and still acquire the eligible target for the existing strict gun-shot validator. This does **not** resize character parts, change collision/query properties, or claim to modify server damage.
- A direct ray on an eligible body retains exact-ray behavior; an innocent, other player's character or foreground wall still refuses targeting. A backdrop behind an exposed opponent no longer causes false rejection. Both camera and gun-muzzle clearance are required at acquisition, while server-side hit confirmation remains authoritative.
- Only opaque, queryable, realistically sized torso/head parts qualify. Precheck projected bounding spheres to avoid computing all eight bounding-box corners for opponents far from the crosshair.
- Save a bounded **Sheriff hitbox margin (pixels)** slider in Sheriff → Gun Aim, defaulting to off unless **Expanded hitbox** is explicitly selected. Changing the margin invalidates the gun-rejection cache. Aim tuning reset restores the original mode and 16-pixel margin.
- Report virtual acquisitions separately from gun requests and confirmed results. Extend the extracted-source crosshair ray tests, trigger mode tests, support snapshot, UI structure checks and tuning-reset tests. All existing gun eligibility, prediction, bystander, cooldown and cover validators remain in place.

## 1.0.0-rc.89 — 2026-12-06

- Fix a live-observed weapon cleanup exception after a knife is destroyed during a round transition: restoring a saved client script now guards parent changes and clears the obsolete backup if the old Knife has a locked `Parent`. This prevents a single stale weapon from aborting subsequent updates.
- **K** now works from the open script menu when no text box is focused; enabling it closes the menu, and the notification displays Aura's real readiness state instead of an unconditional success label. Repeating K still disables Aura, and typing/other keybinds keep their previous safeguards.
- When an owned equipped Knife lacks an active weapon handler, Aura retries the normal registration path with a 0.5-second minimum interval. It keeps knife-role, visibility, distance and cooldown checks and does not force a remote attack.
- Clarify when a contact was sent from beyond 6.5 studs: extended selection radius does not bypass server melee validation. Preserve Sheriff-first, selected-player and nearest targeting priority.
- Add an aggregate `WeaponRestoreFailures` support counter without exposing player or weapon identifiers, plus source-backed regressions for the locked-parent race, missing handler recovery, extended-range feedback and open-menu K behavior.
- Merge the current `combined.lua`, fake-death, reach, walk, dodge and ESP updates without removing their bindings. Include the combined entrypoint and both optional extras in the checksummed release ZIP.

## 1.0.0-rc.88 — 2026-12-03

- Add an explicit gun-trigger mode selector in Sheriff → Gun Aim. **Center FOV** preserves the previous behavior and saved radius; **Full screen** temporarily ignores that radius without overwriting it; **Crosshair ray** requires a direct center-camera ray intersecting an eligible visible gun body part, then strictly locks the regular gun validator to that opponent.
- Crosshair raycasting fails closed for walls, innocent avatars, protected/dead opponents, accessories, invisible solid blockers and non-queryable body parts. It can skip a fully transparent target root or noncollidable visual helper but never bypasses normal gun cover, prediction, bystander and server-timing checks.
- Optional **Show gun trigger FOV** displays a non-interactive, viewport-aligned circle in Center FOV mode. No drawing executor, mouse movement, new per-frame rendering callbacks or active HUD overlay are required. The circle is hidden when disabled and destroyed on unload.
- Expand trigger diagnostics with aggregate last/mean/max gun selection time and estimated heartbeat frame rate. Do not expose player identifiers, access keys or raw shot positions.
- Save the chosen mode and overlay preference using existing settings; reject unknown mode values, refresh the FOV view after toggles or resetting tuning, and clear stale negative-cache entries when switching modes.
- Add crosshair-ray source-backed fixtures and trigger-mode/rejection-cache regressions alongside existing combat, gun timing, safety and UI lifecycle tests. No new automatic firing is enabled by default; server hit accuracy is not guaranteed.

## 1.0.0-rc.87 — 2026-12-03

- Make semicolon camera lock **fail closed at acquisition** if the gun's muzzle or camera is obstructed; never begin a lock that will instantly pause for a blocked gun path.
- Handle partially exposed or streamed character rigs by falling back from a transparent or covered upper torso to a queryable, visible lower torso or head. Keep the original protected-player, role and visibility checks.
- Guard camera prediction against nonfinite or implausible replicated velocity; retain bounded movement lead and wall-checked fallback without overriding the native camera or player inputs.
- Fix the duplicate camera-prediction slider. Add an explicit **Reset camera and trigger tuning** control that restores original values without enabling or disabling features, clears old triggerbot FOV rejection cache and refreshes visible sliders.
- Expose bounded aggregate camera-lock counters for covered frames, rejected acquisitions and prediction fallbacks in sanitized support reports and the menu status card. No player names or positions are added.
- Add regression cases for blocked muzzle at activation, partial body exposure, nonfinite motion, reset behavior and uniqueness of the menu settings. Preserve existing attack submission, gun cooldowns, and the access-key gate.

## 1.0.0-rc.86 — 2026-12-03

- Add optional **semicolon (;) camera lock** for gun-equipped Sheriff/Hero players in Classic rounds, independently of the triggerbot. Acquires the nearest visible eligible murderer to the screen center; pressing the key again releases immediately. Saved/rebindable through Combat keys, with an in-menu toggle and status.
- Follow the same character continuously using native `Custom` camera updates after Roblox's camera step (compatible with first-person and shift-lock). Smoothness is frame-time independent; the camera position, zoom, sensitivity, mouse input and character movement are not modified directly.
- Add configurable acquisition FOV (0–600 pixels), tracking speed (6–35) and short prediction (0–120 ms). Clamp predicted movement to three studs, and fall back to the current visible torso if the predicted point would pass through cover.
- Require clear line of sight **from both the camera and the equipped gun's muzzle** every frame. Pause instead of rotating through walls; stop tracking when the role/weapon/character changes or the user loses focus. Chat, menus and incompatible camera modes suspend tracking. Emergency stop, camera repair and unload always release the mode.
- Add source-extracted camera-lock regression tests for acquisition, toggle/cleanup, smoothing, prediction, wall checks, eligibility and lifecycle. No automatic firing is added; real server hits cannot be guaranteed.

## 1.0.0-rc.85 — 2026-12-03

- Improve Sheriff/Hero gun-trigger selection with **camera-center priority**, independent of the PC mouse pointer. Automatic screen-only gun fire keeps requiring eligible live opponents, body exposure, verified geometry, on-screen lead and server-side confirmation. Manual aim continues to use the mouse normally.
- Add **Gun trigger FOV (pixels)** under Sheriff → Gun Aim. A value of 0 preserves full-screen automatic acquisition; 10–600 pixels limits the current sampled hitbox and predicted arrival point to a circle around the screen center. Save and reload the selection with other settings; changing the slider clears the previous rejected-scan cache.
- Distinguish targets outside the configured trigger radius from true offscreen and occluded targets in gun-scan feedback. Add bounded negative caching for nil firing-helper returns, avoiding unnecessary high-FPS rescans while keeping immediate first-shot eligibility and existing 1.5-second gun cooldown.
- Expose aggregate **GunNoDecisionChecks** in the sanitized support snapshot. Extend source-backed regression tests for FOV geometry, prediction rejection classifications, full-screen compatibility, nonfinite radii and nil-helper pacing.
- Consult public open-source MM2 script feature lists for FOV and input-mode parity; no external code is executed or vendored. These changes are client-side requests, not guaranteed server hits.

## 1.0.0-rc.84 — 2026-12-03

- Add a new randomly generated owner recovery access key to the existing SHA-256 allowlist. Only the normalized key hash is stored; neither the plaintext key nor user account details are included in the repository or release ZIP.
- Keep the previous launch keys valid and preserve the saved-key and key-session behavior. No gameplay features or controls are changed.

## 1.0.0-rc.83 — 2026-12-01

- Add a **System health** dashboard on Home and Settings. It distinguishes healthy closed-menu sessions from damaged UI instances, an unbound PC menu hotkey, a stalled startup, or a previous script instance replaced by a newer load.
- Add `MM2Assist.GetHealthStatus()` for bounded structured diagnostics and `MM2Assist.GetHealthSummary()` for a concise readable result. Repeated feature-update failures (three consecutive failures or more) are summarized by feature name, without raw error strings, access keys or player identities.
- Add user-initiated **Run system check** and **Repair menu display** actions in Settings. Health updates every two seconds while the menu is open and avoids repeated work while closed.
- Strengthen `MM2Assist.ShowMenu()` to reattach a detached WindUI ScreenGui and re-enable it when explicitly requested. An old instance that has been replaced by a newer MM2 Universal copy refuses to restore its stale menu.
- Track ScreenGui attachment, enablement and menu-key registration in startup diagnostics, with additional offline regression coverage for healthy-but-closed menus, lost UI, repeated guarded errors, superseded instances and recovery.
- Preserve existing combat, movement, keyboard shortcuts and settings. No automatic avatar movement or externally driven desktop input was added.

## 1.0.0-rc.82 — 2026-12-01

- Fix misleading startup reporting: **MM2 Universal ready** is logged only after the main WindUI interface and remaining startup steps have initialized successfully, not before the UI is constructed.
- Report clearly when the access-key prompt is waiting, closed or replaced by a newer load. The official loader treats a script returning without initializing as a startup failure rather than a silent success.
- Add an explicit `MM2Assist.ShowMenu()` recovery API that re-enables the main ScreenGui, opens it if closed and recenters it without affecting the character or requiring external input automation. The existing Right Shift menu shortcut remains unchanged.
- Add `MM2Assist.GetStartupDiagnostics()` and a bounded `Startup` section in the support report: stage, menu readiness, visibility, recoverability, active instance and input mode. Excludes keys, player names and raw account details.
- Add source-extracted regression tests for menu recovery, idempotent reopen, stopped/destroyed guards, startup diagnostic stages and a closed-key-dialog loader outcome. No in-game input or automatic UI control is performed.

## 1.0.0-rc.81 — 2026-11-30

- Add two selectable A-to-B travel spot modes sharing the existing saved coordinates: **TP** instantly moves the local character to B with zero velocity, while **Fling** retains the rc.80 geometry-aware, elevated diagonal launch and smooth landing.
- Reserve **9** (including numpad 9) to toggle modes (TP ↔ Fling) outside menus and chat. F5 still captures A and B; 0 (including numpad 0) still arms or stops the currently selected mode. The Movement menu now has explicit TP and Fling mode buttons, with the selected mode shown in live status.
- TP retains destination obstruction and same-map checks, the 3.25-stud touch radius and 750 ms debounce, but does not require a clear curved-flight trajectory. Local markers show A TELEPORT / B ARRIVAL for TP versus A LAUNCH / B LANDING for Fling.
- Switching mode while a launch is active clears intentional momentum and disarms safely without deleting the saved spots. Mode selection is preserved across compatible same-map script reloads, always disarmed after reload.
- Add regression cases for hotkey input suppression, mode cycling, instant TP, fling continuity, cooldown and rearm, preserved markers/coordinates, interrupted-flight switching and mode restoration.

## 1.0.0-rc.80 — 2026-11-30

- Replace the instant point A to B teleport with a **high-speed curved fling-like flight**. F5 still captures A and B, 0 arms/disarms, and touching A starts a visible flight; the trajectory advances over multiple Heartbeat updates rather than pivoting to B in one frame.
- Use a sharp initial forward and upward impulse, a short left/right lateral swing and a cubic vertical arc that has zero vertical slope at the destination. The horizontal curve also eases toward zero speed. Flight duration adapts to separation within 0.29–0.95 seconds, with generated velocity capped at 650 studs/s and fully cleared at B. Drive the character with actual physics velocity between frames instead of repeatedly PivotTo-teleporting; only allow a final placement correction within 1.3 studs of B. A short, speed-limited final approach replaces a large snap if physics is delayed.
- Try ten elevation/side-bend combinations to find a map-safe trajectory before launching; low ceilings select a lower curve, blocked walls refuse the route. Each flight step additionally performs a collidable-world body sweep, and interruptions stop the intentional motion rather than crossing new geometry.
- Expose active flight phase (Launch, Glide, Landing), progress, selected rise, lateral bend and duration in the Movement status and `GetSpotShuttleSnapshot()`. Re-label the local pads A LAUNCH and B LANDING.
- Coordinate with existing self anti-fling, auto knife dodge and style movement: anti-fling does not undo deliberate flights, active juke/trickshot is stopped at launch, and no automatic dodge can override the trajectory. Manual stop, character changes, blocked routes and script unload reset speed.
- Expand source-extracted regressions for smooth diagonal ascent/descent, multi-frame travel, zero-speed landing, low-ceiling fallback, impassable paths, dynamic collisions, interruption and anti-fling coordination. MM2 server authority over replication remains unchanged.
- Preserve a previously recorded A/B route when reloading in the same active map, so upgrading from the earlier touch portal does not erase saved spots. The route remains disarmed until 0 is pressed, and invalid or cross-map saved spots are discarded.

## 1.0.0-rc.79 — 2026-11-30

- Replace the prior high-speed ping-pong spot shuttle with a **one-way touch teleport**. The existing F5 key still captures A then B; 0 now arms/disarms proximity activation without moving the player. Touching A within a 3.25-stud horizontal radius and 4-stud vertical tolerance teleports immediately to B without auto-return.
- Render local non-collidable, non-queryable glowing A/B pads and labels at the saved positions. Clean up the markers when changing spots, respawning or unloading the script.
- Add a 750 ms debounce and leave-A-to-rearm requirement, preventing rapid loops, repeated contacts while standing on A, and accidental bounce-back if the client is briefly resynchronized.
- Preserve destination obstruction checks, same-map validation, character-change and conflicting-movement guards, 0-to-stop, F5-to-replace, and clear-points controls. Teleport arrives with zero momentum instead of imparting a fling velocity.
- Extend the source-extracted regression suite to verify touch-radius entry, idle behavior while armed, no bounce-back, cooldown, rearming only after leaving A, marker management and cleanup, and safety restrictions. Server replication is still controlled by the game.

## 1.0.0-rc.78 — 2026-11-30

- Add **Movement → Two-point shuttle**: F5 records spot 1 and spot 2 in sequence; 0 starts/stops fast repeated travel between the locations. Pressing F5 again starts replacing the route. Both buttons and a clear-spots control are available in the movement menu.
- Use a 45 ms self-only character pivot with direction-aware movement velocity capped at 1,100 studs/s, and a short cached destination-solid check. No enemy character, game remotes, or player-fling internals are modified.
- Reserve F5 in the existing configurable keybind system to prevent a duplicate command. Ignore keyboard shortcuts while typing, in UI menus, or when Roblox consumed the input.
- Refuse missing, unsafe, too-close or cross-map points. Halt and zero residual speed when toggled off, on respawn, map change, conflicting fling/fly/noclip/invisibility state, emergency stop or script unload.
- Add an isolated source-extracted regression harness covering hotkeys, repeated transit, bounded velocity, collision caching, map/respawn invalidation, conflicting modes and graceful stop. Actual server replication of local rapid travel remains game-controlled.

## 1.0.0-rc.77 — 2026-11-30

- Add ceiling-aware gun jump trajectories. For airborne, rising opponents, perform a collision-filtered head-volume Blockcast within the 200 ms gun prediction horizon. Limit the extrapolated ascent to verified ceiling headroom; when the head strikes a roof, remove upward velocity and continue a falling trajectory under gravity rather than projecting through the ceiling. Keep existing wall sliding and future-floor clamps; knife predictions are unchanged.
- Cache ceiling observations per target root for 40 ms, invalidating on meaningful movement or vertical-velocity changes. Falling, grounded, or streamed-out-head predictions do not perform an additional upward cast.
- Detect genuine repeated jump starts from replicated Humanoid state transitions and sharp downward-to-upward velocity resets. Debounce duplicate replication updates, bound the recorded jump sequence, and restart rising predictions from the latest observed impulse rather than assuming future jump inputs.
- Expose latest sampled jump phase, observed repeat count, constrained ceiling rise and horizontal motion-model confidence via `GetJumpPredictionDiagnostics()`. Attach those observations to per-shot diagnostics to distinguish high-ceiling and repeatedly jumping targets during measured server-ray feedback.
- Add source-extracted regression tests for unconstrained jumping, ceilings, apex bounds, early impacts and descents, falling, cadence transitions, ceiling-cache invalidation, collision misses, and diagnostic attribution. A synthetic Roblox dummy integration probe additionally exercises an actual low ceiling and a new rising impulse.
- Never claim perfect immunity to unpredictable jump inputs, unknown server-side motion, or future map geometry; no safety or cooldown bypasses were introduced.

## 1.0.0-rc.76 — 2026-11-30

- Separate equipped-gun triggerbot rejection stages. Record bounded per-scan counts for camera/muzzle cover, no body parts, unavailable prediction, predicted offscreen point, crossfire guard, nominal body miss, and failed or passing arrival-time checks. Classify `MM2Assist.LastGunScan.Failure` and show a more specific skipped-shot reason instead of reporting every failed visible scan as generic cover/timing failure.
- Retain ray-validated head-only peeks while an opponent is jumping: prioritize torso candidates and exclude fast-moving arms/legs, but consider the head only if it passes the unchanged screen visibility, true body-ray hit, timing coverage and other-player path checks.
- Smooth the local client's three-second RTT readings with a 60 ms bounded step before weighting by 55%, so one abnormal ping spike cannot immediately drive gun prediction to the 200 ms cap. Expose the raw reading separately in `GetGunLatencyDiagnostics().RawPingMs`; sustained high ping still updates prediction.
- Add source-extracted regression tests for the scan classifiers, ping outlier damping and convergence, and jumping head-only candidates. Confirm replicated Murderer role selects a gun target even if the knife is not equipped.
- No auto-equip behavior, blind role inference, or server-side role manipulation is introduced. The claim of guaranteed Sheriff/Murderer from timing a late join is not verified.

## 1.0.0-rc.75 — 2026-11-29

- Integrate multiple real latency signals into gun lead: local player RTT, per-opponent `HumanoidRootPart.ReceiveAge`, short-term per-target receive-age jitter, and an outlier-clamped EMA of correlated server gun-shot response time. Additional delay is residual rather than double-counting transport, bounded to small corrections, and expires after 12 s without feedback.
- Opportunistically cache other players' network RTT every three seconds when their `GetNetworkPing()` actually returns a positive value. The public MM2 client was verified to return -1 for other players; such unknown readings are excluded, not substituted with fabricated ping. Replication age remains a separately labeled target-specific signal.
- Preserve zero lead for verified stationary targets, fail closed on replication older than 250 ms, and cap the gun prediction at the 200 ms timing-ray horizon. Knife prediction remains on its existing path.
- Expose source-labeled milliseconds and peer-ping availability in `GetGunLatencyDiagnostics()`. Save the latency inputs used for a shot and surface them in `GetGunMissDiagnostics().Recent`, without claiming server shot-response time measures one-way ping or that an unconfirmed request hit.
- Regression tests cover low/high latency, valid/unavailable opponent ping, stale feedback, response outliers, receive-age jitter, stationary and stale targets, and latency attribution in shot logs.

## 1.0.0-rc.74 — 2026-11-29

- Skip full aim selection, roster collision snapshots, and body-ray sweeps when the gun triggerbot has no eligible living opponent. Check the cheap eligibility predicate after the bounded negative-cache gate and retry promptly when a valid opponent appears; preserve the existing reload, menu, role and exclusion checks.
- Fix clamped high-ping timing hypotheses: shift the entire sample window inside 0–200 ms instead of clamping each sample separately. Five conservative timing checks now represent five distinct arrival times rather than several votes for one identical ray, reducing false confidence near the prediction horizon.
- Differentiate automatic gun rejection reasons: no eligible opponent, no eligible opponent visible on screen, and visible targets that fail cover/prediction checks. Expose recent scan eligibility and candidate counts through `MM2Assist.LastGunScan`; this changes diagnostics, not the server's authority over hits.
- Add source-extracted regressions for all rejection classes, early eligibility gating, 25 ms retry, and unique sample times at both ends of the 200 ms window.

## 1.0.0-rc.73 — 2026-11-29

- Add **Kill Aura → Aura targets** dropdown with **All eligible** (default) and **Selected player only**. Exclusive mode uses **Players → Specific player** and never substitutes another player when the selection disappears, is protected, is eliminated, changes team, or leaves reach.
- Selecting a different player while exclusive Kill Aura is active cancels outstanding local aura contacts and allows a fresh selection scan. No target selected pauses targeting with an explicit menu hint.
- Preserve the separate Kill All queue and existing target priority behavior; all existing aura range, role, line-of-sight, and server-authority checks remain intact.
- Add source-extracted regressions for the selected-player mode, no-target safety, target validity, default behavior, and Kill All independence.

## 1.0.0-rc.72 — 2026-11-29

- Guard shots against the selected target's moving equipment and accessories as well as unrelated avatars. Continue allowing intersections with the selected target's actual body. Report target-equipment obstruction separately from other-player obstruction.
- Refresh a failed gun scan if an eligible opponent changes position or velocity, even with a stationary shooter and camera. Keep a 13 ms minimum between movement-triggered rechecks, the existing 25 ms cap for an unchanged scene, and normal weapon cooldown restrictions.
- Regression tests cover target body vs. moving equipment, opponent movement and acceleration, unchanged high-refresh-rate throttling, and equipment-specific skip diagnostics.

## 1.0.0-rc.71 — 2026-11-29

- Replace the hard 1.5-stud gun muzzle movement cap with a bounded speed-and-time check (maximum 5 studs), still requiring that the attachment follows the player's actual rig; teleport-like movement remains rejected.
- Align high-ping gun lead with the same 200 ms prediction horizon the arrival-time ray sampler validates. Knife interception behavior is unchanged.
- Record shooter and target speeds at firing, target movement by the time a correlated server reply arrives, and shot selection duration.
- Classify server-reported ray contacts as target hits, other avatars, target equipment, cover/objects, or no reported hit. Expose an aggregate through `MM2Assist.GetGunMissDiagnostics()`, including recent shot rows and response times. Unmatched replies stay unknown, and movement-correlated misses are not claimed to be movement-caused.
- Extend source-extracted regression tests for fast-moving shooters, impossible position jumps, high latency, contact classification, and statistical reporting.

## 1.0.0-rc.70 — 2026-11-29

- Fix automatic gun timing selection: the shared conservative ray sampler previously returned zero on its first failed ray, so a valid three-of-five on-screen trigger solution was never considered. Automatic shots now check remaining timing hypotheses until success is possible or failure is inevitable. Manual conservative shots still require every ray to intersect.
- Tighten unrelated-player protection for automatic gun rays: add 0.3 stud of clearance on each side of other avatars' body parts, and fail closed near streamed-out players whose roots are present but visible body parts are not replicated.
- Add source-extracted firing-path tests for incomplete player streaming, moving unreplicated bystanders, stale/truncated snapshots, collision margin and target identity, plus moving-target timing regressions. These are client-side safeguards, not server authorization or a guarantee that an unobstructed shot will hit.

## 1.0.0-rc.69 — 2026-11-29

- Fix the live-reproduced reload state loss: old-client cleanup calls StopTriggerbot, which mutates the shared config table. Snapshot the enabled gun trigger preference before invoking the old client's Destroy function and restore it after configuration transfer.
- Add a test-runner assertion that the trigger setting snapshot stays ordered before old-client cleanup and after the new-instance restore.
- Live reload is performed through the GitHub loader, not full-file Executor MCP transfer: direct execution of the 1.3 MB file failed before the first top-level diagnostic statement. GitHub-fetched source compiled and initialized successfully.

## 1.0.0-rc.68 — 2026-11-29

- Preserve an enabled gun triggerbot across reloads when restored from saved settings or the previous session. Fresh installs still start disabled; knife automation remains opt-in each launch.
- Allow automatic, on-screen gun requests when at least three of five predicted timing hypotheses pass, rather than demanding all five. This is not an automatic hit guarantee: keep real weapon readiness, eligible roles, exposed body targeting, line-of-sight, excluded-player and server-response checks unchanged. Manual conservative gun clicks still demand all five checks.
- Reject stale replicated stationary targets before the zero-lead shortcut, as already verified through the Executor MCP hotfix. Add offline gun trigger, timing-boundary and stale-target regressions.
- Full-file reload and live firing were not re-verified because no Roblox client was connected to the Executor MCP during this release preparation.

## 1.0.0-rc.67 — 2026-11-29

- **Fix gun and knife aim under-leading moving targets:** the intercept used half the round-trip ping as its whole network delay. A target seen on the client is already late by its trip to the server and the server's trip to the shooter, and the shot needs half a ping to arrive, so the lead is now 0.9 x round-trip ping, with the clamp and the final lead cap raised to 0.22 s.
- **Fix knife throws hitting the floor at close range:** the manual-cursor floor correction was skipped for floor contacts within 5 studs; it now applies from 2 studs.
- Update the aim-delay regression assertions in `tests/combat.luau` to the new lead model. Offline mocks only: not observed in a live round, and hit rate has not been measured.

## 1.0.0-rc.66 — 2026-11-28

- **Fix measured random FPS hitches from match-log storage:** a live client `writefile` call for a log chunk took ~32 ms, and the recorder had invoked it inline from its Heartbeat. In-match and spectator observations now buffer events in memory; normal archive writes are allowed only outside active/spectated rounds.
- Queue automatic round-end exports instead of writing the entire archive in a single Heartbeat callback. Capture the completed match's player snapshots, weakness report and event timeline before resetting the recorder; write up to 150 events per queued step, separated by yields and paused when the next round begins. Match export manifests still report missing data, truncated previews and chunk completeness.
- Increase the bounded pending archive buffer from 1,800 to 12,000 events so longer matches can finish without combat-time writes. Keep explicit dropped-event counters when the limit is exceeded; manual exports and unloads may still perform synchronous file operations.
- Defer periodic learning-model file writes during active play while retaining in-memory reinforcement, and flush on match end or an explicit save.
- Track maximum observed aim-selection time, slow rendered-frame counts, and last/maximum archive write durations without reducing motion sampling or disabling combat features.
- Include the separately tested KnifeClient `Slash` dependency restoration safeguard from the preceding uncommitted work: retain native animations before script replacement; leave the native knife controller in place when the required `Slash` animation cannot be preserved.
- Expand source-extracted regression tests for no disk writes while playing/spectating, asynchronous immutable completed-round snapshots, ordered detached archive writes, failed storage retries and deferred learning persistence.

## 1.0.0-rc.65 — 2026-11-28

- Investigate the live warning `GunClient:WaitForChild("CantShoot")` using Roblox Creator Hub's Instance/WaitForChild documentation, MM2 runtime logs, and the local weapon takeover/restoration code. The warning means the game's native script waited for an immediate child that was unavailable; it does not by itself prove a server-side gun failure.
- Stage the actual `CantShoot` LayerCollector under the saved native `GunClient` before replacement when the UI has already been moved to the Tool or PlayerGui, or when `Clone()` omitted a non-archivable GUI child. Restore its original enabled state and only restart the saved client with the dependency available where possible.
- If the required UI cannot be found, **leave the native client unchanged** rather than destroying and cloning it into a permanently waiting state. Preserve manual/native gun behavior and existing assistant aim for supported weapons.
- Add source-extracted weapon-lifecycle tests for normal clones, GUI relocated to PlayerGui, non-archivable client children, missing dependencies, and original GUI visibility. Live recurrence testing awaits a round where the connected client owns a Gun tool.

## 1.0.0-rc.64 — 2026-11-28

- Audit all 30 available saved client match exports and live counters. Historical JSON files contained only the latest 600 retained events, ambiguous elimination labels, inflated continuous-approach counts, cursor-only knife throw fallbacks and unconfirmed gun responses.
- **Preserve complete future event timelines where local storage works:** flush batches of up to 150 named match events into numbered local JSON parts while recording; keep the most recent 600 events in memory for fast UI display. The round export includes `Archive.Files`, `Archive.RecordedEvents`, `Archive.Complete`, and explicit drop/pending counts. On write failure retain data for retry within a bounded queue and report any loss; do not claim a legacy mid-round recording was complete.
- Retain the last confirmed role when the game's role cache temporarily becomes Unknown after a death/respawn, and count *episodes* of approach instead of counting every 200 ms sample as a separate approach.
- Stop labeling missing characters or observed zero-health characters as confirmed eliminations. Record observable state and an approximate nearby opponent for context without attributing a kill to anyone. Preserve same-session script diagnostic counters across reload.
- Count knife throws that used cursor fallback separately and report them as unmatched assisted targets, not confirmed misses.
- Make juke learning conservative when the Murderer still has an exposed gun line from the Sheriff/Hero: separation alone is inconclusive, while ordinary non-gun or newly covered juke outcomes retain existing bounded learning.
- Add source-extracted Luau tests for archive chunk ordering, bounded flushes, failed file writes, role/death-label stability, and approach episode classification.

## 1.0.0-rc.63 — 2026-11-28

- Investigate the latest recorded Murderer death to Sheriff: an automatic airborne 360 started while the ranged opponent was about 38 studs away and stopped on landing; an earlier automatic corner juke had 3.8 of 7.5 requested studs available and immediately hit a wall/ledge.
- Prevent automatic showy spins when playing Murderer against an armed Sheriff or Hero, including a defensive check inside the shared trickshot entrypoint. Manual spins remain available.
- Reject cramped automatic jukes against a Sheriff/Hero when supported clearance is under both 4.5 studs and 72% of the desired path. Leave existing movement control with the player instead of performing a short juke that may stop against a wall.
- Add a bounded counter and visible Style Moves status for shooter-threat jukes held due to unsafe lane clearance. Preserve all existing knife/gun aim, obstacle checks, WalkSpeed, and manual B/Y control.
- Extend role-action and space-policy tests around the exact 3.8/7.5-stud failure. These safeguards reduce known unsafe auto-actions but cannot guarantee avoiding a server-validated gunshot.

## 1.0.0-rc.62 — 2026-11-28

- Change gun and knife assisted body-point ranking from strict part-name preference to **exposure-weighted confidence**. Continue using sampled body-hit rays, clear-path checks, timing-coverage gates and central-body filtering. A well-exposed lower torso can now outrank a tiny upper-torso glimpse.
- During an automatic, charged knife throw, re-solve from the real moving handle up to two additional times while retaining the original protected target. Cancel if the target/weapon changed or the release origin remains unstable. Manual throws keep their native cursor fallback.
- Record exact gun skip reasons and how often each occurs, include the most frequent reason in the script diagnostic report, and deduplicate rapid knife cooldown feedback in headless logs while keeping the visible countdown current.
- Include the selected body part and lead time in local attack-request logs. Neither a sent request nor an uncorrelated server response is evidence of a confirmed hit.
- Expand source-extracted Luau tests to cover exposure ranking, moving-origin release-time reacquisition, continuously unstable throws, cooldown deduplication and gun skip diagnostics. Hit-rate improvements still need live opponent trials.

## 1.0.0-rc.61 — 2026-11-28

- Continue **headless spectator recording** when the local character is eliminated or teleports to the lobby. Pin the active play map, keep observing only living players within that map, and do not confuse lobby movement with live combat.
- Recognize active rounds joined from the lobby when multiple living map participants have known roles. Continue when only one player survives; apply a short 2.5-second empty-map grace period to avoid ending records on brief respawns/network gaps.
- Export a round only after the observed match ends, rather than when the local player dies. Preserve opponent trails across the spectating transition, mark spectator and resumed-play transitions, and separate later map changes from the previous match.
- Add an on-by-default **Continue spectating after elimination** toggle and explicit Playing / Spectating / Lobby status in the behavior menu. The optional radar follows the recorded match; recording remains headless by default.
- Expand source-extracted round lifecycle tests for spectator continuation, last-player exit, late observer attachment, role requirements, same-round resumption, and reattachment without duplicate rounds.

## 1.0.0-rc.60 — 2026-11-28

- Make named-player match diagnostics **headless and automatic by default**: the recorder works without displaying the overlay or opening the menu. The overview remains an optional toggle; a one-time settings migration makes existing installations headless, without overriding later explicit preferences.
- Remove lobby contamination: record movement only while the local character is in a recognized play map, and sample only players inside the same map. Stop sampling when the local round ends, hide the map and clear current player trails.
- Automatically export round-only JSON evidence to `MM2Universal/diagnostics` when the local round ends. Filter events by the recorded round instead of including older matches, and retain up to eight compact completed-match summaries.
- Preserve active round observations across compatible script reloads, but discard legacy recorder sessions that could have included lobby movement. Keep an optional manual export and add source-extracted tests for lobby exclusion, map matching, transition handling, automatic export, and mid-round reattachment.

## 1.0.0-rc.59 — 2026-11-28

- Add a bounded in-session **Behavior Recorder** that samples observable movement about every 200 ms for up to 32 named players. It tracks movement starts/stops, grounded jumps/landings, abrupt direction reversals, sharp turns, plausible warps and approaches, and keeps short visible trails plus longer compressed world-space movement paths.
- Add a small dark **Match Overview** overlay with relative live X/Z positions, player names and roles, recent trails, and an 8×8 activity heatmap. It dynamically fits the observed players, supports collapsing and manual export, and makes no claim to map walls, elevation, hidden inputs or opponents' intentions.
- Add **Match Intelligence** to the Players menu: recording/overview toggles, per-player movement counts, recent action timeline, a local JSON evidence export and separate tentative diagnoses for self, opponents and script reliability. The evidence log includes reported gun-ray feedback, skipped gun/knife actions, juke stops, weapon requests, and local role transitions without calling an attempted action a confirmed hit.
- Keep a maximum of 600 named recent events, 90 live trail positions and 360 compressed longer path points per player, plus up to eight compact completed-match summaries. New match boundaries reset the current behavior profiles; reloads on the same server retain observations. Exported diagnostics remain on the user's client filesystem; no network telemetry is transmitted.
- Add source-extracted Luau regression tests for behavior transitions, map normalization, heat overview bounds and weakness labels. The model's behavior labels are hypotheses, not guaranteed player habits or known weaknesses.

## 1.0.0-rc.58 — 2026-11-28

- Add **Learn juke choices**: FSS-inspired contextual bandit for automatic jukes. Group actions by role, surrounding space, threat distance and crowding. Establish a balanced baseline, then test bounded Snap and (only in open space) Feint timing variants. Never override measured wall/floor clearance or character WalkSpeed.
- Record round-by-round juke attempts, manual moves, graded movement outcomes, blocked routes, nearby deaths, and inconclusive observations. Only observable separation improvements and concrete interruption/death proxies update movement scores. These signals are not proof a specific juke caused an opponent to miss.
- Add **Learn gun aim timing**: after enough correlated server-reported gun rays, try small 0.92x and 1.08x prediction-lead variants for comparable motion/distance situations. Unmatched, obstructed and unknown outcomes do not score; a ray hit is not claimed as a confirmed kill. Existing stationary/visibility/cover checks remain in control. Knife hit outcomes are not learned without reliable feedback.
- Bound both models to 48 contexts, use validated numeric rewards, preserve in-session round scores through reload, and optionally save only anonymous contextual scores to `MM2Universal/learning-v1.json` when the client's file APIs work. Limit routine writes and flush at round end/unload.
- Show movement and aiming learning counts in the existing menu; add new source-extracted Luau regression tests for contextual choice, safer timing, reward exclusion, bounded prediction and persistence fallbacks.

## 1.0.0-rc.57 — 2026-11-28

- Add manual **B** quick jukes and **Y** trickshot spins with optional automatic, role-aware activation and independent toggles. Automatic 360 spins only trigger during an existing rising jump, with an equipped weapon, visible near-crosshair opponent and sufficient estimated airtime; weapon firing remains a separate feature.
- Add 13 juke patterns, including corner escapes, tight cuts, retreat steps and FSS-inspired counter cuts. Choose among five space-aware routes with full-body wall sweeps, floor-continuity checks, nearby-opponent risk scoring and movement-direction preference. Stop jukes if a new obstacle or ledge is detected.
- Borrow bounded short-term motion-reversal tracking and anti-feint containment from the local FSS script. Opponent data is session-only and can be disabled using **Learn opponent feints**; no cross-game mechanics or saved opponent profiles are imported.
- Make juke and spin timing adapt to observed movement without changing the character's WalkSpeed. Add pattern counts, threat observations, clearance metrics and automatic/manual action counters.
- Tighten gun sample-ray validation to prevent intersections far behind the intended body point; favor central gun targets over tiny exposed limbs. Recalculate manual knife aim after the shooter changes position before falling back to the native cursor path.
- Luau compile and local regression checks pass, including dedicated style, motion-learning, space-geometry and gun-ray suites. A connected MM2 client accepted the updated script and its feature controls, but server-confirmed hit-rate improvement and player-versus-player dodge success remain unverified.

## Unreleased — standalone farm

- Add an opt-in `auto-farm-low-graphics.lua` loader using the existing Underground farm. Request 3D-off and a 20 FPS cap only with capability checks; save available prior values, retain lower caps, respect later FPS changes and expose retryable cleanup diagnostics. Restore on Stop/replacement and carry the mode through reconnect. Normal loaders leave graphics untouched. This does not launch clients or validate 99-player operation.
- All five scripts compile; 171 farm assertions plus the existing 1,017 pass (1,188 total). Nineteen new checks exercise graphics capability/failure/cleanup and reconnect preference. No game bridge was connected for live rendering, FPS, pickup or resource measurements. The new loader is included in packaging and CI.


- Added independent `auto-farm.lua` with no menu or key prompt. Ground paths are the normal loader's default; `auto-farm-underground.lua` selects experimental prone/noclip CFrame tweens. Skip collected or unreachable pickups, pause on death/freeze/conflicting movement and stop with End or the public stop function.
- Underground travel uses 48 studs/second with 12 studs/second sink/pickup stages. Preserve the main script's speed-boost preference in this mode. Cancel active tweens on stop/round changes, restore tracked collision/control values and attempt nearby upright surface recovery. Remove the cleanup return-to-origin teleport, reject distant recovery points, validate actual tween arrival and avoid competing rotation controllers.
- Stop for full bags and request one reset per round only after a server capacity event confirms fullness. Resume selection in a later round; never repeatedly reset the lobby character.
- Add bounded pickup retries with alternate contact positions, matching nearby server bag-count acknowledgement and separate unconfirmed counters. Discover nested server pickup parts and use physical fallback when the executor touch call fails.
- Add role-opponent avoidance for Classic, Infection and FreezeTag, using existing replicated role/target eligibility where available. Skip threatened pickups and retreat an existing underground session to its travel plane while a role opponent is nearby. This does not block server damage.
- Replace the one-rejoin budget with unlimited capability-gated retries using increasing 5–120 second delays, one in-flight teleport, a completion watchdog and one queued bootstrap per departing client. Keep End/Stop effective during retries; refuse ban/access-denial retries. Resume bootstraps deduplicate, retry unavailable/stale downloads and rediscover the event shop. Add optional native idle-triggered rejoin between rounds without desktop input or client launching.
- Discover active server event shop/currency/item data instead of assuming Coins. The inspected Halloween2026Box costs 600 Candies2026 and lists Embersickle. Isolate active event offers from stale/regular currency offers, refresh discovery once a minute and pause selection on stale data. Never spend keys/Gems/Robux or buy premium bundles.
- Use the available selected collectible-currency balance, including starting funds, with no session-time, spending, crate-count or godly cap. Continue ordinary rolls when listed targets are already owned. Preserve inventory-based target preferences, one request at a time, per-currency debit checks, ten-second roll intervals and per-currency spending totals. Pause ambiguous/timed-out purchases, deduplicate late replies and carry unresolved purchase state as paused through reconnect.
- All four scripts compile; 152 farm assertions and the existing 1,017 main-runtime assertions pass (1,169 total). Simulations cover a full day of reconnect failures and more than 30 hours/10,000 crate rolls. A read-only native selector probe chose Halloween2026Box at 600 Candy with a 520 balance while the farm stayed stopped; no crate was purchased and no teleport was triggered. Earlier Underground diagnostics reported 100 server events, 57 nearby bag-count correlations and two reset requests. Overnight native operation, reconnect/resume, reward banking, successful unboxing, godly outcomes and immunity from position rejection remain unverified.

## 1.0.0-rc.56 — 2026-11-27

- Fix knife aim preferring exposed narrow legs/feet over central hitboxes: torso and head now take priority, and automated knife aim does not select floor-level limbs as target points. Gun priority is unchanged.
- Reuse the adaptive horizontal turn and braking motion model for knife interception, not just guns. Knife throws now extrapolate verified steering motion rather than always assuming the opponent runs straight through the entire flight time. The game's charging time and projectile travel cannot guarantee opponents will not change direction after release.
- When assisted manual aim has no eligible opponent and the cursor lands on nearby level ground, raise the fallback aim toward normal torso height. Keep high-ledge/steep-slope throws intact and preserve the native cursor if optional ground checks fail while streaming.
- **1,350 offline Luau assertions pass** (1,179 main runtime, 171 farm); all five entry points compile. The attached Roblox client was in another game, so server-confirmed knife hit-rate and trajectory remain unverified.

## 1.0.0-rc.55 — 2026-11-27

- Fix manual E/right-click knife throws while assisted aim is on: never charge with a hard target lock. Select an eligible on-screen opponent only at release, otherwise fall back to the actual mouse target even when `RequireClearKnifeTarget` is enabled. Automatic strict throws still pin their selected target and enforce target validity.
- If the shooter moves twice while a manual knife aim is being computed, use the real latest handle position and cursor direction instead of dropping the manual release. Continue to reject implausible repeated shifts for automatic targeted throws.
- Restore the native `WeaponService.KnifeThrown` bindable listener, which can carry gamepad/touch/keyboard throw actions after the original `KnifeClient` is temporarily replaced. Keep direct right-click and gameplay-action listeners with a shared charging guard to avoid duplicate releases.
- **1,344 offline Luau assertions pass** (1,173 main runtime, 171 farm); five entry points compile. The in-client throw-event connection can be validated without sending a weapon request, but confirmed human-input throw accuracy still requires an active Murderer round.

## 1.0.0-rc.54 — 2026-11-26

- Add bounded, measured `BasePart.ReceiveAge` compensation to moving gun and knife target prediction. Fall back to ping-only prediction if the property is unavailable, keep stationary gun targets at zero lead, and reject excessively stale target snapshots instead of guessing.
- Keep knife interception and the final body-offset refinement on the same latency horizon, including running and jumping trajectories. On release, re-aim once when the throwing handle moves during target selection; cancel if it shifts again rather than sending a stale trajectory.
- During automatic gun aim, prefer torso hitboxes for rapidly rising/falling targets instead of narrow limbs. Allow a gun muzzle movement that follows the shooter's actual rig; reject unverified moves or teleport-like jumps. Reconsider a rejected triggerbot scan when the shooter moves, with a minimum interval to avoid high-FPS scan storms.
- **1,340 offline Luau assertions pass** (1,169 main runtime and 171 farm); all five entry points compile. Live MM2 probes confirmed the new moving-target lead and muzzle geometry checks, but actual hit-rate improvement remains unverified without a second controlled client. The latest knife changes passed offline simulation; the connected Roblox client had switched to a different game, so knife hit registration has not been measured live.

## 1.0.0-rc.53 — 2026-11-26

- Make the experimental local-seat invisibility resilient to short rig or map-position corrections. After a verified restoration, retry for the same living character after a 0.75-second stabilization delay, with at most two attempts per manual activation. Never retry after explicit Off, emergency stop, death, character replacement, or incomplete cleanup.
- Treat an invalid weld mapping, detached seat or lost assembly root as local invisibility loss. While waiting, set Busy/RetryWaiting and explain that invisibility has been lost rather than incorrectly showing a successful toggle.
- Replace the unqualified "Invisible" status with "Local seat active; other players' visibility unverified" and add diagnostic fields for local assembly verification and pending retry count. A client-side physics technique cannot establish whether another client sees the character.
- Add 14 extracted-source invisibility regression assertions for bounded recovery, stabilization, manual cancel, character replacement, bad weld and failed restoration. **1,314 offline Luau assertions pass** (1,143 main runtime, 171 farm); all five entry points compile.

## 1.0.0-rc.52 — 2026-11-26

- Fix a concrete gun-aim mismatch with the live native MM2 WeaponService: it skips fully transparent raycast hits, while previous Gun Aim accepted fully transparent, queryable HumanoidRootPart cores. Six inspected live characters all had transparent roots and opaque torsos. Filter invisible/non-queryable parts from gun target samples, preserving only actual raycastable body candidates.
- Fix gun line-of-sight acceptance when a fully transparent, collidable target root is in front of its torso or a wall. Instead of treating the root as a direct hit or prematurely rejecting the cast, skip it and continue until an opaque body part or real blocker is reached. Preserve equipment/accessory obstruction rules, map blockers and protected-player checks.
- Add two extracted-source hitbox eligibility assertions and five new cover-ray assertions, including invisible-root/opaque-torso and invisible-root/opaque-wall cases. Existing built-in live camp/chase and cover probes also check the transparent-core regression.
- Correct stale feature documentation claiming all gun requests share a 150 ms interval. **1,300 offline assertions pass** (1,129 main-runtime, 171 farm); all five Luau entrypoints compile. Actual accuracy and FPS changes still require live comparison.

## 1.0.0-rc.51 — 2026-11-26

- Correct overly broad gun timing hypotheses. Conservative aiming now verifies five target-body intersections in a bounded, symmetric window around the estimated one-way arrival time, rather than requiring the ray to cover today's target location and an additional late hypothesis at more than twice estimated delay. Standard mode also samples around predicted arrival.
- When selecting a valid gun hitbox, prioritize a queryable close-range/stationary core, then exposed torso/center mass, head, and finally narrow arms/legs. Keep the original highest-quality selection among parts of equal priority. Knife targeting remains unchanged.
- Restore an explicit manual gun click if assist finds no valid opponent: send the game's native cursor CFrame, while preserving local weapon, role, muzzle and excluded-player checks. Locked-target requests and automatic triggerbot shots still refuse to fire without a valid assisted target.
- Add eight combat regression assertions covering arrival-time windows, center-body priority, manual-gun fallback and protected-player/automatic boundaries. **1,293 offline Luau assertions pass** (1,122 main-runtime, 171 farm). Live server hit outcomes for rc.51 remain unverified.

## 1.0.0-rc.50 — 2026-11-26

- Reconcile every still-pending gun request when the script unloads or reloads. Retain shot IDs, request timestamps, target information and the precise unknown-outcome cause in the bounded shot history instead of dropping unresolved requests from statistics.
- When the eight-request reply queue reaches its limit, log each evicted request as unconfirmed with a separate queue-capacity reason. Keep timeout, unload and overflow bookkeeping single-counted, bounded and distinct from a confirmed miss.
- Preserve late server-shot feedback for two seconds after the reply was actually received (not two seconds after the original shot). Also timestamp timeout outcomes separately from their originating requests, and avoid rewriting identical failed-aim messages repeatedly.
- Add 15 extracted-source assertions for timeout/reload/overflow lifecycle and feedback freshness; **1,285 offline assertions pass** (1,114 main-runtime, 171 farm) and all five Luau entry points compile. Live firing performance remains server-controlled and unverified for rc.50.

## 1.0.0-rc.49 — 2026-11-26

- Fix automatic gun request pacing: after a successful request, the triggerbot now uses the script's existing 1.5-second gun-ready window instead of attempting another send after 150 ms. The first valid shot remains immediate; failed aim scans retain responsive 25 ms rechecks and toggling cannot reset cooldown. Manual shots are unaffected.
- Fix feedback correlation for two separate gun shots with identical origin, endpoint, and hit part. A newly issued request after an earlier reply can match the next reply; duplicates, overlapping older requests, replaced characters and removed weapon handlers remain guarded. The game does not echo shot IDs, so all matches remain heuristic.
- Keep a recent server reply or pending-shot message visible for up to two seconds rather than replacing it on every failed aim scan; preserve the latest rejection separately for accurate triggerbot status.
- Add extracted-source gun feedback fixtures and extend combat/triggerbot regressions. **1,270 offline assertions pass** (1,099 main runtime, 171 standalone farm) and all five Luau entry points compile. A previous rc.48 live round showed 9 sent requests, 3 heuristic replies, and 6 unconfirmed requests; this change has not yet demonstrated improved live server outcomes.

## 1.0.0-rc.48 — 2026-11-26

- Fix manual knife throwing with the default locked-target setting: E/right-click no longer fails just because no assisted target is available. A no-target manual charge releases at the cursor, including if a new candidate appears midway through the charge.
- Preserve target-lock safety for already-selected assisted players and keep strict automated throws gated on a clear target. Existing excluded-player path rejection, weapon readiness, cooldown, respawn and charging cancellation still apply.
- Inspect live rc.47 read-only: Right Shift and optional F10 menu actions were bound, the five guarded feature categories reported zero errors, and WeaponService returned a valid cursor CFrame. The current client had no weapon equipped with triggerbots off, so live hit-rate testing was unavailable.
- Four new extracted-source combat assertions pass; **1,258 assertions** total (1,087 main-runtime, 171 farm) and all five Luau entry points compile. Server damage outcomes remain unverified.

## 1.0.0-rc.47 — 2026-11-26

- Preserve Roblox's native camera-toggle hold-pan cursor lock instead of incorrectly clearing it. Throttle repeated unwanted cursor corrections to at most one every 50 ms if another controller immediately overrides the release, avoiding per-frame property-write fights.
- Isolate individual knife contact-scanning errors so one transient physics-query failure cannot cancel the main heartbeat's motion, feedback, or weapon updates. Retry only the failed weapon after 250 ms and record aggregate error counts.
- Extend the privacy-safe support report with triggerbot gun/knife scan counts, avoided redundant scans and request totals; omit raw last-check messages and player names.
- Add seventeen extracted-source regressions for camera state and repair pacing, fault-isolated blade scans and diagnostic privacy. Luau 0.739 compilation and 1,254 assertions (1,083 main-runtime, 171 farm) pass offline. Live rc.47 FPS and hit results remain unverified.

## 1.0.0-rc.46 — 2026-11-26

- Keep Right Shift as a permanent PC menu shortcut even if a saved keybind changes the optional menu key (such as F10). Reserve it against feature bindings, and support it in the native action binding and fallback keyboard handler without consuming Left Shift.
- Restore a gun's original native CantShoot visibility when relinquishing weapon control. Avoid lifting a frozen player's movement speed or replacing an active speed boost when equipping or unequipping a knife.
- Prevent delayed native weapon restoration from re-equipping an old tool after the player selects a different one. Preserve re-equip when no other tool was selected.
- Add extracted-source offline regression checks for native menu shortcut bindings and the weapon lifecycle. Luau 0.739 compiles all five scripts and **1,237 assertions** pass (1,066 main-runtime, 171 farm). Live MM2 input and combat outcomes remain unverified for rc.46.

## 1.0.0-rc.45 — 2026-11-26

- Limit repeated rejected gun and knife triggerbot target scans to a 25 ms window on an unchanged camera while preserving immediate retries when the camera moves, changes, or the window regains focus. Existing cooldown, protected-player, role, cover and screen-only firing gates remain in place.
- Add separate triggerbot gun/knife scan and avoided-scan counters to the existing status view. Leave Left Shift, cursor behavior, weapon keybinds, and the native camera untouched.
- Official Luau 0.739 offline checks: 1,211 assertions (1,040 main-runtime and 171 farm) and all five entry points compiled. 240 Hz fixture tests constrain unchanged-view rejection scans near 40 Hz. Actual MM2 server hit outcomes, runtime FPS impact and animation feel are unverified for rc.45.

## 1.0.0-rc.44 — 2026-11-26

- Correct aiming delay to half of the round-trip ping reported by Roblox, shared by gun lead, knife interception and moving-player path snapshots. Keep camera, cursor and walking controls with the player.
- Reject equipped knife handles and cosmetic parts as confirmed body hits or learned map cover. Recheck predicted gun and knife paths against intervening character equipment.
- Detect knife projectile speed from replicated physical velocity or a bounded observed movement sample when explicit speed attributes are absent. Account for high-confidence airborne motion even if replicated humanoid state arrives late.
- Compile all five entry points and pass 1,197 extracted-source Luau assertions, including nine new combat regressions. rc.44 live combat hit rate and server outcomes remain unverified.

## 1.0.0-rc.43 — 2026-10-19

- Separate living-rig ESP readiness from strict combat eligibility. Head/torso anchors keep healthy incomplete rigs visible, and stale death metadata no longer suppresses their visuals. Combat still requires a valid root and current eligibility.
- Isolate weapon synchronization, player ESP, threats, gun ESP and pickup updates. Add aggregate visual counts and per-feature health/error counters to support reports, with throttled local error warnings and retry on subsequent updates.
- Fix triggerbot pausing solely because stable invisibility is active. Retain transition/restoration, weapon readiness, focus/menu and automatic-action guards; respect the invisible-knife preference without restoring visibility.
- Restore voting-pad discovery for `Lobby.VotePads.VotePad1–3.Pad` and its current boards, preserving older layouts. Current loading/closed boards take precedence over stale legacy metadata. Add detected-pad count and layout diagnostics; keep voting off on load and the existing three-reset cap.
- All 1,017 Luau assertions pass and both scripts compile. The user-authorized live reload initialized rc.43 in Classic: seven eligible player visuals were attached, the enabled gun triggerbot sent requests, and guarded updates reported no errors. A read-only probe found all three current voting pads. These checks do not establish Halloween combat, accepted invisible shots, eliminations or duplicate votes.

## 1.0.0-rc.42 — 2026-10-19

- Replaced Classic-only role and map assumptions with a shared game context for Classic, Infection and FreezeTag. Recognize Zombie/Survivor and Freezer/Runner roles, replicated Zombie conversion, known frozen state and unavailable/unknown roles. Preserve native weapon handlers when the script cannot assist the current role.
- Added event ESP colors/labels, mode in the session line and aggregate compatibility diagnostics. Discover Base/Map and Spawns/SpawnPoints layouts in bounded nested containers, exclude lobby/character models, validate living in-map characters and reuse cached bounds. ESP, gun ESP, warnings, HUD, map teleports, fling bounds and tactical destinations share the detection.
- Updated aim, triggerbot, stab/throw selection, final shot/contact gates, aura and Kill all eligibility for event opponents. Mode changes invalidate preview caches; conversions and frozen targets are rechecked before additional contacts. Follow the native Zombie knife-throw restriction instead of sending blocked throws.
- Added event rule guidance without invoking the Classic-trained Sheriff actor, event role-action groups and bounded manual role-reveal previews. No role changes, automatic chat posts or new server damage mechanisms are added.
- Added 77 game-mode assertions and 14 combat/triggerbot/aura/reveal regressions; all 971 Luau assertions pass and both scripts compile. A read-only native Classic probe recognized one map, eight role rows and six living in-map players. Live Halloween rendering, native input and server combat outcomes remain unverified.

## 1.0.0-rc.41 — 2026-10-19

- Added experimental Windows streamer mode with an optional WPF companion. The companion owns a click-through, non-activating overlay and requests/readbacks Windows capture exclusion. An authenticated loopback handshake and accepted first frame are required before the mode activates. No recorder configuration or recording is automated.
- Mirror readable 2D GUI rectangles, text, images and an approximate cursor while preserving native input hitboxes. Use projected player/gun labels in place of script-owned world ESP. Suspend X-ray and tactical hints without changing their preferences or character invisibility. Unsupported graphics and world-space UI can still appear in recordings; capture results remain unverified.
- Added default F4 toggle and HUD status; the streamer key remains available with the menu open but respects typing and processed input. Existing saved F4 assignments take precedence. Activation is session-only and must authenticate again after reload.
- Added bounded single-flight transport, stale-frame expiry, session clearing, connection-error status, tracked presentation restoration/retry, dynamic GUI handling and cleanup when widgets are destroyed. Connection failures leave native UI hidden until explicit Off; unload refuses incomplete presentation restoration.
- Added source build/start/stop scripts, manual setup and recovery documentation, 58 streamer lifecycle/property assertions and six keybind regressions. Local validation passes 880 Luau assertions plus 33 headless Windows protocol checks. Added a Windows CI job; no native companion window or OBS session was used for these checks.

## 1.0.0-rc.40 — 2026-10-18

- Refreshed the repository overview with a branded banner, build badge, quick start and documentation index. Preserved the detailed manual in the feature guide and added contribution guidance, structured issue forms and a pull request template. The release archive includes the new user-facing documentation and banner.
- Added a default phone shortcut dock with Invis, Speed, universal Trigger and Aura, plus More and Emergency stop. More holds Fly, Noclip, Dodge and the explicit Kill all start/stop action. Buttons share the existing feature setters, reflect state and refusals, and do not enable attacks on load.
- Phones start with the full menu closed. A Pages picker replaces the sidebar so settings use the full width. Guarded the bundled window's automatic Open to prevent a delayed startup reopening the hidden menu. Desktop menu behavior is retained.
- Hid the phone instruction/status overlays by default to remove their inventory obstruction; they can be enabled explicitly. Added saved phone preferences, smaller weapon controls with 44 px touch heights, bounded toast width, orientation-aware positions, short-landscape dock rows and draggable/resettable controls. More temporarily hides weapon/fly controls beneath it, and Stop no longer needs a duplicate floating button.
- Issued an additional owner launch key, storing only its hash alongside the existing valid key. Plaintext keys are excluded from the repository and release archive. Real phone touch/rendering checks remain pending.

## 1.0.0-rc.39 — 2026-10-18

- Added default Side teleport dodge mode with saved Jump / sidestep alternative. Chooses the shortest clear, supported 4/6/8-stud perpendicular route, checking body sweep, endpoint space, floor, other tracked knives, vertical intersections, landing and continued walking input. Revalidates character, primary threat, route and fresh knife paths before movement. Unsafe/unavailable teleports fall back to ordinary dodge selection.
- Teleport requests use a 300 ms cooldown, expire stale plans, reject mode/off/unload changes and limit per-knife retries. Preserves character rotation/pivot offset and vertical velocity. No invisibility restoration is added.
- Added normalized direction, physical velocity and sampled-motion fallback, speed-based tracking distance and a 0.55 s teleport prediction window. Kept the 0.38 s ordinary movement horizon. UI/support counters distinguish movement requests from results; real server acceptance and survival remain unverified.

## 1.0.0-rc.38 — 2026-10-18

- Fixed invisibility preparation permanently unbinding knife dodge. Temporary pauses now cancel current movement; explicit Off unbinds, On binds again, and unload destroys the hook. Area teleports no longer silently switch dodge off.
- Auto knife dodge starts enabled on every load, ignoring saved or previous-session Off values. Explicit Off and Emergency stop remain effective for the current session.
- Added Auto dodge status, support counters and visible frame-error handling. Status explains input/focus/invisibility/character pauses. This does not guarantee dodging or verify live survival.

## 1.0.0-rc.37 — 2026-10-18

- Fixed the live failure where an actual pad touch during voting never selected a map. Current MM2 updates VoteInfoGui visibility/map/count while legacy VoteIcons Voting/Map/Votes remain false/nil/zero. The reader now prefers current boards and uses legacy metadata only when no current board exists.
- Disabled, hidden, incomplete or unreadable boards cannot start resets through stale legacy flags. A native Pad can serve as the physical target without legacy folders.
- Waiting status now distinguishes voting closed, missing pads, selection needed and named input/character conflicts. Support diagnostics include active-pad count, metadata source and selection detection method.

## 1.0.0-rc.36 — 2026-10-18

- Fixed map voting targeting display icons instead of the actual VotePads.Detector1–3 touch triggers. Display metadata is matched by slot; standing inside a detector can select it when Touched was missed.
- Re-voting now follows vote, reset, new living character, physical return to the same detector, then another vote. Reset requests death and breaks the owned character's joints. Map geometry is not moved; executor touches are optional supplements to physical contact.
- Paired touch cleanup, three-reset cap, timeout, voting/map-change cancellation and unchanged-count stop remain. Waits two seconds for repeated vote feedback. Real extra votes still require a live check.

## 1.0.0-rc.35 — 2026-10-18

- Gun firing no longer automatically restores the invisible character. Gun and knife inputs wait during invisibility transitions or incomplete restoration, retaining the assembly. Disabling Knife while invisible pauses knife input instead of restoring visibility.
- Manual restoration, emergency cleanup and explicit non-weapon movement cleanup remain. This does not establish server acceptance of shots or observer invisibility.

## 1.0.0-rc.34 — 2026-10-18

- Removed automatic invisibility restoration on gun pickup/equip and the gun-ownership activation restriction. Guns no longer cancel preparation or active invisibility. Removed its setting/key option; obsolete saved values are ignored.
- Existing shooting restoration, manual restoration and character cleanup remain. Experimental map voting is unchanged.

## 1.0.0-rc.33 — 2026-10-18

- Added saved, default-on Reveal on gun pickup: a gun in the backpack or character restores invisibility, including preparation phases. Owning a gun refuses a new activation while this preference is on. Existing restore error handling and shooting restoration remain.
- Added experimental Movement → Map Voting. Enable, then step on a live map pad to select it. Attempts at most three respawns, waits for a new living character, briefly moves the selected pad locally for one paired touch and restores it. Requests and changes in the server's total vote count are shown separately; extra votes are unverified.
- Stops on unchanged counts after a repeat touch, a 12-second respawn timeout, voting/map changes, conflicts, menus, errors, off, Emergency stop and unload. Never resumes from saved settings. Both new controls have unbound Movement key options.

## 1.0.0-rc.32 — 2026-10-18

- Added guarded recovery for missed native slot-1 weapon equips, on by default with a saved General setting. It observes input without binding/consuming 1, waits 120 ms, and makes at most one normal EquipTool call if the same single owned weapon stayed in the backpack without an equip-state change.
- Preserves native holstering and successful equips regardless of callback order. Rapid toggles, consumed input without native action, menus, chat, focus loss, respawn/tool replacement, ambiguous weapons, missing handles, disabled native context and unload cancel recovery. Disabled firing state alone does not prevent equipping.
- Added Weapon equip status and support-report diagnostics for key presses, native input observations, local recoveries, skips and failures. The exact intermittent failure remains unconfirmed; inspection found MM2 uses a custom hotbar while the normal Roblox backpack UI is disabled.

## 1.0.0-rc.31 — 2026-10-18

- Kill all finishes exhausted retry budgets after a bounded feedback grace instead of waiting out the full 30 seconds. Ranged mode includes charge and estimated flight time. Stalled frames count their full active time.
- Results show unresolved reason counts and five recent session summaries. Snapshots remain independent of live state. These reasons do not claim server rejection or attributed kills.
- Added Retry unresolved in Kill Aura and Combat results, with an optional unbound Combat key. It only retries eligible survivors of the last run; protection, departure, elimination, respawn and round-end checks prevent stale retries. A refused retry never starts a full queue.
- Successful menu starts and retries close the menu automatically; refusals preserve it and their reason text.
- Locked knife contacts use a direct player lookup and one candidate rather than repeatedly fetching/scanning the whole roster. Player departure is still checked. Ordinary aura backs off idle ray checks to 50 ms (100 ms under Low effects); trigger timing remains per heartbeat.

## 1.0.0-rc.30 — 2026-10-18

- Added Home → Combat results with session weapon totals and last-run Kill all contacts, bursts, started throws, observed eliminations, unresolved targets, skips and current status. Snapshots do not expose mutable counters or claim attributed kills.
- Added a saved Kill all mode selector: Burst retains same-frame contact attempts; Aimed throws uses clear nearby stabs and target-locked predicted throws at range. Mode changes stop the queue and pending automatic throws; native charge, stab and throw cooldowns remain.
- Added saved target priorities for aura and Kill all: Nearest, Sheriff first (including hero), and Selected player using the existing player picker. Missing/unavailable preferred players fall back to eligible nearest targets. Burst mode orders contacts rather than dropping other players.
- Added saved Balanced / Low effects presets. Low effects suppresses optional visuals and guidance, doubles background visual/dashboard intervals and extends the visual-preview cache. Actual attack prediction and trigger acquisition remain fresh. Balanced restores the affected visual defaults.

## 1.0.0-rc.29 — 2026-10-17

- Kill all attempts eligible off-screen or obstructed players without local line-of-sight checks. The change applies to candidate selection, burst delivery and the explicit KillAllBurst contact reporter. Ordinary aura and triggerbot visibility policies remain unchanged. Range, protection, role, character identity, cooldown and cancellation checks remain. Server acceptance and through-wall damage are unverified.
- Stopping or replacing a queue during contact delivery prevents further contacts from the old burst, including when ordinary aura was already enabled and is restored on stop.

## 1.0.0-rc.28 — 2026-10-17

- Kill all reports contact attempts for every clear, eligible player during one native swing, on the same heartbeat. It no longer waits for each player or charges a throw between targets. Every contact rechecks protection, character identity, role, range and line of sight. Contact failures do not block other eligible players; stopping during delivery prevents further contacts.
- Surviving players retain the existing three-attempt budget and 30-active-second deadline; native knife cooldowns apply between bursts. Status counts bursts and sent contacts separately from observed eliminations. Server acceptance and simultaneous kills are not guaranteed.
- Aura range cap and default raised to 1,000 attempted studs. Old defaults (6/60) and the previous 200-stud maximum migrate once; other custom active ranges remain. This is a client target radius, not a discovered server damage limit. Triggerbot is unchanged.

## 1.0.0-rc.27 — 2026-10-17

- Kill all revisits surviving targets instead of ending after one request each. Temporarily blocked or out-of-range targets remain queued while clear targets can be attacked. Attempts are capped at three per player and 30 active seconds. Status separates observed eliminations, unresolved players, skips and attack starts.
- Kill all uses aimed, target-locked knife throws beyond 6.5 studs instead of distant stab reports. Stops, menu/focus pauses, role changes and stale queue generations prevent deferred automatic throws from releasing. Server damage remains unverified.
- One Aura range slider controls the active 1–200 stud radius, default 60. The old 6-stud default is migrated once; other active custom ranges are preserved.
- Triggerbot still acquires visible on-screen targets every heartbeat. Removed its extra 3-second local gun wait; requests are bounded to one per 150 ms, wait up to 750 ms for unresolved feedback, and respect tool readiness. Native GunClient inspection found no fixed local 3-second timer. These intervals do not guarantee server fire rate or hits.

## 1.0.0-rc.26 — 2026-10-17

### Added

- Anti-fling, on by default (Movement → Anti-fling, with a status line and an optional key). A player spinning faster than 60 rad/s or moving faster than 250 studs/s stops colliding with you on your screen for 3 seconds after their last spike; everyone else stays solid. If you are launched or spun anyway, your speed is zeroed and you are put back where you stood in the same frame, with a "Fling blocked" message. Thresholds sit above everything normal play and the script's own movement do (walk and fly speed, jump power, long falls). It pauses while your own fling or invisibility moves you and for half a second after, and unload or switching it off restores every collision it changed.

## 1.0.0-rc.25 — 2026-10-17

### Added

- Settings are saved between runs. Toggles, sliders, keybinds, protected players and the menu theme are written to `MM2Universal/settings.json` (checked every 2 seconds, written only when something changed, and once more on unload) and loaded on every start, so a rejoin or a new server keeps them. Features that always start off still start off.
- The menu theme is now a saved setting.
- **Settings → Reset settings** puts every setting back to its default, sliders and keybinds included, and keeps protected players. **Saved settings** shows whether saving works.

## 1.0.0-rc.24 — 2026-10-17

### Fixes

- Only one copy of the script runs at a time. A live game had two copies running (two menus, two status panels), and their toggles undid each other: X-ray and invisibility stayed on after switching them off. Every start now claims a shared marker on your player, and an older copy that sees a newer claim unloads itself, even when it runs in a different executor environment.
- X-ray stores each part's original value on the part. A second copy no longer records X-ray's own 60% as the original, switching X-ray off clears parts changed by any copy, and the next start restores parts left by a copy that stopped without cleaning up.

## 1.0.0-rc.23 — 2026-10-17

- Added **Kill all** and **Stop Kill all** to Murderer → Kill Aura, with optional unbound keys in Combat keys. The action makes one pass through eligible players within the configured aura radius, respecting cooldowns, protection and clear paths. It reports requests and skips without claiming kills. Existing aura state is restored when the pass ends; explicit stops and character/role changes cancel the queue.
- Extended reach now permits up to 200 studs, with a 60-stud default. The previous 30-stud default migrates once; other saved ranges remain. This expands contact attempts, not the server's accepted damage range.
- Removed triggerbot's artificial polling timers: it checks on every heartbeat while enabled and ready. On-screen targeting, pause guards, gun/stab/throw cooldowns and exclusion checks remain enforced. Actual reaction time depends on client frames and network conditions.

## 1.0.0-rc.22 — 2026-10-17

- Automatic gun shots now use visible on-screen targets only. The policy filters body samples before prediction, filters predicted points, and rechecks both the current body point and the selected lead point before sending. It cannot fall back to an offscreen target. Manual Gun aim keeps its existing behavior.
- Ready-weapon aim checks run at a 50 ms minimum interval instead of 250 ms, with cheap readiness polling at most 60 Hz. Gun, stab and throw cooldowns still apply; this is a reaction scheduling change, not a server fire-rate change.
- Knife triggerbot now selects a clear nearby on-screen opponent without requiring direct cursor contact or a 0.1-second dwell. It uses the same body-point selection as clicked stab assistance, with an enforced screen filter and the normal 6.5-stud reach.
- Universal T and the working kill aura remain available. Aura code is unchanged from rc.21.

## 1.0.0-rc.21 — 2026-10-17

- Normal and extended kill aura now explicitly report the selected body contact after starting a swing. Normal aura previously relied on blade overlap; physical contact is no longer required to send its report. Server damage validation remains unchanged.
- Aura selects a clear body part instead of requiring a clear ray to the target's root, and revalidates that same part before reporting contact.
- Enabled aura waits through death, respawn and innocent rounds rather than switching itself off when the character changes. Explicit stops, unloads, and actions that stop aura still disable it.
- Status distinguishes contact requests from swings without contact reports and includes target distance. Range changes cancel outstanding aura contacts; invalid throw-speed values cannot bypass cooldowns.
- Adds 46 assertions covering the extracted aura controller, readiness function, swing adapter and actual contact reporter, including normal and extended requests without physical touch, automatic equip, partial cover, respawn and failures.

## 1.0.0-rc.20 — 2026-10-17

- Gun triggerbot now calls the exact `sendGun(record)` path used by a manual assisted click. It finds the known murderer and uses fresh prediction, timing and path checks, without requiring a direct cursor hit or crosshair dwell. Clear offscreen assisted shots work the same way as manual Gun aim.
- Removed the extra gun crosshair gate that could prevent an assisted shot from ever being attempted. A ready gun checks for a shot at most four times per second, preserving tool readiness, the 3-second request interval, unresolved-feedback handling, and existing pause conditions. Knife triggerbot still uses its crosshair and range checks.
- Added aim-check counts and a retained last-check reason to the status cards, so a pause or round change does not hide why a gun shot was rejected. Universal T still toggles both modes.

## 1.0.0-rc.19 — 2026-10-17

- **T** now toggles gun and knife triggerbots together. If either mode is on, T switches both off; otherwise it switches both on. The equipped weapon and role determine which mode runs.
- Added **Universal triggerbot** to Settings → Combat keys with a rebindable T default. Independent gun and knife binds remain available. Typing and menu input guards still apply.

## 1.0.0-rc.18 — 2026-10-17

### Crosshair triggerbot

- Reintroduces independent gun and knife triggerbots with fresh raycasts and a 0.1-second dwell on the same living character. No cached mouse target or nearest-player fallback. Gun requests use the strict preferred target; knives stay within 6.5 studs regardless of aura settings.
- Gun requests use a conservative 3-second local interval, including manual assisted shots, the tool's enabled state, and outstanding feedback. Knife requests respect stab and throw cooldowns and never cancel a charged throw.
- Both modes start off on every load and leave other settings unchanged. Both keys start unbound in Settings → Combat keys. Menus, chat, loss of focus, invisibility, fling, kill aura, and selected-player automatic attacks pause the triggerbot; Emergency stop and unload stop it.
- Matches the current WeaponService cursor and mouse-lock coordinates. Mobile requires mouse lock. Transparency traversal is bounded to eight raycasts; the active scan runs at most 30 times per second, failed predictions at most four times per second, and disabled triggers do no raycasts.
- Status cards report the blocking reason and successful request counts. Rejected gun/stab attempts no longer count as sent requests. Server acceptance, hits, and kills remain unguaranteed.
- Adds 75 triggerbot regression assertions and three keybind assertions. Existing manual gun prediction and knife behavior are unchanged.

## 1.0.0-rc.17 — 2026-10-17

### Removed

- The triggerbot and knife triggerbot added in rc.13 and rc.14: their module, menu toggles, the T key, the Combat key entries, the emergency-stop and unload hooks, the support-report flags and their tests. With it on, it fired the gun on its own and most of those shots missed. Normal gun aim is unchanged; its code is the same as rc.1.

## 1.0.0-rc.16 — 2026-10-17

### Keybinds for everything

- Every menu toggle and action can have a key, grouped into Keybinds, Combat keys, Movement keys, Visual keys and Action keys in Settings. New entries start unbound.
- The menu key (Right Shift) and the emergency-stop key (End) are rebindable and take effect immediately; they can move but never be cleared, and no other action can take them.
- A key and its menu toggle now run the same code, so a key behaves exactly like clicking the switch, including its refusal reason.
- The Home → Controls card shows your current menu and stop keys.

### Fixes

- Key names are looked up safely when the key cards are built. Two reserved names are not keyboard keys, and an unguarded lookup of them could stop the whole menu from opening.

### Performance

- X-ray works at most about 4 ms per frame while it fills in a map, so switching it on no longer causes a hitch; changing strength and switching off are cheaper again.

## 1.0.0-rc.15 — 2026-10-17

### Fixes

- Fly no longer blocks teleports (map, lobby, selected player), invisibility or fling. Fly held the character's PlatformStand, which those features treat as "not free to move"; they now release fly first, and fly resumes after a teleport.
- Refused actions show their reason as an amber toast instead of a grey "off". Pressing F8 when invisibility cannot start used to say `Invisibility off`; menu toggles do the same now.
- X-ray skips Terrain, and a part that refuses the change no longer breaks switching X-ray off, unloading or reloading.
- Toasts no longer overlap the status card on PC or the Up/Down and Fire buttons on phones; on phones they sit in the top strip.
- Esc or a mouse click cancels picking a key in Settings → Keybinds and keeps the current key.
- A refused unload no longer switches movement and X-ray off while the script keeps running.
- A custom pose that fails to load shows the real loading error.

## 1.0.0-rc.14 — 2026-10-17

### Murderer knife triggerbot

- Murderer → Knife Aim → **Knife triggerbot**, off by default: automatically swings your knife when aiming at a clear, living player within reach (6.5 studs or extended kill aura reach) while you are Murderer.
- Enforces an 0.85s knife swing cooldown, verifies line of sight via path obstruction checks, ignores other murderers or protected targets, and pauses while charging a throw, flinging, or invisible.
- Setting `Triggerbot` on PC or mobile simultaneously manages gun triggerbot as Sheriff/Hero and knife swing triggerbot as Murderer. Independent control is also available via the `KnifeTriggerbot` setting in the Murderer tab.

## 1.0.0-rc.13 — 2026-10-17

### Triggerbot

- Sheriff → Gun Aim → **Triggerbot**, off by default: automatically fires your gun when your crosshair or cursor aims at the murderer. It pauses while the menu or chat is open, while flinging or invisible, enforces weapon ready and cooldown checks, and skips protected or non-murderer players.
- PC keybind: bound to **T** by default, rebindable or clearable in Settings → Keybinds. Confirms with `Triggerbot on` / `Triggerbot off` toasts.

## 1.0.0-rc.12 — 2026-10-17

### Keybinds

- Removed **Hold Alt**: keybinds act on a single key press again, and Alt can be bound like any other key. Rebind or clear (Backspace) any key you hit by accident in Settings → Keybinds.

## 1.0.0-rc.11 — 2026-10-17

### Keybinds

- **Hold Alt**, on by default: keybinds only act while Alt is held, so brushing G or F during play never toggles anything. Switch it off in Settings → Keybinds for single-key binds. Alt itself is reserved.

### Toasts

- One toast at a time with a colored dot: green on, grey off, amber warning, accent info, or the role color. It slides in above the hotbar and replaces the previous one instead of stacking.
- Every menu toggle and key press confirms itself, for example `Fly on`.
- Round events: your role when a round starts, `You picked up the gun`, `You were eliminated` and `Gun dropped`.
- Visuals → HUD & Alerts → **Toasts** switches them off; keybind changes still confirm.

## 1.0.0-rc.10 — 2026-10-17

### PC keybinds

- Settings → **Keybinds** card with 16 rebindable actions: aim assist, gun aim, kill aura, player ESP, X-ray, fly, noclip, speed boost, jump boost, infinite jump, invisibility, animation pack, reveal roles, teleport to map, teleport to lobby and camera repair.
- Defaults: F6 aim assist, F7 gun aim, F8 invisibility, F10 camera repair (unchanged), plus F fly, N noclip, G speed, J infinite jump, K kill aura, V ESP and X X-ray. Reveal roles, teleports, jump boost and the animation pack start unbound.
- Keys never fire while typing (chat included), with the menu open, or in the mobile layout; the card is hidden on mobile.
- Reserved keys (movement, Space, Shift, Ctrl, number keys, Tab, `/`, I, O, arrows, E, Right Shift, End, F9, F11, F12) and mouse buttons cannot be bound. A key already in use moves to the new action; Backspace clears a bind; Reset keybinds restores the defaults.
- Each press shows one short confirmation such as "Fly on", or the reason it could not act.
- The old fixed F9 animation toggle is removed because F9 also opens Roblox's developer console.

## 1.0.0-rc.9 — 2026-10-17

### Animations

- **Animation pack** picker with 17 Roblox catalog packs: Astronaut, Bubbly, Cartoony, Elder, Knight, Levitation, Mage, Ninja, Pirate, Robot, Rthro, Stylish, Superhero, Toy, Vampire, Werewolf and Zombie. Choosing one swaps the whole movement set at once: three idles, walk, run, jump, fall, climb, swim and swim idle.
- Every pack ID comes from the Roblox Creator Hub catalog-animation table and was checked against the Roblox asset API as a Roblox-made animation (169 IDs, 0 failures).
- The pack you pick is saved, reapplied after respawn, and replaced cleanly when you pick another; Default restores your avatar's own animations.
- Single looping poses (Floating, Bend, custom ID) stay below the picker, labeled as single poses.

## 1.0.0-rc.8 — 2026-10-17

### New

- Visuals → **X-ray**: walls and the rest of the map turn see-through on your screen only, with a Strength slider from 20 to 90 percent (default 60). Players, tools, coins, the dropped gun and the script's own markers stay solid. Large maps fade in batches across frames, parts that load later are included, and switching off or unloading restores every part unless the game changed it meanwhile.

## 1.0.0-rc.7 — 2026-10-17

### Polish

- 73 status messages rewritten in one short style, for example `Gun ready  ·  name  ·  above` instead of `Magic Bullet ready: name / UpperTorso / above`, and `Paused  ·  close the menu or finish typing` instead of `Kill aura paused: focus Roblox / close menu / finish typing`. Cards titled Status no longer repeat the feature name.
- Kill aura range and extended reach are sliders instead of text boxes, so phones need no keyboard. Aura range says it applies while Extended stab reach is off.
- Every toggle has a short description.
- ESP, dropped-gun and guidance labels use the menu font.
- The window is titled MM2 Universal on every device, and the console load message names the version and how to open the menu.

## 1.0.0-rc.6 — 2026-10-17

### Mobile

- Fly gets on-screen **Up** and **Down** buttons while flying on a phone; hold one to rise or sink. Drag them by their grip like the weapon buttons.
- Holding the jump button now rises while flying, on phones and PC.
- The **Stop** button also appears while speed, jump, infinite jump, noclip or fly is on, since phones have no End key.
- The menu keeps a smaller screen margin on phones, so short landscape screens show more of it.
- Without a clipboard, Copy support report shows the report in its card, since phones have no developer console.

## 1.0.0-rc.5 — 2026-10-17

### Reveal roles

- Messages use emojis: `🔪 Murderer: @name • 🔫 Sheriff: @name`.
- After the sheriff dies, the player holding the gun is named: `🔪 Murderer: @name • 💀 Sheriff: dead • 🦸 Hero: @name`. The original sheriff and the hero come from the round data; a gun holder counts as hero before that data updates.
- You are still never named, and a protected hero is left out.

## 1.0.0-rc.4 — 2026-10-17

### New

- Movement card: speed boost, jump boost, infinite jump, noclip and fly, with sliders for walk speed, jump power and fly speed. All start off on load, pause while you fling or are invisible, never unfreeze a player the game froze, and switch off with End or Unload.

### Menu

- Tabs follow your role: Murderer (knife aim, kill aura), Sheriff (gun aim), Innocent (knife dodge, gun pickup), then Fling, Movement, Visuals, Players and Settings.
- Aim assist, the master switch, moved to Home.

## 1.0.0-rc.3 — 2026-10-17

### New

- Players → Chat → **Reveal roles** posts `Murderer: @name • Sheriff: @name` to chat. The card previews the exact message, never names you, skips protected players, refuses while you are murderer and waits 4 seconds between messages.

### Interface

- Status card rebuilt: role chip in the role's color, weapon state, one primary line, and a toned last-shot line when not compact. The whole card drags; the "MM2 · drag" label is gone.
- Overlay buttons now outline their edge instead of their letters; Fire is the accented primary, the MOVE bar is a grip, Stop is a quiet red pill.
- Status pill, murderer warning and ESP labels use the menu font, neutral surfaces, and short lowercase details.
- Shorter menu copy throughout; status cards are titled Status.

## 1.0.0-rc.2 — 2026-10-17

Same features and settings as rc.1.

### Menu

- 20 sidebar tabs reduced to 7: Home, Combat, Visuals, Character, Players, Fling and Settings.
- Each former tab is now a collapsible card inside its group; the first card in each tab starts open.
- Search still finds controls inside cards and opens the card that holds the result.

### Performance

- ESP refresh restyles a highlight only when it is new or the player's role changes, instead of rewriting nine properties per player every tick.
- Dropped-gun ESP and the legacy status labels write only values that changed.
- The aim marker no longer hides and re-shows itself every frame, and skips weapon lookups while the marker is off.
- Idle per-frame work is cheaper: knife dodge checks its setting first, the ghost appearance skips cleanup when nothing is applied, and input-mode detection no longer allocates a closure each frame.

## 1.0.0-rc.1 — 2026-10-17

First packaged release candidate. Existing access keys and the original loader URL remain supported.

### Release polish

- Version and release channel shown in the menu.
- Settings → Copy support report collects version, capability flags, settings, and counters without player identities, access keys, or shot payloads.
- Optional `loader.lua` reports download, compilation, and startup failures.
- Automated compilation and regression checks using pinned Luau 0.739.
- Reproducible ZIP packaging with per-file SHA-256 hashes and an archive checksum.
- Support guidance, issue template, third-party notices, and a live release checklist.

### Combat and performance

- Conservative gun timing checks, clear-target knife protection, offscreen knife acquisition, and clicked stab assistance.
- Native post-throw stab cooldown and release-time target/weapon checks.
- Fresh attack calculations with cached visual previews and bounded background motion sampling.
- Fewer duplicate timing rays, early rejection of failed conservative checks, and reusable line-of-sight filter storage.

### Known limitations

- Hits, damage, kills, pickup, and fling outcomes remain server-controlled.
- Two existing local-dummy motion probes fail identically in baseline and performance builds. See `tests/VALIDATION.md`.
- This release candidate's new menu/report controls have not been verified live because the Roblox client is disconnected.
- Device/executor compatibility and the full live checklist remain unverified; this is not a stable-release certification.
