-- Every piece there is, the options it can have, the ready-made screens, and checking a layout (yours after an update, or
-- somebody else's): only known things, in sane sizes, ever get into the saved data.
local W = WelcomeMat
local L = {}
W.Layouts = L

-- n name, ic icon, req the addon it needs, rows how many lines it can have (0 none), full = can be shown in full
L.PIECES = {
  name = { n = "Character", ic = "user" },
  clock = { n = "Clock", ic = "clock" },
  away = { n = "Time away", ic = "clock" },
  next = { n = "Next quest", ic = "quest", title = true, sub = true, btns = true, rows = 6 },
  todo = { n = "To-do list", ic = "list", title = true, rows = 12 },
  gear = { n = "Durability", ic = "gear", title = true, btns = true, rows = 6 },
  mail = { n = "Mail", ic = "mail", title = true, sub = true, btns = true, rows = 6 },
  bags = { n = "Bags", ic = "bag", title = true, btns = true, bar = true, rows = 2 },
  gold = { n = "Gold", ic = "coin", title = true, rows = 8 },
  guild = { n = "Guild", ic = "guild", title = true, rows = 8 },
  chat = { n = "Whispers", ic = "chat", title = true, btns = true, rows = 6 },
  raid = { n = "Raid", ic = "raid", title = true, sub = true, btns = true },
  auc = { n = "Auctions", ic = "tag", title = true, rows = 8 },
  cd = { n = "Cooldowns", ic = "flask", title = true, rows = 8 },
  orders = { n = "Work orders", ic = "box", title = true, btns = true, rows = 6, req = "AltOrders" },
  lock = { n = "Raid resets", ic = "lock", title = true, rows = 8 },
  rep = { n = "Reputation", ic = "star", title = true, sub = true, bar = true },
  missed = { n = "What you missed", ic = "list", title = true, rows = 8 },
  mark = { n = "Watermark", ic = "image", mark = true },
  model = { n = "Character model", ic = "user", model = true },
  music = { n = "Music player", ic = "music", title = true, music = true },
  session = { n = "Last session", ic = "bars", title = true, rows = 4 },
  friends = { n = "Friends", ic = "heart", title = true, rows = 8 },
  zone = { n = "Zone", ic = "map", sub = true },
  note = { n = "Your own note", ic = "note", title = true },
  route = { n = "Questicus route", ic = "quest", title = true, bar = true, rows = 6, req = "Questicus" },
  arrow = { n = "EverArrow target", ic = "arrow", title = true, sub = true, btns = true, req = "EverArrow" },
}
L.ORDER = { "name", "clock", "away", "next", "todo", "gear", "mail", "bags", "gold", "guild", "chat", "raid", "auc", "cd", "lock", "rep",
  "missed", "mark", "model", "music", "session", "friends", "zone", "note", "orders", "route", "arrow" }
-- scenes of their own beside login and AFK: Scenes.lua fills it with { id, n = name, pre = its ready-made screens, ... }
L.SCENES = {}
function L.Scene(id) for _, s in ipairs(L.SCENES) do if s.id == id then return s end end end
function L.Full(k) local p = L.PIECES[k]; return p.draw or p.rows or p.bar or p.music or p.btns and true or false end

-- a piece's options, as they are when nothing was changed
L.OPT = { w = 420, op = 100, rd = 0, bd = false, tc = "", fnt = "b", ["in"] = "fade", sp = .6, dl = 0, idle = "none", vis = "always", tap = "open" }
-- a screen's
L.SCREEN = { on = true, cam = "still", camSp = 4, camDir = "l", camAng = "back", camDist = "none", back = "y", pose = "none", ui = true,
  src = "zone", track = 0, file = "", vol = 45, auto = true, fadeIn = 3, order = "turn", mins = 4, exit = "key", miss = "grey", wh = "l", fadeS = 25,
  turn = 0, tint = "none", accBy = "own", dusk = false, hide = false, away = false, awayT = "", minf = 45, big = false, often = "all", step = 10, minl = 2, lvls = "", guild = false, shots = {} }

L.EMOTES = { "Idle", "Wave", "Dance", "Cheer", "Flex", "Roar", "Bow", "Laugh", "Talk", "Point", "Clap", "Kneel", "Beg", "Cry", "Kiss", "Shout", "Sit", "Sleep" }
L.ANIM = { Idle = 0, Wave = 67, Dance = 69, Cheer = 68, Flex = 82, Roar = 74, Bow = 66, Laugh = 70, Talk = 60, Point = 84, Clap = 80,
  Kneel = 115, Beg = 79, Cry = 77, Kiss = 76, Shout = 81, Sit = 97, Sleep = 100 }

local ONE = {              -- options with a fixed choice
  ["in"] = { "none", "fade", "side", "rise", "pop" }, idle = { "none", "float", "pulse", "dim" }, vis = { "always", "warn" }, fnt = { "b", "m", "g" },
  tap = { "open", "none" }, light = { "none", "warm", "cold", "night" }, nm = { "full", "first", "hi" }, tz = { "l", "r" }, src = { "g", "q" },
  who = { "a", "o", "b", "r" }, win = { "g", "m" }, rs = { "d", "l", "n" }, turn = { "n", "s", "m" }, layer = { "b", "t" }, shape = { "1", "2", "4", "h" },
  post = { "n", "g", "r" },
}
local NUM = { w = { 300, 640 }, op = { 5, 100 }, dark = { 0, 100 }, rd = { 0, 28 }, sp = { .2, 2.5 }, dl = { 0, 3 }, every = { 2, 30 }, face = { -180, 180 },
  warn = { 1, 95 }, mw = { 60, 900 }, rot = { -45, 45 }, max = { 1, 12 }, dist = { 50, 200 } }
local BOOL = { bd = 1, h24 = 1, sec = 1, ampm = 1, date = 1, all = 1, xy = 1, rest = 1, rand = 1, helm = 1, cloak = 1, weap = 1, cap = 1, mono = 1, hc = 1, hr = 1, hb = 1 }
L.ONE, L.NUM, L.BOOL = ONE, NUM, BOOL
local TEXT = {           -- (letters; one can take four bytes)
  note = 400, items = 600, q1 = 120, q2 = 120, cap2 = 60, rname = 40, rtime = 5, days = 7 }
-- your own words: left out of a shared code unless you say so
L.TEXT = TEXT
L.PRIVATE = { "note", "items", "q1", "q2", "cap2", "rname", "rtime", "days" }
local HEX = "^#%x%x%x%x%x%x$"
local function num(v, a, b, d) if type(v) == "number" and v == v and v > -1e9 and v < 1e9 then return W.Clamp(v, a, b) end return d end
local function cut(s, n)      -- never in the middle of a letter
  if #s <= n then return s end
  while n > 0 and (s:byte(n + 1) or 0) >= 128 and (s:byte(n + 1) or 0) < 192 do n = n - 1 end
  return s:sub(1, n)
end
function L.CleanOptions(o)
  local c = {}
  for k, v in pairs(type(o) == "table" and o or {}) do
    if ONE[k] then if W.Has(ONE[k], v) then c[k] = v end
    elseif NUM[k] then c[k] = num(v, NUM[k][1], NUM[k][2], nil)
    elseif BOOL[k] then if type(v) == "boolean" then c[k] = v end
    elseif TEXT[k] then if type(v) == "string" then c[k] = cut(v:gsub("[%z\1-\9\11-\31]", ""), TEXT[k] * 4) end
    elseif k == "tc" then if type(v) == "string" and (v:find(HEX)) then c.tc = v end
    elseif k == "em" then
      if type(v) == "table" then c.em = {}; for _, x in ipairs(v) do if L.ANIM[x] and not W.Has(c.em, x) then c.em[#c.em + 1] = x end end if #c.em == 0 then c.em = nil end end
    elseif k == "hide" then
      if type(v) == "table" then c.hide = {}; for i, x in ipairs(v) do if i <= 20 and type(x) == "string" and #x < 8 then c.hide[#c.hide + 1] = x end end end
    end
  end
  return c
end
local SONE = { often = { "all", "step", "max", "mine" }, tint = { "none", "glass", "text", "class", "zone" }, accBy = { "own", "class", "zone" }, cam = { "still", "orbit", "sway", "zoom", "shots" }, camDir = { "l", "r" }, camAng = { "back", "side", "front" }, camDist = { "none", "near", "mid", "far" }, back = { "y", "n" },
  pose = { "none", "sit", "sleep", "dance", "kneel", "cheer" }, src = { "off", "zone", "mine", "file" }, order = { "one", "turn", "mix" }, exit = { "key", "move", "btn" }, miss = { "grey", "hide" }, wh = { "l", "d", "r" } }
local SNUM = { camSp = { 1, 10 }, vol = { 0, 100 }, fadeIn = { 0, 10 }, fadeS = { 8, 120 }, mins = { 1, 20 }, turn = { 0, 120 }, minf = { 0, 300 }, step = { 2, 30 }, minl = { 2, 60 } }
-- the camera's shots: { angle in degrees round you, distance, what it does, seconds, cut = without a turn between }
local function cleanShots(v)
  local o = {}
  for i, s in ipairs(type(v) == "table" and v or {}) do
    if type(s) == "table" and #o < 8 then
      o[#o + 1] = { a = math.floor(num(s.a, -180, 180, 0)), d = W.Has({ "none", "near", "mid", "far" }, s.d) and s.d or "none", m = W.Has({ "still", "l", "r", "in", "out" }, s.m) and s.m or "still", t = num(s.t, 2, 60, 8), cut = s.cut == true }
    end
  end
  return o
end
-- a file name in one of the addon's own folders: never a path
function L.File(s) s = type(s) == "string" and s:gsub("[^%w%s%-_%.%(%)%+&',!\128-\255]", ""):gsub("^%s+", ""):gsub("%s+$", "") or ""; return cut(s, 80) end
function L.LevelText(s) return (s:sub(1, 1000):gsub("[^%d, ]+", " "):sub(1, 240)) end
-- when the level up screen opens is yours and not the design's: no ready-made one, saved one or code changes it
L.WHEN = { "on", "big", "often", "step", "minl", "lvls", "guild" }
function L.KeepWhen(new, old) for _, k in ipairs(L.WHEN) do new.sc[k] = old.sc[k] end return new end
function L.CleanScreen(s)
  local c = {}
  for k, d in pairs(L.SCREEN) do
    local v = type(s) == "table" and s[k] or nil
    if type(s) == "table" and s[k] == false then v = false end
    if SONE[k] then c[k] = W.Has(SONE[k], v) and v or d
    elseif SNUM[k] then c[k] = num(v, SNUM[k][1], SNUM[k][2], d)
    elseif k == "shots" then c[k] = cleanShots(v)
    elseif k == "awayT" then c[k] = cut(type(v) == "string" and v:gsub("[%z\1-\31|]", "") or "", 100)
    elseif k == "lvls" then c[k] = type(v) == "string" and L.LevelText(v) or ""
    elseif k == "track" then c[k] = math.floor(num(v, 0, 2, 0))
    elseif k == "file" then
      -- several files: one on each line
      local l = {}
      for line in (type(v) == "string" and v or ""):gmatch("[^\n]+") do local f = L.File(line); if f ~= "" and #l < 20 then l[#l + 1] = f end end
      c[k] = table.concat(l, "\n")
    else if type(v) == "boolean" then c[k] = v else c[k] = d end end
  end
  -- (until 0.2.1 there was only "big": every 10 levels. It is kept up, for a code that goes to somebody with an older one)
  if type(s) == "table" and s.often == nil and s.big == true then c.often, c.step = "step", 10 end
  c.step, c.minl = math.floor(c.step), math.floor(c.minl)
  c.big = c.often == "step" and c.step == 10
  return c
end
-- a whole screen; nil when there is nothing usable in it
function L.Clean(q)
  if type(q) ~= "table" or type(q.list) ~= "table" then return nil end
  local seen, list = {}, {}
  for _, m in ipairs(q.list) do
    if type(m) == "table" and L.PIECES[m.k or ""] and not seen[m.k] and type(m.at) == "string" and m.at:find("^[tb][lcr]$") then
      seen[m.k] = true
      local d = (m.d == "tile" or m.d == "head" or m.d == "full") and m.d or "tile"
      if L.PIECES[m.k].model or L.PIECES[m.k].mark then d = "full" elseif d == "full" and not L.Full(m.k) then d = "head" end
      list[#list + 1] = { k = m.k, x = num(m.x, -1400, 2400, 64), y = num(m.y, 0, 1040, 64), at = m.at, d = d, s = m.s == "text" and "text" or "panel", z = num(m.z, .5, 2.2, 1), o = L.CleanOptions(m.o),
        pg = type(m.pg) == "number" and m.pg ~= 1 and math.floor(num(m.pg, 0, 5, 1)) or nil, grp = type(m.grp) == "number" and math.floor(num(m.grp, 1, 9, 1)) or nil, lk = m.lk == true or nil }
      if list[#list].pg == 1 then list[#list].pg = nil end
    end
  end
  return { preset = L.PRESETS[q.preset or ""] and q.preset or "empty", bars = q.bars == true, fade = q.fade == true, acc = type(q.acc) == "string" and q.acc:find(HEX) and q.acc or "#5aa9ff",
    dark = num(q.dark, 0, 1, .78), list = list, sc = L.CleanScreen(q.sc), pages = math.floor(num(q.pages, 1, 5, 1)) }
end
function L.Unpack(a) return { k = a[1], x = a[2], y = a[3], at = a[4], d = a[5], s = a[6], z = a[7], o = a[8], pg = type(a[9]) == "table" and a[9].pg or nil, grp = type(a[9]) == "table" and a[9].grp or nil, lk = type(a[9]) == "table" and a[9].lk or nil } end

-- ------------------------------------------------------------------ ready-made screens
-- { name, cinema bars, fades, { { piece, x, y, corner, show, look, size, options } ... }, screen options }
L.PRESETS = {
  login7 = { "Companion", false, true, { { "name", 64, 56, "tl", "head", "text", 1.25 }, { "next", 64, 214, "tl", "full", "panel", 1, { ["in"] = "side", dl = .2 } },
    { "session", 64, 64, "bl", "tile", "panel", 1, { ["in"] = "rise", dl = .4 } }, { "friends", 252, 64, "bl", "tile", "panel", 1, { ["in"] = "rise", dl = .5 } },
    { "gear", 440, 64, "bl", "tile", "panel", 1, { ["in"] = "rise", dl = .6 } }, { "mail", 628, 64, "bl", "tile", "panel", 1, { ["in"] = "rise", dl = .7 } },
    { "model", 90, 50, "br", "full", "text", 1.4, { sp = 1.2, em = { "Idle", "Wave", "Dance", "Flex" } } } } },
  login4 = { "Briefing", false, true, { { "name", 64, 56, "tl", "head", "text", 1.25 }, { "next", 64, 214, "tl", "full", "panel", 1 }, { "todo", 64, 590, "tl", "full", "panel", 1 },
    { "gear", 64, 64, "br", "tile", "panel", 1 }, { "mail", 252, 64, "br", "tile", "panel", 1 }, { "lock", 440, 64, "br", "tile", "panel", 1 }, { "clock", 64, 48, "tr", "head", "text", 1 } } },
  login5 = { "Four corners", false, true, { { "name", 64, 56, "tl", "head", "text", 1 }, { "guild", 64, 190, "tl", "full", "panel", .85, { max = 3 } }, { "lock", 64, 56, "tr", "full", "panel", 1 },
    { "next", 64, 64, "bl", "full", "panel", 1 }, { "gear", 64, 64, "br", "tile", "panel", 1 }, { "bags", 252, 64, "br", "tile", "panel", 1 }, { "cd", 440, 64, "br", "tile", "panel", 1 } } },
  login6 = { "Dock", false, true, { { "name", 64, 56, "tl", "head", "text", 1.25 }, { "clock", 64, 48, "tr", "head", "text", 1 }, { "next", -658, 64, "bc", "tile", "panel", 1 },
    { "gear", -470, 64, "bc", "tile", "panel", 1 }, { "mail", -282, 64, "bc", "tile", "panel", 1 }, { "bags", -94, 64, "bc", "tile", "panel", 1 }, { "guild", 94, 64, "bc", "tile", "panel", 1 },
    { "auc", 282, 64, "bc", "tile", "panel", 1 }, { "gold", 470, 64, "bc", "tile", "panel", 1 }, { "lock", 658, 64, "bc", "tile", "panel", 1 } } },
  login1 = { "Lower third", false, true, { { "name", 64, 146, "bl", "head", "text", 1.25 }, { "next", 64, 58, "bl", "tile", "text", .9 }, { "guild", 64, 58, "br", "tile", "text", 1 },
    { "bags", 262, 58, "br", "tile", "text", 1 }, { "mail", 440, 58, "br", "tile", "text", 1 }, { "gear", 620, 58, "br", "tile", "text", 1 } } },
  login2 = { "Around you", false, true, { { "name", 0, 200, "tc", "head", "text", 1 }, { "gear", 330, 456, "tc", "tile", "panel", 1 }, { "bags", 330, 598, "tc", "tile", "panel", 1 },
    { "mail", -330, 456, "tc", "tile", "panel", 1 }, { "next", -330, 598, "tc", "tile", "panel", 1 } } },
  login3 = { "Slim strip", false, true, { { "name", -365, 76, "tc", "tile", "panel", .85, { nm = "first" } }, { "gear", -165, 76, "tc", "tile", "panel", .85 }, { "mail", 0, 76, "tc", "tile", "panel", .85 },
    { "bags", 165, 76, "tc", "tile", "panel", .85 }, { "guild", 335, 76, "tc", "tile", "panel", .85 } }, { ui = false, exit = "btn" } },
  afk7 = { "Lounge", false, false, { { "clock", 72, 44, "tr", "head", "text", 1.8 }, { "away", 72, 206, "tr", "head", "text", .85 }, { "music", 64, 56, "br", "full", "panel", 1, { ["in"] = "side" } },
    { "missed", 64, 56, "bl", "tile", "panel", 1, { ["in"] = "rise" } }, { "chat", 252, 56, "bl", "tile", "panel", 1, { ["in"] = "rise", dl = .15 } } },
    { cam = "orbit", pose = "sit", src = "mine", auto = false } },
  afk4 = { "Messages", false, false, { { "clock", 72, 52, "tr", "head", "text", 2 }, { "away", 72, 232, "tr", "head", "text", 1 }, { "chat", 64, 56, "br", "full", "panel", 1 },
    { "mail", 64, 56, "bl", "tile", "panel", 1 }, { "auc", 252, 56, "bl", "tile", "panel", 1 } }, { cam = "orbit", pose = "sit" } },
  afk5 = { "Side column", false, false, { { "clock", 64, 40, "tr", "head", "text", 1.6 }, { "away", 64, 176, "tr", "head", "text", .85 }, { "missed", 64, 236, "tr", "full", "panel", 1 },
    { "chat", 64, 56, "br", "full", "panel", 1, { max = 2 } }, { "name", 64, 56, "bl", "head", "text", 1 } }, { cam = "orbit" } },
  afk6 = { "Raid countdown", false, false, { { "raid", 0, 84, "tc", "head", "text", 1.6 }, { "todo", 64, 56, "bl", "full", "panel", 1 }, { "chat", 64, 56, "br", "full", "panel", 1, { max = 3 } },
    { "clock", 64, 40, "tl", "head", "text", 1 }, { "lock", 64, 56, "tr", "tile", "panel", 1 } } },
  afk1 = { "Just the clock", false, false, { { "clock", 72, 52, "tr", "head", "text", 2 }, { "away", 72, 232, "tr", "head", "text", 1 }, { "mail", 64, 56, "br", "tile", "text", 1 }, { "chat", 244, 56, "br", "tile", "text", 1 } }, { cam = "orbit" } },
  afk2 = { "Cinema bars", true, false, { { "name", 72, 14, "tl", "tile", "text", 1, { nm = "first" } }, { "clock", 72, 14, "tr", "tile", "text", 1 }, { "away", 72, 14, "bl", "tile", "text", 1 },
    { "guild", 72, 14, "br", "tile", "text", 1 }, { "mail", 270, 14, "br", "tile", "text", 1 }, { "chat", 440, 14, "br", "tile", "text", 1 } }, { cam = "orbit" } },
  afk3 = { "What you missed", false, false, { { "missed", 64, 56, "br", "full", "panel", 1 }, { "clock", 64, 56, "bl", "head", "text", 1 } } },
  empty = { "Empty screen", false, false, {} },
}
L.PRESET_ORDER = { "login7", "login4", "login5", "login6", "login1", "login2", "login3", "afk7", "afk4", "afk5", "afk6", "afk1", "afk2", "afk3", "empty" }
function L.Make(id)
  local p = L.PRESETS[id]
  local list = {}
  for i, a in ipairs(p[4]) do list[i] = L.Unpack(W.Copy(a)) end
  return L.Clean({ preset = id, bars = p[2], fade = p[3], list = list, sc = p[5], acc = p[6] })
end

-- ------------------------------------------------------------------ yours
-- when another screen can take over, the first that fits
L.RULES = { { "inst", "In a dungeon or a raid" }, { "group", "In a group" }, { "day", "The first login of the day", "login" }, { "late", "After 22:00" }, { "rest", "In a city or an inn" } }
function L.Rule(id) for _, r in ipairs(L.RULES) do if r[1] == id then return r end end end
-- look = { login, afk, both, play = screens; same; playOn; mark = file name }
function L.Mend(look)
  look.login = L.Clean(look.login) or L.Make("login7")
  look.afk = L.Clean(look.afk) or L.Make("afk7")
  look.both = L.Clean(look.both) or W.Copy(look.login)
  for _, s in ipairs(L.SCENES) do look[s.id] = L.Clean(look[s.id]) or L.Make(s.pre[1]) end
  -- which saved screen is used when: rules.login = { { r = "rest", id = the saved one's number, off } ... }, the first that fits
  local rules = type(look.rules) == "table" and look.rules or {}
  look.rules = {}
  for _, w in ipairs({ "login", "afk" }) do
    look.rules[w] = {}
    for _, r in ipairs(type(rules[w]) == "table" and rules[w] or {}) do
      if type(r) == "table" and type(r.id) == "number" and L.Rule(r.r) and #look.rules[w] < 12 then table.insert(look.rules[w], { r = r.r, id = r.id, off = r.off == true or nil }) end
    end
  end
  local p = L.Clean(look.play)
  local keep = p and p.list[1] and p.list[1].k == "mark" and p.list[1]
  look.play = L.Clean({ list = { keep or { k = "mark", x = 40, y = 40, at = "br", d = "full", s = "text", z = 1, o = { op = 60 } } } })
  look.same, look.playOn = look.same == true, look.playOn == true
  look.mark = L.File(look.mark or "sample.tga")
  return look
end
-- the screens in use: shared by all characters, or this one's own
function W.Look()
  local c = W.Char()
  local look = type(c.look) == "table" and c.look or W.db.look
  if W.mended ~= look then L.Mend(look); W.mended = look end
  return look
end
function W.OwnLook(on)
  local c = W.Char()
  if on and type(c.look) ~= "table" then c.look = W.Copy(W.Look()) elseif not on then c.look = nil end
end
-- ------------------------------------------------------------------ colours that follow your class or the zone, one style for all pieces
local ZONE = {           -- (by the game's map number)
  [1411] = "#ff9a5c", [1412] = "#9fd66b", [1413] = "#ffb964", [1416] = "#a9c6d8", [1417] = "#e0c070", [1418] = "#d99a5c", [1419] = "#ff7a5a", [1420] = "#a9b98a", [1421] = "#8fa8c8", [1422] = "#c9a24a", [1423] = "#c98a5a",
  [1424] = "#8fc27a", [1425] = "#7fc4a0", [1426] = "#a8d4f0", [1427] = "#ff8a4a", [1428] = "#ff7a4a", [1429] = "#a4d86a", [1430] = "#a08ac8", [1431] = "#8a96c8", [1432] = "#8cc8d8", [1433] = "#ff9a6a", [1434] = "#6ccf7a", [1435] = "#8fb06a",
  [1436] = "#ffcf6a", [1437] = "#8fc8a0", [1438] = "#b48aff", [1439] = "#7fa8d8", [1440] = "#a07ad8", [1441] = "#ffa060", [1442] = "#c8a070", [1443] = "#c8b48a", [1444] = "#7fd08a", [1445] = "#8fae7a", [1446] = "#ffd37a", [1447] = "#7ab8d8",
  [1448] = "#9ac24a", [1449] = "#ffb04a", [1450] = "#7fc8b0", [1451] = "#ffc070", [1452] = "#b8e0ff", [1453] = "#8fb8ff", [1454] = "#ff7a5a", [1455] = "#ffb060", [1456] = "#e0b070", [1457] = "#a890ff", [1458] = "#a0d07a" }
-- (a dark colour, like the shaman's blue, made light enough to read on a dark panel)
function L.Light(h)
  local r, g, b = tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16)
  local l = (.3 * r + .59 * g + .11 * b) / 255
  if l >= .55 then return h end
  local k = (.55 - l) / (1 - l)
  local function f(v) return math.floor(v + (255 - v) * k + .5) end
  return ("#%02x%02x%02x"):format(f(r), f(g), f(b))
end
local function classHex()
  local ok, _, file = pcall(UnitClass, "player")
  local c = ok and RAID_CLASS_COLORS and RAID_CLASS_COLORS[W.Plain(file) or ""]
  return c and c.r and ("#%02x%02x%02x"):format(math.floor(c.r * 255 + .5), math.floor(c.g * 255 + .5), math.floor(c.b * 255 + .5)) or "#5aa9ff"
end
local function zoneHex()
  local ok, m = pcall(C_Map and C_Map.GetBestMapForUnit or error, "player")
  return ok and ZONE[W.Plain(m) or 0] or "#5ad1c4"
end
local function rgb(h) return tonumber(h:sub(2, 3), 16) / 255, tonumber(h:sub(4, 5), 16) / 255, tonumber(h:sub(6, 7), 16) / 255 end
function L.Accent(q)
  local by = q.sc and q.sc.accBy
  return by == "class" and L.Light(classHex()) or by == "zone" and zoneHex() or q.acc
end
-- the panels of a screen: colour, how dark, corners, outline
function L.Panel(q)
  local t, dark = q.sc.tint, q.dark
  if q.sc.dusk and W.Facts and W.Facts.Night() then dark = math.min(1, dark + .14) end
  if t == "glass" then return .5, .6, .75, dark * .42, 16, true end
  if t == "class" or t == "zone" then local r, g, b = rgb(t == "class" and classHex() or zoneHex()); return r * .24, g * .24, b * .24, dark, t == "class" and 8 or 0, t == "class" end
  return .031, .047, .067, dark, 0, false
end

function L.Slot(which, same) if same and (which == "login" or which == "afk") then return "both" end return which end
function L.SavedBy(id) for _, e in ipairs(W.db.saved) do if e.id == id then return e end end end
-- "s12" = the saved screen number 12
function W.ScreenOf(which)
  local id = which:match("^s(%d+)$")
  if id then local e = L.SavedBy(tonumber(id)); return e and e.q end
  id = which:match("^p_(%w+)$")                                -- "p_afk1" = that ready-made one
  if id then return L.PRESETS[id] and L.Make(id) end
  local look = W.Look(); return look[L.Slot(which, look.same)]
end

-- ------------------------------------------------------------------ saved screens
-- User 2026-12-26: "There need to be a way to prevent losing my current setup, I accidentally pressed one of the presets and lost my
-- whole setup". Whatever takes the place of a screen you made yourself first puts that screen aside here, in the saved file.
L.SLOTS = { login = "Login screen", afk = "AFK screen", both = "Login and AFK screen", play = "Watermark" }
L.KEPT, L.SAVED = 20, 40         -- at most: kept by themselves (then the oldest goes), saved by you
local function same(a, b)
  if type(a) ~= "table" or type(b) ~= "table" then return a == b end
  for k, v in pairs(a) do if not same(v, b[k]) then return false end end
  for k in pairs(b) do if a[k] == nil then return false end end
  return true
end
-- more than a ready-made one: something would be lost with it. all = also when only its colours are yours
function L.Own(slot, all)
  local look = W.Look()
  local q = look[slot]
  if slot == "play" then return look.mark ~= "sample.tga" or not same(q.list, L.Mend({}).play.list) end
  local a, b = W.Copy(q), L.Make(q.preset)
  -- (without pieces there can still be a camera, songs, a pose; its colours alone are nothing to keep)
  if #q.list == 0 then b.list, all = {}, false end
  a.sc.on, a.sc.wh = b.sc.on, b.sc.wh          -- (whether it opens by itself stays as it is anyway)
  if slot == "level" then L.KeepWhen(a, b) end
  if not all then a.acc, a.dark = b.acc, b.dark end
  return not same(a, b)
end
function L.SavedAs(slot)
  local look = W.Look()
  for _, e in ipairs(W.db.saved) do
    if (e.which == "play") == (slot == "play") and same(slot == "level" and L.KeepWhen(W.Copy(e.q), look[slot]) or e.q, look[slot]) and (slot ~= "play" or e.mark == look.mark) then return e end
  end
end
function L.SavedCount() local n = 0; for _, e in ipairs(W.db.saved) do if not e.auto then n = n + 1 end end return n end
-- one about to be used stays: to the front, before others kept by themselves push out the oldest
function L.Front(e) local l = W.db.saved; local i = W.Has(l, e); if i then table.remove(l, i); table.insert(l, 1, e) end end
-- put aside the screen in a slot; without a name it is one kept by itself -> its entry, nil when there is no room
function L.Save(slot, name)
  local look, l = W.Look(), W.db.saved
  local e = L.SavedAs(slot)
  if e and not name then
    if e.auto then table.remove(l, W.Has(l, e)); table.insert(l, 1, e); e.at = W.Now() end
    return e
  end
  if name and L.SavedCount() >= L.SAVED then return nil end
  if e then table.remove(l, W.Has(l, e)) else W.db.sid = (W.db.sid or 0) + 1; e = { q = W.Copy(look[slot]), id = W.db.sid } end
  e.which, e.at, e.name, e.auto = slot, W.Now(), name, not name
  if slot == "play" then e.mark, e.playOn = look.mark, look.playOn end
  table.insert(l, 1, e)
  local n = 0
  for i = 1, #l do if l[i].auto then n = n + 1 end end
  for i = #l, 1, -1 do if n > L.KEPT and l[i].auto then table.remove(l, i); n = n - 1 end end
  return e
end
-- before something else comes in their place -> true when one was yours
function L.Keep(slots, all)
  local any = false
  for _, s in ipairs(slots) do if L.Own(s, all) then L.Save(s); any = true end end
  return any
end
L.ALL = { "play", "both", "afk", "login" }
function L.SavedName(e) return e.name and W.Safe(e.name) or ((L.SLOTS[e.which] or "Screen") .. ", " .. date("%d %b %H:%M", e.at)) end
W:On("WM_DB", function()
  local ok = {}
  for _, e in ipairs(W.db.saved) do
    local q = type(e) == "table" and L.SLOTS[e.which or ""] and L.Clean(e.q)
    if q then
      ok[#ok + 1] = { q = q, which = e.which, at = tonumber(e.at) or 0, name = type(e.name) == "string" and e.name or nil, auto = type(e.name) ~= "string",
        mark = e.which == "play" and L.File(e.mark or "sample.tga") or nil, playOn = e.which == "play" and e.playOn == true or nil, id = type(e.id) == "number" and e.id or nil }
    end
  end
  W.db.saved = ok
  W.db.sid = type(W.db.sid) == "number" and W.db.sid or 0
  for _, e in ipairs(ok) do if e.id then W.db.sid = math.max(W.db.sid, e.id) end end
  for _, e in ipairs(ok) do if not e.id then W.db.sid = W.db.sid + 1; e.id = W.db.sid end end
end)
