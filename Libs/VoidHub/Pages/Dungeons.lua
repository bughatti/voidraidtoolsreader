----------------------------------------------------------------------
-- VoidHub page for "Dungeons and raids" (WoW Forever), the cleaner page (2026-12-28, the user: "within the tabs, things
-- could be cleaner looking ... it's a lot of information"; built from the picked mockup "Dungeons: for you now, one
-- card per dungeon"):
--   left   For you now: the 2-4 dungeons that fit your level and faction (the one you're in first, then those with quests
--          in your log); "All dungeons and raids" folds the full list (by level bracket) under it
--   right  one card for the picked dungeon, read top to bottom: name, where, levels, bosses; what's yours there; one gold
--          "Go to the entrance" (the one VoidMap arrow) and "Open the dungeon map"; then Your quests here (the dungeon
--          guide's own Quests lines) beside Loot you can use (its Loot lines, only gear your class can wear or wield) and
--          Bosses, in order. In a group: a Group row (marking, soft reserves, BoE rolls) shows those lists in place of
--          the loot. Tips and the full route stay on the dungeon map.
-- Every line comes from VoidDungeon.SideHub (Build per tab, Enter / Click per row): hovering and clicking a quest, an
-- item or a boss does what it does on the dungeon map's side panel. Picking a dungeon here picks it there too.
----------------------------------------------------------------------
local ns = _G.VoidHubWin
if not ns or ns.skip then return end   -- another Void addon's copy of VoidHub runs the window
local K = ns.Kit

local function J() return _G.VoidDungeon end
local function SH() local j = J(); return j and j.SideHub end
local function safe(fn, ...) if not fn then return nil end local ok, a, b = pcall(fn, ...) if ok then return a, b end end
local P
local V = { allOpen = false, group = nil }
local BOSS_ROWS = 3   -- boss chips: at most this many rows, the rest "+N more on the dungeon map"   -- group = "Marks" / "Reserve" / "BoE": that list in place of the loot

-- a dungeon whose door is in the other faction's capital isn't "for you" (memory: never show the other faction's towns)
local ALLIANCE_CITY = { [1453] = true, [1455] = true, [1457] = true }
local HORDE_CITY = { [1454] = true, [1456] = true, [1458] = true }
local function otherFaction(d)
    local j = J()
    local at = j and j.EntranceOf and safe(j.EntranceOf, j, d.name)
    local map = at and at[1] and at[1][1]
    if not map then return false end
    local mine = UnitFactionGroup and UnitFactionGroup("player")
    return (mine == "Horde" and ALLIANCE_CITY[map]) or (mine == "Alliance" and HORDE_CITY[map]) or false
end
local function range(d)
    local lo, hi = tostring(d.lv or ""):match("(%d+)%-(%d+)")
    return tonumber(lo) or d.min or 0, tonumber(hi) or (d.min or 0) + 10
end
-- quests in your log per dungeon (VoidDungeon:DungeonOfQuest)
local function logCounts()
    local j, out = J(), {}
    local n = safe(C_QuestLog.GetNumQuestLogEntries) or 0
    for i = 1, n do
        local info = safe(C_QuestLog.GetInfo, i)
        local qid = info and not info.isHeader and info.questID
        local d = qid and j.DungeonOfQuest and safe(j.DungeonOfQuest, j, qid)
        if d then out[d] = out[d] or {}; out[d][#out[d] + 1] = info.title end
    end
    return out
end

-- For you now: the one you're in, then fitting ones (quests in your log first, then the closest to your level)
local function forYou(logs)
    local j, lvl = J(), UnitLevel("player") or 1
    local list, seen = {}, {}
    if j.inside then list[1] = j.inside; seen[j.inside] = true end
    local fits = {}
    for _, d in ipairs(j.dungeons or {}) do
        local lo, hi = range(d)
        -- not a raid nobody can enter yet (seen live 12-28: Molten Core and Blackwing Lair were "for you" at 60)
        local closed = j.IsClosed and j:IsClosed(d.name)
        if not seen[d] and not closed and lvl >= lo - 2 and lvl <= hi and not otherFaction(d) then fits[#fits + 1] = d end
    end
    table.sort(fits, function(a, b)
        local la, lb = logs[a.name] and #logs[a.name] or 0, logs[b.name] and #logs[b.name] or 0
        if (la > 0) ~= (lb > 0) then return la > 0 end
        local da, db = math.abs(range(a) - lvl), math.abs(range(b) - lvl)
        if da ~= db then return da < db end
        return a.name < b.name
    end)
    for _, d in ipairs(fits) do if #list < 4 then list[#list + 1] = d end end
    return list
end

-- the dungeon guide's lines for one tab; loot: only what your class can wear or wield (VoidQuest's Book rule), bosses
-- with nothing left dropped
local function lines(tab)
    local out = {}
    local ok, err = pcall(SH().Build, tab, out)
    if not ok then return { { text = "|cffff5555" .. tostring(err) .. "|r" } } end
    if tab ~= "Loot" then return out end
    local B = _G.VoidQuest and _G.VoidQuest.Book
    local can = B and B.CanUse
    local kept, head = {}, nil
    for _, e in ipairs(out) do
        if e.head then head = e
        elseif e.item then
            if not can or can(e.item) then
                if head then kept[#kept + 1] = head; head = nil end
                kept[#kept + 1] = e
            end
        elseif e.back then kept[#kept + 1] = e end
    end
    if #kept == 0 then kept[1] = { text = "Nothing here your class can wear or wield.", r = 0.6, g = 0.66, b = 0.74 } end
    return kept
end

----------------------------------------------------------------------
-- The dungeon card: ONE piece of code for the Dungeons tab (wide: quests | loot side by side, boss chips) and the map's
-- Dungeons view (narrow, beside the dungeon map: everything in one list; the picked mockups "Dungeons: one card" and
-- "Map: Dungeons beside the map", the user 12-28: "make it more organized, like we're doing with all the other stuff").
-- ns.DungeonCard.New(parent, narrow) -> card; card:Render(keep) draws the open dungeon (VoidDungeon.cur).
----------------------------------------------------------------------
local Card = {}
ns.DungeonCard = Card
-- the dungeons "for you now" (the one you're in, then your level and faction, quests in your log first): the map's
-- Dungeons view opens on the first when nothing is picked yet
function Card.ForYou() return forYou(logCounts()) end
local GROUPS = { { "BoE", "BoE rolls" }, { "Reserve", "Soft reserve" }, { "Marks", "Marking" } }

local function headLine(col, fs)
    local l = col:CreateTexture(nil, "ARTWORK"); l:SetTexture("Interface\\Buttons\\WHITE8X8")
    l:SetVertexColor(K.A[1], K.A[2], K.A[3], 0.18); l:SetPoint("TOPLEFT", fs, "BOTTOMLEFT", 0, -4); l:SetPoint("RIGHT", col, "RIGHT")
    K.Hairline(l, "h")
end

-- the bosses as the dungeon guide's route lists them ("4) Spirestone Butcher (Rare)"): hover lights one on the map,
-- a click picks it (its loot and tips follow)
local function bossLines()
    local out = {}
    for _, e in ipairs(lines("Path")) do
        if not e.head and type(e.text) == "string" and e.text:gsub("|c%x%x%x%x%x%x%x%x", ""):match("^%s*%d+%)") then out[#out + 1] = e end
    end
    return out
end

function Card.New(parent, narrow)
    local C = { narrow = narrow, group = nil }
    local function redraw(keep) if C.onChange then C.onChange(keep) else C:Render(keep) end end
    local function lineRow(r)
        r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        r:SetHighlightTexture("Interface\\Buttons\\WHITE8X8")
        r:GetHighlightTexture():SetVertexColor(K.A[1], K.A[2], K.A[3], 0.10)
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(15, 15); r.icon:SetPoint("LEFT", 2, 0)
        r.prog = K.Text(r, "GameFontHighlightSmall"); r.prog:SetPoint("RIGHT", -4, 0); r.prog:SetJustifyH("RIGHT")
        r.title = K.Text(r, "GameFontHighlight"); r.title:SetWordWrap(false)
        r:SetScript("OnEnter", function(s) if s.e and not s.e.head then SH().Enter(s) end end)
        r:SetScript("OnLeave", function() SH().Leave() end)
        r:SetScript("OnClick", function(s, button)
            if not s.e or s.e.head then return end
            SH().Click(s, button)
            C_Timer.After(0, function() redraw(true) end)   -- a chain opened, a boss picked: redraw
        end)
    end
    local function lineFill(r, e)
        r.e = e
        r.title:ClearAllPoints()
        r.title:SetPoint("RIGHT", r.prog, "LEFT", -4, 0)
        if e.head then
            r.icon:Hide()
            r.title:SetPoint("LEFT", 2, 0)
            r.title:SetText((e.big and K.ICE or K.GREY) .. e.head .. "|r")
            r.prog:SetText("")
            return
        end
        if e.icon then
            r.icon:SetTexture(e.icon); r.icon:Show()
            r.title:SetPoint("LEFT", r.icon, "RIGHT", 4, 0)
        else
            r.icon:Hide()
            r.title:SetPoint("LEFT", 2, 0)
        end
        r.title:SetText(e.text or "")
        r.title:SetTextColor(e.r or 1, e.g or 1, e.b or 1)
        r.prog:SetText(e.right or "")
    end

    -- the card itself: name, where, what's yours, the gold "Go to the entrance"
    C.card = CreateFrame("Frame", nil, parent)
    C.card:SetPoint("TOPLEFT"); C.card:SetPoint("TOPRIGHT"); C.card:SetHeight(narrow and 128 or 104)
    K.Box(C.card, K.CARD, { K.A[1], K.A[2], K.A[3], 0.85 }, 14, true)
    C.name = K.Text(C.card, narrow and "GameFontNormalLarge" or "GameFontNormalHuge"); C.name:SetPoint("TOPLEFT", narrow and 14 or 18, narrow and -12 or -14)
    C.name:SetPoint("RIGHT", narrow and -14 or -210, 0); C.name:SetWordWrap(false); C.name:SetTextColor(0.92, 0.94, 0.96)
    C.where = K.Text(C.card, "GameFontHighlightSmall"); C.where:SetPoint("TOPLEFT", C.name, "BOTTOMLEFT", 0, -6)
    C.where:SetPoint("RIGHT", narrow and -14 or -210, 0); C.where:SetWordWrap(false); C.where:SetTextColor(K.DIM[1], K.DIM[2], K.DIM[3])
    C.yours = K.Text(C.card, "GameFontHighlight"); C.yours:SetPoint("TOPLEFT", C.where, "BOTTOMLEFT", 0, -8)
    C.yours:SetPoint("RIGHT", narrow and -14 or -210, 0); C.yours:SetWordWrap(false)
    C.go = K.GoldButton(C.card, "Go to the entrance", 180, narrow and 30 or 34, function()
        local j = J()
        -- inside, with a next boss: the live box leads there (Card.Render set C.boss)
        if C.boss and j and j.GoBoss then j:GoBoss(C.boss) return end
        if j and j.cur and j.GoEntrance then
            local ok, why = j:GoEntrance(j.cur)
            if not ok and why and j.Print then j:Print(j.cur.name .. ": " .. tostring(why)) end
        end
    end)
    if narrow then
        C.go:ClearAllPoints(); C.go:SetPoint("BOTTOMLEFT", 14, 12); C.go:SetPoint("BOTTOMRIGHT", -14, 12)
    else
        C.go:SetPoint("TOPRIGHT", -16, -16)
        C.mapBtn = K.Button(C.card, "Open the dungeon map", 180, function() local j = J(); if j and j.cur then j:Open(j.cur) end end)
        C.mapBtn:SetHeight(24); C.mapBtn:SetPoint("TOPRIGHT", C.go, "BOTTOMRIGHT", 0, -8)
    end

    -- in a group: marking, soft reserves, BoE rolls (each shows its list in place of the loot; again = back)
    C.groupRow = CreateFrame("Frame", nil, parent); C.groupRow:SetSize(250, 22)
    C.groupBtns = {}
    local prev
    for _, g in ipairs(GROUPS) do
        local b = K.Button(C.groupRow, g[2], 80, function(s)
            C.group = (C.group ~= s.key) and s.key or nil
            if C.lList then C.lList.off = 0 end
            if C.list then C.list.off = 0 end
            redraw()
        end)
        b:SetHeight(20); b.key = g[1]
        b:SetPoint("TOPRIGHT", prev or C.groupRow, prev and "TOPLEFT" or "TOPRIGHT", prev and -4 or 0, 0)
        C.groupBtns[#C.groupBtns + 1] = b
        prev = b
    end

    C.body = CreateFrame("Frame", nil, parent)
    if narrow then
        -- one list: Bosses in order, a picked boss's tips, Your quests here, Loot you can use (or the group list)
        C.groupRow:SetPoint("TOPRIGHT", C.card, "BOTTOMRIGHT", 0, -8)
        C.body:SetPoint("TOPLEFT", C.card, "BOTTOMLEFT", 0, -10); C.body:SetPoint("BOTTOMRIGHT", 0, 16)
        C.list = K.List(C.body, 20, lineRow, lineFill)
        C.list:SetAllPoints()
        C.foot = K.Text(parent, "GameFontDisableSmall", "Hover a boss: lights it on the map  ·  click: its tips and loot")
        C.foot:SetPoint("BOTTOMLEFT", 2, 0); C.foot:SetPoint("RIGHT", -2, 0); C.foot:SetWordWrap(false)
    else
        -- columns: quests | loot (or a group list) + bosses
        C.body:SetPoint("TOPLEFT", C.card, "BOTTOMLEFT", 0, -14); C.body:SetPoint("BOTTOMRIGHT", 0, 22)
        local colL = CreateFrame("Frame", nil, C.body); colL:SetPoint("TOPLEFT"); colL:SetPoint("BOTTOMLEFT"); colL:SetPoint("RIGHT", C.body, "CENTER", -8, 0)
        local colR = CreateFrame("Frame", nil, C.body); colR:SetPoint("TOPRIGHT"); colR:SetPoint("BOTTOMRIGHT"); colR:SetPoint("LEFT", C.body, "CENTER", 8, 0)
        C.qHead = K.Text(colL, "GameFontNormalSmall"); C.qHead:SetPoint("TOPLEFT", 2, 0); headLine(colL, C.qHead)
        C.qList = K.List(colL, 20, lineRow, lineFill)
        C.qList:SetPoint("TOPLEFT", 0, -20); C.qList:SetPoint("BOTTOMRIGHT")
        C.lHead = K.Text(colR, "GameFontNormalSmall"); C.lHead:SetPoint("TOPLEFT", 2, 0); headLine(colR, C.lHead)
        C.groupRow:SetParent(colR); C.groupRow:SetPoint("TOPRIGHT", 0, 4)
        C.bossBox = CreateFrame("Frame", nil, colR); C.bossBox:SetPoint("BOTTOMLEFT"); C.bossBox:SetPoint("BOTTOMRIGHT"); C.bossBox:SetHeight(58)
        C.bHead = K.Text(colR, "GameFontNormalSmall", K.ICE .. "BOSSES, IN ORDER|r"); C.bHead:SetPoint("BOTTOMLEFT", C.bossBox, "TOPLEFT", 2, 8)
        headLine(colR, C.bHead)
        C.lList = K.List(colR, 20, lineRow, lineFill)
        C.lList:SetPoint("TOPLEFT", 0, -20); C.lList:SetPoint("BOTTOMRIGHT", C.bossBox, "TOPRIGHT", 0, 30)
        C.chips = {}
        function C.MakeChip()
            local c = CreateFrame("Frame", nil, C.bossBox); c:SetSize(100, 22)
            K.Box(c, K.ROW, { K.A[1], K.A[2], K.A[3], 0.3 }, 11)
            c.badge = CreateFrame("Frame", nil, c); c.badge:SetSize(16, 16); c.badge:SetPoint("LEFT", 3, 0)
            K.Box(c.badge, K.FIELD, { K.A[1], K.A[2], K.A[3], 0.7 }, 8)
            c.n = K.Text(c.badge, "GameFontHighlightSmall"); c.n:SetPoint("CENTER"); c.n:SetTextColor(K.A[1], K.A[2], K.A[3])
            c.t = K.Text(c, "GameFontHighlightSmall"); c.t:SetPoint("LEFT", c.badge, "RIGHT", 6, 0)
            c:Hide()
            return c
        end
        C.foot = K.Text(parent, "GameFontDisableSmall", "Tips and the full route are on the dungeon map. In a group: marking, soft reserves and BoE rolls (top right of the loot).")
        C.foot:SetPoint("BOTTOMLEFT", 2, 2); C.foot:SetPoint("RIGHT", -2, 0)
    end
    C.Render = Card.Render
    return C
end

-- the boss chips (wide card): at most BOSS_ROWS rows (Codex Sol 12-28: a big dungeon overflowed onto the footer); the rest
-- is one "+N more" chip. The box grows with its rows and the loot list above makes room.
local function chips(C, bosses)
    for i = #C.chips + 1, #bosses + 1 do C.chips[i] = C.MakeChip() end
    for _, chip in ipairs(C.chips) do chip:Hide() end
    local x, row, w = 0, 1, C.bossBox:GetWidth() or 300
    if w <= 0 then w = 300 end
    local placed = {}   -- { chip, x } on the last row, so "+N more" can take a boss's place when it doesn't fit after it
    for i, b in ipairs(bosses) do
        local chip = C.chips[i]
        chip.badge:Show()
        chip.n:SetText(b[1] ~= "" and b[1] or tostring(i))
        chip.t:SetText(b[2])
        chip:SetWidth(chip.t:GetStringWidth() + 36)
        local wrapped = false
        if x > 0 and x + chip:GetWidth() > w then x = 0; row = row + 1; wrapped = true end
        if wrapped and row <= BOSS_ROWS then placed = {} end   -- (a new row: only its chips count)
        -- the last row keeps room for the "+N more" chip when more follow
        local more = #bosses - i
        if row > BOSS_ROWS or (row == BOSS_ROWS and more > 0 and x + chip:GetWidth() + 6 + 150 > w) then
            -- this boss and the rest go in "+N more", after the last row's chips. It used to go back to the row's start
            -- when this boss had wrapped past the last row, right on top of a boss (seen live 12-28, Lower Blackrock Spire).
            local rest = C.chips[#bosses + 1]
            local left = #bosses - i + 1
            rest.badge:Hide()
            if row > BOSS_ROWS then row = BOSS_ROWS; x = placed[#placed] and (placed[#placed].x + placed[#placed].chip:GetWidth() + 6) or 0 end
            rest.t:SetText(("+%d more on the dungeon map"):format(left))
            rest:SetWidth(rest.t:GetStringWidth() + 20)
            -- no room after the last boss: it joins the "more"
            while #placed > 0 and x + rest:GetWidth() > w do
                local last = table.remove(placed)
                last.chip:Hide()
                x, left = last.x, left + 1
                rest.t:SetText(("+%d more on the dungeon map"):format(left))
                rest:SetWidth(rest.t:GetStringWidth() + 20)
            end
            rest:ClearAllPoints(); rest:SetPoint("TOPLEFT", C.bossBox, "TOPLEFT", x, -(row - 1) * 28)
            rest:Show()
            break
        end
        chip:ClearAllPoints(); chip:SetPoint("TOPLEFT", C.bossBox, "TOPLEFT", x, -(row - 1) * 28)
        chip:Show()
        placed[#placed + 1] = { chip = chip, x = x }
        x = x + chip:GetWidth() + 6
    end
    C.bossBox:SetHeight(#bosses > 0 and (row * 28) or 1)
    C.bHead:SetShown(#bosses > 0)
end

function Card.Render(C, keep, logs)
    local j, H = J(), SH()
    if not (j and H) then return end
    local cur = j.cur
    C.card:SetShown(cur ~= nil)
    C.body:SetShown(cur ~= nil)
    C.foot:SetShown(cur ~= nil)
    if not cur then C.groupRow:Hide() return end
    logs = logs or logCounts()
    local bosses = (H.Bosses and H.Bosses()) or {}
    C.name:SetText(cur.name)
    C.where:SetText(("%s  ·  levels %s  ·  %d boss%s"):format(cur.loc or "", cur.lv or "?", #bosses, #bosses == 1 and "" or "es"))
    local inLog = logs[cur.name] or {}
    local all = j.QuestsOf and j:QuestsOf(cur.name) or {}
    local more = math.max(0, #all - #inLog)
    if #inLog > 0 then
        C.yours:SetText(("|cffffd100%s|r%s"):format(#inLog == 1 and (inLog[1] .. " is in your log") or (#inLog .. " of its quests are in your log"),
            more > 0 and ("  ·  %d more quest%s here"):format(more, more == 1 and "" or "s") or ""))
    elseif #all > 0 then
        C.yours:SetText(("%d quest%s here"):format(#all, #all == 1 and "" or "s"))
    else
        C.yours:SetText(K.GREY .. "No quests known for it|r")
    end
    -- inside a live dungeon: the gold button leads to the next boss (the live box's walked line), else to the entrance
    local bossName, bossNpc
    if j.inside == cur and j.NextBoss then bossName, bossNpc = j:NextBoss() end
    C.boss = bossNpc
    C.go:SetLabel(bossName and ("Go to " .. bossName) or "Go to the entrance")
    if not C.narrow then C.go:SetWidth(math.max(180, C.go.text:GetStringWidth() + 32)) end
    C.go:SetShown(bossName ~= nil or (j.EntranceOf and j:EntranceOf(cur.name) ~= nil))
    if j.inside == cur then C.where:SetText(C.where:GetText() .. "  ·  |cff73d973you're inside|r") end

    local inGroup = IsInGroup and IsInGroup()
    C.groupRow:SetShown(inGroup and true or false)
    if not inGroup then C.group = nil end
    for _, b in ipairs(C.groupBtns) do
        K.Recolor(b, C.group == b.key and K.SEL or K.ROW, { K.A[1], K.A[2], K.A[3], C.group == b.key and 1 or 0.55 })
    end
    local right = lines(C.group or "Loot")
    local rightHead = C.group and C.group:upper() or "LOOT YOU CAN USE"

    if C.narrow then
        local data = {}
        local function section(head, rows)
            if #rows == 0 then return end
            data[#data + 1] = { head = head, big = true }
            for _, e in ipairs(rows) do data[#data + 1] = e end
        end
        section("BOSSES, IN ORDER", bossLines())
        if j.sel then section("TIPS", lines("Tips")) end
        section("YOUR QUESTS HERE", lines("Quests"))
        section(rightHead, right)
        -- the group row sits between the card and the list
        C.body:ClearAllPoints()
        C.body:SetPoint("TOPLEFT", C.card, "BOTTOMLEFT", 0, inGroup and -36 or -10); C.body:SetPoint("BOTTOMRIGHT", 0, 16)
        C.list:SetData(data, keep)
    else
        C.qHead:SetText(K.ICE .. "YOUR QUESTS HERE|r")
        C.qList:SetData(lines("Quests"), keep)
        C.lHead:SetText(K.ICE .. rightHead .. "|r")
        C.lList:SetData(right, keep)
        chips(C, bosses)
    end
end

----------------------------------------------------------------------
-- the page
----------------------------------------------------------------------
local function Render(keep)
    if not (P and P:IsVisible()) then return end
    local j, H = J(), SH()
    if not (j and H) then return end
    local logs = logCounts()
    local mine = forYou(logs)
    if not j.cur and mine[1] then j:Show(mine[1]) end

    -- left
    local left = { { header = "For you now" } }
    for _, d in ipairs(mine) do left[#left + 1] = { d = d, card = true } end
    left[#left + 1] = { toggle = true }
    if V.allOpen then
        local bracket
        for _, d in ipairs(j.dungeons or {}) do
            local b = math.floor((d.min or 0) / 10) * 10
            if b ~= bracket then bracket = b; left[#left + 1] = { header = ("Level %d-%d"):format(b, b + 9), small = true } end
            left[#left + 1] = { d = d }
        end
    end
    P.left.logs = logs
    P.tree:SetData(left, true)
    P.c:Render(keep, logs)
end

local function Build(host)
    P = CreateFrame("Frame", nil, host)
    P:SetAllPoints()

    -- left: For you now, then the folded full list
    P.left = CreateFrame("Frame", nil, P)
    P.left:SetPoint("TOPLEFT", 8, -8); P.left:SetPoint("BOTTOMLEFT", 8, 8); P.left:SetWidth(250)
    K.Box(P.left, K.PANEL, K.EDGE, 12)
    P.tree = K.List(P.left, 36, function(b)
        b.box = CreateFrame("Frame", nil, b); b.box:SetPoint("TOPLEFT", 0, -2); b.box:SetPoint("BOTTOMRIGHT", 0, 2)
        b.box:SetFrameLevel(b:GetFrameLevel())
        K.Box(b.box, K.CARD, K.EDGE, 9)
        b.text = K.Text(b, "GameFontHighlight"); b.text:SetPoint("TOPLEFT", 10, -6); b.text:SetPoint("RIGHT", -44, 0); b.text:SetWordWrap(false)
        b.lv = K.Text(b, "GameFontDisableSmall"); b.lv:SetPoint("TOPRIGHT", -10, -7)
        b.sub = K.Text(b, "GameFontHighlightSmall"); b.sub:SetPoint("BOTTOMLEFT", 10, 6); b.sub:SetPoint("RIGHT", -10, 0); b.sub:SetWordWrap(false)
        b:SetScript("OnClick", function(s)
            local it = s.item
            if not it then return end
            if it.toggle then V.allOpen = not V.allOpen; Render() return end
            if it.d then J():Show(it.d); P.c.group = nil; P.c.qList.off, P.c.lList.off = 0, 0; Render() end
        end)
    end, function(b, it)
        local cur = J().cur
        b.lv:SetText(""); b.sub:SetText(""); b.text:ClearAllPoints()
        if it.header then
            b:EnableMouse(false); b.box:Hide()
            b.text:SetPoint("BOTTOMLEFT", 6, 4)
            b.text:SetText((it.small and K.GREY or K.ICE) .. it.header:upper() .. "|r")
            return
        end
        b:EnableMouse(true)
        if it.toggle then
            b.box:Show(); K.Recolor(b.box, K.ROW, K.EDGE)
            b.text:SetPoint("LEFT", 10, 0); b.text:SetPoint("RIGHT", -10, 0)
            b.text:SetText("|cffc2cfdd" .. "All dungeons and raids  " .. "|r" .. (V.allOpen and K.ARROW_DOWN or K.ARROW_RIGHT))
            return
        end
        local d, sel = it.d, cur == it.d
        b.box:SetShown(it.card or sel)
        K.Recolor(b.box, sel and K.SEL or K.CARD, sel and { K.A[1], K.A[2], K.A[3], 0.9 } or K.EDGE)
        b.text:SetPoint("TOPLEFT", 10, it.card and -6 or -13); b.text:SetPoint("RIGHT", -44, 0)
        b.text:SetText((sel and "|cffe9eef5" or "|cffd8e0ea") .. d.name .. "|r")
        b.lv:SetText(d.lv or "")
        if it.card then
            local logs = P.left.logs or {}
            local n = logs[d.name] and #logs[d.name] or 0
            local inside = J().inside == d
            b.sub:SetText(inside and "|cff73d973You're inside|r"
                or n > 0 and ("%s  ·  |cffffd100%d quest%s in your log|r"):format(d.loc or "", n, n == 1 and "" or "s")
                or (d.loc or ""))
        end
    end)
    P.tree:SetPoint("TOPLEFT", 8, -8); P.tree:SetPoint("BOTTOMRIGHT", -6, 8)

    -- right: the card (the same one the map's Dungeons view shows)
    P.right = CreateFrame("Frame", nil, P)
    P.right:SetPoint("TOPLEFT", P.left, "TOPRIGHT", 14, 0); P.right:SetPoint("BOTTOMRIGHT", -8, 8)
    P.c = Card.New(P.right, false)
    P.c.onChange = function(keep) Render(keep) end
    -- (tests and older readers: the card's parts under their old names)
    P.card, P.cols, P.name, P.where, P.yours, P.go, P.mapBtn = P.c.card, P.c.body, P.c.name, P.c.where, P.c.yours, P.c.go, P.c.mapBtn
    P.qList, P.lList, P.group, P.groupBtns, P.bossBox, P.chips, P.foot = P.c.qList, P.c.lList, P.c.groupRow, P.c.groupBtns, P.c.bossBox, P.c.chips, P.c.foot
    P.MakeChip = function() return P.c.MakeChip() end

    P:SetScript("OnShow", function() Render() end)
    K.LiveEvents(P, { "QUEST_ACCEPTED", "QUEST_REMOVED", "GROUP_ROSTER_UPDATE", "PLAYER_LEVEL_UP" }, function() Render(true) end, 0.5)
    -- VoidDungeon's own changes (a dungeon entered, a boss picked on the map, loot loaded): redraw while open
    J():OnChange(function(what)
        if not (P and P:IsVisible()) then return end
        Render(what ~= "dungeon" and what ~= "map")
    end)
    return P
end

ns.RegisterPage("VoidDungeon", {
    available = function() local j = J(); return j ~= nil and j.dungeons ~= nil and SH() ~= nil end,
    sections = { { key = "dungeons", label = "Dungeons", build = Build } },
})
