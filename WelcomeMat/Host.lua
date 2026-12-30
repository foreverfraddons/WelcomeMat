-- The minimap button, Welcome Mat's place in Command Center.
local W = WelcomeMat
local btn

local function place()
  local at = W.db.minimap.angle or 200
  local a = math.rad(at)
  local CC, x, y = _G.CommandCenter, nil, nil
  if CC and CC.MinimapEdge then local ok, a1, b1 = pcall(CC.MinimapEdge, at, 10); if ok and type(a1) == "number" and type(b1) == "number" then x, y = a1, b1 end end
  if not x then
    local c, s, r = math.cos(a), math.sin(a), (Minimap:GetWidth() or 140) / 2 + 10
    if GetMinimapShape and GetMinimapShape() == "SQUARE" then local m = math.max(math.abs(c), math.abs(s)); c, s = c / m, s / m end
    x, y = c * r, s * r
  end
  btn:ClearAllPoints()
  btn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end
local function drag()
  local mx, my = Minimap:GetCenter()
  local cx, cy = GetCursorPosition()
  local s = Minimap:GetEffectiveScale()
  W.db.minimap.angle = math.deg((math.atan2 or math.atan)(cy / s - my, cx / s - mx)) % 360
  place()
end
local function click(_, b)
  GameTooltip:Hide()
  if b == "RightButton" then if not W.Screen.Open("login") then W:Print("not during a fight.") end else W.Setup.Toggle() end
end
local function build()
  btn = CreateFrame("Button", "WelcomeMatMinimapButton", Minimap)
  _G["LibDBIcon10_Welcome Mat"] = btn            -- (Command Center looks for the button of the data bar's launcher under this name, to not show both)
  btn:SetSize(31, 31)
  btn:SetFrameStrata("MEDIUM"); btn:SetFrameLevel(8)
  btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  btn:RegisterForDrag("LeftButton")
  local loaded = C_AddOns and C_AddOns.IsAddOnLoaded
  local icon = btn:CreateTexture(nil, "ARTWORK")
  icon:SetTexture(W.MEDIA .. "icon")
  if loaded and loaded("EllesmereUIMinimap") then
    -- (EllesmereUI's minimap: a flat dark square, as the other buttons there)
    btn:SetSize(24, 24)
    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(); bg:SetColorTexture(0, 0, 0, 0.8)
    icon:SetPoint("TOPLEFT", 3, -3); icon:SetPoint("BOTTOMRIGHT", -3, 3)
  else
    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    icon:SetSize(20, 20); icon:SetPoint("CENTER", 0, 1)
    local ring = btn:CreateTexture(nil, "OVERLAY")
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    ring:SetSize(53, 53); ring:SetPoint("TOPLEFT")
  end
  btn:SetScript("OnClick", click)
  btn:SetScript("OnDragStart", function(s) s:SetScript("OnUpdate", drag) end)
  btn:SetScript("OnDragStop", function(s) s:SetScript("OnUpdate", nil) end)
  btn:SetScript("OnEnter", function(s)
    GameTooltip:SetOwner(s, "ANCHOR_LEFT")
    GameTooltip:AddLine("Welcome Mat", 1, 1, 1)
    GameTooltip:AddLine("Left-click: set up your screens", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("Right-click: look at your login screen", 0.8, 0.8, 0.8)
    GameTooltip:Show()
  end)
  btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
  local CC = _G.CommandCenter
  if CC and CC.OnMinimapChange then pcall(CC.OnMinimapChange, CC, place) end
end
local function minimap()
  if W.db.minimap.hide then if btn then btn:Hide() end return end
  if not btn then build() end
  place()
  btn:Show()
end
W:Command("minimap", "the minimap button on / off", function() W.db.minimap.hide = not W.db.minimap.hide; minimap() end)

-- The three buttons in data bars (user 2026-12-30: "make all the on screen button compatible with the ellesmere databar"). EllesmereUI's
-- block "Broker Plugin" lists every LibDataBroker object, and so do Titan Panel, Bazooka and others. The library comes with those bars;
-- without one nothing happens here. Only the first is a "launcher": Junk Drawer shows one icon for each addon.
local bars
local tinted = {}
function W.Bars() return bars and true or false end
-- (their icons have the colour of the buttons on the screen)
function W.BarColour()
  if not tinted[1] then return end
  local r, g, b = W.Theme.Hex(W.Layouts.Accent(W.Look().login))
  for _, o in ipairs(tinted) do if o.iconR ~= r or o.iconG ~= g or o.iconB ~= b then o.iconR, o.iconG, o.iconB = r, g, b end end
end
local function broker()
  if bars then return end
  local LS = rawget(_G, "LibStub")
  local ok, lib = false, nil
  if LS then ok, lib = pcall(LS.GetLibrary, LS, "LibDataBroker-1.1", true) end
  if not (ok and lib) then return end
  bars = true
  local function add(name, kind, text, icon, tint, fn, lines)
    if lib:GetDataObjectByName(name) then return end
    local done, o = pcall(lib.NewDataObject, lib, name, {
      type = kind, label = name, text = text, icon = icon,
      OnClick = function(at, m) W.Try(fn, at, m) end,
      OnTooltipShow = function(tt) tt:AddLine(name, 1, 1, 1); for _, l in ipairs(lines) do tt:AddLine(l, .8, .8, .8) end end,
    })
    if done and o and tint then tinted[#tinted + 1] = o end
  end
  add("Welcome Mat", "launcher", "Welcome Mat", W.MEDIA .. "icon", false, click, { "Left-click: set up your screens", "Right-click: look at your login screen" })
  if W.Scenes then add("Welcome Mat Scenes", "data source", "Scenes", W.Theme.Icon("brb"), true, W.Scenes.Click, { "Click: pick one", "Right-click: change the list" }) end
  if W.Games and W.Games.Click then add("Welcome Mat Games", "data source", "Games", W.Theme.Icon("play"), true, W.Games.Click, { "Click: open or close them", "Right-click: settings" }) end
  W.BarColour()
end

local tool
local function register()
  local CC = _G.CommandCenter
  if tool or not (type(CC) == "table" and CC.RegisterTool) then return end
  local ok, v = pcall(CC.RegisterTool, CC, {
    label = "Welcome Mat", desc = "Your welcome screen at login and your AFK screen: build, change and share them",
    icon = W.MEDIA .. "i_welcomemat", tint = true, window = "WelcomeMatSetup",
    available = function() return true end,
    isOn = function() return W.Setup.on end,
    set = function(on) if on then W.Setup.Open() else W.Setup.Close() end end,
  })
  tool = ok and v and true or nil
end
W:On("PLAYER_LOGIN", function()
  register(); minimap()
  W.Try(broker); W.After(5, function() W.Try(broker) end)
  -- (new files are only read when the game itself starts: after an update with just a /reload the older part goes on alone)
  if not W.Tools or not (W.Games and W.Games.pages.sud) then W.After(6, function() W:Print("the update needs one more step: close the game fully and start it again. Until then the new pieces and scenes aren't there.") end) end
end)
