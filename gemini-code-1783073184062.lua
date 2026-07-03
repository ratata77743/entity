-- Configuration
local ENTITY_NAME = "Vanish"
local SPEED = 45
local DAMAGE = 100
local LOOK_DISTANCE = 50

-- Create the Entity Model
local entity = Instance.new("Part")
entity.Name = ENTITY_NAME
entity.Size = Vector3.new(4, 6, 4)
entity.Color = Color3.fromRGB(255, 0, 50)
entity.Material = Enum.Material.Neon
entity.CanCollide = false
entity.Anchored = true
entity.Position = game.Players.LocalPlayer.Character.HumanoidRootPart.Position + Vector3.new(0, 2, -100) -- Spawns 100 studs away
entity.Parent = workspace

-- Add a scary face / attachment
local attachment = Instance.new("Attachment", entity)
local particles = Instance.new("ParticleEmitter", attachment)
particles.Rate = 50
particles.Speed = NumberRange.new(5, 10)
particles.Color = ColorSequence.new(Color3.fromRGB(255, 0, 0))

-- Jumpscare/Damage Function
local function checkCollision()
    local character = game.Players.LocalPlayer.Character
    if character and character:FindFirstChild("HumanoidRootPart") then
        local distance = (entity.Position - character.HumanoidRootPart.Position).Magnitude
        if distance < 6 then
            character.Humanoid:TakeDamage(DAMAGE)
            entity:Destroy()
        end
    end
end

-- Ambient Effects (Light Flickering)
local function flickerLights()
    for _, light in pairs(workspace:GetDescendants()) do
        if light:IsA("PointLight") or light:IsA("SurfaceLight") then
            if (light.Parent.Position - entity.Position).Magnitude < LOOK_DISTANCE then
                task.spawn(function()
                    local originalIntensity = light.Intensity
                    light.Intensity = 0
                    task.wait(0.1)
                    light.Intensity = originalIntensity
                end)
            end
        end
    end
end

-- Movement Loop
task.spawn(function()
    while entity.Parent do
        -- Move the entity forward
        entity.Position = entity.Position + (entity.CFrame.LookVector * (SPEED * task.wait()))
        
        -- Run background checks
        checkCollision()
        flickerLights()
        
        -- Destroy if it travels too far past the player
        local playerPos = game.Players.LocalPlayer.Character.HumanoidRootPart.Position
        if (entity.Position - playerPos).Magnitude > 150 and entity.Position.Z > playerPos.Z then
            entity:Destroy()
            break
        end
    end
end)