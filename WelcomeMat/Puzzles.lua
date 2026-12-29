-- The quiet minigames (user 2026-12-27: "words searches, sodoku, daily wow wordle widget"): the word of the day, word search, sudoku,
-- and the pairs that were here first. What you began is kept until you finish it. The words and number puzzles are in Words.lua.
local W = WelcomeMat
local T, M, Z, B, E = W.Theme, W.Games, W.Scores, W.Bank, W.Extra
local DIM, GOLD, GOOD, WARN, TEXT = T.DIM, T.GOLD, T.GOOD, T.WARN, T.TEXT
local db = function() return W.db.games end
local DAYS, FIND = {}, {}
for w in B.DAY:gmatch("%a+") do DAYS[#DAYS + 1] = w end
for w in B.FIND:gmatch("%a+") do FIND[#FIND + 1] = w end
-- chance that comes out the same for everybody on the same day
local function dice(seed) local s = seed % 2147483646 + 1; return function(n) s = s * 16807 % 2147483647; return s % n + 1 end end
local function mix(l, d) for i = #l, 2, -1 do local j = d(i); l[i], l[j] = l[j], l[i] end return l end
local function anyDice() return function(n) return math.random(n) end end
local function clockUp(pg, s, dt)          -- the time counts while you look at it
  s.secs = (s.secs or 0) + dt
  local t = M.MMSS(math.floor(s.secs))
  if pg.said ~= t then pg.said = t; M.Say(pg.time, t) end
end
-- on the ground a puzzle that was begun waits until you say so, and can't be looked at meanwhile: the clock stands still
local function wait(f, s)
  local on = not Z.Air() and not s.done and s.secs >= 3
  if on and not f.wait then
    local w = CreateFrame("Frame", nil, f); f.wait = w
    w:SetAllPoints(); w:SetFrameLevel(f:GetFrameLevel() + 60); w:EnableMouse(true)
    T.Paint(w, .059, .078, .11, 1, 0)
    w.a, w.b = M.Text(w, 42, true), M.Text(w, 24, true, GOLD)
    w.a:SetPoint("TOP", 0, -230); w.b:SetPoint("TOP", w.a, "BOTTOM", 0, -12); w.a:SetJustifyH("CENTER"); w.b:SetJustifyH("CENTER")
    w.go = M.Button(w, 220, 60, "Resume", function() w:Hide(); M.Draw() end, { main = true, size = 24 }); w.go:SetPoint("TOP", 0, -370)
  end
  if not f.wait then return end
  if on then M.Say(f.wait.a, "Paused"); M.Say(f.wait.b, M.MMSS(math.floor(s.secs))) end
  f.wait:SetShown(on)
end
local function waiting(f) return f and f.wait and f.wait:IsShown() or false end
local function goOn(f, key)             -- (a key while it waits: Space or Enter goes on, the others are the game's: you can walk)
  if key ~= "SPACE" and key ~= "ENTER" then return false end
  f.wait:Hide(); M.Draw()
  return true
end
-- begun and finished on one flight: it counts for that route
-- -> the route, was it on the ground (or not wholly on one flight)
local function place(s)
  local r, f = Z.Route(), W.Facts.fly
  if not f or not s.fly or s.ground then return nil, true end
  return s.fly == f.at and s.route == r and r or nil, false            -- (begun on one flight and finished on the next: in the air, no route)
end
local function down(s) if not s.done and not Z.Air() then s.ground = true end end      -- (it goes on while you stand on the ground)
local function add(code, v, s) local r, ground = place(s); return Z.Add(code, v, r, nil, ground) end
local function mark(s) s.ground, s.route, s.fly = nil, Z.Route(), W.Facts.fly and W.Facts.fly.at or nil end

-- ------------------------------------------------------------------ the word of the day (one for the whole account: you can't guess it twice)
local GREEN, YELLOW, GREY = { .247, .604, .333 }, { .725, .541, .118 }, { .224, .259, .31 }
local EMPTY = { .086, .114, .153 }
function M.Word()
  if not W.db then return nil end
  local w, day = db().word, Z.Day()
  if w.day ~= day or w.set ~= B.V or type(w.g) ~= "table" then
    local g = db()
    -- (the run goes on only if yesterday's was found)
    if g.word.day ~= day - 1 or not g.word.won then if g.word.day ~= day then g.run = 0 end end
    w = { day = day, set = B.V, g = {}, now = "" }
    g.word = w
  end
  w.word = DAYS[(day - 20800) % #DAYS + 1]
  w.now = type(w.now) == "string" and w.now or ""
  for i = #w.g, 1, -1 do if type(w.g[i]) ~= "string" or not w.g[i]:find("^%u%u%u%u%u$") then table.remove(w.g, i) end end
  w.won = w.g[#w.g] == w.word
  w.done = w.won or #w.g >= 6
  return w
end
function M.WordRun() M.Word(); return tonumber(db().run) or 0 end
-- 2 = right place, 1 = somewhere else, 0 = not in it
function M.WordMark(guess, word)
  local r, left = { 0, 0, 0, 0, 0 }, {}
  for i = 1, 5 do local c = word:sub(i, i); if guess:sub(i, i) == c then r[i] = 2 else left[c] = (left[c] or 0) + 1 end end
  for i = 1, 5 do local c = guess:sub(i, i); if r[i] == 0 and (left[c] or 0) > 0 then r[i] = 1; left[c] = left[c] - 1 end end
  return r
end
local function press(k)
  local w = M.Word()
  if w.done then return end
  if k == "<" then w.now = w.now:sub(1, -2)
  elseif k == ">" then
    if #w.now < 5 then return end
    w.g[#w.g + 1], w.now = w.now, ""
    w = M.Word()
    if w.done then
      local g = db()
      g.wn = (tonumber(g.wn) or 0) + 1
      if w.won then
        g.run, g.wok, g.wsum = (tonumber(g.run) or 0) + 1, (tonumber(g.wok) or 0) + 1, (tonumber(g.wsum) or 0) + #w.g
        Z.Add("d", #w.g, nil, g.run)
      else g.run = 0 end
    end
  elseif #w.now < 5 then w.now = w.now .. k end
  M.Draw()
end
M.WordPress = press
M.pages.word = {
  build = function(f)
    f.c = {}
    for y = 1, 6 do f.c[y] = {}; for x = 1, 5 do local c = M.Cell(f, 74, 74, 40); c:SetPoint("TOPLEFT", 246 + (x - 1) * 82, -26 - (y - 1) * 82); f.c[y][x] = c end end
    f.k = {}
    for y, row in ipairs({ "QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM" }) do
      local wide = #row * 65 - 7
      local x0 = 26 + (842 - wide) / 2
      for i = 1, #row do
        local k = row:sub(i, i)
        local b = M.Cell(f, 58, 62, 25, function() press(k) end); b:SetPoint("TOPLEFT", x0 + (i - 1) * 65, -536 - (y - 1) * 69)
        f.k[k] = b
      end
      if y == 3 then
        f.enter = M.Button(f, 92, 62, "Enter", function() press(">") end, { size = 20 }); f.enter:SetPoint("TOPLEFT", x0 - 99, -674)
        f.del = M.Button(f, 92, 62, "Back", function() press("<") end, { size = 20 }); f.del:SetPoint("TOPLEFT", x0 + wide + 7, -674)
      end
    end
    f.l = M.List(f, 930, -30, 596, 1.2)
  end,
  open = function() M.Draw() end,
  step = function(f) if f.day ~= Z.Day() then M.Draw() end end,             -- (midnight: another word)
  draw = function(f)
    local w = M.Word()
    f.day = w.day
    local best = {}
    for y = 1, 6 do
      local g = w.g[y]
      local s = g or y == #w.g + 1 and not w.done and w.now or ""
      local m = g and M.WordMark(g, w.word)
      for x = 1, 5 do
        local c = m and (m[x] == 2 and GREEN or m[x] == 1 and YELLOW or GREY) or #s >= x and { .16, .21, .28 } or EMPTY
        f.c[y][x]:Set(s:sub(x, x), c[1], c[2], c[3])
        if m then local k = g:sub(x, x); best[k] = math.max(best[k] or -1, m[x]) end
      end
    end
    for k, b in pairs(f.k) do local v = best[k]; if not v then b:Set(k, 1, 1, 1, .16) else local c = v == 2 and GREEN or v == 1 and YELLOW or GREY; b:Set(k, c[1], c[2], c[3], 1, v == 0 and "#98a3b1" or TEXT) end end
    local l, g = f.l, db()
    l:Begin()
    l:Head("A new word from Azeroth every day, the same one for everybody")
    l:Note("Green: right place. Gold: in the word, somewhere else. Type it or press the letters; Enter tries it.")
    if w.done then
      l:Label(w.won and "Found it in " .. (#w.g == 1 and "1 try" or #w.g .. " tries") or "The word was " .. w.word, 32, w.won and GOOD or TEXT, 0, nil, true); l:Gap(42)
      l:Note("Next word in " .. W.Lasts(Z.DayLeft()) .. ".", TEXT)
      if w.won then
        local guild = IsInGuild and W.Plain(IsInGuild())
        l:Buttons({ { w.told and "Told" or "Tell my guild", function() if E.Say("GUILD", ("Welcome Mat, word of the day: found in %s."):format(#w.g == 1 and "1 try" or #w.g .. " tries")) then M.Word().told = true; M.Draw() end end, { main = not w.told, off = w.told or not guild, size = 18 } } }, 2, 44)
      end
    end
    local n, ok = tonumber(g.wn) or 0, tonumber(g.wok) or 0
    l:Note(("In a row: %s     Found: %s     Tries on average: %s"):format(M.WordRun() == 1 and "1 day" or M.WordRun() .. " days", n > 0 and math.floor(ok / n * 100 + .5) .. "%" or "-", ok > 0 and ("%.1f"):format((tonumber(g.wsum) or 0) / ok) or "-"), TEXT)
    l:Head("Guild today")
    M.Rows(l, Z.List("d", "day", "guild"), "d", "day", 7, "Nobody has it yet.")
    l:Note("Others see how many tries you needed, never your letters.")
    l:End()
  end,
  key = function(_, key)
    if key == "BACKSPACE" then press("<") return true elseif key == "ENTER" or key == "NUMPADENTER" then press(">") return true
    elseif key:find("^%u$") then press(key) return true end
  end }

-- ------------------------------------------------------------------ word search
local N = 12
local WAYS = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 }, { -1, 0 }, { 0, -1 } }
local NOT = {}
for w in B.NOT:gmatch("%a+") do NOT[#NOT + 1] = w:gsub("%a", function(c) return string.char((c:byte() - 66) % 26 + 65) end) end
local function rude(g)
  local s = {}
  for y = 0, N - 1 do s[#s + 1] = g:sub(y * N + 1, y * N + N) end
  for x = 1, N do local t = ""; for y = 0, N - 1 do t = t .. g:sub(y * N + x, y * N + x) end s[#s + 1] = t end
  for k = 1 - N, 2 * N do
    local a, b = "", ""
    for y = 0, N - 1 do local p, q = k + y, k - y; if p >= 1 and p <= N then a = a .. g:sub(y * N + p, y * N + p) end if q >= 1 and q <= N then b = b .. g:sub(y * N + q, y * N + q) end end
    s[#s + 1], s[#s + 2] = a, b
  end
  local all = table.concat(s, " ")
  all = all .. " " .. all:reverse()
  for _, w in ipairs(NOT) do if all:find(w, 1, true) then return true end end
  return false
end
-- -> letters (a row after the other), { [word] = { first, last } }
function M.MakeFind(d)
  for _ = 1, 60 do
    local pool, words = mix(W.Copy(FIND), d), {}
    -- (no word that is a part of another one)
    for _, w in ipairs(pool) do
      local ok = #words < 8
      for _, o in ipairs(words) do if o:find(w, 1, true) or w:find(o, 1, true) or o:find(w:reverse(), 1, true) or w:find(o:reverse(), 1, true) then ok = false end end
      if ok then words[#words + 1] = w end
    end
    table.sort(words, function(a, b) if #a ~= #b then return #a > #b end return a < b end)
    local g, pos, fine = {}, {}, true
    for _, w in ipairs(words) do
      local put = false
      for _ = 1, 200 do
        local v, x, y = WAYS[d(#WAYS)], d(N) - 1, d(N) - 1
        local ex, ey = x + v[1] * (#w - 1), y + v[2] * (#w - 1)
        if ex >= 0 and ex < N and ey >= 0 and ey < N then
          local ok = true
          for i = 0, #w - 1 do local c = g[(y + v[2] * i) * N + x + v[1] * i + 1]; if c and c ~= w:sub(i + 1, i + 1) then ok = false break end end
          if ok then
            for i = 0, #w - 1 do g[(y + v[2] * i) * N + x + v[1] * i + 1] = w:sub(i + 1, i + 1) end
            pos[w] = { y * N + x + 1, ey * N + ex + 1 }
            put = true
            break
          end
        end
      end
      if not put then fine = false break end
    end
    if fine then
      for _ = 1, 8 do
        local o = {}
        for i = 1, N * N do local k = d(22); o[i] = g[i] or ("ABCDEFGHIKLMNOPRSTUVWY"):sub(k, k) end
        local s = table.concat(o)
        if not rude(s) then return s, pos end
      end
    end
  end
end
local function path(a, b)       -- the squares from one to another, when they are on one line
  local x, y = (a - 1) % N, math.floor((a - 1) / N)
  local dx, dy = (b - 1) % N - x, math.floor((b - 1) / N) - y
  local n = math.max(math.abs(dx), math.abs(dy))
  if dx ~= 0 and dy ~= 0 and math.abs(dx) ~= math.abs(dy) then return {} end
  local sx, sy, l = dx == 0 and 0 or dx / math.abs(dx), dy == 0 and 0 or dy / math.abs(dy), {}
  for i = 0, n do l[i + 1] = (y + sy * i) * N + x + sx * i + 1 end
  return l
end
local function findNew()
  local g, pos = M.MakeFind(anyDice())
  local s = { g = g, pos = pos, f = {}, secs = 0 }
  mark(s)
  db().find = s
  return s
end
local function findNow()
  local s = db().find
  local ok = type(s.g) == "string" and #s.g == N * N and type(s.pos) == "table" and type(s.f) == "table" and type(s.secs) == "number"
  local n = 0
  if ok then for w, p in pairs(s.pos) do if type(w) ~= "string" or type(p) ~= "table" or not s.g:sub(tonumber(p[1]) or 0, tonumber(p[1]) or 0):find("%u") or not s.g:sub(tonumber(p[2]) or 0, tonumber(p[2]) or 0):find("%u") then ok = false end n = n + 1 end end
  if not ok or n ~= 8 then return findNew() end
  return s
end
local function found(s) local n = 0; for w in pairs(s.pos) do if s.f[w] then n = n + 1 end end return n end
function M.FindTry(a, b)
  local s = findNow()
  for w, p in pairs(s.pos) do
    if not s.f[w] and (p[1] == a and p[2] == b or p[1] == b and p[2] == a) then
      s.f[w] = true
      if found(s) == 8 and not s.done then s.done = true; s.new = add("f", math.max(1, math.floor(s.secs + .5)), s); s.new = s.new.no and "Too long for the list" or s.new.all and "Your best time" or s.new.route and "Your best on this route" or nil end
      return w
    end
  end
end
local function under(f)          -- the square under the mouse
  local x, y = GetCursorPosition()
  local s, l, t = f.grid:GetEffectiveScale(), f.grid:GetLeft(), f.grid:GetTop()
  if not l then return nil end
  x, y = math.floor((x / s - l) / 58), math.floor((t - y / s) / 58)
  if x < 0 or y < 0 or x >= N or y >= N then return nil end
  return y * N + x + 1
end
M.pages.find = {
  build = function(f)
    f.grid = M.Box(f, N * 58, N * 58, .086, .114, .153, 1); f.grid:SetPoint("TOPLEFT", 60, -48); f.grid:EnableMouse(true)
    f.c = {}
    for i = 1, N * N do local c = M.Cell(f.grid, 58, 58, 28); c:SetPoint("TOPLEFT", (i - 1) % N * 58, -math.floor((i - 1) / N) * 58); f.c[i] = c end
    -- (press the first letter and the last one, or drag from one to the other)
    f.grid:SetScript("OnMouseDown", function(_, b)
      if b ~= "LeftButton" then return end
      local i = under(f)
      if not i or findNow().done then return end
      if f.a and f.a ~= i then f.drag = nil; M.FindTry(f.a, i); f.a = nil else f.drag, f.a = i, f.a ~= i and i or nil; f.again = f.a == nil end
      M.Draw()
    end)
    f.grid:SetScript("OnMouseUp", function(_, b)
      if b ~= "LeftButton" or not f.drag then return end
      local i, a = under(f), f.drag
      f.drag, f.to = nil, nil
      if i and i ~= a then M.FindTry(a, i); f.a = nil end
      M.Draw()
    end)
    f.time = M.Text(f, 40, true, GOLD); f.time:SetPoint("TOPLEFT", 830, -44)
    f.l = M.List(f, 830, -108, 690, 1.2)
  end,
  open = function(f)
    f.a, f.drag, f.to, f.said = nil, nil, nil, nil
    local s = findNow()
    if s.done then s = findNew() elseif found(s) == 0 and s.secs < 3 then mark(s) end
    wait(f, s)
    clockUp(f, s, 0); M.Draw()
  end,
  held = function() local s = db().find; return type(s.secs) == "number" and s.secs >= 3 and not s.done and M.MMSS(math.floor(s.secs)) or nil end,
  key = function(f, key) return waiting(f) and goOn(f, key) end,
  step = function(f, dt)
    if waiting(f) then return end
    local s = findNow()
    down(s)
    if not s.done then clockUp(f, s, dt) end
    if f.drag then local i = under(f); if i ~= f.to then f.to = i; M.Draw() end end
  end,
  draw = function(f)
    local s = findNow()
    local lit = {}
    for w, p in pairs(s.pos) do if s.f[w] then for _, i in ipairs(path(p[1], p[2])) do lit[i] = 1 end end end
    if f.drag and f.to then for _, i in ipairs(path(f.drag, f.to)) do lit[i] = 2 end end
    if f.a then lit[f.a] = 2 elseif f.drag then lit[f.drag] = 2 end
    for i = 1, N * N do local k = lit[i]; if k == 2 then f.c[i]:Set(s.g:sub(i, i), .353, .663, 1, 1) elseif k then f.c[i]:Set(s.g:sub(i, i), .5, .86, .54, .34) else f.c[i]:Set(s.g:sub(i, i), 1, 1, 1, 0) end end
    local l = f.l
    l:Begin()
    local n = found(s)
    l:Head(s.done and "All 8 found" .. (s.new and ". " .. s.new or "") or n .. " of 8 words found")
    local ws = {}
    for w in pairs(s.pos) do ws[#ws + 1] = w end
    table.sort(ws)
    for i, w in ipairs(ws) do
      local c = (i - 1) % 3
      l:Label((s.f[w] and "|cff7fdc8a" or "") .. w .. (s.f[w] and "|r" or ""), 21, TEXT, c * 190, 186, true)
      if c == 2 or i == #ws then l:Gap(36) end
    end
    l:Gap(4)
    l:Note("Drag over a word, or press its first letter and then its last. Words go across, down, slanting and backwards.")
    l:Buttons({ { s.done and "Play again" or "Other words", function() findNew(); f.said = nil; clockUp(f, findNow(), 0); f.a = nil; M.Draw() end, { main = s.done, size = 18 } } }, 3, 44)
    M.Here(l, "f", "all", 5, "Counts when you begin and finish it in the air.")
    l:End()
  end }

-- ------------------------------------------------------------------ sudoku
local LEVELS = { { "day", "Today's" }, { "1", "Easy" }, { "2", "Medium" }, { "3", "Hard" } }
-- one of the bank turned into another one: numbers renamed, rows and columns moved within their bands, mirrored
function M.MakeSud(src, d)
  local num = mix({ 1, 2, 3, 4, 5, 6, 7, 8, 9 }, d)
  local function lines() local o = {}; for _, b in ipairs(mix({ 0, 1, 2 }, d)) do for _, i in ipairs(mix({ 0, 1, 2 }, d)) do o[#o + 1] = b * 3 + i end end return o end
  local rows, cols, turn, o = lines(), lines(), d(2) == 1, {}
  for y = 1, 9 do
    for x = 1, 9 do
      local a, b = rows[y], cols[x]
      if turn then a, b = b, a end
      local c = src:byte(a * 9 + b + 1)
      o[#o + 1] = c >= 97 and string.char(96 + num[c - 96]) or string.char(48 + num[c - 48])
    end
  end
  return table.concat(o)
end
local held                      -- today's that is on the screen: it stays there past midnight until you leave it
local function sudNew(k)
  local day = Z.Day()
  local d = k == "day" and dice(day * 7919 + 13) or anyDice()
  local bank = B.SUD[k == "day" and 2 or tonumber(k)]
  local s = { p = M.MakeSud(bank[d(#bank)], d), v = {}, secs = 0, day = k == "day" and day or nil }
  db().sud[k] = s
  if k == "day" then held = s end
  return s
end
local function sudNow(k)
  local s = db().sud[k]
  if type(s) ~= "table" or type(s.p) ~= "string" or not s.p:find("^[1-9a-i]+$") or #s.p ~= 81 or type(s.v) ~= "table" or type(s.secs) ~= "number" or k == "day" and s.day ~= Z.Day() and not (held == s and M.Showing() == "sud") then return sudNew(k) end
  if k == "day" then held = s end
  return s
end
local function sudAt(s, i)         -- what stands there, was it given, is it right
  local c = s.p:byte(i)
  if c < 97 then return c - 48, true, true end
  local v = tonumber(s.v[i])
  return v, false, v == c - 96
end
local function sudLeft(s) local n = 0; for i = 1, 81 do local _, _, ok = sudAt(s, i); if not ok then n = n + 1 end end return n end
local kind, sel = "day", 41
function M.SudToday()
  local s = db().sud.day
  if type(s) ~= "table" or s.day ~= Z.Day() then return "Today: not played yet" end
  return s.done and "Today: " .. M.MMSS(math.floor(s.secs)) or "Today: begun"
end
function M.SudPut(v)
  local s = sudNow(kind)
  if s.done or s.p:byte(sel) < 97 then return end
  s.v[sel] = v
  if sudLeft(s) == 0 then
    s.done = true
    if kind == "day" and s.day == Z.Day() then local n = Z.Add("s", math.max(1, math.floor(s.secs + .5))); s.new, s.no = n.all, n.no end
    db().sudN = (tonumber(db().sudN) or 0) + 1
  end
  M.Draw()
end
M.pages.sud = {
  build = function(f)
    f.grid = M.Box(f, 714, 714, .42, .463, .518, 1); f.grid:SetPoint("TOPLEFT", 50, -38)
    f.c = {}
    for i = 1, 81 do
      local x, y = (i - 1) % 9, math.floor((i - 1) / 9)
      local c = M.Cell(f.grid, 76, 76, 34, function() sel = i; M.Draw() end); c:SetPoint("TOPLEFT", 5 + x * 78 + math.floor(x / 3) * 2, -5 - y * 78 - math.floor(y / 3) * 2)
      f.c[i] = c
    end
    f.time = M.Text(f, 40, true, GOLD); f.time:SetPoint("TOPLEFT", 830, -34)
    f.l = M.List(f, 830, -98, 690, 1.2)
  end,
  open = function(f) held = nil; f.said, f.day = nil, Z.Day(); local s = sudNow(kind); wait(f, s); clockUp(f, s, 0); M.Draw() end,
  held = function() local s = db().sud[kind]; return type(s) == "table" and type(s.secs) == "number" and s.secs >= 3 and not s.done and (kind ~= "day" or s.day == Z.Day()) and M.MMSS(math.floor(s.secs)) or nil end,
  step = function(f, dt) if waiting(f) then return end local s = sudNow(kind); if not s.done then clockUp(f, s, dt) end if f.day ~= Z.Day() then f.day = Z.Day(); M.Draw() end end,
  draw = function(f)
    local s = sudNow(kind)
    local late = kind == "day" and s.day ~= Z.Day()
    local cur = sudAt(s, sel)
    local sx, sy = (sel - 1) % 9, math.floor((sel - 1) / 9)
    for i = 1, 81 do
      local x, y = (i - 1) % 9, math.floor((i - 1) / 9)
      local v, given, ok = sudAt(s, i)
      local near = x == sx or y == sy or math.floor(x / 3) == math.floor(sx / 3) and math.floor(y / 3) == math.floor(sy / 3)
      local c = i == sel and { .184, .373, .58 } or v and v == cur and { .165, .25, .345 } or near and { .114, .153, .2 } or { .078, .102, .137 }
      f.c[i]:Set(v and tostring(v) or "", c[1], c[2], c[3], 1, given and TEXT or ok and "#8fc4ff" or "#ff9c9c")
    end
    local l = f.l
    l:Begin()
    local ks = {}
    for i, k in ipairs(LEVELS) do ks[i] = k end
    l:Choice(nil, ks, kind, function(v) held = nil; kind = v; f.said = nil; clockUp(f, sudNow(kind), 0); M.Draw() end)
    local n = sudLeft(s)
    l:Head(s.done and (s.no and "Solved, but too long for the list" or s.new and "Solved. Your best time" or "Solved") or n .. " to go")
    local b = {}
    for v = 1, 9 do b[v] = { tostring(v), function() M.SudPut(v) end, { size = 23, off = s.done } } end
    b[10] = { "Clear", function() M.SudPut(nil) end, { size = 18, off = s.done } }
    l:Buttons(b, 5, 54)
    l:Gap(4)
    l:Note("Press a square and a number, or use the arrow keys and type. A wrong number turns red.")
    if late then
      l:Note("A new day has begun. You can finish this one, but its time no longer goes on the list.", TEXT)
      l:Buttons({ { "Today's puzzle", function() held = nil; f.said = nil; clockUp(f, sudNow(kind), 0); M.Draw() end, { main = s.done, size = 18 } } }, 3, 44)
    elseif kind == "day" then l:Note((s.done and "Next one in " .. W.Lasts(Z.DayLeft()) .. ". " or "") .. "One puzzle a day, medium, the same for everybody. Its time goes on the list.", TEXT)
    else l:Buttons({ { s.done and "Next one" or "Another one", function() sudNew(kind); f.said = nil; clockUp(f, sudNow(kind), 0); M.Draw() end, { main = s.done, size = 18 } } }, 3, 44) end
    l:Head("Today's, with your guild")
    M.Rows(l, Z.List("s", "day", "guild"), "s", "day", 5, "Nobody has solved it yet.")
    l:End()
  end,
  key = function(f, key)
    if waiting(f) then return goOn(f, key) end
    local n = key:match("^(%d)$") or key:match("^NUMPAD(%d)$")
    if n then M.SudPut(n ~= "0" and tonumber(n) or nil) return true end
    if key == "BACKSPACE" or key == "DELETE" then M.SudPut(nil) return true end
    local d = ({ LEFT = -1, RIGHT = 1, UP = -9, DOWN = 9 })[key]
    if d then if not (d == -1 and (sel - 1) % 9 == 0 or d == 1 and sel % 9 == 0) and sel + d >= 1 and sel + d <= 81 then sel = sel + d; M.Draw() end return true end
  end }
function M.SudSel(i) if i then sel = i end return sel, kind end

-- ------------------------------------------------------------------ memory: the pairs that were here first
M.pages.mem = {
  build = function(f)
    f.c = {}
    for i = 1, 12 do
      local b = T.NewButton(f); b:SetSize(216, 216); b:SetPoint("TOPLEFT", 40 + (i - 1) % 4 * 228, -52 - math.floor((i - 1) / 4) * 228)
      f.c[i] = b
    end
    f.l = M.List(f, 1000, -44, 520, 1.2)
  end,
  open = function(f) local g = E.Game(); if not g or g.n == 6 then E.Deal(); g = E.Game() end if g.tries == 0 and #g.open == 0 then mark(g) end M.Draw() end,
  draw = function(f)
    local g = E.Game()
    for i, b in ipairs(f.c) do
      local up = g.found[i] or W.Has(g.open, i)
      T.SetButton(b, "", function() E.Card(i); M.Draw() end, { icon = up and g.l[i] or nil, on = g.found[i] and true or false })
      if up then b.i:SetSize(88, 88) end
    end
    if g.tries > 0 and g.n < 6 then down(g) end
    if g.n == 6 and not g.done then g.done = true; g.new = add("m", g.tries, g) end
    local l = f.l
    l:Begin()
    l:Head(g.n == 6 and ("All 6 pairs in %d tries"):format(g.tries) .. (g.new and (g.new.all and ". Your best" or g.new.route and ". Your best on this route") or "") or ("%d of 6 pairs, %s"):format(g.n, g.tries == 1 and "1 try" or g.tries .. " tries"))
    l:Note("Turn two cards over. The same picture twice is a pair.")
    l:Buttons({ { "New game", function() E.Deal(); mark(E.Game()); M.Draw() end, { main = g.n == 6, size = 18 } } }, 2, 44)
    M.Here(l, "m", "all", 8)
    l:End()
  end }
W:On("WM_DATA", function() if M.Showing() == "mem" then M.Draw() end end)
