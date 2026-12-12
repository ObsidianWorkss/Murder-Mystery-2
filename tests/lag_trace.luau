local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
local now=0
local os={clock=function() return now end}
local State={Performance={},Connections={}}
local function signal()
    return {Connect=function(self,callback)
        self.Callback=callback
        return {Connected=true}
    end}
end
local RunService={Heartbeat=signal(),RenderStepped=signal(),
    Stepped=signal(),PreSimulation=signal()}
-- INSERT_FRAME_MONITOR
local calls=0
connect(RunService.Heartbeat,function()
    calls+=1
    now+=.012
end)
local handler=RunService.Heartbeat.Callback
handler(1/60)
check(calls==1 and State.GetLagTrace().Top[1]==nil,
    "disabled tracing executes frame callbacks without allocating timing entries")
State.StartLagTrace(2)
handler(1/60)
local report=State.GetLagTrace()
check(report.Active and #report.Top==1 and report.Top[1].Calls==1
    and report.Top[1].Slow==1 and report.Top[1].MaxMs>=11,
    "trace measures costly connected heartbeat callbacks and identifies their source")
now+=3
handler(1/60)
check(calls==3 and State.GetLagTrace().Top[1].Calls==1,
    "trace expires automatically and callback continues normally")
print(("%d lag trace assertions passed"):format(passed))
