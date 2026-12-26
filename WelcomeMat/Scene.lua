-- The live game behind a screen: the camera, what your character does, the music. All of it is put back when the screen closes.
-- User: "rotating camera options", "custom music" (files in the addon's own Media\Music folder).
local W = WelcomeMat
local S = { playing = false }
W.Scene = S
local function try(fn, ...) if type(fn) == "function" then return pcall(fn, ...) end end

-- ------------------------------------------------------------------ camera
-- user 2026-12-25: "my camera is stuck on that angle after I close it and try moving around", then "Moving before closing out the welcome
-- screen locked my camera till I reloaded". Both times the camera had been sent to one of the game's camera spots (SaveView / SetView): it
-- doesn't follow you after that. So: NEVER SaveView or SetView here. Every turn is FlipCameraYaw, counted, and undone to the degree -
-- when the screen closes, and at once when you start to walk.
local cam, last
local function zoomTo(z)
  local at = GetCameraZoom and W.Plain(GetCameraZoom())
  if type(z) ~= "number" or type(at) ~= "number" or math.abs(at - z) < .3 then return end
  if at > z then try(CameraZoomIn, at - z) else try(CameraZoomOut, z - at) end
end
local function turn(deg)
  if deg == 0 or type(FlipCameraYaw) ~= "function" then return end
  if pcall(FlipCameraYaw, deg) then cam.yaw = cam.yaw + deg end
end
local SHOTS = { { a = 180, d = "near", m = "still", t = 8, cut = false } }
local function cameraOn(sc)
  cam = nil
  if sc.cam == "still" and sc.camAng == "back" and sc.camDist == "none" then return end
  local at = GetCameraZoom and W.Plain(GetCameraZoom())
  -- (opened again while the camera still glides back: the distance it was going to)
  if last and GetTime() - last.t < 2.5 then at = last.z end
  cam = { sc = sc, t = 0, yaw = 0, zoom = at, wait = .3, dir = sc.camDir == "r" and 1 or -1, turn = sc.cam ~= "shots" and ({ side = 90, front = 180 })[sc.camAng] or nil, shots = sc.cam == "shots" and (#sc.shots > 0 and sc.shots or SHOTS) or nil }
  local want = sc.cam ~= "shots" and ({ near = 3.5, mid = 8, far = 16 })[sc.camDist]
  if want then zoomTo(want); cam.wait = 1 end
end
-- you turn with the right button held: your character turns to where the camera looks, so it is behind you - nothing to undo
-- a little film: one shot after another, over and over. Each has its place round you, how far away, what it does, how long; the camera
-- glides to the next one, or is there at once.
local FAR = { near = 3.5, mid = 8, far = 16 }
local function shotStep(c, dt)
  dt = math.min(dt, .1)
  local s = c.shots[c.si or 0]
  if s then
    c.st = c.st + dt
    if c.glide then
      local was = c.glide
      c.glide = c.st < 1.8 and (1 - math.cos(math.pi * c.st / 1.8)) / 2 or 1
      turn(c.way * (c.glide - was))
      if c.glide >= 1 then c.glide = nil end
    elseif s.m == "l" or s.m == "r" then turn((s.m == "r" and 1 or -1) * 7 * dt)
    elseif (s.m == "in" or s.m == "out") and not c.zooms then try(s.m == "in" and MoveViewInStart or MoveViewOutStart, .03); c.zooms = true end
    if c.st < s.t then return end
  end
  if c.zooms then try(MoveViewInStop); try(MoveViewOutStop); c.zooms = nil end
  if s and #c.shots == 1 and s.m == "still" then c.st = 0 return end
  c.si, c.st = (c.si or 0) % #c.shots + 1, 0
  s = c.shots[c.si]
  local way = (s.a - c.yaw) % 360
  if way > 180 then way = way - 360 end
  if s.cut then turn(way) elseif math.abs(way) > .5 then c.way, c.glide = way, 0 end
  zoomTo(FAR[s.d] or c.zoom)
end
-- which one is on, and how far it is (the setup's strip)
function S.Shot() if cam and cam.shots and cam.shots[cam.si or 0] then return cam.si, cam.st / cam.shots[cam.si].t end end
local function mine() return IsMouselooking and W.Plain(IsMouselooking()) and true or false end
local cameraOff
local function cameraStep(dt)
  local c = cam
  if not c then return end
  if mine() then cameraOff() return end
  if c.wait then c.wait = c.wait - dt; if c.wait > 0 then return end c.wait = nil end
  if c.turn then turn(c.turn); c.turn = nil return end
  if c.shots then shotStep(c, dt) return end
  local sc = c.sc
  if sc.cam == "still" then return end
  dt = math.min(dt, .1)                                      -- (a slow moment: it goes on from where it is, without a jump)
  c.t = c.t + dt
  local sp = 1.15 * sc.camSp                                 -- (degrees a second)
  if sc.cam == "orbit" then turn(c.dir * sp * dt)
  elseif sc.cam == "sway" then turn(c.dir * sp * .8 * dt * math.cos(c.t * math.pi / 7))
  elseif sc.cam == "zoom" and c.t >= (c.nextZoom or 0) then
    c.nextZoom, c.out = c.t + 16, not c.out
    try(MoveViewInStop); try(MoveViewOutStop)
    try(c.out and MoveViewInStart or MoveViewOutStart, .006 * sc.camSp)
    c.zooms = true
  end
end
function cameraOff()
  local c = cam
  if not c then return end
  if c.zooms then try(MoveViewInStop); try(MoveViewOutStop) end
  -- (the short way round)
  local back = mine() and 0 or -c.yaw % 360
  if back > 180 then back = back - 360 end
  if math.abs(back) > .01 then turn(back) end
  cam, last = nil, { z = c.zoom, t = GetTime() }
  zoomTo(c.zoom)
end

-- ------------------------------------------------------------------ what your character does
local EMOTE = { sit = "SIT", sleep = "SLEEP", dance = "DANCE", kneel = "KNEEL", cheer = "CHEER" }
-- done once the game answers with the emote's own chat line ("You kneel down."); no answer = tried again, four times at most
-- (sitting down has no chat line: twice, and that's it)
local doing
local function able()
  if W.InCombat() then return false end
  for _, f in ipairs({ "IsMounted", "UnitOnTaxi", "IsFlying", "IsSwimming", "IsFalling", "UnitIsDeadOrGhost", "UnitInVehicle" }) do
    local fn = _G[f]
    if type(fn) == "function" then local ok, v = pcall(fn, "player"); if ok and W.Plain(v) then return false end end
  end
  return true
end
local function try_(d)
  if doing ~= d then return end
  if d.n >= (d.e == "SIT" and 2 or 4) then doing = nil return end
  d.n = d.n + 1
  if able() then
    d.at = GetTime()
    W.Screen.OwnDoing()
    local fn = C_ChatInfo and C_ChatInfo.PerformEmote or _G.DoEmote
    try(fn, d.e)
  end
  W.After(2.5, function() try_(d) end)
end
local function pose(sc)
  doing = nil
  local e = EMOTE[sc.pose]
  if not e then return end
  local d = { e = e, n = 0 }
  doing = d
  W.After(.6, function() try_(d) end)            -- (the camera first, and the game a breath)
end
W:On("PLAYER_STARTED_MOVING", function() doing = nil end)            -- (you walk: never put down again)
W:On("CHAT_MSG_TEXT_EMOTE", function(_, who, ...)
  local d = doing
  if not d or not d.at or GetTime() - d.at > 2.5 then return end
  local id = select(10, ...)                       -- (the sender's id is the 12th)
  local me, first = UnitGUID and W.Plain(UnitGUID("player")), select(2, W.MyName())
  if W.Secret(id) or W.Secret(who) then doing = nil return end
  if id and id == me or not id and type(who) == "string" and who:match("^[^%s%-]+") == first then doing = nil end
end)

-- ------------------------------------------------------------------ music
S.TRACKS = { { "Quiet shore", "quiet-shore" }, { "Long road", "long-road" }, { "War drums", "war-drums" } }
local cv, play = nil, { i = 1 }
local function get(n) local f = C_CVar and C_CVar.GetCVar or _G.GetCVar; local ok, v = pcall(f, n); return ok and W.Plain(v) or nil end
local function set(n, v) local f = C_CVar and C_CVar.SetCVar or _G.SetCVar; pcall(f, n, v) end
-- the songs a screen can play: { name, file }
local function songs(sc)
  local l = {}
  if sc.src == "file" then for _, f in ipairs(W.Data.Lines(sc.file)) do l[#l + 1] = { W.Safe(f:gsub("%.%w+$", "")), W.MEDIA .. "Music\\" .. f } end
  elseif sc.src == "mine" then for i, t in ipairs(S.TRACKS) do l[i] = { t[1], W.MEDIA .. t[2] .. ".ogg" } end end
  return l
end
S.Songs = songs
function S.HasSongs() return #songs(S.sc or W.ScreenOf("login").sc) > 0 end
-- (setup: another screen, or other music, is on the stage now)
function S.Now(sc) S.sc = sc; if S.playing and not S.HasSongs() then S.Pause() end end
local function screen() return S.sc or W.ScreenOf("login").sc end
function S.TrackName()
  local sc = screen()
  if sc.src == "off" then return "No music" end
  if sc.src == "zone" then return "The zone's own music" end
  local l = songs(sc)
  local t = l[play.i] or l[1]
  return t and t[1] or "No file named yet"
end
local function keep()
  if cv then return end
  cv = { v = get("Sound_MusicVolume"), on = get("Sound_EnableMusic") }
  -- (kept outside too: whatever goes wrong here, the next load of the interface puts it back)
  W.db.sound = { v = cv.v, on = cv.on }
end
local function giveBack()
  local c = cv or W.db and W.db.sound
  if c then
    if c.v then set("Sound_MusicVolume", c.v) end
    if c.on then set("Sound_EnableMusic", c.on) end
  end
  cv = nil
  if W.db then W.db.sound = nil end
end
local function begin()
  local sc = screen()
  local l = songs(sc)
  local t = l[play.i] or l[1]
  if not t then S.playing = false return false end
  keep()
  set("Sound_EnableMusic", "1")
  play.fade, play.left = 0, sc.mins * 60
  set("Sound_MusicVolume", sc.fadeIn > 0 and "0" or tostring(sc.vol / 100))
  pcall(PlayMusic, t[2])
  S.playing = true
  return true
end
function S.Play() if begin() then W:Send("WM_MUSIC") end end
function S.Pause()
  if S.playing and StopMusic then pcall(StopMusic) end
  S.playing = false
  giveBack()
  W:Send("WM_MUSIC")
end
function S.Toggle() if S.playing then S.Pause() else S.Play() end end
function S.Skip(by)
  local n = #songs(screen())
  if n == 0 then return end
  play.i = (play.i - 1 + by) % n + 1
  if S.playing then begin() end
  W:Send("WM_MUSIC")
end
function S.SetVolume(v) if S.playing then play.fade = nil; set("Sound_MusicVolume", tostring(v / 100)) end end
function S.Level() return screen().vol end
local function musicStep(dt)
  if not S.playing then return end
  local sc = S.sc
  if play.fade then
    play.fade = play.fade + dt
    local p = sc.fadeIn > 0 and math.min(1, play.fade / sc.fadeIn) or 1
    set("Sound_MusicVolume", ("%.2f"):format(sc.vol / 100 * p))
    if p >= 1 then play.fade = nil end
  end
  play.left = play.left - dt
  if play.left <= 0 then
    local n = #songs(sc)
    play.left = sc.mins * 60
    if n > 1 and sc.order ~= "one" then
      local by = 1
      if sc.order == "mix" and n > 2 then by = math.random(1, n - 1) end
      S.Skip(by)
    end
  end
end

-- ------------------------------------------------------------------ on, off
-- how = "setup": the setup shows the camera only when asked to, and never poses you
function S.Start(sc, how)
  if S.sc then S.Stop() end
  S.sc, S.how = sc, how
  play.i = math.max(1, math.min(sc.track + 1, 3))
  if sc.src == "file" then play.i = 1 end
  if how ~= "setup" then
    cameraOn(sc)
    pose(sc)
    if sc.src == "off" then keep(); set("Sound_EnableMusic", "0")
    elseif sc.src ~= "zone" and sc.auto then begin() end
  end
end
-- the setup: only the camera, to try it
function S.Try(sc) cameraOff(); if sc and S.sc then cameraOn(sc) end end
function S.Step(dt) if S.sc then cameraStep(dt); musicStep(dt) end end
function S.Stop()
  if not S.sc then return end
  cameraOff()
  doing = nil
  if S.playing and StopMusic then pcall(StopMusic) end
  S.playing = false
  if cv then giveBack() end
  S.sc, S.how = nil, nil
end
function S.CameraMoving() return cam ~= nil end
W:On("PLAYER_LOGOUT", function() S.Stop() end)
W:On("WM_DB", function() if W.db.sound then giveBack() end end)
-- you walk while the screen is open: the camera is yours again, at once, and stays so
-- (carried by a bird, you don't walk)
local function carried() return UnitOnTaxi and W.Plain(UnitOnTaxi("player")) == true end
S.Carried = carried
W:On("PLAYER_STARTED_MOVING", function() if not carried() then cameraOff() end end)
-- 0.1.5 and older used the game's camera spot number 5: given back to the game, once for each character (asked for by name only, not gone to)
W:On("PLAYER_ENTERING_WORLD", function()
  local c = W.Char()
  if not c.stuck then return end
  c.stuck, c.home = nil, nil
  try(ResetView, 5)
  if get("cameraView") == "5" then
    local f = C_CVar and C_CVar.GetCVarDefault or _G.GetCVarDefault
    local ok, v = pcall(f, "cameraView")
    v = ok and tonumber(W.Plain(v)) or 2
    set("cameraView", tostring(v ~= 5 and v or 2))
  end
end)
