--!nocheck
-- The menu's player lists: a join or a leave must never stop the picture. Runs the shipped library and list code.
local checks=0
local function check(value,message) checks+=1; assert(value,message) end
local fontWrites=0
local Font={new=function(name,weight,style) return {Name=name,Weight=weight,Style=style} end}
local function label(parent)
    local object={Children={},Parent=parent,Face={Weight="Medium",Style="Normal"}}
    object.GetDescendants=function() return object.Children end
    return setmetatable(object,{__index=function(_,key) if key=="FontFace" then return object.Face end end,
        __newindex=function(self,key,value) if key=="FontFace" then fontWrites+=1; rawset(self,"Face",value) else rawset(self,key,value) end end})
end

local r={Font="rbxassetid://1",FontObjects={},Objects={}}
do
-- INSERT_FONTS
end
local all={}
for i=1,4000 do local one=label(); all[i]=one; r.AddFontObject(one) end
check(fontWrites==4000,"a new label sets one font, not the font of every label before it: "..fontWrites)
check(all[1].FontFace.Name=="rbxassetid://1" and all[1].FontFace.Weight=="Medium","the new label has the menu font and keeps its weight")
fontWrites=0; r.UpdateFont("rbxassetid://2")
check(fontWrites==4000 and all[4000].FontFace.Name=="rbxassetid://2" and r.Font=="rbxassetid://2","another font still reaches every label")
local row=label(); row.Children={all[1],all[2]}
r.Objects[row],r.Objects[all[1]],r.Objects[all[3]]={},{},{}
r.Forget(row); fontWrites=0; r.UpdateFont("rbxassetid://1")
check(fontWrites==3998,"a deleted row's labels are forgotten: "..fontWrites)
check(r.Objects[row]==nil and r.Objects[all[1]]==nil and r.Objects[all[3]]~=nil,"their colours are forgotten too, the others stay")

-- The rows of an old list are forgotten before they are destroyed.
do
    local forgotten,destroyed={},{}
    local function child(kind) local c={IsA=function(_,name) return name==kind end}; c.Destroy=function() check(forgotten[c],"forgotten before it is destroyed"); destroyed[c]=true end; return c end
    local a,b,layout=child("ImageLabel"),child("ImageLabel"),child("UIListLayout")
    local ak={Forget=function(c) forgotten[c]=true end}
    local ap={UIElements={Menu={Frame={ScrollingFrame={GetChildren=function() return {a,layout,b} end}}}}}
-- INSERT_CLEAR
    check(destroyed[a] and destroyed[b] and not destroyed[layout],"old rows go, the layout stays")
end

-- The four lists of the menu with players who come and go.
local function run(open)
    local events={}
    local function signal(name) return {Connect=function(_,f) events[name]=events[name] or {}; table.insert(events[name],f) end} end
    local function fire(name) for _,f in events[name] do f() end end
    local task={defer=function(f) f() end}
    local players={}
    local function join(id,role) table.insert(players,{UserId=id,Name="n"..id,DisplayName="d"..id,Role=role or "Innocent"}) end
    for i=1,8 do join(i) end
    local rebuilt,picked,rosterSeen=0,nil,0
    local State={Running=true,ExclusionsRevision=1,GetFlingPlayers=function() rosterSeen+=1; return players end,GetPlayerExclusions=function() return {{UserId=99,Name="x",DisplayName="x",Permanent=true}} end,
        SetSelectedPlayer=function(id) picked=id end,Fling={Status=""}}
    local mobile={MenuOpen=open,Lists={}}
    local C={Players={PlayerAdded=signal("add"),PlayerRemoving=signal("remove")}}
    local function connect(sig,f) sig:Connect(f) end
    local made={}
    local function tab() return {Paragraph=function() return {} end,Button=function() end,Dropdown=function(_,o)
        local d={Values=o.Values,Value=o.Value,Callback=o.Callback}
        d.Refresh=function(self,values) rebuilt+=1; self.Values=values end
        d.Select=function(self,value) self.Value=value; self:Refresh(self.Values) end
        table.insert(made,d); return d
    end} end
    local playersTab,flingTab,exclusionsTab=tab(),tab(),tab()

-- INSERT_FILL
    do
-- INSERT_ROSTER
-- INSERT_ROSTER_CHANGED
    end
-- INSERT_EXCLUSIONS
    check(#made==4 and rebuilt==0,"four lists, filled once when they are made")
    return {Fire=fire,Join=join,Players=players,Made=made,Mobile=mobile,State=State,Rebuilt=function() local n=rebuilt; rebuilt=0; return n end,Picked=function() return picked end}
end
local menu=run(false)
for i=20,60 do menu.Join(i); menu.Fire("add") end
for i=1,20 do table.remove(menu.Players); menu.Fire("remove") end
check(menu.Rebuilt()==0,"with the menu closed nobody who joins or leaves costs a list")
check(menu.Mobile.ListsStale,"the menu knows its lists are old")
menu.Mobile.MenuOpen=true; menu.Mobile.FillLists()
check(menu.Rebuilt()==3 and not menu.Mobile.ListsStale,"opening the menu fills the three lists that changed, once each")
check(#menu.Made[1].Values==#menu.Players and #menu.Made[2].Values==#menu.Players and #menu.Made[3].Values==#menu.Players,"and they show everyone who is there")
menu.Mobile.FillLists(); check(menu.Rebuilt()==0,"opening it again with the same players builds nothing")
menu.Join(77); menu.Fire("add"); check(menu.Rebuilt()==3,"with the menu open a join builds each list once, not twice")
local chosen=menu.Made[1].Values[3]
menu.Made[1].Callback(chosen); check(menu.Picked()==3 and menu.Made[2].Value==chosen,"a choice reaches both lists")
menu.Rebuilt(); menu.Join(78); menu.Fire("add"); check(menu.Made[1].Value==chosen and menu.Picked()==3,"the choice survives a join")
menu.Players[3].Role="Murderer"; menu.Fire("add"); check(menu.Picked()==3 and menu.Made[1].Value:find("Murderer"),"the choice follows the player's new role")
menu.Mobile.MenuOpen=false; table.remove(menu.Players,3); menu.Fire("remove")
check(menu.Picked()==nil,"a chosen player who leaves is dropped at once, menu open or not")
menu.Mobile.MenuOpen=true; menu.Mobile.FillLists(); check(menu.Made[1].Value==nil and #menu.Made[1].Values==#menu.Players,"and is gone from the list")
print(("menu lists: %d checks passed"):format(checks))
