----------------------------------------------------------------------
-- VoidHub page: VoidQuest > Legacy (WoW Forever). Your Legacy points, the perks you want and the quickest way there.
-- Everything comes from VoidQuest.Legacy (VoidQuest/Legacy.lua): State, Plan, Suggest, ToggleGoal, Go.
--   head   points earned (account) / this character's cap / unspent, and your goal in one line
--   list   Your goal: the buy order  |  Quickest points for you: open challenges, easiest first (click: the way)
--          |  Perks: click one to add it to your goal or take it off
-- The user, 2026-11-28: "i need to know the quickest way to get to things ... the quickest and easiest way".
----------------------------------------------------------------------
local ns = _G.VoidHubWin
if not ns or ns.skip then return end   -- another Void addon's copy of VoidHub runs the window (and retail: no hub, Sol)
local K = ns.Kit
local function L() local q = _G.VoidQuest; return q and q.Legacy end
local CYAN, GOLD, GREEN, GREY, ORANGE = "|cff8fd6ff", "|cffffd200", "|cff66ff66", "|cff8c8c9e", "|cffff9944"
local TREE_SHORT = { [1187] = "Profs", [1188] = "Adventure", [1189] = "Progress" }

local function headText(Lg, s, p)
    if not s then return CYAN .. "Legacy|r  " .. GREY .. "WoW Forever's Legacy points (not on this game)|r" end
    local line1 = (CYAN .. "Legacy|r  " .. GREY .. "your points and the quickest way to the perks you want|r\n")
        .. ("%s%d|r earned on your account  " .. GREY .. "\194\183|r  this character uses up to %d  " .. GREY .. "\194\183|r  %s%d unspent|r  " .. GREY .. "\194\183  %d of %d earnable|r")
            :format(GOLD, s.earned, s.cap, s.unspent > 0 and GREEN or GREY, s.unspent, s.earned, s.accountMax)
    local names = {}
    -- the quest guide's per-character data: VoidMap's while VoidMap runs it (0.5+), else the old VoidQuest's own
    local M = rawget(_G, "VoidMap")
    local qc = (type(M) == "table" and type(M.partRunning) == "table" and M.partRunning.quest and not M.oldQuest) and rawget(_G, "VoidMapQuestCharDB") or rawget(_G, "VoidQuestCharDB")
    for id in pairs(qc and qc.legacyGoals or {}) do
        local n = s.nodes[id]
        if n then names[#names + 1] = n.name end
    end
    table.sort(names)
    local line2
    if #names == 0 then
        line2 = GREY .. "No goal yet: click perks below to pick what you want." .. "|r"
    elseif p.need == 0 then
        line2 = GREEN .. "Goal reached: " .. table.concat(names, ", ") .. "|r"
    else
        line2 = ("Goal: %s  " .. GREY .. "\194\183|r  %s%d point%s to buy|r%s"):format(table.concat(names, ", "), GOLD, p.need, p.need == 1 and "" or "s",
            p.earnMore > 0 and ("  " .. GREY .. "\194\183|r  " .. ORANGE .. p.earnMore .. " still to earn|r") or ("  " .. GREEN .. "you have the points: buy them at the Legacy window|r"))
        if p.overCap then line2 = line2 .. "\n" .. ORANGE .. ("That's more than this character's %d-point cap: drop a perk from the goal.|r"):format(s.cap) end
    end
    return line1 .. "\n" .. line2
end

local function rows(Lg, s, p)
    if not s then return { { a = GREY .. "Legacy points exist on WoW Forever only.|r" } } end
    local out = {}
    local function head(t) out[#out + 1] = { a = CYAN .. t .. "|r" } end
    -- 1. the goal's buy order
    if #p.steps > 0 then
        head("Your goal: buy in this order")
        for i, st in ipairs(p.steps) do
            if st.filler then
                out[#out + 1] = { t = ("%d."):format(i), a = ("%d point%s anywhere in %s"):format(st.count, st.count == 1 and "" or "s", st.tree),
                    b = GREY .. st.why .. "|r" }
            else
                local n = st.node
                out[#out + 1] = { t = ("%d."):format(i), a = ("%s  %s%d -> %d|r"):format(n.name, GOLD, st.from, st.to),
                    b = GREY .. n.treeName .. (n.desc and ("  \194\183 " .. n.desc) or "") .. "|r", tip = n.desc }
            end
        end
    end
    -- 2. the quickest points
    local sug = Lg.Suggest()
    if #sug > 0 then
        head(("Quickest points: %d open, rough times"):format(#sug))   -- (the long one was cut off in its column, seen 2026-11-29)
        for _, e in ipairs(sug) do
            local col = e.label == "short" and GREEN or e.label == "an evening" and GOLD or e.label == "a few evenings" and ORANGE or GREY
            out[#out + 1] = { t = col .. e.label .. "|r", a = e.a.name .. GREY .. ("  +%d|r"):format(e.a.points or 1),
                b = e.why .. GREY .. "  \194\183 " .. (e.tags or "") .. (e.go and "  \194\183 click: the way there" or "") .. "|r",
                tip = e.a.desc .. "\n" .. e.why .. (e.go and "\nClick: the way there." or ""),
                onClick = e.go and function() Lg.Go(e) end or nil }
        end
    end
    -- 3. every perk: click to make it a goal (or not)
    head("Perks: click one to add it to your goal or take it off")
    for _, t in ipairs(s.trees) do
        for _, n in ipairs(t.nodes) do
            local goal = Lg.IsGoal(n.id)
            local rank = (n.rank >= n.max and GREEN or n.rank > 0 and GOLD or GREY) .. n.rank .. "/" .. n.max .. "|r"
            local gate = n.gate > 0 and (ORANGE .. ("  needs %d more in %s"):format(n.gate, t.name) .. "|r") or ""
            local after = n.after and s.nodes[n.after] and (GREY .. "  after " .. s.nodes[n.after].name .. "|r") or ""
            out[#out + 1] = { t = TREE_SHORT[t.id] or t.name, a = (goal and (GOLD .. "\226\152\133 |r") or "") .. n.name .. "  " .. rank,
                b = (n.desc or "") .. gate .. after, tip = (n.desc or "") .. "\nClick: " .. (goal and "take it off your goal." or "add it to your goal."),
                onClick = function() Lg.ToggleGoal(n.id) end }
        end
    end
    return out
end

function ns.LegacyBuild(host)
    local P = CreateFrame("Frame", nil, host)
    P:SetAllPoints()
    P.head = K.Text(P, "GameFontHighlight"); P.head:SetPoint("TOPLEFT", 16, -12); P.head:SetPoint("RIGHT", -16, 0)
    P.head:SetJustifyH("LEFT"); P.head:SetSpacing(3)
    P.list = K.List(P, 22, function(r)
        r.bg = r:CreateTexture(nil, "BACKGROUND"); r.bg:SetAllPoints()
        r.t = K.Text(r, "GameFontDisableSmall"); r.t:SetPoint("LEFT", 6, 0); r.t:SetWidth(84); r.t:SetJustifyH("LEFT")
        r.a = K.Text(r, "GameFontHighlight"); r.a:SetPoint("LEFT", 94, 0); r.a:SetWidth(250); r.a:SetJustifyH("LEFT"); r.a:SetWordWrap(false)
        r.b = K.Text(r, "GameFontHighlightSmall"); r.b:SetPoint("LEFT", 350, 0); r.b:SetPoint("RIGHT", -6, 0); r.b:SetJustifyH("LEFT"); r.b:SetWordWrap(false)
        r:SetScript("OnEnter", function(s)
            local it = s.item
            if it and it.tip and it.tip ~= "" then
                GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:AddLine(it.a or "", 1, 1, 1)
                GameTooltip:AddLine(it.tip, 0.8, 0.8, 0.8, true); GameTooltip:Show()
            end
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
        r:SetScript("OnClick", function(s) if s.item and s.item.onClick then s.item.onClick() end end)
    end, function(r, it, i)
        r.bg:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.035 or 0)
        r.t:SetText(it.t or ""); r.a:SetText(it.a or ""); r.b:SetText(it.b or "")
    end)
    local function render()
        if not P:IsVisible() then return end
        local Lg = L()
        if not Lg then P.head:SetText(CYAN .. "Legacy|r  " .. GREY .. "needs VoidMap's quest guide|r"); P.list:SetData({}, true) return end
        -- the trees are read once per redraw (Codex 2026-11-28)
        local s, p
        if Lg.Available() then
            local okS, st = pcall(Lg.State)
            if okS then s = st; local okP, pl = pcall(Lg.Plan, s); p = okP and pl or nil end
        end
        if s and not p then s = nil end
        local ok, head = pcall(headText, Lg, s, p)
        P.head:SetText(ok and head or (CYAN .. "Legacy|r"))
        local n = select(2, P.head:GetText():gsub("\n", "")) + 1
        P.list:ClearAllPoints()
        P.list:SetPoint("TOPLEFT", 8, -(20 + n * 16)); P.list:SetPoint("BOTTOMRIGHT", -12, 10)
        local ok2, items = pcall(rows, Lg, s, p)
        P.list:SetData(ok2 and items or { { a = GREY .. "couldn't read your Legacy state right now|r" } }, true)
    end
    P:SetScript("OnShow", render)
    local Lg = L()
    if Lg then
        local prev = Lg.OnChange
        Lg.OnChange = function() if prev then pcall(prev) end render() end
    end
    return P
end
