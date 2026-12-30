-- Opening and closing the screens: when you log in, when you are away, and the watermark while you play.
-- The game goes on behind it; the interface is only made invisible (never closed), and comes back whatever closes the screen.
-- Anything that needs you - a fight, an invite, a ready check, a trade, a duel - closes it at once.
local W = WelcomeMat
local T, L = W.Theme, W.Layouts
local S = {}
W.Screen = S
local root, stage, open
local wmShown

function S.Scale(f)
  -- 1080 units from top to bottom on every screen
  local h = (UIParent:GetHeight() or 768) * (UIParent:GetEffectiveScale() or 1)
  local par = f:GetParent()
  f:SetScale(h / 1080 / (par and par:GetEffectiveScale() or 1))
end
-- The minimap: the game draws its icons (trainers, quests, tracking) itself and they stay when the interface is made invisible (user
-- 2026-12-25: "didn't hide the map icons"), so the map is really hidden. In a fight addons may not show it again: the game's own state
-- rule does that, the moment combat starts. A rule another addon (EllesmereUI) put on it is kept and given back.
local RULE = "[combat] show; hide"
local map, theirs = nil, nil         -- map: "hidden" by us / "owed" = a fight began, given back after it
local ours, lost = false, false      -- lost: another addon changed the rule while a screen is open
if hooksecurefunc and RegisterStateDriver and UnregisterStateDriver then
  hooksecurefunc("RegisterStateDriver", function(f, state, rule) if f == Minimap and state == "visibility" and not ours then theirs, lost = rule, map == "hidden" end end)
  hooksecurefunc("UnregisterStateDriver", function(f, state) if f == Minimap and state == "visibility" and not ours then theirs, lost = nil, map == "hidden" end end)
end
local function rule(fn, ...) ours = true; local ok, e = pcall(fn, Minimap, "visibility", ...); ours = false; if not ok then W.report(e) end return ok end
local function hideMap(on)
  if not (Minimap and RegisterStateDriver and UnregisterStateDriver) then return end
  if on then
    if W.InCombat() or map == "hidden" and not lost and not Minimap:IsShown() then return end
    if not map and not Minimap:IsShown() then return end                   -- (you keep it hidden: nothing to do)
    if map ~= "hidden" or lost then if not rule(RegisterStateDriver, RULE) then return end map, lost = "hidden", false end
    if Minimap:IsShown() then Minimap:Hide() end                           -- (another addon showed it meanwhile)
  elseif map then
    if W.InCombat() then map = "owed" return end
    map, lost = nil, false
    if theirs then rule(RegisterStateDriver, theirs) else rule(UnregisterStateDriver); Minimap:Show() end
    local E = _G.EllesmereUI                                               -- (it may want the map hidden by now)
    if type(E) == "table" and E.RequestVisibilityUpdate then pcall(E.RequestVisibilityUpdate) end
  end
end
W:On("PLAYER_REGEN_ENABLED", function() if map == "owed" then hideMap(false) end end)
-- 3D models of other addons (a unit frame's picture, user 2026-12-27: "Model from face to face is showing through"): a model doesn't
-- take the transparency of what it is in, so each gets its own, and gets back what it had. Their addon may load another creature or
-- change it meanwhile: looked at every frame. New models are found by going through the game's frames again, a few at a time.
local models, was, at, rest = {}, {}, nil, 0       -- was[model] = { its transparency, that of its picture }
local function inUI(f)
  for _ = 1, 40 do
    if f == UIParent then return true end
    local ok, up = pcall(f.GetParent, f)
    if not ok or not up then return false end
    f = up
  end
  return false
end
local clock = debugprofilestop or function() return GetTime() * 1000 end
local function find(n, ms)                         -- (n frames further, ms thousandths of a second at most; true = been through all)
  if not EnumerateFrames then return true end
  local t = clock()
  for i = 1, n do
    if i % 50 == 0 and clock() - t > ms then return end
    local ok, f
    if at then ok, f = pcall(EnumerateFrames, at) else ok, f = pcall(EnumerateFrames) end
    at = ok and f or nil
    if not at then return true end
    if not models[f] and not (f.IsForbidden and f:IsForbidden()) then
      local good, m = pcall(f.IsObjectType, f, "Model")
      if good and m and inUI(f) then models[f] = true end
    end
  end
end
local function clear(m, get, set, w, i)
  if not m[get] or not m[set] then return end
  local ok, a = pcall(m[get], m)
  if not ok then return end
  local plain = W.Plain(a)
  if plain == 0 then return end
  if plain and i == 1 then w.asked = nil end
  if plain or w[i] == nil then w[i] = a end          -- (a hidden value is only taken once: after that it may be our own 0)
  pcall(m[set], m, 0)
end
local ours = false                -- we set it ourselves just now (see nameplates)
local function hideModels(on)
  if on then
    for m in pairs(models) do
      local ok, v = pcall(m.IsVisible, m)
      if ok and W.Plain(v) then
        local w = was[m] or {}
        was[m] = w
        clear(m, "GetAlpha", "SetAlpha", w, 1); clear(m, "GetModelAlpha", "SetModelAlpha", w, 2)
      end
    end
    return
  end
  ours = true
  for m, w in pairs(was) do
    if w.asked then w[1] = nil; pcall(m.SetAlpha, m, w.ask) end
    for i, k in ipairs({ "Alpha", "ModelAlpha" }) do
      if w[i] ~= nil then
        local ok, a = pcall(m["Get" .. k], m)
        -- (its addon gave it something else since: that stays)
        if ok and (W.Plain(a) == nil or W.Plain(a) == 0) and not pcall(m["Set" .. k], m, w[i]) then pcall(m["Set" .. k], m, 1) end
      end
    end
  end
  was, ours = {}, false
end
-- nameplates (user 2026-12-27: a plate on his AFK screen; 2026-12-29: "yes nameplates"): they are no part of the interface. The game sets
-- the plate itself again and again, so what hangs on it is made invisible: the game's own bars and those of another addon. (Never by the
-- game's settings: those can't be put back once a fight has begun.)
local plates, look = {}, 0
local function part(f, deep)
  if f.IsForbidden and f:IsForbidden() then return end
  if deep == 0 then plates[f] = true
  else
    local ok, own = pcall(f.IsIgnoringParentAlpha or error, f)
    if ok and W.Plain(own) then plates[f] = true
    elseif f.IsObjectType then local good, m = pcall(f.IsObjectType, f, "Model"); if good and m then plates[f] = true end end
  end
  if f.GetRegions then for _, r in ipairs({ f:GetRegions() }) do local ok, own = pcall(r.IsIgnoringParentAlpha or error, r); if ok and W.Plain(own) then plates[r] = true end end end
  if deep < 4 and f.GetChildren then for _, c in ipairs({ f:GetChildren() }) do part(c, deep + 1) end end
end
-- (a plate goes from one creature to the next while it can't be seen: what its addon asks for meanwhile, a 0 as well, is what it gets back)
local hooked = setmetatable({}, { __mode = "k" })
local function hidePlates()
  ours = true
  for f in pairs(plates) do
    local w = was[f] or {}
    was[f] = w
    if not hooked[f] and hooksecurefunc then
      hooked[f] = true
      pcall(hooksecurefunc, f, "SetAlpha", function(s, a) local o = was[s]; if o and not ours then o.ask, o.asked = a, true end end)
    end
    clear(f, "GetAlpha", "SetAlpha", w, 1)
    if f.GetModelAlpha then clear(f, "GetModelAlpha", "SetModelAlpha", w, 2) end
  end
  ours = false
end
local function stepPlates(dt)
  look = look - dt
  if look <= 0 then
    look, plates = 1, {}
    local ok, l = pcall(C_NamePlate and C_NamePlate.GetNamePlates or error)
    for _, b in ipairs(ok and type(l) == "table" and l or {}) do
      if not (b.IsForbidden and b:IsForbidden()) then
        for _, c in ipairs({ b:GetChildren() }) do W.Try(part, c, 0) end
        for _, c in ipairs({ b:GetRegions() }) do if not (c.IsForbidden and c:IsForbidden()) then plates[c] = true end end
      end
    end
  end
  hidePlates()
end
W:On("NAME_PLATE_UNIT_ADDED", function() look = 0 end)          -- (somebody walks up: looked at again in the next moment)
local function stepModels(dt)
  if rest > 0 then rest = rest - dt elseif find(300, 2) then rest = 5 end
  hideModels(true)
end
local function hideUI(on)
  hideMap(on)
  if on then
    if not S.uiAlpha then
      S.uiAlpha = UIParent:GetAlpha() or 1
      at = nil; rest = find(200000, 60) and 5 or 0     -- (what isn't reached now is found in the next moments)
      look = 0; stepPlates(0)
      hideModels(true)                             -- (before the rest: some addons follow the interface by themselves)
    end
    UIParent:SetAlpha(0)
  elseif S.uiAlpha then -- (models first: an addon that follows the interface has the last word on its own)
    hideModels(false); UIParent:SetAlpha(S.uiAlpha > 0 and S.uiAlpha or 1); S.uiAlpha = nil
  end
end
S.HideUI = hideUI

local LAZY = { LSHIFT = 1, RSHIFT = 1, LCTRL = 1, RCTRL = 1, LALT = 1, RALT = 1, LMETA = 1, RMETA = 1, PRINTSCREEN = 1, UNKNOWN = 1 }
S.fast = { clock = true, away = true, raid = true, arrow = true }       -- (said again every second)
local fast, slow, roster = 0, 0, 0
local function playing() return W.Games and W.Games.Showing() end       -- (a game in the middle of the screen: it waits)
local function step(_, dt)
  if not (open or W.Setup.on) then return end
  W.Scene.Step(dt)
  fast, slow, roster = fast + dt, slow + dt, roster + dt
  if fast >= 1 then fast = 0; if not (W.Setup.on and W.Setup.Busy()) then stage:Refresh(S.fast) end end
  if S.uiAlpha and fast == 0 then hideMap(true) end
  if S.uiAlpha then stepModels(dt); stepPlates(dt) end
  if slow >= 10 then slow = 0; if not (W.Setup.on and W.Setup.Busy()) then stage:Refresh() end end
  if roster >= 60 then roster = 0; if stage.pieces.guild and C_GuildInfo and C_GuildInfo.GuildRoster then pcall(C_GuildInfo.GuildRoster) end end
  stage:Step(dt)                               -- (after what they say: that puts them back in their place)
  if open then
    if root.hint.t then root.hint.t = root.hint.t - dt; root.hint:SetAlpha(W.Clamp(root.hint.t, 0, 1) * .8); if root.hint.t <= 0 then root.hint.t = nil end end
    local n, every = open.q.pages or 1, open.q.sc.turn
    if n > 1 and every > 0 and GetTime() - (stage.turned or 0) >= math.max(4, every) and not (stage.pop and stage.pop:IsShown()) and not playing() then stage:Turn(stage.page % n + 1) end
    if open.q.fade and open.how ~= "preview" then
      -- (closes by itself - not while the mouse is on a piece)
      local over = stage.pop and stage.pop:IsShown() or playing()
      for _, p in pairs(stage.pieces) do if p:IsShown() and p.m and p.m.d ~= "head" and p:IsMouseOver() then over = true end end
      open.left = over and math.max(open.left, 6) or open.left - dt
      if open.left < 1.5 then root:SetAlpha(W.Clamp(open.left / 1.5, 0, 1)) else root:SetAlpha(1) end
      if open.left <= 0 then S.Close("faded") end
    end
  end
end
local function keyDown(_, key)
  local free = not W.InCombat()
  if W.Extra and W.Extra.NoteOpen() then                         -- (writing a note: only Escape does something, it closes that)
    if free then root:SetPropagateKeyboardInput(false) end
    if key == "ESCAPE" then W.Extra.CloseNote() end
    return
  end
  if W.Setup.on and not open then
    local pass = LAZY[key] or GetBindingFromClick and GetBindingFromClick(key) == "SCREENSHOT"
    if free then root:SetPropagateKeyboardInput(pass and true or not W.Setup.Key(key)) end
    return
  end
  if not open then return end
  local sc = open.q.sc
  local esc = key == "ESCAPE"
  if free then root:SetPropagateKeyboardInput(not esc) end
  if LAZY[key] or (GetBindingFromClick and GetBindingFromClick(key) == "SCREENSHOT") then return end
  if esc and stage.pop and stage.pop:IsShown() then stage:ClosePop() return end
  local act = GetBindingAction and W.Plain(GetBindingAction(key))
  local chat = sc.ui and (act == "OPENCHAT" or act == "OPENCHATSLASH" or act == "REPLY" or act == "REPLY2")      -- (you'd type into something you can't see)
  if esc or chat or sc.exit == "key" and GetTime() - open.at > .4 then S.Close("key") end
end
local function build()
  root = CreateFrame("Frame", "WelcomeMatScreen", nil)
  S.root = root
  root:Hide()
  root:SetFrameStrata("FULLSCREEN_DIALOG"); root:SetFrameLevel(10)
  root:SetAllPoints(UIParent)
  S.Scale(root)
  root.top, root.bottom = root:CreateTexture(nil, "BACKGROUND"), root:CreateTexture(nil, "BACKGROUND")
  for _, t in ipairs({ root.top, root.bottom }) do t:SetColorTexture(0, 0, 0, 1); t:SetHeight(86) end
  root.top:SetPoint("TOPLEFT"); root.top:SetPoint("TOPRIGHT"); root.bottom:SetPoint("BOTTOMLEFT"); root.bottom:SetPoint("BOTTOMRIGHT")
  root.hint = T.Text(root, 20, "b"); root.hint:SetPoint("BOTTOM", 0, 20); root.hint:SetWordWrap(false); root.hint:SetShadowColor(0, 0, 0, .9); root.hint:SetShadowOffset(1.5, -1.5)
  root.x = T.NewButton(root); root.x:SetSize(34, 34); root.x:SetPoint("TOPRIGHT", -14, -10); root.x:SetFrameLevel(300)
  stage = W.Pieces.Stage(root)
  S.stage = stage
  root:SetScript("OnUpdate", step)
  root:SetScript("OnKeyDown", keyDown)
  root:SetScript("OnKeyUp", function(_, key) if key == W.Setup.HIDEKEY then W.Setup.wait = nil; W.Setup.Peek(false) end end)
  root:SetScript("OnMouseDown", function(_, b)
    if not open then if W.Setup.on then T.Blur(); W.Setup.Pick(nil); if b == "LeftButton" and W.Tools then W.Tools.Box() end end return end
    if stage.pop and stage.pop:IsShown() then stage:ClosePop() return end
    if open.q.sc.exit == "key" and GetTime() - open.at > .4 then S.Close("click") end
  end)
  root:SetScript("OnHide", function() hideUI(false) end)
end
S.Build = function() if not root then build() end S.Scale(root) return root, stage end

-- the frame dressed for a screen; keys and mouse as it needs them
function S.Dress(q, keys)
  root.top:SetShown(q.bars); root.bottom:SetShown(q.bars)
  local take = keys or q.sc.ui or q.sc.exit == "key"
  root:EnableMouse(take and true or false)
  if not W.InCombat() then
    root:EnableKeyboard(take and true or false)
    if take then root:SetPropagateKeyboardInput(true) end
  end
  hideUI(q.sc.ui)
end
function S.Showing() return open and open.which or nil end
function S.How() return open and open.how or nil end                   -- "preview" (setup), "look" (typed), nil = by itself
function S.Again() if open then stage:Show(open.q, open.ctx, { play = true }) end end
-- another one fits better right now (Tools.lua: rules)
local function pick(which) return W.Rule and W.Rule(which) or W.ScreenOf(which) end
-- what we did ourselves (a pose, a sent message) can end being "away": that doesn't close the screen
function S.OwnDoing() S.own = GetTime() + 4 end

local EXIT = { key = "Press any key to go on", move = "Start moving to go on", btn = "" }
-- how = nil (for real) or "preview" (from the setup); since = when you went away
function S.Open(which, how, since)
  if W.InCombat() or not W.db then return false end
  if W.Setup.on then how = "preview" end                       -- (typed in the setup: it comes back afterwards)
  if how ~= "preview" and UnitIsDeadOrGhost and W.Plain(UnitIsDeadOrGhost("player")) then return false end      -- (you need its buttons)
  if open then S.Close("again") end
  S.back = nil
  local q = how ~= "preview" and pick(which) or W.ScreenOf(which)
  if not q then return false end
  S.Build()
  open = { which = which, q = q, how = how, at = GetTime(), left = q.sc.fadeS, ctx = { which = which, since = since or which == "login" and (W.Char().cur or {}).start or W.Now(), hide = q.sc.hide, demo = how == "preview" or how == "look" } }
  S.sc = q.sc
  W.Setup.Away(true)
  W.Scene.Start(q.sc)
  S.Dress(q)
  root:SetAlpha(1)
  root.hint:SetText(which == "night" and "Move to stay logged in" or EXIT[q.sc.exit]); root.hint.t = 7; root.hint:SetAlpha(.8)
  root.x:SetShown(q.sc.exit == "btn" or q.sc.exit == "move")
  T.SetButton(root.x, "", function() S.Close("button") end, { icon = "close" })
  root:Show()
  stage.onGrab, stage.onTurn = nil, nil
  stage:Show(q, open.ctx, { play = true })
  for _, t in ipairs({ .7, 2, 4 }) do local o = open; W.After(t, function() if open == o then stage:Refresh() end end) end      -- (what the game knows a moment later)
  W:Send("WM_OPEN", which)
  return true
end
function S.Close(why)
  if not open then return end
  local was = open
  open = nil
  S.lastWhich, S.lastAt = was.which, GetTime()
  W.Scene.Stop()
  S.sc = nil
  stage:Clear()
  root:SetAlpha(1)
  root:Hide()
  hideUI(false)
  W:Send("WM_CLOSE", was.which, why)
  if was.how == "preview" and why ~= "fight" then W.Setup.Away(false) elseif was.how == "preview" then W.Setup.Close() end
end

-- ------------------------------------------------------------------ when
-- user 2026-12-25: kneeling and the camera "worked when I tested it, but didn't when logging in, maybe it tried to run the command to
-- quickly": entering the world comes while the loading screen is still up. So: a moment after that is gone.
local entered, first = 0, nil
local function ready(fn)
  entered = entered + 1
  local n, done = entered, false
  local function go() if not done and n == entered then done = true; fn() end end
  S.whenLoaded = function() W.After(1.5, go) end
  W.After(25, go)                              -- (a client that doesn't say when the loading screen goes)
end
W:On("LOADING_SCREEN_DISABLED", function() local f = S.whenLoaded; S.whenLoaded = nil; if f then f() end end)
W:On("PLAYER_ENTERING_WORLD", function(login, reload)
  -- (moved to another place before it could open: it's still the login one)
  if login or reload then first = { login, reload } elseif first then login, reload = first[1], first[2] end
  ready(function()
    first = nil
    for _, t in ipairs({ 1, 3 }) do W.After(t, function() if S.wst and wmShown() then S.wst:Refresh() end end) end
    S.Watermark()
    if W.Setup.on or open or not (login or reload) then return end
    local q = W.ScreenOf("login")
    local wh = q.sc.wh
    if not q.sc.on or (reload and wh ~= "r") then return end
    local c, day = W.Char(), date("%Y%m%d")
    if wh == "d" and c.day == day then return end
    if (InCinematic and W.Plain(InCinematic())) or (IsInCinematicScene and W.Plain(IsInCinematicScene())) then return end
    if W.Plain(UnitIsAFK and UnitIsAFK("player")) then return end
    -- (you are off already, or typing: it doesn't get in the way)
    local speed = GetUnitSpeed and W.Plain((GetUnitSpeed("player")))
    if type(speed) == "number" and speed > 0 or GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus() then return end
    if S.Open("login") then c.day = day end
  end)
end)
local function afk()
  local ok, on = pcall(UnitIsAFK, "player")
  on = ok and W.Plain(on)
  if type(on) ~= "boolean" or on == S.afk then return end
  S.afk = on
  if on then
    if open and open.which ~= "login" or W.Setup.on or playing() or W.Scenes and W.Scenes.Resumes() then return end                  -- (a flight, a break: that one stays)
    local q = W.ScreenOf("afk")
    if q.sc.on and not (IsInInstance and select(2, IsInInstance()) == "pvp") then S.Open("afk") end
  elseif open and open.which == "afk" and open.how ~= "preview" and open.q.sc.exit ~= "btn" and GetTime() > (S.own or 0) then if playing() then S.back = true else S.Close("back") end end
end
-- a game was closed: back from being away meanwhile, or away while you played without a screen
function S.AfterGames()
  if S.back then S.back = nil; if open and open.which == "afk" and not S.afk then S.Close("back") end end
  if S.afk and not open then W.After(.6, function() if not open and not playing() then S.Away() end end) end
end
S.Away = function() if S.afk then S.afk = nil; afk() end end          -- (still away after a scene of its own closed)
W:On("PLAYER_FLAGS_CHANGED", function(unit) if unit == "player" then afk() end end)
W:On("PLAYER_ENTERING_WORLD", afk)
W:On("PLAYER_STARTED_MOVING", function() if W.Scene.Carried and W.Scene.Carried() then return end if open and open.how ~= "preview" and open.q.sc.exit ~= "btn" and GetTime() - open.at > .4 then S.Close("moved") end end)
W:On("PLAYER_REGEN_DISABLED", function() if open then S.Close("fight") end if W.Setup.on then W.Setup.Close() end end)
for _, e in ipairs({ "READY_CHECK", "PARTY_INVITE_REQUEST", "TRADE_SHOW", "DUEL_REQUESTED", "RESURRECT_REQUEST", "CONFIRM_SUMMON", "LFG_PROPOSAL_SHOW", "GUILD_INVITE_REQUEST", "PLAYER_DEAD", "START_LOOT_ROLL",
  "CINEMATIC_START", "PLAY_MOVIE", "PLAYER_LEAVING_WORLD", "GROUP_INVITE_CONFIRMATION", "UPDATE_BATTLEFIELD_STATUS", "PLAYER_CAMPING", "PLAYER_QUITING" }) do
  W:On(e, function()
    if e == "UPDATE_BATTLEFIELD_STATUS" then
      local ready
      for i = 1, 3 do if GetBattlefieldStatus and W.Plain((GetBattlefieldStatus(i))) == "confirm" then ready = true end end
      if not ready then return end
    end
    if open then S.Close(e == "PLAYER_LEAVING_WORLD" and "world" or "game") end
    if W.Setup.on and e ~= "START_LOOT_ROLL" then W.Setup.Close() end
    if W.Games then W.Games.Close("game") end
  end)
end
W:On("PLAYER_LOGOUT", function() hideUI(false) end)
-- what changed says which pieces speak again; nothing named = all of them
local due
local function soon(which)
  if not (open or W.Setup.on) then return end
  if not which then due = "all" elseif due ~= "all" then due = due or {}; for _, k in ipairs(which) do due[k] = true end end
  W.Throttle("data", .3, function()
    local d = due
    due = nil
    if d and (open or W.Setup.on and not W.Setup.Busy()) then if d == "all" then stage:Refresh() else stage:Refresh(d) end end
  end)
end
S.Soon = soon
for e, l in pairs({ WM_DATA = false, WM_LOG = { "chat", "missed", "auc" }, WM_MUSIC = { "music" }, GUILD_ROSTER_UPDATE = { "guild" }, FRIENDLIST_UPDATE = { "friends" }, BN_FRIEND_INFO_CHANGED = { "friends" },
  BAG_UPDATE_DELAYED = { "bags" }, UPDATE_INVENTORY_DURABILITY = { "gear" }, QUEST_LOG_UPDATE = { "next", "route" }, ZONE_CHANGED = { "zone" }, ZONE_CHANGED_NEW_AREA = { "zone" }, UPDATE_FACTION = { "rep" } }) do
  W:On(e, function() soon(l or nil) end)
end
for _, e in ipairs({ "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED" }) do W:On(e, function() W.After(.2, function() if root then S.Scale(root) end S.Watermark() end) end) end

-- ------------------------------------------------------------------ the watermark while playing
local wm, wst
function wmShown() return wm and wm:IsShown() end
function S.Watermark()
  local look = W.Look()
  local m = look.play.list[1]
  local on = look.playOn and m and not (W.Setup.on or open)
  if on then
    local o = m.o
    local _, kind = IsInInstance and IsInInstance()
    if o.hc and W.InCombat() or o.hr and kind == "raid" or o.hb and (kind == "pvp" or kind == "arena") then on = false end
  end
  if not on then if wm then wm:Hide() end return end
  if not wm then
    wm = CreateFrame("Frame", "WelcomeMatWatermark", UIParent)
    wm:SetAllPoints(UIParent); wm:EnableMouse(false)
    wst = W.Pieces.Stage(wm)
    wst.click = false                      -- (clicks go through it, always)
  end
  S.wst = wst
  S.Scale(wm)
  wm:SetFrameStrata(m.o.layer == "t" and "TOOLTIP" or "BACKGROUND")
  wm:Show()
  wst:Show(look.play, { which = "play" })
end
W:On("PLAYER_REGEN_DISABLED", function() if wm then local o = W.Look().play.list[1].o; if o.hc then wm:Hide() end end end)
W:On("PLAYER_REGEN_ENABLED", function() S.Watermark() end)
W:On("ZONE_CHANGED_NEW_AREA", function() S.Watermark() end)
W:On("WM_OPEN", function() S.Watermark() end)
W:On("WM_CLOSE", function() S.Watermark() end)
W:Command("login", "look at your login screen", function() if not S.Open("login") then W:Print("not during a fight.") end end)
W:Command("afk", "look at your AFK screen", function() if not S.Open("afk") then W:Print("not during a fight.") end end)
W:Command("off", "stop all screens from opening by themselves", function()
  for _, s in ipairs(L.SCENES) do W.Look()[s.id].sc.on = false end
  for _, k in ipairs({ "login", "afk", "both" }) do W.Look()[k].sc.on = false end
  W:Print("the screens stay closed now. /welcome setup turns them on again (tab Screen).")
end)
