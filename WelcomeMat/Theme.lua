-- Fonts, colours, and the controls the setup panel is made of. Controls are reused, never made anew on each redraw.
local W = WelcomeMat
local T = {}
W.Theme = T

-- the game's own font where the bundled one has no letters for the language
local OWN = { ruRU = 1, koKR = 1, zhCN = 1, zhTW = 1 }
local function wow() return type(STANDARD_TEXT_FONT) == "string" and STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF" end
function T.Font(fam, bold)
  if fam == "g" or OWN[GetLocale and GetLocale() or ""] then return wow() end
  return W.MEDIA .. (fam == "m" and "Barlow-" or "BSC-") .. (bold and "SemiBold" or "Regular") .. ".ttf"
end
function T.SetFont(fs, size, fam, bold)
  if not fs:SetFont(T.Font(fam, bold), size, "") then fs:SetFont(wow(), size, "") end
end
function T.Hex(h)
  local r, g, b = tostring(h or ""):match("^#(%x%x)(%x%x)(%x%x)$")
  if not r then return 1, 1, 1 end
  return tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255
end
T.WARN, T.GOOD, T.GOLD, T.DIM, T.TEXT = "#ffb454", "#7fdc8a", "#ffd76a", "#b4bfcb", "#ffffff"
T.ACCENTS = { "#5aa9ff", "#5ad1c4", "#7fdc8a", "#ffd76a", "#ff9d5a", "#ff6b6b", "#c08bff", "#ffffff" }
function T.Icon(name) return W.MEDIA .. "icons\\" .. name end

function T.Text(parent, size, fam, bold, layer)
  local f = parent:CreateFontString(nil, layer or "OVERLAY")
  T.SetFont(f, size, fam, bold)
  f:SetJustifyH("LEFT"); f:SetJustifyV("TOP")
  f:SetTextColor(1, 1, 1)
  return f
end
-- a rounded (or square) filled background with an optional outline
local function round(r) return r >= 22 and 28 or r >= 12 and 16 or r >= 4 and 8 or 0 end
function T.Skin(f)
  if not f.wmFill then f.wmFill = f:CreateTexture(nil, "BACKGROUND"); f.wmEdge = f:CreateTexture(nil, "BORDER"); f.wmFill:SetAllPoints(); f.wmEdge:SetAllPoints() end
end
function T.Paint(f, r, g, b, a, rad, edge, er, eg, eb, ea)
  T.Skin(f)
  local k = round(rad or 0)
  local function put(tx, kind)
    if tx.wmk ~= kind .. k then
      tx.wmk = kind .. k
      if k > 0 then
        tx:SetTexture(W.MEDIA .. kind .. k)
        if tx.SetTextureSliceMargins then tx:SetTextureSliceMargins(k + 2, k + 2, k + 2, k + 2) end
      elseif kind == "fill" then tx:SetTexture("Interface\\Buttons\\WHITE8X8")
      else tx:SetTexture(W.MEDIA .. "edge0"); if tx.SetTextureSliceMargins then tx:SetTextureSliceMargins(4, 4, 4, 4) end end
    end
  end
  put(f.wmFill, "fill"); f.wmFill:SetVertexColor(r, g, b, a); f.wmFill:SetShown(a > 0)
  f.wmEdge:SetShown(edge and true or false)
  if edge then put(f.wmEdge, "edge"); f.wmEdge:SetVertexColor(er, eg, eb, ea or 1) end
end

-- ------------------------------------------------------------------ the panel's controls: a list drawn from top to bottom
-- P = T.List(parent, width); P:Begin(); P:Head("..") ... P:End() -> height
local List = {}
List.__index = List
function T.List(parent, width) return setmetatable({ parent = parent, w = width, pool = {}, used = {}, y = 0 }, List) end
function List:Take(kind, make)
  local n = (self.used[kind] or 0) + 1
  self.used[kind] = n
  local l = self.pool[kind]
  if not l then l = {}; self.pool[kind] = l end
  if not l[n] then l[n] = make(self.parent) end
  l[n]:ClearAllPoints(); l[n]:Show()
  return l[n]
end
function List:Begin() self.used, self.y = {}, 0 end
function List:End()
  for kind, l in pairs(self.pool) do for i = (self.used[kind] or 0) + 1, #l do l[i]:Hide() end end
  return self.y
end
function List:At(f, x, y, w, h) f:SetPoint("TOPLEFT", self.parent, "TOPLEFT", x, -(self.y + (y or 0))); if w then f:SetSize(w, h) end end
function List:Gap(n) self.y = self.y + n end
local function label(p) return T.Text(p, 17, "b") end
function List:Label(text, size, hex, x, w, bold)
  local f = self:Take(bold and "lbB" or "lb", label)
  T.SetFont(f, size or 17, "b", bold)
  f:SetTextColor(T.Hex(hex or T.TEXT))
  f:SetWidth(w or self.w - (x or 0))
  f:SetText(text)
  self:At(f, x or 0)
  return f, f:GetStringHeight()
end
function List:Head(text) self:Gap(self.y > 0 and 14 or 0); local _, h = self:Label(text, 20, T.TEXT, 0, nil, true); self:Gap(h + 8) end
function List:Note(text, hex) local f, h = self:Label(text, 16, hex or T.DIM); self:Gap(h + 10) return f end

-- done typing: keys go to the setup again
function T.Blur() local e = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus(); if e and e.ClearFocus and e.wmId then e:ClearFocus() end end
-- a line you can't miss: a key, what holding it does
function List:KeyHint(key, text, sub)
  local f = self:Take("key", function(p)
    local k = CreateFrame("Frame", nil, p)
    k.cap = CreateFrame("Frame", nil, k); k.cap:SetPoint("LEFT", 10, 0)
    k.k = T.Text(k.cap, 18, "b", true); k.k:SetPoint("CENTER"); k.k:SetJustifyV("MIDDLE")
    k.a, k.b = T.Text(k, 19, "b", true), T.Text(k, 16, "b")
    return k
  end)
  local r, g, b = T.Hex(W.Setup.Accent())
  self:At(f, 0, 0, self.w, 56)
  T.Paint(f, r, g, b, .2, 8, true, r, g, b, 1)
  f.k:SetText(key); f.k:SetTextColor(.04, .07, .11)
  f.cap:SetSize(math.ceil(f.k:GetStringWidth()) + 26, 34)
  T.Paint(f.cap, 1, 1, 1, 1, 8)
  f.a:ClearAllPoints(); f.a:SetPoint("TOPLEFT", f.cap, "TOPRIGHT", 14, 6); f.a:SetText(text)
  f.b:ClearAllPoints(); f.b:SetPoint("TOPLEFT", f.a, "BOTTOMLEFT", 0, -1); f.b:SetText(sub); f.b:SetTextColor(T.Hex(T.DIM))
  self:Gap(66)
end

local function button(p)
  local b = CreateFrame("Button", nil, p)
  b.t = T.Text(b, 17, "b", false); b.t:SetJustifyV("MIDDLE"); b.t:SetWordWrap(false)
  b.i = b:CreateTexture(nil, "ARTWORK")
  b:SetScript("OnClick", function(s) T.Blur(); if s.pulled then s.pulled = nil return end if s.act and not s.off then W.Try(s.act) end end)
  b:SetScript("OnMouseDown", function(s, m) s.pulled = nil; if m == "LeftButton" and s.drag and not s.off then W.Try(s.drag, s) end end)
  local function paint(s, over)
    local r, g, bl = T.Hex(W.Setup and W.Setup.Accent() or "#5aa9ff")
    if s.on then T.Paint(s, r, g, bl, over and .5 or .38, 8, true, r, g, bl, .9)
    elseif s.main then T.Paint(s, r, g, bl, over and 1 or .88, 8)
    else T.Paint(s, 1, 1, 1, s.off and .04 or over and .2 or .1, 8) end
    if s.main and not s.on then s.t:SetTextColor(.04, .07, .11) else s.t:SetTextColor(1, 1, 1) end
    s.t:SetAlpha(s.off and .45 or 1)
  end
  b.paint = paint
  b:SetScript("OnEnter", function(s) if not s.off then paint(s, true) end end)
  b:SetScript("OnLeave", function(s) paint(s) end)
  return b
end
T.NewButton = button
-- opt: on, main, off, icon, left, drag (called when it is pressed: it can be pulled out of the menu)
function T.SetButton(b, text, act, opt)
  opt = opt or {}
  b.act, b.on, b.main, b.off, b.drag = act, opt.on, opt.main, opt.off, opt.drag
  T.SetFont(b.t, opt.size or 17, "b", opt.main or opt.on)
  b.t:SetText(""); b.t:SetText(text or "")
  b.t:ClearAllPoints()
  b.i:ClearAllPoints()
  if opt.icon then
    b.i:SetTexture(T.Icon(opt.icon)); b.i:SetSize(20, 20); b.i:Show(); b.i:SetAlpha(opt.off and .4 or 1)
    if (text or "") == "" then b.i:SetPoint("CENTER") else b.i:SetPoint("LEFT", 9, 0) end
  else b.i:Hide() end
  b.t:SetPoint("LEFT", opt.icon and 35 or 8, 0); b.t:SetPoint("RIGHT", -8, 0)
  b.t:SetJustifyH((opt.left or opt.icon) and "LEFT" or "CENTER")
  b:EnableMouse(true)
  b.paint(b)
end
-- buttons side by side: { { text, fn, opt } ... }
function List:Buttons(l, per, h)
  per = per or #l; h = h or 36
  local g = 8
  local w = (self.w - g * (per - 1)) / per
  for i, d in ipairs(l) do
    local c = (i - 1) % per
    local b = self:Take("bt", button)
    self:At(b, c * (w + g), 0, w, h)
    T.SetButton(b, d[1], d[2], d[3])
    if c == per - 1 or i == #l then self:Gap(h + g) end
  end
end
-- one wide button with an X behind it
function List:Row(text, act, del, on)
  local b, x = self:Take("bt", button), self:Take("bt", button)
  self:At(b, 0, 0, self.w - 44, 36); self:At(x, self.w - 36, 0, 36, 36)
  T.SetButton(b, text, act, { left = true, on = on, size = 16 })
  T.SetButton(x, "", del, { icon = "close" })
  self:Gap(44)
end
-- one of several: { { value, text } ... }
function List:Choice(text, l, value, set, per)
  if text then local _, h = self:Label(text, 16, T.DIM); self:Gap(h + 5) end
  local b = {}
  for i, d in ipairs(l) do b[i] = { d[2], function() set(d[1]) end, { on = value == d[1], size = 16 } } end
  self:Buttons(b, per or math.min(#l, 4), 34)
  self:Gap(4)
end
local function check(p)
  local b = CreateFrame("Button", nil, p)
  b.i = b:CreateTexture(nil, "ARTWORK"); b.i:SetSize(24, 24); b.i:SetPoint("TOPLEFT", 0, -2)
  b.t = T.Text(b, 17, "b"); b.t:SetPoint("TOPLEFT", 34, -4)
  b:SetScript("OnClick", function(s) T.Blur(); if s.act and not s.off then W.Try(s.act, not s.on) end end)
  return b
end
function List:Check(text, on, set, off)
  local b = self:Take("ck", check)
  b.act, b.on, b.off = set, on and true or false, off
  b.i:SetTexture(T.Icon(on and "check" or "box0"))
  if on then b.i:SetVertexColor(T.Hex(W.Setup.Accent())) else b.i:SetVertexColor(1, 1, 1, .7) end
  b.t:SetWidth(self.w - 34); b.t:SetText(text)
  b:SetAlpha(off and .45 or 1)
  local h = math.max(28, b.t:GetStringHeight() + 8)
  self:At(b, 0, 0, self.w, h)
  self:Gap(h + 6)
end
local function slider(p)
  local s = CreateFrame("Frame", nil, p)
  s:EnableMouse(true)
  s.lab = T.Text(s, 16, "b"); s.lab:SetPoint("TOPLEFT")
  s.val = T.Text(s, 16, "b", true); s.val:SetPoint("TOPRIGHT"); s.val:SetJustifyH("RIGHT")
  s.bar = s:CreateTexture(nil, "ARTWORK"); s.bar:SetHeight(4); s.bar:SetPoint("BOTTOMLEFT", 0, 9); s.bar:SetPoint("BOTTOMRIGHT", 0, 9); s.bar:SetColorTexture(1, 1, 1, .2)
  s.fill = s:CreateTexture(nil, "ARTWORK", nil, 1); s.fill:SetHeight(4); s.fill:SetPoint("LEFT", s.bar, "LEFT")
  s.knob = CreateFrame("Frame", nil, s); s.knob:SetSize(16, 16); T.Paint(s.knob, 1, 1, 1, 1, 8)
  local function show(v)
    local p2 = (v - s.lo) / (s.hi - s.lo)
    s.fill:SetWidth(math.max(.01, s.w * p2)); s.fill:SetVertexColor(T.Hex(W.Setup.Accent()))
    s.knob:ClearAllPoints(); s.knob:SetPoint("CENTER", s.bar, "LEFT", s.w * p2, 0)
    s.val:SetText(s.fmt and s.fmt(v) or tostring(v))
  end
  s.fill:SetTexture("Interface\\Buttons\\WHITE8X8")
  s.show = show
  local function follow()
    local x = GetCursorPosition()
    local l = s:GetLeft()
    if not l then return end
    local v = s.lo + W.Clamp((x / s:GetEffectiveScale() - l) / s.w, 0, 1) * (s.hi - s.lo)
    v = math.floor(v / s.step + .5) * s.step
    v = tonumber(("%.2f"):format(W.Clamp(v, s.lo, s.hi)))
    if v ~= s.v then s.v = v; show(v); W.Try(s.act, v) end
  end
  local function stop() s:SetScript("OnUpdate", nil) end
  s:SetScript("OnMouseDown", function() T.Blur(); follow(); s:SetScript("OnUpdate", function() if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then stop() return end follow() end) end)
  s:SetScript("OnMouseUp", stop); s:SetScript("OnHide", stop)
  return s
end
function List:Slider(text, lo, hi, step, v, set, fmt)
  local s = self:Take("sl", slider)
  s.lo, s.hi, s.step, s.act, s.fmt, s.w, s.v = lo, hi, step, set, fmt, self.w, v
  s.lab:SetText(text); s.lab:SetTextColor(T.Hex(T.DIM))
  self:At(s, 0, 0, self.w, 46)
  s.show(W.Clamp(v, lo, hi))
  self:Gap(54)
end
local function edit(p)
  local f = CreateFrame("Frame", nil, p)
  T.Paint(f, 0, 0, 0, .35, 8, true, 1, 1, 1, .22)
  local e = CreateFrame("EditBox", nil, f)
  f.e = e
  e:SetPoint("TOPLEFT", 9, -7); e:SetPoint("BOTTOMRIGHT", -9, 5)
  e:SetFont(T.Font("b"), 17, ""); e:SetAutoFocus(false); e:SetTextColor(1, 1, 1)
  f:EnableMouse(true); f:SetScript("OnMouseDown", function() e:SetFocus() end)
  e:SetScript("OnEscapePressed", function(s) s:ClearFocus() end)
  e:SetScript("OnTextChanged", function(s, user) if user and s.act then W.Try(s.act, s:GetText()) end end)
  e:SetScript("OnEnterPressed", function(s) if s.lines and s.lines > 1 then if s.Insert then s:Insert("\n") end else s:ClearFocus() end end)
  e:SetScript("OnEditFocusGained", function(s) if s.all then s:HighlightText() end end)
  return f
end
-- (the text you are typing in is never replaced under your hands)
function List:Edit(text, value, set, max, lines, all)
  if text then local _, h = self:Label(text, 16, T.DIM); self:Gap(h + 5) end
  local f = self:Take(lines and lines > 1 and "edM" or "ed", edit)
  local e, id = f.e, tostring(text) .. "#" .. (all and "code" or "")
  e.act, e.all = nil, all
  e.lines = lines or 1
  e:SetMultiLine((lines or 1) > 1); e:SetMaxLetters(max or 0)
  f:SetClipsChildren(true)
  if e.wmId ~= id then e:ClearFocus() end
  if not (e:HasFocus() and not all) then e:SetText(value or ""); if e.SetCursorPosition then e:SetCursorPosition(0) end end
  e.wmId, e.act = id, set
  local h = 34 + ((lines or 1) - 1) * 21
  self:At(f, 0, 0, self.w, h)
  self:Gap(h + 10)
  return e
end
local function swatch(p)
  local b = CreateFrame("Button", nil, p)
  b:SetScript("OnClick", function(s) T.Blur(); W.Try(s.act) end)
  return b
end
function List:Colours(text, value, set, none)
  if text then local _, h = self:Label(text, 16, T.DIM); self:Gap(h + 5) end
  local l = {}
  if none then l[1] = "" end
  for _, c in ipairs(T.ACCENTS) do l[#l + 1] = c end
  local w = math.min(38, (self.w - 8 * (#l - 1)) / #l)
  for i, c in ipairs(l) do
    local b = self:Take("sw", swatch)
    self:At(b, (i - 1) * (w + 8), 0, w, w)
    local r, g, bl = T.Hex(c)
    T.Paint(b, r, g, bl, c == "" and .08 or 1, 8, value == c, 1, 1, 1, 1)
    if not b.x then b.x = T.Text(b, 15, "b"); b.x:SetPoint("CENTER"); b.x:SetJustifyV("MIDDLE") end
    b.x:SetText(c == "" and "auto" or value == c and "x" or ""); b.x:SetTextColor(c == "" and 1 or 0, c == "" and 1 or 0, c == "" and 1 or 0)
    b.act = function() set(c) end
  end
  self:Gap(w + 12)
end
