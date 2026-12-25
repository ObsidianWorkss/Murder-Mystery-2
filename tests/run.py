"""Test current bundled combat code using the standalone Luau CLI."""
import argparse
from pathlib import Path
import subprocess
import tempfile
import shutil
import sys

parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()
if not shutil.which(args.luau):
    parser.error("Luau executable not found. Pass --luau /path/to/luau.")
root = Path(__file__).resolve().parent.parent
source = (root / "main.lua").read_text(encoding="utf-8")
for perf_test in ("run_settings_spike_guard.py","run_visuals_performance.py",
        "run_knife_throw_recovery.py",
        "run_triggerbot_performance.py","run_lag_trace.py","run_behavior_export.py",
        "run_behavior_archive.py","run_pm_offscreen_policy.py","run_slow_frame_backpressure.py",
        "run_rl_learning.py","run_knife_stab_contact_lifecycle.py",
        "run_gun_late_response_lifecycle.py","run_gun_target_side_send.py",
        "run_overhead_origin_candidates.py","run_shot_line.py","run_follow_up.py"):
    subprocess.run([sys.executable,str(root / "tests" / perf_test),
        "--luau",args.luau], check=True, timeout=75)
subprocess.run([sys.executable,str(root / "tests" / "run_gun_final_corridor_policy.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_sample_hitbox_intercept.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_part_motion_snapshot.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_gun_timing_exact_body.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_hitbox_size_insets.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_gun_final_snapshot_refresh.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_final_body_evidence.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_final_dispatch_guard.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_final_sweep_guard.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_projectile_segment_sweep.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_native_gun_final_lane.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_gun_final_ray_exact_part.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_forecast_snapshot.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_viewport_cursor.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_manual_cursor_classification.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_aura.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_triggerbot_overlay.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_triggerbot_contact_safety.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_crosshair_input_guard.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_native_gun_passthrough_cooldown.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_manual_stab_resets_trigger.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_hybrid_gun_raycast.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_gun_path.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_native_gun_body_evidence.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_magic_throw_moving.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_partial_body_priority.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_knife_limb_release_evidence.py"),
    "--luau",args.luau], check=True, timeout=60)
subprocess.run([sys.executable,str(root / "tests" / "run_spectator_eligibility.py"),
    "--luau",args.luau], check=True, timeout=60)
assert 'option(sheriffDefense,"Enemy gun-lane dodge (F1)","SheriffShotDodge"' in source, (
    "Sheriff Dodge must use the ordinary saved menu-toggle path"
)
assert 'Title="Gun-lane reaction range"' in source, "Missing persistent dodge range control"
assert 'settings:Button({Title="Save all settings now"' in source, "Missing direct manual settings save"
assert 'dodgeTab:Button({Title="Fake death (F3)"' in source, (
    "Combined-loader fake death must be directly accessible in the Dodge menu"
)
snapshot = source.index("GunTriggerEnabled = previousConfig and previousConfig.Triggerbot == true")
cleanup = source.index("if env.MM2Assist and env.MM2Assist.Destroy then")
restore = source.index("if previousMode.GunTriggerEnabled then State.Config.Triggerbot = true end")
assert snapshot < cleanup < restore, "Gun trigger reload must snapshot before old-client cleanup mutates the configuration"
knife_snapshot = source.index("KnifeTriggerEnabled = previousConfig and previousConfig.KnifeTriggerbot == true")
knife_restore = source.index("if previousMode.KnifeTriggerEnabled then State.Config.KnifeTriggerbot = true end")
assert knife_snapshot < cleanup < knife_restore, (
    "Knife trigger must survive hot reload even though old-client cleanup disables its toggle"
)
assert "return not State.IsPlayerExcluded(p) and State.GameContext.Target(player,p,kind)" in source, (
    "Shared combat target eligibility must reject permanently excluded players"
)
template = (root / "tests" / "combat.luau").read_text(encoding="utf-8")
sections = {
    "HIT_CLASSIFIERS": ("local function isDirectBodyHit(", "local clearPath"),
    "AIM_DELAY": ("function State.AimNetworkDelay(", "local function predict("),
    "KNIFE_INTERCEPT": ("local function solveIntercept(", "local function selectMotionVelocity("),
    "MUZZLE": ("function State.GunMuzzleFollowsRig(", "local function predict("),
    "SCREEN": ("function State.IsAimPointOnScreen(", "local function visibleBodySamples("),
    "VISIBLE": ("local function visibleBodySamples(", "local function sampleRayHitsBody("),
    "RELIABLE_GUN_HELPER": ("local function reliableGunPart(", "local function hiddenBodyPart("),
    "MOTION": ("local function sampleMotion(", "connect(Players.PlayerRemoving, function(other) State.Motion[other] = nil end)"),
    "PREVIEW": ("function State.GetCachedAimPreview(", "-- This executor cannot hook the live script's module cache."),
    "AIMPOINT": ("local function aimPoint(", "\ndo\n-- Predict only other players' possible ray obstruction"),
    "TIMING": ("function State.GunRequiredTimingPasses(", "local function exposedSolution("),
    "CEILING_JUMP": ("function State.PredictCeilingLimitedJump(", "function State.GunJumpCeilingRise("),
    "JUMP_TRANSITION": ("function State.RecordObservedJump(", "local function sampleMotion("),
    "GUN_SCAN_CLASSIFIER": ("function State.ClassifyGunScan(", "function State.TestCampChaseAim("),
    "STAB": ("function State.SelectStabAssistTarget(", "local function knifeFeedback(message)"),
    "M_MODE_POLICY": ("function State.MModeScreenOnly(strict)", "-- Smart Normal is the deliberate mouse-click path."),
    "P_MODE_POLICY": ("function State.PModeScreenOnly(requested)", "local function sendGun(record, preferred, strict, onScreenOnly"),
    "THROW": ("local function knifeFeedback(message)", "local function takeOver(item)"),
    "GUN": ("local function sendGun(record, preferred, strict, onScreenOnly", "local installAuraTouch=function(C)"),
}
for name, (start, end) in sections.items():
    code = source[source.index(start):source.index(end, source.index(start))]
    if name == "VISIBLE":
        policy_start = source.index("function State.TriggerbotScreenPolicy(camera)")
        policy_end = source.index("local function visibleBodySamples(", policy_start)
        code = source[policy_start:policy_end] + code
    if name == "GUN":
        code = code[:code.rindex("\ndo\n")]
    template = template.replace("-- INSERT_" + name, code)
start = source.index("local function recordUnconfirmedGun(")
end = source.index("do\n-- Saved settings:", start)
template = template.replace("-- INSERT_PENDING_ACCOUNTING", source[start:end])
with tempfile.TemporaryDirectory(prefix="mm2-combat-") as directory:
    harness = Path(directory) / "combat.luau"
    fling_test = (root / "tests" / "fling_physics.luau").read_text(encoding="utf-8")
    for marker, begin, finish in [
        ("SPINNER_CLEANUP", "    local function clearSpinner(record)", "    local function rememberBodyPart(record"),
        ("BEGIN_BURST", "    local function beginBurst(record, now)", "    local function applyContact(record, targetRoot, now)"),
    ]:
        start = source.index(begin)
        end = source.index(finish, start)
        fling_test = fling_test.replace("-- INSERT_" + marker, source[start:end])
    if "-- INSERT_" in fling_test:
        raise RuntimeError("Unexpanded fling physics marker")
    harness.write_text(fling_test, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    p_body = (root / "tests" / "p_direct_body_ray.luau").read_text(encoding="utf-8")
    for marker, begin, finish in [
        ("P_BODY_ELIGIBLE", "function State.GunTargetBodyEligible(char,part,ghost)", "local function hiddenBodyPart(part)"),
    ("P_BODY_RAYCAST", "local function sampleRayHitsBody(", "-- A moving opponent's edge timing hypotheses"),
        ("P_TIMING_EVIDENCE", "function State.GunTimingEvidenceValid(explicitClick,solution,required)", "local function gunTimingCoverage("),
        ("P_CURRENT_BODY_RAY", "    local function currentBodyRay(char,origin,pathSnapshot)", "    -- Smart Normal is deliberately manual"),
    ]:
        start = source.index(begin)
        p_body = p_body.replace("-- INSERT_" + marker, source[start:source.index(finish, start)])
    harness.write_text(p_body, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    p_priority = (root / "tests" / "p_predicted_priority.luau").read_text(encoding="utf-8")
    begin = source.index("    elseif State.Config.TargetSideShot then\n        local scan={At=os.clock()")
    finish = source.index("    local function selectAim()", begin)
    harness.write_text(p_priority.replace("-- INSERT_P_CANDIDATE_SCAN",
        source[begin:finish].replace("elseif", "if", 1)), encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    contact = (root / "tests" / "fling_contact_direction.luau").read_text(encoding="utf-8")
    begin = source.index("    local function spinContactDirection(record)")
    finish = source.index("    local function applyContact(record, targetRoot, now)", begin)
    marker = "-- INSERT_FLING_CONTACT_DIRECTION"
    assert contact.count(marker) == 1
    harness.write_text(contact.replace(marker, source[begin:finish]), encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    sheriff_test = (root / "tests" / "sheriff_shot_dodge.luau").read_text(encoding="utf-8")
    start = source.index("local function evaluateGunDangerLane(")
    lane_end = source.index("local installSheriffShotDodge=function(C)",start)
    end = source.index("\nlocal params=RaycastParams.new()", start)
    sheriff_test = sheriff_test.replace("-- INSERT_SHERIFF_LANE_POLICY",source[start:lane_end])
    sheriff_test = sheriff_test.replace("-- INSERT_SHERIFF_DODGE", source[lane_end:end])
    if "-- INSERT_" in sheriff_test:
        raise RuntimeError("Unexpanded Sheriff dodge source marker")
    harness.write_text(sheriff_test, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    walk_test = (root / "tests" / "fake_lag_walk.luau").read_text(encoding="utf-8")
    start = source.index("do\n-- Fake lag walk:")
    end = source.index("\ndo\n-- Equipped emotes", start)
    walk_test = walk_test.replace("-- INSERT_FAKE_LAG_WALK", source[start:end])
    if "-- INSERT_" in walk_test:
        raise RuntimeError("Unexpanded fake-lag-walk marker")
    harness.write_text(walk_test, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    reach_test = (root / "tests" / "reach_control.luau").read_text(encoding="utf-8")
    begin = source.index("do\n-- Built-in murderer reach controller.")
    finish = source.index("\ndo\n-- PC keybinds only act", begin)
    reach_test = reach_test.replace("-- INSERT_REACH_CONTROLLER", source[begin:finish])
    begin = source.index("    function State.EncodeSettings()")
    finish = source.index("    local lastSaved", begin)
    reach_test = reach_test.replace("-- INSERT_ENCODE_SETTINGS", source[begin:finish])
    begin = source.index("    function State.ResetSettings()")
    finish = source.index("\n    end\nend\n\nfunction State.IsCombatOrSpectating()", begin) + len("\n    end")
    reach_test = reach_test.replace("-- INSERT_RESET_SETTINGS", source[begin:finish])
    begin = source.index("local installEmergencyStop = function(C)")
    finish = source.index("\ninstallEmergencyStop({", begin)
    reach_test = reach_test.replace("-- INSERT_EMERGENCY_STOP", source[begin:finish])
    if "-- INSERT_" in reach_test:
        raise RuntimeError("Unexpanded reach-control source marker")
    harness.write_text(reach_test, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    keys = (root / "tests" / "access_keys.luau").read_text(encoding="utf-8")
    start = source.index("local createKeyGate = function(entries)")
    end = source.index("-- Launch key gate:", start)
    keys = keys.replace("-- INSERT_KEY_GATE", source[start:end])
    start = source.index("local KeyConfig = {")
    end = source.index("local gate = createKeyGate(KeyConfig.Keys)", start)
    keys = keys.replace("-- INSERT_KEY_CONFIG", source[start:end])
    if "-- INSERT_" in keys:
        raise RuntimeError("Unexpanded access-key source marker")
    harness.write_text(keys, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
    camera_lock = (root / "tests" / "gun_camera_lock.luau").read_text(encoding="utf-8")
    start = source.index("local installGunCameraLock=function(C)")
    end = source.index("local cameraLockBinding=", start)
    camera_lock = camera_lock.replace("-- INSERT_CAMERA_LOCK", source[start:end])
    if "-- INSERT_" in camera_lock:
        raise RuntimeError("Unexpanded gun camera-lock source marker")
    harness.write_text(camera_lock, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
    modes = (root / "tests" / "game_modes.luau").read_text(encoding="utf-8")
    for marker, begin, finish in [
        ("CONTEXT", "local createGameContext=function(C)", "local function toolFor(p, name)"),
        ("COLORS", "local colors = {Sheriff", 'local visualFolder = Instance.new("Folder")'),
        ("VISUAL_ROLE", "local function visualRoleFor(p)", "local function updateESP()"),
        ("TACTICAL", "local createTacticalPolicy = function()", "local createLearnedModel = function()"),
        ("LEARNED_POLICY", "local createLearnedPolicy = function(C)", "local installTacticalGuide = function(C)"),
        ("ESP_RUNTIME", "local colors = {Sheriff", "local threatDirections ="),
    ]:
        start = source.index(begin)
        end = source.index(finish, start)
        modes = modes.replace("-- INSERT_" + marker, source[start:end])
    if "-- INSERT_" in modes:
        raise RuntimeError("Unexpanded game-mode source marker")
    harness.write_text(modes, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    gun_diagnostics = (root / "tests" / "gun_diagnostics.luau").read_text(encoding="utf-8")
    begin = source.index("function State.GetGunMissDiagnostics()")
    finish = source.index("local victory = gameplayRemotes", begin)
    gun_diagnostics = gun_diagnostics.replace("-- INSERT_DIAGNOSTICS", source[begin:finish])
    harness.write_text(gun_diagnostics, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    ceiling = (root / "tests" / "jump_ceiling.luau").read_text(encoding="utf-8")
    begin = source.index("function State.GunJumpCeilingRise(")
    finish = source.index("local function motionPredictor(", begin)
    ceiling = ceiling.replace("-- INSERT_CEILING_CAST", source[begin:finish])
    harness.write_text(ceiling, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    path_guard = (root / "tests" / "gun_path.luau").read_text(encoding="utf-8")
    begin = source.index("local function sweptIntersects(", source.index("local installGunPathGuard=function(C)"))
    finish = source.index("    function State.CreateGunPathSnapshot()", begin)
    path_guard = path_guard.replace("-- INSERT_SWEPT_INTERSECT", source[begin:finish])
    begin = source.index("    function State.GunPathClear(", finish)
    finish = source.index("\n    end\nend\n\ninstallGunPathGuard(", begin) + len("\n    end")
    path_guard = path_guard.replace("-- INSERT_PATH_CLEAR", source[begin:finish])
    harness.write_text(path_guard, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    farm_source = (root / "auto-farm.lua").read_text(encoding="utf-8")
    farm = (root / "tests" / "auto_farm.luau").read_text(encoding="utf-8")
    start = farm_source.index("local createFarm = function(C)")
    end = farm_source.index("-- Runtime adapter.", start)
    farm = farm.replace("-- INSERT_FARM", farm_source[start:end])
    harness.write_text(farm, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
    streamer = (root / "tests" / "streamer.luau").read_text(encoding="utf-8")
    start = source.index("local installStreamerMode=function(C)")
    end = source.index("local createStreamerSurfaces=function(C)", start)
    streamer = streamer.replace("-- INSERT_CONTROLLER", source[start:end])
    start = end
    end = source.index('local coreGui=game:GetService("CoreGui")', start)
    streamer = streamer.replace("-- INSERT_SURFACES", source[start:end])
    if "-- INSERT_" in streamer:
        raise RuntimeError("Unexpanded streamer-test source marker")
    harness.write_text(streamer, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
    phone = (root / "tests" / "mobile.luau").read_text(encoding="utf-8")
    start = source.index("local createPhoneControls = function(C)")
    end = source.index("local createMobileUI = function(C)", start)
    phone = phone.replace("-- INSERT_PHONE", source[start:end])
    start = source.index("-- MM2 phones can start with shortcuts only;")
    end = source.index("\nend)\n\nfunction aw.EditOpenButton", start)
    phone = phone.replace("-- INSERT_WINDOW_START", source[start:end])
    harness.write_text(phone, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
    harness.write_text(template, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    side = (root / "tests" / "dodge_teleport.luau").read_text(encoding="utf-8")
    start = source.index("local function finiteDodgeVector(v)")
    end = source.index("local installKnifeDodgeLifecycle=function(C)", start)
    side = side.replace("-- INSERT_SIDE_DODGE", source[start:end])
    start = source.index("    function teleportCommit.Safe(ctx,action)")
    end = source.index("    function teleportCommit.Move(ctx,point)", start)
    side = side.replace("-- INSERT_RUNTIME_SAFE", source[start:end])
    if "-- INSERT_" in side:
        raise RuntimeError("Unexpanded side-dodge source marker")
    harness.write_text(side, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    dodge = (root / "tests" / "dodge.luau").read_text(encoding="utf-8")
    start = source.index("local installKnifeDodgeLifecycle=function(C)")
    end = source.index("    local dodge = {Status", start)
    dodge = dodge.replace("-- INSERT_DODGE", source[start:end])
    start = source.index("local installEmergencyStop = function(C)")
    end = source.index("installEmergencyStop({", start)
    dodge = dodge.replace("-- INSERT_EMERGENCY", source[start:end])
    start = source.index("local installWorldTeleports=function(C)")
    end = source.index("installWorldTeleports({", start)
    dodge = dodge.replace("-- INSERT_TELEPORT", source[start:end])
    if "-- INSERT_" in dodge:
        raise RuntimeError("Unexpanded dodge-test source marker")
    harness.write_text(dodge, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    voting = (root / "tests" / "voting.luau").read_text(encoding="utf-8")
    start = source.index("local installMapVoteRepeat=function(C)")
    end = source.index("installMapVoteRepeat({", start)
    voting = voting.replace("-- INSERT_VOTING", source[start:end])
    start = source.index("local installEmergencyStop = function(C)")
    end = source.index("installEmergencyStop({", start)
    voting = voting.replace("-- INSERT_EMERGENCY", source[start:end])
    if "-- INSERT_" in voting:
        raise RuntimeError("Unexpanded voting-test source marker")
    harness.write_text(voting, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    visibility = (root / "tests" / "visibility.luau").read_text(encoding="utf-8")
    start = source.index("local installSeatVisibility=function(C)")
    end = source.index("installSeatVisibility({", start)
    visibility = visibility.replace("-- INSERT_VISIBILITY", source[start:end])
    if "-- INSERT_" in visibility:
        raise RuntimeError("Unexpanded visibility-test source marker")
    harness.write_text(visibility, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
    release = (root / "tests" / "release.luau").read_text(encoding="utf-8")
    start = source.index("function State.GetSupportSnapshot()")
    end = source.index('if State.Config.ESPStyleVersion', start)
    release = release.replace("-- INSERT_SUPPORT", source[start:end])
    release = release.replace("-- INSERT_LOADER", (root / "loader.lua").read_text(encoding="utf-8"))
    start = source.index("local installRoleReveal=function(C)")
    end = source.index("installRoleReveal({", start)
    release = release.replace("-- INSERT_REVEAL", source[start:end])
    start = source.index("local installMovement=function(C)")
    end = source.index("installMovement({", start)
    release = release.replace("-- INSERT_MOVEMENT", source[start:end])
    start = source.index("local installXRay=function(C)")
    end = source.index("installXRay({", start)
    release = release.replace("-- INSERT_XRAY", source[start:end])
    start = source.index("    local animationPacks = {")
    end = source.index("\n", source.index('State.Config.AnimationPack = "Mage" end', start))
    release = release.replace("-- INSERT_PACKS", source[start:end])
    start = source.index("local installAntiFling=function(C)")
    end = source.index("installAntiFling({", start)
    release = release.replace("-- INSERT_ANTIFLING", source[start:end])
    start = source.index("        function mobile.RunKillAll(retry)")
    end = source.index('        automation:Button({Title="Kill all"', start)
    release = release.replace("-- INSERT_RUN_KILLALL", source[start:end])
    start = source.index("local installPerformancePreset=function(C)")
    end = source.index("installPerformancePreset({", start)
    release = release.replace("-- INSERT_PERFORMANCE", source[start:end])
    start = source.index("local installSettings=function(C)")
    end = source.index("installSettings({", start)
    release = release.replace("-- INSERT_SETTINGS", source[start:end])
    start = source.index("local installKeybinds=function(C)")
    end = source.index("installKeybinds({", start)
    release = release.replace("-- INSERT_KEYBINDS", source[start:end])
    if "-- INSERT_" in release or "-- INSERT_" in template:
        raise RuntimeError("Unexpanded regression-test source marker")
    harness.write_text(release, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
    trigger = (root / "tests" / "triggerbot.luau").read_text(encoding="utf-8")
    start = source.index("local installTriggerbot=function(C)")
    end = source.index("installTriggerbot({", start)
    trigger = trigger.replace("-- INSERT_TRIGGERBOT", source[start:end])
    crosshair = (root / "tests" / "crosshair_ray.luau").read_text(encoding="utf-8")
    start = source.index("local crosshairRayParams=RaycastParams.new()")
    end = source.index("-- Automatic weapon assistance only uses visible on-screen targets.", start)
    crosshair = crosshair.replace("-- INSERT_CROSSHAIR", source[start:end])
    if "-- INSERT_" in crosshair:
        raise RuntimeError("Unexpanded crosshair-ray source marker")
    harness.write_text(crosshair, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
    start = source.index("local installEmergencyStop = function(C)")
    end = source.index("installEmergencyStop({", start)
    trigger = trigger.replace("-- INSERT_EMERGENCY", source[start:end])
    if "-- INSERT_" in trigger:
        raise RuntimeError("Unexpanded triggerbot-test source marker")
    harness.write_text(trigger, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    spot_shuttle = (root / "tests" / "spot_shuttle.luau").read_text(encoding="utf-8")
    start = source.index("local installSpotShuttle=function(C)")
    end = source.index("installSpotShuttle({", start)
    spot_shuttle = spot_shuttle.replace("-- INSERT_SPOT_SHUTTLE", source[start:end])
    if "-- INSERT_" in spot_shuttle:
        raise RuntimeError("Unexpanded two-spot shuttle test source marker")
    harness.write_text(spot_shuttle, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    geometry = (root / "tests" / "combat_range_geometry.luau").read_text(encoding="utf-8")
    start = source.index("local function targetSideStudLimit(")
    end = source.index("local function targetSideGunFrame(", start)
    geometry = geometry.replace("-- INSERT_COMBAT_ORIGINS", source[start:end])
    if "-- INSERT_" in geometry:
        raise RuntimeError("Unexpanded combat-range geometry test marker")
    harness.write_text(geometry, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    gun_send = (root / "tests" / "gun_target_side_send.luau").read_text(encoding="utf-8")
    evidence_start=source.index("function State.GunRequiredTimingPasses(")
    evidence_end=source.index("local function gunTimingCoverage(",evidence_start)
    gun_send=gun_send.replace("-- INSERT_TIMING_EVIDENCE",source[evidence_start:evidence_end])
    start = source.index("local function targetSideStudLimit(")
    end = source.index("\ndo\n-- Bounded, paired blade-touch requests.", start)
    gun_send = gun_send.replace("-- INSERT_GUN_HANDLER", source[start:end])
    if "-- INSERT_" in gun_send:
        raise RuntimeError("Unexpanded gun sending source marker")
    primitives = (root / "tests" / "gun_target_side_cli_primitives.luau").read_text(encoding="utf-8")
    harness.write_text(primitives + "\n" + gun_send, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    aura = (root / "tests" / "aura.luau").read_text(encoding="utf-8")
    for marker, begin, finish in [
        ("AURA", "local installKillAura=function(C)", "local function auraKnifeReady(item)"),
        ("AURA_READY", "local function auraKnifeReady(item)", "local function auraStab(item,target,part)"),
        ("AURA_STAB", "local function auraStab(item,target,part)", "installKillAura({"),
        ("AURA_CONTACT", "local function reportStabContact(record, hit, source)", "local function scanStabContacts(record)"),
    ]:
        start = source.index(begin)
        end = source.index(finish, start)
        aura = aura.replace("-- INSERT_" + marker + "\n", source[start:end] + "\n")
    if "-- INSERT_" in aura:
        raise RuntimeError("Unexpanded aura-test source marker")
    harness.write_text(aura, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    exclusions = (root / "tests" / "player_exclusions.luau").read_text(encoding="utf-8")
    start = source.index("local installPlayerExclusions = function(C)")
    end = source.index("installPlayerExclusions({", start)
    exclusions = exclusions.replace("-- INSERT_EXCLUSIONS", source[start:end])
    harness.write_text(exclusions, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    equip = (root / "tests" / "equip.luau").read_text(encoding="utf-8")
    start = source.index("local installWeaponEquipRecovery=function(C)")
    end = source.index("installWeaponEquipRecovery({", start)
    equip = equip.replace("-- INSERT_EQUIP", source[start:end])
    if "-- INSERT_" in equip:
        raise RuntimeError("Unexpanded equip-test source marker")
    harness.write_text(equip, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    lifecycle = (root / "tests" / "weapon_lifecycle.luau").read_text(encoding="utf-8")
    start = source.index("local function restoreHandler(item)")
    end = source.index("local function ready(record)", start)
    lifecycle = lifecycle.replace("-- INSERT_RESTORE", source[start:end])
    stage_start = source.index("local function stageGunClientCantShoot(")
    stage_end = source.index("local function restoreHandler(", stage_start)
    lifecycle = lifecycle.replace("-- INSERT_STAGE_GUN_UI",
        source[stage_start:stage_end])
    start = source.index("local function takeOver(item)")
    end = source.index("local function syncWeapons()", start)
    lifecycle = lifecycle.replace("-- INSERT_TAKEOVER", source[start:end])
    if "-- INSERT_" in lifecycle:
        raise RuntimeError("Unexpanded weapon lifecycle source marker")
    harness.write_text(lifecycle, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    hotkeys = (root / "tests" / "menu_hotkeys.luau").read_text(encoding="utf-8")
    start = source.index("    local function menuKey()")
    end = source.index("    local function action(callback)", start)
    hotkeys = hotkeys.replace("-- INSERT_MENU_INPUT", source[start:end])
    hotkeys = hotkeys.replace("-- INSERT_MENU_FALLBACK", source[start:end])
    start = source.index("    function mobile.ShowMenu()")
    end = source.index("    -- Tabs follow your role", start)
    hotkeys = hotkeys.replace("-- INSERT_MENU_RECOVERY", source[start:end])
    if "-- INSERT_" in hotkeys:
        raise RuntimeError("Unexpanded menu keybinding source marker")
    harness.write_text(hotkeys, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    startup = (root / "tests" / "startup_diagnostics.luau").read_text(encoding="utf-8")
    start = source.index("function State.GetStartupDiagnostics()")
    end = source.index("-- Support diagnostics intentionally omit", start)
    startup = startup.replace("-- INSERT_STARTUP_DIAGNOSTICS", source[start:end])
    if "-- INSERT_" in startup:
        raise RuntimeError("Unexpanded startup diagnostics source marker")
    if source.index('State.Startup.Phase="Ready"') < source.index("        createMobileUI({"):
        raise RuntimeError("A ready log cannot precede UI initialization")
    if not source.rstrip().endswith("return State"):
        raise RuntimeError("Main script must report its successful startup to the loader")
    if source.count('mobile.Sliders.GunCameraLockPredictionMs=combat:Slider(') != 1:
        raise RuntimeError("Camera prediction must have exactly one menu slider")
    if source.count('Title="Reset camera and trigger tuning"') != 1:
        raise RuntimeError("Camera/trigger reset action must exist exactly once")
    if source.count('Title="Gun trigger mode"') != 1:
        raise RuntimeError("Gun-trigger firing mode must have exactly one selector")
    if source.count('option(combat,"Show gun trigger FOV"') != 1:
        raise RuntimeError("Gun-trigger overlay must have exactly one menu toggle")
    if source.count('Title="Sheriff hitbox margin (pixels)"') != 1:
        raise RuntimeError("Sheriff virtual hitbox margin must have exactly one menu slider")
    if source.count('"Expanded hitbox"},Value=State.Config.GunTriggerMode') != 1:
        raise RuntimeError("Expanded hitbox must be selectable in the gun-trigger menu")
    if source.count('gunOverlay.Name="MM2GunTriggerFOV"') != 1:
        raise RuntimeError("Passive gun-trigger FOV circle must be constructed exactly once")
    if source.count('if mobile.GunTriggerOverlay then mobile.GunTriggerOverlay:Destroy() end') != 1:
        raise RuntimeError("Gun-trigger overlay must be destroyed on script unload")
    harness.write_text(startup, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    camera_guard = (root / "tests" / "camera_guard.luau").read_text(encoding="utf-8")
    start = source.index("    function State.CheckCameraLock()")
    end = source.index("    function State.StopCameraGuard()", start)
    camera_guard = camera_guard.replace("-- INSERT_CAMERA_GUARD", source[start:end])
    if "-- INSERT_" in camera_guard:
        raise RuntimeError("Unexpanded camera guard source marker")
    harness.write_text(camera_guard, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    sweeps = (root / "tests" / "weapon_sweeps.luau").read_text(encoding="utf-8")
    start = source.index("local function scanWeaponContacts()")
    end = source.index("-- Select one nearby body point for a manual click", start)
    sweeps = sweeps.replace("-- INSERT_SAFE_WEAPON_SWEEPS", source[start:end])
    if "-- INSERT_" in sweeps:
        raise RuntimeError("Unexpanded blade scan source marker")
    harness.write_text(sweeps, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    feedback = (root / "tests" / "gun_feedback.luau").read_text(encoding="utf-8")
    start = source.index("local installAimFeedbackSafety = function(State)")
    end = source.index("installAimFeedbackSafety(State)", start)
    feedback = feedback.replace("-- INSERT_GUN_FEEDBACK", source[start:end])
    if "-- INSERT_" in feedback:
        raise RuntimeError("Unexpanded gun feedback source marker")
    harness.write_text(feedback, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    pending = (root / "tests" / "gun_pending_lifecycle.luau").read_text(encoding="utf-8")
    start = source.index("local function recordUnconfirmedGun(")
    end = source.index("do\n-- Saved settings:", start)
    pending = pending.replace("-- INSERT_GUN_PENDING_LIFECYCLE", source[start:end])
    if "-- INSERT_" in pending:
        raise RuntimeError("Unexpanded pending gun lifecycle source marker")
    harness.write_text(pending, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    transparent_cover = (root / "tests" / "transparent_cover.luau").read_text(encoding="utf-8")
    start = source.index("local function isDirectBodyHit(")
    end = source.index("function State.TestCoverChecks()", start)
    transparent_cover = transparent_cover.replace("-- INSERT_TRANSPARENT_COVER", source[start:end])
    if "-- INSERT_" in transparent_cover:
        raise RuntimeError("Unexpanded transparent cover source marker")
    harness.write_text(transparent_cover, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    style = (root / "tests" / "style_moves.luau").read_text(encoding="utf-8")
    start = source.index("local function styleOpponentRole(")
    end = source.index("do\n-- One-shot style moves:", start)
    style = style.replace("-- INSERT_STYLE_POLICY", source[start:end])
    # No juke/trickshot may override movement speed, even as an instant boost.
    # The separate, user-controlled Speed Boost feature is outside this block.
    start_runtime = source.index("do\n-- One-shot style moves:", end)
    end_runtime = source.index("local function equippedWeapon()", start_runtime)
    style_runtime = source[start_runtime:end_runtime]
    import re
    if re.search(r"\.WalkSpeed\s*=(?!=)", style_runtime):
        raise AssertionError("Style movement must never assign Humanoid.WalkSpeed")
    if "AppliedWalkSpeed" in style_runtime or "PreviousWalkSpeed" in style_runtime:
        raise AssertionError("Old juke speed-boost tracking remains in the style controller")
    if "-- INSERT_STYLE_POLICY" in style:
        raise RuntimeError("Unexpanded style policy source marker")
    harness.write_text(style, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    behavior = (root / "tests" / "behavior_telemetry.luau").read_text(encoding="utf-8")
    begin = source.index("local function behaviorTransitionEvents(")
    finish = source.index("do\n-- Live overhead movement overview", begin)
    behavior = behavior.replace("-- INSERT_BEHAVIOR_POLICY", source[begin:finish])
    # Style state lives inside its own lexical do-block: telemetry must use
    # the public State.StyleMoves reference, not an out-of-scope local.
    telemetry_end = source.index("local function equippedWeapon()", finish)
    import re
    if re.search(r"(?<![\w.])style\.", source[finish:telemetry_end]):
        raise AssertionError("Telemetry references inaccessible local style state")
    if "-- INSERT_" in behavior:
        raise RuntimeError("Unexpanded behavior telemetry source marker")
    harness.write_text(behavior, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    archive = (root / "tests" / "behavior_archive.luau").read_text(encoding="utf-8")
    begin = source.index("function State.FlushBehaviorChunk(")
    finish = source.index("function State.GetBehaviorMapSnapshot(", begin)
    archive = archive.replace("-- INSERT_ARCHIVE_WRITER", source[begin:finish])
    if "-- INSERT_" in archive:
        raise RuntimeError("Unexpanded event archive source marker")
    harness.write_text(archive, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    export = (root / "tests" / "behavior_export.luau").read_text(encoding="utf-8")
    begin = source.index("local function resumeBehaviorExport(job)")
    finish = source.index("local function behaviorText(", begin)
    export = export.replace("-- INSERT_ROUND_EXPORTER", source[begin:finish])
    if "-- INSERT_" in export:
        raise RuntimeError("Unexpanded queued export source marker")
    harness.write_text(export, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    round_test = (root / "tests" / "behavior_round.luau").read_text(encoding="utf-8")
    begin = source.index("local function recordRound(")
    helpers = source.index("local function mapActors(")
    finish = source.index("local function observeScriptState(", begin)
    round_test = round_test.replace("-- INSERT_RECORD_ROUND",
        source[helpers:finish])
    begin_policy = source.index("local function behaviorObserverPhase(")
    end_policy = source.index("local function behaviorEventsForRound(", begin_policy)
    round_test = round_test.replace("-- INSERT_OBSERVER_PHASE",
        source[begin_policy:end_policy])
    if "-- INSERT_" in round_test:
        raise RuntimeError("Unexpanded behavior round test marker")
    harness.write_text(round_test, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    # Prevent a regression where the heartbeat captures the lobby even when
    # the round detector has already returned false.
    record_loop = source.index("connect(RunService.Heartbeat,function()", finish)
    sampler = source.index("samplePlayer(other,now,ownPosition)", record_loop)
    leave = source.index("if not inRound then", record_loop, sampler)
    assert source.index("return", leave, sampler) < sampler

    rl = (root / "tests" / "rl_learning.luau").read_text(encoding="utf-8")
    phase_begin=source.index("function State.IsCombatOrSpectating()")
    phase_end=source.index("\ninstallSettings({",phase_begin)
    rl=rl.replace("-- INSERT_PHASE_GUARD",source[phase_begin:phase_end])
    begin = source.index("local function styleSpaceDuration(")
    finish = source.index("local function styleSpinAngle(", begin)
    rl = rl.replace("-- INSERT_SPACE_DURATION", source[begin:finish])
    begin = source.index("local function importRLRows(")
    finish = source.index("if type(isfile)", begin)
    rl = rl.replace("-- INSERT_IMPORT_RL_ROWS", source[begin:finish])
    begin = source.index("local function styleRLContext(")
    finish = source.index("local learningFile=", begin)
    rl = rl.replace("-- INSERT_RL_POLICY", source[begin:finish])
    begin = source.index("State.LearningStorage={")
    finish = source.index("function State.GetAimLearningSnapshot(", begin)
    rl = rl.replace("-- INSERT_SAVE_POLICY", source[begin:finish])
    begin = source.index("function State.GunPredictionLead(")
    finish = source.index("function State.GunMuzzleFollowsRig(", begin)
    rl = rl.replace("-- INSERT_GUN_LEAD", source[begin:finish])
    begin = source.index("function State.RecordGunResponseLatency(")
    finish = source.index("function State.GunPredictionLead(", begin)
    rl = rl.replace("-- INSERT_GUN_LATENCY", source[begin:finish])
    begin = source.index("function State.GetAimLearningSnapshot(")
    finish = source.index("function State.AimNetworkDelay(", begin)
    rl = rl.replace("-- INSERT_AIM_RECORDER", source[begin:finish])
    if "-- INSERT_" in rl:
        raise RuntimeError("Unexpanded round-learning source marker")
    harness.write_text(rl, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    learning = (root / "tests" / "juke_learning.luau").read_text(encoding="utf-8")
    learning = learning.replace("-- INSERT_STYLE_POLICY", source[start:end])
    begin = source.index("local function styleObserveOpponent(")
    finish = source.index("local function scanStyleThreats(", begin)
    learning = learning.replace("-- INSERT_MOTION_TRACKER", source[begin:finish])
    if "-- INSERT_" in learning:
        raise RuntimeError("Unexpanded motion learning test marker")
    harness.write_text(learning, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    juke_geometry = (root / "tests" / "juke_space.luau").read_text(encoding="utf-8")
    begin = source.index("local function styleLaneClearance(")
    finish = source.index("local function stylePlanEscape(", begin)
    juke_geometry = juke_geometry.replace("-- INSERT_JUKE_LANE", source[begin:finish])
    begin = source.index("local function styleMotionHorizon(")
    finish = source.index("local function styleSpeedFactor(", begin)
    juke_geometry = juke_geometry.replace("-- INSERT_MOTION_HORIZON", source[begin:finish])
    begin = source.index("local function styleLaneRisk(")
    finish = source.index("local function styleSpinAngle(", begin)
    juke_geometry = juke_geometry.replace("-- INSERT_JUKE_SPACE_POLICY", source[begin:finish])
    begin = source.index("local function stylePlanEscape(")
    finish = source.index("function State.PreviewJukeSpace()", begin)
    juke_geometry = juke_geometry.replace("-- INSERT_JUKE_PLANNER", source[begin:finish])
    if "-- INSERT_JUKE_" in juke_geometry:
        raise RuntimeError("Unexpanded juke geometry marker")
    harness.write_text(juke_geometry, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)

    aim_ray = (root / "tests" / "aim_ray.luau").read_text(encoding="utf-8")
    begin = source.index("local function reliableGunPart(")
    finish = source.index("local function hiddenBodyPart(", begin)
    reliable = source[begin:finish]
    begin = source.index("function State.GunReliablePartNames(")
    finish = source.index("local function exposedSolution(", begin)
    aim_ray = aim_ray.replace("-- INSERT_RELIABLE_PART", reliable + source[begin:finish])
    begin = source.index("local function sampleRayHitsBody(")
    finish = source.index("local function gunTimingCoverage(", begin)
    aim_ray = aim_ray.replace("-- INSERT_SAMPLE_RAY", source[begin:finish])
    begin = source.index("local function gunPartAimPriority(")
    finish = source.index("function State.GunAutoPartNames(", begin)
    aim_ray = aim_ray.replace("-- INSERT_AIM_PART_UTILITY", source[begin:finish])
    if "-- INSERT_" in aim_ray:
        raise RuntimeError("Unexpanded aim-ray test source marker")
    harness.write_text(aim_ray, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
