-- Tải thư viện giao diện mượt mà Rayfield
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "The Forsaken Ultra Hub 🌌",
   LoadingTitle = "Đang tải hệ thống hack...",
   LoadingSubtitle = "by Gemini AI",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false
})

-- KHỞI TẠO BIẾN HỆ THỐNG
local _G = _G or {}
_G.InfStamina = false
_G.AutoBlock = false
_G.HitboxExpander = false
_G.HitboxSize = 12
_G.KillAura = false
_G.AuraRange = 15
_G.WalkSpeed = 16
_G.JumpPower = 50
_G.ESP = false
_G.AutoRepair = false
_G.AutoBackstab = false -- Biến cho tính năng Auto Backstab 2x

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- VÒNG LẶP CORE XỬ LÝ CHỨC NĂNG (HEARTBEAT)
-- ==========================================
RunService.Heartbeat:Connect(function()
    pcall(function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local char = LocalPlayer.Character
            local hum = char.Humanoid
            local myHrp = char.HumanoidRootPart
            
            -- Tốc độ & Nhảy cao
            hum.WalkSpeed = _G.WalkSpeed
            hum.JumpPower = _G.JumpPower
            
            -- Infinite Stamina
            if _G.InfStamina then
                local stam = char:FindFirstChild("Stamina") or LocalPlayer:FindFirstChild("Stamina")
                if stam then stam.Value = 9999 end
                char:SetAttribute("Stamina", 9999)
            end
            
            -- Auto Block
            if _G.AutoBlock then
                for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
                    if v:IsA("RemoteEvent") and (v.Name:lower():match("block") or v.Name:lower():match("combat")) then
                        v:FireServer(true)
                    end
                end
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
            end
            
            -- Kill Aura
            if _G.KillAura then
                local tool = char:FindFirstChildOfClass("Tool")
                if tool then
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                            local dist = (myHrp.Position - p.Character.HumanoidRootPart.Position).Magnitude
                            if dist <= _G.AuraRange then
                                tool:Activate()
                            end
                        end
                    end
                end
            end
            
            -- AUTO BACKSTAB TWO TIME (TỰ ĐỘNG ĐÂM LÉN 2 LẦN)
            if _G.AutoBackstab then
                local tool = char:FindFirstChildOfClass("Tool")
                if tool then
                    for _, p in ipairs(Players:GetPlayers()) do
                        -- Tìm mục tiêu gần nhất trong tầm đánh
                        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") then
                            local enemyHrp = p.Character.HumanoidRootPart
                            local dist = (myHrp.Position - enemyHrp.Position).Magnitude
                            
                            -- Nếu mục tiêu ở trong phạm vi kích hoạt Backstab (mặc định tầm 15 studs)
                            if dist <= _G.AuraRange and p.Character.Humanoid.Health > 0 then
                                -- Tính toán vị trí ngay phía sau lưng kẻ địch (Cách lưng 2.5 studs)
                                -- enemyHrp.CFrame.LookVector là hướng mặt của địch, dấu trừ (-) giúp lấy hướng sau lưng
                                local backPos = enemyHrp.CFrame * CFrame.new(0, 0, 2.5)
                                
                                -- Xoay mặt nhân vật của mình hướng thẳng vào lưng kẻ địch
                                local targetCFrame = CFrame.lookAt(backPos.Position, enemyHrp.Position)
                                
                                -- Dịch chuyển tức thời ra sau lưng kẻ địch
                                myHrp.CFrame = targetCFrame
                                
                                -- Thực hiện chuỗi đâm lén 2 lần liên tiếp (Two Time)
                                tool:Activate() -- Phát chém thứ 1
                                task.wait(0.1)  -- Delay cực nhỏ để game nhận diện đòn đánh
                                tool:Activate() -- Phát chém thứ 2
                                
                                break -- Ưu tiên xử lý xong 1 mục tiêu rồi mới sang mục tiêu khác
                            end
                        end
                    end
                end
            end
            
            -- Auto Repair máy
            if _G.AutoRepair then
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") and (obj.ObjectText:lower():match("generator") or obj.ObjectText:lower():match("repair") or obj.Name:lower():match("repair")) then
                        local dist = (myHrp.Position - obj.Parent:GetPivot().Position).Magnitude
                        if dist <= obj.MaxActivationDistance then
                            fireproximityprompt(obj)
                        end
                    end
                end
                
                local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                if PlayerGui then
                    for _, gui in ipairs(PlayerGui:GetDescendants()) do
                        if gui.Name:lower():match("skillcheck") or gui.Name:lower():match("repairgui") then
                            if gui.Visible == true then
                                task.wait(0.05)
                                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                                task.wait(0.05)
                                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
                            end
                        end
                    end
                end
            end
            
        end
    end)
end)

-- ==========================================
-- XỬ LÝ HITBOX & ESP (RENDERSTEPPED)
-- ==========================================
RunService.RenderStepped:Connect(function()
    pcall(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = p.Character.HumanoidRootPart
                
                -- Hitbox
                if _G.HitboxExpander then
                    hrp.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize)
                    hrp.Transparency = 0.6
                    hrp.BrickColor = BrickColor.new("Really blue")
                    hrp.Material = Enum.Material.Neon
                    hrp.CanCollide = false
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                    hrp.CanCollide = true
                end
                
                -- ESP
                local high = p.Character:FindFirstChild("ESPHighlight")
                if _G.ESP then
                    if not high then
                        high = Instance.new("Highlight")
                        high.Name = "ESPHighlight"
                        high.Parent = p.Character
                        high.FillColor = Color3.fromRGB(255, 0, 0)
                        high.FillTransparency = 0.5
                        high.OutlineColor = Color3.fromRGB(255, 255, 255)
                    end
                else
                    if high then high:Destroy() end
                end
            end
        end
    end)
end)

-- ==========================================
-- GIAO DIỆN MENU UI
-- ==========================================

-- TAB COMBAT
local CombatTab = Window:CreateTab("⚔️ Combat", nil)

CombatTab:CreateToggle({
   Name = "Auto Backstab 2x (Đâm lén x2)",
   CurrentValue = false,
   Callback = function(v) 
       _G.AutoBackstab = v 
       if v then
           Rayfield:Notify({Title = "Combat", Content = "Đã bật Tự động Đâm lén sau lưng!", Duration = 2})
       end
   end,
})
CombatTab:CreateToggle({
   Name = "Auto Block (Đỡ đòn 24/7)",
   CurrentValue = false,
   Callback = function(v) _G.AutoBlock = v end,
})
CombatTab:CreateToggle({
   Name = "Expand Hitbox (Bật Tăng Hitbox)",
   CurrentValue = false,
   Callback = function(v) _G.HitboxExpander = v end,
})
CombatTab:CreateSlider({
   Name = "Kích thước Hitbox",
   Min = 2, Max = 30, Default = 12, Increment = 1,
   Callback = function(v) _G.HitboxSize = v end,
})
CombatTab:CreateToggle({
   Name = "Kill Aura (Tự Động Chém)",
   CurrentValue = false,
   Callback = function(v) _G.KillAura = v end,
})

-- TAB MISSION
local WorldTab = Window:CreateTab("🔧 Missions", nil)
WorldTab:CreateToggle({
   Name = "Auto Repair (Tự động sửa máy)",
   CurrentValue = false,
   Callback = function(v) _G.AutoRepair = v end,
})

-- TAB PLAYER
local PlayerTab = Window:CreateTab("👤 Player", nil)
PlayerTab:CreateToggle({
   Name = "Infinite Stamina (Vô Hạn Thể Lực)",
   CurrentValue = false,
   Callback = function(v) _G.InfStamina = v end,
})
PlayerTab:CreateSlider({
   Name = "Tốc độ chạy (WalkSpeed)",
   Min = 16, Max = 150, Default = 16, Increment = 1,
   Callback = function(v) _G.WalkSpeed = v end,
})
PlayerTab:CreateSlider({
   Name = "Độ nhảy cao (JumpPower)",
   Min = 50, Max = 200, Default = 50, Increment = 1,
   Callback = function(v) _G.JumpPower = v end,
})

-- TAB VISUALS
local VisualsTab = Window:CreateTab("👁️ Visuals", nil)
VisualsTab:CreateToggle({
   Name = "Player ESP (Xuyên Tường)",
   CurrentValue = false,
   Callback = function(v) _G.ESP = v end,
})

-- TAB SETTINGS
local SettingsTab = Window:CreateTab("⚙️ Cài đặt", nil)
SettingsTab:CreateButton({
   Name = "Tắt sạch Menu (Destroy UI)",
   Callback = function() Rayfield:Destroy() end,
})

Rayfield:Notify({Title = "Thành công!", Content = "Đã cập nhật Auto Backstab Two Time!", Duration = 4})
