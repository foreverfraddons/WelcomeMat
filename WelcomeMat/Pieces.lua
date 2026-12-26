-- Drawing the pieces on a stage: small tile, headline or in full; as a panel or just text; and their movement.
-- A stage = the frame they sit on (1080 units high, whatever your screen): the screens, the setup and the watermark have one each.
local W = WelcomeMat
local T, L = W.Theme, W.Layouts
local P = {}
W.Pieces = P

local AT = { tl = "TOPLEFT", tr = "TOPRIGHT", tc = "TOP", bl = "BOTTOMLEFT", br = "BOTTOMRIGHT", bc = "BOTTOM" }
P.AT = AT
local META = { __index = L.OPT }
function P.Opt(o) return setmetatable(W.Copy(o or {}), META) end

-- ------------------------------------------------------------------ bits, used again on each redraw
local function take(p, kind, make)
  local n = (p.n[kind] or 0) + 1
  p.n[kind] = n
  local l = p.bits[kind]
  if not l then l = {}; p.bits[kind] = l end
  if not l[n] then l[n] = make(p) end
  l[n]:ClearAllPoints(); l[n]:Show()
  return l[n]
end
local function tidy(p) for kind, l in pairs(p.bits) do for i = (p.n[kind] or 0) + 1, #l do l[i]:Hide() end end end
local function newText(p) return T.Text(p, 18, "b") end
local function newIcon(p) return p:CreateTexture(nil, "ARTWORK") end
local function newHit(p) local b = CreateFrame("Button", nil, p); b.hl = b:CreateTexture(nil, "BACKGROUND"); b.hl:SetAllPoints(); b.hl:SetColorTexture(1, 1, 1, .09); b.hl:Hide()
  b:SetScript("OnEnter", function(s) s.hl:Show() end); b:SetScript("OnLeave", function(s) s.hl:Hide() end)
  b:SetScript("OnClick", function(s) if s.act then W.Try(s.act) end end)
  return b end
local function newButton(p) return T.NewButton(p) end
local DOT = "Interface\\Buttons\\WHITE8X8"

-- text: as wide as it is, at most `max` (then it wraps, or ends in "..." with one line)
local function text(p, str, size, a)
  local f = take(p, a.bold and "tb" or "t", newText)
  T.SetFont(f, size, p.o.fnt, a.bold)
  if p.shadow then f:SetShadowColor(0, 0, 0, .85); f:SetShadowOffset(1.5, -1.5) else f:SetShadowColor(0, 0, 0, 0) end
  f:SetTextColor(T.Hex(a.hex or T.TEXT)); f:SetAlpha(a.alpha or 1)
  f:SetJustifyH(a.j or "LEFT")
  f:SetWordWrap(a.lines ~= 1); f:SetMaxLines(a.lines or 0)
  -- (emptied first: a text set before its letters were loaded stays blank until it changes - right after login)
  f:SetWidth(0); f:SetText(""); f:SetText(str or "")
  -- (a little room: scaled text can come out a hair wider than it was measured, and would lose its last word)
  local w = math.ceil(f:GetStringWidth() * 1.02) + 2
  if a.max and w > a.max then w = a.max; f:SetWidth(w)
  elseif not tostring(str or ""):find("\n", 1, true) then f:SetWordWrap(false) end
  return f, w, math.ceil(f:GetStringHeight())
end
local function colour(p, c) if c == "acc" then return p.acc end return c end

-- ------------------------------------------------------------------ the three ways to show one
local function hidden(o, what) return W.Has(o.hide, what) ~= nil end

-- lines under each other -> width, height
local function stack(p, items, pad, j, least)
  local w, y = least or 0, pad[2]
  for _, i in ipairs(items) do w = math.max(w, i[2]) end
  for n, i in ipairs(items) do
    if n > 1 then y = y + (i[4] or 4) end
    i[1]:SetWidth(w)
    i[1]:SetJustifyH(j)
    i[1]:SetPoint("TOPLEFT", p, "TOPLEFT", pad[1], -y)
    y = y + i[3]
  end
  return w + pad[1] * 2, y + pad[2]
end
local function tile(p, d, j)
  local v, vw, vh = text(p, d.tv or d.v, d.ts or 34, { bold = true, hex = colour(p, p.o.tc ~= "" and p.o.tc or d.c), max = d.tw or 230, lines = 1 })
  local l, lw, lh = text(p, d.tl or d.title, 18, { hex = T.DIM, max = 230, lines = 1 })
  local w, h = stack(p, { { v, vw, vh }, { l, lw, lh, 3 } }, p.panel and { 18, 13 } or { 0, 0 }, j, p.panel and 136 or 0)
  return w, h
end
local function head(p, d, j)
  local o, it = p.o, {}
  local max = (d.wide or d.missing) and math.max(o.w, 420) or 900
  local function put(gap, ...) local f, w, h = text(p, ...); it[#it + 1] = { f, w, h, gap } end
  if d.title and not hidden(o, "title") and L.PIECES[p.key].title then put(0, d.title, 19, { hex = p.acc, bold = true, max = max }) end
  if not hidden(o, "value") then put(2, d.v, d.vs or 38, { bold = not d.thin, hex = colour(p, o.tc ~= "" and o.tc or d.c), max = max }) end
  if d.s and d.s ~= "" and not hidden(o, "sub") then put(3, d.s, 21, { hex = T.DIM, max = max }) end
  if #it == 0 then put(0, d.v, d.vs or 38, { bold = true }) end
  return stack(p, it, p.panel and { 20, 15 } or { 0, 0 }, j)
end
local function say(p, id, fn)
  return function()
    local r = fn()
    if type(r) == "string" then p.said[id] = { r, GetTime() + 4 }; W.After(4.1, function() W:Send("WM_DATA") end) end
    W:Send("WM_DATA")
  end
end
local function full(p, d)
  local o, w = p.o, p.o.w
  local px, y = p.panel and 20 or 0, p.panel and 16 or 0
  local iw = w - px * 2
  local function at(f, x, yy) f:SetPoint("TOPLEFT", p, "TOPLEFT", px + (x or 0), -(yy or y)) end
  local def = L.PIECES[p.key]
  if not hidden(o, "title") then
    local i = take(p, "i", newIcon); i:SetSize(20, 20); i:SetTexture(T.Icon(def.ic)); i:SetVertexColor(T.Hex(p.acc)); at(i, 0, y + 2)
    local f, _, h = text(p, d.title, 19, { hex = p.acc, bold = true, max = iw - 30, lines = 1 }); at(f, 29)
    y = y + h + 6
  end
  if not hidden(o, "value") and d.v ~= "" then
    local f, _, h = text(p, d.v, math.min(d.vs or 34, 38), { bold = true, hex = colour(p, o.tc ~= "" and o.tc or d.c), max = iw }); at(f); y = y + h + 4
  end
  if d.s and d.s ~= "" and not hidden(o, "sub") then local f, _, h = text(p, d.s, 19, { hex = T.DIM, max = iw }); at(f); y = y + h + 4 end
  if d.bar and not hidden(o, "bar") then
    y = y + 6
    local a, b = take(p, "bar", newIcon), take(p, "bar", newIcon)
    a:SetTexture("Interface\\Buttons\\WHITE8X8"); a:SetVertexColor(1, 1, 1, .18); a:SetSize(iw, 6); at(a)
    local r, g, bl = T.Hex(d.barc or d.c and colour(p, d.c) or p.acc)
    if d.bar2 then local e = take(p, "bar", newIcon); e:SetTexture(DOT); e:SetVertexColor(r, g, bl, .45); e:SetSize(math.max(1, iw * W.Clamp(d.bar2, 0, 1)), 6); at(e); b:SetDrawLayer("ARTWORK", 2) else b:SetDrawLayer("ARTWORK", 0) end
    b:SetTexture("Interface\\Buttons\\WHITE8X8"); b:SetVertexColor(r, g, bl, 1); b:SetSize(math.max(1, iw * W.Clamp(d.bar, 0, 1)), 6); at(b)
    y = y + 12
  end
  -- the lines
  local shown, most = 0, o.max or def.rows or 0
  if d.rows and most > 0 and not hidden(o, "rows") then
    y = y + 5
    for _, r in ipairs(d.rows) do
      if shown >= most then break end
      shown = shown + 1
      local x, right = 0, iw
      local top = y
      if r.t then local f = text(p, r.t, 18, { hex = T.DIM }); at(f, 0, y + 4); x = 58 end
      if r.check then
        local i = take(p, "i", newIcon); i:SetSize(22, 22); i:SetTexture(T.Icon(r.done and "check" or "box0")); i:SetVertexColor(T.Hex(r.done and T.GOOD or T.TEXT)); at(i, 0, y + 3); x = 32
      end
      if r.ic then local i = take(p, "i", newIcon); i:SetSize(19, 19); i:SetTexture(T.Icon(r.ic)); i:SetVertexColor(T.Hex(colour(p, r.icc) or T.TEXT)); at(i, 0, y + 5); x = 28 end
      if r.dot then local i = take(p, "dot", newIcon); i:SetTexture(DOT); i:SetSize(10, 10); i:SetVertexColor(T.Hex(r.dot)); at(i, 0, y + 10); x = 20 end
      if r.btn and r.fn then
        local b = take(p, "b", newButton)
        T.SetButton(b, r.btn, say(p, r.a or r[1], r.fn), { size = 16 }); b:SetSize(84, r.under and 34 or 26); b:SetPoint("TOPRIGHT", p, "TOPRIGHT", -px, -(y + (r.under and 6 or 1)))
        right = right - 94
      end
      if r.now then         -- (what it was, what it is, how much more)
        local a, aw = text(p, r.now, 19, { bold = true }); a:SetPoint("TOPRIGHT", p, "TOPLEFT", px + right - 62, -(y + 3))
        local b, bw = text(p, r.was or "", 19, { hex = T.DIM }); b:SetPoint("TOPRIGHT", p, "TOPLEFT", px + right - 70 - aw, -(y + 3))
      end
      local tail = r[2] ~= "" and r[2] or r.sub
      if tail then
        local f, fw = text(p, tail, 19, { hex = r[2] ~= "" and (colour(p, r.c) or T.TEXT) or T.DIM, max = math.floor(iw * .5), lines = 1, bold = r[2] ~= "" })
        f:SetPoint("TOPRIGHT", p, "TOPLEFT", px + right, -(y + 3)); right = right - fw - 12
      end
      local f, _, h = text(p, r[1], 19, { max = right - x, lines = r.two and 2 or 1, alpha = (r.done or r.dim) and .55 or 1, hex = r.hex }); at(f, x, y + 3)
      if r.under then local f2, _, h2 = text(p, r.under, 18, { hex = T.DIM, max = right - x, lines = 1 }); at(f2, x, y + 3 + h); h = h + h2 end
      y = y + math.max(30, h + 8)
      if r.bar then
        local a, b = take(p, "bar", newIcon), take(p, "bar", newIcon)
        a:SetTexture(DOT); a:SetVertexColor(1, 1, 1, .18); a:SetSize(iw, 6); at(a, 0, y - 1); a:SetDrawLayer("ARTWORK", 0)
        b:SetTexture(DOT); b:SetVertexColor(T.Hex(r.barc and colour(p, r.barc) or p.acc)); b:SetSize(math.max(1, iw * W.Clamp(r.bar, 0, 1)), 6); at(b, 0, y - 1); b:SetDrawLayer("ARTWORK", 1)
        y = y + 11
      end
      if r.check then
        local b = take(p, "hit", newHit); b.act = r.fn; b:SetSize(iw + 12, y - top); b:SetPoint("TOPLEFT", p, "TOPLEFT", px - 6, -top)
      end
    end
    if #d.rows > shown then local f, _, h = text(p, ("and %d more"):format(#d.rows - shown), 17, { hex = T.DIM }); at(f, 0, y + 1); y = y + h + 4
    elseif shown == 0 and d.none then local f, _, h = text(p, d.none, 18, { hex = T.DIM, max = iw }); at(f, 0, y); y = y + h + 3 end
  end
  if def.music and not hidden(o, "ctl") then
    y = y + 8
    local S = W.Scene
    local none = not S.HasSongs()
    for n, c in ipairs({ { "prev", function() S.Skip(-1) end }, { S.playing and "pause" or "play", S.Toggle }, { "next", function() S.Skip(1) end } }) do
      local b = take(p, "b", newButton)
      T.SetButton(b, "", c[2], { icon = c[1], on = n == 2 and S.playing, off = none }); b:SetSize(48, 38); at(b, (n - 1) * 56)
    end
    local f, _, h = text(p, none and "No songs of its own" or "Volume", 17, { hex = T.DIM }); at(f, 186, y + 9)
    local x0 = 250
    if none then return w, y + 42 + (p.panel and 18 or 0) end
    local a, b, hit = take(p, "bar", newIcon), take(p, "bar", newIcon), take(p, "hit", newHit)
    local bw, lev = iw - x0, S.Level() / 100
    a:SetTexture("Interface\\Buttons\\WHITE8X8"); a:SetVertexColor(1, 1, 1, .2); a:SetSize(bw, 6); at(a, x0, y + 16)
    b:SetTexture("Interface\\Buttons\\WHITE8X8"); local r, g, bl = T.Hex(p.acc); b:SetVertexColor(r, g, bl, 1); b:SetSize(math.max(1, bw * lev), 6); at(b, x0, y + 16)
    hit:SetSize(bw, 38); at(hit, x0, y); 
    hit.act = function()
      local l = hit:GetLeft()
      if not l then return end
      local v = W.Clamp((GetCursorPosition() / hit:GetEffectiveScale() - l) / bw, 0, 1)
      if W.Screen.sc then W.Screen.sc.vol = math.floor(v * 100 + .5); S.SetVolume(W.Screen.sc.vol); W:Send("WM_DATA") end
    end
    y = y + 42
  end
  if d.foot and not hidden(o, "sub") then local f, _, h = text(p, d.foot, 17, { hex = T.DIM, max = iw }); at(f, 0, y + 2); y = y + h + 5 end
  if d.need and p.miss ~= "hide" then local f, _, h = text(p, d.need, 16, { hex = T.WARN, max = iw }); at(f, 0, y + 2); y = y + h + 5 end
  if d.btns and #d.btns > 0 and not hidden(o, "btns") then
    local l = {}
    for _, b in ipairs(d.btns) do if W.Have(b.req) or p.miss ~= "hide" then l[#l + 1] = b end end
    if #l > 0 then y = y + 9 end
    local x = 0
    for _, b in ipairs(l) do
      local ok = W.Have(b.req)
      local id = b.key or b[1]
      local s = p.said[id]
      local lab = not ok and b[1] .. " (requires " .. b.req .. ")" or s and s[2] > GetTime() and s[1] or b[1]
      local f = take(p, "b", newButton)
      T.SetButton(f, lab, say(p, id, b[2]), { off = not ok or b.off, on = s and s[2] > GetTime() and ok, main = b.main and ok })
      f.t:SetWidth(0)
      local bw = math.min(iw, math.ceil(f.t:GetUnboundedStringWidth()) + 28)
      if x > 0 and x + bw > iw then x = 0; y = y + 42 end
      f:SetSize(bw, 36); at(f, x)
      x = x + bw + 8
    end
    if #l > 0 then y = y + 36 end
  end
  return w, y + (p.panel and 18 or 0)
end

-- ------------------------------------------------------------------ your character
local SLOTS = { helm = { 1 }, cloak = { 15 }, weap = { 16, 17, 18 } }
local LIGHT = { warm = { 1, .84, .62, 1.1 }, cold = { .68, .82, 1, 1.05 }, night = { .42, .5, .8, .75 } }
local function emotes(o) return o.em and #o.em > 0 and o.em or { "Idle", "Wave", "Dance" } end
local function act(p, name)
  local m = p.model
  local id = L.ANIM[name] or 0
  if m.HasAnimation then local ok, has = pcall(m.HasAnimation, m, id); if ok and W.Plain(has) == false then id = 0 end end
  pcall(m.SetAnimation, m, id)
  p.emote = name
  if p.cap then p.cap:SetText(p.o.cap and name or "") end
end
local function nextEmote(p)
  local l = emotes(p.o)
  local i = p.o.rand and #l > 1 and math.random(1, #l) or (p.ei or 0) % #l + 1
  if p.o.rand and i == p.ei then i = i % #l + 1 end
  p.ei, p.eat = i, GetTime() + (p.o.every or 6)
  act(p, l[i])
end
local function dress(p)
  local m, o = p.model, p.o
  for k, l in pairs(SLOTS) do if o[k] == false and m.UndressSlot then for _, s in ipairs(l) do pcall(m.UndressSlot, m, s) end end end
end
local aimAt
local function makeModel(p)
  p.aim = function() aimAt(p) end
  local ok, m = pcall(CreateFrame, "DressUpModel", nil, p)
  if not ok or not m then m = CreateFrame("PlayerModel", nil, p) end
  p.model, p.turnBy = m, 0
  m:SetPoint("TOPLEFT"); m:SetPoint("BOTTOMRIGHT", 0, 0)
  m:EnableMouse(false)
  p.cap = T.Text(p, 20, "b", true); p.cap:SetPoint("BOTTOM", 0, 6); p.cap:SetJustifyH("CENTER")
  -- (the body arrives a moment later: dressed and posed then)
  pcall(m.SetScript, m, "OnModelLoaded", function() if p.m and p.m.k == "model" then dress(p); p.aim(); act(p, p.emote or "Idle") end end)
  pcall(m.SetScript, m, "OnAnimFinished", function() if p.emote and p.emote ~= "Idle" and p.emote ~= "Sit" and p.emote ~= "Sleep" and p.emote ~= "Dance" then pcall(m.SetAnimation, m, 0) end end)
end
local function model(p)
  if not p.model then makeModel(p) end
  local m, o = p.model, p.o
  m:Show()
  local key = tostring(o.helm) .. tostring(o.cloak) .. tostring(o.weap)
  if p.mkey ~= key or p.fresh then
    p.mkey = key
    pcall(m.SetUnit, m, "player")
    dress(p)
  end
  p.aim()
  p.cap:SetText(o.cap and p.emote or "")
  if not p.emote or not W.Has(emotes(o), p.emote) then p.ei = 0; nextEmote(p) end
  return 340, 530
end
-- how far, which way round, and in what light
local function aim(p)
  local m, o = p.model, p.o
  if m.SetCamDistanceScale then pcall(m.SetCamDistanceScale, m, (o.dist or 100) / 100) end
  pcall(m.SetFacing, m, math.rad((o.face or 0) + p.turnBy))
  local l = LIGHT[o.light or "none"]
  if m.SetLight then
    local n = CreateColor and l and { ambientIntensity = l[4] * .7, diffuseIntensity = l[4], omnidirectional = false, point = CreateVector3D and CreateVector3D(-1, 1, -1) or nil, ambientColor = CreateColor(l[1], l[2], l[3]), diffuseColor = CreateColor(l[1], l[2], l[3]) }
    if n then pcall(m.SetLight, m, true, n); p.lit = true
    elseif p.lit then
      p.lit = nil
      pcall(m.SetLight, m, true, { ambientIntensity = .7, diffuseIntensity = 1, omnidirectional = false, point = CreateVector3D and CreateVector3D(-1, 1, -1) or nil, ambientColor = CreateColor(1, 1, 1), diffuseColor = CreateColor(1, 1, 1) })
    end
  end
end
aimAt = aim
local function modelStep(p, dt)
  local o = p.o
  if not p.edit and p.eat and GetTime() >= p.eat and #emotes(o) > 1 then nextEmote(p) end
  if p.grab then
    local x = GetCursorPosition()
    if math.abs(x - p.grab) > 0 then p.turned = (p.turned or 0) + math.abs(x - p.grab) end
    p.turnBy = p.turnBy + (x - p.grab) * .6; p.grab = x
    if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then p.grab = nil end
  elseif o.turn == "s" and not p.edit then p.turnBy = (p.turnBy + dt * 18) % 360
  else return end
  pcall(p.model.SetFacing, p.model, math.rad((o.face or 0) + p.turnBy))
end

-- ------------------------------------------------------------------ your watermark: a picture out of the addon's Media\Images folder (inside Media: test builds and updates of ForeverDB Sync keep what is in there)
function P.MarkFile()
  local f = W.Look().mark or ""
  if f == "" then return nil end
  return W.MEDIA .. "Images\\" .. f
end
local RATIO = { ["1"] = 1, ["2"] = 2, ["4"] = 4, h = .5 }
local function mark(p)
  local o = p.o
  local w = o.mw or 260
  local h = w / (RATIO[o.shape or "1"] or 1)
  local t = take(p, "mark", newIcon)
  local f = P.MarkFile()
  t:SetTexture(f or "")
  t:SetSize(w, h); t:SetPoint("TOP", p, "TOP", 0, 0)
  t:SetRotation(math.rad(-(o.rot or 0)))
  t:SetDesaturated(o.mono and true or false)
  local y = h
  if o.cap2 and o.cap2 ~= "" then
    local c, cw, ch = text(p, W.Safe(o.cap2), 22, { bold = true, j = "CENTER" }); c:SetPoint("TOP", p, "TOP", 0, -(h + 6))
    w, y = math.max(w, cw), h + 6 + ch
  end
  return w, y
end

-- what a piece that draws itself (Extra.lua) needs of the above
P.K = { take = take, text = text, icon = newIcon, hit = newHit, button = newButton, colour = colour, hidden = hidden, say = say, full = full, DOT = DOT }

-- ------------------------------------------------------------------ a stage
local Stage = {}
Stage.__index = Stage
function P.Stage(root) return setmetatable({ root = root, pieces = {}, made = {}, page = 1 }, Stage) end

-- how far a piece has to move to be wholly on the screen: right, down (0, 0 = it is)
function P.Inside(st, p)
  local m, z = p.m, p.m.z
  local rw, rh = st.root:GetWidth() or 1920, st.root:GetHeight() or 1080
  local w, h = p:GetWidth() * z, p:GetHeight() * z
  local a, b = m.at:sub(1, 1), m.at:sub(2)
  local x = b == "l" and m.x or b == "r" and rw - m.x - w or rw / 2 + m.x - w / 2
  local y = a == "t" and m.y or rh - m.y - h
  return w <= rw and W.Clamp(x, 0, rw - w) - x or 0, h <= rh and W.Clamp(y, 0, rh - h) - y or 0
end
local function place(st, p, dx, dy, sc)
  local ix, iy = P.Inside(st, p)
  dx, dy = (dx or 0) + ix, (dy or 0) - iy
  local m = p.m
  local z = m.z * (sc or 1)
  local a = AT[m.at]
  local x = m.at:sub(2) == "r" and -m.x or m.x
  local y = m.at:sub(1, 1) == "b" and m.y or -m.y
  p:SetScale(z)
  p:ClearAllPoints()
  p:SetPoint(a, st.root, a, (x + (dx or 0)) / z, (y + (dy or 0)) / z)
end
local function onClick(p, b)
  local st = p.st
  if p.edit or b == "RightButton" then return end
  if p.model and p.m and p.m.k == "model" then if p.o.tap ~= "none" and (p.turned or 0) < 6 then nextEmote(p) end return end
  if p.m and p.m.d == "tile" and L.Full(p.m.k) and p.o.tap ~= "none" and not p.d.missing then st:Pop(p) end
end
local function newPiece(st)
  local p = CreateFrame("Button", nil, st.root)
  p.bits, p.n, p.said, p.st = {}, {}, {}, st
  p:RegisterForClicks("LeftButtonUp")
  p:SetScript("OnClick", onClick)
  p:SetScript("OnMouseDown", function(s, b)
    if s.edit and b == "LeftButton" and st.onGrab then st.onGrab(s) return end
    if s.m and s.m.k == "model" and s.o.turn == "m" then s.grab, s.turned = GetCursorPosition(), 0 end
  end)
  p:SetScript("OnMouseUp", function(s) s.grab = nil; if s.edit and st.onDrop then st.onDrop(s) end end)
  return p
end
function Stage:Draw(p, m, over)
  p.m, p.key, p.o, p.n = m, m.k, P.Opt(m.o), {}
  p.edit, p.acc, p.miss, p.panel = self.edit, L.Accent(self.q), self.q.sc.miss, m.s == "panel" and self.q.sc.tint ~= "text"
  p.shadow = not p.panel
  local def = L.PIECES[m.k]
  local d = W.Data.Get(m.k, p.o, self.ctx)
  p.d, p.def = d, def
  local j = p.panel and "LEFT" or ({ l = "LEFT", r = "RIGHT", c = "CENTER" })[m.at:sub(2)]
  local w, h
  local how = over or m.d
  if def.model then w, h = model(p)
  else
    if p.model then p.model:Hide(); p.cap:SetText("") end
    if def.mark then w, h = mark(p)
    elseif def.draw and (how == "full" or def.own) and not d.missing then w, h = def.draw(p, d, how)
    elseif how == "full" and not d.missing then w, h = full(p, d)
    elseif how == "tile" then w, h = tile(p, d, j)
    else w, h = head(p, d, j) end
  end
  tidy(p)
  p:SetSize(math.max(8, w), math.max(8, h))
  local pr, pg, pb, dark, rd, bd = L.Panel(self.q)
  if p.o.dark then dark = p.o.dark / 100 * (self.q.sc.tint == "glass" and .42 or 1) end
  local r, g, b = T.Hex(p.acc)
  T.Paint(p, pr, pg, pb, p.panel and dark or 0, p.m.o.rd or rd, p.panel and (p.o.bd or bd) and true or false, r, g, b, self.q.sc.tint == "glass" and .6 or 1)
  p.alpha = p.o.op / 100 * (d.missing and .55 or 1)
  -- in the setup the piece itself is what you take hold of, not what's on it
  local lv = p:GetFrameLevel()
  for kind, up in pairs({ hit = 1, b = 2, card = 2 }) do for i = 1, p.n[kind] or 0 do local f = p.bits[kind][i]; f:SetFrameLevel(lv + up); f:EnableMouse(not p.edit) end end
  if p.model then p.model:SetFrameLevel(lv + 1) end
  local tappable = def.model and (p.o.tap ~= "none" or p.o.turn == "m") or m.d == "tile" and not over and L.Full(m.k) and p.o.tap ~= "none" and not d.missing
  if def.own then tappable = false end
  p:EnableMouse(self.click ~= false and (p.edit or tappable) and true or false)
  p.fresh = nil
end
-- q = a screen (Layouts), ctx = Data's; opt.edit = setup, opt.play = with the arrival
function Stage:Show(q, ctx, opt)
  opt = opt or {}
  self.q, self.ctx, self.edit = q, ctx, opt.edit
  self:ClosePop()
  if opt.play then self.page, self.turned = 1, GetTime() end
  self.page = math.min(self.page, q.pages or 1)
  local grp = {}               -- (pieces in one group arrive together: with the first of them)
  for _, m in ipairs(q.list) do if m.grp then grp[m.grp] = math.min(grp[m.grp] or 9, m.o.dl or 0) end end
  local keep = {}
  for i, m in ipairs(q.list) do
    local p = self.pieces[m.k]
    if not p then p = table.remove(self.made) or newPiece(self); self.pieces[m.k] = p; p.fresh, p.emote, p.mkey = true, nil, nil end
    keep[m.k] = true
    p:SetFrameLevel(self.root:GetFrameLevel() + 2 + i * 3)
    if opt.play then p.said, p.t0, p.fresh = {}, GetTime() + (m.grp and grp[m.grp] or tonumber(m.o.dl) or 0), true end
    if not opt.play then p.t0 = nil end
    p.turnBy, p.grab, p.turned = 0, nil, nil
    self:One(p, m)
  end
  for k, p in pairs(self.pieces) do if not keep[k] then p:Hide(); p.m = nil; self.pieces[k] = nil; self.made[#self.made + 1] = p end end
  self:Dots()
  self:Step(0)
end
-- pages: a dot for each at the bottom, pressed to go there
function Stage:Dots()
  local n = self.click ~= false and self.q.pages or 1
  local f = self.dots
  if n < 2 then if f then f:Hide() end return end
  if not f then f = CreateFrame("Frame", nil, self.root); f.b = {}; self.dots = f; f:SetFrameLevel(self.root:GetFrameLevel() + 140) end
  local r, g, b = T.Hex(L.Accent(self.q))
  for i = 1, math.max(n, #f.b) do
    local d = f.b[i]
    if not d then
      d = CreateFrame("Button", nil, f); f.b[i] = d
      d:SetSize(30, 30); d:SetPoint("LEFT", 6 + (i - 1) * 32, 0)
      d.t = d:CreateTexture(nil, "ARTWORK"); d.t:SetTexture(DOT); d.t:SetSize(14, 14); d.t:SetPoint("CENTER")
      d:SetScript("OnClick", function() self:Turn(i) end)
    end
    d:SetShown(i <= n)
    if i == self.page then d.t:SetVertexColor(r, g, b, 1) else d.t:SetVertexColor(1, 1, 1, .6) end
  end
  f:SetSize(n * 32 + 10, 34); f:ClearAllPoints(); f:SetPoint("BOTTOM", self.root, "BOTTOM", 0, 50)
  T.Paint(f, .031, .047, .067, .7, 0)
  f:Show()
end
function Stage:Turn(i)
  if not self.q or i == self.page then return end
  self:ClosePop()
  self.page, self.turned = i, GetTime()
  for _, m in ipairs(self.q.list) do
    local p = self.pieces[m.k]
    if p and p.m then
      if not self.edit and (m.pg or 1) == i then p.t0 = GetTime() + math.min(tonumber(m.o.dl) or 0, .6) end
      self:One(p, m)
    end
  end
  self:Dots()
  if self.onTurn then self.onTurn(i) end
end
function Stage:One(p, m)
  -- (one piece that fails never stops the others)
  if not W.Try(self.Draw, self, p, m) then p:Hide() return end
  local gone = not self.edit and (p.d.missing and self.q.sc.miss == "hide" or p.o.vis == "warn" and not p.d.warn)
  if m.pg ~= 0 and (m.pg or 1) ~= self.page and (self.q.pages or 1) > 1 then gone = true end
  p:SetShown(not gone)
  if not p.t0 then place(self, p); p:SetAlpha(p.alpha) end
  if gone and self.pop and self.pop.owner == p then self:ClosePop() end
end
-- what they say, again (only = these ones)
function Stage:Refresh(only)
  if not self.q then return end
  for k, p in pairs(self.pieces) do if p.m and (not only or only[k]) then self:One(p, p.m) end end
  if self.pop and self.pop:IsShown() and self.pop.owner and (not only or only[self.pop.m.k]) then self:DrawPop() end
end
local function ease(t) return 1 - (1 - t) ^ 3 end
function Stage:Step(dt)
  local now = GetTime()
  for _, p in pairs(self.pieces) do
    if p.m and p:IsShown() then
      local o, m = p.o, p.m
      if m.k == "model" then modelStep(p, dt) end
      if p.def and p.def.step and not p.d.missing then W.Try(p.def.step, p, dt, now) end
      if not self.edit then
        local dx, dy, s, a, move = 0, 0, 1, 1, false
        if p.t0 then
          local t = o["in"] == "none" and (now >= p.t0 and 1 or 0) or W.Clamp((now - p.t0) / o.sp, 0, 1)
          local e = 1 - ease(t)
          a, move = t <= 0 and 0 or 1 - e, true
          if o["in"] == "side" then dx = (m.at:sub(2) == "r" and 1 or -1) * 140 * e
          elseif o["in"] == "rise" then dy = -90 * e
          elseif o["in"] == "pop" then s = 1 - .25 * e end
          if t >= 1 then p.t0 = nil end
        end
        if o.idle == "float" then dy = dy + math.sin(now * 1.25) * 6; move = true
        elseif o.idle == "pulse" then s = s * (1 + math.sin(now * 2.1) * .018); move = true
        elseif o.idle == "dim" then a = a * (.76 + math.cos(now * 1.6) * .24); move = true end
        if move then place(self, p, dx, dy, s); p:SetAlpha(p.alpha * a) end
      end
    end
  end
end
-- a small tile pressed: the same piece in full, next to it
function Stage:DrawPop()
  local pop, own = self.pop, self.pop.owner
  local m = W.Copy(own.m)
  m.d, m.s, m.o.w, m.o.hide = "full", "panel", math.max(m.o.w or 0, 420), nil
  m.o.dark = 92
  if not W.Try(self.Draw, self, pop, m, "full") then self:ClosePop() return end
  pop:SetScale(1); pop:SetAlpha(1)
  pop:EnableMouse(true)
  local up, h = m.at:sub(1, 1) == "b", m.at:sub(2)
  local side = h == "l" and "LEFT" or h == "r" and "RIGHT" or ""
  local a, b = (up and "BOTTOM" or "TOP") .. side, (up and "TOP" or "BOTTOM") .. side
  pop:ClearAllPoints()
  pop:SetPoint(a, own, b, 0, up and 12 or -12)
  pop:Show()
end
function Stage:Pop(p)
  if self.pop and self.pop:IsShown() and self.pop.owner == p then self:ClosePop() return end
  if not self.pop then self.pop = newPiece(self); self.pop:SetScript("OnClick", nil); self.pop:SetClampedToScreen(true) end
  self.pop:SetFrameLevel(self.root:GetFrameLevel() + 120)
  self.pop.owner, self.pop.said = p, {}
  self:DrawPop()
end
function Stage:ClosePop() if self.pop then self.pop:Hide(); self.pop.owner = nil end end
function Stage:Clear() self:ClosePop(); if self.dots then self.dots:Hide() end for _, p in pairs(self.pieces) do p:Hide() end end
