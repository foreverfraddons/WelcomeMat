-- The pieces since 0.2 (user 2026-12-26: "Lets design more widgets", then "Build it"): what each says, and the drawing of those that
-- are more than lines of text. The ones only for a flight, a level up, logging out, a break or a group photo are here too.
-- (needs its own line in the .toc: without it, before the game was closed and started again, the older pieces work as before)
local W = WelcomeMat
local L, D, T, P, F = W.Layouts, W.Data, W.Theme, W.Pieces, W.Facts
local G, K, call, Safe = D.get, P.K, D.Call, W.Safe
local WARN, GOOD, GOLD, DIM = T.WARN, T.GOOD, T.GOLD, T.DIM
local E = {}
W.Extra = E
local NEED = "Requires ForeverDB"
local function plural(n, one, many) return n .. " " .. (n == 1 and one or many or one .. "s") end
local function level() return call(UnitLevel, "player") or 1 end
local function comma(n) return (tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")) end
local function demo(x) return x and (x.edit or x.demo) end
-- something dear to look up: kept for a while
local kept = {}
local function once(key, sec, fn)
  local k = kept[key]
  if not k or GetTime() - k.t > sec or k.t > GetTime() then
    local ok, v = pcall(fn)
    if not ok then W.report(v); v = nil end
    k = { t = GetTime(), v = v }; kept[key] = k
  end
  return k.v
end
for _, e in ipairs({ "QUEST_TURNED_IN", "QUEST_ACCEPTED", "WM_LEVEL" }) do W:On(e, function() kept = {} end) end
for _, e in ipairs({ "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED" }) do W:On(e, function() for k in pairs(kept) do if k:sub(1, 2) == "up" then kept[k] = nil end end end) end

-- ------------------------------------------------------------------ the pieces and their options
local function def(k, d) L.PIECES[k] = d; L.ORDER[#L.ORDER + 1] = k end
def("level", { n = "Level", ic = "up", title = true, rows = 3, bar = true })
def("chars", { n = "My characters", ic = "user", title = true, rows = 12 })
def("before", { n = "Before you go", ic = "list", title = true, rows = 8 })
def("goal", { n = "Goal", ic = "flag", title = true, rows = 2, bar = true })
def("week", { n = "Gold this week", ic = "bars", title = true, tall = true })
def("prof", { n = "Professions", ic = "hammer", title = true, rows = 6 })
def("memo", { n = "Note to a character", ic = "note", title = true, sub = true, btns = true })
def("hearth", { n = "Hearthstone", ic = "home", title = true, sub = true, bar = true })
def("timer", { n = "Timer", ic = "clock", title = true, btns = true, fast = true })
def("photo", { n = "Photo frame", ic = "image", fast = true, own = true })
def("news", { n = "Headlines", ic = "news", title = true, sub = true, fast = true })
def("group", { n = "My group", ic = "guild", title = true, rows = 5, btns = true })
def("sun", { n = "Day and night", ic = "moon", title = true })
def("memory", { n = "Memory", ic = "cards", title = true })
def("near", { n = "Play together", ic = "heart", title = true, rows = 6 })
def("dungeon", { n = "Dungeon for tonight", ic = "door", title = true, rows = 6, req = "ForeverDB" })
def("big", { n = "Big text", ic = "note", sub = true })
-- a flight
def("dest", { n = "Destination", ic = "arrow", title = true, sub = true, fast = true, only = "flight" })
def("line", { n = "Route line", ic = "map", title = true, fast = true, only = "flight" })
def("landin", { n = "Landing in", ic = "clock", title = true, bar = true, fast = true, only = "flight" })
def("over", { n = "Now over", ic = "eye", title = true, rows = 3, only = "flight" })
def("land", { n = "When you land", ic = "quest", title = true, rows = 2, req = "ForeverDB", only = "flight" })
def("wait", { n = "While you wait", ic = "list", title = true, rows = 2, btns = true, only = "flight" })
def("cost", { n = "What it cost", ic = "coin", title = true, rows = 2, only = "flight" })
def("flights", { n = "My flights", ic = "list", title = true, rows = 8, only = "flight" })
def("stop", { n = "Next stop", ic = "flag", title = true, sub = true, only = "flight" })
-- a new level
def("lvnum", { n = "The new level", ic = "star", own = true, only = "level" })
def("gained", { n = "What you gained", ic = "up", title = true, rows = 7, only = "level" })
def("ups", { n = "Upgrades you can use now", ic = "raid", title = true, rows = 6, only = "level" })
def("newfor", { n = "New for you", ic = "star", title = true, rows = 6, only = "level" })
def("lvdng", { n = "Dungeons", ic = "door", title = true, rows = 5, req = "ForeverDB", only = "level" })
def("chains", { n = "Quest chains worth doing", ic = "quest", title = true, rows = 5, req = "ForeverDB", only = "level" })
def("lvprof", { n = "Profession ranks", ic = "hammer", title = true, rows = 6, only = "level" })
def("lvbtn", { n = "Level up buttons", ic = "play", btns = true, only = "level" })
-- logging out
def("bye", { n = "Good night", ic = "moon", own = true, fast = true, only = "night" })
def("today", { n = "Today", ic = "bars", title = true, rows = 5, only = "night" })
def("fornext", { n = "For next time", ic = "note", title = true, btns = true, only = "night" })
-- a break, a group photo
def("count", { n = "Break countdown", ic = "brb", own = true, fast = true, only = "brk" })
def("lineup", { n = "Your group, side by side", ic = "guild", own = true, only = "photo" })
def("where", { n = "Where and when", ic = "map", sub = true, only = "photo" })

L.ONE.gk, L.ONE.nin = { "gold", "level", "rep", "item" }, { "slam", "rise", "roll", "fade" }
for k, v in pairs({ tmin = { 1, 120 }, gval = { 1, 1000000 }, pevery = { 5, 120 }, spd = { .4, 2 }, lw = { 800, 1800 }, lh = { 300, 800 } }) do L.NUM[k] = v end
for _, k in ipairs({ "fxr", "fxe", "fxy", "fxf", "names" }) do L.BOOL[k] = 1 end
for k, v in pairs({ gname = 30, gitem = 60, pics = 400, big1 = 80, big2 = 120, tlab = 40 }) do L.TEXT[k] = v; L.PRIVATE[#L.PRIVATE + 1] = k end

-- ------------------------------------------------------------------ you
function G.level(o, x)
  local lvl, xp, top = level(), call(UnitXP, "player") or 0, call(UnitXPMax, "player") or 0
  if top <= 0 then return { title = "Level " .. lvl, v = "Level " .. lvl, tv = tostring(lvl), tl = "Level" } end
  local r, at = call(GetXPExhaustion) or 0, xp / top
  local sum, pace = F.Pace()
  local rows = { { "Rested", r > 0 and ("%d%% more"):format(r / top * 100) or "No" } }
  if pace then rows[2] = { "This session", comma(pace) .. " an hour" }; rows[3] = { ("Level %d in"):format(lvl + 1), "about " .. W.Lasts((top - xp) / pace * 3600), c = GOLD }
  else rows[2] = { ("To level %d"):format(lvl + 1), comma(top - xp) } end
  return { title = "Level " .. lvl, v = ("%d%%"):format(at * 100), bar = at, bar2 = r > 0 and math.min(1, at + r / top) or nil, tv = ("%d%%"):format(at * 100), tl = "Level " .. lvl, rows = rows }
end
local function classHex(file) local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[file or ""]; return c and c.r and ("#%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255) or "#b4bfcb" end
E.ClassHex = classHex
function G.chars()
  local l, sum = {}, 0
  for g, r in pairs(W.db.chars) do
    if type(r) == "table" and r.name then
      local mine = r == W.Char()
      local gold = mine and call(GetMoney) or tonumber(r.gold) or 0
      sum = sum + gold
      local b, c = r.level and "level " .. r.level or "", nil
      if not mine and r.level then
        -- (rest grows while you are away: 5% of a level every 8 hours where you left it resting; not said exactly)
        if (r.rest or 0) >= 5 then b = b .. ", rested" end
      elseif mine then b = b ~= "" and b .. ", here" or "here" end
      if type(r.mail) == "table" and type(r.mail.rows) == "table" then
        local ends
        for _, m in ipairs(r.mail.rows) do if type(m) == "table" and type(m.ends) == "number" and m.ends > W.Now() then ends = math.min(ends or m.ends, m.ends) end end
        if ends and ends - W.Now() < 5 * 86400 then b, c = "mail ends in " .. W.Lasts(ends - W.Now()), WARN end
      end
      l[#l + 1] = { Safe(r.name), b, c = c or DIM, dot = classHex(r.class), n = (mine and 1000 or 0) + (r.level or 0), key = g }
    end
  end
  table.sort(l, function(a, b) if a.n ~= b.n then return a.n > b.n end return a[1] < b[1] end)
  return { title = "My characters", v = plural(#l, "character"), s = "All their gold: " .. W.Money(sum), tv = tostring(#l), tl = "Characters", rows = l }
end
-- food and water in the bags, by what using them does
local function supplies()
  local C, food, water = C_Container, 0, 0
  local eat, drink = C_Spell and call(C_Spell.GetSpellName, 433), C_Spell and call(C_Spell.GetSpellName, 430)
  if not eat or not drink then return end
  for b = 0, 4 do for s = 1, C and call(C.GetContainerNumSlots, b) or 0 do
    local i = call(C.GetContainerItemInfo, b, s)
    local id = type(i) == "table" and W.Plain(i.itemID)
    local n = id and C_Item and call(C_Item.GetItemSpell, id)
    if n == eat then food = food + (W.Plain(i.stackCount) or 1) elseif n == drink then water = water + (W.Plain(i.stackCount) or 1) end
  end end
  return food, water
end
local function stone()
  local bind = call(GetBindLocation)
  local start, len
  if C_Container and C_Container.GetItemCooldown then start, len = call(C_Container.GetItemCooldown, 6948) else start, len = call(C_Item and C_Item.GetItemCooldown or _G.GetItemCooldown, 6948) end
  local left = type(start) == "number" and type(len) == "number" and len > 2 and start + len - GetTime() or 0
  return bind, math.max(0, left), len
end
function G.before(o)
  local bad, ok = {}, {}
  local function say(warn, a, b) local t = warn and bad or ok; t[#t + 1] = { warn and a or b, "", ic = warn and "quest" or "tick", icc = warn and WARN or GOOD, hex = warn and WARN or nil } end
  local tp = F.Talents()
  if tp and tp > 0 then say(true, plural(tp, "talent point") .. " to spend") end
  if call(UnitLevel, "player") and level() >= 5 then
    local food, water = once("food", 5, function() return { supplies() } end)
    if food then food, water = food[1], food[2] end
    if food then
      if call(UnitPowerType, "player") == 0 then say(water < 10, water == 0 and "No water left" or "Only " .. water .. " water left", water .. " water") end
      if food < 5 then say(true, food == 0 and "No food left" or "Only " .. food .. " food left") end
    end
  end
  local gear, bags = G.gear({ warn = o.warn or 50 }), G.bags({})
  say(gear.warn, "Durability only " .. gear.v, "Durability " .. gear.v)
  say(bags.warn, bags.tv == "0" and "Your bags are full" or "Only " .. bags.tv .. " free bag slots", bags.tv .. " free bag slots")
  local bind, left = stone()
  if bind then say(false, nil, left > 0 and "Hearthstone in " .. W.Lasts(left) or "Hearthstone ready"); if left > 0 then ok[#ok].icc = DIM; ok[#ok].ic = "clock" end end
  local n = #bad
  for _, r in ipairs(ok) do bad[#bad + 1] = r end
  return { title = "Before you go", v = n == 0 and "Ready to go" or n == 1 and "1 thing to do" or n .. " things to do", c = n > 0 and WARN or GOOD, tv = tostring(n), tl = n == 1 and "Thing to do" or "Things to do", rows = bad, warn = n > 0 }
end
local function perDay()
  local s, n = 0, 0
  for i = 0, 6 do local v = W.db.days[F.Today(W.Now() - i * 86400)]; if v then s = s + v; n = n + 1 end end
  return n > 0 and s / 7 or 0
end
function G.goal(o)
  local kind = o.gk or "gold"
  local name = o.gname and o.gname ~= "" and Safe(o.gname)
  local have, want, a, b, pace
  if kind == "gold" then
    have, want = 0, (o.gval or 100) * 10000
    if o.all == false then have = call(GetMoney) or 0 else for g, r in pairs(W.db.chars) do have = have + (r == W.Char() and (call(GetMoney) or 0) or type(r) == "table" and tonumber(r.gold) or 0) end end
    a, b, name = W.Money(have, true), W.Money(want, true), name or "Saving up"
    local d = perDay()
    if d > 0 and have < want then pace = "about " .. plural(math.ceil((want - have) / d), "day") end
  elseif kind == "level" then
    local top = call(UnitXPMax, "player") or 0
    have, want = level() + (top > 0 and (call(UnitXP, "player") or 0) / top or 0), o.gval or math.min(60, math.floor(level() / 10) * 10 + 10)
    a, b, name = "Level " .. level(), tostring(want), name or "Level " .. want
    local from = o.gfrom or 1
    return { title = name, v = have >= want and "Reached" or a .. " of " .. b, c = have >= want and GOOD, bar = W.Clamp(have / want, 0, 1), barc = GOLD, tv = ("%d%%"):format(W.Clamp(have / want, 0, 1) * 100), tl = name, rows = have < want and { { "To go", plural(math.ceil(want - have), "level") } } or {} }
  elseif kind == "rep" then
    local d = C_Reputation and call(C_Reputation.GetWatchedFactionData)
    local n = type(d) == "table" and W.Plain(d.name)
    if not n or n == "" then return { title = name or "Goal", v = "No reputation tracked", s = "Show one as a bar in your reputation list", tv = "-", tl = "Goal" } end
    local lo, hi, at = W.Plain(d.currentReactionThreshold) or 0, W.Plain(d.nextReactionThreshold) or 0, W.Plain(d.currentStanding) or 0
    have, want = at - lo, math.max(1, hi - lo)
    a, b, name = comma(have), comma(want), name or n
  else
    have, want = o.gitem and o.gitem ~= "" and C_Item and call(C_Item.GetItemCount, o.gitem, true) or 0, o.gval or 20
    a, b, name = tostring(have), tostring(want), name or o.gitem and o.gitem ~= "" and Safe(o.gitem) or "Items"
  end
  local full = have >= want
  local rows = not full and { { "To go", kind == "gold" and W.Money(want - have, true) or comma(want - have) } } or {}
  if pace then rows[2] = { "At this pace", pace } end
  return { title = name, v = full and "Done" or a .. " of " .. b, c = full and GOOD or nil, bar = W.Clamp(have / want, 0, 1), barc = GOLD, tv = ("%d%%"):format(W.Clamp(have / want, 0, 1) * 100), tl = name, rows = rows, warn = not full }
end
function G.week(o, x)
  local days, sum = {}, 0
  for i = 6, 0, -1 do
    local t = W.Now() - i * 86400
    local v = W.db.days[F.Today(t)] or 0
    sum = sum + v
    days[#days + 1] = { date("%a", t), math.floor(math.abs(v) / 10000 + .5) * (v < 0 and -1 or 1), now = i == 0 }
  end
  return { title = "Gold this week", v = (sum < 0 and "-" or "+") .. W.Money(sum, true), c = sum < 0 and WARN or GOOD, tv = (sum < 0 and "-" or "+") .. W.Money(sum, true), tl = "This week", days = days }
end
function G.prof()
  local l, rows, train = F.Professions(), {}, 0
  local lvl = level()
  for i, s in ipairs(l) do
    local r = F.RANKS[s.max]
    local ready = r and s.at >= r[2] and lvl >= r[3]
    if ready then train = train + 1 end
    rows[i] = { Safe(s.n), ready and s.at .. ": train more" or s.at .. " of " .. s.max, c = ready and WARN or DIM, bar = s.at / s.max, barc = ready and WARN or nil, ready = ready }
  end
  return { title = "Professions", v = #l == 0 and "None yet" or train > 0 and train .. " to train" or "Nothing to train", c = train > 0 and WARN, tv = tostring(train), tl = "To train", rows = rows, none = "You have no profession yet", warn = train > 0 }
end
-- the first note waiting for this character (one put off comes back at the next login)
local function memo() for i, n in ipairs(W.db.notes) do if n.to == W.guid and n.skip ~= W.Char().logins then return n, i end end end
function G.memo(o, x)
  local n = memo()
  local write = { "Write one", function() E.NoteBox() end }
  if not n then
    if demo(x) then return { title = "From Baelgor to you", v = "Mail me the copper bars", vs = 27, wide = true, s = "Shown like this once you left a note", tv = "Note", tl = "For you", btns = { write } } end
    return { title = "Notes to my characters", v = "No note for you", vs = 27, s = nil, tv = "0", tl = "Notes", btns = { write } }
  end
  local day = F.Today(n.at) == F.Today() and "today" or F.Today(n.at) == F.Today(W.Now() - 86400) and "yesterday" or date("%d %b", n.at)
  local t = date("*t", n.at)
  return { title = "From " .. Safe(n.from) .. " to " .. select(2, W.MyName()), v = Safe(n.text), vs = 27, wide = true, s = "Written " .. day .. ", " .. D.Clock({ h24 = true }, t.hour, t.min), tv = "Note", tl = "From " .. Safe(n.from), warn = true,
    btns = { { "Done", function() for i, e in ipairs(W.db.notes) do if e == n then table.remove(W.db.notes, i) end end end, main = true }, { "Remind me again", function() n.skip = W.Char().logins end } } }
end
function G.hearth()
  local bind, left, len = stone()
  return { title = "Hearthstone", v = bind and Safe(bind) or "Not known yet", s = left > 0 and "Ready in " .. W.Lasts(left) or "Ready", bar = left > 0 and len and 1 - left / len or 1, tv = left > 0 and W.Lasts(left) or "Ready", c = nil, tl = bind and Safe(bind) or "Hearthstone",
    foot = "It only shows this. You still use the stone yourself.", warn = left <= 0 }
end

-- ------------------------------------------------------------------ timer (runs on while the screen is closed)
local tm = {}
function E.TimerLeft() if tm.till then return math.max(0, tm.till - GetTime()) end return tm.left end
local function mmss(s) s = math.ceil(s); if s >= 3600 then return ("%d:%02d:%02d"):format(s / 3600, s / 60 % 60, s % 60) end return ("%d:%02d"):format(s / 60, s % 60) end
E.MMSS = mmss
function G.timer(o)
  local len = (o.tmin or 10) * 60
  if tm.len ~= len and not tm.till then tm.len, tm.left = len, len end
  local left = E.TimerLeft() or len
  local on = tm.till and left > 0
  local lab = o.tlab and o.tlab ~= "" and Safe(o.tlab) or on and "Running" or left <= 0 and "Time is up" or "Not running"
  return { title = "Timer", v = mmss(left), vs = 60, thin = true, s = lab, part = W.Clamp(left / math.max(1, tm.whole or len), 0, 1), c = left <= 0 and WARN, tv = mmss(left), tl = lab, warn = on or left <= 0,
    btns = { { on and "Pause" or left <= 0 and "Again" or "Start", function()
        if on then tm.left, tm.till = left, nil else tm.whole = left > 0 and (tm.whole or len) or len; tm.till = GetTime() + (left > 0 and left or len); tm.left = nil end
      end, main = true, key = "go" },
      { "+5 min", function() if tm.till and left > 0 then tm.till = tm.till + 300 else tm.till, tm.left = nil, left + 300 end tm.whole = (tm.whole or len) + 300 end } } }
end
-- a part of a circle, out of small squares: n of them, `part` of them lit
local function dots(p, n, size, at, part, hex, back)
  local r, g, b = T.Hex(hex)
  for i = 1, n do
    local d = K.take(p, "dot", K.icon)
    local x, y = at((i - .5) / n)
    d:SetTexture(W.MEDIA .. "disc"); d:SetSize(size, size)
    d:SetPoint("CENTER", p, "TOPLEFT", x, -y)
    if (i - .5) / n <= part then d:SetVertexColor(r, g, b, 1) else d:SetVertexColor(1, 1, 1, back or .2) end
    d:SetDrawLayer("ARTWORK", 0)
  end
end
local function title(p, d)
  local px, y = p.panel and 20 or 0, p.panel and 16 or 0
  if K.hidden(p.o, "title") then return px, y end
  local i = K.take(p, "i", K.icon); i:SetSize(20, 20); i:SetTexture(T.Icon(p.def.ic)); i:SetVertexColor(T.Hex(p.acc)); i:SetPoint("TOPLEFT", p, "TOPLEFT", px, -(y + 2))
  local f, _, h = K.text(p, d.title, 19, { hex = p.acc, bold = true, max = p.o.w - 2 * px - 30, lines = 1 }); f:SetPoint("TOPLEFT", p, "TOPLEFT", px + 29, -y)
  return px, y + h + 6
end
local function put(p, str, size, a, x, y, point) local f, w, h = K.text(p, str, size, a); f:SetPoint(point or "TOPLEFT", p, "TOPLEFT", x, -y); return w, h, f end
local function buttons(p, l, x0, y, max, centre)
  local x, made, w = 0, {}, 0
  for _, b in ipairs(l) do
    local ok = W.Have(b.req)
    if ok or p.miss ~= "hide" then
      local id = b.key or b[1]
      local s = p.said[id]
      local said = s and s[2] > GetTime()
      local f = K.take(p, "b", K.button)
      T.SetButton(f, not ok and b[1] .. " (requires " .. b.req .. ")" or said and s[1] or b[1], K.say(p, id, b[2]), { off = not ok or b.off, main = b.main and ok, on = b.on or said and ok })
      f.t:SetWidth(0)
      local bw = math.ceil(f.t:GetUnboundedStringWidth()) + 28
      if x > 0 and x + bw > max then x = 0; y = y + 42 end
      f:SetSize(bw, 36); made[#made + 1] = { f, x, y }
      x = x + bw + 8; w = math.max(w, x - 8)
    end
  end
  for _, m in ipairs(made) do m[1]:SetPoint("TOPLEFT", p, "TOPLEFT", x0 + m[2] + (centre and (max - w) / 2 or 0), -m[3]) end
  return #made > 0 and y + 36 or y, w
end
L.PIECES.timer.draw = function(p, d)
  local px, y = title(p, d)
  local r = 50
  dots(p, 110, 8, function(t) local a = t * 2 * math.pi; return px + r + 4 + math.sin(a) * r, y + r + 6 - math.cos(a) * r end, d.part, d.c or p.acc)
  local _, h = put(p, d.v, 52, { bold = true, hex = K.colour(p, p.o.tc ~= "" and p.o.tc or d.c) }, px + 130, y + 16)
  put(p, d.s, 19, { hex = DIM, max = p.o.w - px * 2 - 130, lines = 1 }, px + 130, y + 18 + h)
  y = y + 2 * r + 20
  if not K.hidden(p.o, "btns") then y = buttons(p, d.btns, px, y, p.o.w - px * 2) end
  return p.o.w, y + (p.panel and 18 or 0)
end

-- ------------------------------------------------------------------ bars of the week
L.PIECES.week.draw = function(p, d)
  local px, y = title(p, d)
  if not K.hidden(p.o, "value") then local _, h = put(p, d.v, 30, { bold = true, hex = K.colour(p, p.o.tc ~= "" and p.o.tc or d.c) }, px, y); y = y + h + 8 end
  local iw, top = p.o.w - px * 2, 1
  for _, a in ipairs(d.days) do top = math.max(top, math.abs(a[2])) end
  local bw = (iw - 6 * 10) / 7
  for i, a in ipairs(d.days) do
    local h = a[2] == 0 and 2 or math.max(6, 66 * math.abs(a[2]) / top)
    local x = px + (i - 1) * (bw + 10)
    local b = K.take(p, "bar", K.icon); b:SetTexture(K.DOT); b:SetSize(bw, h); b:SetVertexColor(T.Hex(a[2] < 0 and WARN or a.now and GOLD or p.acc)); b:SetPoint("BOTTOMLEFT", p, "TOPLEFT", x, -(y + 90))
    local _, _, n = put(p, tostring(a[2]), 16, { hex = a[2] < 0 and WARN or T.TEXT, j = "CENTER" }, 0, 0); n:ClearAllPoints(); n:SetPoint("BOTTOM", b, "TOP", 0, 3)
    local _, _, t = put(p, a[1], 16, { hex = DIM, j = "CENTER" }, 0, 0); t:ClearAllPoints(); t:SetPoint("TOP", b, "BOTTOM", 0, -5)
  end
  return p.o.w, y + 116 + (p.panel and 14 or 0)
end

-- ------------------------------------------------------------------ your own pictures, one after another
local function pics(o)
  local l = {}
  for _, f in ipairs(D.Lines(o.pics)) do f = L.File(f); if f ~= "" then l[#l + 1] = f end end
  return l
end
function G.photo(o)
  local l = pics(o)
  local n = math.max(1, #l)
  local i = math.floor(GetTime() / (o.pevery or 20)) % n + 1
  return { v = "Photo frame", tv = i .. " of " .. #l, tl = "Pictures", file = l[i], i = i, n = #l }
end
local RATIO = { ["1"] = 1, ["2"] = 2, ["4"] = 4, h = .5 }
L.PIECES.photo.draw = function(p, d)
  local pad = p.panel and 18 or 0
  local w = p.o.mw or 400
  local h = w / (RATIO[p.o.shape or ""] or 16 / 9)
  local t = K.take(p, "mark", K.icon)
  t:SetTexture(d.file and W.MEDIA .. "Images\\" .. d.file or W.MEDIA .. "icons\\image"); t:SetRotation(0); t:SetDesaturated(p.o.mono and true or false)
  if d.file then t:SetSize(w, h); t:SetPoint("TOPLEFT", p, "TOPLEFT", pad, -pad) else t:SetSize(60, 60); t:SetPoint("TOPLEFT", p, "TOPLEFT", pad + w / 2 - 30, -(pad + h / 2 - 50)) end
  local y = pad + h
  if not d.file then put(p, "Write your pictures' file names in the setup", 18, { hex = DIM, max = w, lines = 2 }, pad + 10, pad + h / 2 + 20) end
  if p.o.cap and d.n > 0 then local _, th = put(p, ("%d of %d, a new one every %d s"):format(d.i, d.n, p.o.pevery or 20), 18, { hex = DIM }, pad, y + 8); y = y + 8 + th end
  return w + pad * 2, y + pad
end

-- ------------------------------------------------------------------ one line that keeps changing
local function headlines(x)
  local l = {}
  local function add(t, c) if t and #l < 9 then l[#l + 1] = { t, c } end end
  for i, e in ipairs(W.Log.Since(W.Now() - 3 * 3600, "auc")) do if i <= 2 then add(e.b == "Sold" and "Your " .. Safe(e.a) .. " sold" or Safe(e.a) .. ": " .. tostring(e.b):lower(), e.c) end end
  local chat = G.chat({}, { since = 0, which = "login" })
  if chat.warn then add(chat.v == "1 new" and "1 whisper to answer" or chat.tv .. " whispers to answer", GOLD) end
  if call(HasNewMail) then add("There is new mail for you", GOLD) end
  local n = memo(); if n then add("A note from " .. Safe(n.from) .. " is waiting") end
  for _, r in ipairs(once("prof", 20, F.Professions) or {}) do local k = F.RANKS[r.max]; if k and r.at >= k[2] and level() >= k[3] then add(Safe(r.n) .. " is ready to train", WARN) end end
  local gear = G.gear({}); if gear.warn then add("Your gear is at " .. gear.v, WARN) end
  local cd = G.cd({}); if cd.warn then add(cd.v == "1 ready" and "A profession cooldown is ready" or cd.tv .. " profession cooldowns are ready", GOOD) end
  local g = G.guild({}); if tonumber(g.tv) and tonumber(g.tv) > 0 then add(plural(tonumber(g.tv), "guildmate") .. " online") end
  local f = G.friends({}); if tonumber(f.tv) and tonumber(f.tv) > 0 then add(plural(tonumber(f.tv), "friend") .. " online") end
  local r = call(GetXPExhaustion); if r and r > 0 and level() < 60 then add("You are rested") end
  if #l == 0 then add("All quiet. Enjoy your day.") end
  return l
end
function G.news(o, x)
  local l = once("news" .. tostring(x.hide), 5, function() return headlines(x) end) or { { "?" } }
  local i = math.floor(GetTime() / 8) % #l
  local function at(n) return l[(i + n) % #l + 1] end
  return { title = "Headlines", v = at(0)[1], vs = 26, wide = true, c = at(0)[2], s = #l > 1 and "Next: " .. at(1)[1] or nil, foot = #l > 2 and "Then: " .. at(2)[1] or nil, tv = tostring(#l), tl = "Headlines", parts = #l, part = i + 1 }
end

-- ------------------------------------------------------------------ your group
local function units() local l = { "player" }; for i = 1, 4 do if call(UnitExists, "party" .. i) then l[#l + 1] = "party" .. i end end return l end
E.Units = units
local function nameOf(u) local n = call(UnitName, u); if type(n) == "string" and n ~= "" then return Safe(n) end local c = call(UnitClass, u); return type(c) == "string" and c or "Somebody" end
E.NameOf = nameOf
local awayAt = {}
function G.group(o)
  local rows = {}
  local here = call(GetRealZoneText)
  for i, u in ipairs(units()) do
    if i > 1 then
      local where, c = nil, nil
      local afk = call(UnitIsAFK, u)
      if not afk then awayAt[u] = nil else awayAt[u] = awayAt[u] or GetTime() end
      if call(UnitIsConnected, u) == false then where = "offline"
      elseif afk then where, c = GetTime() - awayAt[u] >= 60 and "away " .. W.Lasts(GetTime() - awayAt[u]) or "away", WARN
      elseif call(UnitIsVisible, u) then where = here and here .. ", here" or "here"
      else
        local m = C_Map and call(C_Map.GetBestMapForUnit, u)
        local inf = m and call(C_Map.GetMapInfo, m)
        where = type(inf) == "table" and W.Plain(inf.name) or "far away"
      end
      rows[#rows + 1] = { nameOf(u), where, c = c or DIM, dot = classHex(select(2, call(UnitClass, u))) }
    end
  end
  local n = #rows + 1
  local raid = call(IsInRaid)
  if n > 1 and n < 5 and not raid then rows[#rows + 1] = { "Free places", tostring(5 - n), c = DIM, dot = "#6b7684" } end
  local lead = call(UnitIsGroupLeader, "player")
  local function party(t) return function()
    local f = C_ChatInfo and C_ChatInfo.SendChatMessage or _G.SendChatMessage
    if not f or C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and W.Plain(C_ChatInfo.InChatMessagingLockdown()) then return "Not sent" end
    W.Screen.OwnDoing(); return pcall(f, t, raid and "RAID" or "PARTY") and "Said" or "Not sent"
  end end
  if n == 1 then return { title = "My group", v = "You're on your own", vs = 27, tv = "1", tl = "In your group", rows = {} } end
  return { title = "My group", v = raid and "In a raid" or n .. " of 5", tv = tostring(raid and (call(GetNumGroupMembers) or n) or n), tl = "In your group", rows = rows, warn = true,
    btns = { { "Say \"back\"", party("I'm back."), main = true }, { "Ready check", D.Leave(function() if _G.DoReadyCheck then pcall(DoReadyCheck) end end), off = not lead } } }
end

-- ------------------------------------------------------------------ sun and moon over Azeroth
function G.sun(o)
  local h = F.Hour()
  local day = h >= 6 and h < 18
  local left = (day and 18 - h or (6 - h) % 24) * 3600
  local v = D.Clock({ h24 = o.h24 ~= false, ampm = true }, math.floor(h), math.floor(h % 1 * 60 + .5) % 60)
  return { title = "Day and night", v = v, s = (day and "Sunset in " or "Sunrise in ") .. W.Lasts(left), day = day, part = day and (h - 6) / 12 or (h - 18) % 24 / 12, tv = v, tl = day and "Day" or "Night" }
end
L.PIECES.sun.draw = function(p, d)
  local px, y = title(p, d)
  local hex, rx, ry, cx, cy = d.day and GOLD or "#b9c8ff", 62, 56, px + 72, y + 72
  local function at(t) local a = math.pi * (1 - t); return cx + math.cos(a) * rx, cy - math.sin(a) * ry end
  dots(p, 70, 5, at, d.part, hex, .25)
  local l = K.take(p, "bar", K.icon); l:SetTexture(K.DOT); l:SetVertexColor(1, 1, 1, .35); l:SetSize(150, 2); l:SetPoint("TOPLEFT", p, "TOPLEFT", cx - 75, -cy)
  local b = K.take(p, "ball", K.icon); b:SetTexture(W.MEDIA .. "disc"); b:SetSize(22, 22); b:SetVertexColor(T.Hex(hex)); b:SetDrawLayer("ARTWORK", 3)
  local x, yy = at(d.part); b:SetPoint("CENTER", p, "TOPLEFT", x, -yy)
  local _, h = put(p, d.v, 34, { bold = true, hex = K.colour(p, p.o.tc ~= "" and p.o.tc or nil) }, px + 168, y + 12)
  put(p, d.s, 19, { hex = DIM }, px + 168, y + 16 + h)
  return p.o.w, y + 84 + (p.panel and 14 or 0)
end

-- ------------------------------------------------------------------ memory: find the pairs
local game
local CARDS = { "coin", "flask", "star", "home", "raid", "heart", "moon", "sword", "mail", "bag" }
local function deal()
  local pick, l = W.Copy(CARDS), {}
  for i = 1, 6 do local c = table.remove(pick, math.random(1, #pick)); l[#l + 1] = c; l[#l + 1] = c end
  for i = #l, 2, -1 do local j = math.random(1, i); l[i], l[j] = l[j], l[i] end
  game = { l = l, open = {}, found = {}, n = 0, tries = 0 }
end
function E.Card(i)
  local g = game
  if g.found[i] or g.wait or W.Has(g.open, i) then return end
  g.open[#g.open + 1] = i
  if #g.open == 2 then
    g.tries = g.tries + 1
    local a, b = g.open[1], g.open[2]
    if g.l[a] == g.l[b] then g.found[a], g.found[b], g.open, g.n = true, true, {}, g.n + 1
    else g.wait = true; W.After(.9, function() if game == g then g.open, g.wait = {}, nil; W:Send("WM_DATA") end end) end
  end
end
function E.Game() return game end
E.Deal = deal
function G.memory()
  if not game then deal() end
  return { title = "Memory", v = game.n == 6 and "All pairs found" or "Find the pairs", tv = game.n .. "/6", tl = "Memory" }
end
local function cards(p, y, px, iw)
  local cw, ch = (iw - 18) / 4, 64
  for i = 1, 12 do
    local b = K.take(p, "card", K.button)
    local up = game.found[i] or W.Has(game.open, i)
    T.SetButton(b, up and "" or ".", function() E.Card(i); W:Send("WM_DATA") end, { icon = up and game.l[i] or nil, on = game.found[i] and true or false })
    if up then b.i:SetSize(30, 30) end
    b:SetSize(cw, ch); b:SetPoint("TOPLEFT", p, "TOPLEFT", px + (i - 1) % 4 * (cw + 6), -(y + math.floor((i - 1) / 4) * (ch + 6)))
  end
  y = y + 3 * (ch + 6) + 6
  put(p, game.n == 6 and ("All 6 pairs in %d tries"):format(game.tries) or ("%s, %d of 6 pairs"):format(game.tries == 1 and "1 try" or game.tries .. " tries", game.n), 18, { hex = game.n == 6 and GOOD or DIM }, px, y + 8)
  local b = K.take(p, "b", K.button); T.SetButton(b, "New game", K.say(p, "new", deal), { main = game.n == 6 }); b:SetSize(112, 36); b:SetPoint("TOPRIGHT", p, "TOPLEFT", px + iw, -y)
  return y + 36
end
L.PIECES.memory.draw = function(p, d)
  local px, y = title(p, d)
  return p.o.w, cards(p, y + 2, px, p.o.w - px * 2) + (p.panel and 18 or 0)
end

-- ------------------------------------------------------------------ who could come along
function G.near(o)
  local lvl, rows, seen = level(), {}, {}
  local function add(name, l, zone, who, inv)
    l = tonumber(l)
    if type(name) == "string" and l and l > 0 and math.abs(l - lvl) <= 5 and not seen[name:match("^[^%-]+")] then
      seen[name:match("^[^%-]+")] = true
      rows[#rows + 1] = { Safe(name:match("^[^%-]+") or name) .. ", " .. l, "", under = (type(zone) == "string" and zone ~= "" and zone .. ", " or "") .. who, btn = "Invite", fn = function() inv(); return "Invited" end, d = math.abs(l - lvl) }
    end
  end
  local mine = W.Plain(UnitGUID and UnitGUID("player"))
  if call(IsInGuild) then for i = 1, call(GetNumGuildMembers) or 0 do
    local r = { pcall(GetGuildRosterInfo, i) }
    if W.Plain(r[10]) and W.Plain(r[18]) ~= mine then local n = W.Plain(r[2]); add(n, W.Plain(r[5]), W.Plain(r[7]), "guild", function() D.Invite(n) end) end
  end end
  for i = 1, C_FriendList and call(C_FriendList.GetNumFriends) or 0 do
    local f = call(C_FriendList.GetFriendInfoByIndex, i)
    if type(f) == "table" and W.Plain(f.connected) then local n = W.Plain(f.name); add(n, W.Plain(f.level), W.Plain(f.area), "friend", function() D.Invite(n) end) end
  end
  for i = 1, C_BattleNet and math.min(call(BNGetNumFriends) or 0, 200) or 0 do
    local a = call(C_BattleNet.GetFriendAccountInfo, i)
    local g = type(a) == "table" and a.gameAccountInfo
    if type(g) == "table" and W.Plain(g.isOnline) and W.Plain(g.clientProgram) == (BNET_CLIENT_WOW or "WoW") and W.Plain(g.gameAccountID) and W.Plain(g.isInCurrentRegion) ~= false then
      local id = W.Plain(g.gameAccountID)
      add(W.Plain(g.characterName), W.Plain(g.characterLevel), W.Plain(g.areaName), "friend", function() local f = C_BattleNet.InviteFriend or _G.BNInviteFriend; if f then pcall(f, id) end end)
    end
  end
  table.sort(rows, function(a, b) if a.d ~= b.d then return a.d < b.d end return a[1] < b[1] end)
  return { title = "Near your level", v = #rows == 0 and "Nobody right now" or plural(#rows, "player"), tv = tostring(#rows), tl = "Near your level", rows = rows, none = "Guildmates and friends within 5 levels show here" }
end

-- ------------------------------------------------------------------ with ForeverDB
local function noDB(t) return { title = t, v = "Not right now", s = "ForeverDB couldn't be loaded", tv = "?", tl = t, rows = {} } end
local function dungeonRow(e)
  if e.left > 0 then return { e.n, e.left == 1 and "next level" or "in " .. e.left .. " levels", c = DIM, ic = "door", icc = DIM, dim = true } end
  local n = e.on + e.open
  return { e.n, n > 0 and plural(n, "quest") or "no quests left", c = n > 0 and GOLD or DIM, ic = "door", icc = GOLD }
end
function G.dungeon()
  local l = once("dng" .. level(), 60, function() return F.DungeonsFor(level()) end)
  if not l then return noDB("Dungeons") end
  local rows = {}
  for _, e in ipairs(l) do if e.left == 0 then local r = dungeonRow(e); r.ic = nil; r[1] = ("%s (%d-%d)"):format(e.n, e.lo, e.hi); rows[#rows + 1] = r end end
  return { title = "Good for level " .. level(), v = l[1] and l[1].left == 0 and l[1].n or "None right now", vs = 30, wide = true, tv = tostring(#rows), tl = "Dungeons for you", rows = rows, foot = "Quests you have, or can pick up now." }
end

-- ------------------------------------------------------------------ on a flight
local DEMO = { from = "Orgrimmar", to = "Gadgetzan", fromId = 23, toId = 40, secs = 347, cost = 1430, whole = true }
local function flight(x)
  if F.fly then return F.fly, W.Now() - F.fly.at end
  if demo(x) then
    -- (nothing in the air: a made-up one, for the setup)
    if call(UnitFactionGroup, "player") == "Alliance" then DEMO.from, DEMO.to, DEMO.fromId, DEMO.toId = "Stormwind", "Booty Bay", 2, 19 end
    return DEMO, 160 + math.floor(GetTime() % 60)
  end
  return { }, 0
end
E.Flight = flight
local function landing(f, t) return f.secs and math.max(0, f.secs - t) end
function G.dest(o, x)
  local f, t = flight(x)
  local left = landing(f, t)
  local s = left and (left > 0 and "Landing in " .. mmss(left) or "Landing any moment") or "In the air for " .. mmss(t)
  return { title = "Flying to", v = f.to and Safe(f.to) or "Somewhere", vs = 58, s = s, tv = f.to and Safe(f.to) or "?", ts = 26, tl = left and "In " .. mmss(left) or "Flying to" }
end
function G.landin(o, x)
  local f, t = flight(x)
  local left = landing(f, t)
  if not left then return { title = "In the air for", v = mmss(t), vs = 60, thin = true, tv = mmss(t), tl = "In the air", foot = "The first time on this route. Next time it knows how long it takes." } end
  return { title = "Landing in", v = mmss(left), vs = 60, thin = true, bar = W.Clamp(t / f.secs, 0, 1), tv = mmss(left), tl = "To landing" }
end
function G.line(o, x)
  local f, t = flight(x)
  local part = f.secs and W.Clamp(t / f.secs, 0, 1)
  return { title = "Your route", v = part and ("%d%%"):format(part * 100) or mmss(t), part = part or .5, known = part ~= nil, from = f.from and Safe(f.from) or "", to = f.to and Safe(f.to) or "?", tv = part and ("%d%%"):format(part * 100) or mmss(t), tl = "Of the way" }
end
L.PIECES.line.draw = function(p, d)
  local px, y = title(p, d)
  local w = p.o.w - px * 2
  local top, h = y + 14, 104
  local function at(t) return px + 18 + (w - 36) * t, top + h * .62 - 14 * t - math.sin(t * 2 * math.pi) * h * .42 end
  local n = math.floor(w / 3)
  local r, g, b = T.Hex(p.acc)
  for i = 0, n do
    local t = i / n
    local on = t <= d.part and d.known
    if on or i % 4 == 0 then
      local e = K.take(p, "dot", K.icon)
      local x0, y0 = at(t)
      e:SetTexture(W.MEDIA .. "disc"); e:SetSize(on and 5 or 4, on and 5 or 4); e:SetPoint("CENTER", p, "TOPLEFT", x0, -y0); e:SetDrawLayer("ARTWORK", 0)
      if on then e:SetVertexColor(r, g, b, 1) else e:SetVertexColor(1, 1, 1, .4) end
    end
  end
  for i = 0, 1 do
    local e = K.take(p, "ball", K.icon); e:SetTexture(W.MEDIA .. "disc"); e:SetSize(16, 16); e:SetVertexColor(1, 1, 1, i == 0 and 1 or .75); e:SetDrawLayer("ARTWORK", 2)
    local x0, y0 = at(i); e:SetPoint("CENTER", p, "TOPLEFT", x0, -y0)
  end
  local a = K.take(p, "i", K.icon)
  local x0, y0 = at(d.part); local x1, y1 = at(d.part + .01)
  a:SetTexture(T.Icon("play")); a:SetSize(28, 28); a:SetVertexColor(1, 1, 1); a:SetDrawLayer("ARTWORK", 3); a:SetPoint("CENTER", p, "TOPLEFT", x0, -y0); a:SetRotation(math.atan2(y0 - y1, x1 - x0))
  y = top + h + 16
  local fw = put(p, d.from, 19, { max = w * .4, lines = 1 }, px, y)
  local _, _, m = put(p, d.v, 19, { hex = DIM }, 0, 0); m:ClearAllPoints(); m:SetPoint("TOP", p, "TOPLEFT", px + w / 2, -y)
  local _, th, e = put(p, d.to, 19, { max = w * .4, lines = 1, j = "RIGHT" }, 0, 0); e:ClearAllPoints(); e:SetPoint("TOPRIGHT", p, "TOPLEFT", px + w, -y)
  return p.o.w, y + th + (p.panel and 18 or 0)
end
function G.over(o, x)
  local z = call(GetRealZoneText) or "?"
  local rows, need = {}, nil
  if F.Has() then
    local r = once("zone" .. z .. level(), 60, function() return { F.Zone() } end) or {}
    if r[1] then rows[#rows + 1] = { "Level", r[1] .. " to " .. (r[2] or r[1]) } end
    rows[#rows + 1] = { "You have been here", W.Lasts(F.ZoneSeconds()) }
    if r[3] then rows[#rows + 1] = { "Quests left here", tostring(r[3]) } end
  else rows[1] = { "You have been here", W.Lasts(F.ZoneSeconds()) }; need = "Levels and quests require ForeverDB" end
  return { title = "Now over", v = Safe(z), vs = 30, wide = true, tv = Safe(z), ts = 24, tl = "Now over", rows = rows, need = need }
end
function G.land(o, x)
  local f = flight(x)
  if not f.toId then return { title = "When you land", v = "Not known", s = "This flight began before you logged in", tv = "?", tl = "When you land", rows = {} } end
  local r = once("land" .. f.toId .. ":" .. level(), 120, function() return F.Land(f.toId) end)
  if not r then return { title = "When you land", v = "Nothing known there", vs = 30, tv = "0", tl = "Quests there", rows = {} } end
  local rows = {}
  if r.d then rows[1] = { Safe(r.t), math.floor(r.d) .. " yards" } end
  if r.r then rows[#rows + 1] = { "Repair", math.floor(r.r) .. " yards" } end
  return { title = "When you land", v = r.n == 0 and "No new quests there" or plural(r.n, "quest") .. " in " .. Safe(f.to), vs = 28, c = r.n > 0 and GOLD, wide = true, tv = tostring(r.n), tl = "Quests there", rows = rows }
end
function G.wait(o, x)
  local chat, todo, bags = G.chat({}, { which = "login", since = 0 }), G.todo({}), G.bags({})
  local n = tonumber(chat.tv) or 0
  if E.playing and not game then deal() end
  return { title = "While you wait", v = n > 0 and plural(n, "whisper") or "Nothing new", c = n > 0 and WARN, tv = tostring(n), tl = "Whispers", rows = { { "To do", todo.tv .. " left" }, { "Bags", bags.v } },
    btns = { { "Answer", D.Leave(function() local w = W.Log.whispers[1]; if w then D.Whisper(w.who, w.bn and w.who) end end), off = #W.Log.whispers == 0 }, { W.Games and "Games" or "Memory", function() if W.Games then W.Games.Open() else E.playing = true end end } } }
end
L.PIECES.wait.draw = function(p, d)
  if not E.playing then return K.full(p, d) end
  local px, y = title(p, { title = "Memory" })
  y = cards(p, y + 2, px, p.o.w - px * 2) + 10
  y = buttons(p, { { "Back", function() E.playing = nil end } }, px, y, 200)
  return p.o.w, y + (p.panel and 18 or 0)
end
function G.cost(o, x)
  local f = flight(x)
  local c = W.Char()
  return { title = "What it cost", v = f.cost and W.Money(f.cost) or "Not known", c = GOLD, tv = f.cost and W.Money(f.cost) or "?", tl = "This flight", rows = { { "All flights so far", W.Money(tonumber(c.flown) or 0), c = GOLD }, { "Time in the air", W.Lasts(tonumber(c.flew) or 0) } } }
end
function G.flights()
  local rows = {}
  for k, r in pairs(W.db.flights) do local a, b = k:match("^(.-)>(.*)$"); if a then rows[#rows + 1] = { Safe(a) .. " to " .. Safe(b), mmss(r.s), c = DIM, n = r.n or 1, at = r.at or 0 } end end
  table.sort(rows, function(a, b) if a.n ~= b.n then return a.n > b.n end return a[1] < b[1] end)
  return { title = "My flights", v = #rows == 0 and "None yet" or plural(#rows, "route"), tv = tostring(#rows), tl = "Routes flown", rows = rows, none = "It learns how long each flight takes as you fly" }
end
function G.stop()
  local q, t, _, dist = D.Quest()
  if not q then return { title = "Next stop", v = "No quest tracked", vs = 28, s = "Track one in your quest log", tv = "-", tl = "Next stop" } end
  return { title = "Next stop", v = Safe(t), vs = 28, wide = true, c = GOLD, s = dist and comma(dist) .. " yards from here" or nil, tv = dist and comma(dist) .. " yd" or Safe(t), ts = not dist and 21 or nil, tl = "Next stop" }
end

-- ------------------------------------------------------------------ a new level
-- the last one you reached; in the setup made up from what you have now
local function up(x)
  if F.up and not (x and x.edit) then return F.up end
  local lvl, now = level(), once("stats", 5, F.Stats) or {}
  local was = {}
  for k, v in pairs(now) do was[k] = v - (k == "hp" and 62 or k == "mp" and 37 or 2) end
  local l = F.LevelSoFar()
  return { to = lvl, was = was, now = now, secs = F.LevelTime(), q = l.q or 0, k = l.k or 0, part = l.part, made = true }
end
E.Up = up
function G.lvnum(o, x)
  local u = up(x)
  local s = { not u.part and W.Lasts(u.secs) .. " since level " .. u.to - 1 or nil }          -- (part: counted since the addon came, not the whole level)
  if u.part then return { v = tostring(u.to), tv = tostring(u.to), tl = "Level up", s = "Well done, " .. select(2, W.MyName()), from = tostring(u.to - 1) } end
  if u.q > 0 then s[2] = plural(u.q, "quest") end
  if u.k > 0 then s[#s + 1] = plural(u.k, "kill") end
  return { v = tostring(u.to), tv = tostring(u.to), tl = "Level up", s = table.concat(s, ", "), from = tostring(u.to - 1) }
end
function G.gained(o, x)
  local u = up(x)
  local rows = {}
  local function row(n, a, b) if type(b) == "number" and type(a) == "number" and b > a then rows[#rows + 1] = { n, "+" .. comma(b - a), was = comma(a), now = comma(b), c = GOOD } end end
  local n, w = u.now or {}, u.was or {}
  row("Health", u.hp and u.hp > 0 and n.hp and n.hp - u.hp or w.hp, n.hp)
  row(_G.MANA or "Mana", u.mp and u.mp > 0 and n.mp and n.mp - u.mp or w.mp, n.mp)
  for _, k in ipairs(F.STATS) do row(_G["SPELL_STAT" .. (W.Has(F.STATS, k)) .. "_NAME"] or k, w[k], n[k]) end
  return { title = "What you gained", v = "Level " .. u.to, tv = "+" .. #rows, tl = "Stats up", rows = rows, none = "The game didn't say this time" }
end
local HOW = { bag = "wear it now", quest = "from a quest", vendor = "for sale" }
function G.ups(o, x)
  local lvl = up(x).to
  local rows = {}
  for i, e in ipairs(once("up" .. lvl, 30, function() return F.Upgrades(lvl) end) or {}) do
    rows[i] = { Safe(e.n), e.how == "vendor" and W.Money(e.cost) or e.how == "quest" and ("+%d, quest"):format(e.plus) or HOW.bag, c = e.how == "bag" and GOOD or GOLD, ic = e.how == "bag" and "raid" or e.how == "quest" and "quest" or "tag", icc = e.how == "bag" and GOOD or GOLD }
  end
  return { title = "Upgrades you can use now", v = plural(#rows, "upgrade"), tv = tostring(#rows), tl = "Upgrades", rows = rows, none = F.Has() and "Nothing better right now" or "Nothing better in your bags", need = not F.Has() and "Quest rewards and vendors require ForeverDB" or nil, warn = #rows > 0 }
end
function G.newfor(o, x)
  local u = up(x)
  local lvl, rows = u.to, {}
  local file = select(2, call(UnitClass, "player"))
  local function add(a, b, ic, c) rows[#rows + 1] = { a, b, ic = ic, icc = c or GOLD, c = c or GOLD } end
  if lvl == 40 then add("Riding", "see a riding trainer", "flag"); if file == "WARRIOR" or file == "PALADIN" then add("Plate armor", "you can learn it", "raid") elseif file == "HUNTER" or file == "SHAMAN" then add("Mail armor", "you can learn it", "raid") end
  elseif lvl == 60 then add("Faster riding", "see a riding trainer", "flag") end
  local tp = u.made and (lvl >= 10 and 1 or 0) or F.Talents() or u.talents or 0
  if tp > 0 then add(plural(tp, "talent point"), "to spend", "star", WARN) end
  local need
  if F.Has() then
    local l, sum = F.Spells(lvl)
    if l and #l > 0 then add(#l == 1 and Safe(l[1][1]) or #l .. " spells to learn", sum > 0 and W.Money(sum) or "at your trainer", "book") end
  else need = "Spells to learn require ForeverDB" end
  if lvl == 10 then add("Battlegrounds", "the first one opens", "sword") end
  return { title = "New for you", v = #rows == 0 and "Nothing new" or plural(#rows, "thing"), tv = tostring(#rows), tl = "New for you", rows = rows, none = "Nothing new at this level", need = need }
end
function G.lvdng(o, x)
  local lvl = up(x).to
  local l = once("dng" .. lvl, 60, function() return F.DungeonsFor(lvl) end)
  if not l then return noDB("Dungeons") end
  local rows, n = {}, 0
  for _, e in ipairs(l) do
    -- (what has just come in reach first)
    local r = dungeonRow(e)
    if e.left == 0 then n = n + 1; local new = e.lo - 1 == lvl; r[2] = new and "now in reach" or r[2]; r.c = new and GOOD or r.c; if new then table.insert(rows, 1, r) else rows[#rows + 1] = r end
    else rows[#rows + 1] = r end
  end
  return { title = "Dungeons", v = plural(n, "dungeon") .. " in reach", vs = 28, tv = tostring(n), tl = "In reach", rows = rows }
end
function G.chains(o, x)
  local lvl = up(x).to
  local l = once("chain" .. lvl, 60, function() return F.Chains(lvl) end)
  if not l then return noDB("Quest chains") end
  local rows, any = {}, false
  for i, c in ipairs(l) do if i <= 12 then any = any or c.best >= 3; rows[i] = { Safe(c.n), c.steps .. " steps", c = GOLD, ic = "quest", icc = c.best >= 3 and "#4f9dff" or GOLD } end end
  return { title = "Quest chains worth doing", v = plural(#l, "chain"), tv = tostring(#l), tl = "Quest chains", rows = rows, none = "None open to you right now", foot = any and "Blue: a rare reward at the end" or nil }
end
function G.lvprof(o, x)
  local lvl, rows, any = up(x).to, {}, false
  for _, s in ipairs(F.Professions()) do
    local r = F.RANKS[s.max]
    if r then
      local ok = lvl >= r[3]
      local ready = ok and s.at >= r[2]
      any = any or ready
      rows[#rows + 1] = { Safe(s.n) .. ": " .. r[1], ready and "you can now" or not ok and "level " .. r[3] or "skill " .. r[2], c = ready and GOOD or DIM, ic = s.ic, icc = ready and GOOD or GOLD }
    end
  end
  return { title = "Professions", v = any and "Something to train" or "Nothing to train", vs = 28, tv = any and "Train" or "-", tl = "Professions", rows = rows, none = "No next rank to learn", warn = any }
end
local function chatTo(ch, t)
  local f = C_ChatInfo and C_ChatInfo.SendChatMessage or _G.SendChatMessage
  if not f or C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and W.Plain(C_ChatInfo.InChatMessagingLockdown()) then return false end
  W.Screen.OwnDoing()
  return pcall(f, t, ch)
end
E.Say = chatTo
function E.TellGuild(lvl) return call(IsInGuild) and chatTo("GUILD", ("I just reached level %d!"):format(lvl)) and true or false end
-- a picture without the buttons on it
function E.Picture()
  local st = W.Screen.stage
  E.clean = true
  for _, p in pairs(st.pieces) do for _, k in ipairs({ "b", "card" }) do for _, b in ipairs(p.bits[k] or {}) do b:SetAlpha(0) end end end
  if W.Screen.root then W.Screen.root.x:SetAlpha(0); W.Screen.root.hint:SetAlpha(0) end
  W.After(.2, function() if _G.Screenshot then pcall(Screenshot) end end)
  W.After(.8, function()
    E.clean = nil
    for _, l in ipairs({ st.pieces, st.made }) do for _, p in pairs(l) do for _, k in ipairs({ "b", "card" }) do for _, b in ipairs(p.bits[k] or {}) do b:SetAlpha(1) end end end end
    if W.Screen.root then W.Screen.root.x:SetAlpha(1) end
  end)
end
function G.lvbtn(o, x)
  local lvl = up(x).to
  return { v = "Level " .. lvl, tv = tostring(lvl), tl = "Level", btns = {
    { "Play it again", function() W.Screen.Again() end, main = true }, { "Find my trainer", D.Eye("trainer"), req = "EyeKneed" },
    { "Tell my guild", function() if demo(x) then return "Would be sent" end return E.TellGuild(lvl) and "Told them" or "Not sent" end, off = not call(IsInGuild) },
    { "Take a picture", E.Picture }, { "Close", function() W.Screen.Close("button") end } } }
end
L.PIECES.lvbtn.draw = function(p, d)
  local pad = p.panel and 12 or 0
  local y, w = buttons(p, d.btns, pad, pad, 1500)
  return w + pad * 2, y + pad
end
-- the number: how it comes in, and what flies around it
local function newFx(p)
  local f = CreateFrame("Frame", nil, p); f:SetSize(10, 10); f:EnableMouse(false)
  f.rays = f:CreateTexture(nil, "BACKGROUND"); f.rays:SetTexture(W.MEDIA .. "rays"); f.rays:SetSize(2100, 2100); f.rays:SetPoint("CENTER")
  f.ring = {}
  for i = 1, 2 do f.ring[i] = f:CreateTexture(nil, "BORDER"); f.ring[i]:SetTexture(W.MEDIA .. "ring"); f.ring[i]:SetPoint("CENTER") end
  f.bit = {}
  for i = 1, 40 do local t = f:CreateTexture(nil, "ARTWORK"); t:SetTexture(K.DOT); f.bit[i] = { t = t } end
  f.flash = f:CreateTexture(nil, "OVERLAY"); f.flash:SetTexture(K.DOT); f.flash:SetSize(4200, 2400); f.flash:SetPoint("CENTER")
  return f
end
local function newBig(p)
  local f = CreateFrame("Frame", nil, p); f:SetSize(10, 10); f:EnableMouse(false)
  f.a, f.b = T.Text(f, 96, "b", true), T.Text(f, 96, "b", true)
  for _, t in ipairs({ f.a, f.b }) do t:SetJustifyH("CENTER"); t:SetWordWrap(false); t:SetShadowColor(0, 0, 0, .8); t:SetShadowOffset(2, -2) end
  return f
end
local function ember(b, first) local a = math.random() * 2 * math.pi; b.a, b.r, b.v, b.life, b.age, b.s = a, 60 + math.random() * 120, 60 + math.random() * 150, 1.8 + math.random() * 2.4, first and math.random() * 1.5 or 0, 4 + math.random() * 6 end
L.PIECES.lvnum.draw = function(p, d)
  local w, h = 620, 400
  local hex = p.o.tc ~= "" and p.o.tc or GOLD
  local fx, big = K.take(p, "fx", newFx), K.take(p, "big", newBig)
  fx:SetPoint("CENTER", p, "TOPLEFT", w / 2, -h * .52); fx:SetFrameLevel(p:GetFrameLevel())
  big:SetPoint("CENTER", fx, "CENTER"); big:SetFrameLevel(p:GetFrameLevel() + 1)
  local r, g, b = T.Hex(hex)
  fx.rays:SetVertexColor(r, g, b); for _, t in ipairs(fx.ring) do t:SetVertexColor(r, g, b) end
  for _, e in ipairs(fx.bit) do e.t:SetVertexColor(r, g, b) end
  for _, t in ipairs({ big.a, big.b }) do T.SetFont(t, 96, p.o.fnt, true); t:SetTextColor(1, 1, 1) end
  big.a:SetText(""); big.a:SetText(d.v); big.b:SetText(d.from)
  p.fx, p.big, p.dv = fx, big, d.v
  local a = K.text(p, "Level up", 44, { hex = hex, j = "CENTER" }); a:SetPoint("TOP", p, "TOPLEFT", w / 2, 0); p.lab = a
  local s, _, sh = K.text(p, d.s, 25, { j = "CENTER", max = w, lines = 2 }); s:SetPoint("TOP", p, "TOPLEFT", w / 2, -(h - 40)); p.sub = s
  if not p.fxAt or p.fresh then p.fxAt = p.t0 or GetTime(); for _, e in ipairs(fx.bit) do ember(e, true) end end
  return w, h
end
local function outBack(t) t = t - 1; return 1 + 2.7 * t ^ 3 + 1.7 * t ^ 2 end
L.PIECES.lvnum.step = function(p, dt, now)
  local fx, big, o = p.fx, p.big, p.o
  if not fx then return end
  if p.t0 and p.t0 ~= p.fxAt and p.t0 > p.fxAt then p.fxAt = p.t0 end
  local sp = o.spd or 1
  local t = p.edit and 3 or (now - p.fxAt) * sp
  local how = o.nin or "slam"
  local k = W.Clamp(t / (how == "slam" and .55 or .9), 0, 1)
  local e = 1 - (1 - k) ^ 3
  local scale, alpha, dy = 2.6, k, 0
  if how == "slam" then scale = 2.6 * (k < 1 and 3.2 - 2.2 * outBack(k) or 1); alpha = math.min(1, k * 2.5)
  elseif how == "rise" then dy = -160 * (1 - e); alpha = e
  elseif how == "fade" then scale = 2.6 * (.92 + .08 * e) end
  scale = math.max(.2, scale)
  big:SetScale(scale)
  big.a:ClearAllPoints(); big.b:ClearAllPoints()
  if how == "roll" then
    big.a:SetPoint("CENTER", big, "CENTER", 0, -44 * (1 - e)); big.b:SetPoint("CENTER", big, "CENTER", 0, 44 * e); big.a:SetAlpha(e); big.b:SetAlpha(1 - math.min(1, k * 1.6))
  else big.a:SetPoint("CENTER", big, "CENTER", 0, dy / scale); big.a:SetAlpha(W.Clamp(alpha, 0, 1)); big.b:SetAlpha(0) end
  local s2 = W.Clamp((t - .5) / .5, 0, 1)
  p.lab:SetAlpha(W.Clamp(t / .4, 0, 1)); p.sub:SetAlpha(s2)
  -- (it settles after a while: rings gone, a few embers and soft rays stay)
  local T0 = math.max(0, t - (how == "slam" and .3 or .2))
  for i, r in ipairs(fx.ring) do
    local q = o.fxr == false and 1 or T0 / 2.6 - (i - 1) * .16
    if p.edit and o.fxr ~= false then q = .45 + i * .12 end
    if q <= 0 or q >= 1 then r:SetAlpha(0) else local size = 240 + 1100 * (1 - (1 - q) ^ 2); r:SetSize(size, size); r:SetAlpha((1 - q) * (i == 1 and .9 or .45)) end
  end
  if o.fxy == false then fx.rays:SetAlpha(0) else fx.rays:SetAlpha(W.Clamp(T0 / .5, 0, 1) * (.16 + .22 * math.exp(-T0 * .5))); fx.rays:SetRotation(now * .045) end
  if o.fxf == false or p.edit then fx.flash:SetAlpha(0) else fx.flash:SetVertexColor(1, .97, .88); fx.flash:SetAlpha(T0 > 0 and T0 < .7 and .5 * (1 - T0 / .7) ^ 2 or 0) end
  for i, b in ipairs(fx.bit) do
    if o.fxe == false or T0 <= 0 then b.t:SetAlpha(0) else
      b.age = b.age + dt * sp
      if b.age > b.life then ember(b) end
      local q = b.age / b.life
      local r = b.r + b.v * b.age
      b.t:SetSize(b.s, b.s); b.t:ClearAllPoints(); b.t:SetPoint("CENTER", fx, "CENTER", math.cos(b.a) * r * 1.25, math.sin(b.a) * r + 26 * b.age * b.age); b.t:SetAlpha((1 - q) * math.min(1, q * 6) * .9)
    end
  end
end

-- ------------------------------------------------------------------ logging out
local function played()          -- today, on this character
  local c, d = W.Char(), F.Today()
  local s = type(c.play) == "table" and c.play.d == d and c.play.s or 0
  local from = math.max(type(c.play) == "table" and tonumber(c.play.at) or 0, c.cur and c.cur.start or W.Now(), time({ year = math.floor(d / 10000), month = math.floor(d / 100) % 100, day = d % 100, hour = 0 }))
  return s + math.max(0, W.Now() - from)
end
W:On("PLAYER_LOGOUT", function() local s = played(); W.Char().play = { d = F.Today(), s = s, at = W.Now() } end)
function G.bye(o, x)
  local _, first = W.MyName()
  local t = E.leaving and math.max(0, 20 - (GetTime() - E.leaving)) or demo(x) and 14 or nil
  return { v = "Good night, " .. first, s = "You played " .. W.Lasts(played()) .. " today." .. (t and (" Logging out in %d seconds."):format(math.ceil(t)) or ""), part = t and 1 - t / 20 or 0, tv = t and tostring(math.ceil(t)) or "-", tl = "Logging out" }
end
L.PIECES.bye.draw = function(p, d)
  local pad = p.panel and 22 or 0
  local w1, h1 = put(p, d.v, 66, { bold = true, hex = K.colour(p, p.o.tc ~= "" and p.o.tc or nil) }, pad, pad)
  local w2, h2 = put(p, d.s, 26, { hex = p.panel and DIM or T.TEXT }, pad, pad + h1 + 4)
  local w, y = math.max(640, w1, w2), pad + h1 + h2 + 18
  local a, b = K.take(p, "bar", K.icon), K.take(p, "bar", K.icon)
  a:SetTexture(K.DOT); a:SetVertexColor(1, 1, 1, .2); a:SetSize(w, 5); a:SetPoint("TOPLEFT", p, "TOPLEFT", pad, -y); a:SetDrawLayer("ARTWORK", 0)
  b:SetTexture(K.DOT); b:SetVertexColor(T.Hex(p.acc)); b:SetSize(math.max(1, w * d.part), 5); b:SetPoint("TOPLEFT", p, "TOPLEFT", pad, -y); b:SetDrawLayer("ARTWORK", 1)
  return w + pad * 2, y + 5 + pad
end
function G.today()
  local c = W.Char().cur or {}
  local rows, up1 = {}, c.lv1 and c.lv0
  local me = call(GetMoney) or 0
  rows[1] = { "Quests done", tostring(c.quests or 0) }
  if me > 0 and c.gold0 then local g = me - c.gold0; rows[2] = { "Gold", g == 0 and "No change" or (g < 0 and "-" or "+") .. W.Money(g), c = g < 0 and WARN or g > 0 and GOOD or nil } end
  local xp = F.Pace()
  if xp > 0 then rows[#rows + 1] = { "Experience", comma(xp) } end
  if c.best then rows[#rows + 1] = { "Best drop", Safe(c.best), c = ({ [2] = "#5bd75b", [3] = "#4f9dff", [4] = "#c08bff", [5] = "#ff9d3c" })[c.bestq] } end
  return { title = "Since you logged in", v = up1 and ("Level %d to %d"):format(c.lv0, c.lv1) or W.Lasts(W.Now() - (c.start or W.Now())), c = up1 and GOLD, tv = tostring(c.quests or 0), tl = "Quests done", rows = rows }
end
function G.fornext(o, x)
  local l = {}
  local q, t = D.Quest()
  if q then l[1] = "go on with \"" .. Safe(t) .. "\"" end
  for _, s in ipairs(F.Professions()) do local r = F.RANKS[s.max]; if r and s.at >= r[2] and level() >= r[3] and #l < 3 then l[#l + 1] = "train " .. Safe(s.n) end end
  local g = G.gear({}); if g.warn and #l < 3 then l[#l + 1] = "repair your gear" end
  local s = table.concat(l, ", then "); s = #l == 0 and "Nothing in particular. Rest well." or s:sub(1, 1):upper() .. s:sub(2) .. "."
  return { title = "For next time", v = s, vs = 23, wide = true, thin = true, tv = tostring(#l), tl = "For next time", btns = { { "Leave a note for a character", function() E.NoteBox() end },
    { "Stay logged in", function() if E.leaving and _G.CancelLogout then pcall(CancelLogout) end W.Screen.Close("stay") end } } }
end

-- ------------------------------------------------------------------ a break
-- W.db.brk = { till = server time, len = seconds }: it goes on over a /reload
function E.Break(min) W.db.brk = { till = W.Now() + min * 60, len = min * 60, min = min } end
function G.count(o, x)
  local b = type(W.db.brk) == "table" and tonumber(W.db.brk.till) and W.db.brk or nil
  if not b or demo(x) then b = { till = W.Now() + 582, len = 600, min = 10 } end
  local left = math.max(0, b.till - W.Now())
  return { v = left > 0 and mmss(left) or "Any moment", s = o.big1 and o.big1 ~= "" and Safe(o.big1) or "Back in a moment", part = W.Clamp(left / math.max(1, tonumber(b.len) or 600), 0, 1), min = b.min, tv = left > 0 and mmss(left) or "Now", tl = "Back in", made = demo(x) }
end
L.PIECES.count.draw = function(p, d)
  local w, y = 760, 0
  local function mid(str, size, a, yy) a.j = "CENTER"; local f, _, h = K.text(p, str, size, a); f:SetPoint("TOP", p, "TOPLEFT", w / 2, -yy); return h end
  y = y + mid(d.s, 68, { bold = true, max = w, lines = 1, hex = K.colour(p, p.o.tc ~= "" and p.o.tc or nil) }, y) + 4
  local big = K.take(p, "big", newBig)
  for _, t in ipairs({ big.a, big.b }) do T.SetFont(t, 96, p.o.fnt, false) end
  big:SetFrameLevel(p:GetFrameLevel() + 1); big:SetScale(#d.v > 6 and 1.1 or 1.9); big:SetPoint("CENTER", p, "TOPLEFT", w / 2 / big:GetScale(), -(y + 96) / big:GetScale())
  big.a:ClearAllPoints(); big.a:SetPoint("CENTER"); big.a:SetText(""); big.a:SetText(d.v); big.a:SetAlpha(1); big.b:SetText(""); big.b:SetAlpha(0); big.a:SetTextColor(1, 1, 1)
  y = y + 206
  local a, b = K.take(p, "bar", K.icon), K.take(p, "bar", K.icon)
  a:SetTexture(K.DOT); a:SetVertexColor(1, 1, 1, .2); a:SetSize(w, 6); a:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -y); a:SetDrawLayer("ARTWORK", 0)
  b:SetTexture(K.DOT); b:SetVertexColor(T.Hex(p.acc)); b:SetSize(math.max(1, w * d.part), 6); b:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -y); b:SetDrawLayer("ARTWORK", 1)
  y = y + 28
  if not K.hidden(p.o, "btns") then
    local l = {}
    for i, m in ipairs({ 5, 10, 15, 30 }) do l[i] = { m .. " min", function() if not d.made then E.Break(m) end end, on = d.min == m } end
    l[5] = { "I'm back", function() W.Screen.Close("button") end, main = true }
    y = buttons(p, l, 0, y, w, true)
  end
  return w, y
end
function G.big(o) local a = o.big1 and o.big1 ~= "" and Safe(o.big1) or "Your words here"; return { v = a, vs = 60, s = o.big2 and o.big2 ~= "" and Safe(o.big2) or nil, tv = a, ts = 26, tl = "" } end

-- ------------------------------------------------------------------ the group photo
local function newBody(p)
  local ok, m = pcall(CreateFrame, "PlayerModel", nil, p)
  m:EnableMouse(false)
  pcall(m.SetScript, m, "OnModelLoaded", function(s) pcall(s.SetAnimation, s, s.act or 0); if s.SetPortraitZoom then pcall(s.SetPortraitZoom, s, 0) end pcall(s.SetFacing, s, s.way or 0) end)
  return m
end
local EM = { "Wave", "Cheer", "Flex", "Point", "Bow" }
local shot = { names = true }
function G.lineup(o, x)
  local l = {}
  for i, u in ipairs(units()) do
    local lvl, class, file = call(UnitLevel, u), call(UnitClass, u)
    l[i] = { u = u, n = nameOf(u), s = (type(lvl) == "number" and lvl > 0 and lvl .. " " or "") .. (type(class) == "string" and class or ""), here = i == 1 or call(UnitIsVisible, u) ~= false, c = classHex(file or select(2, call(UnitClass, u))) }
  end
  return { v = plural(#l, "player"), tv = tostring(#l), tl = "In the picture", l = l }
end
L.PIECES.lineup.draw = function(p, d)
  local w, h = p.o.lw or 1500, p.o.lh or 560
  local n = #d.l
  local cw = math.min(w / n, 460)
  local x0 = (w - cw * n) / 2
  for i, e in ipairs(d.l) do
    local m = K.take(p, "body", newBody)
    m:SetSize(cw, h); m:SetPoint("TOPLEFT", p, "TOPLEFT", x0 + (i - 1) * cw, 0); m:SetFrameLevel(p:GetFrameLevel() + 1)
    m.way = n > 1 and math.rad(((n + 1) / 2 - i) * -7) or 0
    local act = L.ANIM[shot.dance and "Dance" or EM[(i - 1) % #EM + 1]]
    local id = tostring(call(UnitGUID, e.u) or e.u) .. tostring(e.here)
    if m.who ~= id or p.fresh then m.who, m.act = id, act; pcall(m.ClearModel, m); pcall(m.SetUnit, m, e.u)
    elseif m.act ~= act then m.act = act; pcall(m.SetAnimation, m, act) end
    if shot.names and p.o.names ~= false then
      local cx = x0 + (i - .5) * cw
      local f, _, fh = K.text(p, e.n, 24, { bold = true, hex = L.Light(e.c), j = "CENTER", max = cw, lines = 1 }); f:SetPoint("TOP", p, "TOPLEFT", cx, -(h + 6))
      local g = K.text(p, e.here and e.s or "too far away", 19, { hex = e.here and T.TEXT or WARN, j = "CENTER", max = cw, lines = 1 }); g:SetPoint("TOP", p, "TOPLEFT", cx, -(h + 8 + fh))
    end
  end
  local y = h + 74
  if not K.hidden(p.o, "btns") then
    y = buttons(p, { { shot.dance and "Back to waving" or "Everybody dance", function() shot.dance = not shot.dance end, main = true, key = "d" }, { "Take a picture", E.Picture, key = "p" }, { shot.names and "Hide the names" or "Show the names", function() shot.names = not shot.names end, key = "n" }, { "Close", function() W.Screen.Close("button") end } }, 0, y, w, true)
  end
  return w, y
end
function G.where()
  local r = W.Char().run
  local day = tonumber(date("%d")) .. " " .. date("%B")
  if F.inside and type(r) == "table" then
    local s = { day, W.Lasts(W.Now() - r.at) }
    if r.boss > 0 then s[#s + 1] = r.boss == 1 and "1 boss" or r.boss .. " bosses" end
    if r.dead > 0 then s[#s + 1] = "you died " .. (r.dead == 1 and "once" or r.dead .. " times") end
    return { v = Safe(r.n), vs = 52, s = table.concat(s, ", "), tv = Safe(r.n), ts = 24, tl = day }
  end
  local z = call(GetRealZoneText) or "Azeroth"
  return { v = Safe(z), vs = 52, s = day, tv = Safe(z), ts = 24, tl = day }
end

-- ------------------------------------------------------------------ a screen others can see (a stream): no names, gold or mail
local ROWS = { chat = 1, mail = 1, guild = 1, friends = 1, near = 1, chars = 1, group = 1, auc = 1, missed = 1, orders = 1, cd = 1, session = 1, today = 1 }
function W.Mask(k, d)
  if ROWS[k] then d.rows, d.none, d.btns = nil, nil, nil; if k ~= "friends" and k ~= "guild" and k ~= "chat" then d.s = nil end end
  if k == "chat" and #W.Log.whispers > 0 then local n = tonumber(d.tv) or 0; d.v = plural(n, "whisper") .. " waiting" end
  if k == "mail" or k == "gold" or k == "week" or k == "cost" or k == "goal" then return { title = d.title, v = "Hidden", tv = "-", tl = d.title or L.PIECES[k].n, rows = {}, days = d.days and {} } end
  if k == "chars" or k == "bags" or k == "session" or k == "today" then d.s, d.rows = nil, nil end
  if k == "name" then local _, first = W.MyName(); d.v, d.tv, d.ts, d.s = first, first, nil, (d.s or ""):match("^(.-),") or d.s end
  if k == "note" or k == "memo" or k == "todo" then d.v, d.tv, d.s, d.rows, d.btns, d.title, d.tl = "Hidden", "-", nil, {}, nil, L.PIECES[k].n, L.PIECES[k].n end
  if k == "lineup" then for i, e in ipairs(d.l) do e.n = i == 1 and select(2, W.MyName()) or "Player " .. i end end
  if k == "news" then d.v, d.s, d.foot = "Back soon", nil, nil end
  return d
end

-- ------------------------------------------------------------------ writing a note for a character
local box
function E.NoteBox(done)
  local parent = W.Screen.root
  if not parent or W.InCombat() then return end
  if not box then
    box = CreateFrame("Frame", "WelcomeMatNote", parent); box:SetSize(560, 100); box:SetPoint("CENTER"); box:SetFrameLevel(parent:GetFrameLevel() + 270); box:EnableMouse(true)
    box:SetScript("OnMouseDown", function() T.Blur() end)
    box.inn = CreateFrame("Frame", nil, box); box.inn:SetPoint("TOPLEFT", 24, -22); box.inn:SetSize(512, 10)
    box.l = T.List(box.inn, 512)
    W:On("WM_CLOSE", function() box:Hide() end); W:On("WM_OPEN", function() box:Hide() end)
  end
  local list = {}
  for g, r in pairs(W.db.chars) do if type(r) == "table" and r.name then list[#list + 1] = { g, tostring(r.name):match("^%S+"), r.level or 0 } end end
  table.sort(list, function(a, b) if a[3] ~= b[3] then return a[3] > b[3] end return a[2] < b[2] end)
  while #list > 12 do table.remove(list) end
  box.to = box.to or W.guid
  box.text = ""
  local function draw()
    local r, g, b = T.Hex(W.Setup.Accent())
    T.Paint(box, .06, .08, .11, 1, 8, true, r, g, b, 1)
    local l = box.l
    l:Begin()
    l:Head("A note for a character")
    l:Choice("It shows when you log in on", list, box.to, function(v) box.to = v; draw() end, 4)
    l:Edit("What do you want to say?", box.text, function(v) box.text = v end, 200, 3)
    l:Buttons({ { "Leave it there", function()
      local t = box.text:gsub("%c", " "):gsub("^%s+", ""):gsub("%s+$", "")
      if t == "" then return end
      while #W.db.notes >= 40 do table.remove(W.db.notes, 1) end
      table.insert(W.db.notes, { to = box.to, from = select(2, W.MyName()), text = t, at = W.Now() })
      T.Blur(); box:Hide(); W:Send("WM_DATA")
    end, { main = true } }, { "Never mind", function() T.Blur(); box:Hide() end } }, 2, 38)
    box:SetHeight(l:End() + 40)
  end
  draw()
  box:Show()
end
function E.NoteOpen() return box and box:IsShown() end
function E.CloseNote() if box and box:IsShown() then T.Blur(); box:Hide(); return true end end
