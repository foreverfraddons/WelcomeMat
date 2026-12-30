-- Setup mode: the real screen, live, with its pieces to drag around, and a panel with every option beside it.
-- User: "modules that can be pick and chose and moved around and customize", separate login and AFK screens "but also an option to make
-- them both the same", "a way to export the layout and share it", pieces that need another addon "visibly disabled and state they require those addons".
local W = WelcomeMat
local T, L = W.Theme, W.Layouts
local U = { on = false, which = "login", tab = "pieces", side = "r", share = { login = true, afk = true, mark = true, private = false } }
W.Setup = U
local root, stage, panel, list, scroll, body
local hist, WIDTH = {}, 500
local grab, pull, ghost

local function look() return W.Look() end
local function q() return W.ScreenOf(U.which) end
function U.Accent() return W.db and L.Accent(q()) or "#5aa9ff" end
local function ctx() return { which = U.which, since = U.which ~= "login" and W.Now() - 720 or (W.Char().cur or {}).start, edit = true, hide = q().sc.hide } end
local function many() local n = 0; for _ in pairs(U.multi or {}) do n = n + 1 end return n > 1 end        -- (several picked at once: Tools.lua)
local function sel() for _, m in ipairs(q().list) do if m.k == U.sel then return m end end end
function U.Busy() return grab ~= nil or pull ~= nil end

-- ------------------------------------------------------------------ changes
function U.Snap()
  local now = GetTime()
  if U.snapAt and now - U.snapAt < .7 and U.snapOf == U.sel then U.snapAt = now return end      -- (one long change = one step back)
  U.snapAt, U.snapOf = now, U.sel
  hist[#hist + 1] = { which = U.which, look = W.Copy(look()) }
  if #hist > 30 then table.remove(hist, 1) end
  local b = U.undoBtn
  if b and b.off then b.off = false; b.paint(b) end
end
local function put(l)            -- a whole look in place of the one in use
  local now = look()
  for k in pairs(now) do now[k] = nil end
  for k, v in pairs(l) do now[k] = v end
  L.Mend(now)
end
local function undo()
  local h = table.remove(hist)
  if not h then return end
  U.snapAt, U.code, U.kept = nil, nil, nil
  put(h.look); U.which = h.which
  U.Draw()
end
local draw
local function shown()
  W.Screen.Dress(q(), true)
  W.Screen.sc = q().sc; W.Scene.Now(q().sc)
  stage:Show(q(), ctx(), { edit = true }); U.Frame()
end
-- after a change: the stage always, the panel only when its controls look different now
local function changed(panelToo) U.code = nil; shown(); if panelToo ~= false then draw() end end
local function setting(fn, panelToo) return function(v) U.Snap(); fn(v); changed(panelToo) end end
local function option(m, k, panelToo) return setting(function(v) m.o[k] = v end, panelToo) end

-- ------------------------------------------------------------------ the frame around the piece you picked, dragging
function U.Frame()
  if not U.on then return end
  if W.Tools then W.Tools.Frames() end
  local s = root.sel
  if not s then
    s = CreateFrame("Frame", nil, root); root.sel = s
    s.tag = CreateFrame("Frame", nil, s); s.tag:SetPoint("BOTTOMLEFT", s, "TOPLEFT", 0, 3)
    s.t = T.Text(s.tag, 16, "b", true); s.t:SetPoint("LEFT", 8, 0); s.t:SetJustifyV("MIDDLE")
  end
  local p = U.sel and stage.pieces[U.sel]
  if not (p and p:IsShown()) or many() then if s then s:Hide() end return end
  local r, g, b = T.Hex(U.Accent())
  s:SetFrameLevel(200)
  s:ClearAllPoints(); s:SetPoint("TOPLEFT", p, "TOPLEFT", -5, 5); s:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", 5, -5)
  T.Paint(s, r, g, b, .08, 0, true, r, g, b, 1)
  s.t:SetText(L.PIECES[U.sel].n)
  s.t:SetTextColor(.04, .07, .11)
  s.tag:SetSize(math.ceil(s.t:GetStringWidth()) + 16, 24)
  T.Paint(s.tag, r, g, b, 1, 0)
  s:Show()
end
local function cursor() local x, y = GetCursorPosition(); local k = root:GetEffectiveScale(); return x / k, y / k end
local function limit(m)
  local half = (root:GetWidth() or 1920) / 2
  if m.at:sub(2) == "c" then m.x = W.Clamp(m.x, -half, half) else m.x = W.Clamp(m.x, 0, half * 2 - 60) end
  m.y = W.Clamp(m.y, 0, 1040)
end
local function drag()
  if not grab then return end
  if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then stage.onDrop() return end
  local x, y = cursor()
  local dx, dy = x - grab.x, y - grab.y
  if grab.lk or not grab.moved and math.abs(dx) + math.abs(dy) < 4 then return end
  if not grab.moved then grab.moved = true; U.snapAt = nil; U.Snap() end
  local m = grab.p.m
  local sn = function(v) return IsShiftKeyDown and IsShiftKeyDown() and math.floor(v + .5) or math.floor(v / 8 + .5) * 8 end
  m.x = sn(grab.mx + (m.at:sub(2) == "r" and -dx or dx))
  m.y = sn(grab.my + (m.at:sub(1, 1) == "b" and dy or -dy))
  limit(m)
  stage:One(grab.p, m)
  if W.Tools then W.Tools.Dragged(grab, stage, IsShiftKeyDown and IsShiftKeyDown()) end
end
-- the panel goes to the other side when it lies over the piece you picked in it
local function clear(k)
  local p = k and stage.pieces[k]
  if not p or not panel or not p:GetLeft() then return end
  local z, w = p.m.z, root:GetWidth()
  local l, r = p:GetLeft() * z, p:GetRight() * z
  if U.side == "r" and r > w - WIDTH and l > WIDTH then U.side = "l" elseif U.side == "l" and l < WIDTH and r < w - WIDTH then U.side = "r" end
end
function U.Pick(k, tab)
  if W.Tools then W.Tools.Picked(k) end
  U.sel = k
  if not grab then clear(k) end
  if k and tab ~= false then U.tab = "piece" end
  U.Frame(); draw(true)
end
-- a piece over the edge lies where you see it: on the screen
local function settle(p)
  local m = p.m
  local ix, iy = W.Pieces.Inside(stage, p)
  m.x = m.x + (m.at:sub(2) == "r" and -ix or ix); m.y = m.y + (m.at:sub(1, 1) == "b" and -iy or iy)
end
-- pulled out of the menu (user 2026-12-26: "I'd like to be able to drag these out onto the screen"): pressed there and moved, a tag with
-- its name follows the mouse; past the menu's edge it is the piece itself. Let go over the menu, or Escape = never mind.
local function fresh(k)            -- a new piece at the end of the list
  local l = q().list
  local n = #l
  local def = L.PIECES[k]
  l[n + 1] = L.Clean({ list = { { k = k, x = (n % 3 - 1) * 240, y = 330 + n % 4 * 60, at = "tc", d = (def.model or def.mark) and "full" or "tile", s = "panel", z = 1 } } }).list[1]
  if def.own then l[n + 1].d = "full"; if k ~= "photo" then l[n + 1].s, l[n + 1].y, l[n + 1].x = "text", 160, 0 end elseif k == "big" or k == "dest" or k == "where" then l[n + 1].d, l[n + 1].s = "head", "text" elseif def.draw or def.only or U.which ~= "login" and U.which ~= "afk" then l[n + 1].d = "full" end
  if def.own and k == "lvnum" then table.insert(l, 1, table.remove(l)); n = 0 end       -- (its rays lie behind the rest)
  if stage and (q().pages or 1) > 1 and stage.page > 1 then l[n + 1].pg = stage.page end
  if def.model or def.mark then l[n + 1].s = "text"; l[n + 1].y = 200 end
  return l[n + 1]
end
local function lay(m, at, left, top, w, h)      -- its top left corner here, counted from the corner it keeps its distance from
  local rw, rh = root:GetWidth(), 1080
  local c, d = at:sub(1, 1), at:sub(2)
  m.at = at
  m.x = math.floor((d == "l" and left or d == "r" and rw - left - w or left + w / 2 - rw / 2) + .5)
  m.y = math.floor((c == "t" and top or rh - top - h) + .5)
  local x, y = m.x, m.y
  limit(m)
  return x, y          -- (before it was held on the screen)
end
local function overPanel() return panel and panel:IsShown() and panel:IsMouseOver() end
local function noPull() pull = nil; if ghost then ghost:Hide() end end
local function stopPull()
  local out = grab and grab.pull
  if pull then pull.b.pulled = true end          -- (letting go over the button adds nothing any more)
  noPull()
  if out then grab = nil; undo() end
end
function U.Pull(b, k)
  if grab or U.asking then return end
  local x, y = cursor()
  pull = { b = b, k = k, x = x, y = y }
end
local function pulling()
  if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then noPull() return end      -- (let go before it was out)
  local x, y = cursor()
  if not pull.on then
    if math.abs(x - pull.x) + math.abs(y - pull.y) < 8 then return end
    pull.on, pull.b.pulled = true, true
    if not ghost then
      ghost = CreateFrame("Frame", "WelcomeMatPull", root); ghost:SetFrameLevel(260)
      ghost.i = ghost:CreateTexture(nil, "ARTWORK"); ghost.i:SetSize(20, 20); ghost.i:SetPoint("LEFT", 10, 0); ghost.i:SetVertexColor(.04, .07, .11)
      ghost.t = T.Text(ghost, 17, "b", true); ghost.t:SetPoint("LEFT", 38, 0); ghost.t:SetJustifyV("MIDDLE"); ghost.t:SetTextColor(.04, .07, .11)
    end
    local def = L.PIECES[pull.k]
    ghost.i:SetTexture(T.Icon(def.ic)); ghost.t:SetText(def.n)
    ghost:SetSize(math.ceil(ghost.t:GetStringWidth()) + 54, 38)
    local r, g, b = T.Hex(U.Accent())
    T.Paint(ghost, r, g, b, .95, 8)
  end
  local over = overPanel()
  local old; for _, e in ipairs(q().list) do if e.k == pull.k then old = e end end
  if not over and not grab and old and old.lk then noPull(); U.Pick(old.k) return end
  if not over and not grab then
    U.snapAt = nil; U.Snap()
    local m
    for _, e in ipairs(q().list) do if e.k == pull.k then m = e end end
    m = m or fresh(pull.k)
    U.sel, U.code = m.k, nil
    shown()
    local p = stage.pieces[m.k]
    local w, h = p:GetWidth() * m.z, p:GetHeight() * m.z
    local mx, my = lay(m, m.at, x - w / 2, 1080 - y - h / 2, w, h)
    stage:One(p, m); U.Frame()
    grab = { p = p, x = x, y = y, mx = mx, my = my, moved = true, pull = true }
  end
  ghost:SetShown(over and true or false)
  if over then ghost:ClearAllPoints(); ghost:SetPoint("CENTER", root, "BOTTOMLEFT", x, y) end
end
local function onGrab(p)
  if IsShiftKeyDown and IsShiftKeyDown() and W.Tools and U.which ~= "play" then      -- (let go without moving: one more is picked; moved: placed freely)
    T.Blur()
    local x, y = cursor()
    settle(p); grab = { p = p, x = x, y = y, mx = p.m.x, my = p.m.y, add = true, moved = p.m.lk and false or nil, lk = p.m.lk }
    W.Tools.Grabbed(grab, stage)
    return
  end
  if p.m.lk then T.Blur(); if U.sel ~= p.m.k or U.tab ~= "piece" then U.Pick(p.m.k) end return end          -- (locked: picked, not moved)
  settle(p)
  T.Blur()
  local x, y = cursor()
  grab = { p = p, x = x, y = y, mx = p.m.x, my = p.m.y }
  if not (U.multi and U.multi[p.m.k]) and (U.sel ~= p.m.k or U.tab ~= "piece" or U.multi) then U.Pick(p.m.k) end
  if W.Tools then W.Tools.Grabbed(grab, stage) end
end
local function onDrop()
  local g = grab
  if W.Tools then W.Tools.NoLines() end
  if g and g.pull and overPanel() then stopPull() return end
  grab = nil
  noPull()
  if g and g.add and not g.moved then W.Tools.Add(g.p.m.k) return end
  if g and g.moved then
    settle(g.p)
    for _, e in ipairs(g.many or {}) do settle(e.p) end
    U.code = nil; U.Frame(); draw() end
end
-- user 2026-12-25: "Can't place things behind the menu, make a hot key to press and hold to hide the menu, when you let go of the key
-- the menu comes back". Held down = the menu is away; what you drag stays in your hand either way.
U.HIDEKEY = "SPACE"
function U.Peek(on)
  on = on and U.on and panel and not W.Screen.Showing() and true or false
  if on == (U.peek or false) then return end
  U.peek, U.held = on, false
  if not U.on or W.Screen.Showing() then return end
  panel:SetShown(not on)
  root.hint:SetText("Let go of Space to bring the menu back")
  root.hint.t = nil; root.hint:SetAlpha(on and .9 or 0)
end
-- keys: arrows move the picked piece one step, Delete takes it off, Escape closes. -> true = used here
function U.Key(key)
  if U.keyFor then W.Tools.SetKey(key) return true end
  if key == U.HIDEKEY then if not U.wait then U.Peek(true) end return true end
  if key == "ESCAPE" then if pull then stopPull() elseif U.asking then U.Ask(nil) else U.Close() end return true end
  if grab or pull or U.asking then return true end
  if many() and W.Tools.Key(key) then return true end
  local m = sel()
  local d = ({ LEFT = { -1, 0 }, RIGHT = { 1, 0 }, UP = { 0, -1 }, DOWN = { 0, 1 } })[key]
  if m and d and not m.lk then
    U.Snap()
    local n = IsShiftKeyDown and IsShiftKeyDown() and 8 or 1
    m.x = m.x + d[1] * n * (m.at:sub(2) == "r" and -1 or 1)
    m.y = m.y + d[2] * n * (m.at:sub(1, 1) == "b" and -1 or 1)
    limit(m); U.code = nil; shown()
    if stage.pieces[m.k] then settle(stage.pieces[m.k]) end
    return true
  end
  if m and key == "DELETE" and U.which ~= "play" then U.Remove(m.k) return true end
  return true          -- (nothing you type here reaches the interface you can't see)
end
function U.Remove(k)
  U.snapAt = nil; U.Snap()
  local l = q().list
  for i, m in ipairs(l) do if m.k == k then table.remove(l, i) break end end
  if U.sel == k then U.sel = nil; if U.tab == "piece" then U.tab = "pieces" end end
  changed()
end
function U.Add(k)
  U.snapAt = nil; U.Snap()
  fresh(k)
  U.sel = k; U.tab = "piece"
  changed()
end
-- user 2026-12-25: "when hovering over a widget in edit mode show an x in the corner to remove it". One X, on the piece under the mouse
local kill
local function hover()
  if not U.on or W.Screen.Showing() then if kill then kill:Hide() end return end
  if kill and kill:IsShown() and kill:IsMouseOver() and kill.of and stage.pieces[kill.of] and not grab then return end
  local top, best
  if U.which ~= "play" and not grab and not (panel:IsShown() and panel:IsMouseOver()) then
    for k, p in pairs(stage.pieces) do
      if p.m and p:IsShown() and p:IsMouseOver() and (not top or p:GetFrameLevel() > best) then top, best = k, p:GetFrameLevel() end
    end
  end
  if not top then if kill then kill:Hide(); kill.of = nil end return end
  if not kill then
    kill = CreateFrame("Button", "WelcomeMatRemove", root)
    kill:SetSize(30, 30); kill:SetFrameLevel(210); kill:SetClampedToScreen(true)
    kill.i = kill:CreateTexture(nil, "ARTWORK"); kill.i:SetTexture(T.Icon("close")); kill.i:SetSize(18, 18); kill.i:SetPoint("CENTER")
    local function look(over) T.Paint(kill, over and .95 or .78, over and .28 or .2, over and .26 or .2, 1, 8, true, 1, 1, 1, over and 1 or .6) end
    look(false)
    kill:SetScript("OnEnter", function() look(true) end); kill:SetScript("OnLeave", function() look(false) end)
    kill:SetScript("OnClick", function()
      local k = kill.of
      kill:Hide(); kill.of = nil
      T.Blur()
      if k and stage.pieces[k] then U.Remove(k) end
    end)
  end
  -- (its right corner lies under the menu: the left one, below the name on the frame)
  local p = stage.pieces[top]
  local left = U.side == "r" and panel:IsShown() and (p:GetRight() or 0) * p.m.z > root:GetWidth() - WIDTH - 15
  if kill.of ~= top or kill.left ~= left or not kill:IsShown() then
    kill.of, kill.left = top, left
    kill:ClearAllPoints()
    if left then kill:SetPoint("CENTER", p, "TOPLEFT", 4, -12) else kill:SetPoint("CENTER", p, "TOPRIGHT", -2, -2) end
    kill:Show()
  end
end
-- another corner, without the piece jumping
local function corner(m, at)
  local p = stage.pieces[m.k]
  local z = m.z
  local w, h = p:GetWidth() * z, p:GetHeight() * z
  local rw, rh = root:GetWidth(), 1080
  local a, b = m.at:sub(1, 1), m.at:sub(2)
  local left = b == "l" and m.x or b == "r" and rw - m.x - w or rw / 2 + m.x - w / 2
  local top = a == "t" and m.y or rh - m.y - h
  lay(m, at, left, top, w, h)
end

-- ------------------------------------------------------------------ never losing a screen you made
-- a question over the menu; nil = away with it
local ask
function U.Ask(title, text, yes, act, no)
  U.asking = title ~= nil
  if not title then if ask then ask:Hide() end return end
  if not ask then
    ask = CreateFrame("Frame", "WelcomeMatAsk", panel); ask:SetAllPoints(); ask:SetFrameLevel(270)
    ask:EnableMouse(true); ask:EnableMouseWheel(true); ask:SetScript("OnMouseWheel", function() end)
    T.Paint(ask, .02, .03, .05, .8, 0)
    ask.card = CreateFrame("Frame", nil, ask); ask.card:SetPoint("TOPLEFT", 22, -190); ask.card:SetWidth(WIDTH - 44)
    ask.inn = CreateFrame("Frame", nil, ask.card); ask.inn:SetPoint("TOPLEFT", 20, -20); ask.inn:SetSize(WIDTH - 84, 10)
    ask.l = T.List(ask.inn, WIDTH - 84)
  end
  local r, g, b = T.Hex(U.Accent())
  T.Paint(ask.card, .1, .13, .18, 1, 8, true, r, g, b, 1)
  ask.l:Begin()
  ask.l:Head(title); ask.l:Note(text, T.TEXT); ask.l:Gap(6)
  ask.l:Buttons({ { no, function() U.Ask(nil) end, { main = true } }, { yes, function() U.Ask(nil); act() end } }, 2, 40)
  ask.card:SetHeight(ask.l:End() + 32)
  ask:Show()
end
-- another screen in place of the one you are working on; one you made is asked about first, and kept either way
-- all = its colours count too; pre = what to do just before
local function replace(make, name, all, pre)
  local slot = L.Slot(U.which, look().same)
  local function go()
    U.snapAt = nil; U.Snap()
    if pre then pre() end
    U.kept = L.Keep({ slot }, all)
    look()[slot] = make(look()[slot], slot)
    U.sel = nil
    changed()
  end
  local e = L.SavedAs(slot)
  if not L.Own(slot, all) or e and not e.auto then go() return end          -- (nothing of yours in it, or saved by you)
  U.Ask("Replace the screen you made?", "\"" .. name .. "\" takes its place. Yours is kept under Saved, so you can bring it back.", "Replace it", go, "Keep mine")
end
local function useSaved(e)
  if e.which ~= "play" then
    replace(function(old, slot)
      local new = W.Copy(e.q)
      if e.which ~= slot then new.sc.on, new.sc.wh = old.sc.on, old.sc.wh end
      if slot == "level" then L.KeepWhen(new, old) end
      return new
    end, L.SavedName(e), true, function() L.Front(e) end)
    return
  end
  U.snapAt = nil; U.Snap()
  L.Front(e); L.Keep({ "play" })
  look().play, look().mark, look().playOn = W.Copy(e.q), e.mark, e.playOn == true
  U.which, U.sel, U.tab, U.code = "play", "mark", "piece", nil
  U.Draw(true)
end

-- ------------------------------------------------------------------ the tabs
local TAB = {}
local pct = function(v) return ("%d%%"):format(v + .0) end
local sec = function(v) return ("%.1f s"):format(v) end
local px = function(v) return ("%d"):format(v) end

function TAB.pieces(P)
  if U.which == "level" then
    P:Head("When it opens")
    P:Buttons({ { W.Scenes.When(q().sc), function() U.tab = "screen"; draw(true) end, { size = 16, on = q().sc.on, icon = "clock" } } }, 1, 36)
  end
  P:Head("Start from a ready-made one")
  local l = {}
  local scene = L.Scene(U.which)
  for _, id in ipairs(scene and scene.pre or L.PRESET_ORDER) do
    l[#l + 1] = { L.PRESETS[id][1], function()
      replace(function(old)
        local new = L.Make(id)
        new.acc, new.dark, new.sc.on, new.sc.wh = old.acc, old.dark, old.sc.on, old.sc.wh
        for _, k in ipairs({ "minf", "big", "often", "step", "minl", "lvls", "guild", "away", "awayT", "tint", "accBy", "dusk", "hide" }) do new.sc[k] = old.sc[k] end
        return new
      end, L.PRESETS[id][1])
    end, { on = q().preset == id, size = 16 } }
  end
  P:Buttons(l, 3, 34)
  if U.kept then P:Note("The screen you had is kept. Get it back with Undo, or later under Saved.", T.GOOD) end
  P:Head("Pieces")
  P:Note("Drag one onto the screen, or press it to add it. Move pieces by dragging them, or point at one and press its X to take it off; hold Shift to place them freely, and Space to see behind this menu.")
  local have = {}
  for _, m in ipairs(q().list) do have[m.k] = true end
  if scene then
    l = {}
    for _, k in ipairs(L.ORDER) do
      local def = L.PIECES[k]
      if def.only == scene.id and W.Have(def.req) then l[#l + 1] = { def.n, function() if have[k] then U.Pick(k) else U.Add(k) end end, { icon = def.ic, on = have[k], size = 16, drag = function(b) U.Pull(b, k) end } } end
    end
    P:Label(({ flight = "Only for flights", level = "Only for a new level", night = "Only for logging out", brk = "Only for a break", photo = "Only for a group photo" })[scene.id], 16, T.DIM); P:Gap(26)
    P:Buttons(l, 2, 36)
    P:Label("And every other piece", 16, T.DIM); P:Gap(26)
  end
  l = {}
  for _, k in ipairs(L.ORDER) do
    local def = L.PIECES[k]
    local ok = W.Have(def.req) and not def.only
    if ok then
      l[#l + 1] = { def.n, function() if have[k] then U.Pick(k) else U.Add(k) end end, { icon = def.ic, on = have[k], size = 16, drag = function(b) U.Pull(b, k) end } }
    end
  end
  P:Buttons(l, 2, 36)
  l = {}
  for _, k in ipairs(L.ORDER) do
    local def = L.PIECES[k]
    if not W.Have(def.req) and (not def.only or def.only == U.which) then l[#l + 1] = { def.n .. " (requires " .. def.req .. ")", nil, { icon = def.ic, off = true, size = 16 } } end
  end
  if #l > 0 then P:Buttons(l, 1, 36) end
end

-- what each piece has of its own
local OWN = {}
local function C(P, m, k, text, l, def, per) P:Choice(text, l, m.o[k] or def, option(m, k), per) end
local function B(P, m, k, text, def) local v = m.o[k]; if v == nil then v = def end P:Check(text, v, option(m, k)) end
local function lines(P, m) local r = L.PIECES[m.k].rows; if r and r > 1 and m.d ~= "head" then P:Slider("Lines at most", 1, r, 1, m.o.max or r, option(m, "max", false), px) end end
function OWN.name(P, m) C(P, m, "nm", "Says", { { "full", "Full name" }, { "first", "First name" }, { "hi", "Welcome back" } }, "full") end
function OWN.clock(P, m)
  C(P, m, "tz", "Shows", { { "l", "Your time" }, { "r", "Realm time" } }, "l")
  B(P, m, "h24", "24 hours"); if not m.o.h24 then B(P, m, "ampm", "With am / pm") end
  if m.o.tz ~= "r" then B(P, m, "sec", "With seconds") end
  if m.d ~= "tile" then B(P, m, "date", "The date under it") end
end
OWN["next"] = function(P, m)
  C(P, m, "src", "Follows", { { "g", "The quest you track" }, { "q", "Questicus' step" } }, "g")
  if m.o.src == "q" and not W.Have("Questicus") then P:Note("Requires Questicus. Until then it follows the quest you track.", T.WARN) end
  lines(P, m)
end
function OWN.todo(P, m)
  P:Edit("Your list, one on each line", m.o.items or "Repair my gear\nEmpty the mailbox\nSell my junk", option(m, "items", false), 600, 7)
  C(P, m, "rs", "Ticks are cleared", { { "d", "Every day" }, { "l", "Every login" }, { "n", "Never" } }, "d")
end
local WARNS = { gear = 75, bags = 10 }
function OWN.gear(P, m) P:Slider("Turns orange below", 5, 95, 5, m.o.warn or 75, option(m, "warn", false), pct); lines(P, m) end
function OWN.bags(P, m) P:Slider("Turns orange below this many free slots", 1, 40, 1, m.o.warn or 10, option(m, "warn", false), px) end
function OWN.gold(P, m) B(P, m, "all", "All my characters together"); lines(P, m) end
function OWN.guild(P, m) C(P, m, "who", "Shows", { { "a", "Everyone" }, { "o", "Officers only" } }, "a"); lines(P, m) end
function OWN.friends(P, m) C(P, m, "who", "Shows", { { "a", "Everyone" }, { "b", "Battle.net" }, { "r", "This realm" } }, "a"); lines(P, m) end
function OWN.chat(P, m)
  if m.d == "head" then P:Note("Shown in full, it has the messages and quick answers too.") return end
  P:Edit("First quick answer", m.o.q1 or "On my way", option(m, "q1", false), 120)
  P:Edit("Second quick answer", m.o.q2 or "Give me 10 min", option(m, "q2", false), 120)
  lines(P, m)
end
function OWN.raid(P, m)
  P:Edit("Raid", m.o.rname or "", option(m, "rname", false), 40)
  P:Edit("Starts at (24 hours, like 19:30)", m.o.rtime or "", option(m, "rtime", false), 5)
  C(P, m, "tz", "That is", { { "l", "Your time" }, { "r", "Realm time" } }, "l")
  P:Label("On these days (none = every day)", 16, T.DIM); P:Gap(26)
  local l, days = {}, m.o.days or ""
  for i, n in ipairs({ "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun" }) do
    local d = tostring(i % 7)
    l[i] = { n, function() U.Snap(); m.o.days = days:find(d, 1, true) and days:gsub(d, "") or days .. d; changed() end, { on = days:find(d, 1, true) ~= nil, size = 15 } }
  end
  P:Buttons(l, 7, 32)
  C(P, m, "post", "\"I'm coming\" and \"Running late\" go to", { { "g", "Guild chat" }, { "r", "Raid chat" }, { "n", "No buttons" } }, "g")
end
function OWN.zone(P, m)
  if m.d == "tile" then P:Note("As a headline it can also show coordinates and rested experience.") return end
  B(P, m, "xy", "With coordinates"); B(P, m, "rest", "With rested experience") end
function OWN.note(P, m) P:Edit("Your note", m.o.note or "", option(m, "note", false), 400, 4) end
function OWN.model(P, m)
  P:Label("Emotes, in this order", 16, T.DIM); P:Gap(26)
  local l, em = {}, m.o.em or { "Idle", "Wave", "Dance" }
  for i, e in ipairs(L.EMOTES) do
    local at = W.Has(em, e)
    l[i] = { at and #em > 1 and at .. " " .. e or e, function()
      U.Snap()
      local n = W.Copy(em)
      if at then table.remove(n, at) else n[#n + 1] = e end
      m.o.em = #n > 0 and n or { "Idle" }
      changed()
    end, { on = at ~= nil, size = 15 } }
  end
  P:Buttons(l, 4, 32)
  P:Slider("A new one every", 2, 30, 1, m.o.every or 6, option(m, "every", false), function(v) return v .. " s" end)
  B(P, m, "rand", "In a random order")
  P:Check("A click plays the next one", m.o.tap ~= "none", setting(function(v) m.o.tap = v and "open" or "none" end))
  B(P, m, "cap", "Its name under your feet")
  P:Slider("Facing", -180, 180, 5, m.o.face or 0, option(m, "face", false), function(v) return v .. "\194\176" end)
  C(P, m, "turn", "Turning", { { "n", "Still" }, { "s", "Slowly round" }, { "m", "With the mouse" } }, "n")
  P:Slider("Distance", 50, 200, 5, m.o.dist or 100, option(m, "dist", false), pct)
  C(P, m, "light", "Light", { { "none", "Natural" }, { "warm", "Warm" }, { "cold", "Cold" }, { "night", "Night" } }, "none")
  B(P, m, "helm", "Shows my helm", true); B(P, m, "cloak", "Shows my cloak", true); B(P, m, "weap", "Shows my weapons", true)
end
function OWN.mark(P, m)
  P:Edit("File name, with its ending", look().mark, setting(function(v) look().mark = L.File(v) end, false), 80)
  P:Note("Put your picture in Interface\\AddOns\\WelcomeMat\\Media\\Images: a .png, .tga, .jpg or .blp, best 256 or 512 on each side. New files show after you close the game fully and start it again. Nothing there? Check the name and its ending.")
  C(P, m, "shape", "Shape of the picture", { { "1", "Square" }, { "2", "Wide 2:1" }, { "4", "Banner 4:1" }, { "h", "Tall 1:2" } }, "1")
  P:Slider("Width", 60, 900, 10, m.o.mw or 260, option(m, "mw", false), px)
  P:Slider("Tilt", -45, 45, 1, m.o.rot or 0, option(m, "rot", false), function(v) return v .. "\194\176" end)
  B(P, m, "mono", "Black and white")
  P:Edit("Text under it", m.o.cap2 or "", option(m, "cap2", false), 60)
  if U.which ~= "play" then P:Note("Want it on while you play too? Pick \"While playing\" at the top.") end
end

function TAB.piece(P)
  local m = sel()
  if U.which == "play" then
    m = q().list[1]
    P:Head("Watermark while you play")
    P:Check("Show my watermark while I play", look().playOn, setting(function(v) look().playOn = v end))
  elseif many() then W.Tools.Many(P) return
  elseif not m then P:Head("No piece picked"); P:Note("Press one on the screen, or add one under Pieces.") return end
  local def = L.PIECES[m.k]
  if U.which ~= "play" then
    P:Head(def.n)
    P:Buttons({ { "Take it off", function() U.Remove(m.k) end }, { "Copy to " .. (U.which == "login" and "AFK" or "login"), function()
      U.snapAt = nil; U.Snap()
      local to = look()[U.which == "login" and "afk" or L.Slot("login", look().same)]
      for i, x in ipairs(to.list) do if x.k == m.k then table.remove(to.list, i) break end end
      to.list[#to.list + 1] = W.Copy(m)
      U.said = "Copied"
      changed()
    end, { off = look().same and not L.Scene(U.which) or def.only ~= nil } } }, 2, 36)
    if U.said then P:Note(U.said .. ".", T.GOOD); U.said = nil end
  end
  if not W.Have(def.req) then P:Note("Requires " .. def.req .. ". It shows greyed out until you have it.", T.WARN) end
  if U.which ~= "play" and W.Tools then W.Tools.Piece(P, m) end
  if not (def.model or def.mark) then
    local l = { { "tile", "Small tile" }, { "head", "Headline" } }
    if L.Full(m.k) then l[3] = { "full", "In full" } end
    if not def.own then P:Choice("Shows as", l, m.d, setting(function(v) m.d = v end)) end
    P:Choice("Look", { { "panel", "Panel" }, { "text", "Just text" } }, m.s, setting(function(v) m.s = v end))
  end
  if OWN[m.k] then P:Head(def.mark and "Your picture" or def.model and "What it does" or "What it says"); OWN[m.k](P, m)
  elseif def.rows then P:Head("What it says"); lines(P, m) end
  if U.which == "play" then
    P:Head("While playing")
    C(P, m, "layer", "Sits", { { "b", "Behind the interface" }, { "t", "On top of it" } }, "b")
    B(P, m, "hc", "Hide it in combat"); B(P, m, "hr", "Hide it in raids"); B(P, m, "hb", "Hide it in battlegrounds")
    P:Note("Clicks always go through it.")
  end
  P:Head("Place and size")
  P:Slider("Size", .5, 2.2, .05, m.z, setting(function(v) m.z = v end, false), function(v) return ("%d%%"):format(v * 100 + .5) end)
  P:Choice("Keeps its distance from", { { "tl", "Top left" }, { "tc", "Top" }, { "tr", "Top right" }, { "bl", "Bottom left" }, { "bc", "Bottom" }, { "br", "Bottom right" } }, m.at, setting(function(v) corner(m, v) end), 3)
  P:Note("Arrow keys move it one step at a time, with Shift eight.")
  P:Head("Look")
  P:Slider("Visible", 5, 100, 5, m.o.op or 100, option(m, "op", false), pct)
  if not (def.model or def.mark) then
    if m.d == "full" and not def.own then P:Slider("Width", 300, 640, 10, m.o.w or 420, option(m, "w", false), px) end
    if m.s == "panel" then
      P:Slider("Darkness of the panel", 0, 100, 5, m.o.dark or math.floor(q().dark * 100 + .5), option(m, "dark", false), pct)
      P:Choice("Corners", { { 0, "Square" }, { 8, "Soft" }, { 16, "Round" }, { 28, "Very round" } }, m.o.rd or 0, option(m, "rd"))
      B(P, m, "bd", "An outline in the accent colour")
    end
    C(P, m, "fnt", "Letters", { { "b", "Narrow" }, { "m", "Wide" }, { "g", "The game's" } }, "b")
    P:Colours("Colour of the main line", m.o.tc or "", option(m, "tc"), true)
    if m.d ~= "tile" and not (def.own and m.k ~= "count" and m.k ~= "lineup") then
      P:Label("Leave out", 16, T.DIM); P:Gap(26)
      local parts, l = { { "title", "Title", def.title }, { "value", "Main line", true }, { "sub", "Second line", def.sub or stage.pieces[m.k] and stage.pieces[m.k].d and stage.pieces[m.k].d.s }, { "rows", "The lines", def.rows and m.d == "full" }, { "bar", "Bar", def.bar and m.d == "full" }, { "btns", "Buttons", def.btns and m.d == "full" }, { "ctl", "Music buttons", def.music and m.d == "full" } }, {}
      for _, a in ipairs(parts) do
        if a[3] then
          local h = m.o.hide or {}
          l[#l + 1] = { a[2], function() U.Snap(); local n, i = W.Copy(h), W.Has(h, a[1]); if i then table.remove(n, i) else n[#n + 1] = a[1] end m.o.hide = n; changed() end, { on = W.Has(h, a[1]) ~= nil, size = 15 } }
        end
      end
      P:Buttons(l, 4, 32)
    end
  end
  if U.which == "play" then return end
  P:Head("Movement")
  C(P, m, "in", "Arrives", { { "none", "At once" }, { "fade", "Fades in" }, { "side", "From the side" }, { "rise", "From below" }, { "pop", "Grows" } }, "fade", 5)
  if m.o["in"] ~= "none" then P:Slider("Takes", .2, 2.5, .1, m.o.sp or .6, option(m, "sp", false), sec) end
  P:Slider("Waits first", 0, 3, .1, m.o.dl or 0, option(m, "dl", false), sec)
  C(P, m, "idle", "After that", { { "none", "Still" }, { "float", "Floats" }, { "pulse", "Breathes" }, { "dim", "Glows" } }, "none")
  P:Buttons({ { "Use this movement on every piece", setting(function()
    for i, x in ipairs(q().list) do x.o["in"], x.o.sp, x.o.idle = m.o["in"], m.o.sp, m.o.idle; x.o.dl = math.min(3, (i - 1) * .12) end
  end) } })
  if not (def.model or def.mark) then
    P:Head("When")
    C(P, m, "vis", nil, { { "always", "Always there" }, { "warn", "Only when it matters" } }, "always")
    if m.d == "tile" and L.Full(m.k) then P:Check("A click opens it in full", m.o.tap ~= "none", setting(function(v) m.o.tap = v and "open" or "none" end)) end
  end
end

function TAB.screen(P)
  local s = q()
  local sc = s.sc
  local function o(k, p2) return setting(function(v) sc[k] = v end, p2) end
  local scene = L.Scene(U.which)
  if scene then W.Tools.Scene(P, s, o, scene) else
  P:Head(look().same and "Both screens" or U.which == "afk" and "AFK screen" or "Login screen")
  P:Check(look().same and "Open them by themselves" or U.which == "afk" and "Open when I'm away (AFK)" or "Open when I log in", sc.on, o("on"))
  if U.which == "login" then P:Choice("At login, open it", { { "l", "Every time" }, { "d", "Once a day" }, { "r", "Also on /reload" } }, sc.wh, o("wh")) end
  end
  P:Choice("Closes when I", { { "key", "Press any key" }, { "move", "Move" }, { "btn", "Press its X" } }, sc.exit, o("exit"))
  P:Note("Escape always closes it. So does a fight, an invite, a ready check, a trade, a summon or a duel.")
  P:Check("Fades away by itself", s.fade, setting(function(v) s.fade = v end))
  if s.fade then P:Slider("After", 8, 120, 1, sc.fadeS, o("fadeS", false), function(v) return v .. " s" end) end
  if W.Tools then W.Tools.Pages(P, s, o) end
  P:Head("Look")
  if W.Tools then W.Tools.Styles(P, s, o) end
  P:Check("Hide the game's interface behind it", sc.ui, o("ui"))
  P:Check("Black bars, like in the cinema", s.bars, setting(function(v) s.bars = v end))
  if sc.accBy == "own" then P:Colours("Accent colour", s.acc, setting(function(v) s.acc = v end))
  P:Edit("Or your own, like #5aa9ff", s.acc, function(v) if v:find("^#%x%x%x%x%x%x$") then U.Snap(); s.acc = v; changed(false) end end, 7) end
  P:Slider("Darkness of the panels", 0, 100, 5, math.floor(s.dark * 100 + .5), setting(function(v) s.dark = v / 100 end, false), pct)
  P:Choice("What requires an addon I don't have", { { "grey", "Greyed out" }, { "hide", "Left out" } }, sc.miss, o("miss"))
  if W.Tools and not scene then W.Tools.Rules(P) end
  P:Head("Characters")
  P:Check("This character has its own screens", type(W.Char().look) == "table", function(v) if not v then L.Keep(L.ALL, true) end W.OwnLook(v); hist = {}; U.sel = nil; changed() end)
  P:Note(type(W.Char().look) == "table" and "Only " .. select(2, W.MyName()) .. " uses these. Turn it off to go back to the shared ones; these are then kept under Saved." or "All your characters share these screens.")
end

function TAB.live(P)
  local s = q()
  local sc = s.sc
  local function o(k, p2) return setting(function(v) sc[k] = v end, p2) end
  P:Head("Camera")
  P:Choice(nil, { { "still", "Still" }, { "orbit", "Goes round" }, { "sway", "Sways" }, { "zoom", "In and out" }, { "shots", "My shots" } }, sc.cam, o("cam"), 3)
  if sc.cam == "shots" then if W.Tools then W.Tools.Shots(P, sc) end else
  if sc.cam ~= "still" then P:Slider("Speed", 1, 10, 1, sc.camSp, o("camSp", false), px) end
  if sc.cam == "orbit" or sc.cam == "sway" then P:Choice("Direction", { { "l", "To the left" }, { "r", "To the right" } }, sc.camDir, o("camDir")) end
  P:Choice("Starts from", { { "back", "Where it is" }, { "side", "Turned aside" }, { "front", "In front of me" } }, sc.camAng, o("camAng"))
  P:Choice("Distance", { { "none", "As it is" }, { "near", "Near" }, { "mid", "Middle" }, { "far", "Far" } }, sc.camDist, o("camDist"))
  end
  P:Note("It goes back to where it was when the screen closes, or as soon as you walk. Press Play above to see it move.")
  P:Head("My character")
  P:Choice("In the world, it does this", { { "none", "Nothing" }, { "sit", "Sits" }, { "sleep", "Sleeps" }, { "dance", "Dances" }, { "kneel", "Kneels" }, { "cheer", "Cheers" } }, sc.pose, o("pose"), 3)
  P:Head("Music")
  P:Choice(nil, { { "zone", "The zone's" }, { "mine", "Built in" }, { "file", "My own" }, { "off", "Silence" } }, sc.src, o("src"))
  if sc.src == "mine" then
    local l = {}
    for i, t in ipairs(W.Scene.TRACKS) do l[i] = { i - 1, t[1] } end
    P:Choice("Starts with", l, sc.track, o("track"))
  elseif sc.src == "file" then
    P:Edit("File names, one on each line", sc.file, function(v) U.Snap(); sc.file = L.CleanScreen({ file = v }).file; U.code = nil end, 800, 4)
    P:Note("Put your songs in Interface\\AddOns\\WelcomeMat\\Media\\Music as .mp3 or .ogg. New files play after you close the game fully and start it again.")
  end
  if sc.src == "mine" or sc.src == "file" then
    P:Check("Start playing by itself", sc.auto, o("auto"))
    P:Slider("Volume", 0, 100, 5, sc.vol, o("vol", false), pct)
    P:Slider("Fades in over", 0, 10, 1, sc.fadeIn, o("fadeIn", false), function(v) return v .. " s" end)
    P:Choice("Songs", { { "turn", "One after another" }, { "mix", "Mixed" }, { "one", "Only the first" } }, sc.order, o("order"), 3)
    if sc.order ~= "one" then P:Slider("Next song after", 1, 20, 1, sc.mins, o("mins", false), function(v) return v .. " min" end) end
    P:Note("The game doesn't tell addons when a song ends: a short one starts over until its time is up. Your own music volume comes back when the screen closes.")
  end
end

function TAB.share(P)
  local s = U.share
  P:Head("Give yours to others")
  P:Edit("Name", W.db.shareName, function(v) W.db.shareName = v; U.code = nil end, 40)
  P:Edit("Made by", s.by or select(2, W.MyName()), function(v) s.by = v; U.code = nil end, 40)
  local function c(k, text) P:Check(text, s[k], function(v) s[k] = v; U.code = nil; draw() end) end
  if look().same then c("login", "My screens (login and AFK are the same)") else c("login", "Login screen"); c("afk", "AFK screen") end
  c("mark", "Watermark while playing")
  for _, sn in ipairs(L.SCENES) do c(sn.id, sn.slot) end
  c("private", "My own texts too (note, list, answers, raid, song names)")
  P:Buttons({ { "Make the code", function() U.code = W.Share.Make(W.db.shareName, s.by or select(2, W.MyName()), s, s.private); draw(); U.codeBox:SetFocus(); U.codeBox:HighlightText() end, { main = true, off = not (s.login or s.afk and not look().same or s.mark or s.flight or s.level or s.night or s.brk or s.photo) } } })
  if U.code then
    U.codeBox = P:Edit("Press Ctrl+C to copy it", U.code, function() U.codeBox:SetText(U.code or ""); U.codeBox:HighlightText(); if IsKeyDown and IsKeyDown(U.HIDEKEY) then T.Blur(); U.Peek(true); U.held = true end end, 0, 3, true)
    P:Note("Pictures and songs aren't in the code: friends put those in their own folders.")
  end
  P:Head("Use somebody else's")
  P:Edit("Paste their code here", U.paste or "", function(v) U.paste = v; U.got = v ~= "" and (W.Share.Read(v) or false) or nil; U.usedMsg = nil; draw() end, 0, 3)
  if U.got == false then P:Note("That isn't a whole code. Copy it again from start to end.", T.WARN)
  elseif U.got then
    local g, has = U.got, {}
    if g.both or g.one then has[#has + 1] = "one screen for both" end
    if g.login then has[#has + 1] = "a login screen" end
    if g.afk then has[#has + 1] = "an AFK screen" end
    if g.play then has[#has + 1] = "a watermark" end
    local extra
    for _, sn in ipairs(L.SCENES) do if g[sn.id] then has[#has + 1] = "a " .. sn.slot:lower(); extra = true end end
    P:Note(g.name .. (g.by ~= "" and " by " .. g.by or "") .. ". Has " .. table.concat(has, ", ") .. ".", T.TEXT)
    local function use(w, msg) return function() U.snapAt = nil; U.Snap(); W.Share.Use(g, w); U.sel, U.usedMsg = nil, msg; if w ~= "all" then U.which = w elseif U.which == "play" then U.which = "login" end changed() end end
    local only = g.both or g.one or g.login or g.afk
    local all = g.both or g.login or g.afk or g.play or extra
    P:Buttons({ { "Use all", use("all", "It's in use now"), { main = true, off = not all } }, { "Only for login", use("login", "Used for login"), { off = not only } }, { "Only for AFK", use("afk", "Used for AFK"), { off = not only } } })
    if U.usedMsg then P:Note(U.usedMsg .. ". Undo brings yours back, and it's kept under Saved.", T.GOOD) end
  end
end

function TAB.saved(P)
  local slot = L.Slot(U.which, look().same)
  local has = L.SavedAs(slot)
  local full = L.SavedCount() >= L.SAVED
  P:Head("Save the screen you're working on")
  P:Edit("Its name", U.saveAs or "", function(v) U.saveAs = v end, 40)
  P:Buttons({ { has and not has.auto and "This one is saved" or "Save it", function()
    local n = (U.saveAs or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if n == "" then n = "My " .. L.SLOTS[slot]:gsub("^L", "l") end
    local function taken(x) for _, e in ipairs(W.db.saved) do if e.name == x then return true end end end
    local name, i = n, 2
    while taken(name) do name = n .. " " .. i; i = i + 1 end
    L.Save(slot, name); U.saveAs = nil
    draw()
  end, { main = true, off = has and not has.auto or full or #q().list == 0 and not L.Own(slot) } } })
  if full then P:Note("There's room for " .. L.SAVED .. ". Take one off to save another.", T.WARN) end
  local function rows(auto)
    for _, e in ipairs(W.db.saved) do
      if (e.auto and true or false) == auto then
        P:Row(L.SavedName(e), function() useSaved(e) end, function()
          U.Ask("Delete \"" .. L.SavedName(e) .. "\"?", "A deleted screen can't be brought back.", "Delete it", function()
            local at = W.Has(W.db.saved, e); if at then table.remove(W.db.saved, at) end
            draw()
          end, "Keep it")
        end, e == has)
      end
    end
  end
  P:Head("Your saved screens")
  if L.SavedCount() == 0 then P:Note("None yet. All your characters can use the ones you save.") else P:Note("Press one to use it here."); rows(false) end
  P:Head("Kept by themselves")
  P:Note("When something takes the place of a screen you made, yours comes here first. The newest " .. L.KEPT .. " stay.")
  rows(true)
end

-- ------------------------------------------------------------------ the panel
local TABS = { { "pieces", "Pieces" }, { "piece", "Piece" }, { "screen", "Screen" }, { "live", "Scene" }, { "share", "Share" }, { "saved", "Saved" } }
local top
local function build()
  panel = CreateFrame("Frame", "WelcomeMatSetup", root)
  panel:SetWidth(WIDTH); panel:SetFrameLevel(220); panel:EnableMouse(true)
  panel:SetScript("OnMouseDown", function() T.Blur() end)
  T.Paint(panel, .06, .08, .11, 1, 0)
  local head = CreateFrame("Frame", nil, panel); head:SetPoint("TOPLEFT", 22, -18); head:SetPoint("TOPRIGHT", -22, -18); head:SetHeight(296)
  top = T.List(head, WIDTH - 44)
  panel.head = head
  scroll = CreateFrame("ScrollFrame", nil, panel)
  scroll:SetPoint("TOPLEFT", 22, -328); scroll:SetPoint("BOTTOMRIGHT", -22, 16)
  body = CreateFrame("Frame", nil, scroll); body:SetSize(WIDTH - 60, 10)
  scroll:SetScrollChild(body)
  scroll:EnableMouseWheel(true)
  scroll:SetScript("OnMouseWheel", function(_, d) U.Scroll(scroll:GetVerticalScroll() - d * 70) end)
  local bar = CreateFrame("Frame", nil, panel); bar:SetWidth(6); bar:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 12, 0); bar:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 12, 0)
  T.Paint(bar, 1, 1, 1, .08, 0)
  bar.k = bar:CreateTexture(nil, "ARTWORK"); bar.k:SetColorTexture(1, 1, 1, .4); bar.k:SetWidth(6)
  panel.bar = bar
  list = T.List(body, WIDTH - 60)
end
function U.Scroll(v)
  local see, all = scroll:GetHeight(), body:GetHeight()
  local most = math.max(0, all - see)
  v = W.Clamp(v or scroll:GetVerticalScroll(), 0, most)
  scroll:SetVerticalScroll(v)
  local b = panel.bar
  b:SetShown(most > 1)
  if most > 1 then local h = math.max(40, see * see / all); b.k:SetHeight(h); b.k:ClearAllPoints(); b.k:SetPoint("TOP", 0, -(see - h) * v / most) end
end
draw = function(toTop)
  if not (U.on and panel) then return end
  panel:ClearAllPoints()
  if U.side == "r" then panel:SetPoint("TOPRIGHT"); panel:SetPoint("BOTTOMRIGHT") else panel:SetPoint("TOPLEFT"); panel:SetPoint("BOTTOMLEFT") end
  top:Begin()
  top:Label("Welcome Mat", 26, T.TEXT, 0, 260, true); top:Gap(40)
  top:Buttons({ { "Play", U.Play, { icon = "play", main = false } }, { "Undo", undo, { off = #hist == 0 } }, { U.side == "r" and "Panel left" or "Panel right", function() U.side = U.side == "r" and "l" or "r"; draw() end }, { "Done", function() U.Close() end, { main = true } } }, 4, 38)
  U.undoBtn = top.pool.bt[2]
  top:KeyHint("SPACE", "Hold it to hide this menu", "Place pieces behind it. Let go and the menu is back.")
  local which = {}
  local slots = { { "login", "Login" }, { "afk", "AFK" } }
  for _, s in ipairs(L.SCENES) do slots[#slots + 1] = { s.id, s.n } end
  slots[#slots + 1] = { "play", #L.SCENES > 0 and "Playing" or "While playing" }
  for _, w in ipairs(slots) do
    which[#which + 1] = { w[2], function() U.which, U.kept, U.multi, U.keyFor = w[1], nil, nil, nil; stage.page = 1; W.Scene.Try(nil); U.sel = w[1] == "play" and "mark" or nil; U.tab = w[1] == "play" and "piece" or U.tab == "piece" and "pieces" or U.tab; U.Draw(true) end, { on = U.which == w[1] } }
  end
  top:Buttons(which, #L.SCENES > 0 and 4 or 3, 34)
  if U.which ~= "play" then
    if not L.Scene(U.which) then top:Check("One screen for both login and AFK", look().same, function(v)
      U.snapAt = nil; U.Snap()
      if v then L.Keep({ "both" }, true); look().both = W.Copy(look()[U.which]) end
      look().same = v; U.sel = nil; if U.tab == "piece" then U.tab = "pieces" end
      changed()
    end) end
    local l = {}
    for _, t in ipairs(TABS) do l[#l + 1] = { t[2], function() U.tab = t[1]; draw(true) end, { on = U.tab == t[1], size = 16 } } end
    top:Buttons(l, #TABS, 36)
  end
  local high = top:End() + 28
  panel.head:SetHeight(high); scroll:ClearAllPoints(); scroll:SetPoint("TOPLEFT", 22, -high); scroll:SetPoint("BOTTOMRIGHT", -22, 16)
  list:Begin()
  if U.which == "play" then TAB.piece(list) else (TAB[U.tab] or TAB.pieces)(list) end
  body:SetHeight(list:End() + 30)
  if W.Tools then W.Tools.Strip() end
  U.Scroll(toTop and 0 or nil)
end
function U.Draw(toTop)
  if not U.on then return end
  stage.onGrab, stage.onDrop = onGrab, onDrop
  stage.onTurn = function() local p = U.sel and stage.pieces[U.sel]; if U.which ~= "play" and not (p and p:IsShown()) then U.sel, U.multi = nil, nil; if U.tab == "piece" then U.tab = "pieces" end end U.Frame(); draw() end
  shown(); draw(toTop)
end
function U.Play()
  if U.which == "play" then U.Draw() return end
  W.Screen.Open(U.which, "preview", U.which ~= "login" and W.Now() - 720 or nil)
end
-- stepping aside for a preview, and back
function U.Away(on)
  if not U.on then return end
  if on then stopPull(); U.Ask(nil); grab = nil; U.peek = false; if kill then kill:Hide() end panel:Hide(); if root.sel then root.sel:Hide() end if W.Tools then W.Tools.Hide() end return end
  root.hint:SetAlpha(0); root.hint.t = nil; root.x:Hide()
  U.wait = IsKeyDown and IsKeyDown(U.HIDEKEY) or nil           -- (Space closed the preview: it has to be let go first)
  root:Show(); panel:Show(); W.Scene.Start(q().sc, "setup"); W.Screen.sc = q().sc
  U.Draw()
end
function U.Open(which)
  if W.InCombat() then W:Print("not during a fight.") return end
  if not W.db then return end
  if W.Screen.Showing() then W.Screen.Close("setup") end
  root, stage = W.Screen.Build()
  if not panel then build(); root:HookScript("OnUpdate", function()
      if grab then drag() end
      if pull then pulling() end
      hover()
      -- (let go while the game wasn't looking, like after Alt-Tab)
      -- (counted only once the game has said it is down: should it never say so, letting go of the key alone decides)
      local down = IsKeyDown and IsKeyDown(U.HIDEKEY)
      if U.peek then if down then U.held = true elseif U.held then U.Peek(false) end end
      if U.wait and not down then U.wait = nil end
    end) end
  U.on, U.which, U.multi, U.keyFor = true, which or U.which, nil, nil
  if which == "brk" then U.tab = "screen" end
  stage.page = 1
  hist, U.snapAt, U.code, U.paste, U.got, U.said, U.usedMsg, U.kept, U.saveAs = {}, nil, nil, nil, nil, nil, nil, nil, nil
  U.sel = U.which == "play" and "mark" or nil
  if U.tab == "piece" then U.tab = "pieces" end
  root:SetAlpha(1)
  U.Away(false)
  U.Draw(true)
  W:Send("WM_OPEN", "setup")
end
function U.Close()
  if not U.on then return end
  stopPull(); U.Ask(nil)
  U.on, grab, U.peek, U.multi, U.keyFor = false, nil, false, nil, nil
  if W.Tools then W.Tools.Hide() end
  W.Scene.Stop(); W.Screen.sc = nil
  if panel then panel:Hide() end
  if root.sel then root.sel:Hide() end
  if kill then kill:Hide() end
  if W.Screen.Showing() then return end
  stage:Clear(); root:Hide()
  W:Send("WM_CLOSE", "setup")
end
-- what Tools.lua builds on
U.x = { setting = setting, changed = changed, option = option, q = q, look = look, sel = sel, lay = lay, limit = limit, settle = settle, cursor = cursor, OWN = OWN, C = C, B = B, lines = lines, fresh = fresh, WIDTH = WIDTH,
  draw = function(t) draw(t) end, parts = function() return stage, root, panel end, grabbing = function() return grab ~= nil or pull ~= nil end, snap = function() U.snapAt = nil; U.Snap() end }
function U.Toggle() if U.on then U.Close() else U.Open() end end
W:Command("reset", "go back to the screens it came with", function(a)
  if a ~= "yes" then W:Print("this puts back the screens it came with. Type /welcome reset yes if you are sure.") return end
  L.Keep(L.ALL, true)
  put({}); if U.on then U.Draw(true) end
  W:Print("your screens are as they came. The ones you had are kept: /welcome setup, then Saved.")
end)
