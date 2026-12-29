--[[============================================================
    WATER  /  Rivals  /  main
    Reference: scriptblox.com/raw/Rivals-Void-Script-235061
    Languages: EN / JA / KO / ZH   (runtime switchable)
    Keyless. Config persists to disk.
============================================================]]

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Tween      = game:GetService("TweenService")
local Lighting   = game:GetService("Lighting")
local Http       = game:GetService("HttpService")
local Workspace  = game:GetService("Workspace")

local LP     = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local VERSION  = "1.5.0"
local MENU_KEY = Enum.KeyCode.RightShift
local IS_MOBILE = UIS.TouchEnabled and not UIS.KeyboardEnabled

local CFG_DIR  = "WaterReloaded"
local CFG_FILE = CFG_DIR .. "/config.json"
pcall(makefolder, CFG_DIR)

local BUILD_ERRS = 0
local AIM_ACTIVE = false
local LOG_TEXT   = ""

--=============================================================
-- 1. LOCALIZATION
--=============================================================
local LOCALES = {
en = {
  title="water", sub="Reloaded", tab_combat="Combat", tab_visuals="Visuals",
  tab_move="Movement", tab_skin="Skins", tab_cfg="Settings",
  sec_aim="Aimbot", sec_silent="Silent", sec_trig="Trigger", sec_esp="ESP",
  sec_world="World", sec_aura="Aura", sec_fly="Fly", sec_speed="Speed",
  sec_jump="Jump", sec_coll="Collision", sec_preview="Preview",
  sec_lang="Language", sec_cfg="Config",
  aim_on="Aimbot", aim_key="Aim key", aim_smooth="Smoothing", aim_fov="FOV",
  aim_part="Target bone", aim_team="Team check", aim_wall="Wall check",
  silent_on="Silent aim", silent_key="Silent key", silent_hc="Hitchance",
  trig_on="Triggerbot", trig_delay="Delay (ms)", trig_fov="Trigger FOV",
  esp_on="Player ESP", esp_box="Box", esp_name="Name", esp_dist="Distance",
  esp_hp="Health bar", esp_trace="Tracer", esp_max="Max distance",
  esp_col="ESP color", esp_team="Team check",
  theme_on="World theme", theme_pick="Preset", theme_int="Intensity",
  aura_on="Character aura", aura_pick="Aura", aura_size="Size",
  fly_on="Fly", fly_key="Fly key", fly_speed="Fly speed",
  spd_on="Speed", spd_val="WalkSpeed",
  jmp_on="Jump power", jmp_val="Power",
  clip_on="NoClip",
  skin_on="Skin preview", skin_col="Tint", skin_trail="Trail",
  lang="Language", save="Save config", load="Load config",
  reset="Reset", unload="Unload",
  on="ON", off="OFF", loaded="Loaded v%s", saved="Config saved",
  nofile="No config found", reset_done="Reset to defaults",
  bye="Unloaded", bad_lang="Unknown language", menu="RightShift = menu",
  build_err="Build errors: %d (press LOG)", copied="Log copied",
},
ja = {
  title="water", sub="リローデッド", tab_combat="戦闘", tab_visuals="視覚",
  tab_move="移動", tab_skin="スキン", tab_cfg="設定",
  sec_aim="エイムボット", sec_silent="サイレント", sec_trig="トリガー", sec_esp="ESP",
  sec_world="ワールド", sec_aura="オーラ", sec_fly="飛行", sec_speed="速度",
  sec_jump="ジャンプ", sec_coll="当たり判定", sec_preview="プレビュー",
  sec_lang="言語", sec_cfg="設定",
  aim_on="エイムボット", aim_key="エイムキー", aim_smooth="追従速度", aim_fov="範囲",
  aim_part="狙う部位", aim_team="同チーム除外", aim_wall="壁判定",
  silent_on="サイレントエイム", silent_key="サイレントキー", silent_hc="命中率",
  trig_on="トリガーボット", trig_delay="遅延 (ms)", trig_fov="トリガー範囲",
  esp_on="プレイヤーESP", esp_box="ボックス", esp_name="名前", esp_dist="距離",
  esp_hp="HPバー", esp_trace="トレーサー", esp_max="最大距離",
  esp_col="ESPカラー", esp_team="同チーム除外",
  theme_on="ワールドテーマ", theme_pick="プリセット", theme_int="強さ",
  aura_on="オーラ", aura_pick="種類", aura_size="サイズ",
  fly_on="飛行", fly_key="飛行キー", fly_speed="飛行速度",
  spd_on="速度変更", spd_val="移動速度",
  jmp_on="ジャンプ力", jmp_val="強さ",
  clip_on="壁抜け",
  skin_on="スキン試着", skin_col="色味", skin_trail="トレイル",
  lang="言語", save="設定を保存", load="設定を読込",
  reset="初期化", unload="終了",
  on="オン", off="オフ", loaded="v%s 読込完了", saved="設定を保存しました",
  nofile="設定ファイルがありません", reset_done="初期化しました",
  bye="終了しました", bad_lang="不明な言語", menu="右シフト = メニュー",
  build_err="ビルド失敗: %d件 (LOGを押す)", copied="ログをコピーしました",
},
ko = {
  title="water", sub="리로디드", tab_combat="전투", tab_visuals="시각",
  tab_move="이동", tab_skin="스킨", tab_cfg="설정",
  sec_aim="에임봇", sec_silent="사일런트", sec_trig="트리거", sec_esp="ESP",
  sec_world="월드", sec_aura="오라", sec_fly="비행", sec_speed="속도",
  sec_jump="점프", sec_coll="충돌", sec_preview="미리보기",
  sec_lang="언어", sec_cfg="설정",
  aim_on="에임봇", aim_key="에임 키", aim_smooth="부드러움", aim_fov="범위",
  aim_part="조준 부위", aim_team="팀 제외", aim_wall="벽 판정",
  silent_on="사일런트 에임", silent_key="사일런트 키", silent_hc="명중률",
  trig_on="트리거봇", trig_delay="지연 (ms)", trig_fov="트리거 범위",
  esp_on="플레이어 ESP", esp_box="박스", esp_name="이름", esp_dist="거리",
  esp_hp="체력바", esp_trace="트레이서", esp_max="최대 거리",
  esp_col="ESP 색상", esp_team="팀 제외",
  theme_on="월드 테마", theme_pick="프리셋", theme_int="강도",
  aura_on="오라", aura_pick="종류", aura_size="크기",
  fly_on="비행", fly_key="비행 키", fly_speed="비행 속도",
  spd_on="속도", spd_val="이동 속도",
  jmp_on="점프력", jmp_val="강도",
  clip_on="벽 통과",
  skin_on="스킨 미리보기", skin_col="색조", skin_trail="트레일",
  lang="언어", save="설정 저장", load="설정 불러오기",
  reset="초기화", unload="종료",
  on="켜짐", off="꺼짐", loaded="v%s 로드됨", saved="설정을 저장했습니다",
  nofile="설정 파일이 없습니다", reset_done="초기화했습니다",
  bye="종료했습니다", bad_lang="알 수 없는 언어", menu="오른쪽 시프트 = 메뉴",
  build_err="빌드 실패: %d건 (LOG 누르기)", copied="로그를 복사했습니다",
},
zh = {
  title="water", sub="重载版", tab_combat="战斗", tab_visuals="视觉",
  tab_move="移动", tab_skin="皮肤", tab_cfg="设置",
  sec_aim="自瞄", sec_silent="静默", sec_trig="扳机", sec_esp="透视",
  sec_world="世界", sec_aura="光环", sec_fly="飞行", sec_speed="速度",
  sec_jump="跳跃", sec_coll="碰撞", sec_preview="预览",
  sec_lang="语言", sec_cfg="设置",
  aim_on="自瞄", aim_key="自瞄键", aim_smooth="平滑", aim_fov="范围",
  aim_part="瞄准部位", aim_team="忽略队友", aim_wall="墙体检测",
  silent_on="静默自瞄", silent_key="静默键", silent_hc="命中率",
  trig_on="扳机机器人", trig_delay="延迟 (ms)", trig_fov="触发范围",
  esp_on="玩家透视", esp_box="方框", esp_name="名称", esp_dist="距离",
  esp_hp="血条", esp_trace="追踪线", esp_max="最大距离",
  esp_col="透视颜色", esp_team="忽略队友",
  theme_on="世界主题", theme_pick="预设", theme_int="强度",
  aura_on="角色光环", aura_pick="类型", aura_size="大小",
  fly_on="飞行", fly_key="飞行键", fly_speed="飞行速度",
  spd_on="加速", spd_val="移动速度",
  jmp_on="跳跃力", jmp_val="力度",
  clip_on="穿墙",
  skin_on="皮肤预览", skin_col="色调", skin_trail="拖尾",
  lang="语言", save="保存配置", load="读取配置",
  reset="重置", unload="卸载",
  on="开", off="关", loaded="v%s 已载入", saved="配置已保存",
  nofile="没有找到配置文件", reset_done="已重置",
  bye="已卸载", bad_lang="未知语言", menu="右Shift = 菜单",
  build_err="构建失败 %d 项（按 LOG）", copied="日志已复制",
},
}

local LANG = "en"
local L = LOCALES.en

local function T(k, ...)
  local s = L[k] or LOCALES.en[k] or k
  if select("#", ...) > 0 then return (string.format(s, ...)) end
  return s
end

local function ek(name)
  return Enum.KeyCode[name] or Enum.KeyCode.E
end

--=============================================================
-- 2. STATE
--=============================================================
local S = {
  aim={on=false,key="E",smooth=0.18,fov=90,part="Head",team=true,wall=true},
  silent={on=false,key="Q",hc=80},
  trig={on=false,delay=45,fov=14},
  esp={on=false,box=true,name=true,dist=true,hp=true,trace=true,max=600,color=Color3.fromRGB(180,120,255),team=true},
  theme={on=false,preset="water",intensity=0.6},
  aura={on=false,preset="water",size=1},
  fly={on=false,key="F",speed=55},
  spd={on=false,val=28},
  jmp={on=false,val=60},
  clip={on=false},
  skin={on=false,color=Color3.fromRGB(140,90,255),trail=true},
  lang="en",
}

local LISTENING = false
local menuOpen  = true

--=============================================================
-- 3. HELPERS
--=============================================================
local CONNS, DRAWINGS = {}, {}

local function conn(sig, fn)
  local c = sig:Connect(fn)
  table.insert(CONNS, c)
  return c
end

local function mk(class, props, parent)
  local o = Instance.new(class)
  for k, v in pairs(props or {}) do o[k] = v end
  if parent then o.Parent = parent end
  return o
end

local function getParent()
  local ok, hui = pcall(function() return gethui() end)
  if ok and hui then return hui end
  return LP:WaitForChild("PlayerGui")
end

local function char() return LP.Character or LP.CharacterAdded:Wait() end
local function hum() local c = char(); return c:FindFirstChildOfClass("Humanoid") end
local function root() local c = char(); return c:FindFirstChild("HumanoidRootPart") end

--=============================================================
-- 4. GUI + ON-SCREEN LOG
--=============================================================
local GUI = mk("ScreenGui", {
  Name="WaterReloaded", ResetOnSpawn=false, IgnoreGuiInset=true,
  ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=500,
}, getParent())

local LOG_FRAME = mk("ScrollingFrame", {
  Size=UDim2.new(0, 320, 0, 150), Position=UDim2.new(0, 12, 1, -162),
  BackgroundColor3=Color3.fromRGB(10,10,14), BackgroundTransparency=0.2,
  BorderSizePixel=0, ScrollBarThickness=2, CanvasSize=UDim2.new(0,0,0,0),
  Visible=true, ZIndex=10,
}, GUI)
mk("UICorner", {CornerRadius=UDim.new(0,8)}, LOG_FRAME)
local LOG_COUNT = 0

local function LOG(msg)
  msg = tostring(msg)
  LOG_TEXT = LOG_TEXT .. msg .. "\n"
  pcall(warn, "[water] " .. msg)
  if not LOG_FRAME then return end
  LOG_COUNT = LOG_COUNT + 1
  mk("TextLabel", {
    Size=UDim2.new(1,-8,0,13), Position=UDim2.new(0,6,0,(LOG_COUNT-1)*13),
    BackgroundTransparency=1, Font=Enum.Font.Code, TextSize=11,
    TextColor3=Color3.fromRGB(170,220,170), TextXAlignment=Enum.TextXAlignment.Left,
    Text=msg, ZIndex=11,
  }, LOG_FRAME)
  LOG_FRAME.CanvasSize = UDim2.new(0,0,0, LOG_COUNT*13 + 8)
  task.defer(function()
    LOG_FRAME.CanvasPosition = Vector2.new(0, math.max(0, LOG_FRAME.AbsoluteCanvasSize.Y - LOG_FRAME.AbsoluteSize.Y))
  end)
end

local function notify(text, dur)
  local f = mk("Frame", {
    Size=UDim2.new(0, 300, 0, 40), Position=UDim2.new(1, 20, 0, 40),
    BackgroundColor3=Color3.fromRGB(18,18,24), BorderSizePixel=0, BackgroundTransparency=0.08, ZIndex=20,
  }, GUI)
  mk("UICorner", {CornerRadius=UDim.new(0,8)}, f)
  mk("Frame", {Size=UDim2.new(0,3,1,0), BackgroundColor3=Color3.fromRGB(150,100,255), BorderSizePixel=0}, f)
  mk("TextLabel", {
    Size=UDim2.new(1,-16,1,0), Position=UDim2.new(0,12,0,0), BackgroundTransparency=1,
    Font=Enum.Font.GothamMedium, TextSize=13, TextColor3=Color3.new(1,1,1),
    TextWrapped=true, TextXAlignment=Enum.TextXAlignment.Left, Text=text, ZIndex=21,
  }, f)
  Tween:Create(f, TweenInfo.new(0.28, Enum.EasingStyle.Quint), {Position=UDim2.new(1,-320,0,40)}):Play()
  task.delay(dur or 2.4, function()
    Tween:Create(f, TweenInfo.new(0.25), {Position=UDim2.new(1, 20, 0, 40)}):Play()
    task.wait(0.3); f:Destroy()
  end)
end

--=============================================================
-- 5. WINDOW
--=============================================================
local VS = Camera.ViewportSize
local WIN_W = math.clamp(math.floor(VS.X - 40), 300, 620)
local WIN_H = math.clamp(math.floor(VS.Y - 80), 240, 400)

local MAIN = mk("Frame", {
  Size=UDim2.new(0, WIN_W, 0, WIN_H),
  Position=UDim2.new(0.5, -WIN_W/2, 0.5, -WIN_H/2),
  BackgroundColor3=Color3.fromRGB(13,13,18), BorderSizePixel=0, ClipsDescendants=true,
  Visible=true, ZIndex=2,
}, GUI)
mk("UICorner", {CornerRadius=UDim.new(0,12)}, MAIN)
mk("UIStroke", {Color=Color3.fromRGB(150,100,255), Thickness=1, Transparency=0.55}, MAIN)
local SCALE = mk("UIScale", {Scale=1}, MAIN)

local function setMenu(v)
  menuOpen = v
  if v then
    MAIN.Visible = true
    SCALE.Scale = 0.92
    Tween:Create(SCALE, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale=1}):Play()
  else
    Tween:Create(SCALE, TweenInfo.new(0.12), {Scale=0.92}):Play()
    task.delay(0.13, function() if not menuOpen then MAIN.Visible = false end end)
  end
end

local BAR = mk("Frame", {Size=UDim2.new(1,0,0,42), BackgroundColor3=Color3.fromRGB(20,20,28), BorderSizePixel=0}, MAIN)
mk("UICorner", {CornerRadius=UDim.new(0,12)}, BAR)
local LOGO = mk("TextLabel", {
  Size=UDim2.new(0,200,1,0), Position=UDim2.new(0,18,0,0), BackgroundTransparency=1,
  Font=Enum.Font.GothamBlack, TextSize=18, TextColor3=Color3.fromRGB(200,170,255),
  TextXAlignment=Enum.TextXAlignment.Left, Text="water",
}, BAR)

local LOGBTN = mk("TextButton", {
  Size=UDim2.new(0,38,0,24), Position=UDim2.new(1,-186,0,9),
  BackgroundColor3=Color3.fromRGB(28,38,32), BorderSizePixel=0,
  Font=Enum.Font.GothamBold, TextSize=10, TextColor3=Color3.fromRGB(160,220,170), Text="LOG",
}, BAR)
mk("UICorner", {CornerRadius=UDim.new(0,6)}, LOGBTN)

local LANGSEL = mk("TextButton", {
  Size=UDim2.new(0,56,0,24), Position=UDim2.new(1,-142,0,9),
  BackgroundColor3=Color3.fromRGB(32,32,42), BorderSizePixel=0,
  Font=Enum.Font.GothamBold, TextSize=11, TextColor3=Color3.fromRGB(200,200,220), Text="EN",
}, BAR)
mk("UICorner", {CornerRadius=UDim.new(0,6)}, LANGSEL)

local CLOSE = mk("TextButton", {
  Size=UDim2.new(0,26,0,24), Position=UDim2.new(1,-32,0,9),
  BackgroundColor3=Color3.fromRGB(40,26,34), BorderSizePixel=0,
  Font=Enum.Font.GothamBold, TextSize=13, TextColor3=Color3.fromRGB(255,120,140), Text="X",
}, BAR)
mk("UICorner", {CornerRadius=UDim.new(0,6)}, CLOSE)

LOGBTN.MouseButton1Click:Connect(function()
  if setclipboard then
    pcall(setclipboard, "water v" .. VERSION .. "\n" .. LOG_TEXT)
    notify(T("copied"))
  else
    LOG("no clipboard support")
  end
end)

do
  local dragging, off
  BAR.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
      dragging = true; off = i.Position - MAIN.AbsolutePosition
    end
  end)
  UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
      MAIN.Position = UDim2.fromOffset(i.Position.X - off.X, i.Position.Y - off.Y)
    end
  end)
  UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
  end)
end

local SIDE_W = 108
local SIDE  = mk("Frame", {Size=UDim2.new(0,SIDE_W,1,-42), Position=UDim2.new(0,0,0,42), BackgroundColor3=Color3.fromRGB(16,16,22), BorderSizePixel=0}, MAIN)
local PAGES = mk("Frame", {Size=UDim2.new(1,-SIDE_W-8,1,-50), Position=UDim2.new(0,SIDE_W+6,0,46), BackgroundTransparency=1}, MAIN)
mk("UIListLayout", {Padding=UDim.new(0,3), SortOrder=Enum.SortOrder.LayoutOrder}, SIDE)

local TABS, ACTIVE
local P_COMBAT, P_VIS, P_MOVE, P_SKIN, P_CFG

local function makePage()
  local p = mk("ScrollingFrame", {
    Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, BorderSizePixel=0,
    ScrollBarThickness=3, ScrollBarImageColor3=Color3.fromRGB(120,90,200),
    CanvasSize=UDim2.new(0,0,0,0), Visible=false,
  }, PAGES)
  mk("UIListLayout", {Padding=UDim.new(0,5), SortOrder=Enum.SortOrder.LayoutOrder}, p)
  p.ChildAdded:Connect(function()
    task.defer(function()
      local h = p:FindFirstChildOfClass("UIListLayout")
      if h then p.CanvasSize = UDim2.new(0,0,0, h.AbsoluteContentSize.Y + 12) end
    end)
  end)
  return p
end

local function makeTab(tabKey)
  local page = makePage()
  local b = mk("TextButton", {
    Size=UDim2.new(1,0,0,30), BackgroundColor3=Color3.fromRGB(16,16,22), BorderSizePixel=0,
    Font=Enum.Font.GothamMedium, TextSize=11, TextColor3=Color3.fromRGB(130,130,150),
    TextXAlignment=Enum.TextXAlignment.Left, Text="  "..tabKey,
  }, SIDE)
  local entry = {btn=b, page=page, key=tabKey}
  entry.activate = function()
    for _, t in ipairs(TABS) do
      t.page.Visible = false
      t.btn.BackgroundColor3 = Color3.fromRGB(16,16,22)
      t.btn.TextColor3 = Color3.fromRGB(130,130,150)
    end
    page.Visible = true
    b.BackgroundColor3 = Color3.fromRGB(30,24,44)
    b.TextColor3 = Color3.fromRGB(200,170,255)
    ACTIVE = entry
  end
  b.MouseButton1Click:Connect(entry.activate)
  table.insert(TABS, entry)
  return page
end

--=============================================================
-- 6. WIDGETS (guarded)
--=============================================================
local order = 0
local function nextOrder() order = order + 1; return order end

local function guarded(name, fn)
  return function(...)
    local ok, err = pcall(fn, ...)
    if not ok then
      BUILD_ERRS = BUILD_ERRS + 1
      LOG("widget '"..name.."' failed: "..tostring(err))
    end
  end
end

local function row(page, height)
  local f = mk("Frame", {
    Size=UDim2.new(1,0,0,height or 34), BackgroundColor3=Color3.fromRGB(20,20,28),
    BorderSizePixel=0, LayoutOrder=nextOrder(),
  }, page)
  mk("UICorner", {CornerRadius=UDim.new(0,7)}, f)
  return f
end

local function label(parent, text, x, w, col, size)
  return mk("TextLabel", {
    Size=UDim2.new(0, w or 140, 1, 0), Position=UDim2.new(0, x or 10, 0, 0),
    BackgroundTransparency=1, Font=Enum.Font.GothamMedium, TextSize=size or 12,
    TextColor3=col or Color3.fromRGB(200,200,215),
    TextXAlignment=Enum.TextXAlignment.Left, Text=text, TextTruncate=Enum.TextTruncate.AtEnd,
  }, parent)
end

local toggle = guarded("toggle", function(page, key, get, set)
  local f = row(page, 32)
  label(f, T(key), 10, 150)
  local sw = mk("Frame", {Size=UDim2.new(0,34,0,18), Position=UDim2.new(1,-44,0,7), BackgroundColor3=Color3.fromRGB(40,40,52), BorderSizePixel=0}, f)
  mk("UICorner", {CornerRadius=UDim.new(0,9)}, sw)
  local knob = mk("Frame", {Size=UDim2.new(0,14,0,14), Position=UDim2.new(0,2,0,2), BackgroundColor3=Color3.fromRGB(180,180,200), BorderSizePixel=0}, sw)
  mk("UICorner", {CornerRadius=UDim.new(0,7)}, knob)
  local hit = mk("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""}, f)
  local function paint(v)
    Tween:Create(sw, TweenInfo.new(0.15), {BackgroundColor3 = v and Color3.fromRGB(130,85,230) or Color3.fromRGB(40,40,52)}):Play()
    Tween:Create(knob, TweenInfo.new(0.15), {
      Position = v and UDim2.new(0,18,0,2) or UDim2.new(0,2,0,2),
      BackgroundColor3 = v and Color3.new(1,1,1) or Color3.fromRGB(180,180,200),
    }):Play()
  end
  paint(get())
  hit.MouseButton1Click:Connect(function() set(not get()); paint(get()) end)
end)

local slider = guarded("slider", function(page, key, min, max, step, get, set, suffix)
  local f = row(page, 44)
  label(f, T(key), 10, 150)
  local val = mk("TextLabel", {Size=UDim2.new(0,64,0,14), Position=UDim2.new(1,-74,0,5), BackgroundTransparency=1, Font=Enum.Font.GothamBold, TextSize=11, TextColor3=Color3.fromRGB(180,150,255), TextXAlignment=Enum.TextXAlignment.Right, Text=tostring(get())..(suffix or "")}, f)
  local track = mk("Frame", {Size=UDim2.new(1,-20,0,6), Position=UDim2.new(0,10,0,30), BackgroundColor3=Color3.fromRGB(38,38,50), BorderSizePixel=0}, f)
  mk("UICorner", {CornerRadius=UDim.new(0,3)}, track)
  local fill = mk("Frame", {Size=UDim2.new((get()-min)/(max-min),0,1,0), BackgroundColor3=Color3.fromRGB(140,95,240), BorderSizePixel=0}, track)
  mk("UICorner", {CornerRadius=UDim.new(0,3)}, fill)
  local knob = mk("Frame", {Size=UDim2.new(0,12,0,12), AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new((get()-min)/(max-min),0,0.5,0), BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0}, track)
  mk("UICorner", {CornerRadius=UDim.new(0,6)}, knob)
  local function apply(v)
    v = math.clamp(v, min, max)
    v = math.floor(v / step + 0.5) * step
    set(v)
    local a = (v - min) / (max - min)
    fill.Size = UDim2.new(a, 0, 1, 0)
    knob.Position = UDim2.new(a, 0, 0.5, 0)
    val.Text = tostring(v)..(suffix or "")
  end
  local dragging = false
  local function fromX(x) apply(min + math.clamp((x - track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)*(max-min)) end
  track.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true; fromX(i.Position.X) end
  end)
  UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end
  end)
  UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
  end)
end)

local keybind = guarded("keybind", function(page, key, get, set)
  local f = row(page, 32)
  label(f, T(key), 10, 150)
  local b = mk("TextButton", {Size=UDim2.new(0,52,0,20), Position=UDim2.new(1,-62,0,6), BackgroundColor3=Color3.fromRGB(34,34,46), BorderSizePixel=0, Font=Enum.Font.GothamBold, TextSize=11, TextColor3=Color3.fromRGB(200,200,220), Text=tostring(get())}, f)
  mk("UICorner", {CornerRadius=UDim.new(0,5)}, b)
  b.MouseButton1Click:Connect(function() LISTENING = true; b.Text = "..." end)
  conn(UIS.InputBegan, function(i, gp)
    if LISTENING and not gp and i.UserInputType == Enum.UserInputType.Keyboard then
      LISTENING = false
      if i.KeyCode == Enum.KeyCode.Escape then b.Text = tostring(get()); return end
      set(i.KeyCode.Name); b.Text = i.KeyCode.Name
    end
  end)
end)

local dropdown = guarded("dropdown", function(page, key, options, get, set)
  local f = row(page, 32)
  label(f, T(key), 10, 150)
  local b = mk("TextButton", {Size=UDim2.new(0,84,0,20), Position=UDim2.new(1,-94,0,6), BackgroundColor3=Color3.fromRGB(34,34,46), BorderSizePixel=0, Font=Enum.Font.GothamMedium, TextSize=11, TextColor3=Color3.fromRGB(190,190,210), Text=tostring(get())}, f)
  mk("UICorner", {CornerRadius=UDim.new(0,5)}, b)
  local open = false
  local list = mk("Frame", {Size=UDim2.new(1,0,0,#options*22+6), Position=UDim2.new(0,0,1,4), BackgroundColor3=Color3.fromRGB(24,24,32), BorderSizePixel=0, Visible=false, ZIndex=5}, f)
  mk("UICorner", {CornerRadius=UDim.new(0,6)}, list)
  mk("UIListLayout", {Padding=UDim.new(0,2)}, list)
  for _, o in ipairs(options) do
    local ob = mk("TextButton", {Size=UDim2.new(1,0,0,20), BackgroundTransparency=1, Font=Enum.Font.GothamMedium, TextSize=11, TextColor3=Color3.fromRGB(190,190,210), Text=tostring(o), ZIndex=6}, list)
    ob.MouseButton1Click:Connect(function() set(o); b.Text = tostring(o); list.Visible = false; open = false end)
  end
  b.MouseButton1Click:Connect(function() open = not open; list.Visible = open end)
end)

local button = guarded("button", function(page, key, cb)
  local f = row(page, 32)
  local b = mk("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundColor3=Color3.fromRGB(34,28,46), BorderSizePixel=0, Font=Enum.Font.GothamBold, TextSize=12, TextColor3=Color3.fromRGB(205,175,255), Text=T(key)}, f)
  mk("UICorner", {CornerRadius=UDim.new(0,7)}, f)
  b.MouseButton1Click:Connect(cb)
end)

local section = guarded("section", function(page, text)
  mk("TextLabel", {Size=UDim2.new(1,0,0,20), BackgroundTransparency=1, Font=Enum.Font.GothamBold, TextSize=10, TextColor3=Color3.fromRGB(110,110,135), TextXAlignment=Enum.TextXAlignment.Left, Text=string.upper(text), LayoutOrder=nextOrder()}, page)
end)

--=============================================================
-- 7. FLOAT BUTTONS
--=============================================================
local function makeFloat(text, y, color)
  local b = mk("TextButton", {
    Size=UDim2.new(0,48,0,48), Position=UDim2.new(0,16,y),
    BackgroundColor3=color, BorderSizePixel=0, Font=Enum.Font.GothamBlack,
    TextSize=18, TextColor3=Color3.new(1,1,1), Text=text, ZIndex=30, Visible=true,
  }, GUI)
  mk("UICorner", {CornerRadius=UDim.new(0,24)}, b)
  mk("UIStroke", {Color=Color3.fromRGB(200,170,255), Thickness=1, Transparency=0.5}, b)
  local drag, off = false, nil
  b.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
      drag = true; off = i.Position - b.AbsolutePosition
    end
  end)
  UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
      local np = i.Position - off
      b.Position = UDim2.fromOffset(np.X, np.Y)
    end
  end)
  UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
  end)
  return b
end

local FLOAT = makeFloat("w", 120, Color3.fromRGB(52,34,84))
FLOAT.MouseButton1Click:Connect(function() setMenu(not menuOpen) end)

local AIM_BTN = makeFloat("AIM", 178, Color3.fromRGB(36,44,60))
AIM_BTN.TextSize = 12
AIM_BTN.Visible = false
AIM_BTN.MouseButton1Click:Connect(function()
  AIM_ACTIVE = not AIM_ACTIVE
  AIM_BTN.BackgroundColor3 = AIM_ACTIVE and Color3.fromRGB(130,85,230) or Color3.fromRGB(36,44,60)
end)

--=============================================================
-- 8. COMBAT
--=============================================================
local function getTarget(fovPx, teamcheck, wallcheck, part)
  local best, bestD = nil, fovPx
  local mouse = UIS:GetMouseLocation()
  for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LP then
      local c = plr.Character
      if c then
        local h = c:FindFirstChildOfClass("Humanoid")
        local r = c:FindFirstChild("HumanoidRootPart")
        if h and r and h.Health > 0 then
          local okTeam = true
          if teamcheck and plr.Team and LP.Team and plr.Team == LP.Team then okTeam = false end
          if okTeam then
            local p = c:FindFirstChild(part) or r
            local sp, on = Camera:WorldToViewportPoint(p.Position)
            if on then
              local d = (Vector2.new(sp.X, sp.Y) - mouse).Magnitude
              if d < bestD then
                local okWall = true
                if wallcheck then
                  local rp = RaycastParams.new()
                  rp.FilterType = Enum.RaycastFilterType.Exclude
                  rp.FilterDescendantsInstances = {LP.Character, Camera}
                  local hit = Workspace:Raycast(Camera.CFrame.Position, p.Position - Camera.CFrame.Position, rp)
                  if hit and not hit.Instance:IsDescendantOf(c) then okWall = false end
                end
                if okWall then best, bestD = p, d end
              end
            end
          end
        end
      end
    end
  end
  return best
end

local function aimAt(target, smooth)
  local goal = CFrame.lookAt(Camera.CFrame.Position, target.Position)
  Camera.CFrame = Camera.CFrame:Lerp(goal, math.clamp(1 - smooth, 0.02, 1))
end

do
  local ok = pcall(function()
    local old
    old = hookmetamethod(game, "__namecall", function(self, ...)
      local m = getnamecallmethod()
      if S.silent.on and m == "FireServer" and typeof(self) == "Instance" and self:IsA("RemoteEvent") then
        local t = getTarget(S.silent.hc / 100 * 160, true, true, S.aim.part)
        if t then
          local args = {...}
          for i = 1, #args do
            if typeof(args[i]) == "CFrame" then
              args[i] = CFrame.lookAt(args[i].Position, t.Position)
            elseif typeof(args[i]) == "Vector3" and args[i].Magnitude > 0.9 then
              args[i] = (t.Position - Camera.CFrame.Position).Unit
            end
          end
          return old(self, table.unpack(args))
        end
      end
      return old(self, ...)
    end)
  end)
  if not ok then LOG("silent aim hook unavailable") end
end

local trigTimer = 0
conn(RunService.RenderStepped, function(dt)
  if S.aim.on and (AIM_ACTIVE or UIS:IsKeyDown(ek(S.aim.key))) then
    local t = getTarget(S.aim.fov, S.aim.team, S.aim.wall, S.aim.part)
    if t then aimAt(t, S.aim.smooth) end
  end
  if S.trig.on then
    local t = getTarget(S.trig.fov * 12, true, true, S.aim.part)
    if t then
      trigTimer = trigTimer + dt
      if trigTimer * 1000 >= S.trig.delay then
        trigTimer = 0
        pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton1(Vector2.new()) end)
      end
    else
      trigTimer = 0
    end
  end
end)

--=============================================================
-- 9. ESP
--=============================================================
local espCache = {}

local function newDraw(type_, props)
  if not Drawing then return nil end
  local d = Drawing.new(type_)
  for k, v in pairs(props or {}) do pcall(function() d[k] = v end) end
  table.insert(DRAWINGS, d)
  return d
end

local function makeESP()
  return {
    box = newDraw("Square", {Thickness=1, Filled=false}),
    name = newDraw("Text", {Size=13, Center=true, Outline=true}),
    dist = newDraw("Text", {Size=11, Center=true, Outline=true}),
    hp = newDraw("Square", {Thickness=1, Filled=true}),
    trace = newDraw("Line", {Thickness=1}),
  }
end

conn(RunService.RenderStepped, function()
  if not Drawing then return end
  for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LP then
      local c = plr.Character
      local r = c and c:FindFirstChild("HumanoidRootPart")
      local h = c and c:FindFirstChildOfClass("Humanoid")
      local okTeam = not (S.esp.team and plr.Team and LP.Team and plr.Team == LP.Team)
      local cache = espCache[plr]
      if r and h and h.Health > 0 and S.esp.on and okTeam then
        if not cache then cache = makeESP(); espCache[plr] = cache end
        local sp, on = Camera:WorldToViewportPoint(r.Position)
        local dist = (Camera.CFrame.Position - r.Position).Magnitude
        if on and dist <= S.esp.max then
          local height = math.abs((Camera:WorldToViewportPoint(r.Position - Vector3.new(0,3,0))).Y - (Camera:WorldToViewportPoint(r.Position + Vector3.new(0,3,0))).Y)
          local width = height * 0.55
          if cache.box then
            cache.box.Visible = S.esp.box
            cache.box.Size = Vector2.new(width, height)
            cache.box.Position = Vector2.new(sp.X - width/2, sp.Y - height/2)
            cache.box.Color = S.esp.color
          end
          if cache.name then
            cache.name.Visible = S.esp.name
            cache.name.Text = plr.Name
            cache.name.Position = Vector2.new(sp.X, sp.Y - height/2 - 16)
            cache.name.Color = S.esp.color
          end
          if cache.dist then
            cache.dist.Visible = S.esp.dist
            cache.dist.Text = string.format("%dm", math.floor(dist))
            cache.dist.Position = Vector2.new(sp.X, sp.Y + height/2 + 3)
            cache.dist.Color = Color3.new(1,1,1)
          end
          if cache.hp then
            cache.hp.Visible = S.esp.hp
            local frac = h.Health / h.MaxHealth
            cache.hp.Size = Vector2.new(3, height * frac)
            cache.hp.Position = Vector2.new(sp.X - width/2 - 6, sp.Y + height/2 - height*frac)
            cache.hp.Color = Color3.fromRGB(90,230,120):Lerp(Color3.fromRGB(240,70,70), 1 - frac)
          end
          if cache.trace then
            cache.trace.Visible = S.esp.trace
            cache.trace.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
            cache.trace.To = Vector2.new(sp.X, sp.Y + height/2)
            cache.trace.Color = S.esp.color
          end
        else
          for _, d in pairs(cache) do if d then d.Visible = false end end
        end
      elseif cache then
        for _, d in pairs(cache) do if d then d.Visible = false end end
      end
    end
  end
end)

--=============================================================
-- 10. MOVEMENT
--=============================================================
local flyBV, flyBG
local function setFly(on)
  local h = hum(); local r = root()
  if not h or not r then return end
  if on then
    flyBV = mk("BodyVelocity", {P=8000, MaxForce=Vector3.new(1,1,1)*40000, Velocity=Vector3.zero}, r)
    flyBG = mk("BodyGyro", {P=2000, D=100, MaxTorque=Vector3.new(1,1,1)*40000, CFrame=Camera.CFrame}, r)
    h.PlatformStand = true
  else
    if flyBV then flyBV:Destroy() end
    if flyBG then flyBG:Destroy() end
    flyBV, flyBG = nil, nil
    if h then h.PlatformStand = false end
  end
end

conn(RunService.Heartbeat, function()
  if S.fly.on and flyBV and flyBG then
    local dir = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
    flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * S.fly.speed or Vector3.zero
    flyBG.CFrame = Camera.CFrame
  end
  if S.spd.on then local h = hum(); if h then h.WalkSpeed = S.spd.val end end
  if S.jmp.on then local h = hum(); if h then h.JumpPower = S.jmp.val; h.UseJumpPower = true end end
  if S.clip.on then
    local c = LP.Character
    if c then
      for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
      end
    end
  end
end)

--=============================================================
-- 11. THEMES / AURA / SKIN
--=============================================================
local THEMES = {
  water   = {amb=Color3.fromRGB(90,60,150), fog=Color3.fromRGB(20,15,35), cc=Color3.fromRGB(180,140,255)},
  Inferno = {amb=Color3.fromRGB(150,60,40),  fog=Color3.fromRGB(45,15,10), cc=Color3.fromRGB(255,140,90)},
  Frost   = {amb=Color3.fromRGB(90,140,180), fog=Color3.fromRGB(20,35,50), cc=Color3.fromRGB(150,220,255)},
  Sakura  = {amb=Color3.fromRGB(170,110,150),fog=Color3.fromRGB(45,25,40), cc=Color3.fromRGB(255,180,220)},
  Nebula  = {amb=Color3.fromRGB(60,40,120),  fog=Color3.fromRGB(15,10,30), cc=Color3.fromRGB(120,90,255)},
}

local ATMO, CCOR
local function applyTheme()
  if not S.theme.on then
    if ATMO then ATMO:Destroy(); ATMO = nil end
    if CCOR then CCOR:Destroy(); CCOR = nil end
    Lighting.Ambient = Color3.fromRGB(70,70,70)
    return
  end
  local th = THEMES[S.theme.preset] or THEMES.water
  local k = S.theme.intensity
  if not ATMO then ATMO = mk("Atmosphere", {}, Lighting) end
  ATMO.Density = 0.35 * k
  ATMO.Haze = 2 * k
  ATMO.Glare = 0.4 * k
  ATMO.Color = th.fog
  ATMO.Decay = th.cc
  if not CCOR then CCOR = mk("ColorCorrectionEffect", {}, Lighting) end
  CCOR.TintColor = Color3.new(1,1,1):Lerp(th.cc, k * 0.55)
  CCOR.Saturation = 0.15 * k
  Lighting.Ambient = th.amb
end

local AURA_TEX = {
  water="rbxassetid://243660364", Inferno="rbxassetid://241724552",
  Frost="rbxassetid://243098098", Sakura="rbxassetid://243660364",
}
local auraEmitter
local function applyAura()
  local r = root()
  if auraEmitter then auraEmitter:Destroy(); auraEmitter = nil end
  if not S.aura.on or not r then return end
  local att = r:FindFirstChild("WaterAura") or mk("Attachment", {Name="WaterAura"}, r)
  auraEmitter = mk("ParticleEmitter", {
    Texture = AURA_TEX[S.aura.preset] or AURA_TEX.water,
    Rate = 30 * S.aura.size,
    Lifetime = NumberRange.new(0.7, 1.4),
    Speed = NumberRange.new(1, 3),
    Size = NumberSequence.new(0.6 * S.aura.size),
    Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)}),
    Color = ColorSequence.new(THEMES[S.aura.preset] and THEMES[S.aura.preset].cc or Color3.fromRGB(180,140,255)),
    LightEmission = 1, LightInfluence = 0,
  }, att)
end

local skinHighlight, skinTrail
local function applySkin()
  local c = LP.Character
  if skinHighlight then skinHighlight:Destroy(); skinHighlight = nil end
  if skinTrail then skinTrail:Destroy(); skinTrail = nil end
  if not S.skin.on or not c then return end
  local r = c:FindFirstChild("HumanoidRootPart")
  if not r then return end
  skinHighlight = mk("Highlight", {FillColor=S.skin.color, FillTransparency=0.65, OutlineColor=S.skin.color, OutlineTransparency=0.2, Parent=c})
  if S.skin.trail then
    skinTrail = mk("Trail", {
      Attachment0 = mk("Attachment", {Position=Vector3.new(0,1,0)}, r),
      Attachment1 = mk("Attachment", {Position=Vector3.new(0,-1,0)}, r),
      Color = ColorSequence.new(S.skin.color), Lifetime = 0.4, MinLength = 0,
    }, r)
  end
end

--=============================================================
-- 12. BUILD
--=============================================================
function buildAll()
  section(P_COMBAT, T("sec_aim"))
  toggle(P_COMBAT, "aim_on", function() return S.aim.on end, function(v)
    S.aim.on = v
    AIM_BTN.Visible = v
    if not v then AIM_ACTIVE = false; AIM_BTN.BackgroundColor3 = Color3.fromRGB(36,44,60) end
  end)
  keybind(P_COMBAT, "aim_key", function() return S.aim.key end, function(v) S.aim.key = v end)
  slider(P_COMBAT, "aim_smooth", 0.02, 0.6, 0.01, function() return S.aim.smooth end, function(v) S.aim.smooth = v end)
  slider(P_COMBAT, "aim_fov", 10, 400, 5, function() return S.aim.fov end, function(v) S.aim.fov = v end)
  dropdown(P_COMBAT, "aim_part", {"Head","HumanoidRootPart","UpperTorso"}, function() return S.aim.part end, function(v) S.aim.part = v end)
  toggle(P_COMBAT, "aim_team", function() return S.aim.team end, function(v) S.aim.team = v end)
  toggle(P_COMBAT, "aim_wall", function() return S.aim.wall end, function(v) S.aim.wall = v end)

  section(P_COMBAT, T("sec_silent"))
  toggle(P_COMBAT, "silent_on", function() return S.silent.on end, function(v) S.silent.on = v end)
  keybind(P_COMBAT, "silent_key", function() return S.silent.key end, function(v) S.silent.key = v end)
  slider(P_COMBAT, "silent_hc", 10, 100, 5, function() return S.silent.hc end, function(v) S.silent.hc = v end, "%")

  section(P_COMBAT, T("sec_trig"))
  toggle(P_COMBAT, "trig_on", function() return S.trig.on end, function(v) S.trig.on = v end)
  slider(P_COMBAT, "trig_delay", 0, 300, 5, function() return S.trig.delay end, function(v) S.trig.delay = v end, "ms")
  slider(P_COMBAT, "trig_fov", 2, 60, 1, function() return S.trig.fov end, function(v) S.trig.fov = v end)

  section(P_VIS, T("sec_esp"))
  toggle(P_VIS, "esp_on", function() return S.esp.on end, function(v) S.esp.on = v end)
  toggle(P_VIS, "esp_box", function() return S.esp.box end, function(v) S.esp.box = v end)
  toggle(P_VIS, "esp_name", function() return S.esp.name end, function(v) S.esp.name = v end)
  toggle(P_VIS, "esp_dist", function() return S.esp.dist end, function(v) S.esp.dist = v end)
  toggle(P_VIS, "esp_hp", function() return S.esp.hp end, function(v) S.esp.hp = v end)
  toggle(P_VIS, "esp_trace", function() return S.esp.trace end, function(v) S.esp.trace = v end)
  toggle(P_VIS, "esp_team", function() return S.esp.team end, function(v) S.esp.team = v end)
  slider(P_VIS, "esp_max", 50, 2000, 50, function() return S.esp.max end, function(v) S.esp.max = v end, "m")

  section(P_VIS, T("sec_world"))
  toggle(P_VIS, "theme_on", function() return S.theme.on end, function(v) S.theme.on = v; applyTheme() end)
  dropdown(P_VIS, "theme_pick", {"water","Inferno","Frost","Sakura","Nebula"}, function() return S.theme.preset end, function(v) S.theme.preset = v; applyTheme() end)
  slider(P_VIS, "theme_int", 0.1, 1, 0.05, function() return S.theme.intensity end, function(v) S.theme.intensity = v; applyTheme() end)

  section(P_VIS, T("sec_aura"))
  toggle(P_VIS, "aura_on", function() return S.aura.on end, function(v) S.aura.on = v; applyAura() end)
  dropdown(P_VIS, "aura_pick", {"water","Inferno","Frost","Sakura"}, function() return S.aura.preset end, function(v) S.aura.preset = v; applyAura() end)
  slider(P_VIS, "aura_size", 0.3, 3, 0.1, function() return S.aura.size end, function(v) S.aura.size = v; applyAura() end)

  section(P_MOVE, T("sec_fly"))
  toggle(P_MOVE, "fly_on", function() return S.fly.on end, function(v) S.fly.on = v; setFly(v) end)
  keybind(P_MOVE, "fly_key", function() return S.fly.key end, function(v) S.fly.key = v end)
  slider(P_MOVE, "fly_speed", 10, 200, 5, function() return S.fly.speed end, function(v) S.fly.speed = v end)

  section(P_MOVE, T("sec_speed"))
  toggle(P_MOVE, "spd_on", function() return S.spd.on end, function(v) S.spd.on = v end)
  slider(P_MOVE, "spd_val", 16, 200, 1, function() return S.spd.val end, function(v) S.spd.val = v end)

  section(P_MOVE, T("sec_jump"))
  toggle(P_MOVE, "jmp_on", function() return S.jmp.on end, function(v) S.jmp.on = v end)
  slider(P_MOVE, "jmp_val", 50, 250, 5, function() return S.jmp.val end, function(v) S.jmp.val = v end)

  section(P_MOVE, T("sec_coll"))
  toggle(P_MOVE, "clip_on", function() return S.clip.on end, function(v) S.clip.on = v end)

  section(P_SKIN, T("sec_preview"))
  toggle(P_SKIN, "skin_on", function() return S.skin.on end, function(v) S.skin.on = v; applySkin() end)
  toggle(P_SKIN, "skin_trail", function() return S.skin.trail end, function(v) S.skin.trail = v; applySkin() end)

  section(P_CFG, T("sec_lang"))
  for _, pair in ipairs({{"en","English"},{"ja","日本語"},{"ko","한국어"},{"zh","中文"}}) do
    local f = row(P_CFG, 30)
    local b = mk("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Font=Enum.Font.GothamMedium, TextSize=12, TextColor3=Color3.fromRGB(200,200,215), TextXAlignment=Enum.TextXAlignment.Left, Text="   "..pair[2]}, f)
    b.MouseButton1Click:Connect(function() setLang(pair[1]) end)
  end

  section(P_CFG, T("sec_cfg"))
  button(P_CFG, "save", function() saveConfig(); notify(T("saved")) end)
  button(P_CFG, "load", function() if loadConfig() then notify(T("saved")) else notify(T("nofile")) end end)
  button(P_CFG, "reset", function() resetConfig(); notify(T("reset_done")) end)
  button(P_CFG, "unload", function() unload() end)
end

function rebuild()
  local idx = 1
  for i, t in ipairs(TABS) do if t == ACTIVE then idx = i end end
  for _, t in ipairs(TABS) do t.btn:Destroy(); t.page:Destroy() end
  TABS = {}; ACTIVE = nil
  P_COMBAT = makeTab(T("tab_combat"))
  P_VIS    = makeTab(T("tab_visuals"))
  P_MOVE   = makeTab(T("tab_move"))
  P_SKIN   = makeTab(T("tab_skin"))
  P_CFG    = makeTab(T("tab_cfg"))
  buildAll()
  if TABS[idx] then TABS[idx].activate() end
  LOGO.Text = T("title")
end

--=============================================================
-- 13. CONFIG
--=============================================================
function saveConfig()
  if not writefile then return end
  pcall(writefile, CFG_FILE, Http:JSONEncode({
    lang=S.lang, aim=S.aim, silent=S.silent, trig=S.trig, esp=S.esp,
    theme=S.theme, aura=S.aura, fly=S.fly, spd=S.spd, jmp=S.jmp,
    clip=S.clip, skin=S.skin,
  }))
end

function loadConfig()
  if not (isfile and isfile(CFG_FILE)) then return false end
  local ok, data = pcall(function() return Http:JSONDecode(readfile(CFG_FILE)) end)
  if not ok or type(data) ~= "table" then return false end
  for k, v in pairs(data) do
    if S[k] ~= nil and type(v) == type(S[k]) then
      if type(v) == "table" then for kk, vv in pairs(v) do S[k][kk] = vv end
      else S[k] = v end
    end
  end
  if data.lang and LOCALES[data.lang] then LANG = data.lang; L = LOCALES[LANG]; S.lang = LANG end
  applyTheme(); applyAura(); applySkin(); setFly(S.fly.on)
  rebuild()
  LANGSEL.Text = string.upper(LANG)
  return true
end

function resetConfig()
  S.aim.on=false; S.silent.on=false; S.trig.on=false; S.esp.on=false
  S.theme.on=false; S.aura.on=false; S.fly.on=false; S.spd.on=false
  S.jmp.on=false; S.clip.on=false; S.skin.on=false
  AIM_ACTIVE = false; AIM_BTN.Visible = false
  setFly(false); applyTheme(); applyAura(); applySkin()
  rebuild()
end

--=============================================================
-- 14. LANGUAGE
--=============================================================
function setLang(code)
  if not LOCALES[code] then notify(T("bad_lang")); return end
  LANG = code; L = LOCALES[code]; S.lang = code
  LANGSEL.Text = string.upper(code)
  rebuild()
end

--=============================================================
-- 15. UNLOAD
--=============================================================
function unload()
  for _, c in ipairs(CONNS) do pcall(function() c:Disconnect() end) end
  for _, d in ipairs(DRAWINGS) do pcall(function() d:Remove() end) end
  setFly(false)
  if ATMO then ATMO:Destroy() end
  if CCOR then CCOR:Destroy() end
  if auraEmitter then auraEmitter:Destroy() end
  if skinHighlight then skinHighlight:Destroy() end
  if skinTrail then skinTrail:Destroy() end
  GUI:Destroy()
end

--=============================================================
-- 16. INIT
--=============================================================
local ok, err = pcall(function()
  LOG("init v" .. VERSION .. " touch=" .. tostring(UIS.TouchEnabled) .. " kb=" .. tostring(UIS.KeyboardEnabled))
  LOG("viewport " .. VS.X .. "x" .. VS.Y .. " win " .. WIN_W .. "x" .. WIN_H)
  LOG("drawing=" .. tostring(Drawing ~= nil) .. " hook=" .. tostring(hookmetamethod ~= nil) .. " writefile=" .. tostring(writefile ~= nil))

  conn(UIS.InputBegan, function(i, gp)
    if gp then return end
    if i.KeyCode == MENU_KEY and not LISTENING then
      setMenu(not menuOpen)
    end
  end)

  LANGSEL.MouseButton1Click:Connect(function()
    local cycle = {en="ja", ja="ko", ko="zh", zh="en"}
    setLang(cycle[LANG] or "en")
  end)
  CLOSE.MouseButton1Click:Connect(unload)

  conn(LP.CharacterAdded, function()
    task.wait(0.5)
    if S.fly.on then setFly(true) end
    applyAura(); applySkin()
  end)

  P_COMBAT = makeTab(T("tab_combat"))
  P_VIS    = makeTab(T("tab_visuals"))
  P_MOVE   = makeTab(T("tab_move"))
  P_SKIN   = makeTab(T("tab_skin"))
  P_CFG    = makeTab(T("tab_cfg"))
  LOG("tabs=" .. tostring(#TABS))

  buildAll()
  LOG("build done, errs=" .. tostring(BUILD_ERRS))

  if TABS[1] then TABS[1].activate() end

  pcall(loadConfig)
  applyTheme(); applyAura(); applySkin()

  if BUILD_ERRS > 0 then
    notify(T("build_err", BUILD_ERRS), 10)
  else
    notify(T("loaded", VERSION), 3)
  end
  notify(T("menu"), 4)
  LOG("ready")
end)

if not ok then
  LOG("INIT FAILED: " .. tostring(err))
  notify("INIT FAILED", 12)
end
