-- Missing assisted solution must be classified as native manual cursor input.
local State={Stats={SkippedKnifeThrows=0}}
local originFrame={Position={}}
local targetFrame={}
local targetName="ProvisionalTarget"
local solution=nil
local manual=false
local manualLift=false
local strict=false
local requireAssistedHandle=false
local cursorReads=0
local cancelled=nil
local function knifeCursorFrame()
    cursorReads+=1
    return {Id="NativeCursor"},true
end
local function cancel(reason) cancelled=reason end
local function initialClassification()
    -- INSERT_KNIFE_INITIAL_CURSOR_CLASSIFICATION
    return true
end
local function retryClassification()
    -- INSERT_KNIFE_RETRY_CURSOR_CLASSIFICATION
    return true
end
local passed=0
local function check(ok,description)
    assert(ok,description)
    passed+=1
    print("PASS: "..description)
end
initialClassification()
check(manual==true and solution==nil and targetName==nil
    and cursorReads==1 and targetFrame.Id=="NativeCursor",
    "an aimPoint cursor CFrame without a solved target becomes manual input")
initialClassification()
check(cursorReads==1,"already-classified cursor fallback is not queried twice")
manual=false;solution={BodyPoint={}};targetFrame={Id="Assisted"};targetName="Opponent"
initialClassification()
check(manual==false and targetFrame.Id=="Assisted" and targetName=="Opponent",
    "a solved assisted target stays assisted")
manual=false;solution=nil;targetFrame={Id="RawCursor"};targetName="OldName"
retryClassification()
check(manual==true and targetName==nil and cursorReads==2
    and targetFrame.Id=="NativeCursor",
    "moving-handle retry with cursor-only result cannot masquerade as assisted aim")
manual=false;solution=nil;targetFrame={Id="RawCursor"};requireAssistedHandle=true
check(retryClassification()==nil and cancelled and cancelled:find("no safe",1,true),
    "target-locked M fallback cannot silently release an unassisted cursor shot")
print(("Knife manual cursor classification passed: %d"):format(passed))
