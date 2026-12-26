-- What each piece says. D.Get(key, options, ctx) -> {
--   v = headline, s = line under it, tv / tl = the small tile's value and words, c = colour of the value, bar = 0-1,
--   rows = { { a, b, c = colour of b, btn = "Whisper", fn = , done = } }, btns = { { label, fn, req = addon, off = } },
--   none = what the rows' place says when there are none, warn = it matters now }
-- ctx = { which = "login" / "afk", since = when it opened (or you went away), edit = setup mode }
local W = WelcomeMat
local T = W.Theme
local D = { get = {} }
W.Data = D
local leave
function D.Leave(fn) return leave(fn) end
local G = D.get
local WARN, GOOD, GOLD = T.WARN, T.GOOD, T.GOLD
local Safe, Plain = W.Safe, W.Plain

local function call(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = { pcall(fn, ...) }
  if not r[1] then return nil end
  for i = 2, 24 do r[i] = Plain(r[i]) end
  return r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9], r[10], r[11], r[12], r[13], r[14], r[15]
end
D.Call = call
local function lines(s) local o = {}; for l in tostring(s or ""):gmatch("[^\n]+") do l = l:gsub("^%s+", ""):gsub("%s+$", ""); if l ~= "" then o[#o + 1] = l end end return o end
D.Lines = lines
local function short(name) name = Plain(name); return type(name) == "string" and (name:match("^[^%-]+") or name) or "?" end
local function plural(n, one, many) return n .. " " .. (n == 1 and one or many) end

-- ------------------------------------------------------------------ doing things from a piece
-- (the interface can be hidden: what opens a window closes the screen first)
-- (tried out in the setup: that closes too)
function leave(fn) return function() W.Screen.Close("used"); W.Setup.Close(); W.After(.1, fn) end end
-- another addon's function: it may be missing, or fail
local function theirs(t, name, ...)
  if type(t) == "table" and type(t[name]) == "function" then return pcall(t[name], ...) end
  return false
end
function D.Whisper(name, bn)
  local S = not bn and W.Addon("Psst!")
  if S and theirs(S, "ShowMessenger", S, name) then return end
  if bn then
    local f = _G.ChatFrame_SendBNetTell or ChatFrameUtil and ChatFrameUtil.SendBNetTell
    if f then f(bn) end
    return
  end
  local f = ChatFrameUtil and ChatFrameUtil.SendTell or _G.ChatFrame_SendTell
  if f then f(name) end
end
function D.Reply(text, w)
  if not w or text == "" then return false end
  if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and Plain(C_ChatInfo.InChatMessagingLockdown()) then W:Print("the game doesn't let addons send messages right now.") return false end
  W.Screen.OwnDoing()                     -- (a message you send ends being away: the screen stays)
  local ok
  if w.bn then
    local f = C_BattleNet and C_BattleNet.SendWhisper or _G.BNSendWhisper
    ok = f and pcall(f, w.bn, text)
  else
    local f = C_ChatInfo and C_ChatInfo.SendChatMessage or _G.SendChatMessage
    ok = f and pcall(f, text, "WHISPER", nil, w.who)
  end
  if ok then w.done = true end
  return ok and true or false
end
function D.Invite(name) local f = C_PartyInfo and C_PartyInfo.InviteUnit or _G.InviteUnit; if f then pcall(f, name) end end

-- ------------------------------------------------------------------ you
function G.name(o)
  local full, first = W.MyName()
  local lvl, class = call(UnitLevel, "player"), call(UnitClass, "player")
  local g = call(GetGuildInfo, "player")
  local s = ("Level %s %s"):format(lvl or "?", type(class) == "string" and class:lower() or "")
  if g then s = s .. ", " .. Safe(g) end
  local v = o.nm == "first" and first or o.nm == "hi" and "Welcome back, " .. first or full
  -- (the small tile says the same, a little smaller when it's long)
  return { v = v, vs = 46, s = s, tv = v, ts = v ~= first and 26 or nil, tw = 420, tl = "Level " .. (lvl or "?") }
end
local function clock(o, h, m, sec)          -- (Extra uses it too)
  local s = o.h24 and ("%02d:%02d"):format(h, m) or ("%d:%02d"):format((h + 11) % 12 + 1, m)
  if o.sec and sec then s = s .. (":%02d"):format(sec) end
  if o.ampm and not o.h24 then s = s .. (h < 12 and " am" or " pm") end
  return s
end
D.Clock = clock
local function now(o)
  if o.tz == "r" then local h, m = call(GetGameTime); if h then return h, m, nil end end
  local t = date("*t")
  return t.hour, t.min, t.sec
end
function G.clock(o)
  local v = clock(o, now(o))
  local s = o.date and (date("%A, %B ") .. tonumber(date("%d"))) or nil
  return { v = v, vs = 76, thin = true, s = s, tv = v, tl = o.tz == "r" and "Realm time" or "Local time" }
end
function G.away(o, x)
  if x.which ~= "login" then
    local n = W.Lasts(W.Now() - (x.since or W.Now()))
    return { v = "Away for " .. n, vs = 30, tv = n, tl = "Away" }
  end
  local l = W.Char().last
  if not (l and l.ended) then return { v = "First time here", vs = 30, tv = "New", tl = "Here" } end
  local n = W.Lasts((W.Char().cur and W.Char().cur.start or W.Now()) - l.ended)
  return { v = "Away for " .. n, vs = 30, tv = n, tl = "Away" }
end
function G.zone(o)
  local z, sub = call(GetRealZoneText) or "", call(GetSubZoneText) or ""
  local s = { sub ~= "" and sub ~= z and sub or nil }
  if call(IsResting) then s[#s + 1] = "resting" end
  if o.xy and C_Map then
    local m = call(C_Map.GetBestMapForUnit, "player")
    local p = m and call(C_Map.GetPlayerMapPosition, m, "player")
    local px, py
    if p then px, py = call(p.GetXY, p) end
    if px then s[#s + 1] = ("%.0f, %.0f"):format(px * 100, py * 100) end
  end
  if o.rest then
    local r, top = call(GetXPExhaustion), call(UnitXPMax, "player")
    if r and top and top > 0 then s[#s + 1] = ("rested %.0f%%"):format(r / top * 100) end
  end
  return { v = z, vs = 38, s = table.concat(s, ", "), tv = z, tl = "You are here" }
end
function G.note(o) local t = Safe(o.note or "Write your note in the setup"); return { v = t, vs = 27, wide = true, tv = "Note", tl = "To self", rows = { { t, "" } } } end

-- ------------------------------------------------------------------ quests
local function yards(n) return n and (n >= 1000 and ("%.1fk yd"):format(n / 1000) or ("%d yd"):format(n)) end
local questInfo
function D.Quest() return questInfo() end
function questInfo()
  local C = C_QuestLog
  if not C then return end
  local q = C_SuperTrack and call(C_SuperTrack.GetSuperTrackedQuestID)
  if not q or q == 0 then q = call(C.GetQuestIDForQuestWatchIndex, 1) end
  if not q or q == 0 then
    for i = 1, call(C.GetNumQuestLogEntries) or 0 do
      local inf = call(C.GetInfo, i)
      if type(inf) == "table" and not inf.isHeader and not inf.isHidden and inf.questID then q = inf.questID break end
    end
  end
  if not q or q == 0 then return end
  local rows = {}
  for _, ob in ipairs(call(C.GetQuestObjectives, q) or {}) do
    local t = Plain(ob.text)
    if type(t) == "string" and t ~= "" then
      local n, k = Plain(ob.numFulfilled), Plain(ob.numRequired)
      local count = type(n) == "number" and type(k) == "number" and k > 0 and n .. "/" .. k
      if count then t = t:gsub("^%d+/%d+%s*", ""):gsub("%s*:?%s*%d+/%d+$", "") end
      rows[#rows + 1] = { t, count or Plain(ob.finished) and "Done" or "", c = Plain(ob.finished) and GOOD }
    end
  end
  local d2 = call(C.GetDistanceSqToQuest, q)
  return q, call(C.GetTitleForQuestID, q) or "Your quest", rows, type(d2) == "number" and d2 > 0 and math.floor(math.sqrt(d2)) or nil
end
G["next"] = function(o)
  local EA = W.Addon("EverArrow")
  local btns = {}
  local Q = o.src == "q" and W.Addon("Questicus")
  if Q and Q.Guide and Q.Planner then
    local P, GD = Q.Planner, Q.Guide
    local s = type(P.steps) == "table" and P.steps[GD.focus or 1]
    if s then
      local t = call(GD.StepText, s, true) or "Your next step"
      local rows = {}
      for _, l in ipairs(call(GD.ObjectiveLines, s) or {}) do if type(l) == "string" then rows[#rows + 1] = { l, "" } end end
      return { title = "Next step", v = t, vs = 26, wide = true, s = ("Questicus step %d of %d"):format(GD.focus or 1, #P.steps), tv = (GD.focus or 1) .. "/" .. #P.steps, tl = "Next step", rows = rows, warn = true,
        btns = { { "Show the way", function() return theirs(EA, "Resume", EA) and "Arrow is on" or "Not possible now" end, req = "EverArrow" },
          { "Skip step", function() return theirs(GD, "SkipStep") and "Skipped" or "Not possible now" end, req = "Questicus", off = not call(GD.CanSkip, s) } } }
    end
  end
  local q, title, rows, dist = questInfo()
  if not q then return { title = "Next quest", v = "No quest yet", s = "Track one in your quest log", tv = "-", tl = "Next quest" } end
  return { title = "Next quest", v = title, vs = 28, wide = true, c = GOLD, s = dist and dist .. " yards away" or nil, tv = yards(dist) or title, ts = not dist and 21, tl = "Next quest", rows = rows, warn = true,
    btns = { { "Show the way", function() local ok; if call(EA and EA.FocusedQuest, EA) ~= q then ok = theirs(EA, "FocusQuest", EA, q) else ok = theirs(EA, "Resume", EA) end return ok and "Arrow is on" or "Not possible now" end, req = "EverArrow" } } }
end
function G.route(o)
  local Q = W.Addon("Questicus")
  local P, GD = Q and Q.Planner, Q and Q.Guide
  local st = P and GD and type(P.steps) == "table" and P.steps
  local n = st and #st or 0
  if n == 0 then return { v = "No route yet", tv = "-", tl = "Route step" } end
  local f, rows = GD.focus or 1, {}
  for i = f, math.min(n, f + 5) do rows[#rows + 1] = { call(GD.StepText, st[i], true) or "?", "" } end
  return { title = "Questicus route", v = ("Step %d of %d"):format(f, n), tv = f .. "/" .. n, tl = "Route step", bar = f / n, rows = rows }
end
function G.arrow(o)
  local E = W.Addon("EverArrow")
  local t = E and call(E.GetTarget, E)
  if type(t) ~= "table" then return { title = "EverArrow", v = "Not leading", tv = "-", tl = "EverArrow" } end
  local d
  if E.Data and E.Data.Dist then local p = call(E.Data.PlayerPos, E.Data); d = p and call(E.Data.Dist, p, t.pt); d = type(d) == "number" and d < 1e6 and math.floor(d) or nil end
  return { title = "EverArrow is leading to", v = tostring(Plain(t.title) or "Your target"), vs = 28, wide = true, s = d and d .. " yards away" or nil, tv = yards(d) or "On", tl = "To your target", warn = true,
    btns = { { "Stop leading", function() return theirs(E, "StopLeading", E) and "Stopped" or "Not possible now" end } } }
end

-- ------------------------------------------------------------------ your list
local todo
function D.Todo(o) return todo(o) end
function todo(o)
  local l, c = lines(o.items or "Repair my gear\nEmpty the mailbox\nSell my junk"), W.Char()
  if type(c.todo) ~= "table" then c.todo = {} end
  local day = date("%Y%m%d")
  local out, left = {}, 0
  for i, t in ipairs(l) do
    local at = c.todo[t]
    if type(at) == "table" and not (o.rs == "n") and (o.rs == "l" and at.n ~= c.logins or o.rs ~= "l" and at.d ~= day) then c.todo[t] = nil; at = nil end
    if not at then left = left + 1 end
    out[i] = { Safe(t), "", check = true, done = at ~= nil, fn = function() if c.todo[t] then c.todo[t] = nil else c.todo[t] = { d = day, n = c.logins } end W:Send("WM_DATA") end }
  end
  return out, left
end
function G.todo(o)
  local rows, left = todo(o)
  return { title = "To do", v = #rows == 0 and "Nothing on it" or left > 0 and left .. " left to do" or "All done", c = left == 0 and #rows > 0 and GOOD, tv = tostring(left), tl = "To do", rows = rows, warn = left > 0 }
end

-- ------------------------------------------------------------------ gear, bags, gold
local SLOT = { [1] = "Head", [3] = "Shoulders", [5] = "Chest", [6] = "Waist", [7] = "Legs", [8] = "Feet", [9] = "Wrists", [10] = "Hands", [16] = "Main hand", [17] = "Off hand", [18] = "Ranged" }
D.Theirs = theirs
local openEye
function D.Eye(text) return openEye(text) end
function openEye(text) return leave(function() local E = W.Addon("EyeKneed"); if E and E.Menu then theirs(E.Menu, "Open", E.Menu, text) end end) end
function G.gear(o)
  local a, b, l, warn = 0, 0, {}, o.warn or 75
  for s, n in pairs(SLOT) do
    local c, m = call(GetInventoryItemDurability, s)
    if type(c) == "number" and type(m) == "number" and m > 0 then a, b = a + c, b + m; l[#l + 1] = { n, p = c / m * 100, s = s } end
  end
  table.sort(l, function(x, y) if x.p ~= y.p then return x.p < y.p end return x.s < y.s end)
  local p = b > 0 and math.floor(a / b * 100) or 100
  local rows = {}
  for i, e in ipairs(l) do local q = math.floor(e.p); if q < 100 then rows[#rows + 1] = { e[1], q .. "%", c = q < 25 and "#ff6b6b" or q < warn and WARN } end end
  return { v = p .. "%", c = p < 25 and "#ff6b6b" or p < warn and WARN, tv = p .. "%", tl = "Durability", rows = rows, none = "Everything is whole", warn = p < warn,
    btns = { { "Find a repair vendor", openEye("repair"), req = "EyeKneed" } } }
end
function G.bags(o)
  local free, all, junk, worth = 0, 0, 0, 0
  local C = C_Container
  for b = 0, 4 do
    local n = C and call(C.GetContainerNumSlots, b) or 0
    if n and n > 0 then
      local f, kind = call(C.GetContainerNumFreeSlots, b)
      if not kind or kind == 0 then all, free = all + n, free + (f or 0) end      -- (quivers and the like aren't room)
      for s = 1, n do
        local i = call(C.GetContainerItemInfo, b, s)
        if type(i) == "table" and Plain(i.quality) == 0 and not Plain(i.hasNoValue) then
          junk = junk + 1
          local id = Plain(i.itemID)
          local price = id and C_Item and select(11, call(C_Item.GetItemInfo, id))
          worth = worth + (type(price) == "number" and price or 0) * (Plain(i.stackCount) or 1)
        end
      end
    end
  end
  local warn = free < (o.warn or 10)
  return { title = "Bag space", v = free .. " free", c = warn and WARN, tv = tostring(free), tl = "Free slots", bar = all > 0 and (all - free) / all or 0, warn = warn,
    rows = junk > 0 and { { "Junk to sell", plural(junk, "item", "items") }, { "Worth", W.Money(worth), c = GOLD } } or {}, none = "No junk to sell",
    btns = { { "Open bags", leave(function() local f = _G.OpenAllBags; if f then f() end end) } } }
end
function G.gold(o)
  local c, me = W.Char(), call(GetMoney) or 0
  local sum, chars = 0, {}
  for g, r in pairs(W.db.chars) do local m = r == c and me or type(r) == "table" and r.gold or 0; if type(m) == "number" and m > 0 then sum = sum + m; chars[#chars + 1] = { r.name or "?", W.Money(m, true), c = GOLD, n = m } end end
  table.sort(chars, function(x, y) return x.n > y.n end)
  local rows = {}
  local function diff(what, n) if n then rows[#rows + 1] = { what, (n < 0 and "-" or "+") .. W.Money(n), c = n < 0 and WARN or GOOD } end end
  diff("This session", c.cur and me - (c.cur.gold0 or me))
  diff("Last session", c.last and c.last.gold)
  if o.all then for _, r in ipairs(chars) do rows[#rows + 1] = r end end
  local v = o.all and sum or me
  return { v = W.Money(v), c = GOLD, tv = W.Money(v, true), tl = o.all and "All my gold" or "Gold", rows = rows }
end

-- ------------------------------------------------------------------ people
function G.guild(o)
  if not call(IsInGuild) then return { v = "No guild", tv = "-", tl = "Guild" } end
  local rows, n = {}, 0
  local me = W.Plain(UnitGUID and UnitGUID("player"))
  for i = 1, call(GetNumGuildMembers) or 0 do
    local r = { pcall(GetGuildRosterInfo, i) }
    local name, rank, lvl, zone, online, guid = Plain(r[2]), Plain(r[4]), Plain(r[5]), Plain(r[7]), Plain(r[10]), Plain(r[18])
    if type(name) == "string" and online and guid ~= me and (o.who ~= "o" or (rank or 9) <= 2) then
      n = n + 1
      if n <= 12 then rows[n] = { Safe(short(name)), "", sub = zone, btn = "Whisper", fn = leave(function() D.Whisper(name) end) } end
    end
  end
  return { v = n .. " online", tv = tostring(n), tl = o.who == "o" and "Officers" or "Guild online", rows = rows, none = "Nobody else is on" }
end
function G.friends(o)
  local rows, seen = {}, {}
  if o.who ~= "r" and C_BattleNet and BNGetNumFriends then
    for i = 1, math.min(call(BNGetNumFriends) or 0, 200) do
      local a = call(C_BattleNet.GetFriendAccountInfo, i)
      local g = type(a) == "table" and a.gameAccountInfo
      if type(g) == "table" and Plain(g.isOnline) then
        local wow = Plain(g.clientProgram) == (BNET_CLIENT_WOW or "WoW")
        local ch = Plain(g.characterName)
        local id = Plain(a.bnetAccountID)
        local acc = Plain(a.accountName)
        -- (the game shows a Battle.net name itself; it can't be read as text)
        local nm = wow and type(ch) == "string" and ch ~= "" and Safe(ch) or type(acc) == "string" and acc or "Friend"
        if wow and ch then seen[ch] = true end
        rows[#rows + 1] = { nm, "", sub = wow and Plain(g.areaName) or "in another game", w = wow, btn = "Whisper", fn = id and leave(function() D.Whisper(nm, acc) end) }
      end
    end
  end
  if o.who ~= "b" and C_FriendList then
    for i = 1, call(C_FriendList.GetNumFriends) or 0 do
      local f = call(C_FriendList.GetFriendInfoByIndex, i)
      local nm = type(f) == "table" and Plain(f.connected) and Plain(f.name)
      if type(nm) == "string" and not seen[short(nm)] then rows[#rows + 1] = { Safe(short(nm)), "", sub = Plain(f.area), w = true, btn = "Whisper", fn = leave(function() D.Whisper(nm) end) } end
    end
  end
  local n = #rows
  local first, rest = {}, {}
  for _, r in ipairs(rows) do local t = r.w and first or rest; t[#t + 1] = r end
  for _, r in ipairs(rest) do first[#first + 1] = r end
  return { title = "Friends online", v = n .. " online", tv = tostring(n), tl = "Friends", rows = first, none = "Nobody is on right now" }
end
function G.chat(o, x)
  local l, new = {}, 0
  for _, w in ipairs(W.Log.whispers) do
    if w.t >= (x.which ~= "login" and x.since or 0) or not w.done then
      if not w.done then new = new + 1 end
      l[#l + 1] = { (w.bn and w.show or Safe(w.show)) .. ": " .. Safe(w.text), "", dim = w.done, two = true }
    end
  end
  local last = W.Log.whispers[1]
  local btns = {}
  if last then
    for _, t in ipairs({ o.q1 or "On my way", o.q2 or "Give me 10 min" }) do
      if t ~= "" then btns[#btns + 1] = { Safe(t), function() return D.Reply(t, last) and "Sent" or "Not sent" end, key = "q" .. #btns } end
    end
    btns[#btns + 1] = { "Reply to " .. (last.bn and last.show or Safe(last.show)), leave(function() D.Whisper(last.who, last.bn and last.who) end) }
  end
  return { v = new > 0 and new .. " new" or "Nothing new", c = new > 0 and "acc", tv = tostring(new), tl = "Whispers", rows = l, btns = btns, warn = new > 0 }
end

-- ------------------------------------------------------------------ mail, auctions, cooldowns
W:On("MAIL_INBOX_UPDATE", function()
  local n = call(GetInboxNumItems)
  if type(n) ~= "number" then return end
  local c = W.Char()
  c.mail = { n = n, at = W.Now(), rows = {} }
  for i = 1, math.min(n, 6) do
    local _, _, from, subject, money, _, days = call(GetInboxHeaderInfo, i)
    c.mail.rows[i] = { from = tostring(from or "?"), sub = tostring(subject or ""), money = money or 0, ends = W.Now() + (days or 0) * 86400 }
  end
  W:Send("WM_DATA")
end)
function G.mail(o)
  local new = call(HasNewMail)
  local c, rows = W.Char(), {}
  if new then for i, who in ipairs({ call(GetLatestThreeSenders) }) do if type(who) == "string" then rows[#rows + 1] = { Safe(who), "New", c = GOLD } end end end
  if #rows == 0 and c.mail and c.mail.n > 0 then
    for _, m in ipairs(c.mail.rows) do
      local left = m.ends - W.Now()
      if left > 0 then rows[#rows + 1] = { Safe(m.from) .. (m.sub ~= "" and ": " .. Safe(m.sub) or ""), m.money > 0 and W.Money(m.money) or W.Lasts(left), c = m.money > 0 and GOLD or left < 3 * 86400 and WARN } end
    end
  end
  local n = c.mail and c.mail.n or 0
  local v = new and "New mail" or #rows > 0 and plural(n, "letter", "letters") or "No new mail"
  return { v = v, c = new and GOLD, s = not new and #rows > 0 and "As you left the mailbox" or nil, tv = new and "New" or #rows > 0 and tostring(n) or "0", tl = new and "Mail" or "Letters", rows = rows, warn = new and true or false,
    btns = { { "Find a mailbox", openEye("mailbox"), req = "EyeKneed" } } }
end
function G.auc(o, x)
  local l, sold, rows = W.Log.Since(0, "auc"), 0, {}
  for i, e in ipairs(l) do if e.b == "Sold" then sold = sold + 1 end rows[i] = { Safe(e.a), e.b, c = e.c } end
  return { v = sold > 0 and sold .. " sold" or #l > 0 and plural(#l, "message", "messages") or "Nothing sold yet", tv = tostring(sold), tl = "Sold", rows = rows, none = "What sells while you play shows here", warn = #l > 0 }
end
W:On("TRADE_SKILL_LIST_UPDATE", function()
  W.Throttle("cd", 1.5, function()
    local C = C_TradeSkillUI
    if not (C and C.GetRecipeCooldown) then return end
    if C.IsTradeSkillLinked and Plain(C.IsTradeSkillLinked()) or C.IsTradeSkillGuild and Plain(C.IsTradeSkillGuild()) then return end
    local c = W.Char()
    c.cds = type(c.cds) == "table" and c.cds or {}
    for _, id in ipairs(call(C.GetAllRecipeIDs) or {}) do
      local left = call(C.GetRecipeCooldown, id)
      if type(left) == "number" and left > 60 then
        local i = call(C.GetRecipeInfo, id)
        local n = type(i) == "table" and Plain(i.name)
        if type(n) == "string" and Plain(i.learned) then c.cds[n] = W.Now() + left end
      end
    end
    W:Send("WM_DATA")
  end)
end)
function G.cd(o)
  local l, ready = {}, 0
  for _, r in pairs(W.db.chars) do
    for n, at in pairs(type(r) == "table" and type(r.cds) == "table" and r.cds or {}) do
      if type(at) == "number" then
        if at <= W.Now() then ready = ready + 1 end
        l[#l + 1] = { r == W.Char() and n or n .. " (" .. tostring(r.name or "?"):match("^%S*") .. ")", at <= W.Now() and "Ready" or W.Lasts(at - W.Now()), c = at <= W.Now() and GOOD, at = at }
      end
    end
  end
  table.sort(l, function(a, b) if a.at ~= b.at then return a.at < b.at end return a[1] < b[1] end)
  return { title = "Profession cooldowns", v = #l == 0 and "None running" or ready .. " ready", c = ready > 0 and GOOD, tv = tostring(ready), tl = "Craft ready", rows = l, none = "Open a profession once to fill this", warn = ready > 0 }
end
function G.orders()
  local A = W.Addon("AltOrders")
  local l, rows = A and A.Steps and call(A.Steps.Build) or {}, {}
  if type(l) ~= "table" then l = {} end
  for i, e in ipairs(l) do rows[i] = { tostring(type(e) == "table" and e.title or "?"), "" } end
  return { title = "Work orders", v = #l == 0 and "Nothing to do" or plural(#l, "job", "jobs"), tv = tostring(#l), tl = "Orders", rows = rows, warn = #l > 0,
    btns = { { "Open orders", leave(function() if A then theirs(A.Window, "Show") end end) } } }
end

-- ------------------------------------------------------------------ raids, reputation
W:On("PLAYER_ENTERING_WORLD", function() if RequestRaidInfo then W.After(4, RequestRaidInfo) end if C_GuildInfo and C_GuildInfo.GuildRoster then W.After(3, C_GuildInfo.GuildRoster) end end)
W:On("UPDATE_INSTANCE_INFO", function()
  local c = W.Char()
  c.raids = type(c.raids) == "table" and c.raids or {}
  for i = 1, call(GetNumSavedInstances) or 0 do
    local n, _, reset, _, locked = call(GetSavedInstanceInfo, i)
    if type(n) == "string" and type(reset) == "number" then c.raids[n] = locked and reset > 0 and W.Now() + reset or 0 end
  end
  W:Send("WM_DATA")
end)
function G.lock()
  local l, n = {}, 0
  for name, at in pairs(W.Char().raids or {}) do
    local on = at > W.Now()
    if on then n = n + 1 end
    l[#l + 1] = { Safe(name), on and W.Lasts(at - W.Now()) or "Open", c = not on and GOOD, at = at }
  end
  table.sort(l, function(a, b) if a.at ~= b.at then return a.at < b.at end return a[1] < b[1] end)
  return { title = "Raid resets", v = n == 0 and "All open" or plural(n, "raid saved", "raids saved"), c = n == 0 and GOOD, tv = n == 0 and "Open" or tostring(n), tl = n == 0 and "Raids" or "Raids saved", rows = l, none = "You aren't saved to any raid" }
end
function G.raid(o)
  local h, m = tostring(o.rtime or ""):match("^%s*(%d%d?):(%d%d)%s*$")
  h, m = tonumber(h), tonumber(m)
  local name = Safe(o.rname and o.rname ~= "" and o.rname or "Raid")
  if not h or h > 23 or m > 59 then return { title = "Raid", v = "No raid set", s = "Set the day and time in the setup", tv = "-", tl = "Raid" } end
  local th, tm = now(o)
  local day = tonumber(date("%w"))                    -- 0 = Sunday
  if o.tz == "r" and C_DateAndTime then local t = call(C_DateAndTime.GetCurrentCalendarTime); if type(t) == "table" and Plain(t.weekday) then day = t.weekday - 1 end end
  local days = (o.days or ""):gsub("[^0-6]", "")
  local left
  for i = -1, 7 do
    if days == "" or days:find(tostring((day + i) % 7), 1, true) then
      local d = i * 1440 + h * 60 + m - (th * 60 + tm)
      if d > -180 then left = d break end               -- (it runs: said for three hours)
    end
  end
  left = left or 0
  local v = left <= 0 and "It has started" or "Starts in " .. W.Lasts(left * 60)
  local btns
  if o.post ~= "n" and left < 720 then
    local ch = o.post == "r" and "RAID" or "GUILD"
    local function say(t) return function()
      local f = C_ChatInfo and C_ChatInfo.SendChatMessage or _G.SendChatMessage
      if not f or C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and Plain(C_ChatInfo.InChatMessagingLockdown()) then return "Not sent" end
      W.Screen.OwnDoing(); return pcall(f, t, ch) and "Said" or "Not sent"
    end end
    btns = { { "I'm coming", say("I'm coming to the raid.") }, { "Running late", say("I'm running a bit late for the raid.") } }
  end
  return { title = left < 720 and "Raid tonight" or "Next raid", v = v, c = left <= 30 and WARN, s = name .. ", " .. clock(o, h, m), tv = left <= 0 and "Now" or W.Lasts(left * 60), tl = "Raid", btns = btns, warn = left <= 60 }
end
function G.rep()
  local d = C_Reputation and call(C_Reputation.GetWatchedFactionData)
  local n = type(d) == "table" and Plain(d.name)
  if not n or n == "" then return { title = "Reputation", v = "None tracked", vs = 32, s = "Show one as a bar in your reputation list", tv = "-", tl = "Reputation" } end
  local lo, hi, at, re = Plain(d.currentReactionThreshold) or 0, Plain(d.nextReactionThreshold) or 0, Plain(d.currentStanding) or 0, Plain(d.reaction)
  local p = hi > lo and (at - lo) / (hi - lo) or 1
  local word = re and _G["FACTION_STANDING_LABEL" .. re]
  return { title = "Reputation", v = n, vs = 32, bar = p, s = (word and word .. (hi > lo and ", " or "") or "") .. (hi > lo and ("%d of %d"):format(at - lo, hi - lo) or ""), tv = ("%d%%"):format(p * 100), tl = n }
end

-- ------------------------------------------------------------------ what happened
function G.missed(o, x)
  local l, rows = W.Log.Since(x.since or 0), {}
  for i, e in ipairs(l) do
    local t = date("*t", e.t)
    rows[i] = { e.a, e.b or "", c = e.c, t = clock({}, t.hour, t.min) }
    if e.k == "auc" then rows[i][1] = Safe(e.a) end
  end
  return { title = x.which ~= "login" and "While you were away" or "Since you logged in", v = #l == 0 and "Nothing yet" or plural(#l, "thing", "things"), tv = tostring(#l), tl = "Missed", rows = rows, warn = #l > 0 }
end
function G.session()
  local l = W.Char().last
  if not (l and l.dur) then return { title = "Last session", v = "None yet", tv = "-", tl = "Last session", none = "It is counted from today on" } end
  local g, rows = l.gold, {}
  if g then rows[1] = { "Gold", (g < 0 and "-" or "+") .. W.Money(g), c = g < 0 and WARN or GOOD } end
  rows[#rows + 1] = { "Quests done", tostring(l.quests or 0) }
  if l.best then rows[#rows + 1] = { "Best drop", Safe(l.best), c = ({ [2] = "#5bd75b", [3] = "#4f9dff", [4] = "#c08bff", [5] = "#ff9d3c" })[l.bestq] } end
  return { title = "Last session", v = W.Lasts(l.dur), tv = W.Lasts(l.dur), tl = "Last session", rows = rows }
end
function G.music() local n = W.Scene.TrackName(); return { title = W.Scene.playing and "Now playing" or "Music", v = n, vs = 28, wide = true, tv = n, ts = 21, tl = "Music" } end
function G.model() return { v = "" } end
G.mark = G.model

function D.Get(k, o, x)
  local p = W.Layouts.PIECES[k]
  if not W.Have(p.req) then return { missing = p.req, title = p.n, v = p.n, vs = 26, s = "Requires " .. p.req, tv = p.n, ts = 21, tl = "Requires " .. p.req, rows = {} } end
  local ok, d = pcall(G[k], o or {}, x or {})
  if not ok then W.report(d); d = { v = "?", tv = "?", tl = p.n } end
  if x and x.hide and W.Mask then d = W.Mask(k, d) end                     -- (a screen others can see: no names, gold or mail)
  d.title = d.title or p.n
  -- (words out of other addons: only text and numbers get drawn)
  local function word(v, or_) if type(v) == "string" or type(v) == "number" then return tostring(v) end return or_ end
  d.v, d.tv, d.s, d.tl = word(d.v, "?"), word(d.tv, "?"), word(d.s), word(d.tl, "")
  for _, r in ipairs(d.rows or {}) do r[1], r[2] = word(r[1], "?"), word(r[2], "") end
  return d
end
