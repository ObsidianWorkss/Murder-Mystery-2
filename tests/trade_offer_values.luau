-- Verify two-sided trade valuation without invoking MM2 trade remotes.
local passed=0
local function check(value,message)
    assert(value,message)
    passed+=1
    print("PASS: "..message)
end
local function instance(class,name,visible,text)
    local obj={ClassName=class,Name=name,Visible=visible~=false,Text=text or "",Children={}}
    function obj:IsA(kind) return self.ClassName==kind end
    function obj:GetChildren() return self.Children end
    function obj:FindFirstChild(target)
        for _,child in ipairs(self.Children) do
            if child.Name==target then return child end
        end
    end
    function obj:Add(child)
        table.insert(self.Children,child)
        return child
    end
    return obj
end
local function slot(label,amount,visible,slotName)
    local item=instance("Frame",slotName or "NewItem1",visible)
    item:Add(instance("Frame","ItemName")):Add(instance("TextLabel","Label",true,label))
    item:Add(instance("Frame","Container")):Add(instance("TextLabel","Amount",true,amount))
    return item
end
local function offer(children)
    local side=instance("Frame","YourOffer")
    local grid=side:Add(instance("Frame","Container"))
    for _,item in ipairs(children) do grid:Add(item) end
    return side
end

-- INSERT_TRADE_VALUE_HELPERS

local source={updatedAt="2026-12-07T05:00:36+00:00",items={}}
for i=1,105 do
    source.items[#source.items+1]={name="Filler"..i,value=i,category="Rare"}
end
source.items[#source.items+1]={name="Harvester",value=250}
source.items[#source.items+1]={name="Icepiercer",value=160}
source.items[#source.items+1]={name="Broken Gun",value=6}
source.items[#source.items+1]={name="Broken-Gun",value=12}
source.items[#source.items+1]={name="Gold Gingerscythe",value=500000000}
local prices,count,stamp=tradeValueIndex(source)
check(type(prices)=="table" and count>=105,"valid feed constructs an item-name index")
check(prices[tradeValueKey("HARVESTER")]==250,"item matching ignores capitalization")
check(prices[tradeValueKey("Ice-Piercer")]==160,"item matching ignores punctuation")
check(prices[tradeValueKey("Broken Gun")]==nil,
    "ambiguous duplicate names are not assigned the wrong value")
check(prices[tradeValueKey("Gold Gingerscythe")]==nil,
    "award-only extreme values are not presented as liquid trade points")
check(stamp=="2026-12-07","feed source date is preserved for display")
check(tradeValueIndex({items={{name="No Data",value=3}}})==nil,
    "tiny or invalid value feeds are rejected")

local ours=offer({
    slot("Harvester","x2",true,"NewItem1"),
    slot("Icepiercer","",true,"NewItem2"),
    slot("Harvester","1",false,"NewItem3"),
    slot("Unlisted Sword","x1",true,"NewItem4"),
    slot("", "", true,"NewItem"),
})
local theirs=offer({
    slot("Icepiercer","x2",true,"NewItem1"),
    slot("Icepiercer","x2",true,"NewItem2"),
    slot("Unknown Cannon","...",true,"NewItem3"),
})
local oursItems=tradeOfferItems(ours)
local theirsItems=tradeOfferItems(theirs)
check(#oursItems==3,"only visible offered item slots are included")
check(oursItems[1].Name=="Harvester" and oursItems[2].Name=="Icepiercer",
    "offered items are sorted predictably by name")
check(#theirsItems==3 and theirsItems[3].Quantity==nil,
    "unresolved quantity placeholders remain unknown")
local a=tradeOfferSummary(oursItems,prices)
local b=tradeOfferSummary(theirsItems,prices)
check(a.Total==660 and a.Unknown==1,
    "your total includes quantities but excludes unpriced items")
check(b.Total==640 and b.Unknown==1,
    "other player's duplicate items are counted as separate offer slots")
check(a.Unknown>0 or b.Unknown>0,
    "incomplete trade totals must not be presented as guaranteed wins or losses")
local exact=tradeOfferSummary(tradeOfferItems(offer({
    slot("Harvester","x3",true,"NewItem1")
})),prices)
check(exact.Total==750 and exact.Unknown==0,
    "fully priced offers produce an exact known subtotal")
local unavailable=tradeOfferSummary(oursItems,nil)
check(unavailable.Total==0 and unavailable.Unknown==3,
    "network outages never silently value all items at zero")
check(tradeValueNumber(1234567)=="1,234,567"
    and tradeValueNumber(12.5)=="12.5",
    "large and fractional trade points are formatted correctly")
check(tradeValueKey(nil)==nil and tradeValueKey("...")==nil,
    "empty or non-item text does not create an item key")
check(inventoryValueLabelText("Harvester",prices,true)=="Value 250",
    "inventory item badge displays a known value")
check(inventoryValueLabelText("Icepiercer",prices,false)=="~Value 160",
    "stale inventory item prices are marked approximate")
check(inventoryValueLabelText("Unlisted",prices,true)=="Value ?"
    and inventoryValueLabelText("Harvester",nil,true)=="Value ?",
    "unknown and unavailable inventory prices are never silently zero")
local malformed=tradeOfferItems(offer({
    slot("Harvester","-2",true,"NewItem1"),
    slot("Harvester","1.5",true,"NewItem2"),
    slot("Harvester","x3",true,"NewItem3"),
    slot("Harvester","x9",true,"NewItem3"),
    slot("","",true,"NewItem4"),
}))
check(#malformed==4 and malformed[1].Name=="Harvester",
    "unresolved named offer slots are retained without double-counting an index")
local invalidCounts=0
for _,entry in ipairs(malformed) do if entry.Quantity==nil then invalidCounts+=1 end end
check(invalidCounts==2,"negative and fractional quantities are not silently rounded")
local malformedTotals=tradeOfferSummary(malformed,prices)
check(malformedTotals.Total==750 and malformedTotals.Unknown==3,
    "unresolved items and quantities make the total explicitly incomplete")
check(tradeOfferItems(instance("Frame","YourOffer"))==nil,
    "missing offer grids are not interpreted as empty offers")

print(("Trade value tests passed: %d"):format(passed))
