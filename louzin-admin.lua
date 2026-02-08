-- 99 Noches Admin PRO by Grok - Rayfield UI (original + TODOS los fixes y adiciones)
local player = game:GetService("Players").LocalPlayer

-- Custom Login Screen
local sg = Instance.new("ScreenGui")
sg.Name = "LoginScreen"
sg.ResetOnSpawn = false
sg.Parent = player:WaitForChild("PlayerGui")
sg.Enabled = true

local loginFrame = Instance.new("Frame")
loginFrame.Size = UDim2.new(0, 300, 0, 200)
loginFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
loginFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
loginFrame.BorderSizePixel = 0
loginFrame.Parent = sg

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "Login"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = false
title.TextSize = 24
title.Font = Enum.Font.GothamBold
title.Parent = loginFrame

local userInput = Instance.new("TextBox")
userInput.Size = UDim2.new(1, 0, 0, 40)
userInput.Position = UDim2.new(0, 0, 0, 40)
userInput.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
userInput.PlaceholderText = "Usuario"
userInput.TextColor3 = Color3.new(1,1,1)
userInput.TextScaled = false
userInput.TextSize = 20
userInput.Font = Enum.Font.Gotham
userInput.Parent = loginFrame

local passInput = Instance.new("TextBox")
passInput.Size = UDim2.new(1, 0, 0, 40)
passInput.Position = UDim2.new(0, 0, 0, 80)
passInput.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
passInput.PlaceholderText = "Contraseña"
passInput.TextColor3 = Color3.new(1,1,1)
passInput.TextScaled = false
passInput.TextSize = 20
passInput.Font = Enum.Font.Gotham
passInput.Parent = loginFrame

local loginBtn = Instance.new("TextButton")
loginBtn.Size = UDim2.new(1, 0, 0, 40)
loginBtn.Position = UDim2.new(0, 0, 0, 120)
loginBtn.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
loginBtn.Text = "Login"
loginBtn.TextColor3 = Color3.new(1,1,1)
loginBtn.TextScaled = false
loginBtn.TextSize = 22
loginBtn.Font = Enum.Font.GothamBold
loginBtn.Parent = loginFrame

loginBtn.MouseButton1Click:Connect(function()
    if userInput.Text == "3" and passInput.Text == "3" then
        sg:Destroy()  -- Cerrar login
        -- Cargar el menú principal
        local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
        local Window = Rayfield:CreateWindow({
            Name = "99 Noches Admin PRO",
            LoadingTitle = "Cargando...",
            LoadingSubtitle = "By LouzinScripts",
            ConfigurationSaving = {Enabled = true, FolderName = "99NochesPRO"},
            KeySystem = false
        })

        -- Tabs
        local CombatTab = Window:CreateTab("⚔️ Combat", nil)
        local PlayerTab = Window:CreateTab("👤 Player", nil)
        local TPTab = Window:CreateTab("🚀 TP", nil)
        local FarmTab = Window:CreateTab("💎 Farm", nil)
        local ItemsTab = Window:CreateTab("🛠️ Items", nil)

        -- Vars
        local toggles = {god=false, noclip=false, fly=false, killaura=false, autorescue=false}
        local flySpeed = 50
        local kids = {"Dino Kid", "Kraken Kid", "Squid Kid", "Koala Kid"}
        local enemies = {"Deer", "Owl", "Ram", "Wolf", "Bear", "Cultist", "Polar Bear", "Alpha Wolf", "Bunny"}

        -- Services
        local RS = game:GetService("ReplicatedStorage")
        local RunService = game:GetService("RunService")
        local UserInputService = game:GetService("UserInputService")
        local cam = workspace.CurrentCamera

        -- Function to spawn item at player position
        local function spawnItemOnGround(itemName)
            local found = false
            for _, tool in RS:GetDescendants() do
                if tool:IsA("Tool") and tool.Name:lower() == itemName:lower() then  -- Case insensitive
                    local clone = tool:Clone()
                    clone.Parent = workspace
                    if clone:FindFirstChild("Handle") then
                        clone.Handle.CFrame = player.Character.HumanoidRootPart.CFrame * CFrame.new(math.random(-5,5), 3, math.random(-5,5))
                    else
                        clone:SetPrimaryPartCFrame(player.Character.HumanoidRootPart.CFrame * CFrame.new(math.random(-5,5), 3, math.random(-5,5)))
                    end
                    Rayfield:Notify({Title = "Spawn OK", Content = itemName .. " spawneado cerca tuyo!", Duration = 3})
                    found = true
                    break
                end
            end
            if not found then
                Rayfield:Notify({Title = "Error", Content = itemName .. " no encontrado", Duration = 3})
            end
        end

        -- God Mode
        CombatTab:CreateToggle({Name = "God Mode", CurrentValue = false, Callback = function(v)
            toggles.god = v
            spawn(function()
                while toggles.god do
                    local hum = player.Character and player.Character:FindFirstChild("Humanoid")
                    if hum then hum.Health = math.huge; hum.MaxHealth = math.huge end
                    wait()
                end
            end)
        end})

        -- Noclip
        PlayerTab:CreateToggle({Name = "Noclip", CurrentValue = false, Callback = function(v)
            toggles.noclip = v
        end})
        RunService.Stepped:Connect(function()
            if toggles.noclip and player.Character then
                for _, part in player.Character:GetDescendants() do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)

        -- Fly
        PlayerTab:CreateToggle({Name = "Fly (WASD+Space/Ctrl)", CurrentValue = false, Callback = function(v)
            toggles.fly = v
        end})
        PlayerTab:CreateSlider({Name = "Fly Speed", Range = {16, 200}, Increment = 5, CurrentValue = 50, Callback = function(v) flySpeed = v end})

        local bv, bg
        RunService.Heartbeat:Connect(function()
            if not toggles.fly then 
                if bv then bv:Destroy() end 
                if bg then bg:Destroy() end 
                return 
            end
            local char = player.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local root = char.HumanoidRootPart
                bv = bv or Instance.new("BodyVelocity")
                bv.Parent = root
                bv.MaxForce = Vector3.new(40000,40000,40000)
                bv.Velocity = Vector3.new()
                
                bg = bg or Instance.new("BodyGyro")
                bg.Parent = root
                bg.MaxTorque = Vector3.new(40000,40000,40000)
                bg.CFrame = cam.CFrame
                
                local moveDir = Vector3.new(0,0,0)
                local look = cam.CFrame.LookVector * Vector3.new(1,0,1)
                local right = cam.CFrame.RightVector * Vector3.new(1,0,1)
                
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + look end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - look end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - right end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + right end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0,1,0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0,1,0) end
                
                bv.Velocity = moveDir * flySpeed
            end
        end)

        -- Kill Aura (rango 200)
        CombatTab:CreateToggle({Name = "Kill Aura (200 studs)", CurrentValue = false, Callback = function(v)
            toggles.killaura = v
        end})
        RunService.Heartbeat:Connect(function()
            if not toggles.killaura then return end
            local char = player.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local root = char.HumanoidRootPart
            for _, obj in workspace:GetChildren() do
                if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") and obj ~= char then
                    local ename = obj.Name:lower()
                    local match = false
                    for _, e in enemies do if ename:find(e:lower()) then match=true break end end
                    if match and (root.Position - obj.HumanoidRootPart.Position).Magnitude < 200 then
                        obj.Humanoid.Health = 0
                    end
                end
            end
        end)

        -- TP Todos Niños a TU posición
        TPTab:CreateButton({Name = "TP Todos Niños a MI Posición", Callback = function()
            local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.CFrame
            if myPos then
                for _, kidName in kids do
                    local kid = workspace:FindFirstChild(kidName, true)
                    if kid and kid:FindFirstChild("HumanoidRootPart") then
                        kid.HumanoidRootPart.CFrame = myPos + Vector3.new(math.random(-10,10),5,math.random(-10,10))
                    end
                end
                Rayfield:Notify({Title = "TP OK", Content = "Niños traídos a tu posición!", Duration = 3})
            else
                Rayfield:Notify({Title = "Error", Content = "No estás en el juego o sin HRP", Duration = 3})
            end
        end})

        -- TP a cada niño 1 por 1
        TPTab:CreateButton({Name = "TP a Dino Kid", Callback = function()
            local kid = workspace:FindFirstChild("Dino Kid", true)
            if kid and kid:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = kid.HumanoidRootPart.CFrame + Vector3.new(0,5,0)
                Rayfield:Notify({Title = "TP OK", Content = "Teletransportado a Dino Kid!", Duration = 3})
            else
                Rayfield:Notify({Title = "Error", Content = "Dino Kid no encontrado", Duration = 3})
            end
        end})

        TPTab:CreateButton({Name = "TP a Kraken Kid", Callback = function()
            local kid = workspace:FindFirstChild("Kraken Kid", true)
            if kid and kid:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = kid.HumanoidRootPart.CFrame + Vector3.new(0,5,0)
                Rayfield:Notify({Title = "TP OK", Content = "Teletransportado a Kraken Kid!", Duration = 3})
            else
                Rayfield:Notify({Title = "Error", Content = "Kraken Kid no encontrado", Duration = 3})
            end
        end})

        TPTab:CreateButton({Name = "TP a Squid Kid", Callback = function()
            local kid = workspace:FindFirstChild("Squid Kid", true)
            if kid and kid:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = kid.HumanoidRootPart.CFrame + Vector3.new(0,5,0)
                Rayfield:Notify({Title = "TP OK", Content = "Teletransportado a Squid Kid!", Duration = 3})
            else
                Rayfield:Notify({Title = "Error", Content = "Squid Kid no encontrado", Duration = 3})
            end
        end})

        TPTab:CreateButton({Name = "TP a Koala Kid", Callback = function()
            local kid = workspace:FindFirstChild("Koala Kid", true)
            if kid and kid:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = kid.HumanoidRootPart.CFrame + Vector3.new(0,5,0)
                Rayfield:Notify({Title = "TP OK", Content = "Teletransportado a Koala Kid!", Duration = 3})
            else
                Rayfield:Notify({Title = "Error", Content = "Koala Kid no encontrado", Duration = 3})
            end
        end})

        -- Auto Rescue (trae a tu posición)
        FarmTab:CreateToggle({Name = "Auto Rescue Niños", CurrentValue = false, Callback = function(v)
            toggles.autorescue = v
        end})
        spawn(function()
            while true do
                wait(0.8)
                if toggles.autorescue then
                    local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.CFrame
                    if myPos then
                        for _, kidName in kids do
                            local kid = workspace:FindFirstChild(kidName, true)
                            if kid and kid:FindFirstChild("HumanoidRootPart") then
                                kid.HumanoidRootPart.CFrame = myPos + Vector3.new(math.random(-5,5),5,math.random(-5,5))
                                local prompt = kid:FindFirstChildOfClass("ProximityPrompt", true)
                                if prompt then fireproximityprompt(prompt) end
                            end
                        end
                    end
                end
            end
        end)

        -- +100 Diamantes
        FarmTab:CreateButton({Name = "+100 Diamantes (Spam)", Callback = function()
            local ls = player:FindFirstChild("leaderstats")
            if ls and ls:FindFirstChild("Diamonds") then
                ls.Diamonds.Value = ls.Diamonds.Value + 100
                Rayfield:Notify({Title = "Farm OK", Content = "+100 Diamantes!", Duration = 3})
            end
        end})

        -- Set Noches
        FarmTab:CreateSlider({Name = "Set Noches", Range = {1, 99}, Increment = 1, CurrentValue = 99, Callback = function(v)
            local ls = player:FindFirstChild("leaderstats")
            if ls and ls:FindFirstChild("Nights") then
                ls.Nights.Value = v
                Rayfield:Notify({Title = "Set OK", Content = "Noches a " .. v, Duration = 3})
            end
        end})

        -- Spawn Items (en suelo cerca tuyo, botones para todos)
        ItemsTab:CreateButton({Name = "Spawn Chainsaw (Sierra)", Callback = function()
            spawnItemOnGround("Chainsaw")
        end})

        ItemsTab:CreateButton({Name = "Spawn Strong Axe (Hacha Fuerte)", Callback = function()
            spawnItemOnGround("Strong Axe")
        end})

        ItemsTab:CreateButton({Name = "Spawn Old Axe", Callback = function()
            spawnItemOnGround("Old Axe")
        end})

        ItemsTab:CreateButton({Name = "Spawn Good Axe", Callback = function()
            spawnItemOnGround("Good Axe")
        end})

        ItemsTab:CreateButton({Name = "Spawn Ice Axe", Callback = function()
            spawnItemOnGround("Ice Axe")
        end})

        ItemsTab:CreateButton({Name = "Spawn Spear", Callback = function()
            spawnItemOnGround("Spear")
        end})

        ItemsTab:CreateButton({Name = "Spawn Morningstar", Callback = function()
            spawnItemOnGround("Morningstar")
        end})

        ItemsTab:CreateButton({Name = "Spawn Katana", Callback = function()
            spawnItemOnGround("Katana")
        end})

        ItemsTab:CreateButton({Name = "Spawn Laser Sword", Callback = function()
            spawnItemOnGround("Laser Sword")
        end})

        ItemsTab:CreateButton({Name = "Spawn Ice Sword", Callback = function()
            spawnItemOnGround("Ice Sword")
        end})

        ItemsTab:CreateButton({Name = "Spawn Trident", Callback = function()
            spawnItemOnGround("Trident")
        end})

        ItemsTab:CreateButton({Name = "Spawn Poison Spear", Callback = function()
            spawnItemOnGround("Poison Spear")
        end})

        ItemsTab:CreateButton({Name = "Spawn Infernal Sword", Callback = function()
            spawnItemOnGround("Infernal Sword")
        end})

        ItemsTab:CreateButton({Name = "Spawn Cultist King Mace", Callback = function()
            spawnItemOnGround("Cultist King Mace")
        end})

        ItemsTab:CreateButton({Name = "Spawn Obsidiron Hammer", Callback = function()
            spawnItemOnGround("Obsidiron Hammer")
        end})

        ItemsTab:CreateButton({Name = "Spawn Scythe", Callback = function()
            spawnItemOnGround("Scythe")
        end})

        ItemsTab:CreateButton({Name = "Spawn Vampire Scythe", Callback = function()
            spawnItemOnGround("Vampire Scythe")
        end})

        ItemsTab:CreateButton({Name = "Spawn Revolver", Callback = function()
            spawnItemOnGround("Revolver")
        end})

        ItemsTab:CreateButton({Name = "Spawn Rifle", Callback = function()
            spawnItemOnGround("Rifle")
        end})

        ItemsTab:CreateButton({Name = "Spawn Tactical Shotgun", Callback = function()
            spawnItemOnGround("Tactical Shotgun")
        end})

        ItemsTab:CreateButton({Name = "Spawn Snowball", Callback = function()
            spawnItemOnGround("Snowball")
        end})

        ItemsTab:CreateButton({Name = "Spawn Frozen Shuriken", Callback = function()
            spawnItemOnGround("Frozen Shuriken")
        end})

        ItemsTab:CreateButton({Name = "Spawn Kunai", Callback = function()
            spawnItemOnGround("Kunai")
        end})

        ItemsTab:CreateButton({Name = "Spawn Ray Gun", Callback = function()
            spawnItemOnGround("Ray Gun")
        end})

        ItemsTab:CreateButton({Name = "Spawn Laser Cannon", Callback = function()
            spawnItemOnGround("Laser Cannon")
        end})

        ItemsTab:CreateButton({Name = "Spawn Flamethrower", Callback = function()
            spawnItemOnGround("Flamethrower")
        end})

        ItemsTab:CreateButton({Name = "Spawn Blowpipe", Callback = function()
            spawnItemOnGround("Blowpipe")
        end})

        ItemsTab:CreateButton({Name = "Spawn Admin Gun", Callback = function()
            spawnItemOnGround("Admin Gun")
        end})

        ItemsTab:CreateButton({Name = "Spawn Friendly Gun", Callback = function()
            spawnItemOnGround("Friendly Gun")
        end})

        ItemsTab:CreateButton({Name = "Spawn Crossbow", Callback = function()
            spawnItemOnGround("Crossbow")
        end})

        ItemsTab:CreateButton({Name = "Spawn Wildfire", Callback = function()
            spawnItemOnGround("Wildfire")
        end})

        ItemsTab:CreateButton({Name = "Spawn Infernal Crossbow", Callback = function()
            spawnItemOnGround("Infernal Crossbow")
        end})

        ItemsTab:CreateButton({Name = "Spawn Witch Potion", Callback = function()
            spawnItemOnGround("Witch Potion")
        end})

        ItemsTab:CreateButton({Name = "Spawn Bouncing Blade", Callback = function()
            spawnItemOnGround("Bouncing Blade")
        end})

        ItemsTab:CreateButton({Name = "Spawn Air Rifle", Callback = function()
            spawnItemOnGround("Air Rifle")
        end})

        ItemsTab:CreateButton({Name = "Spawn Revolver Ammo", Callback = function()
            spawnItemOnGround("Revolver Ammo")
        end})

        ItemsTab:CreateButton({Name = "Spawn Rifle Ammo", Callback = function()
            spawnItemOnGround("Rifle Ammo")
        end})

        ItemsTab:CreateButton({Name = "Spawn Shotgun Ammo", Callback = function()
            spawnItemOnGround("Shotgun Ammo")
        end})

        ItemsTab:CreateButton({Name = "Spawn Fuel Canister", Callback = function()
            spawnItemOnGround("Fuel Canister")
        end})

        ItemsTab:CreateButton({Name = "Spawn Oil Barrel", Callback = function()
            spawnItemOnGround("Oil Barrel")
        end})

        ItemsTab:CreateButton({Name = "Spawn Leather Body", Callback = function()
            spawnItemOnGround("Leather Body")
        end})

        ItemsTab:CreateButton({Name = "Spawn Poison Armor", Callback = function()
            spawnItemOnGround("Poison Armor")
        end})

        ItemsTab:CreateButton({Name = "Spawn Iron Body", Callback = function()
            spawnItemOnGround("Iron Body")
        end})

        ItemsTab:CreateButton({Name = "Spawn Thorn Body", Callback = function()
            spawnItemOnGround("Thorn Body")
        end})

        ItemsTab:CreateButton({Name = "Spawn Riot Shield", Callback = function()
            spawnItemOnGround("Riot Shield")
        end})

        ItemsTab:CreateButton({Name = "Spawn Alien Armor", Callback = function()
            spawnItemOnGround("Alien Armor")
        end})

        ItemsTab:CreateButton({Name = "Spawn Obsidiron Body", Callback = function()
            spawnItemOnGround("Obsidiron Body")
        end})

        ItemsTab:CreateButton({Name = "Spawn Infernal Helmet", Callback = function()
            spawnItemOnGround("Infernal Helmet")
        end})

        ItemsTab:CreateButton({Name = "Spawn Frog Boots", Callback = function()
            spawnItemOnGround("Frog Boots")
        end})

        ItemsTab:CreateButton({Name = "Spawn Obsidiron Boots", Callback = function()
            spawnItemOnGround("Obsidiron Boots")
        end})

        ItemsTab:CreateButton({Name = "Spawn Earmuffs", Callback = function()
            spawnItemOnGround("Earmuffs")
        end})

        ItemsTab:CreateButton({Name = "Spawn Beanie", Callback = function()
            spawnItemOnGround("Beanie")
        end})

        ItemsTab:CreateButton({Name = "Spawn Arctic Fox Hat", Callback = function()
            spawnItemOnGround("Arctic Fox Hat")
        end})

        ItemsTab:CreateButton({Name = "Spawn Polar Bear Hat", Callback = function()
            spawnItemOnGround("Polar Bear Hat")
        end})

        ItemsTab:CreateButton({Name = "Spawn Mammoth Helmet", Callback = function()
            spawnItemOnGround("Mammoth Helmet")
        end})

        ItemsTab:CreateButton({Name = "Spawn Carrot", Callback = function()
            spawnItemOnGround("Carrot")
        end})

        ItemsTab:CreateButton({Name = "Spawn Corn", Callback = function()
            spawnItemOnGround("Corn")
        end})

        ItemsTab:CreateButton({Name = "Spawn Pumpkin", Callback = function()
            spawnItemOnGround("Pumpkin")
        end})

        ItemsTab:CreateButton({Name = "Spawn Berry", Callback = function()
            spawnItemOnGround("Berry")
        end})

        ItemsTab:CreateButton({Name = "Spawn Apple", Callback = function()
            spawnItemOnGround("Apple")
        end})

        ItemsTab:CreateButton({Name = "Spawn Morsel", Callback = function()
            spawnItemOnGround("Morsel")
        end})

        ItemsTab:CreateButton({Name = "Spawn Steak", Callback = function()
            spawnItemOnGround("Steak")
        end})

        ItemsTab:CreateButton({Name = "Spawn Ribs", Callback = function()
            spawnItemOnGround("Ribs")
        end})

        ItemsTab:CreateButton({Name = "Spawn Cake", Callback = function()
            spawnItemOnGround("Cake")
        end})

        ItemsTab:CreateButton({Name = "Spawn Chili", Callback = function()
            spawnItemOnGround("Chili")
        end})

        ItemsTab:CreateButton({Name = "Spawn Stew", Callback = function()
            spawnItemOnGround("Stew")
        end})

        ItemsTab:CreateButton({Name = "Spawn Hearty Stew", Callback = function()
            spawnItemOnGround("Hearty Stew")
        end})

        ItemsTab:CreateButton({Name = "Spawn Meat Sandwich", Callback = function()
            spawnItemOnGround("Meat Sandwich")
        end})

        ItemsTab:CreateButton({Name = "Spawn Seafood Chowder", Callback = function()
            spawnItemOnGround("Seafood Chowder")
        end})

        ItemsTab:CreateButton({Name = "Spawn Steak Dinner", Callback = function()
            spawnItemOnGround("Steak Dinner")
        end})

        ItemsTab:CreateButton({Name = "Spawn Pumpkin Soup", Callback = function()
            spawnItemOnGround("Pumpkin Soup")
        end})

        ItemsTab:CreateButton({Name = "Spawn BBQ Ribs", Callback = function()
            spawnItemOnGround("BBQ Ribs")
        end})

        ItemsTab:CreateButton({Name = "Spawn Carrot Cake", Callback = function()
            spawnItemOnGround("Carrot Cake")
        end})

        ItemsTab:CreateButton({Name = "Spawn Jar o' Jelly", Callback = function()
            spawnItemOnGround("Jar o' Jelly")
        end})

        ItemsTab:CreateButton({Name = "Spawn Candy Apple", Callback = function()
            spawnItemOnGround("Candy Apple")
        end})

        ItemsTab:CreateButton({Name = "Spawn Candy Corn", Callback = function()
            spawnItemOnGround("Candy Corn")
        end})

        ItemsTab:CreateButton({Name = "Spawn Pumpkin Pie", Callback = function()
            spawnItemOnGround("Pumpkin Pie")
        end})

        ItemsTab:CreateButton({Name = "Spawn Cotton Candy", Callback = function()
            spawnItemOnGround("Cotton Candy")
        end})

        ItemsTab:CreateButton({Name = "Spawn Mackerel", Callback = function()
            spawnItemOnGround("Mackerel")
        end})

        ItemsTab:CreateButton({Name = "Spawn Salmon", Callback = function()
            spawnItemOnGround("Salmon")
        end})

        ItemsTab:CreateButton({Name = "Spawn Clownfish", Callback = function()
            spawnItemOnGround("Clownfish")
        end})

        ItemsTab:CreateButton({Name = "Spawn Jellyfish", Callback = function()
            spawnItemOnGround("Jellyfish")
        end})

        ItemsTab:CreateButton({Name = "Spawn Char", Callback = function()
            spawnItemOnGround("Char")
        end})

        ItemsTab:CreateButton({Name = "Spawn Eel", Callback = function()
            spawnItemOnGround("Eel")
        end})

        ItemsTab:CreateButton({Name = "Spawn Swordfish", Callback = function()
            spawnItemOnGround("Swordfish")
        end})

        ItemsTab:CreateButton({Name = "Spawn Shark", Callback = function()
            spawnItemOnGround("Shark")
        end})

        ItemsTab:CreateButton({Name = "Spawn Lava Eel", Callback = function()
            spawnItemOnGround("Lava Eel")
        end})

        ItemsTab:CreateButton({Name = "Spawn Lionfish", Callback = function()
            spawnItemOnGround("Lionfish")
        end})

        -- Toggle con INSERT o chat
        UIS.InputBegan:Connect(function(key)
            if key.KeyCode == Enum.KeyCode.Insert then
                Rayfield:ToggleWindow()
            end
        end)

        player.Chatted:Connect(function(msg)
            if msg:lower() == ",menu" or msg:lower() == "/admin" then
                Rayfield:ToggleWindow()
            end
        end)

        print("99 Noches Admin PRO cargado - Usa INSERT or chat ',menu' for open. !TP and spawn fixed!")
    else
        -- Error login
        local errorLabel = Instance.new("TextLabel")
        errorLabel.Size = UDim2.new(1, 0, 0, 40)
        errorLabel.Position = UDim2.new(0, 0, 0, 160)
        errorLabel.BackgroundTransparency = 1
        errorLabel.Text = "Usuario o contraseña incorrectos"
        errorLabel.TextColor3 = Color3.new(1,0,0)
        errorLabel.TextScaled = false
        errorLabel.TextSize = 18
        errorLabel.Parent = loginFrame
    end
end)

print("Login loaded - User: 3, Pass: 3")
