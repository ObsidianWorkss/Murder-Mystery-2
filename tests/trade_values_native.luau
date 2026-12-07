-- Live Roblox widget test using a fake trade GUI inside a temporary workspace folder.
-- Does not activate MM2's own trade GUI, fire any remotes, or reload the hub.
local folder=Instance.new("Folder")
folder.Name="MM2TradeValuesSandbox"
folder.Parent=workspace
local mockFeed={updatedAt="2026-12-07T05:00:36+00:00",items={}}
for i=1,105 do
    mockFeed.items[#mockFeed.items+1]={name="TestItem"..i,value=i}
end
mockFeed.items[#mockFeed.items+1]={name="Harvester",value=250}
mockFeed.items[#mockFeed.items+1]={name="Icepiercer",value=160}
local env={MM2TradeValuesCache={Feed=mockFeed,At=os.time()}}
local State={Running=true,Config={TradeValuesEnabled=true}}
local player={FindFirstChild=function(_,name)
    return name=="PlayerGui" and folder or nil
end}
local tradeGui=Instance.new("ScreenGui")
tradeGui.Name="TradeGUI"
tradeGui.Enabled=true
tradeGui.Parent=folder
local container=Instance.new("Frame")
container.Name="Container"
container.Parent=tradeGui
local trade=Instance.new("Frame")
trade.Name="Trade"
trade.Visible=true
trade.Parent=container
local function makeOffer(sideName,name,amount)
    local side=Instance.new("Frame")
    side.Name=sideName
    side.Parent=trade
    local grid=Instance.new("Frame")
    grid.Name="Container"
    grid.Parent=side
    local item=Instance.new("Frame")
    item.Name="NewItem1"
    item.Visible=true
    item.Parent=grid
    local nameFrame=Instance.new("Frame")
    nameFrame.Name="ItemName"
    nameFrame.Parent=item
    local label=Instance.new("TextLabel")
    label.Name="Label"
    label.Text=name
    label.Parent=nameFrame
    local itemContainer=Instance.new("Frame")
    itemContainer.Name="Container"
    itemContainer.Parent=item
    local quantity=Instance.new("TextLabel")
    quantity.Name="Amount"
    quantity.Text=amount
    quantity.Parent=itemContainer
    return label,quantity
end
local yourLabel=makeOffer("YourOffer","Harvester","x2")
local theirLabel,theirQuantity=makeOffer("TheirOffer","Icepiercer","x1")

-- INSERT_TRADE_VALUE_WIDGET

local result={Checks={},Success=false}
local function check(ok,message)
    result.Checks[#result.Checks+1]={Name=message,Passed=not not ok}
    assert(ok,message)
end
local ok,why=xpcall(function()
    local manager=State.TradeValues
    local display=folder:FindFirstChild("MM2TradeValueOverlay")
    check(manager and manager.Prices and manager.PriceCount>100,
        "cached public item feed loads and validates")
    manager.RefreshDisplay()
    check(display and display.Enabled,"active trade opens the standalone valuation panel")
    local text=display.ValuePanel.Offers.Text
    check(text:find("Harvester",1,true) and text:find("250ea=500",1,true)
        and text:find("Icepiercer",1,true) and text:find("160",1,true),
        "both sides show each offered item and its extended value")
    check(text:find("-340",1,true),"known offer difference has the correct sign")
    check(display.ValuePanel.Source.Text:find("BloxUltra",1,true),
        "the source is attributed beside the prices")
    theirLabel.Text="Unlisted Weapon"
    manager.RefreshDisplay()
    check(display.ValuePanel.Offers.Text:find("unknown",1,true)
        and display.ValuePanel.Offers.Text:find("incomplete",1,true),
        "unlisted opponent items never produce a misleading win-loss total")
    theirLabel.Text="Icepiercer"
    theirQuantity.Text="..."
    manager.RefreshDisplay()
    check(display.ValuePanel.Offers.Text:find("x?",1,true),
        "unresolved item quantity is marked unknown")
    theirQuantity.Text="x1"
    local fetchedAt=manager.PriceFetchedAt
    manager.PriceFetchedAt=os.time()-8000
    manager.RefreshDisplay()
    check(display.ValuePanel.Offers.Text:find("incomplete",1,true)
        and display.ValuePanel.Source.Text:find("Stale",1,true),
        "expired cached prices cannot produce a confident trade difference")
    manager.PriceFetchedAt=fetchedAt
    local theirGrid=trade.TheirOffer.Container
    theirGrid.Parent=nil
    manager.RefreshDisplay()
    check(not display.Enabled and manager.Offered==nil,
        "missing trade grids hide totals rather than treating the offer as empty")
    theirGrid.Parent=trade.TheirOffer
    State.Config.TradeValuesEnabled=false
    manager.RefreshDisplay()
    check(not display.Enabled,"saved toggle can hide the trade overlay immediately")
    State.Config.TradeValuesEnabled=true
    tradeGui.Enabled=false
    manager.RefreshDisplay()
    check(not display.Enabled,"overlay stays hidden when no trade is open")
end,debug.traceback)
if State.TradeValues and State.TradeValues.Destroy then State.TradeValues.Destroy() end
result.ManagerRemoved=State.TradeValues==nil
State.Running=false
folder:Destroy()
result.Success=ok
result.Error=ok and nil or tostring(why)
result.Cleaned=workspace:FindFirstChild("MM2TradeValuesSandbox")==nil
getgenv().MM2TradeValuesNativeTest=result
print("[MM2 trade values native]",result.Success,#result.Checks,result.Cleaned)
