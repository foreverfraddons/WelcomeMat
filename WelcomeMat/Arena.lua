-- The two arena minigames (user 2026-12-27: "I want io styles games"): Sandworm, eat, grow and cut the others off; Sinkhole, a hole that
-- swallows a town. You steer with the mouse. The others are played by the computer under the names of people you know (an addon can't
-- send messages fast enough for real ones). A round lasts two minutes, or until you land. Own art and names.
local W = WelcomeMat
local T, M, Z, F = W.Theme, W.Games, W.Scores, W.Facts
local ART, DIM, GOLD = M.ART, T.DIM, T.GOLD
local sqrt, cos, sin, atan2, pi, floor, max, min, random, abs = math.sqrt, math.cos, math.sin, math.atan2, math.pi, math.floor, math.max, math.min, math.random, math.abs
local VW, VH, ROUND = 1100, 740, 120
local COLOURS = { "#5aa9ff", "#ffb454", "#7fdc8a", "#c08bff", "#ff7d7d", "#ffd76a", "#6fe0d6" }
for i, c in ipairs(COLOURS) do COLOURS[i] = { T.Hex(c) } end
local function dist(a, b, c, d) return sqrt((a - c) ^ 2 + (b - d) ^ 2) end
local db = function() return W.db.games end

-- ------------------------------------------------------------------ what both have: the view, the round, the start and the end
-- g = { id, how, size = the world's, place = players, reset(st), tick(st, dt), draw(st), points(st), rank(st), tips = { { icon, text } }, choice(list, st) }
local function arena(g)
  local st = {}
  local pg = { st = st, g = g }
  M.pages[g.id] = pg
  local def = M.Of(g.id)
  local hud, cover, list, tips
  -- where the middle of the view is in the world, and how near
  function st:Camera(x, y, z)
    if abs((self.z or 0) - z) > .001 then self.z = z; self.world:SetScale(z) end
    self.world:ClearAllPoints()
    self.world:SetPoint("TOPLEFT", self.view, "TOPLEFT", VW / 2 / self.z - x, -(VH / 2 / self.z - y))
  end
  local function said(how)
    local v = g.points(st)
    M.Say(hud.a, def.fmt(v)); M.Say(hud.b, g.rank(st) .. " of " .. g.place); M.Say(hud.c, M.MMSS(max(0, math.ceil(st.left or ROUND))))
    if how then return v end
  end
  local function scores()
    list:Begin()
    M.Here(list, def.c, "day", 5)
    list:End()
  end
  local function over(text)
    local v = g.points(st)
    st.on, st.paused = false, nil
    cover.stop:Hide()
    local new = Z.Add(def.c, v, st.route, nil, not st.air)
    said()
    M.Say(cover.a, text); M.Say(cover.b, def.fmt(v))
    M.Say(cover.c, new.all and (st.air and "Your best ever in the air" or "Your best ever on the ground") or new.route and "Your best on this route" or new.day and "Your best today" or "")
    cover.b:Show(); cover.how:Hide(); cover:Show()
    g.choice(cover.l, st)
    T.SetButton(cover.go, "Play again", function() pg.start() end, { main = true, size = 24 })
    scores()
  end
  -- on the ground a round waits for you (user 2026-12-29: "should pause when closed and press to resume when reopen")
  local function wait()
    st.on, st.paused = false, true
    if W.Screen.sc and W.Screen.sc.hide then st.names = Z.Names(g.place - 1, true); table.insert(st.names, 1, "You"); g.draw(st) end
    said()
    M.Say(cover.a, "Paused"); M.Say(cover.b, def.fmt(g.points(st))); M.Say(cover.c, M.MMSS(max(0, math.ceil(st.left))) .. " left")
    cover.b:Show(); cover.how:Hide(); cover:Show()
    cover.l:Begin(); cover.l:End()
    T.SetButton(cover.go, "Resume", function() pg.resume() end, { main = true, size = 24 }); cover.stop:Show()
  end
  function pg.resume()
    if not st.paused then return end
    st.on, st.paused, st.t = true, nil, 0
    cover.stop:Hide(); cover:Hide(); said()
    T.Blur()
  end
  pg.held = function() return st.paused and def.fmt(g.points(st)) or nil end
  function pg.start()
    local l = M.Left()
    st.left = l and W.Clamp(l, 10, ROUND) or ROUND
    st.time, st.dead, st.on, st.route, st.air, st.t = 0, false, true, Z.Route(), Z.Air(), 0
    st.names = Z.Names(g.place - 1, W.Screen.sc and W.Screen.sc.hide)
    table.insert(st.names, 1, "You")
    st.mx, st.my = 1, 0
    st.paused = nil; cover.stop:Hide()
    g.reset(st)
    cover:Hide(); said()
    T.Blur()
  end
  function pg.build(f)
    local v = CreateFrame("Frame", nil, f)
    st.view = v
    v:SetSize(VW, VH); v:SetPoint("TOPLEFT", 26, -26); v:EnableMouse(true)
    if v.SetClipsChildren then v:SetClipsChildren(true) end
    local b = v:CreateTexture(nil, "BACKGROUND"); b:SetAllPoints(); b:SetColorTexture(.06, .06, .05, 1)
    st.world = CreateFrame("Frame", nil, v); st.world:SetSize(g.size, g.size)
    st.names, st.lab = {}, {}
    for i = 1, g.place do st.lab[i] = T.Text(st.world, 20, "b", true); st.lab[i]:SetShadowColor(0, 0, 0, .9); st.lab[i]:SetShadowOffset(1.5, -1.5); st.lab[i]:SetWordWrap(false) end
    g.build(st)
    hud = CreateFrame("Frame", nil, v); hud:SetPoint("TOPLEFT", 16, -14); hud:SetSize(400, 44); hud:SetFrameLevel(v:GetFrameLevel() + 10)
    for i, k in ipairs({ "a", "b", "c" }) do
      local x = M.Box(hud, 118, 44, .035, .05, .07, .82); x:SetPoint("LEFT", (i - 1) * 126, 0)
      hud[k] = M.Text(x, 23, true, k == "c" and GOLD or nil); hud[k]:SetPoint("CENTER"); hud[k]:SetJustifyV("MIDDLE")
    end
    cover = CreateFrame("Frame", nil, v); cover:SetAllPoints(); cover:SetFrameLevel(v:GetFrameLevel() + 20); cover:EnableMouse(true)
    local d = cover:CreateTexture(nil, "BACKGROUND"); d:SetAllPoints(); d:SetColorTexture(.02, .03, .05, .7)
    cover.a = M.Text(cover, 42, true); cover.a:SetPoint("TOP", 0, -130); cover.a:SetJustifyH("CENTER")
    cover.b = M.Text(cover, 84, true); cover.b:SetPoint("TOP", cover.a, "BOTTOM", 0, -10); cover.b:SetJustifyH("CENTER")
    cover.c = M.Text(cover, 24, true, GOLD); cover.c:SetPoint("TOP", cover.b, "BOTTOM", 0, -6); cover.c:SetJustifyH("CENTER")
    cover.how = M.Text(cover, 24); cover.how:SetPoint("TOP", cover.a, "BOTTOM", 0, -16); cover.how:SetWidth(660); cover.how:SetJustifyH("CENTER"); M.Say(cover.how, g.how)
    cover.go = M.Button(cover, 220, 60, "Play", nil, { main = true, size = 24 }); cover.go:SetPoint("BOTTOM", 0, 210)
    cover.stop = M.Button(cover, 220, 46, "End this round", function() if st.paused then over("Stopped") end end, { size = 19 }); cover.stop:SetPoint("BOTTOM", 0, 150); cover.stop:Hide()
    cover.l = M.List(cover, VW / 2 - 340, -(VH - 190), 680, 1.1)
    list = M.List(f, VW + 52, -26, 382, 1.12)
    local low = CreateFrame("Frame", nil, f); low:SetPoint("TOPLEFT", VW + 52, -420); low:SetSize(382, 340)
    local y = 0
    for _, t in ipairs(g.tips) do
      local i = low:CreateTexture(nil, "ARTWORK"); i:SetSize(24, 24); i:SetPoint("TOPLEFT", 0, -y - 1); i:SetTexture(T.Icon(t[1])); i:SetVertexColor(COLOURS[1][1], COLOURS[1][2], COLOURS[1][3])
      local x = M.Text(low, 20); x:SetPoint("TOPLEFT", 38, -y); x:SetWidth(344); M.Say(x, t[2])
      y = y + x:GetStringHeight() + 16
    end
  end
  local function first()
    st.names = Z.Names(g.place - 1, W.Screen.sc and W.Screen.sc.hide); table.insert(st.names, 1, "You")
    st.left, st.mx, st.my, st.time, st.dead = ROUND, 1, 0, 0, false
    g.reset(st); g.draw(st); said()
    M.Say(cover.a, def.n); M.Say(cover.c, ""); cover.b:Hide(); cover.how:Show(); cover:Show()
    g.choice(cover.l, st)
    T.SetButton(cover.go, "Play", function() pg.start() end, { main = true, size = 24 })
  end
  pg.open = function() if st.paused then wait() else st.on = false; first() end scores() end
  pg.draw = scores
  pg.look = function() if not (st.on or st.paused) then g.reset(st); g.draw(st); g.choice(cover.l, st) end end
  function pg.step(_, dt)
    if not st.on then return end
    st.left, dt = st.left - dt, min(dt, .25)
    local x, y = GetCursorPosition()
    local s, cx, cy = st.view:GetEffectiveScale(), st.view:GetCenter()
    if cx then st.mx, st.my = x / s - cx, cy - y / s end
    -- (a slow moment of the game: several small steps, so nobody jumps through anybody)
    local n = max(1, math.ceil(dt / .034))
    for _ = 1, n do if not st.dead then g.tick(st, dt / n) end end
    st.time, st.t = st.time + dt, st.t + dt
    g.draw(st)
    if st.t > .25 then st.t = 0; said() end
    if st.dead then over(g.lost) elseif st.left <= 0 then over("Time") elseif g.empty and g.empty(st) then over("Nothing left to swallow") end
  end
  pg.key = function(_, key) if (key == "SPACE" or key == "ENTER") and not st.on then if st.paused then pg.resume() else pg.start() end return true end return key == "SPACE" end
  -- (going away in the air or landing in the middle of a round: what you have counts. On the ground it waits, until you log out)
  pg.close = function() if st.on then if st.air then over("Stopped") else wait() end end end
  W:On("PLAYER_LOGOUT", function() if st.on or st.paused then st.on, st.paused = false, nil; Z.Add(def.c, g.points(st), st.route, nil, not st.air) end end)
  pg.land = function() if st.on and st.air then over("You have landed") end end
  return pg
end
-- which of several looks: { { value, text, off } ... }
local function choice(P, text, l, v, set, note)
  P:Begin()
  P:Label(text, 18, DIM); P:Gap(28)
  local b = {}
  for i, x in ipairs(l) do b[i] = { x[2], function() set(x[1]) end, { on = v == x[1], off = x[3], size = 17 } } end
  P:Buttons(b, 4, 40)
  if note then P:Note(note) end
  P:End()
end

-- ------------------------------------------------------------------ Sandworm
local SIZE, GAP, FOOD, BORN = 1900, 11, 300, 14
local SKIN = { { "", "Sky blue", 0 }, { "murloc", "Murloc", 1500, { .36, .78, .5 }, { .95, .62, .3 } }, { "silithid", "Silithid", 3000, { .56, .36, .78 }, { .86, .74, .34 } }, { "onyxia", "Onyxia", 6000, { .3, .22, .27 }, { .78, .2, .2 } } }
local BIT = { { 1, .84, .42 }, { .5, .86, .54 }, { 1, .62, .36 }, { .56, .77, 1 } }
local function skin() local top, id = Z.Top("w") or 0, db().skin; for _, s in ipairs(SKIN) do if s[1] == id and s[3] <= top then return s end end return SKIN[1] end
local function bit(st, x, y, v)
  local f = table.remove(st.spare)
  if not f then f = { t = M.Tex(st.world, "ARTWORK", -8, ART .. "bit") } end
  f.x, f.y, f.v = x or random() * SIZE, y or random() * SIZE, v or 1
  local c = BIT[random(4)]
  local r = 12 + f.v * 5
  f.t:SetVertexColor(c[1], c[2], c[3]); f.t:SetSize(r * 2, r * 2); f.t:ClearAllPoints(); f.t:SetPoint("CENTER", st.world, "TOPLEFT", f.x, -f.y); f.t:Show()
  st.food[#st.food + 1] = f
end
local function gone(st, i) local f = st.food[i]; f.t:Hide(); st.spare[#st.spare + 1] = f; st.food[i] = st.food[#st.food]; st.food[#st.food] = nil end
local function born(o, len)
  local x, y, a = 300 + random() * (SIZE - 600), 300 + random() * (SIZE - 600), random() * 2 * pi
  o.a, o.len, o.want, o.t, o.x = a, len, a, 0, nil
  for i = #o.px, 1, -1 do o.px[i], o.py[i] = nil, nil end
  for i = 1, floor(len) do o.px[i], o.py[i] = x - cos(a) * (i - 1) * GAP, y - sin(a) * (i - 1) * GAP end
end
-- nothing starts or comes back right in front of you
local function away(st, o, len)
  for _ = 1, 12 do born(o, len); local m = st.w[1]; if o == m or not m.px[1] or dist(o.px[1], o.py[1], m.px[1], m.py[1]) > 520 then return end end
end
local function width(o) return 11 + min(9, o.len / 22) end
arena({ id = "worm", size = SIZE, place = 7, lost = "You ran into somebody",
  how = "Your worm follows the mouse. Eat to grow. Run into somebody and it is over; cut them off and eat what is left of them.",
  tips = { { "user", "The others carry the names of your guild and friends. The computer plays them." }, { "clock", "A round is two minutes, or the rest of your flight." }, { "star", "Skins to earn: Murloc at 1,500, Silithid at 3,000 and Onyxia at 6,000 points." }, { "raid", "Space starts the next round." } },
  build = function(st)
    st.ground = M.Tex(st.world, "BACKGROUND", -8); st.ground:SetTexture(ART .. "sand", "REPEAT", "REPEAT"); st.ground:SetPoint("TOPLEFT"); st.ground:SetSize(SIZE, SIZE); st.ground:SetTexCoord(0, SIZE / 320, 0, SIZE / 320); st.ground:SetVertexColor(.42, .34, .22)
    for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", 0, 6 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 6 }, { "TOPLEFT", "BOTTOMLEFT", 6, 0 }, { "TOPRIGHT", "BOTTOMRIGHT", 6, 0 } }) do
      local l = M.Tex(st.world, "BACKGROUND", -6); l:SetColorTexture(1, .49, .49, .9); l:SetPoint(e[1]); l:SetPoint(e[2]); if e[3] > 0 then l:SetWidth(6) else l:SetHeight(6) end
    end
    st.w, st.food, st.spare = {}, {}, {}
    for i = 1, 7 do st.w[i] = { i = i, px = {}, py = {}, seg = {}, eye = {}, r = 11 } end
  end,
  choice = function(P, st)
    local top, l, nxt = Z.Top("w") or 0, {}, nil
    for i, s in ipairs(SKIN) do local no = top < s[3]; l[i] = { s[1], no and s[2] .. ", " .. M.Comma(s[3]) or s[2], no } end
    choice(P, "Your skin", l, skin()[1], function(v) db().skin = v; M.pages.worm.look() end)
  end,
  reset = function(st)
    for i = #st.food, 1, -1 do gone(st, i) end
    local s = skin()
    for i, o in ipairs(st.w) do
      o.c = i == 1 and s[4] or COLOURS[i]; o.c2 = i == 1 and s[5] or nil
      o.shown = 0
      for _, t in ipairs(o.seg) do t:Hide() end
      away(st, o, i == 1 and BORN or BORN + random() * 26)
      o.said, o.r = nil, width(o)
      o.x1, o.x2, o.y1, o.y2 = nil, nil, nil, nil
    end
    for _ = 1, FOOD do bit(st) end
    st.turn = 0
  end,
  points = function(st) return max(0, floor((st.w[1].len - BORN) * 40 + .5)) end,
  rank = function(st) local n = 1; for i = 2, 7 do if st.w[i].len > st.w[1].len then n = n + 1 end end return n end,
  tick = function(st, dt)
    local w, food = st.w, st.food
    st.turn = st.turn + 1
    for i, o in ipairs(w) do
      local px, py = o.px, o.py
      local hx, hy = px[1], py[1]
      local want
      if i == 1 then want = (st.mx ~= 0 or st.my ~= 0) and atan2(st.my, st.mx) or o.a
      else
        o.t = o.t - dt
        if o.t <= 0 then
          o.t = .3 + random() * .4
          local b, bd = nil, 1e9
          for k = 1, #food do local f = food[k]; local d = (f.x - hx) ^ 2 + (f.y - hy) ^ 2; if d / f.v < bd then b, bd = f, d / f.v end end
          o.want = b and atan2(b.y - hy, b.x - hx) or o.a
          for _, q in ipairs(w) do
            if q ~= o and q.x1 and hx > q.x1 - 100 and hx < q.x2 + 100 and hy > q.y1 - 100 and hy < q.y2 + 100 then
              for k = 1, #q.px, 3 do
                local dx, dy = q.px[k] - hx, q.py[k] - hy
                if dx * dx + dy * dy < 9000 and cos(atan2(dy, dx) - o.a) > .3 then o.want, o.t = atan2(-dy, -dx), .25 end
              end
            end
          end
        end
        want = o.want
      end
      -- the edge turns everybody back
      if hx < 60 then want = 0 elseif hx > SIZE - 60 then want = pi end
      if hy < 60 then want = pi / 2 elseif hy > SIZE - 60 then want = -pi / 2 end
      local d = (want - o.a) % (2 * pi)
      if d > pi then d = d - 2 * pi end
      o.a = o.a + max(-4.2 * dt, min(4.2 * dt, d))
      hx, hy = hx + cos(o.a) * 190 * dt, hy + sin(o.a) * 190 * dt
      px[1], py[1] = hx, hy
      local x1, x2, y1, y2 = hx, hx, hy, hy
      local ax, ay = hx, hy
      for k = 2, #px do
        local bx, by = px[k], py[k]
        local x, y = bx - ax, by - ay
        local l = sqrt(x * x + y * y)
        if l > GAP then l = GAP / l; bx, by = ax + x * l, ay + y * l; px[k], py[k] = bx, by end
        if bx < x1 then x1 = bx elseif bx > x2 then x2 = bx end
        if by < y1 then y1 = by elseif by > y2 then y2 = by end
        ax, ay = bx, by
      end
      o.x1, o.x2, o.y1, o.y2 = x1, x2, y1, y2
      if (st.turn + i) % 2 == 0 then
        local reach = (22 + o.r) ^ 2
        for k = #food, 1, -1 do local f = food[k]; if (f.x - hx) ^ 2 + (f.y - hy) ^ 2 < reach then o.len = o.len + f.v * .8; gone(st, k) end end
        while #px < min(300, floor(o.len)) do px[#px + 1], py[#py + 1] = px[#px], py[#py] end
      end
      o.r = width(o)
    end
    for i, o in ipairs(w) do
      if (st.turn + i) % 2 == 0 and not (i == 1 and st.time < 2) then
        local hx, hy = o.px[1], o.py[1]
        for _, q in ipairs(w) do
          if q ~= o and not o.x and hx > q.x1 - 30 and hx < q.x2 + 30 and hy > q.y1 - 30 and hy < q.y2 + 30 then
            local reach = (q.r + o.r * .55) ^ 2
            for k = 1, #q.px do if (q.px[k] - hx) ^ 2 + (q.py[k] - hy) ^ 2 < reach then o.x = true break end end
          end
        end
      end
    end
    for i, o in ipairs(w) do
      if o.x then
        if i == 1 then st.dead = true return end
        for k = 1, #o.px, 2 do if #food < FOOD + 160 then bit(st, o.px[k] + random(-8, 8), o.py[k] + random(-8, 8), 1.6) end end
        away(st, o, BORN + random() * 10)
        o.shown = nil
      end
    end
    while #food < FOOD do bit(st) end
  end,
  draw = function(st)
    local w, me = st.w, st.w[1]
    st:Camera(me.px[1], me.py[1], 1)
    local x1, x2, y1, y2 = me.px[1] - VW / 2 - 40, me.px[1] + VW / 2 + 40, me.py[1] - VH / 2 - 40, me.py[1] + VH / 2 + 40
    for i, o in ipairs(w) do
      local seg, px, py, r = o.seg, o.px, o.py, o.r
      local n = #px
      local seen = o.x1 == nil or o.x2 > x1 and o.x1 < x2 and o.y2 > y1 and o.y1 < y2
      for k = 1, seen and n or 0 do
        local t = seg[k]
        if not t then t = M.Tex(st.world, "ARTWORK", i - 1, ART .. "seg"); seg[k] = t end
        local s = 2 * r * (k > n - 7 and .5 + .07 * (n - k) or 1)
        t:SetPoint("CENTER", st.world, "TOPLEFT", px[k], -py[k]); t:SetSize(s, s)
        local c = (o.c2 and k % 6 > 2) and o.c2 or o.c
        local m = not o.c2 and k % 6 > 2 and .82 or 1
        t:SetVertexColor(c[1] * m, c[2] * m, c[3] * m); t:Show()
      end
      for k = (seen and n or 0) + 1, max(o.shown or #seg, 0) do if seg[k] then seg[k]:Hide() end end
      o.shown = seen and n or 0
      for e = 1, 2 do
        local t = o.eye[e]
        if not t then t = M.Tex(st.world, "OVERLAY", 1, ART .. "eye"); o.eye[e] = t end
        local a = o.a + (e == 1 and -.75 or .75)
        t:SetPoint("CENTER", st.world, "TOPLEFT", px[1] + cos(a) * r * .62, -(py[1] + sin(a) * r * .62)); t:SetSize(r * .8, r * .8); t:SetRotation(-o.a); t:Show()
      end
      local lab = st.lab[i]
      if o.said ~= st.names[i] then o.said = st.names[i]; M.Say(lab, st.names[i]) end
      lab:SetPoint("BOTTOM", st.world, "TOPLEFT", px[1], -(py[1] - r - 8)); lab:Show()
    end
  end })

-- ------------------------------------------------------------------ Sinkhole
local BIG = 2200
-- the four towns: the same things in each, so every score counts the same
local TOWN = {
  { "Crossroads", "sand", { .62, .45, .27 }, { .47, .33, .2 } },
  { "Goldshire", "grass", { .4, .56, .3 }, { .62, .53, .36 } },
  { "Booty Bay", "sand", { .56, .5, .36 }, { .42, .3, .19 } },
  { "Gadgetzan", "sand", { .86, .72, .46 }, { .7, .56, .34 } },
}
local THINGS = { { "house", 74, 40, 13 }, { "cart", 46, 14, 28 }, { "tree", 34, 7, 100 }, { "crate", 19, 2, 130 }, { "barrel", 13, 1, 240 } }
local ALL = 0
for _, t in ipairs(THINGS) do ALL = ALL + t[3] * t[4] end
local START = { { 930, 930 }, { 70, 70 }, { 1790, 70 }, { 70, 1790 }, { 1790, 1790 } }          -- (where two roads meet: no house on top of you)
local function town() return TOWN[db().town or 1] and db().town or 1 end
local function grown(h) return 30 + sqrt(h.e + h.g) * 3.4 end          -- (g = what it got from other holes: makes it bigger, is no part of the town)
arena({ id = "hole", size = BIG, place = 5, lost = "A bigger hole got you",
  how = "Move the hole with the mouse. Barrels first, then trees, then whole houses. After 20 seconds a bigger hole can swallow you.",
  tips = { { "home", "Four towns to swallow: Crossroads, Goldshire, Booty Bay and Gadgetzan." }, { "user", "Four other holes, with the names of your guild and friends. The computer plays them." }, { "flag", "Your score is how much of the town went down your hole." }, { "raid", "Space starts the next round." } },
  build = function(st)
    st.ground = M.Tex(st.world, "BACKGROUND", -8); st.ground:SetPoint("TOPLEFT"); st.ground:SetSize(BIG, BIG)
    st.roads = {}
    for i = 0, 4 do
      for k = 0, 1 do
        local r = M.Tex(st.world, "BACKGROUND", -7); r:SetTexture(ART .. "sand", "REPEAT", "REPEAT")
        if k == 0 then r:SetPoint("TOPLEFT", 430 * i - 35 + 60, 0); r:SetSize(90, BIG); r:SetTexCoord(0, 90 / 256, 0, BIG / 256)
        else r:SetPoint("TOPLEFT", 0, -(430 * i - 35 + 60)); r:SetSize(BIG, 90); r:SetTexCoord(0, BIG / 256, 0, 90 / 256) end
        st.roads[#st.roads + 1] = r
      end
    end
    st.h, st.o, st.fall, st.pics = {}, {}, {}, {}
    for i = 1, 5 do
      st.h[i] = { i = i, rim = M.Tex(st.world, "BORDER", 1, ART .. "rim"), pit = M.Tex(st.world, "BORDER", 2, ART .. "pit") }
      st.h[i].rim:SetVertexColor(COLOURS[i][1], COLOURS[i][2], COLOURS[i][3])
      st.lab[i]:SetDrawLayer("OVERLAY", 2)
    end
  end,
  choice = function(P) local l = {}; for i, t in ipairs(TOWN) do l[i] = { i, t[1] } end choice(P, "The town", l, town(), function(v) db().town = v; M.pages.hole.look() end) end,
  reset = function(st)
    local t = TOWN[town()]
    st.ground:SetTexture(ART .. t[2], "REPEAT", "REPEAT"); st.ground:SetTexCoord(0, BIG / 256, 0, BIG / 256); st.ground:SetVertexColor(t[3][1], t[3][2], t[3][3])
    for _, r in ipairs(st.roads) do r:SetVertexColor(t[4][1], t[4][2], t[4][3]) end
    for i, h in ipairs(st.h) do h.x, h.y, h.r, h.e, h.t, h.go, h.said = START[i][1], START[i][2], 30, 0, random(), nil, nil; h.g = 0 end
    st.o, st.fall, st.turn = {}, {}, 0
    local n = 0
    for _, d in ipairs(THINGS) do
      for k = 1, d[4] do
        n = n + 1
        local pic = st.pics[n]
        if not pic then pic = M.Tex(st.world, "ARTWORK"); st.pics[n] = pic end
        local x, y
        if d[1] == "house" then local c = (k - 1) * 2; x, y = 240 + (c % 5) * 430, 240 + floor(c / 5) * 430
        else
          -- (nothing small under a house, or on it)
          for _ = 1, 8 do
            x, y = 60 + random() * (BIG - 120), 60 + random() * (BIG - 120)
            local i, j = floor((x - 25) / 430), floor((y - 25) / 430)
            if (i + j) % 2 ~= 0 or abs(x - 240 - i * 430) > 74 + d[2] or abs(y - 240 - j * 430) > 74 + d[2] then break end
          end
        end
        pic:SetTexture(ART .. d[1] .. ((d[1] == "house" or d[1] == "tree") and town() or "")); pic:SetDrawLayer("ARTWORK", d[1] == "house" and 5 or d[1] == "tree" and 4 or 2)
        local s = d[2] * (d[1] == "house" and 2.1 or 2.5)
        pic:SetSize(s, s); pic:SetRotation(d[1] == "cart" and random(4) * pi / 2 or d[1] == "tree" and town() ~= 4 and random() * 6.28 or 0); pic:SetAlpha(1)
        pic:ClearAllPoints(); pic:SetPoint("CENTER", st.world, "TOPLEFT", x, -y); pic:Show()
        st.o[n] = { x = x, y = y, r = d[2], v = d[3], s = s, t = pic }
      end
    end
  end,
  points = function(st) return floor(st.h[1].e / ALL * 100 + .5) end,
  empty = function(st) return #st.o == 0 and #st.fall == 0 end,
  rank = function(st) local n = 1; for i = 2, 5 do if st.h[i].e > st.h[1].e then n = n + 1 end end return n end,
  tick = function(st, dt)
    local all = st.o
    st.turn = st.turn + 1
    for i, h in ipairs(st.h) do
      local vx, vy
      if i == 1 then
        local l = sqrt(st.mx * st.mx + st.my * st.my)
        local k = l > 0 and min(1, l / 120) / l or 0
        vx, vy = st.mx * k, st.my * k
      else
        h.t = h.t - dt
        if h.t <= 0 or not h.go then
          h.t = .5 + random()
          local b, bd = nil, 1e9
          for k = 1, #all do local o = all[k]; if o.r < h.r * .92 then local d = dist(o.x, o.y, h.x, h.y) / (1 + o.v * .4); if d < bd then b, bd = o, d end end end
          h.go = b or { x = random() * BIG, y = random() * BIG }
        end
        local l = max(1, dist(h.go.x, h.go.y, h.x, h.y))
        local k = min(1, l / 20) * .6 / l
        vx, vy = (h.go.x - h.x) * k, (h.go.y - h.y) * k
      end
      h.x, h.y = W.Clamp(h.x + vx * 230 * dt, 0, BIG), W.Clamp(h.y + vy * 230 * dt, 0, BIG)
      if (st.turn + i) % 3 == 0 then
        for k = #all, 1, -1 do
          local o = all[k]
          if o.r < h.r * .95 then
            local d = h.r - o.r * .35
            if (o.x - h.x) ^ 2 + (o.y - h.y) ^ 2 < d * d then h.e = h.e + o.v; o.left, o.h = .35, h; st.fall[#st.fall + 1] = o; all[k] = all[#all]; all[#all] = nil end
          end
        end
      end
      h.r = h.r + (grown(h) - h.r) * min(1, dt * 4)
    end
    for i, h in ipairs(st.h) do
      for j, q in ipairs(st.h) do
        if i ~= j and h.r > q.r * 1.15 and not (j == 1 and st.time < 20) and dist(h.x, h.y, q.x, q.y) < h.r - q.r * .3 then
          if j == 1 then st.dead = true return end
          h.g = h.g + q.e * .5
          for _ = 1, 10 do q.x, q.y = random() * BIG, random() * BIG; if dist(q.x, q.y, h.x, h.y) > 500 then break end end
          q.r, q.go = 30, nil; q.e, q.g = q.e * .25, 0
        end
      end
    end
    for k = #st.fall, 1, -1 do local o = st.fall[k]; o.left = o.left - dt; if o.left <= 0 then o.t:Hide(); st.fall[k] = st.fall[#st.fall]; st.fall[#st.fall] = nil end end
  end,
  draw = function(st)
    local me = st.h[1]
    local z = max(.55, 1 - (me.r - 30) / 260)
    st:Camera(me.x, me.y, z)
    -- (the names stay as large as they are, however far away you are)
    local fs = floor(20 / z + .5)
    if st.fs ~= fs then st.fs = fs; for i = 1, 5 do T.SetFont(st.lab[i], fs, "b", true); st.h[i].said = nil end end
    for i, h in ipairs(st.h) do
      h.rim:SetSize((h.r + 6) * 2, (h.r + 6) * 2); h.rim:SetPoint("CENTER", st.world, "TOPLEFT", h.x, -h.y)
      h.pit:SetSize(h.r * 2, h.r * 2); h.pit:SetPoint("CENTER", st.world, "TOPLEFT", h.x, -h.y)
      local lab = st.lab[i]
      if h.said ~= st.names[i] then h.said = st.names[i]; M.Say(lab, st.names[i]) end
      lab:SetPoint("BOTTOM", st.world, "TOPLEFT", h.x, -(h.y - h.r - 10)); lab:Show()
    end
    for _, o in ipairs(st.fall) do
      local k = max(.02, o.left / .35)
      o.t:SetPoint("CENTER", st.world, "TOPLEFT", o.x + (o.h.x - o.x) * (1 - k), -(o.y + (o.h.y - o.y) * (1 - k))); o.t:SetSize(o.s * k, o.s * k)
    end
  end })
