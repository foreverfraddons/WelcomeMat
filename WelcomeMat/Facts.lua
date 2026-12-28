-- What the pieces since 0.2 know: ForeverDB's data (another addon, loaded only when a piece wants it), your levels, the gold of each
-- day, flights, professions, the time you spent in a zone. Nothing here draws.
local W = WelcomeMat
local L, D = W.Layouts, W.Data
local call = D.Call
local F = {}
W.Facts = F
local bit = function(m, i) return type(m) ~= "number" or m <= 0 or math.floor(m / 2 ^ (i - 1)) % 2 == 1 end      -- (race masks go past 32 bits)

-- ------------------------------------------------------------------ ForeverDB
local has
function F.Has()
  if type(_G.ForeverDB) == "table" and _G.ForeverDB.quest then return true end
  if has == nil then
    local A = C_AddOns or {}
    local there = call(A.DoesAddOnExist, "ForeverDB")
    if there == nil then local n, _, _, _, why = call(A.GetAddOnInfo or _G.GetAddOnInfo, "ForeverDB"); there = n ~= nil and why ~= "MISSING" end
    local on = call(A.GetAddOnEnableState or _G.GetAddOnEnableState, "ForeverDB", call(UnitName, "player"))
    if on == 0 then on = call(A.GetAddOnEnableState or _G.GetAddOnEnableState, "ForeverDB") end        -- (names with a surname: asked without one too)
    has = there and on ~= 0 or false
  end
  return has
end
-- the data itself; nil in a fight, or when it can't be loaded
local failed
function F.DB()
  local db = _G.ForeverDB
  if type(db) == "table" and db.quest then return db end
  if failed or not F.Has() or W.InCombat() then return nil end
  local ok = call((C_AddOns or {}).LoadAddOn or _G.LoadAddOn, "ForeverDB")
  db = _G.ForeverDB
  if type(db) == "table" and db.quest then return db end
  if ok == false then failed = true end
end
local function me() local _, _, race = call(UnitRace, "player"); local _, file, class = call(UnitClass, "player"); return race or 0, class or 0, file or "WARRIOR" end
local function side() return call(UnitFactionGroup, "player") == "Alliance" and "Alliance" or "Horde" end
local function done(q) local C = C_QuestLog; return call(C and C.IsQuestFlaggedCompleted, q) and true or false end
local function inLog(q) local C = C_QuestLog; local on = call(C and C.IsOnQuest, q); return on and true or false end
F.QuestDone, F.QuestOn = done, inLog
local function list(v) if type(v) == "table" then return v elseif v then return { v } end return {} end
-- could you take this quest now (at this level)?
local function side2() return side() == "Alliance" and "H" or "A" end
function F.ForMe(db, q)
  local r, x, fl = db.quest[q], db.qx and db.qx[q], db.qflag and db.qflag[q]
  if type(r) ~= "table" then return false end
  if type(fl) == "string" and (fl:find("[une]") or fl:find(side2(), 1, true) and not fl:find(side2() == "H" and "A" or "H", 1, true)) then return false end
  local race, class = me()
  return not x or (bit(x[1], race) and bit(x[2], class))
end
function F.CanDo(db, q, lvl)
  local r, x = db.quest[q], db.qx and db.qx[q] or {}
  if not F.ForMe(db, q) or (r[3] or 0) > lvl or done(q) or inLog(q) then return false end
  for _, p in ipairs(list(x[4])) do if not done(p) then return false end end
  local one = list(x[3])
  if #one > 0 then local ok = false; for _, p in ipairs(one) do ok = ok or done(p) end if not ok then return false end end
  for _, p in ipairs(list(x[5])) do if done(p) or inLog(p) then return false end end
  for _, k in ipairs({ 6, 17 }) do for _, p in ipairs(list(x[k])) do if done(p) or k == 6 and inLog(p) then return false end end end      -- (only leads to a quest you did)
  if x[14] then return false end                                         -- (a profession quest: not everybody's)
  return true
end

-- which dungeons, for which level: from the quests that lead into them (a quarter of them easier, a quarter harder than that)
local NOT = {}
for n in ("Warsong Gulch|Arathi Basin|Alterac Valley|Deeprun Tram|Naxxramas|Onyxia's Lair|Zul'Gurub|Molten Core|Blackwing Lair|Hyjal Summit|Ruins of Ahn'Qiraj|Temple of Ahn'Qiraj"):gmatch("[^|]+") do NOT[n] = true end
local dungeons
function F.Dungeons()
  local db = F.DB()
  if not db then return end
  if dungeons then return dungeons end
  local by = {}
  for q, x in pairs(db.qx) do
    local d = type(x) == "table" and x[11] and db.dng[x[11]]
    local r = db.quest[q]
    if d and type(r) == "table" and (r[2] or 0) > 0 and not NOT[d[1]] and F.ForMe(db, q) then
      local e = by[d[1]] or { n = d[1], q = {}, l = {} }
      by[d[1]] = e
      e.q[#e.q + 1], e.l[#e.l + 1] = q, r[2]
    end
  end
  dungeons = {}
  for _, e in pairs(by) do
    table.sort(e.l)
    e.lo, e.hi = e.l[math.ceil(#e.l / 4)], e.l[math.ceil(#e.l * .75)]
    dungeons[#dungeons + 1] = e
  end
  table.sort(dungeons, function(a, b) if a.lo ~= b.lo then return a.lo < b.lo end return a.n < b.n end)
  return dungeons
end
-- { n, lo, hi, open = quests to pick up now, on = in your log, left = levels to go }: those that fit, the best first
function F.DungeonsFor(lvl)
  local all = F.Dungeons()
  if not all then return end
  local db, o = F.DB(), {}
  for _, e in ipairs(all) do
    if e.hi >= lvl - 4 and e.lo <= lvl + 7 then
      local r = { n = e.n, lo = e.lo, hi = e.hi, open = 0, on = 0, left = math.max(0, e.lo - 1 - lvl) }
      for _, q in ipairs(e.q) do if inLog(q) then r.on = r.on + 1 elseif F.CanDo(db, q, lvl) then r.open = r.open + 1 end end
      r.far = math.abs((e.lo + e.hi) / 2 - lvl)
      o[#o + 1] = r
    end
  end
  table.sort(o, function(a, b)
    if (a.left > 0) ~= (b.left > 0) then return a.left == 0 end
    if a.left ~= b.left then return a.left < b.left end
    if a.far ~= b.far then return a.far < b.far end
    return a.n < b.n
  end)
  return o
end
-- quests in a row you can start now: { n = title, steps, new = only since this level, best = quality of the best reward }
local rewards
local function best(db, q)
  if not rewards then
    rewards = {}
    for item, l in pairs(db.rew or {}) do
      local r = db.item[item]
      if type(r) == "table" then for _, k in ipairs(type(l) == "table" and l or {}) do if type(k) == "number" and (rewards[k] or 0) < (r[2] or 0) then rewards[k] = r[2] end end end
    end
  end
  return rewards[q] or 0
end
local starts
function F.Chains(lvl)
  local db = F.DB()
  if not db then return end
  if not starts then
    starts = {}
    local before = {}
    for q, x in pairs(db.qx) do if type(x) == "table" and x[7] then before[x[7]] = true end end
    for q, x in pairs(db.qx) do
      if type(x) == "table" and x[7] and not before[q] and F.ForMe(db, q) then
        local n, at, seen, top = 1, x[7], { [q] = true }, best(db, q)
        while at and not seen[at] and n < 40 do seen[at] = true; n = n + 1; top = math.max(top, best(db, at)); at = db.qx[at] and db.qx[at][7] end
        if n >= 4 then starts[#starts + 1] = { q = q, steps = n, best = top, n = tostring(db.quest[q][1]), min = db.quest[q][3] or 0, lvl = db.quest[q][2] or 0 } end
      end
    end
  end
  local o, seen = {}, {}
  for _, c in ipairs(starts) do
    if c.min <= lvl and (c.lvl <= 0 or c.lvl >= lvl - 6) and not seen[c.n] and F.CanDo(db, c.q, lvl) then seen[c.n] = true; o[#o + 1] = { n = c.n, steps = c.steps, best = c.best, new = c.min == lvl } end
  end
  table.sort(o, function(a, b)
    if a.new ~= b.new then return a.new end
    if a.best ~= b.best then return a.best > b.best end
    if a.steps ~= b.steps then return a.steps > b.steps end
    return a.n < b.n
  end)
  return o
end
-- what your class trainer has new for a level: { { name, copper } }, what it costs together
local spells = {}
function F.Spells(lvl)
  local db = F.DB()
  if not db then return end
  if spells[lvl] then return spells[lvl][1], spells[lvl][2] end
  local _, class = me()
  local seen, o, sum = {}, {}, 0
  local function add(n, c) if type(n) == "string" and not seen[n] then seen[n] = true; o[#o + 1] = { n, tonumber(c) or 0 }; sum = sum + (tonumber(c) or 0) end end
  local spf = db.spf or {}
  -- (what players saw at the trainer first, then the databases')
  for npc, c in pairs(spf.ClassTrainers or {}) do if c == class then for n, r in pairs(db.trn and db.trn[npc] or {}) do if type(r) == "table" and r[2] == lvl then add(n, r[1]) end end end end
  if #o == 0 then
    for _, t in pairs(db.trainer or {}) do
      if type(t) == "table" and t.t == 0 and t.cl == class then for s, r in pairs(t.s or {}) do if type(r) == "table" and r[4] == lvl then add(db.tspell and db.tspell[s] and db.tspell[s].n or tostring(s), r[1]) end end end
    end
  end
  table.sort(o, function(a, b) return a[1] < b[1] end)
  spells[lvl] = { o, sum }
  return o, sum
end

-- ------------------------------------------------------------------ gear that has become better than yours
local CAN = {            -- armour (most a class can wear, from which level) and weapon kinds: 0 axe 1 axe2 2 bow 3 gun 4 mace 5 mace2 6 polearm 7 sword 8 sword2 10 staff 13 fist 15 dagger 16 thrown 18 crossbow 19 wand
  WARRIOR = { 3, 4, "0 1 2 3 4 5 6 7 8 10 13 15 16 18", true }, PALADIN = { 3, 4, "0 1 4 5 6 7 8", true }, HUNTER = { 2, 3, "0 1 2 3 6 7 8 10 13 15 16 18" }, ROGUE = { 2, 2, "2 3 4 7 13 15 16 18" },
  PRIEST = { 1, 1, "4 10 15 19" }, SHAMAN = { 2, 3, "0 1 4 5 10 13 15", true }, MAGE = { 1, 1, "7 10 15 19" }, WARLOCK = { 1, 1, "7 10 15 19" }, DRUID = { 2, 2, "4 5 10 13 15" },
}
local SLOT = { [1] = 1, [2] = 2, [3] = 3, [5] = 5, [20] = 5, [6] = 6, [7] = 7, [8] = 8, [9] = 9, [10] = 10, [16] = 15, [14] = 17, [23] = 17, [13] = 16, [21] = 16, [17] = 16, [22] = 17, [15] = 18, [25] = 18, [26] = 18, [11] = 11, [12] = 13 }
local INV = { INVTYPE_HEAD = 1, INVTYPE_NECK = 2, INVTYPE_SHOULDER = 3, INVTYPE_CHEST = 5, INVTYPE_ROBE = 5, INVTYPE_WAIST = 6, INVTYPE_LEGS = 7, INVTYPE_FEET = 8, INVTYPE_WRIST = 9, INVTYPE_HAND = 10, INVTYPE_CLOAK = 15, INVTYPE_SHIELD = 17,
  INVTYPE_HOLDABLE = 17, INVTYPE_WEAPON = 16, INVTYPE_WEAPONMAINHAND = 16, INVTYPE_2HWEAPON = 16, INVTYPE_WEAPONOFFHAND = 17, INVTYPE_RANGED = 18, INVTYPE_THROWN = 18, INVTYPE_RANGEDRIGHT = 18, INVTYPE_FINGER = 11, INVTYPE_TRINKET = 13 }
function F.CanWear(class, sub, lvl)
  local _, _, file = me()
  local c = CAN[file]
  if not c then return false end
  if class == 4 then
    if sub == 0 then return true elseif sub == 6 then return c[4] == true end
    return type(sub) == "number" and sub <= (lvl >= 40 and c[2] or c[1])
  end
  return class == 2 and (" " .. c[3] .. " "):find(" " .. tostring(sub) .. " ", 1, true) ~= nil
end
local function info(link)
  if not link or not C_Item then return end
  local name, _, q, il, min, _, _, _, loc, _, _, class, sub = call(C_Item.GetItemInfo, link)
  local real = call(C_Item.GetDetailedItemLevelInfo, link)
  return name, q, real or il, min, loc, class, sub
end
-- how good is what you wear there (rings and trinkets: the worse of the two); nil = the game doesn't say yet
local function worn(slot)
  local function one(s) local l = call(GetInventoryItemLink, "player", s); if not l then return 0 end local _, _, il = info(l); return il end
  local a = one(slot)
  if slot ~= 11 and slot ~= 13 then
    -- (a two-handed one is in the off hand's place too)
    if slot == 17 and a == 0 then local l = call(GetInventoryItemLink, "player", 16); local _, _, il, _, loc = info(l); if loc == "INVTYPE_2HWEAPON" then return il end end
    return a
  end
  local b = one(slot + 1)
  return a and b and math.min(a, b)
end
-- { { n, how = "bag"/"quest"/"vendor", plus = item levels, q = quality, cost } }, the best of each kind first
function F.Upgrades(lvl)
  local o, best = {}, {}
  local C = C_Container
  for b = 0, 4 do
    for s = 1, C and call(C.GetContainerNumSlots, b) or 0 do
      local i = call(C.GetContainerItemInfo, b, s)
      local link = type(i) == "table" and W.Plain(i.hyperlink)
      if link then
        local n, q, il, min, loc, class, sub = info(link)
        local at = INV[loc or ""]
        if n and at and (q or 0) >= 2 and (min or 0) <= lvl and F.CanWear(class, sub, lvl) then
          local have = worn(at)
          if have and il and il > have and (not best[at] or il > best[at].il) then best[at] = { n = n, how = "bag", plus = il - have, il = il, q = q } end
        end
      end
    end
  end
  for _, e in pairs(best) do o[#o + 1] = e end
  local db = F.DB()
  if db then
    -- quests you can do now, with something better at the end
    local quests, sale = {}, {}
    local race, cl = me()
    local foe = side() == "Horde" and "A" or "H"
    local function sells(l) for k, v in pairs(type(l) == "table" and l or {}) do local n = type(v) == "number" and v or type(v) == "table" and v[1] or k; if not db.nfac or db.nfac[n] ~= foe then return true end end return false end
    for id, l in pairs(db.rew or {}) do
      local r = db.item[id]
      local at = type(r) == "table" and SLOT[r[7] or 0]
      if at and (r[2] or 0) >= 2 and (r[3] or 0) <= lvl and (r[4] or 0) >= lvl - 8 and bit(r[9], cl) and F.CanWear(r[5], r[6], lvl) then
        local have = worn(at)
        if have and r[4] > have and (not quests[at] or r[4] > quests[at].il) then
          for _, q in ipairs(type(l) == "table" and l or {}) do
            if type(q) == "number" and type(db.quest[q]) == "table" and (db.quest[q][2] or 99) <= lvl + 3 and (inLog(q) or F.CanDo(db, q, lvl)) then quests[at] = { n = r[1], how = "quest", plus = r[4] - have, il = r[4], q = r[2], from = db.quest[q][1] } break end
          end
        end
      end
    end
    -- and what a vendor sells for your new level (blue and better there: for honour or a rank, not for gold alone)
    for id, p in pairs(db.iprice or {}) do
      local r = db.item[id]
      local at = type(r) == "table" and (r[10] or 0) <= 0 and (r[13] or 0) <= 0 and bit(r[12], race) and SLOT[r[7] or 0]
      if at and (r[2] or 0) >= 1 and r[2] <= 2 and (r[3] or 0) <= lvl and (r[3] or 0) >= lvl - 1 and db.vend and db.vend[id] and type(p) == "table" and (p[1] or 0) > 0 and bit(r[9], cl) and F.CanWear(r[5], r[6], lvl) then
        local have = worn(at)
        if have and r[4] > have and sells(db.vend[id]) and p[1] <= math.max(10000, call(GetMoney) or 0) and (not sale[at] or r[4] > sale[at].il) then sale[at] = { n = r[1], how = "vendor", plus = r[4] - have, il = r[4], q = r[2], cost = p[1] } end
      end
    end
    for _, l in ipairs({ quests, sale }) do for _, e in pairs(l) do o[#o + 1] = e end end
  end
  local rank = { bag = 1, quest = 2, vendor = 3 }
  table.sort(o, function(a, b) if rank[a.how] ~= rank[b.how] then return rank[a.how] < rank[b.how] end if a.plus ~= b.plus then return a.plus > b.plus end return tostring(a.n) < tostring(b.n) end)
  return o
end

-- ------------------------------------------------------------------ professions
local PRIMARY = { [164] = "hammer", [165] = "hammer", [171] = "flask", [182] = "flag", [186] = "hammer", [197] = "hammer", [202] = "gear", [333] = "star", [393] = "tag", [755] = "star", [185] = "flask", [129] = "flask", [356] = "flag" }
local SPELL = { [2018] = 164, [2108] = 165, [2259] = 171, [2366] = 182, [2575] = 186, [3908] = 197, [4036] = 202, [7411] = 333, [8613] = 393, [2550] = 185, [3273] = 129, [7620] = 356 }
-- { n, at, max, id, ic }
function F.Professions()
  local o = {}
  if type(GetProfessions) == "function" then
    local r = { pcall(GetProfessions) }
    if r[1] then
      for i = 2, 8 do
        local idx = W.Plain(r[i])
        if type(idx) == "number" then
          local n, _, at, max, _, _, line = call(GetProfessionInfo, idx)
          if type(n) == "string" and type(at) == "number" and type(max) == "number" and max > 0 then o[#o + 1] = { n = n, at = at, max = max, id = line, ic = PRIMARY[line or 0] or "hammer" } end
        end
      end
    end
  end
  if #o == 0 and type(GetNumSkillLines) == "function" then
    local names = {}
    for s, id in pairs(SPELL) do local n = C_Spell and call(C_Spell.GetSpellName, s); if type(n) == "string" then names[n] = id end end
    for i = 1, call(GetNumSkillLines) or 0 do
      local n, header, _, at, _, _, max = call(GetSkillLineInfo, i)
      if type(n) == "string" and not header and names[n] and type(max) == "number" and max > 1 then o[#o + 1] = { n = n, at = at or 0, max = max, id = names[n], ic = PRIMARY[names[n]] or "hammer" } end
    end
  end
  return o
end
-- the next step of a profession: its word, the skill it needs, the character level it needs (as the trainers have it)
F.RANKS = { [75] = { "Journeyman", 50, 10 }, [150] = { "Expert", 125, 20 }, [225] = { "Artisan", 200, 35 } }

-- ------------------------------------------------------------------ gold of each day, all characters
local function today(t) return tonumber(date("%Y%m%d", t)) end
F.Today = today
local gold
W:On("PLAYER_ENTERING_WORLD", function() W.After(1, function() local m = call(GetMoney); if not gold and m and m > 0 then gold = m end end) end)
W:On("PLAYER_MONEY", function()
  local m = call(GetMoney)
  if not m or W.Log.leaving or m <= 0 and not gold then return end
  if gold then local d = today(); W.db.days[d] = (tonumber(W.db.days[d]) or 0) + m - gold end
  gold = m
end)
W:On("WM_DB", function()
  local keep = today(W.Now() - 40 * 86400)
  for d, v in pairs(W.db.days) do if type(d) ~= "number" or type(v) ~= "number" or d < keep then W.db.days[d] = nil end end
  for i = #W.db.notes, 1, -1 do local n = W.db.notes[i]; if type(n) ~= "table" or type(n.text) ~= "string" or type(n.to) ~= "string" then table.remove(W.db.notes, i) end end
  for k, v in pairs(W.db.flights) do if type(v) ~= "table" or type(v.s) ~= "number" then W.db.flights[k] = nil end end
end)

-- ------------------------------------------------------------------ you: level, rest, how long since the last level
local tick = 0
local function lv() local c = W.Char(); if type(c.lv) ~= "table" then c.lv = { secs = 0, q = 0, k = 0, part = true } end return c.lv end
F.LevelSoFar = lv
local STATS = { "Strength", "Agility", "Stamina", "Intellect", "Spirit" }
F.STATS = STATS
local function stats()
  local s = { call(UnitHealthMax, "player"), (call(UnitPowerType, "player")) == 0 and call(UnitPowerMax, "player", 0) or nil }
  local o = { hp = s[1], mp = s[2] }
  for i, n in ipairs(STATS) do local _, eff, pos, neg = call(UnitStat, "player", i); if type(eff) == "number" then o[n] = eff - (pos or 0) - (neg or 0) end end
  return o
end
F.Stats = stats
local before, waiting
local function remember()
  local c = W.Char()
  c.level, c.class = call(UnitLevel, "player") or c.level, select(2, call(UnitClass, "player")) or c.class
  local r, top, x = call(GetXPExhaustion), call(UnitXPMax, "player"), call(UnitXP, "player")
  if top and top > 0 then c.rest = math.floor((r or 0) / top * 100); c.xp = x and math.floor(x / top * 100) or nil end
  c.bind = call(GetBindLocation) or c.bind
  c.seen = W.Now()
end
local function snap() W.Throttle("stats", 1, function() if not waiting then before = stats() end remember() end) end
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_XP_UPDATE", "UPDATE_EXHAUSTION" }) do W:On(e, snap) end
W:On("PLAYER_ENTERING_WORLD", function(login) if login or tick == 0 then tick = GetTime() end end)
local xp0, xpAt, xpSum = nil, nil, 0
-- experience gained since you logged in, and how fast
function F.Pace()
  local mins = xpAt and (GetTime() - xpAt) / 60 or 0
  return xpSum, mins >= 3 and xpSum > 0 and xpSum / mins * 60 or nil
end
local lastXP, lastMax
W:On("PLAYER_ENTERING_WORLD", function() if not xpAt then xpAt = GetTime() end lastXP, lastMax = call(UnitXP, "player"), call(UnitXPMax, "player") end)
W:On("PLAYER_XP_UPDATE", function(unit)
  if unit and unit ~= "player" then return end
  local x, m = call(UnitXP, "player"), call(UnitXPMax, "player")
  if x and lastXP and lastMax then xpSum = xpSum + (m ~= lastMax and x < lastXP and lastMax - lastXP + x or x > lastXP and x - lastXP or 0) end
  lastXP, lastMax = x, m
end)
-- seconds at this level, up to now
function F.LevelTime() return (lv().secs or 0) + math.max(0, math.floor(GetTime() - (tick > 0 and tick or GetTime()))) end
W:On("PLAYER_LOGOUT", function() if tick > 0 then lv().secs = F.LevelTime(); tick = GetTime() end remember() end)
W:On("QUEST_TURNED_IN", function() local l = lv(); l.q = (l.q or 0) + 1 end)
local QUESTXP
W:On("CHAT_MSG_COMBAT_XP_GAIN", function(text)
  text = W.Plain(text)
  if type(text) ~= "string" then return end
  QUESTXP = QUESTXP or type(COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED) == "string" and COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED:match("^[^%%]+") or "\1"
  if text:sub(1, #QUESTXP) ~= QUESTXP then local l = lv(); l.k = (l.k or 0) + 1 end
end)
-- the last level you reached: { to, secs, q, k, was = stats before, now = after, hp, mp, talents }
W:On("PLAYER_LEVEL_UP", function(level, hp, mp, talents)
  level, hp, mp, talents = W.Plain(level), W.Plain(hp), W.Plain(mp), W.Plain(talents)
  if type(level) ~= "number" then return end
  local l, c = lv(), W.Char()
  local from = type(c.level) == "number" and c.level < level and c.level + 1 or level          -- (several levels in one go)
  local up = { to = level, from = from, secs = F.LevelTime(), q = l.q or 0, k = l.k or 0, was = before or {}, at = W.Now(), hp = hp, mp = mp, talents = talents, part = l.part }
  -- (two at once: what the first one brought counts too)
  if waiting then up.was, up.secs, up.q, up.k = waiting.was, waiting.secs, waiting.q, waiting.k; up.part, up.from = waiting.part, waiting.from end
  waiting = up
  c.lv, tick = { secs = 0, q = 0, k = 0 }, GetTime()
  if type(c.cur) == "table" then c.cur.lv0 = c.cur.lv0 or level - 1; c.cur.lv1 = level end
  W.After(1.5, function()
    if waiting ~= up then return end
    up.now, waiting = stats(), nil
    before = up.now
    F.up = up
    remember()
    W:Send("WM_LEVEL", up)
  end)
end)
-- talent points to spend; nil = this client doesn't say
function F.Talents()
  local n = call(_G.UnitCharacterPoints, "player")
  if type(n) == "number" then return n end
  n = call(_G.GetUnspentTalentPoints)
  if type(n) == "number" then return n end
  local C = C_ClassTalents
  local cfg = C and call(C.GetActiveConfigID)
  if cfg and C_Traits then
    local i = call(C_Traits.GetConfigInfo, cfg)
    local t = type(i) == "table" and type(i.treeIDs) == "table" and i.treeIDs[1]
    local cur = t and call(C_Traits.GetTreeCurrencyInfo, cfg, t, false)
    if type(cur) == "table" and type(cur[1]) == "table" and type(W.Plain(cur[1].quantity)) == "number" then return cur[1].quantity end
  end
  local any = C and call(C.HasUnspentTalentPoints)
  if type(any) == "boolean" then return any and 1 or 0 end
end

-- ------------------------------------------------------------------ zones
local zoneAt, zoneMap
local function zoneTime()
  if zoneMap and zoneAt then
    local c = W.Char()
    if type(c.zones) ~= "table" then c.zones = {} end
    c.zones[zoneMap] = (tonumber(c.zones[zoneMap]) or 0) + math.floor(GetTime() - zoneAt)
  end
  zoneAt, zoneMap = GetTime(), C_Map and call(C_Map.GetBestMapForUnit, "player") or nil
end
for _, e in ipairs({ "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT" }) do W:On(e, zoneTime) end
function F.ZoneSeconds() local c = W.Char(); return zoneMap and (type(c.zones) == "table" and tonumber(c.zones[zoneMap]) or 0) + math.floor(GetTime() - (zoneAt or GetTime())) or 0 end
function F.ZoneMap() return zoneMap end
-- level range and the quests you could still start in the zone you are in
local areaOf, left = {}, {}
function F.Zone()
  local db = F.DB()
  if not db or not zoneMap then return end
  local z = db.spf and db.spf.Zones and db.spf.Zones[zoneMap]
  local lvl = call(UnitLevel, "player") or 1
  local key = zoneMap .. ":" .. lvl
  if not left[key] or GetTime() - left[key][2] > 60 then
    local name, n = call(GetRealZoneText), 0
    for q, x in pairs(db.qx) do
      local a = type(x) == "table" and x[11]
      if type(a) == "number" and a > 0 then
        if areaOf[a] == nil then areaOf[a] = C_Map and call(C_Map.GetAreaInfo, a) or false end
        if areaOf[a] == name and F.CanDo(db, q, lvl) then n = n + 1 end
      end
    end
    left[key] = { n, GetTime() }
  end
  return z and z.low, z and z.high, left[key][1]
end

-- ------------------------------------------------------------------ flights
-- F.fly = { from, to, fromId, toId, at = server time of take-off, secs = how long it should take, cost, shown }
local nodes, asked = {}, nil
local function short(n) return type(n) == "string" and (n:match("^([^,]+)") or n) or nil end
W:On("TAXIMAP_OPENED", function()
  nodes = {}
  local C = C_TaxiMap
  local map = call(_G.GetTaxiMapID) or C_Map and call(C_Map.GetBestMapForUnit, "player")
  local l = C and map and call(C.GetAllTaxiNodes, map)
  for _, n in ipairs(type(l) == "table" and l or {}) do
    local slot = W.Plain(n.slotIndex)
    if slot then nodes[slot] = { id = W.Plain(n.nodeID), n = short(W.Plain(n.name)) } end
    if W.Plain(n.state) == 0 then nodes.here = { id = W.Plain(n.nodeID), n = short(W.Plain(n.name)) } end
  end
  for i = 1, call(_G.NumTaxiNodes) or 0 do
    nodes[i] = nodes[i] or { n = short(call(TaxiNodeName, i)) }
    if not nodes.here and call(TaxiNodeGetType, i) == "CURRENT" then nodes.here = nodes[i] end
  end
end)
-- how long: what you flew yourself, else ForeverDB's times, else its single hops one after another
local hops
local function seconds(a, b, an, bn)
  local own = W.db.flights[(an or "?") .. ">" .. (bn or "?")]
  if own then return own.s, true end
  local db = a and b and F.DB()
  if not db then return end
  local s = db.ftime and db.ftime[a .. ">" .. b] or db.ftimeEst and db.ftimeEst[a .. ">" .. b]
  if type(s) == "number" then return s end
  if not hops then
    hops = {}
    for _, p in pairs(db.spf and db.spf.TaxiPaths or {}) do if p.from and p.to and type(p.seconds) == "number" then hops[p.from] = hops[p.from] or {}; hops[p.from][p.to] = p.seconds end end
  end
  local cost, gone = { [a] = 0 }, {}
  while true do
    local at
    for n, c in pairs(cost) do if not gone[n] and (not at or c < cost[at]) then at = n end end
    if not at then return end
    if at == b then return math.floor(cost[at]) end
    gone[at] = true
    for n, c in pairs(hops[at] or {}) do if not cost[n] or cost[at] + c < cost[n] then cost[n] = cost[at] + c end end
  end
end
F.FlightSeconds = seconds
if hooksecurefunc and type(_G.TakeTaxiNode) == "function" then
  hooksecurefunc("TakeTaxiNode", function(slot)
    local to, here = nodes[slot], nodes.here or {}
    asked = { t = GetTime(), to = to and to.n or short(call(TaxiNodeName, slot)), toId = to and to.id, from = here.n, fromId = here.id, cost = call(TaxiNodeCost, slot) }
    F.Watch()
  end)
end
local function flying() return call(UnitOnTaxi, "player") and true or false end
local watching
local function check()
  watching = nil
  local on = flying()
  local c = W.Char()
  if on and not F.fly then
    local f = type(c.fly) == "table" and W.Now() - (c.fly.at or 0) < 1800 and c.fly or nil
    if asked and GetTime() - asked.t < 30 then
      f = { from = asked.from, to = asked.to, fromId = asked.fromId, toId = asked.toId, cost = asked.cost, at = W.Now(), whole = true }
      if W.Look().flight and W.Look().flight.sc.on then f.secs = seconds(f.fromId, f.toId, f.from, f.to) end
    end
    F.fly, asked = f or { at = W.Now() }, nil
    c.fly = F.fly
    W:Send("WM_FLY", F.fly)
  elseif not on and F.fly then
    local f, took = F.fly, W.Now() - F.fly.at
    F.fly, c.fly = nil, nil
    if f.whole and f.from and f.to and took > 10 then
      local k = f.from .. ">" .. f.to
      local r = W.db.flights[k] or { n = 0 }
      r.s, r.n, r.c, r.at = took, r.n + 1, f.cost, W.Now()
      W.db.flights[k] = r
      c.flown, c.flew = (tonumber(c.flown) or 0) + (f.cost or 0), (tonumber(c.flew) or 0) + took
    end
    W:Send("WM_LAND", f)
  elseif not on and not asked then c.fly = nil end
  if F.fly or asked and GetTime() - asked.t < 30 then F.Watch() end
end
function F.Watch() if not watching then watching = true; W.After(1, check) end end
W:On("PLAYER_CONTROL_LOST", F.Watch)
W:On("PLAYER_CONTROL_GAINED", F.Watch)
-- (logged in in the air: the clock went on while you were away, so nothing is learned from this one)
W:On("PLAYER_ENTERING_WORLD", function(login) local f = W.Char().fly; if login and type(f) == "table" then f.whole = nil end F.Watch() end)
if hooksecurefunc and type(_G.TaxiRequestEarlyLanding) == "function" then hooksecurefunc("TaxiRequestEarlyLanding", function() if F.fly then F.fly.whole = nil end end) end
-- quests to pick up and a repair vendor near a flight master
local lands = {}
function F.Land(id)
  local db = id and F.DB()
  local n = db and db.spf and db.spf.TaxiNodes and db.spf.TaxiNodes[id]
  if type(n) ~= "table" or not n.x then return end
  local lvl = call(UnitLevel, "player") or 1
  local key = id .. ":" .. lvl
  local near = lands[key]
  if not near then
    near = { q = {}, r = nil }
    local function dist(npc)
      local best
      for _, s in pairs(db.spw[npc] or {}) do if type(s) == "table" and s[1] == n.map then for i = 2, #s - 1, 2 do local d = math.sqrt((s[i] - n.x) ^ 2 + (s[i + 1] - n.y) ^ 2); if not best or d < best then best = d end end end end
      return best
    end
    local foe = side() == "Horde" and "A" or "H"
    for npc, svc in pairs(db.nsvc or {}) do
      if type(svc) == "string" and svc:find("r", 1, true) and (db.nfac and db.nfac[npc]) ~= foe then local d = dist("c" .. npc); if d and d < 600 and (not near.r or d < near.r) then near.r = d end end
    end
    for q, r in pairs(db.quest) do
      if type(r) == "table" and (r[3] or 0) <= lvl and (r[2] or 0) >= lvl - 8 then
        for _, g in ipairs(list(db.qg and db.qg[q])) do
          local d = dist(g)
          if d and d < 400 and F.ForMe(db, q) then near.q[#near.q + 1] = { q, d } break end
        end
      end
    end
    lands[key] = near
  end
  local o, titles = { n = 0, r = near.r }, {}
  for _, e in ipairs(near.q) do
    local t = db.quest[e[1]][1]
    if not titles[t] and F.CanDo(db, e[1], lvl) then titles[t] = true; o.n = o.n + 1; if not o.d or e[2] < o.d then o.d, o.t = e[2], t end end
  end
  return o
end
-- (their heavy looking up is done once, a moment after take-off or landing in a level, not while a screen is drawn)
W:On("QUEST_TURNED_IN", function() left = {} end)

-- ------------------------------------------------------------------ a dungeon: since when, how many bosses, how often you died
W:On("PLAYER_ENTERING_WORLD", function()
  W.After(1, function()
    local n, kind = call(GetInstanceInfo)
    local c = W.Char()
    if kind == "party" or kind == "raid" then
      if type(c.run) ~= "table" or c.run.n ~= n or W.Now() - (c.run.seen or 0) > 1800 then c.run = { n = n, at = W.Now(), dead = 0, boss = 0 } end
      c.run.seen, F.inside = W.Now(), true
    else if F.inside and type(c.run) == "table" then c.run.seen = W.Now() end F.inside = false; if type(c.run) == "table" and not c.run.out then c.run.out = W.Now() end end
    if F.inside then c.run.out = nil end
  end)
end)
W:On("PLAYER_DEAD", function() local r = W.Char().run; if F.inside and type(r) == "table" then r.dead = r.dead + 1; r.seen = W.Now() end end)
W:On("ENCOUNTER_END", function(_, _, _, _, ok) local r = W.Char().run; if W.Plain(ok) == 1 and F.inside and type(r) == "table" then r.boss = r.boss + 1; r.seen = W.Now() end end)

-- the hour of the realm: 0-24
function F.Hour() local h, m = call(GetGameTime); if not h then local t = date("*t"); h, m = t.hour, t.min end return h + (m or 0) / 60 end
function F.Night() local h = F.Hour(); return h >= 18 or h < 6 end
