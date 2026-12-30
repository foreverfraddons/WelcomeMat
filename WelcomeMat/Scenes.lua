-- Scenes beside login and AFK (user 2026-12-26: "make during flight a whole nother customizable scene, Add a button that can be toggle
-- off to activate preset scene, like the stream brb, expand on the level up scene"): a flight, a new level, logging out, a break and a
-- group photo. Each is a screen of its own, built in the same setup. And the button that opens them while you play.
-- None opens in a fight, all close when one starts (Screen.lua).
local W = WelcomeMat
local L, T, S, F, E, D = W.Layouts, W.Theme, W.Screen, W.Facts, W.Extra, W.Data
local C = {}
W.Scenes = C
local call = D.Call

-- ------------------------------------------------------------------ their ready-made screens
local function side(i) return { ["in"] = "side", dl = i } end
local function o(a, b) for k, v in pairs(b) do a[k] = v end return a end
local AIR = { camAng = "side", exit = "key" }
local UP = { cam = "orbit", camSp = 6, camAng = "front", pose = "cheer", src = "mine", track = 2, exit = "key" }
local OUT = { exit = "move" }
local BRB = { cam = "orbit", exit = "btn", hide = true, src = "mine" }
for id, p in pairs({
  fl1 = { "Window seat", false, false, { { "dest", 48, 48, "tl", "head", "text", 1.15 }, { "line", 48, 330, "tl", "full", "panel", 1, o(side(.2), { w = 620 }) }, { "land", 48, 48, "bl", "full", "panel", 1, { ["in"] = "rise", dl = .3, w = 430 } },
    { "over", 500, 48, "bl", "full", "panel", 1, { ["in"] = "rise", dl = .4, w = 400 } }, { "wait", 922, 48, "bl", "full", "panel", 1, { ["in"] = "rise", dl = .5, w = 430 } } }, AIR },
  fl2 = { "Cinema bars", true, false, { { "dest", 72, 120, "bl", "head", "text", 1 }, { "over", 72, 14, "tl", "tile", "text", 1 }, { "landin", 72, 14, "tr", "tile", "text", 1 }, { "line", 72, 120, "br", "full", "text", 1, { w = 520 } } }, { camAng = "side", cam = "sway" } },
  fl3 = { "Only the route", false, false, { { "line", 0, 60, "bc", "full", "panel", 1, { w = 640, ["in"] = "rise" } } }, { ui = false, exit = "btn" } },
  lv1 = { "The big moment", false, false, { { "lvnum", 0, 150, "tc", "full", "text", 1, { ["in"] = "none" } }, { "gained", 56, 240, "tl", "full", "panel", 1, o(side(1), { hide = { "value" }, w = 380 }) }, { "ups", 56, 560, "tl", "full", "panel", 1, o(side(1.25), { hide = { "value" }, w = 380, max = 3 }) },
    { "lvprof", 56, 60, "bl", "full", "panel", 1, o(side(1.5), { hide = { "value" }, w = 380, max = 2 }) }, { "newfor", 56, 240, "tr", "full", "panel", 1, o(side(1), { hide = { "value" }, w = 380, max = 5 }) },
    { "lvdng", 56, 500, "tr", "full", "panel", 1, o(side(1.25), { hide = { "value" }, w = 380, max = 4 }) }, { "chains", 56, 60, "br", "full", "panel", 1, o(side(1.5), { hide = { "value" }, w = 380, max = 3 }) }, { "lvbtn", 0, 60, "bc", "full", "panel", 1, { ["in"] = "rise", dl = 2 } } }, UP },
  lv2 = { "All in rows", false, false, { { "lvnum", 0, 40, "tc", "full", "text", .95, { ["in"] = "none" } }, { "gained", -585, 480, "tc", "full", "panel", 1, { ["in"] = "rise", dl = 1, hide = { "value" }, w = 370 } }, { "ups", -195, 480, "tc", "full", "panel", 1, { ["in"] = "rise", dl = 1.1, hide = { "value" }, w = 370, max = 3 } },
    { "newfor", 195, 480, "tc", "full", "panel", 1, { ["in"] = "rise", dl = 1.2, hide = { "value" }, w = 370, max = 5 } }, { "lvdng", 585, 480, "tc", "full", "panel", 1, { ["in"] = "rise", dl = 1.3, hide = { "value" }, w = 370, max = 4 } },
    { "chains", 0, 780, "tc", "full", "panel", 1, { ["in"] = "rise", dl = 1.4, hide = { "value" }, w = 370, max = 3 } }, { "lvprof", 390, 780, "tc", "full", "panel", 1, { ["in"] = "rise", dl = 1.5, hide = { "value" }, w = 370, max = 3 } } }, UP },
  lv3 = { "Only the number", false, true, { { "lvnum", 0, 150, "tc", "full", "text", 1, { ["in"] = "none" } } }, { ui = false, exit = "btn", fadeS = 8, src = "zone" } },
  ni1 = { "Good night", false, false, { { "bye", 72, 72, "bl", "full", "text", 1.1 }, { "today", 72, 290, "br", "full", "panel", 1, o(side(.3), { w = 600 }) }, { "fornext", 72, 72, "br", "full", "panel", 1, o(side(.5), { w = 600 }) } }, OUT, "#5aa9ff" },
  ni2 = { "Just the words", true, false, { { "bye", 0, 130, "bc", "full", "text", 1 } }, OUT },
  bk1 = { "Back in a moment", false, false, { { "count", 0, 300, "tc", "full", "text", 1 }, { "music", 64, 64, "bl", "full", "panel", 1, { w = 440 } }, { "chat", 64, 64, "br", "tile", "panel", 1 }, { "clock", 252, 64, "br", "tile", "panel", 1 } }, BRB },
  bk2 = { "Only the countdown", false, false, { { "count", 0, 340, "tc", "full", "text", 1.2 } }, BRB },
  bk3 = { "With my group", false, false, { { "count", 64, 90, "tl", "full", "text", .8 }, { "group", 64, 64, "br", "full", "panel", 1 }, { "news", 64, 64, "bl", "full", "panel", 1, { w = 560 } } }, { cam = "orbit", exit = "btn", src = "mine" } },
  ph1 = { "Side by side", false, false, { { "lineup", 0, 40, "bc", "full", "text", 1.1 }, { "where", 72, 56, "tr", "head", "text", 1 } }, { exit = "btn" } },
  ph2 = { "Like a film poster", true, false, { { "lineup", 0, 96, "bc", "full", "text", 1.15, { lw = 1300, names = false } }, { "where", 0, 120, "tc", "head", "text", 1.3 } }, { exit = "btn" } },
}) do L.PRESETS[id] = p end
L.SCENES = {
  { id = "flight", n = "Flight", t = "On a flight", slot = "Flight screen", pre = { "fl1", "fl2", "fl3" } },
  { id = "level", n = "Level up", t = "Level up", slot = "Level up screen", pre = { "lv1", "lv2", "lv3" } },
  { id = "night", n = "Good night", t = "Good night", slot = "Good night screen", pre = { "ni1", "ni2" } },
  { id = "brk", n = "Break", t = "Break and other scenes", slot = "Break screen", pre = { "bk1", "bk2", "bk3" } },
  { id = "photo", n = "Group photo", t = "Group photo", slot = "Group photo screen", pre = { "ph1", "ph2" } },
}
for _, s in ipairs(L.SCENES) do L.SLOTS[s.id] = s.slot; table.insert(L.ALL, 1, s.id) end
for k, p in pairs(L.PIECES) do if p.fast then S.fast[k] = true end end
for e, l in pairs({ PLAYER_XP_UPDATE = { "level", "goal" }, SKILL_LINES_CHANGED = { "prof" }, GROUP_ROSTER_UPDATE = { "group", "lineup" }, BAG_UPDATE_DELAYED = { "before", "goal", "ups" }, ZONE_CHANGED_NEW_AREA = { "over", "where" },
  GUILD_ROSTER_UPDATE = { "near" }, FRIENDLIST_UPDATE = { "near" }, UPDATE_INVENTORY_DURABILITY = { "before" } }) do W:On(e, function() S.Soon(l) end) end

local function on(id) return W.db and W.Look()[id].sc.on end
local function open(id, how) if not S.Open(id, how) then W:Print("not during a fight.") return false end return true end

-- ------------------------------------------------------------------ a flight
W:On("WM_FLY", function(f)
  if f.shown or not on("flight") then return end
  W.After(1.2, function()
    if F.fly ~= f or f.shown or S.Showing() or W.Setup.on then return end
    if S.whenLoaded then W.After(3, function() if F.fly == f then W:Send("WM_FLY", f) end end) return end          -- (the loading screen is still up)
    local left = f.secs and f.secs - (W.Now() - f.at)
    if left and left < W.Look().flight.sc.minf then return end
    if S.Open("flight") then f.shown = true end
  end)
end)
W:On("WM_LAND", function() local w, how = S.Showing(), S.How(); if w == "flight" and not how then S.Close("landed"); W.After(1, function() if not S.Showing() and not W.InCombat() then S.Away() end end) end end)

-- ------------------------------------------------------------------ a new level: shown once you are out of the fight, stand still and nothing else is open
local due, calm = nil, 0
local BUSY = { "LootFrame", "GossipFrame", "QuestFrame", "MerchantFrame", "MailFrame", "TradeFrame", "ClassTrainerFrame", "AuctionHouseFrame", "AuctionFrame", "BankFrame", "TaxiFrame", "FlightMapFrame", "WorldMapFrame", "CharacterFrame", "SpellBookFrame", "PlayerSpellsFrame", "PlayerTalentFrame", "ClassTalentFrame", "QuestLogFrame", "ProfessionsFrame", "TradeSkillFrame", "CraftFrame",
  "FriendsFrame", "CommunitiesFrame", "GuildFrame", "GameMenuFrame", "SettingsPanel", "AddonList", "MacroFrame", "EncounterJournal", "PVEFrame", "InspectFrame", "ItemTextFrame", "PetitionFrame", "StaticPopup1", "ContainerFrameCombinedBags", "ContainerFrame1" }
local function free()
  if W.InCombat() or S.Showing() or W.Setup.on or W.Games and W.Games.Showing() or call(UnitIsDeadOrGhost, "player") or W.Scene.Carried() then return false end
  local sp = call(GetUnitSpeed, "player")
  if type(sp) == "number" and sp > 0 or call(GetCurrentKeyBoardFocus) then return false end
  for _, n in ipairs(BUSY) do local f = _G[n]; if type(f) == "table" and f.IsShown and call(f.IsShown, f) then return false end end
  for _, w in ipairs({ "left", "center", "right", "doublewide", "fullscreen" }) do if call(_G.GetUIPanel, w) then return false end end
  return not (call(InCinematic) or call(IsInCinematicScene))
end
local function wait()
  if not due then return end
  if GetTime() - due.t > 1200 then due = nil return end
  calm = free() and calm + 1 or 0
  -- (turned off, or other levels chosen, while it waited)
  local sc, hit = W.Look().level.sc, false
  for n = due.from, due.to do hit = hit or C.LevelHit(sc, n) end
  if not sc.on or not hit then due = nil return end
  if calm >= 2 then due, calm = nil, 0; S.Open("level") return end
  W.After(1, wait)
end
-- which levels it opens at (user 2026-12-27: "turn on and off and change how often it goes off like very ten level or juat at 60 etc")
C.TOP = 60
function C.Levels(sc)          -- your own ones, in order, each once
  local l, seen = {}, {}
  for n in tostring(sc.lvls or ""):gmatch("%d+") do
    n = tonumber(n)
    if n >= 2 and n <= C.TOP and not seen[n] then seen[n] = true; l[#l + 1] = n end
  end
  table.sort(l)
  return l
end
-- (user, a little later: "being able to set a minimum to start the level up ontop of because able to set the intervals")
function C.LevelHit(sc, n)
  if sc.often == "max" then return n == C.TOP elseif sc.often == "mine" then return W.Has(C.Levels(sc), n) and true or false end
  return n >= sc.minl and (sc.often ~= "step" or n % sc.step == 0)
end
function C.NextLevel(sc, now) for n = now + 1, C.TOP do if C.LevelHit(sc, n) then return n end end end
function C.When(sc)            -- in words
  if not sc.on then return "Turned off" end
  local from = sc.minl > 2 and ", from level " .. sc.minl or ""
  if sc.often == "step" then return "Every " .. sc.step .. " levels" .. from elseif sc.often == "max" then return "Only at level " .. C.TOP end
  if sc.often == "mine" then
    local l = C.Levels(sc)
    if #l == 0 then return "Never: no levels typed in" end
    return (#l == 1 and "Only at level " or "At level ") .. (#l <= 6 and table.concat(l, ", ") or table.concat(l, ", ", 1, 5) .. " and " .. #l - 5 .. " more")
  end
  return "At every new level" .. from
end
W:On("WM_LEVEL", function(up)
  local sc = W.Look().level.sc
  local hit = false
  for n = up.from or up.to, up.to do hit = hit or C.LevelHit(sc, n) end
  if not sc.on or not hit then return end
  -- (at the same levels as the screen, user 2026-12-27)
  if sc.guild then W.After(2, function() E.TellGuild(up.to) end) end
  local running = due
  due, calm = { t = GetTime(), from = running and running.from or up.from or up.to, to = up.to }, 0
  if not running then W.After(1, wait) end
end)

-- ------------------------------------------------------------------ logging out
for _, e in ipairs({ "PLAYER_CAMPING", "PLAYER_QUITING" }) do
  W:On(e, function() E.leaving = GetTime(); if on("night") and not W.Setup.on then S.Open("night") end end)
end
W:On("LOGOUT_CANCEL", function() E.leaving = nil; local w, how = S.Showing(), S.How(); if w == "night" and not how then S.Close("stay") end end)

-- ------------------------------------------------------------------ a break
local function away(text) local f = C_ChatInfo and C_ChatInfo.SendChatMessage or _G.SendChatMessage; if f and not (C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and W.Plain(C_ChatInfo.InChatMessagingLockdown())) then S.OwnDoing(); pcall(f, text, "AFK") end end
function C.Break(min)
  if W.InCombat() then W:Print("not during a fight.") return end
  E.Break(W.Clamp(min or W.db.button.min or 10, 1, 180))
  if min then W.db.button.min = W.Clamp(min, 1, 180) end
  if S.Showing() == "brk" then S.Close("again"); E.Break(W.Clamp(min or W.db.button.min or 10, 1, 180)) end
  if not S.Open("brk") then W.db.brk = nil end
end
-- one that goes on after a /reload (then the AFK screen doesn't take its place)
function C.Resumes() return C.resume == true and type(W.db.brk) == "table" and (tonumber(W.db.brk.till) or 0) > W.Now() end
W:On("ADDON_LOADED", function(n) if n == W.name then C.resume = true end end)
W:On("WM_OPEN", function(which)
  local how = S.How()
  if which ~= "brk" or how then return end
  local b = W.db.brk
  if type(b) ~= "table" or (tonumber(b.till) or 0) <= W.Now() then E.Break(W.db.button.min or 10) end
  local sc = S.sc
  if sc and sc.away and not call(UnitIsAFK, "player") then C.away = true; away(sc.awayT ~= "" and sc.awayT or "Back in a moment") end
end)
W:On("WM_CLOSE", function(which, why)
  if which ~= "brk" then return end
  if why ~= "world" then W.db.brk = nil end
  if C.away then C.away = nil; if call(UnitIsAFK, "player") then away("") end end
end)
W:On("PLAYER_ENTERING_WORLD", function(_, reload)          -- (/reload in the middle of a break: it goes on)
  local b = W.db.brk
  if not reload then C.resume = nil end
  if not reload or type(b) ~= "table" or (tonumber(b.till) or 0) <= W.Now() then if not reload then W.db.brk = nil end return end
  W.After(4, function() C.resume = nil; if not S.Showing() and not W.Setup.on and W.db.brk == b then S.Open("brk") end end)
end)
W:Command("break", "a break with a countdown: /welcome break 10 (minutes), /welcome break off", function(a)
  if a == "off" then if S.Showing() == "brk" then S.Close("button") end W.db.brk = nil return end
  C.Break(tonumber(a))
end)
W:Command("photo", "your group side by side", function() open("photo") end)
-- /welcome level = look at it; off, on, every, every 10, from 20, 60, 20 40 60 = when it opens
W:Command("level", "look at your level up screen; /welcome level off, on, every, every 10, from 20, 60 or 20 40 60 says when it opens", function(a)
  a = (a or ""):lower()
  if a == "" then open("level", "look") return end
  local sc = W.Look().level.sc
  local step, from = a:match("^every%s+(%d+)$"), tonumber(a:match("^from%s+(%d+)$") or "")
  local s2, f2 = a:match("^every%s+(%d+)%s+from%s+(%d+)$")
  if W.Setup.on then W.Setup.x.snap() end
  if step then step = tonumber(step) end
  if a == "off" then sc.on = false
  elseif a == "on" then sc.on = true
  elseif a == "every" or a == "all" or step == 1 then sc.on, sc.often = true, "all"
  elseif step and step >= 2 and step <= 30 then sc.on, sc.often, sc.step = true, "step", step
  elseif s2 and tonumber(s2) >= 2 and tonumber(s2) <= 30 and tonumber(f2) >= 2 and tonumber(f2) <= C.TOP then
    sc.on, sc.often, sc.step, sc.minl = true, "step", tonumber(s2), tonumber(f2)
  elseif from and from >= 2 and from <= C.TOP then
    sc.on, sc.minl = true, from
    if sc.often == "max" or sc.often == "mine" then sc.often = "all" end
  elseif a:find("^[%d,;/ ]+$") and #C.Levels({ lvls = a }) > 0 then
    local l = C.Levels({ lvls = a })
    if #l == 1 and l[1] == C.TOP then sc.on, sc.often = true, "max" else sc.on, sc.often, sc.lvls = true, "mine", table.concat(l, ", ") end
  else W:Print("say /welcome level off, on, every, every 10, from 20, every 10 from 20, 60, or your own levels like 20 40 60.") return end
  sc.big = sc.often == "step" and sc.step == 10
  if W.Setup.on then W.Setup.code = nil; W.Setup.x.draw() end
  local w = C.When(sc)
  W:Print("the level up screen: " .. w:sub(1, 1):lower() .. w:sub(2) .. ".")
end)
for id, t in pairs({ flight = "look at your flight screen", night = "look at your good night screen" }) do W:Command(id, t, function() open(id, "look") end) end

-- ------------------------------------------------------------------ the button while you play
-- W.db.button = { on, look = "both" / "icon" / "hover", first, ask, min, x, y, list = { { k, key } } }; k = a scene, "p_afk1" (ready-made), "s12" (saved)
local btn, menu, cards
local from                      -- what the list was opened on: the button, or a block of a data bar (Host.lua)
local DESC = { brk = "A big countdown", photo = "Your group side by side", login = "Your login screen", afk = "Your AFK screen", p_afk7 = "Camera, music, sitting down" }
function C.Name(k)
  local s, id, p = L.Scene(k), k:match("^s(%d+)$"), k:match("^p_(%w+)$")
  if id then local e = L.SavedBy(tonumber(id)); return e and L.SavedName(e), "Out of your saved screens" end
  if p then return L.PRESETS[p] and L.PRESETS[p][1], DESC[k] or "Ready-made" end
  if s then return s.n, DESC[k] or s.slot end
  if k == "login" or k == "afk" then return k == "login" and "Login screen" or "AFK screen", DESC[k] end
end
function C.Go(k, min)
  if menu then menu:Hide() end
  if S.Showing() == k then S.Close("button") return end
  if S.lastWhich == k and GetTime() - (S.lastAt or 0) < .2 then return end          -- (this very key has just closed it)
  if k == "brk" then C.Break(min) else open(k) end
end
W:On("WM_DB", function()
  local b, ok = W.db.button, {}
  if not b.set then b.set, b.list = true, { { k = "brk" }, { k = "p_afk1" }, { k = "photo" }, { k = "p_afk7" } } end
  for _, e in ipairs(b.list) do
    if type(e) == "table" and type(e.k) == "string" and #ok < 12 and C.Name(e.k) then ok[#ok + 1] = { k = e.k, key = type(e.key) == "string" and e.key or nil } end
  end
  b.list = ok
  if not W.Has({ "both", "icon", "hover" }, b.look) then b.look = "both" end
end)
local function row(i)
  local b = menu.rows[i]
  if not b then
    b = CreateFrame("Button", nil, menu); menu.rows[i] = b
    b:SetSize(244, 46); b:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 50)
    b.a, b.b = T.Text(b, 16, "b", true), T.Text(b, 13, "b"); b.a:SetPoint("TOPLEFT", 10, -6); b.b:SetPoint("TOPLEFT", 10, -26); b.b:SetTextColor(T.Hex(T.DIM))
    b.a:SetWidth(224); b.a:SetWordWrap(false); b.b:SetWidth(224); b.b:SetWordWrap(false)
    b:SetScript("OnEnter", function(s) T.Paint(s, 1, 1, 1, .2, 0) end); b:SetScript("OnLeave", function(s) T.Paint(s, 1, 1, 1, .08, 0) end)
    b:SetScript("OnClick", function(s) W.Try(s.act) end)
  end
  T.Paint(b, 1, 1, 1, .08, 0)
  b:Show()
  return b
end
local function fillMenu(ask)
  local l = {}
  if ask then for i, m in ipairs({ 5, 10, 15, 30 }) do l[i] = { m .. " minutes", m == W.db.button.min and "As last time" or "Break", function() C.Go("brk", m) end } end
  else
    for _, e in ipairs(W.db.button.list) do
      local n, d = C.Name(e.k)
      if n then l[#l + 1] = { n, (e.key and C.KeyName(e.key) .. "  " or "") .. (d or ""), function() if e.k == "brk" and W.db.button.ask then fillMenu(true) else C.Go(e.k) end end } end
    end
    if #l == 0 then l[1] = { "Nothing in the list yet", "Press to fill it", function() menu:Hide(); W.Setup.Open("brk") end } end
  end
  for i, a in ipairs(l) do local b = row(i); b.a:SetText(a[1]); b.b:SetText(a[2]); b.act = a[3] end
  for i = #l + 1, #menu.rows do menu.rows[i]:Hide() end
  menu:SetSize(256, 8 + #l * 50)
end
local function toggle(at)
  if menu and menu:IsShown() then menu:Hide() return end
  if W.InCombat() then W:Print("not during a fight.") return end
  from = at or btn
  if not from then return end
  local b = W.db.button
  if b.first and b.list[1] then local e = b.list[1]; if not (e.k == "brk" and b.ask) then C.Go(e.k) return end end
  if not menu then
    menu = CreateFrame("Frame", "WelcomeMatSceneList", UIParent); menu:SetFrameStrata("DIALOG"); menu:EnableMouse(true); menu:SetClampedToScreen(true); menu.rows = {}
    T.Paint(menu, .03, .045, .065, .94, 0)
    menu:SetScript("OnHide", function() if btn then C.Paint() end end)
    W:On("GLOBAL_MOUSE_DOWN", function() if menu:IsShown() and not menu:IsMouseOver() and not (from and from:IsMouseOver()) then menu:Hide() end end)
  end
  fillMenu(b.first and b.list[1] and b.list[1].k == "brk")
  menu:ClearAllPoints()
  local up = (from:GetBottom() or 0) * from:GetEffectiveScale() < (UIParent:GetHeight() or 768) * UIParent:GetEffectiveScale() / 2
  menu:SetPoint(up and "BOTTOMLEFT" or "TOPLEFT", from, up and "TOPLEFT" or "BOTTOMLEFT", 0, up and 6 or -6)
  menu:Show()
end
C.Toggle = toggle
function C.Click(at, m) GameTooltip:Hide(); if m == "RightButton" then W.Setup.Open("brk") else toggle(at) end end
local function paint(over)
  local r, g, b = T.Hex(L.Accent(W.Look().login))
  T.Paint(btn, .03, .045, .065, over and .95 or .78, 0, true, r, g, b, over and 1 or .6)
  btn.i:SetVertexColor(r, g, b)
  btn:SetAlpha(W.db.button.look == "hover" and not over and not (menu and menu:IsShown()) and 0 or 1)
end
function C.Paint() paint(btn:IsMouseOver()) end
function C.Button()
  local b = W.db.button
  if W.BarColour then W.BarColour() end
  if not b.on or W.InCombat() then if btn then btn:Hide() end if menu and (from == btn or W.InCombat()) then menu:Hide() end return end
  if not btn then
    btn = CreateFrame("Button", "WelcomeMatScenes", UIParent)
    btn:SetFrameStrata("MEDIUM"); btn:SetMovable(true); btn:SetClampedToScreen(true)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp"); btn:RegisterForDrag("LeftButton")
    btn.i = btn:CreateTexture(nil, "ARTWORK"); btn.i:SetTexture(T.Icon("brb")); btn.i:SetSize(18, 18)
    btn.t = T.Text(btn, 15, "b", true); btn.t:SetPoint("LEFT", 36, 0); btn.t:SetJustifyV("MIDDLE"); btn.t:SetText("Scenes")
    btn:SetScript("OnClick", C.Click)
    btn:SetScript("OnEnter", function(s)
      paint(true)
      GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:AddLine("Welcome Mat scenes", 1, 1, 1); GameTooltip:AddLine("Click: pick one. Drag: move this button.", .8, .8, .8); GameTooltip:AddLine("Right-click: change the list, or turn this button off", .8, .8, .8); GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() paint(false); GameTooltip:Hide() end)
    btn:SetScript("OnDragStart", function(s) if menu then menu:Hide() end s:StartMoving() end)
    btn:SetScript("OnDragStop", function(s) s:StopMovingOrSizing(); local x, y = s:GetLeft(), s:GetBottom(); if x and y then W.db.button.x, W.db.button.y = math.floor(x + .5), math.floor(y + .5) end C.Button(); if W.Games then W.Games.PlayButton() end end)
  end
  btn.t:SetText(""); btn.t:SetText("Scenes"); btn.t:SetShown(b.look ~= "icon")
  btn.i:ClearAllPoints(); if b.look == "icon" then btn.i:SetPoint("CENTER") else btn.i:SetPoint("LEFT", 11, 0) end
  btn:SetSize(b.look == "icon" and 36 or math.ceil(btn.t:GetStringWidth()) + 50, 36)
  btn:ClearAllPoints(); btn:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", tonumber(b.x) or 40, tonumber(b.y) or 460)
  paint(false)
  btn:Show()
end
-- keys: only while the addon is on, never written into the game's own key settings
local holder
function C.KeyName(k) return (k:gsub("CTRL%-", "Ctrl+"):gsub("ALT%-", "Alt+"):gsub("SHIFT%-", "Shift+"):gsub("META%-", "Cmd+")) end
function C.Keys()
  if W.InCombat() then C.keysDue = true return end
  C.keysDue = nil
  if type(SetOverrideBindingClick) ~= "function" then return end
  if not holder then holder = CreateFrame("Frame", "WelcomeMatKeys"); holder.b = {} end
  if ClearOverrideBindings then ClearOverrideBindings(holder) end
  for i, e in ipairs(W.db.button.list) do
    if e.key then
      local b = holder.b[i]
      if not b then b = CreateFrame("Button", "WelcomeMatKey" .. i, holder); b:RegisterForClicks("AnyDown"); holder.b[i] = b; b:SetScript("OnClick", function(s) if s.k then C.Go(s.k) end end) end
      b.k = e.k
      pcall(SetOverrideBindingClick, holder, false, e.key, "WelcomeMatKey" .. i)
    end
  end
end
W:On("PLAYER_LOGIN", function() C.Button(); C.Keys() end)
W:On("PLAYER_ENTERING_WORLD", function() W.After(3, C.Button) end)            -- (its word again: a font can be late right after login)
W:On("PLAYER_REGEN_DISABLED", function() if btn then btn:Hide() end if menu then menu:Hide() end end)
W:On("PLAYER_REGEN_ENABLED", function() C.Button(); if C.keysDue then C.Keys() end end)
W:Command("button", "the scene button on / off", function() W.db.button.on = not W.db.button.on; C.Button(); W:Print(W.db.button.on and "the scene button is there again." or "the scene button is gone. /welcome break still works.") end)
