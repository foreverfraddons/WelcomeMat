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
function L.Full(k) local p = L.PIECES[k]; return p.rows or p.bar or p.music or p.btns and true or false end

-- a piece's options, as they are when nothing was changed
L.OPT = { w = 420, op = 100, rd = 0, bd = false, tc = "", fnt = "b", ["in"] = "fade", sp = .6, dl = 0, idle = "none", vis = "always", tap = "open" }
-- a screen's
L.SCREEN = { on = true, cam = "still", camSp = 4, camDir = "l", camAng = "back", camDist = "none", back = "y", pose = "none", ui = true,
  src = "zone", track = 0, file = "", vol = 45, auto = true, fadeIn = 3, order = "turn", mins = 4, exit = "key", miss = "grey", wh = "l", fadeS = 25 }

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
local TEXT = {           -- (letters; one can take four bytes)
  note = 400, items = 600, q1 = 120, q2 = 120, cap2 = 60, rname = 40, rtime = 5, days = 7 }
-- your own words: left out of a shared code unless you say so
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
local SONE = { cam = { "still", "orbit", "sway", "zoom" }, camDir = { "l", "r" }, camAng = { "back", "side", "front" }, camDist = { "none", "near", "mid", "far" }, back = { "y", "n" },
  pose = { "none", "sit", "sleep", "dance", "kneel" }, src = { "off", "zone", "mine", "file" }, order = { "one", "turn", "mix" }, exit = { "key", "move", "btn" }, miss = { "grey", "hide" }, wh = { "l", "d", "r" } }
local SNUM = { camSp = { 1, 10 }, vol = { 0, 100 }, fadeIn = { 0, 10 }, fadeS = { 8, 120 }, mins = { 1, 20 } }
-- a file name in one of the addon's own folders: never a path
function L.File(s) s = type(s) == "string" and s:gsub("[^%w%s%-_%.%(%)%+&',!\128-\255]", ""):gsub("^%s+", ""):gsub("%s+$", "") or ""; return cut(s, 80) end
function L.CleanScreen(s)
  local c = {}
  for k, d in pairs(L.SCREEN) do
    local v = type(s) == "table" and s[k] or nil
    if type(s) == "table" and s[k] == false then v = false end
    if SONE[k] then c[k] = W.Has(SONE[k], v) and v or d
    elseif SNUM[k] then c[k] = num(v, SNUM[k][1], SNUM[k][2], d)
    elseif k == "track" then c[k] = math.floor(num(v, 0, 2, 0))
    elseif k == "file" then
      -- several files: one on each line
      local l = {}
      for line in (type(v) == "string" and v or ""):gmatch("[^\n]+") do local f = L.File(line); if f ~= "" and #l < 20 then l[#l + 1] = f end end
      c[k] = table.concat(l, "\n")
    else if type(v) == "boolean" then c[k] = v else c[k] = d end end
  end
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
      list[#list + 1] = { k = m.k, x = num(m.x, -1400, 2400, 64), y = num(m.y, 0, 1040, 64), at = m.at, d = d, s = m.s == "text" and "text" or "panel", z = num(m.z, .5, 2.2, 1), o = L.CleanOptions(m.o) }
    end
  end
  return { preset = L.PRESETS[q.preset or ""] and q.preset or "empty", bars = q.bars == true, fade = q.fade == true, acc = type(q.acc) == "string" and q.acc:find(HEX) and q.acc or "#5aa9ff",
    dark = num(q.dark, 0, 1, .78), list = list, sc = L.CleanScreen(q.sc) }
end
function L.Unpack(a) return { k = a[1], x = a[2], y = a[3], at = a[4], d = a[5], s = a[6], z = a[7], o = a[8] } end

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
  return L.Clean({ preset = id, bars = p[2], fade = p[3], list = list, sc = p[5] })
end

-- ------------------------------------------------------------------ yours
-- look = { login, afk, both, play = screens; same; playOn; mark = file name }
function L.Mend(look)
  look.login = L.Clean(look.login) or L.Make("login7")
  look.afk = L.Clean(look.afk) or L.Make("afk7")
  look.both = L.Clean(look.both) or W.Copy(look.login)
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
function L.Slot(which, same) if which ~= "play" and same then return "both" end return which end
function W.ScreenOf(which) local look = W.Look(); return look[L.Slot(which, look.same)] end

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
  if not all then a.acc, a.dark = b.acc, b.dark end
  return not same(a, b)
end
function L.SavedAs(slot)
  local look = W.Look()
  for _, e in ipairs(W.db.saved) do
    if (e.which == "play") == (slot == "play") and same(e.q, look[slot]) and (slot ~= "play" or e.mark == look.mark) then return e end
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
  if e then table.remove(l, W.Has(l, e)) else e = { q = W.Copy(look[slot]) } end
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
function L.SavedName(e) return e.name and W.Safe(e.name) or (L.SLOTS[e.which] .. ", " .. date("%d %b %H:%M", e.at)) end
W:On("WM_DB", function()
  local ok = {}
  for _, e in ipairs(W.db.saved) do
    local q = type(e) == "table" and L.SLOTS[e.which or ""] and L.Clean(e.q)
    if q then
      ok[#ok + 1] = { q = q, which = e.which, at = tonumber(e.at) or 0, name = type(e.name) == "string" and e.name or nil, auto = type(e.name) ~= "string",
        mark = e.which == "play" and L.File(e.mark or "sample.tga") or nil, playOn = e.which == "play" and e.playOn == true or nil }
    end
  end
  W.db.saved = ok
end)
