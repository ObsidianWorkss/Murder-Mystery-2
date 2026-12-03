local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
-- INSERT_KEY_GATE
-- INSERT_KEY_CONFIG
local gate=createKeyGate(KeyConfig.Keys)
check(#KeyConfig.Keys>=3,"new key is registered without replacing the existing launch keys")
local seen={}
for index,entry in ipairs(KeyConfig.Keys) do
    check(type(entry.Hash)=="string" and #entry.Hash==64
        and entry.Hash:match("^[0-9a-f]+$")~=nil and not seen[entry.Hash],
        "entry "..index.." has a distinct lowercase SHA-256 hash")
    seen[entry.Hash]=true
    local accepted,matched=gate.CheckHash(entry.Hash,os.time())
    check(accepted and matched==entry.Hash,
        "entry "..index.." is accepted by the actual runtime key gate")
end
check(KeyConfig.Keys[3].Note=="Owner recovery key" and KeyConfig.Keys[3].Expires==nil,
    "new owner recovery key is registered and has no expiration")
local sample="MM2-TEST-FIXTURE-ONLY"
local sampleGate=createKeyGate({{Hash=gate.Hash(sample),Note="test"}})
check(sampleGate.Check("  mm2-test-fixture-only  ",os.time()),
    "key verification normalizes lowercase and surrounding whitespace")
check(not gate.Check("MM2-NOT-REGISTERED",os.time()),
    "an unknown access key is still rejected")
print(passed.." access-key assertions passed")
