-- High scores of the minigames (user 2026-12-27: "highscores that connect to others with the addons for specific flight paths"): a list
-- for each route and direction (everybody on it has about the same time in the air), for today and for all time. Guild, group and Battle.net
-- friends who have Welcome Mat tell each other theirs by addon messages; nothing else is sent. No drawing here.
-- On the ground (waiting for a raid, user 2026-12-29: "they have seperate highscores from the flight games") the games have lists of their own.
local W = WelcomeMat
local D = W.Data
local call = D.Call
local Z = {}
W.Scores = Z
Z.PREFIX = "WelcomeMatG"

-- w Sandworm (points), h Sinkhole (percent), f word search (seconds), m memory (tries), s sudoku of the day (seconds), d word of the day (tries; for all time the longest run of days)
Z.LOW = { f = true, m = true, s = true, d = true }
Z.ROUTED = { w = true, h = true, f = true, m = true }
-- what can be: anything else is thrown away
local CAN = { w = { 10, 60000 }, h = { 1, 100 }, f = { 8, 7200 }, m = { 6, 300 }, s = { 45, 36000 }, d = { 1, 6 } }
local MOST = { people = 300, routes = 60, msgs = 6 }
function Z.Better(code, a, b, all) if code == "d" and all then return a > b end if Z.LOW[code] then return a < b end return a > b end
local function sane(code, v, all)
  local c = CAN[code]
  if not c or type(v) ~= "number" or v ~= v or v ~= math.floor(v) then return false end
  if code == "d" and all then return v >= 1 and v <= 3000 end
  return v >= c[1] and v <= c[2]
end
function Z.Day() return math.floor(W.Now() / 86400) end                  -- (the same day for everybody, wherever they live)
function Z.DayLeft() return 86400 - W.Now() % 86400 end

-- ------------------------------------------------------------------ what is saved
-- W.db.games.scores[guid] = { n = name, c = class number, mine, a = { [code] = best }, t = { d = day, [code] = best }, r = { ["23>40"] = { [code] = best, at } },
--   g = { [code] = best on the ground }, gt = { d = day, [code] = best on the ground } }; a and t are the ones in the air (and of the word and the sudoku, which are the same anywhere)
local function games() return W.db.games end
local function first(n) return tostring(n or ""):match("^[^%-%s]+") end
local function routeOk(k) if type(k) ~= "string" then return false end local a, b = k:match("^(%d+)>(%d+)$"); return a and #a <= 5 and #b <= 5 or false end
local function cleanOne(e)
  if type(e) ~= "table" or type(e.n) ~= "string" then return nil end
  local o = { n = e.n:gsub("[%c|;,]", ""):sub(1, 60), c = tonumber(e.c), mine = e.mine == true or nil, at = tonumber(e.at) or 0, a = {}, t = {}, r = {}, g = {}, gt = {} }
  for k, v in pairs(type(e.g) == "table" and e.g or {}) do if Z.ROUTED[k] and sane(k, v) then o.g[k] = v end end
  if type(e.gt) == "table" and type(e.gt.d) == "number" then o.gt.d = e.gt.d; for k, v in pairs(e.gt) do if Z.ROUTED[k] and sane(k, v) then o.gt[k] = v end end end
  for k, v in pairs(type(e.a) == "table" and e.a or {}) do if sane(k, v, true) then o.a[k] = v end end
  if type(e.t) == "table" and type(e.t.d) == "number" then o.t.d = e.t.d; for k, v in pairs(e.t) do if k ~= "d" and k ~= "word" and sane(k, v) then o.t[k] = v end end if sane("d", e.t.word) then o.t.word = e.t.word end end
  for k, r in pairs(type(e.r) == "table" and e.r or {}) do
    if routeOk(k) and type(r) == "table" then
      local n = { at = tonumber(r.at) or 0 }
      for c, v in pairs(r) do if Z.ROUTED[c] and sane(c, v) then n[c] = v end end
      o.r[k] = n
    end
  end
  -- from 0.3.0, which knew one list for both. Yours: a best that no route has was made on the ground; one of today that can't be told
  -- apart is dropped. Those of others: only the routes stay, they tell the rest again themselves.
  if e.g == nil then
    for c in pairs(Z.ROUTED) do
      local top, was, now, there = nil, o.a[c], o.t[c], false
      for _, r in pairs(o.r) do if r[c] then if not top or Z.Better(c, r[c], top) then top = r[c] end there = there or r[c] == now end end
      o.a[c] = top
      if o.mine and was and was ~= top then o.g[c] = was end
      if not (o.mine and there) then o.t[c] = nil end
      if now and now == o.g[c] then o.gt.d = o.t.d; o.gt[c], o.t[c] = now, nil end
    end
  end
  if not o.mine then              -- (never more than is taken in from others)
    local l = {}
    for k in pairs(o.r) do l[#l + 1] = k end
    table.sort(l, function(a, b) if o.r[a].at ~= o.r[b].at then return o.r[a].at > o.r[b].at end return a < b end)
    for i = MOST.routes + 1, #l do o.r[l[i]] = nil end
  end
  return o
end
W:On("WM_DB", function()
  local g = type(W.db.games) == "table" and W.db.games or {}
  W.db.games = g
  for _, k in ipairs({ "scores", "hide", "names", "lost", "word", "find", "sud" }) do if type(g[k]) ~= "table" then g[k] = {} end end
  local ok = {}
  for id, e in pairs(g.scores) do if type(id) == "string" and id:find("^Player%-") then ok[id] = cleanOne(e) end end
  local far = {}
  for id, e in pairs(ok) do if not e.mine then far[#far + 1] = id end end
  table.sort(far, function(a, b) if ok[a].at ~= ok[b].at then return ok[a].at > ok[b].at end return a < b end)
  for i = MOST.people + 1, #far do ok[far[i]] = nil end
  g.scores = ok
  for i = #g.lost, 1, -1 do local l = g.lost[i]; if type(l) ~= "table" or type(l.n) ~= "string" or not Z.ROUTED[l.c or ""] or not routeOk(l.r) or type(l.v) ~= "number" then table.remove(g.lost, i) end end
  for id, n in pairs(g.names) do if type(id) ~= "number" or type(n) ~= "string" then g.names[id] = nil end end
  for _, k in ipairs({ "share", "toast" }) do if type(g[k]) ~= "boolean" then g[k] = true end end
end)
-- "today" of an entry: the word of the day has the letter of the day's number, so it goes under a name of its own
local function tkey(c) return c == "d" and "word" or c end
local function me()
  local id = (W.Char() and W.guid) or nil
  if not id then return nil end
  local e = games().scores[id]
  if not e then e = { a = {}, t = {}, r = {}, g = {}, gt = {} }; games().scores[id] = e end
  e.n, e.mine, e.at = W.MyName(), true, W.Now()
  local ok, _, _, class = pcall(UnitClass, "player")
  e.c = ok and W.Plain(class) or e.c
  return e, id
end
Z.Me = me

-- the route you are on (or were on last), when both ends are known
function Z.Route()
  local f = W.Facts and W.Facts.fly
  if f and f.fromId and f.toId then return f.fromId .. ">" .. f.toId end
  return nil
end
function Z.Air() return (W.Facts and W.Facts.fly or call(UnitOnTaxi, "player")) and true or false end
W:On("WM_FLY", function(f)
  if not (f.fromId and f.toId) then return end
  games().names[f.fromId], games().names[f.toId] = f.from, f.to
  games().last = f.fromId .. ">" .. f.toId
end)
function Z.RouteName(k)
  local a, b = tostring(k):match("^(%d+)>(%d+)$")
  if not a then return "No flight yet" end
  local n = games().names
  return W.Safe(n[tonumber(a)] or "?") .. " to " .. W.Safe(n[tonumber(b)] or "?")
end

-- ------------------------------------------------------------------ a score of yours -> what it is the best of: { route =, day =, all = }
-- ground = it wasn't played on a flight: its own lists
function Z.Add(code, v, route, run, ground)
  local e = me()
  local new = {}
  if not e then return new end
  if not sane(code, v) then new.no = true return new end               -- (a time the list doesn't take: its page says so)
  local out, day = {}, Z.Day()
  if e.t.d ~= day then e.t = { d = day } end
  if ground and Z.ROUTED[code] then
    if e.gt.d ~= day then e.gt = { d = day } end
    if not e.gt[code] or Z.Better(code, v, e.gt[code]) then e.gt[code] = v; new.day = true; out[#out + 1] = code .. "y:" .. v end
    if not e.g[code] or Z.Better(code, v, e.g[code]) then e.g[code] = v; new.all = true; out[#out + 1] = code .. "x:" .. v end
    if #out > 0 then Z.Tell(out) end
    return new
  end
  local k = tkey(code)
  if not e.t[k] or Z.Better(code, v, e.t[k]) then e.t[k] = v; new.day = true; out[#out + 1] = code .. (Z.ROUTED[code] and "p:" or "t:") .. v end
  local all = code == "d" and run or code ~= "d" and v or nil
  if all and sane(code, all, true) and (not e.a[code] or Z.Better(code, all, e.a[code], true)) then e.a[code] = all; new.all = true; out[#out + 1] = code .. (Z.ROUTED[code] and "o:" or "a:") .. all end
  if route and routeOk(route) and Z.ROUTED[code] then
    local r = e.r[route]
    if not r then r = {}; e.r[route] = r end
    r.at = W.Now()
    if not r[code] or Z.Better(code, v, r[code]) then r[code] = v; new.route = true; out[#out + 1] = code .. route .. ":" .. v end
  end
  if #out > 0 then Z.Tell(out) end
  return new
end

-- ------------------------------------------------------------------ who is who
local sets = { t = -100 }
local function who()
  if GetTime() - sets.t < 8 and GetTime() >= sets.t then return sets end
  local s = { t = GetTime(), guild = {}, friends = {}, group = {}, names = {} }
  if call(IsInGuild) then
    for i = 1, math.min(call(GetNumGuildMembers) or 0, 1000) do
      local r = { pcall(GetGuildRosterInfo, i) }
      local n, on, g = W.Plain(r[2]), W.Plain(r[10]), W.Plain(r[18])
      if g then s.guild[g] = n and first(n) or "" end
      if n and on and g ~= W.guid then s.names[#s.names + 1] = n:match("^[^%-%s]+") end
    end
  end
  for i = 1, C_FriendList and call(C_FriendList.GetNumFriends) or 0 do
    local f = call(C_FriendList.GetFriendInfoByIndex, i)
    if type(f) == "table" then
      if W.Plain(f.guid) then s.friends[W.Plain(f.guid)] = true end
      if W.Plain(f.connected) and W.Plain(f.name) then s.names[#s.names + 1] = W.Plain(f.name):match("^[^%-%s]+") end
    end
  end
  for _, f in ipairs(Z.Online()) do if f.guid then s.friends[f.guid] = true end if f.name then s.names[#s.names + 1] = f.name:match("^[^%-%s]+") end end
  local raid = call(IsInRaid)
  for i = 1, raid and 40 or 4 do local u = (raid and "raid" or "party") .. i; local g = call(UnitGUID, u); if g then s.group[g] = first(call(UnitName, u)) or "" end end
  sets = s
  return s
end
-- Battle.net friends who play this game right now
function Z.Online()
  local l = {}
  for i = 1, C_BattleNet and math.min(call(BNGetNumFriends) or 0, 200) or 0 do
    local a = call(C_BattleNet.GetFriendAccountInfo, i)
    local g = type(a) == "table" and a.gameAccountInfo
    if type(g) == "table" and W.Plain(g.isOnline) and W.Plain(g.clientProgram) == (BNET_CLIENT_WOW or "WoW") and W.Plain(g.gameAccountID)
      and (W.Plain(g.wowProjectID) == nil or WOW_PROJECT_ID == nil or W.Plain(g.wowProjectID) == WOW_PROJECT_ID) then
      l[#l + 1] = { id = W.Plain(g.gameAccountID), guid = W.Plain(g.playerGuid), name = W.Plain(g.characterName) }
    end
  end
  return l
end
-- first names for those the computer plays: people you know who are online, else made-up ones. hide = a screen others can see
local MADE = { "Velda", "Ossin", "Karga", "Borin", "Mirren", "Tolvar" }
function Z.Names(n, hide)
  local l, seen, out = {}, { [select(2, W.MyName())] = true }, {}
  if not hide then for _, x in ipairs(who().names) do if x and x ~= "" and not seen[x] then seen[x] = true; l[#l + 1] = W.Safe(x) end end end
  while #out < n and #l > 0 do out[#out + 1] = table.remove(l, math.random(#l)) end
  for _, x in ipairs(MADE) do if #out < n and not seen[x] then out[#out + 1] = x end end
  while #out < n do out[#out + 1] = "Player " .. #out + 1 end
  return out
end

-- ------------------------------------------------------------------ the lists
local function value(e, code, scope, route)
  if scope == "route" then local r = route and e.r[route]; return r and r[code] end
  if scope == "gday" then return e.gt.d == Z.Day() and e.gt[code] or nil end
  if scope == "gall" then return e.g[code] end
  if scope == "day" then return e.t.d == Z.Day() and e.t[tkey(code)] or nil end
  return e.a[code]
end
-- scope = "route" | "day" | "all" (in the air) | "gday" | "gall" (on the ground), with = "guild" | "friends" | "group" -> { { id, n, v, me } ... }, the best first
function Z.List(code, scope, with, route)
  local l, s = {}, who()
  local _, mine = me()
  for id, e in pairs(games().scores) do
    if (e.mine or s[with] and s[with][id]) and not games().hide[id] then
      local v = value(e, code, scope, route)
      if v then l[#l + 1] = { id = id, n = id == mine and "You" or W.Safe(e.n:match("^%S+") or e.n), v = v, me = id == mine, mine = e.mine, c = e.c } end
    end
  end
  table.sort(l, function(a, b) if a.v ~= b.v then return Z.Better(code, a.v, b.v, scope == "all") end if a.me ~= b.me then return a.me and true or false end if a.n ~= b.n then return a.n < b.n end return a.id < b.id end)
  return l
end
-- the best you ever did, wherever it was
function Z.Top(code)
  local e = me()
  local a, g = e and e.a[code], e and e.g[code]
  return a and g and (Z.Better(code, a, g) and a or g) or a or g
end
-- who you play against by yourself: your group on the ground, once somebody in it has scores (of this game); else your guild
function Z.With(code)
  if not Z.Air() and call(IsInGroup) then
    local s = who()
    for id in pairs(s.group) do local e = games().scores[id]; if e and not e.mine and not games().hide[id] and (code and e.g[code] or not code and next(e.g)) then return "group" end end
  end
  return "guild"
end
-- the routes you have flown with a score on them, the last ones first -> { { r, at } ... }
function Z.Routes()
  local l, seen = {}, {}
  for _, e in pairs(games().scores) do if e.mine then for k, r in pairs(e.r) do if not seen[k] then seen[k] = { r = k, at = 0 }; l[#l + 1] = seen[k] end seen[k].at = math.max(seen[k].at, r.at or 0) end end end
  local now = Z.Route() or games().last
  if routeOk(now) then if not seen[now] then seen[now] = { r = now, at = 0 }; l[#l + 1] = seen[now] end if Z.Route() then seen[now].at = math.huge end end
  table.sort(l, function(a, b) if a.at ~= b.at then return a.at > b.at end return a.r < b.r end)
  return l
end
function Z.Hide(id, on)
  if on then games().hide[id] = (games().scores[id] or {}).n or "?" else games().hide[id] = nil end
  for i = #games().lost, 1, -1 do if games().lost[i].id == id then table.remove(games().lost, i) end end
end

-- ------------------------------------------------------------------ sending: never in a fight, one short message about every second
local queue, ticking = {}, false
local function locked() return W.InCombat() or C_ChatInfo and call(C_ChatInfo.InChatMessagingLockdown) == true end
local function send(q)
  local ok, r
  if q.ch == "BN" then
    local f = C_BattleNet and C_BattleNet.SendGameData or _G.BNSendGameData
    if not f then return 0 end
    ok, r = pcall(f, q.to, Z.PREFIX, q.t)
  else
    if q.ch == "GUILD" and not call(IsInGuild) or q.ch == "GROUP" and not call(IsInGroup) then return 0 end
    local ch = q.ch == "GROUP" and (call(IsInGroup, LE_PARTY_CATEGORY_INSTANCE or 2) and "INSTANCE_CHAT" or call(IsInRaid) and "RAID" or "PARTY") or q.ch
    local f = C_ChatInfo and C_ChatInfo.SendAddonMessage
    if not f then return 0 end
    ok, r = pcall(f, Z.PREFIX, q.t, ch)
  end
  r = W.Plain(r)
  return ok and (type(r) == "number" and r or 0) or 9
end
local function tick()
  ticking = false
  if not games().share then wipe(queue) end                              -- (turned off: what still waited isn't sent either)
  if #queue == 0 then return end
  local wait = 1.2
  if locked() then wait = 10
  else
    local r = send(queue[1])
    -- (3, 8: too quick; 11: not here, not now. Anything else is said once and forgotten)
    if r == 3 or r == 8 then wait = 6 elseif r == 11 then wait = 20 else table.remove(queue, 1) end
  end
  if #queue > 0 then ticking = true; W.After(wait, tick) end
end
local function put(ch, t, to)
  if not games().share or #queue >= 120 then return end
  for _, q in ipairs(queue) do if q.ch == ch and q.to == to and q.t == t then return end end
  queue[#queue + 1] = { ch = ch, t = t, to = to }
  if not ticking then ticking = true; W.After(.5, tick) end
end
Z.Queue = function() return queue end
-- (1 = all there is to say, 2 = just now)
local function head(now)
  local e, id = me()
  if not e then return nil end
  return ("%d;%s;%s;%s;%d;"):format(now and 2 or 1, id, e.n:gsub("[%c|;,]", ""):sub(1, 48), e.c or 0, Z.Day())
end
local function pack(l, most, new)
  local h, out, now = head(new), {}, ""
  if not h then return out end
  for _, x in ipairs(l) do
    if #h + #now + #x + 1 > 250 then out[#out + 1] = h .. now; now = "" end
    if #out >= most then return out end
    now = now == "" and x or now .. "," .. x
  end
  if now ~= "" then out[#out + 1] = h .. now end
  return out
end
local known = {}                         -- Battle.net friends who have the addon (they spoke first): [game account] = GetTime()
-- all of yours: the ones for all time, today's, then the routes, the last flown first
local function all()
  local e, l = me(), {}
  if not e then return l end
  for c, v in pairs(e.a) do l[#l + 1] = c .. (Z.ROUTED[c] and "o:" or "a:") .. v end
  if e.t.d == Z.Day() then for c in pairs(CAN) do local v = e.t[tkey(c)]; if v then l[#l + 1] = c .. (Z.ROUTED[c] and "p:" or "t:") .. v end end end
  for c, v in pairs(e.g) do l[#l + 1] = c .. "x:" .. v end
  if e.gt.d == Z.Day() then for c in pairs(Z.ROUTED) do if e.gt[c] then l[#l + 1] = c .. "y:" .. e.gt[c] end end end
  local rs = {}
  for k, r in pairs(e.r) do rs[#rs + 1] = { k, r } end
  table.sort(rs, function(a, b) return (a[2].at or 0) > (b[2].at or 0) end)
  for _, r in ipairs(rs) do for c in pairs(Z.ROUTED) do if r[2][c] then l[#l + 1] = c .. r[1] .. ":" .. r[2][c] end end end
  return l
end
local function tellAll(ch, to) for _, t in ipairs(pack(all(), MOST.msgs)) do put(ch, t, to) end end
-- new ones: collected for a few seconds
local fresh = {}
function Z.Tell(l)
  for _, x in ipairs(l) do local k = x:match("^(.-):"); fresh[k] = x end
  W.Throttle("wmscores", 4, function()
    local o = {}
    for _, x in pairs(fresh) do o[#o + 1] = x end
    table.sort(o); fresh = {}
    local on = {}
    if next(known) then for _, f in ipairs(Z.Online()) do on[f.id] = true end end
    for _, t in ipairs(pack(o, 3, true)) do
      if call(IsInGuild) then put("GUILD", t) end
      if call(IsInGroup) then put("GROUP", t) end
      for id in pairs(known) do if on[id] then put("BN", t, id) else known[id] = nil end end
    end
  end)
end
-- somebody asks: everybody answers after a moment of its own, to one place at most once in 15 minutes
local said, owed = {}, {}
local function answer(ch, to)
  local k = ch .. tostring(to or "")
  if owed[k] or not games().share then return end
  local mark = {}                 -- (another group since: this answer is off, see below)
  owed[k] = mark
  W.After(math.max(math.random(20, 200) / 10, (said[k] or -900) + 900 - GetTime()), function() if owed[k] ~= mark then return end owed[k] = nil; said[k] = GetTime(); tellAll(ch, to) end)
end

-- ------------------------------------------------------------------ hearing
local function count() local n = 0; for _, e in pairs(games().scores) do if not e.mine then n = n + 1 end end return n end
local function room()              -- (too many people: the one not heard of the longest goes)
  if count() < MOST.people then return end
  local s, old, was, at = who()   -- (those you don't know any more go first)
  for id, e in pairs(games().scores) do
    if not e.mine then
      local k, t = (s.guild[id] or s.friends[id] or s.group[id]) and 1 or 0, e.at or 0
      if not old or k < was or k == was and t < at then old, was, at = id, k, t end
    end
  end
  if old then games().scores[old] = nil end
end
local function lead(code, route, but)       -- were you the best of all you know there?
  local _, mine = me()
  local m = mine and games().scores[mine].r[route]
  local v = m and m[code]
  if not v then return nil end
  for id, e in pairs(games().scores) do local r = id ~= mine and id ~= but and not games().hide[id] and e.r[route]; if r and r[code] and Z.Better(code, r[code], v) then return nil end end
  return v
end
function Z.Hear(text, from, bn)
  if type(text) ~= "string" or #text > 300 then return end
  if text == "Q1" then
    if bn then known[bn] = GetTime(); answer("BN", bn) elseif from then answer(from.ch) end
    return
  end
  local new, id, name, class, day, rest = text:match("^([12]);(Player%-%d+%-%x+);([^;]*);(%d+);(%d+);(.*)$")
  if not id or #id > 40 or name == "" or name:find("[%c|,]") then return end
  local _, mine = me()
  if id == mine or games().scores[id] and games().scores[id].mine then return end
  -- nobody speaks for somebody else: the character has to be in your guild or group under the name that sent it, or be the one your
  -- Battle.net friend plays right now
  if from then
    if first(from.name) ~= first(name) then return end
    local s = who()
    local is = (from.ch == "GUILD" and s.guild or s.group)[id]
    if not is or is ~= "" and is ~= first(name) then return end
  else
    local g = C_BattleNet and C_BattleNet.GetGameAccountInfoByID and call(C_BattleNet.GetGameAccountInfoByID, bn)
    if type(g) ~= "table" or W.Plain(g.playerGuid) ~= id then return end
  end
  local ok, _, _, _, _, _, real = pcall(GetPlayerInfoByGUID, id)
  real = ok and W.Plain(real)
  if type(real) == "string" and real ~= "" and first(real) ~= first(name) then return end
  if bn and not known[bn] then known[bn] = GetTime(); answer("BN", bn) end
  local e = games().scores[id]
  local met = e ~= nil
  if not e then room(); e = { a = {}, t = {}, r = {}, g = {}, gt = {} }; games().scores[id] = e end
  e.n, e.c, e.at = name:sub(1, 60), tonumber(class), W.Now()
  day = tonumber(day)
  local n = 0
  for _ in pairs(e.r) do n = n + 1 end
  for x in rest:gmatch("[^,]+") do
    local code, where, v = x:match("^(%l)([%d>atopxy]+):(%d+)$")
    v = tonumber(v)
    -- o, p = the best and today's in the air, x, y = on the ground. (a and t of these games come from 0.3.0, which put both together: not taken)
    if code and (where == "a" or where == "t") and Z.ROUTED[code] then code = nil
    elseif code and (where == "o" or where == "p") then where = Z.ROUTED[code] and (where == "o" and "a" or "t") or "" end
    if code and where == "a" then if sane(code, v, true) then e.a[code] = v end
    elseif code and where == "x" then if Z.ROUTED[code] and sane(code, v) then e.g[code] = v end
    elseif code and where == "y" then
      if Z.ROUTED[code] and sane(code, v) and day == Z.Day() then if e.gt.d ~= day then e.gt = { d = day } end e.gt[code] = v end
    elseif code and where == "t" then
      if sane(code, v) and day == Z.Day() then if e.t.d ~= day then e.t = { d = day } end e.t[tkey(code)] = v end
    elseif code and routeOk(where) and Z.ROUTED[code] and sane(code, v) then
      local r = e.r[where]
      if not r then
        if n >= MOST.routes then
          local old
          for k, o in pairs(e.r) do if not old or (o.at or 0) < (e.r[old].at or 0) then old = k end end
          e.r[old] = nil; n = n - 1
        end
        r = {}; e.r[where] = r; n = n + 1
      end
      if (not r[code] or Z.Better(code, v, r[code])) then
        local had = lead(code, where, id)
        if (met or new == "2") and had and Z.Better(code, v, had) and not (r[code] and Z.Better(code, r[code], had)) and not games().hide[id] then
          for i = #games().lost, 1, -1 do local o = games().lost[i]; if o.r == where and o.c == code then table.remove(games().lost, i) end end
          table.insert(games().lost, 1, { n = W.Safe(first(name)), id = id, c = code, r = where, v = v, at = W.Now() })
          while #games().lost > 10 do table.remove(games().lost) end
        end
        r[code], r.at = v, W.Now()
      end
    end
  end
  W:Send("WM_SCORES")
end
W:On("CHAT_MSG_ADDON", function(prefix, text, ch, sender)
  if W.Plain(prefix) ~= Z.PREFIX or not W.db then return end
  text, ch, sender = W.Plain(text), W.Plain(ch), W.Plain(sender)
  if not text or not sender or not (ch == "GUILD" or ch == "PARTY" or ch == "RAID" or ch == "INSTANCE_CHAT") then return end
  Z.Hear(text, { ch = ch == "GUILD" and "GUILD" or "GROUP", name = sender })
end)
W:On("BN_CHAT_MSG_ADDON", function(prefix, text, _, sender)
  if W.Plain(prefix) ~= Z.PREFIX or not W.db then return end
  text, sender = W.Plain(text), W.Plain(sender)
  if text and sender then Z.Hear(text, nil, sender) end
end)
-- (the list of the guild is only there once somebody asks for it)
function Z.Roster() if call(IsInGuild) and C_GuildInfo and C_GuildInfo.GuildRoster then pcall(C_GuildInfo.GuildRoster) end end
W:On("GUILD_ROSTER_UPDATE", function() sets.t = -100 end)
-- hello: a while after logging in, and when you join a group
local hello, grouped
W:On("PLAYER_ENTERING_WORLD", function(login, reload)
  if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then pcall(C_ChatInfo.RegisterAddonMessagePrefix, Z.PREFIX) end
  if hello or not (login or reload) then return end
  hello = true
  grouped = call(IsInGroup) and true or false
  W.After(15, Z.Roster)
  W.After(math.random(25, 60), function()
    if not games().share then return end
    if call(IsInGuild) then put("GUILD", "Q1"); answer("GUILD") end
    if call(IsInGroup) then put("GROUP", "Q1"); answer("GROUP") end
    for i, f in ipairs(Z.Online()) do if i <= 20 then put("BN", "Q1", f.id) end end
  end)
end)
W:On("GROUP_ROSTER_UPDATE", function()
  local now = call(IsInGroup) and true or false
  sets.t = -100
  if now and not grouped and hello then said.GROUP, owed.GROUP = nil, nil; W.After(math.random(3, 9), function() if call(IsInGroup) then put("GROUP", "Q1"); answer("GROUP") end end) end
  grouped = now
end)
