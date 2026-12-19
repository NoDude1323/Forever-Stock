local ADDON, S = ...
local function valid(n) return type(n) == "number" and n > 0 end
local function getPrice(id)
    local api = Auctionator and Auctionator.API and Auctionator.API.v1
    if not api or not api.GetAuctionPriceByItemID then return nil end
    local ok, value = pcall(api.GetAuctionPriceByItemID, ADDON, id)
    if ok and valid(value) then return value end
end
local function getAge(id)
    local api = Auctionator and Auctionator.API and Auctionator.API.v1
    if not api or not api.GetAuctionAgeByItemID then return nil end
    local ok, value = pcall(api.GetAuctionAgeByItemID, ADDON, id)
    if ok and type(value) == "number" and value >= 0 then return value end
end
local function describe(id)
    local name, link, _, _, _, _, _, _, _, icon, _, class, sub, bind = C_Item.GetItemInfo(id)
    if not class then
        local _, _, _, _, instantIcon, instantClass, instantSub = C_Item.GetItemInfoInstant(id)
        icon, class, sub = icon or instantIcon, instantClass, instantSub
    end
    local category
    if class == 7 then
        category = C_Item.GetItemSubClassInfo and C_Item.GetItemSubClassInfo(class, sub or 0)
        if not category or category == "" then category = "Handwerkswaren" end
    elseif class == 3 then category = "Edelsteine"
    elseif class == 0 and sub == 5 then category = "Essen & Trinken"
    elseif class == nil then category = "Unbekannte Gegenstände"
    else return nil end
    if bind == 1 or bind == 4 then return nil end
    return {id=id, name=name or ("Item #" .. id), link=link, icon=icon, category=category,
        pending=not name, qty=0, bags=0, bank=0, value=0, bagsValue=0, bankValue=0, unknown=0, kinds=1}
end
local function total(name)
    return {name=name, qty=0, bags=0, bank=0, value=0, bagsValue=0, bankValue=0, unknown=0, kinds=0}
end
local function add(t, bags, bank, price)
    local qty = bags + bank
    t.qty = t.qty + qty
    t.bags = t.bags + bags
    t.bank = t.bank + bank
    t.value = t.value + qty * (price or 0)
    t.bagsValue = t.bagsValue + bags * (price or 0)
    t.bankValue = t.bankValue + bank * (price or 0)
    if not price then t.unknown = t.unknown + qty end
end
function S.Money(n)
    if n == nil then return "—" end
    n = math.floor(n)
    local g, s, c = math.floor(n / 10000), math.floor(n / 100) % 100, n % 100
    return string.format("|cffffd36b%dg|r |cffc3c6ce%02ds|r |cffcb9671%02dk|r", g, s, c)
end
function S.Build(filterChar, filterCategory)
    local result = {items={}, categories={}, chars={}, sum=total("Gesamt"), error=nil, missingBank=0, pending=0, gold=0, missingGold=0, materialValue=0, materialUnknown=0, wealth=0}
    local api, db = AltsForever, AltsForeverDB
    if not api or not api.Characters or not api.CountOn or not db or db.v ~= 2 or type(db.chars) ~= "table" then
        result.error = "Alts Forever: kompatible Bestandsdaten noch nicht verfügbar."
        return result
    end
    local chars = api.Characters()
    if not chars then result.error = "Bestandsdaten laden noch."; return result end
    local prices, metadata, items, categories = {}, {}, {}, {}
    for _, character in ipairs(chars) do
        local raw = db.chars[character.name]
        if character.reach and type(raw) == "table" and (character.you or not (db.hiddenChars and db.hiddenChars[character.name])) then
            local ct = total(character.name)
            ct.bankAt = raw.bankAt
            local selected = not filterChar or filterChar == character.name
            local gold = raw.money
            if character.you and GetMoney then
                local live = GetMoney()
                if not (issecretvalue and issecretvalue(live)) and type(live) == "number" and live >= 0 then gold = live end
            end
            if type(gold) == "number" and gold >= 0 then ct.gold = gold end
            if selected then
                if ct.gold == nil then result.missingGold = result.missingGold + 1
                else result.gold = result.gold + ct.gold end
            end
            if not ct.bankAt and (not filterChar or filterChar == character.name) then result.missingBank = result.missingBank + 1 end
            local ids = {}
            -- API v2 has lookup by item ID, but no way to enumerate IDs. Read keys only.
            for _, place in ipairs({"bags","bank"}) do
                if type(raw[place]) == "table" then
                    for id, count in pairs(raw[place]) do
                        if type(id) == "number" and valid(count) then ids[id] = true end
                    end
                end
            end
            for id in pairs(ids) do
                if metadata[id] == nil then metadata[id] = describe(id) or false end
                local meta = metadata[id]
                if meta then
                    local count = api.CountOn(character.name, id)
                    local bags = count and count.bags or 0
                    local bank = count and count.bank or 0
                    if bags + bank > 0 then
                        if prices[id] == nil then prices[id] = getPrice(id) or false end
                        local price = prices[id] or nil
                        add(ct,bags,bank,price); ct.kinds=ct.kinds+1
                        if selected then
                            result.materialValue = result.materialValue + (bags + bank) * (price or 0)
                            if not price then result.materialUnknown = result.materialUnknown + bags + bank end
                        end
                        if selected and (not filterCategory or meta.category == filterCategory) then
                            local item=items[id]
                            if not item then
                                item=meta; item.price=price; item.age=price and getAge(id)
                                item.owners={}; items[id]=item
                                result.items[#result.items+1]=item
                                result.sum.kinds=result.sum.kinds+1
                                if meta.pending then result.pending=result.pending+1 end
                            end
                            add(item,bags,bank,price)
                            item.owners[#item.owners+1]={name=character.name,bags=bags,bank=bank}
                            add(result.sum,bags,bank,price)
                            local cat=categories[meta.category]
                            if not cat then cat=total(meta.category); categories[meta.category]=cat; result.categories[#result.categories+1]=cat end
                            add(cat,bags,bank,price)
                        end
                    end
                end
            end
            ct.wealth = (ct.gold or 0) + ct.value
            if selected then result.chars[#result.chars+1]=ct end
        end
    end
    for _, item in ipairs(result.items) do categories[item.category].kinds=categories[item.category].kinds+1 end
    result.wealth = result.gold + result.materialValue
    return result
end
