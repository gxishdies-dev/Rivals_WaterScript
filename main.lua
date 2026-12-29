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

local VERSION   = "1.3.0"
local MENU_KEY  = Enum.KeyCode.RightShift

local CFG_DIR  = "WaterReloaded"
local CFG_FILE = CFG_DIR .. "/config.json"
pcall(makefolder, CFG_DIR)

local BUILD_ERRS = 0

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
  build_err="Build errors: %d (see console)",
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
  build_err="ビルド失敗: %d件 (コンソール参照)",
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
  build_err="빌드 실패: %d건
