-- What happened: whispers, auctions, drops, quests, this and the last session. Only for the pieces; the newest 40 are kept while you
-- play, and a session's sums per character in the saved file.
local W = WelcomeMat
local G = { list = {}, whispers = {}, since = 0 }
W.Log = G

local function add(kind, text, val, hex, who)
  table.insert(G.list, 1, { t = W.Now(), k = kind, a = text, b = val, c = hex, who = who })
  G.list[41] = nil
  W:Send("WM_LOG", kind)
end
G.Add = add
-- the ones since `t`, newest first
function G.Since(t, kind)
  local o = {}
  for _, e in ipairs(G.list) do if e.t >= t and (not kind or e.k == kind) then o[#o + 1] = e end end
  return o
end
-- a pattern from one of the game's own texts ("%s" -> what's in there)
local function pat(s)
  if type(s) ~= "string" then return nil end
  return "^" .. s:gsub("%%%d?%$?s", "\1"):gsub("%%%d?%$?d", "\2"):gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%1"):gsub("\1", "(.-)"):gsub("\2", "(%%d+)") .. "$"
end
G.Pat = pat
local SOLD, EXPIRED, OUTBID, WON, ONLINE

-- ------------------------------------------------------------------ whispers
local function whisper(name, text, bn)
  name, text = W.Plain(name), W.Plain(text)
  if type(name) ~= "string" then return end
  local w = { t = W.Now(), who = name, text = type(text) == "string" and text or "", bn = bn }
  w.show = bn and name or name:match("^[^%-]+") or name
  table.insert(G.whispers, 1, w)
  G.whispers[21] = nil
  add("chat", "Whisper from " .. (bn and w.show or W.Safe(w.show)), nil, nil, name)
end
W:On("CHAT_MSG_WHISPER", function(text, who, _, _, _, flag) if W.Plain(flag) ~= "GM" then whisper(who, text) end end)
W:On("CHAT_MSG_BN_WHISPER", function(text, who, ...)
  local id = W.Plain((select(11, ...)))
  if id then whisper(who, text, id) end
end)
W:On("CHAT_MSG_WHISPER_INFORM", function(_, who)        -- (answered: no longer new)
  who = W.Plain(who)
  for _, w in ipairs(G.whispers) do if w.who == who then w.done = true end end
  W:Send("WM_LOG", "chat")
end)
W:On("CHAT_MSG_BN_WHISPER_INFORM", function(_, _, ...)
  local id = W.Plain((select(11, ...)))
  for _, w in ipairs(G.whispers) do if w.bn and w.bn == id then w.done = true end end
  W:Send("WM_LOG", "chat")
end)

-- ------------------------------------------------------------------ auctions, friends coming online
W:On("CHAT_MSG_SYSTEM", function(text)
  text = W.Plain(text)
  if type(text) ~= "string" then return end
  if not SOLD then
    SOLD, EXPIRED, OUTBID, WON = pat(ERR_AUCTION_SOLD_S) or "\1", pat(ERR_AUCTION_EXPIRED_S) or "\1", pat(ERR_AUCTION_OUTBID_S) or "\1", pat(ERR_AUCTION_WON_S) or "\1"
    ONLINE = type(ERR_FRIEND_ONLINE_SS) == "string" and pat(ERR_FRIEND_ONLINE_SS:gsub("|Hplayer:%%s|h%[%%s%]|h", "\1"):gsub("\1", "%%s")) or "\1"
  end
  local it = text:match(SOLD)
  if it then add("auc", it, "Sold", "#ffd76a") return end
  it = text:match(EXPIRED); if it then add("auc", it, "Expired", "#ffb454") return end
  it = text:match(OUTBID); if it then add("auc", it, "Outbid", "#ffb454") return end
  it = text:match(WON); if it then add("auc", it, "Won", "#7fdc8a") return end
  local who = text:match("|Hplayer:([^|:]+)[^|]*|h%[") or text:match(ONLINE)
  if who and #who < 60 and text:find("|h", 1, true) and ONLINE ~= "\1" and text:gsub("|H.-|h%[.-%]|h", "%%s") == ERR_FRIEND_ONLINE_SS:gsub("|H.-|h%[.-%]|h", "%%s") then
    add("friend", W.Safe(who:match("^[^%-]+") or who) .. " came online", nil, nil, who)
  end
end)
W:On("UPDATE_PENDING_MAIL", function()
  local new = HasNewMail and HasNewMail() and true or false
  if new and G.mail == false then add("mail", "New mail") end
  if G.mail ~= nil or G.settled then G.mail = new end
  W:Send("WM_DATA")
end)

-- ------------------------------------------------------------------ sessions
local function cur() local c = W.Char(); return c.cur end
W:On("PLAYER_ENTERING_WORLD", function(login, reload)
  local c = W.Char()
  if login or (not reload and not G.settled) or type(c.cur) ~= "table" then
    if type(c.cur) == "table" and c.cur.ended then c.last = c.cur end
    c.cur = { start = W.Now(), gold0 = W.Data.Call(GetMoney) or 0, quests = 0 }
    c.logins = (c.logins or 0) + 1
  end
  c.cur.ended = nil
  G.settled = true
  if (c.cur.gold0 or 0) > 0 and (W.Data.Call(GetMoney) or 0) > 0 then G.money() end
  W.After(6, function() if G.mail == nil then G.mail = HasNewMail and HasNewMail() and true or false end end)
end)
-- (logging out, the game already says 0: the last sum it told while playing counts)
local function money() if G.leaving or not G.settled then return end local c = cur(); local m = W.Data.Call(GetMoney); if c and m then c.gold = m - (c.gold0 or 0); W.Char().gold = m end W:Send("WM_DATA") end
W:On("PLAYER_MONEY", money)
G.money = money
W:On("WM_DB", function()          -- sums that 0.1.7 and older wrote down wrong for that reason, once
  if W.db.goldFix then return end
  W.db.goldFix = true
  for _, c in pairs(W.db.chars) do
    if type(c) == "table" then
      local g0 = type(c.cur) == "table" and tonumber(c.cur.gold0) or 0
      if c.gold == 0 and g0 > 0 then c.gold = g0 end
      for _, s in ipairs({ c.cur or 0, c.last or 0 }) do if type(s) == "table" and (tonumber(s.gold0) or 0) > 0 and s.gold == -s.gold0 then s.gold = nil end end
    end
  end
end)
W:On("PLAYER_LOGOUT", function()
  local c = cur()
  if not c then return end
  G.leaving = true
  c.ended = W.Now(); c.dur = c.ended - (c.start or c.ended)
end)
W:On("QUEST_TURNED_IN", function() local c = cur(); if c then c.quests = (c.quests or 0) + 1 end W:Send("WM_DATA") end)
local MINE = nil
W:On("CHAT_MSG_LOOT", function(text)
  text = W.Plain(text)
  local c = cur()
  if type(text) ~= "string" or not c then return end
  MINE = MINE or { pat(LOOT_ITEM_SELF) or "\1", pat(LOOT_ITEM_SELF_MULTIPLE) or "\1", pat(LOOT_ITEM_PUSHED_SELF) or "\1" }
  local own
  for _, p in ipairs(MINE) do own = own or text:match(p) end
  local link = own and text:match("|Hitem:.-|h%[.-%]|h")
  if not link then return end
  local name = link:match("%[(.-)%]")
  local q = C_Item and C_Item.GetItemQualityByID and W.Plain(C_Item.GetItemQualityByID(link))
  if type(q) == "number" and q >= 2 and q > (c.bestq or 1) then c.best, c.bestq = name, q; W:Send("WM_DATA") end
end)
