-- Qoti Hub: Missile Control & Fling Script
-- Created by: Ab_aste

local Player = game.Players.LocalPlayer
local Mouse = Player:GetMouse()
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local SelectedMissile = nil
local IsControlling = false
local Connection = nil

-- إنشاء زر التفعيل/الإلغاء (الدائري الصغير في أقصى اليمين فوق)
local ScreenGui = Instance.new("ScreenGui", Player.PlayerGui)
local ActionBtn = Instance.new("TextButton", ScreenGui)
local UICorner = Instance.new("UICorner", ActionBtn)

ActionBtn.Size = UDim2.new(0, 35, 0, 35)
ActionBtn.Position = UDim2.new(1, -45, 0, 10) -- أقصى اليمين فوق فوق
ActionBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
ActionBtn.Text = "OFF"
ActionBtn.TextColor3 = Color3.new(1, 1, 1)
ActionBtn.Font = Enum.Font.SourceSansBold
ActionBtn.TextSize = 12
UICorner.CornerRadius = UDim.new(1, 0) -- يجعله دائرة تماماً

-- 1. وظيفة "لمس الصاروخ بالخيط" (تحديد الصاروخ عند الضغط عليه)
Mouse.Button1Down:Connect(function()
    if not IsControlling and Mouse.Target and Mouse.Target.Name:lower():find("missile") or Mouse.Target.Name:lower():find("rocket") then
        SelectedMissile = Mouse.Target
        ActionBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        ActionBtn.Text = "READY"
        print("Target Locked: " .. SelectedMissile.Name)
    end
end)

-- 2. وظيفة الطيران والتحكم (Fling & Fly)
local function StartControlling()
    if not SelectedMissile then return end
    
    IsControlling = true
    ActionBtn.Text = "ON"
    ActionBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    
    -- جعل اللاعب غير قابل للمس لتجنب الموت أثناء الطيران
    Player.Character.HumanoidRootPart.Anchored = true
    
    Connection = RunService.RenderStepped:Connect(function()
        if SelectedMissile and IsControlling then
            -- تحريك الصاروخ باتجاه الماوس (طيران حر)
            SelectedMissile.CFrame = CFrame.new(SelectedMissile.Position, Mouse.Hit.p) * CFrame.new(0, 0, -2)
            
            -- كاميرا تلاحق الصاروخ
            Camera.CameraSubject = SelectedMissile
            
            -- ميزة الـ Fling (تدوير الصاروخ بسرعة خيالية لضرب الأشياء)
            SelectedMissile.RotVelocity = Vector3.new(0, 1000, 0) 
            SelectedMissile.Velocity = SelectedMissile.CFrame.LookVector * 200
        end
    end)
end

local function StopControlling()
    IsControlling = false
    ActionBtn.Text = "OFF"
    ActionBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    
    if Connection then Connection:Disconnect() end
    Camera.CameraSubject = Player.Character.Humanoid
    Player.Character.HumanoidRootPart.Anchored = false
    SelectedMissile = nil
end

-- 3. تفعيل الزر
ActionBtn.MouseButton1Click:Connect(function()
    if IsControlling then
        StopControlling()
    else
        if SelectedMissile then
            StartControlling()
        else
            print("لم تحدد صاروخاً بعد!")
        end
    end
end)
