----------------------------------------------------------------------
-- VoidMove (shared; one identical copy per addon, like CharSettings):
-- every Void box and window can be dragged, and comes back where the
-- player left it after a /reload or a restart.
--
-- The user, 2026-11-12: "all boxes on all the addons that pop up need the
-- ability to be moved and then stay where it was moved to even after a
-- restart". So one rule everywhere: a plain left-drag moves it (no hidden
-- Shift), it stays on screen, and the spot is saved account-wide in the
-- addon's own SavedVariables (CharSettings keeps positions account-wide).
--
-- Usage, once the addon's SavedVariables exist (ADDON_LOADED or later; a
-- box made earlier is placed again when it first shows):
--   ns.Move(frame, { db = function() return VoidXDB end, key = "alert" })
-- Options:
--   db       function returning the addon's SavedVariables table (required);
--            the spot goes in db.positions[key]
--   key      name of this box (required)
--   handle   what to grab (a title bar); default the frame itself; false = nothing
--            yet (a holder that lets the mouse through: add its children with
--            ns.MoveHandle(frame, child))
--   modifier "shift" / "alt" / "ctrl": only drag while that key is down
--            (for boxes whose own clicks do something); default none
--   clickThrough  with a modifier: the box lets the mouse through except
--            while that key is held (a marker in the middle of the screen
--            mustn't eat clicks in a fight)
--   onMoved  function(frame) after a drag ends (or a resize)
--   noScale  true: this box keeps its size (no Ctrl + Alt + wheel)
--   scale    { get = fn, set = fn(s or nil), min, max }: a box with its own size setting (a slider) keeps it there,
--            so the slider and Ctrl + Alt + wheel are one size; set(nil) on reset = its default
-- ns.MoveReset(frame) puts it back where the addon first put it, at its first size.
--
-- Size (the user, 2026-12-27: every piece of every addon must scale; the coat ring was right on the 32" screen and too
-- big on the laptop): Ctrl + Alt + mouse wheel over a box grows or shrinks THAT box (only the one under the mouse),
-- kept centred where it is, saved next to its spot (db.scales[key]). Never plain or one-modifier wheel: players bind
-- Ctrl, Alt and Ctrl + wheel to other things. Our boxes take the wheel only while Ctrl and Alt are both held, so the
-- plain wheel (camera zoom, scrolling) and every other combination pass through untouched. Cost: one key-state event
-- when a modifier changes, which returns at once unless Ctrl and Alt are both down.
-- Protected (secure) frames move and are placed only out of combat.
----------------------------------------------------------------------
local _, ns = ...

local pending = {}   -- protected frames waiting for combat to end
local waiter

local function canTouch(f)
    return not (InCombatLockdown() and f:IsProtected())
end

local function later(f)
    pending[f] = true
    if not waiter then
        waiter = CreateFrame("Frame")
        waiter:SetScript("OnEvent", function()
            for g in pairs(pending) do
                pending[g] = nil
                if g.voidMove then g.voidMove.place(g) end
            end
        end)
    end
    waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
end

local function store(m)
    local db = m.db()
    if type(db) ~= "table" then return nil end
    if type(db.positions) ~= "table" then db.positions = {} end
    return db.positions
end

-- sizes: db.scales[key] (made only when a size is saved), or the box's own size setting (opts.scale)
local MIN_SCALE, MAX_SCALE, STEP = 0.5, 2, 0.05
local function savedScale(m)
    if m.scaleIO and m.scaleIO.get then return tonumber(m.scaleIO.get()) end
    local db = m.db()
    return type(db) == "table" and type(db.scales) == "table" and tonumber(db.scales[m.key]) or nil
end
local function saveScale(m, s)
    if m.scaleIO and m.scaleIO.set then m.scaleIO.set(s); return end
    local db = m.db()
    if type(db) ~= "table" then return end
    if type(db.scales) ~= "table" then db.scales = {} end
    db.scales[m.key] = s
end
local function savePos(f, m)
    local pos = store(m)
    local p, _, rp, x, y = f:GetPoint(1)
    if pos and p then
        pos[m.key] = { p, rp, math.floor(x * 10 + 0.5) / 10, math.floor(y * 10 + 0.5) / 10 }
    end
end
-- after a window's own SetScale: every 1 px rim snaps again (VoidStyle's, the kit's, and the Void hub kit's: 12-28 the
-- Void look moved into the kits)
local function refitLines()
    if ns.Style and ns.Style.RefitLines then ns.Style.RefitLines() end
    if ns.Kit and ns.Kit.RefitLines then ns.Kit.RefitLines() end
    local hub = rawget(_G, "VoidHubWin")
    if hub and hub.Kit and hub.Kit.RefitLines and hub.Kit ~= ns.Kit then hub.Kit.RefitLines() end
end

-- a new size, keeping the box's middle where it is on screen
-- Keeps the middle where the player put it. Near a screen edge the game pushes a grown box back on screen; the middle it
-- was given is kept (f.voidMoveWant, with where the game really put it), and while the box still sits there (not dragged
-- since) the next step starts from that middle, so growing then shrinking brings it back to its spot (live 12-27: the
-- bounty board crept 6 px left, the bag window ~30 px, each grow and shrink at the edge).
local function rescale(f, s)
    local cx, cy = f:GetCenter()
    local es = f:GetEffectiveScale()
    f:SetScale(s)
    if cx and cy then
        local px, py = cx * es, cy * es   -- (its middle in screen units)
        local w = f.voidMoveWant
        if w and math.abs(w.gx - px) < 1 and math.abs(w.gy - py) < 1 then px, py = w.x, w.y end
        local es2 = f:GetEffectiveScale()
        f:ClearAllPoints()
        f:SetPoint("CENTER", UIParent, "BOTTOMLEFT", px / es2, py / es2)
        local nx, ny = f:GetCenter()
        f.voidMoveWant = nx and { x = px, y = py, gx = nx * es2, gy = ny * es2 } or nil
    end
    refitLines()
end

local boxes = setmetatable({}, { __mode = "k" })   -- frame -> its voidMove (boxes that size)
local wheelOn = {}                                  -- the boxes we gave the wheel to while Ctrl + Alt are held
local function sizeKeysDown() return IsControlKeyDown() and IsAltKeyDown() end
-- A box shown while Ctrl + Alt are already held takes the wheel at once, as the key watcher below would have given it
-- (it only hears key changes; Codex Astra 12-28: "the player must release and repress a modifier")
-- (Not also at registration: a box that turns its own wheel on after registering, keys held, would be marked ours and
-- lose its wheel on key-up - vmove-test "a box that scrolls keeps its wheel". Holding Ctrl + Alt while an addon loads
-- is not a real case; Codex Sol's suggestion declined for that reason, 12-28.)
local function wheelOnShow(f)
    f:HookScript("OnShow", function(s)
        local m = s.voidMove
        if m and not m.noScale and sizeKeysDown() and not wheelOn[s] and canTouch(s) and not s:IsMouseWheelEnabled() then
            s:EnableMouseWheel(true); wheelOn[s] = true
        end
    end)
end

local function onWheel(f, delta)
    local m = f.voidMove
    if not (m and sizeKeysDown()) or m.noScale or not canTouch(f) then return end
    local io = m.scaleIO or {}
    local s = math.max(io.min or MIN_SCALE, math.min(io.max or MAX_SCALE, math.floor((f:GetScale() + delta * STEP) * 100 + 0.5) / 100))
    if math.abs(s - f:GetScale()) < 0.001 then return end
    if GameTooltip and GameTooltip:IsOwned(f) then GameTooltip:Hide() end
    rescale(f, s)
    if not m.sizeOnly then savePos(f, m) end   -- (a size-only box saves its spot its own way: onSized)
    saveScale(m, s)
    if m.onMoved then m.onMoved(f) end
    if m.onSized then m.onSized(f) end
end

-- Ctrl + Alt down: every shown box takes the wheel (the game sends it only to the one under the mouse); up: given back
do
    local w = CreateFrame("Frame")
    w:RegisterEvent("MODIFIER_STATE_CHANGED")
    -- a protected box (the coat ring) can't give the wheel back mid-fight: it does when the fight ends (Codex Sol 12-27)
    w:RegisterEvent("PLAYER_REGEN_ENABLED")
    w:SetScript("OnEvent", function()
        if not sizeKeysDown() then
            if next(wheelOn) then
                for f in pairs(wheelOn) do
                    if canTouch(f) then f:EnableMouseWheel(false); wheelOn[f] = nil end
                end
            end
            return
        end
        for f, m in pairs(boxes) do
            if not m.noScale and not wheelOn[f] and f:IsVisible() and canTouch(f) and not f:IsMouseWheelEnabled() then
                f:EnableMouseWheel(true)
                wheelOn[f] = true
            end
        end
    end)
end

local function modifierDown(mod)
    if mod == "shift" then return IsShiftKeyDown() end
    if mod == "alt" then return IsAltKeyDown() end
    if mod == "ctrl" then return IsControlKeyDown() end
    return true
end

-- The frame's anchors, to put it back on reset.
local function anchors(f)
    local out = {}
    for i = 1, f:GetNumPoints() do
        local p, rel, rp, x, y = f:GetPoint(i)
        out[i] = { p, rel, rp, x, y }
    end
    return out
end

local setupLater = {}   -- secure frames made in combat: set up once it ends

function ns.Move(f, opts)
    if not f or f.voidMove then return f end
    if not canTouch(f) then
        -- even EnableMouse is blocked on a secure frame in combat
        if not setupLater[f] then
            setupLater[f] = opts
            local w = CreateFrame("Frame")
            w:RegisterEvent("PLAYER_REGEN_ENABLED")
            w:SetScript("OnEvent", function(self)
                self:UnregisterEvent("PLAYER_REGEN_ENABLED")
                local o = setupLater[f]
                setupLater[f] = nil
                if o then ns.Move(f, o) end
            end)
        end
        return f
    end
    local m = {
        db = opts.db, key = opts.key, modifier = opts.modifier, onMoved = opts.onMoved,
        home = anchors(f), homeScale = f:GetScale(), noScale = opts.noScale, scaleIO = opts.scale,
    }
    if not m.noScale then
        boxes[f] = m
        -- (a wheel handler turns the wheel on by itself in WoW: put it back as it was, or every box would swallow the
        -- plain wheel, the camera zoom; Codex Sol 12-27)
        local had = f:IsMouseWheelEnabled()
        f:HookScript("OnMouseWheel", onWheel)
        if not had and f:IsMouseWheelEnabled() then f:EnableMouseWheel(false) end
    end
    f.voidMove = m
    if not m.noScale then wheelOnShow(f) end
    f:SetMovable(true)
    f:SetClampedToScreen(true)

    -- Put it where it was saved (true when there was a saved spot).
    function m.place(g)
        -- the saved size first: the saved spot is in the box's own (scaled) units
        local s = not m.noScale and savedScale(m)
        if s and canTouch(g) and math.abs(g:GetScale() - s) > 0.001 then g:SetScale(s); refitLines() end
        local pos = store(m)
        local p = pos and pos[m.key]
        if type(p) ~= "table" or type(p[1]) ~= "string" then return false end
        if not canTouch(g) then later(g); return true end
        g:ClearAllPoints()
        g:SetPoint(p[1], UIParent, p[2] or p[1], tonumber(p[3]) or 0, tonumber(p[4]) or 0)
        return true
    end

    m.attach = function(handle)
        handle:RegisterForDrag("LeftButton")
        handle:HookScript("OnDragStart", function()
            if not modifierDown(m.modifier) or not canTouch(f) then return end
            -- a tooltip over the box hides where it is going (the user, 2026-11-12)
            if GameTooltip and (GameTooltip:IsOwned(handle) or GameTooltip:IsOwned(f)) then GameTooltip:Hide() end
            m.moving = true
            f:StartMoving()
        end)
        handle:HookScript("OnDragStop", function()
            if not m.moving then return end
            m.moving = false
            f:StopMovingOrSizing()
            if f.SetUserPlaced then f:SetUserPlaced(false) end   -- ours, not the client's layout cache
            local p, _, rp, x, y = f:GetPoint(1)
            local pos = store(m)
            if pos and p then
                pos[m.key] = { p, rp, math.floor(x * 10 + 0.5) / 10, math.floor(y * 10 + 0.5) / 10 }
            end
            if m.onMoved then m.onMoved(f) end
        end)
    end

    -- handle = false: nothing to grab yet (a holder that lets the mouse through; its
    -- children are added with ns.MoveHandle)
    local handle = opts.handle
    if handle == nil then handle = f end
    if handle == false then
        -- no handle
    elseif opts.clickThrough and m.modifier then
        local function sync()
            if m.moving then return end   -- letting go of the key mid-drag mustn't strand the drag
            if canTouch(handle) then handle:EnableMouse(modifierDown(m.modifier) and f:IsShown()) end
        end
        local w = CreateFrame("Frame")
        w:RegisterEvent("MODIFIER_STATE_CHANGED")
        w:SetScript("OnEvent", sync)
        f:HookScript("OnShow", sync)
        sync()
    else
        handle:EnableMouse(true)
    end
    if handle then m.attach(handle) end
    -- A box you grab is a window: it opens in front of the Void windows already open and a
    -- click brings it forward (new ones opened BEHIND older ones on a fresh install, the
    -- user's son's PC 2026-11-16). Click-through markers and holders keep their place.
    local window = handle and not opts.clickThrough
    if window and f.SetToplevel then f:SetToplevel(true) end
    -- Boxes made before the SavedVariables loaded, or that the addon places
    -- again each time they open: the saved spot wins whenever it shows.
    -- (the Show hook too: an addon setting its OnShow script after this would drop the script hook)
    local function onShow(g) if not m.moving and g:IsShown() then m.place(g) end end
    f:HookScript("OnShow", function(g)
        onShow(g)
        -- (only here, when it really opens: a HUD calling :Show() on every refresh mustn't
        -- keep jumping over the window you're using)
        if window and canTouch(g) then g:Raise() end
    end)
    hooksecurefunc(f, "Show", onShow)
    hooksecurefunc(f, "SetShown", onShow)
    m.place(f)
    return f
end

-- Save where `f` is now (after a resize: StartSizing re-anchors the frame, so the old saved
-- spot would put it somewhere else after a restart).
function ns.MoveSave(f)
    local m = f and f.voidMove
    local pos = m and store(m)
    local p, _, rp, x, y = f:GetPoint(1)
    if pos and p then
        pos[m.key] = { p, rp, math.floor(x * 10 + 0.5) / 10, math.floor(y * 10 + 0.5) / 10 }
    end
end

-- Size only (12-27, the user: every piece of every addon can be scaled): a box that keeps its own drag code (the bag
-- window, the map, the hub window ...) still resizes with Ctrl + Alt + mouse wheel over it.
--   ns.MoveSize(frame, { db = fn, key = "name", onSized = function(frame) end, scale = { get, set, min, max } })
-- Call it right after the frame is made and BEFORE the addon puts it at its saved spot: the saved size goes on first,
-- so the spot (saved at that size) lands where it was. onSized(frame) runs after a resize: save the spot your own way
-- (the resize keeps its middle on screen and anchors it CENTER to UIParent BOTTOMLEFT). scale: as in ns.Move.
function ns.MoveSize(f, opts)
    if not f or f.voidMove or type(opts) ~= "table" then return f end
    local m = { db = opts.db, key = opts.key, homeScale = f:GetScale(), scaleIO = opts.scale, onSized = opts.onSized,
        sizeOnly = true }
    f.voidMove = m
    boxes[f] = m
    local had = f:IsMouseWheelEnabled()
    f:HookScript("OnMouseWheel", onWheel)
    if not had and f:IsMouseWheelEnabled() then f:EnableMouseWheel(false) end
    wheelOnShow(f)
    local s = savedScale(m)
    if s and canTouch(f) and math.abs(f:GetScale() - s) > 0.001 then f:SetScale(s); refitLines() end
    return f
end

-- One more thing to grab that moves `f` (e.g. each toast in a holder that lets the mouse
-- through). It keeps its own mouse setting.
function ns.MoveHandle(f, handle)
    local m = f and f.voidMove
    if m and handle and not handle.voidMoveFor then
        handle.voidMoveFor = f
        m.attach(handle)
    end
end

function ns.MoveReset(f)
    local m = f and f.voidMove
    if not m then return end
    if not m.sizeOnly then
        local pos = store(m)
        if pos then pos[m.key] = nil end
    end
    if savedScale(m) then saveScale(m, nil) end
    if not canTouch(f) then return end
    if m.sizeOnly then
        -- a size-only box: its size back around its middle, and its spot saved again its own way (Codex Sol 12-27)
        if m.homeScale and math.abs(f:GetScale() - m.homeScale) > 0.001 then
            rescale(f, m.homeScale)
            if m.onSized then m.onSized(f) end
        end
        return
    end
    if m.homeScale and math.abs(f:GetScale() - m.homeScale) > 0.001 then f:SetScale(m.homeScale); refitLines() end
    f:ClearAllPoints()
    for _, a in ipairs(m.home) do
        f:SetPoint(a[1], a[2] or UIParent, a[3], a[4], a[5])
    end
end
