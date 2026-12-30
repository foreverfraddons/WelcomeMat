-- Welcome Mat: a welcome screen at login and an AFK screen, over the live game (user 2026-12-25: "an information overlay of the
-- game already there", "break down the elements in to modules that can be pick and chose and moved around and customize").
-- Core: namespace, events, small helpers, saved data, the slash command.
--   Layouts  every piece's options, ready-made screens     Share   codes to copy and paste     Theme   fonts and controls
--   Log      what happened (whispers, sales, sessions)     Data    what each piece says         Scene   camera, pose, music
--   Pieces   drawing them     Screen   opening and closing, the watermark     Setup   building your own     Host   button, Command Center
--   Games    the minigames: the piece, the window, the lists     Scores   who has what, telling each other     Arena   Sandworm, Sinkhole     Puzzles   word of the day, word search, sudoku, memory     Words   their words and numbers
--   Facts    ForeverDB, levels, flights, days     Extra   the pieces since 0.2     Scenes   flight, level up, good night, break, the scene button     Tools   rules, pages, camera shots, guide lines, styles
local ADDON, W = ...
_G.WelcomeMat = W
W.name = ADDON or "WelcomeMat"
W.version = "0.3.3"
W.REV = 17
W.DIR = "Interface\\AddOns\\" .. W.name .. "\\"
W.MEDIA = W.DIR .. "Media\\"
if _G.CommandCenter and _G.CommandCenter.ModuleRev then pcall(_G.CommandCenter.ModuleRev, _G.CommandCenter, "WelcomeMat", W.REV) end

-- values the game hides from addons at times: never used
function W.Secret(v) return v ~= nil and issecretvalue ~= nil and issecretvalue(v) or false end
-- a plain value or nil
function W.Plain(v) if v == nil or W.Secret(v) then return nil end return v end
-- text somebody else wrote (a shared layout, a whisper): no colours, pictures or links out of it
function W.Safe(s) return (tostring(s or ""):gsub("|", "||")) end

-- ------------------------------------------------------------------ events
local ev, handlers = CreateFrame("Frame"), {}
local function report(e) if geterrorhandler then geterrorhandler()(e) end end
W.report = report
function W.Try(fn, ...) local ok, e = pcall(fn, ...); if not ok then report(e) end return ok end
function W:On(event, fn)
  local l = handlers[event]
  if not l then l = {}; handlers[event] = l; if event:find("^[A-Z_]+$") and not event:find("^WM_") then pcall(ev.RegisterEvent, ev, event) end end
  l[#l + 1] = fn
end
function W:Send(event, ...)
  local l = handlers[event]
  for i = 1, l and #l or 0 do W.Try(l[i], ...) end
end
ev:SetScript("OnEvent", function(_, event, ...) W:Send(event, ...) end)

-- ------------------------------------------------------------------ helpers
function W.After(sec, fn) C_Timer.After(sec, function() W.Try(fn) end) end
local waiting = {}
function W.Throttle(key, sec, fn)
  if waiting[key] then return end
  waiting[key] = true
  W.After(sec, function() waiting[key] = nil; fn() end)
end
function W.Now() return GetServerTime and GetServerTime() or time() end
function W.Copy(t)
  if type(t) ~= "table" then return t end
  local o = {}
  for k, v in pairs(t) do o[k] = W.Copy(v) end
  return o
end
function W.Clamp(v, a, b) return math.max(a, math.min(b, v)) end
function W.Has(t, v) for i, x in ipairs(t or {}) do if x == v then return i end end return nil end
function W:Print(s) local f = DEFAULT_CHAT_FRAME; if f then f:AddMessage("|cff5aa9ffWelcome Mat|r: " .. tostring(s)) end end
function W.InCombat() return InCombatLockdown and InCombatLockdown() or false end
function W.Money(c, short)
  c = math.floor(math.abs(c or 0))
  local g, s, k = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
  local big = tostring(g):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
  if short and g > 0 then return big .. "g" end
  if g > 0 then return big .. "g " .. s .. "s" end
  if s > 0 then return s .. "s " .. k .. "c" end
  return k .. "c"
end
function W.Lasts(s)
  s = math.max(0, math.floor(s or 0))
  if s < 60 then return s .. " sec" end
  if s < 3600 then return math.floor(s / 60) .. " min" end
  if s < 86400 then local h, m = math.floor(s / 3600), math.floor(s / 60) % 60; return m > 0 and h < 10 and (h .. " h " .. m .. " min") or (h .. " h") end
  local d = math.floor(s / 86400 + 0.5)
  return d .. (d == 1 and " day" or " days")
end
-- "Baelgor Spiritbane": WoW Forever's surname is UnitName's second value; should this client keep it elsewhere, the other places
-- are asked too (as AltOrders and Command Center do). Never the realm. -> whole name, first name
function W.MyName()
  local function ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    a, b = ok and W.Plain(a) or nil, ok and W.Plain(b) or nil
    return type(a) == "string" and a ~= "" and a or nil, type(b) == "string" and b ~= "" and b or nil
  end
  local a, b = ask(UnitName, "player")
  if not a then return "You", "You" end
  if a:find("%s") then return a, a:match("^%S+") or a end
  local realm = (ask(GetRealmName) or ""):gsub("%s", "")
  local function good(v) return v and v ~= "" and v ~= a and v:gsub("%s", "") ~= realm and not v:find("[%d%-]") and v or nil end
  -- "First Last" or "First-Last" -> Last
  local function tail(v) return v and v:sub(1, #a) == a and good(v:sub(#a + 1):gsub("^[%s%-]+", "")) or nil end
  local sur = good(b) or good((select(2, ask(UnitNameUnmodified, "player")))) or good((select(2, ask(UnitFullName, "player"))))
    or good((ask(C_PlayerInfo and C_PlayerInfo.GetSecondaryName, "player"))) or tail((ask(GetUnitName, "player", true)))
  for _, n in ipairs({ "UnitSecondaryName", "UnitSurname", "UnitLastName" }) do sur = sur or good((ask(_G[n], "player"))) end
  return sur and a .. " " .. sur or a, a
end
-- the other addons it can work with; none of them is needed
local ADDONS = {
  EverArrow = function() return _G.EverArrow end,
  Questicus = function() return _G.Questicus end,
  EyeKneed = function() return _G.EyeKneed end,
  AltOrders = function() return _G.AltOrders end,
  ForeverDB = function() return W.Facts and W.Facts.Has() and W.Facts or nil end,      -- (only loaded when something needs it)
  ["Psst!"] = function()                    -- (CC Messenger until December 2026)
    local a, b = _G.CommandCenter, _G.PsstMessenger or _G.CCMessenger
    return type(a) == "table" and a.ShowMessenger and a or type(b) == "table" and b.ShowMessenger and b or nil
  end,
}
function W.Addon(name) local f = ADDONS[name]; local a = f and f(); return type(a) == "table" and a or nil end
function W.Have(name) return name == nil or W.Addon(name) ~= nil end

-- ------------------------------------------------------------------ saved data (one file for the whole account)
local DEFAULT = {
  look = {},             -- the screens all characters share: Layouts.lua fills it
  chars = {},            -- [guid] = { name, look (own screens), last (session), mail, todo ... }
  minimap = { angle = 200, hide = false },
  shareName = "My screens",
  days = {},             -- [yyyymmdd] = gold earned that day (less what was spent), all characters
  flights = {},          -- ["From>To"] = { s = seconds, n = times, c = copper }
  notes = {},            -- notes to your own characters: { to = guid, from, text, at }
  button = { on = true, look = "both", first = false, x = 40, y = 460, ask = true, min = 10, set = false, list = {} },     -- the scene button
  play = { on = true, look = "both" },      -- the games button while you play: x, y once it was moved, win = place and size of the window (Games.lua)
  saved = {},            -- screens put aside: { name, auto, which, at, q, mark, playOn }, newest first (Layouts.lua)
}
local function fill(d, s)
  for k, v in pairs(s) do
    if type(v) == "table" then if type(d[k]) ~= "table" then d[k] = {} end fill(d[k], v) elseif d[k] == nil then d[k] = v end
  end
  return d
end
W:On("ADDON_LOADED", function(name)
  if name ~= W.name then return end
  local old = type(_G.WelcomeMatDB) == "table" and _G.WelcomeMatDB.chars ~= nil and _G.WelcomeMatDB.viewFree ~= 2
  _G.WelcomeMatDB = fill(type(_G.WelcomeMatDB) == "table" and _G.WelcomeMatDB or {}, DEFAULT)
  W.db = _G.WelcomeMatDB
  -- (Scene: 0.1.5 and older used one of the game's camera spots; it is given back when you next play each character)
  if old then for _, c in pairs(W.db.chars) do if type(c) == "table" then c.stuck = true end end end
  W.db.viewFree = 2
  W:Send("WM_DB")
end)
-- this character's own record
function W.Char()
  if W.char then return W.char end
  local g = W.Plain(UnitGUID and UnitGUID("player"))
  if type(g) ~= "string" or not W.db then return {} end
  local c = W.db.chars[g]
  if type(c) ~= "table" then c = {}; W.db.chars[g] = c end
  c.name = W.MyName()
  W.char, W.guid = c, g
  return c
end

-- ------------------------------------------------------------------ /welcome
W.commands = {}
function W:Command(word, help, fn) W.commands[#W.commands + 1] = { word, help, fn } end
-- User 2026-12-30: "/wm or /welcome" instead of /welcomemat. /wm can't be had: the game takes it first, for world markers. /welcome is
-- the game's emote ("you are welcome"), so with one of our words it is ours and with anything else it stays the emote.
_G.SLASH_WELCOMEMAT1, _G.SLASH_WELCOMEMAT2 = "/welcomemat", "/wmat"
_G.SLASH_WELCOMEMATSHORT1 = "/welcome"
W:Command("setup", "set up your screens", function() W.Setup.Toggle() end)
local function run(cmd, rest)
  for _, c in ipairs(W.commands) do if c[1] == cmd then c[3](rest) return true end end
end
local function help()
  W:Print("commands:")
  for _, c in ipairs(W.commands) do W:Print("  /welcome " .. c[1] .. " - " .. c[2]) end
end
local function split(msg)
  local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
  return cmd:lower(), rest
end
SlashCmdList.WELCOMEMAT = function(msg)
  local cmd, rest = split(msg)
  if cmd == "" then W.Setup.Toggle() return end
  if not run(cmd, rest) then help() end
end
SlashCmdList.WELCOMEMATSHORT = function(msg)
  local cmd, rest = split(msg)
  if cmd == "help" then help() return end
  if cmd ~= "" and run(cmd, rest) then return end
  local fn = C_ChatInfo and C_ChatInfo.PerformEmote or _G.DoEmote
  if fn then pcall(fn, "WELCOME", msg) end
end
