local _, S = ...
local W,H=850,576
local window, content, scroll, tabs, heading, summary, status, clear, rows, headerButtons
local goldValue, materialValue, wealthValue
local searchBox, searchLabel, searchReset, lastData
local mode, filterChar, filterCategory = "items", nil, nil
local sortKey, descending = "value", true
local function label(parent,x,y,w,h,template,align)
    local t=parent:CreateFontString(nil,"OVERLAY",template or "GameFontHighlight")
    t:SetPoint("TOPLEFT",x,y); t:SetSize(w,h); t:SetJustifyH(align or "LEFT"); t:SetWordWrap(false)
    return t
end
local function button(parent,text,x,y,w,h,fn)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(w,h); b:SetPoint("TOPLEFT",x,y); b:SetText(text); b:SetScript("OnClick",fn)
    return b
end
local function background(parent,r,g,b,a)
    local t=parent:CreateTexture(nil,"BACKGROUND"); t:SetAllPoints(); t:SetColorTexture(r,g,b,a or 1)
    return t
end
local function cols()
    if mode=="items" then
        return {{"name","Material",224},{"qty","Anzahl",55},{"price","Stückpreis",105},{"bagsValue","Tasche",108},{"bankValue","Bank",108},{"value","Gesamtwert",116},{"age","Preisalter",78}}
    elseif mode=="categories" then
        return {{"name","Kategorie",224},{"kinds","Artikel",55},{"qty","Anzahl",105},{"bagsValue","Tasche",108},{"bankValue","Bank",108},{"value","Gesamtwert",116},{"unknown","Ohne Preis",78}}
    else
        return {{"name","Charakter",144},{"bagsValue","Tasche",108},{"bankValue","Bank",108},{"value","Materialwert",116},{"gold","Bargold",110},{"wealth","Vermögen",130},{"bankAt","Bankstand",78}}
    end
end
local function format(r,k)
    if k=="price" or k=="value" or k=="bagsValue" or k=="bankValue" then
        if k~="price" and r.unknown==r.qty and r.qty>0 then return "—" end
        return S.Money(r[k])
    elseif k=="gold" or k=="wealth" then return S.Money(r[k])
    elseif k=="age" then return r.age and (r.age.." T.") or "—"
    elseif k=="bankAt" then return r.bankAt and date("%d.%m.%y",r.bankAt) or "Nie"
    elseif k=="name" then return r.name
    else return tostring(r[k] or 0) end
end
local function fold(text)
    text = tostring(text or ""):lower()
    text = text:gsub("Ä","ä"):gsub("Ö","ö"):gsub("Ü","ü"):gsub("ẞ","ß")
    return text
end
local Refresh
local function changeMode(newMode)
    mode=newMode; sortKey=newMode=="chars" and "wealth" or "value"; descending=true
    scroll:SetVerticalScroll(0); Refresh()
end
local function makeRow(i)
    local b=CreateFrame("Button",nil,content)
    b:SetPoint("TOPLEFT",0,-(i-1)*23); b:SetSize(798,23)
    background(b,.13,.16,.20,i%2==0 and .85 or .45)
    local hi=b:CreateTexture(nil,"HIGHLIGHT"); hi:SetAllPoints(); hi:SetColorTexture(.8,.72,.35,.15)
    b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetSize(18,18); b.icon:SetPoint("LEFT",5,0)
    b.cells={}
    for j=1,7 do b.cells[j]=label(b,0,0,1,23,"GameFontHighlightSmall") end
    b:SetScript("OnClick",function(self)
        local entry=self.entry
        if not entry then return end
        if mode=="categories" then filterCategory=entry.name; changeMode("items")
        elseif mode=="chars" then filterChar=entry.name; changeMode("items") end
    end)
    b:SetScript("OnEnter",function(self)
        local r=self.entry
        if not r then return end
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        if mode=="items" then
            if r.link then GameTooltip:SetHyperlink(r.link) else GameTooltip:SetText(r.name) end
            GameTooltip:AddLine(" ")
            GameTooltip:AddDoubleLine("Gesamtwert",S.Money(r.value))
            for _, owner in ipairs(r.owners or {}) do
                GameTooltip:AddDoubleLine(owner.name,string.format("T: %d / B: %d",owner.bags,owner.bank),1,1,1,.8,.8,.8)
            end
            if not r.price then GameTooltip:AddLine("Kein Auctionator-Preis vorhanden.",1,.65,.3) end
        else
            GameTooltip:SetText(r.name)
            GameTooltip:AddDoubleLine("Gesamtwert",S.Money(r.value))
            GameTooltip:AddDoubleLine("Stück ohne Preis",tostring(r.unknown))
            if mode=="chars" then
                GameTooltip:AddDoubleLine("Bargold",S.Money(r.gold))
                GameTooltip:AddDoubleLine("Erfasstes Vermögen",S.Money(r.wealth))
                if r.gold==nil then GameTooltip:AddLine("Bargold nicht erfasst.",1,.65,.3) end
            end
            GameTooltip:AddLine("Klicken zum Filtern",.7,.85,1)
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    rows[i]=b; return b
end
Refresh=function(reuseData)
    if not window or not window:IsShown() then return end
    local data
    if reuseData and lastData then data=lastData
    else data=S.Build(filterChar,filterCategory); lastData=data end
    local list=mode=="items" and data.items or mode=="categories" and data.categories or data.chars
    local query = mode=="items" and fold(searchBox:GetText()):match("^%s*(.-)%s*$") or ""
    local shownSum, shownQty = data.sum.value, data.sum.qty
    if query ~= "" then
        local filtered = {}
        shownSum, shownQty = 0, 0
        for _, item in ipairs(list) do
            if fold(item.name):find(query,1,true) or tostring(item.id)==query then
                filtered[#filtered+1]=item
                shownSum=shownSum+item.value
                shownQty=shownQty+item.qty
            end
        end
        list=filtered
    end
    searchBox:SetShown(mode=="items"); searchLabel:SetShown(mode=="items"); searchReset:SetShown(mode=="items")
    if mode~="items" then searchBox:ClearFocus() end
    searchReset:SetEnabled(query~="")
    local columns=cols()
    table.sort(list,function(a,b)
        local x,y=a[sortKey],b[sortKey]
        if x==nil then return false elseif y==nil then return true end
        if x==y then return a.name<b.name end
        if descending then return x>y else return x<y end
    end)
    heading:SetText(filterChar or "Alle erreichbaren Charaktere")
    if filterCategory then heading:SetText((filterChar or "Alle Charaktere").." / "..filterCategory) end
    goldValue:SetText(S.Money(not data.error and data.gold or nil))
    materialValue:SetText(S.Money(not data.error and data.materialValue or nil))
    wealthValue:SetText(S.Money(not data.error and data.wealth or nil))
    if query~="" then
        summary:SetText(#list.." Treffer / "..shownQty.." Stk.  |  "..S.Money(shownSum))
    else
        summary:SetText((filterCategory and "Kategorie" or "Materialbestand")..": "..S.Money(data.sum.value).."  |  "..data.sum.kinds.." Artikel / "..data.sum.qty.." Stk.")
    end
    status:SetText(data.error or string.format("%d Stück ohne Preis · %d Bankstände unbekannt · %d Goldstände unbekannt · %d Artikel laden",data.materialUnknown,data.missingBank,data.missingGold,data.pending))
    clear:SetEnabled(filterChar~=nil or filterCategory~=nil or query~="")
    for k,b in pairs(tabs) do b:SetEnabled(k~=mode) end
    local x=0
    for j,c in ipairs(columns) do
        local hb=headerButtons[j]
        hb:ClearAllPoints(); hb:SetPoint("TOPLEFT",window,"TOPLEFT",18+x,-204)
        hb:SetSize(c[3],22); hb:SetText(c[2]..(sortKey==c[1] and (descending and " v" or " ^") or ""))
        hb.key=c[1]; x=x+c[3]
    end
    for i,r in ipairs(list) do
        local row=rows[i] or makeRow(i); row.entry=r; row:Show()
        row.icon:SetTexture(mode=="items" and (r.icon or 134400) or nil)
        row.icon:SetShown(mode=="items")
        local offset=0
        for j,c in ipairs(columns) do
            local cell=row.cells[j]
            local pad=j==1 and (mode=="items" and 28 or 6) or 3
            cell:ClearAllPoints(); cell:SetPoint("TOPLEFT",offset+pad,0)
            cell:SetSize(c[3]-pad-3,23); cell:SetJustifyH(j==1 and "LEFT" or "RIGHT")
            cell:SetText(format(r,c[1])); offset=offset+c[3]
        end
    end
    for i=#list+1,#rows do rows[i]:Hide(); rows[i].entry=nil end
    content:SetHeight(math.max(1,#list*23))
    if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
    scroll:SetVerticalScroll(math.min(scroll:GetVerticalScroll(),math.max(0,#list*23-scroll:GetHeight())))
end
local function build()
    window=CreateFrame("Frame","ForeverStockWindow",UIParent,"BackdropTemplate")
    window:SetSize(W,H); window:SetPoint("CENTER"); window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true); window:SetMovable(true); window:EnableMouse(true)
    window:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14,insets={left=3,right=3,top=3,bottom=3}})
    window:SetBackdropColor(.045,.065,.09,.98); window:SetBackdropBorderColor(.65,.53,.27,1)
    local drag=CreateFrame("Frame",nil,window); drag:SetPoint("TOPLEFT",10,-5); drag:SetSize(W-60,40)
    drag:EnableMouse(true); drag:RegisterForDrag("LeftButton"); drag:SetScript("OnDragStart",function() window:StartMoving() end); drag:SetScript("OnDragStop",function() window:StopMovingOrSizing() end)
    local title=label(window,20,-12,650,28,"GameFontNormalLarge"); title:SetText("Forever Stock")
    local close=CreateFrame("Button",nil,window,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT",-4,-4); close:SetScript("OnClick",function() window:Hide() end)
    tabs={}
    tabs.items=button(window,"Materialien",18,-49,125,24,function() changeMode("items") end)
    tabs.categories=button(window,"Kategorien",149,-49,125,24,function() changeMode("categories") end)
    tabs.chars=button(window,"Charaktere",280,-49,125,24,function() filterCategory=nil; changeMode("chars") end)
    button(window,"Aktualisieren",W-148,-49,130,24,function() Refresh() end)
    clear=button(window,"Filter löschen",W-280,-49,125,24,function() filterChar=nil; filterCategory=nil; searchBox:SetText(""); searchBox:ClearFocus(); changeMode("items") end)
    heading=label(window,20,-79,W-40,20,"GameFontHighlight")
    local labels={"Bargold","Materialwert (geschätzt)","Erfasstes Gesamtvermögen"}
    local values={}
    for i=1,3 do
        local x=20+(i-1)*272
        local box=CreateFrame("Frame",nil,window); box:SetPoint("TOPLEFT",x,-105); box:SetSize(258,54)
        background(box,.12,.15,.19,.95)
        local title=label(box,10,-3,238,18,"GameFontHighlightSmall"); title:SetText(labels[i])
        values[i]=label(box,10,-20,238,29,"GameFontNormalLarge")
    end
    goldValue,materialValue,wealthValue=values[1],values[2],values[3]
    summary=label(window,20,-165,467,27,"GameFontHighlight")
    searchLabel=label(window,490,-165,59,27,"GameFontNormal"); searchLabel:SetText("Suche:")
    searchBox=CreateFrame("EditBox",nil,window,"InputBoxTemplate")
    searchBox:SetSize(213,24); searchBox:SetPoint("TOPLEFT",552,-167)
    searchBox:SetAutoFocus(false); searchBox:SetMaxLetters(80)
    searchBox:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
    searchBox:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    searchReset=button(window,"X",775,-167,38,24,function() searchBox:SetText(""); searchBox:ClearFocus() end)
    searchBox:SetScript("OnTextChanged",function()
        if mode=="items" and scroll then scroll:SetVerticalScroll(0); Refresh(true) end
    end)
    headerButtons={}; rows={}
    for j=1,7 do
        headerButtons[j]=button(window,"",18,-204,40,22,function(self)
            if sortKey==self.key then descending=not descending else sortKey=self.key; descending=sortKey~="name" end
            Refresh()
        end)
    end
    scroll=CreateFrame("ScrollFrame",nil,window,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",18,-230); scroll:SetPoint("BOTTOMRIGHT",-33,48)
    content=CreateFrame("Frame",nil,scroll); content:SetSize(798,1); scroll:SetScrollChild(content)
    status=label(window,20,-H+40,W-40,18,"GameFontHighlightSmall"); status:SetTextColor(.85,.75,.49)
    local footer=label(window,20,-H+20,W-40,16,"GameFontDisableSmall")
    footer:SetText("Quelle: Auctionator · letzter Scanpreis · Bruttowert, kein garantierter Verkaufserlös")
    table.insert(UISpecialFrames,"ForeverStockWindow")
    window:SetScript("OnShow",function() Refresh() end)
    window:Hide()
end
local elapsed,lastVersion=0,nil
local update=CreateFrame("Frame")
update:SetScript("OnUpdate",function(_,dt)
    if not window or not window:IsShown() then return end
    elapsed=elapsed+dt
    if elapsed<2 then return end
    elapsed=0
    local v=AltsForever and AltsForever.DataVersion and AltsForever.DataVersion()
    if v~=lastVersion then lastVersion=v; Refresh() end
end)
update:RegisterEvent("GET_ITEM_INFO_RECEIVED")
update:RegisterEvent("PLAYER_MONEY")
update:SetScript("OnEvent",function()
    if window and window:IsShown() and not S.waiting then
        S.waiting=true; C_Timer.After(.4,function() S.waiting=false; Refresh() end)
    end
end)
SLASH_FOREVERSTOCK1="/foreverstock"
SLASH_FOREVERSTOCK2="/fs"
SlashCmdList.FOREVERSTOCK=function()
    if not window then build() end
    if window:IsShown() then window:Hide() else window:Show() end
end
