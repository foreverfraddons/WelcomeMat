-- The minigames (user 2026-12-27: "expand the tile game widget to a full minigame widget with multiple games in it", 2026-12-29: "yes
-- minigames"): the piece on a screen, the window the games are played in, the lists of high scores. The games themselves are in
-- Arena.lua (Sandworm, Sinkhole) and Puzzles.lua (word of the day, word search, sudoku, memory); who has what is in Scores.lua.
-- The piece is the old "Memory" one: screens and shared codes that have it now show all the games.
local W = WelcomeMat
local L, D, T, P, F, E, S, Z = W.Layouts, W.Data, W.Theme, W.Pieces, W.Facts, W.Extra, W.Screen, W.Scores
local G, K, call, Safe = D.get, P.K, D.Call, W.Safe
local M = {}
W.Games = M
local BLUE, GOLD, GOOD, WARN, DIM, TEXT = "#5aa9ff", T.GOLD, T.GOOD, T.WARN, T.DIM, T.TEXT
local WIDTH, HEIGHT, HEAD = 1560, 868, 76
M.ART = W.MEDIA .. "games\\"

local function mmss(v) return ("%d:%02d"):format(math.floor(v / 60), v % 60) end
local function comma(n) return (tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")) end
M.MMSS, M.Comma = mmss, comma
M.LIST = {
  { id = "worm", c = "w", n = "Sandworm", ic = "snake", fmt = comma },
  { id = "hole", c = "h", n = "Sinkhole", ic = "hole", fmt = function(v) return v .. "%" end },
  { id = "word", c = "d", n = "Word of the Day", s = "Word", ic = "abc", fmt = function(v, all) if all then return v == 1 and "1 day" or v .. " days" end return v == 1 and "1 try" or v .. " tries" end },
  { id = "find", c = "f", n = "Word search", ic = "find", fmt = mmss },
  { id = "sud", c = "s", n = "Sudoku", ic = "sud", fmt = mmss },
  { id = "mem", c = "m", n = "Memory", ic = "cards", fmt = function(v) return v == 1 and "1 try" or v .. " tries" end },
}
function M.Of(id) for _, g in ipairs(M.LIST) do if g.id == id or g.c == id then return g end end end
M.pages = {}                             -- [id] = { build(page), open(page), close(page), step(page, dt), key(page, key), land(page) }: each game fills in its own
local win, at, over                      -- at = the page shown, over = it was opened on one of the screens
local db = function() return W.db.games end
local board = { c = "w", scope = "route", with = "guild", air = false }

-- ------------------------------------------------------------------ small things to build with
function M.Text(p, size, bold, hex) local f = T.Text(p, size, "b", bold); if hex then f:SetTextColor(T.Hex(hex)) end return f end
function M.Say(f, t) f:SetText(""); f:SetText(t or "") end               -- (emptied first: letters not loaded yet stay blank otherwise)
function M.Box(p, w, h, r, g, b, a) local f = CreateFrame("Frame", nil, p); f:SetSize(w, h); T.Paint(f, r, g, b, a, 0); return f end
function M.Tex(p, layer, sub, file) local t = p:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0); if file then t:SetTexture(file) end if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false); t:SetTexelSnappingBias(0) end return t end
-- a square with a letter in it, of any colour, that can be pressed
function M.Cell(p, w, h, size, act)
  local b = CreateFrame("Button", nil, p)
  b:SetSize(w, h)
  b.t = T.Text(b, size, "b", true); b.t:SetPoint("CENTER"); b.t:SetJustifyH("CENTER"); b.t:SetJustifyV("MIDDLE"); b.t:SetWordWrap(false)
  b.bg = b:CreateTexture(nil, "BACKGROUND"); b.bg:SetAllPoints(); b.bg:SetTexture(K.DOT)
  function b:Set(t, r, g, bl, a, hex) if self.is ~= t then self.is = t; M.Say(self.t, t) end self.bg:SetVertexColor(r, g, bl, a or 1); self.t:SetTextColor(T.Hex(hex or TEXT)) end
  if act then b:SetScript("OnClick", function(s) W.Try(act, s) end) else b:EnableMouse(false) end
  return b
end
function M.Button(p, w, h, text, act, opt) local b = T.NewButton(p); b:SetSize(w, h); T.SetButton(b, text, act, opt); return b end
-- a T.List somewhere on a page, its letters `z` times as large as in the setup
function M.List(p, x, y, w, z)
  local f = CreateFrame("Frame", nil, p); f:SetScale(z); f:SetPoint("TOPLEFT", x / z, y / z); f:SetSize(w / z, 10)
  return T.List(f, w / z)
end
-- the high scores drawn into a T.List: at most `most` lines, yours always among them
local function row(p)
  local f = CreateFrame("Button", nil, p)
  f.bg = f:CreateTexture(nil, "BACKGROUND"); f.bg:SetAllPoints(); f.bg:SetTexture(K.DOT)
  f.i, f.n, f.v = T.Text(f, 20, "b", true), T.Text(f, 20, "b"), T.Text(f, 20, "b", true)
  f.i:SetPoint("LEFT", 12, 0); f.n:SetPoint("LEFT", 46, 0); f.v:SetPoint("RIGHT", -12, 0); f.v:SetJustifyH("RIGHT")
  for _, t in ipairs({ f.i, f.n, f.v }) do t:SetJustifyV("MIDDLE"); t:SetWordWrap(false) end
  f.x = T.NewButton(f); f.x:SetSize(30, 30); f.x:SetPoint("RIGHT", -6, 0); f.x:Hide()
  f:SetScript("OnEnter", function(s) if s.id then s.x:Show(); s.v:Hide() end end)
  f:SetScript("OnLeave", function(s) if not s:IsMouseOver() then s.x:Hide(); s.v:Show() end end)
  f.x:HookScript("OnLeave", function() if not f:IsMouseOver() then f.x:Hide(); f.v:Show() end end)
  return f
end
function M.Rows(P_, l, code, scope, most, none)
  local g, hide = M.Of(code), S.sc and S.sc.hide
  if #l == 0 then P_:Note(none or "Nobody yet. Be the first.") return end
  local mine
  for i, e in ipairs(l) do if e.me then mine = i end end
  for n = 1, math.min(most, #l) do
    local i = n == most and mine and mine > most and mine or n
    local e, f = l[i], P_:Take("score", row)
    P_:At(f, 0, 0, P_.w, 40)
    if e.me then f.bg:SetVertexColor(.353, .663, 1, .24) else f.bg:SetVertexColor(1, 1, 1, 0) end
    M.Say(f.i, tostring(i)); f.i:SetTextColor(T.Hex(i == 1 and GOLD or DIM))
    T.SetFont(f.n, 20, "b", e.me); f.n:SetWidth(math.max(40, P_.w - 190)); M.Say(f.n, hide and not e.me and "Player " .. i or e.n .. (e.mine and not e.me and " (yours)" or "")); M.Say(f.v, g.fmt(e.v, scope == "all"))
    -- (somebody whose scores you don't believe: the X that shows when you point at them)
    f.id = not e.mine and e.id or nil
    f.x:Hide(); f.v:Show(); T.SetButton(f.x, "", function() Z.Hide(e.id, true); M.Draw() end, { icon = "close" })
    -- (drawn again while you point at it: the X stays)
    if f.id and f:IsMouseOver() then f.x:Show(); f.v:Hide() end
    P_:Gap(42)
  end
end

-- the list beside a game: this flight's, or the one of the ground (when = "day" / "all")
function M.Here(P_, code, when, most, more)
  local r, air = Z.Route(), Z.Air()
  local with = Z.With(code)
  local scope = r and "route" or air and when or "g" .. when
  P_:Head(r and "This flight" or air and (when == "day" and "In the air today" or "Best in the air") or when == "day" and "On the ground today" or "Best on the ground")
  if r then P_:Note(Z.RouteName(r) .. (more and ". " .. more or "")) elseif with == "group" then P_:Note("With your group") end
  M.Rows(P_, Z.List(code, scope, with, r), code, scope, most, r and "Nobody has a score on this route yet." or when == "day" and "Nobody has played today." or nil)
end

-- ------------------------------------------------------------------ the window
function M.Showing() return win and win:IsShown() and at or nil end
local function left()          -- seconds until you land; nil = not known, false = not in the air
  local f = F.fly
  if not f then return false end
  return f.secs and math.max(0, f.secs - (W.Now() - f.at)) or nil
end
M.Left = left
local function land()
  local l = left()
  local t = l == false and "" or l and (l > 0 and "Landing in " .. mmss(l) or "Landing now") or "In the air"
  if win.said ~= t then win.said = t; M.Say(win.land, t) end
end
local LAZY = { LSHIFT = 1, RSHIFT = 1, LCTRL = 1, RCTRL = 1, LALT = 1, RALT = 1, LMETA = 1, RMETA = 1, PRINTSCREEN = 1, UNKNOWN = 1 }
local function keyDown(_, key)
  if W.InCombat() then return end
  if LAZY[key] or GetBindingFromClick and GetBindingFromClick(key) == "SCREENSHOT" then win:SetPropagateKeyboardInput(true) return end
  local pg = M.pages[at]
  if key == "ESCAPE" then
    win:SetPropagateKeyboardInput(false)
    if at ~= "home" then M.Go("home") else M.Close() end
    return
  end
  local used = pg and pg.key and pg.key(pg.f, key)
  -- (on one of the screens no key goes on to it, it would close; over the game itself you can walk on)
  win:SetPropagateKeyboardInput(not used and not (S.Showing() or W.Setup.on) and true or false)
end
local slow = 0
local function step(_, dt)
  slow = slow + dt
  if slow > .25 then slow = 0; land() end
  local pg = M.pages[at]
  if pg and pg.step then W.Try(pg.step, pg.f, dt) end
end
local movable
local function build()
  win = CreateFrame("Frame", "WelcomeMatGames", nil)
  M.win = win
  win:Hide()
  win:SetFrameStrata("FULLSCREEN_DIALOG"); win:SetFrameLevel(500); win:SetSize(WIDTH, HEIGHT); win:SetPoint("CENTER", UIParent, "CENTER"); win:EnableMouse(true)
  T.Paint(win, .059, .078, .11, 1, 0)
  local h = M.Box(win, WIDTH, HEAD, .086, .114, .153, 1); h:SetPoint("TOPLEFT")
  win.ic = h:CreateTexture(nil, "ARTWORK"); win.ic:SetSize(32, 32); win.ic:SetPoint("LEFT", 24, 0); win.ic:SetVertexColor(T.Hex(BLUE))
  win.title = M.Text(h, 32, true); win.title:SetPoint("LEFT", 70, 0); win.title:SetJustifyV("MIDDLE"); win.title:SetWordWrap(false)
  win.x = M.Button(h, 96, 42, "Close", function() M.Close() end); win.x:SetPoint("RIGHT", -24, 0)
  win.back = M.Button(h, 120, 42, "All games", function() M.Go("home") end); win.back:SetPoint("RIGHT", win.x, "LEFT", -10, 0)
  win.land = M.Text(h, 22, false, GOLD); win.land:SetPoint("RIGHT", win.back, "LEFT", -22, 0); win.land:SetJustifyV("MIDDLE"); win.land:SetWordWrap(false)
  movable(h)
  win:SetScript("OnUpdate", step)
  win:SetScript("OnKeyDown", keyDown)
  win:SetScript("OnHide", function() W.Try(win.still); local pg = M.pages[at]; if pg and pg.close then W.Try(pg.close, pg.f) end end)
end
-- its place and size (user 2026-12-29: "window should be moveable/resizeable"): W.db.play.win = { x, y = its middle, as a part of the
-- screen, z = how large, 1 = as made }; nil = in the middle
local LEAST, LARGEST = .45, 1.6
local function screen() local e = UIParent:GetEffectiveScale() or 1; return (UIParent:GetWidth() or 1920) * e, (UIParent:GetHeight() or 1080) * e end
local function saved()
  local p = W.db.play.win
  if type(p) == "table" and type(p.x) == "number" and type(p.y) == "number" and type(p.z) == "number" and p.x == p.x and p.y == p.y and p.z == p.z then return p end
end
local whole                               -- its scale at size 1
local function size()
  S.Scale(win)
  local sw, sh = screen()
  local w = sw / win:GetEffectiveScale()
  if w < WIDTH + 40 then win:SetScale(win:GetScale() * w / (WIDTH + 40)) end          -- (a narrow screen)
  whole = win:GetScale()
  local p = saved()
  win:ClearAllPoints()
  if not p then win:SetPoint("CENTER", UIParent, "CENTER") return end
  win:SetScale(whole * W.Clamp(p.z, LEAST, math.max(1, math.min(LARGEST, sw / (WIDTH * whole), sh / (HEIGHT * whole)))))
  local e = win:GetEffectiveScale()
  win:SetPoint("CENTER", UIParent, "BOTTOMLEFT", W.Clamp(p.x, 0, 1) * sw / e, W.Clamp(p.y, 0, 1) * sh / e)
end
local function keep()
  local x, y = win:GetCenter()
  local e, sw, sh = win:GetEffectiveScale(), screen()
  if x and y then W.db.play.win = { x = W.Clamp(x * e / sw, 0, 1), y = W.Clamp(y * e / sh, 0, 1), z = win:GetScale() / whole } end
  size()
  if at == "set" then M.Draw() end
end
function movable(h)
  win:SetMovable(true); win:SetClampedToScreen(true)
  if win.SetDontSavePosition then win:SetDontSavePosition(true) end
  h:EnableMouse(true); h:RegisterForDrag("LeftButton")
  h:SetScript("OnDragStart", function() win.moving = true; win:StartMoving() end)
  h:SetScript("OnDragStop", function() if win.moving then win.moving = nil; win:StopMovingOrSizing(); keep() end end)
  -- the corner: everything in it grows and shrinks together, its top left corner stays where it is
  local g = CreateFrame("Button", "WelcomeMatGamesCorner", win)
  win.grip = g
  g:SetSize(30, 30); g:SetPoint("BOTTOMRIGHT", 0, 0); g:SetFrameLevel(win:GetFrameLevel() + 200)
  g.d = {}
  for x = 0, 2 do for y = 0, 2 - x do local d = g:CreateTexture(nil, "OVERLAY"); d:SetTexture(K.DOT); d:SetSize(4, 4); d:SetPoint("BOTTOMRIGHT", -5 - x * 7, 5 + y * 7); g.d[#g.d + 1] = d end end
  local function light(a) for _, d in ipairs(g.d) do d:SetVertexColor(1, 1, 1, a) end end
  light(.4)
  g:SetScript("OnEnter", function(s) light(1); GameTooltip:SetOwner(s, "ANCHOR_LEFT"); GameTooltip:AddLine("Drag to make the window larger or smaller", 1, 1, 1); GameTooltip:AddLine("Drag its top bar to move it", .8, .8, .8); GameTooltip:Show() end)
  g:SetScript("OnLeave", function() if not g.from then light(.4) end GameTooltip:Hide() end)
  local function follow()
    local f = g.from
    local x, y = GetCursorPosition()
    local sw, sh = screen()
    x, y = x - f.dx, y - f.dy
    -- (never past the edges of the screen)
    local most = math.min(LARGEST, math.max(LEAST, math.min((sw - f.l) / (WIDTH * f.one), f.t / (HEIGHT * f.one))))
    local z = W.Clamp(math.max((x - f.l) / (WIDTH * f.one), (f.t - y) / (HEIGHT * f.one)), LEAST, most)
    win:SetScale(whole * z)
    local e = win:GetEffectiveScale()
    win:ClearAllPoints(); win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", f.l / e, f.t / e)
  end
  local function done() if g.from then g.from = nil; g:SetScript("OnUpdate", nil); light(g:IsMouseOver() and 1 or .4); keep() end end
  g:SetScript("OnMouseDown", function(_, b)
    local l, t, r, u = win:GetLeft(), win:GetTop(), win:GetRight(), win:GetBottom()
    if b ~= "LeftButton" or not (l and t and r and u) then return end
    local e = win:GetEffectiveScale()
    local x, y = GetCursorPosition()
    g.from = { l = l * e, t = t * e, one = e / win:GetScale() * whole, dx = x - r * e, dy = y - u * e }
    GameTooltip:Hide()
    g:SetScript("OnUpdate", function() W.Try(follow) end)
  end)
  g:SetScript("OnMouseUp", done)
  win.still = function() if win.moving then win.moving = nil; win:StopMovingOrSizing(); keep() end done() end          -- (closed while you held it)
end
-- another page of it
function M.Go(id)
  local pg = M.pages[id]
  if not pg or not win then return end
  local old = M.pages[at]
  if at and at ~= id and at ~= "home" then M.last = at end
  if old and at ~= id then if old.close and win:IsShown() then W.Try(old.close, old.f) end if old.f then old.f:Hide() end end
  at = id
  if not pg.f then
    pg.f = CreateFrame("Frame", nil, win); pg.f:SetPoint("TOPLEFT", 0, -HEAD); pg.f:SetSize(WIDTH, HEIGHT - HEAD)
    if not W.Try(pg.build, pg.f) then               -- (it couldn't be put together: not left standing half done)
      pg.f:Hide(); pg.f, at = nil, nil
      if id == "home" then M.Close() else M.Go("home") end
      return
    end
  end
  local g = M.Of(id)
  win.ic:SetTexture(T.Icon(g and g.ic or pg.ic or "play")); M.Say(win.title, g and g.n or pg.n or "Games"); win.back:SetShown(id ~= "home")
  win.land:ClearAllPoints(); win.land:SetPoint("RIGHT", id == "home" and win.x or win.back, "LEFT", -22, 0)
  pg.f:Show()
  W.Try(pg.open, pg.f)
end
function M.Draw() local pg = M.pages[at]; if win and win:IsShown() and pg and pg.draw then W.Try(pg.draw, pg.f) end end
function M.Open(id)
  if W.InCombat() or not W.db or W.Setup.on then return false end
  if not win then build() end
  size()
  local f = F.fly
  if f and not f.secs and f.fromId and f.toId then f.secs = F.FlightSeconds(f.fromId, f.toId, f.from, f.to) end
  over = S.Showing()
  win.said = nil
  local pg = at and M.pages[at]
  if pg and pg.f then
    if win:IsShown() and pg.close then W.Try(pg.close, pg.f) end          -- (a round was going on: it waits, or what you have counts)
    pg.f:Hide()
    if win:IsShown() and at ~= "home" then M.last = at end
  end
  at = nil
  Z.Roster()
  win:EnableKeyboard(true); win:SetPropagateKeyboardInput(true)
  win:Show(); land()
  -- (closed in the middle of a game on the ground: back to that one, it waits there)
  local l = not id and not Z.Air() and M.last
  if l and M.pages[l].held and M.pages[l].held() then id = l end
  M.Go(M.pages[id or ""] and id or "home")
  PlaySound(SOUNDKIT and SOUNDKIT.IG_CHARACTER_INFO_OPEN or 839)
  return true
end
function M.Close(why)
  if not win or not win:IsShown() then return end
  if at ~= "home" then M.last = at end
  win:Hide()                                                             -- (its page puts away what was going on: OnHide)
  if not why then PlaySound(SOUNDKIT and SOUNDKIT.IG_CHARACTER_INFO_CLOSE or 840) end
  W:Send("WM_DATA")
  if why ~= "fight" and why ~= "game" then S.AfterGames() end
end
W:On("PLAYER_REGEN_DISABLED", function() M.Close("fight") end)
W:On("WM_OPEN", function(which) if which == "setup" then M.Close("game") end end)
W:On("WM_CLOSE", function() if over then M.Close("game") end end)        -- (the screen it was opened on is gone)
-- (up in the air or down again while they are open: the lists beside the games are other ones now)
local function moved()
  if not (win and win:IsShown()) then return end
  local pg = M.pages[at]
  land()
  if at == "home" then W.Try(pg.open, pg.f) else M.Draw() end
end
W:On("WM_LAND", function() if win and win:IsShown() then local pg = M.pages[at]; if pg and pg.land then W.Try(pg.land, pg.f) end moved() end end)
W:On("WM_FLY", moved)
W:On("WM_SCORES", function() W.Throttle("wmboard", 1, M.Draw) end)
for _, e in ipairs({ "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED" }) do W:On(e, function() W.After(.2, function() if win then win.still(); size() end end) end) end
W:Command("games", "the minigames: Sandworm, Sinkhole, the word of the day and more", function(a)
  local id = (a or ""):lower()
  if id == "button" then W.db.play.on = not W.db.play.on; M.PlayButton(); W:Print(W.db.play.on and (W.InCombat() and "the games button comes back after the fight." or "the games button is there again.") or "the games button is gone. /welcome games still opens them.") return end
  if W.Setup.on then W:Print("close the setup first.") return end
  if not M.Open(M.pages[id] and id or nil) then W:Print("not during a fight.") end
end)

-- ------------------------------------------------------------------ all games, and the lists beside them
local function best(g)            -- the line under its name
  local h = not Z.Air() and M.pages[g.id].held and M.pages[g.id].held()
  if h then return "Paused: " .. h end
  if g.id == "word" then
    local w = M.Word and M.Word()
    return w and (w.won and "Today: " .. g.fmt(#w.g) or w.done and "Today: not found" or #w.g > 0 and "Today: " .. #w.g .. " of 6 tries" or "Today: not played yet") or ""
  end
  if g.id == "sud" then local d = M.SudToday and M.SudToday(); if d then return d end end
  local e = Z.Me()
  if Z.ROUTED[g.c] then
    local air = Z.Air()
    local v = e and (air and e.a or e.g)[g.c]
    return v and (air and "Best in the air: " or "Best on the ground: ") .. g.fmt(v) or air and "Not played in the air yet" or "Not played on the ground yet"
  end
  local v = e and e.a[g.c]
  return v and "Your best: " .. g.fmt(v, true) or "Not played yet"
end
local tabs = { { "route", "This flight" }, { "day", "Today" }, { "all", "All time" } }
local WITH = { { "guild", "Guild" }, { "friends", "Friends" }, { "group", "Group" } }
local function lists(P_, most)
  local r = Z.Route()
  local g = M.Of(board.c)
  local both = Z.ROUTED[board.c]
  local ground = both and not board.air
  if board.scope == "route" and (ground or not both) then board.scope = "day" end
  local l = {}
  for i, x in ipairs(M.LIST) do l[i] = { x.c, x.s or x.n } end
  P_:Choice(nil, l, board.c, function(v) board.c = v; M.Draw() end, 3)
  if both then P_:Choice(nil, { { false, "On the ground" }, { true, "On a flight" } }, board.air, function(v) board.air = v; M.Draw() end) end
  local t = {}
  for _, x in ipairs(tabs) do if x[1] ~= "route" or both and not ground then t[#t + 1] = x end end
  P_:Choice(nil, t, board.scope, function(v) board.scope = v; M.Draw() end)
  local k = r or db().last
  P_:Label(board.scope == "route" and (k and Z.RouteName(k) or "No flight yet") or board.scope == "day" and (ground and "On the ground, today" or both and "Any flight, today" or "Today's, the same for everybody") or board.c == "d" and "The longest run of days" or ground and "The best ever on the ground" or both and "The best ever on any flight" or "The best ever", 21, TEXT, 0, nil, true); P_:Gap(32)
  M.Rows(P_, board.scope == "route" and not k and {} or Z.List(board.c, (ground and "g" or "") .. board.scope, board.with, k), board.c, board.scope, most, board.scope == "route" and not k and "Take a flight and play: each route has a list of its own." or nil)
end
M.pages.home = { n = "Games", ic = "play",
  build = function(f)
    f.word = M.Box(f, 1040, 112, .125, .188, .247, 1); f.word:SetPoint("TOPLEFT", 24, -24)
    local i = f.word:CreateTexture(nil, "ARTWORK"); i:SetSize(48, 48); i:SetPoint("LEFT", 24, 0); i:SetTexture(T.Icon("abc")); i:SetVertexColor(T.Hex(GOLD))
    f.w1 = M.Text(f.word, 27, true); f.w1:SetPoint("TOPLEFT", 96, -24); f.w2 = M.Text(f.word, 20, false, DIM); f.w2:SetPoint("TOPLEFT", 96, -60); f.w2:SetWidth(760)
    f.play = M.Button(f.word, 130, 48, "Play", function() M.Go("word") end, { main = true, size = 20 }); f.play:SetPoint("RIGHT", -24, 0)
    f.tiles = {}
    for n, g in ipairs(M.LIST) do
      local b = T.NewButton(f)
      b:SetSize(336, 214); b:SetPoint("TOPLEFT", 24 + (n - 1) % 3 * 352, -152 - math.floor((n - 1) / 3) * 230)
      T.SetButton(b, "", function() M.Go(g.id) end)
      local ic = b:CreateTexture(nil, "ARTWORK"); ic:SetSize(56, 56); ic:SetPoint("TOPLEFT", 22, -24); ic:SetTexture(T.Icon(g.ic)); ic:SetVertexColor(T.Hex(BLUE))
      local a = M.Text(b, 27, true); a:SetPoint("BOTTOMLEFT", 22, 52); M.Say(a, g.n)
      b.s = M.Text(b, 20, false, DIM); b.s:SetPoint("BOTTOMLEFT", 22, 22); a:SetWordWrap(false); b.s:SetWordWrap(false)
      f.tiles[n] = b
    end
    f.foot = M.Box(f, 1040, 76, .102, .133, .173, 1); f.foot:SetPoint("TOPLEFT", 24, -626)
    local c = f.foot:CreateTexture(nil, "ARTWORK"); c:SetSize(30, 30); c:SetPoint("LEFT", 22, 0); c:SetTexture(T.Icon("clock")); c:SetVertexColor(T.Hex(BLUE))
    f.f1 = M.Text(f.foot, 20); f.f1:SetPoint("LEFT", 72, 0); f.f1:SetWidth(940); f.f1:SetJustifyV("MIDDLE")
    f.side = M.Box(f, 448, HEIGHT - HEAD - 48, .086, .114, .153, 1); f.side:SetPoint("TOPRIGHT", -24, -24)
    f.l, f.m = M.List(f.side, 20, -20, 408, 1.08), M.List(f.side, 20, -572, 408, 1.08)
  end,
  open = function(f)
    board.air = Z.Air()
    if Z.Route() then board.scope = "route" elseif board.air and board.scope == "route" then board.scope = "day" end
    if not board.own then board.with = Z.With() end
    M.Draw()
  end,
  draw = function(f)
    local w = M.Word and M.Word()
    if w then
      M.Say(f.w1, w.won and "You found today's word in " .. (#w.g == 1 and "1 try" or #w.g .. " tries") or w.done and "Not today: the word was " .. w.word or #w.g > 0 and "Today's word: " .. #w.g .. " of 6 tries used" or "Today's word is waiting")
      local run, n = M.WordRun(), #Z.List("d", "day", "guild")
      if w.done and n > 0 then n = n - (w.won and 1 or 0) end
      M.Say(f.w2, (run > 1 and "You have found it " .. run .. " days in a row. " or "") .. (n > 0 and (n == 1 and "1 other of your guild has it already." or n .. " others of your guild have it already.") or "One Azeroth word a day, the same one for everybody."))
      T.SetButton(f.play, w.done and "Look" or "Play", function() M.Go("word") end, { main = not w.done, size = 20 })
    end
    for n, g in ipairs(M.LIST) do M.Say(f.tiles[n].s, best(g)) end
    M.Say(f.f1, F.fly and "Your score counts the moment you land. An unfinished sudoku or word search waits for your next flight." or "On the ground your scores have lists of their own. Each flight route has a list of its own.")
    local P_ = f.l
    P_:Begin(); P_:Head("High scores"); lists(P_, 5); P_:End()
    local m = f.m
    m:Begin()
    m:Note("With others who have Welcome Mat:")
    m:Choice(nil, WITH, board.with, function(v) board.with, board.own = v, true; M.Draw() end)
    m:Buttons({ { "Flight by flight", function() M.Go("routes") end, { icon = "cup", size = 17 } }, { "Settings", function() M.Go("set") end, { icon = "hammer", size = 17 } } }, 2, 40)
    m:End()
  end }

-- ------------------------------------------------------------------ flight by flight
local pick, from = nil, 1
M.pages.routes = { n = "High scores, flight by flight", ic = "cup",
  build = function(f)
    for i, x in ipairs({ { "a", 24, 780 }, { "b", 828, 708 } }) do
      local b = M.Box(f, x[3], HEIGHT - HEAD - 48, .086, .114, .153, 1); b:SetPoint("TOPLEFT", x[2], -24)
      f[x[1]] = M.List(b, 22, -20, x[3] - 44, 1.15)
    end
  end,
  open = function() pick, from = nil, 1; if not Z.ROUTED[board.c] then board.c = "w" end M.Draw() end,
  draw = function(f)
    local g, l = M.Of(board.c), Z.Routes()
    pick = pick or l[1] and l[1].r
    local a, b = f.a, f.b
    a:Begin(); a:Head("The routes you have flown")
    local c = {}
    for _, x in ipairs(M.LIST) do if Z.ROUTED[x.c] then c[#c + 1] = { x.c, x.n } end end
    a:Choice(nil, c, board.c, function(v) board.c = v; M.Draw() end)
    if #l == 0 then a:Note("None yet. Play on a flight, and the route shows here. The way back is a route of its own.") end
    local PER = 10
    from = W.Clamp(from, 1, math.max(1, #l))
    for i = from, math.min(#l, from + PER - 1) do
      local r = l[i].r
      local list = Z.List(board.c, "route", board.with, r)
      local top = list[1]
      a:Buttons({ { Z.RouteName(r) .. (top and (top.me and "   -   you lead with " or "   -   " .. (S.sc and S.sc.hide and "" or top.n .. ", ")) .. g.fmt(top.v) or "   -   nobody yet"), function() pick = r; M.Draw() end, { on = pick == r, left = true, size = 18, icon = top and top.me and "cup" or "arrow" } } }, 1, 38)
    end
    if #l > PER then a:Buttons({ { "Before", function() from = from - PER; M.Draw() end, { off = from <= 1 } }, { "More", function() from = from + PER; M.Draw() end, { off = from + PER > #l } } }, 2, 36) end
    a:End()
    b:Begin(); b:Head(pick and Z.RouteName(pick) or "High scores")
    b:Choice(nil, WITH, board.with, function(v) board.with, board.own = v, true; M.Draw() end)
    M.Rows(b, pick and Z.List(board.c, "route", board.with, pick) or {}, board.c, "route", 10)
    if #db().lost > 0 then
      b:Head("Taken from you")
      for i, x in ipairs(db().lost) do if i <= 4 then b:Note((S.sc and S.sc.hide and "Somebody" or x.n) .. ": " .. Z.RouteName(x.r) .. ", " .. M.Of(x.c).n .. ", " .. M.Of(x.c).fmt(x.v), TEXT) end end
    end
    b:Note("Everybody on a route has about the same time in the air. Scores can be made up by somebody who edits the files of the game: point at a name and press the X to leave that player out.")
    b:End()
  end }

-- ------------------------------------------------------------------ somebody took your route: said once, on a login, AFK or flight screen
local toast
W:On("WM_OPEN", function(which)
  if not (which == "login" or which == "afk" or which == "flight") or S.How() or not db().toast or S.sc and S.sc.hide then return end
  W.After(2.5, function()
    if S.Showing() ~= which or M.Showing() then return end
    local x
    for _, e in ipairs(db().lost) do if not e.seen then x = e break end end
    if not x then return end
    if not toast then
      toast = CreateFrame("Button", nil, S.root); toast:SetFrameLevel(S.root:GetFrameLevel() + 200)
      toast.i = toast:CreateTexture(nil, "ARTWORK"); toast.i:SetSize(32, 32); toast.i:SetPoint("LEFT", 18, 0); toast.i:SetTexture(T.Icon("cup")); toast.i:SetVertexColor(T.Hex(GOLD))
      toast.a, toast.b = M.Text(toast, 21, true), M.Text(toast, 19, false, DIM)
      toast.a:SetPoint("TOPLEFT", 66, -13); toast.b:SetPoint("TOPLEFT", 66, -39); toast.a:SetWordWrap(false); toast.b:SetWordWrap(false)
      toast:SetPoint("TOP", 0, -40)
      toast:SetScript("OnClick", function() local r, c = toast.r, toast.c; toast:Hide(); if M.Open("routes") then board.c, pick = c, r; M.Draw() end end)
      toast:SetScript("OnUpdate", function(s, dt) s.left = s.left - dt; s:SetAlpha(W.Clamp(s.left, 0, 1)); if s.left <= 0 then s:Hide() end end)
      W:On("WM_CLOSE", function() toast:Hide() end)
    end
    x.seen = true
    toast.r, toast.c, toast.left = x.r, x.c, 10
    M.Say(toast.a, x.n .. " took your route"); M.Say(toast.b, Z.RouteName(x.r) .. ", " .. M.Of(x.c).n .. ": " .. M.Of(x.c).fmt(x.v))
    toast:SetSize(math.max(toast.a:GetStringWidth(), toast.b:GetStringWidth()) + 92, 74)
    T.Paint(toast, .125, .188, .247, .96, 0); toast:SetAlpha(1); toast:Show()
  end)
end)

-- ------------------------------------------------------------------ the piece
local def = L.PIECES.memory
def.n, def.ic, def.sub = "Games", "play", true
function G.memory(o, x)
  local w = M.Word and M.Word()
  local v = w and (w.won and "Word found in " .. #w.g or w.done and "A new word tomorrow" or "Today's word is waiting") or "Six games"
  local r = Z.Route()
  local s
  if r and not (x and x.demo) then
    for _, g in ipairs(M.LIST) do local l = Z.ROUTED[g.c] and Z.List(g.c, "route", "guild", r); if l and l[1] and not l[1].me then s = (x and x.hide and "To beat here" or l[1].n .. " leads here") .. ": " .. g.n .. ", " .. g.fmt(l[1].v) break end end
    s = s or "Set a score for this flight"
  end
  return { title = "Games", v = v, vs = 27, s = s or "Sandworm, Sinkhole, sudoku and more", tv = #M.LIST .. " games", ts = 28, tl = w and not w.done and "Word of the day" or "Play", c = nil }
end
def.draw = function(p, d)
  local px, y, iw = p.panel and 20 or 0, p.panel and 16 or 0, p.o.w - (p.panel and 40 or 0)
  local function put(str, size, a, gap) local f, _, h = K.text(p, str, size, a); f:SetPoint("TOPLEFT", p, "TOPLEFT", px + (a.x or 0), -y); y = y + h + gap end
  if not K.hidden(p.o, "title") then
    local i = K.take(p, "i", K.icon); i:SetSize(20, 20); i:SetTexture(T.Icon(def.ic)); i:SetVertexColor(T.Hex(p.acc)); i:SetPoint("TOPLEFT", p, "TOPLEFT", px, -(y + 2))
    put(d.title, 19, { hex = p.acc, bold = true, max = iw - 30, lines = 1, x = 29 }, 6)
  end
  if not K.hidden(p.o, "value") then put(d.v, d.vs, { bold = true, max = iw, hex = K.colour(p, p.o.tc ~= "" and p.o.tc or nil) }, 2) end
  if not K.hidden(p.o, "sub") then put(d.s, 18, { hex = DIM, max = iw, lines = 1 }, 6) end
  y = y + 6
  local w = (iw - 16) / 3
  for n, g in ipairs(M.LIST) do
    local b = K.take(p, "b", K.button)
    T.SetButton(b, g.s or g.n, function() M.Open(g.id) end, { icon = g.ic, size = 15 })
    b.t:ClearAllPoints(); b.t:SetPoint("LEFT", 34, 0); b.t:SetPoint("RIGHT", -2, 0)
    b:SetSize(w, 42); b:SetPoint("TOPLEFT", p, "TOPLEFT", px + (n - 1) % 3 * (w + 8), -(y + math.floor((n - 1) / 3) * 50))
  end
  return p.o.w, y + 92 + (p.panel and 18 or 0)
end
local function settings(P_, changed, side)          -- side = a second column for those left out, with room for 12
  local g = db()
  local function set(k) return function(v) g[k] = v; changed() end end
  P_:Check("Share my high scores with guild, group and Battle.net friends", g.share, set("share"))
  P_:Note("Sent are your character's name and class, the game, the route and the score. Never in a fight.")
  P_:Check("Tell me when somebody takes my route", g.toast, set("toast"))
  local b = W.db.play
  P_:Check("Show the games button while I play", b.on, function(v) b.on = v; M.PlayButton(); changed() end)
  P_:Note("It opens the games wherever you are, while you wait for a raid for example. Drag it where you want it. It is gone during a fight.")
  if W.Bars() then P_:Note("It can sit in a data bar too. In EllesmereUI's Data Bars, add a Broker Plugin block and pick Welcome Mat Games.") end
  P_:Choice("What it looks like", { { "both", "Icon and word" }, { "icon", "Only an icon" }, { "hover", "Under the mouse" } }, b.look, function(v) b.look = v; M.PlayButton(); changed() end)
  if side then
    P_:Label("The window", 16, DIM); P_:Gap(26)
    P_:Note("Drag it by its top bar. Drag its bottom right corner to make it larger or smaller.")
    P_:Buttons({ { "Back to the middle, normal size", M.Reset, { off = not W.db.play.win, size = 16 } } }, 1, 38)
  end
  local l = {}
  for id, n in pairs(g.hide) do l[#l + 1] = { id, Safe(n):match("^%S+") or "?" } end
  if #l == 0 then return end
  table.sort(l, function(x, y) if x[2] ~= y[2] then return x[2] < y[2] end return x[1] < y[1] end)
  local Q_ = side or P_
  Q_:Label("Left out of the lists", 16, DIM); Q_:Gap(26)
  for i, x in ipairs(l) do if not side or i <= 12 then Q_:Row(x[2], function() end, function() Z.Hide(x[1], false); changed() end) end end
  if side and #l > 12 then Q_:Note(#l - 12 .. " more: press the X of one to see the next.") end
end
W.Setup.x.OWN.memory = function(P_, m)
  P_:Note((m.d == "head" and "As a headline it only tells you about them: choose Small tile or In full to play from here." or "Press a game to play it.") .. " /welcome games opens them without a screen.")
  settings(P_, W.Setup.x.changed)
end
M.pages.set = { n = "Settings of the games", ic = "hammer",
  build = function(f) f.l, f.r = M.List(f, 40, -30, 760, 1.25), M.List(f, 880, -30, 620, 1.25) end,
  open = function() M.Draw() end,
  draw = function(f) f.l:Begin(); f.r:Begin(); settings(f.l, M.Draw, f.r); f.l:End(); f.r:End() end }

-- ------------------------------------------------------------------ the button while you play (user 2026-12-29: "Add onscreen widget to
-- put open the games menu while you play so if I'm waiting for people in a raid"): made like the scene button
local btn
local function paint(over)
  local r, g, b = T.Hex(L.Accent(W.Look().login))
  T.Paint(btn, .03, .045, .065, over and .95 or .78, 0, true, r, g, b, over and 1 or .6)
  btn.i:SetVertexColor(r, g, b)
  btn:SetAlpha(W.db.play.look == "hover" and not over and 0 or 1)
end
function M.Click(_, m)
  GameTooltip:Hide()
  if m ~= "RightButton" and M.Showing() then M.Close() return end
  if not M.Open(m == "RightButton" and "set" or nil) then W:Print(W.Setup.on and "close the setup first." or "not during a fight.") end
end
function M.Reset() W.db.play.win = nil; size(); M.Draw() end
function M.PlayButton()
  local b = W.db.play
  if not W.Has({ "both", "icon", "hover" }, b.look) then b.look = "both" end
  if not b.on or W.InCombat() then if btn then btn:Hide() end return end
  if not btn then
    btn = CreateFrame("Button", "WelcomeMatPlay", UIParent)
    btn:SetFrameStrata("MEDIUM"); btn:SetMovable(true); btn:SetClampedToScreen(true)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp"); btn:RegisterForDrag("LeftButton")
    btn.i = btn:CreateTexture(nil, "ARTWORK"); btn.i:SetTexture(T.Icon("play")); btn.i:SetSize(18, 18)
    btn.t = T.Text(btn, 15, "b", true); btn.t:SetPoint("LEFT", 36, 0); btn.t:SetJustifyV("MIDDLE")
    btn:SetScript("OnClick", M.Click)
    btn:SetScript("OnEnter", function(s)
      paint(true)
      GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:AddLine("Welcome Mat games", 1, 1, 1); GameTooltip:AddLine("Click: open or close them. Drag: move this button.", .8, .8, .8); GameTooltip:AddLine("Right-click: settings, or turn this button off", .8, .8, .8); GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() paint(false); GameTooltip:Hide() end)
    btn:SetScript("OnDragStart", function(s) s:StartMoving() end)
    btn:SetScript("OnHide", function(s) s:StopMovingOrSizing() end)
    btn:SetScript("OnDragStop", function(s) s:StopMovingOrSizing(); local x, y = s:GetLeft(), s:GetBottom(); if x and y then b.x, b.y = math.floor(x + .5), math.floor(y + .5) end M.PlayButton() end)
  end
  M.Say(btn.t, "Games"); btn.t:SetShown(b.look ~= "icon")
  btn.i:ClearAllPoints(); if b.look == "icon" then btn.i:SetPoint("CENTER") else btn.i:SetPoint("LEFT", 11, 0) end
  btn:SetSize(b.look == "icon" and 36 or math.ceil(btn.t:GetStringWidth()) + 50, 36)
  -- (never moved: below the scene button, above it at the bottom of the screen)
  local s = W.db.button
  local sx, sy = tonumber(s.x) or 40, tonumber(s.y) or 460
  btn:ClearAllPoints(); btn:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", tonumber(b.x) or sx, tonumber(b.y) or sy + (sy < 60 and 44 or -44))
  paint(false)
  btn:Show()
end
W:On("PLAYER_LOGIN", M.PlayButton)
W:On("PLAYER_ENTERING_WORLD", function() W.After(3, M.PlayButton) end)
W:On("PLAYER_REGEN_DISABLED", function() if btn then btn:Hide() end end)
W:On("PLAYER_REGEN_ENABLED", M.PlayButton)
