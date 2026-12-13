-- Poison Vendor
--
-- At a vendor that sells poison materials, the poisons the rogue can make are listed after the
-- vendor's own goods, in the vendor's own item slots. Buying one buys its materials from that
-- vendor: right-click for one stack, shift-click for the usual "how many" box.
--
-- A vendor sells vials five at a time and will not sell one, so a poison is sold the way the vials
-- are: as a stack of five, with a 5 on the icon and the price of the five. That way nothing is
-- bought that the poisons do not use. (The stack is worked out from the vendor: the fewest crafts
-- whose materials come to whole batches of everything.)
--
-- The vendor window is Blizzard's. This file never calls its update functions and never writes to
-- its tables: it runs after MerchantFrame_UpdateMerchantInfo, fills the slots that function left
-- empty, and makes the page arrows reach the extra pages. The page number itself is only ever
-- changed by Blizzard's own arrow handlers.

local PV = {}
_G.PoisonVendor = PV

local TAG = "|cff8fd14fPoison Vendor|r: "

-- Most poisons that can be bought in one go. Bag space and money usually bind first.
PV.CAP = 200
-- Seconds between two purchases sent to the vendor.
PV.STEP = 0.1

----------------------------------------------------------------------
-- Recipes. From the 1.60.1.71346 game data (SkillLineAbility line 40, SpellReagents, SpellEffect),
-- in the order of the Poisons window: highest skill first.
--   spell  the recipe          item  what it makes        makes  how many per craft
--   level  level it is taught  book  not taught by the trainer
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
    { spell = 6510, item = 5530, name = "Blinding Powder", level = 34, skill = 170, mats = { { 3818, 1 } }, makes = 3 },
    { spell = 8687, item = 6949, name = "Instant Poison II", level = 28, skill = 165, mats = { { 2928, 3 }, { 3372, 1 } } },
    { spell = 5763, item = 5237, name = "Mind-numbing Poison", level = 24, skill = 150, mats = { { 2928, 1 }, { 2930, 1 }, { 3371, 1 } } },
    { spell = 3420, item = 3775, name = "Crippling Poison", level = 20, skill = 125, mats = { { 2930, 1 }, { 3371, 1 } } },
    { spell = 8681, item = 6947, name = "Instant Poison", level = 20, skill = 125, mats = { { 2928, 1 }, { 3371, 1 } } },
}

-- English names of the materials, used until the game has the item's own name.
PV.MATS = {
    [2928] = "Dust of Decay",
    [2930] = "Essence of Pain",
    [3371] = "Empty Vial",
    [3372] = "Leaded Vial",
    [3818] = "Fadeleaf",
    [5173] = "Deathweed",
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
    if any then
        PV.mode = "known"
    else
        PV.mode = "level"
        local ok, level = Try(UnitLevel, "player")
        level = ok and type(level) == "number" and level or 0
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

-- The poisons to list here: known, and every material is sold by this vendor. Each gets
--   lot    crafts in one purchase: the fewest that use up whole batches of every material
--   size   poisons in one purchase (the number on the icon)
--   price  what the materials for one purchase cost
function PV.BuildOffer()
    local offer = {}
    if not PV.enabled then PV.offer = offer; return offer end
    if not PV.known then PV.ReadKnown() end
    local vendor = PV.vendor or PV.ScanVendor()
    for _, p in ipairs(PV.POISONS) do
        if PV.known[p.spell] then
            local sold, lot = true, 1
            for _, mat in ipairs(p.mats) do
                local v = vendor[mat[1]]
                if not v then sold = false; break end
                local part = v.stack / Gcd(v.stack, mat[2])
                lot = lot * part / Gcd(lot, part)
            end
            if sold then
                local price = 0
                for _, mat in ipairs(p.mats) do
                    local v = vendor[mat[1]]
                    price = price + mat[2] * lot / v.stack * v.price
                end
                p.lot, p.size, p.price = lot, lot * (p.makes or 1), price
                offer[#offer + 1] = p
            end
        end
    end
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

-- Buy the materials for `count` of a poison (rounded up to whole lots).
function PV.Buy(p, count)
    if not (MerchantFrame and MerchantFrame:IsShown()) then return false end
    local lot = p.lot or 1
    local crafts = ceil(ceil(max(1, count) / (p.makes or 1)) / lot) * lot
    PV.ScanVendor()
    local lines, cost = PV.Plan(p, crafts)
    local label = (crafts * (p.makes or 1)) .. " " .. ItemName(p.item, p.name)
    if not lines then
        if cost == "stock" then Print("the vendor does not have enough left for " .. label .. ".")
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
        Print("the materials for " .. label .. " cost " .. Money(cost) .. " - you are " .. Money(cost - money) .. " short.")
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
            Print("the materials for " .. label .. " need " .. slots .. " free bag slots - you have " .. free .. ".")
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
    PV.queue[#PV.queue].done = "materials for " .. label .. ": " .. table.concat(parts, ", ") .. " (" .. Money(cost) .. ")."
    runner.wait = PV.STEP          -- the first purchase goes out on the next frame
    runner:Show()
    return true
end

----------------------------------------------------------------------
-- The vendor window
----------------------------------------------------------------------
PV.overlays = {}

local function PerPage() return MERCHANT_ITEMS_PER_PAGE or 10 end

local function OnMerchantTab()
    return MerchantFrame and MerchantFrame:IsShown() and (MerchantFrame.selectedTab or 1) == 1
end

local function SplitFrame() return _G.StackSplitFrame end

local function CloseSplit(overlay)
    local split = SplitFrame()
    if split and split.owner == overlay and split:IsShown() then split:Hide() end
end

-- The slot's place in the vendor's list is past the vendor's own goods: it really is a poison slot.
local function StillPoisonSlot(self)
    if not (self.poison and OnMerchantTab()) then return false end
    local index = ((MerchantFrame.page or 1) - 1) * PerPage() + self.slot
    return index > MerchantCount()
end

local function Tooltip(self)
    if not StillPoisonSlot(self) then self:Hide(); return end
    local p = self.poison
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if not (Try(GameTooltip.SetItemByID, GameTooltip, p.item) or Try(GameTooltip.SetHyperlink, GameTooltip, "item:" .. p.item)) then
        GameTooltip:SetText(ItemName(p.item, p.name))
    end
    local lines, cost = PV.Plan(p, p.lot or 1)
    if lines then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Poison Vendor buys the materials:", 0.56, 0.82, 0.31)
        for _, line in ipairs(lines) do
            local v = line.v
            local text = line.total .. " " .. ItemName(v.id, v.name or PV.MATS[v.id])
            if line.total ~= line.need then text = text .. " (sold " .. v.stack .. " at a time)" end
            GameTooltip:AddDoubleLine(text, Money(line.cost), 1, 1, 1, 1, 1, 1)
        end
        if #lines > 1 then GameTooltip:AddDoubleLine("Total", Money(cost), 1, 0.82, 0, 1, 1, 1) end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Right-click: buy the materials for " .. (p.size or 1) .. ".", 0.6, 0.6, 0.6)
        GameTooltip:AddLine("Shift-click: choose how many.", 0.6, 0.6, 0.6)
        Try(SetCursor, cost > PlayerMoney() and "BUY_ERROR_CURSOR" or "BUY_CURSOR")
    end
    GameTooltip:Show()
end

local WHY = {
    money = "you cannot afford the materials.",
    bags = "there is no bag room for the materials.",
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
    if not StillPoisonSlot(self) then self:Hide(); return end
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

-- The button that takes the clicks on a poison slot. It lies over the slot's own item button, which
-- only shows the icon there: Blizzard's handlers for a vendor item are never reached on a poison.
-- It belongs to the slot, not to the item button, so that Blizzard hiding and showing the item
-- button on every bag update does not close the tooltip or the "how many" box.
local function Overlay(slot, frame, itemButton)
    local overlay = PV.overlays[slot]
    if overlay then return overlay end
    overlay = CreateFrame("Button", "PoisonVendorSlot" .. slot, frame)
    overlay.slot = slot
    overlay:SetAllPoints(itemButton)
    overlay:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    overlay:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    overlay:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    overlay:SetScript("OnClick", OnClick)
    overlay:SetScript("OnEnter", Tooltip)
    overlay:SetScript("OnLeave", function()
        GameTooltip:Hide()
        Try(ResetCursor)
    end)
    overlay:SetScript("OnHide", function(self)
        if self.hasStackSplit == 1 then CloseSplit(self) end
    end)
    -- The "how many" box hands back the number chosen.
    overlay.SplitStack = function(self, amount)
        local p = self.splitPoison
        if p and type(amount) == "number" and amount > 0 and OnMerchantTab() then PV.Buy(p, amount) end
    end
    overlay.UpdateTooltip = Tooltip
    overlay:Hide()
    PV.overlays[slot] = overlay
    return overlay
end

local function SlotParts(slot)
    local name = "MerchantItem" .. slot
    local frame = _G[name]
    if not frame then return nil end
    return frame, frame.ItemButton or _G[name .. "ItemButton"], frame.Name or _G[name .. "Name"],
        _G[name .. "MoneyFrame"], _G[name .. "AltCurrencyFrame"]
end

-- Dress an empty slot as a poison, the way Blizzard dresses a slot for an item.
local function PaintSlot(slot, p)
    local frame, itemButton, label, moneyFrame, altFrame = SlotParts(slot)
    if not (frame and itemButton and label and moneyFrame) then return end
    local _, cost = PV.Plan(p, p.lot or 1)
    local afford = cost ~= nil and cost ~= "stock" and cost <= PlayerMoney()

    label:SetText(ItemName(p.item, p.name))
    SetItemButtonCount(itemButton, p.size or 1)
    Try(SetItemButtonStock, itemButton, 0)
    SetItemButtonTexture(itemButton, ItemIcon(p.item))
    MoneyFrame_Update(moneyFrame:GetName(), p.price or 0)
    Try(SetMoneyFrameColor, moneyFrame:GetName(), (not afford) and "gray" or nil)
    if altFrame then altFrame:Hide() end
    moneyFrame:Show()
    if itemButton.IconQuestTexture then itemButton.IconQuestTexture:Hide() end
    if not Try(MerchantFrameItem_UpdateQuality, frame, ItemLink(p.item)) then label:SetTextColor(1, 1, 1) end

    itemButton:SetID(0)             -- the slot's old vendor item must not be reachable from here
    itemButton:Show()
    Try(SetItemButtonDesaturated, itemButton, false)
    Try(SetItemButtonNameFrameVertexColor, frame, 0.5, 0.5, 0.5)
    Try(SetItemButtonSlotVertexColor, frame, 1, 1, 1)
    Try(SetItemButtonTextureVertexColor, itemButton, 1, 1, 1)
    Try(SetItemButtonNormalTextureVertexColor, itemButton, 1, 1, 1)

    local overlay = Overlay(slot, frame, itemButton)
    if overlay.hasStackSplit == 1 and overlay.splitPoison ~= p then CloseSplit(overlay) end
    overlay.poison = p
    overlay:SetFrameLevel(itemButton:GetFrameLevel() + 3)
    overlay:Show()
    if GameTooltip:IsOwned(overlay) then Tooltip(overlay) end
end

-- Put a slot this file dressed back to Blizzard's look for an empty slot.
local function BareSlot(slot)
    local frame, itemButton, label, moneyFrame, altFrame = SlotParts(slot)
    if not (frame and itemButton) then return end
    itemButton:Hide()
    Try(SetItemButtonNameFrameVertexColor, frame, 0.5, 0.5, 0.5)
    Try(SetItemButtonSlotVertexColor, frame, 0.4, 0.4, 0.4)
    if label then label:SetText("") end
    if moneyFrame then moneyFrame:Hide() end
    if altFrame then altFrame:Hide() end
end

local function HideOverlays()
    for _, overlay in pairs(PV.overlays) do
        overlay.poison = nil
        overlay:Hide()
    end
end

-- The page text and arrows for a list that is `extra` longer than the vendor's own.
local function Paging(own, extra, page, per)
    local prev, nextButton, text = _G.MerchantPrevPageButton, _G.MerchantNextPageButton, _G.MerchantPageText
    if not (prev and nextButton and text) then return end
    local ownPages = max(1, ceil(own / per))
    if extra == 0 and page <= ownPages and not PV.paged then return end     -- Blizzard's own state stands
    PV.paged = extra > 0 or page > ownPages
    local pages = max(1, ceil((own + extra) / per))
    local several = pages > 1 or page > 1
    text:SetFormattedText(MERCHANT_PAGE_NUMBER or "Page %s of %s", page, max(pages, page))
    prev:SetEnabled(page > 1)
    nextButton:SetEnabled(page < pages)
    local pad = InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()
    if pad then
        local left, right = _G.MerchantPageTurnIndicatorLeft, _G.MerchantPageTurnIndicatorRight
        if left and left.SetEnabled then left:SetEnabled(page > 1) end
        if right and right.SetEnabled then right:SetEnabled(page < pages) end
        text:SetShown(several)
        return
    end
    text:SetShown(several)
    prev:SetShown(several)
    nextButton:SetShown(several)
end

-- Runs after Blizzard has drawn the vendor's page.
function PV.Paint()
    if not OnMerchantTab() then HideOverlays(); return end
    local per, own, page = PerPage(), MerchantCount(), MerchantFrame.page or 1
    PV.ScanVendor()
    local offer = PV.BuildOffer()
    for slot = 1, per do
        local index = (page - 1) * per + slot
        local p = index > own and offer[index - own] or nil
        local overlay = PV.overlays[slot]
        if p then
            PaintSlot(slot, p)
        elseif overlay and overlay.poison then
            overlay.poison = nil
            overlay:Hide()
            if index > own then BareSlot(slot) end
        elseif overlay then
            overlay:Hide()
        end
    end
    Paging(own, #offer, page, per)
end

local warned
local function SafePaint()
    -- Whatever happens, no overlay may be left covering a slot Blizzard has since given to an item.
    local ok, err = pcall(PV.Paint)
    if not ok then
        pcall(HideOverlays)
        if not warned then warned = true; Print("could not draw the poisons: " .. tostring(err)) end
    end
end
PV.Refresh = SafePaint

local hooked
local function Hook()
    if hooked or type(MerchantFrame_UpdateMerchantInfo) ~= "function" then return hooked end
    hooked = true
    hooksecurefunc("MerchantFrame_UpdateMerchantInfo", SafePaint)
    if type(MerchantFrame_UpdateBuybackInfo) == "function" then
        hooksecurefunc("MerchantFrame_UpdateBuybackInfo", function() pcall(HideOverlays) end)
    end
    return true
end

----------------------------------------------------------------------
-- Events and the slash command
----------------------------------------------------------------------
local STOPPERS = { "ERR_INV_FULL", "ERR_BAG_FULL", "ERR_NOT_ENOUGH_MONEY", "ERR_VENDOR_SOLD_OUT", "ERR_ITEM_MAX_COUNT", "ERR_VENDOR_TOO_FAR" }

local function Later(fn)
    if C_Timer and C_Timer.After then C_Timer.After(0, fn) else fn() end
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event, a, b)
    if event == "ADDON_LOADED" then
        if a ~= "PoisonVendor" then return end
        if type(PoisonVendorDB) ~= "table" then PoisonVendorDB = {} end
        if PoisonVendorDB.enabled == nil then PoisonVendorDB.enabled = true end
        PV.enabled = PoisonVendorDB.enabled
        Hook()
    elseif event == "PLAYER_LOGIN" then
        Hook()
    elseif event == "MERCHANT_SHOW" then
        PV.session = PV.session + 1
        PV.known = nil
        Hook()
        Later(function() if OnMerchantTab() then SafePaint() end end)
    elseif event == "MERCHANT_CLOSED" then
        PV.session = PV.session + 1
        PV.Stop("the vendor window closed")
        PV.vendor = nil
        pcall(HideOverlays)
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
    if PV.mode == "known" then
        Print(#names .. " poison recipes known: " .. table.concat(names, ", ") .. ".")
    else
        Print("the game did not name any learned poison recipe, so the trainer's recipes for your level are used (" .. #names .. ").")
    end
    if OnMerchantTab() then
        PV.ScanVendor()
        local offer = PV.BuildOffer()
        if #offer == 0 then
            Print("this vendor does not sell the materials for any of them.")
        else
            local parts = {}
            for _, p in ipairs(offer) do
                parts[#parts + 1] = p.name .. (p.size > 1 and (" x" .. p.size) or "") .. " " .. Money(p.price)
            end
            Print("listed here after the vendor's own goods: " .. table.concat(parts, ", ") .. ".")
        end
    else
        Print("open a vendor that sells poison materials: the poisons follow the vendor's own goods. Right-click buys the materials for one stack, shift-click asks how many.")
    end
end

local function Slash(text)
    text = (text or ""):lower():match("^%s*(.-)%s*$")
    if text == "on" or text == "off" then
        PV.enabled = text == "on"
        PoisonVendorDB.enabled = PV.enabled
        if not PV.enabled then PV.Stop("switched off") end
        Print(PV.enabled and "on." or "off.")
        if OnMerchantTab() then SafePaint() end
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
