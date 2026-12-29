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
local function build()
  btn = CreateFrame("Button", "WelcomeMatMinimapButton", Minimap)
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
  btn:SetScript("OnClick", function(_, b)
    if b == "RightButton" then if not W.Screen.Open("login") then W:Print("not during a fight.") end else W.Setup.Toggle() end
  end)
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
  -- (new files are only read when the game itself starts: after an update with just a /reload the older part goes on alone)
  if not W.Tools or not (W.Games and W.Games.pages.sud) then W.After(6, function() W:Print("the update needs one more step: close the game fully and start it again. Until then the new pieces and scenes aren't there.") end) end
end)
