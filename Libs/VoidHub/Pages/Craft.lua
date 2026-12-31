----------------------------------------------------------------------
-- VoidHub page for VoidCraft (Professions > Crafting), 2026-12-11:
--   Trade chat  crafting adverts from Trade chat, newest first (VoidCraft.List): Selling / Wanted / All and one filter
--               per profession; a row = the player's own line, the professions in it, how long ago, icons for what
--               they linked (hover = tooltip, Shift-click = into chat); click a row = whisper them. Session only.
--   My crafts   every recipe you know, per profession (VoidCraft.Mine, read when you open a profession window):
--               what it makes and its mats; a button opens the profession window to (re)read it.
----------------------------------------------------------------------
local ns = _G.VoidHubWin
if not ns or ns.skip then return end   -- another Void addon's copy of VoidHub runs the window
local K = ns.Kit

local function VC() return _G.VoidCraft end
local function shortName(n) return (tostring(n):match("^([^%-]+)") or tostring(n)) end
local function ago(t)
    local s = time() - (t or 0)
    if s < 60 then return "now" end
    if s < 3600 then return ("%dm"):format(math.floor(s / 60)) end
    if s < 86400 then return ("%dh"):format(math.floor(s / 3600)) end
    return ("%dd"):format(math.floor(s / 86400))
end
local function whisper(name)
    if ChatFrameUtil and ChatFrameUtil.SendTell then ChatFrameUtil.SendTell(name)
    elseif ChatFrame_SendTell then ChatFrame_SendTell(name) end
end

----------------------------------------------------------------------
-- Trade chat
----------------------------------------------------------------------
local TP
local tfilter = { kind = "sell", prof = false }

local function linkIcon(l)
    local id = tonumber((l.data or ""):match("^(%d+)"))
    if not id then return nil end
    if l.kind == "item" then return C_Item.GetItemIconByID(id) end
    if (l.kind == "enchant" or l.kind == "spell") and C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(id) end
end

local function TradeRender()
    if not (TP and TP:IsVisible()) then return end
    local C = VC()
    local list = C.List({ kind = tfilter.kind or nil, prof = tfilter.prof or nil })
    TP.list:SetData(list, true)
    TP.kinds:Select(tfilter.kind or "all")
    TP.profs:Select(tfilter.prof or "any")
    TP.count:SetText(("|cff8c8c9e%d shown · %d in the last hour|r"):format(#list, #C.List({})))
    TP.empty:SetShown(#list == 0)
end

local function TradeBuild(host)
    TP = CreateFrame("Frame", nil, host)
    TP:SetAllPoints()
    TP.kinds = K.Segments(TP, { { "sell", "Selling" }, { "want", "Wanted" }, { "all", "All" } }, 80, function(k)
        tfilter.kind = (k ~= "all") and k or false
        TradeRender()
    end)
    TP.kinds[1]:SetPoint("TOPLEFT", 12, -8)
    TP.count = K.Text(TP, "GameFontHighlightSmall"); TP.count:SetPoint("TOPRIGHT", -16, -12)
    local defs = { { "any", "Any" } }
    for _, p in ipairs(VC().PROFS) do defs[#defs + 1] = { p.key, p.key } end
    TP.profs = K.Segments(TP, defs, 100, function(k)
        tfilter.prof = (k ~= "any") and k or false
        TradeRender()
    end)
    TP.profs[1]:SetPoint("TOPLEFT", 12, -36)

    TP.list = K.List(TP, 46, function(r)
        r:SetHighlightTexture("Interface\\Buttons\\WHITE8X8")
        r:GetHighlightTexture():SetVertexColor(K.A[1], K.A[2], K.A[3], 0.08)
        local line = r:CreateTexture(nil, "BACKGROUND"); line:SetPoint("BOTTOMLEFT"); line:SetPoint("BOTTOMRIGHT"); line:SetHeight(1)
        line:SetColorTexture(1, 1, 1, 0.05)
        r.name = K.Text(r, "GameFontNormal"); r.name:SetPoint("TOPLEFT", 8, -5)
        r.age = K.Text(r, "GameFontDisableSmall"); r.age:SetPoint("TOPRIGHT", -8, -6)
        r.tags = K.Text(r, "GameFontNormalSmall"); r.tags:SetPoint("LEFT", r.name, "RIGHT", 10, 0)
        r.tags:SetPoint("RIGHT", r.age, "LEFT", -10, 0); r.tags:SetWordWrap(false); r.tags:SetTextColor(K.A[1], K.A[2], K.A[3])
        r.msg = K.Text(r, "GameFontHighlightSmall"); r.msg:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -3)
        r.msg:SetPoint("TOPRIGHT", r, "TOPRIGHT", -96, -22); r.msg:SetWordWrap(false)
        r.icons = {}
        for k = 1, 3 do
            local b = CreateFrame("Button", nil, r)
            b:SetSize(20, 20)
            b:SetPoint("BOTTOMRIGHT", -8 - (k - 1) * 24, 5)
            b.tex = b:CreateTexture(nil, "ARTWORK"); b.tex:SetAllPoints(); b.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            b:SetScript("OnEnter", function(s)
                if not s.link then return end
                GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
                pcall(GameTooltip.SetHyperlink, GameTooltip, s.link)
                GameTooltip:Show()
            end)
            b:SetScript("OnLeave", function() GameTooltip:Hide() end)
            b:SetScript("OnClick", function(s) if s.link and IsModifiedClick("CHATLINK") then K.InsertLink(s.link) end end)
            r.icons[k] = b
        end
        r:SetScript("OnClick", function(s) if s.item then whisper(s.item.name) end end)
        r:SetScript("OnEnter", function(s)
            local e = s.item
            if not e then return end
            GameTooltip:SetOwner(s, "ANCHOR_CURSOR")
            GameTooltip:AddLine(shortName(e.name), 1, 1, 1)
            GameTooltip:AddLine(e.msg, 0.9, 0.9, 0.9, true)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(("%s · %s%s"):format(e.channel or "Trade", ago(e.t) == "now" and "just now" or (ago(e.t) .. " ago"),
                (e.n or 1) > 1 and (" · posted %d times"):format(e.n) or ""), 0.6, 0.6, 0.65)
            GameTooltip:AddLine("Click: whisper", 0.5, 0.85, 1)
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end, function(r, e)
        local cc = e.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[e.class]
        r.name:SetText(shortName(e.name))
        if cc then r.name:SetTextColor(cc.r, cc.g, cc.b) else r.name:SetTextColor(1, 0.82, 0) end
        local t = {}
        for _, p in ipairs(VC().PROFS) do if e.profs[p.key] then t[#t + 1] = p.key end end
        r.tags:SetText(table.concat(t, " · "))
        r.age:SetText(ago(e.t))
        r.msg:SetText(e.msg)
        local k = 0
        for _, l in ipairs(e.links or {}) do
            local tex = linkIcon(l)
            if tex and k < 3 then
                k = k + 1
                r.icons[k].link = l.link
                r.icons[k].tex:SetTexture(tex)
                r.icons[k]:Show()
            end
        end
        for j = k + 1, 3 do r.icons[j].link = nil; r.icons[j]:Hide() end
    end)
    TP.list:SetPoint("TOPLEFT", 8, -64); TP.list:SetPoint("BOTTOMRIGHT", -12, 26)
    TP.empty = K.Text(TP, "GameFontDisable", "Nothing here yet. Crafting adverts posted in Trade chat show up as they come in.")
    TP.empty:SetPoint("CENTER", TP.list, "CENTER")
    local foot = K.Text(TP, "GameFontDisableSmall",
        "Kept for an hour, this session only (nothing about other players is saved). Selling / Wanted is read from the words in each line.")
    foot:SetPoint("BOTTOMLEFT", 12, 8)
    VC().Listen(TradeRender)
    TP:SetScript("OnShow", TradeRender)
    -- the "5m" ages move while the page is open
    local acc = 0
    TP:SetScript("OnUpdate", function(_, dt) acc = acc + dt; if acc >= 30 then acc = 0; TradeRender() end end)
    return TP
end

----------------------------------------------------------------------
-- My crafts
----------------------------------------------------------------------
local MP
local mview = { prof = nil, search = "" }

-- a mat's name; one not loaded yet is asked for ONCE and the page redraws only when one it waits on arrives, at
-- most once a second (house rule: no redraw on every item event)
local asked, waiting, redrawQueued = {}, {}, false
local function itemName(id)
    local n = C_Item.GetItemNameByID(id)
    if not n and not asked[id] then
        asked[id], waiting[id] = true, true
        C_Item.RequestLoadItemDataByID(id)
    end
    return n
end

local function matsText(r)
    local t = {}
    for _, m in ipairs(r.reagents or {}) do
        t[#t + 1] = ("%dx %s"):format(m[2] or 1, itemName(m[1]) or ("item " .. tostring(m[1])))
    end
    return table.concat(t, ", ")
end

local function MineRender()
    if not (MP and MP:IsVisible()) then return end
    local C = VC()
    local mine = C.Mine()
    local profs = C.MyProfessions()
    -- the profession buttons: what you have now, plus any read earlier
    local names, seen = {}, {}
    for _, p in ipairs(profs) do
        if not seen[p.name] then seen[p.name] = true; names[#names + 1] = p.name end
    end
    for n in pairs(mine) do if not seen[n] then seen[n] = true; names[#names + 1] = n end end
    if not mview.prof or not seen[mview.prof] then
        mview.prof = nil
        for _, n in ipairs(names) do if mine[n] then mview.prof = n break end end
        mview.prof = mview.prof or names[1]
    end
    for i, b in ipairs(MP.ptabs) do
        local n = names[i]
        if n then
            local d = mine[n]
            b:Set(n, nil, n == mview.prof, d == nil, d and tostring(d.n) or "not read")
            b:ClearAllPoints()
            if i == 1 then b:SetPoint("TOPLEFT", 12, -8) else b:SetPoint("LEFT", MP.ptabs[i - 1], "RIGHT", 4, 0) end
            b.prof = n
        else
            b:Hide()
        end
    end
    local d = mview.prof and mine[mview.prof]
    local skillLine
    for _, p in ipairs(profs) do if p.name == mview.prof then skillLine = p.skillLine end end
    MP.open.skillLine = skillLine
    MP.open:SetShown(skillLine ~= nil and C_TradeSkillUI ~= nil and C_TradeSkillUI.OpenTradeSkill ~= nil)
    MP.open:SetLabel(d and ("Read %s again"):format(mview.prof) or ("Open %s"):format(mview.prof or "?"))
    local rows = {}
    if d then
        local q = mview.search:lower()
        for id, r in pairs(d.recipes) do
            if q == "" or (r.name or ""):lower():find(q, 1, true) or (r.cat or ""):lower():find(q, 1, true)
                or matsText(r):lower():find(q, 1, true) then
                rows[#rows + 1] = { id = id, r = r }
            end
        end
        table.sort(rows, function(a, b)
            if (a.r.cat or "") ~= (b.r.cat or "") then return (a.r.cat or "") < (b.r.cat or "") end
            return (a.r.name or "") < (b.r.name or "")
        end)
        MP.info:SetText(("|cffffffff%s|r %d / %d  ·  %d recipes  ·  read %s ago"):format(mview.prof, d.skill or 0, d.max or 0,
            d.n or 0, ago(d.at)))
    elseif mview.prof then
        MP.info:SetText(("|cffffd200%s isn't read yet:|r open your %s window once and every recipe you know shows here."):format(mview.prof, mview.prof))
    else
        MP.info:SetText("|cffffd200No profession found on this character.|r")
    end
    MP.list:SetData(rows, true)
end

local function MineBuild(host)
    MP = CreateFrame("Frame", nil, host)
    MP:SetAllPoints()
    MP.ptabs = {}
    for i = 1, 6 do
        local t = K.Tab(MP, 24)
        t:SetScript("OnClick", function(s) mview.prof = s.prof; MineRender() end)
        t:Hide()
        MP.ptabs[i] = t
    end
    MP.open = K.Button(MP, "Open", 170, function(s)
        if not VC().OpenProfession(s.skillLine) then
            MP.info:SetText("|cffffd200This game client can't open it from here: open your profession window yourself.|r")
        end
    end)
    MP.open:SetPoint("TOPRIGHT", -16, -8)
    MP.info = K.Text(MP, "GameFontHighlight"); MP.info:SetPoint("TOPLEFT", 14, -42); MP.info:SetPoint("TOPRIGHT", -230, -42)   -- (Codex 12-11: RIGHT = the page's middle)
    MP.search = K.Search(MP, 200, "Search recipes or mats", function(t) mview.search = t; MineRender() end)
    MP.search:SetPoint("TOPRIGHT", -16, -38)
    MP.list = K.List(MP, 34, function(r)
        r:SetHighlightTexture("Interface\\Buttons\\WHITE8X8")
        r:GetHighlightTexture():SetVertexColor(K.A[1], K.A[2], K.A[3], 0.08)
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(26, 26); r.icon:SetPoint("LEFT", 6, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.name = K.Text(r, "GameFontHighlight"); r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, 0); r.name:SetWidth(300)
        r.name:SetWordWrap(false)
        r.cat = K.Text(r, "GameFontDisableSmall"); r.cat:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -2); r.cat:SetWidth(300)
        r.cat:SetWordWrap(false)
        r.mats = K.Text(r, "GameFontHighlightSmall"); r.mats:SetPoint("LEFT", 350, 0); r.mats:SetPoint("RIGHT", -8, 0)
        r.mats:SetWordWrap(false)
        r:SetScript("OnEnter", function(s)
            local it = s.item
            if not it then return end
            GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
            if it.r.output then pcall(GameTooltip.SetItemByID, GameTooltip, it.r.output)
            else pcall(GameTooltip.SetSpellByID, GameTooltip, it.id) end
            local m = matsText(it.r)
            if m ~= "" then GameTooltip:AddLine(" "); GameTooltip:AddLine("Mats: " .. m, 0.8, 0.8, 0.85, true) end
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end, function(r, it)
        local rr = it.r
        r.icon:SetTexture((rr.output and C_Item.GetItemIconByID(rr.output)) or rr.icon or 134400)
        r.name:SetText(rr.name or "?")
        r.cat:SetText(rr.cat or "")
        local m = matsText(rr)
        r.mats:SetText(m ~= "" and m or "|cff8c8c9eno mats read|r")
    end)
    MP.list:SetPoint("TOPLEFT", 8, -66); MP.list:SetPoint("BOTTOMRIGHT", -12, 26)
    local foot = K.Text(MP, "GameFontDisableSmall",
        "Your own recipes, read when you open a profession window, kept for this character. Nothing is shared with anyone yet.")
    foot:SetPoint("BOTTOMLEFT", 12, 8)
    VC().Listen(MineRender)
    MP:SetScript("OnShow", MineRender)
    -- item names arrive a moment after they're asked for
    K.LiveEvents(MP, { "GET_ITEM_INFO_RECEIVED" }, function(_, id, ok)
        if not waiting[id] then return end
        waiting[id] = nil
        if not ok or redrawQueued then return end   -- a failed id is dropped (asked stays set: never asked again)
        redrawQueued = true
        C_Timer.After(1, function() redrawQueued = false; MineRender() end)
    end, 0)
    K.LiveEvents(MP, { "SKILL_LINES_CHANGED" }, MineRender, 1)
    return MP
end

ns.RegisterPage("VoidCraft", {
    -- 2026-12-15: the Trade chat page is gone (VoidCraft is now one panel beside the trade window)
    available = function() local c = VC(); return c ~= nil and c.Mine ~= nil end,
    sections = {
        { key = "mine", label = "My crafts", build = MineBuild },
    },
})
