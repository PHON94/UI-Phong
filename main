-- Thu nhỏ giao diện: sửa vài hằng số kích thước của PhongUI ngay lúc tải (tab 36→30, hàng toggle 38→32,
-- nút 36→30, ô chọn 40→34, slider 58→52; thanh bên rộng 25% và chữ tab cỡ 12 để tên tab hiện đủ). Mẫu nào không khớp (thư viện đã đổi) thì bỏ qua,
-- hỏng hẳn thì tải bản gốc, nên không làm hub không chạy được.
local Library = (function()
    local URL = "https://raw.githubusercontent.com/PHON94/UI-Phong/refs/heads/main/PhongUI%20(1).lua"
    local raw = game:HttpGet(URL)
    local COMPACT = {
        { [==[BackgroundTransparency = tabStagingEnabled and 1 or 0.2,
            Size = UDim2.new(1, 0, 0, 36),]==], [==[BackgroundTransparency = tabStagingEnabled and 1 or 0.2,
            Size = UDim2.new(1, 0, 0, 30),]==], false },
        { [==[local tabText = textLabel(tabButton, tabName, 12,]==], [==[local tabText = textLabel(tabButton, tabName, 12,]==], false },
        { [==[math.floor(width * 0.215), 72, 148)]==], [==[math.floor(width * 0.26), 72, 200)]==], true },
        { [==[math.clamp(tonumber(options.Width) or 600, 280, 600)]==], [==[math.clamp(tonumber(options.Width) or 600, 280, 760)]==], false },
        { [==[math.clamp(tonumber(options.Height) or 390, 260, 390)]==], [==[math.clamp(tonumber(options.Height) or 390, 260, 480)]==], false },
        { [==[local value = control.Default == true
                local row = make("Frame", {
                    BackgroundColor3 = theme.Surface2,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 38),]==], [==[local value = control.Default == true
                local row = make("Frame", {
                    BackgroundColor3 = theme.Surface2,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 32),]==], false },
        { [==[tostring(control.Name or "Button"), 36)]==], [==[tostring(control.Name or "Button"), 30)]==], false },
        { [==[local compactHeight = 40]==], [==[local compactHeight = 34]==], true },
        { [==[Size = UDim2.new(1, 0, 0, 58),]==], [==[Size = UDim2.new(1, 0, 0, 52),]==], false },
        { [==[Position = UDim2.fromOffset(11, 37),]==], [==[Position = UDim2.fromOffset(11, 33),]==], false },
        { [==[math.clamp(tonumber(control.Height) or 48, 36, 68)]==], [==[math.clamp(tonumber(control.Height) or 40, 28, 68)]==], false },
        { [==[math.clamp(tonumber(control.ButtonHeight) or 36, 26, rowHeight - 8)]==], [==[math.clamp(tonumber(control.ButtonHeight) or 28, 20, rowHeight - 8)]==], false },
        { [==[math.clamp(tonumber(control.ButtonWidth) or 122, 88, 180)]==], [==[math.clamp(tonumber(control.ButtonWidth) or 100, 70, 180)]==], false },
        { [==[math.max(88, math.floor(availableWidth * 0.34))]==], [==[math.max(70, math.floor(availableWidth * 0.34))]==], false },
    }
    local src = raw
    for _, p in ipairs(COMPACT) do
        local from, to = string.find(src, p[1], 1, true)
        if from then
            src = string.sub(src, 1, from - 1) .. p[2] .. string.sub(src, to + 1)
            while p[3] do
                local nf, nt = string.find(src, p[1], from + #p[2], true)
                if not nf then break end
                src = string.sub(src, 1, nf - 1) .. p[2] .. string.sub(src, nt + 1)
                from = nf
            end
        end
    end
    local fn = loadstring(src)
    local ok, lib = false, nil
    if fn then ok, lib = pcall(fn) end
    if ok and type(lib) == "table" then return lib end
    return loadstring(raw)()
end)()

local Window = Library:CreateWindow({
    Title             = "PhongdzHub",
    Theme             = "Aurora",
    Width             = 660,
    Height            = 440,
    LiquidGlass       = true,
    AuroraAnimation   = true,
    GlassIntensity    = 0.8,
    GlassTransparency = 0.12,
})

-- =====================================================
-- PHONGSAVE — lưu cài đặt cho toàn bộ hub
--   Bọc Window:CreateTab → Tab:CreateSection → Section:CreateToggle / CreateSlider / CreateSelectionBox /
--   CreateMultiSelectionBox / CreateSkillSelector. Mọi điều khiển của mọi tab tự được lưu, không cần sửa từng tab.
--   * File: PhongdzHub/Config_<UserId>.json (cần executor có writefile / readfile / isfile).
--   * Khoá lưu = "Tên tab/Tên section/Tên điều khiển"; trùng tên trong cùng section thì thêm #2, #3 theo thứ tự tạo.
--     Đổi tên điều khiển hoặc đổi thứ tự trùng tên thì giá trị cũ của điều khiển đó bị bỏ qua.
--   * Khôi phục chạy một lần sau khi hub dựng xong (PhongSave.Restore, gọi ở cuối file):
--       slider / hộp chọn / chọn nhiều / Select Skills trước, công tắc sau (nếu "Load Saved Toggles on Start" bật).
--       Công tắc dùng :Set(true) nên callback chạy y như bấm tay, kể cả bật vòng farm.
--   * Trong lúc khôi phục và 4 giây sau đó, thay đổi không ghi vào file. Nhờ vậy công tắc bị Gate tự tắt
--     (ví dụ lưu ở Sea 3, vào lại ở Sea 2) vẫn giữ nguyên giá trị đã lưu.
--   * Ghi file trễ 1 giây sau thay đổi cuối để không ghi liên tục khi kéo slider.
-- =====================================================
PhongSave = {}
do
    local HttpService = game:GetService("HttpService")
    local FOLDER = "PhongdzHub"
    local FILE = FOLDER .. "/Config_" .. tostring(game:GetService("Players").LocalPlayer.UserId) .. ".json"
    local AUTO_KEY = "Setting/Config/Load Saved Toggles on Start"

    local canFile = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    local cfg = {}
    if canFile then
        pcall(function()
            if isfile(FILE) then
                local data = HttpService:JSONDecode(readfile(FILE))
                if type(data) == "table" then cfg = data end
            end
        end)
    end

    local counters = {}
    local settingsQueue, toggleQueue = {}, {}
    local restoring = false
    local saveToken = 0

    local function Flush()
        if not canFile then return end
        pcall(function()
            if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(FOLDER) then
                makefolder(FOLDER)
            end
            writefile(FILE, HttpService:JSONEncode(cfg))
        end)
    end

    local function Record(key, value)
        if restoring then return end
        cfg[key] = value
        saveToken = saveToken + 1
        local token = saveToken
        task.delay(1, function()
            if token == saveToken then Flush() end
        end)
    end

    local function UniqueKey(prefix, name)
        local base = prefix .. "/" .. tostring(name)
        counters[base] = (counters[base] or 0) + 1
        return counters[base] == 1 and base or (base .. "#" .. counters[base])
    end

    local function CopyList(list)
        local out = {}
        if type(list) == "table" then
            for _, v in ipairs(list) do table.insert(out, v) end
        end
        return out
    end

    local function Wrap(sec, prefix)
        local origToggle = sec.CreateToggle
        if origToggle then
            sec.CreateToggle = function(self, control)
                control = control or {}
                local key = UniqueKey(prefix, control.Name or "Toggle")
                local userCb = control.Callback
                control.Callback = function(v)
                    Record(key, v == true)
                    if userCb then return userCb(v) end
                end
                local api = origToggle(self, control)
                local saved = cfg[key]
                if type(saved) == "boolean" and saved ~= (control.Default == true) then
                    table.insert(toggleQueue, { key = key, run = function() api:Set(saved) end })
                end
                return api
            end
        end

        local origSlider = sec.CreateSlider
        if origSlider then
            sec.CreateSlider = function(self, control)
                control = control or {}
                local key = UniqueKey(prefix, control.Name or "Slider")
                local userCb = control.Callback
                control.Callback = function(v)
                    Record(key, v)
                    if userCb then return userCb(v) end
                end
                local api = origSlider(self, control)
                local saved = cfg[key]
                if type(saved) == "number" and saved ~= control.Default then
                    table.insert(settingsQueue, function() api:Set(saved) end)
                end
                return api
            end
        end

        local origSelect = sec.CreateSelectionBox
        if origSelect then
            sec.CreateSelectionBox = function(self, control)
                control = control or {}
                local key = UniqueKey(prefix, control.Name or "Select")
                local userCb = control.Callback
                control.Callback = function(o, ...)
                    Record(key, o == nil and "" or o)
                    if userCb then return userCb(o, ...) end
                end
                local api = origSelect(self, control)
                local saved = cfg[key]
                if type(saved) == "string" and saved ~= "" and saved ~= control.Default then
                    table.insert(settingsQueue, function() api:Set(saved, true) end)
                end
                return api
            end
        end

        local origMulti = sec.CreateMultiSelectionBox
        if origMulti then
            sec.CreateMultiSelectionBox = function(self, control)
                control = control or {}
                local key = UniqueKey(prefix, control.Name or "Multi")
                local userCb = control.Callback
                control.Callback = function(list, ...)
                    Record(key, CopyList(list))
                    if userCb then return userCb(list, ...) end
                end
                local api = origMulti(self, control)
                local saved = cfg[key]
                if type(saved) == "table" and #saved > 0 then
                    table.insert(settingsQueue, function() api:Set(CopyList(saved), true) end)
                end
                return api
            end
        end

        -- Select Skills: giá trị đã lưu thay cho Defaults ngay lúc tạo (hub dò trạng thái của hộp này, không cần callback)
        local origSkill = sec.CreateSkillSelector
        if origSkill then
            sec.CreateSkillSelector = function(self, control)
                control = control or {}
                local key = UniqueKey(prefix, control.Name or "Skills")
                local userCb = control.Callback
                control.Callback = function(a, b, c, d)
                    if type(d) == "table" then Record(key, d) elseif type(a) == "table" then Record(key, a) end
                    if userCb then return userCb(a, b, c, d) end
                end
                local saved = cfg[key]
                if type(saved) == "table" then
                    local defaults = type(control.Defaults) == "table" and control.Defaults or {}
                    for group, skills in pairs(saved) do
                        if type(skills) == "table" then
                            defaults[group] = defaults[group] or {}
                            for skill, on in pairs(skills) do
                                if type(on) == "boolean" then defaults[group][skill] = on end
                            end
                        end
                    end
                    control.Defaults = defaults
                end
                return origSkill(self, control)
            end
        end
    end

    -- Bọc ở cấp Window: mọi tab tạo sau dòng này đều đi qua lớp bọc
    local origCreateTab = Window.CreateTab
    Window.CreateTab = function(self, tabName)
        local tab = origCreateTab(self, tabName)
        local origSection = tab.CreateSection
        tab.CreateSection = function(selfTab, sectionName)
            local sec = origSection(selfTab, sectionName)
            Wrap(sec, tostring(tabName) .. "/" .. tostring(sectionName))
            return sec
        end
        return tab
    end

    function PhongSave.CanSave() return canFile end
    function PhongSave.File() return FILE end
    function PhongSave.AutoKey() return AUTO_KEY end
    function PhongSave.AutoRestore()
        local v = cfg[AUTO_KEY]
        return v == nil and true or v == true
    end

    function PhongSave.Restore()
        restoring = true
        for _, run in ipairs(settingsQueue) do
            pcall(run)
            task.wait(0.03)
        end
        settingsQueue = {}
        local restored = 0
        if PhongSave.AutoRestore() then
            for _, item in ipairs(toggleQueue) do
                if Window.Destroyed then break end
                if pcall(item.run) then restored = restored + 1 end
                task.wait(0.15)
            end
        end
        toggleQueue = {}
        task.delay(4, function() restoring = false end)
        return restored
    end

    -- Giá trị tự do (ô nhập chữ không đi qua lớp bọc), hiện chưa có chức năng nào dùng
    function PhongSave.GetValue(key, default)
        local v = cfg[key]
        if v == nil then return default end
        return v
    end
    function PhongSave.SetValue(key, value) Record(key, value) end

    function PhongSave.Reset()
        cfg = {}
        saveToken = saveToken + 1
        if canFile then
            pcall(function()
                if type(delfile) == "function" and isfile(FILE) then delfile(FILE) else writefile(FILE, "{}") end
            end)
        end
    end
end


-- SERVICES
local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")
local VirtualUser       = game:GetService("VirtualUser")

local lp = Players.LocalPlayer
local CommF = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")

-- TABS: Bones tab removed
-- Thứ tự tab trên thanh bên (trên xuống dưới) = thứ tự tạo
local ShopTab        = Window:CreateTab("Shop")
local StatusTab      = Window:CreateTab("Status")
local LocalPlayerTab = Window:CreateTab("Local Player")
local SettingFarmTab = Window:CreateTab("Setting Farm")
local SkillTab       = Window:CreateTab("Hold and Select Skill")
local FarmingTab     = Window:CreateTab("Farming")
StackFarmTab = Window:CreateTab("Stack Farm") -- biến global: hub sát giới hạn 200 biến local
FarmOtherTab = Window:CreateTab("Farming Other") -- biến global: hub sát giới hạn 200 biến local, đứng dưới tab Farming
FruitRaidTab = Window:CreateTab("Fruits and Raid,Dunge") -- biến global, đứng sau Stack Farm như banana
local SeaEventTab     = Window:CreateTab("Sea Event")
LeviathanTab = Window:CreateTab("Leviathan") -- biến global: hub sát giới hạn 200 biến local, đứng ngay dưới Sea Event
local V4Tab          = Window:CreateTab("V4")
VolcanoTab = Window:CreateTab("Volcano Event") -- biến global: hub sát giới hạn 200 biến local, đứng dưới tab V4
GetItemsTab = Window:CreateTab("Get and Upgrade Items") -- biến global: hub sát giới hạn 200 biến local


-- SHARED UTILS
local activeTween

local function ToTarget(cf, useInstant)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end

    if useInstant then
        hrp.CFrame = cf
        return
    end

    local distance = (hrp.Position - cf.Position).Magnitude
    local duration = math.clamp(distance / 250, 0.12, 1.5)
    activeTween = TweenService:Create(
        hrp,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { CFrame = cf }
    )
    activeTween:Play()
end

local function FindNearestMob(nameList)
    local held = PhongHeldBringTarget and PhongHeldBringTarget(nameList)
    if held then return held end
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return nil end

    local closest, closestDist = nil, math.huge

    for _, mob in ipairs(enemies:GetChildren()) do
        if mob:IsA("Model") and table.find(nameList, mob.Name) then
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local mobRoot = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart

            if hum and mobRoot and hum.Health > 0 then
                local dist = (mobRoot.Position - hrp.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closest = mob
                end
            end
        end
    end

    return closest
end

-- Trạng thái quest, port từ bnn (line 7002-7010):
--   DontQuest()        = require(ReplicatedStorage.GuideModule).Data.QuestData ~= nil
--   GetNameDoubleQuest = khoá đầu tiên của Data.QuestData.Task (tên mob của quest đang chạy)
-- Không dùng Quest.Visible làm căn cứ chính vì GUI cập nhật chậm hơn dữ liệu quest.
local GuideModule = nil
pcall(function()
    GuideModule = require(game:GetService("ReplicatedStorage"):WaitForChild("GuideModule", 10))
end)

-- Chữ trong khung quest đang theo dõi, bỏ thẻ rich text và khoảng trắng.
-- nil = không có khung; "" = có khung nhưng không có chữ (không có quest).
-- Đây là GetQuestText() của logic gốc (Level_Farm_extract line 1666).
local function TrackedQuestText()
    local ok, text = pcall(function()
        local tracked = lp.PlayerGui:FindFirstChild("TrackedQuestFrame")
        if not tracked then return nil end
        local t = ""
        for _, d in ipairs(tracked:GetDescendants()) do
            if d:IsA("TextLabel") then t = t .. " " .. d.Text end
        end
        return (t:gsub("<[^>]+>", ""):gsub("%s+", ""))
    end)
    if ok then return text end
    return nil
end

-- TIẾN ĐỘ QUEST — logic của đoạn code theo dõi quest do chủ hub gửi (chạy ổn ngoài hub):
--   * quét MỌI TextLabel trong PlayerGui, không phụ thuộc tên khung (TrackedQuestFrame không phải lúc nào cũng có)
--   * chỉ nhận nhãn đang HIỆN THẬT (mọi GuiObject cha Visible, ScreenGui cha Enabled)
--   * chỉ nhận nhãn có chữ "defeat" (hoặc "ánh bại") kèm "a/b", ví dụ "Defeat 8 Bandits (3/8)" → 3, 8
--   * nhớ nhãn đã thấy (cache) cho nhẹ; nhãn mất hoặc bị ẩn thì quét lại từ đầu
-- QuestWatch.ever = đã từng thấy nhãn tiến độ: từ đó trở đi "không thấy nhãn" nghĩa là bảng quest đã đóng / hết quest
-- (đúng như watcher gốc báo "Bảng quest đã đóng"), không còn dựa vào dữ liệu GuideModule dễ bị "dính".
local QuestWatch = { label = nil, ever = false, cur = nil, need = nil }

local function QuestLabelShown(obj)
    local gui = lp:FindFirstChild("PlayerGui")
    while obj and obj ~= gui do
        if obj:IsA("GuiObject") and not obj.Visible then return false end
        if obj:IsA("ScreenGui") and not obj.Enabled then return false end
        obj = obj.Parent
    end
    return true
end

local function QuestLabelParse(label)
    local text = (label.Text or ""):gsub("<[^>]+>", "")
    if not (text:lower():find("defeat", 1, true) or text:find("ánh bại", 1, true)) then return nil end
    local a, b = text:match("(%d+)%s*/%s*(%d+)")
    if a then return tonumber(a), tonumber(b) end
    return nil
end

local function TrackedQuestProgress()
    local ok, cur, need = pcall(function()
        local gui = lp:FindFirstChild("PlayerGui")
        if not gui then return nil end
        local cached = QuestWatch.label
        if cached and cached:IsDescendantOf(gui) and QuestLabelShown(cached) then
            local a, b = QuestLabelParse(cached)
            if a then return a, b end
        end
        QuestWatch.label = nil
        for _, obj in ipairs(gui:GetDescendants()) do
            if obj:IsA("TextLabel") and QuestLabelShown(obj) then
                local a, b = QuestLabelParse(obj)
                if a then
                    QuestWatch.label = obj
                    return a, b
                end
            end
        end
        return nil
    end)
    if ok and cur then
        QuestWatch.ever = true
        QuestWatch.cur, QuestWatch.need = cur, need
        return cur, need
    end
    QuestWatch.cur, QuestWatch.need = nil, nil
    return nil
end

-- Ảnh chụp trạng thái quest, cache 0.25s để vòng farm gọi mỗi frame vẫn nhẹ. Ba tín hiệu lấy từ hai file:
--   G = GuideModule.Data.QuestData còn (DontQuest của bnn và của file Level Farm; hết quest = QuestData mất)
--   T = khung TrackedQuestFrame có chữ (GetQuestText trong TakeQuestLevel của file Level Farm)
--   U = Main.Quest.Visible (bnn bản cũ)
-- Quyết định "đang có quest":
--   1) đọc được tiến độ "a/b" bằng QuestWatch (quét PlayerGui) → còn quest khi a < b (đủ số lượng là xong)
--   1b) từng thấy nhãn tiến độ mà giờ không còn → hết quest
--   2) có GuideModule hoặc khung theo dõi       → còn quest nếu G hoặc T còn báo
--   3) không đọc được gì                        → dùng GUI cũ U
-- Lưu ý: hai file không có cách độc lập nào để biết chắc quest xong, nên vòng Farm Level còn có lớp
-- đếm mob đã hạ (xem questState.kills) để phát hiện tín hiệu bị "dính".
local questSnap, questSnapAt = nil, 0
local function QuestSnapshot()
    if questSnap and tick() - questSnapAt < 0.25 then return questSnap end

    local g, u = false, false
    if GuideModule then
        local ok, active = pcall(function()
            local data = GuideModule.Data
            local qd = data and data.QuestData
            return qd ~= nil and (type(qd.Task) ~= "table" or next(qd.Task) ~= nil)
        end)
        g = ok and active == true
    end
    pcall(function()
        local main = lp.PlayerGui:FindFirstChild("Main")
        local questGui = main and main:FindFirstChild("Quest")
        u = (questGui and questGui.Visible) == true
    end)

    local text = TrackedQuestText()
    local hasFrame = text ~= nil
    local t = hasFrame and text ~= ""
    local cur, need = TrackedQuestProgress()

    local has
    if cur and need then
        has = cur < need
    elseif QuestWatch.ever then
        has = false -- từng thấy nhãn tiến độ, giờ không còn = bảng quest đã đóng (như watcher gốc)
    elseif hasFrame or GuideModule then
        has = g or t
    else
        has = u
    end

    questSnap = { g = g, t = t, u = u, frame = hasFrame, cur = cur, need = need, has = has }
    questSnapAt = tick()
    return questSnap
end

local function HasQuest()
    return QuestSnapshot().has
end

-- Ví dụ "[G1 T1 U0 3/8]": cho biết từng tín hiệu và tiến độ đọc được (để chẩn đoán)
local function QuestSignalText()
    local s = QuestSnapshot()
    local prog = (s.cur and s.need) and (" " .. s.cur .. "/" .. s.need) or ""
    return string.format("[G%d T%d U%d%s]", s.g and 1 or 0, s.t and 1 or 0, s.u and 1 or 0, prog)
end

-- Tên mob của quest đang chạy, nil nếu không có quest
local function ActiveQuestMob()
    if not GuideModule then return nil end
    local ok, name = pcall(function()
        local qd = GuideModule.Data and GuideModule.Data.QuestData
        return qd and qd.Task and next(qd.Task)
    end)
    return ok and name or nil
end

-- Module định nghĩa quest của game (bnn sharedState11): Quests[tênQuest][id] = { LevelReq, Task = {mob = số lượng} }
local QuestsModule = nil
pcall(function()
    QuestsModule = require(game:GetService("ReplicatedStorage"):WaitForChild("Quests", 10))
end)

-- Quest không dùng cho Level Farm (bnn sharedState17, extract line 35)
local QUEST_IGNORED = { "BartiloQuest", "Trainees", "MarineQuest", "CitizenQuest" }

local function BoneCount()
    local ok, count = pcall(function()
        local items = CommF:InvokeServer("getInventory")
        if type(items) ~= "table" then return 0 end

        for _, item in ipairs(items) do
            if item.Name == "Bones" then
                return tonumber(item.Count) or 0
            end
        end
        return 0
    end)
    return ok and count or 0
end

local function DetectBone()
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "DinoBone" then
            return obj
        end
    end
    return nil
end

local function IsRaidTimerVisible()
    local ok, result = pcall(function()
        local main = lp.PlayerGui:FindFirstChild("Main")
        local topHUD = main and main:FindFirstChild("TopHUDList")
        if not topHUD then return false end

        local prehistoric = topHUD:FindFirstChild("PrehistoricRaidTimer")
        local raid = topHUD:FindFirstChild("RaidTimer")

        return (prehistoric and prehistoric.Visible == true)
            or (raid and raid.Visible == true)
    end)
    return ok and result == true
end

local function AcceptHauntedQuest()
    local ok = pcall(function()
        CommF:InvokeServer("StartQuest", "HauntedQuest2", 2)
    end)
    return ok
end

-- Weapon selection follows Banana Cat's ToolTip-based NameWeapon logic.
local SelectedWeapon

-- Trạng thái Mastery Farm. active = đang dùng vũ khí mastery ở nhịp này; ClickM1 thấy cờ này thì
-- không equip lại vũ khí farm (nếu không hai bên sẽ giành tay nhau mỗi frame).
local MasteryState = { enabled = false, method = "Blox Fruit", health = 40, active = false }

local function NameWeapon(toolTip)
    local backpack = lp:FindFirstChildOfClass("Backpack")
    local char = lp.Character

    for _, container in ipairs({ backpack, char }) do
        if container then
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and tool.ToolTip == toolTip then
                    return tool
                end
            end
        end
    end

    return nil
end

local function EquipSelectedWeapon()
    local category = (SelectedWeapon and SelectedWeapon:Get()) or "Melee"
    local tool = NameWeapon(category)
    if not tool then return nil end

    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and tool.Parent ~= char then
        pcall(function()
            hum:EquipTool(tool)
        end)
    end

    return tool
end

local function AttackTarget(target)
    if not target or not target.Parent then return end

    local hum = target:FindFirstChildOfClass("Humanoid")
    local targetRoot = target:FindFirstChild("HumanoidRootPart")
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if not hum or hum.Health <= 0 or not targetRoot or not hrp then return end
    if (hrp.Position - targetRoot.Position).Magnitude > 75 then return end

    local tool = EquipSelectedWeapon()
    if not tool then return end

    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        task.wait(0.05)
        VirtualUser:Button1Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    end)

    pcall(function() tool:Activate() end)
end

-- =====================================================
-- BNN: sizepart — tắt CanCollide mob khi trong 50 studs
-- port từ bnn line 6288
-- =====================================================
-- =====================================================
-- BNN: PathClickM1 — cache RemoteFunction của tool (bnn line 6114-6129)
-- Dùng để gọi attack remote trực tiếp thay vì VirtualUser
-- =====================================================
local PathClickM1 = {}

local function RegisterToolRemote(char)
    char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            task.wait(0.5)
            local rf = child:FindFirstChild("RemoteFunction")
            if rf then
                PathClickM1[child.Name] = rf
            end
        end
    end)
end

if lp.Character then RegisterToolRemote(lp.Character) end
lp.CharacterAdded:Connect(RegisterToolRemote)

-- =====================================================
-- BNN: sizepart — tắt CanCollide mob khi trong 50 studs
-- port thẳng từ bnn line 6288-6301
-- =====================================================
local function SizePart(mob)
    if not mob or not mob.Parent then return end
    local mobHrp = mob:FindFirstChild("HumanoidRootPart")
    if not mobHrp then return end

    local char = lp.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if (hrp.Position - mobHrp.Position).Magnitude <= 50 then
        for _, part in next, mob:GetDescendants() do
            if (part:IsA("Part") or part:IsA("MeshPart")) and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end

-- =====================================================
-- BNN: FlyOnHead + Stability — giữ nhân vật ổn định trên đầu mob
-- port từ bnn line 8220-8224 + toTarget stability:
--   AssemblyLinearVelocity  = zero  → không bị văng
--   AssemblyAngularVelocity = zero  → không bị xoay
--   noclip = true           → xuyên mob
-- Melee/Sword: CFrame.new(7, 20, 0)
-- Blox Fruit:  CFrame.new(-7, 20, 0)
-- =====================================================
local function FlyOnHead(mob)
    local mobHrp = mob and mob:FindFirstChild("HumanoidRootPart")
    if not mobHrp then return end

    local char = lp.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local targetCF = mobHrp.CFrame * CFrame.new(0, 20, 0)

    -- Snap CFrame (bnn toTarget noclip pattern line 5537-5538)
    getgenv().noclip = true
    hrp.CFrame = targetCF

    -- Zero velocity để không bị văng/rớt (bnn line 5538-5539)
    pcall(function()
        hrp.AssemblyLinearVelocity  = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
end

-- =====================================================
-- BNN: ClickM1 — attack remote + AOE hitbox
-- port từ bnn line 6138-6148
-- Range check 70 studs (bnn line 6136)
-- Stun guard (bnn line 6034)
-- Weapon: Melee/Sword → attackMelee via RemoteFunction
--         Blox Fruit  → UseFruitM1 via LeftClickRemote
-- =====================================================


-- =====================================================
-- BNN ATTACK REMOTES — port từ bnn line 5899-5904
-- E = RE/RegisterAttack  → gửi animation length lên server
-- l = RE/RegisterHit     → gửi damage hit list lên server
-- =====================================================
local Net     = nil
local CommE   = nil -- RE/RegisterAttack
local CommHit = nil -- RE/RegisterHit (l trong bnn)

pcall(function()
    Net     = require(ReplicatedStorage.Modules.Net)
    CommE   = ReplicatedStorage.Modules.Net:WaitForChild("RE/RegisterAttack")
    CommHit = Net:RemoteEvent("RegisterHit", true)
end)

-- =====================================================
-- TẤN CÔNG — port từ Attack_extract.lua (file attack mới). Số dòng = dòng trong file gốc.
--   getBladeHits (20500-20646)        AttackAOE (20648-21033)
--   attackMelee (21046-21093)         AttackFunction (21097-21115)
--   AttackFunctionnhungSuper (21117)  UseFruitM1 / handler7 (21154-22703)
-- Bỏ qua: ShootM1 (súng) và phần tính giá trị Validator2, Kill Aura DragonStorm,
--   nhánh riêng Kitsune / Gas (cần mục tiêu thứ hai).
-- Khác bnn: không gồm người chơi (includeChars luôn tắt) → chỉ đánh quái trong Workspace.Enemies.
-- =====================================================
local CombatUtil = nil
pcall(function()
    CombatUtil = require(ReplicatedStorage.Modules.CombatUtil)
end)

-- Settings["Attack No Animation "]: bật = RegisterAttack(0) + RegisterHit, không chạy animation
local AttackNoAnimation = true

-- Bộ phận được tính là trúng đòn (bảng data2 trong file gốc)
local BODY_PARTS = {
    RightUpperArm = true, RightLowerArm = true, RightHand = true,
    RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
    LeftUpperArm  = true, LeftLowerArm  = true, LeftHand  = true,
    LeftUpperLeg  = true, LeftLowerLeg  = true, LeftFoot  = true,
    UpperTorso = true, LowerTorso = true, Head = true,
}

-- getBladeHits (20500-20646): với mỗi mob, nếu hrp (hoặc điểm thấp hơn khi mob to) cách gốc
-- < 10 + range + Size.X/2 thì lấy các BasePart con trực tiếp trong range + Size.X/2
local function GetBladeHits(char, originParts, range)
    local hits    = {}
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return hits end
    local origin = originParts[1].Position

    for _, model in ipairs(enemies:GetChildren()) do
        if model ~= char and model:IsDescendantOf(workspace) then
            local mHrp = model:FindFirstChild("HumanoidRootPart")
            if mHrp then
                local points = { mHrp.Position }
                if mHrp.Size.Y > 5 then
                    table.insert(points, (mHrp.CFrame * CFrame.new(0, -mHrp.Size.Y * 1.5 + 3, 0)).Position)
                end

                local near = false
                for _, p in ipairs(points) do
                    if (p - origin).Magnitude < 10 + range + mHrp.Size.X / 2 then
                        near = true
                        break
                    end
                end

                if near then
                    for _, child in ipairs(model:GetChildren()) do
                        if child:IsA("BasePart")
                            and (child.Position - origin).Magnitude <= range + mHrp.Size.X / 2 then
                            table.insert(hits, child)
                        end
                    end
                end
            end
        end
    end
    return hits
end

local function GetRigOfHitPart(part)
    if CombatUtil then
        local ok, rig = pcall(function() return CombatUtil:GetRigOfHitPart(part) end)
        if ok and rig then return rig end
    end
    local m = part.Parent
    while m and not m:FindFirstChildOfClass("Humanoid") do m = m.Parent end
    return m
end

local function IsVulnerable(rig)
    if CombatUtil then
        local ok, v = pcall(function() return CombatUtil:IsVulnerable(rig) end)
        if ok then return v and true or false end
    end
    local h = rig:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0
end

-- AttackAOE (20648-21033): trả về { {rig, part}, ... } hoặc nil nếu không có ai
local function AttackAOE(range)
    local char = lp.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local results, seen = {}, {}
    local mySummoner = char:FindFirstChild("Summoner")

    for _, part in ipairs(GetBladeHits(char, { hrp }, range or 80)) do
        local rig = GetRigOfHitPart(part)
        if rig and not seen[rig] and BODY_PARTS[part.Name] and IsVulnerable(rig) then
            local summoner  = rig:FindFirstChild("Summoner")
            local isMine    = summoner ~= nil and summoner.Value == lp          -- summon của mình
            local isMyOwner = mySummoner ~= nil and mySummoner.Value ~= nil
                and rig == mySummoner.Value.Character                           -- chủ của mình (nếu mình là summon)
            if rig ~= char and not isMine and not isMyOwner then
                table.insert(results, { rig, part })
                seen[rig] = true
            end
        end
    end
    return #results > 0 and results or nil
end

-- Gửi một lượt đánh không animation: RegisterAttack(0) + RegisterHit(partĐầu, phầnCònLại)
local function FireHits(hits)
    if not hits or not CommE or not CommHit then return false end
    return pcall(function()
        CommE:FireServer(0)
        CommHit:FireServer(table.remove(hits, 1)[2], hits)
    end)
end

-- attackMelee (21046-21093): đánh có animation moveset của vũ khí
local meleeCombo = 0
local function AttackMelee(range)
    local char = lp.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool or not CombatUtil or not CommE or not CommHit then return false end

    local hits = AttackAOE(range)
    if not hits then return false end

    local hum = char:FindFirstChildOfClass("Humanoid")
    return pcall(function()
        local animCache = CombatUtil:GetMovesetAnimCache(hum)
        if not animCache then return end
        local weaponName = CombatUtil:GetWeaponName(tool)
        local weaponData = CombatUtil:GetWeaponData(weaponName)
        if not CombatUtil:CanAttack(char, weaponData.WeaponType) then return end

        meleeCombo = meleeCombo + 1
        if #weaponData.Moveset.Basic < meleeCombo then meleeCombo = 1 end

        local anim  = animCache[CombatUtil:GetPureWeaponName(weaponName) .. "-basic" .. meleeCombo]
        local speed = anim:GetAttribute("SpeedMult") or 1
        CommE:FireServer(anim.Length / speed)
        CommHit:FireServer(table.remove(hits, 1)[2], hits)
        anim:Play(0.1, 1, speed)
    end)
end

-- AttackFunction (21097-21115)
local function AttackFunction(range)
    local char = lp.Character
    if not char then return end
    local stun = char:FindFirstChild("Stun")
    if stun and stun.Value ~= 0 then return end

    if CommE and CommHit then
        if AttackNoAnimation then
            FireHits(AttackAOE(range))
        else
            AttackMelee(range)
        end
        return
    end

    -- Remote chưa load được: click chuột giả lập (không chắc gây sát thương)
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        task.wait(0.05)
        VirtualUser:Button1Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    end)
end

-- AttackFunctionnhungSuper / handler6 (21117-21153): AOE không animation, mặc định 80 studs
local function AttackFunctionSuper(range)
    local char = lp.Character
    if not char then return end
    local stun = char:FindFirstChild("Stun")
    if stun and stun.Value ~= 0 then return end
    FireHits(AttackAOE(range or 80))
end

-- Trái ác quỷ đang cầm trên tay (bnn: NameWeapon("Blox Fruit") rồi char:FindFirstChild)
local function GetHeldFruit()
    local char = lp.Character
    if not char then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == "Blox Fruit" then return t end
    end
    return nil
end

-- sharedState6.value (21139-21148): chặn gọi lại nếu cách lần trước < 0.12s
local fruitThrottleAt = 0
local function FruitThrottle()
    local now = os.clock()
    if fruitThrottleAt > 0 and now - fruitThrottleAt < 0.12 then return false end
    fruitThrottleAt = now
    return true
end

-- UseFruitM1 / handler7 (21154-22703), nhánh chung (không có mục tiêu thứ hai).
-- Trả về true nếu đã xử lý (đánh hoặc bị throttle), false thì người gọi đánh bằng AttackFunction.
local function UseFruitM1(target)
    local char    = lp.Character
    local primary = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
    if not primary or not target then return false end
    local tHrp  = target:FindFirstChild("HumanoidRootPart")
    local tPart = target.PrimaryPart or tHrp
    if not tPart then return false end

    local tool = GetHeldFruit()
    if not tool then return false end

    local position  = tPart.Position
    local direction = (position - primary.Position).Unit
    local lcr = tool:FindFirstChild("LeftClickRemote")
    local rf  = tool:FindFirstChild("RemoteFunction")
    local re  = tool:FindFirstChild("RemoteEvent")

    -- Trái không có LeftClickRemote nhưng có RemoteFunction: bấm "TAP"
    if not lcr and rf then
        pcall(function()
            if re then re:FireServer(position) end
            rf:InvokeServer("TAP")
        end)
        return true
    end
    if not lcr then return false end

    if tool.Name == "Mammoth-Mammoth" then
        if FruitThrottle() then pcall(function() lcr:FireServer(position) end) end
        return true
    end

    -- Leopard / Mammoth / Dough đánh qua RegisterAttack(0.4) + RegisterHit
    if string.find(tool.Name, "Leopard") or string.find(tool.Name, "Mammoth") or string.find(tool.Name, "Dough") then
        local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
        local regAtk = net and net:FindFirstChild("RE/RegisterAttack")
        local regHit = net and net:FindFirstChild("RE/RegisterHit")
        if regAtk and regHit and tHrp then
            pcall(function()
                regAtk:FireServer(0.4)
                regHit:FireServer(tHrp, { { target, tHrp } })
            end)
        end
        return true
    end

    -- Các trái còn lại: LeftClickRemote:FireServer(hướng, 1), cách nhau >= 0.12s
    if FruitThrottle() then
        return pcall(function() lcr:FireServer(direction, 1) end)
    end
    return true
end

-- ClickM1 (bnn line 6138): chọn đường đánh theo vũ khí đang chọn
--   Blox Fruit → UseFruitM1, không xử lý được thì rơi xuống AttackFunction
--   còn lại     → AttackFunction(30)   (wide = true thì 80)
local function ClickM1(mob, wide)
    if not mob or not mob.Parent then return end

    local hum    = mob:FindFirstChildOfClass("Humanoid")
    local mobHrp = mob:FindFirstChild("HumanoidRootPart")
    local char   = lp.Character
    local hrp    = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or hum.Health <= 0 or not mobHrp or not hrp then return end

    -- cách mục tiêu < 70 studs (bnn line 6130-6136)
    if (hrp.Position - mobHrp.Position).Magnitude >= 70 then return end

    if not MasteryState.active then EquipSelectedWeapon() end

    local category = (SelectedWeapon and SelectedWeapon:Get()) or "Melee"
    if category == "Blox Fruit" and UseFruitM1(mob) then return end

    AttackFunction(wide and 80 or 30)
end

-- BONE MOB LIST: Vxeze tbl8
local BONE_MOBS = {
    "Reborn Skeleton",
    "Demonic Soul",
    "Living Zombie",
    "Posessed Mummy",
}

-- STATE
local farmRunning = false
local farmThread = nil
-- =====================================================
-- TAB: STATUS — port từ Status_Server_extract.lua
--   Phần 1  Status: Timer, Server Timer, Next Spawn, Elite, Tyrant, Cake Prince, Leviathan,
--           Mirage, Prehistoric, Frozen Dimension, Ancient One, Moon
--   Phần 2  Server: JobId, Spam Join, Join JobId, Copy JobId
--   Phần 3  Hop: GetServerList, HopToRandomServer, HopServer, HopLessAll
-- Bỏ qua: Special Hop (dữ liệu từ máy chủ ngoài), whitelist, mã hóa JobId "BananaCat-...",
--   nhánh Draco, và các hành động tự kích hoạt (tự bật Cake Prince, cờ GoCollectChest).
-- Khác bản gốc: các lệnh gọi remote (Cake Prince, Leviathan, Ancient One) cache 3 giây thay vì gọi
--   mỗi 0.25s; Hop Server / Hop Server Less People là công tắc có thể tắt (bản gốc là nút chạy mãi).
-- =====================================================
do
    local HttpService     = game:GetService("HttpService")
    local TeleportService = game:GetService("TeleportService")
    local Lighting        = game:GetService("Lighting")

    -- ---------- Sea (PlaceId theo bnn line 272-279 + file Status) ----------
    local SEA_IDS = {
        [1] = { 2753915549, 85211729168715 },
        [2] = { 4442272183, 79091703265657 },
        [3] = { 7449423635, 100117331123089 },
    }
    local SEA_NAMES = { [1] = "Sea 1 (Old World)", [2] = "Sea 2 (New World)", [3] = "Sea 3 (Third Sea)" }

    local function GetSeaIndex()
        for sea, ids in pairs(SEA_IDS) do
            if table.find(ids, game.PlaceId) then return sea end
        end
        return nil
    end
    local function IsSea3() return GetSeaIndex() == 3 end

    local function HMS(seconds)
        seconds = math.max(0, math.floor(seconds))
        return string.format("%dh %dm %ds", math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), seconds % 60)
    end

    -- ---------- Hàm kiểm tra trạng thái (Phần 4 của file gốc) ----------
    local function IsMobAlive(m)
        if not m or not m.Parent or not m:FindFirstChild("HumanoidRootPart") then return false end
        local hum = m:FindFirstChildWhichIsA("Humanoid")
        return hum ~= nil and hum.Health > 0
    end

    local ELITE_NAMES = { "Deandre", "Urban", "Diablo" }
    local function DetectEliteHunter()
        for _, v in ipairs(ReplicatedStorage:GetChildren()) do
            if v:IsA("Model") and table.find(ELITE_NAMES, v.Name) and IsMobAlive(v) then return v end
        end
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, v in ipairs(enemies:GetChildren()) do
                if v:IsA("Model") and table.find(ELITE_NAMES, v.Name) and IsMobAlive(v) then return v end
            end
        end
        return nil
    end

    -- Location có TimeIn nhỏ nhất (dùng làm mốc thời gian của server)
    local function GetOldestLocation()
        local origin    = workspace:FindFirstChild("_WorldOrigin")
        local locations = origin and origin:FindFirstChild("Locations")
        if not locations then return nil end
        local oldest, best = nil, math.huge
        for _, loc in ipairs(locations:GetChildren()) do
            local t = loc:GetAttribute("TimeIn")
            if t and t < best then best, oldest = t, loc end
        end
        return oldest
    end

    -- Trăng: Sea 2 dùng FantasySky, Sea 1 và Sea 3 dùng Sky
    local function MoonTextureId()
        local sea = GetSeaIndex()
        local skyName = (sea == 2) and "FantasySky" or ((sea == 1 or sea == 3) and "Sky" or nil)
        local sky = skyName and Lighting:FindFirstChild(skyName)
        return sky and sky.MoonTextureId or nil
    end

    local function CheckMoon()
        local id = MoonTextureId()
        if id == "http://www.roblox.com/asset/?id=9709149431" then return "Full Moon" end
        if id == "http://www.roblox.com/asset/?id=9709149052" then return "Next Night" end
        return "Bad Moon"
    end

    -- function8 của file gốc: giờ trong game + còn bao lâu tới/ hết trăng tròn
    local function MoonDetail()
        local phase = CheckMoon()
        local t     = Lighting.ClockTime
        local hour  = tostring(math.floor(t))
        if phase == "Full Moon" then
            if t <= 5 then return hour .. " ( Will End Moon In " .. math.floor(5 - t) .. " Minutes )" end
            if t > 5 and t < 12 then return hour .. " ( Fake Moon )" end
            if t > 12 and t < 18 then return hour .. " ( Will Full Moon In " .. math.floor(18 - t) .. " Minutes )" end
            if t > 18 and t <= 24 then return hour .. " ( Will End Moon In " .. math.floor(30 - t) .. " Minutes )" end
        elseif phase == "Next Night" then
            if t < 12 then return hour .. " ( Will Full Moon In " .. math.floor(18 - t) .. " Minutes )" end
            if t > 12 then return hour .. " ( Will Full Moon In " .. math.floor(30 - t) .. " Minutes )" end
        end
        return hour
    end

    -- Ancient One (Race V4): chỉ hỏi server khi nhân vật đang có RaceTransformed
    local ancientText, ancientAt = nil, 0
    local function CheckAncientOneStatus()
        if ancientText and tick() - ancientAt < 3 then return ancientText end
        local text = "You have yet to achieve greatness"
        local char = lp.Character
        if char and char:FindFirstChild("RaceTransformed") then
            local ok, r, v, v2 = pcall(function()
                return CommF:InvokeServer("UpgradeRace", "Check")
            end)
            v, v2 = tonumber(v) or 0, tonumber(v2) or 0
            if not ok then
                text = "..."
            elseif r == 0 then
                text = "Ready For Trial"
            elseif r == 8 then
                text = "Remaining " .. (10 - v) .. " training sessions."
            elseif r == 6 then
                text = "Upgrades completed: " .. (v - 2) .. "/3, Need Trains More"
            elseif r == 5 then
                text = "You Are Done Your Race."
            elseif r == 1 or r == 3 then
                text = "Required Train More"
            elseif r == 2 or r == 4 or r == 7 then
                text = "Can Buy Gear With " .. v2 .. " Fragments"
            end
        end
        ancientText, ancientAt = text, tick()
        return text
    end

    -- Leviathan (chỉ Sea 3)
    local levText, levAt = "...", 0
    local function StatusCheckLeviathan()
        if not IsSea3() then return "..." end
        if tick() - levAt < 3 then return levText end
        levAt = tick()
        local ok, r = pcall(function() return CommF:InvokeServer("InfoLeviathan", "1") end)
        if not ok then levText = "..."
        elseif r == -1 then levText = "I DONT KNOW"
        elseif r == 5 then levText = "You can find leviathan now"
        else levText = "Buy Find leviathan" end
        return levText
    end

    -- Tyrant Eyes (chỉ Sea 3): đếm Eye1..Eye4 của TikiOutpost có Transparency == 1
    local function CountTyrantEyes()
        if not IsSea3() then return 0 end
        local map     = workspace:FindFirstChild("Map")
        local outpost = map and map:FindFirstChild("TikiOutpost")
        local island  = outpost and outpost:FindFirstChild("IslandModel")
        if not island then return 0 end
        local n = 0
        for i = 1, 4 do
            local eye = island:FindFirstChild("Eye" .. i, true)
            if eye then
                local ok, tr = pcall(function() return eye.Transparency end)
                if ok and tr == 1 and n < 4 then n += 1 end
            end
        end
        return n
    end

    -- Cake Prince / Katakuri (chỉ Sea 3): đọc số mob còn lại từ phản hồi của server
    local cakeText, cakeAt = "Cake Prince: —", 0
    local function CakePrinceStatus()
        if not IsSea3() then return "Cake Prince: N/A (Sea 3)" end
        if tick() - cakeAt < 3 then return cakeText end
        cakeAt = tick()
        local ok, text = pcall(function() return CommF:InvokeServer("CakePrinceSpawner", true) end)
        text = (ok and type(text) == "string") and text or ""
        if text:find("open the portal now") then
            cakeText = "Cake Prince: portal ready ✅"
        else
            local digits = text:gsub("%D", "")
            cakeText = "Cake Prince: " .. (digits ~= "" and digits or "?") .. " Mobs"
        end
        return cakeText
    end

    local function MapHas(name)
        local map = workspace:FindFirstChild("Map")
        return map ~= nil and map:FindFirstChild(name) ~= nil
    end

    local function Mark(flag) return flag and "✅" or "❌" end

    -- =====================================================
    -- PHẦN 1: STATUS
    -- =====================================================
    local StatusSection = StatusTab:CreateSection("📊 Status")
    local LabelTimer      = StatusSection:CreateLabel({ Name = "Timer: —" })
    local LabelSrvTimer   = StatusSection:CreateLabel({ Name = "Server Timer: —" })
    local ParaNextSpawn   = StatusSection:CreateParagraph({ Title = "Next Fist of Darkness / God's Chalice", Content = "—" })
    local LabelElite      = StatusSection:CreateLabel({ Name = "Elite Hunter: —" })
    local LabelTyrant     = StatusSection:CreateLabel({ Name = "Tyrant Eyes: —" })
    local LabelCake       = StatusSection:CreateLabel({ Name = "Cake Prince: —" })
    local LabelLeviathan  = StatusSection:CreateLabel({ Name = "Leviathan: —" })
    local LabelMirage     = StatusSection:CreateLabel({ Name = "Mirage Island: —" })
    local LabelPrehistoric= StatusSection:CreateLabel({ Name = "Prehistoric Island: —" })
    local LabelFrozen     = StatusSection:CreateLabel({ Name = "Frozen Dimension: —" })
    local ParaAncient     = StatusSection:CreateParagraph({ Title = "Ancient One", Content = "—" })
    local ParaMoon        = StatusSection:CreateParagraph({ Title = "Moon Phase", Content = "—" })

    -- Vòng cập nhật (Phần 5): mỗi 0.5s, mỗi mục bọc pcall riêng để một mục lỗi không làm hỏng các mục khác
    task.spawn(function()
        while not Window.Destroyed do
            task.wait(0.5)

            pcall(function()
                local t = workspace.DistributedGameTime
                LabelTimer:Set("Timer: " .. HMS(t))
            end)

            pcall(function()
                local loc = GetOldestLocation()
                if loc then
                    -- 25200 = lệch 7 giờ giữa tick() và TimeIn; chu kỳ spawn 4 giờ (14400s)
                    local elapsed   = tick() - 25200 - loc:GetAttribute("TimeIn")
                    local untilNext = 14400 - elapsed % 14400
                    LabelSrvTimer:Set("Server Timer: " .. HMS(elapsed))
                    ParaNextSpawn:Set(HMS(untilNext))
                end
            end)

            pcall(function() LabelElite:Set("Elite Hunter: " .. Mark(DetectEliteHunter() ~= nil)) end)
            pcall(function() LabelTyrant:Set("Tyrant Eyes: " .. CountTyrantEyes() .. " Eyes") end)
            pcall(function() LabelCake:Set(CakePrinceStatus()) end)
            pcall(function() LabelLeviathan:Set("Leviathan: " .. StatusCheckLeviathan()) end)
            pcall(function() LabelMirage:Set("Mirage Island: " .. Mark(MapHas("MysticIsland"))) end)
            pcall(function() LabelPrehistoric:Set("Prehistoric Island: " .. Mark(MapHas("PrehistoricIsland"))) end)
            pcall(function()
                local origin = workspace:FindFirstChild("_WorldOrigin")
                local locs   = origin and origin:FindFirstChild("Locations")
                LabelFrozen:Set("Frozen Dimension: " .. Mark(locs ~= nil and locs:FindFirstChild("Frozen Dimension") ~= nil))
            end)
            pcall(function() ParaAncient:Set(CheckAncientOneStatus()) end)
            pcall(function() ParaMoon:Set(CheckMoon() .. " | " .. MoonDetail()) end)
        end
    end)

    -- =====================================================
    -- PHẦN 2: SERVER
    -- =====================================================
    local ServerSection = StatusTab:CreateSection("🌐 Server")
    local LabelSea     = ServerSection:CreateLabel({ Name = "Sea: " .. (SEA_NAMES[GetSeaIndex() or 0] or "Unknown") })
    ServerSection:CreateLabel({ Name = "PlaceId: " .. tostring(game.PlaceId) })
    ServerSection:CreateLabel({ Name = "JobId: " .. tostring(game.JobId):sub(1, 20) .. "..." })
    local LabelPlayers = ServerSection:CreateLabel({ Name = "Players: —" })
    local LabelPing    = ServerSection:CreateLabel({ Name = "Ping: —" })

    task.spawn(function()
        while not Window.Destroyed do
            task.wait(2)
            pcall(function()
                LabelPlayers:Set("Players: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers)
            end)
            pcall(function()
                local ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
                LabelPing:Set("Ping: " .. ping .. "ms")
            end)
        end
    end)

    ServerSection:CreateDivider()

    local function Notify(text)
        Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 3 })
    end

    -- Vào server theo JobId: ưu tiên __ServerBrowser của game (như bản gốc),
    -- lỗi thì thử TeleportToPlaceInstance cho các PlaceId của Sea hiện tại (teleportSmart)
    local function TeleportToJob(jobId)
        local ok = pcall(function()
            ReplicatedStorage.__ServerBrowser:InvokeServer("teleport", jobId)
        end)
        if ok then return end
        for _, placeId in ipairs(SEA_IDS[GetSeaIndex() or 3] or {}) do
            task.spawn(function()
                pcall(function() TeleportService:TeleportToPlaceInstance(placeId, jobId, lp) end)
            end)
        end
    end

    local JobBox = ServerSection:CreateTextbox({
        Name        = "Input JobId",
        Placeholder = "Type here",
    })

    local spamJoin, joining = false, false
    ServerSection:CreateToggle({
        Name     = "Spam Join",
        Default  = false,
        Callback = function(enabled)
            spamJoin = enabled == true
            if not spamJoin then joining = false end
        end,
    })

    ServerSection:CreateButton({
        Name = "Join JobId",
        Callback = function()
            local jobId = tostring(JobBox:Get() or ""):gsub("%s+", "")
            if jobId == "" then Notify("Enter JobId first.") return end
            if jobId:find("BananaCat-", 1, true) then
                Notify("BananaCat- encrypted JobId is not supported, use a normal JobId.")
                return
            end
            if jobId == game.JobId then Notify("Already in this server.") return end

            if not spamJoin then
                TeleportToJob(jobId)
                return
            end
            if joining then Notify("Spamming join...") return end
            joining = true
            task.spawn(function()
                -- bản gốc gọi mỗi frame; ở đây mỗi 0.5s cho nhẹ remote
                while joining and spamJoin and not Window.Destroyed do
                    TeleportToJob(jobId)
                    task.wait(0.5)
                end
                joining = false
            end)
        end,
    })

    ServerSection:CreateButton({
        Name = "Copy JobId",
        Callback = function()
            pcall(function() setclipboard(tostring(game.JobId)) end)
            Notify("JobId copied.")
        end,
    })

    ServerSection:CreateDivider()

    -- =====================================================
    -- PHẦN 3: HOP SERVER
    -- =====================================================
    -- GetServerList: hỏi __ServerBrowser 100 trang (cách nhau 1/50s), tối đa 10s, cache 30s
    local function GetServerList()
        local cached = getgenv().__PHONG_ServerList
        if cached and os.clock() - cached.At < 30 then return cached.List end

        local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
        if not browser then return {} end

        local data, done = {}, 0
        for page = 1, 100 do
            task.delay(page / 50, function()
                local ok, result = pcall(browser.InvokeServer, browser, page)
                if ok and type(result) == "table" then
                    for id, info in pairs(result) do data[id] = info end
                end
                done += 1
            end)
        end
        local started = os.clock()
        while done < 100 and os.clock() - started <= 10 do task.wait() end

        getgenv().__PHONG_ServerList = { At = os.clock(), List = data }
        return data
    end

    -- HopToRandomServer: server khác, chưa thử, số người <= MaxPlayers - 2, chọn ngẫu nhiên
    -- (lọc theo vùng: đọc getgenv().PhongSF.region, chọn ở tab Setting Farm → Server Hop)
    local function HopToRandomServer(maxCount)
        local limit = maxCount or (Players.MaxPlayers - 2)
        local tried = getgenv().__PHONG_HopTried or {}
        getgenv().__PHONG_HopTried = tried

        local candidates = {}
        for jobId, info in pairs(GetServerList()) do
            local region = (getgenv().PhongSF or {}).region
            local regionOk = not region or region == "Any"
                or (type(info) == "table" and string.find(tostring(info.Region), region, 1, true) == 1)
            if jobId ~= game.JobId and not tried[jobId] and type(info) == "table"
                and type(info.Count) == "number" and info.Count <= limit and regionOk then
                table.insert(candidates, jobId)
            end
        end

        local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
        if not browser then return false end
        while #candidates > 0 do
            local id = table.remove(candidates, math.random(#candidates))
            tried[id] = true
            if pcall(browser.InvokeServer, browser, "teleport", id) then return true end
        end
        return false
    end

    local hopRunning, hopDelay = false, 5
    ServerSection:CreateToggle({
        Name     = "Hop Server",
        Default  = false,
        Callback = function(enabled)
            hopRunning = enabled == true
            if not hopRunning then return end
            task.spawn(function()
                Notify("Hop Server: waiting " .. hopDelay .. "s then hopping server.")
                while hopRunning and not Window.Destroyed do
                    task.wait((getgenv().PhongSF or {}).hopDelay or hopDelay)
                    if not hopRunning then break end
                    Notify("Hop Server...")
                    HopToRandomServer()
                end
            end)
        end,
    })

    ServerSection:CreateSlider({
        Name     = "Time Hop Server",
        Min      = 1,
        Max      = 30,
        Default  = 5,
        Callback = function(v)
            hopDelay = math.max(1, math.floor(v))
            getgenv().PhongSF = getgenv().PhongSF or {}
            getgenv().PhongSF.hopDelay = hopDelay
        end,
    })

    -- HopLessAll: duyệt danh sách server công khai của Roblox, vào server có <= 3 người.
    -- Nhớ các server đã vào trong cùng giờ (file NotSameServers.json, reset khi sang giờ mới).
    local lessRunning = false
    local function HopLessPeople()
        local hour    = os.date("!*t").hour
        local file    = "PhongdzHub/NotSameServers.json"
        local visited = {}

        pcall(function()
            if readfile and isfile and isfile(file) then
                local saved = HttpService:JSONDecode(readfile(file))
                if type(saved) == "table" and tonumber(saved[1]) == hour then
                    for i = 2, #saved do visited[tostring(saved[i])] = true end
                end
            end
        end)

        local function save()
            pcall(function()
                if not writefile then return end
                if makefolder and isfolder and not isfolder("PhongdzHub") then makefolder("PhongdzHub") end
                local list = { hour }
                for id in pairs(visited) do list[#list + 1] = id end
                writefile(file, HttpService:JSONEncode(list))
            end)
        end

        local cursor = ""
        while lessRunning and not Window.Destroyed do
            local ok, body = pcall(function()
                local url = "https://games.roblox.com/v1/games/" .. game.PlaceId
                    .. "/servers/Public?sortOrder=Asc&limit=100"
                if cursor ~= "" then url = url .. "&cursor=" .. cursor end
                return HttpService:JSONDecode(game:HttpGet(url))
            end)

            if ok and type(body) == "table" and type(body.data) == "table" then
                -- hết trang thì quay lại trang đầu (bản gốc giữ cursor cũ khi hết trang)
                cursor = body.nextPageCursor and tostring(body.nextPageCursor) or ""
                for _, srv in ipairs(body.data) do
                    if not lessRunning then return end
                    local id = tostring(srv.id)
                    if tonumber(srv.maxPlayers) and tonumber(srv.playing)
                        and tonumber(srv.maxPlayers) > tonumber(srv.playing)
                        and tonumber(srv.playing) <= 3
                        and id ~= game.JobId and not visited[id] then
                        visited[id] = true
                        save()
                        pcall(function()
                            ReplicatedStorage.__ServerBrowser:InvokeServer("teleport", id)
                        end)
                        task.wait(4)
                    end
                end
                task.wait(1)
            else
                task.wait(3) -- bị giới hạn tốc độ hoặc lỗi mạng
            end
        end
    end

    ServerSection:CreateToggle({
        Name     = "Hop Server Less People",
        Default  = false,
        Callback = function(enabled)
            lessRunning = enabled == true
            if lessRunning then
                Notify("Finding a low-player server (<= 3)...")
                task.spawn(HopLessPeople)
            end
        end,
    })
end

-- =====================================================
-- TAB: HOLD AND SELECT SKILL
-- Port từ Hold_Select_Skill_extract.lua + bản đọc được trong bnn (line 6789-6830, 7218-7380).
--   Select Skills : chọn phím dùng cho từng loại vũ khí (Melee Z/X/C, Sword Z/X, Gun Z/X,
--                   Blox Fruit Z/X/C/V/F). Mặc định chọn hết (EnsureAllTrueDefaults).
--   Hold Skills   : "Use skill fast dont hold" (giữ phím 0.05s) và thời gian giữ từng phím (0-5s, mặc định 0.5s).
--   Cách bấm      : SendKeyEvent(true) → chờ thời gian giữ → SendKeyEvent(false)
--   Sẵn sàng      : khung PlayerGui.Main.Skills[tên tool][phím] có Cooldown đủ điều kiện (xem IsSkillReady)
-- Khác bản gốc:
--   * Select Skills dùng Section:CreateSkillSelector của thư viện mới (4 hàng xổ xuống, tích từng phím);
--     thư viện chưa có hàm đó thì quay về công tắc cho từng phím.
--   * Slider làm tròn số nguyên nên thời gian giữ tính theo bước 0.1s (giá trị 5 = 0.5s).
--   * AutoAllSkill gốc dùng biến holdskill chưa từng được gán (file extract đã ghi chú), nên ở đây dùng
--     thời gian giữ của đúng phím như FarmMastery.
--   * Bấm skill chạy nền, không chặn vòng farm trong lúc giữ phím.
--   * Chưa lưu cài đặt vào file (bnn có SaveSettings).
-- Aim: AimAt + InstallAimHook (port hook __namecall của bnn line 21575), chỉ nhắm vào quái đang farm.
-- Không port: ShootM1, và các phần aim nhắm vào người chơi (Auto Aimbot, Kill players, Select Player).
-- =====================================================
local UseFarmSkills = function() end -- được gán trong khối bên dưới; vòng farm gọi khi đang đánh
local SkillApi = {}                  -- hàm chọn/bấm skill dùng chung với Mastery Farm

do
    local VIM   = game:GetService("VirtualInputManager")
    local WHITE = Color3.new(1, 1, 1)

    local GROUPS = { "Melee", "Sword", "Gun", "Blox Fruit" } -- thứ tự hiển thị như ảnh
    local SKILL_KEYS = {
        ["Melee"]      = { "Z", "X", "C" },
        ["Sword"]      = { "Z", "X" },
        ["Gun"]        = { "Z", "X" },
        ["Blox Fruit"] = { "Z", "X", "C", "V", "F" },
    }
    -- AutoAllSkill (bnn line 7353): equip theo thứ tự này để game tạo khung skill...
    local EQUIP_ORDER = { "Melee", "Sword", "Blox Fruit", "Gun" }
    -- ...còn khi chọn skill để bấm thì ưu tiên theo thứ tự này
    local READY_ORDER = { "Melee", "Sword", "Gun", "Blox Fruit" }

    local selected, hold = {}, {}
    for _, tip in ipairs(GROUPS) do
        selected[tip], hold[tip] = {}, {}
        for _, key in ipairs(SKILL_KEYS[tip]) do
            selected[tip][key] = true -- mặc định chọn hết
            hold[tip][key]     = 0.5  -- giây giữ phím mặc định
        end
    end

    local fastSkill, autoAll, farmSkills = false, false, false
    local skillBusy = false

    -- ---------- Kiểm tra hồi chiêu ----------
    local function SkillFrameOf(tool)
        local main   = lp.PlayerGui:FindFirstChild("Main")
        local skills = main and main:FindFirstChild("Skills")
        return skills and skills:FindFirstChild(tool.Name)
    end

    -- Điều kiện sẵn sàng của bnn (line 7221-7224, 7339-7345):
    --   (chữ trắng và Cooldown.Size == (0,0,1,-1)) hoặc Cooldown.Size == (1,0,1,-1)
    local function IsSkillReady(frame)
        if not frame or not frame:IsA("Frame") or frame.Name == "Template" then return false end
        local ok, ready = pcall(function()
            local size = frame.Cooldown.Size
            return (frame.Title.TextColor3 == WHITE and size == UDim2.new(0, 0, 1, -1))
                or size == UDim2.new(1, 0, 1, -1)
        end)
        return ok and ready == true
    end

    -- Phím đã chọn và đang sẵn sàng của một vũ khí (duyệt theo thứ tự phím cho ổn định).
    -- Bỏ skill "Transformation" như CheckCDSkillTransformation. Khác bnn: luôn kiểm tra phím có được chọn
    -- (do thứ tự ưu tiên toán tử của Lua, bản bnn bỏ qua việc chọn khi Cooldown đầy).
    -- Z của 4 trái này dùng để biến hình, không dùng như skill thường trong Mastery Farm (handler10)
    local TRANSFORM_FRUITS = { ["Control-Control"] = true, ["Buddha-Buddha"] = true,
                               ["Diamond-Diamond"] = true, ["Falcon-Falcon"] = true }

    local function FindReadyKey(tool, skipTransformZ)
        local keys = SKILL_KEYS[tool.ToolTip]
        local pick = selected[tool.ToolTip]
        local frame = SkillFrameOf(tool)
        if not keys or not pick or not frame then return nil end
        for _, key in ipairs(keys) do
            if pick[key] and not (skipTransformZ and key == "Z" and TRANSFORM_FRUITS[tool.Name]) then
                local f = frame:FindFirstChild(key)
                if f and IsSkillReady(f) then
                    local okT, title = pcall(function() return f.Title.Text end)
                    if not (okT and string.find(title, "Transformation")) then
                        return key
                    end
                end
            end
        end
        return nil
    end

    -- ---------- Bấm skill ----------
    local function PressSkill(key, tip)
        local code = Enum.KeyCode[key]
        if not code then return end
        local holdTime = fastSkill and 0.05 or (hold[tip] and hold[tip][key]) or 0.5
        pcall(function() VIM:SendKeyEvent(true, code, false, game) end)
        task.wait(holdTime)
        pcall(function() VIM:SendKeyEvent(false, code, false, game) end)
    end

    local SkillStatus -- label ở dưới

    -- Chạy nền để vòng farm không bị đứng trong lúc giữ phím; đang bấm dở thì bỏ qua lượt này
    local function PressSkillAsync(key, tip)
        if skillBusy then return false end
        skillBusy = true
        task.spawn(function()
            PressSkill(key, tip)
            skillBusy = false
            pcall(function() SkillStatus:Set("Last skill: " .. tip .. " " .. key) end)
        end)
        return true
    end

    -- ---------- AutoAllSkill (bnn line 7353-7396) ----------
    local function AutoAllSkillStep()
        local char = lp.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end

        local tools = {}
        for _, tip in ipairs(GROUPS) do tools[tip] = NameWeapon(tip) end

        -- Vũ khí nào chưa có khung skill thì equip để game tạo, xong lượt này
        for _, tip in ipairs(EQUIP_ORDER) do
            local tool = tools[tip]
            if tool and not SkillFrameOf(tool) then
                pcall(function() hum:EquipTool(tool) end)
                return
            end
        end

        -- Vũ khí đầu tiên có phím đã chọn đang sẵn sàng: cầm nó lên rồi bấm
        for _, tip in ipairs(READY_ORDER) do
            local tool = tools[tip]
            local key  = tool and FindReadyKey(tool)
            if key then
                if tool.Parent ~= char then
                    pcall(function() hum:EquipTool(tool) end)
                end
                if tool.Parent == char then
                    PressSkillAsync(key, tip)
                end
                return
            end
        end
    end

    -- ---------- Dùng skill trong lúc farm ----------
    -- Chỉ dùng phím của loại vũ khí đang chọn để farm và đang cầm trên tay (không đổi vũ khí,
    -- vì ClickM1 đang equip vũ khí đó mỗi frame). Tương ứng sharedState26 / FarmMastery của bnn.
    UseFarmSkills = function()
        if not farmSkills or skillBusy then return end
        local char     = lp.Character
        local category = (SelectedWeapon and SelectedWeapon:Get()) or "Melee"
        local tool     = char and char:FindFirstChildOfClass("Tool")
        if not tool or tool.ToolTip ~= category then return end
        local key = FindReadyKey(tool)
        if key then PressSkillAsync(key, category) end
    end

    -- =====================================================
    -- AIM CHO SKILL TRÁI (bnn line 7262, 21575)
    -- Skill trái gửi vị trí chuột lên server bằng RemoteEvent:FireServer(Vector3 hoặc CFrame). Bnn hook
    -- __namecall của game, gặp FireServer của remote tên "RemoteEvent" có đúng một tham số Vector3/CFrame
    -- thì đổi thành getgenv().AimPos. Điểm ngắm đặt ở các chỗ dùng skill trong farm (FarmMastery,
    -- Use Skills + M1, AutoAllSkill).
    -- Khác bnn (có chủ ý):
    --   * Chỉ nhắm vào quái đang farm. Không port Auto Aimbot / Kill players / Select Player.
    --   * Điểm ngắm chỉ có hiệu lực 0.5s sau lần đặt gần nhất (PhongAimUntil), nên không bị dính điểm cũ
    --     khi mình tự dùng skill ngoài lúc farm. Bnn bật theo danh sách setting, không có hạn giờ này.
    --   * Chỉ cài hook khi bật một tính năng skill, và chỉ cài một lần mỗi phiên.
    -- =====================================================
    local function AimAt(mob)
        if not (farmSkills or autoAll or MasteryState.enabled) then return end
        local hrp = mob and mob:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local env = getgenv()
        env.AimPos        = hrp.CFrame
        env.PhongAimUntil = tick() + 0.5
    end

    local aimHookState = nil -- nil chưa thử, true đã cài, false executor không hỗ trợ
    local function InstallAimHook()
        if aimHookState ~= nil then return aimHookState end
        if getgenv().__PHONG_AimHooked then
            aimHookState = true
            return true
        end

        local ok = pcall(function()
            local mt = getrawmetatable(game)
            local oldNamecall = mt.__namecall
            setreadonly(mt, false)
            mt.__namecall = newcclosure(function(self, ...)
                if getnamecallmethod() == "FireServer" then
                    local env = getgenv()
                    local aim = env.AimPos
                    if aim and (env.PhongAimUntil or 0) > tick() and self.Name == "RemoteEvent"
                        and tostring(aim.X) ~= "nan" and select("#", ...) == 1 then
                        local arg = ...
                        if typeof(arg) == "Vector3" then
                            return oldNamecall(self, aim.Position)
                        elseif typeof(arg) == "CFrame" then
                            return oldNamecall(self, aim)
                        end
                    end
                end
                return oldNamecall(self, ...)
            end)
            setreadonly(mt, true)
        end)

        aimHookState = ok
        if ok then getgenv().__PHONG_AimHooked = true end
        return ok
    end

    local aimWarned = false
    local function EnsureAimHook()
        if InstallAimHook() then return end
        if not aimWarned then
            aimWarned = true
            Window:Notify({
                Title    = "PhongdzHub",
                Content  = "Executor does not support the aim hook (getrawmetatable/newcclosure), fruit skills will fire toward the camera.",
                Duration = 5,
            })
        end
    end

    -- =====================================================
    -- GIAO DIỆN
    -- =====================================================
    -- ---------- Select Skills ----------
    -- Section:CreateSkillSelector({ Name, Defaults = { BloxFruit = { X = true, ... } } }) tạo cả 4 hàng.
    -- Ví dụ được gửi chỉ có Name và Defaults, chưa rõ cách đọc lại lựa chọn, nên ở đây thử lần lượt các cách
    -- đọc phổ biến cộng với Callback, và hiện kết quả dò trong nhãn trạng thái để không bị hỏng ngầm.
    local GROUP_ALIAS = { ["Blox Fruit"] = "BloxFruit" } -- Defaults của thư viện dùng tên "BloxFruit"
    local function GroupName(tip) return GROUP_ALIAS[tip] or tip end
    local function TipFromGroup(name)
        for _, tip in ipairs(GROUPS) do
            if tip == name or GroupName(tip) == name then return tip end
        end
        return nil
    end

    -- keys có thể là { X = true, C = false } hoặc danh sách phím đang chọn { "X", "C" }
    local function ApplyKeys(tip, keys)
        if type(keys) ~= "table" or not selected[tip] then return false end
        local applied = false
        if keys[1] ~= nil then
            for k in pairs(selected[tip]) do selected[tip][k] = false end
            for _, k in ipairs(keys) do
                if selected[tip][k] ~= nil then
                    selected[tip][k] = true
                    applied = true
                end
            end
        else
            for k, v in pairs(keys) do
                if selected[tip][k] ~= nil then
                    selected[tip][k] = v == true
                    applied = true
                end
            end
        end
        return applied
    end

    local function ApplyAll(tbl)
        local any = false
        for group, keys in pairs(tbl) do
            local tip = TipFromGroup(group)
            if tip and ApplyKeys(tip, keys) then any = true end
        end
        return any
    end

    local selectorApi, readMode, callbackSeen = nil, nil, false
    local SelectorStatus = nil

    local function SetSelectorStatus(text)
        pcall(function() SelectorStatus:Set("Skill selector: " .. text) end)
    end

    local READER_NAMES = { "Get()", "GetSelected()", "GetSelection()", "GetValues()",
                           ".Selected", ".Values", ".Selection", ".Value", "Get(group)" }
    local READERS = {
        function(api) return api:Get() end,
        function(api) return api:GetSelected() end,
        function(api) return api:GetSelection() end,
        function(api) return api:GetValues() end,
        function(api) return api.Selected end,
        function(api) return api.Values end,
        function(api) return api.Selection end,
        function(api) return api.Value end,
        function(api)
            local combined = {}
            for _, tip in ipairs(GROUPS) do
                local keys = api:Get(GroupName(tip))
                if type(keys) ~= "table" then return nil end
                combined[GroupName(tip)] = keys
            end
            return combined
        end,
    }

    local function RefreshSelection()
        if not selectorApi then return end
        if readMode then
            local ok, tbl = pcall(READERS[readMode], selectorApi)
            if ok and type(tbl) == "table" then ApplyAll(tbl) end
            return
        end
        for i, reader in ipairs(READERS) do
            local ok, tbl = pcall(reader, selectorApi)
            if ok and type(tbl) == "table" and ApplyAll(tbl) then
                readMode = i
                SetSelectorStatus("reading selection via " .. READER_NAMES[i] .. " ✅")
                return
            end
        end
    end

    -- Callback: chấp nhận bảng lựa chọn đầy đủ, hoặc (nhóm, phím, trạng thái), hoặc (nhóm, bảng phím)
    local function OnSelectorChanged(a, b, c)
        local applied = false
        if type(a) == "table" then
            applied = ApplyAll(a)
        elseif type(a) == "string" and type(b) == "string" and type(c) == "boolean" then
            local tip = TipFromGroup(a)
            if tip and selected[tip][b] ~= nil then
                selected[tip][b] = c
                applied = true
            end
        elseif type(a) == "string" and type(b) == "table" then
            local tip = TipFromGroup(a)
            applied = tip ~= nil and ApplyKeys(tip, b)
        end
        if applied then
            callbackSeen = true
            if not readMode then SetSelectorStatus("selection received via Callback ✅") end
        end
    end

    local function BuildToggleSelectors(section)
        for _, tip in ipairs(GROUPS) do
            section:CreateLabel({ Name = "Select Skills " .. tip .. ":" })
            for _, key in ipairs(SKILL_KEYS[tip]) do
                section:CreateToggle({
                    Name     = tip .. " • " .. key,
                    Default  = true,
                    Callback = function(v) selected[tip][key] = v == true end,
                })
            end
        end
    end

    local SelectSection = SkillTab:CreateSection("Select Skills")
    SelectorStatus = SelectSection:CreateLabel({ Name = "Skill selector: initializing..." })

    local built = false
    if type(SelectSection.CreateSkillSelector) == "function" then
        local defaults = {}
        for _, tip in ipairs(GROUPS) do
            defaults[GroupName(tip)] = {}
            for _, key in ipairs(SKILL_KEYS[tip]) do defaults[GroupName(tip)][key] = true end
        end
        local ok, result = pcall(function()
            return SelectSection:CreateSkillSelector({
                Name     = "Setting Hold and Select Skill",
                Defaults = defaults,
                Callback = OnSelectorChanged,
            })
        end)
        if ok and result then
            selectorApi = result
            built = true
            SetSelectorStatus("created, probing how to read the selection...")
        end
    end

    if not built then
        SetSelectorStatus("library has no CreateSkillSelector (or it failed), using per-key toggles")
        BuildToggleSelectors(SelectSection)
    else
        task.spawn(function()
            local tries = 0
            while not Window.Destroyed do
                task.wait(0.5)
                RefreshSelection()
                if not readMode and not callbackSeen then
                    tries += 1
                    if tries == 6 then
                        SetSelectorStatus("⚠️ cannot read the selection, defaulting to all selected")
                    end
                end
            end
        end)
    end

    local HoldSection = SkillTab:CreateSection("Hold Skills")
    HoldSection:CreateToggle({
        Name     = "Use skill fast dont hold",
        Default  = false,
        Callback = function(v) fastSkill = v == true end,
    })
    for _, tip in ipairs(GROUPS) do
        HoldSection:CreateLabel({ Name = "Set Delay " .. tip .. ":" })
        for _, key in ipairs(SKILL_KEYS[tip]) do
            HoldSection:CreateSlider({
                Name     = tip .. " " .. key .. " hold (x0.1s)",
                Min      = 0,
                Max      = 50,
                Default  = 5, -- 0.5s
                Callback = function(v) hold[tip][key] = math.max(0, v) / 10 end,
            })
        end
    end

    local UseSection = SkillTab:CreateSection("Use Skills")
    SkillStatus = UseSection:CreateLabel({ Name = "Last skill: —" })

    UseSection:CreateToggle({
        Name     = "Auto All Skill",
        Default  = false,
        Callback = function(enabled)
            autoAll = enabled == true
            if not autoAll then return end
            EnsureAimHook()
            task.spawn(function()
                while autoAll and not Window.Destroyed do
                    pcall(AutoAllSkillStep)
                    task.wait(0.1)
                end
            end)
        end,
    })

    UseSection:CreateToggle({
        Name     = "Use Skills While Farming",
        Default  = false,
        Callback = function(enabled)
            farmSkills = enabled == true
            if farmSkills then EnsureAimHook() end
        end,
    })

    SkillApi.FindReadyKey = FindReadyKey
    SkillApi.PressAsync   = PressSkillAsync
    SkillApi.IsReady      = IsSkillReady
    SkillApi.AimAt        = AimAt
    SkillApi.EnsureAimHook = EnsureAimHook
    SkillApi.SkillFrameOf  = SkillFrameOf
    -- Bấm nhanh một phím (giữ 0.05s), chạy nền, không qua skillBusy của vòng farm.
    -- Dùng cho Teleport Gravity: phải bấm F NGAY sau khi gán CFrame.
    SkillApi.TapKey = function(key)
        local code = Enum.KeyCode[key]
        if not code then return end
        task.spawn(function()
            pcall(function() VIM:SendKeyEvent(true, code, false, game) end)
            task.wait(0.05)
            pcall(function() VIM:SendKeyEvent(false, code, false, game) end)
        end)
    end
end

-- =====================================================
-- MASTERY FARM — logic port từ Mastery_Farm_extract.lua (FarmMastery, sharedState19, handler10)
-- và bản đọc được trong bnn (line 7258-7330).
--   1. Đặt getgenv().AimPos = HumanoidRootPart.CFrame của mob (điểm ngắm).
--   2. Máu mob / MaxHealth > Health% → đánh bằng vũ khí farm (ClickM1) cho tới khi máu xuống ngưỡng.
--   3. Máu <= Health% → lấy vũ khí theo Select Method (Blox Fruit | Gun), equip, rồi:
--        trái biến hình (Control, Buddha, Diamond, Falcon) chưa biến hình thì bấm Z trước;
--        chọn phím skill đã chọn và đang sẵn sàng (bỏ Z của 4 trái trên), bấm theo thời gian giữ.
-- File extract ghi rõ: FarmMastery chỉ có định nghĩa, chỗ gọi nó trong file gốc đã mất. Nên ở đây nó được
-- gọi mỗi nhịp trong vòng đánh của Farm Level và Farm Bones, và khi nó nhận việc thì vòng đó bỏ qua ClickM1.
-- Khác bản gốc:
--   * Không có skill nào sẵn sàng thì vẫn đánh (fruit M1 hoặc AttackFunction) để mob không đứng yên,
--     bản gốc lúc đó không làm gì.
--   * Gun: không có ShootM1 (không port), nên chỉ dùng skill của súng.
--   * Bỏ nhánh Settings["Auto Farm Mastery 600 Sword In Inventory"] (file extract ghi là mã chết).
--   * Aim skill trái: xem SkillApi.AimAt / InstallAimHook trong khối Hold and Select Skill.
-- =====================================================
local MasteryStep = function() return false end -- được gán bên dưới; vòng farm gọi mỗi nhịp

do
    local VIM = game:GetService("VirtualInputManager")

    -- sharedState7: các trái phải biến hình (phím Z) trước khi dùng skill khác
    local TRANSFORM_FRUITS = { "Control-Control", "Buddha-Buddha", "Diamond-Diamond", "Falcon-Falcon" }

    -- Đã biến hình chưa (điều kiện ghi trong FarmMastery)
    local function TransformActive(tool)
        local char = lp.Character
        if not char then return false end
        local name = tool.Name

        if name == "Control-Control" then
            -- cần có Globe và đang đứng trong bán kính CurveSize0 / 1.75
            local origin = workspace:FindFirstChild("_WorldOrigin")
            local globe  = origin and origin:FindFirstChild("Globe")
            if not globe then return false end
            local ok, inside = pcall(function()
                return lp:DistanceFromCharacter(globe.Position) <= globe.AB.CurveSize0 / 1.75
            end)
            return ok and inside == true
        elseif name == "Buddha-Buddha" then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            return hrp ~= nil and hrp:FindFirstChild("Buddha") ~= nil
        elseif name == "Diamond-Diamond" then
            return char:FindFirstChild("DiamondBody") ~= nil
        elseif name == "Falcon-Falcon" then
            return char:FindFirstChild("FalconWings") ~= nil
        end
        return true -- trái khác không cần biến hình
    end

    -- sharedState19: bấm Z nếu skill Z đang sẵn sàng (nhấn rồi thả ngay)
    local function ActivateTransform(tool)
        local main   = lp.PlayerGui:FindFirstChild("Main")
        local skills = main and main:FindFirstChild("Skills")
        local frame  = skills and skills:FindFirstChild(tool.Name)
        local z      = frame and frame:FindFirstChild("Z")
        if z and SkillApi.IsReady(z) then
            pcall(function()
                VIM:SendKeyEvent(true,  Enum.KeyCode.Z, false, game)
                VIM:SendKeyEvent(false, Enum.KeyCode.Z, false, game)
            end)
        end
    end

    -- FarmMastery(mob). Trả về true nếu đã dùng vũ khí mastery ở nhịp này (vòng farm bỏ qua ClickM1).
    local function Step(mob)
        if not MasteryState.enabled then
            MasteryState.active = false
            return false
        end

        local char   = lp.Character
        local hum    = char and char:FindFirstChildOfClass("Humanoid")
        local mobHum = mob and mob:FindFirstChildOfClass("Humanoid")
        local mobHrp = mob and mob:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not mobHum or not mobHrp then
            MasteryState.active = false
            return false
        end

        getgenv().AimPos = mobHrp.CFrame

        -- Máu mob còn cao hơn ngưỡng: đánh bằng vũ khí farm cho tới khi xuống ngưỡng
        if mobHum.MaxHealth > 0 and mobHum.Health / mobHum.MaxHealth > MasteryState.health / 100 then
            MasteryState.active = false
            return false
        end

        local method = MasteryState.method
        local tool   = NameWeapon(method)
        if not tool then -- không có vũ khí mastery trong túi: đánh bình thường
            MasteryState.active = false
            return false
        end

        MasteryState.active = true

        if tool.Parent ~= char and not hum.Sit then
            pcall(function() hum:EquipTool(tool) end)
        end
        if tool.Parent ~= char then return true end -- chưa cầm kịp, chờ nhịp sau

        -- Trái biến hình mà chưa biến hình thì bấm Z trước
        if method == "Blox Fruit" and table.find(TRANSFORM_FRUITS, tool.Name) and not TransformActive(tool) then
            ActivateTransform(tool)
            return true
        end

        local key = SkillApi.FindReadyKey(tool, true)
        if key then
            SkillApi.PressAsync(key, tool.ToolTip)
            return true
        end

        -- Không có skill sẵn sàng (khác bản gốc): vẫn đánh để mob không đứng yên, không đổi vũ khí
        if not (method == "Blox Fruit" and UseFruitM1(mob)) then
            AttackFunction(30)
        end
        return true
    end

    MasteryStep = function(mob)
        local ok, handled = pcall(Step, mob)
        if not ok then
            MasteryState.active = false
            return false
        end
        return handled == true
    end
end

local farmMode = nil

-- FARMING TAB
local FarmSection = FarmingTab:CreateSection("Farm Settings")
local FarmStatus = FarmSection:CreateLabel({ Name = "Status: Idle" })
local BoneCountLabel = FarmSection:CreateLabel({ Name = "Bones: —" })

FarmSection:CreateSlider({
    Name = "Walk Speed",
    Min = 16,
    Max = 100,
    Default = 16,
    Callback = function(v)
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end,
})

local SelectedFarm = FarmSection:CreateSelectionBox({
    Name = "Select Farm",
    Options = { "Farm Level", "Farm Bones", "Farm Katakuri" },
    Placeholder = "Choose farming mode",
    Height = 120,
})

-- BNN-style weapon category selector (Melee / Sword / Blox Fruit).

-- =====================================================
-- AUTO CLICK — port từ bnn line 6540-6554, khớp Attack_extract.lua
--   đang cầm Blox Fruit → AttackAOE → UseFruitM1(mob đầu tiên)
--   không cầm trái      → AttackFunctionnhungSuper (AOE không animation)
-- Độc lập với farm. Tầm quét lấy từ slider (mặc định 80).
-- Khác bnn: bnn dùng AttackAOE(80, true) tức gồm cả người chơi (range/1.5);
-- ở đây chỉ đánh quái trong Workspace.Enemies.
-- =====================================================
local autoClickRunning = false
local autoClickThread  = nil

local AutoClickLabel -- tạo ở section "Setting Farm" phía dưới (giữ thứ tự banana)

-- Settings["Attack No Animation "] của bnn: áp dụng cho đòn đánh trong farm (ClickM1 → AttackFunction)

-- =====================================================
-- BRING MOB — gom quái về 1 điểm (port từ bnn line 6407-6490 + file Bring_Mob_extract.lua)
-- Cách bnn làm:
--   1. Điểm tập trung = spawn part gần mob mục tiêu nhất (đổi mục tiêu thì chọn lại)
--   2. Lọc mob CÙNG TÊN trong bán kính 200 (350 nếu Count > 2) quanh điểm tập trung
--   3. Chỉ chạy khi mình cách mục tiêu <= 50 studs, không có người chơi khác trong
--      300 studs, và gom được >= 2 con
--   4. Đặt HRP của mob về điểm tập trung; sau 2.2s mà máu mob không đổi thì trả về
--      WorldPivot + gắn "Ignored" để không gom lại
-- Quyền điều khiển mob: bnn đặt SimulationRadius = 5000 mỗi RenderStepped.
-- isnetworkowner2 của bnn thực chất chỉ là check "có người chơi khác trong 300 studs không".
-- Bỏ qua: nhánh Cyborg đã biến hình (getcenter, bán kính 300 / tối đa 6 con).
-- =====================================================
local BringMobEnabled = false
local BringMobCount   = 2
local BringState      = { mob = nil, point = nil, cooling = false, resetQueued = false, held = {}, watching = {}, raid = { mob = nil, spot = nil, last = 0 }, lock = true }

local function CleanMobName(s)
    if type(s) ~= "string" then return nil end
    return (s:gsub(" %pLv%. %d+%p", "")) -- "Reborn Skeleton [Lv. 1975]" → "Reborn Skeleton"
end

-- TableMobSpawn của bnn (line 6338-6358): spawn part trong _WorldOrigin.EnemySpawns
-- (+ part nil-instance nếu executor có getnilinstances). Cache 30s cho nhẹ.
local spawnCache, spawnCacheAt = nil, 0
local function GetSpawnParts()
    if spawnCache and tick() - spawnCacheAt < 30 then return spawnCache end
    local list = {}
    pcall(function()
        local origin = workspace:FindFirstChild("_WorldOrigin")
        local spawns = origin and origin:FindFirstChild("EnemySpawns")
        if spawns then
            for _, p in ipairs(spawns:GetChildren()) do
                if p:IsA("BasePart") then table.insert(list, p) end
            end
        end
    end)
    pcall(function()
        if getnilinstances then
            for _, p in ipairs(getnilinstances()) do
                if p:IsA("BasePart") and p:GetAttribute("DisplayName") then
                    table.insert(list, p)
                end
            end
        end
    end)
    spawnCache, spawnCacheAt = list, tick()
    return list
end

-- DetectPartMobBring(name, mob, true) của bnn: spawn part cùng tên, gần mob nhất
local function DetectPartMobBring(mobName, mob)
    local hrp = mob and mob:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local want = CleanMobName(mobName) or mobName
    local best, bestDist = nil, math.huge
    for _, p in ipairs(GetSpawnParts()) do
        if (CleanMobName(p.Name) == want
            or CleanMobName(p:GetAttribute("DisplayName")) == want
            or p.Name == mobName) then
            local d = (hrp.Position - p.Position).Magnitude
            if d < bestDist then best, bestDist = p, d end
        end
    end
    return best
end

-- isnetworkowner2 của bnn (line 6407): false nếu có người chơi KHÁC trong 300 studs
local function IsNetworkOwner2(part)
    if not part then return false end
    local chars = workspace:FindFirstChild("Characters")
    if chars then
        for _, c in ipairs(chars:GetChildren()) do
            local h = c.Name ~= lp.Name and c:FindFirstChild("HumanoidRootPart")
            if h and (h.Position - part.Position).Magnitude <= 300 then return false end
        end
    else
        for _, pl in ipairs(Players:GetPlayers()) do
            local ch = pl ~= lp and pl.Character
            local h = ch and ch:FindFirstChild("HumanoidRootPart")
            if h and (h.Position - part.Position).Magnitude <= 300 then return false end
        end
    end
    return true
end

local function BringIsAlive(m)
    local hum = m and m.Parent and m:FindFirstChildWhichIsA("Humanoid")
    return hum ~= nil and m:FindFirstChild("HumanoidRootPart") ~= nil and hum.Health > 0
end

-- DeleteIgnoredMob của bnn: xoá cờ "Ignored" trên mọi mob
local function DeleteIgnoredMob()
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return end
    for _, m in ipairs(enemies:GetChildren()) do
        if m:IsA("Model") then
            local ig = m:FindFirstChild("Ignored")
            if ig then ig:Destroy() end
        end
    end
end

-- DropGhostMob của vxeze (line 8289): trả mob về chỗ cũ, gắn "Ignored", quên mục tiêu nếu đó là mục tiêu gom
-- Thả mob khỏi cụm giữ: bỏ khoá Anchored (nếu đang khoá) rồi xoá khỏi danh sách held
BringState.release = function(m)
    BringState.held[m] = nil
    local hrp = m and m.Parent and m:FindFirstChild("HumanoidRootPart")
    if hrp and hrp.Anchored then hrp.Anchored = false end
end

BringState.drop = function(m)
    local hrp = m and m:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    BringState.release(m)
    hrp.CFrame = m.WorldPivot
    if not m:FindFirstChild("Ignored") then Instance.new("IntValue", m).Name = "Ignored" end
    BringState.watching[m] = nil
    if m == BringState.mob then BringState.mob, BringState.point = nil, nil end
    task.wait(0.3)
end

-- WatchGhostMob của vxeze (line 8290): mỗi mob chỉ một bộ đếm. Sau 2.2s mới trả mob về khi CẢ BA đúng:
--   máu không giảm, mob đã trôi quá 30 studs khỏi điểm gom hoặc có người khác ở gần.
--   Mob chưa bị đánh nhưng vẫn đứng yên ở điểm gom thì được giữ lại (bản cũ của hub trả về ngay khi máu không đổi).
BringState.watch = function(m)
    if BringState.watching[m] then return end
    local hum = m:FindFirstChildWhichIsA("Humanoid")
    local hrp = m:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end
    BringState.watching[m] = true
    local hp0, pos0 = hum.Health, hrp.Position
    task.spawn(function()
        task.wait(2.2)
        BringState.watching[m] = nil
        if not hrp.Parent or not BringIsAlive(m) then return end
        if m:FindFirstChild("Ignored") or not BringMobEnabled then return end
        if hum.Health < hp0 then return end
        if (hrp.Position - pos0).Magnitude <= 30 and IsNetworkOwner2(hrp) then return end
        BringState.drop(m)
    end)
end

local function BringMob(target)
    if not BringMobEnabled then return end
    if not target or not target.Parent then return end

    local char  = lp.Character
    local myHrp = char and char:FindFirstChild("HumanoidRootPart")
    local tHrp  = target:FindFirstChild("HumanoidRootPart")
    if not myHrp or not tHrp then return end

    -- Đổi mục tiêu: chọn lại điểm tập trung, xoá cờ Ignored (bnn line 6422-6431)
    -- (bnn sẽ lỗi nếu không tìm được spawn part; ở đây fallback gom quanh mob mục tiêu)
    if BringState.mob ~= target then
        BringState.mob = target
        local part = DetectPartMobBring(target.Name, target)
        BringState.point = part and part.CFrame or tHrp.CFrame
        for k in pairs(BringState.held) do BringState.release(k) end
        DeleteIgnoredMob()
    end

    -- Giãn nhịp: sau mỗi lượt gom, chờ ~0.1s mới gom tiếp (bnn DaBringMob, line 6432-6437)
    if BringState.cooling then
        if not BringState.resetQueued then
            BringState.resetQueued = true
            task.delay(0.1, function()
                BringState.cooling, BringState.resetQueued = false, false
            end)
        end
        return
    end

    local list = {}
    if not target:FindFirstChild("Ignored") then table.insert(list, target) end

    local count  = BringMobCount
    local radius = count > 2 and 350 or 200
    local point  = BringState.point
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do
            if m ~= target and m.Name == target.Name
                and not m:FindFirstChild("Ignored")
                and BringIsAlive(m)
                and IsNetworkOwner2(m.HumanoidRootPart)
                and (m.HumanoidRootPart.Position - point.Position).Magnitude <= radius
                and #list < count then
                table.insert(list, m)
            end
        end
    end

    -- Điều kiện chạy (bnn line 6459-6466)
    if not (point
        and (myHrp.Position - tHrp.Position).Magnitude <= 50
        and IsNetworkOwner2(myHrp)
        and #list >= 2) then
        return
    end

    for _, m in ipairs(list) do
        local mHrp = m:FindFirstChild("HumanoidRootPart")
        local mHum = m:FindFirstChildOfClass("Humanoid")
        if mHrp and mHum then
            SizePart(m)
            if not IsNetworkOwner2(mHrp) then
                -- có người khác gần mob này → trả về, đánh dấu bỏ qua (DropGhostMob của vxeze)
                BringState.drop(m)
            else
                local placed = point * CFrame.new(0, math.random(0, 2), math.random(0, 2))
                mHrp.CFrame = placed
                mHrp.AssemblyLinearVelocity  = Vector3.zero
                mHrp.AssemblyAngularVelocity = Vector3.zero
                BringState.held[m] = placed -- vòng Heartbeat bên dưới giữ mob ở đây, không cho bị văng
                BringState.watch(m)
            end
            BringState.cooling = true
        end
    end
end

-- HeldBringTarget của vxeze (line 8129): khi đang gom thì giữ nguyên con mục tiêu của cụm (còn sống, chưa Ignored,
-- cách mày <= 90 studs, đúng tên đang farm), không nhảy sang con khác nằm ngoài cụm. Hàm toàn cục để FindNearestMob
-- và GU.NearestMob (khai báo ở chỗ khác) gọi được.
function PhongHeldBringTarget(names)
    if not BringMobEnabled then return nil end
    local m = BringState.mob
    if not m or not m.Parent or not m:FindFirstChild("HumanoidRootPart") then return nil end
    local ok = type(names) == "table" and table.find(names, m.Name) ~= nil or m.Name == names
    if not ok or not BringIsAlive(m) or m:FindFirstChild("Ignored") then return nil end
    if lp:DistanceFromCharacter(m.HumanoidRootPart.Position) > 90 then return nil end
    return m
end

-- BringMobRaid của vxeze (line 19715): bản gom riêng cho raid. Điểm gom = chỗ con mục tiêu đang đứng (không dùng spawn part),
-- tối đa 2 con, bán kính 200, nhịp 0.1s, vị trí lệch ngẫu nhiên cả trái phải. Cùng cờ Bring Mob.
function BringMobRaid(target)
    if not BringMobEnabled or not target then return end
    local tHrp = target:FindFirstChild("HumanoidRootPart")
    if not tHrp then return end
    local R = BringState.raid
    if R.mob ~= target then
        R.mob, R.spot = target, tHrp.CFrame
        DeleteIgnoredMob()
    end
    if tick() - R.last < 0.1 then return end
    R.last = tick()
    local spot = R.spot
    local myHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not spot or not myHrp or not IsNetworkOwner2(myHrp) then return end
    if (myHrp.Position - tHrp.Position).Magnitude > 50 then return end
    local list = {}
    if not target:FindFirstChild("Ignored") then table.insert(list, target) end
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do
            if #list >= 2 then break end
            if m ~= target and m.Name == target.Name
                and not m:FindFirstChild("Ignored")
                and BringIsAlive(m)
                and IsNetworkOwner2(m.HumanoidRootPart)
                and (m.HumanoidRootPart.Position - spot.Position).Magnitude <= 200 then
                table.insert(list, m)
            end
        end
    end
    for _, m in ipairs(list) do
        SizePart(m)
        local mHrp = m:FindFirstChild("HumanoidRootPart")
        if mHrp and IsNetworkOwner2(mHrp) then
            local placed = spot * CFrame.new(math.random(-2, 2), math.random(0, 2), math.random(-2, 2))
            mHrp.CFrame = placed
            mHrp.AssemblyLinearVelocity  = Vector3.zero
            mHrp.AssemblyAngularVelocity = Vector3.zero
            BringState.held[m] = placed
        end
    end
end

-- GIỮ MOB KHÔNG BỊ VĂNG: đánh bằng M1 trái ác quỷ (đạn / vụ nổ) đẩy mob đã gom đi rất xa, vì client đang
-- điều khiển vật lý của mob. Mỗi khung hình: xoá vận tốc của mob đã gom; mob trôi khỏi điểm gom quá 6 studs
-- thì kéo về lại. Khi bật Lock Mob In Place thì khoá cứng (Anchored) tại điểm gom. Mob chết, bị cờ Ignored hoặc bị trả về
-- thì thả ra (bỏ Anchored). Tắt Bring Mob thì thả hết.
do
    local lastNoclip = 0
    game:GetService("RunService").Heartbeat:Connect(function()
        local held = BringState.held
        if not BringMobEnabled then
            for m in pairs(held) do BringState.release(m) end
            return
        end
        local doNoclip = tick() - lastNoclip > 0.5
        if doNoclip then lastNoclip = tick() end
        local lock = BringState.lock
        for m, cf in pairs(held) do
            local hrp = m.Parent and m:FindFirstChild("HumanoidRootPart")
            if not hrp or not BringIsAlive(m) or m:FindFirstChild("Ignored") then
                BringState.release(m)
            else
                hrp.AssemblyLinearVelocity  = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                if lock then
                    -- KHOÁ CỨNG: ghim đúng vị trí đã gom và Anchored, mob đứng im, không chạy, không bị đẩy
                    if (hrp.Position - cf.Position).Magnitude > 0.5 then hrp.CFrame = cf end
                    if not hrp.Anchored then hrp.Anchored = true end
                else
                    if hrp.Anchored then hrp.Anchored = false end
                    if (hrp.Position - cf.Position).Magnitude > 6 then hrp.CFrame = cf end
                end
                if doNoclip then pcall(SizePart, m) end
            end
        end
    end)
end

-- SimulationRadius (bnn line 21622): cho client quyền điều khiển mob ở xa.
-- Chỉ bật khi Bring Mob đang ON; executor không có sethiddenproperty thì bỏ qua.
game:GetService("RunService").RenderStepped:Connect(function()
    if BringMobEnabled and sethiddenproperty then
        pcall(sethiddenproperty, lp, "SimulationRadius", 5000)
    end
end)


-- =====================================================
-- NOCLIP LOOP — đọc getgenv().noclip, tắt CanCollide nhân vật
-- (trước đây chỉ set biến, không có loop nào đọc nên noclip không chạy)
-- =====================================================
game:GetService("RunService").Stepped:Connect(function()
    if not getgenv().noclip then return end
    local char = lp.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            part.CanCollide = false
        end
    end
end)

-- =====================================================
-- BAY — port từ Movement_core_extract.lua (file bay mới). Số dòng = dòng trong file gốc.
--   TweenManager.CancelTweenOnly / CancelCurrent  (14585-14868)
--   EnsureFloatForce + FloatForceCleanup          (15372-15385, 15391-15562)
--   RouteConfig                                   (15565-15606)
--   CharSpeedLimit                                (19236-19261)
--   PlayToTargetTween (mover từng bước)           (19276-19665)
--   toTarget                                      (19933-20288)
-- Bỏ qua: định tuyến tránh vật cản (RouteConfig.Enabled = false trong file gốc),
--   FastTween (risk), cổng/portal, Celestial Domain, lối vào
--   Temple of Time, Teleport Y, Dodge. (Submerged Island đã port ở khối SUBMERGED ISLAND phía dưới.)
-- =====================================================
local CollectionService = game:GetService("CollectionService")
local RunService        = game:GetService("RunService")
local VirtualInput      = game:GetService("VirtualInputManager")

-- RouteConfig (15565-15606)
local ROUTE = {
    StepMax                  = 18,  -- tối đa 18 studs mỗi Heartbeat
    SpeedFloor               = 120, -- cap tốc độ không giảm dưới mức này
    SnapDrift                = 40,  -- lệch > 40 studs coi là bị server kéo lại
    ProgressRetargetDistance = 8,   -- đích dời >= 8 studs thì reset theo dõi tiến độ
    FinalSettleTime          = 0.6, -- phải ở trong epsilon 0.6s mới kết thúc chuyến bay
}

-- File gốc ghi "cố định 190". Đổi bằng getgenv().TweenSpeed sau khi load;
-- cao hơn thì dễ bị rubberband (đây là chỗ bản FastTween (risk) bị giật).
getgenv().TweenSpeed = 190

local Flight = {
    co = nil, active = false, goal = nil, eps = 2.5,
    lastTP = 0, lastCF = nil,
    cap = 190, nextRaise = 0, -- getgenv().CharSpeed của bnn
}

-- Tag "Teleporting": gắn khi đang bay, tự gỡ sau 1.5s không gọi lại
local teleTagOn, teleTagUntil = false, 0
local function MarkTeleporting()
    teleTagUntil = tick() + 1.5
    pcall(function()
        if not CollectionService:HasTag(lp, "Teleporting") then
            CollectionService:AddTag(lp, "Teleporting")
            teleTagOn = true
        end
    end)
end
task.spawn(function()
    while task.wait(0.1) do
        if teleTagOn and tick() >= teleTagUntil then
            pcall(function() CollectionService:RemoveTag(lp, "Teleporting") end)
            teleTagOn = false
        end
    end
end)

-- EnsureFloatForce (15372-15385)
local function AddFloatForce(hrp)
    if hrp:FindFirstChild("FloatForce") then return end
    local bv     = Instance.new("BodyVelocity")
    bv.Name      = "FloatForce"
    bv.Velocity  = Vector3.zero
    bv.MaxForce  = Vector3.new(100000, 100000, 100000)
    bv.P         = 10000
    bv.Parent    = hrp
end

-- TweenManager.CancelTweenOnly: dừng chuyến bay, giữ nguyên FloatForce/collision
local function CancelFlightOnly()
    local co = Flight.co
    Flight.co, Flight.active, Flight.goal = nil, false, nil
    if co and coroutine.status(co) == "suspended" then
        pcall(coroutine.close, co)
    end
end

-- TweenManager.CancelCurrent: dừng bay + trả CanCollide + PlatformStand + xoá FloatForce
local function CancelFlight()
    CancelFlightOnly()
    pcall(function()
        local char = lp.Character
        if not char then return end
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = true end
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local ff  = hrp and hrp:FindFirstChild("FloatForce")
        if ff then ff:Destroy() end
    end)
end

-- FloatForceCleanup (15391-15562): mỗi RenderStepped
--   * thread bay đã chết mà vẫn còn đánh dấu → dọn
--   * còn FloatForce nhưng không bay và không farm → trả nhân vật về bình thường
RunService.RenderStepped:Connect(function()
    pcall(function()
        local char = lp.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if Flight.co and coroutine.status(Flight.co) == "dead" then
            CancelFlight()
            return
        end
        if hrp:FindFirstChild("FloatForce") and not Flight.active and not farmRunning then
            CancelFlight()
        end
    end)
end)

-- CharSpeedLimit (19236-19261): kẹp cap tốc độ trong [SpeedFloor, TweenSpeed]
local function CharSpeedLimit()
    local ts = tonumber(getgenv().TweenSpeed) or 190
    Flight.cap       = math.clamp(tonumber(Flight.cap) or ts, ROUTE.SpeedFloor, math.max(ts, ROUTE.SpeedFloor))
    Flight.nextRaise = tonumber(Flight.nextRaise) or 0
    return ts
end

-- PlayToTargetTween (19276-19665), nhánh không tránh vật cản (route 1 waypoint = đích).
-- Mỗi Heartbeat đặt nhân vật tiến 1 bước <= min(tốc độ, cap) * dt (tối đa 18 studs).
-- Đích đổi (mob di chuyển) thì cập nhật tại chỗ, không restart.
local function PlayToTarget(part, goalCF, eps)
    if not part or typeof(goalCF) ~= "CFrame" then return end
    local char = lp.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if not char or part.Parent ~= char or not hum or hum.Health <= 0 then return end

    -- thread chết mà vẫn còn đánh dấu active → dọn (19292-19298)
    if Flight.active and Flight.co and coroutine.status(Flight.co) == "dead" then
        CancelFlightOnly()
    end

    -- cùng đích trong 1 giây → giữ nguyên chuyến bay (19299-19305)
    if Flight.active and tick() - Flight.lastTP < 1 and goalCF == Flight.lastCF then return end

    -- đang bay: đổi đích tại chỗ (19306-19328)
    if Flight.active and Flight.co then
        Flight.goal  = goalCF
        Flight.eps   = tonumber(eps) or 2.5
        Flight.lastTP, Flight.lastCF = tick(), goalCF
        return
    end

    CancelFlightOnly()
    Flight.eps = tonumber(eps) or 2.5
    Flight.lastTP, Flight.lastCF = tick(), goalCF
    Flight.goal, Flight.active = goalCF, true

    local co
    co = coroutine.create(function()
        local ok, err = pcall(function()
            local u              = part.Position            -- vị trí kế hoạch (bnn: position)
            local lastTarget     = Flight.goal
            local waypoint       = lastTarget.Position
            local planned        = (waypoint - u).Magnitude -- khoảng cách kế hoạch → waypoint
            local best, lastProgress, progressing = math.huge, tick(), true
            local progressTarget = waypoint
            local prevDist, prevPos
            local settleSince

            while Flight.co == co and Flight.active do
                local c2 = lp.Character
                local h2 = c2 and c2:FindFirstChildOfClass("Humanoid")
                if c2 ~= char or part.Parent ~= c2 or not h2 or h2.Health <= 0 or part.Anchored then
                    break
                end

                local dt = RunService.Heartbeat:Wait()
                if Flight.co ~= co or not Flight.active or part.Parent ~= char then break end

                local tweenSpeed = CharSpeedLimit()
                local actual     = part.Position

                -- Đích đổi: cập nhật waypoint; dời >= 8 studs thì reset theo dõi tiến độ (19408-19420)
                if Flight.goal ~= lastTarget then
                    local newPos = Flight.goal.Position
                    if (newPos - lastTarget.Position).Magnitude > 0.5 then settleSince = nil end
                    if (newPos - progressTarget).Magnitude >= ROUTE.ProgressRetargetDistance then
                        best, lastProgress = math.huge, tick()
                        progressTarget = newPos
                        prevDist, progressing = nil, true
                    end
                    lastTarget, waypoint = Flight.goal, newPos
                    planned = (waypoint - u).Magnitude
                end

                -- Kế hoạch đã chạm waypoint: phải ở trong epsilon 0.6s mới kết thúc (19424-19447)
                if planned <= Flight.eps then
                    if (lastTarget.Position - actual).Magnitude <= Flight.eps then
                        settleSince = settleSince or tick()
                        if tick() - settleSince >= ROUTE.FinalSettleTime then break end
                    else
                        -- vị trí thật chưa tới (bị kéo lại) → đồng bộ lại theo vị trí thật
                        u, settleSince = actual, nil
                    end
                end

                local dist = (waypoint - actual).Magnitude -- khoảng cách thật tới waypoint

                -- theo dõi tiến độ: 2.5s không tiến thêm 5 studs thì tắt kiểm tra rubberband
                if dist < best - 5 then
                    best, lastProgress = dist, tick()
                elseif tick() - lastProgress > 2.5 then
                    progressing = false
                end

                -- rubberband (19600-19620): đang xa ra > 40 studs so với lần trước → giảm cap x0.7
                if progressing and prevPos and prevDist and dist > prevDist + ROUTE.SnapDrift then
                    Flight.cap       = math.max(Flight.cap * 0.7, ROUTE.SpeedFloor)
                    Flight.nextRaise = tick() + 3
                    u = actual
                elseif progressing and prevPos and (actual - prevPos).Magnitude > ROUTE.SnapDrift then
                    u = actual
                end

                -- bước tiến (19625-19650)
                local vec  = waypoint - u
                local left = vec.Magnitude
                local step = math.min(math.min(tweenSpeed, Flight.cap) * dt, ROUTE.StepMax)
                if left > step and tick() >= Flight.nextRaise then
                    Flight.cap       = math.min(Flight.cap * 1.08, tweenSpeed)
                    Flight.nextRaise = tick() + 1.5
                end
                if left <= step or left <= 0.05 then
                    u = waypoint
                else
                    u = u + vec / left * step
                end
                planned = (waypoint - u).Magnitude

                MarkTeleporting()
                getgenv().noclip = true
                part.CFrame = CFrame.new(u)
                part.AssemblyLinearVelocity  = Vector3.zero
                part.AssemblyAngularVelocity = Vector3.zero
                prevDist, prevPos = dist, u
            end

            -- Tới nơi thì đặt đúng CFrame đích (có hướng xoay) (19655-19660)
            if Flight.co == co and Flight.active and part.Parent == lp.Character
                and (Flight.goal.Position - part.Position).Magnitude <= Flight.eps then
                part.CFrame = Flight.goal
                part.AssemblyLinearVelocity  = Vector3.zero
                part.AssemblyAngularVelocity = Vector3.zero
            end
        end)
        if not ok then warn("[Flight] " .. tostring(err)) end
        if Flight.co == co then Flight.co, Flight.active, Flight.goal = nil, false, nil end
    end)

    Flight.co = co
    local started, err = coroutine.resume(co)
    if not started then
        warn("[Flight] " .. tostring(err))
        CancelFlightOnly()
    end
end

-- =====================================================
-- SUBMERGED ISLAND — port từ Submerged_Island_Farm_extract.lua (mục 3, trích từ toTarget dòng 19971-20076 của file gốc).
-- Đảo ngầm chỉ vào/ra được qua NPC tàu ngầm, bay thẳng xuống nước sẽ kẹt dưới biển:
--   đích nằm trong đảo, mình ở ngoài → bay tới NPC tàu ngầm trên mặt biển, tới < 8 studs thì
--       RF/SubmarineWorkerSpeak "TravelToSubmergedIsland" + SetLastSpawnPoint "SubmergedIsland"
--   mình ở trong đảo, đích ở ngoài   → bay tới NPC dưới đáy, tới < 8 studs thì
--       RF/SubmarineTransportation "GetAvailableLocations" rồi "InitiateTeleport" "Tiki Outpost"
-- Chỉ chạy ở Sea 3 (CheckPlaceId). Vùng đảo = Mesh.Scale.X / 2 + 8 quanh part Locations["Submerged Island"].
-- Trả true nếu nhịp này đã xử lý di chuyển (BnnToTarget bỏ qua bay thường). Global để không ăn thêm biến local.
-- Khác file gốc: PlayToTarget của hub (tốc độ theo getgenv().TweenSpeed, không dùng 350); gọi remote cách nhau >= 3s.
-- =====================================================
do
    local SEA3_IDS  = { 7449423635, 100117331123089 }
    local ENTRY_CF  = CFrame.new(-16269.4082, 23.9799957, 1371.66235)  -- NPC tàu ngầm trên mặt biển (gần Tiki Outpost)
    local EXIT_CF   = CFrame.new(11427.9189, -2156.36401, 9726.24023)  -- NPC tàu ngầm dưới đảo ngầm
    local lastCallAt = 0

    local function IslandZone()
        local origin = workspace:FindFirstChild("_WorldOrigin")
        local locs   = origin and origin:FindFirstChild("Locations")
        local island = locs and locs:FindFirstChild("Submerged Island")
        if not (island and island:IsA("BasePart")) then return nil end
        local mesh = island:FindFirstChild("Mesh")
        if not (mesh and mesh:IsA("DataModelMesh")) then return nil end
        return island.Position, mesh.Scale.X / 2 + 8
    end

    function PhongSubmergedStep(hrp, P)
        if not table.find(SEA3_IDS, game.PlaceId) then return false end
        local center, radius = IslandZone()
        if not center then return false end

        local targetIn = (P.Position - center).Magnitude <= radius
        local playerIn = (hrp.Position - center).Magnitude <= radius
        if targetIn == playerIn then return false end

        local RS = game:GetService("ReplicatedStorage")
        local net = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
        if not net then return false end

        if targetIn then
            -- VÀO đảo
            if (ENTRY_CF.Position - hrp.Position).Magnitude >= 8 then
                PlayToTarget(hrp, ENTRY_CF, 8)
                return true
            end
            if tick() - lastCallAt >= 3 then
                lastCallAt = tick()
                CancelFlightOnly()
                pcall(function()
                    net:FindFirstChild("RF/SubmarineWorkerSpeak"):InvokeServer("TravelToSubmergedIsland")
                end)
                pcall(function()
                    RS.Remotes.CommF_:InvokeServer("SetLastSpawnPoint", "SubmergedIsland")
                end)
            end
            return true
        end

        -- RA khỏi đảo
        if (EXIT_CF.Position - hrp.Position).Magnitude >= 8 then
            PlayToTarget(hrp, EXIT_CF, 8)
            return true
        end
        if tick() - lastCallAt >= 3 then
            lastCallAt = tick()
            CancelFlightOnly()
            local transport = net:FindFirstChild("RF/SubmarineTransportation")
            pcall(function() transport:InvokeServer("GetAvailableLocations") end)
            pcall(function() transport:InvokeServer("InitiateTeleport", "Tiki Outpost") end)
        end
        return true
    end
end

-- toTarget (19933-20288)
-- precise = true  → chỉ snap khi cách < 8 studs, xa hơn thì bay từng bước
-- precise = false → snap luôn nếu cách < 50 studs, xa hơn thì bay từng bước
local function BnnToTarget(P, precise, instant)
    if typeof(P) ~= "CFrame" then return end
    local char = lp.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    -- Đang ngồi: nhảy ra khỏi ghế (19945-19962)
    if hum.Sit then
        CancelFlight()
        task.wait(0.1)
        getgenv().noclip = false
        pcall(function()
            VirtualInput:SendKeyEvent(true,  Enum.KeyCode.Space, false, game)
            task.wait()
            VirtualInput:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
        end)
        task.wait(0.1)
        local fx = hrp:FindFirstChild("EffectsSY")
        if fx then fx:Destroy() end
        hum.Jump = true
        task.wait(0.1)
        hrp.CFrame = hrp.CFrame * CFrame.new(0, 10, 0)
        return
    end

    AddFloatForce(hrp)
    getgenv().noclip = true

    -- Setting Farm (toTarget của banana): Teleport Y khi máu thấp (cờ G) và né skill quái (ReadyToDodge)
    --   máu < "% Health Player" → bay lên Distance Teleport Y, máu > 80% thì quay lại; né skill → cộng 200 studs Y
    local SF = getgenv().PhongSF
    if SF then
        if SF.teleportY then
            local ratio = hum.Health / math.max(hum.MaxHealth, 1)
            if ratio < (tonumber(SF.hpPct) or 40) / 100 then
                SF.lowHP = true
            elseif ratio > 0.8 then
                SF.lowHP = false
            end
        else
            SF.lowHP = false
        end
        if getgenv().ReadyToDodge then
            P = P * CFrame.new(0, 200, 0)
        elseif SF.lowHP then
            P = P * CFrame.new(0, tonumber(SF.distY) or 800, 0)
        end
    end

    -- instant = true (né skill Sea Event): dịch chuyển thẳng tới đích, không bay từng bước (bay chậm thì dính skill)
    if instant then
        CancelFlightOnly()
        MarkTeleporting()
        hrp.CFrame = P
        return
    end

    -- Đảo ngầm (Submerged Island): vào/ra phải đi qua NPC tàu ngầm, không được bay thẳng xuống nước
    if PhongSubmergedStep(hrp, P) then return end

    -- Use Portal Teleport (banana toTarget line 20077-20097): đích cách xa >= 3000 studs mà có điểm portal trong 3000 studs
    -- quanh đích thì dùng trái Portal-Portal nhảy tới điểm đó rồi mới bay tiếp. Không dùng khi đang né skill / bay Y vì máu thấp.
    if SF and SF.usePortal and SF.PortalTeleport and not SF.lowHP and not getgenv().ReadyToDodge then
        if SF.PortalTeleport(P, hrp) then return end
    end

    -- Gần đích thì snap thẳng (file gốc: ngưỡng 50, hoặc 8 khi precise)
    if (P.Position - hrp.Position).Magnitude < (precise and 8 or 50) then
        CancelFlightOnly()
        MarkTeleporting()
        hrp.CFrame = P
        return
    end

    -- Teleport Gravity: chỉ khi đang CẦM trái Gravity và chiêu F sẵn sàng. Thay vì bay từng bước tới đích xa,
    -- gán thẳng CFrame cho nhân vật rồi NGAY LẬP TỨC bấm F của trái Gravity. Không đủ điều kiện thì bay như bình thường.
    if SF and SF.teleportGravity then
        local tool = char:FindFirstChild("Gravity-Gravity")
        if tool and tool:IsA("Tool") and SkillApi.SkillFrameOf and tick() - (SF.gravLast or 0) > 0.25 then
            local frame = SkillApi.SkillFrameOf(tool)
            local fKey  = frame and frame:FindFirstChild("F")
            if fKey and SkillApi.IsReady(fKey) then
                SF.gravLast = tick()
                CancelFlightOnly()
                MarkTeleporting()
                hrp.CFrame = P
                SkillApi.TapKey("F")
                return
            end
        end
    end

    -- dưới mặt nước nông thì nâng lên 20
    if hrp.Position.Y < -60 and hrp.Position.Y > -100 then
        hrp.CFrame = hrp.CFrame * CFrame.new(0, 20, 0)
    end

    if (P.Position - hrp.Position).Magnitude < 3 then
        CancelFlightOnly()
        hrp.CFrame = P
        return
    end
    PlayToTarget(hrp, P, nil)
end

-- =====================================================
-- SETTING FARM bổ sung — port từ tab "Setting Farm" của banana (DevxBananaCat line 6498-6780)
-- Toàn bộ nằm trong do-block và dùng bảng getgenv().PhongSF để không thêm biến local (hub sát giới hạn 200).
-- Đã có sẵn ở hub, không thêm lại: Select Weapon, Attack No Animation, Auto Click, Bring Mob, Bring Mob Count,
--   Time Hop Server (nằm ở tab Status).
-- Chưa port (hub chưa có tính năng mà các setting này điều khiển):
--   Kill Aura Only Raid And Volcano + Time Delay Kill (chỉ dùng trong farm Raid và Volcano của banana),
--   Reset Teleport [Beta] (file banana đã gửi không có mục này). Use Portal Teleport đã port ở bản này.
-- =====================================================
do
    local SF = getgenv().PhongSF or {}
    getgenv().PhongSF = SF
    SF.run = SF.run or {}
    if SF.teleportY == nil then SF.teleportY = false end
    SF.hpPct = SF.hpPct or 40
    SF.distY = SF.distY or 800
    SF.lowHP = false

    -- chạy fn mỗi `interval` giây khi SF[key] còn bật; token SF.run[key] chặn tạo trùng vòng lặp
    local function Run(key, on, interval, fn)
        SF[key] = on == true
        if not SF[key] or SF.run[key] then return end
        SF.run[key] = true
        task.spawn(function()
            while SF[key] and not Window.Destroyed do
                pcall(fn)
                task.wait(interval)
            end
            SF.run[key] = nil
        end)
    end

    local function HasChild(name)
        local char, bp = lp.Character, lp:FindFirstChildOfClass("Backpack")
        return (char and char:FindFirstChild(name)) or (bp and bp:FindFirstChild(name))
    end

    local function NearestEnemy(range)
        local enemies = workspace:FindFirstChild("Enemies")
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not enemies or not hrp then return nil end
        local best, bestDist = nil, range
        for _, m in ipairs(enemies:GetChildren()) do
            local h, r = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health > 0 then
                local d = (r.Position - hrp.Position).Magnitude
                if d < bestDist then best, bestDist = m, d end
            end
        end
        return best
    end

    -- =====================================================
    -- SETTING FARM — một section duy nhất, xếp đúng thứ tự tab "Setting Farm" của banana (DevxBananaCat line 6498-6790):
    --   Select Weapon → Attack No Animation → [Kill Aura Only Raid/Volcano, Time Delay Kill: hub chưa có] → Auto Click →
    --   Kill Aura With DragonStorm → Buso → Observation → V4 → V3 → Auto Dodge Skill Mobs → Teleport Y if low health →
    --   % Health Player → Distance Teleport Y → Tween Safe if have Items → [Time Hop Server: nằm ở tab Status] →
    --   Use Portal Teleport → Bring Mob Count → Bring Mob → [Reset Teleport: chưa có] → Speed Tween
    -- Dòng nào ngoặc [] là mục banana có mà hub không có. Mục chỉ có ở hub (nhãn, AOE Range) đứng liền sau mục liên quan.
    -- =====================================================
    local SFSection = SettingFarmTab:CreateSection("Setting Farm")

    SelectedWeapon = SFSection:CreateSelectionBox({
        Name = "Select Weapon",
        Options = { "Melee", "Sword", "Blox Fruit" },
        Placeholder = "Choose weapon category",
        Height = 90,
    })

    local SelectedWeaponLabel = SFSection:CreateLabel({
        Name = "Choose which weapon category the farm should equip.",
    })

    SFSection:CreateToggle({
        Name     = "Attack No Animation",
        Default  = true,
        Callback = function(enabled)
            AttackNoAnimation = enabled == true
            Window:Notify({
                Title   = "PhongdzHub",
                Content = AttackNoAnimation and "Attack No Animation ON" or "Attack No Animation OFF (animation on)",
                Duration = 2,
            })
        end,
    })

    -- Hai mục này chỉ LƯU cờ vào getgenv().PhongSF (SF.killAuraOnlyRaid / SF.delayKill), giống banana lưu vào Settings.
    -- Hub chưa có farm Raid/Volcano nào đọc chúng, nên bật chưa đổi hành vi cho tới khi vòng Raid/Volcano đọc các cờ này.
    SF.delayKill = SF.delayKill or 5
    SFSection:CreateToggle({
        Name = "Kill Aura Only Volcano", Default = false,
        Callback = function(on) SF.killAuraOnlyRaid = on == true end,
    })
    SFSection:CreateSlider({
        Name = "Time Delay Kill", Min = 0, Max = 5, Default = 5,
        Callback = function(v) SF.delayKill = v end,
    })

    SFSection:CreateToggle({
        Name     = "Auto Click M1",
        Default  = false,
        Callback = function(enabled)
            autoClickRunning = enabled == true

            if autoClickThread then
                pcall(task.cancel, autoClickThread)
                autoClickThread = nil
            end

            if autoClickRunning then
                autoClickThread = task.spawn(function()
                    while autoClickRunning do
                        task.wait() -- giống bnn: mỗi frame, không delay thêm
                        pcall(function()
                            local range = getgenv().AutoClickRange or 80

                            -- Chưa cầm gì thì equip vũ khí đã chọn (đã cầm tay gì thì giữ nguyên)
                            local char = lp.Character
                            if char and not char:FindFirstChildOfClass("Tool") then
                                EquipSelectedWeapon()
                            end

                            if GetHeldFruit() then
                                local hits = AttackAOE(range)
                                if not hits then return end
                                UseFruitM1(hits[1][1])
                            else
                                AttackFunctionSuper(range)
                            end
                        end)
                    end
                end)

                AutoClickLabel:Set("Click M1: 🟢 ON | AOE " .. (getgenv().AutoClickRange or 80) .. " studs")
                Window:Notify({ Title = "PhongdzHub", Content = "Auto Click M1 ON 👊", Duration = 2 })
            else
                AutoClickLabel:Set("Click M1: ⚫ OFF")
                Window:Notify({ Title = "PhongdzHub", Content = "Auto Click M1 OFF", Duration = 2 })
            end
        end,
    })
    AutoClickLabel = SFSection:CreateLabel({
        Name = "Click M1: ⚫ OFF",
    })

    SFSection:CreateSlider({
        Name     = "AOE Range (studs)",
        Min      = 10,
        Max      = 80,
        Default  = 80,
        Callback = function(v)
            getgenv().AutoClickRange = v
            AutoClickLabel:Set(
                autoClickRunning
                and ("Click M1: 🟢 ON | AOE " .. v .. " studs")
                or  ("Click M1: ⚫ OFF | AOE " .. v .. " studs")
            )
        end,
    })

    -- Kill Aura With DragonStorm + Fast (RISK) (banana line 23132-23190): cả hai dùng chung một vòng đánh,
    -- bản Fast chạy mỗi frame (task.wait()), bản thường chạy chậm hơn. Bật cả hai thì chỉ bản Fast bắn, tránh bắn đôi.
    function SF.DragonAuraStep(fast)
        if not fast and SF.dragonAuraFast then return end
        local spam = getgenv().PhongSpamDragonstorm
        if not spam or not (lp.Character and lp.Character:FindFirstChild("Dragonstorm")) then return end
        local mob = NearestEnemy(150)
        local part = mob and (mob.PrimaryPart or mob:FindFirstChild("HumanoidRootPart"))
        if part then spam(part) end
    end

    SFSection:CreateToggle({
        Name = "Kill Aura With DragonStorm", Default = false,
        Callback = function(on)
            Run("dragonAura", on, 0.05, function() SF.DragonAuraStep(false) end)
        end,
    })

    SFSection:CreateToggle({
        Name = "Fast Kill Aura Dragon Storm (RISK)", Default = false,
        Callback = function(on)
            Run("dragonAuraFast", on, 0, function() SF.DragonAuraStep(true) end)
        end,
    })

    -- Buso (banana 6589-6606): thiếu cả _BusoLayer1 lẫn HasBuso thì bật lại. Chạy mỗi 0.5s nên hồi sinh xong bật lại ngay.
    function SF.BusoStep()
        local char = lp.Character
        if not char then return end
        local hasLayer = false
        for _, c in ipairs(char:GetChildren()) do
            if string.match(c.Name, "_BusoLayer1") then hasLayer = true break end
        end
        if not hasLayer and not char:FindFirstChild("HasBuso") then
            CommF:InvokeServer("Buso")
            task.wait(1)
        end
    end

    SFSection:CreateToggle({
        Name = "Auto Turn On Buso", Default = true,
        Callback = function(on) Run("buso", on, 0.5, SF.BusoStep) end,
    })
    -- Toggle mặc định BẬT nhưng thư viện UI không gọi Callback lúc tạo, nên trước đây vòng lặp không chạy
    -- cho tới khi bấm tắt rồi bật lại. Khởi động luôn vòng Buso ở đây (reset token để chạy lại được khi execute lần nữa).
    SF.run.buso = nil
    Run("buso", true, 0.5, SF.BusoStep)

    SFSection:CreateToggle({
        Name = "Auto Turn On Observation", Default = false,
        Callback = function(on)
            Run("observation", on, 1, function()
                local blur = game:GetService("Lighting"):FindFirstChild("Blur")
                if blur and not blur.Enabled then
                    VirtualInput:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                    task.wait()
                    VirtualInput:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                    task.wait(3)
                end
            end)
        end,
    })

    SFSection:CreateToggle({
        Name = "Auto Turn On V4", Default = false,
        Callback = function(on)
            Run("v4", on, 1, function()
                local char = lp.Character
                local energy = char and char:FindFirstChild("RaceEnergy")
                local transformed = char and char:FindFirstChild("RaceTransformed")
                if not energy or energy.Value < 1 or not transformed or transformed.Value then return end
                local tool = lp.Backpack:FindFirstChild("Awakening") or char:FindFirstChild("Awakening")
                if tool and tool:FindFirstChild("RemoteFunction") then
                    tool.RemoteFunction:InvokeServer(true)
                end
            end)
        end,
    })

    SFSection:CreateToggle({
        Name = "Auto Turn On V3", Default = false,
        Callback = function(on)
            Run("v3", on, 1, function()
                game:GetService("ReplicatedStorage").Remotes.CommE:FireServer("ActivateAbility")
                task.wait(2)
            end)
        end,
    })

    -- Né skill quái (banana line 6666-6694): quái trong tầm 250 studs tạo BodyGyro / BodyPosition /
    -- KiBlastFireShort thì bật ReadyToDodge tới khi vật đó biến mất (tối đa 14s) → BnnToTarget cộng 200 studs Y
    local dodgeConn
    SFSection:CreateToggle({
        Name = "Auto Dodge Skill Mobs", Default = false,
        Callback = function(on)
            SF.dodge = on == true
            if dodgeConn then dodgeConn:Disconnect() dodgeConn = nil end
            if not SF.dodge then getgenv().ReadyToDodge = false SF.dodging = false return end
            local enemies = workspace:WaitForChild("Enemies", 10)
            if not enemies then return end
            dodgeConn = enemies.DescendantAdded:Connect(function(obj)
                if not SF.dodge or SF.dodging then return end
                local n = obj.Name
                if n ~= "BodyGyro" and n ~= "BodyPosition" and n ~= "KiBlastFireShort" then return end
                local mob = obj.Parent and obj.Parent.Parent
                if not mob or mob.Parent ~= enemies then return end
                local root = mob:FindFirstChild("HumanoidRootPart")
                if not root or lp:DistanceFromCharacter(root.Position) > 250 then return end
                SF.dodging = true
                getgenv().ReadyToDodge = true
                local t0 = tick()
                repeat task.wait() until not obj or not obj.Parent or tick() - t0 > 14
                if tick() - t0 < 2 then task.wait(0.5) end
                SF.dodging = false
                getgenv().ReadyToDodge = false
            end)
        end,
    })

    SFSection:CreateToggle({
        Name = "Teleport Y if low health", Default = false,
        Callback = function(on) SF.teleportY = on == true if not SF.teleportY then SF.lowHP = false end end,
    })

    SFSection:CreateSlider({
        Name = "% Health Player", Min = 0, Max = 100, Default = 40,
        Callback = function(v) SF.hpPct = v end,
    })

    SFSection:CreateSlider({
        Name = "Distance Teleport Y", Min = 0, Max = 10000, Default = 800,
        Callback = function(v) SF.distY = v end,
    })

    -- Tween Safe if have Items (banana line 6719-6746): cầm Fist of Darkness / God's Chalice thì bay về chỗ an toàn,
    -- trừ khi đang đánh Darkbeard hoặc đang summon Darkbeard bằng Fist (đọc cờ Stack Farm qua getgenv().PhongST)
    SFSection:CreateToggle({
        Name = "Tween Safe if have Items", Default = false,
        Callback = function(on)
            Run("tweenSafe", on, 0.25, function()
                local ST = getgenv().PhongST or {}
                local enemies = workspace:FindFirstChild("Enemies")
                local dark = enemies and enemies:FindFirstChild("Darkbeard")
                local dh = dark and dark:FindFirstChildOfClass("Humanoid")
                if dh and dh.Health > 0 and ST.attackDark then return end
                local hasFist = HasChild("Fist of Darkness")
                if hasFist and ST.summonDark then return end
                if hasFist or HasChild("God's Chalice") then
                    if game.PlaceId == 4442272183 or game.PlaceId == 79091703265657 then
                        BnnToTarget(CFrame.new(-385.250916, 73.0458984, 297.388397))
                    else
                        BnnToTarget(CFrame.new(-12463, 374, -7523))
                    end
                end
            end)
        end,
    })

    -- =====================================================
    -- USE PORTAL TELEPORT — port từ banana: Runtime.data6 (bảng điểm portal, line 14869-14935),
    -- Runtime.handler (kiểm tra skill C sẵn sàng, line 14973), Runtime.handler2 (bấm C rồi chọn điểm trong Gateway, line 15007),
    -- khối trong toTarget (line 20077-20097). Chỉ chạy khi có trái Portal-Portal level > 200.
    -- =====================================================
    SF.portalPoints = {
        Sea1 = {
            Colosseum = Vector3.new(-2143.4133, 152.07433, -3025.5461),
            Desert = Vector3.new(1330.683, 103.55368, 4489.306),
            Fountain = Vector3.new(5420.3364, 431.04068, 4396.387),
            Jungle = Vector3.new(-1340.2195, 136.02054, -101.374214),
            ["Marine Fortress"] = Vector3.new(-5180.2383, 281.34344, 4383.0317),
            ["Middle Town"] = Vector3.new(-703.1675, 9.5518875, 1575.1864),
            ["Pirate Village"] = Vector3.new(-807.6621, 27.802052, 4119.3013),
            Prison = Vector3.new(5270.5693, 163.50847, 844.7282),
            Sky = Vector3.new(-4808.769, 721.32635, -2668.8179),
            Snow = Vector3.new(1394.464, 39.044888, -1321.639),
            ["Starter Island"] = Vector3.new(1038.2997, 112.136505, 1287.8345),
            ["Starter Marine"] = Vector3.new(-3096.5193, 231.44356, 2087.5193),
            Underwater = Vector3.new(61147.977, 20.57084, 1366.0984),
            ["Upper Sky"] = Vector3.new(-7950.0366, 5815.6846, -1968.3374),
            Volcano = Vector3.new(-5513.9785, 64.494316, 8577.4),
        },
        Sea2 = {
            Cafe = Vector3.new(-382, 74, 356),
            Colosseum = Vector3.new(-1836, 46, 1642),
            ["Dark Arena"] = Vector3.new(3948, 13, -3479),
            ["Docks 1"] = Vector3.new(-923, 8, 1810),
            ["Docks 2"] = Vector3.new(-13, 39, 2708),
            ["Docks 3"] = Vector3.new(-1944, 9, -2594),
            ["Docks 4"] = Vector3.new(-5798, 1, -5021),
            Doghouse = Vector3.new(-1984, 125, -82),
            Graveyard = Vector3.new(-5710, 126, -775),
            ["Haunted Ship"] = Vector3.new(937, 125, 32879),
            Lab = Vector3.new(-5542, 335, -5924),
            Lava = Vector3.new(-5280, 7, -5618),
            Mansion = Vector3.new(-494, 339, 593),
            Raid = Vector3.new(-6503, 251, -4495),
            Remote = Vector3.new(4766, 8, 2911),
            Skull = Vector3.new(-2956.2434, 123.39932, -9981.069),
            Snow = Vector3.new(1210, 429, -4663),
            ["Winter Castle"] = Vector3.new(5544.718, 60.139385, -6359.089),
        },
        Sea3 = {
            ["Cake Land"] = Vector3.new(-2098.9705, 76.39494, -12128.359),
            ["Chocolate Land"] = Vector3.new(379.13962, 130.206, -12720.84),
            ["Great Tree"] = Vector3.new(4345.0938, 575.0524, -6159.0044),
            ["Haunted Castle"] = Vector3.new(-9515.001, 149.18877, 5534.0503),
            ["Hydra Arena"] = Vector3.new(5020.946, 174.08646, -2011.185),
            ["Hydra Town"] = Vector3.new(5288.6216, 1011.6528, 392.4297),
            ["Ice Cream Land"] = Vector3.new(-917.5485, 63.364143, -10858.696),
            ["Peanut Land"] = Vector3.new(-2037.8002, 13.651118, -9948.202),
            Port = Vector3.new(-342.43436, 23.831549, 5547.3457),
            ["Sea Castle"] = Vector3.new(-5502.1787, 323.6709, -2863.4617),
            ["Tiki Outpost"] = Vector3.new(-16456.463, 530.25195, 436.2318),
            ["Turtle Center"] = Vector3.new(-12007.9795, 339.1555, -9178.58),
            ["Turtle Entrance"] = Vector3.new(-10163.965, 340.29028, -8320.768),
            ["Turtle Mansion"] = Vector3.new(-12538.422, 339.3936, -7817.071),
            ["Turtle Mountain"] = Vector3.new(-12856.613, 852.7536, -10715.23),
        },
    }

    -- Runtime.handler của banana: trả true khi skill C của Portal-Portal sẵn sàng; chưa cầm thì equip rồi trả false
    function SF.PortalReady()
        local data = lp:FindFirstChild("Data")
        local fruit = data and data:FindFirstChild("DevilFruit")
        if not fruit then return false end
        if fruit.Value ~= "Portal-Portal" then return false end
        local pg = lp:FindFirstChild("PlayerGui")
        local main = pg and pg:FindFirstChild("Main")
        local skills = main and main:FindFirstChild("Skills")
        local c = skills and skills:FindFirstChild(fruit.Value)
        c = c and c:FindFirstChild("C")
        if c and c:IsA("Frame") then
            local cooldown = c:FindFirstChild("Cooldown")
            local title = c:FindFirstChild("Title")
            if not cooldown or not title then return false end
            local ready = title.TextColor3 == Color3.new(1, 1, 1)
            if ready then
                ready = cooldown.Size == UDim2.new(0, 0, 1, -1)
                if not ready then
                    return cooldown.Size == UDim2.new(1, 0, 1, -1)
                end
            end
            return ready
        end
        local tool = HasChild("Portal-Portal")
        if not tool then return false end
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:EquipTool(tool) end
        return false
    end

    -- Runtime.handler2 của banana: equip trái, bấm C mở Gateway, bấm đúng nút của điểm đến (chờ Gateway tối đa 3s)
    function SF.PortalUse(name)
        local tool = HasChild("Portal-Portal")
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if not tool or not hum or type(getconnections) ~= "function" then return false end
        hum:EquipTool(tool)
        local main = lp.PlayerGui:FindFirstChild("Main")
        local gateway = main and main:FindFirstChild("Gateway")
        if not gateway then return false end
        VirtualInput:SendKeyEvent(true, Enum.KeyCode.C, false, game)
        VirtualInput:SendKeyEvent(false, Enum.KeyCode.C, false, game)
        local untilT = tick() + 3
        repeat task.wait(0.1) until gateway.Visible or tick() > untilT
        if not gateway.Visible then return false end
        local content = gateway:FindFirstChild("MainContent")
        local list = content and content:FindFirstChild("ScrollingFrame")
        local btn = list and list:FindFirstChild(tostring(name))
        if not (btn and btn.MouseButton1Click) then return false end
        for _, conn in pairs(getconnections(btn.MouseButton1Click)) do
            pcall(function() conn.Function() end)
        end
        return true
    end

    -- Khối trong toTarget: trả true nếu đã dùng portal (caller kết thúc lượt bay này, lượt sau bay tiếp từ điểm mới).
    -- Khác banana: thử các điểm portal gần ĐÍCH nhất trước (banana duyệt thứ tự pairs tùy ý), có khóa chống 2 luồng gọi cùng lúc.
    function SF.PortalTeleport(P, hrp)
        if SF.portalBusy then return true end
        local tool = HasChild("Portal-Portal")
        local lvl = tool and tool:FindFirstChild("Level")
        if not lvl or lvl.Value <= 200 then return false end
        local dist = (P.Position - hrp.Position).Magnitude
        if dist < 3000 then return false end
        local points = SF.portalPoints[workspace:GetAttribute("MAP")]
        if not points then return false end

        local list = {}
        for name, pos in pairs(points) do
            local d = (P.Position - pos).Magnitude
            if d <= 3000 then list[#list + 1] = { name = name, pos = pos, d = d } end
        end
        if #list == 0 then return false end
        if not SF.PortalReady() then return false end
        table.sort(list, function(a, b) return a.d < b.d end)

        SF.portalBusy = true
        local used = false
        pcall(function()
            for _, it in ipairs(list) do
                getgenv().noclip = true
                CancelFlightOnly()
                if SF.PortalUse(it.name) then
                    local untilT = tick() + 5
                    while true do
                        task.wait(0.2)
                        local r = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                        if (r and (r.Position - it.pos).Magnitude < 500) or tick() > untilT then break end
                    end
                    used = true
                    return
                end
            end
        end)
        SF.portalBusy = false
        return used
    end

    SFSection:CreateToggle({
        Name = "Use Portal Teleport", Default = false,
        Callback = function(on) SF.usePortal = on == true end,
    })

    -- Teleport Gravity: đang cầm trái Gravity thì di chuyển bằng cách gán CFrame rồi bấm F ngay (xem BnnToTarget)
    SFSection:CreateToggle({
        Name = "Teleport Gravity", Default = false,
        Callback = function(on) SF.teleportGravity = on == true end,
    })

    SFSection:CreateSlider({
        Name     = "Bring Mob Count",
        Min      = 2,
        Max      = 6,
        Default  = 2,
        Callback = function(v)
            BringMobCount = math.max(2, math.floor(v))
        end,
    })

    SFSection:CreateToggle({
        Name     = "Bring Mob",
        Default  = false,
        Callback = function(enabled)
            BringMobEnabled = enabled == true
            if not BringMobEnabled then
                BringState.mob, BringState.point = nil, nil
                pcall(DeleteIgnoredMob)
            end
            Window:Notify({
                Title   = "PhongdzHub",
                Content = BringMobEnabled and "Bring Mob ON" or "Bring Mob OFF",
                Duration = 2,
            })
        end,
    })

    -- Khoá cứng mob đã gom tại điểm gom (Anchored). Mặc định BẬT (BringState.lock = true từ đầu).
    SFSection:CreateToggle({
        Name     = "Lock Mob In Place",
        Default  = true,
        Callback = function(enabled)
            BringState.lock = enabled == true
        end,
    })

    SFSection:CreateSlider({
        Name = "Speed Tween", Min = 50, Max = 1000, Default = getgenv().TweenSpeed or 190,
        Callback = function(v) getgenv().TweenSpeed = math.max(50, v) end,
    })

    -- FastTween (risk) + FastTween Speed (banana: tween an toàn 190, FastTween tối đa 350).
    -- Bản này đơn giản hơn banana: bật = đặt TweenSpeed theo slider (190-350), tắt = trả về tốc độ trước đó.
    -- Không có cơ chế tự lùi tốc độ khi bị server kéo lại như banana (FastTweenRollback).
    SF.fastSpeed = SF.fastSpeed or 190
    SFSection:CreateToggle({
        Name = "FastTween (risk)", Default = false,
        Callback = function(on)
            SF.fastTween = on == true
            if SF.fastTween then
                SF.baseSpeed = getgenv().TweenSpeed or 190
                getgenv().TweenSpeed = math.max(50, SF.fastSpeed)
            else
                getgenv().TweenSpeed = math.max(50, SF.baseSpeed or 190)
            end
        end,
    })
    SFSection:CreateSlider({
        Name = "FastTween Speed", Min = 190, Max = 350, Default = 190,
        Callback = function(v)
            SF.fastSpeed = v
            if SF.fastTween then getgenv().TweenSpeed = math.max(50, v) end
        end,
    })

    -- =====================================================
    -- SERVER HOP — banana line 27517-27535 (Select Region to Hop, Time Hop Server)
    -- Vùng được đọc trong HopToRandomServer ở tab Status (lọc theo info.Region như banana).
    -- =====================================================
    local HopSection = SettingFarmTab:CreateSection("Server Hop")
    SF.region = SF.region or "Any"
    HopSection:CreateSelectionBox({
        Name        = "Select Region to Hop",
        Options     = { "Any", "Singapore", "United States", "Brazil", "Germany", "India", "Netherlands",
                        "Poland", "South Africa", "Hong Kong", "Indonesia", "Greece", "Qatar" },
        Default     = "Any",
        Placeholder = "Select Zone",
        Height      = 120,
        Callback    = function(option) if option then SF.region = option end end,
    })
    HopSection:CreateSlider({
        Name = "Time Hop Server", Min = 1, Max = 60, Default = 5,
        Callback = function(v) SF.hopDelay = math.max(1, math.floor(v)) end,
    })

    -- =====================================================
    -- TYRANT FARM — banana line 27548-27556 (Use Cannon to Break Vases, mặc định bật)
    -- Chỉ lưu cờ SF.useCannon; hub chưa có farm Tyrant nên chưa có chỗ đọc.
    -- =====================================================
    local TyrantSection = SettingFarmTab:CreateSection("Tyrant Farm")
    SF.useCannon = true
    TyrantSection:CreateToggle({
        Name = "Use Cannon to Break Vases", Default = true,
        Callback = function(on) SF.useCannon = on == true end,
    })
end

local function stopFarm()
    farmRunning = false
    MasteryState.active = false
    getgenv().noclip = false
    CancelFlight() -- bnn TweenManager.CancelCurrent: dừng bay, trả CanCollide, xoá FloatForce
    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end
    if farmThread then
        pcall(task.cancel, farmThread)
        farmThread = nil
    end
    FarmStatus:Set("Status: Idle")
end

-- =====================================================
-- FARM LEVEL
-- Khung chạy lấy từ StartFarm của bnn (line 22141, nhánh Level Farm). Các khối bên trong lấy từ
-- Level_Farm_extract: GetBestNPC (sharedState10, line 642), TakeQuestLevel (line 1665),
-- DetectMob (line 1778), DetectPartSpawnMob / TeleportSpawnMob (line 1916-2085), SmartMob (line 2186).
-- Lưu ý: file extract tự ghi là nhánh nối (nhận quest → tìm mob → bay → đánh) bị rỗng khi decompile,
-- nên thứ tự chạy dưới đây ráp từ StartFarm của bnn, không phải đọc nguyên từ file extract.
-- Bỏ qua: Double Quest (nhận quest thứ hai), mob Prisoner (event Alcatraz), dùng skill, Halloween.
-- =====================================================
local StartFarm -- forward declare để các vòng farm tắt được toggle khi cần

-- Quest tốt nhất theo level (GetBestNPC): quest có LevelReq cao nhất <= level, bỏ quest chỉ 1 mục tiêu (boss).
-- Đọc thẳng dữ liệu của game nên đúng cho từng Sea, không cần bảng tọa độ cứng.
local function GetBestQuest(level)
    if not GuideModule or not QuestsModule then return nil end
    local ok, best = pcall(function()
        local npcs = GuideModule.Data and GuideModule.Data.NPCList
        if not npcs then return nil end

        local result, bestReq = nil, 0
        for _, npc in pairs(npcs) do
            if npc.Levels and npc.InternalQuestName
                and not table.find(QUEST_IGNORED, npc.InternalQuestName) then
                local group = QuestsModule[npc.InternalQuestName]
                if group then
                    for id, req in pairs(npc.Levels) do
                        local def = group[id]
                        if def and def.LevelReq == req and def.Task then
                            local mob, count = next(def.Task)
                            if mob and count and count > 1 and req <= level and req >= bestReq then
                                local mobs = {}
                                for name in pairs(def.Task) do table.insert(mobs, name) end
                                bestReq = req
                                result = {
                                    Level = req, Name = npc.NPCName, QuestName = npc.InternalQuestName,
                                    Pos = npc.Position, Id = id, Mob = mob, Mobs = mobs, Need = count,
                                }
                            end
                        end
                    end
                end
            end
        end
        return result
    end)
    return ok and best or nil
end

-- DetectPartSpawnMob: spawn part cùng tên mob, gần người chơi nhất và chưa bị đánh dấu bỏ qua.
-- Trả về (part, tổng số part khớp tên).
local function FindSpawnPart(mobName, fromPos, ignored)
    local want = CleanMobName(mobName) or mobName
    local best, bestDist, total = nil, math.huge, 0
    for _, p in ipairs(GetSpawnParts()) do
        if (CleanMobName(p.Name) == want
            or CleanMobName(p:GetAttribute("DisplayName")) == want) then
            total = total + 1
            if not ignored[p] then
                local d = (p.Position - fromPos).Magnitude
                if d < bestDist then best, bestDist = p, d end
            end
        end
    end
    return best, total
end

local function farmLevelLoop()
    if not GuideModule or not QuestsModule then
        FarmStatus:Set("Status: ❌ Cannot read the game GuideModule/Quests")
        Window:Notify({
            Title = "PhongdzHub",
            Content = "Farm Level needs the game GuideModule and Quests, which could not be read.",
            Duration = 4,
        })
        farmRunning = false
        task.defer(function()
            if StartFarm then pcall(function() StartFarm:Set(false) end) end
        end)
        return
    end

    -- Trạng thái nhận quest (bnn LevelFarmController: NextQuestRequestAt / PendingMob / PendingUntil)
    local questState    = { nextRequestAt = 0, pendingMob = nil, pendingUntil = 0, nextAbandonAt = 0, acceptedAt = 0, seenActive = false, lastActiveAt = 0, lastActiveMob = nil, kills = 0, need = nil, killsDoneAt = nil }
    local ignoredSpawns = {} -- spawn part đã ghé mà không thấy mob (bnn: cờ "Ignored")
    local hover         = { mob = nil, hp = 0, t = 0, y = 20 }

    -- SmartMob (extract line 2186): máu mục tiêu 1.5s không giảm thì hạ độ cao bay 5 studs (tối thiểu 0)
    local function UpdateHover(mob, mobHum)
        if hover.mob ~= mob then
            hover.mob, hover.hp, hover.t, hover.y = mob, mobHum.Health, tick(), 20
        elseif mobHum.Health < hover.hp then
            hover.hp, hover.t = mobHum.Health, tick()
        elseif tick() - hover.t > 1.5 then
            hover.y = math.max(0, hover.y - 5)
            hover.t = tick()
        end
    end

    while farmRunning and farmMode == "Farm Level" do
        task.wait()

        local ok = pcall(function()
            local char = lp.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            local hrp  = char and char:FindFirstChild("HumanoidRootPart")
            if not hum or hum.Health <= 0 or not hrp then
                FarmStatus:Set("Status: Waiting for character...")
                task.wait(1)
                return
            end

            local okLv, level = pcall(function() return lp.Data.Level.Value end)
            if not okLv or type(level) ~= "number" then return end

            local quest = GetBestQuest(level)
            if not quest or not quest.Pos then
                FarmStatus:Set("Status: No quest found for level " .. level)
                task.wait(1)
                return
            end
            local npcPos = typeof(quest.Pos) == "CFrame" and quest.Pos.Position or quest.Pos
            local target = quest.Mob

            -- ===== QUEST =====
            --   đang có quest → đánh đúng mob của quest; không phải quest tốt nhất cho level thì bỏ để nhận lại
            --   vừa nhận      → đánh luôn mob của quest trong 2.5s chờ dữ liệu cập nhật
            --   chưa có quest → bay tới NPC, tới nơi thì StartQuest (TakeQuestLevel)
            -- "Đang có quest" = còn tín hiệu quest, hoặc vừa mất tín hiệu chưa tới 3s.
            -- Tín hiệu chập chờn không được coi là đã xong quest, để không bay về NPC giữa chừng.
            local hasNow = HasQuest()
            if hasNow then
                questState.lastActiveAt  = tick()
                questState.lastActiveMob = ActiveQuestMob() or questState.lastActiveMob
            end
            local questActive = hasNow or tick() - questState.lastActiveAt < 3

            -- Lớp thứ ba (không có trong bnn hay file Level Farm): đã hạ đủ số mob mà quest yêu cầu
            -- nhưng tín hiệu quest vẫn báo còn quá 8s → tín hiệu bị "dính", ép đi nhận lại.
            local forced = questState.killsDoneAt ~= nil and tick() - questState.killsDoneAt > 8
            if forced then
                questActive = false
                questState.nextRequestAt = 0
                questState.acceptedAt = 0
            end

            if questActive then
                questState.seenActive = true
                -- Đánh tiếp mob của quest đang chạy cho tới khi hoàn thành. Không bỏ quest giữa chừng dù đã
                -- lên level; xong quest rồi mới nhận quest tốt nhất cho level hiện tại.
                target = questState.lastActiveMob or quest.Mob
            elseif questState.pendingMob and tick() < questState.pendingUntil then
                target = questState.pendingMob
            -- Watchdog: đã nhận thành công (server phản hồi) mà dữ liệu quest chưa từng báo active
            -- trong 90s → tín hiệu quest không đáng tin, đừng quay về NPC liên tục, cứ đánh tiếp
            elseif tick() >= questState.nextRequestAt
                and not (questState.acceptedAt > 0 and not questState.seenActive
                         and tick() - questState.acceptedAt < 90) then
                if (npcPos - hrp.Position).Magnitude > 8 then
                    BnnToTarget(CFrame.new(npcPos) * CFrame.new(0, 4, 2), true)
                    FarmStatus:Set("Status: Flying to Quest NPC (" .. tostring(quest.Name) .. ") " .. QuestSignalText())
                    return
                end

                FarmStatus:Set("Status: Taking quest " .. tostring(quest.QuestName) .. "...")
                task.wait(2) -- bnn TakeQuestLevel: chờ 2s sau khi tới NPC

                local accepted, lastResp = false, nil
                for _ = 1, 2 do
                    if not farmRunning or farmMode ~= "Farm Level" then return end
                    if not forced and HasQuest() then accepted = true break end
                    local okReq, resp = pcall(function()
                        return CommF:InvokeServer("StartQuest", tostring(quest.QuestName), quest.Id)
                    end)
                    lastResp = resp
                    task.wait(1)
                    if (okReq and (resp == 0 or resp == true)) or (not forced and HasQuest()) then
                        accepted = true
                        break
                    end
                end

                if accepted then
                    questState.pendingMob    = quest.Mob
                    questState.pendingUntil  = tick() + 2.5
                    questState.nextRequestAt = tick() + 15
                    questState.acceptedAt   = tick()
                    questState.seenActive   = false
                    questState.lastActiveMob = nil
                    questState.kills, questState.need, questState.killsDoneAt = 0, quest.Need, nil
                    FarmStatus:Set("Status: Quest taken → " .. tostring(quest.Mob) .. " ✅")
                else
                    -- Nhận thất bại: không đứng chờ ở NPC, đánh không quest rồi thử lại sau 30s
                    questState.nextRequestAt = tick() + 30
                    questState.kills, questState.killsDoneAt = 0, nil
                    FarmStatus:Set("Status: Could not take quest (" .. tostring(lastResp) .. "), farming without quest")
                end
                return
            end
            -- còn lại: đang giãn nhịp sau khi nhận / sau khi nhận thất bại → đánh bình thường

            -- ===== TÌM MOB =====
            local mob = FindNearestMob({ target })
            if not mob then
                -- Chưa thấy mob → bay lên Y+60 trên spawn point của loại mob này (TeleportSpawnMob).
                -- Tới trong 100 studs mà vẫn không thấy mob thì đánh dấu bỏ qua điểm đó, sang điểm kế.
                local part, total = FindSpawnPart(target, hrp.Position, ignoredSpawns)
                if part then
                    if (part.Position - hrp.Position).Magnitude <= 100 then
                        ignoredSpawns[part] = true
                        task.wait(0.25)
                    else
                        BnnToTarget(part.CFrame * CFrame.new(0, 60, 0))
                    end
                    FarmStatus:Set("Status: Flying to " .. target .. " spawn... " .. QuestSignalText())
                elseif total > 0 then
                    -- đã ghé hết các điểm spawn mà chưa thấy → xoá cờ bỏ qua rồi thử lại (DeleteIgnoredMobSpawn)
                    ignoredSpawns = {}
                    FarmStatus:Set("Status: Searching " .. target .. "... " .. QuestSignalText())
                    task.wait(0.5)
                else
                    -- không có spawn part nào khớp tên (khác bnn): bay về khu NPC quest chờ mob
                    BnnToTarget(CFrame.new(npcPos) * CFrame.new(0, 60, 0))
                    FarmStatus:Set("Status: Waiting for " .. target .. " (no spawn point), staying at the NPC area...")
                end
                return
            end

            local mobHum = mob:FindFirstChildOfClass("Humanoid")
            local mobHrp = mob:FindFirstChild("HumanoidRootPart")
            if not mobHum or not mobHrp or mobHum.Health <= 0 then return end

            FarmStatus:Set("Status: Farming → " .. mob.Name .. " (Lv " .. level .. ") " .. QuestSignalText() .. " K" .. questState.kills .. "/" .. tostring(questState.need or "?"))

            -- ===== ĐÁNH: repeat until mob chết (bnn StartFarm) =====
            local statusAt = 0
            repeat
                task.wait()

                local c2   = lp.Character
                local hum2 = c2 and c2:FindFirstChildOfClass("Humanoid")
                local hrp2 = c2 and c2:FindFirstChild("HumanoidRootPart")
                if not hum2 or hum2.Health <= 0 or not hrp2 then break end

                UpdateHover(mob, mobHum)
                if tick() - statusAt >= 1 then
                    statusAt = tick()
                    FarmStatus:Set("Status: Farming → " .. mob.Name .. " (Lv " .. level .. ") " .. QuestSignalText() .. " K" .. questState.kills .. "/" .. tostring(questState.need or "?"))
                end
                SizePart(mob)
                pcall(BringMob, mob)
                pcall(SkillApi.AimAt, mob) -- điểm ngắm cho skill trái (chỉ khi đang bật tính năng skill)
                -- Mastery Farm: máu mob <= ngưỡng thì dùng vũ khí mastery thay cho vũ khí farm
                if not MasteryStep(mob) then
                    ClickM1(mob)
                    pcall(UseFarmSkills)
                end
                BnnToTarget(mobHrp.CFrame * CFrame.new(0, hover.y, 0))

            until not farmRunning
                or farmMode ~= "Farm Level"
                or not mob.Parent
                or mobHum.Health <= 0

            -- Đếm mob của quest đã hạ (chỉ khi quest do chính script nhận, biết số lượng yêu cầu)
            if questState.need and mobHum.Health <= 0 and mob.Name == target then
                questState.kills = questState.kills + 1
                if questState.kills >= questState.need and not questState.killsDoneAt then
                    questState.killsDoneAt = tick()
                end
            end
        end)

        if not ok then
            FarmStatus:Set("Status: Retrying...")
            task.wait(0.5)
        end
    end

    FarmStatus:Set("Status: Idle")
end

-- =====================================================
-- FARM BONES LOOP — port nguyên xi từ bnn line 7718-7735
-- Flow:
--   1. Accept HauntedQuest2 nếu chưa có quest
--      → bay đến NPC nếu còn xa (bnn QuestBoneAndkatakuri line 7215)
--   2. Tìm mob gần nhất (DetectMob pattern)
--      → không có mob: bay đến spawn area (bnn line 7703-7716)
--   3. Có mob → repeat:
--        sizepart(mob)
--        ClickM1(mob)
--        toTarget(mob.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
--      until mob chết (bnn line 7735)
-- =====================================================
local autoQuestEnabled = false -- nút "Auto Quest": bật thì farm bones mới nhận nhiệm vụ

local function farmBonesLoop()
    local BONE_QUEST   = "HauntedQuest2"

    -- Tọa độ thật lấy từ bnn (bảng quest theo level, line 1612-1636):
    -- NPC HauntedQuest2 (Demonic Soul / Posessed Mummy)
    local QUEST_NPC_CF = CFrame.new(-9516.9931640625, 178.00651550293, 6078.4653320313)
    -- CFrameMon của 4 mob xương (bnn line 1612-1636)
    local BONE_SPAWNS = {
        CFrame.new(-9712.03125,        204.69589233398, 6193.322265625),  -- Demonic Soul
        CFrame.new(-9545.7763671875,    69.619895935059, 6339.5615234375), -- Posessed Mummy
        CFrame.new(-8817.880859375,    191.16761779785, 6298.6557617188), -- Reborn Skeleton
        CFrame.new(-10125.234375,      183.94705200195, 6242.013671875),  -- Living Zombie
    }
    local spawnIndex = 1

    -- Điểm spawn riêng cho từng loại mob (khi chỉ đánh mob của quest thì bay đúng chỗ)
    local SPAWN_BY_MOB = {
        ["Demonic Soul"]    = BONE_SPAWNS[1],
        ["Posessed Mummy"]  = BONE_SPAWNS[2],
        ["Reborn Skeleton"] = BONE_SPAWNS[3],
        ["Living Zombie"]   = BONE_SPAWNS[4],
    }

    -- Trạng thái nhận quest (bnn LevelFarmController: NextQuestRequestAt / PendingMob / PendingUntil)
    local questState = { nextRequestAt = 0, pendingMob = nil, pendingUntil = 0, nextAbandonAt = 0, acceptedAt = 0, seenActive = false, lastActiveAt = 0, lastActiveMob = nil }

    -- Chọn quest HauntedQuest2 theo level (bnn line 1627-1640):
    --   2025-2049 → #1 Demonic Soul, từ 2050 trở lên → #2 Posessed Mummy
    --   dưới 2025 không nhận được HauntedQuest2
    local function GetBoneQuest()
        local ok, level = pcall(function() return lp.Data.Level.Value end)
        if not ok or type(level) ~= "number" then return nil end
        if level >= 2050 then return { Id = 2, Mob = "Posessed Mummy" } end
        if level >= 2025 then return { Id = 1, Mob = "Demonic Soul" } end
        return nil
    end

    -- =====================================================
    -- CHECK ĐẢO: Bones chỉ farm được ở Sea 3 (ThreeWorld)
    -- port từ bnn line 272-279 + line 2197
    -- Sea 3 PlaceId: 7449423635 hoặc 100117331123089
    -- Nếu không ở Sea 3 → invoke TravelZou để sang Sea 3
    -- =====================================================
    local SEA3_IDS = { 7449423635, 100117331123089 }
    local isInSea3 = false
    for _, id in ipairs(SEA3_IDS) do
        if game.PlaceId == id then isInSea3 = true break end
    end

    if not isInSea3 then
        FarmStatus:Set("Status: ⚠️ Not in Sea 3! Travelling...")
        Window:Notify({
            Title   = "PhongdzHub",
            Content = "Bones needs Sea 3 — traveling...",
            Duration = 4,
        })
        -- TravelZou = travel sang Sea 3 (bnn line 781, 2197)
        local ok, err = pcall(function()
            CommF:InvokeServer("TravelZou")
        end)
        if not ok then
            FarmStatus:Set("Status: ❌ Travel failed: " .. tostring(err))
        end
        -- Dừng loop vì game sẽ reload sau travel, tắt luôn toggle cho khớp UI
        farmRunning = false
        task.defer(function()
            if StartFarm then pcall(function() StartFarm:Set(false) end) end
        end)
        return
    end

    while farmRunning and farmMode == "Farm Bones" do
        task.wait()

        local ok = pcall(function()
            local char = lp.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            local hrp  = char and char:FindFirstChild("HumanoidRootPart")

            if not hum or hum.Health <= 0 or not hrp then
                FarmStatus:Set("Status: Waiting for character...")
                task.wait(1)
                return
            end

            -- ===== QUEST (bnn: LevelFarmController + QuestBoneAndkatakuri) =====
            -- Tắt Auto Quest: bỏ qua hoàn toàn, đánh cả 4 loại mob xương.
            -- Bật Auto Quest:
            --   đang có quest → chỉ đánh mob của quest đó để hoàn thành; xong quest thì tự nhận lại
            --   vừa nhận      → đánh luôn mob của quest trong 2.5s chờ dữ liệu cập nhật (bnn PendingUntil)
            --   chưa có quest → bay tới NPC, tới nơi (<= 8 studs) thì StartQuest
            local targets = BONE_MOBS
            if autoQuestEnabled then
                local quest = GetBoneQuest()
                local hasNow = HasQuest()
                if hasNow then
                    questState.lastActiveAt  = tick()
                    questState.lastActiveMob = ActiveQuestMob() or questState.lastActiveMob
                end
                -- tín hiệu chập chờn (mất < 3s) không được coi là đã xong quest
                local questActive = hasNow or tick() - questState.lastActiveAt < 3
                if not quest then
                    FarmStatus:Set("Status: Auto Quest needs level >= 2025, farming without quest")
                elseif questActive then
                    questState.seenActive = true
                    local active = questState.lastActiveMob
                    if active and not table.find(BONE_MOBS, active) then
                        -- quest không thuộc khu bones → bỏ để nhận lại đúng quest (bnn ReconcileQuest)
                        if tick() >= questState.nextAbandonAt then
                            questState.nextAbandonAt = tick() + 5
                            pcall(function() CommF:InvokeServer("AbandonQuest") end)
                            FarmStatus:Set("Status: Abandoning quest outside the bones area...")
                        end
                        return
                    end
                    targets = { active or quest.Mob }
                elseif questState.pendingMob and tick() < questState.pendingUntil then
                    targets = { questState.pendingMob }
                -- Watchdog: đã nhận thành công (server phản hồi) mà dữ liệu quest chưa từng báo active
                -- trong 90s → tín hiệu quest không đáng tin, đừng quay về NPC liên tục, cứ đánh tiếp
                elseif tick() >= questState.nextRequestAt
                    and not (questState.acceptedAt > 0 and not questState.seenActive
                             and tick() - questState.acceptedAt < 90) then
                    if (QUEST_NPC_CF.Position - hrp.Position).Magnitude > 8 then
                        BnnToTarget(QUEST_NPC_CF * CFrame.new(0, 4, 2), true)
                        FarmStatus:Set("Status: Flying to Quest NPC... " .. QuestSignalText())
                        return
                    end

                    FarmStatus:Set("Status: Taking quest...")
                    local okReq, resp = pcall(function()
                        return CommF:InvokeServer("StartQuest", BONE_QUEST, quest.Id)
                    end)
                    task.wait(0.4)

                    -- bnn coi phản hồi 0 hoặc true là nhận thành công; thêm check dữ liệu quest cho chắc
                    if (okReq and (resp == 0 or resp == true)) or HasQuest() then
                        questState.pendingMob    = quest.Mob
                        questState.pendingUntil  = tick() + 2.5
                        questState.nextRequestAt = tick() + 15
                        questState.acceptedAt   = tick()
                        questState.seenActive   = false
                        questState.lastActiveMob = nil
                        FarmStatus:Set("Status: Quest taken → " .. quest.Mob .. " ✅")
                    else
                        -- Nhận thất bại: không đứng chờ ở NPC, đánh không quest rồi thử lại sau 30s
                        questState.nextRequestAt = tick() + 30
                        FarmStatus:Set("Status: Could not take quest (" .. tostring(resp) .. "), farming without quest")
                    end
                    return
                end
                -- còn lại: đang chờ giãn nhịp sau khi nhận / sau khi nhận thất bại → đánh bình thường
            end

            -- STEP 2: Tìm mob gần nhất trong danh sách mục tiêu
            local mob = FindNearestMob(targets)

            if not mob then
                -- Không có mob → bay lên spawn point Y+60 (bnn: toTarget(spawn * (0,60,0)))
                -- Chỉ có 1 loại mục tiêu thì bay đúng điểm spawn của nó và chờ;
                -- nhiều loại thì chuyển điểm kế khi tới trong 100 studs (bnn: Magnitude <= 100)
                local single  = #targets == 1 and SPAWN_BY_MOB[targets[1]] or nil
                local spawnCF = single or BONE_SPAWNS[spawnIndex]
                if (spawnCF.Position - hrp.Position).Magnitude <= 100 then
                    if not single then spawnIndex = spawnIndex % #BONE_SPAWNS + 1 end
                    task.wait(0.25)
                else
                    BnnToTarget(spawnCF * CFrame.new(0, 60, 0))
                end
                FarmStatus:Set(single
                    and ("Status: Waiting for " .. targets[1] .. " to spawn...")
                    or  ("Status: Searching bone mobs (spawn " .. spawnIndex .. "/" .. #BONE_SPAWNS .. ")..."))
                return
            end

            local mobHum = mob:FindFirstChildOfClass("Humanoid")
            local mobHrp = mob:FindFirstChild("HumanoidRootPart")
            if not mobHum or not mobHrp or mobHum.Health <= 0 then return end

            FarmStatus:Set("Status: Farming → " .. mob.Name)

            -- STEP 3: repeat until mob chết (bnn line 7719-7735)
            repeat
                task.wait()

                local c2   = lp.Character
                local hum2 = c2 and c2:FindFirstChildOfClass("Humanoid")
                local hrp2 = c2 and c2:FindFirstChild("HumanoidRootPart")
                if not hum2 or hum2.Health <= 0 or not hrp2 then break end

                -- sizepart: tắt collision mob (bnn line 7721)
                SizePart(mob)

                -- BringMob: gom quái cùng tên về điểm tập trung (bnn line 7722).
                -- Bọc pcall để lỗi ở đây không làm mất lượt đánh.
                pcall(BringMob, mob)

                pcall(SkillApi.AimAt, mob) -- điểm ngắm cho skill trái (chỉ khi đang bật tính năng skill)
                -- Mastery Farm: máu mob <= ngưỡng thì dùng vũ khí mastery thay cho vũ khí farm
                if not MasteryStep(mob) then
                    -- ClickM1: attack mob (bnn line 7724)
                    ClickM1(mob)
                    pcall(UseFarmSkills)
                end

                -- toTarget lên đầu mob (bnn line 7729-7733)
                BnnToTarget(mobHrp.CFrame * CFrame.new(0, 20, 0))

            until not farmRunning
                or farmMode ~= "Farm Bones"
                or not mob.Parent
                or not mobHum
                or mobHum.Health <= 0
        end)

        if not ok then
            FarmStatus:Set("Status: Retrying...")
            task.wait(0.5)
        end
    end

    FarmStatus:Set("Status: Idle")
end

-- =====================================================
-- FARM KATAKURI — port từ bnn FarmMethod (line 7549-7557 và 22141, nhánh "Farm Katakuri")
-- Dữ liệu: bảng quest bnn line 1660-1692 (CakeQuest2, NPC và spawn từng mob), danh sách mob bnn line 6944.
-- Flow:
--   1. Có Cake Prince (trong ReplicatedStorage hoặc Enemies) và không bật Ignore → đánh boss trước.
--   2. Bật Auto Quest: nhận CakeQuest2 (Baking Staff lv 2250, Head Baker lv 2275) rồi chỉ đánh mob của quest.
--      Tắt Auto Quest: đánh cả 4 mob Cake Land.
--   3. Không thấy mob → bay tới điểm spawn (Y+60) như Farm Bones.
-- Bỏ qua: Hop Find Katakuri (cần SpecialHop dùng dữ liệu từ máy chủ ngoài), Double Quest, Train Quest.
-- Dùng chung công tắc "Auto Quest" với Farm Bones. Để là global vì hub gần chạm giới hạn 200 local.
-- =====================================================
PhongKata = { ignoreBoss = false }

function PhongKata.Loop()
    local KATA_QUEST   = "CakeQuest2"
    local QUEST_NPC_CF = CFrame.new(-1928.31763, 37.7296638, -12840.626)
    local KATA_MOBS    = { "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" }
    local KATA_SPAWNS  = {
        CFrame.new(-1818.347900390625,  93.41275787353516, -12887.66015625),  -- Baking Staff
        CFrame.new(-2288.795166015625, 106.9419174194336,  -12811.111328125), -- Head Baker
        CFrame.new(-1817.9747314453125, 209.5632781982422, -12288.9228515625), -- Cake Guard
        CFrame.new(-2286.684326171875, 146.5656280517578,  -12226.8818359375), -- Cookie Crafter
    }
    local SPAWN_BY_MOB = {}
    for i, name in ipairs(KATA_MOBS) do SPAWN_BY_MOB[name] = KATA_SPAWNS[i] end
    local spawnIndex = 1

    local questState = { nextRequestAt = 0, pendingMob = nil, pendingUntil = 0, nextAbandonAt = 0, acceptedAt = 0, seenActive = false, lastActiveAt = 0, lastActiveMob = nil }

    -- Quest CakeQuest2 tốt nhất theo level: đọc dữ liệu game, thiếu thì dùng mốc cứng của bnn (2250 → #1, 2275 → #2)
    local function GetKataQuest()
        local ok, level = pcall(function() return lp.Data.Level.Value end)
        if not ok or type(level) ~= "number" then return nil end
        local best
        pcall(function()
            local group = QuestsModule and QuestsModule[KATA_QUEST]
            if not group then return end
            local bestReq = 0
            for id, def in pairs(group) do
                if type(def) == "table" and type(def.LevelReq) == "number" and def.Task
                    and def.LevelReq <= level and def.LevelReq >= bestReq then
                    local mob = next(def.Task)
                    if mob then bestReq = def.LevelReq; best = { Id = id, Mob = mob } end
                end
            end
        end)
        if best then return best end
        if level >= 2275 then return { Id = 2, Mob = "Head Baker" } end
        if level >= 2250 then return { Id = 1, Mob = "Baking Staff" } end
        return nil
    end

    local function FindCakePrince()
        local enemies = workspace:FindFirstChild("Enemies")
        for _, parent in ipairs({ ReplicatedStorage, enemies }) do
            for _, o in ipairs(parent:GetChildren()) do
                if o.Name == "Cake Prince" then
                    local h = o:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 and o:FindFirstChild("HumanoidRootPart") then return o end
                end
            end
        end
        return nil
    end

    -- Cake Land nằm ở Sea 3 (ThreeWorld), giống Farm Bones
    local isInSea3 = false
    for _, id in ipairs({ 7449423635, 100117331123089 }) do
        if game.PlaceId == id then isInSea3 = true break end
    end
    if not isInSea3 then
        FarmStatus:Set("Status: ⚠️ Not in Sea 3! Travelling...")
        Window:Notify({ Title = "PhongdzHub", Content = "Katakuri needs Sea 3 — traveling...", Duration = 4 })
        local ok, err = pcall(function() CommF:InvokeServer("TravelZou") end)
        if not ok then FarmStatus:Set("Status: ❌ Travel failed: " .. tostring(err)) end
        farmRunning = false
        task.defer(function()
            if StartFarm then pcall(function() StartFarm:Set(false) end) end
        end)
        return
    end

    while farmRunning and farmMode == "Farm Katakuri" do
        task.wait()

        local ok, err = pcall(function()
            local char = lp.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            local hrp  = char and char:FindFirstChild("HumanoidRootPart")
            if not hum or hum.Health <= 0 or not hrp then
                FarmStatus:Set("Status: Waiting for character...")
                task.wait(1)
                return
            end

            -- ===== BOSS: Cake Prince (bnn: CheckNameBoss rồi sizepart, toTarget (7,20,0), ClickM1) =====
            if not PhongKata.ignoreBoss then
                local boss = FindCakePrince()
                if boss then
                    FarmStatus:Set("Status: Fighting Cake Prince...")
                    repeat
                        task.wait()
                        local c2   = lp.Character
                        local hum2 = c2 and c2:FindFirstChildOfClass("Humanoid")
                        local hrp2 = c2 and c2:FindFirstChild("HumanoidRootPart")
                        if not hum2 or hum2.Health <= 0 or not hrp2 then break end
                        local bossHrp = boss:FindFirstChild("HumanoidRootPart")
                        if not bossHrp then break end
                        SizePart(boss)
                        pcall(SkillApi.AimAt, boss)
                        if not MasteryStep(boss) then
                            ClickM1(boss)
                            pcall(UseFarmSkills)
                        end
                        BnnToTarget(bossHrp.CFrame * CFrame.new(7, 20, 0))
                        local bh = boss:FindFirstChildOfClass("Humanoid")
                    until not farmRunning
                        or farmMode ~= "Farm Katakuri"
                        or not boss.Parent
                        or not bh
                        or bh.Health <= 0
                    return
                end
            end

            -- ===== QUEST CakeQuest2 (giống nhánh Auto Quest của Farm Bones) =====
            local targets = KATA_MOBS
            if autoQuestEnabled then
                local quest = GetKataQuest()
                local hasNow = HasQuest()
                if hasNow then
                    questState.lastActiveAt  = tick()
                    questState.lastActiveMob = ActiveQuestMob() or questState.lastActiveMob
                end
                local questActive = hasNow or tick() - questState.lastActiveAt < 3
                if not quest then
                    FarmStatus:Set("Status: Auto Quest needs level >= 2250, farming without quest")
                elseif questActive then
                    questState.seenActive = true
                    local active = questState.lastActiveMob
                    if active and not table.find(KATA_MOBS, active) then
                        -- quest không thuộc Cake Land → bỏ để nhận lại đúng quest
                        if tick() >= questState.nextAbandonAt then
                            questState.nextAbandonAt = tick() + 5
                            pcall(function() CommF:InvokeServer("AbandonQuest") end)
                            FarmStatus:Set("Status: Abandoning quest outside Cake Land...")
                        end
                        return
                    end
                    targets = { active or quest.Mob }
                elseif questState.pendingMob and tick() < questState.pendingUntil then
                    targets = { questState.pendingMob }
                elseif tick() >= questState.nextRequestAt
                    and not (questState.acceptedAt > 0 and not questState.seenActive
                             and tick() - questState.acceptedAt < 90) then
                    if (QUEST_NPC_CF.Position - hrp.Position).Magnitude > 8 then
                        BnnToTarget(QUEST_NPC_CF * CFrame.new(0, 4, 2), true)
                        FarmStatus:Set("Status: Flying to Quest NPC... " .. QuestSignalText())
                        return
                    end
                    FarmStatus:Set("Status: Taking quest...")
                    local okReq, resp = pcall(function()
                        return CommF:InvokeServer("StartQuest", KATA_QUEST, quest.Id)
                    end)
                    task.wait(0.4)
                    if (okReq and (resp == 0 or resp == true)) or HasQuest() then
                        questState.pendingMob    = quest.Mob
                        questState.pendingUntil  = tick() + 2.5
                        questState.nextRequestAt = tick() + 15
                        questState.acceptedAt    = tick()
                        questState.seenActive    = false
                        questState.lastActiveMob = nil
                        FarmStatus:Set("Status: Quest taken → " .. quest.Mob .. " ✅")
                    else
                        questState.nextRequestAt = tick() + 30
                        FarmStatus:Set("Status: Could not take quest (" .. tostring(resp) .. "), farming without quest")
                    end
                    return
                end
            end

            -- ===== MOB =====
            local mob = FindNearestMob(targets)
            if not mob then
                local single  = #targets == 1 and SPAWN_BY_MOB[targets[1]] or nil
                local spawnCF = single or KATA_SPAWNS[spawnIndex]
                if (spawnCF.Position - hrp.Position).Magnitude <= 100 then
                    if not single then spawnIndex = spawnIndex % #KATA_SPAWNS + 1 end
                    task.wait(0.25)
                else
                    BnnToTarget(spawnCF * CFrame.new(0, 60, 0))
                end
                FarmStatus:Set(single
                    and ("Status: Waiting for " .. targets[1] .. " to spawn...")
                    or  ("Status: Searching Cake Land mobs (spawn " .. spawnIndex .. "/" .. #KATA_SPAWNS .. ")..."))
                return
            end

            local mobHum = mob:FindFirstChildOfClass("Humanoid")
            local mobHrp = mob:FindFirstChild("HumanoidRootPart")
            if not mobHum or not mobHrp or mobHum.Health <= 0 then return end

            FarmStatus:Set("Status: Farming → " .. mob.Name)

            repeat
                task.wait()
                local c2   = lp.Character
                local hum2 = c2 and c2:FindFirstChildOfClass("Humanoid")
                local hrp2 = c2 and c2:FindFirstChild("HumanoidRootPart")
                if not hum2 or hum2.Health <= 0 or not hrp2 then break end

                SizePart(mob)
                pcall(BringMob, mob)
                pcall(SkillApi.AimAt, mob)
                if not MasteryStep(mob) then
                    ClickM1(mob)
                    pcall(UseFarmSkills)
                end
                BnnToTarget(mobHrp.CFrame * CFrame.new(0, 20, 0))

                -- có Cake Prince xuất hiện giữa chừng thì thoát để đánh boss trước
                if not PhongKata.ignoreBoss and FindCakePrince() then break end
            until not farmRunning
                or farmMode ~= "Farm Katakuri"
                or not mob.Parent
                or not mobHum
                or mobHum.Health <= 0
        end)

        if not ok then
            FarmStatus:Set("Status: Retrying... " .. tostring(err))
            task.wait(0.5)
        end
    end

    FarmStatus:Set("Status: Idle")
end

-- Nút Auto Quest nằm ngay trên Start Farm.
-- Bật: farm bones sẽ bay tới NPC nhận HauntedQuest2 khi chưa có quest.
-- Tắt: chỉ đánh quái, không nhận nhiệm vụ.
FarmSection:CreateToggle({
    Name = "Auto Quest (Bones/Katakuri)",
    Default = false,
    Callback = function(enabled)
        autoQuestEnabled = enabled == true
        Window:Notify({
            Title = "PhongdzHub",
            Content = autoQuestEnabled and "Auto Quest ON: will take quests." or "Auto Quest OFF: mobs only.",
            Duration = 2,
        })
    end,
})

-- Chỉ có tác dụng với Farm Katakuri: bật thì bỏ qua Cake Prince, chỉ đánh mob Cake Land.
FarmSection:CreateToggle({
    Name = "Ignore Attack Katakuri",
    Default = false,
    Callback = function(enabled)
        PhongKata.ignoreBoss = enabled == true
    end,
})

StartFarm = FarmSection:CreateToggle({
    Name = "Start Farm",
    Default = false,
    Callback = function(enabled)
        if enabled then
            local mode = SelectedFarm:Get()
            if not mode then
                Window:Notify({
                    Title = "PhongdzHub",
                    Content = "Select a farming mode first!",
                    Duration = 3,
                })
                StartFarm:Set(false)
                return
            end

            stopFarm()
            farmRunning = true
            farmMode = mode

            if mode == "Farm Level" then
                FarmStatus:Set("Status: Starting Farm Level...")
                farmThread = task.spawn(farmLevelLoop)
            elseif mode == "Farm Bones" then
                FarmStatus:Set("Status: Starting Bone Farm...")
                farmThread = task.spawn(farmBonesLoop)
            elseif mode == "Farm Katakuri" then
                FarmStatus:Set("Status: Starting Katakuri Farm...")
                farmThread = task.spawn(PhongKata.Loop)
            end
        else
            stopFarm()
            Window:Notify({
                Title = "PhongdzHub",
                Content = "Farm stopped.",
                Duration = 2,
            })
        end
    end,
})

-- Update Bone inventory label while the UI is open.
task.spawn(function()
    while task.wait(3) do
        if not Window then break end

        pcall(function()
            local count = BoneCount()
            local suffix = count >= 50
                and "🟢 Can Trade"
                or ("🔴 Need " .. (50 - count) .. " more")

            BoneCountLabel:Set("Bones: " .. count .. " | " .. suffix)
        end)
    end
end)





-- =====================================================
-- MASTERY FARM (tab Farming) — giao diện theo Mastery_Farm_extract.lua:
--   Select Method Farm Mastery (Blox Fruit | Gun), Health % (0-100, mặc định 40), Farm Mastery
-- Farm Mastery không phải chế độ farm riêng: nó chạy bên trong Farm Level / Farm Bones,
-- nên cần bật Start Farm. Chưa lưu cài đặt vào file.
-- =====================================================
local MasterySection = FarmingTab:CreateSection("Mastery Farm")

MasterySection:CreateSelectionBox({
    Name        = "Select Method Farm Mastery",
    Options     = { "Blox Fruit", "Gun" },
    Default     = "Blox Fruit",
    Placeholder = "Select Mastery Weapon",
    Height      = 90,
    Callback    = function(option)
        if option then MasteryState.method = option end
    end,
})


MasterySection:CreateSlider({
    Name     = "Health %",
    Min      = 0,
    Max      = 100,
    Default  = 40,
    Callback = function(v) MasteryState.health = v end,
})

MasterySection:CreateToggle({
    Name     = "Farm Mastery",
    Default  = false,
    Callback = function(enabled)
        MasteryState.enabled = enabled == true
        if not MasteryState.enabled then
            MasteryState.active = false
            return
        end
        SkillApi.EnsureAimHook()
        if not NameWeapon(MasteryState.method) then
            Window:Notify({
                Title   = "PhongdzHub",
                Content = "Weapon " .. MasteryState.method .. " not found in inventory, attacking normally.",
                Duration = 4,
            })
        elseif not farmRunning then
            Window:Notify({
                Title   = "PhongdzHub",
                Content = "Farm Mastery runs inside Farm Level / Farm Bones, turn on Start Farm.",
                Duration = 4,
            })
        end
    end,
})

-- =====================================================
-- FARMING MATERIAL (tab Farming) — port từ banana (mục "Farming Material": Select Material + Farm Material)
-- và vxeze (mục "Material Farm", bảng MaterialMobs theo từng Sea).
-- ĐỘC LẬP với Start Farm: công tắc Farm Material có vòng lặp riêng, không cần bật Start Farm / Farm Level / Farm Bones.
-- (Bản trước chạy bên trong Farm Level / Farm Bones như banana.) Bật cả hai cùng lúc thì hai vòng giành vị trí của nhau.
-- Bật Farm Material thì đánh mob rơi nguyên liệu đã chọn, không nhận quest.
-- Chọn nguyên liệu chỉ rơi ở Sea khác → tự Travel sang Sea đó (như vxeze: lấy Sea cao nhất có mob).
-- Khác banana/vxeze: tìm mob theo spawn part của hub (FindSpawnPart) thay vì bảng toạ độ; cài đặt lưu qua PhongSave.
-- Bọc trong do ... end để không ăn thêm biến local (hub sát giới hạn 200); chỉ PhongMaterial là global.
-- =====================================================
do
    local SEA_IDS = {
        [1] = { 2753915549, 85211729168715 },
        [2] = { 4442272183, 79091703265657 },
        [3] = { 7449423635, 100117331123089 },
    }
    local SEA_TRAVEL = { "TravelMain", "TravelDressrosa", "TravelZou" }

    -- MaterialMobs của vxeze (gộp NameMaterials của banana): nguyên liệu → { [Sea] = { tên mob } }
    local MATERIAL_MOBS = {
        ["Angel Wings"] = { [1] = { "God's Guard", "Shanda", "Royal Squad", "Royal Soldier", "Wysper", "Thunder God" } },
        ["Leather"] = {
            [1] = { "Pirate", "Brute" },
            [2] = { "Marine Captain" },
            [3] = { "Jungle Pirate", "Forest Pirate", "Musketeer Pirate" },
        },
        ["Scrap Metal"] = {
            [1] = { "Pirate", "Brute" },
            [2] = { "Marine Captain" },
            [3] = { "Jungle Pirate", "Forest Pirate" },
        },
        ["Magma Ore"] = {
            [1] = { "Military Soldier", "Military Spy", "Magma Admiral" },
            [2] = { "Magma Ninja", "Lava Pirate" },
        },
        ["Fish Tail"] = {
            [1] = { "Fishman Warrior", "Fishman Commando", "Fishman Lord" },
            [3] = { "Fishman Raider", "Fishman Captain" },
        },
        ["Ectoplasm"]            = { [2] = { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer", "Cursed Captain" } },
        ["Mystic Droplet"]       = { [2] = { "Water Fighter", "Sea Soldier" } },
        ["Radioactive Material"] = { [2] = { "Factory Staff" } },
        ["Vampire Fang"]         = { [2] = { "Vampire" } },
        ["Conjured Cocoa"]       = { [3] = { "Chocolate Bar Battler", "Cocoa Warrior" } },
        ["Dragon Scale"]         = { [3] = { "Dragon Crew Archer", "Dragon Crew Warrior" } },
        ["Gunpowder"]            = { [3] = { "Pistol Billionaire" } },
        ["Mini Tusk"]            = { [3] = { "Mythological Pirate" } },
        ["Bones"]                = { [3] = { "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" } },
        ["Demonic Wisp"]         = { [3] = { "Demonic Soul", "Reborn Skeleton", "Living Zombie", "Posessed Mummy" } },
        ["Nightmare Catcher"]    = { [3] = { "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" } },
    }

    local materialNames = {}
    for name in pairs(MATERIAL_MOBS) do table.insert(materialNames, name) end
    table.sort(materialNames)

    local function CurrentSea()
        for sea, ids in pairs(SEA_IDS) do
            if table.find(ids, game.PlaceId) then return sea end
        end
        return nil
    end

    -- GetMaterialMobs của vxeze: (danh sách mob ở Sea hiện tại, nil) hoặc (nil, Sea cần sang)
    local function GetMaterialMobs(material)
        local bySea = MATERIAL_MOBS[material]
        if not bySea then return nil, nil end
        local sea = CurrentSea()
        if sea and bySea[sea] then return bySea[sea], nil end
        for _, s in ipairs({ 3, 2, 1 }) do
            if bySea[s] then return nil, s end
        end
        return nil, nil
    end

    local State = { On = false, Selected = nil }
    PhongMaterial = State

    local ignoredSpawns = {}
    local lastTravelAt  = 0
    local hover         = { mob = nil, hp = 0, t = 0, y = 20 }

    -- SmartMob: máu mục tiêu 1.5s không giảm thì hạ độ cao bay 5 studs (tối thiểu 0)
    local function UpdateHover(mob, mobHum)
        if hover.mob ~= mob then
            hover.mob, hover.hp, hover.t, hover.y = mob, mobHum.Health, tick(), 20
        elseif mobHum.Health < hover.hp then
            hover.hp, hover.t = mobHum.Health, tick()
        elseif tick() - hover.t > 1.5 then
            hover.y = math.max(0, hover.y - 5)
            hover.t = tick()
        end
    end

    -- Được vòng lặp riêng của Farm Material gọi mỗi nhịp. Trả true = đã xử lý nhịp này.
    function State.Step(hrp)
        if not State.On then return false end

        local material = State.Selected
        if not material then
            FarmStatus:Set("Status: Select a material first, nothing to farm")
            task.wait(1)
            return true
        end

        local mobs, needSea = GetMaterialMobs(material)
        if needSea then
            FarmStatus:Set("Status: " .. material .. " only drops in Sea " .. needSea .. ", traveling...")
            if tick() - lastTravelAt > 15 then
                lastTravelAt = tick()
                Window:Notify({
                    Title    = "PhongdzHub",
                    Content  = material .. " only drops in Sea " .. needSea .. " — traveling...",
                    Duration = 4,
                })
                pcall(function() CommF:InvokeServer(SEA_TRAVEL[needSea]) end)
            end
            task.wait(1)
            return true
        end
        if not mobs then
            FarmStatus:Set("Status: Unsupported material " .. tostring(material))
            task.wait(1)
            return true
        end

        local mob = FindNearestMob(mobs)
        if not mob then
            -- Chưa thấy mob → bay lên Y+60 trên spawn point gần nhất của các mob rơi nguyên liệu này
            local bestPart, bestDist, total = nil, math.huge, 0
            for _, name in ipairs(mobs) do
                local part, count = FindSpawnPart(name, hrp.Position, ignoredSpawns)
                total = total + count
                if part then
                    local d = (part.Position - hrp.Position).Magnitude
                    if d < bestDist then bestPart, bestDist = part, d end
                end
            end
            if bestPart then
                if bestDist <= 100 then
                    ignoredSpawns[bestPart] = true
                    task.wait(0.25)
                else
                    BnnToTarget(bestPart.CFrame * CFrame.new(0, 60, 0))
                end
                FarmStatus:Set("Status: Flying to " .. material .. " spawn...")
            elseif total > 0 then
                ignoredSpawns = {}
                FarmStatus:Set("Status: Searching " .. material .. " mobs...")
                task.wait(0.5)
            else
                FarmStatus:Set("Status: Spawn point not found for mob " .. material .. " in this Sea")
                task.wait(1)
            end
            return true
        end

        local mobHum = mob:FindFirstChildOfClass("Humanoid")
        local mobHrp = mob:FindFirstChild("HumanoidRootPart")
        if not mobHum or not mobHrp or mobHum.Health <= 0 then return true end

        local statusAt = 0
        repeat
            task.wait()

            local c2   = lp.Character
            local hum2 = c2 and c2:FindFirstChildOfClass("Humanoid")
            local hrp2 = c2 and c2:FindFirstChild("HumanoidRootPart")
            if not hum2 or hum2.Health <= 0 or not hrp2 then break end

            UpdateHover(mob, mobHum)
            if tick() - statusAt >= 1 then
                statusAt = tick()
                FarmStatus:Set("Status: Farm Material " .. material .. " → " .. mob.Name)
            end
            SizePart(mob)
            pcall(BringMob, mob)
            pcall(SkillApi.AimAt, mob)
            if not MasteryStep(mob) then
                ClickM1(mob)
                pcall(UseFarmSkills)
            end
            BnnToTarget(mobHrp.CFrame * CFrame.new(0, hover.y, 0))
        until not State.On
            or not mob.Parent
            or mobHum.Health <= 0

        return true
    end

    -- Vòng lặp riêng (không dùng farmThread / farmRunning của Start Farm)
    local loopRunning = false
    local function MaterialLoop()
        if loopRunning then return end
        loopRunning = true
        local warnedAt = 0
        while State.On and not Window.Destroyed do
            local ok, err = pcall(function()
                local char = lp.Character
                local hum  = char and char:FindFirstChildOfClass("Humanoid")
                local hrp  = char and char:FindFirstChild("HumanoidRootPart")
                if not hum or hum.Health <= 0 or not hrp then
                    FarmStatus:Set("Status: Waiting for character...")
                    task.wait(1)
                    return
                end
                State.Step(hrp)
            end)
            if not ok then
                warn("[Farm Material] " .. tostring(err))
                if tick() - warnedAt > 8 then
                    warnedAt = tick()
                    pcall(function()
                        Window:Notify({ Title = "PhongdzHub", Content = "[Farm Material] error: " .. string.sub(tostring(err), 1, 120), Duration = 4 })
                    end)
                end
                task.wait(1)
            end
            task.wait()
        end
        loopRunning = false
        -- Dừng bay và trả va chạm nếu Start Farm không đang chạy
        if not farmRunning then
            getgenv().noclip = false
            pcall(CancelFlight)
            pcall(function() FarmStatus:Set("Status: Idle") end)
        end
    end

    local MaterialSection = FarmingTab:CreateSection("Farming Material")

    MaterialSection:CreateSelectionBox({
        Name        = "Select Material",
        Options     = materialNames,
        Placeholder = "Select Material",
        Height      = 140,
        Callback    = function(option)
            if option then
                State.Selected = option
                ignoredSpawns = {}
            end
        end,
    })

    MaterialSection:CreateToggle({
        Name     = "Farm Material",
        Default  = false,
        Callback = function(enabled)
            State.On = enabled == true
            ignoredSpawns = {}
            if State.On then
                if farmRunning then
                    Window:Notify({
                        Title    = "PhongdzHub",
                        Content  = "Start Farm is running: both loops will fight over the position, turn off Start Farm.",
                        Duration = 4,
                    })
                end
                task.spawn(MaterialLoop)
            end
        end,
    })
end

-- =====================================================
-- TAB: V4 — section "Upgrade Race" đứng đầu tab: Auto Upgrade Race V2-V3 và bản Draco.
-- Port từ Banana Cat (DevxBananaCat), page "Upgrade Race". Logic ở khối "RACE LOGIC" phía dưới (PhongRace).
-- =====================================================
PhongRace = PhongRace or {}
do
    local UpgradeSection = V4Tab:CreateSection("Upgrade Race")
    PhongRace.status = UpgradeSection:CreateLabel({ Name = "Race: —" })
    UpgradeSection:CreateToggle({
        Name = "Auto Upgrade Race V2-V3",
        Default = false,
        Callback = function(on)
            if PhongRace.Toggle then PhongRace.Toggle("v2v3", on == true) end
        end,
    })
    UpgradeSection:CreateToggle({
        Name = "Auto Upgrade Race V2-V3 Draco",
        Default = false,
        Callback = function(on)
            if PhongRace.Toggle then PhongRace.Toggle("v2v3Draco", on == true) end
        end,
    })
end

-- =====================================================
-- TAB: V4 — port từ Banana Cat (DevxBananaCat)
--   AutoTrialV4 (17012-17197)     Auto Trial: tự đi tới cửa Temple of Time, vào trial theo race
--                                 (Human, Skypiea, Fishman, Mink, Ghoul, Cyborg), xong tự tắt
--   PlayerTrial + vòng Kill (17199-17305)  Kill players When complete Trial
--   AttackFunctionnhungSuperTrial (6049)   AOE không animation, có tính cả người chơi
--   Race V4 (16369-16777)        No Frog, Teleport Acient Clock, Auto Buy Gear, Select Gear V4, Auto Choose Gears,
--                                 Auto Finish Train Quest, Stack Train With Trial Race, Hop Server [Trial Or Pull Lever],
--                                 Auto Pull Lever, Select Players Multi, Refresh Player, Multi Trial
-- Bỏ qua: UsedualFlock, kiểm tra DetectNameAbility ở Auto Turn On V3.
--   * Hop Server dùng đổi server ngẫu nhiên (banana SpecialHop hỏi dịch vụ riêng có Key để biết server có Mirage).
-- Khác bản gốc:
--   * Region3 đã bị Roblox bỏ → kiểm tra người chơi trong vùng Forcefield bằng PointToObjectSpace.
--   * hasCooldownChanged của gốc dùng biến upvalue bị che nên so sánh sai; ở đây lưu giá trị cooldown
--     cuối cùng theo từng mục tiêu. Mục tiêu vừa dùng skill → bay lên cao 50 studs né 0.75s.
--   * Bấm Ken (E) có throttle 3s thay vì sinh thêm một luồng mỗi vòng lặp.
--   * Skill dùng chung bộ chọn skill ở tab Hold and Select Skill (SkillApi).
--   * Chưa lưu cài đặt vào file.
-- =====================================================
do
    local Workspace = workspace
    local VIM       = game:GetService("VirtualInputManager")
    local Lighting  = game:GetService("Lighting")

    local V4 = {
        trial     = false,   -- Auto Trial
        doorV3    = false,   -- Auto Turn On V3 Near Door
        resetChar = false,   -- Auto Reset Character
        kill      = false,   -- Kill players When complete Trial
        weapon    = "Melee", -- Select Weapon Attack Trial
        useSkill  = false,   -- Use Skill when Kill Player
        onlyKen   = false,   -- Just Use Skill when Player Active Ken
    }

    -- Trạng thái các mục Race V4 (logic ở khối "RACE V4" phía dưới)
    local RV = {
        gear = "Omega", stack = false, hop = false, multiTrial = false,
        multiSet = {}, visited = {}, slotType = {}, strictSlots = false, lastErr = {}, st = { v = nil, at = 0 },
        lastHop = 0, triedJobs = {}, hopToggle = nil, inv = nil, invAt = 0,
    }

    local TRIAL_DOOR_CF = CFrame.new(28282.5703125, 14896.8505859375, 105.1042709350586)
    local TRIAL_NAMES = {
        "Trial of the Machine", "Trial of Speed", "Trial of Strength", "Trial of Water",
        "Trial of the King", "Trial of Carnage", "Trial of Flames",
    }
    local SKILL_ORDER = { "Melee", "Sword", "Gun", "Blox Fruit" }
    local COOLDOWN_KEYS = { "GunCooldown", "MeleeCooldown", "SwordCooldown", "BloxFruitCooldown" }

    local verifiedTrial = false -- getgenv().VerifyTrial của gốc
    local unsupportedWarned = false

    -- ---------- UI ----------
    local TrialSection = V4Tab:CreateSection("Race V4")
    local V4Status = TrialSection:CreateLabel({ Name = "Trial: ⚫ OFF" })
    local function SetStatus(text)
        pcall(function() V4Status:Set(text) end)
    end

    -- ---------- Hàm dùng chung ----------
    local function GetHrp()
        local char = lp.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    local function IsDead()
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        return not hum or hum.Health <= 0
    end

    local function Alive(m)
        if not m or not m.Parent then return false end
        local hum = m:FindFirstChildWhichIsA("Humanoid")
        return hum ~= nil and hum.Health > 0 and m:FindFirstChild("HumanoidRootPart") ~= nil
    end

    local function RaidTimerVisible()
        local ok, v = pcall(function() return lp.PlayerGui.Main.TopHUDList.RaidTimer.Visible end)
        return ok and v == true
    end

    -- GetTempleOfTime (5136): Temple chưa bị client "mượn" (ClientBorrowed)
    local function GetTemple()
        local map = Workspace:FindFirstChild("Map")
        local temple = map and map:FindFirstChild("Temple of Time")
        if temple and not temple:GetAttribute("ClientBorrowed") then return temple end
        return nil
    end

    local function Forcefield()
        local map = Workspace:FindFirstChild("Map")
        local temple = map and map:FindFirstChild("Temple of Time")
        local border = temple and temple:FindFirstChild("FFABorder")
        return border and border:FindFirstChild("Forcefield")
    end

    local function Loc(name)
        local origin = Workspace:FindFirstChild("_WorldOrigin")
        local locs = origin and origin:FindFirstChild("Locations")
        return locs and locs:FindFirstChild(name)
    end

    local function DistTo(position)
        local hrp = GetHrp()
        if not hrp or not position then return math.huge end
        return (hrp.Position - position).Magnitude
    end

    local function InTrial(locName, radius)
        local p = Loc(locName)
        return p ~= nil and DistTo(p.Position) <= (radius or 1000)
    end

    local function VerifyNearbyTrial()
        for _, name in ipairs(TRIAL_NAMES) do
            local p = Loc(name)
            if p and DistTo(p.Position) < 1500 then return true end
        end
        return false
    end

    local function PressKey(code)
        pcall(function() VIM:SendKeyEvent(true, code, false, game) end)
        task.wait()
        pcall(function() VIM:SendKeyEvent(false, code, false, game) end)
    end

    local function EquipTip(tip)
        local tool = NameWeapon(tip)
        local char = lp.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if tool and hum and tool.Parent ~= char then
            pcall(function() hum:EquipTool(tool) end)
        end
        return tool
    end

    -- Đặt điểm ngắm cho skill trái (hook trong khối Hold and Select Skill, hiệu lực 0.5s)
    local function SetAim(cf)
        local env = getgenv()
        env.AimPos        = cf
        env.PhongAimUntil = tick() + 0.5
        pcall(SkillApi.EnsureAimHook)
    end

    -- Bấm skill đã chọn (tab Hold and Select Skill) của vũ khí đầu tiên đang sẵn sàng
    local function PressAnySkill(aimCf)
        if aimCf then SetAim(aimCf) end
        for _, tip in ipairs(SKILL_ORDER) do
            local tool = NameWeapon(tip)
            local key = tool and SkillApi.FindReadyKey(tool, true)
            if key then
                EquipTip(tip)
                SkillApi.PressAsync(key, tip)
                return true
            end
        end
        return false
    end

    -- ---------- Quái trong trial ----------
    -- TrialHuman (16880) / TrialGhoul (16892)
    local function TrialMob(locName)
        local loc = Loc(locName)
        if not loc or DistTo(loc.Position) > 1000 then return nil end
        local enemies = Workspace:FindFirstChild("Enemies")
        if not enemies then return nil end
        for _, m in ipairs(enemies:GetChildren()) do
            local r = m:FindFirstChild("HumanoidRootPart")
            if Alive(m) and r and (r.Position - loc.Position).Magnitude <= 1000 then
                return m
            end
        end
        return nil
    end

    local function FightMob(mob, stillValid)
        repeat
            task.wait()
            local r = mob:FindFirstChild("HumanoidRootPart")
            if not r then break end
            SizePart(mob)
            local fruit = SelectedWeapon and SelectedWeapon:Get() == "Blox Fruit"
            BnnToTarget(r.CFrame * CFrame.new(fruit and -7 or 7, 20, 0))
            ClickM1(mob)
        until not V4.trial or not Alive(mob) or not stillValid()
    end

    local function RunKillMobTrial(locName)
        repeat
            task.wait()
            local mob = TrialMob(locName)
            if mob then
                FightMob(mob, function() return RaidTimerVisible() and InTrial(locName) end)
            end
        until not V4.trial or not RaidTimerVisible() or not InTrial(locName)
    end

    -- GetSeaBeastTrial (16915)
    local function GetSeaBeastTrial()
        local map = Workspace:FindFirstChild("Map")
        if not map or not map:FindFirstChild("FishmanTrial") then return nil end
        local water = Loc("Trial of Water")
        local beasts = Workspace:FindFirstChild("SeaBeasts")
        if not water or not beasts then return nil end
        for _, b in ipairs(beasts:GetChildren()) do
            local r = b:FindFirstChild("HumanoidRootPart")
            local hp = b:FindFirstChild("Health")
            if string.find(b.Name, "SeaBeast") and r and (r.Position - water.Position).Magnitude <= 1500
                and hp and hp.Value > 0 then
                return b
            end
        end
        return nil
    end

    -- TeleportSeabeast2 (16939)
    local function TeleportSeabeast(beast)
        local r = beast:FindFirstChild("HumanoidRootPart")
        if not r then return end
        if (Vector3.new(0, r.Position.Y, 0) - Vector3.new(0, -60, 0)).Magnitude <= 175 then
            BnnToTarget(r.CFrame * CFrame.new(0, 200, 50))
        else
            BnnToTarget(CFrame.new(r.Position.X, 140, r.Position.Z))
        end
    end

    local function TempleBarrierUp()
        local ff = Forcefield()
        return ff ~= nil and ff.Transparency == 0
    end

    -- Từng trial theo race (nhánh R == ... trong AutoTrialV4)
    local function RunRaceTrial(race)
        if race == "Human" then
            RunKillMobTrial("Trial of Strength")

        elseif race == "Ghoul" then
            RunKillMobTrial("Trial of Carnage")

        elseif race == "Skypiea" then
            repeat
                task.wait()
                if InTrial("Trial of the King") then
                    local map = Workspace:FindFirstChild("Map")
                    local finish = map and map:FindFirstChild("SkyTrial")
                        and map.SkyTrial:FindFirstChild("Model")
                        and map.SkyTrial.Model:FindFirstChild("FinishPart")
                    if finish then
                        BnnToTarget(finish.CFrame)
                        task.wait(3)
                    end
                end
            until not V4.trial or not RaidTimerVisible() or TempleBarrierUp()

        elseif race == "Fishman" then
            -- Gốc chỉ lấy con thú biển một lần; ở đây lấy lại mỗi vòng để không bị đứng khi con mới xuất hiện
            repeat
                task.wait()
                if InTrial("Trial of Water", 1500) then
                    local beast = GetSeaBeastTrial()
                    local r = beast and beast:FindFirstChild("HumanoidRootPart")
                    if r then
                        TeleportSeabeast(beast)
                        if DistTo(r.Position) < 400 then
                            PressAnySkill(CFrame.new(r.Position.X, 40, r.Position.Z))
                        end
                    end
                end
            until not V4.trial or not RaidTimerVisible() or TempleBarrierUp() or not InTrial("Trial of Water", 1500)

        elseif race == "Mink" then
            repeat
                task.wait()
                if InTrial("Trial of Speed") then
                    local start = Workspace:FindFirstChild("StartPoint")
                    if start then BnnToTarget(start.CFrame * CFrame.new(0, 2, 0)) end
                end
            until not V4.trial or not RaidTimerVisible() or not InTrial("Trial of Speed")

        elseif race == "Cyborg" then
            repeat
                task.wait()
                BnnToTarget(TRIAL_DOOR_CF)
            until not V4.trial or not RaidTimerVisible()

        else
            if not unsupportedWarned then
                unsupportedWarned = true
                Window:Notify({
                    Title = "PhongdzHub",
                    Content = "Race " .. tostring(race) .. " has no trial in Auto Trial.",
                    Duration = 4,
                })
            end
            task.wait(1)
        end
    end

    -- CheckMultiPlayerNearDoor (16834), bản rút gọn: >= 2 người khác đứng gần cửa race của họ (< 100 studs)
    local function PlayersNearDoor(temple)
        local count = 0
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp then
                local ch   = p.Character
                local hrp  = ch and ch:FindFirstChild("HumanoidRootPart")
                local race = p:FindFirstChild("Data") and p.Data:FindFirstChild("Race")
                if hrp and race then
                    local ok, door = pcall(function()
                        return temple[race.Value .. "Corridor"].Door.Door.RightDoor.Union
                    end)
                    if ok and door and (hrp.Position - door.Position).Magnitude < 100 then
                        count += 1
                    end
                end
            end
        end
        return count >= 2
    end

    -- ---------- Đi tới Temple of Time ----------
    -- Port từ vxeze.lua (7160-7258, TeleportTempleOfTime) — khớp với PullLeverV4 của banana (16517-16533).
    -- Không bay thẳng tới Temple (nằm ở y=14896, rất xa). Cách vào đúng:
    --   RaceV4Progress "Check": 1 → "Begin"; 0/nil → chưa mở; còn lại → đi tới NPC "Mysterious Force",
    --   kéo model Temple từ ReplicatedStorage.MapStash vào workspace.Map (BorrowTempleOfTime),
    --   rồi CommF_:InvokeServer("RaceV4Progress", "Teleport").
    -- Temple chỉ có ở Sea 3. Hub chưa có hàm đổi Sea nên chỉ báo, không tự sang Sea 3.
    local SEA3_IDS = { 7449423635, 100117331123089 }
    local TEMPLE_POS    = Vector3.new(28282.5703125, 14896.8505859375, 105.1042709350586) -- đồng hồ Temple (banana)
    local TEMPLE_CENTER = Vector3.new(28609.39, 14896.53, 106.42)                         -- tâm Temple (vxeze)
    local notSea3Warned, lockedWarned = false, false
    local templeProgress = { value = nil, checked = 0 }
    local NPCManagerV4 = nil
    pcall(function() NPCManagerV4 = require(ReplicatedStorage.NPCManager) end)

    local function InSea3()
        return table.find(SEA3_IDS, game.PlaceId) ~= nil
    end

    local function InTempleArea()
        return InSea3() and DistTo(TEMPLE_CENTER) <= 3000
    end

    -- BorrowTempleOfTime (banana 5117 / vxeze 7160)
    local function BorrowTemple()
        local stash  = ReplicatedStorage:FindFirstChild("MapStash")
        local temple = stash and stash:FindFirstChild("Temple of Time")
        local map    = Workspace:FindFirstChild("Map")
        if not temple or not map then return end
        temple:SetAttribute("ClientBorrowed", true)
        temple.Parent = map
        task.spawn(function()
            local deadline = tick() + 30
            repeat
                task.wait(0.25)
            until temple.Parent ~= map or DistTo(TEMPLE_POS) < 1000 or tick() > deadline
            temple:SetAttribute("ClientBorrowed", nil)
            if DistTo(TEMPLE_POS) >= 1000 and temple.Parent == map then
                temple.Parent = stash
            end
        end)
    end

    -- GetTempleProgress (vxeze 7202): cache 5s
    local function GetTempleProgress()
        if tick() - templeProgress.checked > 5 then
            templeProgress.checked = tick()
            local ok, v = pcall(function() return CommF:InvokeServer("RaceV4Progress", "Check") end)
            templeProgress.value = ok and v or nil
            if templeProgress.value == 0 then
                local ok2, open = pcall(function() return CommF:InvokeServer("CheckTempleDoor") end)
                if ok2 and open then templeProgress.value = 2 end
            end
        end
        return templeProgress.value
    end

    -- DetectNpc: NPC đã load gần nhất, không có thì hỏi NPCManager
    local function FindNpc(name)
        local hrp = GetHrp()
        if not hrp then return nil end
        local best, bestDist = nil, math.huge
        for _, folder in pairs({ Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
            if folder then
                for _, npc in ipairs(folder:GetChildren()) do
                    if npc.Name == name and npc:GetAttribute("NPCLoaded") and npc:GetAttribute("NPCReady") then
                        local d = (hrp.Position - npc:GetPivot().Position).Magnitude
                        if d < bestDist then best, bestDist = npc, d end
                    end
                end
            end
        end
        if best then return best end
        if NPCManagerV4 then
            local ok, inst = pcall(function()
                return NPCManagerV4.getNPCsByName(name)[1]._modelState._instance
            end)
            if ok then return inst end
        end
        return nil
    end

    -- TeleportTempleOfTime (vxeze 7218), một bước
    local function GoToTemple()
        if not InSea3() then
            if not notSea3Warned then
                notSea3Warned = true
                Window:Notify({
                    Title = "PhongdzHub",
                    Content = "Temple of Time is only in Sea 3. Go to Sea 3 and turn Auto Trial on again.",
                    Duration = 5,
                })
            end
            SetStatus("Trial: ⚠️ Not in Sea 3")
            return
        end

        -- Đã ở vùng Temple: không tự bay tới đồng hồ (đó là chức năng riêng), chỉ chờ Temple load xong
        if InTempleArea() then
            SetStatus("Trial: ⏳ In the Temple area, waiting for Temple to load")
            return
        end

        local progress = GetTempleProgress()
        if progress == 1 then
            templeProgress.checked = 0
            SetStatus("Trial: 🔓 RaceV4Progress Begin")
            pcall(function() CommF:InvokeServer("RaceV4Progress", "Begin") end)
            return
        end
        if not progress or progress == 0 then
            if not lockedWarned then
                lockedWarned = true
                Window:Notify({
                    Title = "PhongdzHub",
                    Content = "Temple of Time not open (RaceV4Progress = " .. tostring(progress) .. ").",
                    Duration = 5,
                })
            end
            SetStatus("Trial: 🔒 Temple not open")
            return
        end

        local npc = FindNpc("Mysterious Force")
        if not npc then
            SetStatus("Trial: 🔎 Looking for Mysterious Force NPC")
            return
        end
        if lp:DistanceFromCharacter(npc:GetPivot().Position) > 10 then
            SetStatus("Trial: 🧭 Going to Mysterious Force")
            BnnToTarget(npc:GetPivot() * CFrame.new(0, 0, 4))
            return
        end
        SetStatus("Trial: 🌀 RaceV4Progress Teleport")
        BorrowTemple()
        pcall(function() CommF:InvokeServer("RaceV4Progress", "Teleport") end)
        task.wait(1)
    end

    -- AutoTrialV4 (17012-17197), một bước
    local function TrialStep()
        if IsDead() then return end
        -- Stack Train: còn phải train thì để Auto Finish Train Quest chạy, chưa vào trial
        if RV.finishTrain and RV.stack and RV.CheckGoTrain() then return end
        if RV.hop then
            local clock = Lighting.ClockTime
            local moon = RV.CheckMoon()
            if (moon == "Full Moon" and not (clock > 5 and clock < 12)) or moon == "Next Night" then
                RV.hop = false
                pcall(function() RV.hopToggle:Set(false) end)
                task.wait(3)
            else
                RV.Hop()
                return
            end
        end
        local temple = GetTemple()

        -- Cổng vào của vxeze (26788): chưa ở vùng Temple và không ở gần trial nào thì đi vào Temple.
        -- Dùng vị trí thay vì "Temple có trong map hay không" như banana, để không bay tới cửa từ đảo khác.
        if not InTempleArea() and not VerifyNearbyTrial() then
            GoToTemple()
            return
        end

        local ff = temple and temple:FindFirstChild("FFABorder") and temple.FFABorder:FindFirstChild("Forcefield")
        local trialPhase = (ff ~= nil and ff.Transparency == 1) or VerifyNearbyTrial()

        if trialPhase then
            if RaidTimerVisible() then
                if VerifyNearbyTrial() then verifiedTrial = true end

                -- Chờ được đưa vào khu trial (tối đa 90s)
                local t0 = tick()
                repeat task.wait() until not V4.trial or VerifyNearbyTrial() or not RaidTimerVisible() or tick() - t0 > 90
                if not V4.trial or not RaidTimerVisible() then return end

                local race = lp.Data.Race.Value
                SetStatus("Trial: ⚔️ Doing trial " .. tostring(race))
                RunRaceTrial(race)
            else
                if not temple then return end
                -- Chưa bắt đầu: đứng ở cửa corridor của race mình
                local race = lp.Data.Race.Value
                local ok, door = pcall(function()
                    return temple[race .. "Corridor"].Door.Door.RightDoor.Union
                end)
                if not ok or not door then return end
                SetStatus("Trial: 🚪 Waiting at the door of " .. tostring(race))
                if lp:DistanceFromCharacter(door.Position) > 8 then
                    BnnToTarget(door.CFrame)
                end
                if RV.multiTrial and RV.CheckMultiTeleDoor() and lp:DistanceFromCharacter(door.Position) <= 8 then
                    PressKey(Enum.KeyCode.T)
                    return
                end
                if V4.doorV3 and PlayersNearDoor(temple) then
                    PressKey(Enum.KeyCode.T)
                end
            end
        elseif verifiedTrial then
            -- Trial vừa xong: tắt Auto Trial trừ khi đang bật Auto Reset Character
            if not RV.multiTrial and not V4.resetChar then
                V4.trial = false
                pcall(function() ToggleAutoTrial:Set(false) end)
                SetStatus("Trial: ✅ Xong trial")
            end
            verifiedTrial = false
        end
    end

    -- ---------- Công tắc trong tab ----------
    -- =====================================================
    -- RACE V4 (banana 16369-16777): No Frog … Multi Trial, đúng thứ tự banana
    --   Auto Buy Gear / Auto Choose Gears / Auto Finish Train Quest dùng UpgradeRace + TempleClock của game
    --   Auto Pull Lever cần Valkyrie Helm + Mirror Fractal; Hop dùng đổi server ngẫu nhiên (banana hỏi dịch vụ riêng)
    -- =====================================================
    do
        local LOOPS = {}
        function RV.Loop(key, on, interval, fn)
            RV[key] = on == true
            if not RV[key] or LOOPS[key] then return end
            LOOPS[key] = true
            task.spawn(function()
                while RV[key] and not Window.Destroyed do
                    local ok, err = pcall(fn)
                    if not ok and RV.lastErr[key] ~= tostring(err) then
                        RV.lastErr[key] = tostring(err)
                        warn("[Race V4] " .. key .. ": " .. tostring(err))
                    end
                    task.wait(interval)
                end
                LOOPS[key] = nil
            end)
        end

        function RV.Notify(text)
            pcall(function() Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 4 }) end)
        end

        -- ---------- Trạng thái Ancient One (CheckAcientOneStatus, cache 1s) ----------
        function RV.RawStatus()
            local char = lp.Character
            if not char or not char:FindFirstChild("RaceTransformed") then
                return "You have yet to achieve greatness"
            end
            local code, count, fragments = CommF:InvokeServer("UpgradeRace", "Check")
            count = tonumber(count) or 0
            if code == 1 or code == 3 then
                return "Required Train More"
            elseif code == 2 or code == 4 or code == 7 then
                return "Can Buy Gear With " .. tostring(fragments) .. " Fragments"
            elseif code == 5 then
                return "You Are Done Your Race."
            elseif code == 6 then
                return "Upgrades completed: " .. tostring(count - 2) .. "/3, Need Trains More"
            end
            if code ~= 8 then
                if code == 0 then return "Ready For Trial" end
                return "You have yet to achieve greatness"
            end
            return "Remaining " .. tostring(10 - count) .. " training sessions."
        end
        function RV.Status()
            if RV.st.v and tick() - RV.st.at < 1 then return RV.st.v end
            RV.st.v = RV.RawStatus()
            RV.st.at = tick()
            return RV.st.v
        end
        function RV.CheckGoTrain()
            local s = RV.Status()
            return s == "Required Train More"
                or string.find(s, "Upgrades completed", 1, true) ~= nil
                or string.find(s, "training sessions.", 1, true) ~= nil
                or string.find(s, "Can Buy Gear", 1, true) ~= nil
        end
        function RV.BuyGear()
            if string.find(RV.Status(), "Can Buy Gear", 1, true) then
                CommF:InvokeServer("UpgradeRace", "Buy")
                RV.st.v = nil
            end
        end
        function RV.TurnOnV4()
            local char = lp.Character
            local energy = char and char:FindFirstChild("RaceEnergy")
            local transformed = char and char:FindFirstChild("RaceTransformed")
            if not energy or energy.Value < 1 or not transformed or transformed.Value then return end
            local tool = lp.Backpack:FindFirstChild("Awakening") or char:FindFirstChild("Awakening")
            if tool then tool.RemoteFunction:InvokeServer(true) end
        end

        -- ---------- Chọn Gear (DetectGearUp / ChooseGearV4, banana 14455-14560) ----------
        function RV.DetectGearUp(info)
            local gui = lp.PlayerGui:FindFirstChild("TempleGui")
            local holder = gui and gui:FindFirstChild("LocalScriptTemple")
            local buttonsModule = holder and holder:FindFirstChild("Buttons")
            if not buttonsModule then return nil end
            local s = require(buttonsModule)
            info = info or CommF:InvokeServer("TempleClock", "Check")
            if type(info) ~= "table" or type(info.RaceDetails) ~= "table" then return nil end

            local d = info.RaceDetails
            local canPick = info.HadPoint == true
            local unlocked = (tonumber(info.RaceLevel) or 0) >= 2
            local function gearType(v) return v == "A" and "Alpha" or v == "B" and "Omega" or "Blank" end
            local sum = (d.A or 0) + (d.B or 0)

            s.Gear1.GearType = "Default"
            s.Gear4.GearType = "Default"
            s.Gear5.GearType = "Default"
            s.Gear2.GearType = "Alpha"
            s.Gear2.CanSelect = false
            s.Gear3.CanSelect = false
            s.Gear2.GearType = gearType(d.Gears and d.Gears[1])
            s.Gear3.GearType = gearType(d.Gears and d.Gears[2])
            s.Gear4.GearType = gearType(d.Gears and d.Gears[3])
            s.Gear2.Unlocked = sum >= 0 and unlocked or false
            s.Gear3.Unlocked = sum >= 1 and unlocked or false
            s.Gear4.Unlocked = sum >= 2 and unlocked or false
            s.Gear5.CanSelect = false
            s.Gear5.Unlocked = false
            if (d.C or 0) >= 1 then s.Gear5.Unlocked = true end
            s.Gear1.Unlocked = true
            if not unlocked then
                s.Gear1.CanSelect = true
                s.Gear1.GearType = "Blank"
                canPick = true
            else
                s.Gear1.CanSelect = false
                s.Gear1.GearType = "Default"
            end
            if not canPick then
                s.Gear2.CanSelect = false
                s.Gear3.CanSelect = false
                s.Gear4.CanSelect = false
            else
                s.Gear2.CanSelect = sum == 0 and unlocked or false
                s.Gear3.CanSelect = sum == 1 and unlocked or false
                s.Gear4.CanSelect = sum >= 2 and unlocked or false
                if sum >= 3 then
                    s.Gear2.CanSelect = true
                    s.Gear3.CanSelect = true
                    s.Gear4.CanSelect = true
                    local a, b, c = s.Gear2.GearType, s.Gear3.GearType, s.Gear4.GearType
                    if a == "Alpha" and b == "Alpha" and c == "Omega" then
                        s.Gear4.CanSelect = false
                    elseif a == "Omega" and b == "Omega" and c == "Alpha" then
                        s.Gear4.CanSelect = false
                    elseif a == "Alpha" and b == "Omega" and c == "Omega" then
                        s.Gear4.CanSelect = false
                        s.Gear2.CanSelect = false
                    elseif a == "Omega" and b == "Alpha" and c == "Omega" then
                        s.Gear4.CanSelect = false
                        s.Gear3.CanSelect = false
                    elseif a == "Omega" and b == "Alpha" and c == "Alpha" then
                        s.Gear4.CanSelect = false
                        s.Gear2.CanSelect = false
                    elseif a == "Alpha" and b == "Omega" and c == "Alpha" then
                        s.Gear4.CanSelect = false
                        s.Gear3.CanSelect = false
                    end
                end
            end
            for i = 1, 5 do
                local gear = s["Gear" .. i]
                if gear and gear.CanSelect then return "Gear" .. i end
            end
            return nil
        end
        function RV.ChooseGear()
            local info = CommF:InvokeServer("TempleClock", "Check")
            if type(info) ~= "table" or not info.HadPoint then return end
            local gear = RV.DetectGearUp(info)
            if not gear then return end
            -- Loại theo từng ô (Gear 2/3/4); "Follow Select Gear V4" hoặc ô khác thì dùng loại chung
            local pick = RV.slotType[gear]
            local kind = (pick == "Alpha" or pick == "Omega") and pick or (RV.gear == "Alpha" and "Alpha" or "Omega")
            CommF:InvokeServer("TempleClock", "SpendPoint", gear, kind)
            local after = CommF:InvokeServer("TempleClock", "Check")
            if not RV.strictSlots and type(after) == "table" and after.HadPoint and RV.DetectGearUp(after) == gear then
                CommF:InvokeServer("TempleClock", "SpendPoint", gear, kind == "Alpha" and "Omega" or "Alpha")
            end
        end

        -- ---------- Train Quest (banana 16622-16687) ----------
        -- e = 4 mob Haunted Castle (khai báo gốc ở banana 6941), N = danh sách loại mob đã ghé
        RV.TRAIN_MOBS = { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" }
        function RV.NearestMob(names)
            local hrp = GetHrp()
            local enemies = Workspace:FindFirstChild("Enemies")
            if not hrp or not enemies then return nil end
            local best, bestDist = nil, math.huge
            for _, m in ipairs(enemies:GetChildren()) do
                if table.find(names, m.Name) and Alive(m) then
                    local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
                    if d < bestDist then best, bestDist = m, d end
                end
            end
            return best
        end
        function RV.SpawnFor(name)
            local hrp = GetHrp()
            if not hrp then return nil end
            local best, bestDist = nil, math.huge
            for _, p in ipairs(GetSpawnParts()) do
                if p.Parent and not p:FindFirstChild("Ignored")
                    and (CleanMobName(p.Name) == name or CleanMobName(p:GetAttribute("DisplayName")) == name) then
                    local d = (p.Position - hrp.Position).Magnitude
                    if d < bestDist then best, bestDist = p, d end
                end
            end
            return best
        end
        function RV.TrainStep()
            if RV.stack and not RV.CheckGoTrain() then return end
            RV.TurnOnV4()
            RV.BuyGear()
            local mob = RV.NearestMob(RV.TRAIN_MOBS)
            if mob then
                repeat
                    task.wait()
                    SizePart(mob)
                    BringMob(mob)
                    EquipSelectedWeapon()
                    ClickM1(mob)
                    local mh = mob:FindFirstChild("HumanoidRootPart")
                    if mh then
                        local cat = (SelectedWeapon and SelectedWeapon:Get()) or "Melee"
                        BnnToTarget(mh.CFrame * (cat == "Blox Fruit" and CFrame.new(-7, 20, 0) or CFrame.new(7, 20, 0)))
                    end
                until not Alive(mob) or not RV.finishTrain or not RV.CheckGoTrain() or Window.Destroyed
                return
            end
            if #RV.visited >= #RV.TRAIN_MOBS then
                RV.visited = {}
                return
            end
            local name
            for _, n in ipairs(RV.TRAIN_MOBS) do
                if not table.find(RV.visited, n) then name = n break end
            end
            table.insert(RV.visited, name)
            local spawnPart = RV.SpawnFor(name)
            if spawnPart then
                repeat
                    task.wait()
                    BnnToTarget(spawnPart.CFrame * CFrame.new(0, 60, 0))
                until DistTo(spawnPart.Position) <= 100
                    or RV.NearestMob(RV.TRAIN_MOBS)
                    or not RV.finishTrain or not RV.CheckGoTrain() or Window.Destroyed
                task.wait(1)
            end
        end

        -- ---------- Pull Lever (banana 16369-16579) ----------
        RV.LEVER_CF = CFrame.new(28576.4688, 14935.9512, 75.469101, -1, -4.22219593E-8, 1.13133396E-8,
            0, -0.258819044, -0.965925813, 4.37113883E-8, -0.965925813, 0.258819044)
        RV.ABILITIES = { "Last Resort", "Agility", "Water Body", "Heavenly Blood", "Energy Core", "Heightened Senses" }

        -- CheckItemInventory: ưu tiên hệ ItemReplicationService như banana, rồi tới getInventory, rồi Backpack/Character
        function RV.InventoryNames()
            if RV.inv and tick() - RV.invAt < 1 then return RV.inv end
            local names = {}
            pcall(function()
                local IRS = require(ReplicatedStorage:WaitForChild("ItemReplicationService"))
                local cfg = require(ReplicatedStorage:WaitForChild("ItemConfig"))
                local KEYS = IRS.KEYS
                for _, item in IRS:GetItems(KEYS.QUANTITY) do
                    if item.Value and item.Value > 0 then
                        local ok, c = pcall(function() return cfg.match(item.ItemId):unwrap() end)
                        if ok and c and c.Display then
                            local key = c.Index and c.Index.StorageKey
                            local nm = c.Display.Category == "Blox Fruit"
                                and (key or c.Display.Name) or (c.Display.Name or key)
                            if nm then names[nm] = true end
                        end
                    end
                end
            end)
            pcall(function()
                local inv = CommF:InvokeServer("getInventory")
                if type(inv) == "table" then
                    for _, it in pairs(inv) do
                        if type(it) == "table" and it.Name then names[it.Name] = true end
                    end
                end
            end)
            for _, container in ipairs({ lp.Backpack, lp.Character }) do
                if container then
                    for _, c in ipairs(container:GetChildren()) do names[c.Name] = true end
                end
            end
            RV.inv, RV.invAt = names, tick()
            return names
        end

        function RV.BlueGear()
            local island = Workspace.Map:FindFirstChild("MysticIsland")
            if not island then return nil end
            for _, m in ipairs(island:GetChildren()) do
                if m:IsA("MeshPart") and m.MeshId == "rbxassetid://10153114969" then return m end
            end
            return nil
        end
        function RV.HighestPoint()
            local island = Workspace.Map:FindFirstChild("MysticIsland")
            if not island then return nil end
            for _, m in ipairs(island:GetDescendants()) do
                if m:IsA("MeshPart") and m.MeshId == "rbxassetid://6745037796" then return m end
            end
            return nil
        end
        function RV.HasAbility()
            for _, container in ipairs({ lp.Backpack, lp.Character }) do
                if container then
                    for _, c in ipairs(container:GetChildren()) do
                        if table.find(RV.ABILITIES, c.Name) then return true end
                    end
                end
            end
            return false
        end
        function RV.IsNight()
            local t = Lighting.ClockTime
            return t >= 18 or t < 5
        end
        function RV.GoDealer()
            local npc = FindNpc("Advanced Fruit Dealer")
            if npc then
                local part = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
                if part then BnnToTarget(part.CFrame) return true end
            end
            return false
        end
        function RV.CollectBlueGear()
            if not RV.HighestPoint() and RV.GoDealer() then return end
            local gear = RV.BlueGear()
            local hrp = GetHrp()
            if not gear or not hrp then return end
            if not gear.CanCollide and gear.Transparency ~= 1 then
                local old = hrp:FindFirstChild("Agility")
                if old then old:Destroy() end
                BnnToTarget(gear.CFrame)
            elseif gear.Transparency == 1 then
                local peak = RV.HighestPoint()
                if peak and (peak.CFrame * CFrame.new(0, 211.88, 0).Position - hrp.Position).Magnitude > 10 then
                    BnnToTarget(peak.CFrame * CFrame.new(0, 211.88, 0))
                else
                    lp.CameraMode = Enum.CameraMode.LockFirstPerson
                    lp.CameraMode = Enum.CameraMode.Classic
                    local t0 = tick()
                    repeat
                        task.wait()
                        local cam = Workspace.CurrentCamera
                        cam.CFrame = CFrame.new(cam.CFrame.Position, Lighting:GetMoonDirection() + cam.CFrame.Position)
                    until tick() - t0 >= 3 or not RV.pullLever
                    pcall(function() VIM:SendKeyEvent(true, Enum.KeyCode.T, false, game) end)
                    task.wait(0.5)
                    pcall(function() VIM:SendKeyEvent(false, Enum.KeyCode.T, false, game) end)
                    if not RV.HasAbility() and not hrp:FindFirstChild("Agility") then
                        local fx = ReplicatedStorage.FX:FindFirstChild("Agility")
                        if fx then
                            local clone = fx:Clone()
                            clone.Parent = hrp
                            clone.Enabled = false
                        end
                    end
                    task.wait(1.5)
                end
            end
        end
        function RV.PullLeverStep()
            local names = RV.InventoryNames()
            if not names["Valkyrie Helm"] or not names["Mirror Fractal"] then
                RV.Notify("Not Valkyrie Helm or not Mirror Fractal")
                task.wait(5)
                return
            end
            local hrp = GetHrp()
            if not hrp then return end
            if not CommF:InvokeServer("CheckTempleDoor") then
                local step = CommF:InvokeServer("RaceV4Progress", "Check")
                if step == 1 then
                    CommF:InvokeServer("RaceV4Progress", "Begin")
                    return
                elseif step == 2 then
                    local cf = CFrame.new(3032.780029296875, 2280.85107421875, -7325.47802734375)
                    BnnToTarget(cf)
                    if (cf.Position - hrp.Position).Magnitude < 8 then
                        CommF:InvokeServer("RaceV4Progress", "Teleport")
                    end
                    return
                elseif step == 3 then
                    CommF:InvokeServer("RaceV4Progress", "Continue")
                    return
                end
                local island = Workspace.Map:FindFirstChild("MysticIsland")
                if island and RV.IsNight() then
                    RV.CollectBlueGear()
                elseif island then
                    if not RV.HighestPoint() and RV.GoDealer() then return end
                    local peak = RV.HighestPoint()
                    if peak and (peak.CFrame * CFrame.new(0, 211.88, 0).Position - hrp.Position).Magnitude > 10 then
                        BnnToTarget(peak.CFrame * CFrame.new(0, 211.88, 0))
                    end
                elseif RV.hop then
                    RV.Hop()
                end
            else
                -- Vào Temple of Time giống Auto Trial: RaceV4Progress → NPC Mysterious Force → Teleport.
                -- Banana bay thẳng tới cửa, nhưng cửa chỉ tới được sau khi đã được đưa vào Temple.
                if not InTempleArea() then
                    GoToTemple()
                    return
                end
                local temple = GetTemple()
                if not temple then return end -- đã tới nơi, chờ Temple load xong
                SetStatus("Pull Lever: 🧲 Going to pull the lever")
                local lever = temple.Lever
                local z = lever.Lever.CFrame.Z
                if z > RV.LEVER_CF.Z + 0.2 or z < RV.LEVER_CF.Z - 0.2 then
                    if (hrp.Position - lever.Part.Position).Magnitude > 10 then
                        BnnToTarget(lever.Part.CFrame)
                    else
                        fireproximityprompt(lever.Prompt.ProximityPrompt, 1)
                    end
                else
                    RV.Notify("Done Pull Lever")
                    task.wait(5)
                end
            end
        end

        -- ---------- Đổi server một lần (HopServer) ----------
        function RV.Hop()
            if tick() - RV.lastHop < 8 then return end
            RV.lastHop = tick()
            local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
            if not browser then return end
            for page = 1, 100 do
                local ok, list = pcall(browser.InvokeServer, browser, page)
                if ok and type(list) == "table" then
                    for id in pairs(list) do
                        if id ~= game.JobId and not RV.triedJobs[id] then
                            RV.triedJobs[id] = true
                            pcall(browser.InvokeServer, browser, "teleport", id)
                            return
                        end
                    end
                end
            end
        end

        -- Mặt trăng (CheckMoon, banana 3798)
        function RV.CheckMoon()
            local id
            pcall(function()
                local sky = Lighting:FindFirstChild("FantasySky") or Lighting:FindFirstChild("Sky")
                id = sky and sky.MoonTextureId
            end)
            if id == "http://www.roblox.com/asset/?id=9709149431" then return "Full Moon" end
            if id == "http://www.roblox.com/asset/?id=9709149052" then return "Next Night" end
            return "Bad Moon"
        end

        -- ---------- Multi Trial ----------
        function RV.PlayerNames()
            local list = {}
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= lp then table.insert(list, p.Name) end
            end
            table.sort(list)
            return list
        end
        function RV.CheckMultiTeleDoor()
            local temple = GetTemple()
            if not temple then return false end
            local count = 0
            for name in pairs(RV.multiSet) do
                local p = Players:FindFirstChild(name)
                local hrp = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                local data = p and p:FindFirstChild("Data")
                local race = data and data:FindFirstChild("Race") and data.Race.Value
                if hrp and race then
                    local ok, door = pcall(function() return temple[race .. "Corridor"].Door.Door.RightDoor.Union end)
                    if ok and door and (hrp.Position - door.Position).Magnitude < 100 then count += 1 end
                end
            end
            return count >= 2
        end

        -- ---------- Giao diện: hộp chọn nhiều + nút ----------
        function RV.FindBoxHolder(title)
            local roots = {}
            pcall(function() if gethui then table.insert(roots, gethui()) end end)
            table.insert(roots, game:GetService("CoreGui"))
            table.insert(roots, lp:FindFirstChildOfClass("PlayerGui"))
            for _, root in ipairs(roots) do
                for _, d in ipairs(root:GetDescendants()) do
                    if d.Name == "MultiSelectionBox" and d:IsA("Frame") then
                        local header = d:FindFirstChild("SelectionHeader")
                        if header then
                            for _, t in ipairs(header:GetDescendants()) do
                                if t:IsA("TextLabel") and t.Text == title then return d end
                            end
                        end
                    end
                end
            end
            return nil
        end
        function RV.AddButton(section, name, callback)
            local function run()
                local ok, err = pcall(callback)
                if not ok then RV.Notify(name .. ": error " .. tostring(err)) end
            end
            local made = false
            if type(section.CreateActionButton) == "function" then
                made = pcall(function()
                    section:CreateActionButton({
                        Name = name, Callback = run,
                        Height = 30, ButtonWidth = 72, ButtonHeight = 22, TextSize = 11,
                    })
                end)
            end
            if not made then section:CreateButton({ Name = name, Callback = run }) end
        end
        function RV.BuildPlayerBox()
            local picked = {}
            for name in pairs(RV.multiSet) do
                if Players:FindFirstChild(name) then table.insert(picked, name) end
            end
            RV.multiSet = {}
            for _, n in ipairs(picked) do RV.multiSet[n] = true end
            TrialSection:CreateMultiSelectionBox({
                Name = "Select Players Multi", Options = RV.PlayerNames(), Defaults = picked, Height = 150,
                Callback = function(list)
                    RV.multiSet = {}
                    for _, n in ipairs(list) do RV.multiSet[n] = true end
                end,
            })
        end

        -- ---------- Công tắc theo thứ tự banana ----------
        TrialSection:CreateToggle({
            Name = "No Frog", Default = false,
            Callback = function(on)
                if not on then return end
                Lighting.FogEnd = 100000
                for _, d in ipairs(Lighting:GetDescendants()) do
                    if d:IsA("Atmosphere") then d:Destroy() end
                end
            end,
        })
        TrialSection:CreateToggle({
            Name = "Teleport Acient Clock", Default = false,
            Callback = function(on)
                RV.Loop("clock", on, 0.1, function()
                    local map = Workspace:FindFirstChild("Map")
                    local temple = map and map:FindFirstChild("Temple of Time")
                    local prompt = temple and temple:FindFirstChild("Prompt")
                    if prompt then
                        BnnToTarget(prompt:IsA("BasePart") and prompt.CFrame or prompt:GetPivot())
                    end
                end)
            end,
        })
        TrialSection:CreateToggle({
            Name = "Auto Buy Gear", Default = false,
            Callback = function(on) RV.Loop("buyGear", on, 0.2, RV.BuyGear) end,
        })
        TrialSection:CreateSelectionBox({
            Name = "Select Gear V4", Options = { "Alpha", "Omega" }, Default = "Omega",
            Placeholder = "Select Alpha or Omega", Height = 70,
            Callback = function(option) RV.gear = option end,
        })
        -- Hub thêm: chọn loại riêng cho từng ô (banana chỉ có một loại chung)
        for _, slot in ipairs({ "Gear2", "Gear3", "Gear4" }) do
            TrialSection:CreateSelectionBox({
                Name = "Type " .. slot, Options = { "Follow Select Gear V4", "Alpha", "Omega" },
                Default = "Follow Select Gear V4", Placeholder = "Type for " .. slot, Height = 90,
                Callback = function(option) RV.slotType[slot] = option end,
            })
        end
        TrialSection:CreateToggle({
            Name = "Strict Gear Type", Default = false,
            Callback = function(on) RV.strictSlots = on == true end,
        })
        TrialSection:CreateToggle({
            Name = "Auto Choose Gears", Default = false,
            Callback = function(on) RV.Loop("chooseGears", on, 0.3, RV.ChooseGear) end,
        })
        TrialSection:CreateToggle({
            Name = "Auto Finish Train Quest", Default = false,
            Callback = function(on)
                if on then RV.visited = {} end
                RV.Loop("finishTrain", on, 0, RV.TrainStep)
            end,
        })
        TrialSection:CreateToggle({
            Name = "Stack Train With Trial Race", Default = false,
            Callback = function(on) RV.stack = on == true end,
        })
        RV.hopToggle = TrialSection:CreateToggle({
            Name = "Hop Server [Trial Or Pull Lever]", Default = false,
            Callback = function(on) RV.hop = on == true end,
        })
        TrialSection:CreateToggle({
            Name = "Auto Pull Lever", Default = false,
            Callback = function(on) RV.Loop("pullLever", on, 0.1, RV.PullLeverStep) end,
        })
        if type(TrialSection.CreateMultiSelectionBox) == "function" then
            RV.BuildPlayerBox()
        end
        RV.AddButton(TrialSection, "Refresh Player", function()
            if type(TrialSection.CreateMultiSelectionBox) ~= "function" then return end
            local old = RV.FindBoxHolder("Select Players Multi")
            if not old then RV.Notify("Select Players Multi box not found to refresh.") return end
            local order = old.LayoutOrder
            old.Name = "MultiSelectionBoxOld"
            RV.BuildPlayerBox()
            local new = RV.FindBoxHolder("Select Players Multi")
            if new then new.LayoutOrder = order end
            old:Destroy()
        end)
        TrialSection:CreateToggle({
            Name = "Multi Trial", Default = false,
            Callback = function(on) RV.multiTrial = on == true end,
        })
    end

    TrialSection:CreateToggle({
        Name     = "Auto Reset Character",
        Default  = false,
        Callback = function(enabled) V4.resetChar = enabled == true end,
    })

    ToggleAutoTrial = TrialSection:CreateToggle({
        Name     = "Auto Trial",
        Default  = false,
        Callback = function(enabled)
            V4.trial = enabled == true
            if V4.trial then
                verifiedTrial = false
                unsupportedWarned = false
                notSea3Warned = false
                lockedWarned = false
                SetStatus("Trial: 🟢 ON")
            else
                pcall(CancelFlight)
                SetStatus("Trial: ⚫ OFF")
            end
        end,
    })

    TrialSection:CreateToggle({
        Name     = "Auto Turn On V3 Near Door",
        Default  = false,
        Callback = function(enabled) V4.doorV3 = enabled == true end,
    })


    -- Vòng chạy Auto Trial + Auto Reset Character (vòng gốc 17308-17327)
    task.spawn(function()
        while not Window.Destroyed do
            task.wait(0.1)
            if V4.trial then pcall(TrialStep) end
            pcall(function()
                if V4.resetChar then
                    local ff = Forcefield()
                    if ff and ff.Transparency ~= 1 then
                        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health > 0 then hum.Health = 0 end
                    end
                end
            end)
        end
    end)

    -- =====================================================
    -- KILL TRIAL
    -- =====================================================
    local KillSection = V4Tab:CreateSection("Kill Trial")
    local KillStatus = KillSection:CreateLabel({ Name = "Kill: ⚫ OFF" })

    KillSection:CreateSelectionBox({
        Name        = "Select Weapon Attack Trial",
        Options     = { "Melee", "Sword", "Blox Fruit" },
        Default     = "Melee",
        Placeholder = "Select player-fight weapon",
        Height      = 90,
        Callback    = function(option)
            if option then V4.weapon = option end
        end,
    })

    KillSection:CreateToggle({
        Name     = "Kill players When complete Trial",
        Default  = false,
        Callback = function(enabled)
            V4.kill = enabled == true
            pcall(function() KillStatus:Set(V4.kill and "Kill: 🟢 ON" or "Kill: ⚫ OFF") end)
            if V4.kill then
                SkillApi.EnsureAimHook()
                if not NameWeapon(V4.weapon) then
                    Window:Notify({
                        Title = "PhongdzHub",
                        Content = "Weapon " .. V4.weapon .. " not found in inventory.",
                        Duration = 4,
                    })
                end
            end
        end,
    })

    KillSection:CreateToggle({
        Name     = "Use Skill when Kill Player",
        Default  = false,
        Callback = function(enabled) V4.useSkill = enabled == true end,
    })

    KillSection:CreateToggle({
        Name     = "Just Use Skill when Player Active Ken",
        Default  = false,
        Callback = function(enabled) V4.onlyKen = enabled == true end,
    })


    -- PlayerTrial (17199): chọn người chơi còn sống đứng trong vùng Forcefield (dư 15 studs).
    -- Ưu tiên người đánh được (IsVulnerable) rồi tới gần nhất; người nằm trong skip[player] (mốc thời gian) bị xếp sau cùng,
    -- nhưng nếu chỉ còn họ thì vẫn chọn họ (không bao giờ để nhân vật đứng không).
    local function PlayerTrial(skip)
        local ff = Forcefield()
        if not ff then return nil end
        local half = ff.Size / 2 + Vector3.new(15, 15, 15)
        local myHrp = GetHrp()
        local best, bestPlayer, bestScore = nil, nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp then
                local ch  = p.Character
                local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 then
                    local rel = ff.CFrame:PointToObjectSpace(hrp.Position)
                    if math.abs(rel.X) <= half.X and math.abs(rel.Y) <= half.Y and math.abs(rel.Z) <= half.Z then
                        local score = myHrp and (hrp.Position - myHrp.Position).Magnitude or 0
                        if not IsVulnerable(ch) then score = score + 1000 end
                        if skip and skip[p] and skip[p] > tick() then score = score + 5000 end
                        if score < bestScore then best, bestPlayer, bestScore = ch, p, score end
                    end
                end
            end
        end
        return best, bestPlayer
    end

    -- AttackFunctionnhungSuperTrial (6049): AOE 80 studs có cả người chơi (người chơi tính range / 1.5)
    local function AttackPlayersAOE(range)
        local char = lp.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local stun = char:FindFirstChild("Stun")
        if stun and stun.Value ~= 0 then return end

        local origin = hrp.Position
        local results, seen = {}, {}
        local function scan(folder, isPlayerFolder)
            if not folder then return end
            for _, model in ipairs(folder:GetChildren()) do
                local mHrp = model ~= char and model:FindFirstChild("HumanoidRootPart")
                if mHrp then
                    local r = isPlayerFolder and range / 1.5 or range
                    if (mHrp.Position - origin).Magnitude < 10 + r + mHrp.Size.X / 2 then
                        for _, part in ipairs(model:GetChildren()) do
                            if part:IsA("BasePart") and BODY_PARTS[part.Name]
                                and (part.Position - origin).Magnitude <= r + mHrp.Size.X / 2 then
                                local rig = GetRigOfHitPart(part)
                                if rig and rig ~= char and not seen[rig] and IsVulnerable(rig) then
                                    seen[rig] = true
                                    table.insert(results, { rig, part })
                                end
                            end
                        end
                    end
                end
            end
        end
        scan(Workspace:FindFirstChild("Enemies"), false)
        scan(Workspace:FindFirstChild("Characters"), true)

        if #results > 0 then return FireHits(results) == true end
        return false
    end

    -- Cooldown của mục tiêu có đổi không (= vừa dùng skill)
    local lastCooldown = {}
    local function TargetUsedSkill(target)
        local attrs = target:GetAttributes()
        local used = false
        for _, key in ipairs(COOLDOWN_KEYS) do
            local v = attrs[key]
            if type(v) == "number" and v > 0 and lastCooldown[key] ~= v then
                used = true
            end
            lastCooldown[key] = v
        end
        return used
    end

    local function KillRunning()
        return V4.kill and RaidTimerVisible() and not IsDead()
    end

    -- Vòng Kill (17214-17305)
    -- Sửa so với bản cũ (hay bị khựng / đứng yên không đánh):
    --   * mỗi khung hình bọc pcall riêng: lỗi một lần không còn làm rớt cả vòng khoá mục tiêu rồi chờ 0.1s mới khoá lại
    --   * triệt vận tốc mỗi lần dịch chuyển để nhân vật không bị vật lý kéo trượt (nguyên nhân khựng)
    --   * theo dõi phát đánh trúng cuối: 1.5s không bắn trúng ai (mục tiêu miễn sát thương / kẹt) thì bỏ qua người đó 3s và chọn lại
    --   * mục tiêu chạy ra ngoài vùng Forcefield (dư 15 studs) thì chọn lại, không đuổi theo mãi
    --   * Ken: chỉ bấm E khi Blur có mà đang tắt (hoặc chưa có Blur thì thử mỗi 10s), tránh bấm lần hai làm TẮT Ken
    task.spawn(function()
        local lastKen = 0
        local skip = {}
        while not Window.Destroyed do
            task.wait(0.1)
            local okOuter, errOuter = pcall(function()
                if not V4.kill then return end
                local ff = Forcefield()
                if not ff or ff.Transparency == 1 or not RaidTimerVisible() then return end

                local target, targetPlayer = PlayerTrial(skip)
                if not target then return end
                table.clear(lastCooldown)
                local dodgeUntil = 0
                local lastHit = tick()
                local half = ff.Size / 2 + Vector3.new(15, 15, 15)

                repeat
                    task.wait()
                    local okStep, errStep = pcall(function()
                        local tHrp = target:FindFirstChild("HumanoidRootPart")
                        local hrp  = GetHrp()
                        if not tHrp or not hrp then target = nil return end

                        -- mục tiêu rời vùng đấu → chọn lại
                        local rel = ff.CFrame:PointToObjectSpace(tHrp.Position)
                        if math.abs(rel.X) > half.X or math.abs(rel.Y) > half.Y or math.abs(rel.Z) > half.Z then
                            target = nil
                            return
                        end

                        -- Bật Ken (E)
                        local blur = Lighting:FindFirstChild("Blur")
                        local kenGap = blur and 3 or 10
                        if not (blur and blur.Enabled) and tick() - lastKen > kenGap then
                            lastKen = tick()
                            task.spawn(PressKey, Enum.KeyCode.E)
                        end
                        SetAim(tHrp.CFrame)

                        if TargetUsedSkill(target) then dodgeUntil = tick() + 0.75 end
                        if tick() < dodgeUntil then
                            hrp.CFrame = tHrp.CFrame * CFrame.new(0, 50, 0)
                        else
                            hrp.CFrame = tHrp.CFrame * CFrame.new(0, 0, 4)
                        end
                        hrp.AssemblyLinearVelocity  = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero

                        task.spawn(function()
                            if AttackPlayersAOE(80) then
                                lastHit = tick()
                                return
                            end
                            -- Không phát nào qua bộ lọc (IsVulnerable / khoảng cách / bộ phận cơ thể): vẫn bắn thẳng vào mục tiêu
                            -- đang khoá, để không bị "bay tới mà đứng im không đánh". Server tự quyết định trúng hay không.
                            local char = lp.Character
                            local stun = char and char:FindFirstChild("Stun")
                            if stun and stun.Value ~= 0 then return end
                            local t2 = target
                            local part = t2 and (t2:FindFirstChild("Head") or t2:FindFirstChild("UpperTorso")
                                or t2:FindFirstChild("HumanoidRootPart"))
                            local me = GetHrp()
                            if part and me and (part.Position - me.Position).Magnitude <= 60 then
                                FireHits({ { t2, part } })
                            end
                        end)
                        local tool = EquipTip(V4.weapon)

                        if tool and (V4.useSkill or V4.onlyKen) then
                            local kenOk = not V4.onlyKen
                                or (targetPlayer and targetPlayer:GetAttribute("KenActive"))
                            if kenOk then
                                local key = SkillApi.FindReadyKey(tool)
                                if key then SkillApi.PressAsync(key, V4.weapon) end
                            end
                        end

                        -- 1.5s không bắn trúng ai → bỏ qua người này 3s, chọn lại
                        if tick() - lastHit > 1.5 then
                            if targetPlayer then skip[targetPlayer] = tick() + 3 end
                            target = nil
                        end
                    end)
                    if not okStep then
                        warn("[Kill Trial] " .. tostring(errStep))
                        task.wait(0.1)
                    end
                until not target or not target.Parent
                    or not Alive(target)
                    or not KillRunning()
            end)
            if not okOuter then warn("[Kill Trial] " .. tostring(errOuter)) end
        end
    end)
end

-- =====================================================
-- TAB: V4 — các section Race Draco, Race Cyborg, Race Ghoul (đứng sau Race V4 và Kill Trial).
-- Port từ Banana Cat (DevxBananaCat), page "Upgrade Race". Logic ở khối "RACE LOGIC" (PhongRace).
-- =====================================================
do
    local function Flag(key)
        return function(on)
            if PhongRace.Toggle then PhongRace.Toggle(key, on == true) end
        end
    end

    local DracoSection = V4Tab:CreateSection("Race Draco")
    PhongRace.dracoLabel = DracoSection:CreateLabel({ Name = "Acient One Draco Status" })
    PhongRace.trialToggle = DracoSection:CreateToggle({ Name = "Auto Trial Draco", Default = false, Callback = Flag("trialDraco") })
    DracoSection:CreateToggle({ Name = "Auto Buy Gear Draco", Default = false, Callback = Flag("buyGear") })
    DracoSection:CreateToggle({ Name = "Auto Finish Train Draco Quest", Default = false, Callback = Flag("trainDraco") })

    local CyborgSection = V4Tab:CreateSection("Race Cyborg")
    PhongRace.fullyToggle = CyborgSection:CreateToggle({
        Name = "Auto Get Fully Cyborg",
        Default = false,
        Callback = function(on)
            PhongRace.fully = on == true
            if on and not (PhongGU and PhongGU.on and PhongGU.on.getCyborg) then
                Window:Notify({ Title = "PhongdzHub", Content = "Turn on Auto Get Cyborg too.", Duration = 4 })
            end
        end,
    })
    CyborgSection:CreateToggle({
        Name = "Auto Get Cyborg Hop Collect Chest",
        Default = false,
        Callback = function(on) PhongRace.hopChest = on == true end,
    })
    PhongRace.cyborgToggle = CyborgSection:CreateToggle({ Name = "Auto Get Cyborg", Default = false, Callback = Flag("getCyborg") })

    local GhoulSection = V4Tab:CreateSection("Race Ghoul")
    GhoulSection:CreateToggle({
        Name = "Hop Server Get Ghoul",
        Default = false,
        Callback = function(on) PhongRace.hopGhoul = on == true end,
    })
    PhongRace.ghoulToggle = GhoulSection:CreateToggle({ Name = "Auto Get Ghoul", Default = false, Callback = Flag("getGhoul") })
end

-- =====================================================
-- TAB: SHOP — port từ Banana Cat (DevxBananaCat 2140-2540)
--   Misc Shop       Redeem Code, Teleport 3 Sea, Buy Dual Flintlock, Reroll Race, Reset Stats,
--                   Buy Race Cyborg, Buy Race Ghoul
--   Fighting Shop   11 công tắc: tự bay tới NPC dạy võ, tới gần < 8 studs thì mua
--   Abilities Shop  Skyjump, Buso Haki, Observation Haki, Soru
-- Nút bấm dùng CreateActionButton của thư viện UI (không có thì rơi về CreateButton).
-- Khác bản gốc:
--   * getgenv().BackupTween → ToTarget của hub.
--   * Vòng mua chạy mỗi 0.1s và chỉ gửi lệnh mua cách nhau 0.5s (gốc gửi mỗi frame).
--   * Mỗi công tắc chỉ có một vòng chạy; không sinh thêm vòng khi bật tắt nhanh.
--   * Bỏ phần dựng bảng trái ác quỷ/nguyên liệu (tablefruitausea3, NameMaterials) vì Shop không dùng.
--   * Mỗi lệnh gọi remote bọc pcall, báo lỗi bằng Notify.
-- =====================================================
do
    local ShopRemotes = ReplicatedStorage:WaitForChild("Remotes")

    local function ShopNotify(text)
        pcall(function()
            Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 3 })
        end)
    end

    -- Nút bấm: ưu tiên CreateActionButton, không có thì CreateButton
    local function AddButton(section, name, callback)
        local function run()
            local ok, err = pcall(callback)
            if not ok then ShopNotify(name .. ": error " .. tostring(err)) end
        end
        local made = false
        if type(section.CreateActionButton) == "function" then
            made = pcall(function()
                section:CreateActionButton({
                    Name         = name,
                    Callback     = run,
                    Height       = 30,
                    ButtonWidth  = 72,
                    ButtonHeight = 22,
                    TextSize     = 11,
                })
            end)
        end
        if not made then
            section:CreateButton({ Name = name, Callback = run })
        end
    end

    local function InvokeComm(...)
        return CommF:InvokeServer(...)
    end

    -- ---------- Misc Shop ----------
    local REDEEM_CODES = {
        "EASTEREXP", "BANEXPLOIT", "NOMOREHACKS", "WildDares", "BossBuild", "GetPranked",
        "EARN_FRUITS", "Sub2UncleKizaru", "FIGHT4FRUIT", "kittgaming", "TRIPLEABUSE",
        "Sub2CaptainMaui", "Sub2Fer999", "Enyu_is_Pro", "Magicbus", "JCWK", "Starcodeheo",
        "Bluxxy", "SUB2GAMERROBOT_EXP1", "Sub2NoobMaster123", "Sub2Daigrock", "Axiore",
        "TantaiGaming", "StrawHatMaine", "Sub2OfficialNoobie", "TheGreatAce", "SEATROLLIN",
        "24NOADMIN", "ADMIN_TROLL", "NEWTROLL", "SECRET_ADMIN", "staffbattle", "NOEXPLOIT",
        "NOOB2ADMIN", "CODESLIDE", "fruitconcepts",
    }

    local MiscSection = ShopTab:CreateSection("Misc Shop")

    AddButton(MiscSection, "Redeem Code", function()
        local redeem = ShopRemotes:WaitForChild("Redeem", 5)
        if not redeem then ShopNotify("Redeem remote not found.") return end
        task.spawn(function()
            for _, code in ipairs(REDEEM_CODES) do
                pcall(function() redeem:InvokeServer(code) end)
            end
            ShopNotify("Tried " .. #REDEEM_CODES .. " codes.")
        end)
    end)

    AddButton(MiscSection, "Teleport Old World", function() InvokeComm("TravelMain") end)
    AddButton(MiscSection, "Teleport New World", function() InvokeComm("TravelDressrosa") end)
    AddButton(MiscSection, "Teleport Thid Sea", function() InvokeComm("TravelZou") end)
    AddButton(MiscSection, "Buy Dual Flintlock", function() InvokeComm("BuyItem", "Dual Flintlock") end)
    AddButton(MiscSection, "Reroll Race", function() InvokeComm("BlackbeardReward", "Reroll", "2") end)
    AddButton(MiscSection, "Reset Stats", function()
        InvokeComm("BlackbeardReward", "Refund", "1")
        InvokeComm("BlackbeardReward", "Refund", "2")
    end)
    AddButton(MiscSection, "Buy Race Cyborg", function() InvokeComm("CyborgTrainer", "Buy") end)
    AddButton(MiscSection, "Buy Race Ghoul", function()
        InvokeComm("Ectoplasm", "BuyCheck", 4)
        InvokeComm("Ectoplasm", "Change", 4)
    end)

    -- ---------- Fighting Shop ----------
    local FightingSection = ShopTab:CreateSection("Fighting Shop")
    local NPCManager = nil
    pcall(function() NPCManager = require(ReplicatedStorage.NPCManager) end)

    -- DetectNpc (gốc 2262): NPC gần nhất đã load trong workspace.NPCs / ReplicatedStorage.NPCs,
    -- không có thì lấy qua NPCManager
    local function DetectNpc(name)
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        local best, bestDist = nil, math.huge
        for _, folder in pairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
            if folder then
                for _, npc in ipairs(folder:GetChildren()) do
                    local nHrp = npc:FindFirstChild("HumanoidRootPart")
                    if nHrp and npc.Name == name and npc:GetAttribute("NPCLoaded") and npc:GetAttribute("NPCReady") then
                        local d = (hrp.Position - nHrp.Position).Magnitude
                        if d < bestDist then best, bestDist = npc, d end
                    end
                end
            end
        end
        if best then return best end
        if NPCManager then
            local ok, inst = pcall(function()
                return NPCManager.getNPCsByName(name)[1]._modelState._instance
            end)
            if ok then return inst end
        end
        return nil
    end

    local FIGHTING = {
        { "Black Leg",        "Dark Step Teacher",     { { "BuyBlackLeg" } } },
        { "Fishman Karate",   "Water Kung-fu Teacher", { { "BuyFishmanKarate" } } },
        { "Electro",          "Mad Scientist",         { { "BuyElectro" } } },
        { "Dragon Breath",    "Sabi",                  { { "BlackbeardReward", "DragonClaw", "1" },
                                                         { "BlackbeardReward", "DragonClaw", "2" } } },
        { "SuperHuman",       "Martial Arts Master",   { { "BuySuperhuman" } } },
        { "Death Step",       "Phoeyu, the Reformed",  { { "BuyDeathStep" } } },
        { "Sharkman Karate",  "Sharkman Teacher",      { { "BuySharkmanKarate" } } },
        { "Electric Claw",    "Previous Hero",         { { "BuyElectricClaw" } } },
        { "Dragon Talon",     "Uzoth",                 { { "BuyDragonTalon" } } },
        { "God Human",        "Ancient Monk",          { { "BuyGodhuman" } } },
        { "Sanguine Art",     "Shafi",                 { { "BuySanguineArt" } } },
    }

    local fightingOn      = {}
    local fightingRunning = {}

    for _, entry in ipairs(FIGHTING) do
        local title, npcName, calls = entry[1], entry[2], entry[3]
        FightingSection:CreateToggle({
            Name     = title,
            Default  = false,
            Callback = function(enabled)
                fightingOn[title] = enabled == true
                if not fightingOn[title] then
                    pcall(CancelFlight)
                    return
                end
                if fightingRunning[title] then return end
                fightingRunning[title] = true
                task.spawn(function()
                    local lastBuy = 0
                    while fightingOn[title] and not Window.Destroyed do
                        task.wait(0.1)
                        pcall(function()
                            local npc = DetectNpc(npcName)
                            local nHrp = npc and npc:FindFirstChild("HumanoidRootPart")
                            if not nHrp then return end
                            if lp:DistanceFromCharacter(nHrp.Position) < 8 then
                                if tick() - lastBuy >= 0.5 then
                                    lastBuy = tick()
                                    for _, args in ipairs(calls) do
                                        InvokeComm(unpack(args))
                                    end
                                end
                            end
                            BnnToTarget(nHrp.CFrame * CFrame.new(0, 4, 4))
                        end)
                    end
                    fightingRunning[title] = nil
                end)
            end,
        })
    end

    -- ---------- Abilities Shop ----------
    local AbilitiesSection = ShopTab:CreateSection("Abilities Shop")
    AddButton(AbilitiesSection, "Skyjump [ $10,000 Beli ]",           function() InvokeComm("BuyHaki", "Geppo") end)
    AddButton(AbilitiesSection, "Buso Haki [ $25,000 Beli ]",         function() InvokeComm("BuyHaki", "Buso") end)
    AddButton(AbilitiesSection, "Observation haki [ $750,000 Beli ]", function() InvokeComm("KenTalk", "Buy") end)
    AddButton(AbilitiesSection, "Soru [ $100,000 Beli ]",             function() InvokeComm("BuyHaki", "Soru") end)
end

-- =====================================================
-- TAB: LOCAL PLAYER — port từ Banana Cat (DevxBananaCat 4063-4735, tab "LocalPlayer")
--   Stop Tween, Fix UI Button Game, Show Item, Open Devil Fruit Shop (+ Mirage), Open Title, Open Color,
--   Select Stats + Auto Stats, Change Team, Noclip,
--   Select Npc + Teleport To Npc, Select Island + Teleport To Island, Teleport Mirage, Teleport Prehistoric Island
-- Bỏ qua:
--   * Load config in Web / Push Data To Web: gọi dịch vụ cfg.banana-hub.xyz bằng Key của Banana, hub này không có.
--   * Auto Translate: trong file banana chỉ lưu cờ SaveSettings, không có đoạn nào đọc cờ đó nên không có gì để port.
--   * Select Team: chỉ lưu vào Settings, dùng cho tự chọn team lúc vào game của banana; hub chưa có chỗ dùng.
-- Khác bản gốc:
--   * Bay bằng BnnToTarget của hub (bản gốc dùng toTarget có cổng/portal; hub bỏ phần đó nên đảo xa sẽ bay lâu).
--   * Show Item: quét kho đồ ít nhất một lần dù kho ngắn (gốc dùng "while CanvasPosition < max" nên kho ngắn quét 0 lần).
--   * Select Npc: danh sách bỏ trùng tên, tìm lại NPC lúc chạy thay vì giữ model lúc load (model có thể bị stream mất).
--   * Noclip: có vòng Stepped riêng, tắt thì trả CanCollide; không đụng getgenv().noclip của khối bay.
--   * Chưa lưu cài đặt vào file.
-- =====================================================
do
    local Workspace = workspace
    local CoreGui   = game:GetService("CoreGui")
    local LPRemotes = ReplicatedStorage:WaitForChild("Remotes")

    local function LPNotify(text)
        pcall(function()
            Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 3 })
        end)
    end

    local function AddButton(section, name, callback)
        local function run()
            local ok, err = pcall(callback)
            if not ok then LPNotify(name .. ": error " .. tostring(err)) end
        end
        local made = false
        if type(section.CreateActionButton) == "function" then
            made = pcall(function()
                section:CreateActionButton({
                    Name         = name,
                    Callback     = run,
                    Height       = 36,
                    ButtonWidth  = 88,
                    ButtonHeight = 26,
                    TextSize     = 11,
                })
            end)
        end
        if not made then
            section:CreateButton({ Name = name, Callback = run })
        end
    end

    local function GetHrp()
        local char = lp.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    -- ---------- Sea (CheckPlaceId của banana: 1 = Sea 3, 2 = Sea 2, 3 = Sea 1) ----------
    local function SeaIndex()
        local id = game.PlaceId
        if id == 2753915549 or id == 85211729168715 then return 1 end
        if id == 4442272183 or id == 79091703265657 then return 2 end
        if id == 7449423635 or id == 100117331123089 then return 3 end
        return nil
    end

    -- ---------- Section ----------
    local PlayerSection = LocalPlayerTab:CreateSection("Local Player")

    AddButton(PlayerSection, "Stop Tween", function()
        getgenv().noclip = false
        CancelFlight()
    end)

    AddButton(PlayerSection, "Fix UI Button Game", function()
        require(ReplicatedStorage.Modules.LastInput).IsMobile = function() return true end
        task.wait(0.5)
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.Health = 0 end
    end)

    -- ---------- Show Item (4275-4486) ----------
    local function HideMainHud(hidden)
        local main = lp.PlayerGui:FindFirstChild("Main")
        if not main then return end
        for _, name in ipairs({ "MenuButton", "HP", "Energy", "Compass" }) do
            pcall(function() main[name].Visible = not hidden end)
        end
        for _, child in ipairs(main:GetChildren()) do
            if child:IsA("ImageButton") then child.Visible = not hidden end
        end
    end

    local function CommaFormat(n)
        return tostring(n):reverse():gsub("%d%d%d", "%1,"):reverse():gsub("^,", "")
    end

    local function ShowItem()
        local expChat = CoreGui:FindFirstChild("ExperienceChat")
        local bubble  = expChat and expChat:FindFirstChild("bubbleChat")
        if not bubble then LPNotify("ExperienceChat.bubbleChat not found.") return end

        -- Đang hiện → bấm lần nữa để tắt
        if bubble:FindFirstChild("Right") then
            HideMainHud(false)
            for _, child in ipairs(bubble:GetChildren()) do
                if child.Name == "Left" or child.Name == "Right" or child.Name == "Fragments" then
                    child:Destroy()
                end
            end
            return
        end

        local inventory = require(ReplicatedStorage:WaitForChild("Controllers"):WaitForChild("UI"):WaitForChild("Inventory"))
        if not inventory.IsOpen then
            inventory:Open()
            task.wait(2)
        end

        local container = lp.PlayerGui:WaitForChild("Inventory").Frame.Main.PageContent.Inner.TileGrid.Inner.Container
        local seen, tiles = {}, {}
        container.CanvasPosition = Vector2.zero
        local maxY = math.max(0, container.CanvasSize.Y.Offset - container.AbsoluteWindowSize.Y)
        local y = 0
        repeat
            container.CanvasPosition = Vector2.new(0, y)
            task.wait(0.1)
            for _, tile in ipairs(container:GetChildren()) do
                local details = tile:FindFirstChild("Details")
                local line1   = details and details:FindFirstChild("Line-1")
                if line1 then
                    local line2 = details:FindFirstChild("Line-2")
                    local key   = line1.ContentText .. (line2 and line2.ContentText or "")
                    if not seen[key] then
                        seen[key] = true
                        table.insert(tiles, tile:Clone())
                    end
                end
            end
            y += 40
        until y > maxY + 40

        for _, name in ipairs({ "Left", "Right" }) do
            local old = bubble:FindFirstChild(name)
            if old then old:Destroy() end
        end

        local function column(name, position)
            local frame = Instance.new("Frame")
            frame.Name = name
            frame.BackgroundTransparency = 1
            frame.Position = position
            frame.Size = UDim2.new(0.5, 0, 1, 0)
            frame.Parent = bubble
            local list = Instance.new("UIListLayout", frame)
            list.FillDirection = Enum.FillDirection.Vertical
            list.HorizontalAlignment = Enum.HorizontalAlignment.Center
            list.SortOrder = Enum.SortOrder.LayoutOrder
            list.Padding = UDim.new(0, 10)
            return frame
        end
        local function grid(parent, order)
            local holder = Instance.new("Frame")
            holder.BackgroundTransparency = 1
            holder.Size = UDim2.new(1, 0, 0, 0)
            holder.AutomaticSize = Enum.AutomaticSize.Y
            holder.LayoutOrder = order
            holder.Parent = parent
            local layout = Instance.new("UIGridLayout", holder)
            layout.CellPadding = UDim2.new(0, 8, 0, 8)
            layout.CellSize = UDim2.new(0, 70, 0, 70)
            layout.FillDirectionMaxCells = 8
            layout.FillDirection = Enum.FillDirection.Horizontal
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            return holder
        end

        local left  = column("Left",  UDim2.new(0, 0, 0, 0))
        local right = column("Right", UDim2.new(0.5, 0, 0, 0))
        local leftGrid, rightGrid = grid(left, 1), grid(right, 1)

        -- Trái ác quỷ chỉ giữ hai icon này (gốc: ImageRectOffset 218,225 và 436,225); vật phẩm khác sang trái
        local keepFruit = { Vector2.new(218, 225), Vector2.new(436, 225) }
        for _, tile in ipairs(tiles) do
            local category = tile.Details.Category.ContentText
            if category == "Blox Fruit" and table.find(keepFruit, tile.ImageRectOffset) then
                tile.Parent = rightGrid
            elseif category ~= "Blox Fruit" then
                tile.Parent = leftGrid
            end
        end

        -- Võ đã mua: hỏi Buy<Tên> với tham số true, trả 1 là đã sở hữu
        local styleGrid = grid(right, 100)
        local styles = {
            Superhuman     = Vector2.new(3, 2),
            DeathStep      = Vector2.new(4, 3),
            ElectricClaw   = Vector2.new(2, 0),
            SharkmanKarate = Vector2.new(0, 0),
            DragonTalon    = Vector2.new(1, 5),
            Godhuman       = "rbxassetid://10338473987",
        }
        local icons, owned = {}, {}
        for styleName, art in pairs(styles) do
            local ok, res = pcall(function() return LPRemotes.CommF_:InvokeServer("Buy" .. styleName, true) end)
            if ok and res == 1 then
                local icon = Instance.new("ImageLabel", styleGrid)
                icon.BackgroundTransparency = 1
                if type(art) == "string" then
                    icon.Image = art
                else
                    icon.Image = "rbxassetid://9945562382"
                    icon.ImageRectSize = Vector2.new(100, 100)
                    icon.ImageRectOffset = art * 100
                end
                icons[styleName] = icon
                table.insert(owned, styleName)
            end
        end

        local function backpackTool(styleName)
            for _, tool in ipairs(lp.Backpack:GetChildren()) do
                if tool.Name:gsub(" ", "") == styleName then return tool end
            end
        end

        -- Gắn level võ lên icon: gọi Buy<Tên> để lấy tool vào Backpack rồi đọc Level
        task.spawn(function()
            local pending = #owned
            local done = 0
            while done < pending and bubble:FindFirstChild("Right") do
                for styleName, icon in pairs(icons) do
                    if not icon:FindFirstChild("Ditme") then
                        pcall(function() LPRemotes.CommF_:InvokeServer("Buy" .. styleName) end)
                        task.wait(0.1)
                        local tool = backpackTool(styleName)
                        if tool then
                            local level = tool:WaitForChild("Level", 5)
                            if level then
                                local label = Instance.new("TextLabel")
                                label.Name = "Ditme"
                                label.BackgroundTransparency = 1
                                label.Size = UDim2.new(0.5, 0, 0.5, 0)
                                label.Position = UDim2.new(0.5, 0, 0.5, 0)
                                label.Font = Enum.Font.GothamBold
                                label.TextColor3 = Color3.fromRGB(255, 255, 255)
                                label.TextSize = 10
                                label.TextXAlignment = Enum.TextXAlignment.Right
                                label.TextYAlignment = Enum.TextYAlignment.Bottom
                                label.ZIndex = 5
                                label.Text = level.Value
                                label.Parent = icon
                                done += 1
                            end
                        end
                    end
                end
                task.wait()
            end
        end)

        task.wait(2)
        local main = lp.PlayerGui.Main
        main.AwakeningToggler.Visible = true
        local awaken = main.AwakeningToggler:Clone()
        awaken.LayoutOrder = 101
        main.AwakeningToggler.Visible = false
        awaken.Parent = right
        awaken.Size = UDim2.new(1, 0, 0.3, 0)

        local fragments = main.Fragments:Clone()
        fragments.Parent = bubble
        fragments.Position = UDim2.new(0, 6, 0.85799, 0)
        fragments.Text = "\198\146" .. CommaFormat(lp.Data.Fragments.Value)

        task.wait(2)
        HideMainHud(true)
        pcall(function() inventory:Close() end)
    end
    AddButton(PlayerSection, "Show Item", ShowItem)

    -- ---------- Mở giao diện game ----------
    AddButton(PlayerSection, "Open Devil Fruit Shop", function()
        local shop = require(ReplicatedStorage.Controllers.UI.FruitShop)
        shop.init()
        shop:Open()
    end)
    AddButton(PlayerSection, "Open Devil Fruit Shop Mirage", function()
        local shop = require(ReplicatedStorage.Controllers.UI.FruitShop)
        shop.init()
        shop:Open("AdvancedFruitDealer")
    end)
    AddButton(PlayerSection, "Open Title", function()
        lp.PlayerGui.Main.Titles.Visible = true
    end)
    AddButton(PlayerSection, "Open Color", function()
        lp.PlayerGui.Main.Colors.Visible = true
    end)

    -- ---------- Auto Stats (4503-4539) ----------
    local STAT_OPTIONS = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }
    local selectedStats, autoStats, statsRunning = {}, false, false

    -- Thư viện bản đang chạy có thể chưa có CreateMultiSelectionBox (bản 1.19 mới có) → rơi về 5 công tắc
    if type(PlayerSection.CreateMultiSelectionBox) == "function" then
        PlayerSection:CreateMultiSelectionBox({
            Name     = "Select Stats",
            Options  = STAT_OPTIONS,
            Height   = 140,
            Callback = function(list)
                selectedStats = list
            end,
        })
    else
        local picked = {}
        for _, stat in ipairs(STAT_OPTIONS) do
            PlayerSection:CreateToggle({
                Name     = "Stat: " .. stat,
                Default  = false,
                Callback = function(enabled)
                    picked[stat] = enabled == true or nil
                    local list = {}
                    for _, name in ipairs(STAT_OPTIONS) do
                        if picked[name] then table.insert(list, name) end
                    end
                    selectedStats = list
                end,
            })
        end
    end

    PlayerSection:CreateToggle({
        Name     = "Auto Stats",
        Default  = false,
        Callback = function(enabled)
            autoStats = enabled == true
            if not autoStats or statsRunning then return end
            statsRunning = true
            task.spawn(function()
                while autoStats and not Window.Destroyed do
                    task.wait(0.3)
                    pcall(function()
                        for _, stat in ipairs(selectedStats) do
                            if not autoStats then break end
                            if lp.Data.Points.Value > 0 and lp.Data.Stats[stat].Level.Value < 2800 then
                                LPRemotes.CommF_:InvokeServer("AddPoint", stat, 9999)
                                task.wait(3)
                            end
                        end
                    end)
                end
                statsRunning = false
            end)
        end,
    })

    PlayerSection:CreateSelectionBox({
        Name        = "Change Team",
        Options     = { "Pirates", "Marines" },
        Placeholder = "Select Team",
        Height      = 70,
        Callback    = function(option)
            if option then
                pcall(function() LPRemotes.CommF_:InvokeServer("SetTeam", option) end)
            end
        end,
    })

    -- ---------- Noclip (4560-4562) ----------
    local userNoclip = false
    RunService.Stepped:Connect(function()
        if not userNoclip then return end
        local char = lp.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end)
    PlayerSection:CreateToggle({
        Name     = "Noclip",
        Default  = false,
        Callback = function(enabled)
            userNoclip = enabled == true
            if not userNoclip and not getgenv().noclip then
                local char = lp.Character
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = true end
                    end
                end
            end
        end,
    })


    -- ---------- Teleport (4704-4727 + vòng 2549-2590 của khối toTarget) ----------
    local function LoadedNpc(name)
        local hrp = GetHrp()
        local best, bestDist = nil, math.huge
        for _, folder in pairs({ Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
            if folder then
                for _, npc in ipairs(folder:GetChildren()) do
                    local nHrp = npc:FindFirstChild("HumanoidRootPart")
                    if npc.Name == name and nHrp then
                        local d = hrp and (hrp.Position - nHrp.Position).Magnitude or 0
                        if d < bestDist then best, bestDist = npc, d end
                    end
                end
            end
        end
        return best
    end

    -- Bọc pcall: lỗi khi quét NPC không được làm mất cả phần Teleport phía sau
    local npcNames, npcSeen = {}, {}
    local okScan, errScan = pcall(function()
        for _, folder in pairs({ Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
            for _, npc in ipairs(folder:GetChildren()) do
                if not npcSeen[npc.Name] and not string.find(npc.Name, "Boat") and not string.find(npc.Name, "Set Home") then
                    npcSeen[npc.Name] = true
                    table.insert(npcNames, npc.Name)
                end
            end
        end
    end)
    if not okScan then warn("[Local Player] NPC scan error: " .. tostring(errScan)) end
    table.sort(npcNames)

    -- Danh sách đảo theo sea; dòng nào đọc từ _WorldOrigin.Locations thì tính lúc chạy
    local function LocationCF(name)
        local origin = Workspace:FindFirstChild("_WorldOrigin")
        local locs = origin and origin:FindFirstChild("Locations")
        local part = locs and locs:FindFirstChild(name)
        return part and part.CFrame
    end

    local ISLANDS = {
        [1] = {
            ["Start Island"] = CFrame.new(1071.2832, 16.3085976, 1426.86792),
            ["Marine Start"] = CFrame.new(-2573.3374, 6.88881969, 2046.99817),
            ["Middle Town"] = CFrame.new(-655.824158, 7.88708115, 1436.67908),
            Jungle = CFrame.new(-1249.77222, 11.8870859, 341.356476),
            ["Pirate Village"] = CFrame.new(-1122.34998, 4.78708982, 3855.91992),
            Desert = CFrame.new(1094.14587, 6.47350502, 4192.88721),
            ["Frozen Village"] = CFrame.new(1198.00928, 27.0074959, -1211.73376),
            MarineFord = CFrame.new(-4505.375, 20.687294, 4260.55908),
            Colosseum = CFrame.new(-1428.35474, 7.38933945, -3014.37305),
            ["Sky 1st Floor"] = CFrame.new(-4970.21875, 717.707275, -2622.35449),
            ["Sky 2st Floor"] = CFrame.new(-4813.0249, 903.708557, -1912.69055),
            ["Sky 3st Floor"] = CFrame.new(-7952.31006, 5545.52832, -320.704956),
            Prison = CFrame.new(4854.16455, 5.68742752, 740.194641),
            ["Magma Village"] = CFrame.new(-5231.75879, 8.61593437, 8467.87695),
            ["UndeyWater City"] = CFrame.new(61163.8516, 11.7796879, 1819.78418),
            ["Fountain City"] = CFrame.new(5132.7124, 4.53632832, 4037.8562),
            ["House Cyborg's"] = CFrame.new(6262.72559, 71.3003616, 3998.23047),
            ["Shank's Room"] = CFrame.new(-1442.16553, 29.8788261, -28.3547478),
            ["Mob Island"] = CFrame.new(-2850.20068, 7.39224768, 5354.99268),
        },
        [2] = {
            ["First Spot"] = CFrame.new(82.9490662, 18.0710983, 2834.98779),
            ["Kingdom of Rose"] = function() return LocationCF("Kingdom of Rose") end,
            ["Dark Ares"] = function() return LocationCF("Dark Arena") end,
            ["Flamingo Mansion"] = CFrame.new(-390.096313, 331.886475, 673.464966),
            ["Flamingo Room"] = CFrame.new(2302.19019, 15.1778421, 663.811035),
            ["Green bit"] = CFrame.new(-2372.14697, 72.9919434, -3166.51416),
            Cafe = CFrame.new(-385.250916, 73.0458984, 297.388397),
            Factroy = CFrame.new(430.42569, 210.019623, -432.504791),
            Colosseum = CFrame.new(-1836.58191, 44.5890656, 1360.30652),
            ["Ghost Island"] = CFrame.new(-5571.84424, 195.182297, -795.432922),
            ["Ghost Island 2nd"] = CFrame.new(-5931.77979, 5.19706631, -1189.6908),
            ["Snow Mountain"] = CFrame.new(1384.68298, 453.569031, -4990.09766),
            ["Hot and Cold"] = CFrame.new(-6026.96484, 14.7461271, -5071.96338),
            ["Magma Side"] = CFrame.new(-5478.39209, 15.9775667, -5246.9126),
            ["Cursed Ship"] = CFrame.new(902.059143, 124.752518, 33071.8125),
            ["Frosted Island"] = CFrame.new(5400.40381, 28.21698, -6236.99219),
            ["Forgotten Island"] = CFrame.new(-3043.31543, 238.881271, -10191.5791),
            ["Usoapp Island"] = CFrame.new(4748.78857, 8.35370827, 2849.57959),
            ["Raids Low"] = CFrame.new(-5554.95313, 329.075623, -5930.31396),
            Minisky = CFrame.new(-260.358917, 49325.7031, -35259.3008),
        },
        [3] = {
            ["Port Town"] = CFrame.new(-287, 30, 5388),
            ["Hydar Island"] = CFrame.new(3399.32227, 72.4142914, 1572.99963,
                -0.809679806, -4.48284467E-8, 0.586871922,
                2.42332163E-8, 1, 1.09818842E-7,
                -0.586871922, 1.0313989E-7, -0.809679806),
            ["Room Enma/Yama & Secret Temple"] = CFrame.new(5247, 7, 1097),
            ["House Hydar Island"] = CFrame.new(5245, 602, 251),
            ["Great Tree"] = CFrame.new(2443, 36, -6573),
            ["Castle on the sea"] = CFrame.new(-5500, 314, -2855),
            Mansion = CFrame.new(-12548, 337, -7481),
            ["Floating Turtle"] = CFrame.new(-10016, 332, -8326),
            ["Haunted Castle"] = CFrame.new(-9509.34961, 142.130661, 5535.16309),
            ["Peanut Island"] = CFrame.new(-2131, 38, -10106),
            ["Ice Cream Island"] = CFrame.new(-950, 59, -10907),
            CakeLoaf = CFrame.new(-1762, 38, -11878),
            Tiki = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375),
        },
    }
    local islandTable = ISLANDS[SeaIndex() or 0] or {}
    local islandNames = {}
    for name in pairs(islandTable) do table.insert(islandNames, name) end
    table.sort(islandNames)

    local selectedNpc, selectedIsland = nil, nil
    local tp = { npc = false, island = false, mirage = false, prehistoric = false }

    local function StopTeleportIfIdle()
        if not (tp.npc or tp.island or tp.mirage or tp.prehistoric) then
            pcall(CancelFlight)
        end
    end

    local TeleportSection = LocalPlayerTab:CreateSection("Teleport")

    TeleportSection:CreateSelectionBox({
        Name        = "Select Npc",
        Options     = npcNames,
        Placeholder = "Select Npc",
        Height      = 140,
        Callback    = function(option) selectedNpc = option end,
    })
    TeleportSection:CreateToggle({
        Name = "Teleport To Npc", Default = false,
        Callback = function(enabled) tp.npc = enabled == true StopTeleportIfIdle() end,
    })

    TeleportSection:CreateSelectionBox({
        Name        = "Select Island",
        Options     = islandNames,
        Placeholder = SeaIndex() and "Select Island" or "Sea not recognized",
        Height      = 140,
        Callback    = function(option) selectedIsland = option end,
    })
    TeleportSection:CreateToggle({
        Name = "Teleport To Island", Default = false,
        Callback = function(enabled) tp.island = enabled == true StopTeleportIfIdle() end,
    })
    TeleportSection:CreateToggle({
        Name = "Teleport Mirage", Default = false,
        Callback = function(enabled) tp.mirage = enabled == true StopTeleportIfIdle() end,
    })
    TeleportSection:CreateToggle({
        Name = "Teleport Prehistoric Island", Default = false,
        Callback = function(enabled) tp.prehistoric = enabled == true StopTeleportIfIdle() end,
    })

    -- Vòng teleport 0.25s (banana 5757-5790); dòng nào return thì các toggle sau không chạy trong vòng đó
    task.spawn(function()
        while not Window.Destroyed do
            task.wait(0.25)
            pcall(function()
                if tp.island and selectedIsland then
                    local entry = islandTable[selectedIsland]
                    local cf = type(entry) == "function" and entry() or entry
                    if typeof(cf) == "CFrame" then BnnToTarget(cf) end
                end
                if tp.npc and selectedNpc then
                    local npc = LoadedNpc(selectedNpc)
                    if npc then BnnToTarget(npc.HumanoidRootPart.CFrame) end
                end
                if tp.mirage and Workspace.Map:FindFirstChild("MysticIsland") then
                    local npc = LoadedNpc("Advanced Fruit Dealer")
                    if npc then BnnToTarget(npc.HumanoidRootPart.CFrame) return end
                end
                if tp.prehistoric and Workspace.Map:FindFirstChild("PrehistoricIsland") then
                    local npc = LoadedNpc("Fossil Expert")
                    if npc then BnnToTarget(npc.HumanoidRootPart.CFrame) return end
                end
            end)
        end
    end)
end
-- =====================================================
-- TAB: SEA EVENT — port từ Banana Cat (DevxBananaCat), theo ảnh: section "Setting" + section "Farming"
--   Setting    11855-12080  Select Zone / Sea Events / Boat / Weapons Use Skill, các công tắc vũ khí và né skill
--   Boat tween 12108-12244  manageTween (tween thuyền theo Heartbeat, tự hạ tốc khi bị server kéo lại)
--   Thuyền     12273-12412  BuyBoatAndTeleBoat (mua thuyền ở Tiki, lái tới Zone, tự sửa tàu)
--   Sự kiện    12436-12720  DetectSeaEvents, AutoUseSkillSeabeast, AutoSeabeast
--   Farming    12721-12882  Select Friend, Refresh Player, Auto Sea Event (With Friend), Auto Repair, Auto Find Mirage
--   Phụ        9554-9625 (checkboat, TeleportSeaEvents, DecectPartRoughSea), 6172-6264 (SpamGun*), 6310-6330
-- Bỏ qua (banana có, ảnh không có):
--   * Kitsune Event, Leviathan Event ở các section sau của tab banana.
--   * SpinBoat (hàm không được gọi ở đâu), UsedualFlock, StackFarmOther, Webhook Find Mirage, Hop server.
-- Khác bản gốc:
--   * Bay bằng BnnToTarget; dodge (ReadyToDodge) cộng 200 studs Y ngay trong hàm bay của tab này.
--   * Bấm skill dùng SkillApi của hub (tab Hold and Select Skill) thay cho CheckCDSkillTransformation + holdskill.
--   * Dragonstorm cần getupvalues/debug.getupvalue/debug.setupvalue; thiếu thì báo và bỏ qua phát bắn.
--   * Refresh Player dựng lại hộp Select Friend (thư viện chưa có SetOptions).
--   * Mô tả dưới công tắc hiển thị bằng nhãn nhỏ (thư viện CreateToggle chưa có Desc).
--   * Chưa lưu cài đặt vào file.
-- =====================================================
do
    local Workspace = workspace
    local CoreGui   = game:GetService("CoreGui")
    local RS        = ReplicatedStorage

    -- ---------- Trạng thái (Settings[...] của banana) ----------
    local SE = {
        zone = "Zone 1", events = {}, boat = nil, weapons = {},
        dragonstorm = false, skullGuitar = false, autoChangeSG = false, autoChangeBoat = false,
        fruitM1 = false, resetBuyBoat = false, dodgeShark = false, dodgeBeast = false,
        roughSea = false, tweenUntil = false, backOver10km = false,
        friend = nil, withFriend = false, repair = false, auto = false, findMirage = false,
        flyBoat = false, changeSpeed = false, boatSpeed = 200, tweenSpeed = 350, flySpeed = 3,
        -- giá trị cố định áp mỗi khi bật Auto Sea Event (mặc định của cả Banana lẫn Vxeze). Muốn đổi thì sửa ở đây.
        preset = { boatSpeed = 200, tweenSpeed = 350, flySpeed = 3 },
    }

    local ZONES = {
        ["Zone 1"] = CFrame.new(-21767.4765625, 0, 5815.41259765625),
        ["Zone 2"] = CFrame.new(-26017.931640625, 0, 5657.8837890625),
        ["Zone 3"] = CFrame.new(-29545.703125, 0, 6377.98974609375),
        ["Zone 4"] = CFrame.new(-33609.7578125, 0, 7422.890625),
        ["Zone 5"] = CFrame.new(-38480.42578125, 0, 10350.943359375),
        ["Zone 6"] = CFrame.new(-32975.9921875, 0, 25963.7109375),
    }
    local BRIGADE_NAMES = { "PirateBrigade", "PirateGrandBrigade" }
    local SHARK_NAMES   = { "Fish Crew Member", "Shark" }
    local SEA3_IDS      = { 7449423635, 100117331123089 }
    local TIKI_SPOT     = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
    local SEA1_SPOT     = CFrame.new(-13.488054275512695, 10.311711311340332, 2927.692)
    local DODGE_ANIMS   = { "rbxassetid://8708221792", "rbxassetid://8708222556" }

    local function InSea3() return table.find(SEA3_IDS, game.PlaceId) ~= nil end

    local function SeaNotify(text)
        pcall(function() Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 4 }) end)
    end

    local warnedAt = {}
    local function WarnOnce(key, text)
        if warnedAt[key] and tick() - warnedAt[key] < 15 then return end
        warnedAt[key] = tick()
        SeaNotify(text)
    end

    -- ---------- Hàm dùng chung ----------
    local function GetChar() return lp.Character end
    local function GetHrp()
        local c = lp.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end
    local function GetHum()
        local c = lp.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end
    local function IsSitting()
        local h = GetHum()
        return h ~= nil and h.Sit
    end
    local function Dist(pos)
        local hrp = GetHrp()
        if not hrp or not pos then return math.huge end
        return (hrp.Position - pos).Magnitude
    end

    local function MobAlive(m)
        if not m or not m.Parent or not m:FindFirstChild("HumanoidRootPart") then return false end
        local h = m:FindFirstChildWhichIsA("Humanoid")
        return h ~= nil and h.Health > 0
    end

    -- DetectMob (6310): mob sống gần nhất theo tên hoặc danh sách tên
    local function DetectMob(names)
        local hrp = GetHrp()
        local enemies = Workspace:FindFirstChild("Enemies")
        if not hrp or not enemies then return nil end
        local best, bestDist = nil, math.huge
        for _, m in ipairs(enemies:GetChildren()) do
            local match = (type(names) == "table" and table.find(names, m.Name)) or m.Name == names
            if match and MobAlive(m) then
                local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
                if d < bestDist then best, bestDist = m, d end
            end
        end
        return best
    end

    -- CheckNameBoss (6324): boss nằm trong ReplicatedStorage
    local function CheckNameBoss(name)
        for _, o in ipairs(RS:GetChildren()) do
            if o.Name == name and MobAlive(o) then return o end
        end
        return nil
    end

    local function EquipTool(tool)
        local hum = GetHum()
        if tool and hum and tool.Parent ~= lp.Character then
            pcall(function() hum:EquipTool(tool) end)
        end
    end

    -- ---------- Bay (BnnToTarget + dodge) ----------
    -- n = số đợt né Terrorshark đang chạy (ReadyToDodge của banana); beastY = PosDodgeskill
    local dodge = { n = 0, beastY = 0 }
    local function Fly(cf)
        if typeof(cf) ~= "CFrame" then return end
        if dodge.n > 0 then cf = cf * CFrame.new(0, 200, 0) end
        -- đang né thì teleport thẳng (banana cũng dịch chuyển tức thì khi né), bay tween quá chậm nên vẫn dính skill
        BnnToTarget(cf, nil, dodge.n > 0 or dodge.beastY > 0)
    end

    -- ---------- Thuyền ----------
    -- checkboat (9554)
    local function CheckBoat()
        local owner = (SE.withFriend and SE.auto) and SE.friend or lp.Name
        local boats = Workspace:FindFirstChild("Boats")
        if not boats then return nil end
        for _, b in ipairs(boats:GetChildren()) do
            if b:IsA("Model") and b:FindFirstChild("Owner") and tostring(b.Owner.Value) == owner then
                local hp = b:FindFirstChild("Humanoid")
                if hp and hp.Value > 0 then return b end
            end
        end
        return nil
    end

    local function SetBoatNoclip(model, off)
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") then
                if off and p.CanCollide then p.CanCollide = false
                elseif not off and not p.CanCollide then p.CanCollide = true end
            end
        end
    end

    -- manageTween (12108-12229)
    local env = getgenv()
    -- Governor tốc độ thuyền. Bản cũ khởi động cap = 100 và chỉ tăng 8% mỗi >=1s, ceiling chỉ giảm không bao giờ hồi
    -- (lại còn giữ trong getgenv qua các lần load) nên thuyền bị kẹt ở tốc độ rất thấp. Bản mới:
    --   * bắt đầu full tốc độ, chỉ hạ khi bị server kéo lại thật
    --   * hạ vừa phải, có sàn BoatSpeed.minSpeed
    --   * tăng lại nhanh (x1.2 mỗi >=0.35s) và ceiling tự nới ra sau BoatSpeed.quiet giây không bị kéo
    --   * reset sạch mỗi lần load
    -- (hằng số gom vào bảng này: hub sát giới hạn 200 biến local, không thêm local mới ở đây)
    local BoatSpeed = { cap = math.huge, ceiling = math.huge, nextRaise = 0, lastPull = 0, minSpeed = 120, quiet = 6 }
    env.BoatSpeed = BoatSpeed
    local BOAT_EPS = 5
    local boatTweens = setmetatable({}, { __mode = "k" })
    local boatActiveCount = 0

    local function Ping()
        local ok, v = pcall(function()
            return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        return ok and v / 1000 or 0.1
    end

    local function SetCharCollide(solid)
        local c = lp.Character
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = solid end
        end
    end

    local function ManageTween(seat, targetCF, speed, key)
        if not seat or not seat:IsA("BasePart") or typeof(targetCF) ~= "CFrame" then return nil end
        speed = math.max(tonumber(speed) or 350, 1)
        key = key or "TweenBoat"
        if not boatTweens[seat] and (seat.Position - targetCF.Position).Magnitude <= BOAT_EPS then return nil end

        local cur = boatTweens[seat]
        if cur and cur.TweenKey == key and cur.PlaybackState == Enum.PlaybackState.Playing then
            cur.Target, cur.Speed = targetCF, speed
            env[key] = cur
            return cur
        end
        if cur then cur:Cancel() end
        local old = env[key]
        if old then pcall(function() old:Cancel() end) end

        if tick() - BoatSpeed.lastPull > BoatSpeed.quiet then
            BoatSpeed.cap, BoatSpeed.ceiling = math.huge, math.huge
        end

        local tw = { PlaybackState = Enum.PlaybackState.Playing, Speed = speed, Target = targetCF, TweenKey = key }
        local cancelled, paused, finished = false, false, false
        local pos = seat.CFrame

        local function finish(state)
            if finished then return end
            finished = true
            tw.PlaybackState = state
            boatActiveCount = math.max(boatActiveCount - 1, 0)
            if boatTweens[seat] == tw then boatTweens[seat] = nil end
            if env[key] == tw then env[key] = nil end
            if boatActiveCount == 0 then
                SetCharCollide(true)
                env.noclip = false
            end
        end
        function tw:Play()
            if finished then return end
            paused = false
            self.PlaybackState = Enum.PlaybackState.Playing
        end
        function tw:Pause()
            if finished then return end
            paused = true
            self.PlaybackState = Enum.PlaybackState.Paused
        end
        function tw:Cancel()
            if finished then return end
            cancelled = true
            finish(Enum.PlaybackState.Cancelled)
        end
        function tw:Destroy() self:Cancel() end

        boatTweens[seat] = tw
        env[key] = tw
        boatActiveCount = boatActiveCount + 1
        SetCharCollide(false)
        env.noclip = true

        task.spawn(function()
            while not cancelled and not finished and seat.Parent do
                local dt = RunService.Heartbeat:Wait()
                if not paused then
                    local hum = GetHum()
                    if not hum or hum.SeatPart ~= seat then
                        WarnOnce("BoatNotSeated", "Not seated in the boat seat so the server ignores the tween position. Tween stopped.")
                        finish(Enum.PlaybackState.Cancelled)
                        break
                    end
                    local now = tick()
                    local sp, tgt = math.min(tw.Speed, BoatSpeed.cap, BoatSpeed.ceiling), tw.Target
                    local remaining, step = (tgt.Position - pos.Position).Magnitude, 0
                    step = sp * dt
                    if (seat.Position - pos.Position).Magnitude > math.max(20, step * 3) then
                        -- bị server kéo lại: hạ tốc độ vừa phải, không tụt xuống dưới sàn
                        local base = math.max(sp, BoatSpeed.minSpeed)
                        BoatSpeed.ceiling = math.max(base * 0.92, BoatSpeed.minSpeed)
                        BoatSpeed.cap = math.max(base * 0.8, BoatSpeed.minSpeed)
                        BoatSpeed.nextRaise = now + 0.75
                        BoatSpeed.lastPull = now
                        pos = seat.CFrame
                        step = math.min(BoatSpeed.cap, tw.Speed) * dt
                        remaining = (tgt.Position - pos.Position).Magnitude
                    elseif remaining > step and now >= BoatSpeed.nextRaise then
                        BoatSpeed.nextRaise = now + math.max(Ping() * 2, 0.35)
                        if BoatSpeed.cap < math.min(BoatSpeed.ceiling, tw.Speed) then
                            -- hồi tốc nhanh
                            BoatSpeed.cap = math.min(BoatSpeed.cap * 1.2, BoatSpeed.ceiling)
                        elseif BoatSpeed.ceiling < math.huge and now - BoatSpeed.lastPull > BoatSpeed.quiet then
                            -- yên đủ lâu: nới trần để thử lên lại tốc độ chọn
                            BoatSpeed.ceiling = BoatSpeed.ceiling * 1.15
                            if BoatSpeed.ceiling >= tw.Speed then
                                BoatSpeed.ceiling = math.huge
                            end
                        end
                    end
                    if remaining <= step or remaining <= BOAT_EPS then
                        pos = tgt
                        seat.CFrame = tgt
                        seat.AssemblyLinearVelocity = Vector3.zero
                        seat.AssemblyAngularVelocity = Vector3.zero
                        finish(Enum.PlaybackState.Completed)
                        break
                    end
                    pos = pos:Lerp(tgt, step / remaining)
                    seat.CFrame = pos
                    seat.AssemblyLinearVelocity = Vector3.zero
                    seat.AssemblyAngularVelocity = Vector3.zero
                end
            end
            if not finished then finish(Enum.PlaybackState.Cancelled) end
        end)
        return tw
    end

    local function TweenBoat(boat, cf, speed)
        if not (boat and boat:FindFirstChild("VehicleSeat")) then return nil end
        return ManageTween(boat.VehicleSeat, cf, speed or SE.tweenSpeed, "TweenBoat")
    end

    -- hàm y() (12236): huỷ tween thuyền
    local function StopBoatTween()
        local t = env.TweenBoat
        if t then pcall(function() t:Cancel() end) end
        env.TweenBoat = nil
    end
    local function StopAllBoatTweens()
        for _, k in ipairs({ "TweenBoat", "TweenBoatBack" }) do
            local t = env[k]
            if t then pcall(function() t:Pause() t:Cancel() end) end
            env[k] = nil
        end
    end

    -- DecectPartRoughSea (9599)
    local roughOffset = 0
    local function DetectRoughSea()
        local origin = Workspace:FindFirstChild("_WorldOrigin")
        local locs = origin and origin:FindFirstChild("Locations")
        if not locs then return nil end
        local rain = origin:FindFirstChild("RainEmitterPart")
        for _, p in ipairs(locs:GetChildren()) do
            if p.Name == "Rough Sea" and lp:DistanceFromCharacter(p.Position) <= 3000
                and not (rain and rain.Size == Vector3.new(0.001, 0.001, 0.001))
                and not p:FindFirstChild("Ignored") then
                return p
            end
        end
        return nil
    end

    local function SelectedZoneCF() return ZONES[SE.zone] or ZONES["Zone 1"] end

    -- ---------- Phát hiện sự kiện (12436) ----------
    local function SeaBeastMaxHp(beast)
        local ok, text = pcall(function() return beast.HealthBBG.Frame.TextLabel.Text end)
        if not ok then return 0 end
        local maxText = string.match(text, "/%s*([%d,]+)")
        return tonumber((((maxText or ""):gsub(",", "")))) or 0
    end

    local function DetectSeaEvents(any)
        local ev = SE.events
        if any or ev.SeaBeast then
            local beasts = Workspace:FindFirstChild("SeaBeasts")
            for _, c in ipairs(beasts and beasts:GetChildren() or {}) do
                if c.Name == "SeaBeast1" and c:FindFirstChild("HumanoidRootPart") and c:FindFirstChild("HealthBBG")
                    and SeaBeastMaxHp(c) >= 90000 and lp:DistanceFromCharacter(c.HumanoidRootPart.Position) < 2000 then
                    return c
                end
            end
        end
        if any or ev.Terrorshark then
            local ts = CheckNameBoss("Terrorshark")
            if ts and lp:DistanceFromCharacter(ts.HumanoidRootPart.Position) < 2000 then return ts end
        end
        if any or ev.Ship then
            local enemies = Workspace:FindFirstChild("Enemies")
            for _, c in ipairs(enemies and enemies:GetChildren() or {}) do
                if c:FindFirstChild("Engine") and c:FindFirstChild("Health") and c.Health.Value > 0
                    and lp:DistanceFromCharacter(c.Engine.Position) < 2000 then
                    if ev["Only Farm Ship Brigade"] then
                        if table.find(BRIGADE_NAMES, c.Name) then return c end
                    else
                        return c
                    end
                end
            end
        end
        if any or ev.Shark then
            local s = DetectMob(SHARK_NAMES)
            if s and lp:DistanceFromCharacter(s.HumanoidRootPart.Position) < 2000 then return s end
        end
        if any or ev.Piranha then
            local p = DetectMob("Piranha")
            if p and lp:DistanceFromCharacter(p.HumanoidRootPart.Position) < 2000 then return p end
        end
        return false
    end

    -- TeleportSeaEvents (9568)
    local function TeleportSeaEvents(v)
        if not v then return end
        if v:FindFirstChild("Engine") and v:FindFirstChild("Health") and v.Health.Value > 0 then
            Fly(v.Engine.CFrame * CFrame.new(0, SE.fruitM1 and -25 or -15, 0))
            return
        end
        local hrp = v:FindFirstChild("HumanoidRootPart")
        if v.Name == "SeaBeast1" and hrp then
            if (Vector3.new(0, hrp.Position.Y, 0) - Vector3.new(0, -60, 0)).Magnitude <= 175 then
                if SE.fruitM1 then
                    Fly(hrp.CFrame * CFrame.new(0, 200 + dodge.beastY, 0))
                else
                    Fly(hrp.CFrame * CFrame.new(0, 200 + dodge.beastY, 50))
                end
            else
                Fly(CFrame.new(hrp.Position.X, 140, hrp.Position.Z))
            end
        else
            local up = SE.fruitM1 and 20 or (v.Name == "Terrorshark" and 60 or 20)
            local hum = v:FindFirstChildWhichIsA("Humanoid")
            if hum and hum.Health > 0 and hrp then
                Fly(hrp.CFrame * CFrame.new(0, up, 0))
            end
        end
    end

    -- ---------- Skill / súng ----------
    local function SkillsGui()
        local main = lp.PlayerGui:FindFirstChild("Main")
        return main and main:FindFirstChild("Skills")
    end

    local function PressReadySkill(tool, tip)
        local key = tool and SkillApi.FindReadyKey(tool)
        if not key then return false end
        EquipTool(tool)
        if lp.Character and lp.Character:FindFirstChild(tool.Name) then
            return SkillApi.PressAsync(key, tip)
        end
        return false
    end

    -- UseSkillGun (12499)
    local function UseSkillGun()
        local gun = NameWeapon("Gun")
        local gui = SkillsGui()
        if gun and gui and not gui:FindFirstChild(gun.Name) then EquipTool(gun) return end
        PressReadySkill(gun, "Gun")
    end

    -- AutoUseSkillSeabeast (12523): thứ tự ưu tiên Melee, Sword, Gun, Blox Fruit
    local function AutoUseSkillSeabeast()
        local sel, gui = SE.weapons, SkillsGui()
        if not gui then return end
        local tools = {}
        for _, tip in ipairs({ "Melee", "Sword", "Gun", "Blox Fruit" }) do
            if sel[tip] then tools[tip] = NameWeapon(tip) end
        end
        for _, tip in ipairs({ "Melee", "Sword", "Blox Fruit", "Gun" }) do
            local tool = tools[tip]
            if tool and not gui:FindFirstChild(tool.Name) then EquipTool(tool) return end
        end
        for _, tip in ipairs({ "Melee", "Sword", "Gun", "Blox Fruit" }) do
            if tools[tip] and PressReadySkill(tools[tip], tip) then return end
        end
    end

    -- SpamGunSkullGuitar (6254)
    local function SpamSkullGuitar(part)
        local tool = lp.Character and lp.Character:FindFirstChild("Skull Guitar")
        if not tool or not part then return end
        if CombatUtil and CombatUtil:IsGunReloading(tool) then return end
        local re = tool:FindFirstChild("RemoteEvent")
        if re then pcall(function() re:FireServer("TAP", part.Position) end) end
    end

    -- SpamGunDragonStorm (6172): tính lại bộ đếm Validator2 từ upvalue của CombatController.Attack
    local dsWarned = false
    local function SpamDragonstorm(part)
        local tool = lp.Character and lp.Character:FindFirstChild("Dragonstorm")
        if not tool or not part then return end
        if CombatUtil and CombatUtil:IsGunReloading(tool) then return end
        if not (getupvalues and debug and debug.getupvalue and debug.setupvalue) then
            if not dsWarned then
                dsWarned = true
                SeaNotify("Executor has no getupvalues/debug.getupvalue, cannot fire Dragonstorm.")
            end
            return
        end
        pcall(function()
            local attack = getupvalues(require(RS.Controllers.CombatController).Attack)[9]
            local I, M, O, V = debug.getupvalue(attack, 15), debug.getupvalue(attack, 13),
                debug.getupvalue(attack, 16), debug.getupvalue(attack, 17)
            local N, Y, P = debug.getupvalue(attack, 14), debug.getupvalue(attack, 12), debug.getupvalue(attack, 18)
            local q = Y * M
            local d = ((N * M + Y * I) % O * O + q) % V
            N = math.floor(d / O)
            Y = d - N * O
            P = P + 1
            debug.setupvalue(attack, 15, I)
            debug.setupvalue(attack, 13, M)
            debug.setupvalue(attack, 16, O)
            debug.setupvalue(attack, 17, V)
            debug.setupvalue(attack, 14, N)
            debug.setupvalue(attack, 12, Y)
            debug.setupvalue(attack, 18, P)
            RS.Remotes.Validator2:FireServer(math.floor(d / V * 16777215), P)
            RS.Modules.Net:FindFirstChild("RE/ShootGunEvent"):FireServer(part.Position, { part })
        end)
    end
    getgenv().PhongSpamDragonstorm = SpamDragonstorm -- Setting Farm: Kill Aura With DragonStorm dùng lại hàm này

    -- UseFruitM1Boat (6111): bắn vào một vị trí (tàu không có Humanoid)
    local function FruitShootAt(position)
        local char = lp.Character
        local primary = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
        local tool = GetHeldFruit()
        if not primary or not tool then return false end
        local lcr = tool:FindFirstChild("LeftClickRemote")
        local rf  = tool:FindFirstChild("RemoteFunction")
        local re  = tool:FindFirstChild("RemoteEvent")
        if not lcr and rf then
            pcall(function()
                if re then re:FireServer(position) end
                rf:InvokeServer("TAP")
            end)
            return true
        end
        if not lcr then return false end
        -- Logic FireFruitM1 của vxeze (Vxeze_Boat_FruitM1_Logic.lua): Mammoth gửi vị trí; các trái khác gửi
        -- (hướng, số thứ tự 2→5→1 tăng mỗi phát). Bản cũ luôn gửi số 1 và bị throttle 0.12s nên server bỏ qua sát thương lên tàu.
        if tool.Name == "Mammoth-Mammoth" then
            pcall(function() lcr:FireServer(position) end)
            return true
        end
        dodge.m1 = (dodge.m1 or 1) + 1
        if dodge.m1 > 5 then dodge.m1 = 1 end
        local seq = dodge.m1
        local dir = (position - primary.Position).Unit
        pcall(function() lcr:FireServer(dir, seq) end)
        return true
    end

    local function SetAim(cf)
        local e = getgenv()
        e.AimPos, e.PhongAimUntil = cf, tick() + 0.5
        pcall(SkillApi.EnsureAimHook)
    end

    local function LoadGunIfNeeded(name)
        local gun = NameWeapon("Gun")
        if not gun or gun.Name ~= name then
            pcall(function() CommF:InvokeServer("LoadItem", name) end)
        end
    end

    -- ---------- Mua thuyền + lái tới Zone (12287-12412) ----------
    local function BuyBoatAndTeleBoat(stopOnly)
        local boat = CheckBoat()
        if SE.withFriend and SE.auto then
            local fr = Players:FindFirstChild(SE.friend or "")
            local fHrp = fr and fr.Character and fr.Character:FindFirstChild("HumanoidRootPart")
            if fHrp then Fly(fHrp.CFrame) end
            return
        end
        if not SE.auto and not stopOnly then return end

        local hrp, hum = GetHrp(), GetHum()
        if not hrp or not hum then return end

        if not boat or lp:DistanceFromCharacter(boat.VehicleSeat.Position) >= 4000 then
            local spot = InSea3() and TIKI_SPOT or SEA1_SPOT
            if (spot.Position - hrp.Position).Magnitude > 8 then
                if (spot.Position - hrp.Position).Magnitude > 1000 and InSea3() and SE.resetBuyBoat then
                    if not lp:GetAttribute("CurrentLocation") or lp:GetAttribute("CurrentLocation") ~= "Tiki Outpost" then
                        local sp = lp.Data.LastSpawnPoint.Value
                        if sp == "Tiki" or sp == "Tiki2" then
                            hum.Health = 0
                            return
                        end
                    end
                end
                Fly(spot)
            else
                local choice = SE.boat
                if not choice then
                    WarnOnce("SelectBoat", "Select a boat in Sea Event > Select Boat first.")
                    return
                end
                local isBrigade = choice == "Brigade"
                pcall(function()
                    CommF:InvokeServer("BuyBoat", (isBrigade or choice == "GrandBrigade") and ("Pirate" .. choice) or choice)
                end)
                task.wait(3)
            end
            return
        end

        task.spawn(SetBoatNoclip, boat, true)
        local seat = boat.VehicleSeat
        if SE.tweenUntil then
            local far = CFrame.new(-118834.515625, boat.WorldPivot.Y, 999920.0494155884)
            if not hum.Sit then Fly(seat.CFrame) else TweenBoat(boat, far, SE.tweenSpeed) end
            return
        end

        local dest = CFrame.new(654.3875732421875, boat.WorldPivot.Y, 6321.95947265625)
        local rough = DetectRoughSea()
        if rough then
            task.wait(1)
            roughOffset = roughOffset == 0 and 7000 or 0
            Instance.new("IntValue", rough).Name = "Ignored"
            task.wait(0.5)
        end
        if InSea3() then
            local offset = SE.roughSea and roughOffset or 0
            dest = SelectedZoneCF() * CFrame.new(0, boat.WorldPivot.Y, offset)
        end

        if (seat.Position - dest.Position).Magnitude > 200 then
            local flat = CFrame.new(dest.Position.X, boat.WorldPivot.Y, dest.Position.Z)
            if not hum.Sit then Fly(seat.CFrame) else TweenBoat(boat, flat, SE.tweenSpeed) end
            return
        end

        -- Đã tới Zone: sửa tàu nếu bật
        if SE.repair then
            local bar
            pcall(function() bar = lp.PlayerGui.Main.BottomHUDList.ShipHealthBar end)
            if bar and bar.Visible then
                local txt = (string.gsub(string.gsub(bar.TextLabel.Text, "Ship ", ""), ",", ""))
                local parts = string.split(txt, "/")
                if tonumber(parts[1]) and tonumber(parts[2]) and tonumber(parts[1]) < tonumber(parts[2]) then
                    if lp:DistanceFromCharacter(boat.PrimaryPart.Position) < 20 then
                        if not hum.Sit then
                            local hammer = lp.Character:FindFirstChild("_RepairHammer")
                            if hammer then
                                if hammer:FindFirstChild("M1UP") then
                                    hammer.M1UP:Destroy()
                                elseif not hammer:GetAttribute("Repairing") then
                                    hammer.M1Down:FireServer("Default")
                                    task.wait(0.5)
                                end
                            else
                                pcall(function()
                                    RS.Remotes.SubclassNetwork.UseSubclass:InvokeServer({ Action = "RequestHammer" })
                                end)
                                task.wait(3)
                            end
                        else
                            Fly(boat.PrimaryPart.CFrame * CFrame.new(0, 15, 0))
                        end
                    else
                        Fly(boat.PrimaryPart.CFrame * CFrame.new(0, 15, 0))
                    end
                    return
                end
            end
        end

        if not stopOnly then
            if not hum.Sit then Fly(seat.CFrame) end
            local flat = CFrame.new(dest.Position.X, boat.WorldPivot.Y, dest.Position.Z)
            if DetectSeaEvents(true) then
                -- có sự kiện nhưng chưa vào đánh: bay lên cao 12 giây
                local t0 = tick()
                repeat
                    task.wait()
                    Fly(flat * CFrame.new(0, 2500, 0))
                until tick() - t0 >= 12
            elseif hum.Sit then
                TweenBoat(boat, flat, SE.tweenSpeed)
            end
        end
    end

    -- ---------- AutoSeabeast (12593) ----------
    local function SeaEventStep()
        local picked = false
        for name, on in pairs(SE.events) do
            if on and name ~= "Only Farm Ship Brigade" then picked = true break end
        end
        if not picked then
            WarnOnce("NoSeaEvent", "No event selected in Sea Event > Select Sea Events.")
            return
        end

        local target = DetectSeaEvents()
        if not target then
            env.PathSeaBeast, env.PathTerrorshark = false, false
            BuyBoatAndTeleBoat()
            return
        end

        StopBoatTween()
        if target.Name == "Terrorshark" then env.PathTerrorshark = target end

        repeat
            task.wait()
            TeleportSeaEvents(target)
            local tHrp = target:FindFirstChild("HumanoidRootPart")

            if target:FindFirstChildWhichIsA("Humanoid") then
                if tHrp then
                    if SE.dragonstorm then
                        if SE.autoChangeSG then LoadGunIfNeeded("Dragonstorm") end
                        EquipTool(NameWeapon("Gun"))
                        SpamDragonstorm(tHrp)
                        if lp:DistanceFromCharacter(tHrp.Position) < 400 then UseSkillGun() end
                    elseif SE.fruitM1 then
                        local fruit = NameWeapon("Blox Fruit")
                        EquipTool(fruit)
                        if fruit and lp.Character and lp.Character:FindFirstChild(fruit.Name)
                            and lp.Character[fruit.Name]:FindFirstChild("LeftClickRemote") then
                            UseFruitM1(target)
                        end
                    else
                        ClickM1(target, true)
                    end
                end
            else
                local part = tHrp or target:FindFirstChild("Engine")
                if part then
                    local myHrp = GetHrp()
                    if target.Name == "SeaBeast1" then
                        env.PathSeaBeast = target
                        SetAim(CFrame.new(part.Position.X, 40, part.Position.Z))
                    elseif myHrp then
                        SetAim(CFrame.new(myHrp.Position.X, -58, myHrp.Position.Z))
                    end

                    if SE.dragonstorm and target.Name ~= "SeaBeast1" then
                        if SE.autoChangeSG then LoadGunIfNeeded("Dragonstorm") end
                        EquipTool(NameWeapon("Gun"))
                        SpamDragonstorm(part)
                        if lp:DistanceFromCharacter(part.Position) < 400 then UseSkillGun() end
                    elseif SE.skullGuitar then
                        if SE.autoChangeSG then LoadGunIfNeeded("Skull Guitar") end
                        EquipTool(NameWeapon("Gun"))
                        SpamSkullGuitar(part)
                        if lp:DistanceFromCharacter(part.Position) < 400 then UseSkillGun() end
                    elseif SE.autoChangeBoat and target:FindFirstChild("Health") and target.Health.Value > 0
                        and target:FindFirstChild("Engine") then
                        LoadGunIfNeeded("Dragonstorm")
                        EquipTool(NameWeapon("Gun"))
                        SpamDragonstorm(part)
                        if lp:DistanceFromCharacter(part.Position) < 400 then UseSkillGun() end
                    elseif SE.fruitM1 then
                        local fruit = NameWeapon("Blox Fruit")
                        EquipTool(fruit)
                        if fruit and lp.Character and lp.Character:FindFirstChild(fruit.Name)
                            and lp.Character[fruit.Name]:FindFirstChild("LeftClickRemote") then
                            if target.Name == "SeaBeast1" then
                                UseFruitM1(target)
                            else
                                FruitShootAt((part.CFrame * CFrame.new(0, -35, 0)).Position)
                            end
                        end
                    elseif lp:DistanceFromCharacter(part.Position) < 400 then
                        AutoUseSkillSeabeast()
                    end
                end
            end
        until not target or not target.Parent or not SE.auto
            or (target:FindFirstChild("Health") and target.Health.Value == 0)
            or (target:FindFirstChildWhichIsA("Humanoid") and target:FindFirstChildWhichIsA("Humanoid").Health == 0)
    end

    -- ---------- Né skill ----------
    -- Terrorshark (12000-12020): SharkSplash / ChargeUp xuất hiện trong 20 studs của cá thì bay lên 200 studs
    -- Bản cũ chỉ nối sự kiện 1 lần lúc load, _WorldOrigin chưa có là hỏng luôn → giờ chờ tới khi có.
    -- Dùng bộ đếm dodge.n thay cho cờ bool để nhiều đợt skill chồng nhau không tắt né sớm.
    dodge.hookShark = function(wo)
        wo.ChildAdded:Connect(function(part)
            if not (SE.auto and SE.dodgeShark) then return end
            if not part:IsA("BasePart") or (part.Name ~= "SharkSplash" and part.Name ~= "ChargeUp") then return end
            local ts = env.PathTerrorshark
            local tHrp = ts and ts.Parent and ts:FindFirstChild("HumanoidRootPart")
            if not tHrp or (tHrp.Position - part.Position).Magnitude >= 20 then return end
            dodge.n = dodge.n + 1
            pcall(function()
                local t0 = tick()
                repeat task.wait(0.2) until not part or not part.Parent or tick() - t0 > 14 or not SE.auto
                if tick() - t0 < 1 then task.wait(2.5) end
            end)
            dodge.n = math.max(dodge.n - 1, 0)
        end)
    end
    task.spawn(function()
        local wo = Workspace:FindFirstChild("_WorldOrigin") or Workspace:WaitForChild("_WorldOrigin", 60)
        if wo then dodge.hookShark(wo) end
    end)

    -- Seabeast (12008-12067): animation Kamehameha / waterbeam thì nâng thêm 600 studs
    -- Bản cũ tìm Humanoid bằng FindFirstChildWhichIsA("Humanoid"), nhưng SeaBeast không có Humanoid đúng class
    -- (nên mới rơi vào nhánh else của SeaEventStep) → không bao giờ nối được animation. Banana dùng beast.Humanoid theo tên.
    local animConn = nil
    local function WatchBeastAnimations(beast)
        local cands = {
            beast:FindFirstChild("Humanoid"),
            beast:FindFirstChildWhichIsA("Humanoid"),
            beast:FindFirstChildWhichIsA("AnimationController"),
            beast:FindFirstChildWhichIsA("Animator", true),
        }
        if animConn then animConn:Disconnect() animConn = nil end
        for _, ctl in ipairs(cands) do
            local ok, conn = pcall(function()
                return ctl.AnimationPlayed:Connect(function(track)
                    local num = track.Animation and string.match(tostring(track.Animation.AnimationId), "%d+")
                    local id = num and ("rbxassetid://" .. num)
                    if not id or not table.find(DODGE_ANIMS, id) then return end
                    dodge.beastY = 0
                    task.wait(id == "rbxassetid://8708222556" and 0.7 or 1.9)
                    local t0 = tick()
                    dodge.beastY = 600
                    repeat task.wait() until not track.IsPlaying or tick() - t0 >= 10 or not SE.dodgeBeast
                    dodge.beastY = 0
                end)
            end)
            if ok and conn then animConn = conn return end
        end
        WarnOnce("BeastNoAnim", "Auto Dodge Seabeast: Seabeast Humanoid/Animator not found to track skills.")
    end
    local beastDodgeRunning = false
    local function BeastDodgeLoop()
        if beastDodgeRunning then return end
        beastDodgeRunning = true
        task.spawn(function()
            while SE.dodgeBeast and not Window.Destroyed do
                task.wait(0.15)
                pcall(function()
                    local beast = env.PathSeaBeast
                    if beast then
                        WatchBeastAnimations(beast)
                        repeat task.wait(0.1)
                        until not beast or not beast.Parent or env.PathSeaBeast ~= beast or not SE.dodgeBeast
                        if animConn then animConn:Disconnect() animConn = nil end
                        dodge.beastY = 0
                    end
                end)
            end
            beastDodgeRunning = false
        end)
    end

    -- =====================================================
    -- GIAO DIỆN
    -- =====================================================
    local function AddToggle(section, name, desc, callback)
        local ctl = section:CreateToggle({ Name = name, Desc = desc, Default = false, Callback = callback })
        return ctl
    end

    -- Hộp chọn nhiều; thư viện cũ không có thì rơi về các công tắc riêng
    local function AddMulti(section, name, options, onChange)
        if type(section.CreateMultiSelectionBox) == "function" then
            section:CreateMultiSelectionBox({
                Name = name, Options = options, Height = 150,
                Callback = function(list)
                    local set = {}
                    for _, o in ipairs(list) do set[o] = true end
                    onChange(set)
                end,
            })
            return
        end
        local set = {}
        for _, o in ipairs(options) do
            section:CreateToggle({
                Name = name .. ": " .. o, Default = false,
                Callback = function(on) set[o] = on == true or nil onChange(set) end,
            })
        end
    end

    local SettingSection = SeaEventTab:CreateSection("Setting")

    SettingSection:CreateSelectionBox({
        Name = "Select Zone", Options = { "Zone 1", "Zone 2", "Zone 3", "Zone 4", "Zone 5", "Zone 6" },
        Placeholder = "Select Zone", Height = 140,
        Callback = function(o) if o then SE.zone = o end end,
    })
    AddMulti(SettingSection, "Select Sea Events",
        { "SeaBeast", "Ship", "Shark", "Terrorshark", "Piranha", "Only Farm Ship Brigade" },
        function(set) SE.events = set end)
    SettingSection:CreateSelectionBox({
        Name = "Select Boat", Options = { "Beast Hunter", "Guardian", "Lantern", "Seleigh", "Brigade", "GrandBrigade" },
        Placeholder = "Select Boat", Height = 140,
        Callback = function(o) SE.boat = o end,
    })
    AddMulti(SettingSection, "Select Weapons Use Skill",
        { "Melee", "Sword", "Gun", "Blox Fruit" },
        function(set) SE.weapons = set end)

    AddToggle(SettingSection, "Use Dragonstorm For Sea Event", "Only Farm Boat and Fish and TerrorShark",
        function(on) SE.dragonstorm = on == true end)
    AddToggle(SettingSection, "Use Click M1 Skull Guitar For Sea Event", "Only Farm Boat and Seabeast",
        function(on) SE.skullGuitar = on == true end)
    AddToggle(SettingSection, "Auto Change Dragonstorm With Skull Guitar",
        "When Kill Boat and Fish and TerrorShark use Dragonstorm. Kill Seabeast use Seabeast",
        function(on) SE.autoChangeSG = on == true end)
    AddToggle(SettingSection, "Auto Change Dragonstorm When Kill Boat", nil,
        function(on) SE.autoChangeBoat = on == true end)
    AddToggle(SettingSection, "Use Click M1 Fruit For Sea Event", nil,
        function(on) SE.fruitM1 = on == true end)
    AddToggle(SettingSection, "Reset Character Buy Boat", "if u spawn in tiki it will reset for buy boat",
        function(on) SE.resetBuyBoat = on == true end)
    AddToggle(SettingSection, "Auto Dodge Skill Terrorshark", nil,
        function(on) SE.dodgeShark = on == true end)
    AddToggle(SettingSection, "Auto Dodge Skill Seabeast", "Dodge Only Skill Kameha and waterbeam",
        function(on)
            SE.dodgeBeast = on == true
            if SE.dodgeBeast then BeastDodgeLoop() else dodge.beastY = 0 end
        end)
    AddToggle(SettingSection, "Teleport Boat Other CFrame if Rough Sea", nil,
        function(on) SE.roughSea = on == true end)
    AddToggle(SettingSection, "Tween Until Have Sea Event",
        "When there's a sea event, it will stop to fight, and after finishing the fight, it will continue tweening",
        function(on) SE.tweenUntil = on == true end)
    AddToggle(SettingSection, "Will Back When over 10km", nil,
        function(on) SE.backOver10km = on == true end)

    -- ---------- Farming ----------
    local FarmingSection = SeaEventTab:CreateSection("Farming")

    local function PlayerNames()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp then table.insert(list, p.Name) end
        end
        table.sort(list)
        return list
    end

    local function BuildFriendBox()
        return FarmingSection:CreateSelectionBox({
            Name = "Select Friend", Options = PlayerNames(), Placeholder = "Select Friend", Height = 130,
            Callback = function(o) SE.friend = o end,
        })
    end
    BuildFriendBox()

    -- Tìm khung "SelectionBox" theo tiêu đề để thay bằng danh sách mới
    local function FindBoxHolder(title)
        local roots = {}
        pcall(function() if gethui then table.insert(roots, gethui()) end end)
        table.insert(roots, CoreGui)
        table.insert(roots, lp:FindFirstChildOfClass("PlayerGui"))
        for _, root in ipairs(roots) do
            for _, d in ipairs(root:GetDescendants()) do
                if d.Name == "SelectionBox" and d:IsA("Frame") then
                    local header = d:FindFirstChild("SelectionHeader")
                    if header then
                        for _, t in ipairs(header:GetDescendants()) do
                            if t:IsA("TextLabel") and string.find(t.Text, title, 1, true) then return d end
                        end
                    end
                end
            end
        end
        return nil
    end

    local function AddButton(section, name, callback)
        local function run()
            local ok, err = pcall(callback)
            if not ok then SeaNotify(name .. ": error " .. tostring(err)) end
        end
        local made = false
        if type(section.CreateActionButton) == "function" then
            made = pcall(function()
                section:CreateActionButton({
                    Name = name, Callback = run,
                    Height = 30, ButtonWidth = 72, ButtonHeight = 22, TextSize = 11,
                })
            end)
        end
        if not made then section:CreateButton({ Name = name, Callback = run }) end
    end

    AddButton(FarmingSection, "Refresh Player", function()
        local old = FindBoxHolder("Select Friend")
        if not old then
            SeaNotify("Select Friend box not found to refresh. Current players: " .. #PlayerNames())
            return
        end
        local order = old.LayoutOrder
        old.Name = "SelectionBoxOld"
        BuildFriendBox()
        local new = FindBoxHolder("Select Friend")
        if new then new.LayoutOrder = order end
        old:Destroy()
    end)

    AddToggle(FarmingSection, "Auto Sea Event With Friend", nil,
        function(on) SE.withFriend = on == true end)
    AddToggle(FarmingSection, "Auto Repair Ur Ship", nil,
        function(on) SE.repair = on == true end)

    local autoRunning = false
    AddToggle(FarmingSection, "Auto Sea Event", nil, function(on)
        SE.auto = on == true
        if SE.auto then
            -- Áp cố định bộ tốc độ thuyền khi bật Auto Sea Event, không phụ thuộc slider có bị chạm hay chưa.
            -- Vòng khoá bên dưới giữ nguyên các giá trị này suốt lúc auto chạy, và nâng MaxSpeed của ghế thuyền.
            local P = SE.preset
            SE.boatSpeed, SE.tweenSpeed, SE.flySpeed = P.boatSpeed, P.tweenSpeed, P.flySpeed
            BoatSpeed.cap, BoatSpeed.ceiling, BoatSpeed.lastPull = math.huge, math.huge, 0
            pcall(function()
                local cur = env.TweenBoat
                if type(cur) == "table" and cur.Speed then cur.Speed = SE.tweenSpeed end
            end)
            if not SE.speedLock then
                SE.speedLock = true
                task.spawn(function()
                    while SE.auto and not Window.Destroyed do
                        task.wait(0.3)
                        pcall(function()
                            SE.boatSpeed, SE.tweenSpeed, SE.flySpeed = P.boatSpeed, P.tweenSpeed, P.flySpeed
                            local boat = CheckBoat()
                            local seat = boat and boat:FindFirstChild("VehicleSeat")
                            if seat and seat.MaxSpeed + 1 < SE.boatSpeed then seat.MaxSpeed = SE.boatSpeed end
                        end)
                    end
                    SE.speedLock = false
                end)
            end
            if autoRunning then return end
            autoRunning = true
            task.spawn(function()
                while SE.auto and not Window.Destroyed do
                    task.wait()
                    local ok, err = pcall(SeaEventStep)
                    if not ok then warn("[Sea Event] " .. tostring(err)) task.wait(0.5) end
                end
                autoRunning = false
            end)
        else
            dodge.n, dodge.beastY = 0, 0
            StopBoatTween()
            pcall(CancelFlight)
        end
    end)

    -- DistanceFindLeviathan (12789): khoảng cách tới đảo gần nhất, đơn vị 10 studs
    local DangerDistance = nil
    if InSea3() then pcall(function() DangerDistance = require(RS.DangerDistance) end) end
    local function DistanceToNearestIsland()
        local hrp = GetHrp()
        if not DangerDistance or not hrp then return 0 end
        local ok, d = pcall(function()
            local npc = DangerDistance:GetNearestNPC(hrp.Position, 2600)[1]
            return math.floor((DangerDistance:GetDistance(npc) - hrp.Position).Magnitude / 10)
        end)
        return ok and d or 0
    end

    -- Auto Find Mirage (12796-12880)
    local mirageRunning = false
    local mirageToggle
    local function MirageStep()
        if Workspace.Map:FindFirstChild("MysticIsland") then
            StopAllBoatTweens()
            SeaNotify("Mirage Island Spawned")
            pcall(function() mirageToggle:Set(false) end)
            SE.findMirage = false
            task.wait(5)
            return
        end

        local boat = CheckBoat()
        local hrp, hum = GetHrp(), GetHum()
        if not hrp or not hum then return end

        if not boat or lp:DistanceFromCharacter(boat.VehicleSeat.Position) >= 4000 then
            if (TIKI_SPOT.Position - hrp.Position).Magnitude > 8 then
                if (TIKI_SPOT.Position - hrp.Position).Magnitude > 1000 and lp.Data.LastSpawnPoint.Value == "Tiki" then
                    hum.Health = 0
                    return
                end
                Fly(TIKI_SPOT)
            else
                pcall(function() CommF:InvokeServer("BuyBoat", "PirateBrigade") end)
                task.wait(3)
            end
        elseif hum.Sit then
            local farTarget  = CFrame.new(-118834.515625, 160, -78.9505844116211) * CFrame.new(0, 0, 99999999)
            local backTarget = CFrame.new(-32975.9921875, 160, 25963.7109375)
            local goingBack = SE.backOver10km and DistanceToNearestIsland() >= 12000
            repeat
                task.wait(0.5)
                SetBoatNoclip(boat, true)
                if SE.backOver10km then
                    local d = DistanceToNearestIsland()
                    if d >= 10000 then goingBack = true elseif d <= 4800 then goingBack = false end
                    if goingBack then ManageTween(boat.VehicleSeat, backTarget, SE.tweenSpeed, "TweenBoatBack") end
                end
                if not goingBack or not SE.backOver10km then
                    ManageTween(boat.VehicleSeat, farTarget, SE.tweenSpeed, "TweenBoat")
                end
            until not SE.findMirage or not IsSitting() or Workspace.Map:FindFirstChild("MysticIsland")
            StopAllBoatTweens()
        else
            StopAllBoatTweens()
            Fly(boat.VehicleSeat.CFrame)
        end
    end

    mirageToggle = AddToggle(FarmingSection, "Auto Find Mirage", nil, function(on)
        SE.findMirage = on == true
        if SE.findMirage then
            if mirageRunning then return end
            mirageRunning = true
            task.spawn(function()
                while SE.findMirage and not Window.Destroyed do
                    task.wait(0.1)
                    pcall(MirageStep)
                end
                mirageRunning = false
            end)
        else
            StopAllBoatTweens()
            pcall(CancelFlight)
        end
    end)

    -- ---------- Boat Setting (banana 14129-14460) ----------
    local BoatSection = SeaEventTab:CreateSection("Boat Setting")
    local UIS = game:GetService("UserInputService")

    -- Fly Boat: đối chiếu với sFLY / StartFlying của Banana và Vxeze. Bản cũ lệch ở 3 chỗ:
    --   1) BodyVelocity đặt trên ghế, đánh nhau với BodyVelocity có sẵn của thuyền; hai file source đặt trên HumanoidRootPart
    --      (HRP hàn vào ghế nên kéo cả thuyền theo)
    --   2) hướng đi lấy từ Humanoid.MoveDirection, mà khi ngồi VehicleSeat giá trị này luôn bằng 0 (input bị chuyển cho xe);
    --      hai file source lấy từ ControlModule:GetMoveVector() nên hoạt động cả PC lẫn mobile
    --   3) bản cũ đòi CheckBoat() tìm đúng thuyền của mình; hai file source chỉ cần đang ngồi (Humanoid.Sit)
    -- Tốc độ = Value Speed Fly Boat * 50 (đúng công thức của source). E lên, Q xuống.
    local flyRunning = false
    local function FlyBoatLoop()
        if flyRunning then return end
        flyRunning = true
        local cm
        pcall(function()
            local pm = lp.PlayerScripts:WaitForChild("PlayerModule", 5)
            cm = require(pm:WaitForChild("ControlModule", 5))
        end)
        while SE.flyBoat and not Window.Destroyed do
            local hum, hrp = GetHum(), GetHrp()
            if hum and hum.Sit and hrp then
                local bv = Instance.new("BodyVelocity")
                bv.Name = "PhongFlyBoat"
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = Vector3.zero
                bv.Parent = hrp
                local conn = RunService.RenderStepped:Connect(function()
                    local cam = Workspace.CurrentCamera
                    if not cam then return end
                    local spd = math.max(tonumber(SE.flySpeed) or 3, 0) * 50
                    local vel = Vector3.zero
                    if cm then
                        local ok, mv = pcall(cm.GetMoveVector, cm)
                        if ok and typeof(mv) == "Vector3" then
                            vel = cam.CFrame.RightVector * (mv.X * spd) - cam.CFrame.LookVector * (mv.Z * spd)
                        end
                    end
                    if not UIS:GetFocusedTextBox() then
                        if UIS:IsKeyDown(Enum.KeyCode.E) then vel = vel + Vector3.new(0, spd, 0) end
                        if UIS:IsKeyDown(Enum.KeyCode.Q) then vel = vel - Vector3.new(0, spd, 0) end
                    end
                    bv.Velocity = vel
                end)
                repeat task.wait() until not SE.flyBoat or Window.Destroyed or not hum.Sit
                    or not bv.Parent or not hrp.Parent
                conn:Disconnect()
                pcall(function() bv:Destroy() end)
            else
                task.wait(0.1)
            end
        end
        flyRunning = false
    end

    AddToggle(BoatSection, "Fly Boat", nil, function(on)
        SE.flyBoat = on == true
        if SE.flyBoat then task.spawn(FlyBoatLoop) end
    end)

    BoatSection:CreateSlider({
        Name = "Value Speed Boat", Min = 0, Max = 500, Default = SE.boatSpeed,
        Callback = function(v) SE.boatSpeed = tonumber(v) or 200 end,
    })
    BoatSection:CreateSlider({
        Name = "Value Speed Tween Boat", Min = 50, Max = 2000, Default = SE.tweenSpeed,
        Callback = function(v)
            SE.tweenSpeed = math.max(tonumber(v) or 350, 1)
            pcall(function()
                local cur = env.TweenBoat
                if type(cur) == "table" and cur.Speed then cur.Speed = SE.tweenSpeed end
            end)
        end,
    })
    BoatSection:CreateSlider({
        Name = "Value Speed Fly Boat", Min = 0, Max = 10, Default = SE.flySpeed,
        Callback = function(v) SE.flySpeed = tonumber(v) or 3 end,
    })

    local speedRunning = false
    AddToggle(BoatSection, "Change Speed Boat", nil, function(on)
        SE.changeSpeed = on == true
        if SE.changeSpeed and not speedRunning then
            speedRunning = true
            task.spawn(function()
                while SE.changeSpeed and not Window.Destroyed do
                    task.wait(0.3)
                    pcall(function()
                        local boat = CheckBoat()
                        local seat = boat and boat:FindFirstChild("VehicleSeat")
                        if seat and seat.MaxSpeed + 1 < SE.boatSpeed then seat.MaxSpeed = SE.boatSpeed end
                    end)
                end
                speedRunning = false
            end)
        end
    end)

    -- Xuất hàm thuyền cho tab Volcano Event (Auto Find Prehistoric Island). Bảng, không thêm biến local.
    PhongSea = {
        CheckBoat = CheckBoat, SetBoatNoclip = SetBoatNoclip, ManageTween = ManageTween,
        StopAllBoatTweens = StopAllBoatTweens, DistanceToNearestIsland = DistanceToNearestIsland,
        Fly = Fly, IsSitting = IsSitting, SE = SE, TIKI_SPOT = TIKI_SPOT,
        DetectRoughSea = DetectRoughSea, TeleportSeaEvents = TeleportSeaEvents,
        -- cho tab Leviathan
        DetectSeaEvents = DetectSeaEvents, AutoUseSkillSeabeast = AutoUseSkillSeabeast, UseSkillGun = UseSkillGun,
        SpamSkullGuitar = SpamSkullGuitar, SpamDragonstorm = SpamDragonstorm, FruitShootAt = FruitShootAt,
        SetAim = SetAim, LoadGunIfNeeded = LoadGunIfNeeded,
    }
end

-- =====================================================
-- TAB: LEVIATHAN — port từ Banana Cat (DevxBananaCat 13090-14130, section "Leviathan Event") và Vxeze (22153-23350)
-- Bỏ qua: Webhook Find Leviathan / Webhook Destroy IDK.
--   Section "Leviathan Event": Buy Spy, Teleport your boat to current Position, Auto Buy Spy, Auto Buy Boat Beast Hunter,
--     Select Owner Boat Find Leviathan, Refresh Player, Multi Find Leviathan, Auto Find Leviathan, Auto Start Leviathan,
--     Auto Destroy IDK, Auto Attack Leviathan, Attack Multi Segments Leviathan, Value Damage Multi Segments,
--     Use Click M1 Fruit Leviathan, Use Click M1 Skull Guitar Leviathan, Auto Change Dragonstorm With Kill Leviathan (vxeze)
--   Section "Frozen Heart": Select Owner Boat Beast Hunter Shoot Heart, Refresh Player, Use Your Boat Beast Hunter,
--     Auto Fire Shoot Heart Leviathan
--   Section "Frozen Dimension": Teleport Frozen Dimension, Tween Boat To Frozen Dimension
--   Section "Drive Boat": Speed Boat Auto Drive, Drive Boat To Tiki, Drive Boat To Hydra
-- Tab đứng ngay dưới Sea Event. Mỗi toggle chạy vòng riêng bằng PhongGU.Loop.
-- Khác bản gốc:
--   * Hàm thuyền và vũ khí Sea Event (ManageTween, SetBoatNoclip, DetectSeaEvents, TeleportSeaEvents, SpamDragonstorm,
--     SpamSkullGuitar, UseSkillGun, AutoUseSkillSeabeast...) lấy từ tab Sea Event qua PhongSea.
--   * "Will Back When over 10km", Use Dragonstorm / Skull Guitar / Fruit M1 For Sea Event dùng chung công tắc ở tab Sea Event.
--   * Tính sát thương từng đốt: banana dùng 3 biến upvalue bị mất khi decompile, ở đây tự cộng phần chênh của DmgCounter.
--   * Điều kiện "cách đảo >= 4000 studs" của banana gọi hàm không có trong file; dùng DistanceToNearestIsland (đơn vị 10 studs).
--   * Chưa kiểm chứng trong game.
-- =====================================================
PhongLevi = { f = {}, owner = nil, heartOwner = nil, damage = 30000, driveSpeed = 300, lastCounter = 0 }
do
    local L = PhongLevi
    local RS = ReplicatedStorage
    local TweenService = game:GetService("TweenService")
    local TIKI_DOCK = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)

    local function GU() return PhongGU end
    local function S() return PhongSea end
    local function On(key) return function() return PhongGU.on[key] == true and not Window.Destroyed end end
    local function Say(key, text) pcall(PhongGU.A_NotifyOnce, key, text, 6) end
    local function Locs()
        local o = workspace:FindFirstChild("_WorldOrigin")
        return o and o:FindFirstChild("Locations")
    end
    local function FrozenDimension()
        local l = Locs()
        return l and l:FindFirstChild("Frozen Dimension")
    end
    local function StopTweens() pcall(S().StopAllBoatTweens) end

    -- StatusCheckLeviathan (cache 3 giây)
    local levText, levAt = "...", 0
    local function LevStatus()
        if not table.find({ 7449423635, 100117331123089 }, game.PlaceId) then return "..." end
        if tick() - levAt < 3 then return levText end
        levAt = tick()
        local ok, r = pcall(function() return CommF:InvokeServer("InfoLeviathan", "1") end)
        if not ok then levText = "..."
        elseif r == -1 then levText = "I DONT KNOW"
        elseif r == 5 then levText = "You can find leviathan now"
        else levText = "Buy Find leviathan" end
        return levText
    end

    -- checkboatFind: thuyền mà mình đang ngồi ở VehicleSeat
    local function SittingBoat()
        local hum = GU().Hum()
        local boats = workspace:FindFirstChild("Boats")
        if not boats or not hum or not hum.SeatPart or hum.SeatPart.Name ~= "VehicleSeat" then return nil end
        for _, b in ipairs(boats:GetChildren()) do
            if b:IsA("Model") and b:FindFirstChild("Owner") and b:FindFirstChild("VehicleSeat")
                and b.VehicleSeat == hum.SeatPart and b:FindFirstChild("Humanoid") and b.Humanoid.Value > 0 then
                return b
            end
        end
        return nil
    end
    -- thuyền của một người chơi theo tên
    local function BoatOf(name)
        local boats = workspace:FindFirstChild("Boats")
        if not boats or not name then return nil end
        for _, b in ipairs(boats:GetChildren()) do
            if b:IsA("Model") and b:FindFirstChild("Owner") and tostring(b.Owner.Value) == name
                and b:FindFirstChild("Humanoid") and b.Humanoid.Value > 0 then
                return b
            end
        end
        return nil
    end

    local function Compass()
        local ok, frame = pcall(function() return lp.PlayerGui.Main.Compass.Frame end)
        return ok and frame or nil
    end
    local function DangerVisible()
        local f = Compass()
        return f ~= nil and f.DangerLevel.Visible == true
    end

    -- ======================= Buy Spy / Auto Buy Spy / Teleport boat =======================
    function L.BuySpy()
        local list = require(RS.DialoguesList)
        require(RS.DialogueController):Start(list.Spy)
    end
    function L.TeleportBoatHere()
        local boat = S().CheckBoat()
        local hrp = GU().Hrp()
        if boat and hrp then boat.VehicleSeat.CFrame = hrp.CFrame end
    end
    function L.AutoBuySpy()
        if LevStatus() == "Buy Find leviathan" then
            CommF:InvokeServer("InfoLeviathan", "1")
            CommF:InvokeServer("InfoLeviathan", "2")
        end
    end

    -- ======================= Auto Find Leviathan =======================
    -- Đứng ở độ cao an toàn rồi tween thuyền ra xa tới khi Frozen Dimension xuất hiện (AutoFindLeviathan, banana 13135)
    local function Far(y) return CFrame.new(-118834.515625, y, -78.9505844116211) * CFrame.new(0, 0, 99999999) end
    local function Back(y) return CFrame.new(-32975.9921875, y, 25963.7109375) end
    local function Lower(seat, y) seat.CFrame = seat.CFrame * CFrame.new(0, y - seat.Position.Y, 0) end

    function L.FindStep()
        local still = On("leviFind")
        local GUa, Sa = GU(), S()
        local SE = Sa.SE
        if On("leviDestroy")() and L.desIdk then
            L.desIdk2 = true
            return
        end
        if On("leviDestroy")() and L.desIdk2 then
            if L.oldBoat and L.oldBoat.Parent then BnnToTarget(L.oldBoat.VehicleSeat.CFrame) end
            local hum = GUa.Hum()
            if hum and hum.Sit then L.desIdk2 = false end
            return
        end

        if FrozenDimension() then
            StopTweens()
            Say("leviFD", "Frozen Dimension has appeared")
            task.wait(5)
            return
        end

        L.respawn = true
        local boat, anyBoat = SittingBoat(), Sa.CheckBoat()
        local hrp, hum = GUa.Hrp(), GUa.Hum()
        if not hrp or not hum then return end

        if not anyBoat and L.f.buyBH then
            if (TIKI_DOCK.Position - hrp.Position).Magnitude > 8 then
                if (TIKI_DOCK.Position - hrp.Position).Magnitude > 1000 and lp.Data.LastSpawnPoint.Value == "Tiki" then
                    hum.Health = 0
                    return
                end
                BnnToTarget(TIKI_DOCK)
            else
                pcall(function() CommF:InvokeServer("BuyBoat", "Beast Hunter") end)
                task.wait(3)
            end
            return
        end
        if not boat then
            if anyBoat and L.f.buyBH and not hum.Sit then BnnToTarget(anyBoat.VehicleSeat.CFrame) end
            return
        end

        getgenv().noclip = false
        local seat = boat.VehicleSeat
        local startY = seat.Position.Y
        local bodyV = seat:FindFirstChild("BodyVelocity")
        local oldForce = bodyV and bodyV.MaxForce
        local far, back = Far(160), Back(160)
        local goingBack = SE.backOver10km and Sa.DistanceToNearestIsland() >= 12000
        task.wait(0.5)
        if bodyV then bodyV.MaxForce = Vector3.new(math.huge, math.huge, math.huge) end

        -- chưa có cảnh báo nguy hiểm: nâng thuyền lên 1000 để chạy; có rồi thì hạ về 160
        local lifted = false
        if not DangerVisible() then
            task.wait(0.2)
            Lower(seat, 1000)
            task.wait(1)
            lifted = true
        else
            task.wait(0.2)
            Lower(seat, 160)
            task.wait(1)
        end

        local high = false
        local function Reset(y)
            StopTweens()
            task.wait(0.5)
            Lower(seat, y)
            task.wait(0.5)
        end
        repeat
            task.wait(0.5)
            pcall(Sa.SetBoatNoclip, boat, true)
            local ch = lp.Character
            if ch and ch:FindFirstChild("HumanoidRootPart") and ch:FindFirstChild("Humanoid") then
                for _, d in ipairs(ch:GetDescendants()) do
                    if (d:IsA("MeshPart") or d:IsA("Part")) and d.CanCollide then d.CanCollide = false end
                end
            end
            local f = Compass()
            if lifted and f and ((f.DangerLevel.Visible and f.DangerText.Visible
                and (tonumber(f.DangerLevel.TextLabel.Text) or 0) >= 1) or Sa.DistanceToNearestIsland() >= 400) then
                Reset(160)
                lifted = false
            end
            if not lifted and seat.Position.Y < 150 then Reset(160) end
            if not high and Sa.DetectSeaEvents(true) and seat.Position.Y < 500 then
                far, back = Far(500), Back(500)
                Reset(500)
                high = true
            elseif high and not Sa.DetectSeaEvents(true) then
                far, back = Far(160), Back(160)
                Reset(160)
                high = false
            end
            if SE.backOver10km then
                local d = Sa.DistanceToNearestIsland()
                if d >= 10000 then goingBack = true elseif d <= 4800 then goingBack = false end
                if goingBack then Sa.ManageTween(seat, back, 350, "TweenBoatBack") end
            end
            if not goingBack or not SE.backOver10km then
                Sa.ManageTween(seat, far, 350, "TweenBoat")
            end
        until not still() or not (GUa.Hum() and GUa.Hum().Sit) or FrozenDimension()
            or (On("leviDestroy")() and L.desIdk)
        if bodyV and oldForce then bodyV.MaxForce = oldForce end
        L.oldBoat = boat
        StopTweens()
        if seat.Parent then seat.CFrame = CFrame.new(seat.Position.X, startY, seat.Position.Z) end
    end

    -- ======================= Auto Start Leviathan =======================
    function L.StartStep()
        if not FrozenDimension() then return end
        local npc = GU().FindNpc("Frozen Watcher")
        if not npc then return end
        if GU().Dist(npc.HumanoidRootPart.Position) < 8 then
            CommF:InvokeServer("OpenLeviathanGate")
        else
            BnnToTarget(npc.HumanoidRootPart.CFrame)
        end
    end

    -- ======================= Auto Destroy IDK =======================
    -- "I DONT KNOW": có Sea Event cản đường thì đánh nó rồi mới đi tiếp (DestroyIDK, banana 13365)
    local function SeaAttack(ev)
        local GUa, Sa = GU(), S()
        local SE = Sa.SE
        local hrp = ev:FindFirstChild("HumanoidRootPart") or ev:FindFirstChild("Engine")
        if ev:FindFirstChildWhichIsA("Humanoid") then
            if SE.dragonstorm then
                if SE.autoChangeSG then Sa.LoadGunIfNeeded("Dragonstorm") end
                GUa.EquipTip("Gun")
                Sa.SpamDragonstorm(ev.HumanoidRootPart)
                if GUa.Dist(ev.HumanoidRootPart.Position) < 400 then Sa.UseSkillGun() end
            elseif SE.fruitM1 then
                GUa.EquipTip("Blox Fruit")
                UseFruitM1(ev)
            else
                EquipSelectedWeapon()
                ClickM1(ev, true)
            end
            return
        end
        if not hrp then return end
        if ev.Name == "SeaBeast1" then
            Sa.SetAim(CFrame.new(hrp.Position.X, 40, hrp.Position.Z))
        else
            local me = GUa.Hrp()
            if me then Sa.SetAim(CFrame.new(me.Position.X, -58, me.Position.Z)) end
        end
        if SE.dragonstorm and ev.Name ~= "SeaBeast1" then
            if SE.autoChangeSG then Sa.LoadGunIfNeeded("Dragonstorm") end
            GUa.EquipTip("Gun")
            Sa.SpamDragonstorm(hrp)
            if GUa.Dist(hrp.Position) < 400 then Sa.UseSkillGun() end
        elseif SE.skullGuitar then
            if SE.autoChangeSG then Sa.LoadGunIfNeeded("Skull Guitar") end
            GUa.EquipTip("Gun")
            Sa.SpamSkullGuitar(hrp)
            if GUa.Dist(hrp.Position) < 400 then Sa.UseSkillGun() end
        elseif SE.fruitM1 then
            GUa.EquipTip("Blox Fruit")
            if ev.Name == "SeaBeast1" then
                UseFruitM1(ev)
            else
                Sa.FruitShootAt((hrp.CFrame * CFrame.new(0, -35, 0)).Position)
            end
        elseif GUa.Dist(hrp.Position) < 400 then
            Sa.AutoUseSkillSeabeast()
        end
    end

    function L.DestroyIdk()
        local still = On("leviDestroy")
        if LevStatus() ~= "I DONT KNOW" then
            L.desIdk = false
            return
        end
        local ev = S().DetectSeaEvents(true)
        if not ev then
            L.desIdk = false
            return
        end
        L.desIdk = true
        StopTweens()
        repeat
            task.wait()
            if not ev.Parent then break end
            task.spawn(S().TeleportSeaEvents, ev)
            pcall(SeaAttack, ev)
            local hp = ev:FindFirstChild("Health")
            local hum = ev:FindFirstChildWhichIsA("Humanoid")
        until not ev.Parent or not still() or (hp and hp.Value == 0) or (hum and hum.Health == 0)
        L.desIdk = false
    end

    -- ======================= Multi Find Leviathan =======================
    function L.MultiStep()
        if On("leviDestroy")() and L.desIdk then return end
        local boat = BoatOf(L.owner)
        local cannon
        if boat then
            for _, c in ipairs(boat:GetChildren()) do
                if c.Name == "Cannon" and c:FindFirstChild("Seat") and not c.Seat:FindFirstChild("SeatWeld") then
                    cannon = c
                    break
                end
            end
        end
        local hum, hrp = GU().Hum(), GU().Hrp()
        if cannon and hum and not hum.Sit then
            BnnToTarget(cannon.Seat.CFrame)
        elseif hum and hum.Sit and hrp and hrp:FindFirstChild("FloatForce") then
            CancelFlightOnly()
        end
    end

    -- ======================= Auto Attack Leviathan =======================
    local function Detect(folder, id)
        for _, v in ipairs(folder:GetChildren()) do
            if v.Name == "Leviathan Tail" and v:GetAttribute("HealthEnabled") and v:FindFirstChild("Health") and v.Health.Value > 0 then
                return v
            end
        end
        for _, v in ipairs(folder:GetChildren()) do
            if v.Name == "Leviathan" and not v:GetAttribute("Armored") and v:FindFirstChild("Health") and v.Health.Value > 0 then
                return v
            end
        end
        if id then
            for _, v in ipairs(folder:GetChildren()) do
                if v.Name == "Leviathan Segment" and v:GetAttribute("SegmentId") == id
                    and v:FindFirstChild("Health") and v.Health.Value > 0 then
                    return v
                end
            end
        end
        return nil
    end
    local function MultiSeg(folder, id)
        for _, v in ipairs(folder:GetChildren()) do
            if v.Name == "Leviathan Segment" and v:GetAttribute("SegmentId") == id
                and v:FindFirstChild("Health") and v.Health.Value > 0
                and (not v:FindFirstChild("Tinhdamage") or v.Tinhdamage.Value < L.damage) then
                return v
            end
        end
        return nil
    end
    -- Phần chênh của DmgCounter kể từ lần đọc trước (counter về 0 thì đặt lại)
    local function DamageDelta()
        local ok, n = pcall(function()
            return tonumber((tostring(lp.PlayerGui.Main.DmgCounter.Text.Text):gsub(",", "")))
        end)
        if not ok or not n then return 0 end
        if n <= 0 then L.lastCounter = 0 return 0 end
        local d = n - L.lastCounter
        L.lastCounter = n
        return d > 0 and d or 0
    end
    local function HitLeviathan(t)
        local GUa, Sa = GU(), S()
        local hit = t:FindFirstChild("Hitbox11")
        local hrp = t:FindFirstChild("HumanoidRootPart")
        if hit then Sa.SetAim(hit.CFrame) end
        if hrp then
            local y = t.Name == "Leviathan" and 140 or 142
            task.spawn(BnnToTarget, CFrame.new(hrp.Position.X, y, hrp.Position.Z))
        end
        if not hit then return end
        if L.f.fruit then
            GUa.EquipTip("Blox Fruit")
            UseFruitM1(t)
        elseif L.f.dsKill then
            Sa.LoadGunIfNeeded("Dragonstorm")
            GUa.EquipTip("Gun")
            Sa.SpamDragonstorm(hit)
            if GUa.Dist(hit.Position) < 400 then Sa.UseSkillGun() end
        elseif L.f.skull then
            GUa.EquipTip("Gun")
            Sa.SpamSkullGuitar(hit)
            if GUa.Dist(hit.Position) < 400 then Sa.UseSkillGun() end
        else
            local root = t:FindFirstChild("RootPart") or hit
            if GUa.Dist(root.Position) < 400 then Sa.AutoUseSkillSeabeast() end
        end
    end

    function L.AttackStep()
        local still = On("leviAttack")
        local folder = workspace:FindFirstChild("SeaBeasts")
        if not folder then return end
        if L.f.multi then
            local seg = MultiSeg(folder, 2) or MultiSeg(folder, 3) or MultiSeg(folder, 4)
            if seg then
                repeat
                    task.wait()
                    if not seg.Parent then break end
                    if not seg:FindFirstChild("Tinhdamage") then
                        local v = Instance.new("IntValue")
                        v.Name = "Tinhdamage"
                        v.Parent = seg
                    end
                    local d = DamageDelta()
                    if d > 0 and seg.Tinhdamage.Value < L.damage then
                        seg.Tinhdamage.Value = seg.Tinhdamage.Value + math.floor(d)
                    end
                    pcall(HitLeviathan, seg)
                until not seg.Parent or seg.Health.Value == 0 or not still()
                    or (seg:FindFirstChild("Tinhdamage") and seg.Tinhdamage.Value >= L.damage)
                return
            end
        end
        local target = Detect(folder, 2) or Detect(folder, 3) or Detect(folder, 4) or Detect(folder)
        if not target then return end
        repeat
            task.wait()
            if not target.Parent then break end
            pcall(HitLeviathan, target)
        until not target.Parent or target.Health.Value == 0 or not still()
            or (L.f.multi and (MultiSeg(folder, 2) or MultiSeg(folder, 3) or MultiSeg(folder, 4)))
    end

    -- ======================= Frozen Heart (Shoot Heart) =======================
    local function HeartBoat()
        local name = L.f.useOwn and lp.Name or L.heartOwner
        return BoatOf(name)
    end
    function L.HeartStep()
        local map = workspace:FindFirstChild("Map")
        local heart = map and map:FindFirstChild("FrozenHeart")
        if not heart then return end
        local inside, cube = heart:FindFirstChild("Inside"), heart:FindFirstChild("Cube")
        if not inside or not cube then return end
        if inside:GetAttribute("Harpooned") then
            Say("heartDone", "Leviathan heart shot")
            task.wait(5)
            return
        end
        local boat = HeartBoat()
        if not boat or not boat:FindFirstChild("VehicleSeat") then
            Say("heartBoat", "Beast Hunter boat not found (select the boat owner or turn on Use Your Boat)")
            return
        end
        pcall(S().SetBoatNoclip, boat, true)
        local seat = boat.VehicleSeat
        local target = CFrame.new(cube.Position.X, boat.WorldPivot.Y, cube.Position.Z) * CFrame.new(0, 0, 300)
        local hum = GU().Hum()
        if (target.Position - seat.Position).Magnitude > 5 then
            if hum and hum.SeatPart and hum.SeatPart.Name == "VehicleSeat" then
                local dur = math.max((target.Position - seat.Position).Magnitude / 150, 0.1)
                local tween = TweenService:Create(seat, TweenInfo.new(dur, Enum.EasingStyle.Quad), { CFrame = target })
                tween:Play()
                tween.Completed:Wait()
                task.wait(1)
                -- quay mũi thuyền về phía tim
                pcall(function()
                    local p = boat.PrimaryPart.Position
                    boat:SetPrimaryPartCFrame(CFrame.lookAt(p, Vector3.new(inside.Position.X, p.Y, inside.Position.Z)))
                end)
            else
                BnnToTarget(seat.CFrame)
            end
        else
            local harpoon = boat:FindFirstChild("Harpoon")
            if hum and hum.SeatPart and hum.SeatPart.Parent and hum.SeatPart.Parent.Name == "Harpoon" then
                pcall(function()
                    CommF:InvokeServer("FireHarpoon", 0.7853981633974483, 4.434257329397837e-4, harpoon, workspace:GetServerTimeNow())
                end)
            elseif harpoon and harpoon:FindFirstChild("Seat") then
                BnnToTarget(harpoon.Seat.CFrame)
            end
        end
    end

    -- ======================= Frozen Dimension =======================
    function L.TeleportFD()
        if not FrozenDimension() then return end
        local npc = GU().FindNpc("Frozen Watcher")
        if npc then BnnToTarget(npc.HumanoidRootPart.CFrame) end
    end
    function L.TweenBoatFD()
        if not FrozenDimension() then return end
        local boat = SittingBoat()
        local npc = GU().FindNpc("Frozen Watcher")
        if not boat or not npc then return end
        local seat = boat.VehicleSeat
        local target = CFrame.new(npc.HumanoidRootPart.Position.X, seat.Position.Y, npc.HumanoidRootPart.Position.Z)
        S().ManageTween(seat, target, 350, "TweenBoatToFrozen")
        pcall(S().SetBoatNoclip, boat, true)
    end

    -- ======================= Drive Boat To Tiki / Hydra =======================
    local TIKI_POINTS = {
        Vector3.new(7415.83251953125, 24.0008487701416, -6664.6826171875),
        Vector3.new(-4703.16015625, 24.000019073486328, -7.822202682495117),
        Vector3.new(-8762.3310546875, 23.99974822998047, -452.2586669921875),
        Vector3.new(-15018.0634765625, 23.999053955078125, 199.0315399169922),
        Vector3.new(-16065.728515625, 23.9991512298584, 421.8982238769531),
    }
    local HYDRA_POINTS = {
        Vector3.new(7415.83251953125, 24.0008487701416, -6664.6826171875),
        Vector3.new(1162.8353271484375, 24.00018882751465, -1825.8121337890625),
        Vector3.new(2517.887451171875, 24.000118255615234, 5109.43115234375),
        Vector3.new(5172.72607421875, 23.999813079833984, 3893.62451171875),
        Vector3.new(5203.80908203125, 24.001039505004883, 2013.0904541015625),
    }
    -- góc lệch (độ) giữa hướng mũi thuyền và điểm đích
    local function AngleTo(boat, pos)
        local cf = boat.PrimaryPart.CFrame
        local look = (cf.LookVector * Vector3.new(1, 0, 1)).Unit
        local dir = ((pos - cf.Position) * Vector3.new(1, 0, 1)).Unit
        local angle = math.deg(math.acos(math.clamp(look:Dot(dir), -1, 1)))
        return look:Cross(dir).Y < 0 and -angle or angle
    end
    local function FaceTo(boat, pos)
        local p = boat.PrimaryPart.Position
        boat:SetPrimaryPartCFrame(CFrame.lookAt(p, Vector3.new(pos.X, p.Y, pos.Z)))
    end
    function L.Drive(points, which)
        for _, point in ipairs(points) do
            while L.drive == which and not Window.Destroyed do
                task.wait(0.05)
                local boat = SittingBoat()
                if not boat then return end
                local prim = boat.PrimaryPart
                if (prim.Position - point).Magnitude < 10 then
                    prim.ThrottleFloat = 0
                    prim.Throttle = 0
                    break
                end
                task.spawn(function()
                    boat.VehicleSeat.MaxSpeed = L.driveSpeed
                    pcall(S().SetBoatNoclip, boat, true)
                end)
                if math.abs(AngleTo(boat, point)) > 5 then
                    FaceTo(boat, point)
                    prim.ThrottleFloat = 0
                    prim.Throttle = 0
                else
                    prim.ThrottleFloat = 1
                    prim.Throttle = 1
                end
            end
            if L.drive ~= which then return end
        end
        if L.drive == which then
            L.drive = nil
            if L.driveToggles and L.driveToggles[which] then pcall(function() L.driveToggles[which]:Set(false) end) end
        end
    end
    function L.StartDrive(points, which, on)
        if on then
            L.drive = which
            task.spawn(function() pcall(L.Drive, points, which) end)
        elseif L.drive == which then
            L.drive = nil
        end
    end

    -- ======================= Đăng ký vòng lặp =======================
    L.defs = {
        leviSpy     = { interval = 5,    fn = function() L.AutoBuySpy() end },
        leviFind    = { interval = 0.05, fn = function() L.FindStep() end },
        leviStart   = { interval = 2.5,  fn = function() L.StartStep() end },
        leviDestroy = { interval = 0.1,  fn = function() L.DestroyIdk() end },
        leviMulti   = { interval = 0.1,  fn = function() L.MultiStep() end },
        leviAttack  = { interval = 0.1,  fn = function() L.AttackStep() end },
        leviHeart   = { interval = 0.1,  fn = function() L.HeartStep() end },
        leviTpFD    = { interval = 0.1,  fn = function() L.TeleportFD() end },
        leviTweenFD = { interval = 0.1,  fn = function() L.TweenBoatFD() end },
    }
    local function Flag(key)
        return function(on)
            local d = L.defs[key]
            if d then PhongGU.Loop(key, on == true, d.interval, d.fn) end
        end
    end
    local function Set(name)
        return function(on) L.f[name] = on == true end
    end

    -- ---------- Hộp chọn người chơi + nút làm mới (PhongUI không có API làm mới danh sách) ----------
    local CoreGui = game:GetService("CoreGui")
    local function PlayerNames()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp then table.insert(list, p.Name) end
        end
        table.sort(list)
        return list
    end
    local function FindBoxHolder(title)
        local roots = {}
        pcall(function() if gethui then table.insert(roots, gethui()) end end)
        table.insert(roots, CoreGui)
        table.insert(roots, lp:FindFirstChildOfClass("PlayerGui"))
        for _, root in ipairs(roots) do
            for _, d in ipairs(root:GetDescendants()) do
                if d.Name == "SelectionBox" and d:IsA("Frame") then
                    local header = d:FindFirstChild("SelectionHeader")
                    if header then
                        for _, t in ipairs(header:GetDescendants()) do
                            if t:IsA("TextLabel") and t.Text == title then return d end
                        end
                    end
                end
            end
        end
        return nil
    end
    local function PlayerBox(section, title, onPick)
        local function build()
            return section:CreateSelectionBox({
                Name = title, Options = PlayerNames(), Placeholder = title, Height = 130,
                Callback = function(o) onPick(o) end,
            })
        end
        build()
        local function addButton()
            local function run()
                local old = FindBoxHolder(title)
                if not old then
                    Say("refresh_" .. title, "Could not find box " .. title .. " to refresh")
                    return
                end
                local order = old.LayoutOrder
                old.Name = "SelectionBoxOld"
                build()
                local new = FindBoxHolder(title)
                if new then new.LayoutOrder = order end
                old:Destroy()
            end
            local made = false
            if type(section.CreateActionButton) == "function" then
                made = pcall(function()
                    section:CreateActionButton({ Name = "Refresh Player", Callback = run, Height = 30, ButtonWidth = 72, ButtonHeight = 22, TextSize = 11 })
                end)
            end
            if not made then section:CreateButton({ Name = "Refresh Player", Callback = run }) end
        end
        addButton()
    end
    local function Button(section, name, fn)
        local function run()
            local ok, err = pcall(fn)
            if not ok then Say("btn_" .. name, name .. ": error " .. tostring(err)) end
        end
        local made = false
        if type(section.CreateActionButton) == "function" then
            made = pcall(function()
                section:CreateActionButton({ Name = name, Callback = run, Height = 30, ButtonWidth = 72, ButtonHeight = 22, TextSize = 11 })
            end)
        end
        if not made then section:CreateButton({ Name = name, Callback = run }) end
    end

    -- ======================= UI =======================
    local Ev = LeviathanTab:CreateSection("Leviathan Event")
    Button(Ev, "Buy Spy", L.BuySpy)
    Button(Ev, "Teleport your boat to current Position", L.TeleportBoatHere)
    Ev:CreateToggle({ Name = "Auto Buy Spy", Default = false, Callback = Flag("leviSpy") })
    Ev:CreateToggle({ Name = "Auto Buy Boat Beast Hunter", Default = false, Callback = Set("buyBH") })
    PlayerBox(Ev, "Select Owner Boat Find Leviathan", function(o) L.owner = o end)
    Ev:CreateToggle({ Name = "Multi Find Leviathan", Default = false, Callback = Flag("leviMulti") })
    Ev:CreateToggle({ Name = "Auto Find Leviathan", Default = false, Callback = Flag("leviFind") })
    Ev:CreateToggle({ Name = "Auto Start Leviathan", Default = false, Callback = Flag("leviStart") })
    Ev:CreateToggle({ Name = "Auto Destroy IDK", Default = false, Callback = Flag("leviDestroy") })
    Ev:CreateToggle({ Name = "Auto Attack Leviathan", Default = false, Callback = Flag("leviAttack") })
    Ev:CreateToggle({
        Name = "Attack Multi Segments Leviathan", Default = false,
        Callback = function(on)
            L.f.multi = on == true
            if on and not PhongGU.on.leviAttack then
                Window:Notify({ Title = "PhongdzHub", Content = "Turn on Auto Attack Leviathan too.", Duration = 4 })
            end
        end,
    })
    Ev:CreateSlider({
        Name = "Value Damage Multi Segments", Min = 0, Max = 1000000, Default = 30000,
        Callback = function(v) L.damage = math.floor(tonumber(v) or 30000) end,
    })
    Ev:CreateToggle({ Name = "Use Click M1 Fruit Leviathan", Default = false, Callback = Set("fruit") })
    Ev:CreateToggle({ Name = "Use Click M1 Skull Guitar Leviathan", Default = false, Callback = Set("skull") })
    Ev:CreateToggle({ Name = "Auto Change Dragonstorm With Kill Leviathan", Default = false, Callback = Set("dsKill") })

    local Heart = LeviathanTab:CreateSection("Frozen Heart")
    PlayerBox(Heart, "Select Owner Boat Beast Hunter Shoot Heart", function(o) L.heartOwner = o end)
    Heart:CreateToggle({ Name = "Use Your Boat Beast Hunter", Default = false, Callback = Set("useOwn") })
    Heart:CreateToggle({ Name = "Auto Fire Shoot Heart Leviathan", Default = false, Callback = Flag("leviHeart") })

    local FD = LeviathanTab:CreateSection("Frozen Dimension")
    FD:CreateToggle({ Name = "Teleport Frozen Dimension", Default = false, Callback = Flag("leviTpFD") })
    FD:CreateToggle({ Name = "Tween Boat To Frozen Dimension", Default = false, Callback = Flag("leviTweenFD") })

    local Drive = LeviathanTab:CreateSection("Drive Boat")
    Drive:CreateSlider({
        Name = "Speed Boat Auto Drive", Min = 0, Max = 500, Default = 300,
        Callback = function(v) L.driveSpeed = math.floor(tonumber(v) or 300) end,
    })
    L.driveToggles = {}
    L.driveToggles.tiki = Drive:CreateToggle({
        Name = "Drive Boat To Tiki", Default = false,
        Callback = function(on) L.StartDrive(TIKI_POINTS, "tiki", on == true) end,
    })
    L.driveToggles.hydra = Drive:CreateToggle({
        Name = "Drive Boat To Hydra", Default = false,
        Callback = function(on) L.StartDrive(HYDRA_POINTS, "hydra", on == true) end,
    })
end

-- =====================================================
-- TAB: VOLCANO EVENT — port từ Banana Cat (DevxBananaCat) và đối chiếu Vxeze, event Prehistoric Island
--   Settings Volcano  19369-19406  Select Weapon Kill Golem / Select Weapons Fix Lava / Select Method Kill Golem (+ Fix Volcano Safe)
--   Farming Volcano   19407-19925  Auto Crafting Volcanic Magnet, Auto Find Prehistoric Island, Auto Event Prehistoric Island,
--                                  Auto Collect Bone, Auto Collect Egg
--   Hàm phụ           14855-15014 (DetectRockVolcano, DetectGolem, DetectLava, DeleteLava, DetectPositionVolcano, CheckPosnearRock, bảng X),
--                     9910-9962 (DetectTree, DetectEmberTemplate), 6160 (ClickM1Volcano), 10862 (KillRaidEnemy)
-- Chưa port (để sau): section "Fully Volcano" và hai công tắc "Ignore ... [ Fully ]" đi kèm.
-- Chưa port: Webhook Find Prehistoric Island (vxeze), Auto Tween To Prehistoric Island / Auto Fix Volcano (banana chỉ có nhãn "Recovered").
-- Khác bản gốc:
--   * Gate Sea 3 như vxeze ("Only works in Sea 3"); bật ngoài Sea 3 thì báo và tự tắt công tắc.
--   * Bay bằng BnnToTarget; boat dùng lại hàm của tab Sea Event qua bảng PhongSea (CheckBoat, ManageTween, ...).
--   * Gắn cờ "Ignored" bằng bảng theo dõi riêng, không tạo IntValue trong object của game.
--   * Bấm skill dùng SkillApi của hub (tab Hold and Select Skill) thay cho CheckCDSkillTransformation + holdskill.
--   * Điểm ngắm skill đặt qua getgenv().AimPos (hook của SkillApi), không dùng G.Hit/G.Target.
--   * Kho đồ đọc qua PhongGU.Inventory (tab Get and Upgrade Items).
--   * Mô tả dưới công tắc hiển thị bằng nhãn nhỏ; cài đặt lưu qua PhongSave.
--   * Các công tắc chạy vòng riêng và cùng gọi BnnToTarget như banana: bật nhiều cái một lúc thì chúng giành nhau vị trí.
-- Bọc trong do ... end để không ăn thêm biến local của file chính.
-- =====================================================
do
    local Workspace = workspace
    local RS        = game:GetService("ReplicatedStorage")
    local SEA3_IDS  = { 7449423635, 100117331123089 }

    local VE = {
        golemWeapon = "Melee", golemMethod = "Click M1", lavaWeapons = {}, fixSafe = false,
        craft = false, find = false, event = false, bone = false, egg = false,
        quest = nil,         -- getgenv().QuestHunterDragon của banana: chữ mô tả quest Dragon Hunter đang chạy
        gotoSkull = false,   -- biến b của banana: vừa sửa xong đá lửa → bay về Skull
        safeIdx = 1,         -- biến s của banana: điểm dừng kế tiếp của Fix Volcano Safe
        ignSpawn = {},       -- spawn part đã ghé mà không thấy mob
        ignTree = {},        -- cây đã đánh (Ignored của banana)
        ignEmber = {},       -- EmberTemplate đã nhặt
        toggles = {},
    }

    -- Bảng X của banana (14990-15014): độ cao Y của đá lửa → vị trí đứng sửa so với đá
    local ROCK_OFFSET = {
        [273] = CFrame.new(40, 0, 0),  [286] = CFrame.new(40, 0, 0),  [246] = CFrame.new(0, -40, 0),
        [486] = CFrame.new(40, 0, 0),  [364] = CFrame.new(40, 0, 0),  [682] = CFrame.new(0, 0, -40),
        [490] = CFrame.new(0, 40, 0),  [691] = CFrame.new(40, 0, 0),  [502] = CFrame.new(-40, 0, 0),
        [256] = CFrame.new(-40, 0, 0), [290] = CFrame.new(0, 40, 0),  [427] = CFrame.new(0, 40, 0),
        [692] = CFrame.new(0, 0, 40),  [316] = CFrame.new(0, 40, 0),  [481] = CFrame.new(0, 40, 0),
        [594] = CFrame.new(0, 40, 0),  [649] = CFrame.new(40, 0, 0),  [285] = CFrame.new(0, -40, 0),
        [250] = CFrame.new(0, 40, 0),  [454] = CFrame.new(-40, 0, 0),
    }

    -- ---------- Hàm dùng chung ----------
    local function Notify(text)
        pcall(function() Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 4 }) end)
    end

    local warnedAt = {}
    local function WarnOnce(key, text)
        if warnedAt[key] and tick() - warnedAt[key] < 15 then return end
        warnedAt[key] = tick()
        Notify(text)
    end

    local function InSea3() return table.find(SEA3_IDS, game.PlaceId) ~= nil end
    local function Island() return Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("PrehistoricIsland") end
    local function Hrp()
        local c = lp.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end
    local function Dist(pos)
        local hrp = Hrp()
        if not hrp or not pos then return math.huge end
        return (hrp.Position - pos).Magnitude
    end
    local function Alive(m)
        if not m or not m.Parent then return false end
        local h = m:FindFirstChildWhichIsA("Humanoid")
        return h ~= nil and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") ~= nil
    end

    -- CheckCountItem / CheckItemInventory của banana, đọc kho qua PhongGU (xuất từ tab Get and Upgrade Items)
    local function ItemCount(name)
        local ok, n = pcall(function() return PhongGU.Inventory()[name] or 0 end)
        return ok and n or 0
    end
    local function FindNpc(name)
        local ok, npc = pcall(function() return PhongGU.FindNpc(name) end)
        return ok and npc or nil
    end

    local function RunLoop(key, interval, fn)
        if VE.running == nil then VE.running = {} end
        if not VE[key] or VE.running[key] then return end
        VE.running[key] = true
        task.spawn(function()
            local lastErr
            while VE[key] and not Window.Destroyed do
                local ok, err = pcall(fn)
                if not ok and lastErr ~= tostring(err) then
                    lastErr = tostring(err)
                    warn("[Volcano] " .. key .. ": " .. lastErr)
                end
                task.wait(interval)
            end
            VE.running[key] = nil
        end)
    end

    local function TurnOff(key)
        VE[key] = false
        pcall(function() VE.toggles[key]:Set(false) end)
    end

    -- Bật ngoài Sea 3 thì báo và tự tắt công tắc (vxeze: "Only works in Sea 3")
    local function Gate(key, label)
        if InSea3() then return true end
        Notify(label .. ": only runs in Sea 3")
        VE[key] = false
        task.defer(function() pcall(function() VE.toggles[key]:Set(false) end) end)
        return false
    end

    local function StopMoving()
        if not (VE.craft or VE.find or VE.event or VE.bone or VE.egg) then
            if PhongSea then pcall(PhongSea.StopAllBoatTweens) end
            pcall(CancelFlight)
        end
    end

    -- ---------- Đánh quái ----------
    local function Fight(mob, stillOn)
        repeat
            task.wait()
            if not Alive(mob) then break end
            SizePart(mob)
            pcall(BringMob, mob)
            ClickM1(mob)
            BnnToTarget(mob.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
        until not Alive(mob) or Window.Destroyed or (stillOn and not stillOn())
    end

    -- Tìm mob theo tên; không có thì bay lên spawn point gần nhất (TeleportSpawnMob). Luôn trả true = đã xử lý nhịp này.
    local function HuntMob(names, stillOn)
        local mob = FindNearestMob(names)
        if mob then
            Fight(mob, stillOn)
            return true
        end
        local hrp = Hrp()
        if not hrp then return true end
        local bestPart, bestDist, total = nil, math.huge, 0
        for _, name in ipairs(names) do
            local part, count = FindSpawnPart(name, hrp.Position, VE.ignSpawn)
            total = total + count
            if part then
                local d = (part.Position - hrp.Position).Magnitude
                if d < bestDist then bestPart, bestDist = part, d end
            end
        end
        if bestPart then
            if bestDist <= 100 then
                VE.ignSpawn[bestPart] = true
                task.wait(0.25)
            else
                BnnToTarget(bestPart.CFrame * CFrame.new(0, 60, 0))
            end
        elseif total > 0 then
            VE.ignSpawn = {}
            task.wait(0.5)
        else
            task.wait(1)
        end
        return true
    end

    -- ---------- Skill (AutoUseSkillFixLava / AutoAllSkill) ----------
    local SKILL_EQUIP_ORDER = { "Melee", "Sword", "Blox Fruit", "Gun" }
    local SKILL_READY_ORDER = { "Melee", "Sword", "Gun", "Blox Fruit" }

    -- tipSet = { Melee = true, Sword = true, ... }. Vũ khí chưa có khung skill thì equip để game tạo, xong nhịp;
    -- rồi cầm vũ khí đầu tiên có phím đã chọn đang sẵn sàng và bấm.
    local function UseSkills(tipSet)
        local char = lp.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local main = lp.PlayerGui:FindFirstChild("Main")
        local skills = main and main:FindFirstChild("Skills")
        if not skills then return end

        local tools = {}
        for tip in pairs(tipSet) do tools[tip] = NameWeapon(tip) end

        for _, tip in ipairs(SKILL_EQUIP_ORDER) do
            local tool = tools[tip]
            if tool and not skills:FindFirstChild(tool.Name) then
                pcall(function() hum:EquipTool(tool) end)
                return
            end
        end
        for _, tip in ipairs(SKILL_READY_ORDER) do
            local tool = tools[tip]
            local key = tool and SkillApi.FindReadyKey and SkillApi.FindReadyKey(tool, true)
            if key then
                if tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
                if tool.Parent == char then SkillApi.PressAsync(key, tip) end
                return
            end
        end
    end

    local ALL_TIPS = { Melee = true, Sword = true, ["Blox Fruit"] = true, Gun = true }

    local function AimAt(cf)
        local env = getgenv()
        env.AimPos = cf
        env.PhongAimUntil = tick() + 0.5
        pcall(SkillApi.EnsureAimHook)
    end

    -- ---------- Auto Crafting Volcanic Magnet ----------
    -- DetectTree (9910-9945): cây của quest "trees" ở khu Waterfall
    local function DetectTree()
        local map = Workspace:FindFirstChild("Map")
        local waterfall = map and map:FindFirstChild("Waterfall")
        local island = waterfall and waterfall:FindFirstChild("IslandModel")
        if not island then
            BnnToTarget(CFrame.new(5251.900390625, 17.18115234375, 453.6025390625))
            return nil
        end
        local function Search(parent)
            for _, c in ipairs(parent:GetChildren()) do
                if c:IsA("Model") and not VE.ignTree[c] and c.Name == "Tree"
                    and not c:GetAttribute("AlreadyDestroyedClient")
                    and c:FindFirstChild("Group")
                    and (c.Group:FindFirstChild("Meshes/bambootree") or c.Group:FindFirstChild("Meshes/plant1_Icosphere"))
                    and not Workspace:FindFirstChild("EmberTemplate") then
                    return c
                end
                local found = Search(c)
                if found then return found end
            end
            return nil
        end
        local tree = Search(island)
        if not tree then VE.ignTree = {} end -- hết cây chưa đánh → xoá cờ Ignored như banana
        return tree
    end

    -- DetectEmberTemplate (9950-9961)
    local function DetectEmber()
        for _, o in ipairs(Workspace:GetChildren()) do
            if o.Name == "EmberTemplate" and not VE.ignEmber[o] and o:FindFirstChild("Part") and o.Part.Position.Y > -100 then
                return o
            end
        end
        return nil
    end

    local function DragonHunterStep(isOn)
        isOn = isOn or function() return VE.craft end
        local npc = FindNpc("Dragon Hunter")
        if not npc then
            WarnOnce("noDragonHunter", "Dragon Hunter NPC not found")
            task.wait(1)
            return
        end
        if not VE.quest then
            if Dist(npc.HumanoidRootPart.Position) > 8 then
                BnnToTarget(npc.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
            else
                local rf = RS.Modules.Net:WaitForChild("RF/DragonHunter")
                local check = rf:InvokeServer({ Context = "Check" })
                if not check or not check.Text then
                    local req = rf:InvokeServer({ Context = "RequestQuest" })
                    VE.quest = req and req.Text or nil
                else
                    VE.quest = check.Text
                end
            end
            return
        end

        local ember = DetectEmber()
        if ember then
            VE.ignEmber[ember] = true
            repeat
                task.wait()
                BnnToTarget(ember.Part.CFrame)
            until not ember or not ember.Parent or not isOn() or Window.Destroyed
            return
        end

        local quest = VE.quest
        if string.find(quest, "Hydra Enforcers") then
            HuntMob({ "Hydra Enforcer" }, isOn)
        elseif string.find(quest, "Venomous Assailants") then
            HuntMob({ "Venomous Assailant" }, isOn)
        elseif string.find(quest, "trees") then
            local tree = DetectTree()
            if tree then
                VE.ignTree[tree] = true
                local started = tick()
                repeat
                    task.wait()
                    local pivot = tree.WorldPivot
                    if Dist(pivot.Position) < 50 then UseSkills(ALL_TIPS) end
                    if tree:FindFirstChild("Meshes/plant1_Icosphere", true) then
                        BnnToTarget(pivot)
                        AimAt(pivot)
                    else
                        BnnToTarget(CFrame.new((pivot * CFrame.new(5, -20, 0)).Position))
                        AimAt(CFrame.new((pivot * CFrame.new(0, -20, 0)).Position))
                    end
                until not tree.Parent or not isOn() or Window.Destroyed
                    or tree:GetAttribute("AlreadyDestroyedClient") or tick() - started >= 15
            end
        end
    end

    PhongVolcano = { DragonHunterStep = DragonHunterStep, VE = VE } -- dùng chung với tab Farming Other

    local function CraftStep()
        if ItemCount("Volcanic Magnet") > 0 then
            Notify("Done Craft Volcanic Magnet")
            TurnOff("craft")
            return
        end
        if ItemCount("Scrap Metal") < 10 then
            HuntMob({ "Jungle Pirate" }, function() return VE.craft end)
        elseif ItemCount("Blaze Ember") < 15 then
            DragonHunterStep()
        else
            pcall(function()
                RS.Modules.Net:FindFirstChild("RF/Craft"):InvokeServer("Craft", "Volcanic Magnet", 1, {})
            end)
            task.wait(2)
        end
    end

    -- Quest Dragon Hunter xong thì game báo "Head back to the Dojo..." → xoá quest đang nhớ (banana 9889-9898)
    task.spawn(function()
        pcall(function()
            local notes = lp.PlayerGui:WaitForChild("Notifications", 30)
            if not notes then return end
            notes.ChildAdded:Connect(function(child)
                if child.Name ~= "NotificationTemplate" then return end
                local label = child:WaitForChild("TranslateMe", 5)
                if label and label.Text == "Head back to the Dojo to complete more tasks." then
                    VE.quest = nil
                end
            end)
        end)
    end)

    -- ---------- Auto Find Prehistoric Island ----------
    local function FindStep()
        local S = PhongSea
        if not S then
            WarnOnce("noSea", "Auto Find needs the Sea Event tab (boat functions) but it failed to load")
            task.wait(1)
            return
        end

        if Island() or IsRaidTimerVisible() then
            S.StopAllBoatTweens()
            Notify("Prehistoric Island Spawned")
            TurnOff("find")
            task.wait(5)
            return
        end

        local boat = S.CheckBoat()
        local hrp  = Hrp()
        local hum  = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end

        if not boat or lp:DistanceFromCharacter(boat.VehicleSeat.Position) >= 4000 then
            if (S.TIKI_SPOT.Position - hrp.Position).Magnitude > 8 then
                if (S.TIKI_SPOT.Position - hrp.Position).Magnitude > 1000 and lp.Data.LastSpawnPoint.Value == "Tiki" then
                    hum.Health = 0
                    return
                end
                S.Fly(S.TIKI_SPOT)
            else
                pcall(function() CommF:InvokeServer("BuyBoat", "PirateBrigade") end)
                task.wait(3)
            end
        elseif hum.Sit then
            local SE = S.SE
            local farTarget  = CFrame.new(-118834.515625, 160, -78.9505844116211) * CFrame.new(0, 0, 99999999)
            local backTarget = CFrame.new(-32975.9921875, 160, 25963.7109375)
            local goingBack = SE.backOver10km and S.DistanceToNearestIsland() >= 12000
            repeat
                task.wait(0.5)
                S.SetBoatNoclip(boat, true)
                if SE.backOver10km then
                    local d = S.DistanceToNearestIsland()
                    if d >= 10000 then goingBack = true elseif d <= 4800 then goingBack = false end
                    if goingBack then S.ManageTween(boat.VehicleSeat, backTarget, SE.tweenSpeed, "TweenBoatBack") end
                end
                if not goingBack or not SE.backOver10km then
                    S.ManageTween(boat.VehicleSeat, farTarget, SE.tweenSpeed, "TweenBoat")
                end
            until not VE.find or not S.IsSitting() or Island() or Window.Destroyed
            S.StopAllBoatTweens()
        else
            S.StopAllBoatTweens()
            S.Fly(boat.VehicleSeat.CFrame)
        end
    end

    -- ---------- Auto Event Prehistoric Island ----------
    local function DetectLava(isl)
        for _, d in ipairs(isl:GetDescendants()) do
            if d.Name == "TouchInterest" and d.Parent.Name ~= "TrialTeleport" then return true end
        end
        return false
    end

    local function DetectGolem()
        local enemies = Workspace:FindFirstChild("Enemies")
        if not enemies then return nil end
        for _, m in ipairs(enemies:GetChildren()) do
            if m.Name == "Lava Golem" and Alive(m) and lp:DistanceFromCharacter(m.HumanoidRootPart.Position) <= 1500 then
                return m
            end
        end
        return nil
    end

    local function SpecsOn(rock)
        local ok, on = pcall(function() return rock.VFXLayer.Specs.Enabled end)
        return ok and on == true
    end

    -- DetectRockVolcano: đá lửa đang cháy gần nhất
    local function DetectRock(isl)
        local rocks = isl.Core:FindFirstChild("VolcanoRocks")
        if not rocks then return nil end
        local best, bestDist = nil, math.huge
        for _, r in ipairs(rocks:GetChildren()) do
            if r.Name == "Rock" and SpecsOn(r) then
                local d = lp:DistanceFromCharacter(r.WorldPivot.Position)
                if d < bestDist then best, bestDist = r, d end
            end
        end
        return best
    end

    -- DetectPositionVolcano (14945-14972): 7 điểm dừng quanh núi, nhận ra bằng MeshId + độ cao Y
    local VOLCANO_POINTS = {
        { id = "rbxassetid://87519803677536",  y = 293, slot = 2 },
        { id = "rbxassetid://9664674474",      y = 234, slot = 3 },
        { id = "rbxassetid://14130842310",     y = 266, slot = 4 },
        { id = "rbxassetid://15672470777",     y = 86,  slot = 5 },
        { id = "rbxassetid://5159878936",      y = 261, slot = 6 },
        { id = "rbxassetid://138849514693209", y = 242, slot = 7 },
        { id = "rbxassetid://87519803677536",  y = 279, slot = 8 },
    }
    local function DetectPositionVolcano(isl)
        local pts = { isl.Core.PrehistoricRelic.Skull.Position }
        for _, d in ipairs(isl:GetDescendants()) do
            if d:IsA("MeshPart") then
                local fy = math.floor(d.Position.Y)
                for _, p in ipairs(VOLCANO_POINTS) do
                    if d.MeshId == p.id and fy == p.y then pts[p.slot] = d.Position end
                end
            end
        end
        return pts
    end

    -- CheckPosnearRock (14975-14988): điểm gần nhất theo mặt phẳng XZ → (điểm, chỉ số)
    local function NearestPoint(pts, pos)
        local best, bestIdx, bestDist = nil, 0, math.huge
        for i, p in pairs(pts) do
            local d = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(p.X, 0, p.Z)).Magnitude
            if d < bestDist then best, bestIdx, bestDist = p, i, d end
        end
        return best, bestIdx
    end

    local function ClickVolcano(mob, wide)
        if not Alive(mob) then return end
        local tip  = VE.golemWeapon or "Melee"
        local char = lp.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        local tool = NameWeapon(tip)
        if tool and hum and tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
        if tip == "Blox Fruit" and UseFruitM1(mob) then return end
        AttackFunction(wide and 80 or 30)
    end

    local function KillGolem(golem)
        repeat
            task.wait()
            if not Alive(golem) then break end
            BnnToTarget(golem.HumanoidRootPart.CFrame * CFrame.new(0, 20, 7))
            if VE.golemMethod == "Instant Kill [ Risk and can bug no die mob ]" then
                if lp:DistanceFromCharacter(golem.HumanoidRootPart.Position) < 50 then
                    local enemies = Workspace:FindFirstChild("Enemies")
                    for _, m in ipairs(enemies and enemies:GetChildren() or {}) do
                        if Alive(m) then
                            local h = m:FindFirstChildOfClass("Humanoid")
                            if h then h:ChangeState(Enum.HumanoidStateType.Dead) end
                        end
                    end
                end
            else
                ClickVolcano(golem)
            end
            -- Kill Aura Only Volcano + Time Delay Kill (tab Setting Farm, cờ nằm ở getgenv().PhongSF)
            local SF, env = getgenv().PhongSF, getgenv()
            if SF and SF.killAuraOnlyRaid and not env.KillMobRaid then
                env.KillMobRaid = true
                local h = golem:FindFirstChildOfClass("Humanoid")
                if h then h:ChangeState(Enum.HumanoidStateType.Dead) end
                task.delay(tonumber(SF.delayKill) or 5, function() env.KillMobRaid = false end)
            end
        until not Alive(golem) or not VE.event or Window.Destroyed
    end

    local function FixRock(rock)
        local offset = ROCK_OFFSET[math.floor(rock.WorldPivot.Position.Y)] or CFrame.new(40, 0, 0)
        repeat
            task.wait()
            local stand = rock.WorldPivot * offset
            if lp:DistanceFromCharacter(stand.Position) > 8 then BnnToTarget(stand) end
            if lp:DistanceFromCharacter(rock.WorldPivot.Position) < 100 then UseSkills(VE.lavaWeapons) end
            AimAt(rock.WorldPivot)
        until not rock.Parent or not VE.event or not SpecsOn(rock) or DetectGolem() or Window.Destroyed
        if not DetectGolem() then VE.gotoSkull = true end
    end

    local function EventStep()
        local isl = Island()
        if not isl then return end
        local core = isl:FindFirstChild("Core")
        if not core then return end

        if lp:GetAttribute("CurrentLocation") ~= "Prehistoric Island" then
            local npc = FindNpc("Fossil Expert")
            if npc then
                BnnToTarget(npc.HumanoidRootPart.CFrame)
                return
            end
        end

        if DetectLava(isl) then
            for _, d in ipairs(isl:GetDescendants()) do
                if d.Name == "TouchInterest" and d.Parent.Name ~= "TrialTeleport" then d:Destroy() end
            end
        end
        local lava = core:FindFirstChild("InteriorLava")
        if lava and #lava:GetChildren() > 0 then
            for _, c in ipairs(lava:GetChildren()) do c:Destroy() end
        end

        if not IsRaidTimerVisible() then
            local prompt = core:FindFirstChild("ActivationPrompt")
            if prompt and prompt:FindFirstChild("ProximityPrompt") then
                BnnToTarget(prompt.CFrame)
                if lp:DistanceFromCharacter(prompt.Position) < 8 then
                    if fireproximityprompt then
                        pcall(fireproximityprompt, prompt.ProximityPrompt, 1)
                    else
                        WarnOnce("noPrompt", "Executor lacks fireproximityprompt, cannot trigger the event")
                    end
                    task.wait(3)
                end
                return
            elseif not prompt and not core:FindFirstChild("FossilExpertSpawn") then
                local npc = FindNpc("Fossil Expert")
                if npc then
                    BnnToTarget(npc.HumanoidRootPart.CFrame)
                    return
                end
            end
            return
        end

        -- Event đang chạy
        if VE.gotoSkull then
            local skull = core.PrehistoricRelic.Skull
            repeat
                task.wait()
                BnnToTarget(skull.CFrame)
            until lp:DistanceFromCharacter(skull.Position) <= 200 or DetectGolem() or DetectRock(isl)
                or not VE.event or Window.Destroyed
            VE.gotoSkull = false
            return
        end

        local golem = DetectGolem()
        if golem then KillGolem(golem) end

        local rock = DetectRock(isl)
        if not rock then return end

        if VE.fixSafe then
            local pts = DetectPositionVolcano(isl)
            local hrp = Hrp()
            if not hrp then return end
            local _, myIdx = NearestPoint(pts, hrp.Position)
            local rockPt = NearestPoint(pts, rock.WorldPivot.Position)
            if rockPt and lp:DistanceFromCharacter(rockPt) >= 400 then
                VE.safeIdx = myIdx + 1
                if myIdx >= 7 then VE.safeIdx = 1 end
                local nextPt = pts[VE.safeIdx] or pts[1]
                BnnToTarget(CFrame.new(nextPt))
                return
            end
            FixRock(rock)
            task.wait(1)
        else
            FixRock(rock)
        end
    end

    -- ---------- Auto Collect Bone / Egg ----------
    local function BoneStep()
        local bone = DetectBone()
        if bone and not IsRaidTimerVisible() then
            local cf = bone:IsA("BasePart") and bone.CFrame or (bone:IsA("Model") and bone:GetPivot())
            if cf then BnnToTarget(cf) end
        end
    end

    local function DetectDragonEgg()
        local isl = Island()
        local folder = isl and isl:FindFirstChild("Core") and isl.Core:FindFirstChild("SpawnedDragonEggs")
        if not folder then return nil end
        for _, e in ipairs(folder:GetChildren()) do
            if e.Name == "DragonEgg" and e:FindFirstChild("Molten") and e.Molten:FindFirstChild("ProximityPrompt") then
                return e
            end
        end
        return nil
    end

    local function EggStep()
        local egg = DetectDragonEgg()
        if not egg then return end
        if DetectBone() and VE.bone then return end -- nhặt xương trước
        BnnToTarget(egg.Molten.CFrame)
        if lp:DistanceFromCharacter(egg.Molten.Position) < 8 and fireproximityprompt then
            pcall(fireproximityprompt, egg.Molten.ProximityPrompt)
        end
    end

    -- ---------- Giao diện ----------
    local function AddToggle(section, key, name, desc, onStart)
        local ctl = section:CreateToggle({
            Name = name, Default = false,
            Callback = function(on)
                VE[key] = on == true
                if VE[key] then
                    if onStart and onStart() == false then return end
                else
                    StopMoving()
                end
            end,
        })
        VE.toggles[key] = ctl
        return ctl
    end

    local SettingSection = VolcanoTab:CreateSection("Settings Volcano")

    SettingSection:CreateSelectionBox({
        Name = "Select Weapon Kill Golem", Options = { "Melee", "Sword", "Blox Fruit" },
        Default = "Melee", Placeholder = "Select Weapon Kill Golem", Height = 110,
        Callback = function(o) if o then VE.golemWeapon = o end end,
    })

    -- Hộp chọn nhiều; thư viện cũ không có thì rơi về các công tắc riêng
    local lavaOptions = { "Melee", "Sword", "Blox Fruit", "Gun" }
    if type(SettingSection.CreateMultiSelectionBox) == "function" then
        SettingSection:CreateMultiSelectionBox({
            Name = "Select Weapons Fix Lava", Options = lavaOptions, Height = 150,
            Callback = function(list)
                local set = {}
                for _, o in ipairs(list) do set[o] = true end
                VE.lavaWeapons = set
            end,
        })
    else
        for _, o in ipairs(lavaOptions) do
            SettingSection:CreateToggle({
                Name = "Select Weapons Fix Lava: " .. o, Default = false,
                Callback = function(on) VE.lavaWeapons[o] = on == true or nil end,
            })
        end
    end

    SettingSection:CreateSelectionBox({
        Name = "Select Method Kill Golem",
        Options = { "Click M1", "Instant Kill [ Risk and can bug no die mob ]" },
        Default = "Click M1", Placeholder = "Select Method Kill Golem", Height = 90,
        Callback = function(o) if o then VE.golemMethod = o end end,
    })

    SettingSection:CreateToggle({
        Name = "Fix Volcano Safe", Default = false,
        Callback = function(on) VE.fixSafe = on == true end,
    })

    local FarmSection = VolcanoTab:CreateSection("Farming Volcano")

    AddToggle(FarmSection, "craft", "Auto Crafting Volcanic Magnet", nil, function()
        if not Gate("craft", "Auto Crafting Volcanic Magnet") then return false end
        RunLoop("craft", 0.1, CraftStep)
    end)

    AddToggle(FarmSection, "find", "Auto Find Prehistoric Island", nil, function()
        if not Gate("find", "Auto Find Prehistoric Island") then return false end
        RunLoop("find", 0.1, FindStep)
    end)

    AddToggle(FarmSection, "event", "Auto Event Prehistoric Island",
        "auto Start Event and Auto kill golem, Auto Fix Volcano", function()
        if not Gate("event", "Auto Event Prehistoric Island") then return false end
        if not next(VE.lavaWeapons) then
            Notify("Select Weapons Fix Lava is not set, the lava fix skill will not be used")
        end
        pcall(SkillApi.EnsureAimHook)
        RunLoop("event", 0.1, EventStep)
    end)

    AddToggle(FarmSection, "bone", "Auto Collect Bone", nil, function()
        RunLoop("bone", 0.03, BoneStep)
    end)

    AddToggle(FarmSection, "egg", "Auto Collect Egg", nil, function()
        RunLoop("egg", 0.03, EggStep)
    end)
end



-- =====================================================
-- TAB: FARMING OTHER — port từ Banana Cat (DevxBananaCat), page "Farming Orther" (8975-10806)
--   Event Easter      8976-9010    Open Easter Shop, Auto Collect Egg Easter
--   Quest Dragon      9481-10090   Auto Quest Dojo Trainer (White/Yellow/Purple/Green/Red), Auto Quest Dragon Hunter
--   Attack All Mobs   9489-9535    Auto Attack All Mob and Boss
--   Berry             10151-10190  Hop Find Berry, Auto Collect Berry
--   Farm Chest        10191-10301  Value Collect Chest to Hop, Auto Chest Hop, Use Method Teleport, Auto Chest
--   Raid Law          10302-10345  Auto Buy Chip and Attack Law
--   Farm Observation  10346-10571  Auto UP Observation V2, Farm Observation, Farm Observation [ Hop Server ]
--   Auto Kill Mob     10572-10686  Select Mob, Kill Mob
--   Auto Boss         10687-10806  Select Boss, Refresh Boss, Kill Boss, Kill All Boss, Hop Server Find Boss
-- Khác bản gốc:
--   * Tên tab viết đúng chính tả "Farming Other" (banana ghi "Farming Orther").
--   * Banana chặn các vòng này bằng cờ StackFarmOther (Stack Farm đang chạy thì nhường). Hub này không có cờ đó nên
--     đọc getgenv().StackFarmOther, mặc định coi là được phép chạy.
--   * Bay bằng BnnToTarget; boat dùng lại hàm của tab Sea Event qua bảng PhongSea; chest dùng PhongGU (tab Get and Upgrade Items).
--   * Quest Dragon Hunter dùng chung hàm với tab Volcano Event (PhongVolcano.DragonHunterStep).
--   * Auto Collect Berry chọn bụi gần nhất thay vì bụi đầu tiên trong danh sách.
--   * Auto Quest Dojo Trainer: đai Purple, nếu chưa có Elite nào thì cứ 10 giây gọi "EliteHunter" để server tạo Elite.
--   * Cờ "Ignored" gắn bằng bảng theo dõi riêng cho spawn part; riêng chest/spawn của Pirates dùng IntValue như bản gốc.
--   * Không có "Webhook" hay phần Fishing: banana để Fishing ở page riêng, vxeze mới gộp chung vào Farming Other.
--   * Cài đặt lưu qua PhongSave (khung bọc ngay sau khi tạo Window).
-- Bọc trong do ... end để không ăn thêm biến local của file chính.
-- =====================================================
do
    local Workspace = workspace
    local RS        = game:GetService("ReplicatedStorage")
    local CS        = game:GetService("CollectionService")
    local Lighting  = game:GetService("Lighting")
    local VIM       = game:GetService("VirtualInputManager")
    local PlayersS  = game:GetService("Players")
    local SEA2_IDS  = { 4442272183, 79091703265657 }
    local SEA3_IDS  = { 7449423635, 100117331123089 }

    local FO = {
        on = {}, toggles = {}, running = {},
        mobs = {}, boss = nil, bossAll = false, bossHop = false,
        berryHop = false, chestHop = 20, chestTp = false, chestHopOn = false, obsHop = false,
        ignSpawn = {}, belt = nil, lastElite = 0, roughOffset = 0, chestCount = 0,
    }

    -- ---------- Hàm dùng chung ----------
    local function Notify(text)
        pcall(function() Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 4 }) end)
    end

    local warnedAt = {}
    local function WarnOnce(key, text, gap)
        if warnedAt[key] and tick() - warnedAt[key] < (gap or 8) then return end
        warnedAt[key] = tick()
        Notify(text)
    end

    local function InSea(ids) return table.find(ids, game.PlaceId) ~= nil end
    local function Hrp()
        local c = lp.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end
    local function Dist(pos)
        local hrp = Hrp()
        if not hrp or not pos then return math.huge end
        return (hrp.Position - pos).Magnitude
    end
    local function Alive(m)
        if not m or not m.Parent then return false end
        local h = m:FindFirstChildWhichIsA("Humanoid")
        return h ~= nil and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") ~= nil
    end
    local function Allowed() return getgenv().StackFarmOther ~= false end
    local function Pivot(i)
        if not i then return nil end
        if i:IsA("Model") then return i:GetPivot() end
        if i:IsA("BasePart") then return i.CFrame end
        return nil
    end
    local function Has(name)
        local ok, r = pcall(function() return PhongGU.HasItem(name) end)
        return ok and r == true
    end
    local function Count(name)
        local ok, n = pcall(function() return PhongGU.Inventory()[name] or 0 end)
        return ok and n or 0
    end
    local function Hop() pcall(function() PhongGU.Hop() end) end
    local function PressKey(code)
        pcall(function()
            VIM:SendKeyEvent(true, code, false, game)
            VIM:SendKeyEvent(false, code, false, game)
        end)
    end

    -- Vòng chạy riêng cho từng công tắc (pcall; lỗi hiện lên màn hình qua PhongGU.A_NotifyOnce)
    local function RunLoop(key, interval, fn)
        if not FO.on[key] or FO.running[key] then return end
        FO.running[key] = true
        task.spawn(function()
            while FO.on[key] and not Window.Destroyed do
                local ok, err = pcall(fn)
                if not ok then
                    pcall(function()
                        PhongGU.A_NotifyOnce("fo_" .. key, "[" .. key .. "] error: " .. string.sub(tostring(err), 1, 160), 8)
                    end)
                    warn("[Farming Other] " .. key .. ": " .. tostring(err))
                    task.wait(1)
                end
                task.wait(interval)
            end
            FO.running[key] = nil
        end)
    end

    local function TurnOff(key)
        FO.on[key] = false
        pcall(function() FO.toggles[key]:Set(false) end)
    end

    local function Gate(key, label, ids, seaName)
        if InSea(ids) then return true end
        Notify(label .. ": only runs in " .. seaName)
        FO.on[key] = false
        task.defer(function() pcall(function() FO.toggles[key]:Set(false) end) end)
        return false
    end

    local function AnyOn()
        for _, v in pairs(FO.on) do if v then return true end end
        return false
    end
    local function StopMoving()
        if not AnyOn() then
            if PhongSea then pcall(PhongSea.StopAllBoatTweens) end
            pcall(CancelFlight)
        end
    end

    -- Vị trí đứng trên đầu mục tiêu: Blox Fruit đứng bên trái như banana, vũ khí khác đứng bên phải
    local function Above()
        local cat = SelectedWeapon and SelectedWeapon:Get() or "Melee"
        return CFrame.new(cat == "Blox Fruit" and -7 or 7, 20, 0)
    end

    -- ---------- Đánh quái ----------
    local function Fight(mob, stillOn, bring)
        repeat
            task.wait()
            if not Alive(mob) then break end
            SizePart(mob)
            if bring then pcall(BringMob, mob) end
            pcall(EquipSelectedWeapon)
            ClickM1(mob)
            BnnToTarget(mob.HumanoidRootPart.CFrame * Above())
        until not Alive(mob) or Window.Destroyed or (stillOn and not stillOn())
    end

    -- spawn part gần nhất của danh sách tên mob chưa bị bỏ qua (DetectPartSpawnMob)
    local function SpawnPart(names)
        local hrp = Hrp()
        if not hrp then return nil, 0 end
        local bestPart, bestDist, total = nil, math.huge, 0
        for _, name in ipairs(names) do
            local part, count = FindSpawnPart(name, hrp.Position, FO.ignSpawn)
            total = total + (count or 0)
            if part then
                local d = (part.Position - hrp.Position).Magnitude
                if d < bestDist then bestPart, bestDist = part, d end
            end
        end
        return bestPart, total, bestDist
    end

    -- Có mob thì đánh; không có thì bay lên spawn point gần nhất. Luôn trả true = đã xử lý nhịp này.
    local function HuntMob(names, stillOn, bring)
        local mob = FindNearestMob(names)
        if mob then
            Fight(mob, stillOn, bring ~= false)
            return true, mob
        end
        local part, total, d = SpawnPart(names)
        if part then
            if d <= 100 then
                FO.ignSpawn[part] = true
                task.wait(0.25)
            else
                BnnToTarget(part.CFrame * CFrame.new(0, 60, 0))
            end
        elseif total > 0 then
            FO.ignSpawn = {}
            task.wait(0.5)
        else
            task.wait(1)
        end
        return true, nil
    end

    -- Boss / mob đặc biệt nằm trong Enemies hoặc ReplicatedStorage (CheckNameBoss)
    local function FindBoss(names)
        local ok, m = pcall(function() return PhongGU.FindBoss(names) end)
        return ok and m or nil
    end

    -- ---------- Skill (AutoAllSkill) ----------
    local SKILL_EQUIP_ORDER = { "Melee", "Sword", "Blox Fruit", "Gun" }
    local SKILL_READY_ORDER = { "Melee", "Sword", "Gun", "Blox Fruit" }
    local ALL_TIPS = { Melee = true, Sword = true, ["Blox Fruit"] = true, Gun = true }
    local function UseSkills(tipSet)
        local char = lp.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local main = lp.PlayerGui:FindFirstChild("Main")
        local skills = main and main:FindFirstChild("Skills")
        if not skills then return end
        local tools = {}
        for tip in pairs(tipSet) do tools[tip] = NameWeapon(tip) end
        for _, tip in ipairs(SKILL_EQUIP_ORDER) do
            local tool = tools[tip]
            if tool and not skills:FindFirstChild(tool.Name) then
                pcall(function() hum:EquipTool(tool) end)
                return
            end
        end
        for _, tip in ipairs(SKILL_READY_ORDER) do
            local tool = tools[tip]
            local key = tool and SkillApi.FindReadyKey and SkillApi.FindReadyKey(tool, true)
            if key then
                if tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
                if tool.Parent == char then SkillApi.PressAsync(key, tip) end
                return
            end
        end
    end
    local function AimAt(cf)
        local env = getgenv()
        env.AimPos = cf
        env.PhongAimUntil = tick() + 0.5
        pcall(SkillApi.EnsureAimHook)
    end

    -- =====================================================
    -- Event Easter
    -- =====================================================
    local function DetectEgg()
        local hrp = Hrp()
        if not hrp then return nil end
        local best, bestD = nil, math.huge
        for _, egg in ipairs(CS:GetTagged("EasterEgg26")) do
            local cf = egg:GetAttribute("CFrame")
            if typeof(cf) == "CFrame" then
                local d = (hrp.Position - cf.Position).Magnitude
                if d < bestD then best, bestD = egg, d end
            end
        end
        return best
    end
    local function EggStep()
        if not Allowed() then return end
        local egg = DetectEgg()
        if egg then BnnToTarget(egg:GetAttribute("CFrame")) end
    end

    -- =====================================================
    -- Attack All Mobs
    -- =====================================================
    local function DetectAllMob()
        for _, root in ipairs({ Workspace:FindFirstChild("Enemies"), RS }) do
            if root then
                for _, m in ipairs(root:GetChildren()) do
                    if m.Name ~= "Spirit Tree" and m:GetAttribute("Level") and m:GetAttribute("FruitType") and Alive(m) then
                        return m
                    end
                end
            end
        end
        return nil
    end
    local function AttackAllStep()
        if not Allowed() then return end
        local mob = DetectAllMob()
        if mob then Fight(mob, function() return FO.on.attackAll and Allowed() end, false) end
    end

    -- =====================================================
    -- Berry
    -- =====================================================
    local function DetectBerry()
        local hrp = Hrp()
        if not hrp then return nil end
        local best, bestD = nil, math.huge
        for _, bush in ipairs(CS:GetTagged("BerryBush")) do
            local attrs = bush:GetAttributes()
            if next(attrs) ~= nil then
                local cf = Pivot(bush.Parent) or Pivot(bush)
                if cf then
                    local d = (hrp.Position - cf.Position).Magnitude
                    if d < bestD then best, bestD = bush, d end
                end
            end
        end
        return best
    end
    local function BerryStep()
        local bush = DetectBerry()
        if not bush then
            WarnOnce("berry", "Waiting Berry spawn", 5)
            if FO.berryHop then Hop() end
            task.wait(5)
            return
        end
        local berry = bush:GetChildren()[1]
        if not berry then
            local cf = Pivot(bush.Parent) or Pivot(bush)
            if cf then BnnToTarget(cf) end
            return
        end
        local cf = Pivot(berry)
        if cf then BnnToTarget(cf) end
        local prompt = berry:FindFirstChild("ProximityPrompt", true)
        if prompt and fireproximityprompt then pcall(fireproximityprompt, prompt) end
    end

    -- =====================================================
    -- Farm Chest
    -- =====================================================
    local function Space()
        PressKey(Enum.KeyCode.Space)
    end
    local function ChestStep()
        if not Allowed() then return end
        local limit = FO.chestHop
        local ST = getgenv().PhongST or {}
        if FindBoss("Darkbeard") and ST.attackDark then FO.chestCount = limit return end
        if Has("Fist of Darkness") and ST.summonDark then FO.chestCount = limit return end
        if FO.chestCount >= limit and FO.chestHopOn then
            FO.chestCount = 0
            Hop()
            return
        end
        local chest = PhongGU.A_GetNearestChest()
        if chest then
            FO.chestCount = FO.chestCount + 1
            local nearSince
            repeat
                task.wait()
                local hrp = Hrp()
                if not hrp then break end
                if (hrp.Position - chest.Position).Magnitude <= 5 then
                    if not nearSince then
                        nearSince = tick()
                    elseif tick() - nearSince >= 5 then
                        PhongGU.A_MarkIgnored(chest)
                        task.wait(0.1)
                    end
                    if not FO.chestTp then Space() end
                    pcall(CancelFlightOnly)
                end
                if FO.chestTp then
                    hrp.CFrame = chest.CFrame
                    pcall(CancelFlightOnly)
                else
                    BnnToTarget(chest.CFrame, true)
                end
            until not chest.Parent or not FO.on.chest or chest:GetAttribute("IsDisabled")
                or chest:FindFirstChild("Ignored") or not chest:FindFirstChild("TouchInterest")
                or not Allowed() or Window.Destroyed
        else
            local spawn = PhongGU.A_PathFindChest()
            if spawn then
                BnnToTarget(spawn.Part.CFrame)
                if Dist(spawn.Part.Position) <= 100 or PhongGU.A_GetNearestChest() then
                    PhongGU.A_MarkIgnored(spawn)
                end
            else
                PhongGU.A_ClearPiratesIgnored()
            end
        end
    end

    -- =====================================================
    -- Raid Law
    -- =====================================================
    local function RaidButton()
        local map = Workspace:FindFirstChild("Map")
        local ci = map and map:FindFirstChild("CircleIsland")
        local rs = ci and ci:FindFirstChild("RaidSummon")
        local b = rs and rs:FindFirstChild("Button")
        local m = b and b:FindFirstChild("Main")
        return m and m:FindFirstChildWhichIsA("ClickDetector")
    end
    local function ClickRaid()
        local cd = RaidButton()
        if cd and fireclickdetector then pcall(fireclickdetector, cd) end
    end
    local function LawStep()
        if Has("Core Brain") then
            ClickRaid()
            return
        end
        local order = FindBoss("Order")
        if order then
            Fight(order, function() return FO.on.law end, false)
        elseif not Has("Microchip") and lp.Data.Fragments.Value >= 1000 then
            pcall(function() RS.Remotes.CommF_:InvokeServer("BlackbeardReward", "Microchip", "2") end)
            task.wait(2)
        elseif Has("Microchip") then
            ClickRaid()
        end
    end

    -- =====================================================
    -- Farm Observation
    -- =====================================================
    local function BlurOn()
        local b = Lighting:FindFirstChild("Blur")
        return b and b.Enabled == true
    end
    local function ObsTarget() return InSea(SEA2_IDS) and "Marine Captain" or "Marine Commodore" end

    local function FarmObservationStep()
        local name = ObsTarget()
        local mob = FindNearestMob({ name })
        if not BlurOn() then
            PressKey(Enum.KeyCode.E)
            task.wait()
            local part = SpawnPart({ name })
            if mob then
                BnnToTarget(mob.HumanoidRootPart.CFrame * CFrame.new(0, 0, 50))
            elseif part then
                BnnToTarget(part.CFrame * CFrame.new(0, 60, 0))
            end
            task.wait(3)
            if not BlurOn() and FO.obsHop then Hop() end
        elseif mob then
            repeat
                task.wait()
                if Alive(mob) then BnnToTarget(mob.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)) end
            until not FO.on.obs or not BlurOn() or not Alive(mob) or Window.Destroyed
        else
            local part = SpawnPart({ name })
            if part then BnnToTarget(part.CFrame * CFrame.new(0, 60, 0)) else FO.ignSpawn = {} task.wait(1) end
        end
    end

    local function QuestTitle()
        local ok, text, visible = pcall(function()
            local q = lp.PlayerGui.Main.Quest
            return q.Container.QuestTitle.Title.Text, q.Visible
        end)
        if ok then return text or "", visible == true end
        return "", false
    end

    local CITIZEN_NPC = Vector3.new(-12441.5908203125, 331.4884948730469, -7676.197265625)
    local function ObservationV2Step()
        local CommF = RS.Remotes.CommF_
        local stage = CommF:InvokeServer("CitizenQuestProgress", "Citizen")
        local function StartCitizen()
            if Dist(CITIZEN_NPC) < 10 then
                CommF:InvokeServer("StartQuest", "CitizenQuest", 1)
            else
                BnnToTarget(CFrame.new(CITIZEN_NPC))
            end
        end
        local title, visible = QuestTitle()

        if stage == 0 then
            if string.find(title, "Forest Pirate") and string.find(title, "50") and visible then
                HuntMob({ "Forest Pirate" }, function() return FO.on.obs2 end, true)
            else
                StartCitizen()
            end
        elseif stage == 1 then
            if string.find(title, "Captain Elephant") and string.find(title, "1") and visible then
                local boss = FindBoss("Captain Elephant")
                if boss then
                    Fight(boss, function() return FO.on.obs2 end, false)
                else
                    WarnOnce("elephant", "Waiting Boss Captain Elephant", 5)
                    task.wait(5)
                end
            else
                StartCitizen()
            end
        elseif stage == 2 then
            BnnToTarget(CFrame.new(-12513.8, 336.167, -9872.91))
        elseif stage == 3 then
            local status = CommF:InvokeServer("KenTalk", "Status")
            local points = tonumber((string.gsub(tostring(status), "%D", ""))) or 0
            if points >= 5000 then
                CommF:InvokeServer("KenTalk2", "Start")
                local haveFruits = Has("Pineapple") and Has("Apple") and Has("Banana")
                if (lp.Data.Beli.Value >= 5000000 and haveFruits) or Has("Fruit Bowl") then
                    CommF:InvokeServer("CitizenQuestProgress", "Citizen")
                    CommF:InvokeServer("KenTalk2", "Buy")
                else
                    for _, spawnerName in ipairs({ "PineappleSpawner", "BananaSpawner", "AppleSpawner" }) do
                        local sp = Workspace:FindFirstChild(spawnerName)
                        if sp then
                            local tool = sp:FindFirstChildOfClass("Tool")
                            local hrp = Hrp()
                            if tool and tool:FindFirstChild("Handle") and hrp and firetouchinterest then
                                pcall(firetouchinterest, hrp, tool.Handle, 0)
                            else
                                WarnOnce("fruitwait", "Wating Fruit", 5)
                                task.wait(3)
                            end
                        end
                    end
                end
            else
                local commodore = FindNearestMob({ "Marine Commodore" })
                if not BlurOn() then
                    if commodore then BnnToTarget(commodore.HumanoidRootPart.CFrame * CFrame.new(0, 0, 50)) end
                    PressKey(Enum.KeyCode.E)
                    task.wait(2)
                elseif not commodore then
                    local part = SpawnPart({ "Marine Commodore" })
                    if part then BnnToTarget(part.CFrame * CFrame.new(0, 60, 0)) else FO.ignSpawn = {} task.wait(1) end
                else
                    repeat
                        task.wait()
                        if Alive(commodore) then BnnToTarget(commodore.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)) end
                    until not FO.on.obs2 or not BlurOn() or not Alive(commodore) or Window.Destroyed
                end
            end
        end
    end

    -- =====================================================
    -- Auto Kill Mob
    -- =====================================================
    local function CleanMobName(n) return (string.gsub(n, " %[Lv%. %d+%]", "")) end

    local function TableMob()
        local seen, list = {}, {}
        local function Add(n)
            n = CleanMobName(n)
            if n ~= "" and not seen[n] and not string.find(n, "Boss") then
                seen[n] = true
                table.insert(list, n)
            end
        end
        local origin = Workspace:FindFirstChild("_WorldOrigin")
        local spawns = origin and origin:FindFirstChild("EnemySpawns")
        if spawns then
            for _, p in ipairs(spawns:GetChildren()) do Add(p.Name) end
        end
        pcall(function()
            for _, group in pairs(QuestsModule or {}) do
                for _, def in pairs(group) do
                    for mob, need in pairs(def.Task or {}) do
                        if need > 1 and seen[CleanMobName(mob)] == nil and spawns then
                            -- chỉ thêm mob thật sự có spawn ở Sea hiện tại
                            for _, p in ipairs(spawns:GetChildren()) do
                                if CleanMobName(p.Name) == mob then Add(mob) break end
                            end
                        end
                    end
                end
            end
        end)
        table.sort(list)
        return list
    end

    local function KillMobStep()
        if not Allowed() then return end
        local names = {}
        for n in pairs(FO.mobs) do table.insert(names, n) end
        if #names == 0 then
            WarnOnce("nomob", "Kill Mob: Select Mob is not set", 10)
            task.wait(1)
            return
        end
        HuntMob(names, function() return FO.on.killMob and Allowed() end, true)
    end

    -- =====================================================
    -- Auto Boss
    -- =====================================================
    local BOSS_LIST = {
        "Gorilla King", "Bobby", "The Saw", "Yeti", "Mob Leader", "Vice Admiral", "Saber Expert", "Warden",
        "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Ice Admiral",
        "Diamond", "Jeremy", "Orbitus", "Don Swan", "Smoke Admiral", "Awakened Ice Admiral", "Tide Keeper", "Stone",
        "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Longma", "Cake Queen", "GreyBeard",
        "Order", "Cursed Captain", "Darkbeard", "Soul Reaper", "rip_indra True Form", "Mihawk", "Cake Prince", "Dough King",
    }
    local function TableBoss()
        local list, seen = {}, {}
        for _, root in ipairs({ Workspace:FindFirstChild("Enemies"), RS }) do
            if root then
                for _, m in ipairs(root:GetChildren()) do
                    if table.find(BOSS_LIST, m.Name) and not seen[m.Name] then
                        seen[m.Name] = true
                        table.insert(list, m.Name)
                    end
                end
            end
        end
        table.sort(list)
        return list
    end
    local function BossStep()
        local target
        if FO.bossAll then target = FindBoss(TableBoss()) elseif FO.boss then target = FindBoss(FO.boss) end
        if target then
            Fight(target, function() return FO.on.boss end, false)
        elseif FO.bossHop then
            Hop()
            task.wait(5)
        end
    end

    -- =====================================================
    -- Quest Dragon — Dojo Trainer
    -- =====================================================
    local DOJO_POS = CFrame.new(5868.453125, 1207.7784423828125, 870.819580078125) * CFrame.new(0, 4, -2)

    local function DojoRF() return RS:WaitForChild("Modules"):WaitForChild("Net"):WaitForChild("RF/InteractDragonQuest") end
    local function DojoRequest()
        local ok, info = pcall(function() return DojoRF():InvokeServer({ NPC = "Dojo Trainer", Command = "RequestQuest" }) end)
        return ok and type(info) == "table" and info or nil
    end

    local function FindBoat()
        local boats = Workspace:FindFirstChild("Boats")
        if not boats then return nil end
        for _, b in ipairs(boats:GetChildren()) do
            if b:IsA("Model") and b:FindFirstChild("Owner") and tostring(b.Owner.Value) == lp.Name then
                local hp = b:FindFirstChild("Humanoid")
                if hp and hp.Value > 0 and b:FindFirstChild("VehicleSeat") then return b end
            end
        end
        return nil
    end

    -- Quái của đai Yellow (DetectQuestSeaDragon): thuyền địch, cá, piranha trong 500 studs
    local function DetectSeaTarget()
        local enemies = Workspace:FindFirstChild("Enemies")
        if enemies then
            for _, m in ipairs(enemies:GetChildren()) do
                local engine, health = m:FindFirstChild("Engine"), m:FindFirstChild("Health")
                if engine and health and health.Value > 0 and lp:DistanceFromCharacter(engine.Position) < 500 then
                    return m
                end
            end
        end
        for _, names in ipairs({ { "Fish Crew Member", "Shark" }, { "Piranha" } }) do
            local m = FindNearestMob(names)
            if m and lp:DistanceFromCharacter(m.HumanoidRootPart.Position) < 500 then return m end
        end
        return nil
    end

    -- Mua thuyền ở Tiki Outpost rồi chèo tới Rough Sea. Trả true khi đã xử lý nhịp này.
    local function SailRoughSea()
        local boat = FindBoat()
        local tiki = PhongSea and PhongSea.TIKI_SPOT
        if not boat then
            if tiki then
                if Dist(tiki.Position) > 8 then
                    BnnToTarget(tiki)
                else
                    pcall(function() RS.Remotes.CommF_:InvokeServer("BuyBoat", "PirateBrigade") end)
                    task.wait(1)
                end
            end
            return true
        end
        task.spawn(function() pcall(PhongSea.SetBoatNoclip, boat, true) end)
        local rough = PhongSea.DetectRoughSea and PhongSea.DetectRoughSea()
        if rough then
            task.wait(1)
            FO.roughOffset = FO.roughOffset == 0 and 7000 or 0
            PhongGU.A_MarkIgnored(rough)
            task.wait(0.5)
        end
        local y = boat.WorldPivot.Y
        local goal = CFrame.new(-32975.9921875, y, 25963.7109375) * CFrame.new(0, y, FO.roughOffset)
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if not (hum and hum.Sit) then
            BnnToTarget(boat.VehicleSeat.CFrame)
        else
            pcall(PhongSea.ManageTween, boat.VehicleSeat, goal, 350, "TweenBoat")
        end
        return true
    end

    local function DangerLevel()
        local ok, visible, text = pcall(function()
            local d = lp.PlayerGui.Main.Compass.Frame.DangerLevel
            return d.Visible, d.TextLabel.Text
        end)
        if ok and visible then return tonumber(text) end
        return nil
    end

    local function DojoDone() FO.belt = nil end
    local function DojoOn() return FO.on.dojo end

    local function DojoStep()
        local belt = FO.belt
        if not belt then
            if Dist(DOJO_POS.Position) > 8 then
                BnnToTarget(DOJO_POS)
                return
            end
            local info = DojoRequest()
            if not info or not info.Quest then
                task.wait(1)
                return
            end
            local q = info.Quest
            if q.Progress >= q.Goal then
                pcall(function() DojoRF():InvokeServer({ NPC = "Dojo Trainer", Command = "ClaimQuest" }) end)
                task.wait(1)
                return
            end
            if q.BeltName == "White" or q.BeltName == "Yellow" or q.BeltName == "Purple" or q.BeltName == "Red" then
                FO.belt = { Name = q.BeltName, Kills = 0 }
            elseif q.BeltName == "Green" then
                FO.belt = { Name = "Green", Kills = 0, Progress = q.Progress }
            else
                WarnOnce("dojoEnough", "That's enough training for today... Come back tomorrow and we can continue. Or this belt is not supported.", 15)
                task.wait(5)
            end
            return
        end

        if belt.Name == "White" then
            -- Giết 20 mob bằng quest thường của level hiện tại (TakeQuestLevel + GetNameDoubleQuest)
            if belt.Kills >= 20 then DojoDone() return end
            local okLv, level = pcall(function() return lp.Data.Level.Value end)
            local quest = okLv and GetBestQuest(level) or nil
            if not quest then WarnOnce("dojoNoQuest", "Dojo White: no quest found for your level", 10) task.wait(1) return end
            if not HasQuest() then
                local npcPos = typeof(quest.Pos) == "CFrame" and quest.Pos.Position or quest.Pos
                if Dist(npcPos) > 8 then
                    BnnToTarget(CFrame.new(npcPos) * CFrame.new(0, 4, 2), true)
                else
                    task.wait(2)
                    pcall(function() RS.Remotes.CommF_:InvokeServer("StartQuest", tostring(quest.QuestName), quest.Id) end)
                    task.wait(1)
                end
                return
            end
            local mobName = ActiveQuestMob() or quest.Mob
            local _, mob = HuntMob({ mobName }, DojoOn, true)
            if mob and not Alive(mob) then belt.Kills = belt.Kills + 1 end

        elseif belt.Name == "Yellow" then
            if belt.Kills >= 5 then DojoDone() return end
            local target = DetectSeaTarget()
            if not target then
                SailRoughSea()
                return
            end
            repeat
                task.wait()
                if PhongSea and PhongSea.TeleportSeaEvents then pcall(PhongSea.TeleportSeaEvents, target) end
                local part = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("Engine")
                if part then AimAt(CFrame.new(part.Position.X, 40, part.Position.Z)) end
                if target:FindFirstChildWhichIsA("Humanoid") then
                    ClickM1(target, true)
                elseif part and lp:DistanceFromCharacter(part.Position) < 400 then
                    UseSkills(ALL_TIPS)
                end
                local hum = target:FindFirstChildWhichIsA("Humanoid")
                local health = target:FindFirstChild("Health")
            until not target.Parent or (hum and hum.Health <= 0) or (health and health.Value <= 0)
                or not DojoOn() or Window.Destroyed
            belt.Kills = belt.Kills + 1

        elseif belt.Name == "Purple" then
            if belt.Kills >= 3 then DojoDone() return end
            local names = (PhongGU and PhongGU.A_EliteNames) or { "Deandre", "Urban", "Diablo" }
            local elite = FindBoss(names)
            if not elite then
                if tick() - FO.lastElite > 10 then
                    FO.lastElite = tick()
                    pcall(function() RS.Remotes.CommF_:InvokeServer("EliteHunter") end)
                end
                WarnOnce("eliteWait", "Waiting Elite Hunter spawn", 8)
                task.wait(1)
                return
            end
            local title, visible = QuestTitle()
            if not string.find(title, elite.Name, 1, true) or not visible then
                pcall(function() RS.Remotes.CommF_:InvokeServer("AbandonQuest") end)
                pcall(function() RS.Remotes.CommF_:InvokeServer("EliteHunter") end)
                task.wait(1)
            else
                Fight(elite, DojoOn, false)
                if not Alive(elite) then belt.Kills = belt.Kills + 1 end
            end

        elseif belt.Name == "Green" then
            -- Ở lại Rough Sea mức nguy hiểm 6 đủ số giây quest yêu cầu
            if DangerLevel() == 6 then
                local started = tick()
                repeat task.wait() until tick() - started >= (belt.Progress or 0) or not DangerLevel() or not DojoOn() or Window.Destroyed
                DojoDone()
            else
                SailRoughSea()
            end

        elseif belt.Name == "Red" then
            if belt.Kills > 0 then DojoDone() return end
            local shark = FindBoss("Terrorshark")
            if not shark then
                SailRoughSea()
                return
            end
            repeat
                task.wait()
                if PhongSea and PhongSea.TeleportSeaEvents then pcall(PhongSea.TeleportSeaEvents, shark) end
                local hrp = shark:FindFirstChild("HumanoidRootPart")
                if hrp then AimAt(CFrame.new(hrp.Position.X, 40, hrp.Position.Z)) end
                if shark:FindFirstChildWhichIsA("Humanoid") then
                    ClickM1(shark, true)
                elseif hrp and lp:DistanceFromCharacter(hrp.Position) < 400 then
                    UseSkills(ALL_TIPS)
                end
                local hum = shark:FindFirstChildWhichIsA("Humanoid")
            until not shark.Parent or (hum and hum.Health <= 0) or not DojoOn() or Window.Destroyed
            belt.Kills = belt.Kills + 1
        end
    end

    -- =====================================================
    -- Giao diện
    -- =====================================================
    local function AddToggle(section, key, name, desc, onStart)
        local ctl = section:CreateToggle({
            Name = name, Default = false,
            Callback = function(on)
                FO.on[key] = on == true
                if FO.on[key] then
                    if onStart and onStart() == false then return end
                else
                    if key == "dojo" then FO.belt = nil end
                    StopMoving()
                end
            end,
        })
        FO.toggles[key] = ctl
        return ctl
    end

    -- Công tắc chỉ đổi cờ cấu hình, không chạy vòng
    local function AddFlag(section, name, field, desc)
        section:CreateToggle({
            Name = name, Default = false,
            Callback = function(on) FO[field] = on == true end,
        })
    end

    local function AddButton(section, name, callback)
        local function run()
            local ok, err = pcall(callback)
            if not ok then Notify(name .. ": error " .. tostring(err)) end
        end
        local made = false
        if type(section.CreateActionButton) == "function" then
            made = pcall(function()
                section:CreateActionButton({ Name = name, Callback = run, Height = 30, ButtonWidth = 72, ButtonHeight = 22, TextSize = 11 })
            end)
        end
        if not made then section:CreateButton({ Name = name, Callback = run }) end
    end

    local function AddMulti(section, name, options, onChange)
        if #options == 0 then
            section:CreateLabel({ Name = "   " .. name .. ": (no data in this Sea)" })
            return
        end
        if type(section.CreateMultiSelectionBox) == "function" then
            section:CreateMultiSelectionBox({
                Name = name, Options = options, Height = 170,
                Callback = function(list)
                    local set = {}
                    for _, o in ipairs(list) do set[o] = true end
                    onChange(set)
                end,
            })
            return
        end
        local set = {}
        for _, o in ipairs(options) do
            section:CreateToggle({
                Name = name .. ": " .. o, Default = false,
                Callback = function(on) set[o] = on == true or nil onChange(set) end,
            })
        end
    end

    -- Tìm khung SelectionBox theo tiêu đề để thay bằng danh sách mới (thư viện không có SetOptions)
    local function FindBoxHolder(title)
        local roots = {}
        pcall(function() if gethui then table.insert(roots, gethui()) end end)
        table.insert(roots, game:GetService("CoreGui"))
        table.insert(roots, lp:FindFirstChildOfClass("PlayerGui"))
        for _, root in ipairs(roots) do
            for _, d in ipairs(root:GetDescendants()) do
                if d.Name == "SelectionBox" and d:IsA("Frame") then
                    local header = d:FindFirstChild("SelectionHeader")
                    if header then
                        for _, t in ipairs(header:GetDescendants()) do
                            if t:IsA("TextLabel") and string.find(t.Text, title, 1, true) then return d end
                        end
                    end
                end
            end
        end
        return nil
    end

    -- ----- Event Easter -----
    local EasterSection = FarmOtherTab:CreateSection("Event Easter")
    AddButton(EasterSection, "Open Easter Shop", function()
        require(RS.Controllers.UI.EventShop):Open("Easter2026")
    end)
    AddToggle(EasterSection, "egg", "Auto Collect Egg Easter", nil, function()
        RunLoop("egg", 0.03, EggStep)
    end)

    -- ----- Quest Dragon -----
    local DragonSection = FarmOtherTab:CreateSection("Quest Dragon")
    AddToggle(DragonSection, "dojo", "Auto Quest Dojo Trainer",
        "White/Yellow/Purple/Green/Red belts, needs Sea 3. Yellow, Green, Red buy a boat at Tiki Outpost automatically", function()
        if not Gate("dojo", "Auto Quest Dojo Trainer", SEA3_IDS, "Sea 3") then return false end
        FO.belt = nil
        pcall(SkillApi.EnsureAimHook)
        RunLoop("dojo", 0.05, DojoStep)
    end)
    AddToggle(DragonSection, "hunter", "Auto Quest Dragon Hunter", "takes the Dragon Hunter quest and does it to the end, needs Sea 3", function()
        if not Gate("hunter", "Auto Quest Dragon Hunter", SEA3_IDS, "Sea 3") then return false end
        if not (PhongVolcano and PhongVolcano.DragonHunterStep) then
            Notify("Dragon Hunter function from the Volcano Event tab is missing")
            TurnOff("hunter")
            return false
        end
        pcall(SkillApi.EnsureAimHook)
        RunLoop("hunter", 0.1, function()
            PhongVolcano.DragonHunterStep(function() return FO.on.hunter end)
        end)
    end)

    -- ----- Attack All Mobs -----
    local AttackSection = FarmOtherTab:CreateSection("Attack All Mobs")
    AddToggle(AttackSection, "attackAll", "Auto Attack All Mob and Boss", nil, function()
        RunLoop("attackAll", 0.03, AttackAllStep)
    end)

    -- ----- Berry -----
    local BerrySection = FarmOtherTab:CreateSection("Berry")
    AddFlag(BerrySection, "Hop Find Berry", "berryHop")
    AddToggle(BerrySection, "berry", "Auto Collect Berry", nil, function()
        RunLoop("berry", 0.1, BerryStep)
    end)

    -- ----- Farm Chest -----
    local ChestSection = FarmOtherTab:CreateSection("Farm Chest")
    ChestSection:CreateSlider({
        Name = "Value Collect Chest to Hop", Min = 0, Max = 100, Default = 20,
        Callback = function(v) FO.chestHop = math.floor(v) end,
    })
    AddFlag(ChestSection, "Auto Chest Hop", "chestHopOn")
    AddFlag(ChestSection, "Use Method Teleport", "chestTp")
    AddToggle(ChestSection, "chest", "Auto Chest", nil, function()
        FO.chestCount = 0
        RunLoop("chest", 0.1, ChestStep)
    end)

    -- ----- Raid Law -----
    local LawSection = FarmOtherTab:CreateSection("Raid Law")
    AddToggle(LawSection, "law", "Auto Buy Chip and Attack Law", nil, function()
        RunLoop("law", 0.03, LawStep)
    end)

    -- ----- Farm Observation -----
    local ObsSection = FarmOtherTab:CreateSection("Farm Observation")
    AddToggle(ObsSection, "obs2", "Auto UP Observation V2", nil, function()
        RunLoop("obs2", 0.1, ObservationV2Step)
    end)
    AddToggle(ObsSection, "obs", "Farm Observation", nil, function()
        RunLoop("obs", 0.1, FarmObservationStep)
    end)
    ObsSection:CreateToggle({
        Name = "Farm Observation [ Hop Server ]", Default = false,
        Callback = function(on)
            FO.obsHop = on == true
            if on and not FO.on.obs then Notify("Turn On Farm Observation plz") end
        end,
    })

    -- ----- Auto Kill Mob -----
    local KillSection = FarmOtherTab:CreateSection("Auto Kill Mob")
    AddMulti(KillSection, "Select Mob", TableMob(), function(set) FO.mobs = set end)
    AddToggle(KillSection, "killMob", "Kill Mob", nil, function()
        RunLoop("killMob", 0.1, KillMobStep)
    end)

    -- ----- Auto Boss -----
    local BossSection = FarmOtherTab:CreateSection("Auto Boss")
    local function BuildBossBox()
        return BossSection:CreateSelectionBox({
            Name = "Select Boss", Options = TableBoss(), Placeholder = "Select Boss", Height = 140,
            Callback = function(o) FO.boss = o end,
        })
    end
    BuildBossBox()
    AddButton(BossSection, "Refresh Boss", function()
        local old = FindBoxHolder("Select Boss")
        if not old then
            Notify("Select Boss box not found to refresh. Current bosses: " .. #TableBoss())
            return
        end
        local order = old.LayoutOrder
        old.Name = "SelectionBoxOld"
        BuildBossBox()
        local new = FindBoxHolder("Select Boss")
        if new then new.LayoutOrder = order end
        old:Destroy()
    end)
    AddToggle(BossSection, "boss", "Kill Boss", nil, function()
        RunLoop("boss", 0.03, BossStep)
    end)
    BossSection:CreateToggle({
        Name = "Kill All Boss", Default = false,
        Callback = function(on)
            FO.bossAll = on == true
            if on and not FO.on.boss then Notify("Turn On Kill Boss plz") end
        end,
    })
    AddFlag(BossSection, "Hop Server Find Boss", "bossHop")
end

-- =====================================================
-- TAB: KITSUNE EVENT — port từ Banana Cat (DevxBananaCat 12883-13060), đối chiếu Vxeze (21925-22135)
--   Section "Kitsune Event": Teleport To Kitsune Island, Hop Server Kitsune Island, Auto Spawn Kitsune Island,
--   Auto Summon Soul Ember, Auto Collect Soul Ember, Values Azure Ember (slider 0-25), Auto Trade Azure Ember.
-- Tab đứng ngay trước tab ESP. Mỗi toggle chạy vòng riêng (PhongGU.Loop), banana gộp chung một vòng.
-- Khác bản gốc:
--   * Thuyền, noclip thuyền, tween thuyền dùng hàm của tab Sea Event (PhongSea); thuyền lấy từ "Select Boat" ở đó.
--   * HopServer -> PhongGU.Hop (đổi server ngẫu nhiên, không có dịch vụ Key).
--   * Auto Spawn chỉ chạy khi đảo chưa hiện; bật sau khi Status báo Full Moon.
-- Chưa kiểm chứng trong game.
-- =====================================================
KitsuneTab = Window:CreateTab("Kitsune Event") -- biến global: hub sát giới hạn 200 biến local
PhongKitsune = { azure = 10, hop = false }
do
    local K = PhongKitsune
    local Lighting = game:GetService("Lighting")
    local SEA3 = { 7449423635, 100117331123089 }

    -- Trăng (CheckMoon của banana): Sea 2 dùng FantasySky, còn lại dùng Sky
    local function Moon()
        local skyName = table.find({ 4442272183, 79091703265657 }, game.PlaceId) and "FantasySky" or "Sky"
        local sky = Lighting:FindFirstChild(skyName)
        local id = sky and sky.MoonTextureId
        if id == "http://www.roblox.com/asset/?id=9709149431" then return "Full Moon" end
        if id == "http://www.roblox.com/asset/?id=9709149052" then return "Next Night" end
        return "Bad Moon"
    end

    local function RaidTimerOn()
        local ok, v = pcall(function() return lp.PlayerGui.Main.TopHUDList.RaidTimer.Visible end)
        return ok and v == true
    end
    local function KitsuneLoc()
        local origin = workspace:FindFirstChild("_WorldOrigin")
        local locs = origin and origin:FindFirstChild("Locations")
        return locs and locs:FindFirstChild("Kitsune Island")
    end
    local function NetRemote(name)
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local net = modules and modules:FindFirstChild("Net")
        return net and net:FindFirstChild(name)
    end
    -- DetectIslandKitsune: đảo đã hiện và Shrine còn bấm được
    local function IslandReady()
        local map = workspace:FindFirstChild("Map")
        local isl = map and map:FindFirstChild("KitsuneIsland")
        if not isl then return false end
        local ok, en = pcall(function() return isl.ShrineDialogPart.ProximityPrompt.Enabled end)
        return ok and en == true
    end

    function K.Teleport()
        local loc = KitsuneLoc()
        if loc then BnnToTarget(loc.CFrame) end
    end

    -- AutoSpawnKitsune: đi thuyền tới điểm gần Kitsune; đúng lúc trăng tròn thì ngồi chờ đảo hiện
    function K.Spawn()
        if IslandReady() then return end
        local GU, SeaApi = PhongGU, PhongSea
        local clock = Lighting.ClockTime
        if K.hop then
            local m = Moon()
            local good = (m == "Full Moon" and math.floor(18 - clock) <= 5 and math.floor(18 - clock) >= 0)
                or m == "Next Night"
                or (m == "Full Moon" and clock <= 5 and math.floor(5 - clock) >= 11)
            if not good then
                GU.Hop()
                return
            end
        end

        local boat = SeaApi.CheckBoat()
        if not boat then
            local dock = table.find(SEA3, game.PlaceId)
                and CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
                or CFrame.new(-13.488054275512695, 10.311711311340332, 2927.692)
            if GU.Dist(dock.Position) > 8 then
                BnnToTarget(dock)
            else
                local choice = SeaApi.SE and SeaApi.SE.boat
                if not choice then
                    GU.A_NotifyOnce("kitsuneBoat", "Select a boat in Sea Event > Select Boat first.", 8)
                    return
                end
                pcall(function()
                    CommF:InvokeServer("BuyBoat",
                        (choice == "Brigade" or choice == "GrandBrigade") and ("Pirate" .. choice) or choice)
                end)
                task.wait(3)
            end
            return
        end

        task.spawn(SeaApi.SetBoatNoclip, boat, true)
        local seat = boat.VehicleSeat
        local hum = GU.Hum()
        local target = CFrame.new(-32975.9921875, boat.WorldPivot.Y, 25963.7109375) * CFrame.new(0, 0, 1000)
        if Moon() == "Full Moon" and math.floor(18 - clock) <= 0 then
            if (seat.Position - target.Position).Magnitude > 200 then
                if not (hum and hum.Sit) then
                    BnnToTarget(seat.CFrame)
                else
                    SeaApi.ManageTween(seat, target, 350, "TweenBoat")
                end
            elseif not (hum and hum.Sit) then
                BnnToTarget(seat.CFrame)
            end
        else
            if (seat.Position - target.Position).Magnitude > 200 then
                SeaApi.ManageTween(seat, target, 350, "TweenBoat")
            end
            BnnToTarget(target * CFrame.new(0, 2000, 0))
        end
    end

    -- CollectSoulEmber: có Ember thì bay tới, gần thì dịch chuyển; chưa thấy thì về đảo Kitsune
    function K.Collect()
        if not RaidTimerOn() then return end
        local ember
        for _, o in ipairs(workspace:GetChildren()) do
            if o.Name == "EmberTemplate" and o:FindFirstChild("Part") then ember = o break end
        end
        if ember then
            if lp:DistanceFromCharacter(ember.Part.Position) > 100 then
                BnnToTarget(ember.Part.CFrame)
            else
                local hrp = PhongGU.Hrp()
                if hrp then hrp.CFrame = ember.Part.CFrame end
            end
        else
            K.Teleport()
        end
    end

    -- AutoSummonAzureEmber: chưa có sự kiện thì tới Shrine rồi chạm tượng
    function K.Summon()
        if RaidTimerOn() or not IslandReady() then return end
        local shrine = workspace.Map.KitsuneIsland.ShrineInactive
        if lp:DistanceFromCharacter(shrine.WorldPivot.Position) >= 10 then
            BnnToTarget(shrine.WorldPivot)
        else
            local remote = NetRemote("RE/TouchKitsuneStatue")
            if remote then remote:FireServer() end
            task.wait(5)
        end
    end

    -- TradeAzureEmber: đủ Azure Ember và đang trong sự kiện thì cầu nguyện
    function K.Trade()
        if PhongGU.CountItem("Azure Ember", tonumber(K.azure) or 10) and RaidTimerOn() then
            local remote = NetRemote("RF/KitsuneStatuePray")
            if remote then pcall(function() remote:InvokeServer() end) end
            task.wait(5)
        end
    end

    K.defs = {
        kitsuneTp      = { interval = 0.1, fn = function() K.Teleport() end },
        kitsuneSpawn   = { interval = 0.1, fn = function() K.Spawn() end },
        kitsuneCollect = { interval = 0.1, fn = function() K.Collect() end },
        kitsuneSummon  = { interval = 0.1, fn = function() K.Summon() end },
        kitsuneTrade   = { interval = 0.1, fn = function() K.Trade() end },
    }
    local function Flag(key)
        return function(on)
            local d = K.defs[key]
            if d and PhongGU then PhongGU.Loop(key, on == true, d.interval, d.fn) end
        end
    end

    -- ---------- UI ----------
    local KitsuneSection = KitsuneTab:CreateSection("Kitsune Event")
    KitsuneSection:CreateToggle({ Name = "Teleport To Kitsune Island", Default = false, Callback = Flag("kitsuneTp") })
    KitsuneSection:CreateToggle({
        Name = "Hop Server Kitsune Island",
        Default = false,
        Callback = function(on) K.hop = on == true end,
    })
    local spawnFlag = Flag("kitsuneSpawn")
    KitsuneSection:CreateToggle({
        Name = "Auto Spawn Kitsune Island",
        Default = false,
        Callback = function(on)
            if on then
                Window:Notify({ Title = "PhongdzHub", Content = "Turn on after Status shows Full Moon.", Duration = 5 })
            end
            spawnFlag(on)
        end,
    })
    KitsuneSection:CreateToggle({ Name = "Auto Summon Soul Ember", Default = false, Callback = Flag("kitsuneSummon") })
    KitsuneSection:CreateToggle({ Name = "Auto Collect Soul Ember", Default = false, Callback = Flag("kitsuneCollect") })
    KitsuneSection:CreateSlider({
        Name = "Values Azure Ember",
        Min = 0,
        Max = 25,
        Default = 10,
        Callback = function(v) K.azure = math.floor(tonumber(v) or 10) end,
    })
    KitsuneSection:CreateToggle({ Name = "Auto Trade Azure Ember", Default = false, Callback = Flag("kitsuneTrade") })
end

-- =====================================================
-- TAB: PVP — port nguyên trang "PVP" của banana (DevxBananaCat line 20707-20893)
--   Section PVP     : Select Player PVP, Select Method Aimbot, Refresh Player, Teleport Player, Auto Aimbot, Auto Aimbot Gun
--   Section MISC PVP: Input WalkSpeed, Input JumpPower, Change JumpPower, Change WalkSpeed, Walk On Water
-- Khác banana (có chủ ý):
--   * Auto Aimbot đặt getgenv().AimPos (hook aim của SkillApi), không dùng G.Hit/G.Target vì hub không có hai biến đó.
--   * Auto Aimbot Gun ghi đè CombatUtil.GetTargetPosition một lần mỗi phiên, đọc cờ từ getgenv().PhongPVP.
--   * Walk On Water chuyển từ tab Local Player sang đây (banana để nó trong trang này), không tạo trùng.
--   * Hai công tắc Change WalkSpeed / JumpPower gộp vào một vòng lặp riêng (banana gắn vào vòng lặp chung ở trang Setting).
-- =====================================================
PvpTab = Window:CreateTab("PVP") -- biến global: hub sát giới hạn 200 biến local, đứng ngay trên tab ESP
do
    local PV = { player = nil, method = nil, aimGun = false, walkSpeed = 200, jumpPower = 200,
                 changeWS = false, changeJP = false, gunHooked = false }
    getgenv().PhongPVP = PV
    local CoreGui = game:GetService("CoreGui")
    local Teams   = game:GetService("Teams")

    local function Say(text) Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 4 }) end

    -- DetectNamePlayer của banana
    local function PlayerNames()
        local list = {}
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= lp then table.insert(list, pl.Name) end
        end
        table.sort(list)
        return list
    end

    -- ClosestPartaimbot của banana: nhân vật gần nhất trong workspace.Characters, bỏ chính mình.
    -- Mình ở phe Marines thì chỉ nhắm người không thuộc Marines; phe khác thì nhắm tất cả.
    local function ClosestPlayerChar()
        local chars = workspace:FindFirstChild("Characters")
        local myHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not chars or not myHrp then return nil end
        local marines = Teams:FindFirstChild("Marines")
        local best, bestDist = nil, math.huge
        for _, c in ipairs(chars:GetChildren()) do
            if c:IsA("Model") and c.Name ~= lp.Name then
                local hrp = c:FindFirstChild("HumanoidRootPart")
                local hum = c:FindFirstChildOfClass("Humanoid")
                local pl  = Players:FindFirstChild(c.Name)
                local okTeam = lp.Team ~= marines or (pl ~= nil and pl.Team ~= marines)
                if hrp and hum and hum.Health > 0 and okTeam then
                    local d = (myHrp.Position - hrp.Position).Magnitude
                    if d < bestDist then best, bestDist = c, d end
                end
            end
        end
        return best
    end

    -- Mục tiêu theo "Select Method Aimbot": "Select Player" → người đã chọn, còn lại → người gần nhất
    PV.Target = function()
        if PV.method == "Select Player" then
            local chars = workspace:FindFirstChild("Characters")
            return chars and PV.player and chars:FindFirstChild(PV.player) or nil
        end
        return ClosestPlayerChar()
    end

    -- ---------- Tìm / dựng lại hộp chọn (cùng cách với Select Friend ở Sea Event) ----------
    local function FindBoxHolder(title)
        local roots = {}
        pcall(function() if gethui then table.insert(roots, gethui()) end end)
        table.insert(roots, CoreGui)
        table.insert(roots, lp:FindFirstChildOfClass("PlayerGui"))
        for _, root in ipairs(roots) do
            for _, d in ipairs(root:GetDescendants()) do
                if d.Name == "SelectionBox" and d:IsA("Frame") then
                    local header = d:FindFirstChild("SelectionHeader")
                    if header then
                        for _, t in ipairs(header:GetDescendants()) do
                            if t:IsA("TextLabel") and string.find(t.Text, title, 1, true) then return d end
                        end
                    end
                end
            end
        end
        return nil
    end

    local function AddButton(section, name, callback)
        local function run()
            local ok, err = pcall(callback)
            if not ok then Say(name .. ": error " .. tostring(err)) end
        end
        local made = false
        if type(section.CreateActionButton) == "function" then
            made = pcall(function()
                section:CreateActionButton({
                    Name = name, Callback = run,
                    Height = 30, ButtonWidth = 72, ButtonHeight = 22, TextSize = 11,
                })
            end)
        end
        if not made then section:CreateButton({ Name = name, Callback = run }) end
    end

    local function Flag(key, onStart)
        return function(on)
            PhongGU.Loop(key, on == true, 0, onStart)
        end
    end

    -- ---------- Section PVP ----------
    local PvpSection = PvpTab:CreateSection("PVP")

    local function BuildPlayerBox()
        return PvpSection:CreateSelectionBox({
            Name = "Select Player PVP", Options = PlayerNames(), Placeholder = "Select Player PVP", Height = 130,
            Callback = function(o) PV.player = o end,
        })
    end
    BuildPlayerBox()

    PvpSection:CreateSelectionBox({
        Name = "Select Method Aimbot", Options = { "Select Player", "Target nearest Player" },
        Placeholder = "Select Method Aimbot", Height = 70,
        Callback = function(o) PV.method = o end,
    })

    AddButton(PvpSection, "Refresh Player", function()
        local old = FindBoxHolder("Select Player PVP")
        if not old then
            Say("Select Player PVP box not found to refresh. Current players: " .. #PlayerNames())
            return
        end
        local order = old.LayoutOrder
        old.Name = "SelectionBoxOld"
        BuildPlayerBox()
        local new = FindBoxHolder("Select Player PVP")
        if new then new.LayoutOrder = order end
        old:Destroy()
    end)

    -- Teleport Player: mỗi nhịp bay tới HumanoidRootPart của người đã chọn (toTarget của banana)
    PvpSection:CreateToggle({
        Name = "Teleport Player", Default = false,
        Callback = function(on)
            PhongGU.Loop("pvpTeleport", on == true, 0, function()
                local target = PV.player and Players:FindFirstChild(PV.player)
                local hrp = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
                if not hrp then
                    PhongGU.A_NotifyOnce("pvpNoTarget", "Teleport Player: select a player in Select Player PVP first", 8)
                    return
                end
                BnnToTarget(hrp.CFrame)
            end)
            if not on then pcall(CancelFlight) end
        end,
    })

    -- Auto Aimbot: đặt điểm ngắm skill trái vào mục tiêu, kèm hướng đoán theo vận tốc (Velocity / 0.5 như banana)
    PvpSection:CreateToggle({
        Name = "Auto Aimbot", Default = false,
        Callback = function(on)
            if on then pcall(SkillApi.EnsureAimHook) end
            PhongGU.Loop("pvpAimbot", on == true, 0, function()
                local m = PV.Target()
                local hrp = m and m:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local env = getgenv()
                local look = hrp.Position + hrp.AssemblyLinearVelocity / 0.5
                if (look - hrp.Position).Magnitude > 0.01 then
                    env.AimPos = CFrame.new(hrp.Position, look)
                else
                    env.AimPos = CFrame.new(hrp.Position)
                end
                env.PhongAimUntil = tick() + 0.5 -- hook aim của SkillApi chỉ có hiệu lực 0.5s sau lần đặt gần nhất
            end)
        end,
    })

    -- Auto Aimbot Gun: ghi đè CombatUtil.GetTargetPosition (banana), cài một lần mỗi phiên.
    -- Hook đọc getgenv().PhongPVP mỗi lần gọi nên vẫn đúng khi hub chạy lại sau khi hop server.
    pcall(function()
        if getgenv().__PHONG_GunAimHooked then PV.gunHooked = true return end
        local CombatUtil = require(ReplicatedStorage:WaitForChild("Modules", 5):WaitForChild("CombatUtil", 5))
        local old = CombatUtil.GetTargetPosition
        CombatUtil.GetTargetPosition = function(a, b, c, d, e)
            local P = getgenv().PhongPVP
            if P and P.aimGun then
                local ok, pos = pcall(function()
                    local m = P.Target()
                    local hrp = m and m:FindFirstChild("HumanoidRootPart")
                    return hrp and hrp.Position or nil
                end)
                if ok and pos then return pos end
            end
            return old(a, b, c, d, e)
        end
        getgenv().__PHONG_GunAimHooked = true
        PV.gunHooked = true
    end)
    PvpSection:CreateToggle({
        Name = "Auto Aimbot Gun", Default = false,
        Callback = function(on)
            PV.aimGun = on == true
            if on and not PV.gunHooked then
                Say("Auto Aimbot Gun: could not hook CombatUtil.GetTargetPosition (Modules.CombatUtil)")
            end
        end,
    })

    -- ---------- Section MISC PVP ----------
    local MiscPvpSection = PvpTab:CreateSection("MISC PVP")

    MiscPvpSection:CreateSlider({
        Name = "Input WalkSpeed", Min = 0, Max = 500, Default = 200,
        Callback = function(v) PV.walkSpeed = tonumber(v) or 200 end,
    })
    MiscPvpSection:CreateSlider({
        Name = "Input JumpPower", Min = 0, Max = 500, Default = 200,
        Callback = function(v) PV.jumpPower = tonumber(v) or 200 end,
    })

    -- Banana áp WalkSpeed/JumpPower trong vòng lặp chung mỗi nhịp; ở đây một vòng riêng chạy khi một trong hai công tắc bật.
    -- Tắt công tắc thì chỉ ngừng ghi đè, không trả lại giá trị cũ (như banana).
    local function SyncMiscLoop()
        PhongGU.Loop("pvpMisc", PV.changeWS or PV.changeJP, 0, function()
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if not hum then return end
            if PV.changeWS then hum.WalkSpeed = PV.walkSpeed end
            if PV.changeJP then hum.JumpPower = PV.jumpPower end
        end)
    end
    MiscPvpSection:CreateToggle({
        Name = "Change JumpPower", Default = false,
        Callback = function(on) PV.changeJP = on == true SyncMiscLoop() end,
    })
    MiscPvpSection:CreateToggle({
        Name = "Change WalkSpeed", Default = false,
        Callback = function(on) PV.changeWS = on == true SyncMiscLoop() end,
    })

        -- ---------- Walk On Water (banana 20855-20893, nằm trong MISC PVP) ----------
        -- Tấm ván tàng hình dưới chân ở độ cao -5, chỉ rắn khi nhân vật cao độ Y trong khoảng -120 đến 0 và không đang ngồi
        -- (ngồi thuyền thì tắt va chạm). Banana mặc định bật. Khác bản gốc: ván rộng 2048 studs bám theo người chơi
        -- thay vì kích thước vô hạn, và vòng lặp đọc cờ của công tắc này thay vì bảng Settings.
        do
            local WW = { on = false, thread = false, platform = nil }

            local function StopPlatform()
                if WW.platform then pcall(function() WW.platform:Destroy() end) WW.platform = nil end
            end

            local function StartWalkOnWater()
                if WW.thread then return end
                WW.thread = true
                task.spawn(function()
                    while WW.on and not Window.Destroyed do
                        pcall(function()
                            local char = lp.Character
                            local hrp = char and char:FindFirstChild("HumanoidRootPart")
                            local hum = char and char:FindFirstChildOfClass("Humanoid")
                            if not hrp or not hum then return end
                            if not WW.platform or not WW.platform.Parent then
                                local old = workspace:FindFirstChild("WaterWalk")
                                if old then old:Destroy() end
                                local part = Instance.new("Part")
                                part.Name = "WaterWalk"
                                part.Size = Vector3.new(2048, 1, 2048)
                                part.Transparency = 1
                                part.Anchored = true
                                part.CanCollide = false
                                part.Parent = workspace
                                WW.platform = part
                            end
                            local y = hrp.Position.Y
                            if hum.Sit or y > 0 or y < -120 then
                                WW.platform.CanCollide = false
                                return
                            end
                            WW.platform.CanCollide = true
                            WW.platform.Position = Vector3.new(hrp.Position.X, -5, hrp.Position.Z)
                        end)
                        task.wait()
                    end
                    WW.thread = false
                    if not WW.on then StopPlatform() end
                end)
            end

            MiscPvpSection:CreateToggle({
                Name     = "Walk On Water",
                Default  = true,
                Callback = function(enabled)
                    WW.on = enabled == true
                    if WW.on then StartWalkOnWater() else StopPlatform() end
                end,
            })
            -- Default = true không gọi callback lúc tạo, nên bật vòng lặp ngay như banana
            WW.on = true
            StartWalkOnWater()
        end

    -- ---------- Section Dragon Heart: damage từ xa bằng chiêu Z của kiếm Dragon Heart ----------
    -- Logic do chủ hub cung cấp (không có trong banana/vxeze): không gọi remote nào. Cầm kiếm Dragon Heart, nhắm chiêu Z vào
    -- mục tiêu có bộ khung R15 trong cả server (có UpperTorso: quái trong workspace.Enemies và người chơi khác trong workspace.Characters),
    -- bấm Z rồi RESET NHÂN VẬT NGAY (chết hồi sinh), chờ hồi sinh xong thì lặp lại.
    -- Điểm ngắm đặt qua getgenv().AimPos (hook aim của SkillApi, hiệu lực 0.5s).
    -- Tên tool Dragon Heart tao đoán: chứa "dragonheart" khi bỏ khoảng trắng và gạch (Dragonheart / Dragon Heart / Dragon-Heart).
    local DragonSection = PvpTab:CreateSection("Dragon Heart")

    local function FindDragonHeart()
        local function match(tool)
            return tool:IsA("Tool") and string.lower(tool.Name):gsub("[%s%-_]", ""):find("dragonheart", 1, true) ~= nil
        end
        local char, bp = lp.Character, lp:FindFirstChildOfClass("Backpack")
        for _, holder in ipairs({ char, bp }) do
            if holder then
                for _, t in ipairs(holder:GetChildren()) do
                    if match(t) then return t end
                end
            end
        end
        return nil
    end

    -- Mục tiêu khung R15 trong CẢ SERVER, không giới hạn khoảng cách: model có UpperTorso + HumanoidRootPart + Humanoid còn sống,
    -- bỏ chính mình. Quay vòng qua từng mục tiêu (mỗi lần reset đánh mục tiêu kế tiếp), hết một vòng thì bắt đầu lại.
    -- Hai công tắc chọn nhóm: quái (workspace.Enemies) và người chơi (workspace.Characters).
    local DH = { mobs = true, players = true, visited = {} }

    local function NextR15Target()
        local list = {}
        for _, spec in ipairs({ { "Enemies", DH.mobs }, { "Characters", DH.players } }) do
            local folder = spec[2] and workspace:FindFirstChild(spec[1])
            if folder then
                for _, m in ipairs(folder:GetChildren()) do
                    if m:IsA("Model") and m ~= lp.Character and m.Name ~= lp.Name and m:FindFirstChild("UpperTorso") then
                        local hrp = m:FindFirstChild("HumanoidRootPart")
                        local hum = m:FindFirstChildOfClass("Humanoid")
                        if hrp and hum and hum.Health > 0 then table.insert(list, m) end
                    end
                end
            end
        end
        if #list == 0 then return nil end
        table.sort(list, function(a, b) return a.Name < b.Name end)
        for _, m in ipairs(list) do
            if not DH.visited[m] then return m end
        end
        DH.visited = {} -- đã đánh hết một vòng → làm lại từ đầu
        return list[1]
    end

    DragonSection:CreateToggle({
        Name = "Dragon Heart Target Mobs", Default = true,
        Callback = function(on) DH.mobs = on == true end,
    })
    DragonSection:CreateToggle({
        Name = "Dragon Heart Target Players", Default = true,
        Callback = function(on) DH.players = on == true end,
    })

    DragonSection:CreateToggle({
        Name = "Dragon Heart Remote Damage", Default = false,
        Callback = function(on)
            if on then pcall(SkillApi.EnsureAimHook) end
            PhongGU.Loop("pvpDragonHeart", on == true, 0.2, function()
                local char = lp.Character
                local hum  = char and char:FindFirstChildOfClass("Humanoid")
                if not hum or hum.Health <= 0 or not char:FindFirstChild("HumanoidRootPart") then return end

                local tool = FindDragonHeart()
                if not tool then
                    PhongGU.A_NotifyOnce("dhNoSword", "Dragon Heart: sword not found in inventory", 10)
                    task.wait(1)
                    return
                end
                if tool.Parent ~= char then
                    pcall(function() hum:EquipTool(tool) end)
                    task.wait(0.3)
                    if tool.Parent ~= char then return end
                end

                -- chờ chiêu Z sẵn sàng (khung hồi chiêu chỉ có sau khi cầm kiếm); quá 3s thì bỏ lượt, không reset
                local ready = false
                for _ = 1, 15 do
                    local frame = SkillApi.SkillFrameOf(tool)
                    local zKey  = frame and frame:FindFirstChild("Z")
                    if zKey and SkillApi.IsReady(zKey) then ready = true break end
                    task.wait(0.2)
                end
                if not ready then
                    PhongGU.A_NotifyOnce("dhZwait", "Dragon Heart: Z is not ready, retrying", 10)
                    return
                end

                local target = NextR15Target()
                local tHrp = target and target:FindFirstChild("HumanoidRootPart")
                if not tHrp then
                    PhongGU.A_NotifyOnce("dhNoTarget", "Dragon Heart: no R15 target in the server (check Target Mobs / Target Players)", 10)
                    task.wait(1)
                    return
                end

                -- nhắm Z vào mục tiêu, bấm Z rồi reset nhân vật ngay lập tức (không độ trễ)
                local env = getgenv()
                env.AimPos = tHrp.CFrame
                env.PhongAimUntil = tick() + 0.6
                SkillApi.TapKey("Z")
                DH.visited[target] = true
                hum.Health = 0 -- reset NGAY sau khi bấm Z, không chờ thêm khung hình nào

                -- chờ nhân vật mới hồi sinh (tối đa 15s) rồi mới lặp lại
                local untilT = tick() + 15
                repeat task.wait(0.2) until Window.Destroyed or tick() > untilT
                    or (lp.Character and lp.Character ~= char and lp.Character:FindFirstChild("HumanoidRootPart")
                        and (lp.Character:FindFirstChildOfClass("Humanoid") or {Health = 0}).Health > 0)
                task.wait(0.5)
            end)
        end,
    })
end

-- =====================================================
-- TAB: ESP — port từ vxeze (Esp.lua): ESP Player / ESP Island / ESP Berry / ESP Fruit
--   * Vẽ bằng Drawing API của executor; thiếu Drawing thì báo và bỏ qua.
--   * Khác bản gốc: không gắn IntValue "Ignored" vào object của game, thay bằng bảng theo dõi riêng;
--     một vòng RenderStepped cập nhật tất cả nhãn thay vì mỗi nhãn một vòng lặp spawn riêng;
--     bật/tắt công tắc xoá sạch nhãn ngay.
-- =====================================================
do
    local Workspace         = workspace
    local CollectionService = game:GetService("CollectionService")

    local ESP = { player = false, island = false, berry = false, fruit = false }
    local hasDrawing = type(Drawing) == "table" or type(Drawing) == "userdata"
    local warned = false
    local function EspNotify(text)
        pcall(function() Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 4 }) end)
    end

    -- ---------- Tên trái ác quỷ từ MeshId (tbl16 của bản gốc) ----------
    local FRUIT_MESH = {
        ["rbxassetid://15100283484"] = "Light Fruit",   ["rbxassetid://15116730102"] = "Love Fruit",
        ["rbxassetid://15100273645"] = "Dough Fruit",   ["rbxassetid://15116967784"] = "Spider Fruit",
        ["rbxassetid://15112263502"] = "Shadow Fruit",  ["rbxassetid://15104782377"] = "Blade Fruit",
        ["rbxassetid://15060012861"] = "Rocket Fruit",  ["rbxassetid://15106768588"] = "Leopard Fruit",
        ["rbxassetid://15112469964"] = "Falcon Fruit",  ["rbxassetid://15708895165"] = "T-Rex Fruit",
        ["rbxassetid://19001642259"] = "Dragon (East) Fruit", ["rbxassetid://86024571204851"] = "Gas Fruit",
        ["rbxassetid://15100246632"] = "Phoenix Fruit", ["rbxassetid://14661873358"] = "Sound Fruit",
        ["rbxassetid://15111584216"] = "Flame Fruit",   ["rbxassetid://15105281957"] = "Spring Fruit",
        ["rbxassetid://15116740364"] = "Bomb Fruit",    ["rbxassetid://15104817760"] = "Rubber Fruit",
        ["rbxassetid://15057683975"] = "Spin Fruit",    ["rbxassetid://15105350415"] = "Magma Fruit",
        ["rbxassetid://15482881956"] = "Kitsune Fruit", ["rbxassetid://15100485671"] = "Barrier Fruit",
        ["rbxassetid://18955022385"] = "Dragon (West) Fruit", ["rbxassetid://101378450824208"] = "Yeti Fruit",
        ["rbxassetid://15116721173"] = "Pain Fruit",
        ["https://assetdelivery.roblox.com/v1/asset/?id=10395893751"] = "Venom Fruit",
        ["rbxassetid://11908375285"] = "Spirit Fruit",   ["rbxassetid://15100433167"] = "Ice Fruit",
        ["rbxassetid://15100299740"] = "Gravity Fruit",  ["rbxassetid://15107005807"] = "Spike Fruit",
        ["rbxassetid://15116696973"] = "Smoke Fruit",    ["rbxassetid://15112600534"] = "Diamond Fruit",
        ["rbxassetid://15112333093"] = "Ghost Fruit",    ["rbxassetid://15057718441"] = "Quake Fruit",
        ["rbxassetid://15111517529"] = "Sand Fruit",     ["rbxassetid://15100313696"] = "Buddha Fruit",
        ["rbxassetid://15116747420"] = "Rumble Fruit",   ["rbxassetid://15100384816"] = "Blizzard Fruit",
        ["rbxassetid://15111553409"] = "Dark Fruit",     ["rbxassetid://14661837634"] = "Mammoth Fruit",
        ["rbxassetid://15100184583"] = "Control Fruit",
    }
    local FRUIT_COLOR = {
        ["Leopard Fruit"] = Color3.fromRGB(255, 170, 0),   ["Dragon (East) Fruit"] = Color3.fromRGB(255, 0, 0),
        ["Dragon (West) Fruit"] = Color3.fromRGB(255, 80, 80), ["Kitsune Fruit"] = Color3.fromRGB(200, 100, 255),
        ["Spirit Fruit"] = Color3.fromRGB(120, 200, 255),  ["Venom Fruit"] = Color3.fromRGB(180, 60, 200),
        ["Dough Fruit"] = Color3.fromRGB(255, 220, 180),   ["Light Fruit"] = Color3.fromRGB(255, 255, 150),
    }
    local WHITE = Color3.fromRGB(255, 255, 255)

    local function GetFruitName(obj)
        if obj.ClassName == "Tool" then return obj.Name end
        local meshes = {}
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("MeshPart") then meshes[#meshes + 1] = d.MeshId end
        end
        local name = "Fruit"
        for id, n in pairs(FRUIT_MESH) do
            if table.find(meshes, id) then name = n end
        end
        if name == "Fruit" then
            local fr = obj:FindFirstChild("Fruit")
            if fr then
                if fr:FindFirstChild("Retopo_Cube.001") then name = "Spirit Fruit"
                elseif fr:FindFirstChild("Gravity cube.026") then
                    name = fr:FindFirstChild("Gravity cube.001") and "Blizzard Fruit" or "Portal Fruit"
                elseif fr:FindFirstChild("Cube.011") then name = "Rubber Fruit" end
            end
        end
        return name
    end

    -- ---------- Bộ quản lý nhãn ----------
    -- entries[kind][instance] = { text, square, getPos, label, color, alive }
    local entries = { player = {}, island = {}, berry = {}, fruit = {} }

    local function NewText(size, font)
        local t = Drawing.new("Text")
        t.Visible = false
        t.Transparency = 1
        t.Color = WHITE
        t.Size = size or 20
        t.Outline = true
        t.OutlineColor = Color3.fromRGB(0, 0, 0)
        t.Center = true
        t.Font = font or 1
        return t
    end

    local function Remove(kind, key)
        local e = entries[kind][key]
        if not e then return end
        entries[kind][key] = nil
        pcall(function() e.text:Remove() end)
        if e.square then pcall(function() e.square:Remove() end) end
    end

    local function ClearKind(kind)
        for key in pairs(entries[kind]) do Remove(kind, key) end
    end

    local function Add(kind, key, def)
        if entries[kind][key] then return end
        local e = { getPos = def.getPos, label = def.label, color = def.color or WHITE, valid = def.valid }
        e.text = NewText(20, def.font)
        e.text.Text = def.name
        if def.box then
            e.square = Drawing.new("Square")
            e.square.Visible = false
            e.square.Filled = true
            e.square.Color = Color3.fromRGB(0, 0, 0)
            e.square.Transparency = 0.4
        end
        entries[kind][key] = e
    end

    local function Render()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        for kind, set in pairs(entries) do
            for key, e in pairs(set) do
                local okv = true
                if e.valid then
                    local ok, res = pcall(e.valid)
                    okv = ok and res
                end
                if not okv or not ESP[kind] then
                    Remove(kind, key)
                else
                    local ok, pos = pcall(e.getPos)
                    if ok and pos then
                        local v, onScreen = cam:WorldToViewportPoint(pos)
                        if onScreen then
                            local okT, txt = pcall(e.label)
                            e.text.Text = okT and txt or ""
                            e.text.Color = e.color
                            e.text.Position = Vector2.new(v.X, v.Y - 20)
                            e.text.Visible = true
                            if e.square then
                                local b = e.text.TextBounds
                                e.square.Position = Vector2.new(e.text.Position.X - b.X / 2 - 4, e.text.Position.Y - 2)
                                e.square.Size = Vector2.new(b.X + 8, b.Y + 4)
                                e.square.Visible = true
                            end
                        else
                            e.text.Visible = false
                            if e.square then e.square.Visible = false end
                        end
                    else
                        Remove(kind, key)
                    end
                end
            end
        end
    end

    local function Dist(pos)
        return math.round(lp:DistanceFromCharacter(pos))
    end

    -- ---------- Quét đối tượng cho từng loại ----------
    local function ScanBerry()
        for _, bush in ipairs(CollectionService:GetTagged("BerryBush")) do
            if not entries.berry[bush] and bush.Parent then
                local berryName
                for _, v in next, bush:GetAttributes() do
                    if v then berryName = v break end
                end
                if berryName then
                    Add("berry", bush, {
                        name = bush.Name,
                        getPos = function() return bush.Parent.WorldPivot.Position end,
                        label = function() return berryName .. " (" .. Dist(bush.Parent.WorldPivot.Position) .. ")" end,
                        valid = function()
                            if not bush.Parent then return false end
                            for _, v in next, bush:GetAttributes() do if v then return true end end
                            return false
                        end,
                    })
                end
            end
        end
    end

    local function ScanIsland()
        local origin = Workspace:FindFirstChild("_WorldOrigin")
        local locs = origin and origin:FindFirstChild("Locations")
        if not locs then return end
        for _, loc in ipairs(locs:GetChildren()) do
            if not entries.island[loc] and loc:GetAttribute("CFrame") then
                Add("island", loc, {
                    name = loc.Name,
                    getPos = function() return loc:GetAttribute("CFrame").Position end,
                    label = function() return loc.Name .. " (" .. Dist(loc:GetAttribute("CFrame").Position) .. ")" end,
                    valid = function() return loc.Parent ~= nil end,
                })
            end
        end
    end

    local function ScanFruit()
        for _, obj in ipairs(Workspace:GetChildren()) do
            if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(obj.Name, "Fruit") then
                local handle = obj:FindFirstChild("Handle")
                if handle and not entries.fruit[obj] then
                    local name = GetFruitName(obj)
                    Add("fruit", obj, {
                        name = name, font = 2, box = true, color = FRUIT_COLOR[name] or WHITE,
                        getPos = function() return handle.Position end,
                        label = function() return name .. " [" .. Dist(handle.Position) .. "m]" end,
                        valid = function() return obj.Parent ~= nil and handle.Parent ~= nil end,
                    })
                end
            end
        end
    end

    local function ScanPlayer()
        local chars = Workspace:FindFirstChild("Characters")
        if not chars then return end
        for _, ch in ipairs(chars:GetChildren()) do
            if ch.Name ~= lp.Name and not entries.player[ch] then
                Add("player", ch, {
                    name = ch.Name,
                    getPos = function() return ch.HumanoidRootPart.Position end,
                    label = function()
                        local hum = ch:FindFirstChildOfClass("Humanoid")
                        local hp = hum and (math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)) or "?"
                        return ch.Name .. " (" .. Dist(ch.HumanoidRootPart.Position) .. ")\n" .. hp
                    end,
                    valid = function()
                        return ch.Parent ~= nil and ch:FindFirstChild("HumanoidRootPart") ~= nil
                            and ch:FindFirstChildOfClass("Humanoid") ~= nil
                    end,
                })
            end
        end
    end

    local SCANNERS = { player = ScanPlayer, island = ScanIsland, berry = ScanBerry, fruit = ScanFruit }

    -- ---------- Vòng chạy ----------
    local renderConn, scanRunning = nil, false

    local function AnyOn()
        return ESP.player or ESP.island or ESP.berry or ESP.fruit
    end

    local function EnsureRunning()
        if not AnyOn() or not hasDrawing then return end
        if not renderConn then
            renderConn = RunService.RenderStepped:Connect(function()
                local ok, err = pcall(Render)
                if not ok and not warned then warned = true EspNotify("ESP error: " .. tostring(err)) end
            end)
        end
        if not scanRunning then
            scanRunning = true
            task.spawn(function()
                while AnyOn() and not Window.Destroyed do
                    for kind, scan in pairs(SCANNERS) do
                        if ESP[kind] then pcall(scan) end
                    end
                    task.wait(0.2)
                end
                scanRunning = false
                if Window.Destroyed then
                    for kind in pairs(entries) do ClearKind(kind) end
                end
                if not AnyOn() and renderConn then
                    renderConn:Disconnect()
                    renderConn = nil
                end
            end)
        end
    end

    local function SetEsp(kind, on)
        if on and not hasDrawing then
            if not warned then warned = true EspNotify("Executor has no Drawing API, ESP does not work.") end
            return
        end
        ESP[kind] = on == true
        if not ESP[kind] then ClearKind(kind) end
        EnsureRunning()
    end

    if type(Window.Destroyed) ~= "boolean" then
        pcall(function()
            Window.Destroyed:Connect(function()
                for kind in pairs(entries) do ClearKind(kind) end
                if renderConn then renderConn:Disconnect() renderConn = nil end
            end)
        end)
    end

    -- ---------- UI ----------
    local ESPTab = Window:CreateTab("ESP")
    local EspSection = ESPTab:CreateSection("ESP")
    EspSection:CreateToggle({ Name = "ESP Player", Default = false, Callback = function(on) SetEsp("player", on) end })
    EspSection:CreateToggle({ Name = "ESP Island", Default = false, Callback = function(on) SetEsp("island", on) end })
    EspSection:CreateToggle({ Name = "ESP Berry",  Default = false, Callback = function(on) SetEsp("berry", on) end })
    EspSection:CreateToggle({ Name = "ESP Fruit",  Default = false, Callback = function(on) SetEsp("fruit", on) end })
end


-- =====================================================
-- TAB: SETTING — port từ Banana Cat (DevxBananaCat), page "Setting" (21297-21560) + Fast Attack (21735-21810)
--   Settings   White Screen, Black Screen, Remove Notifications, Auto rejoin Disconnect, Boost Fps, Toggle GUI
--   Fast Attack, Super Fast Attack (banana đặt trong section Setting Auto Farm; ở đây gom vào tab này)
-- Chưa port:
--   * Copy Config và Auto Load Script: banana dựa vào file cấu hình + key của riêng nó. Hub này có PhongSave riêng nên bỏ hai mục này.
-- Khác bản gốc:
--   * Black Screen dùng một ScreenGui đen của hub (banana dùng khung K có sẵn trong UI của nó); bảng hub được nâng
--     DisplayOrder lên trên khung đen để vẫn bấm tắt được. Đóng hub thì tự trả lại màn hình.
--   * Toggle GUI: phím mặc định LeftControl như banana, có thêm hộp chọn phím; bật/tắt ScreenGui của hub.
--   * Auto rejoin Disconnect: banana nhét trong vòng lặp ở dòng 5869; ở đây là vòng riêng, đợi 10 giây giữa hai lần rejoin.
--   * Super Fast Attack và Fast Attack gọi cùng một hàm bên banana. Super chỉ bật thêm Fast Attack, đúng như bản gốc.
--   * Fast Attack chạy vòng lặp riêng chỉ khi có công tắc bật, không chạy ngầm mãi.
--   * Cài đặt lưu qua PhongSave (khung bọc ngay sau khi tạo Window).
-- Bọc trong do ... end để không ăn thêm biến local của file chính.
-- =====================================================
do
    local RunService   = game:GetService("RunService")
    local UIS          = game:GetService("UserInputService")
    local StarterGui   = game:GetService("StarterGui")
    local Lighting     = game:GetService("Lighting")
    local RS           = game:GetService("ReplicatedStorage")
    local CoreGui      = game:GetService("CoreGui")
    local TeleportS    = game:GetService("TeleportService")

    SettingTab = Window:CreateTab("Setting") -- biến global: hub sát giới hạn 200 biến local, đứng dưới tab ESP

    local ST = {
        white = false, black = false, noNoti = false, rejoin = false, boost = false,
        fast = false, super = false, guiKey = Enum.KeyCode.LeftControl,
        blackGui = nil, guiVisible = true, notiHooked = false, boostHooked = false,
    }

    local function Notify(text)
        pcall(function() Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 4 }) end)
    end

    -- ---------- White Screen / Black Screen ----------
    local function Set3D(on) pcall(function() RunService:Set3dRenderingEnabled(on) end) end

    local function BlackGui()
        if ST.blackGui and ST.blackGui.Parent then return ST.blackGui end
        local gui = Instance.new("ScreenGui")
        gui.Name = "PhongBlackScreen"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 5
        gui.Enabled = false
        local frame = Instance.new("Frame")
        frame.Size = UDim2.fromScale(1, 1)
        frame.BackgroundColor3 = Color3.new(0, 0, 0)
        frame.BorderSizePixel = 0
        frame.Active = false
        frame.Parent = gui
        gui.Parent = lp:WaitForChild("PlayerGui")
        ST.blackGui = gui
        return gui
    end

    local function ApplyBlack(on)
        local gui = BlackGui()
        gui.Enabled = on
        Set3D(not on)
        pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, not on) end)
        -- bảng hub nằm trên khung đen để còn bấm tắt
        pcall(function() Window.ScreenGui.DisplayOrder = on and 10 or 0 end)
    end

    -- Đóng hub khi đang bật màn hình trắng/đen thì trả lại màn hình
    task.spawn(function()
        repeat task.wait(0.5) until Window.Destroyed
        if ST.white or ST.black then
            Set3D(true)
            pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end)
        end
        if ST.blackGui then pcall(function() ST.blackGui:Destroy() end) end
    end)

    -- ---------- Remove Notifications ----------
    -- Banana ghi đè Notification.Dead / Notification.Display của game; chỉ ghi đè một lần, cờ ST.noNoti quyết định.
    local function HookNotifications()
        if ST.notiHooked then return end
        local ok, err = pcall(function()
            local mod = require(RS:WaitForChild("Notification", 10))
            local getups = getgenv().getupvalues or (debug and debug.getupvalues)
            local displayList = type(getups) == "function" and getups(mod.Display)[1] or nil
            local oldDead, oldDisplay = mod.Dead, mod.Display
            mod.Dead = function(n)
                if ST.noNoti then return true end
                return tick() - n.CreationTime > n.Duration
            end
            mod.Display = function(n)
                if ST.noNoti then return true end
                if displayList and type(displayList) == "table" and displayList.Add then
                    if n.Displayed then return false end
                    n.Displayed = true
                    n.CreationTime = tick()
                    n.Label.Visible = true
                    displayList:Add(n)
                    return true
                end
                return oldDisplay(n) -- không lấy được danh sách hiển thị thì dùng hàm gốc
            end
            ST.notiHooked = true
        end)
        if not ok then Notify("Remove Notifications: could not hook the Notification module (" .. string.sub(tostring(err), 1, 80) .. ")") end
    end

    -- ---------- Auto rejoin Disconnect ----------
    local rejoinRunning = false
    local function StartRejoin()
        if rejoinRunning then return end
        rejoinRunning = true
        task.spawn(function()
            local lastTry = 0
            while ST.rejoin and not Window.Destroyed do
                task.wait(1)
                local ok, msg = pcall(function()
                    local prompt = CoreGui.RobloxPromptGui.promptOverlay:FindFirstChild("ErrorPrompt")
                    return prompt and prompt.MessageArea.ErrorFrame.ErrorMessage.Text or nil
                end)
                -- Có hộp lỗi và không phải lỗi Teleport thì vào lại đúng server cũ (banana 5869-5876)
                if ok and msg and not string.find(msg, "Teleport") and tick() - lastTry > 10 then
                    lastTry = tick()
                    pcall(function() TeleportS:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp) end)
                end
            end
            rejoinRunning = false
        end)
    end

    -- ---------- Boost Fps ----------
    local function BoostDecor(d)
        if d:IsA("Part") or d:IsA("UnionOperation") or d:IsA("CornerWedgePart") or d:IsA("TrussPart") then
            d.Material = Enum.Material.Plastic
            d.Reflectance = 0
        elseif d:IsA("Decal") or d:IsA("Texture") then
            d.Transparency = 1
        elseif d:IsA("ParticleEmitter") or d:IsA("Trail") then
            if not (d.Parent and d.Parent.Name == "RelicFire") then d.Lifetime = NumberRange.new(0) end
        elseif d:IsA("Explosion") then
            d.BlastPressure = 1
            d.BlastRadius = 1
        elseif d:IsA("Fire") or d:IsA("SpotLight") or d:IsA("Smoke") or d:IsA("Sparkles") then
            d.Enabled = false
        elseif d:IsA("MeshPart") then
            d.Material = Enum.Material.Plastic
            d.Reflectance = 0
            pcall(function() d.TextureID = "rbxassetid://10385902758728956" end)
        end
    end

    local function BoostFps()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 0
        end
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 0
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)

        local n = 0
        for _, d in ipairs(game:GetDescendants()) do
            pcall(BoostDecor, d)
            n = n + 1
            if n % 400 == 0 then task.wait() end
        end
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("BlurEffect") or e:IsA("SunRaysEffect") or e:IsA("ColorCorrectionEffect")
                or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then
                e.Enabled = false
            end
        end

        -- Map và kho Unloaded: ép vật liệu SmoothPlastic, xoá Texture không có Offset (banana 21487-21525)
        task.wait(1)
        local roots = {}
        local map = workspace:FindFirstChild("Map")
        if map then table.insert(roots, map) end
        local unloaded = RS:FindFirstChild("Unloaded")
        if unloaded then table.insert(roots, unloaded) end
        local clock, last = os.clock(), os.clock()
        for _, root in ipairs(roots) do
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("BasePart") then
                    d.Material = Enum.Material.SmoothPlastic
                elseif d:IsA("Texture") and not d:GetAttribute("Offset") then
                    d:Destroy()
                end
                if os.clock() - last > 0.008 then
                    task.wait()
                    last = os.clock()
                end
            end
        end
        pcall(function() lp.PlayerScripts.OptimizerClientActor:SendMessage("Optimize", true) end)
        Notify("Boost Fps: xong")
    end

    -- Hiệu ứng mới sinh ra trong _WorldOrigin cũng bị làm nhẹ (banana 21528-21571)
    local function HookWorldOrigin()
        if ST.boostHooked then return end
        local origin = workspace:FindFirstChild("_WorldOrigin")
        if not origin then return end
        ST.boostHooked = true
        origin.DescendantAdded:Connect(function(d)
            if not ST.boost then return end
            pcall(function()
                if d:IsA("Part") or d:IsA("UnionOperation") or d:IsA("CornerWedgePart") or d:IsA("TrussPart") then
                    d.Transparency = 1
                    d.Material = Enum.Material.Plastic
                    d.Reflectance = 0
                elseif d:IsA("Decal") or d:IsA("Texture") then
                    d.Transparency = 1
                elseif d:IsA("ParticleEmitter") or d:IsA("Trail") then
                    if not (d.Parent and d.Parent.Name == "RelicFire") then
                        d.Enabled = false
                        d.Lifetime = NumberRange.new(0)
                    end
                elseif d:IsA("Explosion") then
                    d.BlastPressure = 1
                    d.BlastRadius = 1
                elseif d:IsA("Fire") or d:IsA("SpotLight") or d:IsA("Smoke") or d:IsA("Sparkles") then
                    d.Enabled = false
                elseif d:IsA("MeshPart") then
                    d.Transparency = 1
                    d.Material = Enum.Material.Plastic
                    d.Reflectance = 0
                end
            end)
        end)
    end

    -- ---------- Toggle GUI ----------
    local KEYS = {
        LeftControl = Enum.KeyCode.LeftControl, RightControl = Enum.KeyCode.RightControl,
        RightShift = Enum.KeyCode.RightShift, RightAlt = Enum.KeyCode.RightAlt,
        Insert = Enum.KeyCode.Insert, Home = Enum.KeyCode["Home"], End = Enum.KeyCode["End"],
        Delete = Enum.KeyCode.Delete, K = Enum.KeyCode.K, F1 = Enum.KeyCode.F1,
    }
    local KEY_ORDER = { "LeftControl", "RightControl", "RightShift", "RightAlt", "Insert", "Home", "End", "Delete", "K", "F1" }

    UIS.InputBegan:Connect(function(input, processed)
        if processed or Window.Destroyed then return end
        if input.KeyCode == ST.guiKey then
            ST.guiVisible = not ST.guiVisible
            pcall(function() Window.ScreenGui.Enabled = ST.guiVisible end)
        end
    end)

    -- ---------- Fast Attack / Super Fast Attack ----------
    local CombatFW, fastRunning = nil, false
    pcall(function()
        local old = require(lp.PlayerScripts.CombatFramework)
        local getups = getgenv().getupvalues or (debug and debug.getupvalues)
        if type(getups) == "function" then
            local ups = getups(old)
            CombatFW = ups and ups[2]
        end
    end)
    pcall(function()
        local shaker = require(RS.Util.CameraShaker)
        if shaker and shaker.Stop then shaker:Stop() end
    end)

    local function FastAttackOnce()
        local controller = CombatFW and CombatFW.activeController
        if not controller then return end
        pcall(function()
            controller.hitboxMagnitude = 55
            controller.timeToNextAttack = 0
            controller.attacking = false
            controller.increment = 3
            controller.blocking = false
            controller.timeToNextBlock = 0
            if controller.attack then controller:attack() end
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.Sit = false end
        end)
    end

    local fastWarned = false
    local function StartFast()
        if fastRunning then return end
        if not CombatFW and not fastWarned then
            fastWarned = true
            Notify("Fast Attack: could not get CombatFramework, executor needs getupvalues support")
        end
        fastRunning = true
        task.spawn(function()
            while (ST.fast or ST.super) and not Window.Destroyed do
                FastAttackOnce()
                task.wait()
            end
            fastRunning = false
        end)
    end

    -- ---------- Giao diện ----------
    local Section = SettingTab:CreateSection("Settings")

    Section:CreateToggle({
        Name = "White Screen", Default = false,
        Callback = function(on)
            ST.white = on == true
            Set3D(not ST.white)
        end,
    })

    Section:CreateToggle({
        Name = "Black Screen", Default = false,
        Callback = function(on)
            ST.black = on == true
            ApplyBlack(ST.black)
        end,
    })

    Section:CreateToggle({
        Name = "Remove Notifications", Default = false,
        Callback = function(on)
            ST.noNoti = on == true
            if ST.noNoti then HookNotifications() end
        end,
    })

    Section:CreateToggle({
        Name = "Auto rejoin Disconnect", Default = false,
        Callback = function(on)
            ST.rejoin = on == true
            if ST.rejoin then StartRejoin() end
        end,
    })

    Section:CreateToggle({
        Name = "Boost Fps", Default = false,
        Callback = function(on)
            ST.boost = on == true
            if ST.boost then
                HookWorldOrigin()
                task.spawn(BoostFps)
            end
        end,
    })

    Section:CreateSelectionBox({
        Name = "Toggle GUI Key", Options = KEY_ORDER, Default = "LeftControl",
        Placeholder = "Toggle GUI Key", Height = 150,
        Callback = function(o) if o and KEYS[o] then ST.guiKey = KEYS[o] end end,
    })

    -- Section "Config": khoá lưu của công tắc đầu phải khớp PhongSave.AutoKey() ("Setting/Config/Load Saved Toggles on Start")
    local ConfigSection = SettingTab:CreateSection("Config")
    ConfigSection:CreateToggle({
        Name = "Load Saved Toggles on Start", Default = PhongSave.AutoRestore(),
        Callback = function() end,
    })
    -- Auto Load Script (banana 21412-21420, 21556-21570): tự chạy lại PhongdzHub sau mỗi lần teleport / hop server.
    -- Link hub cố định (HUB_URL), không còn ô nhập nguồn. Mặc định BẬT: hub móc sự kiện teleport ngay khi dựng xong.
    -- queue_on_teleport được gọi mỗi lần bắt đầu teleport (TeleportState.Started) nên mỗi lần hop chỉ có một bản được xếp hàng.
    local HUB_URL = "https://raw.githubusercontent.com/PHON94/UI-Phong/refs/heads/main/main"
    local AL = { on = true, hooked = false }
    local queueFn = (syn and syn.queue_on_teleport) or queue_on_teleport or (fluxus and fluxus.queue_on_teleport)

    local function BuildQueueCode()
        return string.format("repeat task.wait() until game:IsLoaded()\nlocal ok, err = pcall(function() loadstring(game:HttpGet(%q))() end)\nif not ok then warn('[PhongdzHub] Auto Load Script: ' .. tostring(err)) end", HUB_URL)
    end

    local function QueueNow()
        if not AL.on or not queueFn then return end
        pcall(queueFn, BuildQueueCode())
    end

    local function HookTeleport()
        if AL.hooked then return end
        AL.hooked = true
        lp.OnTeleport:Connect(function(state)
            if state == Enum.TeleportState.Started then QueueNow() end
        end)
    end

    local autoLoadToggle
    autoLoadToggle = ConfigSection:CreateToggle({
        Name = "Auto Load Script", Default = true,
        Callback = function(on)
            AL.on = on == true
            if not AL.on then return end
            if not queueFn then
                Notify("Auto Load Script: executor has no queue_on_teleport")
                task.defer(function() pcall(function() autoLoadToggle:Set(false) end) end)
                return
            end
            HookTeleport()
        end,
    })
    -- Default = true không gọi callback của công tắc, nên móc sự kiện teleport ngay tại đây
    if queueFn then
        HookTeleport()
    else
        task.defer(function() Notify("Auto Load Script: executor has no queue_on_teleport") end)
    end
    ConfigSection:CreateButton({
        Name = "Reset Saved Config",
        Callback = function()
            PhongSave.Reset()
            Notify("Saved settings deleted. Reopen the hub to return to defaults")
        end,
    })

    local FastSection = SettingTab:CreateSection("Fast Attack")

    local fastToggle = FastSection:CreateToggle({
        Name = "Fast Attack", Default = false,
        Callback = function(on)
            ST.fast = on == true
            if ST.fast or ST.super then StartFast() end
        end,
    })

    FastSection:CreateToggle({
        Name = "Super Fast Attack", Default = false,
        Callback = function(on)
            ST.super = on == true
            if ST.super then
                ST.fast = true
                pcall(function() fastToggle:Set(true) end)
                StartFast()
            end
        end,
    })
end

-- =====================================================
-- TAB: STACK FARM — port từ Banana Cat (DevxBananaCat), tab "Stack Farming" (7751-7990) + vòng chạy chính (8386-8946)
--   7 section / 20 công tắc: Auto World, Devil Fruit, Event Game, Boss Rip Indra, Soul Reaper, Dough King, Darkbeard.
--   Cách chạy giống banana: mỗi tick xét các việc theo thứ tự ưu tiên, việc nào "nhận" được thì làm và các việc sau nhường.
--   Banana đặt StackFarm=false để farm chính nhường; ở hub thì tạm huỷ luồng Farm Level / Farm Bones,
--   hết việc ~0.6s thì chạy lại đúng chế độ đang chọn.
-- Khác bản gốc:
--   * Bay bằng BnnToTarget của hub; vũ khí theo tab Setting Farm; đánh bằng ClickM1/SizePart/BringMob của hub.
--   * "Hop Find Darkbeard / Dough King": banana hỏi dịch vụ riêng (SpecialHop, cần Key) để biết server nào có boss.
--     Hub không có dịch vụ đó nên đổi server ngẫu nhiên (__ServerBrowser) tới khi gặp boss. Chỉ đổi khi
--     không thể tự summon (thiếu vật phẩm) để khỏi bỏ server khi đang summon.
--   * Đánh dấu "Ignored" bằng bảng riêng, không gắn IntValue vào object của game.
--   * Danh sách mob Dough King (banana dùng biến P và y không thấy khai báo trong file): cocoa = Cocoa Warrior,
--     Chocolate Bar Battler (nguồn Conjured Cocoa, dòng 2213); cake = Baking Staff, Head Baker, Cake Guard, Cookie Crafter (dòng 6944).
--   * Chưa lưu cài đặt.
-- =====================================================
do
    local Workspace         = workspace
    local CollectionService = game:GetService("CollectionService")

    local SEA = { [1] = { 2753915549, 85211729168715 }, [2] = { 4442272183, 79091703265657 }, [3] = { 7449423635, 100117331123089 } }
    local COCOA_MOBS = { "Cocoa Warrior", "Chocolate Bar Battler" }
    local CAKE_MOBS  = { "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" }
    local ELITE_NAMES = { "Deandre", "Urban", "Diablo" }
    local INDRA_ISLAND_CF = CFrame.new(-1926.78772, 12.1678171, 1739.80884, 0.956294656, 0, -0.292404652, 0, 1, 0, 0.292404652, 0, 0.956294656)
    local BOAT_CASTLE_SPOT = CFrame.new(-5500, 314, -2855)
    local HAUNTED_SPOT = CFrame.new(-9513.466796875, 142.09776306152344, 5528.83740234375)
    local ELITE_SAFE_SPOT = CFrame.new(-12463.8740234375, 374.9144592285156, -7523.77392578125)

    local ST = {
        newWorld = false, thirdWorld = false, chest = false, fruit = false, fruitHop = false,
        factory = false, pirateRaid = false, elite = false, eliteHop = false,
        touchPad = false, summonIndra = false, attackIndra = false,
        attackReaper = false, summonReaper = false,
        attackDough = false, summonDough = false, hopDough = false,
        attackDark = false, summonDark = false, hopDark = false,
    }
    getgenv().PhongST = ST -- Setting Farm: Tween Safe if have Items đọc attackDark / summonDark
    local function AnyOn() for _, v in pairs(ST) do if v then return true end end return false end

    local function InSea(n) return table.find(SEA[n], game.PlaceId) ~= nil end
    local function Hrp() local c = lp.Character return c and c:FindFirstChild("HumanoidRootPart") end
    local function Alive()
        local c = lp.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        return h ~= nil and h.Health > 0 and Hrp() ~= nil
    end
    local function Notify(text) pcall(function() Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 4 }) end) end
    local function Offset()
        return (SelectedWeapon and SelectedWeapon:Get() == "Blox Fruit") and CFrame.new(-7, 20, 0) or CFrame.new(7, 20, 0)
    end

    local function MobAlive(m)
        return m ~= nil and m.Parent ~= nil and m:FindFirstChild("HumanoidRootPart") ~= nil
            and m:FindFirstChildWhichIsA("Humanoid") ~= nil and m:FindFirstChildWhichIsA("Humanoid").Health > 0
    end
    local function NameMatch(q, name)
        if type(q) == "table" then return table.find(q, name) ~= nil end
        return q == name
    end
    -- CheckNameBoss: ReplicatedStorage (boss sắp/đã spawn) rồi tới Workspace.Enemies
    local function CheckBoss(q)
        for _, o in ipairs(game:GetService("ReplicatedStorage"):GetChildren()) do
            if NameMatch(q, o.Name) and MobAlive(o) then return o end
        end
        local en = Workspace:FindFirstChild("Enemies")
        if en then
            for _, o in ipairs(en:GetChildren()) do
                if NameMatch(q, o.Name) and MobAlive(o) then return o end
            end
        end
    end
    -- DetectMob: mob gần nhất trong Workspace.Enemies
    local function DetectMob(q)
        local en, hrp = Workspace:FindFirstChild("Enemies"), Hrp()
        if not en or not hrp then return nil end
        local best, bd = nil, math.huge
        for _, o in ipairs(en:GetChildren()) do
            if NameMatch(q, o.Name) and MobAlive(o) then
                local d = (o.HumanoidRootPart.Position - hrp.Position).Magnitude
                if d < bd then best, bd = o, d end
            end
        end
        return best
    end
    local function HasItem(name)
        return (lp.Character and lp.Character:FindFirstChild(name)) ~= nil or lp.Backpack:FindFirstChild(name) ~= nil
    end
    local function EquipByName(name)
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        local tool = lp.Backpack:FindFirstChild(name)
        if hum and tool and not hum.Sit then pcall(function() hum:EquipTool(tool) end) end
    end

    local invCache, invAt = nil, 0
    local function CountItem(name, n)
        if not invCache or tick() - invAt > 2 then
            local ok, r = pcall(function() return CommF:InvokeServer("getInventory") end)
            if ok and type(r) == "table" then invCache, invAt = r, tick() end
        end
        for _, it in ipairs(invCache or {}) do
            if it.Name == name and it.Count and it.Count >= n then return true end
        end
        return false
    end

    -- Đánh một mục tiêu tới khi chết hoặc công tắc tắt
    local function Fight(mob, on, bring, offset)
        local o = offset or Offset()
        repeat
            task.wait()
            if not Alive() then return end
            SizePart(mob)
            if bring then BringMob(mob) end
            EquipSelectedWeapon()
            ClickM1(mob)
            local r = mob:FindFirstChild("HumanoidRootPart")
            if r then BnnToTarget(r.CFrame * o) end
        until not MobAlive(mob) or not on() or Window.Destroyed
    end

    -- Tìm mob trong danh sách, không thấy thì bay lên spawn point của từng loại (xoay vòng)
    local triedSpawn = {}
    local function SpawnPartFor(name)
        for _, p in ipairs(GetSpawnParts()) do
            if p:IsA("BasePart") and (CleanMobName(p.Name) == name or p:GetAttribute("DisplayName") == name) then return p end
        end
    end
    local function FindOrTravel(list, on)
        local mob = DetectMob(list)
        if mob then return mob, false end
        local name
        for _, n in ipairs(list) do if not triedSpawn[n] then name = n break end end
        if not name then triedSpawn = {} return nil, false end
        triedSpawn[name] = true
        local part = SpawnPartFor(name)
        if not part then return nil, false end
        local t0 = tick()
        repeat
            task.wait()
            local hrp = Hrp()
            if not hrp then return nil, true end
            BnnToTarget(part.CFrame * CFrame.new(0, 60, 0))
        until (part.Position - Hrp().Position).Magnitude <= 100 or DetectMob(list) or not on() or not Alive()
            or Window.Destroyed or tick() - t0 > 60
        task.wait(1)
        return nil, true
    end

    -- Đổi server (banana: HopServer / SpecialHop)
    local lastHop, triedJobs = 0, {}
    local function HopOnce()
        if tick() - lastHop < 8 then return end
        lastHop = tick()
        local browser = game:GetService("ReplicatedStorage"):FindFirstChild("__ServerBrowser")
        if not browser then return end
        for page = 1, 100 do
            local ok, list = pcall(browser.InvokeServer, browser, page)
            if ok and type(list) == "table" then
                for id in pairs(list) do
                    if id ~= game.JobId and not triedJobs[id] then
                        triedJobs[id] = true
                        pcall(browser.InvokeServer, browser, "teleport", id)
                        return
                    end
                end
            end
        end
    end

    local Task = {}

    -- ---------- Auto New World (8398-8444): Sea 1, level >= 700 ----------
    function Task.NewWorld()
        if not ST.newWorld or not InSea(1) or lp.Data.Level.Value < 700 then return false end
        if CommF:InvokeServer("DressrosaQuestProgress", "Dressrosa") ~= 0 then
            local door = Workspace.Map.Ice.Door
            if door.CanCollide then
                if not HasItem("Key") then
                    local keySpot = CFrame.new(4852.2895507813, 5.651451587677, 718.53070068359)
                    if (keySpot.Position - Hrp().Position).Magnitude < 5 then
                        CommF:InvokeServer("DressrosaQuestProgress", "Detective")
                        EquipByName("Key")
                    else
                        BnnToTarget(keySpot)
                    end
                else
                    EquipByName("Key")
                    if lp.Character:FindFirstChild("Key") then BnnToTarget(door.CFrame) end
                end
            else
                local admiral = CheckBoss("Ice Admiral")
                if admiral then Fight(admiral, function() return ST.newWorld end, false) end
            end
        else
            CommF:InvokeServer("TravelDressrosa")
        end
        return true
    end

    -- ---------- Collect Chest khi server spawn God's Chalice / Fist of Darkness (8445-8508 + bộ hẹn giờ 3962-4006) ----------
    local goCollect, collectCount, ignoredChest, ignoredSpawn = false, 0, {}, {}
    local function GetNearestChest()
        local best, bd = nil, math.huge
        for _, c in ipairs(CollectionService:GetTagged("_ChestTagged")) do
            if not c:GetAttribute("IsDisabled") and not ignoredChest[c] and c:IsA("BasePart") then
                local d = lp:DistanceFromCharacter(c.Position)
                if d < bd then best, bd = c, d end
            end
        end
        return best
    end
    local function PathFindChest()
        local origin = Workspace:FindFirstChild("_WorldOrigin")
        local pirates = origin and origin:FindFirstChild("PlayerSpawns") and origin.PlayerSpawns:FindFirstChild("Pirates")
        if not pirates then return nil end
        for _, m in ipairs(pirates:GetChildren()) do
            if m:IsA("Model") and m:FindFirstChild("Part") and not ignoredSpawn[m] then return m end
        end
    end
    local function ClearIgnoredSpawn() ignoredSpawn = {} end
    function Task.Chest()
        if not ST.chest or not goCollect then return false end
        if collectCount >= 10 then goCollect, collectCount = false, 0 end
        local chest = GetNearestChest()
        if chest then
            collectCount = collectCount + 1
            local near0
            repeat
                task.wait()
                if not Alive() then return true end
                if (Hrp().Position - chest.Position).Magnitude <= 5 then
                    if not near0 then near0 = tick()
                    elseif tick() - near0 >= 5 then ignoredChest[chest] = true task.wait(0.1) end
                    pcall(function()
                        VirtualInput:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                        task.wait()
                        VirtualInput:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
                    end)
                end
                BnnToTarget(chest.CFrame, true)
            until not chest.Parent or not ST.chest or chest:GetAttribute("IsDisabled") or ignoredChest[chest]
                or not chest:FindFirstChild("TouchInterest") or Window.Destroyed
            return true
        end
        local m = PathFindChest()
        if m then
            BnnToTarget(m.Part.CFrame)
            if (m.Part.Position - Hrp().Position).Magnitude <= 100 or GetNearestChest() then ignoredSpawn[m] = true end
            return true
        end
        ClearIgnoredSpawn()
        return false
    end

    -- ---------- Auto Third World (StopThirdSea 8128 / SeaThird 8274 / AutoQuestBarito 8190) ----------
    local whitelistedFruit, fruitPrice = nil, {}
    local function BuildFruitLists()
        if whitelistedFruit then return end
        whitelistedFruit = {}
        local ok, fruits = pcall(function() return CommF:InvokeServer("GetFruits", false) end)
        if ok and type(fruits) == "table" then
            for _, f in pairs(fruits) do
                if f.Price and f.Price >= 1000000 then
                    table.insert(whitelistedFruit, string.split(f.Name, "-")[1] .. " Fruit")
                    fruitPrice[f.Name] = f.Price
                end
            end
        end
        fruitPrice["Dragon (East)-Dragon (East)"] = 15000000
        fruitPrice["Dragon (West)-Dragon (West)"] = 15000000
    end
    local function GetBackpackFruits()
        BuildFruitLists()
        local out = {}
        for _, holder in ipairs({ lp.Backpack, lp.Character }) do
            if holder then
                for _, t in ipairs(holder:GetChildren()) do
                    if t:IsA("Tool") and table.find(whitelistedFruit, t.Name) then table.insert(out, t.Name) end
                end
            end
        end
        return out
    end
    local function HoldingAnyFruit()
        for _, holder in ipairs({ lp.Backpack, lp.Character }) do
            if holder then
                for _, t in ipairs(holder:GetChildren()) do
                    if string.find(t.Name, "Fruit") then return t.Name end
                end
            end
        end
    end
    -- trái rẻ nhất (>= 1 triệu) trong kho để đem đổi
    local function TakeFruitInventory()
        BuildFruitLists()
        local ok, inv = pcall(function() return CommF:InvokeServer("getInventory") end)
        if not ok or type(inv) ~= "table" then return nil end
        local bestPrice, bestName = math.huge, nil
        for _, it in pairs(inv) do
            if it.Type == "Blox Fruit" and fruitPrice[it.Name] and fruitPrice[it.Name] < bestPrice then
                bestPrice, bestName = fruitPrice[it.Name], it.Name
            end
        end
        return bestName
    end
    local function BartiloPlate()
        local plates = Workspace.Map.Dressrosa.BartiloPlates
        for i = 1, 8 do
            if plates["Plate" .. i].BrickColor == BrickColor.new("Sand yellow") then return "Plate" .. i end
        end
    end
    local function ShouldThirdSea()
        if not InSea(2) or lp.Data.Level.Value < 1500 then return false end
        if CommF:InvokeServer("BartiloQuestProgress", "Bartilo") == 3 then
            if CommF:InvokeServer("TalkTrevor", "1") ~= 0 then
                if #GetBackpackFruits() >= 1 then return true end
                if not HoldingAnyFruit() and TakeFruitInventory() then
                    CommF:InvokeServer("LoadFruit", TakeFruitInventory())
                end
                return false
            elseif not CommF:InvokeServer("ZQuestProgress", "Check") then
                return CheckBoss("Don Swan") ~= nil
            elseif CommF:InvokeServer("ZQuestProgress", "Check") == 0 then
                return true
            end
            return false
        end
        return true
    end
    local function QuestBartilo()
        local progress = CommF:InvokeServer("BartiloQuestProgress", "Bartilo")
        local on = function() return ST.thirdWorld end
        if progress == 0 then
            local q = lp.PlayerGui.Main.Quest
            local title = q.Container.QuestTitle.Title.Text
            if string.find(title, "Swan Pirates") and string.find(title, "50") and q.Visible then
                local mob = FindOrTravel({ "Swan Pirate" }, on)
                if mob then Fight(mob, function() return ST.thirdWorld and MobAlive(mob) end, true) end
            elseif (Hrp().Position - Vector3.new(-456.28952, 73.0200958, 299.895966)).Magnitude > 8 then
                BnnToTarget(CFrame.new(-456.28952, 73.0200958, 299.895966))
            else
                CommF:InvokeServer("StartQuest", "BartiloQuest", 1)
            end
        elseif progress == 1 then
            local jeremy = CheckBoss("Jeremy")
            if jeremy then Fight(jeremy, on, false) end
        elseif progress == 2 then
            repeat
                task.wait()
                if not Alive() then return end
                if (Hrp().Position - Vector3.new(-1835.65, 10.4325, 1679.75)).Magnitude > 100 then
                    BnnToTarget(CFrame.new(-1835.65, 10.4325, 1679.75))
                else
                    local plateName = BartiloPlate()
                    local plate = plateName and Workspace.Map.Dressrosa.BartiloPlates[plateName]
                    if plate then
                        Hrp().CFrame = plate.CFrame
                        task.wait()
                        pcall(function()
                            firetouchinterest(plate, Hrp(), 0)
                            firetouchinterest(plate, Hrp(), 1)
                        end)
                    end
                end
            until CommF:InvokeServer("BartiloQuestProgress", "Bartilo") == 3 or not ST.thirdWorld or Window.Destroyed
        end
    end
    local function SeaThird()
        if CommF:InvokeServer("TalkTrevor", "1") == 0 and CommF:InvokeServer("ZQuestProgress", "Check") == 1
            and CommF:InvokeServer("ZQuestProgress", "Zou") == 0 then
            CommF:InvokeServer("TravelZou")
        end
        if not (InSea(2) and lp.Data.Level.Value >= 1500) then return end
        if CommF:InvokeServer("BartiloQuestProgress", "Bartilo") ~= 3 then QuestBartilo() return end
        if CommF:InvokeServer("TalkTrevor", "1") ~= 0 then
            if #GetBackpackFruits() >= 1 then
                local spot = CFrame.new(-339.79840087891, 331.86065673828, 643.83178710938)
                BnnToTarget(spot)
                if (spot.Position - Hrp().Position).Magnitude <= 5 and CommF:InvokeServer("TalkTrevor", "1") ~= 1 then
                    for _, n in ipairs(GetBackpackFruits()) do
                        local tool = lp.Backpack:FindFirstChild(n)
                        if tool then pcall(function() lp.Character.Humanoid:EquipTool(tool) end) end
                    end
                    CommF:InvokeServer("TalkTrevor", "1")
                    CommF:InvokeServer("TalkTrevor", "2")
                    CommF:InvokeServer("TalkTrevor", "3")
                end
            elseif not HoldingAnyFruit() and TakeFruitInventory() then
                CommF:InvokeServer("LoadFruit", TakeFruitInventory())
            end
        elseif not CommF:InvokeServer("ZQuestProgress", "Check") then
            local swan = CheckBoss("Don Swan")
            if swan then Fight(swan, function() return ST.thirdWorld end, false) end
        elseif CommF:InvokeServer("ZQuestProgress", "Check") == 0 then
            local indra = Workspace.Map:FindFirstChild("IndraIsland")
            if indra and (Hrp().Position - indra.Part.Position).Magnitude > 1000 then
                BnnToTarget(INDRA_ISLAND_CF)
                if (INDRA_ISLAND_CF.Position - Hrp().Position).Magnitude <= 5 then
                    CommF:InvokeServer("ZQuestProgress", "Begin")
                end
            else
                for _, m in ipairs(Workspace.Enemies:GetChildren()) do
                    if m.Name == "rip_indra" and MobAlive(m) then
                        if (m.HumanoidRootPart.Position - Hrp().Position).Magnitude > 300 then
                            BnnToTarget(m.HumanoidRootPart.CFrame)
                        else
                            repeat
                                task.wait()
                                if not Alive() then return end
                                SizePart(m)
                                BnnToTarget(m.HumanoidRootPart.CFrame * Offset())
                                EquipSelectedWeapon()
                                ClickM1(m)
                            until not Workspace.Enemies:FindFirstChild("rip_indra") or not ST.thirdWorld or Window.Destroyed
                        end
                        break
                    end
                end
            end
        end
    end
    function Task.ThirdWorld()
        if not ST.thirdWorld or not InSea(2) then return false end
        if ShouldThirdSea() then SeaThird() return true end
        return false
    end

    -- ---------- Boss: Darkbeard / Rip Indra / Soul Reaper (8519-8666) ----------
    local function StandOn(part) return (part.Position - Hrp().Position).Magnitude <= 5 end
    function Task.Darkbeard()
        if not ST.attackDark then return false end
        local boss = CheckBoss("Darkbeard")
        if boss then Fight(boss, function() return ST.attackDark end, false) return true end
        local hasFist = HasItem("Fist of Darkness")
        if ST.summonDark and hasFist then
            local det = Workspace.Map.DarkbeardArena.Summoner.Detection
            if StandOn(det) then
                EquipByName("Fist of Darkness")
                pcall(function()
                    local fist = lp.Character["Fist of Darkness"].Handle
                    firetouchinterest(fist, det, 0) firetouchinterest(fist, det, 1)
                    firetouchinterest(Hrp(), det, 0) firetouchinterest(Hrp(), det, 1)
                end)
            else
                BnnToTarget(det.CFrame)
            end
            return true
        end
        if ST.hopDark and not (ST.summonDark and hasFist) then task.spawn(HopOnce) end
        return false
    end
    function Task.Indra()
        if ST.attackIndra then
            local boss = CheckBoss("rip_indra True Form")
            if boss then Fight(boss, function() return ST.attackIndra end, false) return true end
        end
        local function CastleReady()
            local castle = Workspace.Map:FindFirstChild("Boat Castle")
            return castle ~= nil and castle.Summoner.Circle:FindFirstChildOfClass("Part") ~= nil
        end
        local function DetectButtons()
            for _, p in ipairs(Workspace.Map["Boat Castle"].Summoner.Circle:GetChildren()) do
                if p:IsA("Part") and p:FindFirstChild("Part") and p.Part.BrickColor.Name ~= "Lime green" then return p end
            end
        end
        local function TouchPadHaki()
            local pad = DetectButtons()
            if not pad then return end
            local color = pad.BrickColor.Name
            local skin = (color == "Hot pink" and "Winter Sky") or (color == "Really red" and "Pure Red") or (color == "Oyster" and "Snow White")
            if not skin then return end
            pcall(function()
                game:GetService("ReplicatedStorage").Modules.Net["RF/FruitCustomizerRF"]:InvokeServer(
                    { StorageName = skin, Type = "AuraSkin", Context = "Equip" })
            end)
            if skin ~= "Winter Sky" then CommF:InvokeServer("activateColor", skin) end
            BnnToTarget(pad.CFrame)
            task.wait(2)
        end
        if ST.touchPad and ST.summonIndra then
            if HasItem("God's Chalice") then
                if not CastleReady() then BnnToTarget(BOAT_CASTLE_SPOT) return true end
                if DetectButtons() then TouchPadHaki() return true end
                EquipByName("God's Chalice")
                BnnToTarget(Workspace.Map["Boat Castle"].Summoner.Detection.CFrame)
                return true
            end
        elseif ST.touchPad then
            if not CastleReady() then BnnToTarget(BOAT_CASTLE_SPOT) return true end
            if DetectButtons() then TouchPadHaki() end
            return true
        elseif ST.summonIndra and HasItem("God's Chalice") then
            if not CastleReady() then BnnToTarget(BOAT_CASTLE_SPOT) return true end
            EquipByName("God's Chalice")
            BnnToTarget(Workspace.Map["Boat Castle"].Summoner.Detection.CFrame)
            return true
        end
        return false
    end
    function Task.SoulReaper()
        if not ST.attackReaper then return false end
        local boss = CheckBoss("Soul Reaper")
        if boss then Fight(boss, function() return ST.attackReaper end, false) return true end
        if ST.summonReaper and HasItem("Hallow Essence") then
            local castle = Workspace.Map:FindFirstChild("Haunted Castle")
            if not castle or not castle.Summoner:FindFirstChild("Detection") then BnnToTarget(HAUNTED_SPOT) return true end
            local det = castle.Summoner.Detection
            if (Hrp().Position - det.Position).Magnitude > 8 then BnnToTarget(det.CFrame) else EquipByName("Hallow Essence") end
            return true
        end
        return false
    end

    -- ---------- Elite Hunter (8867-8903) ----------
    local function DetectElite()
        for _, o in ipairs(game:GetService("ReplicatedStorage"):GetChildren()) do
            if o:IsA("Model") and table.find(ELITE_NAMES, o.Name) and MobAlive(o) then return o end
        end
        for _, o in ipairs(Workspace.Enemies:GetChildren()) do
            if o:IsA("Model") and table.find(ELITE_NAMES, o.Name) and MobAlive(o) then return o end
        end
    end
    local function RunElite(elite, on)
        local q = lp.PlayerGui.Main.Quest
        if not string.find(q.Container.QuestTitle.Title.Text, elite.Name) or not q.Visible then
            CommF:InvokeServer("AbandonQuest")
            CommF:InvokeServer("EliteHunter")
        else
            Fight(elite, on, false)
        end
    end
    function Task.Elite()
        if not ST.elite then return false end
        local elite = DetectElite()
        if elite then RunElite(elite, function() return ST.elite end) return true end
        if ST.eliteHop then
            if not HasItem("God's Chalice") then HopOnce() else BnnToTarget(ELITE_SAFE_SPOT) end
        end
        return false
    end

    -- ---------- Dough King (8690-8866) ----------
    function Task.DoughKing()
        if not ST.attackDough then return false end
        local on = function() return ST.attackDough end
        local boss = CheckBoss("Dough King")
        if boss then Fight(boss, on, false) return true end
        local hasSweet = HasItem("Sweet Chalice")
        if ST.hopDough and not (ST.summonDough and hasSweet) then task.spawn(HopOnce) end
        if not ST.summonDough then return false end
        if not hasSweet then
            if CommF:InvokeServer("SweetChaliceNpc") == "Where are the items?" then
                if not CountItem("Conjured Cocoa", 10) then
                    local mob, moved = FindOrTravel(COCOA_MOBS, on)
                    if mob then Fight(mob, function() return ST.attackDough and MobAlive(mob) end, true) return true end
                    return moved
                elseif not HasItem("God's Chalice") then
                    local elite = DetectElite()
                    if elite then RunElite(elite, on) return true end
                    Notify("Waiting for Elite Hunter (needs God's Chalice to trade for Sweet Chalice)")
                    task.wait(5)
                    return true
                end
            end
            return false
        end
        local mob, moved = FindOrTravel(CAKE_MOBS, on)
        if mob then Fight(mob, function() return ST.attackDough and MobAlive(mob) end, true) return true end
        return moved
    end

    -- ---------- Auto Factory / Pirate Raid (8905-8945) ----------
    function Task.Factory()
        if not ST.factory then return false end
        local core = CheckBoss("Core")
        if core then Fight(core, function() return ST.factory end, false, CFrame.new(0, 20, 0)) return true end
        return false
    end
    local detectRaidCastle = false
    local function GetPirateRaid(fromRS)
        local folder = fromRS and game:GetService("ReplicatedStorage") or Workspace.Enemies
        for _, v in ipairs(folder:GetChildren()) do
            if v:IsA("Model") and v.Name ~= "Oni2" and not string.find(v.Name, "Boss") and not string.find(v.Name, "Friend")
                and not string.find(v.Name, "Wraith") and v.Name ~= "rip_indra True Form" and MobAlive(v)
                and (v.HumanoidRootPart.Position - Vector3.new(-5543, 313, -2964)).Magnitude < 1000 then
                return v
            end
        end
    end
    function Task.PirateRaid()
        if not ST.pirateRaid then return false end
        local mob = GetPirateRaid() or GetPirateRaid(true)
        if mob then
            detectRaidCastle = true
            local o = Offset()
            repeat
                task.wait()
                if not Alive() then return true end
                EquipSelectedWeapon()
                SizePart(mob)
                ClickM1(mob)
                BnnToTarget(mob.HumanoidRootPart.CFrame * o)
            until not MobAlive(mob) or not ST.pirateRaid or Window.Destroyed
            return true
        elseif detectRaidCastle then
            local t0, found = os.clock(), false
            repeat
                task.wait()
                found = (GetPirateRaid() or GetPirateRaid(true)) ~= nil or found
            until os.clock() - t0 >= 10 or found or not ST.pirateRaid
            if not found then detectRaidCastle = false end
            return true
        end
        return false
    end

    -- ---------- Teleport To Fruit (8947-8965) ----------
    function Task.Fruit()
        if not ST.fruit then return false end
        local fruit
        for _, o in ipairs(Workspace:GetChildren()) do
            if (o:IsA("Tool") or o:IsA("Model")) and string.find(o.Name, "Fruit") and o:FindFirstChild("Handle") then fruit = o break end
        end
        if fruit then
            if (fruit.Handle.Position - Hrp().Position).Magnitude <= 5 then
                getgenv().noclip = false
                pcall(function()
                    VirtualInput:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                    task.wait()
                    VirtualInput:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
                end)
            else
                BnnToTarget(fruit.Handle.CFrame, true)
            end
            return true
        elseif ST.fruitHop then
            HopOnce()
            task.wait(5)
        end
        return false
    end

    -- ---------- Vòng chạy chính + nhường farm chính ----------
    local ORDER = { "NewWorld", "Chest", "ThirdWorld", "Darkbeard", "Indra", "SoulReaper", "DoughKing", "Elite", "Factory", "PirateRaid", "Fruit" }
    local paused, loopRunning, idleTicks = false, false, 0

    local function PauseMainFarm()
        if paused then return end
        if farmRunning and farmThread then
            pcall(task.cancel, farmThread)
            farmThread = nil
            paused = true
            pcall(CancelFlight)
        end
    end
    local function ResumeMainFarm()
        if not paused then return end
        paused = false
        if farmRunning and farmThread == nil then
            if farmMode == "Farm Level" then farmThread = task.spawn(farmLevelLoop)
            elseif farmMode == "Farm Bones" then farmThread = task.spawn(farmBonesLoop) end
        end
    end

    local function StackLoop()
        if loopRunning then return end
        loopRunning = true
        local warned = {}
        while AnyOn() and not Window.Destroyed do
            task.wait(0.1)
            if Alive() then
                local acted = false
                for _, name in ipairs(ORDER) do
                    local ok, res = pcall(Task[name])
                    if not ok then
                        if not warned[name] then warned[name] = true Notify("Stack Farm (" .. name .. ") error: " .. tostring(res)) end
                    elseif res then
                        acted = true
                        break
                    end
                end
                if acted then
                    idleTicks = 0
                    PauseMainFarm()
                else
                    idleTicks = idleTicks + 1
                    if idleTicks >= 6 then ResumeMainFarm() end
                end
            end
        end
        loopRunning = false
        ResumeMainFarm()
        if not farmRunning then pcall(CancelFlight) end
    end

    -- Bộ hẹn giờ Chalice / Fist of Darkness: còn <= 5s thì bật cờ đi nhặt rương (3962-4006)
    local chestTimerRunning = false
    local function ChestTimer()
        if chestTimerRunning then return end
        chestTimerRunning = true
        while ST.chest and not Window.Destroyed do
            task.wait(0.25)
            pcall(function()
                local oldest, bestTime = nil, math.huge
                local origin = Workspace:FindFirstChild("_WorldOrigin")
                for _, l in ipairs(origin.Locations:GetChildren()) do
                    local t = l:GetAttribute("TimeIn")
                    if t and t < bestTime then oldest, bestTime = l, t end
                end
                if oldest then
                    local e, period = tick() - 25200 - bestTime, 14400
                    local left = period - e % period
                    if math.floor(left / 3600) == 0 and math.floor(left % 3600 / 60) == 0 and math.floor(left % 60) <= 5 then
                        goCollect = true
                    end
                end
            end)
        end
        chestTimerRunning = false
    end

    local function Set(key, on, extra)
        ST[key] = on == true
        if ST[key] and extra then extra() end
        if AnyOn() then task.spawn(StackLoop) end
    end
    local function NeedAttack(key, label)
        if not ST[key] then Notify("Turn on " .. label .. " first") end
    end

    -- Dough King: có Sweet Chalice thì spam CakePrinceSpawner (7939-7945)
    local cakeSpam = false
    local function CakeSpawnerLoop()
        if cakeSpam then return end
        cakeSpam = true
        while ST.summonDough and not Window.Destroyed do
            task.wait(0.25)
            if HasItem("Sweet Chalice") then pcall(function() CommF:InvokeServer("CakePrinceSpawner") end) end
        end
        cakeSpam = false
    end

    -- ---------- UI ----------
    local function AddToggle(section, name, desc, key, extra)
        local ctl = section:CreateToggle({ Name = name, Default = false, Callback = function(on) Set(key, on, extra and function() extra(on) end) end })
        return ctl
    end

    local WorldSection = StackFarmTab:CreateSection("Auto World")
    AddToggle(WorldSection, "Auto New World", nil, "newWorld")
    AddToggle(WorldSection, "Auto Third World", nil, "thirdWorld")

    local FruitSection = StackFarmTab:CreateSection("Devil Fruit")
    AddToggle(FruitSection, "Collect Chest When Server Spawn God's Chalice or Fist of Darkness", nil, "chest", function() task.spawn(ChestTimer) end)
    AddToggle(FruitSection, "Teleport To Fruit", nil, "fruit")
    AddToggle(FruitSection, "Teleport To Fruit [ Hop Server ]", nil, "fruitHop")

    local EventSection = StackFarmTab:CreateSection("Event Game")
    AddToggle(EventSection, "Auto Factory", nil, "factory")
    AddToggle(EventSection, "Auto Pirate Raid", nil, "pirateRaid")

    local IndraSection = StackFarmTab:CreateSection("Boss Rip Indra")
    AddToggle(IndraSection, "Auto Elite Hunter", nil, "elite")
    AddToggle(IndraSection, "Hop Server Elite Hunter", "Hop if u have God chalice and teleport in safezone", "eliteHop")
    AddToggle(IndraSection, "Auto Touch Pad Haki", nil, "touchPad")
    AddToggle(IndraSection, "Auto Summon Rip Indra", nil, "summonIndra")
    AddToggle(IndraSection, "Attack Rip Indra", nil, "attackIndra")

    local ReaperSection = StackFarmTab:CreateSection("Boss Soul Reaper")
    AddToggle(ReaperSection, "Attack Soul Reaper", nil, "attackReaper")
    AddToggle(ReaperSection, "Summon Soul Reaper", nil, "summonReaper", function() NeedAttack("attackReaper", "Attack Soul Reaper") end)

    local DoughSection = StackFarmTab:CreateSection("Boss Dough King")
    AddToggle(DoughSection, "Attack Dough King", nil, "attackDough")
    AddToggle(DoughSection, "Summon Dough King", nil, "summonDough", function()
        NeedAttack("attackDough", "Attack Dough King")
        task.spawn(CakeSpawnerLoop)
    end)
    AddToggle(DoughSection, "Hop Find Dough King", nil, "hopDough", function() NeedAttack("attackDough", "Attack Dough King") end)

    local DarkSection = StackFarmTab:CreateSection("Boss Darkbeard")
    AddToggle(DarkSection, "Attack Darkbeard", nil, "attackDark")
    AddToggle(DarkSection, "Summon Darkbeard", nil, "summonDark", function() NeedAttack("attackDark", "Attack Darkbeard") end)
    AddToggle(DarkSection, "Hop Find Darkbeard", nil, "hopDark", function() NeedAttack("attackDark", "Attack Darkbeard") end)
end


-- =====================================================
-- TAB: FRUITS AND RAID,DUNGE — port từ Banana Cat (DevxBananaCat 10807-11854, page "Fruits and Raid,Dunge")
-- Thứ tự giống banana:
--   Devil Fruit : Random Devil Fruit, Auto Store Fruit, Blox Fruit Sniper Shop, Buy Blox Fruit Sniper Shop
--   Raids       : Select Raid, Get Fruit In Inventory Low Beli, Auto Raid, Hop Sever Raid, Auto Awake Fruit
--   Multi Raid  : Select Player Multi Raid, Refresh Player, Account Buy Chip, Account Pick Slot Raid, Auto Multi Raid
--   Join Dungeon: Select Account Join, Refresh Player, Min Player Join Dungeon, Select Difficulty,
--                 Account Start Dungeon, Auto Join Dungeon
--   Dungeon     : Select Weapon Dungeon, Select Card Priority, Auto Attack Dungeon, Auto Pick Card Dungeon
-- Ghi chú port:
--   * Vòng lặp Random Devil Fruit / Store / Sniper Shop / Awake nằm riêng ở banana (line 21671-21696), ở đây mỗi công tắc tự chạy vòng 0.5s.
--   * toTarget của banana → BnnToTarget của hub; UsedualFlock → EquipSelectedWeapon; BringMobRaid → BringMob của hub
--     (dùng công tắc Bring Mob / Bring Mob Count ở Setting Farm).
--   * Bỏ: Kill Aura Only Raid And Volcano + Time Delay Kill (hub chưa có), Webhook Store Fruit (hub chưa có tab Webhook).
--   * HopServer của banana là vòng lặp chạy mãi; ở đây đổi server một lần rồi chờ 5 giây như banana.
--   * Select Player Multi Raid: chỉ tính người chơi đang được chọn (banana duyệt cả mục false, và lỗi khi người đó đã thoát).
--   * Chưa lưu cài đặt vào file (giống Sea Event / Stack Farm).
-- Cả khối nằm trong do-block và gom trạng thái vào bảng FR: hub sát giới hạn 200 biến local.
-- =====================================================
do
    local RS        = ReplicatedStorage

    local SEA2 = { 4442272183, 79091703265657 }
    local SEA3 = { 7449423635, 100117331123089 }

    -- ---------- Trạng thái (Settings[...] của banana) ----------
    local FR = {
        randomFruit = false, storeFruit = false, sniperSet = {}, sniperBuy = false,
        raid = nil, lowBeli = false, autoRaid = false, hopRaid = false, awake = false,
        multiPlayers = {}, accBuyChip = false, accPickSlot = false, multiRaid = false,
        joinAccount = nil, minPlayers = 2, difficulty = "Normal", accStart = false, autoJoin = false,
        dungeonWeapon = "Melee", cards = {}, attackDungeon = false, pickCard = false,
        buychip = true,      -- getgenv().buychip của banana
        waitgoraid = false,  -- getgenv().waitgoraid
        tickCastle = 0,      -- getgenv().TickTeleCastle
        nextFloorFlag = false,
    }

    -- ---------- Hàm dùng chung ----------
    local function Notify(text)
        pcall(function() Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 4 }) end)
    end
    local warnedAt = {}
    local function WarnOnce(key, text)
        if warnedAt[key] and tick() - warnedAt[key] < 15 then return end
        warnedAt[key] = tick()
        warn("[Fruits/Raid] " .. text)
    end
    local function Hrp()
        local c = lp.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end
    local function Hum()
        local c = lp.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end
    local function MobAlive(m)
        if not m or not m.Parent or not m:FindFirstChild("HumanoidRootPart") then return false end
        local h = m:FindFirstChildWhichIsA("Humanoid")
        return h ~= nil and h.Health > 0
    end
    local function HasItem(name)
        return (lp.Character and lp.Character:FindFirstChild(name)) ~= nil
            or (lp.Backpack and lp.Backpack:FindFirstChild(name)) ~= nil
    end
    local function InSea(ids) return table.find(ids, game.PlaceId) ~= nil end
    local function WeaponOffset(cat)
        if cat == "Blox Fruit" then return CFrame.new(-7, 20, 0) end
        return CFrame.new(10, 20, 0)
    end

    -- Chạy fn mỗi `interval` giây khi FR[key] còn bật; token chặn tạo trùng vòng lặp
    local running = {}
    local function Loop(key, on, interval, fn)
        FR[key] = on == true
        if not FR[key] or running[key] then return end
        running[key] = true
        task.spawn(function()
            while FR[key] and not Window.Destroyed do
                local ok, err = pcall(fn)
                if not ok then WarnOnce(key, key .. ": " .. tostring(err)) end
                task.wait(interval)
            end
            running[key] = nil
        end)
    end

    local function EquipCategory(cat)
        local tool = NameWeapon(cat)
        local hum = Hum()
        if tool and hum and tool.Parent ~= lp.Character then
            pcall(function() hum:EquipTool(tool) end)
        end
        return tool
    end

    -- Đổi server một lần (banana: HopServer → __ServerBrowser)
    FR.lastHop, FR.triedJobs = 0, {}
    local function HopOnce()
        if tick() - FR.lastHop < 8 then return end
        FR.lastHop = tick()
        local browser = RS:FindFirstChild("__ServerBrowser")
        if not browser then return end
        for page = 1, 100 do
            local ok, list = pcall(browser.InvokeServer, browser, page)
            if ok and type(list) == "table" then
                for id in pairs(list) do
                    if id ~= game.JobId and not FR.triedJobs[id] then
                        FR.triedJobs[id] = true
                        pcall(browser.InvokeServer, browser, "teleport", id)
                        return
                    end
                end
            end
        end
    end

    -- ---------- Danh sách trái (TableDevilFruit / whitelistedfruit / tablefruitausea3 của banana 2145-2160) ----------
    local fruitPrice, fruitNames = nil, {}
    local function BuildFruitLists()
        if fruitPrice then return end
        fruitPrice = {}
        local ok, fruits = pcall(function() return CommF:InvokeServer("GetFruits", false) end)
        if ok and type(fruits) == "table" then
            for _, f in pairs(fruits) do
                if f.Name then table.insert(fruitNames, f.Name) end
                if f.Price and f.Price >= 1000000 then fruitPrice[f.Name] = f.Price end
            end
        end
        fruitPrice["Dragon (East)-Dragon (East)"] = 15000000
        fruitPrice["Dragon (West)-Dragon (West)"] = 15000000
        table.sort(fruitNames)
    end
    local function CheckFruitplr()
        local found
        for _, holder in ipairs({ lp.Backpack, lp.Character }) do
            if holder then
                for _, t in ipairs(holder:GetChildren()) do
                    if string.find(t.Name, "Fruit") then found = t.Name end
                end
            end
        end
        return found
    end
    -- cheap = true: trái trong kho KHÔNG nằm trong nhóm >= 1 triệu (đem đi đổi raid); false: trái rẻ nhất >= 1 triệu
    local function TakeFruitInventory(cheap)
        BuildFruitLists()
        local ok, inv = pcall(function() return CommF:InvokeServer("getInventory") end)
        if not ok or type(inv) ~= "table" then return nil end
        local bestPrice, bestName = math.huge, nil
        for _, it in pairs(inv) do
            if it.Type == "Blox Fruit" then
                if not cheap then
                    local p = fruitPrice[it.Name]
                    if p and p < bestPrice then bestPrice, bestName = p, it.Name end
                elseif not fruitPrice[it.Name] then
                    return it.Name
                end
            end
        end
        return bestName
    end
    local function GetPathFruit()
        for _, o in ipairs(workspace:GetChildren()) do
            if (o:IsA("Tool") or o:IsA("Model")) and string.find(o.Name, "Fruit") and o:FindFirstChild("Handle") then
                return o
            end
        end
    end

    -- =====================================================
    -- DEVIL FRUIT
    -- =====================================================
    -- Random Devil Fruit (banana 11305-11332 + vòng lặp 21671): quay trái bằng banner Cousin
    pcall(function() FR.spinner = require(RS.Controllers.UI.Spinner) end)
    pcall(function() FR.banner = require(RS.Controllers.BannerClient) end)

    local function BannerBoxName()
        local item = FR.banner and FR.banner.TryGetBannerItemIfActiveAsync()
        if item and item.BoxName then return item.BoxName end
        return "DLCBoxData"
    end
    local function RandomFruit()
        local box = BannerBoxName()
        local a, p, y = CommF:InvokeServer("Cousin", "Check", box)
        if (p or 0) < 50 then return false end
        if (a or 0) < (y or math.huge) then return false end
        if CommF:InvokeServer("Cousin", "CheckTime", box) ~= true then return false end
        return CommF:InvokeServer("Cousin", box) == 1
    end
    local function RandomFruitStep()
        local gui = lp.PlayerGui:FindFirstChild("SpinnerWindow")
        if not gui or not gui.Enabled then
            RandomFruit()
        elseif gui.Enabled and gui.AboveSpinner.Navigation.CloseButton.Visible and FR.spinner then
            FR.spinner:Close()
        end
    end

    -- StoreFruit (banana 11349-11371), bỏ phần Webhook Store Fruit
    local function StoreFruit(holder)
        if not holder then return end
        for _, tool in ipairs(holder:GetChildren()) do
            if tool:IsA("Tool") and string.find(tool.Name, "Fruit") and not tool:FindFirstChild("Ignored") then
                local base = string.gsub(tool.Name, " Fruit", "")
                local id = tool:GetAttribute("OriginalName") or (base .. "-" .. base)
                pcall(function() CommF:InvokeServer("StoreFruit", id, tool) end)
                Instance.new("IntValue", tool).Name = "Ignored"
                task.wait(2)
            end
        end
    end

    -- BuyFruitShop (banana 11372-11387): mua trái trong danh sách sniper khi đang giảm giá
    local function BuyFruitShop()
        local ok, fruits = pcall(function() return CommF:InvokeServer("GetFruits", false) end)
        if not ok or type(fruits) ~= "table" then return end
        local sale
        for _, f in pairs(fruits) do
            if FR.sniperSet[f.Name] and f.OnSale then sale = f.Name break end
        end
        local cur = lp.Data and lp.Data:FindFirstChild("DevilFruit")
        if sale and not (cur and FR.sniperSet[cur.Value]) then
            CommF:InvokeServer("PurchaseRawFruit", sale)
        end
    end

    -- =====================================================
    -- RAIDS
    -- =====================================================
    local function RaidLocations()
        local o = workspace:FindFirstChild("_WorldOrigin")
        return o and o:FindFirstChild("Locations")
    end
    local function RaidTimerVisible()
        local ok, v = pcall(function() return lp.PlayerGui.Main.TopHUDList.RaidTimer.Visible end)
        return ok and v == true
    end
    local function CheckInRaid()
        local locs = RaidLocations()
        if not locs then return false end
        for _, c in ipairs(locs:GetChildren()) do
            if string.find(c.Name, "Island ") and c:IsA("BasePart") and lp:DistanceFromCharacter(c.Position) < 3000 then
                return true
            end
        end
        return false
    end
    local function GetLastRaidIsland()
        local locs = RaidLocations()
        if not locs then return nil end
        local best, bestIsland = 0, nil
        for _, c in ipairs(locs:GetChildren()) do
            if string.find(c.Name, "Island ") and c:IsA("BasePart") and lp:DistanceFromCharacter(c.Position) < 3000 then
                local n = tonumber((c.Name:gsub("Island ", "")))
                if n and best < n then best, bestIsland = n, c end
            end
        end
        return bestIsland
    end
    local function DetectMobRaid()
        local enemies = workspace:FindFirstChild("Enemies")
        if not enemies then return nil end
        for _, m in ipairs(enemies:GetChildren()) do
            if MobAlive(m) and lp:DistanceFromCharacter(m.HumanoidRootPart.Position) <= 400 then return m end
        end
    end
    -- Nút triệu hồi raid: Sea 2 = CircleIsland, Sea 3 = Boat Castle
    local function RaidSummonMain()
        local map = workspace:FindFirstChild("Map")
        if not map then return nil end
        local holder
        if InSea(SEA2) then
            holder = map:FindFirstChild("CircleIsland")
        elseif InSea(SEA3) then
            holder = map:FindFirstChild("Boat Castle")
        end
        local summon = holder and holder:FindFirstChild("RaidSummon2")
        local button = summon and summon:FindFirstChild("Button")
        return button and button:FindFirstChild("Main")
    end
    local CASTLE_SPOT = CFrame.new(-5500, 314, -2855)

    -- Đánh hết mob trong raid; trả về true nếu đang ở trong raid
    local function FightRaid(isOn)
        FR.waitgoraid, FR.buychip = true, true
        local mob = DetectMobRaid()
        if mob then
            repeat
                task.wait()
                local r = mob:FindFirstChild("HumanoidRootPart")
                if not r then break end
                EquipSelectedWeapon()
                ClickM1(mob)
                SizePart(mob)
                BringMobRaid(mob)
                local cat = (SelectedWeapon and SelectedWeapon:Get()) or "Melee"
                BnnToTarget(r.CFrame * WeaponOffset(cat))
            until not MobAlive(mob) or not isOn() or Window.Destroyed
        else
            local island = GetLastRaidIsland()
            if island then
                if island.Name == "Island 2" and FR.raid == "Phoenix" then
                    BnnToTarget(island.CFrame * CFrame.new(300, 60, 0))
                else
                    BnnToTarget(island.CFrame * CFrame.new(0, 60, 0))
                end
            end
        end
    end

    -- Auto Raid (banana 10997-11115)
    local function AutoRaidStep()
        local main = RaidSummonMain()
        local inRaid = RaidTimerVisible() and CheckInRaid()

        if not RaidTimerVisible() and not CheckInRaid() then
            if tick() - FR.tickCastle < 5 then return end
            if not main then
                BnnToTarget(CASTLE_SPOT)
                return
            end
        end

        if HasItem("Special Microchip") then
            if FR.waitgoraid then
                task.wait(5)
                FR.waitgoraid = false
            end
            FR.buychip = false
            if main then fireclickdetector(main.ClickDetector) end
            FR.tickCastle = tick()
            CancelFlightOnly()
            return
        end

        if inRaid then
            FightRaid(function() return FR.autoRaid end)
            return
        end

        local level = lp.Data and lp.Data:FindFirstChild("Level")
        if FR.buychip and level and level.Value >= 1100 and not RaidTimerVisible()
            and not HasItem("Special Microchip") and not CheckInRaid() then
            if FR.hopRaid then
                local fruit = GetPathFruit()
                if fruit then
                    local hrp = Hrp()
                    if hrp and (fruit.Handle.Position - hrp.Position).Magnitude > 5 then
                        BnnToTarget(fruit.Handle.CFrame, true)
                    end
                    return
                elseif not CheckFruitplr() then
                    HopOnce()
                    task.wait(5)
                    return
                end
            end
            if not CheckFruitplr() and FR.lowBeli then
                local cheap = TakeFruitInventory(true)
                if cheap then CommF:InvokeServer("LoadFruit", cheap) end
            end
            CommF:InvokeServer("RaidsNpc", "Check")
            CommF:InvokeServer("RaidsNpc", "Select", FR.raid or "Flame")
            task.wait(1)
        end
    end

    -- =====================================================
    -- MULTI RAID (banana 11132-11304)
    -- =====================================================
    local function DetectSlotRaid(model)
        for _, c in ipairs(model:GetChildren()) do
            if c:FindFirstChild("Hitbox") then
                local color = c:FindFirstChild("Color")
                local name = color and color:IsA("BasePart") and color.BrickColor.Name
                if name ~= "Lime green" then return c end
            end
        end
    end
    local function NearSlotRaid(model)
        for _, c in ipairs(model:GetChildren()) do
            local hb = c:FindFirstChild("Hitbox")
            if hb and lp:DistanceFromCharacter(hb.Position) < 10 then return true end
        end
        return false
    end
    -- true khi mọi người chơi đã chọn đã đứng đủ gần các ô (không còn ai > 10 studs)
    local function DetectMultiStartRaid(model)
        local far = 0
        if #FR.multiPlayers > 0 then
            for _, c in ipairs(model:GetChildren()) do
                local hb = c:FindFirstChild("Hitbox")
                if hb then
                    for _, name in ipairs(FR.multiPlayers) do
                        local p = Players:FindFirstChild(name)
                        if p and p.Character and p:DistanceFromCharacter(hb.Position) > 10 then far = far + 1 end
                    end
                end
            end
        end
        return far == 0
    end
    local function MultiRaidStep()
        local main = RaidSummonMain()
        if not main then
            if not RaidTimerVisible() and not CheckInRaid() then
                BnnToTarget(CASTLE_SPOT)
            end
            return
        end
        local padModel = main.Parent and main.Parent.Parent
        if not padModel then return end

        if FR.accPickSlot then
            if not RaidTimerVisible() and not CheckInRaid() and not NearSlotRaid(padModel) then
                task.wait(Random.new():NextNumber(0, 2))
                local slot = DetectSlotRaid(padModel)
                if slot then BnnToTarget(slot.Hitbox.CFrame * CFrame.new(0, -2, 0)) end
            end
        end

        if HasItem("Special Microchip") then
            if FR.waitgoraid then
                task.wait(5)
                FR.waitgoraid = false
            end
            FR.buychip = false
            if DetectMultiStartRaid(padModel) and FR.accBuyChip then
                fireclickdetector(main.ClickDetector)
            end
            CancelFlightOnly()
            return
        end

        if RaidTimerVisible() and CheckInRaid() then
            FR.waitgoraid, FR.buychip = true, true
            local mob = DetectMobRaid()
            if mob then
                repeat
                    task.wait()
                    local r = mob:FindFirstChild("HumanoidRootPart")
                    if not r then break end
                    EquipSelectedWeapon()
                    ClickM1(mob)
                    local cat = (SelectedWeapon and SelectedWeapon:Get()) or "Melee"
                    BnnToTarget(r.CFrame * WeaponOffset(cat))
                until not MobAlive(mob) or not FR.multiRaid or Window.Destroyed
            else
                local island = GetLastRaidIsland()
                if island then
                    if island.Name == "Island 2" and FR.raid == "Phoenix" then
                        BnnToTarget(island.CFrame * CFrame.new(300, 60, 0))
                    else
                        BnnToTarget(island.CFrame * CFrame.new(0, 60, 0))
                    end
                end
            end
            return
        end

        local level = lp.Data and lp.Data:FindFirstChild("Level")
        if FR.accBuyChip and FR.buychip and level and level.Value >= 1100 and not RaidTimerVisible()
            and not HasItem("Special Microchip") and not CheckInRaid() then
            if not CheckFruitplr() and FR.lowBeli then
                local cheap = TakeFruitInventory(true)
                if cheap then CommF:InvokeServer("LoadFruit", cheap) end
            end
            CommF:InvokeServer("RaidsNpc", "Check")
            CommF:InvokeServer("RaidsNpc", "Select", FR.raid or "Flame")
            task.wait(1)
        end
    end

    -- =====================================================
    -- JOIN DUNGEON (banana 11388-11506)
    -- =====================================================
    local function DetectNamePlayer()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp and not table.find(list, p.Name) then table.insert(list, p.Name) end
        end
        table.sort(list)
        return list
    end
    local function DetectPadJoinDungeon(initiatedByMe)
        local hub = workspace.Map:FindFirstChild("Simulation Hub")
        local pads = hub and hub:FindFirstChild("Pads")
        if not pads then return nil end
        for _, pad in ipairs(pads:GetChildren()) do
            if (initiatedByMe and pad:GetAttribute("Initiator") == lp.UserId)
                or pad:GetAttribute("NumPlayersOnPad") == 0 then
                return pad
            end
        end
    end
    local function JoinDungeonStep()
        local rep = RS:FindFirstChild("DungeonReplicationObjects")
        if rep and rep:FindFirstChildWhichIsA("Folder") then return end -- đã ở trong dungeon
        local menu = lp.PlayerGui:FindFirstChild("DungeonQueueSettingsMenu")
        local menuOpen = menu ~= nil and menu.Enabled

        if FR.accStart then
            if not menuOpen then
                local pad = DetectPadJoinDungeon()
                if pad and pad.PrimaryPart then BnnToTarget(pad.PrimaryPart.CFrame * CFrame.new(0, 5, 0)) end
            else
                local pad = DetectPadJoinDungeon(true)
                if not pad then return end
                local count = pad:GetAttribute("NumPlayersOnPad") or 0
                local diff = FR.difficulty or "Normal"
                local changed = pad:FindFirstChild("DungeonSettingsChanged")
                if not changed then return end
                if pad:GetAttribute("Difficulty") ~= diff then changed:FireServer("Difficulty", diff) end
                if count >= (FR.minPlayers or 2) then
                    changed:FireServer("Start")
                    task.wait(2)
                end
            end
        elseif not menuOpen then
            local plr = Players:FindFirstChild(FR.joinAccount or "")
            local r = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            if r then BnnToTarget(r.CFrame) end
        end
    end

    -- =====================================================
    -- DUNGEON (banana 11507-11844)
    -- =====================================================
    local function GetInfoDungeon(guid)
        local rep = RS:FindFirstChild("DungeonReplicationObjects")
        return rep and rep:FindFirstChild(guid, true)
    end
    local function GetCurrentFloor()
        local guid = lp:GetAttribute("ExplorerGUID")
        local info = guid and GetInfoDungeon(guid)
        return info and info:GetAttribute("FloorId")
    end
    local function GetHightFloor()
        local guid = lp:GetAttribute("ExplorerGUID")
        local info = guid and GetInfoDungeon(guid)
        local p = info and info.Parent and info.Parent.Parent
        return p and p:GetAttribute("CurrentExploredLevel")
    end
    local function IsPointInsideModel(model, point)
        if not model or not model:IsA("Model") then return false end
        local cf, size = model:GetBoundingBox()
        local rel, half = cf:PointToObjectSpace(point), size * 0.5
        return math.abs(rel.X) <= half.X and math.abs(rel.Y) <= half.Y and math.abs(rel.Z) <= half.Z
    end
    local function CurrentFloorModel()
        local floor = GetHightFloor()
        local dungeon = workspace.Map:FindFirstChild("Dungeon")
        return floor and dungeon and dungeon:FindFirstChild(tostring(floor))
    end
    local function DetectMobDungeon()
        local hrp = Hrp()
        local model = hrp and CurrentFloorModel()
        if not model then return nil end
        local best, bestDist = nil, math.huge
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            if MobAlive(m) and m.Name ~= "Blank Buddy" and IsPointInsideModel(model, m.HumanoidRootPart.Position) then
                local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
                if d < bestDist then best, bestDist = m, d end
            end
        end
        return best
    end
    local function DetectPropHitboxPlaceholder()
        local hrp = Hrp()
        local model = hrp and CurrentFloorModel()
        if not model then return nil end
        local best, bestDist = nil, math.huge
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            if MobAlive(m) and m.Name == "PropHitboxPlaceholder"
                and IsPointInsideModel(model, m.HumanoidRootPart.Position) then
                local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
                if d < bestDist then best, bestDist = m, d end
            end
        end
        return best
    end

    -- Thẻ buff: ExplorerBuffs (banana 11606-11646)
    local DisplayNameToKey, CardNames = {}, {}
    local function StripFont(s) return (s:gsub("<.->", "")) end
    do
        local ok, buffs = pcall(function() return require(RS.DungeonShared.ExplorerBuffs) end)
        if ok and type(buffs) == "table" and buffs.ExplorerBuffs then
            for key, b in pairs(buffs.ExplorerBuffs) do
                if b.DisplayName then DisplayNameToKey[StripFont(b.DisplayName)] = key end
            end
            for _, key in ipairs({ "Lifesteal", "AllCooldown", "AttackSpeedMultiplier", "FruitTAPCooldown", "Armor",
                "Sniper", "Overflow", "Gun", "Sword", "Melee", "Fruit", "Defense" }) do
                local b = buffs.ExplorerBuffs[key]
                if b and b.DisplayName then table.insert(CardNames, StripFont(b.DisplayName)) end
            end
        else
            WarnOnce("noBuffs", "Could not read DungeonShared.ExplorerBuffs, Select Card Priority will be empty.")
        end
    end
    local function IsSkillCooldown(key)
        if not key or not key:find("Cooldown") then return false end
        return key:find("ZCooldown") ~= nil or key:find("XCooldown") ~= nil
            or key:find("CCooldown") ~= nil or key:find("VCooldown") ~= nil
    end
    local function Fire(button)
        local n = 0
        if getconnections then
            for _, c in pairs(getconnections(button.Activated)) do
                pcall(c.Function)
                n = n + 1
            end
        end
        return n > 0
    end
    -- AutoPickDungeonCard (banana 11673-11712)
    local function AutoPickDungeonCard()
        local priority = FR.cards or {}
        local bestRank, bestButton, all = math.huge, nil, {}
        for _, gui in ipairs(lp.PlayerGui:GetChildren()) do
            local nameLabel = gui:FindFirstChild("DisplayName", true)
            local desc = gui:FindFirstChild("BuffDescription", true)
            local button = gui:FindFirstChildWhichIsA("TextButton", true)
            if nameLabel and desc and button and nameLabel:IsA("TextLabel") then
                local key = DisplayNameToKey[StripFont(nameLabel.Text)]
                if key and not IsSkillCooldown(key) then
                    for rank, display in ipairs(priority) do
                        if DisplayNameToKey[display] == key then
                            if rank < bestRank then bestRank, bestButton = rank, button end
                            break
                        end
                    end
                    table.insert(all, button)
                end
            end
        end
        if bestButton then return Fire(bestButton) end
        if #all > 0 then return Fire(all[math.random(1, #all)]) end
        return false
    end

    -- ShootM1 của banana (6202-6270), dùng cho vũ khí Gun không phải Dragonstorm
    local function ShootM1(mob)
        task.spawn(function()
            pcall(function()
                local gunTool = NameWeapon("Gun")
                local char = lp.Character
                local gun = gunTool and char and char:FindFirstChild(gunTool.Name)
                if not gun then return end
                local util = require(RS.Modules.CombatUtil)
                if util:IsGunReloading(gun) then return end
                local r = mob:FindFirstChild("HumanoidRootPart")
                if not r then return end
                if gun.Name == "Skull Guitar" then
                    gun.RemoteEvent:FireServer("TAP", r.Position)
                elseif getupvalues and debug and debug.getupvalue and debug.setupvalue then
                    local fn = getupvalues(require(RS.Controllers.CombatController).Attack)[9]
                    local a, b, c, d, e, f, g = debug.getupvalue(fn, 15), debug.getupvalue(fn, 13),
                        debug.getupvalue(fn, 16), debug.getupvalue(fn, 17), debug.getupvalue(fn, 14),
                        debug.getupvalue(fn, 12), debug.getupvalue(fn, 18)
                    local y = f * b
                    local p = ((e * b + f * a) % c * c + y) % d
                    e = math.floor(p / c)
                    f = p - e * c
                    g = g + 1
                    debug.setupvalue(fn, 15, a); debug.setupvalue(fn, 13, b); debug.setupvalue(fn, 16, c)
                    debug.setupvalue(fn, 17, d); debug.setupvalue(fn, 14, e); debug.setupvalue(fn, 12, f)
                    debug.setupvalue(fn, 18, g)
                    RS.Remotes.Validator2:FireServer(math.floor(p / d * 16777215), g)
                    local shoot = RS.Modules.Net:FindFirstChild("RE/ShootGunEvent")
                    if gun.Name == "Cannon" then
                        shoot:FireServer(mob)
                    else
                        shoot:FireServer(r.Position, { r })
                    end
                else
                    WarnOnce("noGunUpvalue", "Executor does not support getupvalues/debug.setupvalue so gun M1 cannot fire.")
                    return
                end
                local cd = gun:FindFirstChild("Cooldown")
                task.wait(cd and cd.Value or 0.3)
            end)
        end)
    end

    -- ClickM1Dungeon (banana 6149): Blox Fruit → UseFruitM1, còn lại AttackFunction(30)
    local function ClickM1Dungeon(mob, wide)
        if not mob or not mob.Parent then return end
        if FR.dungeonWeapon == "Blox Fruit" and UseFruitM1(mob) then return end
        AttackFunction(wide and 80 or 30)
    end

    -- Một lượt đánh mục tiêu trong dungeon; trả về false khi phải thoát vòng
    local function HitDungeonTarget(mob)
        local cat = FR.dungeonWeapon or "Melee"
        EquipCategory(cat)
        local r = mob:FindFirstChild("HumanoidRootPart")
        if not r then return false end
        if cat == "Gun" then
            local gun = NameWeapon("Gun")
            if gun and gun.Name == "Dragonstorm" then
                local spam = getgenv().PhongSpamDragonstorm
                if spam then spam(r) end
            else
                ShootM1(mob)
            end
        else
            ClickM1Dungeon(mob)
        end
        SizePart(mob)
        if cat == "Blox Fruit" then
            BnnToTarget(r.CFrame * CFrame.new(-7, 12, 0))
        else
            BnnToTarget(r.CFrame * CFrame.new(10, 20, 0))
        end
        return true
    end

    local function AutoAttackDungeonStep()
        local hum = Hum()
        if not hum or hum.Health <= 0 then return end
        local cur, high = GetCurrentFloor(), GetHightFloor()
        if not cur or not high then return end

        if cur ~= high then
            -- chưa ở tầng cao nhất: bay tới cổng thoát của tầng trước để lên tầng
            FR.nextFloorFlag = true
            local prev = workspace.Map.Dungeon:FindFirstChild(tostring(high - 1))
            local exit = prev and prev:FindFirstChild("ExitTeleporter")
            local root = exit and exit:FindFirstChild("Root")
            if root and root:FindFirstChild("TouchInterest") then
                if lp:DistanceFromCharacter(root.Position) > 15 then
                    task.wait(1)
                    BnnToTarget(root.CFrame * CFrame.new(0, 5, 0))
                else
                    task.wait(3)
                end
            end
            return
        end
        if FR.nextFloorFlag then
            CancelFlightOnly() -- banana: TweenManager.CancelCurrent()
            FR.nextFloorFlag = false
        end

        local mob, prop = DetectMobDungeon(), DetectPropHitboxPlaceholder()
        if not mob or not MobAlive(mob) then return end

        local function stillHere()
            local c = GetCurrentFloor()
            return FR.attackDungeon and not Window.Destroyed and c ~= nil and c == GetHightFloor()
        end
        local function alive() local h = Hum() return h ~= nil and h.Health > 0 end

        if prop then
            -- có vật cản PropHitboxPlaceholder: đập nó trước
            repeat
                task.wait()
                if not stillHere() or not MobAlive(prop) then break end
                if not HitDungeonTarget(prop) then break end
            until not alive()
        else
            repeat
                task.wait()
                if not stillHere() or not MobAlive(mob) then break end
                if not HitDungeonTarget(mob) then break end
            until not alive() or DetectPropHitboxPlaceholder() ~= nil
        end
    end

    -- =====================================================
    -- GIAO DIỆN — đúng thứ tự tab "Fruits and Raid,Dunge" của banana
    -- =====================================================
    local function AddToggle(section, name, desc, callback)
        section:CreateToggle({ Name = name, Desc = desc, Default = false, Callback = callback })
    end
    local function AddButton(section, name, callback)
        local function run()
            local ok, err = pcall(callback)
            if not ok then Notify(name .. ": error " .. tostring(err)) end
        end
        local made = false
        if type(section.CreateActionButton) == "function" then
            made = pcall(function()
                section:CreateActionButton({
                    Name = name, Callback = run,
                    Height = 30, ButtonWidth = 72, ButtonHeight = 22, TextSize = 11,
                })
            end)
        end
        if not made then section:CreateButton({ Name = name, Callback = run }) end
    end

    -- Thư viện chưa có SetOptions: tìm khung theo tên rồi dựng lại ở cùng vị trí (giống Refresh Player của Sea Event)
    local function FindBoxHolder(className, title)
        local roots = {}
        pcall(function() if gethui then table.insert(roots, gethui()) end end)
        table.insert(roots, game:GetService("CoreGui"))
        table.insert(roots, lp:FindFirstChildOfClass("PlayerGui"))
        for _, root in ipairs(roots) do
            for _, d in ipairs(root:GetDescendants()) do
                if d.Name == className and d:IsA("Frame") then
                    local header = d:FindFirstChild("SelectionHeader")
                    if header then
                        for _, t in ipairs(header:GetDescendants()) do
                            if t:IsA("TextLabel") and t.Text == title then return d end
                        end
                    end
                end
            end
        end
        return nil
    end
    local function RebuildBox(className, title, build)
        local old = FindBoxHolder(className, title)
        if not old then
            Notify("Could not find box " .. title .. " to refresh.")
            return
        end
        local order = old.LayoutOrder
        old.Name = className .. "Old"
        build()
        local new = FindBoxHolder(className, title)
        if new then new.LayoutOrder = order end
        old:Destroy()
    end

    -- Hộp chọn nhiều; thư viện cũ không có thì rơi về các công tắc riêng (giữ thứ tự chọn)
    local function AddMulti(section, name, options, defaults, onChange, height)
        if type(section.CreateMultiSelectionBox) == "function" then
            return section:CreateMultiSelectionBox({
                Name = name, Options = options, Defaults = defaults, Height = height or 150,
                Callback = function(list) onChange(list) end,
            })
        end
        local picked = {}
        for _, o in ipairs(options) do
            section:CreateToggle({
                Name = name .. ": " .. o, Default = table.find(defaults or {}, o) ~= nil,
                Callback = function(on)
                    local idx = table.find(picked, o)
                    if on and not idx then table.insert(picked, o) end
                    if not on and idx then table.remove(picked, idx) end
                    onChange(table.clone(picked))
                end,
            })
        end
    end

    -- ---------- Devil Fruit ----------
    do
        local DevilFruitSection = FruitRaidTab:CreateSection("Devil Fruit")

        AddToggle(DevilFruitSection, "Random Devil Fruit", nil,
            function(on) Loop("randomFruit", on, 0.5, RandomFruitStep) end)
        AddToggle(DevilFruitSection, "Auto Store Fruit", nil,
            function(on)
                Loop("storeFruit", on, 0.5, function()
                    StoreFruit(lp.Backpack)
                    StoreFruit(lp.Character)
                end)
            end)
        BuildFruitLists()
        AddMulti(DevilFruitSection, "Blox Fruit Sniper Shop", fruitNames, nil, function(list)
            local set = {}
            for _, n in ipairs(list) do set[n] = true end
            FR.sniperSet = set
        end, 170)
        AddToggle(DevilFruitSection, "Buy Blox Fruit Sniper Shop", nil,
            function(on) Loop("sniperBuy", on, 0.5, BuyFruitShop) end)
    end

    -- ---------- Raids ----------
    do
        local RaidsSection = FruitRaidTab:CreateSection("Raids")

        local raidList = {}
        pcall(function()
            for _, group in pairs(require(RS.Raids)) do
                if type(group) == "table" then
                    for _, name in pairs(group) do
                        if type(name) == "string" and not table.find(raidList, name) then table.insert(raidList, name) end
                    end
                end
            end
        end)
        if #raidList == 0 then
            raidList = { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" }
            WarnOnce("noRaids", "Could not read ReplicatedStorage.Raids, using the default raid list.")
        end
        RaidsSection:CreateSelectionBox({
            Name = "Select Raid", Options = raidList, Placeholder = "Select Raid", Height = 150,
            Callback = function(o) FR.raid = o end,
        })
        AddToggle(RaidsSection, "Get Fruit In Inventory Low Beli", nil,
            function(on) FR.lowBeli = on == true end)
        AddToggle(RaidsSection, "Auto Raid", nil, function(on)
            if on then FR.buychip = true end
            Loop("autoRaid", on, 0, AutoRaidStep)
        end)
        AddToggle(RaidsSection, "Hop Sever Raid", nil, function(on)
            FR.hopRaid = on == true
            if FR.hopRaid and not FR.autoRaid then Notify("Turn On Auto Raid Plz") end
        end)
        AddToggle(RaidsSection, "Auto Awake Fruit", nil, function(on)
            Loop("awake", on, 0.5, function()
                CommF:InvokeServer("Awakener", "Check")
                CommF:InvokeServer("Awakener", "Awaken")
            end)
        end)
    end

    -- ---------- Multi Raid ----------
    do
        local MultiRaidsSection = FruitRaidTab:CreateSection("Multi Raid")

        local function BuildMultiPlayerBox()
            return AddMulti(MultiRaidsSection, "Select Player Multi Raid", DetectNamePlayer(), FR.multiPlayers,
                function(list) FR.multiPlayers = list end)
        end
        BuildMultiPlayerBox()
        AddButton(MultiRaidsSection, "Refresh Player", function()
            if type(MultiRaidsSection.CreateMultiSelectionBox) ~= "function" then return end
            RebuildBox("MultiSelectionBox", "Select Player Multi Raid", BuildMultiPlayerBox)
        end)
        AddToggle(MultiRaidsSection, "Account Buy Chip", nil, function(on) FR.accBuyChip = on == true end)
        AddToggle(MultiRaidsSection, "Account Pick Slot Raid", nil, function(on) FR.accPickSlot = on == true end)
        AddToggle(MultiRaidsSection, "Auto Multi Raid", nil, function(on)
            Loop("multiRaid", on, 0.1, MultiRaidStep)
        end)
    end

    -- ---------- Join Dungeon ----------
    do
        local DungeonJoinSection = FruitRaidTab:CreateSection("Join Dungeon")

        local function BuildJoinBox()
            return DungeonJoinSection:CreateSelectionBox({
                Name = "Select Account Join", Options = DetectNamePlayer(), Placeholder = "Select Account Join",
                Height = 130, Default = FR.joinAccount,
                Callback = function(o) FR.joinAccount = o end,
            })
        end
        BuildJoinBox()
        AddButton(DungeonJoinSection, "Refresh Player", function()
            RebuildBox("SelectionBox", "Select Account Join", BuildJoinBox)
        end)
        DungeonJoinSection:CreateSlider({
            Name = "Min Player Join Dungeon", Min = 0, Max = 4, Default = 2,
            Callback = function(v) FR.minPlayers = math.floor(v) end,
        })
        DungeonJoinSection:CreateSelectionBox({
            Name = "Select Difficulty", Options = { "Normal", "Hard", "Challenge" },
            Placeholder = "Select Difficulty", Height = 110, Default = "Normal",
            Callback = function(o) FR.difficulty = o or "Normal" end,
        })
        AddToggle(DungeonJoinSection, "Account Start Dungeon", "Account Start Dungeon",
            function(on) FR.accStart = on == true end)
        AddToggle(DungeonJoinSection, "Auto Join Dungeon", "Auto Join Dungeon",
            function(on) Loop("autoJoin", on, 0, JoinDungeonStep) end)
    end

    -- ---------- Dungeon ----------
    do
        local DungeonSection = FruitRaidTab:CreateSection("Dungeon")

        DungeonSection:CreateSelectionBox({
            Name = "Select Weapon Dungeon", Options = { "Melee", "Sword", "Blox Fruit", "Gun" },
            Placeholder = "Select Weapon Dungeon", Height = 120, Default = "Melee",
            Callback = function(o) FR.dungeonWeapon = o or "Melee" end,
        })
        -- Select Card Priority: thứ tự bấm chọn = thứ tự ưu tiên (hộp chọn nhiều giữ thứ tự)
        AddMulti(DungeonSection, "Select Card Priority", CardNames, nil, function(list) FR.cards = list end, 170)
        AddToggle(DungeonSection, "Auto Attack Dungeon", "Auto Attack Mob and go next Floor",
            function(on) Loop("attackDungeon", on, 0, AutoAttackDungeonStep) end)
        AddToggle(DungeonSection, "Auto Pick Card Dungeon", nil,
            function(on) Loop("pickCard", on, 0, AutoPickDungeonCard) end)
    end
end



-- =====================================================
-- TAB: GET AND UPGRADE ITEMS — port từ Banana Cat (DevxBananaCat 17328-19360)
--   Get Items       : Auto Trade Bone, Buy Legendary Sword, Buy Haki Color, Hop Server, Rainbow Haki, Soul Guitar,
--                     Select Method Hop CDK1, CDK, Yama, Tushita, TTK, Saber, Craft Shark Anchor, Yoru Mini x2
--   Mastery Weapon  : Auto Farm Mastery 600 Melees / Sword In Inventory (bật Mastery Farm của hub, cần Start Farm)
--   Upgrade Weapon  : Auto Upgrade Sword / Gun Inventory
-- Khác bản gốc: SpecialHop/HopServer → đổi server ngẫu nhiên; UsedualFlock → EquipSelectedWeapon; toTarget → BnnToTarget.
-- Ghi chú chi tiết từng nhóm nằm cuối mỗi khối "-- NOTES". Chưa lưu cài đặt vào file.
-- =====================================================
do
    local VirtualInputManager = game:GetService("VirtualInputManager")
    local GU
    -- ---------- Hàm dùng chung của tab Get and Upgrade Items ----------
    GU = {
        on = {},          -- cờ bật/tắt từng chức năng (thay Settings["..."] của banana)
        cdkHop = {},      -- Select Method Hop CDK1: [tên lựa chọn] = true
        lastErr = {}, loops = {}, lastHop = 0, triedJobs = {}, inv = nil, invAt = 0,
    }
    PhongGU = GU -- xuất cho tab Volcano Event (Inventory, FindNpc)

    function GU.Notify(text)
        pcall(function() Window:Notify({ Title = "PhongdzHub", Content = text, Duration = 4 }) end)
    end

    -- Chạy fn mỗi `interval` giây khi GU.on[key] còn bật; token GU.loops[key] chặn tạo trùng vòng lặp
    function GU.Loop(key, on, interval, fn)
        GU.on[key] = on == true
        if not GU.on[key] or GU.loops[key] then return end
        GU.loops[key] = true
        task.spawn(function()
            while GU.on[key] and not Window.Destroyed do
                local ok, err = pcall(fn)
                if not ok and GU.lastErr[key] ~= tostring(err) then
                    GU.lastErr[key] = tostring(err)
                    warn("[Get Items] " .. key .. ": " .. tostring(err))
                    -- Hiện lỗi lên màn hình (trước đây chỉ ghi console F9 nên công tắc trông như "đứng im không phản ứng")
                    if GU.A_NotifyOnce then
                        pcall(GU.A_NotifyOnce, "err_" .. key, "[" .. key .. "] error: " .. string.sub(tostring(err), 1, 160), 8)
                    end
                end
                task.wait(interval)
            end
            GU.loops[key] = nil
        end)
    end

    function GU.Hrp()
        local c = lp.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end
    function GU.Hum()
        local c = lp.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end
    function GU.Alive(m)
        if not m or not m.Parent then return false end
        local h = m:FindFirstChildWhichIsA("Humanoid")
        return h ~= nil and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") ~= nil
    end
    function GU.Dist(position)
        local hrp = GU.Hrp()
        if not hrp or not position then return math.huge end
        return (hrp.Position - position).Magnitude
    end
    function GU.WeaponCat()
        return (SelectedWeapon and SelectedWeapon:Get()) or "Melee"
    end
    -- Vị trí đứng đánh theo kiểu banana: Blox Fruit (-7,20,0), còn lại (7,20,0)
    function GU.AttackOffset()
        return GU.WeaponCat() == "Blox Fruit" and CFrame.new(-7, 20, 0) or CFrame.new(7, 20, 0)
    end
    -- equiptool(NameWeapon(tip)) của banana
    function GU.EquipTip(tip)
        local tool = NameWeapon(tip)
        local hum = GU.Hum()
        if tool and hum and tool.Parent ~= lp.Character then
            pcall(function() hum:EquipTool(tool) end)
        end
        return tool
    end
    function GU.EquipByName(name)
        local hum = GU.Hum()
        local tool = (lp.Character and lp.Character:FindFirstChild(name)) or lp.Backpack:FindFirstChild(name)
        if tool and hum and tool.Parent ~= lp.Character then
            pcall(function() hum:EquipTool(tool) end)
        end
        return tool
    end
    function GU.PressKey(code, hold)
        pcall(function() VirtualInputManager:SendKeyEvent(true, code, false, game) end)
        task.wait(hold or 0)
        pcall(function() VirtualInputManager:SendKeyEvent(false, code, false, game) end)
    end

    -- Boss/mob: banana CheckNameBoss (Enemies rồi ReplicatedStorage), DetectMob (gần nhất trong Enemies)
    function GU.FindBoss(names)
        local list = type(names) == "table" and names or { names }
        for _, root in ipairs({ workspace:FindFirstChild("Enemies"), ReplicatedStorage }) do
            if root then
                for _, m in ipairs(root:GetChildren()) do
                    if table.find(list, m.Name) and GU.Alive(m) then return m end
                end
            end
        end
        return nil
    end
    function GU.NearestMob(names)
        local hrp = GU.Hrp()
        local enemies = workspace:FindFirstChild("Enemies")
        if not hrp or not enemies then return nil end
        local list = type(names) == "table" and names or { names }
        local held = PhongHeldBringTarget and PhongHeldBringTarget(list)
        if held then return held end
        local best, bestDist = nil, math.huge
        for _, m in ipairs(enemies:GetChildren()) do
            if table.find(list, m.Name) and GU.Alive(m) then
                local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
                if d < bestDist then best, bestDist = m, d end
            end
        end
        return best
    end
    -- DetectPartSpawnMob(name, skipIgnored): điểm spawn gần nhất, bỏ qua part có con "Ignored" khi skipIgnored
    function GU.SpawnFor(name, skipIgnored)
        local hrp = GU.Hrp()
        if not hrp then return nil end
        local best, bestDist = nil, math.huge
        for _, p in ipairs(GetSpawnParts()) do
            if p.Parent and not (skipIgnored and p:FindFirstChild("Ignored"))
                and (CleanMobName(p.Name) == name or CleanMobName(p:GetAttribute("DisplayName")) == name) then
                local d = (p.Position - hrp.Position).Magnitude
                if d < bestDist then best, bestDist = p, d end
            end
        end
        return best
    end
    -- DeleteIgnoredMobSpawn: xoá cờ Ignored ở mọi điểm spawn
    function GU.ClearIgnored()
        for _, p in ipairs(GetSpawnParts()) do
            local flag = p:FindFirstChild("Ignored")
            if flag then flag:Destroy() end
        end
    end
    -- DetectNpc: NPC đã load gần nhất, rồi tới NPCManager
    function GU.FindNpc(name)
        local hrp = GU.Hrp()
        if not hrp then return nil end
        local best, bestDist = nil, math.huge
        for _, folder in ipairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
            if folder then
                for _, npc in ipairs(folder:GetChildren()) do
                    if npc.Name == name and npc:FindFirstChild("HumanoidRootPart") then
                        local d = (hrp.Position - npc.HumanoidRootPart.Position).Magnitude
                        if d < bestDist then best, bestDist = npc, d end
                    end
                end
            end
        end
        if best then return best end
        local ok, inst = pcall(function()
            return require(ReplicatedStorage.NPCManager).getNPCsByName(name)[1]._modelState._instance
        end)
        return ok and inst or nil
    end

    -- Đánh một mục tiêu cho tới khi chết / hết điều kiện (mẫu repeat … until lặp lại khắp banana).
    -- stillOn() trả false thì dừng. bring = true thì gom quái (BringMob).
    function GU.Kill(mob, stillOn, bring)
        repeat
            task.wait()
            if not GU.Alive(mob) then break end
            SizePart(mob)
            if bring then BringMob(mob) end
            EquipSelectedWeapon()
            ClickM1(mob)
            BnnToTarget(mob.HumanoidRootPart.CFrame * GU.AttackOffset())
        until not GU.Alive(mob) or Window.Destroyed or (stillOn and not stillOn())
    end

    -- Kho đồ: tên → số lượng. Ưu tiên ItemReplicationService như banana, rồi getInventory, rồi Backpack/Character
    function GU.Inventory()
        if GU.inv and tick() - GU.invAt < 1 then return GU.inv end
        local items = {}
        pcall(function()
            local IRS = require(ReplicatedStorage:WaitForChild("ItemReplicationService"))
            local cfg = require(ReplicatedStorage:WaitForChild("ItemConfig"))
            local KEYS = IRS.KEYS
            for _, item in IRS:GetItems(KEYS.QUANTITY) do
                if item.Value and item.Value > 0 then
                    local ok, c = pcall(function() return cfg.match(item.ItemId):unwrap() end)
                    if ok and c and c.Display then
                        local key = c.Index and c.Index.StorageKey
                        local nm = c.Display.Category == "Blox Fruit" and (key or c.Display.Name) or (c.Display.Name or key)
                        if nm then items[nm] = (items[nm] or 0) + item.Value end
                    end
                end
            end
        end)
        pcall(function()
            local inv = CommF:InvokeServer("getInventory")
            if type(inv) == "table" then
                for _, it in pairs(inv) do
                    if type(it) == "table" and it.Name and not items[it.Name] then
                        items[it.Name] = tonumber(it.Count) or 1
                    end
                end
            end
        end)
        for _, container in ipairs({ lp.Backpack, lp.Character }) do
            if container then
                for _, c in ipairs(container:GetChildren()) do
                    if not items[c.Name] then items[c.Name] = 1 end
                end
            end
        end
        GU.inv, GU.invAt = items, tick()
        return items
    end
    function GU.HasItem(name) return (GU.Inventory()[name] or 0) > 0 end          -- CheckItemInventory
    function GU.CountItem(name, need) return (GU.Inventory()[name] or 0) >= (need or 1) end -- CheckCountItem(name, n)
    function GU.ResetInventory() GU.inv = nil end

    -- Đổi server một lần (HopServer / SpecialHop không có dịch vụ nên dùng đổi ngẫu nhiên)
    function GU.Hop()
        if tick() - GU.lastHop < 8 then return end
        GU.lastHop = tick()
        local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
        if not browser then return end
        for page = 1, 100 do
            local ok, list = pcall(browser.InvokeServer, browser, page)
            if ok and type(list) == "table" then
                for id in pairs(list) do
                    if id ~= game.JobId and not GU.triedJobs[id] then
                        GU.triedJobs[id] = true
                        pcall(browser.InvokeServer, browser, "teleport", id)
                        return
                    end
                end
            end
        end
    end


-- INTERVAL tradeBone: 0.5
-- INTERVAL legendary: 0.5
-- INTERVAL hakiColor: 0.5
-- INTERVAL sharkAnchor: 0.1
-- INTERVAL yoru: 0.1
-- (yoruHop không có vòng riêng: chỉ là cờ GU.on.yoruHop đọc bên trong GU.YoruStep)

-- ======================= Dữ liệu =======================
GU.A_EliteNames = { "Deandre", "Urban", "Diablo" }
GU.A_LegHaki = { "Winter Sky", "Pure Red", "Snow White" }
GU.A_chestCount = 0          -- biến `f` của banana (đếm chest đã đi)
GU.A_chestHopDefault = 20    -- "Value Collect Chest to Hop" mặc định 20; UI có thể gán GU.A_chestHop = số
GU.A_BoatCastleSpot = CFrame.new(-5500, 314, -2855) -- điểm của hub để tới Boat Castle khi map chưa load
GU.A_lastNoti = {}

-- ======================= Helper (sao từ banana / khối Stack Farm của hub) =======================
function GU.A_NotifyOnce(key, text, gap)
    if tick() - (GU.A_lastNoti[key] or 0) < (gap or 5) then return end
    GU.A_lastNoti[key] = tick()
    GU.Notify(text)
end

-- DetectItemPlr
function GU.A_HasTool(name)
    return (lp.Character and lp.Character:FindFirstChild(name)) ~= nil
        or lp.Backpack:FindFirstChild(name) ~= nil
end

-- DetectEliteHunter: ReplicatedStorage rồi Workspace.Enemies
function GU.A_DetectEliteHunter()
    local roots = { ReplicatedStorage, workspace:FindFirstChild("Enemies") }
    for _, root in ipairs(roots) do
        if root then
            for _, m in ipairs(root:GetChildren()) do
                if m:IsA("Model") and table.find(GU.A_EliteNames, m.Name) and GU.Alive(m) then return m end
            end
        end
    end
    return nil
end

-- GetNearestChest: chest tag gần nhất, bỏ qua IsDisabled và chest có con "Ignored"
function GU.A_GetNearestChest()
    local CollectionService = game:GetService("CollectionService")
    local best, bestDist = nil, math.huge
    for _, c in ipairs(CollectionService:GetTagged("_ChestTagged")) do
        if c:IsA("BasePart") and not c:GetAttribute("IsDisabled") and not c:FindFirstChild("Ignored") then
            local d = lp:DistanceFromCharacter(c.Position)
            if d < bestDist then best, bestDist = c, d end
        end
    end
    return best
end

function GU.A_PiratesSpawns()
    local origin = workspace:FindFirstChild("_WorldOrigin")
    local ps = origin and origin:FindFirstChild("PlayerSpawns")
    return ps and ps:FindFirstChild("Pirates")
end

-- PathFindChest: model spawn Pirates có "Part" và chưa bị đánh dấu Ignored
function GU.A_PathFindChest()
    local pirates = GU.A_PiratesSpawns()
    if not pirates then return nil end
    for _, m in ipairs(pirates:GetChildren()) do
        if m:IsA("Model") and m:FindFirstChild("Part") and not m:FindFirstChild("Ignored") then return m end
    end
    return nil
end

function GU.A_MarkIgnored(inst)
    if inst and inst.Parent and not inst:FindFirstChild("Ignored") then
        local v = Instance.new("IntValue")
        v.Name = "Ignored"
        v.Parent = inst
    end
end

function GU.A_ClearPiratesIgnored()
    local pirates = GU.A_PiratesSpawns()
    if not pirates then return end
    for _, m in ipairs(pirates:GetChildren()) do
        local flag = m:FindFirstChild("Ignored")
        if flag then flag:Destroy() end
    end
end

-- IsMisisngLegHaki: chuỗi tên haki huyền thoại chưa mở khoá (nil nếu đủ)
function GU.A_MissingLegHaki()
    local missing
    local ok, colors = pcall(function() return CommF:InvokeServer("getColors") end)
    if not ok or type(colors) ~= "table" then return nil end
    for _, c in pairs(colors) do
        if table.find(GU.A_LegHaki, c.HiddenName) and not c.Unlocked then
            missing = missing and (missing .. ", " .. c.HiddenName) or c.HiddenName
        end
    end
    return missing
end

-- DetectButtons: nút chưa sáng "Lime green" của Boat Castle
function GU.A_DetectButtons()
    local castle = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Boat Castle")
    local circle = castle and castle:FindFirstChild("Summoner") and castle.Summoner:FindFirstChild("Circle")
    if not circle then return nil end
    for _, p in ipairs(circle:GetChildren()) do
        if p:IsA("Part") and p:FindFirstChild("Part") and p.Part.BrickColor.Name ~= "Lime green" then return p end
    end
    return nil
end

-- TouchPadHaki
function GU.A_TouchPadHaki()
    local pad = GU.A_DetectButtons()
    if not pad then return end
    local color = pad.BrickColor.Name
    local skin = (color == "Hot pink" and "Winter Sky") or (color == "Really red" and "Pure Red")
        or (color == "Oyster" and "Snow White")
    if not skin then return end
    pcall(function()
        ReplicatedStorage.Modules.Net:FindFirstChild("RF/FruitCustomizerRF"):InvokeServer(
            { StorageName = skin, Type = "AuraSkin", Context = "Equip" })
    end)
    -- banana: Winter Sky chỉ equip; Pure Red / Snow White thêm activateColor
    if skin ~= "Winter Sky" then
        pcall(function() CommF:InvokeServer("activateColor", skin) end)
    end
    BnnToTarget(pad.CFrame)
    task.wait(2)
end

function GU.A_Craft(recipe)
    pcall(function()
        ReplicatedStorage.Modules.Net:FindFirstChild("RF/Craft"):InvokeServer("Craft", recipe, 1, {})
    end)
end

-- CheckSwordLegendary: banana gọi hàm này nhưng KHÔNG có định nghĩa trong file (xem NOTES).
-- Gần nhất có thể: trả về true nếu còn kiếm huyền thoại chưa có (để tiếp tục hop), false nếu đủ.
GU.A_LegendarySwords = { "Shisui", "Wando", "Saddi" }
function GU.A_CheckSwordLegendary()
    GU.ResetInventory()
    for _, name in ipairs(GU.A_LegendarySwords) do
        if not GU.HasItem(name) then return true end
    end
    return false
end

-- ======================= Các bước =======================

-- Auto Trade Bone
function GU.TradeBoneStep()
    CommF:InvokeServer("Bones", "Buy", 1, 1)
end

-- Auto Buy Legendary Sword (+ Hop Server [Haki color or Legendary Sword])
function GU.LegendaryStep()
    CommF:InvokeServer("LegendarySwordDealer", "2")
    if GU.on.hopSwordHaki then
        if GU.A_CheckSwordLegendary() then
            GU.Hop() -- banana: SpecialHop(b) qua dịch vụ có Key
        else
            GU.A_NotifyOnce("fullsword", "Full Sword Legendary", 5)
        end
    end
end

-- Auto Buy Haki Color
function GU.HakiColorStep()
    CommF:InvokeServer("ColorsDealer", "2")
    if GU.on.hopSwordHaki then
        GU.Hop()
    end
end

-- Auto Craft Item Shark Anchor
function GU.SharkAnchorStep()
    if GU.HasItem("Shark Anchor") then
        GU.A_NotifyOnce("sharkdone", "Done Shark Anchor", 5)
        task.wait(5)
        return
    end
    if GU.HasItem("Monster Magnet") then return end
    if not GU.HasItem("Shark Tooth Necklace") and GU.CountItem("Mutant Tooth", 1) and GU.CountItem("Shark Tooth", 5) then
        GU.A_Craft("ToothNecklace")
    elseif not GU.HasItem("Terror Jaw") and GU.CountItem("Mutant Tooth", 2) and GU.CountItem("Shark Tooth", 5)
        and GU.CountItem("Terror Eyes", 1) and GU.CountItem("Fool's Gold", 10) then
        GU.A_Craft("TerrorJaw")
    elseif GU.HasItem("Shark Tooth Necklace") and GU.HasItem("Terror Jaw") and GU.CountItem("Terror Eyes", 2)
        and GU.CountItem("Shark Tooth", 10) and GU.CountItem("Electric Wing", 10) and GU.CountItem("Fool's Gold", 20) then
        GU.A_Craft("SharkAnchor")
    end
end

-- Auto Yoru Mini (+ Auto Yoru Mini (Hop Server) qua GU.on.yoruHop)
function GU.YoruStep()
    local stillOn = function() return GU.on.yoru end
    GU.ResetInventory()
    if GU.HasItem("Dark Dagger") then
        GU.A_NotifyOnce("yoruhave", "u haved Yoru Mini", 5)
        return
    end

    -- 1) rip_indra đã xuất hiện: đánh
    local indra = GU.FindBoss("rip_indra True Form")
    if indra then
        GU.Kill(indra, stillOn, false)
        return
    end

    -- 2) chưa có God's Chalice
    if not GU.A_HasTool("God's Chalice") then
        local elite = GU.A_DetectEliteHunter()
        if elite then
            local questText, questVisible = "", false
            pcall(function()
                local q = lp.PlayerGui.Main.Quest
                questText, questVisible = q.Container.QuestTitle.Title.Text, q.Visible
            end)
            if not string.find(questText, elite.Name, 1, true) or not questVisible then
                CommF:InvokeServer("AbandonQuest")
                CommF:InvokeServer("EliteHunter")
            else
                GU.Kill(elite, stillOn, false)
            end
            return
        end

        -- không có Elite: đi nhặt chest
        local limit = GU.A_chestHop or GU.A_chestHopDefault
        if GU.A_chestCount and GU.A_chestCount >= limit and GU.on.yoruHop then
            GU.Hop()
            return
        end
        local chest = GU.A_GetNearestChest()
        if chest then
            GU.A_chestCount = (GU.A_chestCount or 0) + 1
            local nearSince
            repeat
                task.wait()
                if not GU.Alive(lp.Character) then break end
                if GU.Dist(chest.Position) <= 5 then
                    if not nearSince then
                        nearSince = tick()
                    elseif tick() - nearSince >= 5 then
                        GU.A_MarkIgnored(chest)
                        task.wait(0.5)
                    end
                    GU.PressKey(Enum.KeyCode.Space, 0)
                    CancelFlightOnly() -- banana: TweenManager.CancelCurrent()
                end
                BnnToTarget(chest.CFrame, true)
            until not chest.Parent or not GU.on.yoru or Window.Destroyed
                or chest:GetAttribute("IsDisabled") or chest:FindFirstChild("Ignored")
                or not chest:FindFirstChild("TouchInterest")
        else
            local m = GU.A_PathFindChest()
            if m then
                BnnToTarget(m.Part.CFrame)
                local hrp = GU.Hrp()
                if (hrp and (m.Part.Position - hrp.Position).Magnitude <= 100) or GU.A_GetNearestChest() then
                    GU.A_MarkIgnored(m)
                end
            else
                GU.A_ClearPiratesIgnored()
            end
        end
        return
    end

    -- 3) đã có God's Chalice: bấm 3 nút haki rồi triệu hồi
    GU.A_chestCount = GU.A_chestHop or GU.A_chestHopDefault
    local buttons = GU.A_DetectButtons()
    if not GU.A_MissingLegHaki() and buttons then
        GU.A_TouchPadHaki()
    elseif not buttons then
        GU.EquipByName("God's Chalice")
        local det
        pcall(function() det = workspace.Map["Boat Castle"].Summoner.Detection end)
        BnnToTarget(det and det.CFrame or GU.A_BoatCastleSpot)
    end
end

-- NOTES:
-- * Cờ hop dùng chung: Legendary và Haki Color đều đọc GU.on.hopSwordHaki (banana cũng dùng một cờ "Hop Server [ Haki color or Legendary Sword]").
-- * CheckSwordLegendary KHÔNG được định nghĩa ở bất kỳ đâu trong banana (chỉ có lời gọi ở dòng 21701). Tôi viết GU.A_CheckSwordLegendary
--   dự đoán: true nếu thiếu một trong Shisui/Wando/Saddi (danh sách này là suy đoán, chưa kiểm chứng) -> hop; đủ thì thông báo "Full Sword Legendary". Cần xác nhận tên kiếm.
-- * SpecialHop(b) (dịch vụ có Key + HttpGet) và HopServer() thay bằng GU.Hop() (đổi server ngẫu nhiên, chống lặp job).
-- * Banana gộp Bone/Legendary/Haki trong một vòng 0.5s; ở đây tách thành 3 hàm, mỗi cái interval 0.5.
-- * Yoru: UsedualFlock+toTarget+ClickM1 gom vào GU.Kill (SizePart, EquipSelectedWeapon, ClickM1, bay tới; không BringMob). Thứ tự equip/bay hơi khác.
-- * Chest: Instance "Ignored" (IntValue) giữ nguyên như banana; TweenManager.CancelCurrent -> CancelFlightOnly(). Biến đếm `f` = GU.A_chestCount,
--   ngưỡng hop = GU.A_chestHop (UI gán) hoặc 20.
-- * Khi Boat Castle chưa load, banana sẽ lỗi; ở đây bay tới GU.A_BoatCastleSpot (-5500,314,-2855) lấy từ hub (Stack Farm).
-- * Thông báo "Done Shark Anchor"/"u haved Yoru Mini" được giới hạn 5s/lần (banana spam mỗi vòng). Hàm kiểm kho gọi ResetInventory mỗi bước ở Yoru để tránh cache cũ.
-- * Chưa port: không có phần nào bỏ sót trong phạm vi nhóm A, trừ CheckSwordLegendary nêu trên.

-- INTERVAL cdk: 0.1
-- INTERVAL yama: 0.1
-- INTERVAL tushita: 0.03
-- INTERVAL ttk: 0.1
-- INTERVAL saber: 0.1
-- (nhóm B: Auto CDK / Yama / Tushita / TTK / Saber, port từ banana 17787-18818)

-- ===== Dữ liệu dùng chung =====
-- `e` của banana (upvalue dòng 6941): 4 mob Haunted Castle; `N`: danh sách điểm spawn đã ghé
GU.B_MOBS = { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" }
GU.B_VISITED = {}

GU.B_CF = {
    CupStart  = CFrame.new(1112.46521, 4.92147732, 4364.55469, -0.743286014, -4.82822775E-11, -0.668973804, 4.62103383E-10, 1, -5.85609283E-10, 0.668973804, -7.444102E-10, -0.743286014),
    CupTouch  = CFrame.new(1113.66992, 7.5484705, 4365.27832, -0.78613919, -2.19578524E-8, -0.618049502, 1.02977182E-9, 1, -3.68374984E-8, 0.618049502, -2.95958493E-8, -0.78613919),
    CupFill   = CFrame.new(1395.77307, 37.4733238, -1324.34631, -0.999978602, -6.53588605E-9, 0.00654155109, -6.57083277E-9, 1, -5.32077493E-9, -0.00654155109, -5.3636442E-9, -0.999978602),
    Relic     = CFrame.new(-1404.07996, 29.8520069, 5.26677656, 0.888123989, -4.0340602E-9, 0.459603906, 7.5884703E-9, 1, -5.8864642E-9, -0.459603906, 8.71560069E-9, 0.888123989),
    TorchA    = CFrame.new(1115.23499, 4.92147732, 4349.36963, -0.670654476, -2.18307523E-8, 0.74176991, -9.06980624E-9, 1, 2.1230365E-8, -0.74176991, 7.51052998E-9, -0.670654476),
    TorchB    = CFrame.new(1114.59863, 4.92147732, 4350.64258, -0.508235395, 1.00975717E-9, 0.861218214, 7.77848985E-9, 1, 3.41788708E-9, -0.861218214, 8.43606784E-9, -0.508235395),
}

-- ===== Helper nhóm B =====
-- B() của banana: danh sách item kèm Mastery (ItemReplicationService + ItemConfig)
function GU.B_Items()
    local out = {}
    pcall(function()
        local IRS = require(ReplicatedStorage:WaitForChild("ItemReplicationService"))
        local cfg = require(ReplicatedStorage:WaitForChild("ItemConfig"))
        local KEYS = IRS.KEYS
        for _, item in IRS:GetItems(KEYS.QUANTITY) do
            if item.Value and item.Value > 0 then
                local ok, c = pcall(function() return cfg.match(item.ItemId):unwrap() end)
                if ok and c and c.Display then
                    local cat, key = c.Display.Category, c.Index and c.Index.StorageKey
                    local nm
                    if cat == "Blox Fruit" then
                        nm = key or c.Display.Name or ("ItemId_" .. item.ItemId)
                    else
                        nm = c.Display.Name or key or ("ItemId_" .. item.ItemId)
                    end
                    local mastery = IRS:ReadItem(KEYS.MASTERY, item.ItemId, item.NetworkedUID) or 0
                    table.insert(out, { Name = nm, Type = cat, Count = item.Value, Mastery = mastery, ItemId = item.ItemId, UID = item.NetworkedUID })
                end
            end
        end
    end)
    return out
end

-- CheckMasterSword(name, need)
function GU.B_SwordMastery(name, need)
    for _, it in ipairs(GU.B_Items()) do
        if it.Type == "Sword" and it.Name == name and it.Mastery >= need then return true end
    end
    return false
end

-- DetectItemPlr
function GU.B_HasTool(name)
    local c = lp.Character
    return (c and c:FindFirstChild(name) ~= nil) or lp.Backpack:FindFirstChild(name) ~= nil
end

-- Đánh một mục tiêu: tip = ToolTip cần cầm (nil thì dùng vũ khí đã chọn), offset = CFrame đứng đánh
function GU.B_Kill(mob, stillOn, bring, tip, offset)
    repeat
        task.wait()
        if not GU.Alive(mob) then break end
        SizePart(mob)
        if bring then BringMob(mob) end
        if tip then GU.EquipTip(tip) else EquipSelectedWeapon() end
        ClickM1(mob)
        BnnToTarget(mob.HumanoidRootPart.CFrame * (offset or GU.AttackOffset()))
    until not GU.Alive(mob) or Window.Destroyed or (stillOn and not stillOn())
end

-- Vị trí một Location trong _WorldOrigin.Locations (nil nếu chưa load)
function GU.B_LocPos(name)
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local locs = wo and wo:FindFirstChild("Locations")
    local loc = locs and locs:FindFirstChild(name)
    return loc and loc.Position or nil
end

-- DetectMobCDK / DetectMobHell: mob còn sống trong bán kính 300 quanh nhân vật
function GU.B_NearMob300()
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    for _, m in ipairs(enemies:GetChildren()) do
        local h = m:IsA("Model") and m:FindFirstChild("Humanoid")
        local r = m:FindFirstChild("HumanoidRootPart")
        if h and r and h.Health > 0 and GU.Dist(r.Position) < 300 then return m end
    end
    return nil
end

-- TourchGood5 / TourchEvil5: số đuốc còn ProximityPrompt.Enabled
function GU.B_TorchIndex(dimName)
    local dim = workspace.Map:FindFirstChild(dimName)
    if not dim then return nil end
    for i = 1, 3 do
        local t = dim:FindFirstChild("Torch" .. i)
        local pp = t and t:FindFirstChild("ProximityPrompt")
        if pp and pp.Enabled then return tostring(i) end
    end
    return nil
end

-- GetPirateRaid(f): quái raid Boat Castle (f = true thì tìm trong ReplicatedStorage)
function GU.B_PirateRaid(inRS)
    local root = inRS and ReplicatedStorage or workspace.Enemies
    for _, v in ipairs(root:GetChildren()) do
        if v:IsA("Model") and v.Name ~= "Oni2" and not string.find(v.Name, "Boss") and not string.find(v.Name, "Friend")
            and not string.find(v.Name, "Wraith") and v.Name ~= "rip_indra True Form" and GU.Alive(v)
            and (v.HumanoidRootPart.Position - Vector3.new(-5543, 313, -2964)).Magnitude < 1000 then
            return v
        end
    end
    return nil
end

-- Phần farm 4 mob Haunted Castle dùng chung cho CDK Evil5 và TTK (cờ key = "cdk" / "ttk")
function GU.B_FarmHaunted(key)
    local stillOn = function() return GU.on[key] end
    local mob = GU.NearestMob(GU.B_MOBS)
    if mob then
        GU.B_Kill(mob, stillOn, true, "Sword")
        return
    end
    if #GU.B_VISITED >= #GU.B_MOBS then
        GU.B_VISITED = {}
        return
    end
    local name
    for _, n in ipairs(GU.B_MOBS) do
        if not table.find(GU.B_VISITED, n) then name = n break end
    end
    local part = name and GU.SpawnFor(name)
    if name then table.insert(GU.B_VISITED, name) end
    if part then
        repeat
            task.wait()
            BnnToTarget(part.CFrame * CFrame.new(0, 60, 0))
        until GU.Dist(part.Position) <= 100 or GU.NearestMob(GU.B_MOBS) or not stillOn() or Window.Destroyed
        task.wait(1)
    end
end

-- ===== CDK =====
-- Docks Legend (Good -3), theo tushita_cdk (bản 2) hàm stageBoat: bay tới từng điểm trong 3 điểm tới khi cách <= 10 studs,
-- tìm NPC có tên chứa "Boat Dealer" (Luxury, Marines...) gần điểm đó nhất, đợi 0,7s, gọi BoatQuest "Check", đợi 0,5s,
-- gọi BoatQuest xác nhận, đợi 1s rồi sang điểm tiếp. Khác file: thêm giới hạn 90 giây mỗi điểm để không treo mãi.
local BOAT_POINTS = {
    CFrame.new(-4602.5107421875, 16.446542739868164, -2880.998046875),
    CFrame.new(4001.185302734375, 10.089399337768555, -2654.86328125),
    CFrame.new(-9530.763671875, 7.245208740234375, -8375.5087890625),
}
local function FindBoatDealer(cf)
    local best, bestD
    local npcs = workspace:FindFirstChild("NPCs")
    if not npcs then return nil end
    for _, n in ipairs(npcs:GetChildren()) do
        if string.find(n.Name, "Boat Dealer", 1, true) then
            local d = (n:GetPivot().Position - cf.Position).Magnitude
            if not bestD or d < bestD then best, bestD = n, d end
        end
    end
    return best
end
function GU.B_QuestGood3()
    for i, cf in ipairs(BOAT_POINTS) do
        local t0 = tick()
        repeat
            task.wait()
            pcall(GU.EquipByName, "Tushita")
            BnnToTarget(cf)
        until GU.Dist(cf.Position) <= 10 or not GU.on.cdk or Window.Destroyed or tick() - t0 > 90
        if not GU.on.cdk or Window.Destroyed then return end
        if GU.Dist(cf.Position) <= 10 then
            local npc = FindBoatDealer(cf)
            task.wait(0.7)
            if npc then
                local r1 = CommF:InvokeServer("CDKQuest", "BoatQuest", npc, "Check")
                task.wait(0.5)
                local r2 = CommF:InvokeServer("CDKQuest", "BoatQuest", npc)
                GU.A_NotifyOnce("cdkBoat" .. i, "CDK Docks Legend point " .. i .. ": dealer=" .. npc.Name
                    .. " Check=" .. tostring(r1) .. " Quest=" .. tostring(r2), 8)
            else
                GU.A_NotifyOnce("cdkBoatNone" .. i, "CDK Docks Legend: no Boat Dealer NPC near point " .. i, 8)
            end
        else
            GU.A_NotifyOnce("cdkBoatFar", "CDK Docks Legend: could not reach point " .. i .. ", retrying", 8)
        end
        task.wait(1)
    end
end

function GU.B_QuestGood4()
    local stillOn = function() return GU.on.cdk end
    if GU.Dist(Vector3.new(-5543.5327148438, 313.80062866211, -2964.2585449219)) > 1000 then
        BnnToTarget(CFrame.new(-5543.5327148438, 313.80062866211, -2964.2585449219))
        return
    end
    local g = GU.B_PirateRaid() or GU.B_PirateRaid(true)
    if g then
        -- banana: until not IsMobAlive(g) (không có cờ tắt); ở đây thêm thoát khi tắt cờ
        GU.B_Kill(g, stillOn, false, "Sword")
    else
        if GU.cdkHop["Hop Raid Castle [ Delay 20s Hop Because check Raids Castle ]"] then
            GU.Notify("Waiting 20s for check raid castle if dont have will Server")
            local t0 = tick()
            repeat
                task.wait()
            until GU.B_PirateRaid() or GU.B_PirateRaid(true) or tick() - t0 >= 20 or not GU.on.cdk or Window.Destroyed
            if GU.on.cdk and not (GU.B_PirateRaid() or GU.B_PirateRaid(true)) then
                GU.Hop() -- SpecialHop("Raid Castle")
            end
        else
            GU.Notify("Waint Raid Castle")
        end
        task.wait(5)
    end
end

-- Giai đoạn trong Heavenly/Hell Dimension: đánh quái, hết quái thì bấm đuốc
function GU.B_DimensionTorches(dimName, exitColor)
    local dim = workspace.Map:FindFirstChild(dimName)
    if not dim then return end
    local hrp = GU.Hrp()
    if dim.Exit.BrickColor == BrickColor.new(exitColor) then
        if hrp then hrp.CFrame = dim.Exit.CFrame end
        BnnToTarget(dim.Exit.CFrame)
        return
    end
    if GU.B_NearMob300() then
        repeat
            task.wait()
            local m = GU.B_NearMob300()
            if m then
                SizePart(m)
                BnnToTarget(m.HumanoidRootPart.CFrame * CFrame.new(7, 20, 0))
                GU.EquipTip("Sword")
                ClickM1(m)
            end
        until not GU.B_NearMob300() or not GU.on.cdk or Window.Destroyed
    else
        local idx = GU.B_TorchIndex(dimName)
        if idx then
            local torch = dim["Torch" .. idx]
            repeat
                task.wait()
                local h = GU.Hrp()
                if h and (h.Position - torch.Position).Magnitude > 5 then
                    BnnToTarget(torch.CFrame)
                else
                    pcall(fireproximityprompt, torch.ProximityPrompt, 0)
                    pcall(fireproximityprompt, torch.ProximityPrompt, 1)
                end
            until GU.B_NearMob300() or not GU.on.cdk or Window.Destroyed
            local h2 = GU.Hrp()
            if h2 then h2.CFrame = h2.CFrame * CFrame.new(0, 50, 0) end
        end
    end
end

function GU.B_QuestGood5()
    local stillOn = function() return GU.on.cdk end
    local heaven = GU.B_LocPos("Heavenly Dimension")
    if heaven and GU.Dist(heaven) < 1000 then
        GU.B_DimensionTorches("HeavenlyDimension", "Cloudy grey")
        return
    end
    local queen = GU.FindBoss("Cake Queen")
    if queen then
        GU.B_Kill(queen, stillOn, false, "Sword")
        CancelFlight()
    else
        if GU.cdkHop["Find Cake Queen"] then
            GU.Notify("Hop Server Find Cake Queen")
            GU.Hop()
        else
            GU.Notify("Wating Cake Queen")
        end
        task.wait(5)
    end
end

-- Pain and Suffering (Evil -3), theo yama_cdk.lua dòng 76-85: đứng lên người Forest Pirate để bị đánh, chưa có thì bay tới chỗ nó.
-- Bản banana dùng Marine Commodore. Cầm Yama vì wiki ghi trial chỉ tiến khi cầm đúng kiếm của scroll.
function GU.B_QuestEvil3()
    pcall(GU.EquipByName, "Yama")
    local enemies = workspace:FindFirstChild("Enemies")
    local pirate = enemies and enemies:FindFirstChild("Forest Pirate")
    local hrp = pirate and pirate:FindFirstChild("HumanoidRootPart")
    if hrp then
        BnnToTarget(hrp.CFrame)
    else
        BnnToTarget(CFrame.new(-13223.521484375, 428.1938171386719, -7766.06787109375))
    end
end

function GU.B_QuestEvil4()
    local stillOn = function() return GU.on.cdk end
    local name
    local qh = lp:FindFirstChild("QuestHaze")
    if qh then
        for _, v in ipairs(qh:GetChildren()) do
            if v.Value > 0 then name = v.Name break end
        end
    end
    if not name then return end
    -- yama_cdk.lua dòng 93: chỉ mob có HazeESP (dấu tím) mới tính vào trial; banana đánh mob gần nhất cùng tên nên có thể đánh nhầm
    local mob
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do
            if string.find(m.Name, name, 1, true) and m:FindFirstChild("HazeESP") and GU.Alive(m) then mob = m break end
        end
    end
    if mob then
        GU.B_Kill(mob, stillOn, true, "Sword")
    else
        local part = GU.SpawnFor(name)
        if part then BnnToTarget(part.CFrame * CFrame.new(0, 15, 0)) end
    end
end

function GU.B_QuestEvil5()
    local stillOn = function() return GU.on.cdk end
    local hell = GU.B_LocPos("Hell Dimension")
    if not hell or GU.Dist(hell) > 1000 then
        local reaper = GU.FindBoss("Soul Reaper")
        if not reaper then
            if not GU.B_HasTool("Hallow Essence") then
                GU.B_FarmHaunted("cdk")
            else
                local map = workspace.Map:FindFirstChild("Haunted Castle")
                local det = map and map:FindFirstChild("Summoner") and map.Summoner:FindFirstChild("Detection")
                if not det then return end
                if GU.Dist(det.Position) > 8 then
                    BnnToTarget(det.CFrame)
                else
                    GU.EquipByName("Hallow Essence")
                end
            end
        else
            repeat
                task.wait()
                if reaper.Parent and reaper:FindFirstChild("HumanoidRootPart") then
                    BnnToTarget(reaper.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
                end
                local hum = GU.Hum()
                local hp = GU.B_LocPos("Hell Dimension")
            until (hum and hum.Health <= 0) or (hp and GU.Dist(hp) < 1000)
                or not reaper.Parent or not stillOn() or Window.Destroyed
            CancelFlight()
            local t0 = tick()
            repeat
                task.wait()
                local hp = GU.B_LocPos("Hell Dimension")
            until tick() - t0 >= 5 or (hp and GU.Dist(hp) < 1000) or not stillOn() or Window.Destroyed
        end
    else
        GU.B_DimensionTorches("HellDimension", "Olivine")
    end
end

-- Chẩn đoán (không có trong banana): hiện câu trả lời của server cho CDKQuest StartTrial, 10 giây một lần.
-- Banana vứt câu trả lời này đi nên không biết server từ chối vì lý do gì.
function GU.A_TrialReply(side, reply)
    local text
    if type(reply) == "table" then
        local ok, json = pcall(function() return game:GetService("HttpService"):JSONEncode(reply) end)
        text = ok and json or "table"
    else
        text = typeof(reply) .. " " .. tostring(reply)
    end
    GU.A_NotifyOnce("cdkTrial" .. side, "CDK StartTrial " .. side .. " -> " .. string.sub(text, 1, 120), 10)
end

-- Mở cửa hầm trước khi làm trial, theo tushita_cdk.lua dòng 62-64 / yama_cdk.lua dòng 68-70.
-- Banana và vxeze không có bước này nên StartTrial trả nil và Good / Evil đứng yên.
-- Trả true khi cửa đã mở ("opened"); chưa mở thì gửi chuỗi OpenDoor rồi trả false để nhịp sau thử lại.
function GU.A_CdkDoor()
    local reply = CommF:InvokeServer("CDKQuest", "OpenDoor")
    if tostring(reply) == "opened" then return true end
    GU.A_NotifyOnce("cdkDoor", "CDK: crypt door not open (OpenDoor -> " .. tostring(reply) .. "), opening", 10)
    task.wait(0.7)
    CommF:InvokeServer("CDKQuest", "OpenDoor")
    task.wait(0.3)
    CommF:InvokeServer("CDKQuest", "OpenDoor", true)
    return false
end

-- Nhiệm vụ cuối của CDK, theo cdk_last_quest.lua (BloxKid): gọi Progress Good / Evil, StartTrial "Boss", rồi
--   * có Cursed Skeleton Boss: cầm Yama (không có thì Tushita), bay lên trên đầu boss 20 studs và đánh tới khi boss chết
--   * chưa có boss: bay tới điểm chờ gần cửa rồi tới Map.Turtle.Cursed.BossDoor
-- Khác file gốc: file gốc không tự đánh (để hook CDK_Kill), ở đây dùng ClickM1 của hub; bay bằng BnnToTarget.
GU.lastQuestAt = 0
function GU.B_LastQuest()
    local WAYPOINT = CFrame.new(-12318.193359375, 601.9518432617188, -6538.662109375)
    if tick() - GU.lastQuestAt > 0.5 then
        GU.lastQuestAt = tick()
        CommF:InvokeServer("CDKQuest", "Progress", "Good")
        CommF:InvokeServer("CDKQuest", "Progress", "Evil")
        GU.A_TrialReply("Boss", CommF:InvokeServer("CDKQuest", "StartTrial", "Boss"))
    end
    local function GoTo(cf, radius, timeout)
        local t0 = tick()
        repeat
            BnnToTarget(cf)
            task.wait()
        until not GU.on.cdk or Window.Destroyed or GU.Dist(cf.Position) <= radius or tick() - t0 > timeout
    end
    local enemies = workspace:FindFirstChild("Enemies")
    local boss = enemies and enemies:FindFirstChild("Cursed Skeleton Boss")
    if boss then
        repeat
            task.wait()
            if GU.HasItem("Yama") then GU.EquipByName("Yama")
            elseif GU.HasItem("Tushita") then GU.EquipByName("Tushita") end
            local hrp = boss:FindFirstChild("HumanoidRootPart")
            if hrp then
                SizePart(boss)
                BnnToTarget(hrp.CFrame * CFrame.new(0, 20, 0))
                ClickM1(boss)
            end
        until not GU.on.cdk or Window.Destroyed or not boss.Parent or not GU.Alive(boss) or GU.HasItem("Cursed Dual Katana")
    else
        GoTo(WAYPOINT, 10, 15)
        if not GU.on.cdk then return end
        task.wait(0.5)
        local map = workspace:FindFirstChild("Map")
        local turtle = map and map:FindFirstChild("Turtle")
        local cursed = turtle and turtle:FindFirstChild("Cursed")
        local door = cursed and cursed:FindFirstChild("BossDoor")
        if door then GoTo(door.CFrame, 10, 15) end
    end
end

function GU.CdkStep()
    local stillOn = function() return GU.on.cdk end
    -- Từ vxeze (28193-28203): đã có Cursed Dual Katana thì dừng và tắt công tắc
    if GU.HasItem("Cursed Dual Katana") then
        GU.A_NotifyOnce("cdkOwned", "Auto CDK: you already own Cursed Dual Katana", 10)
        GU.on.cdk = false
        pcall(function() GU.cdkToggle:Set(false) end)
        return
    end
    -- Từ vxeze (28340-28343): chỉ chạy ở Sea 3
    if not table.find({ 7449423635, 100117331123089 }, game.PlaceId) then
        GU.A_NotifyOnce("cdkSea", "Auto CDK: only runs in Sea 3", 10)
        GU.on.cdk = false
        pcall(function() GU.cdkToggle:Set(false) end)
        return
    end
    if not GU.HasItem("Tushita") or not GU.HasItem("Yama") then
        GU.Notify("Get Tushita and Yama")
        task.wait(5)
        return
    end
    if not GU.B_SwordMastery("Yama", 350) or not GU.B_SwordMastery("Tushita", 350) then
        GU.Notify("Mastery >= 350")
        task.wait(5)
        return
    end
    local c = lp.Character
    if not c then task.wait(1) return end
    if not c:FindFirstChild("Tushita") and not lp.Backpack:FindFirstChild("Tushita")
        and not c:FindFirstChild("Yama") and not lp.Backpack:FindFirstChild("Yama") then
        CommF:InvokeServer("LoadItem", "Tushita")
        return
    end
    local prog = CommF:InvokeServer("CDKQuest", "Progress", "Good")
    if type(prog) ~= "table" then
        -- Khác banana: banana ném lỗi "attempt to index" ở đây rồi pcall nuốt, nên không bao giờ biết vì sao đứng yên
        GU.A_NotifyOnce("cdkProgress", "CDK: server returned invalid quest progress (" .. typeof(prog) .. "), retrying", 10)
        task.wait(2)
        return
    end
    local good, evil = prog.Good, prog.Evil
    -- Báo trạng thái quest mỗi 10s để biết nó đang ở bước nào (không có trong banana)
    GU.A_NotifyOnce("cdkState", "CDK: Good=" .. tostring(good) .. " Evil=" .. tostring(evil), 10)
    local pedestal
    if good == 4 and evil == 3 then pedestal = "Pedestal2"
    elseif good == 3 and evil == 4 then pedestal = "Pedestal1" end
    -- Khác banana: banana chỉ chạm Map.Turtle.Cursed khi thật sự cần bệ đá. Bản cũ ở đây lấy nó vô điều kiện mỗi nhịp,
    -- nên Turtle chưa nạp / không phải Sea 3 là CdkStep ném lỗi ngay và không bao giờ tới các lệnh StartTrial / quest bên dưới.
    local function GetCursed()
        local map = workspace:FindFirstChild("Map")
        local turtle = map and map:FindFirstChild("Turtle")
        return turtle and turtle:FindFirstChild("Cursed")
    end
    if pedestal then
        local cursed = GetCursed()
        local ped = cursed and cursed:FindFirstChild(pedestal)
        if ped then
            if GU.Dist(ped.Position) < 10 then
                fireproximityprompt(ped.ProximityPrompt)
            else
                BnnToTarget(ped.CFrame)
            end
        else
            GU.A_NotifyOnce("cdkTurtle", "CDK: pedestal not found at Turtle Island (Map.Turtle.Cursed.Pedestal), you need to be in Sea 3", 10)
        end
    end
    local dlg = lp.PlayerGui:FindFirstChild("Main") and lp.PlayerGui.Main:FindFirstChild("Dialogue")
    if dlg and dlg.Visible then
        local vu = game:GetService("VirtualUser")
        vu:Button1Down(Vector2.new(0, 0))
        vu:Button1Down(Vector2.new(0, 0))
    end
    if good == 4 and evil == 4 then
        local cursed = GetCursed()
        local p3 = cursed and cursed:FindFirstChild("Pedestal3")
        if not p3 or not cursed:FindFirstChild("PlacedGem") then
            GU.A_NotifyOnce("cdkTurtle", "CDK: Pedestal3 not found at Turtle Island, you need to be in Sea 3", 10)
            task.wait(2)
            return
        end
        if GU.Dist(p3.Position) > 10 then
            BnnToTarget(p3.CFrame)
        elseif cursed.PlacedGem.Transparency == 0 then
            if not workspace.Enemies:FindFirstChild("Cursed Skeleton Boss") then
                BnnToTarget(CFrame.new(-12341.66796875, 603.3455810546875, -6550.6064453125))
            else
                for _, m in ipairs(workspace.Enemies:GetChildren()) do
                    if m:IsA("Model") and m.Name == "Cursed Skeleton Boss" and GU.Alive(m) then
                        GU.B_Kill(m, stillOn, false, "Sword")
                    end
                end
            end
        else
            fireproximityprompt(p3.ProximityPrompt)
        end
    end
    -- Xong đủ 3 trial của cả Good lẫn Evil (cả hai >= 3) và chưa tới bước đặt bệ đá / boss của banana thì làm nhiệm vụ cuối
    -- (cdk_last_quest.lua). Các trạng thái có số 4 (Pedestal1/2/3) vẫn do phần banana ở trên xử lý.
    do
        local g, e = tonumber(good), tonumber(evil)
        if g and e and g >= 3 and e >= 3 and not pedestal and not (good == 4 and evil == 4) then
            GU.A_NotifyOnce("cdkLast", "CDK: Good=" .. tostring(good) .. " Evil=" .. tostring(evil) .. ", doing the last quest (Boss)", 10)
            GU.B_LastQuest()
            return
        end
    end
    -- Chọn nhánh theo tushita_cdk.lua / yama_cdk.lua. Giá trị -3, -4, -5 là trial đang chạy; 1, 2, 3 là số trial đã xong
    -- (các file đó chờ Good / Evil == 1, 2, 3 sau mỗi trial). Nhánh nào đang trong trial thì làm nhánh đó; chưa có trial
    -- nào thì nhánh nào chưa đủ 3 trial sẽ bắt đầu trial, Good trước. Còn lại dùng luật cũ của banana.
    local function Active(v) return v == -3 or v == -4 or v == -5 end
    local function Below(v) return type(v) == "number" and v >= 0 and v < 3 end
    local side
    if Active(good) then side = "Good"
    elseif Active(evil) then side = "Evil"
    elseif Below(good) then side = "Good"
    elseif Below(evil) then side = "Evil"
    else side = (good ~= 4 and good ~= -2) and "Good" or "Evil" end
    local value = side == "Good" and good or evil
    GU.A_NotifyOnce("cdkBranch", "CDK branch " .. side .. ": value " .. tostring(value)
        .. " Finished=" .. tostring(prog.Finished), 10)

    -- Trial chỉ chạy khi cửa hầm đã mở (xem GU.A_CdkDoor)
    if not GU.A_CdkDoor() then return end

    if not Active(value) then
        -- Chưa có trial đang chạy: xin server bắt đầu trial. Evil gửi 2 lần như yama_cdk.lua dòng 73-74.
        if prog.Finished ~= true then
            local reply = CommF:InvokeServer("CDKQuest", "StartTrial", side)
            if side == "Evil" then CommF:InvokeServer("CDKQuest", "StartTrial", "Evil") end
            GU.A_TrialReply(side, reply)
        end
        return
    end
    if side == "Good" then
        if value == -3 then GU.B_QuestGood3()
        elseif value == -4 then GU.B_QuestGood4()
        elseif value == -5 then GU.B_QuestGood5() end
    else
        if value == -3 then
            GU.B_QuestEvil3()
        elseif value == -4 then
            GU.B_QuestEvil4()
        elseif value == -5 then
            task.spawn(function() CommF:InvokeServer("Bones", "Buy", 1, 1) end)
            GU.B_QuestEvil5()
        end
    end
end

-- ===== Yama =====
function GU.YamaStep()
    local stillOn = function() return GU.on.yama end
    if CommF:InvokeServer("EliteHunter", "Progress") < 30 then
        local elite = GU.FindBoss({ "Deandre", "Urban", "Diablo" })
        if not elite then
            -- banana lỗi nil ở đây (pcall nuốt) nên không bao giờ nhận quest; gọi nhận quest để Elite xuất hiện
            if not (lp.PlayerGui.Main.Quest.Visible) then CommF:InvokeServer("EliteHunter") end
            task.wait(1)
            return
        end
        local q = lp.PlayerGui.Main.Quest
        if not string.find(q.Container.QuestTitle.Title.Text, elite.Name) or not q.Visible then
            CommF:InvokeServer("AbandonQuest")
            CommF:InvokeServer("EliteHunter")
        else
            GU.B_Kill(elite, stillOn, false, nil)
        end
    else
        local map = workspace.Map
        local wf = map:FindFirstChild("Waterfall")
        local katana = wf and wf:FindFirstChild("SealedKatana")
        if not katana then
            BnnToTarget(CFrame.new(5251.900390625, 17.18115234375, 453.6025390625))
            return
        end
        if GU.Dist(katana.WorldPivot.Position) > 50 then
            BnnToTarget(katana.WorldPivot)
        elseif workspace.Enemies:FindFirstChild("Ghost") then
            local g = GU.NearestMob("Ghost")
            if g then GU.B_Kill(g, stillOn, true, nil) end
        else
            fireclickdetector(katana.Hitbox.ClickDetector)
        end
    end
end

-- ===== Tushita =====
-- checkTorch(): trả MeshPart đuốc tắt đầu tiên của Turtle.QuestTorches
function GU.B_CheckTorch()
    local torches = workspace.Map.Turtle.QuestTorches
    local idx
    for i = 1, 5 do
        local t = torches:FindFirstChild("Torch" .. i)
        if t and not t.Particles.Main.Enabled then idx = tostring(i) break end
    end
    if not idx then return nil end
    for _, s in ipairs(torches:GetChildren()) do
        if s:IsA("MeshPart") and string.find(s.Name, idx) and not s.Particles.Main.Enabled then return s end
    end
    return nil
end

function GU.B_GetHitBoxTouch()
    local wf = workspace.Map:FindFirstChild("Waterfall")
    local hb = wf and wf:FindFirstChild("IslandModel") and wf.IslandModel:FindFirstChild("Hitbox", true)
    if hb then return hb end
    local ok, nils = pcall(getnilinstances)
    if ok and nils then
        for _, i in ipairs(nils) do
            if i.Name == "Hitbox" and i:IsA("BasePart")
                and (i.Position - Vector3.new(5713.53759765625, 38.38311767578125, 255.2017059326172)).Magnitude == 0 then
                return i
            end
        end
    end
    return nil
end

function GU.TushitaStep()
    local stillOn = function() return GU.on.tushita end
    if CommF:InvokeServer("TushitaProgress").OpenedDoor then
        local boss = GU.FindBoss("Longma")
        if boss then GU.B_Kill(boss, stillOn, false, nil) end
    else
        local hb = GU.B_GetHitBoxTouch()
        if not hb then
            BnnToTarget(CFrame.new(5677.541015625, 28.533447265625, 357.9483642578125))
            return
        end
        if hb:FindFirstChild("TouchInterest") then
            if not GU.B_HasTool("Holy Torch") then
                BnnToTarget(hb.CFrame)
            else
                GU.EquipByName("Holy Torch")
                if GU.B_CheckTorch() then
                    for i = 1, 5 do CommF:InvokeServer("TushitaProgress", "Torch", i) end
                    task.wait(2)
                end
            end
        else
            GU.Notify("Rip Indra Dont Spawn")
            task.wait(5)
        end
    end
end

-- ===== TTK =====
function GU.TtkStep()
    if not GU.B_SwordMastery("Oroshi", 300) then
        if not GU.B_HasTool("Oroshi") then CommF:InvokeServer("LoadItem", "Oroshi") end
    elseif not GU.B_SwordMastery("Saishi", 300) then
        if not GU.B_HasTool("Saishi") then CommF:InvokeServer("LoadItem", "Saishi") end
    elseif not GU.B_SwordMastery("Shizu", 300) then
        if not GU.B_HasTool("Shizu") then CommF:InvokeServer("LoadItem", "Shizu") end
    elseif not GU.B_HasTool("True Triple Katana") then
        CommF:InvokeServer("MysteriousMan", "2")
        CommF:InvokeServer("LoadItem", "True Triple Katana")
    end
    GU.B_FarmHaunted("ttk")
end

-- ===== Saber =====
function GU.B_DoorCup()
    for _, p in ipairs(workspace.Map.Desert.Burn:GetChildren()) do
        if p:IsA("Part") and not p.CanCollide then return true end
    end
    return false
end
function GU.B_DoorSaber()
    for _, p in ipairs(workspace.Map.Jungle.Final:GetChildren()) do
        if p:IsA("Part") and not p.CanCollide then return true end
    end
    return false
end
function GU.B_DoorTorch()
    for _, m in ipairs(workspace.Map.Jungle.QuestPlates:GetChildren()) do
        if m:IsA("Model") and m:FindFirstChild("Button") and m.Button:FindFirstChild("TouchInterest") then return m end
    end
    return nil
end

function GU.SaberStep()
    local stillOn = function() return GU.on.saber end
    local CF = GU.B_CF
    if lp.Data.Level.Value < 200 then return end
    local jungle = workspace.Map.Jungle
    if not GU.B_DoorSaber() then
        if jungle.QuestPlates.Door.CanCollide then
            local plate = GU.B_DoorTorch()
            if plate then BnnToTarget(plate.Button.CFrame) end
        elseif GU.B_DoorCup() then
            local rs = CommF:InvokeServer("ProQuestProgress", "RichSon")
            if rs ~= 0 and rs ~= 1 then
                if not GU.B_HasTool("Cup") then
                    if GU.Dist(CF.CupStart.Position) < 5 then
                        BnnToTarget(CF.CupTouch)
                        local hrp = GU.Hrp()
                        local cup = workspace.Map.Desert.Cup
                        firetouchinterest(cup, hrp, 0)
                        firetouchinterest(cup, hrp, 1)
                        return
                    end
                    BnnToTarget(CF.CupStart)
                else
                    GU.EquipByName("Cup")
                    local cupTool = lp.Backpack:FindFirstChild("Cup") or lp.Character:FindFirstChild("Cup")
                    local handle = cupTool and cupTool:FindFirstChild("Handle")
                    local filled = handle and handle:FindFirstChild("TouchInterest") ~= nil
                    if handle and filled then
                        BnnToTarget(CF.CupFill)
                    elseif handle then
                        if GU.Dist(Vector3.new(1457.8768310547, 88.377502441406, -1390.6892089844)) > 8 then
                            BnnToTarget(CFrame.new(1457.8768310547, 88.377502441406, -1390.6892089844))
                        else
                            CommF:InvokeServer("ProQuestProgress", "SickMan")
                        end
                    end
                end
            elseif rs == 0 then
                local g = GU.FindBoss("Mob Leader")
                if g then GU.B_Kill(g, stillOn, false, nil) end
            elseif rs == 1 then
                if not GU.B_HasTool("Relic") then
                    if GU.Dist(CF.Relic.Position) > 8 then
                        BnnToTarget(CF.Relic)
                    else
                        CommF:InvokeServer("ProQuestProgress", "RichSon")
                    end
                else
                    GU.EquipByName("Relic")
                    BnnToTarget(CFrame.new(-1405.3677978516, 29.977333068848, 4.5685839653015))
                end
            end
        elseif not GU.B_HasTool("Torch") then
            BnnToTarget(jungle.Torch.CFrame)
        else
            GU.EquipByName("Torch")
            if GU.Dist(CF.TorchA.Position) < 5 then
                BnnToTarget(CF.TorchB)
                local torch = lp.Character and lp.Character:FindFirstChild("Torch")
                if torch and torch:FindFirstChild("Handle") then
                    local fire = workspace.Map.Desert.Burn.Fire
                    firetouchinterest(torch.Handle, fire, 0)
                    firetouchinterest(torch.Handle, fire, 1)
                end
                return
            end
            BnnToTarget(CF.TorchA)
        end
    else
        local g = GU.FindBoss("Saber Expert")
        if g then GU.B_Kill(g, stillOn, false, nil) end
    end
end

-- NOTES:
-- * GU.B_MOBS = `e`, GU.B_VISITED = `N` (banana dòng 6941). Dùng chung cho CDK Evil5 và TTK.
-- * Vũ khí: banana equiptool(NameWeapon("Sword")) -> GU.EquipTip("Sword") (CDK/TTK); UsedualFlock (Yama/Tushita/Saber) -> EquipSelectedWeapon. Offset đứng đánh theo GU.AttackOffset(); riêng trong Heavenly/Hell Dimension giữ cố định (7,20,0) như banana.
-- * SpecialHop("Raid Castle") và HopServer() (Cake Queen) -> GU.Hop(), không có dịch vụ key.
-- * GetYama: banana gọi g.Name khi Elite chưa có (lỗi nil, không bao giờ nhận quest); bản này gọi CommF "EliteHunter" để nhận quest rồi chờ Elite xuất hiện. Có Elite thì giữ đúng logic cũ.
-- * Thêm điều kiện thoát khi tắt cờ/Window.Destroyed vào các vòng chờ vốn không có (Good4 kill, đuốc, Evil3/Evil5, Cake Queen).
-- * B_FarmHaunted: ghi nhận tên mob vào B_VISITED ngay cả khi không tìm thấy spawn part (banana chỉ ghi khi có part, dễ kẹt); nhánh mob không phải bảng của banana là mã chết nên bỏ.
-- * CdkStep gọi CDKQuest Progress một lần (banana gọi hai lần cho Good và Evil, cùng kết quả). ProQuestProgress RichSon cũng gọi một lần mỗi bước.
-- * Mastery kiếm (Yama/Tushita 350, Oroshi/Saishi/Shizu 300) đọc qua ItemReplicationService:ReadItem như banana. Không có phần nào chưa port; AutoCDK/AutoTushita bản nén ở banana dòng 21964/21997 trùng logic nên không port riêng.

-- INTERVAL rainbow: 0.1
-- INTERVAL soulGuitar: 0.1
-- ---------- groupC: Auto Get Rainbow Haki + Auto Soul Guitar (banana 17359-17783) ----------

GU.C_RainbowBosses = { "Stone", "Hydra Leader", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate" }
GU.C_SEA3 = { 7449423635, 100117331123089 }   -- CheckPlaceId
GU.C_SEA2 = { 4442272183, 79091703265657 }    -- CheckPlaceId2
GU.C_BlankTablets = { "Segment6", "Segment2", "Segment8", "Segment9", "Segment5" }
GU.C_Trophy = { Segment1 = "Trophy1", Segment3 = "Trophy2", Segment4 = "Trophy3", Segment7 = "Trophy4", Segment10 = "Trophy5" }
GU.C_Pipes = {
    Part1 = "Really black", Part2 = "Really black", Part3 = "Dusty Rose", Part4 = "Storm blue", Part5 = "Really black",
    Part6 = "Parsley green", Part7 = "Really black", Part8 = "Dusty Rose", Part9 = "Really black", Part10 = "Storm blue",
}
GU.C_seen = {}   -- bảng "N" của banana (tên mob đã thử trong danh sách)

function GU.C_InSea(ids) return table.find(ids, game.PlaceId) ~= nil end
function GU.C_Alive() return GU.on.soulGuitar and not Window.Destroyed end
function GU.C_RbOn() return GU.on.rainbow and not Window.Destroyed end

-- Đi theo đường dẫn tên con, trả nil nếu thiếu
function GU.C_Path(root, ...)
    local cur = root
    for _, n in ipairs({ ... }) do
        if not cur then return nil end
        cur = cur:FindFirstChild(n)
    end
    return cur
end

-- DetectQuestRainBowHaki(R): không R -> false nếu đang có quest boss, ngược lại true; R -> tên boss trong tiêu đề quest
function GU.C_RainbowQuest(wantName)
    local main = lp.PlayerGui:FindFirstChild("Main")
    local quest = main and main:FindFirstChild("Quest")
    local titleObj = GU.C_Path(quest, "Container", "QuestTitle", "Title")
    local text = titleObj and titleObj.Text or ""
    local visible = quest and quest.Visible or false
    if not wantName then
        for _, n in ipairs(GU.C_RainbowBosses) do
            if visible and string.find(text, n) then return false end
        end
        for _, n in ipairs(GU.C_RainbowBosses) do
            if not string.find(text, n) or not visible then return true end
        end
    else
        for _, n in ipairs(GU.C_RainbowBosses) do
            if string.find(text, n) then return n end
        end
    end
    return nil
end

function GU.RainbowStep()
    if CommF:InvokeServer("HornedMan") == 1 then
        GU.Notify("Done Get Rainbow Haki")
        task.wait(5)
        return
    end
    local npc = GU.FindNpc("Horned Man")
    if GU.C_RainbowQuest() then
        if not npc then return end
        if lp:DistanceFromCharacter(npc.HumanoidRootPart.Position) > 8 then
            BnnToTarget(npc.HumanoidRootPart.CFrame)
        else
            task.wait(2)
            CommF:InvokeServer("HornedMan", "Bet")
        end
    else
        local boss = GU.FindBoss(GU.C_RainbowQuest(true))
        if boss then
            GU.Kill(boss, GU.C_RbOn, false)
        else
            GU.Notify("Waiting Boss Spawn")
            task.wait(5)
        end
    end
end

-- ---------- Soul Guitar ----------
function GU.C_CountZombie()
    local n = 0
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return 0 end
    for _, m in ipairs(enemies:GetChildren()) do
        local h = m:FindFirstChild("Humanoid")
        if m.Name == "Living Zombie" and h and h.Health > 0 then n = n + 1 end
    end
    return n
end

function GU.C_HighHealthMob(names)
    local best, bh = nil, 0
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    for _, m in ipairs(enemies:GetChildren()) do
        if (typeof(names) == "table" and table.find(names, m.Name) or m.Name == names) and GU.Alive(m) then
            local hp = m.Humanoid.Health
            if hp > bh then bh, best = hp, m end
        end
    end
    return best
end

function GU.C_FireClick(cd)
    if cd then pcall(fireclickdetector, cd) end
end

-- GuitarPuzzleProgress (banana 17479)
function GU.C_GuitarPuzzle()
    local prog = CommF:InvokeServer("GuitarPuzzleProgress", "Check")
    if not prog then
        local sky = game.Lighting:FindFirstChild("Sky")
        if sky and sky.MoonTextureId == "http://www.roblox.com/asset/?id=9709149431"
            and (game.Lighting.ClockTime > 16 or game.Lighting.ClockTime < 5) then
            local p = Vector3.new(-8654.314453125, 140.9499053955078, 6167.5283203125)
            if lp:DistanceFromCharacter(p) > 50 then
                BnnToTarget(CFrame.new(p))
            end
            CommF:InvokeServer("gravestoneEvent", 2)
            CommF:InvokeServer("gravestoneEvent", 2, true)
            task.wait(1)
        else
            GU.Notify("Hop Full Moon")
            GU.Hop() -- banana: SpecialHop("FullMoon")
        end
        return
    end
    local gui = lp.PlayerGui:FindFirstChild("Main")
    local dlg = gui and gui:FindFirstChild("Dialogue")
    if dlg and dlg.Visible then
        local vu = game:GetService("VirtualUser")
        vu:Button1Down(Vector2.new(0, 0))
        vu:Button1Down(Vector2.new(0, 0))
    end
    local function check() return CommF:InvokeServer("GuitarPuzzleProgress", "Check") end
    local castle = GU.C_Path(workspace, "Map", "Haunted Castle")
    if not check().Swamp then
        local sp = Vector3.new(-10171.7607421875, 138.62667846679688, 6008.0654296875)
        if (sp - GU.Hrp().Position).Magnitude > 100 then
            BnnToTarget(CFrame.new(-10171.7607421875, 158.62667846679688, 6008.0654296875))
        elseif GU.C_CountZombie() == 6 then
            repeat
                task.wait()
                local g = GU.C_HighHealthMob("Living Zombie")
                while g and GU.Alive(g) and GU.C_Alive() do
                    task.wait()
                    g = GU.C_HighHealthMob("Living Zombie")
                    if not g then break end
                    SizePart(g)
                    EquipSelectedWeapon()
                    ClickM1(g)
                    BnnToTarget(g.HumanoidRootPart.CFrame * GU.AttackOffset())
                end
            until GU.C_CountZombie() == 0 or not GU.C_Alive()
        end
        return
    elseif not check().Gravestones then
        local gp = Vector3.new(-8761.4765625, 142.10487365722656, 6086.07861328125)
        if lp:DistanceFromCharacter(gp) > 50 then
            BnnToTarget(CFrame.new(gp))
        elseif castle then
            local list = {
                GU.C_Path(castle, "Placard1", "Right", "ClickDetector"),
                GU.C_Path(castle, "Placard2", "Right", "ClickDetector"),
                GU.C_Path(castle, "Placard3", "Left", "ClickDetector"),
                GU.C_Path(castle, "Placard4", "Right", "ClickDetector"),
                GU.C_Path(castle, "Placard5", "Left", "ClickDetector"),
                GU.C_Path(castle, "Placard6", "Left", "ClickDetector"),
                GU.C_Path(castle, "Placard7", "Left", "ClickDetector"),
            }
            for i = 1, 7 do GU.C_FireClick(list[i]) end
        end
    elseif not check().Ghost then
        local gh = Vector3.new(-9755.6591796875, 271.0661315917969, 6290.61474609375)
        if lp:DistanceFromCharacter(gh) > 50 then
            BnnToTarget(CFrame.new(gh))
        end
        CommF:InvokeServer("GuitarPuzzleProgress", "Ghost")
        task.wait(3)
    elseif not check().Trophies then
        local tp = Vector3.new(-9530.0126953125, 6.104853630065918, 6054.83349609375)
        if lp:DistanceFromCharacter(tp) > 50 then
            BnnToTarget(CFrame.new(tp))
        end
        local tablet = castle and castle:FindFirstChild("Tablet")
        if not tablet then return end
        for _, name in ipairs(GU.C_BlankTablets) do
            local seg = tablet:FindFirstChild(name)
            if seg and seg.Line.Position.X ~= -9707.86328125 then
                repeat
                    task.wait()
                    GU.C_FireClick(seg:FindFirstChild("ClickDetector"))
                until seg.Line.Position.X == -9707.86328125 or not GU.C_Alive()
            end
        end
        for segName, trophyName in pairs(GU.C_Trophy) do
            local handle = GU.C_Path(castle, "Trophies", "Quest", trophyName, "Handle")
            local seg = tablet:FindFirstChild(segName)
            if handle and seg then
                local l = tostring(handle.CFrame):split(", ")[4]
                local want = (l == "1" or l == "-1") and "90" or "180"
                if not string.find(tostring(seg.Line.Rotation.Z), want) then
                    repeat
                        task.wait()
                        GU.C_FireClick(seg:FindFirstChild("ClickDetector"))
                    until string.find(tostring(seg.Line.Rotation.Z), want) or not GU.C_Alive()
                end
            end
        end
    elseif not check().Pipes then
        local floor = GU.C_Path(castle, "Lab Puzzle", "ColorFloor", "Model")
        if not floor then return end
        for partName, colorName in pairs(GU.C_Pipes) do
            local part = floor:FindFirstChild(partName)
            if part and part.BrickColor.Name ~= colorName then
                repeat
                    task.wait()
                    GU.C_FireClick(part:FindFirstChild("ClickDetector"))
                until part.BrickColor.Name == colorName or not GU.C_Alive()
            end
        end
    end
end

-- DetectRequestSoulGuitar: danh sách mob, PlaceId cần đứng, remote travel
function GU.C_RequestSoulGuitar()
    if not GU.CountItem("Ectoplasm", 250) then
        return { "Ship Deckhand", "Ship Steward", "Ship Officer", "Ship Engineer" }, GU.C_SEA2, "TravelDressrosa"
    elseif not GU.CountItem("Bones", 500) then
        return { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" }, GU.C_SEA3, "TravelZou"
    end
    return {}, nil, nil
end

-- Chest (banana GetNearestChest / PathFindChest, đánh dấu bằng IntValue "Ignored")
function GU.C_NearestChest()
    local best, bd = nil, math.huge
    for _, c in ipairs(game:GetService("CollectionService"):GetTagged("_ChestTagged")) do
        if c:IsA("BasePart") and not c:GetAttribute("IsDisabled") and not c:FindFirstChild("Ignored") then
            local d = lp:DistanceFromCharacter(c.Position)
            if d < bd then bd, best = d, c end
        end
    end
    return best
end
function GU.C_PathChest()
    local pirates = GU.C_Path(workspace, "_WorldOrigin", "PlayerSpawns", "Pirates")
    if not pirates then return nil end
    for _, m in ipairs(pirates:GetChildren()) do
        if m:IsA("Model") and m:FindFirstChild("Part") and not m:FindFirstChild("Ignored") then return m end
    end
    return nil
end
function GU.C_HasFist()
    return (lp.Character and lp.Character:FindFirstChild("Fist of Darkness") or lp.Backpack:FindFirstChild("Fist of Darkness")) ~= nil
end

-- AutoSoulGuitar (banana 17582)
function GU.SoulGuitarStep()
    if CommF:InvokeServer("soulGuitarBuy", true) == "[You already own this item.]" then
        GU.Notify("[You already own this item.]")
        task.wait(5)
        return
    end
    local frag = lp:FindFirstChild("Data") and lp.Data:FindFirstChild("Fragments")
    if not frag or frag.Value < 5000 then
        GU.Notify("Frag >= 5k")
        task.wait(5)
        return
    end
    GU.ResetInventory()
    if GU.CountItem("Dark Fragment", 1) and GU.CountItem("Ectoplasm", 250) and GU.CountItem("Bones", 500) then
        CommF:InvokeServer("soulGuitarBuy", true)
        CommF:InvokeServer("soulGuitarBuy")
        if GU.C_InSea(GU.C_SEA3) then
            GU.C_GuitarPuzzle()
        else
            CommF:InvokeServer("TravelZou")
        end
        return
    end
    if not GU.CountItem("Dark Fragment", 1) then
        if GU.C_InSea(GU.C_SEA2) then
            local boss = GU.FindBoss("Darkbeard")
            if boss then
                GU.Kill(boss, GU.C_Alive, false)
            elseif GU.C_HasFist() then
                local det = GU.C_Path(workspace, "Map", "DarkbeardArena", "Summoner", "Detection")
                if not det then return end
                if (det.Position - GU.Hrp().Position).Magnitude <= 5 then
                    GU.EquipByName("Fist of Darkness")
                    local fist = lp.Character and lp.Character:FindFirstChild("Fist of Darkness")
                    local handle = fist and fist:FindFirstChild("Handle")
                    if handle then
                        pcall(firetouchinterest, handle, det, 0)
                        pcall(firetouchinterest, handle, det, 1)
                    end
                    pcall(firetouchinterest, GU.Hrp(), det, 0)
                    pcall(firetouchinterest, GU.Hrp(), det, 1)
                else
                    BnnToTarget(det.CFrame)
                end
            else
                local chest = GU.C_NearestChest()
                if chest then
                    local near0
                    repeat
                        task.wait()
                        if not GU.Hrp() then break end
                        if (GU.Hrp().Position - chest.Position).Magnitude <= 5 then
                            if not near0 then
                                near0 = tick()
                            elseif tick() - near0 >= 5 then
                                Instance.new("IntValue", chest).Name = "Ignored"
                                task.wait(0.5)
                            end
                            GU.PressKey(Enum.KeyCode.Space, 0)
                            CancelFlightOnly()
                        end
                        BnnToTarget(chest.CFrame, true)
                    until not chest.Parent or not GU.C_Alive() or GU.C_HasFist()
                        or chest:GetAttribute("IsDisabled") or chest:FindFirstChild("Ignored")
                        or not chest:FindFirstChild("TouchInterest")
                else
                    local m = GU.C_PathChest()
                    if m then
                        BnnToTarget(m.Part.CFrame)
                        if (m.Part.Position - GU.Hrp().Position).Magnitude <= 100 or GU.C_NearestChest() then
                            Instance.new("IntValue", m).Name = "Ignored"
                        end
                    else
                        local pirates = GU.C_Path(workspace, "_WorldOrigin", "PlayerSpawns", "Pirates")
                        if pirates then
                            for _, p in ipairs(pirates:GetChildren()) do
                                local flag = p:FindFirstChild("Ignored")
                                if flag then flag:Destroy() end
                            end
                        end
                    end
                end
            end
        else
            CommF:InvokeServer("TravelDressrosa")
        end
    else
        local names, placeIds, travel = GU.C_RequestSoulGuitar()
        if placeIds and GU.C_InSea(placeIds) then
            local mob = GU.NearestMob(names)
            if mob then
                GU.Kill(mob, GU.C_Alive, true)
            elseif type(names) == "table" then
                if #GU.C_seen >= #names then
                    GU.C_seen = {}
                    return
                end
                local nextName
                for _, n in ipairs(names) do
                    if not table.find(GU.C_seen, n) then nextName = n break end
                end
                local spawn = nextName and GU.SpawnFor(nextName, false)
                if spawn then
                    table.insert(GU.C_seen, nextName)
                    repeat
                        task.wait()
                        BnnToTarget(spawn.CFrame * CFrame.new(0, 60, 0))
                    until (GU.Hrp() and (spawn.Position - GU.Hrp().Position).Magnitude <= 100)
                        or GU.NearestMob(names) or not GU.C_Alive()
                    task.wait(1)
                end
            else
                local spawn = GU.SpawnFor(names, true)
                if spawn then
                    Instance.new("IntValue", spawn).Name = "Ignored"
                    repeat
                        task.wait()
                        BnnToTarget(spawn.CFrame * CFrame.new(0, 60, 0))
                    until (GU.Hrp() and (spawn.Position - GU.Hrp().Position).Magnitude <= 100)
                        or GU.NearestMob(names) or not GU.C_Alive()
                    task.wait(1)
                else
                    GU.ClearIgnored()
                end
            end
        elseif travel then
            CommF:InvokeServer(travel)
        end
    end
end

-- NOTES:
-- * Banana dùng toTarget/UsedualFlock/sizepart/ClickM1 -> BnnToTarget/EquipSelectedWeapon/SizePart/ClickM1 qua GU.Kill (thứ tự trong vòng đánh hơi khác, không đáng kể).
-- * GuitarPuzzleProgress: SpecialHop("FullMoon") (dịch vụ hop có Key) thay bằng GU.Hop() ngẫu nhiên, không lọc trăng tròn.
-- * Các vòng repeat trong puzzle (tablet/trophy/pipes/zombie) thêm điều kiện thoát khi tắt cờ; zombie có chặn nil khi mob biến mất.
-- * DetectPartSpawnMob dùng GU.SpawnFor (GetSpawnParts, không quét getnilinstances như banana); bảng "N" thành GU.C_seen.
-- * Chest: GetNearestChest/PathFindChest dùng IntValue "Ignored" như banana (hub Stack Farm dùng bảng Lua); TweenManager.CancelCurrent -> CancelFlightOnly.
-- * Kiểm kho (GU.CountItem) reset cache mỗi bước SoulGuitar để số Ectoplasm/Bones mới.
-- * Hàm banana GetRainBowHaki: NPC Horned Man nil thì bỏ qua lượt (banana sẽ lỗi, bị pcall bắt).
-- * firetouchinterest/fireclickdetector gọi qua pcall (executor global).
-- * Chưa port gì bị bỏ sót; toàn bộ 17359-17783 đã đọc.

-- groupD: Mastery Weapon + Upgrade Weapon (banana 19008-19360)
-- INTERVAL mastery600Melee: 0.03
-- INTERVAL mastery600Sword: 0.03
-- INTERVAL upgradeSword: 0.1
-- INTERVAL upgradeGun: 0.1

-- ===== Dữ liệu =====
GU.D_Melees = {
    ["Superhuman"] = 1, ["Death Step"] = 2, ["Sharkman Karate"] = 3, ["Electric Claw"] = 4,
    ["Dragon Talon"] = 5, ["Black Leg"] = 6, ["Fishman Karate"] = 7, ["Electro"] = 8, ["Dragon Claw"] = 9,
}
GU.D_blMelee = {}   -- BlMeleeFarmMastery: melee đã đạt 600
GU.D_smith = nil    -- CFrame Blacksmith (biến g của banana)
GU.D_info = nil     -- thông tin nâng cấp (biến f của banana)
GU.D_visited = {}   -- bảng N của banana (nhóm spawn đã ghé khi vật liệu là bảng nhiều quái)
GU.statusUpgrade = nil -- (tuỳ chọn) hàm(text) để UI hiện StatusUpgradeWP

GU.D_Materials = {
    ["Ectoplasm"] = { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer", "Cursed Captain" },
    ["Magma Ore"] = { "Lava Pirate", "Magma Ninja" },
    ["Leather"] = { "Jungle Pirate", "Musketeer Pirate" },
    ["Scrap Metal"] = { "Jungle Pirate" },
    ["Angel Wings"] = { "God's Guard", "Shanda", "Royal Squad", "Royal Soldier" },
    ["Fish Tail"] = { "Fishman Raider", "Fishman Captain" },
    ["Radioactive Material"] = { "Factory Staff" },
    ["Vampire Fang"] = { "Vampire" },
    ["Mystic Droplet"] = { "Sea Soldier", "Water Fighter" },
    ["Mini Tusk"] = { "Mythological Pirate" },
    ["Gunpowder"] = { "Pistol Billionaire" },
    ["Demonic Wisp"] = { "Demonic Soul" },
    ["Dragon Scale"] = { "Dragon Crew Archer", "Dragon Crew Warrior" },
    ["Conjured Cocoa"] = { "Cocoa Warrior", "Chocolate Bar Battler" },
    ["Bones"] = { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" },
}
-- NameWorldMaterials: vật liệu -> { [PlaceId] = remote travel }
function GU.D_WorldMaterials()
    local pid = game.PlaceId
    local id1 = pid == 100117331123089 and 100117331123089 or 7449423635
    local id2 = pid == 4442272183 and 4442272183 or 79091703265657
    local id3 = pid == 2753915549 and 2753915549 or 85211729168715
    return {
        ["Ectoplasm"] = { [id2] = "TravelDressrosa" },
        ["Magma Ore"] = { [id2] = "TravelDressrosa" },
        ["Leather"] = { [id1] = "TravelZou" },
        ["Scrap Metal"] = { [id1] = "TravelZou" },
        ["Angel Wings"] = { [id3] = "TravelMain" },
        ["Fish Tail"] = { [id1] = "TravelZou" },
        ["Radioactive Material"] = { [id2] = "TravelDressrosa" },
        ["Vampire Fang"] = { [id2] = "TravelDressrosa" },
        ["Mystic Droplet"] = { [id2] = "TravelDressrosa" },
        ["Mini Tusk"] = { [id1] = "TravelZou" },
        ["Gunpowder"] = { [id1] = "TravelZou" },
        ["Demonic Wisp"] = { [id1] = "TravelZou" },
        ["Dragon Scale"] = { [id1] = "TravelZou" },
        ["Conjured Cocoa"] = { [id1] = "TravelZou" },
        ["Bones"] = { [id1] = "TravelZou" },
    }, id1, id2, id3
end

-- ===== Helper =====
function GU.D_Status(text)
    if GU.statusUpgrade then pcall(GU.statusUpgrade, text) end
end

-- NameWeapon của banana trả TÊN tool (hub trả Tool)
function GU.D_WpName(tip)
    local tool = NameWeapon(tip)
    return tool and tool.Name or nil
end

-- B() của banana: danh sách { Name, Type, Count, Mastery, Rarity, Upgrades, ... } từ ItemReplicationService
function GU.D_Items()
    local out = {}
    pcall(function()
        local IRS = require(ReplicatedStorage:WaitForChild("ItemReplicationService"))
        local cfg = require(ReplicatedStorage:WaitForChild("ItemConfig"))
        local KEYS = IRS.KEYS
        for _, item in IRS:GetItems(KEYS.QUANTITY) do
            if item.Value and item.Value > 0 then
                local ok, c = pcall(function() return cfg.match(item.ItemId):unwrap() end)
                if ok and c and c.Display then
                    local cat, key = c.Display.Category, c.Index and c.Index.StorageKey
                    local nm
                    if cat == "Blox Fruit" then
                        nm = key or c.Display.Name or ("ItemId_" .. item.ItemId)
                    else
                        nm = c.Display.Name or key or ("ItemId_" .. item.ItemId)
                    end
                    local mastery = IRS:ReadItem(KEYS.MASTERY, item.ItemId, item.NetworkedUID) or 0
                    local upgrades = item.Upgrades
                    if upgrades == nil and KEYS.UPGRADES then
                        local okU, v = pcall(function() return IRS:ReadItem(KEYS.UPGRADES, item.ItemId, item.NetworkedUID) end)
                        if okU then upgrades = v end
                    end
                    table.insert(out, {
                        Name = nm, Type = cat, Count = item.Value, Mastery = mastery,
                        Rarity = (c.Display and c.Display.Rarity) or item.Rarity or (c.Rarity) or 0,
                        Upgrades = upgrades or 0, ItemId = item.ItemId, UID = item.NetworkedUID,
                    })
                end
            end
        end
    end)
    return out
end

-- ===== Mastery 600 Melees =====
function GU.D_DetectMelee()
    local best, bestName = math.huge, nil
    for name, order in pairs(GU.D_Melees) do
        if not table.find(GU.D_blMelee, name) then
            if best > order then best, bestName = order, name end
        end
    end
    return bestName
end

-- CheckMasteryMelee(name): Level.Value của tool melee (Character trước, rồi Backpack)
function GU.D_CheckMelee(name)
    for _, container in ipairs({ lp.Character, lp.Backpack }) do
        if container then
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and ((name and tool.Name == name) or (not name and tool.ToolTip == "Melee")) then
                    local lv = tool:FindFirstChild("Level")
                    return lv and lv.Value or nil
                end
            end
        end
    end
    return nil
end

-- Lưu ý: phần đánh quái là Mastery Farm của hub (UI bật MasteryState với method "Melee"); bước này chỉ mua/đổi melee
function GU.MasteryMeleeStep()
    local name = GU.D_DetectMelee()
    if not name then return end
    if not lp.Character:FindFirstChild(name) and not lp.Backpack:FindFirstChild(name) then
        if name == "Dragon Claw" then
            CommF:InvokeServer("BlackbeardReward", "DragonClaw", "1")
            CommF:InvokeServer("BlackbeardReward", "DragonClaw", "2")
            return
        end
        CommF:InvokeServer("Buy" .. string.gsub(name, " ", ""))
    elseif (GU.D_CheckMelee(name) or 0) >= 600 then
        table.insert(GU.D_blMelee, name)
    end
end

-- ===== Mastery 600 Sword =====
-- Kiếm Rarity cao nhất trong kho có Mastery < 600
function GU.D_DetectSwordUnlock()
    local rar, pick = 0, nil
    for _, it in ipairs(GU.D_Items()) do
        if it.Type == "Sword" and it.Mastery < 600 then
            if rar < it.Rarity then rar, pick = it.Rarity, it.Name end
        end
    end
    return pick
end

function GU.MasterySwordStep()
    local name = GU.D_DetectSwordUnlock()
    if name and not lp.Backpack:FindFirstChild(name) and not lp.Character:FindFirstChild(name) then
        CommF:InvokeServer("LoadItem", name)
    end
end

-- ===== Upgrade Weapon =====
function GU.D_DetectGunUnlock()
    local rar, pick = 0, nil
    for _, it in ipairs(GU.D_Items()) do
        if it.Type == "Gun" and it.Mastery < 600 then
            if rar < it.Rarity then rar, pick = it.Rarity, it.Name end
        end
    end
    return pick
end

-- DetectItemUpgrade(tip): { [tênVậtLiệu] = số cần, NameWp, Physical }
function GU.D_DetectItemUpgrade(tip)
    local tool = NameWeapon(tip)
    local res = CommF:InvokeServer("UpgradeItem", "Check", tool)
    local info = {}
    for _, req in next, res.Required, nil do
        info[req.Name] = req.Required
    end
    info.NameWp = res.Result.Name
    info.Physical = res.Result.Physical
    return info
end

-- Kiếm/súng Rarity cao nhất có Upgrades == 0 (bằng Rarity thì lấy cái sau)
function GU.D_DetectNameWpUpgrade(tipType)
    local rar, pick = 0, nil
    for _, it in ipairs(GU.D_Items()) do
        if it.Type == tipType and it.Upgrades == 0 then
            if rar < it.Rarity then
                rar, pick = it.Rarity, it.Name
            else
                if rar == it.Rarity then pick = it.Name end
            end
        end
    end
    return pick
end

-- Vật liệu còn thiếu: ưu tiên loại có ở world hiện tại (trừ Dark Fragment), rồi loại bất kỳ
function GU.D_DetectMaterials()
    local info = GU.D_info
    if not info then return nil end
    local world = GU.D_WorldMaterials()
    for name, need in next, info, nil do
        if name ~= "NameWp" and name ~= "Physical" and not GU.CountItem(name, need)
            and name ~= "Dark Fragment" and world[name] and world[name][game.PlaceId] then
            return name
        end
    end
    for name, need in next, info, nil do
        if name ~= "NameWp" and name ~= "Physical" and not GU.CountItem(name, need) then
            return name
        end
    end
    return nil
end

function GU.D_AutoUpgrade(tip)
    local function stillOn() return GU.on.upgradeSword or GU.on.upgradeGun end
    local target = GU.D_DetectNameWpUpgrade(tip)

    -- Đổi sang vũ khí cần nâng cấp
    if GU.D_WpName(tip) ~= target then
        GU.D_Status("Change Weapon" .. tostring(target))
        if target then CommF:InvokeServer("LoadItem", target) end
        return
    end

    -- Tìm Blacksmith và lấy thông tin nâng cấp
    if not GU.D_info or GU.D_info.NameWp ~= target then
        if not GU.D_smith then
            local npcs = workspace:FindFirstChild("NPCs")
            if npcs then
                for _, d in ipairs(npcs:GetDescendants()) do
                    if d:IsA("Model") and d.Name == "Blacksmith" and d:FindFirstChild("Head") then
                        GU.D_smith = d.Head.CFrame * CFrame.new(0, -2, 2)
                    end
                end
            end
            local rsNpcs = ReplicatedStorage:FindFirstChild("NPCs")
            if rsNpcs then
                for _, d in ipairs(rsNpcs:GetDescendants()) do
                    if d:IsA("Model") and d.Name == "Blacksmith" and d:FindFirstChild("Head") and not GU.D_smith then
                        GU.D_smith = d.Head.CFrame * CFrame.new(0, -2, 2)
                    end
                end
            end
        else
            GU.D_Status("Get info Upgrade WP")
            if lp:DistanceFromCharacter(GU.D_smith.Position) > 10 then
                BnnToTarget(GU.D_smith, true)
            else
                GU.D_info = GU.D_DetectItemUpgrade(tip)
            end
        end
        return
    end

    local missing = GU.D_info and GU.D_DetectMaterials() or nil

    -- Đủ vật liệu: tới Blacksmith và nâng cấp
    if GU.D_info and not missing then
        GU.D_Status("Go Upgrade Weapon")
        BnnToTarget(GU.D_smith, true)
        if lp:DistanceFromCharacter(GU.D_smith.Position) < 10 then
            local pg = lp:FindFirstChild("PlayerGui")
            local main = pg and pg:FindFirstChild("Main")
            local craft = main and main:FindFirstChild("Craft")
            if craft and craft.Visible then
                task.wait(1)
                pcall(function()
                    local bottom = craft.Main.Bottom
                    for _, c in pairs(getconnections(bottom.Confirm.Activated)) do c.Function() end
                    if not bottom.Confirm.Visible then
                        for _, c in pairs(getconnections(bottom.Close.Activated)) do c.Function() end
                    end
                end)
            else
                local tool = NameWeapon(tip)
                local f = CommF:InvokeServer("UpgradeItem", "Check", tool)
                pcall(function()
                    require(lp.PlayerGui.Main.UIController.Craft)(f.Required, f.Result, f.ResultStats)
                end)
                task.wait(1)
            end
        end
    end

    -- Thiếu vật liệu: đi farm
    if missing then
        local mobs = GU.D_Materials[missing]
        if not mobs then
            GU.Notify("Not Support Material " .. missing .. " Sorry")
            task.wait(5)
            return
        end
        local world, id1, id2, id3 = GU.D_WorldMaterials()
        if not (world[missing] and world[missing][game.PlaceId]) then
            local w = world[missing]
            local remote = w and (w[id2] or w[id3] or w[id1])
            if remote then CommF:InvokeServer(remote) end
            return
        end
        GU.D_Status("Farm Material " .. missing)
        local mob = GU.NearestMob(mobs)
        if not mob then
            if typeof(mobs) == "table" then
                -- vật liệu là bảng nhiều loại quái: lần lượt ghé từng loại
                if #GU.D_visited >= #mobs then
                    GU.D_visited = {}
                    return
                end
                local pick
                for _, nm in ipairs(mobs) do
                    if not table.find(GU.D_visited, nm) then pick = nm break end
                end
                local part = pick and GU.SpawnFor(pick)
                if part then
                    table.insert(GU.D_visited, pick)
                    repeat
                        task.wait()
                        BnnToTarget(part.CFrame * CFrame.new(0, 60, 0))
                    until GU.Dist(part.Position) <= 100 or GU.NearestMob(mobs) or not stillOn() or Window.Destroyed
                    task.wait(1)
                end
            else
                local part = GU.SpawnFor(mobs[1], true)
                if part then
                    Instance.new("IntValue", part).Name = "Ignored"
                    repeat
                        task.wait()
                        BnnToTarget(part.CFrame * CFrame.new(0, 60, 0))
                    until GU.Dist(part.Position) <= 100 or GU.NearestMob(mobs) or not stillOn() or Window.Destroyed
                    task.wait(1)
                else
                    GU.ClearIgnored()
                end
            end
        else
            GU.Kill(mob, stillOn, true)
        end
    end
end

function GU.UpgradeSwordStep() GU.D_AutoUpgrade("Sword") end
function GU.UpgradeGunStep() GU.D_AutoUpgrade("Gun") end

-- NOTES:
-- * NameMaterials của banana luôn là bảng nên nhánh chuỗi (Ignored) là mã chết trong thực tế; port giữ nhánh đó nhưng mọi vật liệu đều đi nhánh bảng như banana.
-- * Hai toggle Mastery 600 trong banana còn bật Mastery Farm (o:SetStage(true), d:SetValue("Melee"/"Sword")). Port KHÔNG làm; UI cần tự bật MasteryState.enabled và đặt MasteryState.method = "Melee"/"Sword" (cũng nhớ tắt khi tắt công tắc, như banana).
-- * B() của banana không có trường Upgrades/Rarity trong bản decompile (S.Upgrades == 0 sẽ luôn sai). GU.D_Items đọc item.Upgrades hoặc KEYS.UPGRADES nếu có, không thì mặc định 0; Rarity lấy c.Display.Rarity hoặc c.Rarity hoặc 0. Cần thử trong game; nếu Rarity luôn 0 thì chọn vũ khí cuối danh sách.
-- * D_DetectItemUpgrade gọi remote Check 1 lần thay vì 3 lần (cùng kết quả).
-- * GU.D_Status chỉ gọi GU.statusUpgrade(text) nếu UI gán (thay StatusUpgradeWP label).
-- * NameWeapon của hub trả Tool, banana trả tên: dùng GU.D_WpName.
-- * Dùng GU.CountItem (cache 1s) cho CheckCountItem.


    -- =====================================================
    -- GIAO DIỆN — đúng thứ tự trang "Get and Upgrade Items" của banana (17328-19360)
    -- =====================================================
    local function AddToggle(section, name, desc, callback)
        local ctl = section:CreateToggle({ Name = name, Desc = desc, Default = false, Callback = callback })
        return ctl
    end
    local function Run(key, interval, step)
        return function(on) GU.Loop(key, on, interval, step) end
    end

    -- Mastery 600 của banana bật Farm Mastery (o:SetStage) và đặt phương thức (d:SetValue). Ở hub là MasteryState.
    local function MasteryToggle(key, method, step)
        return function(on)
            if on then
                MasteryState.enabled = true
                MasteryState.method = method
                GU.masteryOwner = key
                pcall(function() SkillApi.EnsureAimHook() end)
            elseif GU.masteryOwner == key then
                GU.masteryOwner = nil
                MasteryState.enabled = false
                MasteryState.active = false
            end
            GU.Loop(key, on, 0.03, step)
        end
    end

    local GetItemsSection = GetItemsTab:CreateSection("Get Items")
    AddToggle(GetItemsSection, "Auto Trade Bone", nil, Run("tradeBone", 0.5, GU.TradeBoneStep))
    AddToggle(GetItemsSection, "Auto Buy Legendary Sword", nil, Run("legendary", 0.5, GU.LegendaryStep))
    AddToggle(GetItemsSection, "Auto Buy Haki Color", nil, Run("hakiColor", 0.5, GU.HakiColorStep))
    AddToggle(GetItemsSection, "Hop Server [ Haki color or Legendary Sword]", nil,
        function(on) GU.on.hopSwordHaki = on == true end)
    AddToggle(GetItemsSection, "Auto Get Rainbow Haki", nil, Run("rainbow", 0.1, GU.RainbowStep))
    AddToggle(GetItemsSection, "Auto Soul Guitar", nil, Run("soulGuitar", 0.1, GU.SoulGuitarStep))

    local CDK_HOP_OPTIONS = { "Find Cake Queen", "Hop Raid Castle [ Delay 20s Hop Because check Raids Castle ]" }
    if type(GetItemsSection.CreateMultiSelectionBox) == "function" then
        GetItemsSection:CreateMultiSelectionBox({
            Name = "Select Method Hop CDK1", Options = CDK_HOP_OPTIONS, Height = 90,
            Callback = function(list)
                GU.cdkHop = {}
                for _, n in ipairs(list) do GU.cdkHop[n] = true end
            end,
        })
    else
        for _, n in ipairs(CDK_HOP_OPTIONS) do
            GetItemsSection:CreateToggle({
                Name = "Select Method Hop CDK1: " .. n, Default = false,
                Callback = function(on) GU.cdkHop[n] = on == true or nil end,
            })
        end
    end

    GU.cdkToggle = AddToggle(GetItemsSection, "Auto CDK", nil, Run("cdk", 0.1, GU.CdkStep))
    AddToggle(GetItemsSection, "Auto Yama", nil, Run("yama", 0.1, GU.YamaStep))
    AddToggle(GetItemsSection, "Auto Tushita", nil, Run("tushita", 0.03, GU.TushitaStep))
    AddToggle(GetItemsSection, "Auto TTK", nil, Run("ttk", 0.1, GU.TtkStep))
    AddToggle(GetItemsSection, "Auto Saber", nil, Run("saber", 0.1, GU.SaberStep))
    AddToggle(GetItemsSection, "Auto Craft Item Shark Anchor", nil, Run("sharkAnchor", 0.1, GU.SharkAnchorStep))
    AddToggle(GetItemsSection, "Auto Yoru Mini",
        "u need have 3 haki legendary, it will auto chest, kill Elite Hunter Find Chalice, Summon And Kill Rip Indra",
        Run("yoru", 0.1, GU.YoruStep))
    AddToggle(GetItemsSection, "Auto Yoru Mini (Hop Server)",
        "Hop after 20 chests (the hub has no chest-count box like banana Farming Other tab)",
        function(on) GU.on.yoruHop = on == true end)

    local MasteryWeaponSection = GetItemsTab:CreateSection("Mastery Weapon")
    AddToggle(MasteryWeaponSection, "Auto Farm Mastery 600 Melees", nil,
        MasteryToggle("mastery600Melee", "Melee", GU.MasteryMeleeStep))
    AddToggle(MasteryWeaponSection, "Auto Farm Mastery 600 Sword In Inventory", nil,
        MasteryToggle("mastery600Sword", "Sword", GU.MasterySwordStep))

    local UpgradeWeaponSection = GetItemsTab:CreateSection("Upgrade Weapon")
    local UpgradeLabel = UpgradeWeaponSection:CreateLabel({ Name = "Upgrade Weapon: —" })
    GU.statusUpgrade = function(text) pcall(function() UpgradeLabel:Set(text) end) end
    AddToggle(UpgradeWeaponSection, "Auto Upgrade Sword Inventory", nil, Run("upgradeSword", 0.1, GU.UpgradeSwordStep))
    AddToggle(UpgradeWeaponSection, "Auto Upgrade Gun Inventory", nil, Run("upgradeGun", 0.1, GU.UpgradeGunStep))

end

-- =====================================================
-- RACE LOGIC — Upgrade Race V2-V3, Race Draco, Race Cyborg, Race Ghoul
-- Port từ Banana Cat (DevxBananaCat): UpgradeRaceV2AndV3 (15804), AutoUpgradeRaceDraco (14541), Auto Trial Draco (14776),
--   CheckAcientOneDracoStatus (3834), BuyGearDracoV4, Auto Finish Train Draco Quest (15582), GetCyborg (16097), GetRaceGhoul (16268).
-- UI nằm ở tab V4 (section "Upgrade Race" ở đầu tab, các section Race Draco / Race Cyborg / Race Ghoul sau Kill Trial).
-- Khối này chỉ chứa logic. Các toggle gọi PhongRace.Toggle(key, bật/tắt), vòng lặp chạy bằng PhongGU.Loop.
-- Khác bản gốc:
--   * Hàm phụ lấy từ bộ GU của tab Get and Upgrade Items (FindBoss, NearestMob, SpawnFor, Kill, Hop, chest...).
--   * SpecialHop / HopServer -> PhongGU.Hop (đổi server ngẫu nhiên, không có dịch vụ Key).
--   * AutoAllSkill -> UseFarmSkills của hub. Bay -> BnnToTarget.
--   * Quest Bartilo (nhánh cuối của V1 trong banana) chưa port: thiếu thì báo trên màn hình.
--   * Fully Trial Draco / Ignore Craft Volcanic Magnet Draco chưa port (để cùng đợt với Fully Volcano).
--   * Tắt toggle thì vòng chạy dừng ở nhịp kế tiếp.
-- =====================================================
PhongRace = PhongRace or {}
do
    local R  = PhongRace
    local GU = PhongGU
    local SEA2 = { 4442272183, 79091703265657 }

    local function InSea(ids) return table.find(ids, game.PlaceId) ~= nil end
    local function On(key) return function() return GU.on[key] == true and not Window.Destroyed end end
    local function Say(key, text) pcall(GU.A_NotifyOnce, key, text, 8) end
    local function Status(text) if R.status then pcall(function() R.status:Set(text) end) end end
    local function Alive() return GU.Alive(lp.Character) end

    R.visited, R.humanKilled, R.skyKilled, R.ghoulKilled = {}, {}, {}, {}
    R.roughOffset, R.chestCount = 0, 0
    R.cy = { checked = false, chip = false }

    -- DetectMob / DetectPartSpawnMob: có mob thì đánh, không có thì bay tới điểm spawn (Y+60) rồi chờ
    function R.Hunt(names, still)
        local mob = GU.NearestMob(names)
        if mob then GU.Kill(mob, still, true) return true end
        local best, bestName, bestDist = nil, nil, math.huge
        for _, n in ipairs(names) do
            if not R.visited[n] then
                local p = GU.SpawnFor(n)
                if p then
                    local d = GU.Dist(p.Position)
                    if d < bestDist then best, bestName, bestDist = p, n, d end
                end
            end
        end
        if not best then
            R.visited = {}
            task.wait(0.25)
            return false
        end
        repeat
            task.wait(0.05)
            BnnToTarget(best.CFrame * CFrame.new(0, 60, 0))
        until not best.Parent or GU.Dist(best.Position) <= 100 or GU.NearestMob(names) or not still()
        R.visited[bestName] = true
        task.wait(0.25)
        return false
    end

    -- Nhặt chest gần nhất (mẫu của Auto Yoru / Auto Mink V2). Đứng sát 5 giây không ăn được thì đánh dấu Ignored.
    function R.CollectChest(still)
        local chest = GU.A_GetNearestChest()
        if chest then
            R.chestCount = R.chestCount + 1
            local nearSince
            repeat
                task.wait()
                if not Alive() then break end
                if GU.Dist(chest.Position) <= 5 then
                    if not nearSince then
                        nearSince = tick()
                    elseif tick() - nearSince >= 5 then
                        GU.A_MarkIgnored(chest)
                        task.wait(0.5)
                    end
                    GU.PressKey(Enum.KeyCode.Space, 0)
                    CancelFlightOnly()
                end
                BnnToTarget(chest.CFrame, true)
            until not chest.Parent or not still() or chest:GetAttribute("IsDisabled")
                or chest:FindFirstChild("Ignored") or not chest:FindFirstChild("TouchInterest")
        else
            local m = GU.A_PathFindChest()
            if m then
                BnnToTarget(m.Part.CFrame)
                if GU.Dist(m.Part.Position) <= 100 or GU.A_GetNearestChest() then GU.A_MarkIgnored(m) end
            else
                GU.A_ClearPiratesIgnored()
            end
        end
    end

    -- ---------- CheckRace: " V1" / " V2" / " V3" / " V4" ----------
    function R.CheckRace()
        if lp.Character and lp.Character:FindFirstChild("RaceTransformed") then return " V4" end
        local w = CommF:InvokeServer("Wenlocktoad", "1")
        local a = CommF:InvokeServer("Alchemist", "1")
        if w == -2 then return " V3" end
        if a == -2 then return " V2" end
        return " V1"
    end

    -- ---------- PvP (Skypiea V2 / Ghoul V2) ----------
    local function PickPlayer(skip, needRace)
        for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
            local ch = p.Character
            local hum = ch and ch:FindFirstChild("Humanoid")
            if p ~= lp and workspace.Characters:FindFirstChild(p.Name) and not table.find(skip, p.Name)
                and hum and hum.Health > 0 and ch:FindFirstChild("HumanoidRootPart") then
                local okRace, race = pcall(function() return p.Data.Race.Value end)
                if not needRace or (okRace and race == needRace) then return p end
            end
        end
        return nil
    end
    local function InSafeZone(ch)
        local zones = workspace._WorldOrigin:FindFirstChild("SafeZones")
        if not zones then return false end
        for _, z in ipairs(zones:GetChildren()) do
            if z:IsA("Part") and (z.Position - ch.HumanoidRootPart.Position).Magnitude <= 400
                and ch.Humanoid.Health / ch.Humanoid.MaxHealth >= 0.9 then
                return true
            end
        end
        return false
    end
    -- CheckPlayercantAttack: thông báo "không đánh được" của game, mỗi thông báo chỉ tính một lần cho mỗi người
    local function CantAttack(ch)
        local gui = lp.PlayerGui:FindFirstChild("Notifications")
        if not gui then return false end
        for _, d in ipairs(gui:GetDescendants()) do
            if d:IsA("TextLabel") and string.find(d.Text, "attack") and not d:FindFirstChild(ch.Name) then
                local tag = Instance.new("TextBox")
                tag.Name = ch.Name
                tag.Parent = d.Parent
                d:Destroy()
                return true
            end
        end
        return false
    end
    local function PvP(target, still)
        local started = tick()
        local ch = target.Character
        repeat
            task.wait()
            if not Alive() or not ch or not ch.Parent or not ch:FindFirstChild("HumanoidRootPart") then break end
            pcall(function()
                if lp.PlayerGui.Main.BottomHUDList.PvpDisabled.Visible then CommF:InvokeServer("EnablePvp") end
            end)
            local hrp = ch.HumanoidRootPart
            pcall(function() getgenv().AimPos = CFrame.new(hrp.Position, hrp.Position + hrp.Velocity / 1.2) end)
            if GU.Dist(hrp.Position) < 50 then
                GU.Hrp().CFrame = hrp.CFrame * CFrame.new(0, 0, 3)
                pcall(UseFarmSkills)
            else
                BnnToTarget(hrp.CFrame * CFrame.new(0, 0, 3))
            end
        until tick() - started >= 70 or ch.Humanoid.Health <= 0 or InSafeZone(ch) or CantAttack(ch) or not still()
    end

    -- ---------- Fishman V2: săn SeaBeast (cần thuyền) ----------
    local function DetectSeaBeast()
        local folder = workspace:FindFirstChild("SeaBeasts")
        if not folder then return nil end
        for _, v in ipairs(folder:GetChildren()) do
            if v.Name == "SeaBeast1" then
                local ok, text = pcall(function() return v.HealthBBG.Frame.TextLabel.Text end)
                local maxHp = ok and tonumber((tostring(text):match("/([%d,]+)") or ""):gsub(",", ""))
                if maxHp and maxHp >= 90000 then return v end
            end
        end
        return nil
    end
    local function FishV2(still)
        local beast, boat = DetectSeaBeast(), PhongSea.CheckBoat()
        if not beast then
            if not boat then
                local dock = CFrame.new(-11.94833755493164, 10.293913841247559, 2957.010498046875)
                if GU.Dist(dock.Position) > 8 then
                    BnnToTarget(dock)
                else
                    CommF:InvokeServer("BuyBoat", "PirateBrigade")
                end
            else
                local spot = CFrame.new(753.0653686523438, boat.WorldPivot.Y, 6994.5146484375)
                if (boat.VehicleSeat.Position - spot.Position).Magnitude > 50 then
                    boat.VehicleSeat.CFrame = spot
                elseif not GU.Hum().Sit then
                    BnnToTarget(boat.VehicleSeat.CFrame)
                end
            end
            return
        end
        repeat
            task.wait()
            if not beast.Parent then break end
            PhongSea.TeleportSeaEvents(beast)
            local hrp = beast:FindFirstChild("HumanoidRootPart")
            if hrp then
                pcall(function() getgenv().AimPos = CFrame.new(hrp.Position.X, 40, hrp.Position.Z) end)
                if GU.Dist(hrp.Position) < 400 then pcall(UseFarmSkills) end
            end
            local hp = beast:FindFirstChild("Health")
        until not beast.Parent or (hp and hp.Value <= 0) or not still()
    end

    -- Cyborg V2: cầm một trái ác quỷ trong người
    local function HoldingFruit()
        for _, h in ipairs({ lp.Character, lp.Backpack }) do
            if h then
                for _, t in ipairs(h:GetChildren()) do
                    if t:IsA("Tool") and string.find(t.Name, "Fruit") then return true end
                end
            end
        end
        return false
    end
    local function LoadAnyFruit()
        local ok, inv = pcall(function() return CommF:InvokeServer("getInventory") end)
        if not ok or type(inv) ~= "table" then return end
        for _, it in pairs(inv) do
            if it.Type == "Blox Fruit" then
                pcall(function() CommF:InvokeServer("LoadFruit", it.Name) end)
                return
            end
        end
    end

    -- ======================= Auto Upgrade Race V2-V3 =======================
    function R.UpgradeV2V3()
        local still = On("v2v3")
        local ver = R.CheckRace()
        Status("Race: " .. tostring(lp.Data.Race.Value) .. ver)
        if ver == " V3" then
            Say("v3done", "V3 done")
            task.wait(5)
            return
        end
        if not InSea(SEA2) then
            CommF:InvokeServer("TravelDressrosa")
            return
        end

        if ver == " V1" then
            if lp.Data.Beli.Value < 500000 then
                Say("beli500", "Need >= 500k Beli")
                task.wait(5)
                return
            end
            local alch = CommF:InvokeServer("Alchemist", "1")
            if alch == 0 then
                CommF:InvokeServer("Alchemist", "2")
            elseif alch == 1 then
                if not GU.A_HasTool("Flower 1") then
                    BnnToTarget(workspace.Flower1.CFrame)
                elseif not GU.A_HasTool("Flower 2") then
                    BnnToTarget(workspace.Flower2.CFrame)
                elseif not GU.A_HasTool("Flower 3") then
                    R.Hunt({ "Swan Pirate" }, still)
                end
            elseif alch == 2 then
                local spot = CFrame.new(-2777.6001, 72.9661407, -3571.42285)
                if GU.Dist(spot.Position) < 8 then
                    BnnToTarget(spot)
                else
                    CommF:InvokeServer("Alchemist", "3")
                end
            else
                Say("bartilo", "V1 needs the Bartilo quest done first (the hub does not do this step yet)")
                task.wait(5)
            end
            return
        end

        -- V2 / V3: nói chuyện với Wenlocktoad, rồi làm nhiệm vụ riêng của tộc
        local w = CommF:InvokeServer("Wenlocktoad", "1")
        if w == 0 then
            CommF:InvokeServer("Wenlocktoad", "2")
            return
        elseif w == 2 then
            CommF:InvokeServer("Wenlocktoad", "3")
            return
        elseif w == -1 then
            Say("beli2m", "Need >= 2m Beli")
            task.wait(5)
            return
        end

        local key = tostring(lp.Data.Race.Value) .. ver
        if key == "Human V2" then
            local boss
            for _, n in ipairs({ "Jeremy", "Orbitus", "Diamond" }) do
                if not table.find(R.humanKilled, n) then
                    boss = GU.FindBoss(n)
                    if boss then break end
                end
            end
            if boss then
                local name = boss.Name
                GU.Kill(boss, still, false)
                if not table.find(R.humanKilled, name) then table.insert(R.humanKilled, name) end
            else
                Say("humanboss", "Waiting for the Human boss to spawn")
                task.wait(5)
            end
        elseif key == "Mink V2" then
            R.CollectChest(still)
        elseif key == "Cyborg V2" then
            if not HoldingFruit() then LoadAnyFruit() end
        elseif key == "Fishman V2" then
            FishV2(still)
        elseif key == "Skypiea V2" then
            local p = PickPlayer(R.skyKilled, "Skypiea")
            if p then
                table.insert(R.skyKilled, p.Name)
                PvP(p, still)
            else
                GU.Hop()
                task.wait(5)
            end
        elseif key == "Ghoul V2" then
            local p = PickPlayer(R.ghoulKilled, nil)
            if p then
                table.insert(R.ghoulKilled, p.Name)
                PvP(p, still)
            else
                GU.Hop()
                task.wait(5)
            end
        end
    end

    -- ======================= Draco: nâng V2-V3 =======================
    local DRACO_BUSY = { V2InProgress = true, V3InProgress = true, V2TurnInReady = true, V3TurnInReady = true }
    local function DragonRemote(cmd)
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local net = modules and modules:FindFirstChild("Net")
        local rf = net and net:FindFirstChild("RF/InteractDragonQuest")
        if not rf then return nil end
        local ok, res = pcall(function() return rf:InvokeServer(cmd) end)
        return ok and res or nil
    end
    local function DragonComplete()
        DragonRemote({ NPC = "Dragon Wizard", Command = "Ascension", Action = "Complete" })
        R.dracoQuest = nil
    end

    function R.UpgradeDraco()
        local still = On("v2v3Draco")
        if lp.Data.Race.Value ~= "Draco" then
            Say("dracoRace", "Switch to the Draco race first")
            task.wait(5)
            return
        end
        if GU.A_HasTool("Primordial Reign") then
            Say("dracoDone", "Draco V3 is done")
            task.wait(5)
            return
        end
        local wizard = GU.FindNpc("Dragon Wizard")
        if not wizard then
            Status("Draco: Dragon Wizard not found")
            task.wait(1)
            return
        end
        local function nearWizard()
            if GU.Dist(wizard.HumanoidRootPart.Position) > 8 then
                BnnToTarget(wizard.HumanoidRootPart.CFrame * CFrame.new(0, 4, 4))
                return false
            end
            return true
        end

        local q = R.dracoQuest
        local state = type(q) == "table" and q.AvailableVQuest or nil
        Status("Draco quest: " .. tostring(state))
        if not state or not DRACO_BUSY[state] then
            if nearWizard() then
                R.dracoQuest = DragonRemote({ NPC = "Dragon Wizard", Command = "Speak" })
                task.wait(1)
                local q2 = R.dracoQuest
                local s2 = type(q2) == "table" and q2.AvailableVQuest or nil
                if s2 == "V2" or s2 == "V3" then
                    DragonRemote({ NPC = "Dragon Wizard", Command = "Ascension", Action = "Begin" })
                    R.dracoQuest = DragonRemote({ NPC = "Dragon Wizard", Command = "Speak" })
                end
            end
        elseif state == "V2TurnInReady" or state == "V3TurnInReady" then
            DragonComplete()
        elseif state == "V2InProgress" then
            if not GU.CountItem("Fire Flower", 5) then
                local flower
                local folder = workspace:FindFirstChild("FireFlowers")
                if folder then
                    for _, m in ipairs(folder:GetChildren()) do
                        if m:IsA("Model") then flower = m break end
                    end
                end
                if flower and flower.PrimaryPart then
                    BnnToTarget(flower.PrimaryPart.CFrame)
                    if GU.Dist(flower.PrimaryPart.Position) < 8 then
                        local prompt = flower:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt then pcall(fireproximityprompt, prompt, 1) end
                    end
                else
                    R.Hunt({ "Forest Pirate" }, still)
                end
            elseif nearWizard() then
                DragonComplete()
            end
        elseif state == "V3InProgress" then
            if not R.killedShark then
                local shark, boat = GU.FindBoss("Terrorshark"), PhongSea.CheckBoat()
                if not shark then
                    if not boat then
                        local dock = CFrame.new(-16204.0810546875, 9.0863618850708, 479.2259521484375)
                        if GU.Dist(dock.Position) > 8 then
                            BnnToTarget(dock)
                        else
                            CommF:InvokeServer("BuyBoat", "PirateBrigade")
                        end
                    else
                        local rough = PhongSea.DetectRoughSea()
                        if rough then
                            task.wait(1)
                            R.roughOffset = (R.roughOffset == 0) and 7000 or 0
                            GU.A_MarkIgnored(rough)
                            task.wait(0.5)
                        end
                        local target = CFrame.new(-32975.9921875, boat.WorldPivot.Y, 25963.7109375 + R.roughOffset)
                        if not GU.Hum().Sit then
                            BnnToTarget(boat.VehicleSeat.CFrame)
                        else
                            PhongSea.ManageTween(boat.VehicleSeat, target, 350, "TweenBoat")
                        end
                    end
                else
                    repeat
                        task.wait()
                        if not shark.Parent then break end
                        PhongSea.TeleportSeaEvents(shark)
                        local hrp = shark:FindFirstChild("HumanoidRootPart")
                        if hrp then pcall(function() getgenv().AimPos = CFrame.new(hrp.Position.X, 40, hrp.Position.Z) end) end
                        EquipSelectedWeapon()
                        ClickM1(shark, true)
                    until not GU.Alive(shark) or not still()
                    R.killedShark = true
                end
            elseif nearWizard() then
                DragonComplete()
                R.killedShark = false
            end
        end
    end

    -- ======================= Draco: Ancient One =======================
    -- CheckAcientOneDracoStatus (banana 3834)
    function R.DracoStatus()
        if not (lp.Character and lp.Character:FindFirstChild("RaceTransformed")) then
            if table.find({ 7449423635, 100117331123089 }, game.PlaceId) then
                local ok, v = pcall(function() return workspace.HydraIslandClient.RemoteFunction:InvokeServer("Interacted") end)
                if ok and (v == 1 or v == 2 or v == 3 or v == 4) then return "Ready For Trial" end
            end
            return "You have yet to achieve greatness"
        end
        local k, r, m = CommF:InvokeServer("UpgradeRace", "Check", 2)
        if k == 1 or k == 3 then return "Required Train More" end
        if k == 2 or k == 4 or k == 7 then return "Can Buy Gear With " .. tostring(m) .. " Fragments" end
        if k == 5 then return "You Are Done Your Race." end
        if k == 6 then return "Upgrades completed: " .. tostring((r or 2) - 2) .. "/3, Need Trains More" end
        if k == 8 then return "Remaining " .. tostring(10 - (r or 0)) .. " training sessions." end
        if k == 0 then return "Ready For Trial" end
        return "You have yet to achieve greatness"
    end
    function R.BuyGear()
        if string.find(R.DracoStatus(), "Can Buy Gear", 1, true) then
            CommF:InvokeServer("UpgradeRace", "Buy", 2)
        end
    end

    -- Relic của Trial of Flames (CheckModelTrialDraco / GetRelicChuaDat / GetRelicChuanbiDat)
    local function RelicActive(model)
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("ParticleEmitter") and d.Enabled then return true end
        end
        return false
    end
    local function TrialModels()
        local out = {}
        local map = workspace:FindFirstChild("Map")
        local folder = map and map:FindFirstChild("DracoTrial")
        if folder then
            for _, n in ipairs({ "Relic1", "Relic2", "Relic3", "EndRelic1", "EndRelic2", "EndRelic3", "Door1", "Door2",
                "Door3", "Brazier1", "Brazier2", "Brazier3", "Center", "EndPlatform", "TeleportOut" }) do
                out[n] = folder:FindFirstChild(n, true)
            end
        end
        local origin = workspace:FindFirstChild("_WorldOrigin")
        if origin then
            for _, m in ipairs(origin:GetChildren()) do
                if m:IsA("Model") and m.Name == "Relic" then
                    local mesh = m:FindFirstChildWhichIsA("MeshPart")
                    if mesh then
                        if mesh.Color == Color3.fromRGB(132, 203, 0) then out.RelicModel1 = m end
                        if mesh.Color == Color3.fromRGB(232, 106, 110) then out.RelicModel2 = m end
                        if mesh.Color == Color3.fromRGB(191, 153, 0) then out.RelicModel3 = m end
                    end
                end
            end
        end
        return out
    end
    local function FindRelic(models, needReady)
        for k, v in pairs(models) do
            if type(k) == "string" and string.find(k, "RelicModel") and RelicActive(v)
                and (not needReady or (v.PrimaryPart and v.PrimaryPart:FindFirstChild("AlignPosition"))) then
                return v, k
            end
        end
        return nil
    end
    local function PressPrompt(model)
        if GU.Dist(model.WorldPivot.Position) > 8 then
            BnnToTarget(model.WorldPivot)
        else
            task.wait(2)
            local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt then pcall(fireproximityprompt, prompt) end
            task.wait(2)
        end
    end

    -- Auto Trial Draco (banana 14776): đi tới Prehistoric Island, vào Trial of Flames, bấm relic; xong tự tắt
    function R.TrialDraco()
        local locs = workspace._WorldOrigin:FindFirstChild("Locations")
        local loc = locs and locs:FindFirstChild("Trial of Flames")
        if loc and lp:DistanceFromCharacter(loc.Position) <= 3000 then
            local door = workspace.Map.DracoTrial.TrialDoor.DoorTouch
            if door:FindFirstChild("TouchInterest") then
                R.doneTrial = true
                BnnToTarget(door.CFrame)
                task.wait(2)
                return
            end
            if lp.PlayerGui.Main.TopHUDList.RaidTimer.Visible then
                local models = TrialModels()
                local ready, readyKey = FindRelic(models, true)
                local lit, litKey = FindRelic(models, false)
                if ready then
                    local finish = models["EndRelic" .. readyKey:split("RelicModel")[2]]
                    if finish then PressPrompt(finish) end
                elseif lit then
                    local relic = models["Relic" .. litKey:split("RelicModel")[2]]
                    if relic then PressPrompt(relic) end
                end
            else
                ReplicatedStorage.Remotes.DracoTrial:InvokeServer()
                task.wait(3)
            end
        else
            if R.doneTrial then
                Say("trialDone", "Trial Draco xong")
                R.doneTrial = false
                if R.trialToggle then pcall(function() R.trialToggle:Set(false) end) end
                return
            end
            local map = workspace:FindFirstChild("Map")
            local island = map and map:FindFirstChild("PrehistoricIsland")
            if island then
                local tp = island:FindFirstChild("TrialTeleport")
                if tp then
                    BnnToTarget(tp.CFrame)
                else
                    local npc = GU.FindNpc("Fossil Expert")
                    if npc then BnnToTarget(npc.HumanoidRootPart.CFrame) end
                end
            else
                Say("noPrehistoric", "No Prehistoric Island yet")
                task.wait(5)
            end
        end
    end

    -- Auto Finish Train Draco Quest: mua gear khi đủ điều kiện, không thì cày mob xương (e của banana)
    function R.TrainDraco()
        if string.find(R.DracoStatus(), "Can Buy Gear", 1, true) then
            R.BuyGear()
        else
            R.Hunt(BONE_MOBS, On("trainDraco"))
        end
    end

    -- ======================= Cyborg =======================
    local function NotifyHas(text)
        local gui = lp.PlayerGui:FindFirstChild("Notifications")
        if not gui then return false end
        for _, n in ipairs(gui:GetChildren()) do
            if n.Name == "NotificationTemplate" then
                local ok, t = pcall(function() return n.TranslateMe.Text end)
                if ok and t == text then return true end
            end
        end
        return false
    end
    local function SummonClick()
        local ok, cd = pcall(function() return workspace.Map.CircleIsland.RaidSummon.Button.Main.ClickDetector end)
        if ok and cd then pcall(fireclickdetector, cd) end
    end

    function R.GetCyborg()
        local still = On("getCyborg")
        local cy = R.cy
        if CommF:InvokeServer("CyborgTrainer", "Check") == 2 then
            Say("cyDone", "Cyborg owned, turning off")
            if R.cyborgToggle then pcall(function() R.cyborgToggle:Set(false) end) end
            return
        end
        if not InSea(SEA2) then
            CommF:InvokeServer("TravelDressrosa")
            return
        end
        if CommF:InvokeServer("CyborgTrainer", "Check") then
            CommF:InvokeServer("CyborgTrainer", "Buy")
            return
        end
        if not cy.checked and not GU.A_HasTool("Core Brain") then
            repeat
                task.wait(1)
                SummonClick()
            until NotifyHas("{color1_Green}Please supply a {item1} to continue.{color1_/}")
                or NotifyHas("{color1_Red}Microchip not found.{color1_/}") or not still()
            if NotifyHas("{color1_Red}Microchip not found.{color1_/}") then
                cy.chip = false
            elseif NotifyHas("{color1_Green}Please supply a {item1} to continue.{color1_/}") then
                cy.chip = true
            end
            cy.checked = true
        end
        if R.fully and not GU.FindBoss("Order") and not cy.chip then
            if not GU.A_HasTool("Fist of Darkness") then
                if R.chestCount >= 20 and R.hopChest then
                    task.wait(5)
                    GU.Hop()
                    return
                end
                R.CollectChest(still)
            else
                task.wait(1)
                repeat
                    task.wait()
                    SummonClick()
                until not GU.A_HasTool("Fist of Darkness") or not still()
                task.wait(0.5)
                if R.fullyToggle then pcall(function() R.fullyToggle:Set(false) end) end
                cy.chip = true
            end
            return
        end
        if cy.chip then
            if GU.A_HasTool("Core Brain") then
                SummonClick()
                return
            end
            local order = GU.FindBoss("Order")
            if order then
                GU.Kill(order, still, false)
            elseif not GU.A_HasTool("Microchip") and lp.Data.Fragments.Value >= 1000 then
                CommF:InvokeServer("BlackbeardReward", "Microchip", "2")
                task.wait(2)
            elseif GU.A_HasTool("Microchip") then
                SummonClick()
            end
        end
    end

    -- ======================= Ghoul =======================
    local GHOUL_DESK = CFrame.new(918.615234, 122.202454, 33454.3789, -0.999998808, 0, 0.00172644004, 0, 1, 0, -0.00172644004, 0, -0.999998808)
    function R.GetGhoul()
        local still = On("getGhoul")
        if not InSea(SEA2) then
            CommF:InvokeServer("TravelDressrosa")
            return
        end
        if lp.Data.Race.Value == "Ghoul" or CommF:InvokeServer("Ectoplasm", "BuyCheck", 4, true) == 2
            or CommF:InvokeServer("Ectoplasm", "Change", 4, true) == 1 then
            Say("ghoulDone", "Ghoul owned, turning off")
            if R.ghoulToggle then pcall(function() R.ghoulToggle:Set(false) end) end
            return
        end
        if not GU.CountItem("Ectoplasm", 100) then
            R.Hunt({ "Ship Deckhand", "Ship Steward", "Ship Officer", "Ship Engineer" }, still)
            return
        end
        if GU.A_HasTool("Hellfire Torch") then
            if GU.Dist(GHOUL_DESK.Position) <= 8 then
                CommF:InvokeServer("Ectoplasm", "BuyCheck", 4)
                CommF:InvokeServer("Ectoplasm", "Buy", 4)
            else
                BnnToTarget(GHOUL_DESK)
            end
        else
            local boss = GU.FindBoss("Cursed Captain")
            if boss then
                GU.Kill(boss, still, false)
                task.wait(5)
            else
                if R.hopGhoul then GU.Hop() end
                Say("captain", "Waiting for the Cursed Captain to spawn")
                task.wait(5)
            end
        end
    end

    -- ======================= Đăng ký vòng lặp cho toggle =======================
    R.defs = {
        v2v3       = { interval = 0.3, fn = function() R.UpgradeV2V3() end },
        v2v3Draco  = { interval = 0.3, fn = function() R.UpgradeDraco() end },
        trialDraco = { interval = 0.1, fn = function() R.TrialDraco() end },
        buyGear    = { interval = 0.3, fn = function() R.BuyGear() end },
        trainDraco = { interval = 0.1, fn = function() R.TrainDraco() end },
        getCyborg  = { interval = 0.1, fn = function() R.GetCyborg() end },
        getGhoul   = { interval = 0.1, fn = function() R.GetGhoul() end },
    }
    function R.Toggle(key, on)
        local d = R.defs[key]
        if not d then return end
        GU.Loop(key, on, d.interval, d.fn)
    end

    -- Nhãn "Acient One Draco Status" của banana: cập nhật 5 giây một lần
    task.spawn(function()
        while task.wait(5) and not Window.Destroyed do
            if R.dracoLabel then
                local ok, text = pcall(R.DracoStatus)
                if ok then pcall(function() R.dracoLabel:Set("Ancient One: " .. tostring(text)) end) end
            end
        end
    end)
end

-- STARTUP
-- Khôi phục cài đặt đã lưu sau khi mọi tab dựng xong (PhongSave ở ngay sau khi tạo Window)
task.spawn(function()
    task.wait(1.5)
    local ok, n = pcall(PhongSave.Restore)
    if ok and n and n > 0 then
        pcall(function()
            Window:Notify({ Title = "PhongdzHub", Content = "Restored " .. n .. " saved toggles", Duration = 4 })
        end)
    end
end)

task.delay(0.8, function()
    Window:Notify({
        Title = "PhongdzHub",
        Content = "Loaded! Farm modes, weapon selection and Super Fast Attack are ready.",
        Duration = 4,
    })
end)
