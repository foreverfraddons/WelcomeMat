-- Layout codes: copy one, paste one. "SCREEN1!" + the layout as JSON in base64 - the same text the design preview makes.
-- Everything that comes in goes through Layouts.Clean; nothing of a code is ever run.
local W = WelcomeMat
local L = W.Layouts
local S = {}
W.Share = S
local HEAD = "SCREEN1!"

-- ------------------------------------------------------------------ JSON
local ESC = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }
local function str(s) return '"' .. s:gsub('[%z\1-\31"\\]', function(c) return ESC[c] or ("\\u%04x"):format(c:byte()) end) .. '"' end
local function enc(v)
  local t = type(v)
  if t == "string" then return str(v) end
  if t == "boolean" then return tostring(v) end
  if t == "number" then
    if v == math.floor(v) and math.abs(v) < 1e9 then return ("%d"):format(v) end
    return (("%.3f"):format(v):gsub(",", "."):gsub("0+$", ""):gsub("%.$", ""))
  end
  if t ~= "table" then return "null" end
  local o = {}
  if #v > 0 or next(v) == nil then for i = 1, #v do o[i] = enc(v[i]) end return "[" .. table.concat(o, ",") .. "]" end
  local keys = {}
  for k in pairs(v) do if type(k) == "string" then keys[#keys + 1] = k end end
  table.sort(keys)
  for i, k in ipairs(keys) do o[i] = str(k) .. ":" .. enc(v[k]) end
  return "{" .. table.concat(o, ",") .. "}"
end
local function utf8(n)
  if n < 128 then return string.char(n) end
  if n < 2048 then return string.char(192 + math.floor(n / 64), 128 + n % 64) end
  if n < 65536 then return string.char(224 + math.floor(n / 4096), 128 + math.floor(n / 64) % 64, 128 + n % 64) end
  return string.char(240 + math.floor(n / 262144), 128 + math.floor(n / 4096) % 64, 128 + math.floor(n / 64) % 64, 128 + n % 64)
end
local UN = { b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }
local function dec(s)
  local p, n = 1, 0
  local value
  local function bad() error("not a layout", 0) end
  local function skip() p = s:find("[^ \t\r\n]", p) or #s + 1 end
  local function text()
    p = p + 1
    local o = {}
    while true do
      local a, b, c = s:find('^([^"\\]*)', p)
      o[#o + 1] = c; p = b + 1
      local ch = s:sub(p, p)
      if ch == '"' then p = p + 1 return table.concat(o) end
      if ch ~= "\\" then bad() end
      local e = s:sub(p + 1, p + 1)
      if e == "u" then
        local h = tonumber(s:match("^%x%x%x%x", p + 2) or bad(), 16)
        p = p + 6
        if h >= 0xD800 and h < 0xDC00 then
          local lo = tonumber(s:match("^\\u(%x%x%x%x)", p) or bad(), 16)
          if lo < 0xDC00 or lo > 0xDFFF then bad() end
          h = 0x10000 + (h - 0xD800) * 1024 + lo - 0xDC00; p = p + 6
        end
        o[#o + 1] = utf8(h)
      else o[#o + 1] = UN[e] or e; p = p + 2 end
    end
  end
  function value(depth)
    n = n + 1
    if depth > 12 or n > 20000 then bad() end
    skip()
    local ch = s:sub(p, p)
    if ch == '"' then return text() end
    if ch == "{" then
      local t = {}
      p = p + 1; skip()
      if s:sub(p, p) == "}" then p = p + 1 return t end
      while true do
        skip(); if s:sub(p, p) ~= '"' then bad() end
        local k = text()
        skip(); if s:sub(p, p) ~= ":" then bad() end
        p = p + 1
        t[k] = value(depth + 1)
        skip()
        local c = s:sub(p, p); p = p + 1
        if c == "}" then return t elseif c ~= "," then bad() end
      end
    end
    if ch == "[" then
      local t, i = {}, 0
      p = p + 1; skip()
      if s:sub(p, p) == "]" then p = p + 1 return t end
      while true do
        i = i + 1; t[i] = value(depth + 1)
        skip()
        local c = s:sub(p, p); p = p + 1
        if c == "]" then return t elseif c ~= "," then bad() end
      end
    end
    for w, v in pairs({ ["true"] = true, ["false"] = false }) do if s:sub(p, p + #w - 1) == w then p = p + #w return v end end
    if s:sub(p, p + 3) == "null" then p = p + 4 return nil end
    local a = s:match("^-?%d+%.?%d*[eE]?[+-]?%d*", p) or bad()
    p = p + #a
    return tonumber(a) or bad()
  end
  local v = value(0)
  skip()
  if p <= #s or type(v) ~= "table" then bad() end
  return v
end
S.Encode, S.Decode = enc, dec

-- ------------------------------------------------------------------ base64
local B = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local D = {}
for i = 1, 64 do D[B:byte(i)] = i - 1 end
function S.To64(s)
  local o = {}
  for i = 1, #s, 3 do
    local a, b, c = s:byte(i, i + 2)
    local n = a * 65536 + (b or 0) * 256 + (c or 0)
    local function ch(d) local x = math.floor(n / d) % 64; return B:sub(x + 1, x + 1) end
    o[#o + 1] = ch(262144) .. ch(4096) .. (b and ch(64) or "=") .. (c and ch(1) or "=")
  end
  return table.concat(o)
end
function S.From64(s)
  s = s:gsub("%s", "")
  if #s % 4 ~= 0 or s:find("[^%w%+/=]") or s:find("=[^=]") then return nil end
  local o = {}
  for i = 1, #s, 4 do
    local a, b, c, d = s:byte(i, i + 3)
    if not (D[a] and D[b]) then return nil end
    local n = D[a] * 262144 + D[b] * 4096 + (D[c] or 0) * 64 + (D[d] or 0)
    local x = string.char(math.floor(n / 65536), math.floor(n / 256) % 256, n % 256)
    o[#o + 1] = d == 61 and (c == 61 and x:sub(1, 1) or x:sub(1, 2)) or x
  end
  return table.concat(o)
end

-- ------------------------------------------------------------------ screens in and out
local function pack(q, private)
  local sc = {}
  for k, v in pairs(q.sc) do if k == "shots" then if #v > 0 then sc[k] = v end elseif v ~= L.SCREEN[k] and (private or k ~= "file" and k ~= "awayT") then sc[k] = v end end
  local mods = {}
  for i, m in ipairs(q.list) do
    local o = W.Copy(m.o)
    if not private then for _, k in ipairs(L.PRIVATE) do o[k] = nil end end
    if o.hide and #o.hide == 0 then o.hide = nil end
    mods[i] = { m.k, m.x, m.y, m.at, m.d, m.s, m.z, next(o) and o or nil }
    if m.pg or m.grp or m.lk then mods[i][8] = mods[i][8] or { ["in"] = "fade" }; mods[i][9] = { pg = m.pg, grp = m.grp, lk = m.lk } end
  end
  local t = { from = q.preset, bars = q.bars, fade = q.fade, color = q.acc, dark = q.dark, modules = mods, pages = q.pages > 1 and q.pages or nil }
  if next(sc) then t.screen = sc end
  return t
end
local function unpackScreen(j)
  if type(j) ~= "table" or type(j.modules) ~= "table" then return nil end
  local list = {}
  for _, a in ipairs(j.modules) do if type(a) == "table" then list[#list + 1] = L.Unpack(a) end end
  local sc = type(j.screen) == "table" and W.Copy(j.screen) or {}
  -- (from the design preview: its scene and its "game music" have no meaning here)
  if sc.src == "game" then sc.src = "zone" end
  sc.away, sc.awayT, sc.guild = nil, nil, nil          -- (somebody else's code never makes you say anything)
  return L.Clean({ preset = j.from, bars = j.bars, fade = j.fade, acc = j.color, dark = j.dark, list = list, sc = sc, pages = j.pages })
end
-- what = { login, afk, mark = true }, private = your own texts too
function S.Make(name, by, what, private)
  local look = W.Look()
  local t = { v = 3, name = name, by = by }
  if look.same then if what.login then t.both = pack(look.both, private) end
  else
    if what.login then t.login = pack(look.login, private) end
    if what.afk then t.afk = pack(look.afk, private) end
  end
  for _, s in ipairs(L.SCENES) do if what[s.id] then t[s.id] = pack(look[s.id], private) end end
  if what.mark then t.play, t.playOn = pack(look.play, private), look.playOn end
  return HEAD .. S.To64(enc(t))
end
local function short(s, n) s = type(s) == "string" and s:gsub("[%z\1-\31]", "") or ""; return W.Safe(s:sub(1, n)) end
-- a pasted text -> { name, by, login, afk, both, play, playOn, one } or nil
function S.Read(text)
  if type(text) ~= "string" or #text > 200000 then return nil end
  local ok, j = pcall(function()
    local at = text:find(HEAD, 1, true)
    if at then return dec(S.From64(text:sub(at + #HEAD)) or error("not a layout", 0)) end
    local b = text:find("{", 1, true) or error("not a layout", 0)
    return { one = dec((text:sub(b):gsub("%s+$", ""))) }
  end)
  if not ok or type(j) ~= "table" then return nil end
  local got = { name = short(j.name, 40), by = short(j.by, 40), playOn = j.playOn == true }
  if got.name == "" then got.name = "A layout" end
  local any
  for _, k in ipairs({ "login", "afk", "both", "one", "play" }) do got[k] = unpackScreen(j[k]); any = any or got[k] end
  for _, s in ipairs(L.SCENES) do got[s.id] = unpackScreen(j[s.id]); any = any or got[s.id] end
  return any and got or nil
end
-- where = "all", "login" or "afk"
function S.Use(got, where)
  local look = W.Look()
  local over = { "both", "afk", "login" }
  if where == "all" and got.play then over[#over + 1] = "play" end
  for _, s in ipairs(L.SCENES) do if got[s.id] and (where == "all" or where == s.id) then over[#over + 1] = s.id end end
  if where ~= "all" and L.Scene(where) then over = { where } end
  L.Keep(over, true)
  local function put(k, q) if q then local old = look[k]; look[k] = W.Copy(q); if k == "level" and old then L.KeepWhen(look[k], old) end end end
  if where == "all" then
    if got.both then put("both", got.both); look.same = true
    elseif got.login or got.afk then
      if look.same then look.login, look.afk = W.Copy(look.both), W.Copy(look.both) end
      put("login", got.login); put("afk", got.afk); look.same = false
    end
    for _, s in ipairs(L.SCENES) do put(s.id, got[s.id]) end
    if got.play then put("play", got.play); look.playOn = got.playOn end
  else
    if look.same and not L.Scene(where) then look.login, look.afk, look.same = W.Copy(look.both), W.Copy(look.both), false end
    local any = got[where] or got.both or got.one or got.login or got.afk
    for _, s in ipairs(L.SCENES) do any = any or got[s.id] end
    put(where, any)
  end
  L.Mend(look)
end
