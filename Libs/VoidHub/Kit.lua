----------------------------------------------------------------------
-- VoidHub kit: the ONE look every page in the hub is drawn with (the user, 2026-11-24: "i dont want to
-- hodge podge it"). Pages never use Blizzard's panel templates; they build from these pieces:
--   Box (the rounded Void panel), Button, GoldButton (the one main action), Tab, Check, Search, Bar, List (scrolling
--   rows, mouse wheel + thumb), Text; colours from the K.* tokens (K.A icy, K.GOLD, K.PANEL, K.CARD, K.FIELD, K.SEL ...)
----------------------------------------------------------------------
-- Shared (2026-11-25, the user: "voidhub is fine, just work it into how voidhub already is now"): every Void addon
-- carries this folder as Libs\VoidHub (kept identical by tools/cmd/sync-libs, like VoidLib and VoidHubBundle).
-- The first copy to load runs the window; the others see _G.VoidHubWin and skip every file. A copy with a HIGHER
-- VERSION (a newer addon next to older ones) takes over, the way the drawer's QUICK_VERSION does.
local hostAddon = ...
-- WoW Forever only for now (2026-11-25 release): the retail pages aren't built yet, so on retail nothing loads and the
-- VoidHub button's right-click keeps its older panel (VoidHubBundle falls back when VoidHub_Toggle is missing).
if (select(4, GetBuildInfo()) or 0) >= 100000 then
    if _G.VoidHubWin then _G.VoidHubWin.skip = true end   -- this copy's other files skip too (Codex 11-25)
    return
end
local VERSION = 36   -- 36 (2027-01-01): K.Window, K.Popup, K.Close, K.Scroll, K.Field, K.OptionsPage (every older screen moves onto the kit); 35 (2026-12-31): a Minimap button switch in the window header (hide or bring back the hub button); 34 (2026-12-31): the hub laid out by the six groupings (held since 12-26 until the last grouping was combined): same category names as the minimap panel, one per grouping (Questing and travel, Layers and gathering, Bags gold and professions, Combat, PvP, Groups and raids); 33 (2026-12-31): Cheat sheets are part of VoidMap once VoidCheatSheet is its 3.0 stub (the held hub-groupings branch goes to 34 when merged); 32 (2026-12-31): the VoidScout grouping: Group finder, Calendar and Pug tracker are part of VoidScout once VoidLFG / VoidCalendar / VoidPug are their 1.0 stubs; calendar settings read the calendar's own table (the held hub-groupings branch goes to 33 when merged); 31 (2026-12-30): a page's tabs that don't fit shrink their padding, never their words (VoidHonor's 12 ran out of the window; the held hub-groupings branch goes to 32 when merged); 30 (2026-12-30): VoidHonor page gets Parts (PvP, Bounties), shows whenever VoidHonor is loaded, its PvP sections only while PvP runs, a Bounties-only Settings page; 29 (2026-12-30): VoidLayer page gets Parts (Layers, Gathering, Treasures; "WoW Forever only" on retail) and shows whenever VoidLayer is loaded; Gathering and Map radar are part of VoidLayer once VoidGather / VoidSweep are their 1.0 stubs (the held hub-groupings branch goes to 31 when merged); 28 (2026-12-28): the Void look in the kit itself (rounded navy boxes, icy rims, gold = your choice; the user: "I don't want things hodgepodged"), so every page has it (the held hub-groupings branch goes to 29 when merged); 27 (2026-12-27): VoidBags page gets Parts (Bags, Auction House, Professions, VoidCraft), its bag settings only while Bags runs (26 is taken by the held hub-groupings branch: it goes to 28 when merged); 25 (2026-12-26): the VoidMap entry says what's in it now (map, quest guide, GPS, dungeon guide); 24 (2026-12-21): one panel per section, lent to whichever window shows it (the VoidMap window shows the Quests, GPS and Dungeons pages too); 23 (2026-12-21): the Quests entry is part of VoidMap once VoidQuest is its 1.0 stub; Start and Legacy pages read the quest data of whichever copy runs; 22 (2026-12-21): VoidMap page gets Parts (World map, Dungeon guide, Quest guide, GPS); the GPS entry is part of VoidMap once VoidGPS is its 2.0 stub; GPS settings read VoidMapGPSDB; 21 (2026-12-21): the VoidBars entry says what's in it now; VoidFrames / VoidPlates / VoidSequencer / VoidGear no longer listed as missing once their stub is removed; 20 (2026-12-21): a short tail of a cut settings run joins the block before it, no repeated "(more)" header; 19 (2026-12-20): VoidGear tab folds into VoidBars once VoidGear is its 2.0 stub; 18 (2026-12-20): VoidSequencer tab folds into VoidBars once VoidSequencer is its 2.0 stub; 17 (2026-12-20): VoidPlates tab folds into VoidBars once VoidPlates is its 2.0 stub; 16 (2026-12-20): sliders get a number box, a bigger thumb, smooth drag; 15 (2026-12-20): VoidFrames tab folds into VoidBars once VoidFrames is its 2.0 stub; dropdown under a long label gets room, sliders easier to hit; 14 (2026-12-11): 14 (2026-12-11): VoidCraft page (Professions > Crafting: Trade chat adverts, My crafts); 13 (2026-12-11): Start page shows server time and local time under the XP bar, white; 12 (2026-12-05): calendar pages put events on their LOCAL date with "My time", Start page next event shows its time and skips ones already started (VoidCalendar 0.2.16); 11 (2026-12-03): Battlegrounds page: average reputation per win, loss and kill (VoidHonor 0.3.15); 10 (2026-12-03): VoidDungeon is part of VoidMap (hosted entries: addon = "VoidMap"; 9 copies shipped with and without it, so an old 9 loaded first could win); 9 (2026-12-02): "Share names of players in my battlegrounds" (VoidHonor 0.3.13); 8 (2026-12-02): "Share my battlegrounds on voidscout.io" in VoidHonor's settings (VoidHonor 0.3.12); 7 (2026-12-01): next-rank marker on the PvP rank page, new VoidLayer picture (6 shipped the marker in VoidHonor 0.3.9 without a bump, so an older 6 loaded first could win); 6 (2026-11-30): set bonuses in the Honor shop tips; 5: Honor shop "Upgrades for you" (VoidHonor 0.3.6); 4: pages redraw only for data they wait on; 3: Honor shop gold prices (VoidHonor 0.3.4); 2: the Legacy tab
local cur = _G.VoidHubWin
if cur and (cur.version or 0) >= VERSION then cur.skip = true return end
_G.VoidHubWin = { version = VERSION, host = hostAddon, skip = false,
    path = "Interface\\AddOns\\" .. tostring(hostAddon) .. "\\Libs\\VoidHub\\" }
local ns = _G.VoidHubWin
local K = {}
ns.Kit = K

local MEDIA = ns.path .. "Media\\"   -- the corner pieces this folder carries (VoidHub\\Media)
-- The Void look (the user 12-25, made the kit's own 12-28: "I don't want things hodgepodged"): deep navy, rounded
-- corners, a thin icy-blue rim, gold for yours / your action, green for done. One meaning per colour, and every page
-- gets it from these tokens and K.Box, never its own numbers. Rounded corners come from corner pieces
-- (Media\rcorner*.tga) so they stay round on a box of any size. Same panel as VoidStyle.lua's S.Panel.
K.A = { 0.56, 0.84, 1 }                      -- icy blue: rims, accents, the open tab, "info"
K.GOLD = { 0.94, 0.69, 0.25 }                -- yours, your action, your choice, money
K.GREEN = { 0.45, 0.85, 0.45 }               -- done
K.NAVY = { 0.035, 0.05, 0.09 }               -- the surface
K.BG = { 0.035, 0.05, 0.09, 0.95 }           -- window
K.PANEL = { 0.045, 0.065, 0.11, 1 }          -- page area, side lists
K.CARD = { 0.055, 0.08, 0.135, 1 }           -- a box on a page
K.ROW = { 0.06, 0.085, 0.14, 1 }             -- buttons, tabs
K.FIELD = { 0.025, 0.035, 0.065, 1 }         -- inputs, tick boxes, slider tracks
K.SEL = { 0.10, 0.20, 0.30, 1 }              -- the picked tab / segment
K.EDGE = { 0.56, 0.84, 1, 0.28 }             -- quiet rim
K.DIM = { 0.62, 0.72, 0.82 }                 -- details
K.GREY = "|cff8c8c9e"
K.ICE = "|cff8fd6ff"                         -- text: titles, headers, the Void name
-- arrows in text: the game's own (WoW's fonts have no ▾ ▸, they drew as empty boxes; seen live 12-28)
K.ARROW_DOWN = "|A:friendslist-categorybutton-arrow-down:12:12|a"
K.ARROW_RIGHT = "|A:friendslist-categorybutton-arrow-right:12:12|a"
local WHITE = "Interface\\Buttons\\WHITE8X8"

function K.PX()
    local s = UIParent and UIParent:GetEffectiveScale()
    if s and s > 0 and PixelUtil and PixelUtil.GetPixelToUIUnitFactor then return PixelUtil.GetPixelToUIUnitFactor() / s end
    return 1
end

-- 1 px lines (memory feedback-pixel-perfect-borders): snapping on and a hair OVER one screen pixel (x1.01), set when
-- made, again next frame (after the caller parents / scales it) and whenever the UI scale or the screen changes.
local lines, fresh = setmetatable({}, { __mode = "k" }), {}
local function fit(t, side)
    local px = 1.01
    if PixelUtil and PixelUtil.GetPixelToUIUnitFactor and t.GetEffectiveScale then
        local es = t:GetEffectiveScale()
        if es and es > 0 then
            -- and never under one UI unit: the game's pixel size isn't one real pixel on every screen (12-28, the laptop:
            -- these lines came out 0 px; see the rim edges below)
            px = math.max(PixelUtil.GetPixelToUIUnitFactor() / es * 1.01, (UIParent and UIParent:GetEffectiveScale() or es) / es)
        end
    end
    if side == "w" then t:SetWidth(px) else t:SetHeight(px) end
end
function K.RefitLines() for t, side in pairs(lines) do fit(t, side) end; if K.RefitEdges then K.RefitEdges() end end
function K.Hairline(t, side)
    side = side == "w" and "w" or "h"
    lines[t] = side
    if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(true) end
    fit(t, side)
    fresh[#fresh + 1] = t
    if #fresh == 1 and C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            for i = 1, #fresh do local x = fresh[i]; if lines[x] then fit(x, lines[x]) end end
            for i = #fresh, 1, -1 do fresh[i] = nil end
        end)
    end
    return t
end
do
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("UI_SCALE_CHANGED")
    ev:RegisterEvent("DISPLAY_SIZE_CHANGED")
    ev:SetScript("OnEvent", function() K.RefitLines() end)
end

-- A rim edge between two corners is a strip of the corner picture itself (its straight end, 8 of 64 texels deep), r deep,
-- so it's the corners' own line drawn the corners' way: a picture scaled with the box. It can't vanish. The old edges were
-- 1 px textures sized from the game's "one screen pixel", which isn't one real pixel on every screen (measured 12-28 on
-- the laptop at Windows 150%: button tops and bottoms came out 0 or 2 px while the corners were always fine; the user:
-- "stop band-aiding this ... figure out what the actual fix is").
-- The line is the picture's 1/8 of the strip: as thick as the corners' (r / 8), but never under one UI unit nor under the
-- game's own pixel size (a small box, r 5, made a 0.6 px line: the laptop's tick boxes lost a side, 12-28). Refit when a
-- window changes scale (RefitEdges, called with the 1 px lines').
local EDGE_A, EDGE_B = 61.5 / 64, 63.5 / 64
local edges, edgeFresh = setmetatable({}, { __mode = "k" }), {}
local function fitEdge(l)
    local e = edges[l]
    if not e then return end
    local t = e.r / 8
    local es = l.GetEffectiveScale and l:GetEffectiveScale()
    if es and es > 0 then
        local ui = UIParent and UIParent:GetEffectiveScale() or es
        t = math.max(t, ui / es)
        if PixelUtil and PixelUtil.GetPixelToUIUnitFactor then t = math.max(t, PixelUtil.GetPixelToUIUnitFactor() / es * 1.01) end
    end
    if e.h then l:SetHeight(t * 8) else l:SetWidth(t * 8) end
end
local function RefitEdges() for l in pairs(edges) do fitEdge(l) end end
local function rimEdge(l, e, r)
    l:SetTexture(MEDIA .. "rcornerline.tga")
    l:SetPoint(e[1], e[2], e[3]); l:SetPoint(e[4], e[5], e[6])
    local side = e[7]
    if side == "top" or side == 1 then l:SetTexCoord(EDGE_A, EDGE_B, 0, 1)
    elseif side == "bottom" or side == 2 then l:SetTexCoord(EDGE_A, EDGE_B, 1, 0)
    elseif side == "left" or side == 3 then l:SetTexCoord(0, 1, EDGE_A, EDGE_B)
    else l:SetTexCoord(1, 0, EDGE_A, EDGE_B) end
    edges[l] = { r = r, h = side == "top" or side == "bottom" or side == 1 or side == 2 }
    fitEdge(l)
    edgeFresh[#edgeFresh + 1] = l   -- again next frame: after the caller has parented / scaled it
    if #edgeFresh == 1 and C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            for i = 1, #edgeFresh do fitEdge(edgeFresh[i]) end
            for i = #edgeFresh, 1, -1 do edgeFresh[i] = nil end
        end)
    end
end

K.RefitEdges = RefitEdges
-- a rounded panel on frame f: fill, a rim (the corner picture's line), (glow) the rim's glow fading inward; r = corner radius
local CORNERS = { { "TOPLEFT", 0, 1, 0, 1 }, { "TOPRIGHT", 1, 0, 0, 1 }, { "BOTTOMLEFT", 0, 1, 1, 0 }, { "BOTTOMRIGHT", 1, 0, 1, 0 } }
local function panel(f, r, glow)
    local P = { fillC = {}, fillR = {}, rimC = {}, rimR = {}, glowC = {}, glowR = {} }
    local function tex(layer, sub) return f:CreateTexture(nil, layer, nil, sub) end
    for _, c in ipairs(CORNERS) do
        local t = tex("BACKGROUND", -8)
        t:SetTexture(MEDIA .. "rcorner.tga"); t:SetSize(r, r); t:SetPoint(c[1]); t:SetTexCoord(c[2], c[3], c[4], c[5])
        P.fillC[#P.fillC + 1] = t
        local l = tex("BORDER", -6)
        l:SetTexture(MEDIA .. "rcornerline.tga"); l:SetSize(r, r); l:SetPoint(c[1]); l:SetTexCoord(c[2], c[3], c[4], c[5])
        P.rimC[#P.rimC + 1] = l
        if glow then
            local g = tex("BORDER", -7)
            g:SetTexture(MEDIA .. "rcornerglow.tga"); g:SetSize(r, r); g:SetPoint(c[1]); g:SetTexCoord(c[2], c[3], c[4], c[5])
            g:SetBlendMode("ADD")
            P.glowC[#P.glowC + 1] = g
        end
    end
    local function band(p1, x1, y1, rel, p2, x2, y2)
        local t = tex("BACKGROUND", -8)
        t:SetPoint(p1, f, p1, x1, y1); t:SetPoint(p2, f, rel, x2, y2)
        P.fillR[#P.fillR + 1] = t
    end
    band("TOPLEFT", r, 0, "TOPRIGHT", "BOTTOMRIGHT", -r, -r)
    band("BOTTOMLEFT", r, 0, "BOTTOMRIGHT", "TOPRIGHT", -r, r)
    local mid = tex("BACKGROUND", -8)
    mid:SetPoint("TOPLEFT", 0, -r); mid:SetPoint("BOTTOMRIGHT", 0, r)
    P.fillR[#P.fillR + 1] = mid
    for _, e in ipairs({ { "TOPLEFT", r, 0, "TOPRIGHT", -r, 0, "top" }, { "BOTTOMLEFT", r, 0, "BOTTOMRIGHT", -r, 0, "bottom" },
        { "TOPLEFT", 0, -r, "BOTTOMLEFT", 0, r, "left" }, { "TOPRIGHT", 0, -r, "BOTTOMRIGHT", 0, r, "right" } }) do
        local l = tex("BORDER", -6)
        rimEdge(l, e, r)
        P.rimR[#P.rimR + 1] = l
        if glow then
            local g = tex("BORDER", -7)
            g:SetPoint(e[1], e[2], e[3]); g:SetPoint(e[4], e[5], e[6])
            if e[7] == "top" or e[7] == "bottom" then g:SetHeight(r) else g:SetWidth(r) end
            g:SetBlendMode("ADD")
            g.side = e[7]
            P.glowR[#P.glowR + 1] = g
        end
    end
    function P:SetFill(c, a)
        for _, t in ipairs(self.fillC) do t:SetVertexColor(c[1], c[2], c[3], a) end
        for _, t in ipairs(self.fillR) do t:SetColorTexture(c[1], c[2], c[3], a) end
    end
    function P:SetRim(c, a)
        for _, t in ipairs(self.rimC) do t:SetVertexColor(c[1], c[2], c[3], a) end
        for _, t in ipairs(self.rimR) do t:SetVertexColor(c[1], c[2], c[3], a) end
    end
    function P:SetGlow(c, a)
        for _, t in ipairs(self.glowC) do t:SetVertexColor(c[1], c[2], c[3], a) end
        local on, off = CreateColor(c[1], c[2], c[3], a), CreateColor(c[1], c[2], c[3], 0)
        for _, t in ipairs(self.glowR) do
            t:SetColorTexture(1, 1, 1, 1)
            if t.side == "top" then t:SetGradient("VERTICAL", off, on)
            elseif t.side == "bottom" then t:SetGradient("VERTICAL", on, off)
            elseif t.side == "left" then t:SetGradient("HORIZONTAL", on, off)
            else t:SetGradient("HORIZONTAL", off, on) end
        end
    end
    return P
end

-- a box: the rounded Void panel, recolorable (bg = fill, edge = rim). r = corner radius (default 6, never more than
-- half the box), glow = the rim's inward glow (windows). Made once per frame; later calls only recolor.
function K.Box(f, bg, edge, r, glow)
    if not f._box then
        r = r or 6
        local w, h = f:GetSize()
        if w and h and w > 0 and h > 0 then r = math.max(2, math.min(r, math.floor(math.min(w, h) / 2))) end
        f._box = panel(f, r, glow)
        if glow then f._box:SetGlow(K.A, 0.22) end
    end
    K.Recolor(f, bg, edge)
    return f
end

function K.Recolor(f, bg, edge)
    local b = f._box
    if not b then return end
    if bg then b:SetFill(bg, bg[4] or 1) end
    if edge then b:SetRim(edge, edge[4] or 1) end
end

function K.Text(parent, font, str)
    local s = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    s:SetJustifyH("LEFT")
    if str then s:SetText(str) end
    return s
end

function K.Button(parent, label, w, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w or 90, 22)
    K.Box(b, K.ROW, { K.A[1], K.A[2], K.A[3], 0.55 }, 8)   -- a rounded pill
    b.text = K.Text(b, "GameFontHighlightSmall", label)
    b.text:SetPoint("CENTER")
    if onClick then b:SetScript("OnClick", onClick) end
    b:SetScript("OnEnter", function(s) K.Recolor(s, nil, { K.A[1], K.A[2], K.A[3], 1 }) end)
    b:SetScript("OnLeave", function(s) K.Recolor(s, nil, { K.A[1], K.A[2], K.A[3], 0.55 }) end)
    function b:SetLabel(t) self.text:SetText(t) end
    return b
end

-- the main action: a gold pill (gold = your action), dark words. One per screen at most; everything else is a K.Button.
function K.GoldButton(parent, label, w, h, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w or 120, h or 30)
    K.Box(b, K.GOLD, K.GOLD, math.floor((h or 30) / 2.5))
    b.text = K.Text(b, "GameFontNormal", label)
    b.text:SetPoint("CENTER")
    b.text:SetTextColor(0.1, 0.07, 0.02)
    if onClick then b:SetScript("OnClick", onClick) end
    b:SetScript("OnEnter", function(s) K.Recolor(s, { 1, 0.8, 0.4 }, { 1, 0.85, 0.5 }) end)
    b:SetScript("OnLeave", function(s) K.Recolor(s, K.GOLD, K.GOLD) end)
    function b:SetLabel(t) self.text:SetText(t) end
    return b
end

-- the close cross: a 24 px rounded box, the cross drawn from two lines (the VoidMap window's and VoidBars' own)
function K.Close(parent, onClick)
    local x = K.Button(parent, "", 24, onClick)
    x:SetHeight(24)
    x:SetPoint("TOPRIGHT", -6, -4)
    for _, angle in ipairs({ math.pi / 4, -math.pi / 4 }) do
        local l = x:CreateTexture(nil, "OVERLAY")
        l:SetTexture(WHITE)
        l:SetSize(14, 2)
        l:SetPoint("CENTER")
        l:SetRotation(angle)
        l:SetVertexColor(0.85, 0.85, 0.9)
    end
    return x
end

-- a window (2027-01-01, the user: "voidquest doesnt seem to have the common look, neither does the voidgps box"): the
-- rounded Void panel with the icy rim + glow, a 31 px title bar (icon, title, close cross) and a hairline under it, as
-- the VoidMap window. opts: title, icon (texture), onClose (default: hide), noClose. Sets f.title, f.icon, f.close,
-- f.top (where the page starts under the bar). Made once per frame; a second call only sets the title.
function K.Window(f, opts)
    opts = opts or {}
    if f._kitWin then
        if opts.title then f.title:SetText(opts.title) end
        return f
    end
    f._kitWin = true
    K.Box(f, K.BG, { K.A[1], K.A[2], K.A[3], 0.85 }, 14, true)
    local x0 = 12
    if opts.icon then
        f.icon = f:CreateTexture(nil, "ARTWORK")
        f.icon:SetSize(16, 16); f.icon:SetPoint("TOPLEFT", 10, -8)
        f.icon:SetTexture(opts.icon); f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        x0 = 32
    end
    f.title = K.Text(f, "GameFontNormal", opts.title)
    f.title:SetPoint("TOPLEFT", x0, -10)
    f.title:SetPoint("RIGHT", -36, 0)
    f.title:SetWordWrap(false)
    if not opts.noClose then f.close = K.Close(f, opts.onClose or function() f:Hide() end) end
    local line = f:CreateTexture(nil, "ARTWORK"); line:SetTexture(WHITE)
    line:SetPoint("TOPLEFT", 14, -31); line:SetPoint("TOPRIGHT", -14, -31)
    line:SetVertexColor(K.A[1], K.A[2], K.A[3], 0.25); K.Hairline(line, "h")
    f.top = 32
    return f
end

-- a floating box with no title bar (the GPS box, alerts, small helpers beside a game window): the window's navy with a
-- quieter rim and its glow. r = corner radius (default 10).
function K.Popup(f, r)
    return K.Box(f, K.BG, { K.A[1], K.A[2], K.A[3], 0.6 }, r or 10, true)
end

-- a switch between a few views: one pill, the picked one lit (selection navy, bright words), the rest quiet (the map's
-- Quests / Dungeons / Explore, the picked mockups 12-28). s = K.Segmented(parent, h); b = s:Add(label, tip, onClick[, order]);
-- b:SetSelected(v); b:SetLabel(t). Segments sit by order (then as added); it grows as they come (anchor LEFT or RIGHT).
function K.Segmented(parent, h)
    h = h or 22
    local s = CreateFrame("Frame", nil, parent)
    s:SetSize(10, h)
    K.Box(s, K.FIELD, { K.A[1], K.A[2], K.A[3], 0.45 }, math.floor(h / 2.6))
    s.items = {}
    function s:Fit()
        table.sort(self.items, function(a, b) if a.order ~= b.order then return a.order < b.order end return a.seq < b.seq end)
        local w, prev = 4, nil
        for _, b in ipairs(self.items) do
            if b:IsShown() then
                b:ClearAllPoints()
                b:SetPoint("LEFT", prev or self, prev and "RIGHT" or "LEFT", 2, 0)
                w, prev = w + b:GetWidth() + 2, b
            end
        end
        self:SetWidth(w)
    end
    function s:Add(label, tip, onClick, order)
        local b = CreateFrame("Button", nil, self)
        b.order, b.seq = order or 50, #self.items + 1
        b:SetHeight(h - 4)
        K.Box(b, { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, math.floor((h - 4) / 2.6))
        b.text = K.Text(b, "GameFontHighlightSmall", label)
        b.text:SetPoint("CENTER")
        b:SetWidth(b.text:GetStringWidth() + 22)
        function b:SetSelected(v)
            self.on = v and true or false
            K.Recolor(self, v and K.SEL or { 0, 0, 0, 0 }, v and { K.A[1], K.A[2], K.A[3], 0.9 } or { 0, 0, 0, 0 })
            self.text:SetTextColor(v and 0.9 or 0.62, v and 0.96 or 0.69, v and 1 or 0.77)
        end
        function b:SetLabel(t) self.text:SetText(t); self:SetWidth(self.text:GetStringWidth() + 22); s:Fit() end
        if onClick then b:SetScript("OnClick", onClick) end
        b:SetScript("OnEnter", function(me)
            if not me.on then me.text:SetTextColor(0.85, 0.9, 0.95) end
            if tip then
                GameTooltip:SetOwner(me, "ANCHOR_BOTTOM")
                GameTooltip:AddLine(tip[1])
                if tip[2] then GameTooltip:AddLine(tip[2], 0.8, 0.8, 0.8, true) end
                GameTooltip:Show()
            end
        end)
        b:SetScript("OnLeave", function(me) me:SetSelected(me.on); GameTooltip:Hide() end)
        b:SetSelected(false)
        self.items[#self.items + 1] = b
        self:Fit()
        return b
    end
    return s
end

-- a small square button with a picture (Settings, Big): the kit's pill, the icon in the middle
function K.IconButton(parent, texture, size, onClick, tip)
    local b = K.Button(parent, "", size or 22, onClick)
    b:SetHeight(size or 22)
    b.icon = b:CreateTexture(nil, "OVERLAY")
    b.icon:SetSize((size or 22) - 6, (size or 22) - 6); b.icon:SetPoint("CENTER")
    b.icon:SetTexture(texture)
    function b:SetIcon(t, l, r, top, bottom) self.icon:SetTexture(t); self.icon:SetTexCoord(l or 0, r or 1, top or 0, bottom or 1) end
    if tip then
        b:HookScript("OnEnter", function(me)
            GameTooltip:SetOwner(me, "ANCHOR_BOTTOM")
            GameTooltip:AddLine(tip[1])
            if tip[2] then GameTooltip:AddLine(tip[2], 0.8, 0.8, 0.8, true) end
            GameTooltip:Show()
        end)
        b:HookScript("OnLeave", function() GameTooltip:Hide() end)
    end
    return b
end

-- a tab: text (and an optional icon); selected = lit; note = small grey word after the text
function K.Tab(parent, h)
    local t = CreateFrame("Button", nil, parent)
    t:SetHeight(h)
    K.Box(t, K.ROW, K.EDGE, 7)
    t.icon = t:CreateTexture(nil, "ARTWORK")
    t.icon:SetSize(h - 10, h - 10); t.icon:SetPoint("LEFT", 6, 0)
    t.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    t.text = K.Text(t, "GameFontHighlightSmall")
    t.note = K.Text(t, "GameFontDisableSmall")
    t.note:SetPoint("LEFT", t.text, "RIGHT", 4, 0)
    function t:Set(label, icon, selected, dim, note)
        self.text:SetText(label)
        self.text:ClearAllPoints()
        if icon then self.icon:SetTexture(icon); self.icon:Show(); self.text:SetPoint("LEFT", self.icon, "RIGHT", 5, 0)
        else self.icon:Hide(); self.text:SetPoint("LEFT", 10, 0) end
        self.icon:SetDesaturated(dim and true or false); self.icon:SetAlpha(dim and 0.5 or 1)
        self.text:SetTextColor(dim and 0.55 or 1, dim and 0.55 or 1, dim and 0.6 or 1)
        self.note:SetText(note or "")
        self:SetWidth(math.max(64, (icon and (self:GetHeight() - 4) or 6) + self.text:GetStringWidth() + self.note:GetStringWidth() + 22))
        if selected then K.Recolor(self, K.SEL, { K.A[1], K.A[2], K.A[3], 1 })
        else K.Recolor(self, K.ROW, K.EDGE) end
        self:Show()
    end
    return t
end

-- a check box: a small box with a cyan tick
function K.Check(parent, label, onClick)
    local c = CreateFrame("Button", nil, parent)
    c:SetSize(16, 16)
    K.Box(c, K.FIELD, { K.A[1], K.A[2], K.A[3], 0.6 }, 5)
    c.tick = c:CreateTexture(nil, "ARTWORK")
    c.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check"); c.tick:SetPoint("CENTER"); c.tick:SetSize(18, 18)
    c.tick:SetVertexColor(0.1, 0.07, 0.02)   -- a dark tick on gold: gold = your choice
    c.label = K.Text(c, "GameFontHighlightSmall", label)
    c.label:SetPoint("LEFT", c, "RIGHT", 6, 0)
    c:SetHitRectInsets(0, -(c.label:GetStringWidth() + 8), 0, 0)
    function c:SetChecked(v)
        self.checked = v and true or false
        self.tick:SetShown(self.checked)
        if self.checked then K.Recolor(self, K.GOLD, K.GOLD) else K.Recolor(self, K.FIELD, { K.A[1], K.A[2], K.A[3], 0.6 }) end
    end
    function c:GetChecked() return self.checked end
    c:SetScript("OnClick", function(s) s:SetChecked(not s.checked); if onClick then onClick(s, s.checked) end end)
    c:SetChecked(false)
    return c
end

-- a search box: hint text while empty, an x to clear, never keeps the keyboard (Enter / Esc / hide)
function K.Search(parent, w, hint, onChange)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetSize(w, 22)
    e:SetAutoFocus(false)
    e:SetFontObject("GameFontHighlightSmall")
    e:SetTextInsets(22, 20, 0, 0)
    K.Box(e, K.FIELD, K.EDGE, 8)
    local mag = e:CreateTexture(nil, "ARTWORK")
    mag:SetTexture("Interface\\Common\\UI-Searchbox-Icon"); mag:SetSize(14, 14); mag:SetPoint("LEFT", 5, -1)
    mag:SetVertexColor(0.6, 0.6, 0.65)
    e.mag = mag   -- a box that isn't a search can hide it
    e.hint = K.Text(e, "GameFontDisableSmall", hint)
    e.hint:SetPoint("LEFT", 22, 0)
    local x = CreateFrame("Button", nil, e)
    x:SetSize(16, 16); x:SetPoint("RIGHT", -3, 0)
    x.t = K.Text(x, "GameFontHighlightSmall", "x"); x.t:SetPoint("CENTER")
    x:SetScript("OnClick", function() e:SetText(""); e:ClearFocus() end)
    local function update()
        local t = e:GetText() or ""
        e.hint:SetShown(t == "" and not e:HasFocus())
        x:SetShown(t ~= "")
    end
    e:SetScript("OnEditFocusGained", function(s) K.Recolor(s, nil, { K.A[1], K.A[2], K.A[3], 0.9 }); update() end)
    e:SetScript("OnEditFocusLost", function(s) K.Recolor(s, nil, K.EDGE); update() end)
    e:SetScript("OnEnterPressed", e.ClearFocus)
    e:SetScript("OnEscapePressed", e.ClearFocus)
    e:SetScript("OnHide", e.ClearFocus)
    e:SetScript("OnTextChanged", function(s)
        update()
        if onChange then onChange(strtrim(s:GetText() or "")) end
    end)
    update()
    return e
end

function K.Bar(parent, w, h)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetSize(w, h)
    bar:SetStatusBarTexture(WHITE)
    bar:SetStatusBarColor(K.A[1], K.A[2], K.A[3], 0.75)
    K.Box(bar, K.FIELD, { K.A[1], K.A[2], K.A[3], 0.35 }, 3)
    bar.text = K.Text(bar, "GameFontHighlightSmall"); bar.text:SetPoint("CENTER")
    function bar:Fill(done, total)
        self:SetMinMaxValues(0, math.max(1, total)); self:SetValue(done)
        self.text:SetText(("%d / %d"):format(done, total))
    end
    return bar
end

-- a scrolling list of rows: rows are made as the height needs them (make(row)), filled from data
-- (fill(row, item, index)); mouse wheel, a slim thumb you can drag
function K.List(parent, rowH, make, fill)
    local L = CreateFrame("Frame", nil, parent)
    L.rows, L.data, L.off, L.rowH = {}, {}, 0, rowH
    L:EnableMouseWheel(true)
    L.track = CreateFrame("Frame", nil, L)
    L.track:SetPoint("TOPRIGHT"); L.track:SetPoint("BOTTOMRIGHT"); L.track:SetWidth(5)
    local tbg = L.track:CreateTexture(nil, "BACKGROUND"); tbg:SetAllPoints(); tbg:SetColorTexture(1, 1, 1, 0.05)
    L.thumb = CreateFrame("Button", nil, L.track)
    L.thumb:SetWidth(5)
    local th = L.thumb:CreateTexture(nil, "ARTWORK"); th:SetAllPoints(); th:SetColorTexture(K.A[1], K.A[2], K.A[3], 0.55)

    function L:Visible() return math.max(1, math.floor((self:GetHeight() or 0) / rowH)) end
    function L:MaxOff() return math.max(0, #self.data - self:Visible()) end
    function L:Refresh()
        local n = self:Visible()
        self.off = math.max(0, math.min(self.off, self:MaxOff()))
        for i = 1, n do
            local r = self.rows[i]
            if not r then
                r = CreateFrame("Button", nil, self)
                r:SetHeight(rowH)
                r:SetPoint("TOPLEFT", 0, -(i - 1) * rowH)
                r:SetPoint("RIGHT", self, "RIGHT", -9, 0)
                make(r)
                self.rows[i] = r
            end
            local it = self.data[self.off + i]
            if it ~= nil then r.item = it; fill(r, it, self.off + i); r:Show() else r.item = nil; r:Hide() end
        end
        for i = n + 1, #self.rows do self.rows[i]:Hide() end
        -- the thumb
        local total, trackH = #self.data, self.track:GetHeight() or 0
        if total <= n or trackH <= 0 then self.track:Hide() return end
        self.track:Show()
        local h = math.max(16, trackH * n / total)
        self.thumb:SetHeight(h)
        self.thumb:ClearAllPoints()
        self.thumb:SetPoint("TOP", self.track, "TOP", 0, -(trackH - h) * (self.off / self:MaxOff()))
    end
    function L:SetData(d, keepOffset)
        self.data = d or {}
        if not keepOffset then self.off = 0 end
        self:Refresh()
    end
    L:SetScript("OnMouseWheel", function(s, delta) s.off = s.off - delta * 3; s:Refresh() end)
    L:SetScript("OnSizeChanged", function(s) s:Refresh() end)
    -- drag the thumb
    L.thumb:SetScript("OnMouseDown", function(s)
        local _, y = GetCursorPosition()
        s.dragY, s.dragOff = y / (s:GetEffectiveScale() or 1), L.off
        s:SetScript("OnUpdate", function(t)
            if not IsMouseButtonDown("LeftButton") then t:SetScript("OnUpdate", nil) return end
            local _, cy = GetCursorPosition()
            cy = cy / (t:GetEffectiveScale() or 1)
            local trackH = L.track:GetHeight() - t:GetHeight()
            if trackH <= 0 then return end
            local new = t.dragOff + math.floor((t.dragY - cy) / trackH * L:MaxOff() + 0.5)
            if new ~= L.off then L.off = new; L:Refresh() end
        end)
    end)
    return L
end

-- an input field (2027-01-01, Codex: dropping Blizzard's input box template dropped its keys): an EditBox in the kit's
-- field box, with what the template gave it (Esc leaves the box; the picked text is let go when you leave) and the icy
-- rim while you type (as K.Search). A script the screen set before is kept; set your own after, with HookScript for
-- OnEditFocusGained / OnEditFocusLost. r = corner radius (default 6).
function K.Field(e, r)
    K.Box(e, K.FIELD, K.EDGE, r or 6)
    if not e:GetScript("OnEscapePressed") then e:SetScript("OnEscapePressed", e.ClearFocus) end
    e:HookScript("OnEditFocusGained", function(s) K.Recolor(s, nil, { K.A[1], K.A[2], K.A[3], 0.9 }) end)
    e:HookScript("OnEditFocusLost", function(s) K.Recolor(s, nil, K.EDGE); s:HighlightText(0, 0) end)
    return e
end

-- a scroll box (2027-01-01: the older screens used Blizzard's scroll frame template): a plain ScrollFrame with the kit's
-- slim track + thumb just right of it (where the template's bar sat, 8 px out), mouse wheel, a thumb you can drag. Use it
-- like the template: s:SetScrollChild(child); s.ScrollBar:SetValue(v) / GetValue() / GetMinMaxValues() work too. A long
-- text: an EditBox (multi-line) as the child. step = pixels per wheel notch (default 40). Callers add their own scripts
-- with HookScript (the thumb follows OnVerticalScroll / OnScrollRangeChanged / OnSizeChanged).
function K.Scroll(parent, name, step)
    local s = CreateFrame("ScrollFrame", name, parent)
    s:EnableMouseWheel(true)
    local track = CreateFrame("Frame", nil, s)
    track:SetPoint("TOPLEFT", s, "TOPRIGHT", 8, 0); track:SetPoint("BOTTOMLEFT", s, "BOTTOMRIGHT", 8, 0); track:SetWidth(5)
    local tbg = track:CreateTexture(nil, "BACKGROUND"); tbg:SetAllPoints(); tbg:SetColorTexture(1, 1, 1, 0.05)
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(5)
    local th = thumb:CreateTexture(nil, "ARTWORK"); th:SetAllPoints(); th:SetColorTexture(K.A[1], K.A[2], K.A[3], 0.55)
    s.ScrollBar, s.track, s.thumb = track, track, thumb
    local function range() return s:GetVerticalScrollRange() or 0 end
    function s:UpdateThumb()
        local r, h = range(), track:GetHeight() or 0
        if r <= 0 or h <= 0 then track:Hide() return end
        track:Show()
        local view = s:GetHeight() or 0
        local size = math.max(16, h * view / (view + r))
        thumb:SetHeight(size)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", track, "TOP", 0, -(h - size) * math.min(1, (s:GetVerticalScroll() or 0) / r))
    end
    function track:GetValue() return s:GetVerticalScroll() or 0 end
    function track:SetValue(v)
        -- a list of secure buttons (bag slots) can't scroll in a fight: the game blocks it (Codex Astra 01-01)
        if InCombatLockdown() and s:IsProtected() then return end
        s:SetVerticalScroll(math.max(0, math.min(tonumber(v) or 0, range())))
        s:UpdateThumb()
    end
    function track:GetMinMaxValues() return 0, range() end
    function track:SetMinMaxValues() end
    s:SetScript("OnMouseWheel", function(_, d) track:SetValue(track:GetValue() - d * (step or 40)) end)
    s:SetScript("OnScrollRangeChanged", function() track:SetValue(track:GetValue()) end)   -- keeps it in range
    s:SetScript("OnVerticalScroll", function(self) self:UpdateThumb() end)
    s:SetScript("OnSizeChanged", function(self) self:UpdateThumb() end)
    thumb:SetScript("OnMouseDown", function(t)
        local _, y = GetCursorPosition()
        t.dragY, t.dragV = y / (t:GetEffectiveScale() or 1), track:GetValue()
        t:SetScript("OnUpdate", function(u)
            if not IsMouseButtonDown("LeftButton") then u:SetScript("OnUpdate", nil) return end
            local _, cy = GetCursorPosition()
            cy = cy / (u:GetEffectiveScale() or 1)
            local room = (track:GetHeight() or 0) - (u:GetHeight() or 0)
            if room > 0 then track:SetValue(u.dragV + (u.dragY - cy) / room * range()) end
        end)
    end)
    return s
end

-- a row of toggle buttons where one is on (filters): defs = { { key, label } }, onPick(key)
function K.Segments(parent, defs, w, onPick)
    local S = { buttons = {} }
    local prev
    for _, d in ipairs(defs) do
        local b = K.Button(parent, d[2], w)
        b.key, b.label = d[1], d[2]
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) end
        b:SetScript("OnClick", function() onPick(d[1]) end)
        S.buttons[d[1]] = b
        S[#S + 1] = b
        prev = b
    end
    function S:Select(key)
        for k, b in pairs(self.buttons) do
            if k == key then K.Recolor(b, K.SEL, { K.A[1], K.A[2], K.A[3], 1 })
            else K.Recolor(b, K.ROW, { K.A[1], K.A[2], K.A[3], 0.55 }) end
            b:SetScript("OnLeave", function(s)
                if s.key == key then K.Recolor(s, nil, { K.A[1], K.A[2], K.A[3], 1 })
                else K.Recolor(s, nil, { K.A[1], K.A[2], K.A[3], 0.55 }) end
            end)
        end
    end
    return S
end

-- a slider: label + value, a number box, a bar with a thumb (drag, click, wheel or type)
function K.Slider(parent, w, label, minv, maxv, step, fmt, get, set)
    -- 2026-12-20, the user: "they are finicky at times ... we also need to add where someone can type in a number, this
    -- would be all slider areas". A bigger thumb and hit area; while dragging the number follows the mouse at once but the
    -- setting is applied at most 10 times a second and once on release (some settings re-lay out bars on every call);
    -- a box beside the label takes a typed number (Enter applies, Esc puts it back; a 0-1 slider shown in % takes "50").
    local s = CreateFrame("Frame", nil, parent)
    s:SetSize(w, 32)
    local pct = maxv <= 1 and minv >= 0 and step < 1   -- shown in %: typed numbers are percent
    s.label = K.Text(s, "GameFontHighlightSmall"); s.label:SetPoint("TOPLEFT", 0, -2)
    s.box = CreateFrame("EditBox", nil, s)
    s.box:SetSize(46, 18); s.box:SetPoint("TOPRIGHT", 0, 0)
    s.box:SetAutoFocus(false); s.box:SetFontObject("GameFontHighlightSmall"); s.box:SetJustifyH("CENTER")
    s.box:SetTextInsets(3, 3, 0, 0); s.box:SetMaxLetters(8)
    K.Box(s.box, K.FIELD, K.EDGE)
    s.label:SetPoint("RIGHT", s.box, "LEFT", -6, 0); s.label:SetJustifyH("LEFT"); s.label:SetWordWrap(false)
    s.track = CreateFrame("Button", nil, s)
    s.track:SetPoint("BOTTOMLEFT", 5, 4); s.track:SetPoint("BOTTOMRIGHT", -5, 4); s.track:SetHeight(6)
    s.track:SetHitRectInsets(-6, -6, -8, -8)   -- an easy target, both ends included
    K.Box(s.track, K.FIELD, K.EDGE)
    s.fill = s.track:CreateTexture(nil, "ARTWORK"); s.fill:SetTexture(WHITE)
    s.fill:SetVertexColor(K.A[1], K.A[2], K.A[3], 0.55); s.fill:SetPoint("TOPLEFT", 1, -1); s.fill:SetPoint("BOTTOMLEFT", 1, 1)
    s.thumb = CreateFrame("Frame", nil, s.track)
    s.thumb:SetSize(10, 16)
    K.Box(s.thumb, K.GOLD, K.GOLD)   -- the thumb is your setting: gold
    s.thumb:EnableMouse(false)   -- the track takes the clicks (its hit area covers the thumb)
    local function clamp(v)
        v = math.floor((v - minv) / step + 0.5) * step + minv
        return math.max(minv, math.min(maxv, v))
    end
    -- as many decimals as the step needs (a 0.001 step keeps 0.505; Codex 12-20)
    local places = 0
    do local st = pct and step * 100 or step
        while places < 4 and math.abs(st * 10 ^ places - math.floor(st * 10 ^ places + 0.5)) > 1e-9 do places = places + 1 end
    end
    local function boxText(v)
        if pct then v = v * 100 end
        if places == 0 then return tostring(math.floor(v + 0.5)) end
        return ((("%." .. places .. "f"):format(v)):gsub("0+$", ""):gsub("%.$", ""))
    end
    function s:Show_(v)
        local p = (maxv > minv) and (v - minv) / (maxv - minv) or 0
        local tw = self.track:GetWidth() or w
        self.fill:SetWidth(math.max(1, (tw - 2) * p))
        self.thumb:ClearAllPoints(); self.thumb:SetPoint("CENTER", self.track, "LEFT", tw * p, 0)
        self.label:SetText(("%s: |cfff0b040%s|r"):format(label, fmt and fmt(v) or tostring(v)))
        if not self.box:HasFocus() then self.box:SetText(boxText(v)) end
    end
    function s:Sync() self:Show_(get() or minv) end
    -- dragging: show at once, apply at most every 0.1 s, and once more on release
    local shown, applied, lastApply = nil, nil, 0
    local function apply(v)
        if v ~= applied and v ~= get() then set(v) end
        applied, lastApply = v, GetTime()
    end
    local function underCursor()
        local x = GetCursorPosition() / (s.track:GetEffectiveScale() or 1)
        local left, tw = s.track:GetLeft() or 0, s.track:GetWidth() or w
        return clamp(minv + (x - left) / tw * (maxv - minv))
    end
    local function fromCursor()
        local v = underCursor()
        if v ~= shown then shown = v; s:Show_(v) end
        if GetTime() - lastApply >= 0.1 then apply(v) end
    end
    s.track:SetScript("OnMouseDown", function(t, button)
        if button ~= "LeftButton" then return end   -- right-click doesn't move it (Codex 12-20)
        s.box:ClearFocus()                          -- a drag wins over a half-typed number (Codex 12-20)
        shown, applied, lastApply = nil, nil, 0
        fromCursor()
        t:SetScript("OnUpdate", function(u)
            if not IsMouseButtonDown("LeftButton") then
                u:SetScript("OnUpdate", nil)
                shown = underCursor(); s:Show_(shown); apply(shown)   -- where it was let go (Codex 12-20)
                return
            end
            fromCursor()
        end)
    end)
    s.track:EnableMouseWheel(true)
    s.track:SetScript("OnMouseWheel", function(_, d)
        local v = clamp((get() or minv) + d * step)
        set(v); s:Show_(v)
    end)
    -- typing a number
    s.box:SetScript("OnEnterPressed", function(e)
        local typed = e:GetText() or ""   -- read before letting go (losing focus puts the current value back)
        e:ClearFocus()                     -- then never keep the keyboard, whatever was typed
        local n = tonumber((typed:gsub("[%%%s]", "")))   -- one value: gsub also returns a count (Lua 5.1: tonumber(s, base))
        if not n then s:Sync() return end
        if pct then n = n / 100 end
        local v = clamp(n)
        if v ~= get() then set(v) end
        s:Show_(v)
    end)
    s.box:SetScript("OnEscapePressed", function(e) e:ClearFocus(); s:Sync() end)
    s.box:SetScript("OnEditFocusGained", function(e) K.Recolor(e, nil, { K.A[1], K.A[2], K.A[3], 0.9 }); e:HighlightText() end)
    s.box:SetScript("OnEditFocusLost", function(e) K.Recolor(e, nil, K.EDGE); e:HighlightText(0, 0); s:Sync() end)
    s.box:SetScript("OnHide", s.box.ClearFocus)
    s:SetScript("OnSizeChanged", function(f) f:Sync() end)
    return s
end

-- a choice: label, then one button per option, the chosen one lit. opts = { { val, text } }
function K.Choice(parent, label, opts, get, set)
    local c = CreateFrame("Frame", nil, parent)
    c:SetHeight(22)
    c.label = K.Text(c, "GameFontHighlightSmall", label); c.label:SetPoint("LEFT", 0, 0)
    local defs = {}
    for _, o in ipairs(opts) do defs[#defs + 1] = { o[1], o[2] } end
    c.seg = K.Segments(c, defs, 56, function(v) set(v); c:Sync() end)
    c.seg[1]:SetPoint("LEFT", 110, 0)
    function c:Sync() self.seg:Select(get()) end
    c:SetWidth(110 + #opts * 60)
    return c
end

-- a settings page: blocks laid out in columns (a block never splits). blocks = { { title = "...", items = {
--   { "check", label, get, set, tip }, { "choice", label, opts, get, set }, { "slider", label, min, max, step, fmt, get, set },
--   { "note", text } } }. Returns the page; page:Sync() re-reads every value (call it on show: settings change elsewhere too).
function K.SettingsPage(parent, blocks, colW)
    -- blocks go into as many columns as fit, each into the shortest one; taller than the page scrolls
    local outer = CreateFrame("ScrollFrame", nil, parent)
    outer:SetAllPoints()
    local page = CreateFrame("Frame", nil, outer)
    outer:SetScrollChild(page)
    outer.syncs = {}
    page.syncs = outer.syncs
    colW = colW or 340
    local W = parent:GetWidth() or 0
    if W < 300 then W = 960 end
    page:SetSize(W, 10)
    outer:SetScript("OnSizeChanged", function(s, w) if w and w > 0 then page:SetWidth(w) end end)
    outer:EnableMouseWheel(true)
    outer:SetScript("OnMouseWheel", function(s, d)
        local max = math.max(0, page:GetHeight() - s:GetHeight())
        s:SetVerticalScroll(math.max(0, math.min(max, s:GetVerticalScroll() - d * 40)))
    end)
    local function tipOn(f, title, body)
        if not body then return end
        f:HookScript("OnEnter", function(s)
            GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:AddLine(title)
            GameTooltip:AddLine(body, 0.8, 0.8, 0.8, true); GameTooltip:Show()
        end)
        f:HookScript("OnLeave", function() GameTooltip:Hide() end)
    end
    local function heightOf(b)
        local h = 26
        for _, it in ipairs(b.items) do
            h = h + ((it[1] == "slider") and 38 or (it[1] == "note") and (it.h or 30) or (it[1] == "button") and 28
                or (it[1] == "number") and 26 or 24)
        end
        return h + 10
    end
    local ncols = math.max(1, math.floor((W - 16) / (colW + 24)))
    local colY = {}
    for c = 1, ncols do colY[c] = -12 end
    for _, b in ipairs(blocks) do
        local _ = heightOf(b)
        local col = 1
        for c = 2, ncols do if colY[c] > colY[col] then col = c end end
        local x, y = 16 + (col - 1) * (colW + 24), colY[col]
        local hd = K.Text(page, "GameFontNormal", K.ICE .. b.title .. "|r")
        hd:SetPoint("TOPLEFT", x, y)
        local ln = page:CreateTexture(nil, "ARTWORK"); ln:SetTexture(WHITE)
        ln:SetVertexColor(K.A[1], K.A[2], K.A[3], 0.35); ln:SetPoint("TOPLEFT", hd, "BOTTOMLEFT", 0, -3); ln:SetSize(colW, 1)
        y = y - 26
        for _, it in ipairs(b.items) do
            local kind = it[1]
            if kind == "check" then
                local get, set = it[3], it[4]
                local cb = K.Check(page, it[2], function(_, on) set(on) end)
                cb:SetPoint("TOPLEFT", x + (it.indent and 16 or 0), y - 3)
                tipOn(cb, it[2], it[5])
                page.syncs[#page.syncs + 1] = function() cb:SetChecked(get() and true or false) end
                y = y - 24
            elseif kind == "choice" then
                local ch = K.Choice(page, it[2], it[3], it[4], it[5])
                ch:SetPoint("TOPLEFT", x, y)
                page.syncs[#page.syncs + 1] = function() ch:Sync() end
                y = y - 24
            elseif kind == "slider" then
                local sl = K.Slider(page, math.min(260, colW - 20), it[2], it[3], it[4], it[5], it[6], it[7], it[8])
                sl:SetPoint("TOPLEFT", x, y - 2)
                page.syncs[#page.syncs + 1] = function() sl:Sync() end
                y = y - 38
            elseif kind == "note" then
                local n = K.Text(page, "GameFontDisableSmall", it[2]); n:SetPoint("TOPLEFT", x, y - 2); n:SetWidth(colW)
                y = y - (it.h or 30)
            elseif kind == "number" then   -- { "number", label, get, set, tip }: a small box, saved on Enter
                local lbl = K.Text(page, "GameFontHighlightSmall", it[2]); lbl:SetPoint("TOPLEFT", x, y - 5)
                local e = CreateFrame("EditBox", nil, page)
                e:SetSize(64, 20); e:SetPoint("LEFT", lbl, "RIGHT", 8, 0)
                e:SetAutoFocus(false); e:SetNumeric(true); e:SetFontObject("GameFontHighlightSmall"); e:SetTextInsets(6, 6, 0, 0)
                K.Box(e, K.FIELD, K.EDGE)
                local get, set = it[3], it[4]
                e:SetScript("OnEnterPressed", function(s) set(tonumber(s:GetText()) or 0); s:ClearFocus() end)
                e:SetScript("OnEscapePressed", function(s) s:SetText(tostring(get() or 0)); s:ClearFocus() end)
                e:SetScript("OnEditFocusLost", function(s) s:SetText(tostring(get() or 0)) end)
                e:SetScript("OnHide", e.ClearFocus)
                tipOn(e, it[2], it[5])
                page.syncs[#page.syncs + 1] = function() e:SetText(tostring(get() or 0)) end
                y = y - 26
            elseif kind == "button" then   -- { "button", label, onClick, tip }
                local b = K.Button(page, it[2], math.max(120, #it[2] * 7 + 24), it[3])
                b:SetPoint("TOPLEFT", x, y - 2)
                if it[4] then
                    b:HookScript("OnEnter", function(s)
                        GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:AddLine(it[2])
                        GameTooltip:AddLine(it[4], 0.8, 0.8, 0.8, true); GameTooltip:Show()
                    end)
                    b:HookScript("OnLeave", function() GameTooltip:Hide() end)
                end
                y = y - 28
            elseif kind == "dropdown" then   -- { "dropdown", label, options() -> { {value, label} }, get, set, tip }
                local lbl = K.Text(page, "GameFontHighlightSmall", it[2]); lbl:SetPoint("TOPLEFT", x, y - 5)
                local optsFn, get, set = it[3], it[4], it[5]
                local function labelOf(v)
                    for _, o in ipairs(optsFn() or {}) do if o.value == v then return o.label or o.text or tostring(v) end end
                    return tostring(v or "")
                end
                local b = K.Button(page, "", 160, nil)
                b.text:SetWidth(150); b.text:SetWordWrap(false)   -- a long choice stays inside the button
                if lbl:GetStringWidth() > colW - 176 then   -- a long label: the dropdown goes under it
                    lbl:SetWidth(colW); lbl:SetWordWrap(true)
                    b:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", 0, -4)
                    y = y - (lbl:GetStringHeight() or 14) - 10   -- room for the button under it (12-20)
                else
                    b:SetPoint("LEFT", lbl, "RIGHT", 8, 0)
                end
                b:SetScript("OnClick", function(s)
                    if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
                    MenuUtil.CreateContextMenu(s, function(_, root)
                        for _, o in ipairs(optsFn() or {}) do
                            root:CreateRadio(o.label or o.text or tostring(o.value), function() return get() == o.value end,
                                function() set(o.value); s:SetLabel(labelOf(o.value)) end)
                        end
                    end)
                end)
                tipOn(b, it[2], it[6])
                page.syncs[#page.syncs + 1] = function() b:SetLabel(labelOf(get())) end
                y = y - 26
            end
        end
        colY[col] = y - 10
    end
    local low = 0
    for c = 1, ncols do low = math.min(low, colY[c]) end
    page:SetHeight(-low + 10)
    function outer:Sync() for _, fn in ipairs(self.syncs) do pcall(fn) end end
    outer:SetScript("OnShow", function(p) p:Sync() end)
    return outer
end

-- An addon's own Blizzard Options category (Esc > Options > AddOns > name), read back from Blizzard's settings
-- registry as blocks for K.SettingsPage: its check boxes, sliders, dropdowns and buttons, with the addon's own
-- labels, tooltips, getters and setters (nothing re-declared, nothing changed in the addon). A section header
-- starts a new block; long runs are cut into blocks of `per` items.
-- a category by its name: walk the list (Settings.GetCategory wants the category's ID on WoW Forever, a number,
-- so a name found nothing; seen 2026-11-24)
-- Shift-click a link into chat. 12.x: ChatFrameUtil.InsertLink; ChatEdit_InsertLink only lives in Blizzard's
-- deprecated-API addon, which a player can have off (Codex 2026-11-25)
function K.InsertLink(link)
    local fn = (ChatFrameUtil and ChatFrameUtil.InsertLink) or _G.ChatEdit_InsertLink
    if fn and link then return fn(link) end
end

function K.SettingsCategory(name)
    if not (SettingsPanel and SettingsPanel.GetAllCategories) then return nil end
    for _, c in ipairs(SettingsPanel:GetAllCategories() or {}) do
        if c.GetName and c:GetName() == name then return c end
    end
end

function K.FromBlizzardSettings(categoryName, firstTitle, per)
    per = per or 14
    local cat = type(categoryName) == "table" and categoryName or K.SettingsCategory(categoryName)   -- a name, or the category itself (a subcategory)
    if cat and cat.voidSettings then cat = cat.voidSettings end   -- a kit page (K.OptionsPage): the settings it shows
    local layout = cat and SettingsPanel and SettingsPanel.GetLayout and SettingsPanel:GetLayout(cat)
    local inits = layout and layout.GetInitializers and layout:GetInitializers()
    if not inits then return nil end
    local blocks, cur = {}, nil
    local function newBlock(title) cur = { title = title, items = {} }; blocks[#blocks + 1] = cur end
    newBlock(firstTitle or "Settings")
    local function tipOf(t) if type(t) == "function" then local ok, v = pcall(t); return ok and v or nil end return t end
    for _, init in ipairs(inits) do
        local d = init.GetData and init:GetData() or init.data or {}
        local s = d.setting
        if #cur.items >= per then
            local base = cur.base or cur.title
            newBlock(base .. " (more)"); cur.base = base; cur.more = true
        end
        if s and s.GetValue and s.SetValue then
            local name = s.GetName and s:GetName() or "?"
            local get = function() return s:GetValue() end
            local set = function(v) s:SetValue(v) end
            local o = d.options
            if type(o) == "table" and o.minValue and o.maxValue then
                local step = (o.steps and o.steps > 0) and (o.maxValue - o.minValue) / o.steps or 1
                local fmt = function(v)
                    if o.maxValue <= 1 then return ("%d%%"):format(math.floor(v * 100 + 0.5)) end
                    return (step < 1) and ("%.2f"):format(v) or ("%d"):format(math.floor(v + 0.5))
                end
                cur.items[#cur.items + 1] = { "slider", name, o.minValue, o.maxValue, step, fmt, get, set }
            elseif type(o) == "function" then
                cur.items[#cur.items + 1] = { "dropdown", name, function() local ok, v = pcall(o); return ok and v or {} end, get, set, tipOf(d.tooltip) }
            elseif type(s:GetValue()) == "boolean" then
                cur.items[#cur.items + 1] = { "check", name, get, set, tipOf(d.tooltip) }
            end
        elseif d.buttonClick then
            cur.items[#cur.items + 1] = { "button", d.name or d.buttonText or "?", function() d.buttonClick() end, tipOf(d.tooltip) }
        elseif d.name and not d.setting then
            newBlock(d.name)   -- a section header
        end
    end
    local out = {}
    for _, b in ipairs(blocks) do
        local prev = out[#out]
        if #b.items > 0 and b.more and prev and prev.base == b.base and #b.items <= 3 then
            -- a short tail of a cut run joins the block before it: no second "Nameplates (more)" header over one
            -- check box (seen on retail 2026-12-21)
            for _, it in ipairs(b.items) do prev.items[#prev.items + 1] = it end
        elseif #b.items > 0 then
            out[#out + 1] = b
        end
    end
    -- still more than one "(more)" block of the same run: number them so no two headers read the same
    local seen = {}
    for _, b in ipairs(out) do
        if b.more then
            seen[b.base] = (seen[b.base] or 0) + 1
            if seen[b.base] > 1 then b.title = b.base .. " (more " .. seen[b.base] .. ")" end
        end
    end
    return out
end

-- a page in the game's Options -> AddOns list drawn with the kit (2027-01-01, the user: "this was a settings page": the
-- Blizzard-made pages still had Blizzard's tick boxes and sliders). settingsCategory = a vertical category made with
-- Settings.RegisterVerticalLayoutCategory and NOT added to the list: it only holds the settings (the Void windows read
-- it too); this page shows them as a K.SettingsPage. parent = the page to sit under (nil: an entry of its own).
-- filter(blocks) may drop items. Returns the page's category (Settings.OpenToCategory(cat:GetID()) opens it).
function K.OptionsPage(name, settingsCategory, firstTitle, parent, colW, filter)
    if not (Settings and Settings.RegisterCanvasLayoutCategory) then return nil end
    local page = CreateFrame("Frame")
    page:Hide()
    K.Box(page, K.PANEL, K.EDGE, 10)
    page:SetScript("OnShow", function(p)
        if p.settings then if p.settings.Sync then p.settings:Sync() end return end
        local blocks = K.FromBlizzardSettings(settingsCategory, firstTitle)
        if not blocks or #blocks == 0 then return end
        if filter then filter(blocks) end
        local title = K.Text(p, "GameFontNormalLarge", K.ICE .. name .. "|r")
        title:SetPoint("TOPLEFT", 16, -14)
        local body = CreateFrame("Frame", nil, p)
        body:SetPoint("TOPLEFT", 6, -40); body:SetPoint("BOTTOMRIGHT", -6, 6)
        p.settings = K.SettingsPage(body, blocks, colW or 300)
        p.settings:Sync()   -- made while shown: its own OnShow never ran, so read the values now
    end)
    local cat
    if parent then
        cat = Settings.RegisterCanvasLayoutSubcategory(parent, page, name)
    else
        cat = Settings.RegisterCanvasLayoutCategory(page, name)
        Settings.RegisterAddOnCategory(cat)
    end
    if cat then cat.voidSettings = settingsCategory end   -- found by name, the page leads to its settings
    return cat
end

-- An addon's hand-drawn Blizzard Options panel (a canvas category, e.g. VoidSequencer's rotation editor), shown inside
-- a hub page: the hub parents the addon's own frame into the page while the page is open, exactly as Blizzard's
-- Options window does when it shows that category (SettingsPanelMixin:DisplayLayout); opening it in Blizzard's
-- Options later takes it back the same way. Its own OnShow refreshes it. Returns the holder, or nil (no such canvas).
function K.CanvasPage(host, categoryName)
    local cat = K.SettingsCategory(categoryName)
    local layout = cat and SettingsPanel and SettingsPanel.GetLayout and SettingsPanel:GetLayout(cat)
    local isCanvas = layout and layout.GetLayoutType and SettingsLayoutMixin and SettingsLayoutMixin.LayoutType
        and layout:GetLayoutType() == SettingsLayoutMixin.LayoutType.Canvas
    local frame = isCanvas and layout.GetFrame and layout:GetFrame()
    if not frame then return nil end
    local holder = CreateFrame("Frame", nil, host)
    holder:SetAllPoints()
    local function attach(h)
        frame:SetParent(h)
        frame:ClearAllPoints()
        frame:SetAllPoints(h)
        frame:Show()
        local fn = frame.OnRefresh or frame.refresh
        if type(fn) == "function" then pcall(fn, frame) end
    end
    -- opened in a fight: attach when it ends, if the page is still up (Codex 11-25: it stayed blank)
    local wait = CreateFrame("Frame")
    wait:SetScript("OnEvent", function(self)
        self:UnregisterAllEvents()
        if holder:IsVisible() and not InCombatLockdown() then attach(holder) end
    end)
    holder:SetScript("OnShow", function(h)
        if InCombatLockdown() then wait:RegisterEvent("PLAYER_REGEN_ENABLED") return end
        attach(h)
    end)
    return holder
end

----------------------------------------------------------------------
-- Events only while a panel is on screen (the user, 2026-11-24: "i dont want this to bloat the game ... even
-- with lower end computers"). Registered when the panel shows, all dropped when it hides (hiding the hub
-- hides every page), so a closed hub listens to nothing. A burst = one fn() `delay` s later, only if the
-- panel is still up; delay 0 = fn(event, ...) at once. Pages redraw on show, so nothing missed while hidden.
----------------------------------------------------------------------
function K.LiveEvents(panel, events, fn, delay)
    local ev = CreateFrame("Frame")
    local queued
    ev:SetScript("OnEvent", function(_, e, ...)
        if delay == 0 then fn(e, ...) return end
        if queued then return end
        queued = true
        C_Timer.After(delay or 0.5, function()
            queued = false
            if panel:IsVisible() then fn() end
        end)
    end)
    local function on() for _, e in ipairs(events) do pcall(ev.RegisterEvent, ev, e) end end
    panel:HookScript("OnShow", on)
    panel:HookScript("OnHide", function() ev:UnregisterAllEvents() end)
    if panel:IsVisible() then on() end
    return ev
end
