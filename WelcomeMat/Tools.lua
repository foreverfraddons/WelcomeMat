-- More tools for the setup (user 2026-12-26, all approved from the designs): the options of the pieces since 0.2, the scenes' own
-- settings, which saved screen is used when, pages, camera shots, guide lines and several pieces at once, styles, the scene button.
local W = WelcomeMat
local L, T, U, S, C, E = W.Layouts, W.Theme, W.Setup, W.Screen, W.Scenes, W.Extra
local X = U.x
local Q = {}
W.Tools = Q
local q, look, setting, option, changed, OWN = X.q, X.look, X.setting, X.option, X.changed, X.OWN
local function has(k) for _, m in ipairs(q().list) do if m.k == k then return m end end end
local sec = function(v) return v .. " s" end

-- ------------------------------------------------------------------ what the new pieces can be told
for _, k in ipairs({ "chars", "prof", "near", "dungeon", "flights", "chains", "lvdng", "ups", "newfor", "gained", "lvprof", "today", "group" }) do OWN[k] = X.lines end
function OWN.before(P, m) P:Slider("Durability is too low below", 5, 95, 5, m.o.warn or 50, option(m, "warn", false), function(v) return v .. "%" end); X.lines(P, m) end
function OWN.goal(P, m)
  local kind = m.o.gk or "gold"
  P:Choice("Save for", { { "gold", "Gold" }, { "level", "A level" }, { "rep", "Reputation" }, { "item", "Items" } }, kind, setting(function(v) m.o.gk, m.o.gval = v, nil end))
  P:Edit("What for? (like Epic mount)", m.o.gname or "", option(m, "gname", false), 30)
  if kind == "rep" then P:Note("It follows the reputation you show as a bar, up to its next step.") return end
  if kind == "item" then P:Edit("Which item, by its name", m.o.gitem or "", option(m, "gitem", false), 60) end
  P:Edit(kind == "gold" and "How much gold" or kind == "level" and "Which level" or "How many", tostring(m.o.gval or (kind == "gold" and 100 or kind == "level" and math.min(60, math.floor((UnitLevel("player") or 1) / 10) * 10 + 10) or 20)), function(v) v = tonumber(v); if v and v >= 1 then U.Snap(); m.o.gval = math.min(1000000, math.floor(v)); changed(false) end end, 7)
  if kind == "gold" then X.B(P, m, "all", "All my characters together", true) end
  if kind == "item" then P:Note("Counts your bags and your bank.") end
end
function OWN.memo(P)
  P:Note("A note shows when you log in on that character, until you press Done.")
  P:Buttons({ { "Write a note", function() E.NoteBox() end, { main = true, icon = "note" } } })
  for i, n in ipairs(W.db.notes) do
    local r = W.db.chars[n.to]
    P:Row("To " .. W.Safe(type(r) == "table" and tostring(r.name):match("^%S+") or "?") .. ": " .. W.Safe(n.text), function() end, function() table.remove(W.db.notes, i); changed() end)
  end
end
function OWN.timer(P, m)
  P:Slider("Counts down from", 1, 120, 1, m.o.tmin or 10, option(m, "tmin", false), function(v) return v .. " min" end)
  P:Edit("What it says", m.o.tlab or "", option(m, "tlab", false), 40)
end
function OWN.photo(P, m)
  P:Edit("File names, one on each line", m.o.pics or "", option(m, "pics", false), 400, 4)
  P:Note("Put your pictures in Interface\\AddOns\\WelcomeMat\\Media\\Images: .jpg, .png, .tga or .blp. New files show after you close the game fully and start it again. Screenshots have to be copied there: the game doesn't let addons read its Screenshots folder.")
  P:Slider("A new one every", 5, 120, 5, m.o.pevery or 20, option(m, "pevery", false), sec)
  P:Slider("Width", 100, 900, 10, m.o.mw or 400, option(m, "mw", false))
  X.C(P, m, "shape", "Shape", { { "", "Wide 16:9" }, { "1", "Square" }, { "2", "2:1" }, { "h", "Tall" } }, "")
  X.B(P, m, "cap", "Says which one it is"); X.B(P, m, "mono", "Black and white")
end
function OWN.sun(P, m) X.B(P, m, "h24", "24 hours", true); P:Note("By the time of the realm: the sun is up from 6:00 to 18:00.") end
function OWN.big(P, m) P:Edit("Your words", m.o.big1 or "", option(m, "big1", false), 80); P:Edit("A smaller line under them", m.o.big2 or "", option(m, "big2", false), 120) end
function OWN.count(P, m) P:Edit("Above the countdown", m.o.big1 or "Back in a moment", option(m, "big1", false), 80) end
function OWN.lineup(P, m)
  X.B(P, m, "names", "Names under them", true)
  P:Slider("Width", 800, 1800, 20, m.o.lw or 1500, option(m, "lw", false)); P:Slider("Height", 300, 800, 20, m.o.lh or 560, option(m, "lh", false))
  P:Note("Somebody has to be near you to stand in the picture.")
end
function OWN.lvnum(P, m)
  X.C(P, m, "nin", "The number", { { "slam", "Slams in" }, { "rise", "Rises" }, { "roll", "Turns over" }, { "fade", "Fades" } }, "slam")
  P:Label("Effects", 16, T.DIM); P:Gap(26)
  local FX, l, n = { { "fxr", "Rings" }, { "fxe", "Embers" }, { "fxy", "Rays" }, { "fxf", "Flash" } }, {}, 0
  for i, f in ipairs(FX) do local on = m.o[f[1]] ~= false; n = n + (on and 1 or 0); l[i] = { f[2], setting(function() m.o[f[1]] = not on end), { on = on, size = 16 } } end
  l[5] = { "All of it", setting(function() for _, f in ipairs(FX) do m.o[f[1]] = true end end), { on = n == 4, size = 16 } }
  l[6] = { "None", setting(function() for _, f in ipairs(FX) do m.o[f[1]] = false end end), { on = n == 0, size = 16 } }
  
  P:Buttons(l, 3, 34); P:Gap(4)
  P:Choice("Speed", { { .6, "Slow" }, { 1, "Normal" }, { 1.6, "Quick" } }, m.o.spd or 1, option(m, "spd"))
  P:Choice("Colour", { { "", "Gold" }, { "#5aa9ff", "Blue" }, { "#7fdc8a", "Green" }, { "#c08bff", "Violet" }, { "#ff9d5a", "Orange" } }, m.o.tc or "", option(m, "tc"), 5)
end

-- ------------------------------------------------------------------ each scene's own settings (tab Screen)
local SCENE = {}
function Q.Scene(P, s, o, sc)
  P:Head(sc.t)
  SCENE[sc.id](P, s, o, s.sc)
end
function SCENE.flight(P, s, o, sc)
  P:Check("Open when I take off", sc.on, o("on"))
  if sc.on then P:Slider("Only for flights longer than", 0, 300, 15, sc.minf, o("minf", false), sec) end
  P:Note("It closes by itself when you land. How long a flight takes it learns while you fly" .. (W.Have("ForeverDB") and ", and until then it asks ForeverDB." or "; with ForeverDB it knows most of them already."))
end
function SCENE.level(P, s, o, sc)
  P:Check("Open when I reach a new level", sc.on, o("on"))
  if sc.on then
    local now = W.Data.Call(UnitLevel, "player") or 1
    local function set(k, panelToo) return setting(function(v) sc[k] = v; sc.big = sc.often == "step" and sc.step == 10 end, panelToo) end
    P:Choice("How often", { { "all", "Every level" }, { "step", "Every few levels" }, { "max", "Only at level " .. C.TOP }, { "mine", "My own levels" } }, sc.often, set("often"), 2)
    -- (the sliders write the line under them themselves: drawing the menu again would end the drag)
    local line
    local function nextUp()
      local n = C.NextLevel(sc, now)
      return "You are level " .. now .. (n and ". Next time: level " .. n .. "." or now < C.TOP and ". No level to come fits this." or ": it won't open again on this character.")
    end
    local function slide(k) local f = set(k, false); return function(v) f(v); if line then line:SetText(nextUp()) end end end
    if sc.often == "step" then P:Slider("Every", 2, 30, 1, sc.step, slide("step"), function(v) return ("%d levels"):format(v) end) end
    if sc.often == "all" or sc.often == "step" then P:Slider("Not before level", 2, C.TOP, 1, sc.minl, slide("minl"), function(v) return v <= 2 and "no minimum" or ("%d"):format(v) end) end
    if sc.often == "mine" then P:Edit("At these levels, like 20, 40, 60", sc.lvls, setting(function(v) sc.lvls = L.LevelText(v) end), 240) end
    if sc.often == "mine" and #C.Levels(sc) == 0 then P:Note("Type at least one level from 2 to " .. C.TOP .. ", or it never opens.", T.WARN)
    else line = P:Note(nextUp(), T.TEXT) end
    P:Check("Tell my guild by itself, at the same levels", sc.guild, o("guild"))
  end
  P:Note("Never opens in a fight. It waits until you are out of it, stand still and have no window open.")
  local m = has("lvnum")
  if m then OWN.lvnum(P, m) end
  local a = has("gained") or has("newfor") or has("chains")
  if a then
    P:Choice("The boxes arrive", { { "side", "From the side" }, { "rise", "From below" }, { "pop", "Grow" }, { "fade", "Fade in" } }, a.o["in"] or "fade", setting(function(v) for _, x in ipairs(s.list) do if x.k ~= "lvnum" then x.o["in"] = v end end end))
  end
  P:Label("Shows", 16, T.DIM); P:Gap(26)
  local l = {}
  for i, k in ipairs({ "gained", "ups", "newfor", "lvdng", "chains", "lvprof" }) do
    local d, on = L.PIECES[k], has(k) ~= nil
    local ok = W.Have(d.req)
    l[i] = { ok and d.n or d.n .. " (requires " .. d.req .. ")", function()
      if on then U.Remove(k) return end
      X.snap()
      local put
      for _, x in ipairs(L.PRESETS[L.PRESETS[s.preset] and s.preset:find("^lv") and s.preset or "lv1"][4]) do if x[1] == k then put = L.Unpack(W.Copy(x)) end end
      if put then s.list[#s.list + 1] = L.Clean({ list = { put } }).list[1] else X.fresh(k) end
      changed()
    end, { on = on and ok, off = not ok, size = 15, icon = on and "check" or "box0" } }
  end
  P:Buttons(l, 1, 32)
end
function SCENE.night(P, s, o, sc)
  P:Check("Open when I log out", sc.on, o("on"))
  P:Note("It shows during the 20 seconds of logging out. In a city or an inn the game logs you out at once: then there is nothing to show it in. Moving stops the logout, as always.")
end
function SCENE.photo(P) P:Note("Open it with the scene button or /welcome photo. Everybody in your group who is near stands in it.") end
function SCENE.brk(P, s, o, sc)
  local b = W.db.button
  local function re(fn) return function(v) fn(v); C.Button(); C.Keys(); X.draw() end end
  P:Check("Hide names, gold and mail (for a stream)", sc.hide, o("hide"))
  P:Check("Set me to away with a message", sc.away, o("away"))
  if sc.away then P:Edit("The message", sc.awayT ~= "" and sc.awayT or "Back in a moment", o("awayT", false), 100) end
  P:Note("Start it with the button below, or type /welcome break 10.")
  P:Head("The scene button")
  P:Check("Show the scene button while I play", b.on, re(function(v) b.on = v end))
  P:Note("Turn it off and it is gone. Its keys and /welcome break still work. Drag it where you want it while you play.")
  if W.Bars() then P:Note("It can sit in a data bar too. In EllesmereUI's Data Bars, add a Broker Plugin block and pick Welcome Mat Scenes.") end
  P:Choice("What it looks like", { { "both", "Icon and word" }, { "icon", "Only an icon" }, { "hover", "Under the mouse" } }, b.look, re(function(v) b.look = v end))
  P:Choice("One press goes to", { { false, "The list" }, { true, "My first scene" } }, b.first, re(function(v) b.first = v end))
  P:Check("Ask how long a break takes: 5, 10, 15 or 30 minutes", b.ask, re(function(v) b.ask = v end))
  P:Label("In its list, in this order", 16, T.DIM); P:Gap(26)
  for i, e in ipairs(b.list) do
    local n = C.Name(e.k) or "?"
    P:Row(n .. (e.key and "   " .. C.KeyName(e.key) or ""), function() U.btnSel = U.btnSel ~= i and i or nil; U.keyFor = nil; X.draw() end, re(function() table.remove(b.list, i); U.btnSel, U.keyFor = nil, nil end), U.btnSel == i)
    if U.btnSel == i then
      P:Buttons({ { "Up", re(function() if i > 1 then b.list[i], b.list[i - 1] = b.list[i - 1], b.list[i]; U.btnSel = i - 1 end end), { off = i == 1, size = 16 } },
        { "Down", re(function() if i < #b.list then b.list[i], b.list[i + 1] = b.list[i + 1], b.list[i]; U.btnSel = i + 1 end end), { off = i == #b.list, size = 16 } },
        { U.keyFor == e and "Press a key" or e.key and "Change key" or "Set a key", function() U.keyFor, U.keySaid = U.keyFor ~= e and e or nil, nil; X.draw() end, { on = U.keyFor == e, size = 16 } },
        { "No key", re(function() e.key, U.keyFor = nil, nil end), { off = not e.key, size = 16 } } }, 4, 32)
      if U.keyFor == e then P:Note("Press the key you want, with Ctrl, Alt or Shift if you like. Escape = never mind.", T.TEXT) elseif U.keySaid then P:Note(U.keySaid, T.WARN) end
    end
  end
  if #b.list < 12 then
    P:Choice("Add one", { { 1, "A scene" }, { 2, "Ready-made" }, { 3, "Saved" } }, U.addFrom, function(v) U.addFrom = U.addFrom ~= v and v or nil; X.draw() end)
    local l = {}
    if U.addFrom == 1 then l = { "brk", "photo", "login", "afk" } elseif U.addFrom == 2 then for _, id in ipairs(L.PRESET_ORDER) do if id ~= "empty" then l[#l + 1] = "p_" .. id end end
    elseif U.addFrom == 3 then for _, e in ipairs(W.db.saved) do if e.which ~= "play" and #l < 40 then l[#l + 1] = "s" .. e.id end end end
    local bt = {}
    for _, k in ipairs(l) do
      local there; for _, e in ipairs(b.list) do there = there or e.k == k end
      if not there then bt[#bt + 1] = { (C.Name(k)), re(function() b.list[#b.list + 1] = { k = k }; U.addFrom = nil end), { size = 15, icon = "plus" } } end
    end
    if U.addFrom and #bt == 0 then P:Note(U.addFrom == 3 and "You have no saved screen yet: save one in the tab Saved." or "They are all in the list.") else P:Buttons(bt, 2, 32) end
  end
end
-- the key for an entry of the list; one the game uses is never taken away
function Q.SetKey(key)
  local e = U.keyFor
  if key == "ESCAPE" then U.keyFor = nil; X.draw() return end
  local k = (IsAltKeyDown and IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown and IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown and IsShiftKeyDown() and "SHIFT-" or "") .. key
  local act = GetBindingAction and W.Plain(GetBindingAction(k))
  U.keyFor = nil
  if type(act) == "string" and act ~= "" then
    local n = GetBindingName and W.Plain(GetBindingName(act)) or act
    U.keySaid = C.KeyName(k) .. " is taken by the game (" .. tostring(n) .. "). Pick another one."
  else
    for _, o in ipairs(W.db.button.list) do if o.key == k then o.key = nil end end
    e.key, U.keySaid = k, nil
    C.Keys()
  end
  X.draw()
end

-- ------------------------------------------------------------------ pages, styles
function Q.Pages(P, s, o)
  P:Head("Pages")
  P:Slider("How many", 1, 5, 1, s.pages, setting(function(v)
    s.pages = v
    for _, m in ipairs(s.list) do if m.pg and m.pg > v then m.pg = v > 1 and v or nil end end
    local st = X.parts(); st.page = math.min(st.page, v)
  end), tostring)
  if s.pages < 2 then P:Note("More than fits on one screen? Add a page: dots at the bottom go from one to the next.") return end
  P:Slider("They turn by themselves after", 0, 120, 5, s.sc.turn, o("turn", false), function(v) return v == 0 and "never" or v .. " s" end)
  P:Note("Press a dot at the bottom of the screen to work on that page. New pieces go on the page you see; each piece can be moved to another one, or be on every page (tab Piece).")
end
function Q.Piece(P, m)
  local n = q().pages or 1
  if n > 1 then
    local l = {}
    for i = 1, n do l[i] = { i, "Page " .. i } end
    l[#l + 1] = { 0, "Every page" }
    P:Choice("Is on", l, m.pg or 1, setting(function(v) m.pg = v ~= 1 and v or nil; if v > 0 then local st = X.parts(); st.page = v end end), 3)
  end
  P:Check("Locked in place", m.lk, setting(function(v) m.lk = v or nil end))
  if m.grp then P:Buttons({ { "Take it out of its group", setting(function() m.grp = nil; U.multi = nil end), { size = 16 } } }) end
end
function Q.Styles(P, s, o)
  local sc = s.sc
  P:Choice("Style of every piece", { { "none", "Plain" }, { "glass", "Glass" }, { "text", "Only text" }, { "class", "My class" }, { "zone", "Like the zone" } }, sc.tint, setting(function(v)
    sc.tint = v
    if v == "class" or v == "zone" then sc.accBy = v elseif sc.accBy ~= "own" then sc.accBy = "own" end
  end), 3)
  P:Choice("Accent colour follows", { { "own", "My own" }, { "class", "My class" }, { "zone", "The zone" } }, sc.accBy, o("accBy"))
  P:Check("Darker after sunset", sc.dusk, o("dusk"))
end

-- ------------------------------------------------------------------ which saved screen when
local function fits(r)
  if r == "inst" then local ok, i = pcall(IsInInstance); return ok and W.Plain(i) and true or false end
  if r == "group" then local ok, g = pcall(IsInGroup); return ok and W.Plain(g) and true or false end
  if r == "day" then return W.Char().day ~= date("%Y%m%d") end
  if r == "late" then local h = tonumber(date("%H")); return h >= 22 or h < 5 end
  if r == "rest" then local ok, g = pcall(IsResting); return ok and W.Plain(g) and true or false end
end
function W.Rule(which)
  for _, r in ipairs((W.Look().rules or {})[which] or {}) do
    if not r.off and fits(r.r) then local e = L.SavedBy(r.id); if e and e.which ~= "play" then return e.q end end
  end
end
function Q.Rules(P)
  P:Head("Another one at times")
  P:Note("A saved screen can take over in some places or at some times. The first one here that fits is used; else it's the one you are working on.")
  local saved = {}
  for _, e in ipairs(W.db.saved) do if e.which ~= "play" and not e.auto then saved[#saved + 1] = e end end
  if #saved == 0 then P:Note("Save a screen first, in the tab Saved.", T.WARN) return end
  for _, w in ipairs(look().same and { "login", "afk" } or { U.which }) do
    local l = look().rules[w]
    if look().same then P:Label(w == "login" and "At login" or "When away", 18, T.TEXT, 0, nil, true); P:Gap(28) end
    for i, r in ipairs(l) do
      local e = L.SavedBy(r.id)
      P:Row(L.Rule(r.r)[2] .. ": " .. (e and L.SavedName(e) or "deleted"), function() U.ruleSel = U.ruleSel ~= r and r or nil; X.draw() end, setting(function() table.remove(l, i); U.ruleSel = nil end), U.ruleSel == r)
      if U.ruleSel == r then
        P:Buttons({ { "Up", setting(function() if i > 1 then l[i], l[i - 1] = l[i - 1], l[i] end end), { off = i == 1, size = 16 } }, { "Down", setting(function() if i < #l then l[i], l[i + 1] = l[i + 1], l[i] end end), { off = i == #l, size = 16 } },
          { r.off and "Turn on" or "Turn off", setting(function() r.off = not r.off or nil end), { size = 16 } } }, 3, 32)
      elseif r.off then P:Note("Turned off") end
    end
    if U.ruleFor == w then
      local ch = {}
      for _, r in ipairs(L.RULES) do if not r[3] or r[3] == w then ch[#ch + 1] = { r[1], r[2] } end end
      P:Choice("When", ch, U.ruleWhen, function(v) U.ruleWhen = v; X.draw() end, 1)
      local b = {}
      for _, e in ipairs(saved) do b[#b + 1] = { L.SavedName(e), setting(function() l[#l + 1] = { r = U.ruleWhen, id = e.id }; U.ruleFor, U.ruleWhen = nil, nil end), { size = 15, off = not U.ruleWhen } } end
      P:Label("Use this one", 16, T.DIM); P:Gap(26); P:Buttons(b, 2, 32)
      P:Buttons({ { "Never mind", function() U.ruleFor, U.ruleWhen = nil, nil; X.draw() end, { size = 16 } } })
    elseif #l < 12 then P:Buttons({ { "Add one", function() U.ruleFor = w; X.draw() end, { icon = "plus", size = 16 } } }) end
  end
end

-- ------------------------------------------------------------------ camera shots: a strip at the bottom, the picked one's settings in the panel
local FILMS = {
  { "Slow and calm", { { a = 180, d = "near", m = "still", t = 8 }, { a = 180, d = "mid", m = "l", t = 12 }, { a = 20, d = "far", m = "out", t = 10 }, { a = 0, d = "near", m = "still", t = 8 } } },
  { "All round me", { { a = 180, d = "mid", m = "r", t = 15 }, { a = 90, d = "near", m = "r", t = 12 }, { a = -90, d = "mid", m = "r", t = 15 } } },
  { "Quick cuts", { { a = 180, d = "near", m = "l", t = 4, cut = true }, { a = 60, d = "mid", m = "in", t = 4, cut = true }, { a = -120, d = "far", m = "r", t = 5, cut = true }, { a = 0, d = "near", m = "still", t = 4, cut = true } } },
}
local function name(s)
  local a, n = math.abs(s.a), nil
  if s.d == "far" then n = "Far away" else n = (s.d == "near" and "Close, " or "") .. (a >= 135 and "from the front" or a >= 45 and "from the side" or "over my shoulder") end
  return n:sub(1, 1):upper() .. n:sub(2)
end
local MOVE = { still = "still", l = "round to the left", r = "round to the right", ["in"] = "slowly closer", out = "slowly out" }
function Q.Shots(P, sc)
  local i = W.Clamp(U.shot or 1, 1, math.max(1, #sc.shots)); U.shot = i
  if #sc.shots == 0 then
    P:Note("Like a little film: put shots in a row, and the camera plays them over and over. Start from one of these:")
  else P:Note("Press a shot in the strip at the bottom to change it. The camera is yours again the moment you walk.") end
  local l = {}
  for n, f in ipairs(FILMS) do l[n] = { f[1], setting(function() sc.shots = L.CleanScreen({ shots = W.Copy(f[2]) }).shots; U.shot = 1 end), { size = 16 } } end
  P:Buttons(l, 3, 34)
  local s = sc.shots[i]
  if not s then return end
  local function p(k, two) return setting(function(v) s[k] = v end, two) end
  P:Head(i .. ". " .. name(s))
  P:Choice("From", { { 180, "The front" }, { 90, "One side" }, { -90, "The other" }, { 0, "Behind me" } }, s.a, p("a"))
  P:Slider("Or exactly", -180, 180, 5, s.a, p("a", false), function(v) return v .. "\194\176" end)
  P:Choice("Distance", { { "none", "As it is" }, { "near", "Near" }, { "mid", "Middle" }, { "far", "Far" } }, s.d, p("d"))
  P:Choice("While it lasts", { { "still", "Still" }, { "l", "To the left" }, { "r", "To the right" }, { "in", "Closer" }, { "out", "Further" } }, s.m, p("m"), 3)
  P:Slider("Lasts", 2, 60, 1, s.t, p("t", false), sec)
  P:Check("There at once, without a soft turn", s.cut, p("cut"))
  P:Buttons({ { "Earlier", setting(function() if i > 1 then sc.shots[i], sc.shots[i - 1] = sc.shots[i - 1], s; U.shot = i - 1 end end), { off = i == 1, size = 16 } }, { "Later", setting(function() if i < #sc.shots then sc.shots[i], sc.shots[i + 1] = sc.shots[i + 1], s; U.shot = i + 1 end end), { off = i == #sc.shots, size = 16 } },
    { "Take it out", setting(function() table.remove(sc.shots, i) end), { size = 16 } } }, 3, 34)
end
local strip
function Q.Strip()
  local _, root, panel = X.parts()
  local sc = U.which ~= "play" and q().sc
  if not (U.on and sc and U.tab == "live" and sc.cam == "shots" and #sc.shots > 0 and panel:IsShown()) then if strip then strip:Hide(); if strip.play then strip.play = nil; W.Scene.Try(nil) end end return end
  if not strip then
    strip = CreateFrame("Frame", "WelcomeMatShots", root); strip:SetHeight(190); strip:SetFrameLevel(215); strip:EnableMouse(true)
    strip.h = T.Text(strip, 22, "b", true); strip.h:SetPoint("TOPLEFT", 24, -18)
    strip.b = { T.NewButton(strip), T.NewButton(strip) }
    strip.b[1]:SetSize(100, 36); strip.b[1]:SetPoint("TOPRIGHT", -154, -12); strip.b[2]:SetSize(124, 36); strip.b[2]:SetPoint("TOPRIGHT", -22, -12)
    strip.c = {}
    strip.at = strip:CreateTexture(nil, "OVERLAY"); strip.at:SetColorTexture(1, 1, 1, 1); strip.at:SetSize(3, 104)
    strip:SetScript("OnUpdate", function(s)
      local i, part = W.Scene.Shot()
      local c = s.play and i and s.c[i]
      s.at:SetShown(c and true or false)
      if c then s.at:ClearAllPoints(); s.at:SetPoint("TOP", c, "TOPLEFT", c:GetWidth() * part, 5) end
      if s.play and not W.Scene.CameraMoving() then s.play = nil; Q.Strip() end          -- (you walked, or took the camera)
    end)
  end
  strip:ClearAllPoints()
  if U.side == "r" then strip:SetPoint("BOTTOMLEFT"); strip:SetPoint("BOTTOMRIGHT", root, "BOTTOMRIGHT", -X.WIDTH, 0) else strip:SetPoint("BOTTOMRIGHT"); strip:SetPoint("BOTTOMLEFT", root, "BOTTOMLEFT", X.WIDTH, 0) end
  T.Paint(strip, .06, .08, .11, 1, 0)
  local all = 0
  for _, s in ipairs(sc.shots) do all = all + s.t end
  strip.h:SetText("My camera, " .. all .. " seconds")
  T.SetButton(strip.b[1], strip.play and "Stop" or "Play", function() strip.play = not strip.play; W.Scene.Try(strip.play and sc or nil); Q.Strip() end, { main = true })
  T.SetButton(strip.b[2], "Add a shot", setting(function() if #sc.shots < 8 then table.insert(sc.shots, (U.shot or 0) + 1, { a = 0, d = "mid", m = "still", t = 8, cut = false }); U.shot = math.min(#sc.shots, (U.shot or 0) + 1) end end), { off = #sc.shots >= 8 })
  local w = (root:GetWidth() or 1920) - X.WIDTH - 48 - 8 * (#sc.shots - 1)
  local least, x = 100, 24
  local free = math.max(0, w - least * #sc.shots)
  local r, g, b = T.Hex(U.Accent())
  for i, s in ipairs(sc.shots) do
    local c = strip.c[i]
    if not c then
      c = CreateFrame("Button", nil, strip); strip.c[i] = c
      c.a, c.b = T.Text(c, 17, "b", true), T.Text(c, 16, "b"); c.a:SetPoint("TOPLEFT", 10, -10); c.b:SetPoint("BOTTOMLEFT", 10, 10); c.b:SetTextColor(T.Hex(T.DIM))
      c:SetScript("OnClick", function() T.Blur(); U.shot = i; X.draw() end)
    end
    local cw = least + free * s.t / all
    c:SetSize(cw, 94); c:ClearAllPoints(); c:SetPoint("TOPLEFT", x, -66); x = x + cw + 8
    c.a:SetWidth(cw - 16); c.a:SetMaxLines(2); c.a:SetText(i .. ". " .. name(s)); c.b:SetWidth(cw - 16); c.b:SetWordWrap(false); c.b:SetText(s.t .. " s, " .. MOVE[s.m])
    T.Paint(c, .11, .14, .19, 1, 0, true, r, g, b, i == U.shot and 1 or .15)
    c:Show()
  end
  for i = #sc.shots + 1, #strip.c do strip.c[i]:Hide() end
  strip:Show()
end

-- ------------------------------------------------------------------ guide lines, several pieces at once
local function rect(st, p)
  local m, z = p.m, p.m.z
  local w, h = p:GetWidth() * z, p:GetHeight() * z
  local rw, rh = st.root:GetWidth() or 1920, 1080
  local a, b = m.at:sub(1, 1), m.at:sub(2)
  return b == "l" and m.x or b == "r" and rw - m.x - w or rw / 2 + m.x - w / 2, a == "t" and m.y or rh - m.y - h, w, h
end
Q.Rect = rect
local function shift(m, dx, dy) m.x = m.x + (m.at:sub(2) == "r" and -dx or dx); m.y = m.y + (m.at:sub(1, 1) == "b" and -dy or dy) end
local guide = {}
function Q.NoLines() for _, l in pairs(guide) do l:Hide() end end
local function line(k, x, y, w, h)
  local _, root = X.parts()
  local f = guide[k]
  if not f then f = CreateFrame("Frame", nil, root); f:SetFrameLevel(205); f.t = f:CreateTexture(nil, "OVERLAY"); f.t:SetAllPoints(); f.t:SetColorTexture(1, .37, .75, 1); guide[k] = f end
  f:ClearAllPoints(); f:SetPoint("TOPLEFT", root, "TOPLEFT", x, -y); f:SetSize(w, h); f:Show()
end
-- how far to go for one of the edges (or the middle) to lie on one of the others'
local function near(a, b) local best, at; for _, v in ipairs(a) do for _, t in ipairs(b) do local d = t - v; if math.abs(d) <= 9 and (not best or math.abs(d) < math.abs(best)) then best, at = d, t end end end return best, at end
function Q.Grabbed(g, st)
  if U.multi and U.multi[g.p.m.k] then
    g.many = {}
    for k in pairs(U.multi) do local p = st.pieces[k]; if p and k ~= g.p.m.k and p:IsShown() and not p.m.lk then X.settle(p); g.many[#g.many + 1] = { p = p, x = p.m.x, y = p.m.y } end end
  end
  g.sx, g.sy = rect(st, g.p)
end
function Q.Dragged(g, st, free)
  Q.NoLines()
  if not g.sx then g.sx, g.sy = rect(st, g.p) end
  local x, y, w, h = rect(st, g.p)
  local rw = st.root:GetWidth() or 1920
  if not free and U.which ~= "play" then
    local xs, ys, skip = { rw / 2 }, { 540 }, { [g.p.m.k] = true }
    for _, e in ipairs(g.many or {}) do skip[e.p.m.k] = true end
    for k, p in pairs(st.pieces) do
      if p.m and p:IsShown() and not skip[k] and not (p.def and (p.def.only and p.def.own)) then
        local a, b, c, d = rect(st, p)
        xs[#xs + 1], xs[#xs + 2], xs[#xs + 3] = a, a + c, a + c / 2
        ys[#ys + 1], ys[#ys + 2], ys[#ys + 3] = b, b + d, b + d / 2
      end
    end
    local dx, ax = near({ x, x + w, x + w / 2 }, xs)
    local dy, ay = near({ y, y + h, y + h / 2 }, ys)
    if dx or dy then
      shift(g.p.m, math.floor((dx or 0) + .5), math.floor((dy or 0) + .5)); X.limit(g.p.m); st:One(g.p, g.p.m)
      if ax then line("x", ax - 1, 0, 2, 1080) end
      if ay then line("y", 0, ay - 1, rw, 2) end
      x, y = rect(st, g.p)
    end
  end
  for _, e in ipairs(g.many or {}) do e.p.m.x, e.p.m.y = e.x, e.y; shift(e.p.m, x - g.sx, y - g.sy); X.limit(e.p.m); st:One(e.p, e.p.m) end
  if g.many and #g.many > 0 then Q.Frames() end
end
-- which are picked: a group goes together
function Q.Picked(k)
  U.multi, U.keyFor = nil, nil
  local m = k and has(k)
  if not m then return end
  local st = X.parts()
  if (q().pages or 1) > 1 and m.pg ~= 0 and (m.pg or 1) ~= st.page then st:Turn(m.pg or 1) end
  if m.grp then
    local t, n = {}, 0
    for _, x in ipairs(q().list) do if x.grp == m.grp then t[x.k] = true; n = n + 1 end end
    if n > 1 then U.multi = t end
  end
end
function Q.Add(k)          -- (Shift and press: one more, or one less)
  local t = U.multi or (U.sel and { [U.sel] = true }) or {}
  if t[k] and next(t, next(t)) then t[k] = nil else t[k] = true end
  U.multi, U.tab = t, "piece"
  U.sel = t[k] and k or next(t)
  if not next(t, next(t)) then U.multi = nil end
  U.Frame(); X.draw(true)
end
local fr = {}
function Q.Frames()
  local st, root = X.parts()
  local n = 0
  if U.multi and U.on and not S.Showing() then
    local r, g, b = T.Hex(U.Accent())
    for k in pairs(U.multi) do
      local p = st.pieces[k]
      if p and p:IsShown() then
        n = n + 1
        local f = fr[n]
        if not f then f = CreateFrame("Frame", nil, root); f:SetFrameLevel(199); fr[n] = f end
        f:ClearAllPoints(); f:SetPoint("TOPLEFT", p, "TOPLEFT", -4, 4); f:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", 4, -4)
        T.Paint(f, r, g, b, .1, 0, true, r, g, b, k == U.sel and 1 or .7); f:Show()
      end
    end
  end
  for i = n + 1, #fr do fr[i]:Hide() end
end
local function picked()          -- in the order of the screen: from left to right, or from top to bottom
  local st = X.parts()
  local l, a, b, c, d = {}, 1e9, -1e9, 1e9, -1e9
  for _, m in ipairs(q().list) do
    local p = U.multi and U.multi[m.k] and st.pieces[m.k]
    if p and p:IsShown() then local x, y, w, h = rect(st, p); l[#l + 1] = { m = m, x = x, y = y, w = w, h = h }; a, b, c, d = math.min(a, x), math.max(b, x + w), math.min(c, y), math.max(d, y + h) end
  end
  local flat = b - a >= d - c
  table.sort(l, function(p, r) if flat then return p.x < r.x end return p.y < r.y end)
  return l, flat, a, b, c, d
end
local function to(e, x, y) if e.m.lk then return end X.lay(e.m, e.m.at, x, y, e.w, e.h) end
function Q.Many(P)
  local l, flat, a, b, c, d = picked()
  local grp, locked = l[1] and l[1].m.grp, true
  for _, e in ipairs(l) do if e.m.grp ~= grp then grp = nil end locked = locked and e.m.lk end
  local function act(fn) return function() X.snap(); fn(); changed() end end
  P:Head(#l .. " pieces picked")
  P:Note("Drag one and they all move; the arrow keys and Delete work on all of them too. Shift and press adds one or takes it out.")
  P:Buttons({
    { "Same space between", act(function()
      local sum = 0; for _, e in ipairs(l) do sum = sum + (flat and e.w or e.h) end
      local gap = ((flat and b - a or d - c) - sum) / math.max(1, #l - 1)
      local at = flat and a or c
      for _, e in ipairs(l) do if flat then to(e, at, e.y); at = at + e.w + gap else to(e, e.x, at); at = at + e.h + gap end end
    end), { off = #l < 3 } },
    { "In one row", act(function() table.sort(l, function(p, r) return p.x < r.x end); local sum = -12; for _, e in ipairs(l) do sum = sum + e.w + 12 end local x = math.max(0, math.min(a, (select(2, X.parts()):GetWidth() or 1920) - sum)); for _, e in ipairs(l) do to(e, x, l[1].y); x = x + e.w + 12 end end) },
    { "Under each other", act(function() table.sort(l, function(p, r) return p.y < r.y end); local sum = -12; for _, e in ipairs(l) do sum = sum + e.h + 12 end local y = math.max(0, math.min(c, 1080 - sum - 24)); for _, e in ipairs(l) do to(e, l[1].x, y); y = y + e.h + 12 end end) },
    { "Copy the look", act(function()
      local from = has(U.sel)
      for _, e in ipairs(l) do if from and e.m ~= from then e.m.s, e.m.z = from.s, from.z; for _, k in ipairs({ "op", "dark", "rd", "bd", "tc", "fnt" }) do e.m.o[k] = from.o[k] end end end
    end) } }, 2, 36)
  local from = U.sel and L.PIECES[U.sel]
  if from then P:Note("The look comes from " .. from.n .. ", the one with the brighter frame.") end
  P:Head("Together")
  P:Buttons({
    { grp and "Not one group any more" or "Keep as one group", act(function()
      if grp then for _, e in ipairs(l) do e.m.grp = nil end return end
      local used = {}; for _, m in ipairs(q().list) do if m.grp and not U.multi[m.k] then used[m.grp] = true end end
      for i = 1, 9 do if not used[i] then for _, e in ipairs(l) do e.m.grp = i end break end end
    end), { on = grp ~= nil } },
    { locked and "Unlock them" or "Lock in place", act(function() for _, e in ipairs(l) do e.m.lk = not locked or nil end end), { on = locked } },
    { "Take them off", act(function() local s = q().list; for i = #s, 1, -1 do if U.multi[s[i].k] then table.remove(s, i) end end U.multi, U.sel, U.tab = nil, nil, "pieces" end) } }, 2, 36)
  P:Note("Pieces in a group arrive on the screen together.")
end
function Q.Key(key)
  local st = X.parts()
  if key == "DELETE" then X.snap(); local s = q().list; for i = #s, 1, -1 do if U.multi[s[i].k] then table.remove(s, i) end end U.multi, U.sel, U.tab = nil, nil, "pieces"; changed() return true end
  local d = ({ LEFT = { -1, 0 }, RIGHT = { 1, 0 }, UP = { 0, -1 }, DOWN = { 0, 1 } })[key]
  if not d then return false end
  U.Snap()
  local n = IsShiftKeyDown and IsShiftKeyDown() and 8 or 1
  for k in pairs(U.multi) do local p = st.pieces[k]; if p and p.m and not p.m.lk then shift(p.m, d[1] * n, d[2] * n); X.limit(p.m) end end
  changed(false)
  return true
end
-- a box drawn with the mouse, from an empty place: all it touches are picked
local box
function Q.Box()
  if U.which == "play" or U.asking then return end
  local _, root = X.parts()
  if not box then
    box = CreateFrame("Frame", "WelcomeMatBox", root); box:SetFrameLevel(204)
    box:SetScript("OnUpdate", function(f)
      local st = X.parts()
      local x, y = X.cursor(); y = 1080 - y
      local a, b, c, d = math.min(x, f.x), math.min(y, f.y), math.abs(x - f.x), math.abs(y - f.y)
      f:ClearAllPoints(); f:SetPoint("TOPLEFT", st.root, "TOPLEFT", a, -b); f:SetSize(math.max(1, c), math.max(1, d)); f:SetAlpha(c + d > 10 and 1 or 0)
      if U.on and not S.Showing() and (not IsMouseButtonDown or IsMouseButtonDown("LeftButton")) then return end
      f:Hide()
      if c + d <= 10 or not U.on then return end
      local t, n = {}, 0
      for k, p in pairs(st.pieces) do
        if p.m and p:IsShown() then local px, py, pw, ph = rect(st, p); if px < a + c and px + pw > a and py < b + d and py + ph > b then t[k] = true; n = n + 1 end end
      end
      if n == 1 then U.Pick(next(t)) elseif n > 1 then U.multi, U.sel, U.tab = t, next(t), "piece"; U.Frame(); X.draw(true) end
    end)
  end
  local r, g, b = T.Hex(U.Accent())
  T.Paint(box, r, g, b, .12, 0, true, r, g, b, .9)
  box.x, box.y = X.cursor(); box.y = 1080 - box.y
  box:SetAlpha(0); box:Show()
end
function Q.Hide()
  Q.NoLines()
  for _, f in ipairs(fr) do f:Hide() end
  if box then box:Hide() end
  if strip then strip.play = nil; strip:Hide() end
end
