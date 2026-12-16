-- Poison Vendor
--
-- At a vendor that sells poison materials, the poisons the rogue can make are the first pages of
-- the vendor window, ahead of the vendor's own goods. Buying one buys its materials from that
-- vendor: right-click for one stack, shift-click for the usual "how many" box.
--
-- What is listed is the highest rank of each poison the rogue can make, then the Blind and Vanish
-- reagents (Blinding Powder and Flash Powder, where the vendor has them): a level 60 rogue sees
-- the top ranks and nothing else. "Show all poisons", a tick box at the bottom left of the vendor
-- window (or /pv all), adds the lower ranks after those: the next rank of each poison, and so on.
-- A reagent's slot is named after its ability and carries the ability's icon: "Vanish".
--
-- A vendor sells vials five at a time and will not sell one, so a poison is sold the way the vials
-- are: as a stack of five, with a 5 on the icon and the price of the five. That way nothing is
-- bought that the poisons do not use. (The stack is worked out from the vendor: the fewest crafts
-- whose materials come to whole batches of everything.) Flash Powder is sold singly, and listed
-- here five at a time like the poisons.
--
-- The vendor window is Blizzard's. This file never calls its update functions and never writes to
-- its tables, the page number included: Blizzard goes on drawing the vendor's own page underneath.
-- While a poison page shows, the vendor's ten slots are hidden and ten slots of this file's own,
-- made from the same template, stand in their place; arrows of its own lead through the poison
-- pages and on to the vendor's goods, where Blizzard's arrows take over.

local PV = {}
_G.PoisonVendor = PV

local TAG = "|cff8fd14fPoison Vendor|r: "

-- Most poisons that can be bought in one go. Bag space and money usually bind first.
PV.CAP = 200
-- Seconds between two purchases sent to the vendor.
PV.STEP = 0.1

----------------------------------------------------------------------
-- Recipes. From the 1.60.1.71346 game data (SkillLineAbility line 40, SpellReagents, SpellEffect),
-- in the order of the Poisons window: highest skill first. The list shown at a vendor is built
-- from this order (see PV.BuildOffer), so a poison's ranks must stay highest first.
--   spell  the recipe          item  what it makes        makes  how many per craft
--   level  level it is taught  book  not taught by the trainer
--   reagent  not a poison: listed with the reagents, after the highest rank of each poison
----------------------------------------------------------------------
PV.POISONS = {
    { spell = 11343, item = 8928, name = "Instant Poison VI", level = 60, skill = 325, mats = { { 8924, 4 }, { 8925, 1 } } },
    { spell = 13230, item = 10922, name = "Wound Poison IV", level = 56, skill = 305, mats = { { 8923, 2 }, { 5173, 2 }, { 8925, 1 } } },
    { spell = 439503, item = 217347, name = "Atrophic Poison", level = 60, skill = 300, mats = { { 8924, 7 }, { 8925, 1 } }, book = true },
    { spell = 25347, item = 20844, name = "Deadly Poison V", level = 60, skill = 300, mats = { { 5173, 7 }, { 8925, 1 } }, book = true },
    { spell = 439505, item = 217346, name = "Numbing Poison", level = 60, skill = 300, mats = { { 8924, 3 }, { 8925, 1 }, { 8923, 1 } }, book = true },
    { spell = 1214168, item = 234444, name = "Occult Poison II", level = 60, skill = 300, mats = { { 5173, 7 }, { 8925, 1 } }, book = true },
    { spell = 439500, item = 217345, name = "Sebacious Poison", level = 60, skill = 300, mats = { { 8923, 4 }, { 8925, 1 } }, book = true },
    { spell = 11358, item = 8985, name = "Deadly Poison IV", level = 54, skill = 295, mats = { { 5173, 5 }, { 8925, 1 } } },
    { spell = 458822, item = 226374, name = "Occult Poison I", level = 54, skill = 295, mats = { { 5173, 5 }, { 8925, 1 }, { 8923, 5 } }, book = true },
    { spell = 11342, item = 8927, name = "Instant Poison V", level = 52, skill = 285, mats = { { 8924, 3 }, { 8925, 1 } } },
    { spell = 11400, item = 9186, name = "Mind-numbing Poison III", level = 52, skill = 285, mats = { { 8924, 2 }, { 8923, 2 }, { 8925, 1 } } },
    { spell = 3421, item = 3776, name = "Crippling Poison II", level = 50, skill = 275, mats = { { 8923, 3 }, { 8925, 1 } } },
    { spell = 13229, item = 10921, name = "Wound Poison III", level = 48, skill = 265, mats = { { 8923, 1 }, { 5173, 2 }, { 8925, 1 } } },
    { spell = 11357, item = 8984, name = "Deadly Poison III", level = 46, skill = 255, mats = { { 5173, 3 }, { 8925, 1 } } },
    { spell = 11341, item = 8926, name = "Instant Poison IV", level = 44, skill = 245, mats = { { 8924, 2 }, { 8925, 1 } } },
    { spell = 13228, item = 10920, name = "Wound Poison II", level = 40, skill = 225, mats = { { 2930, 1 }, { 5173, 2 }, { 3372, 1 } } },
    { spell = 2837, item = 2893, name = "Deadly Poison II", level = 38, skill = 215, mats = { { 5173, 2 }, { 3372, 1 } } },
    { spell = 8694, item = 6951, name = "Mind-numbing Poison II", level = 38, skill = 215, mats = { { 2928, 4 }, { 2930, 4 }, { 3372, 1 } } },
    { spell = 8691, item = 6950, name = "Instant Poison III", level = 36, skill = 205, mats = { { 8924, 1 }, { 3372, 1 } } },
    { spell = 13220, item = 10918, name = "Wound Poison", level = 32, skill = 185, mats = { { 2930, 1 }, { 5173, 1 }, { 3372, 1 } } },
    { spell = 2835, item = 2892, name = "Deadly Poison", level = 30, skill = 175, mats = { { 5173, 1 }, { 3372, 1 } } },
    { spell = 6510, item = 5530, name = "Blinding Powder", level = 34, skill = 170, mats = { { 3818, 1 } }, makes = 3, reagent = true,
      ability = 2094, shown = "Blind", art = "Interface\\Icons\\Spell_Shadow_MindSteal" },
    { spell = 8687, item = 6949, name = "Instant Poison II", level = 28, skill = 165, mats = { { 2928, 3 }, { 3372, 1 } } },
    { spell = 5763, item = 5237, name = "Mind-numbing Poison", level = 24, skill = 150, mats = { { 2928, 1 }, { 2930, 1 }, { 3371, 1 } } },
    { spell = 3420, item = 3775, name = "Crippling Poison", level = 20, skill = 125, mats = { { 2930, 1 }, { 3371, 1 } } },
    { spell = 8681, item = 6947, name = "Instant Poison", level = 20, skill = 125, mats = { { 2928, 1 }, { 3371, 1 } } },
}

-- The reagents listed with the poisons, in this order: the vendor's own item, bought as it is.
-- A rogue looks for what the reagent is for, so the slot carries the ability's name and icon
-- ("Vanish"), not the item's ("Flash Powder"); the tooltip and the chat line name the item.
--   level    the level the ability is learned       ability  its spell (rank 1)
--   shown    its English name, used if the game does not give one
--   art      its icon, used if the game does not give one
--   pack     how many one purchase is, where that is more than the vendor's own batch
-- Where a vendor does not sell Blinding Powder itself but sells Fadeleaf, the recipe above stands in.
PV.REAGENTS = {
    { item = 5530, name = "Blinding Powder", level = 34, mats = { { 5530, 1 } }, direct = true,
      ability = 2094, shown = "Blind", art = "Interface\\Icons\\Spell_Shadow_MindSteal" },
    { item = 5140, name = "Flash Powder", level = 22, mats = { { 5140, 1 } }, direct = true, pack = 5,
      ability = 1856, shown = "Vanish", art = "Interface\\Icons\\Ability_Vanish" },
}

-- English names of the materials, used until the game has the item's own name.
PV.MATS = {
    [2928] = "Dust of Decay",
    [2930] = "Essence of Pain",
    [3371] = "Empty Vial",
    [3372] = "Leaded Vial",
    [3818] = "Fadeleaf",
    [5140] = "Flash Powder",
    [5173] = "Deathweed",
    [5530] = "Blinding Powder",
    [8923] = "Essence of Agony",
    [8924] = "Dust of Deterioration",
    [8925] = "Crystal Vial",
}

----------------------------------------------------------------------
-- Small helpers
----------------------------------------------------------------------
local floor, ceil, min, max = math.floor, math.ceil, math.min, math.max

local function Print(text)
    local frame = DEFAULT_CHAT_FRAME
    if frame and frame.AddMessage then frame:AddMessage(TAG .. text) else print(TAG .. text) end
end

-- Call something that may be missing or may refuse; false when it did either.
local function Try(fn, ...)
    if type(fn) ~= "function" then return false end
    return pcall(fn, ...)
end

local function Yes(fn, ...)
    local ok, value = Try(fn, ...)
    return ok and value == true
end

local function Money(copper)
    copper = max(0, floor(copper + 0.5))
    local gold, silver, rest = floor(copper / 10000), floor(copper / 100) % 100, copper % 100
    local text = ""
    if gold > 0 then text = gold .. "|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t " end
    if silver > 0 or gold > 0 then text = text .. silver .. "|TInterface\\MoneyFrame\\UI-SilverIcon:0:0:2:0|t " end
    return text .. rest .. "|TInterface\\MoneyFrame\\UI-CopperIcon:0:0:2:0|t"
end

local function ItemName(id, fallback)
    local ok, name = Try(C_Item and C_Item.GetItemNameByID, id)
    if ok and type(name) == "string" and name ~= "" then return name end
    ok, name = Try((C_Item and C_Item.GetItemInfo) or GetItemInfo, id)
    if ok and type(name) == "string" and name ~= "" then return name end
    return fallback or ("item " .. id)
end

local function ItemLink(id)
    local ok, _, link = Try((C_Item and C_Item.GetItemInfo) or GetItemInfo, id)
    if ok and type(link) == "string" then return link end
    return nil
end

local function ItemIcon(id)
    local ok, icon = Try((C_Item and C_Item.GetItemIconByID) or GetItemIcon, id)
    if ok and icon then return icon end
    return "Interface\\Icons\\INV_Misc_QuestionMark"
end

-- What a slot is called and which icon it carries: a poison its own, a reagent those of the
-- ability it is for.
local function Label(p)
    if not p.ability then return ItemName(p.item, p.name) end
    local ok, name = Try(C_Spell and C_Spell.GetSpellName, p.ability)
    if ok and type(name) == "string" and name ~= "" then return name end
    ok, name = Try(GetSpellInfo, p.ability)
    if ok and type(name) == "string" and name ~= "" then return name end
    return p.shown
end

local function Icon(p)
    if not p.ability then return ItemIcon(p.item) end
    local ok, icon = Try(C_Spell and C_Spell.GetSpellTexture, p.ability)
    if ok and icon then return icon end
    ok, icon = Try(GetSpellTexture, p.ability)
    if ok and icon then return icon end
    return p.art
end

local function PlayerMoney()
    local ok, money = Try(GetMoney)
    if ok and type(money) == "number" then return money end
    return 0
end

----------------------------------------------------------------------
-- Which recipes the rogue knows
----------------------------------------------------------------------
local function KnownSpell(id)
    if Yes(C_SpellBook and C_SpellBook.IsSpellKnown, id) then return true end
    if Yes(IsPlayerSpell, id) then return true end
    if Yes(IsSpellKnown, id) then return true end
    local ok, info = Try(C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo, id)
    if ok and type(info) == "table" and info.learned == true then return true end
    return false
end

-- PV.known[spell] = true for a recipe to offer. PV.mode says how that was decided:
--   "known"  the game named at least one recipe as learned, and only those are offered
--   "level"  the game named none, so the trainer's recipes for the rogue's level are offered
function PV.ReadKnown()
    local known, any = {}, false
    for _, p in ipairs(PV.POISONS) do
        if KnownSpell(p.spell) then known[p.spell] = true; any = true end
    end
    local ok, level = Try(UnitLevel, "player")
    level = ok and type(level) == "number" and level or 0
    PV.level = level
    if any then
        PV.mode = "known"
    else
        PV.mode = "level"
        for _, p in ipairs(PV.POISONS) do
            if not p.book and level >= p.level then known[p.spell] = true end
        end
    end
    PV.known = known
end

----------------------------------------------------------------------
-- What this vendor sells
----------------------------------------------------------------------
local function MerchantCount()
    local ok, n = Try(GetMerchantNumItems)
    if ok and type(n) == "number" then return n end
    return 0
end

local function MerchantItemID(index)
    local ok, id = Try(GetMerchantItemID, index)
    if ok and type(id) == "number" then return id end
    local link
    ok, link = Try(GetMerchantItemLink, index)
    if ok and type(link) == "string" then return tonumber(link:match("item:(%d+)")) end
    return nil
end

-- name, price of one batch, items in a batch, how many batches are left (-1 = no limit), special cost
local function MerchantInfo(index)
    local ok, info = Try(C_MerchantFrame and C_MerchantFrame.GetItemInfo, index)
    if ok and type(info) == "table" then
        return info.name, info.price, info.stackCount, info.numAvailable, info.hasExtendedCost
    end
    local name, _, price, stack, available, _, _, extended
    ok, name, _, price, stack, available, _, _, extended = Try(GetMerchantItemInfo, index)
    if ok then return name, price, stack, available, extended end
    return nil
end

-- PV.vendor[itemID] = { index, price, stack, max, left } for every material sold here for money.
function PV.ScanVendor()
    local vendor = {}
    for index = 1, MerchantCount() do
        local id = MerchantItemID(index)
        if id and PV.MATS[id] and not vendor[id] then
            local name, price, stack, left, extended = MerchantInfo(index)
            if type(price) == "number" and price > 0 and not extended and left ~= 0 then
                stack = type(stack) == "number" and stack >= 1 and stack or 1
                local ok, most = Try(GetMerchantItemMaxStack, index)
                most = ok and type(most) == "number" and most >= stack and most or max(stack, 20)
                vendor[id] = {
                    index = index, id = id, price = price, stack = stack, max = most,
                    left = type(left) == "number" and left > 0 and left or nil,
                    name = type(name) == "string" and name or nil,
                }
            end
        end
    end
    PV.vendor = vendor
    return vendor
end

local function Gcd(a, b)
    while b ~= 0 do a, b = b, a % b end
    return a
end

-- Whether this vendor sells everything an entry needs. If so the entry gets
--   lot    crafts in one purchase: the fewest that use up whole batches of every material, and
--          for an entry with a pack the fewest such that come to the pack
--   size   how many of it one purchase comes to (the number on the icon)
--   price  what one purchase costs
local function Priced(p, vendor)
    local lot = 1
    for _, mat in ipairs(p.mats) do
        local v = vendor[mat[1]]
        if not v then return false end
        local part = v.stack / Gcd(v.stack, mat[2])
        lot = lot * part / Gcd(lot, part)
    end
    if p.pack and lot < p.pack then
        -- A vendor down to its last few sells them as it has them.
        local v = vendor[p.mats[1][1]]
        local whole = ceil(p.pack / lot) * lot
        if not v.left or whole * p.mats[1][2] / v.stack <= v.left then lot = whole end
    end
    local price = 0
    for _, mat in ipairs(p.mats) do
        local v = vendor[mat[1]]
        price = price + mat[2] * lot / v.stack * v.price
    end
    p.lot, p.size, p.price = lot, lot * (p.makes or 1), price
    return true
end

-- "Instant Poison VI" and "Instant Poison" are ranks of one poison.
local function Family(name)
    return (name:gsub("%s+[IVX]+$", ""))
end

-- What to list here, in the order it is shown: the highest rank of each poison, the reagents, and
-- with "Show all poisons" the next rank of each poison, and so on. A poison is listed when the
-- rogue knows it and this vendor sells every material, so the highest rank is the highest the
-- rogue can make from this vendor's goods; the reagents only next to poisons, so that a vendor
-- with nothing but Flash Powder keeps its window as it is.
function PV.BuildOffer()
    local offer = {}
    if not PV.enabled then PV.offer = offer; return offer end
    if not PV.known then PV.ReadKnown() end
    local vendor = PV.vendor or PV.ScanVendor()

    -- The ranks of each poison, highest first; the poisons in the order of their highest rank.
    local ranks, order, recipe = {}, {}, {}
    for _, p in ipairs(PV.POISONS) do
        if PV.known[p.spell] and Priced(p, vendor) then
            if p.reagent then
                recipe[p.item] = p
            else
                local family = Family(p.name)
                if not ranks[family] then ranks[family] = {}; order[#order + 1] = family end
                ranks[family][#ranks[family] + 1] = p
            end
        end
    end
    if #order == 0 then PV.offer = offer; return offer end

    local reagents = {}
    local level = PV.level or 0
    for _, r in ipairs(PV.REAGENTS) do
        if (level == 0 or level >= r.level) and Priced(r, vendor) then
            reagents[#reagents + 1] = r
        elseif recipe[r.item] then
            reagents[#reagents + 1] = recipe[r.item]
        end
    end

    local rank = 1
    repeat
        local any = false
        for _, family in ipairs(order) do
            local p = ranks[family][rank]
            if p then offer[#offer + 1] = p; any = true end
        end
        if rank == 1 then
            for _, r in ipairs(reagents) do offer[#offer + 1] = r end
        end
        rank = rank + 1
    until not any or not PV.showAll
    PV.offer = offer
    return offer
end

----------------------------------------------------------------------
-- What a purchase needs
----------------------------------------------------------------------
-- The materials for a number of crafts: a list of { v = vendor entry, need, batches, total, cost }
-- and the whole cost. Materials sold in batches are rounded up to whole batches (a whole number of
-- lots never needs it).
function PV.Plan(p, crafts)
    local lines, cost = {}, 0
    for _, mat in ipairs(p.mats) do
        local v = PV.vendor and PV.vendor[mat[1]]
        if not v then return nil end
        local need = mat[2] * crafts
        local batches = ceil(need / v.stack)
        if v.left and batches > v.left then return nil, "stock" end
        local line = { v = v, need = need, batches = batches, total = batches * v.stack, cost = batches * v.price }
        lines[#lines + 1] = line
        cost = cost + line.cost
    end
    return lines, cost
end

-- Free ordinary bag slots, and for each material the room left in stacks already carried.
-- nil when the game will not say (then bag space is not checked).
function PV.BagRoom()
    local C = C_Container
    local NumSlots = (C and C.GetContainerNumSlots) or GetContainerNumSlots
    local FreeSlots = (C and C.GetContainerNumFreeSlots) or GetContainerNumFreeSlots
    local SlotInfo = (C and C.GetContainerItemInfo) or GetContainerItemInfo
    if not (NumSlots and FreeSlots and SlotInfo) then return nil end
    local free, room = 0, {}
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        local ok, n, family = Try(FreeSlots, bag)
        if not ok then return nil end
        local ordinary = family == nil or family == 0
        if ordinary and type(n) == "number" then free = free + n end
        local slots
        ok, slots = Try(NumSlots, bag)
        if ordinary and ok and type(slots) == "number" then
            for slot = 1, slots do
                local a, count, _, _, _, _, _, _, _, id
                ok, a, count, _, _, _, _, _, _, _, id = Try(SlotInfo, bag, slot)
                if ok and type(a) == "table" then count, id = a.stackCount, a.itemID end
                local v = ok and id and PV.vendor and PV.vendor[id]
                if v and type(count) == "number" and count < v.max then
                    room[id] = (room[id] or 0) + (v.max - count)
                end
            end
        end
    end
    return free, room
end

local function SlotsNeeded(lines, room)
    local slots = 0
    for _, line in ipairs(lines) do
        local extra = line.total - (room[line.v.id] or 0)
        if extra > 0 then slots = slots + ceil(extra / line.v.max) end
    end
    return slots
end

-- How many crafts' worth of materials the rogue can buy right now, in whole lots, and what stops
-- a single lot.
function PV.MaxCrafts(p)
    local money = PlayerMoney()
    local free, room = PV.BagRoom()
    local most, why = 0, nil
    local lot = p.lot or 1
    for lots = 1, max(1, floor(PV.CAP / (lot * (p.makes or 1)))) do
        local crafts = lots * lot
        local lines, cost = PV.Plan(p, crafts)
        if not lines then why = why or (cost == "stock" and "stock" or "gone"); break end
        if cost > money then why = why or "money"; break end
        if free and SlotsNeeded(lines, room) > free then why = why or "bags"; break end
        most = crafts
    end
    return most, most == 0 and why or nil
end

----------------------------------------------------------------------
-- Buying
----------------------------------------------------------------------
PV.queue = {}
PV.session = 0

local runner = CreateFrame("Frame")
runner:Hide()

local function Leftover()
    local order, amount = {}, {}
    for _, call in ipairs(PV.queue) do
        if not amount[call.id] then order[#order + 1] = call.id; amount[call.id] = 0 end
        amount[call.id] = amount[call.id] + call.count
    end
    local parts = {}
    for _, id in ipairs(order) do parts[#parts + 1] = amount[id] .. " " .. ItemName(id, PV.MATS[id]) end
    return table.concat(parts, ", ")
end

function PV.Stop(why)
    if #PV.queue == 0 then return end
    local rest = Leftover()
    PV.queue = {}
    runner:Hide()
    Print("stopped, " .. why .. ". Not bought: " .. rest .. ".")
end

-- Send the next purchase. Each one is checked again against the vendor as it is now.
function PV.Step()
    local call = table.remove(PV.queue, 1)
    if not call then runner:Hide(); return end
    local function Back(why) table.insert(PV.queue, 1, call); PV.Stop(why) end
    if call.session ~= PV.session or not (MerchantFrame and MerchantFrame:IsShown()) then
        return Back("the vendor window closed")
    end
    local index = call.index
    if MerchantItemID(index) ~= call.id then
        local v = PV.ScanVendor()[call.id]
        if not v then return Back("the vendor no longer sells " .. ItemName(call.id, PV.MATS[call.id])) end
        index = v.index
    end
    if PlayerMoney() < call.price then return Back("not enough money") end
    if call.batch then
        BuyMerchantItem(index)              -- one batch, exactly what a right-click on the item sends
    else
        BuyMerchantItem(index, call.count)
    end
    PV.lastBuy = GetTime and GetTime() or 0
    if call.done then Print(call.done) end
    if #PV.queue == 0 then runner:Hide() end
end

runner:SetScript("OnUpdate", function(self, elapsed)
    self.wait = (self.wait or 0) + elapsed
    if self.wait < PV.STEP then return end
    self.wait = 0
    local ok, err = pcall(PV.Step)
    if not ok then
        PV.queue = {}
        self:Hide()
        Print("stopped by an error: " .. tostring(err))
    end
end)

-- Buy the materials for `count` of a poison (rounded up to whole lots), or `count` of a reagent
-- the vendor sells as it is.
function PV.Buy(p, count)
    if not (MerchantFrame and MerchantFrame:IsShown()) then return false end
    local lot = p.lot or 1
    local crafts = ceil(ceil(max(1, count) / (p.makes or 1)) / lot) * lot
    PV.ScanVendor()
    local lines, cost = PV.Plan(p, crafts)
    local label = (crafts * (p.makes or 1)) .. " " .. ItemName(p.item, p.name)
    -- What is being bought, as the start of a sentence's subject.
    local what = p.direct and label or ("the materials for " .. label)
    if not lines then
        if cost == "stock" then Print("the vendor does not have enough left for " .. label .. ".")
        elseif p.direct then Print("this vendor does not sell " .. ItemName(p.item, p.name) .. ".")
        else Print("this vendor does not sell everything " .. ItemName(p.item, p.name) .. " needs.") end
        return false
    end
    -- Money and bag room already spoken for by purchases still on their way.
    local owed, coming = 0, {}
    for _, call in ipairs(PV.queue) do
        owed = owed + call.price
        coming[call.id] = (coming[call.id] or 0) + call.count
    end
    local money = PlayerMoney() - owed
    if cost > money then
        Print(what .. (p.direct and " costs " or " cost ") .. Money(cost) .. " - you are " .. Money(cost - money) .. " short.")
        return false
    end
    local free, room = PV.BagRoom()
    if free then
        local slots = 0
        for _, line in ipairs(lines) do
            local extra = line.total + (coming[line.v.id] or 0) - (room[line.v.id] or 0)
            if extra > 0 then slots = slots + ceil(extra / line.v.max) end
            coming[line.v.id] = nil
        end
        for id, amount in pairs(coming) do
            local v = PV.vendor[id]
            local extra = amount - (room[id] or 0)
            if v and extra > 0 then slots = slots + ceil(extra / v.max) end
        end
        if slots > free then
            Print(what .. (p.direct and " needs " or " need ") .. slots .. " free bag slots - you have " .. free .. ".")
            return false
        end
    end
    local parts = {}
    for _, line in ipairs(lines) do
        local v = line.v
        parts[#parts + 1] = line.total .. " " .. ItemName(v.id, v.name or PV.MATS[v.id])
        if v.stack > 1 then
            for _ = 1, line.batches do
                PV.queue[#PV.queue + 1] = { session = PV.session, index = v.index, id = v.id, count = v.stack, price = v.price, batch = true }
            end
        else
            local left = line.total
            while left > 0 do
                local n = min(left, v.max)
                PV.queue[#PV.queue + 1] = { session = PV.session, index = v.index, id = v.id, count = n, price = n * v.price }
                left = left - n
            end
        end
    end
    if p.direct then
        PV.queue[#PV.queue].done = label .. " (" .. Money(cost) .. ")."
    else
        PV.queue[#PV.queue].done = "materials for " .. label .. ": " .. table.concat(parts, ", ") .. " (" .. Money(cost) .. ")."
    end
    runner.wait = PV.STEP          -- the first purchase goes out on the next frame
    runner:Show()
    return true
end

----------------------------------------------------------------------
-- The vendor window
----------------------------------------------------------------------
PV.slots = {}       -- this file's own slots, by number: { frame, button, label, money, alt }
PV.arrows = {}      -- this file's own page arrows: prev, next
PV.fresh = true     -- the next page drawn belongs to a vendor just opened: start on the poisons
-- PV.front         the poison page showing (1 is the first); nil while the vendor's own goods show
-- PV.covering      the vendor's own slots are hidden behind this file's
-- PV.active        the page text and the arrows are set by this file
-- PV.theirPage     Blizzard's page number when the window was last drawn
-- PV.broken        drawing failed once; the window is left to Blizzard until the next reload
-- PV.showAll       the lower ranks are listed too (saved as PoisonVendorDB.showAll)
-- PV.box           the "Show all poisons" tick box; PV.noBox: it could not be made

local function PerPage() return MERCHANT_ITEMS_PER_PAGE or 10 end

local function OnMerchantTab()
    return MerchantFrame and MerchantFrame:IsShown() and (MerchantFrame.selectedTab or 1) == 1
end

local function Now()
    local ok, t = Try(GetTime)
    return ok and type(t) == "number" and t or 0
end

local function Gamepad()
    return InputUtil ~= nil and Yes(InputUtil.IsGamepadUIEnabled)
end

local function SplitFrame() return _G.StackSplitFrame end

local function CloseSplit(button)
    local split = SplitFrame()
    if split and split.owner == button and split:IsShown() then split:Hide() end
end

-- The button still shows something that can be bought.
local function Live(self)
    return self.poison ~= nil and PV.front ~= nil and OnMerchantTab()
end

local function Tooltip(self)
    if not Live(self) then return end
    local p = self.poison
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    -- A reagent is the vendor's own item and gets the vendor's own tooltip for it.
    local v = p.direct and PV.vendor and PV.vendor[p.item]
    if not (v and Try(GameTooltip.SetMerchantItem, GameTooltip, v.index))
        and not Try(GameTooltip.SetItemByID, GameTooltip, p.item)
        and not Try(GameTooltip.SetHyperlink, GameTooltip, "item:" .. p.item) then
        GameTooltip:SetText(ItemName(p.item, p.name))
    end
    local lines, cost = PV.Plan(p, p.lot or 1)
    if lines then
        GameTooltip:AddLine(" ")
        if p.ability then GameTooltip:AddLine("The reagent for " .. Label(p) .. ".", 0.56, 0.82, 0.31) end
        if p.direct then
            GameTooltip:AddLine("Right-click: buy " .. (p.size or 1) .. ".", 0.6, 0.6, 0.6)
        else
            GameTooltip:AddLine("Poison Vendor buys the materials:", 0.56, 0.82, 0.31)
            for _, line in ipairs(lines) do
                local m = line.v
                local text = line.total .. " " .. ItemName(m.id, m.name or PV.MATS[m.id])
                if line.total ~= line.need then text = text .. " (sold " .. m.stack .. " at a time)" end
                GameTooltip:AddDoubleLine(text, Money(line.cost), 1, 1, 1, 1, 1, 1)
            end
            if #lines > 1 then GameTooltip:AddDoubleLine("Total", Money(cost), 1, 0.82, 0, 1, 1, 1) end
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Right-click: buy the materials for " .. (p.size or 1) .. ".", 0.6, 0.6, 0.6)
        end
        GameTooltip:AddLine("Shift-click: choose how many.", 0.6, 0.6, 0.6)
        Try(SetCursor, cost > PlayerMoney() and "BUY_ERROR_CURSOR" or "BUY_CURSOR")
    end
    GameTooltip:Show()
end

local WHY = {
    money = "you cannot afford it.",
    bags = "there is no bag room for it.",
    stock = "the vendor has too little left.",
    gone = "this vendor does not sell everything it needs.",
}

local function OpenSplit(self)
    local p = self.poison
    local split = SplitFrame()
    PV.ScanVendor()
    local most, why = PV.MaxCrafts(p)
    if most < 1 then Print(ItemName(p.item, p.name) .. ": " .. (WHY[why] or WHY.gone)); return end
    self.splitPoison = p
    if split and split.OpenStackSplitFrame then
        split:OpenStackSplitFrame(most * (p.makes or 1), self, "BOTTOMLEFT", "TOPLEFT", p.size or 1)
    elseif split and type(OpenStackSplitFrame) == "function" then
        OpenStackSplitFrame(most * (p.makes or 1), self, "BOTTOMLEFT", "TOPLEFT", p.size or 1)
    else
        PV.Buy(p, p.size or 1)
    end
end

local function OnClick(self, button)
    if not Live(self) then return end
    local p = self.poison
    local modified = IsModifiedClick and IsModifiedClick()
    if modified then
        local link = ItemLink(p.item)
        if link and HandleModifiedItemClick then
            local ok, handled = pcall(HandleModifiedItemClick, link)
            if ok and handled then return end
        end
        if IsModifiedClick("SPLITSTACK") then OpenSplit(self) end
        return
    end
    if button == "RightButton" then PV.Buy(p, p.size or 1) end
end

-- One of this file's own slots: the vendor window's slot template, placed exactly on the vendor's
-- slot of the same number, with this file's handlers in place of the ones for a vendor item. Its
-- button carries item index 0, so nothing of Blizzard's that might still reach it can buy anything.
local function Slot(i)
    local slot = PV.slots[i]
    if slot then return slot end
    local theirs = _G["MerchantItem" .. i]
    if not theirs then return nil end
    if not PV.holder then
        PV.holder = CreateFrame("Frame", "PoisonVendorPage", MerchantFrame)
        PV.holder:SetAllPoints(MerchantFrame)
        PV.holder:Hide()
    end
    local name = "PoisonVendorItem" .. i
    local frame = CreateFrame("Frame", name, PV.holder, "MerchantItemTemplate")
    frame:ClearAllPoints()
    frame:SetAllPoints(theirs)
    local button = frame.ItemButton or _G[name .. "ItemButton"]
    slot = {
        frame = frame, button = button, label = frame.Name or _G[name .. "Name"],
        money = _G[name .. "MoneyFrame"], alt = _G[name .. "AltCurrencyFrame"],
    }
    if not (button and slot.label and slot.money) then error("the vendor slot template has changed") end
    button.slot = i
    button:SetID(0)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    Try(button.RegisterForDrag, button)             -- nothing is dragged out of a poison slot
    button:SetScript("OnDragStart", nil)
    button:SetScript("OnClick", OnClick)
    button:SetScript("OnEnter", Tooltip)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
        Try(ResetCursor)
    end)
    button:SetScript("OnHide", function(self)
        if self.hasStackSplit == 1 then CloseSplit(self) end
    end)
    -- The "how many" box hands back the number chosen.
    button.SplitStack = function(self, amount)
        local p = self.splitPoison
        if p and type(amount) == "number" and amount > 0 and OnMerchantTab() then PV.Buy(p, amount) end
    end
    button.UpdateTooltip = Tooltip
    PV.slots[i] = slot
    return slot
end

-- Dress a slot as a poison, the way Blizzard dresses a slot for an item.
local function Dress(i, p)
    local slot = Slot(i)
    if not slot then return end
    local frame, button = slot.frame, slot.button
    local _, cost = PV.Plan(p, p.lot or 1)
    local afford = type(cost) == "number" and cost <= PlayerMoney()

    if button.hasStackSplit == 1 and button.splitPoison ~= p then CloseSplit(button) end
    button.poison = p
    slot.label:SetText(Label(p))
    SetItemButtonCount(button, p.size or 1)
    Try(SetItemButtonStock, button, 0)
    SetItemButtonTexture(button, Icon(p))
    MoneyFrame_Update(slot.money:GetName(), p.price or 0)
    Try(SetMoneyFrameColor, slot.money:GetName(), (not afford) and "gray" or nil)
    if slot.alt then slot.alt:Hide() end
    slot.money:Show()
    if button.IconQuestTexture then button.IconQuestTexture:Hide() end
    if not Try(MerchantFrameItem_UpdateQuality, frame, ItemLink(p.item)) then slot.label:SetTextColor(1, 1, 1) end
    button:Show()
    Try(SetItemButtonDesaturated, button, false)
    Try(SetItemButtonNameFrameVertexColor, frame, 0.5, 0.5, 0.5)
    Try(SetItemButtonSlotVertexColor, frame, 1, 1, 1)
    Try(SetItemButtonTextureVertexColor, button, 1, 1, 1)
    Try(SetItemButtonNormalTextureVertexColor, button, 1, 1, 1)
    if GameTooltip:IsOwned(button) then Tooltip(button) end
end

-- A slot with nothing in it, as Blizzard draws one.
local function Bare(i)
    local slot = Slot(i)
    if not slot then return end
    slot.button.poison = nil
    slot.button:Hide()
    Try(SetItemButtonNameFrameVertexColor, slot.frame, 0.5, 0.5, 0.5)
    Try(SetItemButtonSlotVertexColor, slot.frame, 0.4, 0.4, 0.4)
    slot.label:SetText("")
    slot.money:Hide()
    if slot.alt then slot.alt:Hide() end
end

-- Show or hide the vendor's own slots. Blizzard goes on filling them either way and never shows
-- or hides them itself, so what it drew is there the moment they are shown again.
local function Theirs(show)
    for i = 1, PerPage() do
        local frame = _G["MerchantItem" .. i]
        if frame then frame:SetShown(show) end
    end
end

-- Back to the vendor's own slots.
local function Conceal()
    if PV.holder then PV.holder:Hide() end
    if PV.covering then
        PV.covering = nil
        Theirs(true)
    end
end

-- A poison page in place of the vendor's slots. Everything is drawn before anything is hidden.
local function Reveal(offer, page, per)
    for i = 1, per do
        local p = offer[(page - 1) * per + i]
        if p then Dress(i, p) else Bare(i) end
    end
    if not PV.holder then return end
    PV.covering = true
    Theirs(false)
    PV.holder:Show()
end

-- An arrow of this file's own, looking like Blizzard's and lying on it. Blizzard's arrows turn
-- Blizzard's pages and nothing else; these turn the poison pages.
local function Arrow(which)
    local arrow = PV.arrows[which]
    if arrow then return arrow end
    local back = which == "prev"
    local theirs = back and _G.MerchantPrevPageButton or _G.MerchantNextPageButton
    if not theirs then return nil end
    local art = "Interface\\Buttons\\UI-SpellbookIcon-" .. (back and "Prev" or "Next") .. "Page-"
    arrow = CreateFrame("Button", back and "PoisonVendorPrevPage" or "PoisonVendorNextPage", MerchantFrame)
    arrow:SetAllPoints(theirs)
    arrow:SetFrameLevel(theirs:GetFrameLevel() + 1)
    local shade = arrow:CreateTexture(nil, "BACKGROUND")
    shade:SetTexture("Interface\\Buttons\\UI-PageButton-Background")
    shade:SetSize(32, 32)
    shade:SetPoint("CENTER", 0, 1)
    local label = arrow:CreateFontString(nil, "BACKGROUND", "GameFontNormal")
    if back then
        label:SetJustifyH("LEFT")
        label:SetPoint("LEFT", arrow, "RIGHT")
        label:SetText(PREV or "Prev")
    else
        label:SetJustifyH("RIGHT")
        label:SetPoint("RIGHT", arrow, "LEFT", -3, 0)
        label:SetText(NEXT or "Next")
    end
    arrow:SetNormalTexture(art .. "Up")
    arrow:SetPushedTexture(art .. "Down")
    arrow:SetDisabledTexture(art .. "Disabled")
    arrow:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    arrow:SetScript("OnClick", function() PV.Turn(back and -1 or 1) end)
    arrow:Hide()
    PV.arrows[which] = arrow
    return arrow
end

local function HideArrows()
    for _, arrow in pairs(PV.arrows) do arrow:Hide() end
end

-- "Show all poisons": the lower ranks as well as the highest (true), or the highest only.
-- The poisons are redrawn from their first page, where the difference shows.
function PV.ShowAll(on)
    PV.showAll = on and true or false
    if type(PoisonVendorDB) == "table" then PoisonVendorDB.showAll = PV.showAll end
    if PV.box then PV.box:SetChecked(PV.showAll) end
    if PV.broken or not OnMerchantTab() then return end
    PV.front = 1
    PV.Refresh()
end

-- The tick box for it. It lies in the left half of the window's bottom bar, which is empty unless
-- the vendor takes a currency other than money (see ShowBox). Made without a template, from the
-- game's own tick box art, like the arrows.
local function Box()
    local box = PV.box
    if box then return box end
    box = CreateFrame("CheckButton", "PoisonVendorShowAll", MerchantFrame)
    box:Hide()
    box:SetSize(24, 24)
    box:SetPoint("LEFT", MerchantFrame, "BOTTOMLEFT", 6, 15)
    box:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
    box:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
    box:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
    box:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    local label = box:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    label:SetPoint("LEFT", box, "RIGHT", 0, 1)
    label:SetText("Show all poisons")
    box.label = label
    local ok, width = Try(label.GetStringWidth, label)
    if ok and type(width) == "number" then Try(box.SetHitRectInsets, box, 0, -width, 0, 0) end    -- the words tick it too
    box:SetScript("OnClick", function(self)
        local on = self:GetChecked() and true or false
        if SOUNDKIT then
            Try(PlaySound, on and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
        end
        PV.ShowAll(on)
    end)
    box:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Show all poisons")
        GameTooltip:AddLine("Off: only the highest rank of each poison you can make.", 1, 1, 1)
        GameTooltip:AddLine("On: the lower ranks too, after those.", 1, 1, 1)
        GameTooltip:Show()
    end)
    box:SetScript("OnLeave", function() GameTooltip:Hide() end)
    PV.box = box
    return box
end

local function HideBox()
    if PV.box then PV.box:Hide() end
end

-- The tick box is up wherever the poison pages are in reach, the vendor's own pages included.
-- A vendor that takes other currencies has them listed where the box lies; there it stays away
-- and /pv all does its work.
local function ShowBox()
    local ok, currencies = Try(C_MerchantFrame and C_MerchantFrame.GetMerchantCurrencies)
    if ok and type(currencies) == "table" and #currencies > 0 then HideBox(); return end
    local box = Box()
    box:SetChecked(PV.showAll and true or false)
    box:Show()
end

-- The page text and the arrows for the poison pages followed by the vendor's own.
--   front  the poison page showing, or nil     pages  poison pages
--   theirPage  Blizzard's page                 own    the vendor's items
-- Blizzard's arrows are only shown or hidden here, never enabled: what they can reach is the
-- vendor's own pages, as Blizzard set them.
local function Arrows(front, pages, theirPage, own, per)
    local theirPrev, theirNext, text = _G.MerchantPrevPageButton, _G.MerchantNextPageButton, _G.MerchantPageText
    local prev, nextArrow = Arrow("prev"), Arrow("next")
    if not (theirPrev and theirNext and text and prev and nextArrow) then return end
    local theirPages = max(1, ceil(own / per))
    local current = front or (pages + theirPage)
    text:SetFormattedText(MERCHANT_PAGE_NUMBER or "Page %s of %s", current, max(pages + theirPages, current))
    text:Show()
    -- Among the vendor's own pages Blizzard's arrows do the work, except the way back from its
    -- first page to the poisons.
    local native = front == nil and theirPages > 1
    local nativePrev = native and theirPage > 1
    local shown = not Gamepad()
    theirPrev:SetShown(nativePrev and shown)
    theirNext:SetShown(native and shown)
    prev:SetShown(not nativePrev)
    prev:SetEnabled(front == nil or front > 1)
    nextArrow:SetShown(not native)
    nextArrow:SetEnabled(front ~= nil)
end

-- Nothing to list here (any more): the window is Blizzard's again, arrows and page text as it
-- sets them for a vendor with this many items.
local function Release(own, per)
    PV.front = nil
    Conceal()
    HideArrows()
    HideBox()
    if not PV.active then return end
    PV.active = nil
    if not OnMerchantTab() then return end
    local theirPrev, theirNext, text = _G.MerchantPrevPageButton, _G.MerchantNextPageButton, _G.MerchantPageText
    if not (theirPrev and theirNext and text) then return end
    local several = own > per
    text:SetFormattedText(MERCHANT_PAGE_NUMBER or "Page %s of %s", MerchantFrame.page or 1, ceil(own / per))
    text:SetShown(several)
    theirPrev:SetShown(several and not Gamepad())
    theirNext:SetShown(several and not Gamepad())
end

-- The vendor window is closed, or about to be.
function PV.Leave()
    PV.front = nil
    PV.active = nil
    Conceal()
    HideArrows()
    HideBox()
end

-- Runs after Blizzard has drawn its page (the vendor's goods, or the buyback tab).
function PV.Paint()
    if PV.broken then return end
    if not OnMerchantTab() then
        -- The buyback tab is Blizzard's alone. The place among the poisons is kept for the way back.
        Conceal()
        HideArrows()
        HideBox()
        return
    end
    local per, own = PerPage(), MerchantCount()
    PV.ScanVendor()
    local offer = PV.BuildOffer()
    local pages = ceil(#offer / per)
    if pages == 0 then Release(own, per); return end

    local theirPage = MerchantFrame.page or 1
    if PV.fresh or (PV.opened ~= nil and PV.opened == Now()) then
        PV.fresh = nil
        PV.front = 1
    elseif PV.front and theirPage ~= PV.theirPage then
        PV.front = nil              -- something turned the vendor's own page: show it
    end
    if theirPage ~= PV.theirPage then PV.turned = Now() end
    PV.theirPage = theirPage

    if PV.front then
        PV.front = min(PV.front, pages)
        Reveal(offer, PV.front, per)
    else
        Conceal()
    end
    PV.active = true
    Arrows(PV.front, pages, theirPage, own, per)
    -- The tick box is an extra: if it cannot be made, the poisons stay and /pv all still works.
    if not PV.noBox and not pcall(ShowBox) then
        PV.noBox = true
        pcall(HideBox)
    end
end

local warned
local function SafePaint()
    local ok, err = pcall(PV.Paint)
    if ok then return end
    -- Whatever went wrong, the vendor's own goods must not stay hidden: hand the window back
    -- to Blizzard and leave it alone.
    PV.broken = true
    PV.front = nil
    PV.active = nil
    PV.covering = nil
    if PV.holder then pcall(PV.holder.Hide, PV.holder) end
    pcall(Theirs, true)
    pcall(HideArrows)
    pcall(HideBox)
    if not warned then
        warned = true
        Print("could not draw the poisons, so the vendor window is left as it is until the next /reload: " .. tostring(err))
    end
end
PV.Refresh = SafePaint

-- One page back (-1) or on (1): through the poison pages, from the last of them to the vendor's
-- goods as Blizzard has them drawn, and from the vendor's first page back to the poisons.
function PV.Turn(step)
    if PV.broken or not (PV.enabled and OnMerchantTab()) then return end
    local pages = ceil(#(PV.offer or {}) / PerPage())
    if pages == 0 then return end
    if PV.front then
        if step < 0 then
            if PV.front <= 1 then return end
            PV.front = PV.front - 1
        elseif PV.front >= pages then
            PV.front = nil
        else
            PV.front = PV.front + 1
        end
    else
        if step > 0 or (MerchantFrame.page or 1) > 1 then return end
        PV.front = pages
    end
    if SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON then Try(PlaySound, SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON) end
    SafePaint()
end

local hooked
local function Hook()
    if hooked or type(MerchantFrame_UpdateMerchantInfo) ~= "function" or not MerchantFrame then return hooked end
    hooked = true
    hooksecurefunc("MerchantFrame_UpdateMerchantInfo", SafePaint)
    if type(MerchantFrame_UpdateBuybackInfo) == "function" then
        hooksecurefunc("MerchantFrame_UpdateBuybackInfo", SafePaint)
    end
    -- Runs after Blizzard's own wheel handler. That one turns the vendor's pages; if it just did,
    -- the wheel has been used.
    MerchantFrame:HookScript("OnMouseWheel", function(_, delta)
        if PV.turned == Now() then return end
        PV.Turn(delta > 0 and -1 or 1)
    end)
    MerchantFrame:HookScript("OnHide", function() PV.fresh = true end)
    return true
end

----------------------------------------------------------------------
-- Events and the slash command
----------------------------------------------------------------------
local STOPPERS = { "ERR_INV_FULL", "ERR_BAG_FULL", "ERR_NOT_ENOUGH_MONEY", "ERR_VENDOR_SOLD_OUT", "ERR_ITEM_MAX_COUNT", "ERR_VENDOR_TOO_FAR" }

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event, a, b)
    if event == "ADDON_LOADED" then
        if a ~= "PoisonVendor" then return end
        if type(PoisonVendorDB) ~= "table" then PoisonVendorDB = {} end
        if PoisonVendorDB.enabled == nil then PoisonVendorDB.enabled = true end
        PV.enabled = PoisonVendorDB.enabled
        PV.showAll = PoisonVendorDB.showAll == true     -- off unless ticked: the highest ranks only
        Hook()
    elseif event == "PLAYER_LOGIN" then
        Hook()
    elseif event == "MERCHANT_SHOW" then
        -- Blizzard draws the window for this same event, before or after this runs; either way
        -- the first thing shown is the poisons.
        PV.session = PV.session + 1
        PV.known = nil
        PV.vendor = nil
        PV.fresh = true
        PV.opened = Now()
        Hook()
        if OnMerchantTab() then SafePaint() end
    elseif event == "MERCHANT_CLOSED" then
        PV.session = PV.session + 1
        PV.Stop("the vendor window closed")
        PV.vendor = nil
        PV.fresh = true
        pcall(PV.Leave)
    elseif event == "UI_ERROR_MESSAGE" then
        -- A refusal while buying stops the rest; one that arrives just after the last purchase is
        -- passed on, because the line saying what was bought has already been printed.
        local late = #PV.queue == 0
        if late and not (PV.lastBuy and GetTime and GetTime() - PV.lastBuy < 2) then return end
        for _, key in ipairs(STOPPERS) do
            local text = _G[key]
            if type(text) == "string" and (a == text or b == text) then
                if late then
                    PV.lastBuy = nil
                    Print("the game said: " .. text .. " Not everything was bought - check your bags.")
                else
                    PV.Stop("the game said: " .. text)
                end
                return
            end
        end
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        if not (PV.offer and #PV.offer > 0 and OnMerchantTab()) then return end
        for _, p in ipairs(PV.offer) do
            if p.item == a then SafePaint(); return end
        end
    else    -- a recipe or a level changed
        PV.known = nil
        if OnMerchantTab() then SafePaint() end
    end
end)

function PV.Status()
    PV.ReadKnown()
    local names = {}
    for _, p in ipairs(PV.POISONS) do
        if PV.known[p.spell] then names[#names + 1] = p.name end
    end
    Print(PV.enabled and "on." or "off (/pv on).")
    Print(PV.showAll and "showing every rank of each poison (/pv all for the highest only)."
        or "showing only the highest rank of each poison you can make (/pv all for the lower ranks too).")
    if PV.mode == "known" then
        Print(#names .. " poison recipes known: " .. table.concat(names, ", ") .. ".")
    else
        Print("the game did not name any learned poison recipe, so the trainer's recipes for your level are used (" .. #names .. ").")
    end
    if PV.broken then Print("the poisons could not be drawn in the vendor window; /reload to try again.") end
    if OnMerchantTab() then
        PV.ScanVendor()
        local offer = PV.BuildOffer()
        if #offer == 0 then
            Print("this vendor does not sell the materials for any of them.")
        else
            local parts = {}
            for _, p in ipairs(offer) do
                local what = p.ability and (Label(p) .. " (" .. ItemName(p.item, p.name) .. ")") or p.name
                parts[#parts + 1] = what .. (p.size > 1 and (" x" .. p.size) or "") .. " " .. Money(p.price)
            end
            Print("listed here, ahead of the vendor's own goods: " .. table.concat(parts, ", ") .. ".")
        end
    else
        Print("open a vendor that sells poison materials: the poisons are its first pages, the vendor's own goods follow. Right-click buys the materials for one stack, shift-click asks how many.")
    end
end

local function Slash(text)
    text = (text or ""):lower():match("^%s*(.-)%s*$")
    if text == "on" or text == "off" then
        PV.enabled = text == "on"
        PoisonVendorDB.enabled = PV.enabled
        if not PV.enabled then PV.Stop("switched off") end
        Print(PV.enabled and "on." or "off.")
        if PV.enabled then PV.fresh = true end      -- back on: show the poisons
        if OnMerchantTab() then SafePaint() end
    elseif text == "all" or text == "all on" or text == "all off" then
        -- "all" alone switches over, like a click on the tick box.
        PV.ShowAll(text == "all on" or (text == "all" and not PV.showAll))
        Print(PV.showAll and "showing every rank of each poison." or "showing only the highest rank of each poison you can make.")
    else
        PV.Status()
    end
end

local _, class = UnitClass("player")
if class == "ROGUE" then
    events:RegisterEvent("ADDON_LOADED")
    events:RegisterEvent("PLAYER_LOGIN")
    events:RegisterEvent("MERCHANT_SHOW")
    events:RegisterEvent("MERCHANT_CLOSED")
    events:RegisterEvent("UI_ERROR_MESSAGE")
    events:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    for _, event in ipairs({ "SPELLS_CHANGED", "LEARNED_SPELL_IN_TAB", "NEW_RECIPE_LEARNED", "PLAYER_LEVEL_UP" }) do
        pcall(events.RegisterEvent, events, event)      -- not every client has every one of these
    end
    SLASH_POISONVENDOR1 = "/poisonvendor"
    SLASH_POISONVENDOR2 = "/pv"
    SlashCmdList["POISONVENDOR"] = Slash
end
