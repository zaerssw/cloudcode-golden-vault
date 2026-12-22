--!strict
-- CloudCode HelperKit (hardened type-safe Roblox Studio helper module)
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local HelperKit = {}

local function isInstance(val: any): boolean
    return typeof(val) == "Instance"
end

local function isAttachment(val: any): boolean
    return typeof(val) == "Instance" and val:IsA("Attachment")
end

local function toNumber(val: any, fallback: number): number
    local n = tonumber(val)
    if n == nil or n ~= n or n == math.huge or n == -math.huge then
        return fallback
    end
    return n
end

local function toVector3(val: any, fallback: Vector3): Vector3
    if typeof(val) == "Vector3" then
        return val
    elseif typeof(val) == "CFrame" then
        return val.Position
    elseif type(val) == "table" then
        if val.X ~= nil or val.Y ~= nil or val.Z ~= nil then
            return Vector3.new(toNumber(val.X, fallback.X), toNumber(val.Y, fallback.Y), toNumber(val.Z, fallback.Z))
        elseif #val >= 3 then
            return Vector3.new(toNumber(val[1], fallback.X), toNumber(val[2], fallback.Y), toNumber(val[3], fallback.Z))
        end
    end
    return fallback
end

local function toColor3(val: any, fallback: Color3): Color3
    if typeof(val) == "Color3" then
        return val
    elseif type(val) == "table" then
        local r, g, b = tonumber(val[1] or val.R or val.r), tonumber(val[2] or val.G or val.g), tonumber(val[3] or val.B or val.b)
        if r and g and b and r == r and g == g and b == b then
            if r > 1 or g > 1 or b > 1 then
                return Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
            end
            return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
        end
    elseif type(val) == "string" then
        local ok, c = pcall(Color3.fromHex, val)
        if ok and typeof(c) == "Color3" then
            return c
        end
    end
    return fallback
end

local MATERIAL_ALIASES: { [string]: Enum.Material } = {
    Gold = Enum.Material.Metal,
    Obsidian = Enum.Material.Basalt,
    Paper = Enum.Material.SmoothPlastic,
    Stone = Enum.Material.Slate,
    Steel = Enum.Material.Metal,
    Iron = Enum.Material.Metal,
    Leather = Enum.Material.SmoothPlastic,
}

local function toMaterial(val: any, fallback: Enum.Material): Enum.Material
    if typeof(val) == "EnumItem" and val.EnumType == Enum.Material then
        return val
    elseif type(val) == "string" then
        local alias = MATERIAL_ALIASES[val]
        if alias then
            return alias
        end
        local ok, item = pcall(function()
            return (Enum.Material :: any)[val]
        end)
        if ok and typeof(item) == "EnumItem" and item.EnumType == Enum.Material then
            return item
        end
    end
    return fallback
end

local PART_TYPE_ALIASES: { [string]: Enum.PartType } = {
    Sphere = Enum.PartType.Ball,
    Ball = Enum.PartType.Ball,
    Block = Enum.PartType.Block,
    Box = Enum.PartType.Block,
    Cylinder = Enum.PartType.Cylinder,
    Wedge = Enum.PartType.Wedge,
    CornerWedge = Enum.PartType.CornerWedge,
}

local function toPartType(val: any): Enum.PartType?
    if typeof(val) == "EnumItem" and val.EnumType == Enum.PartType then
        return val
    elseif type(val) == "string" then
        return PART_TYPE_ALIASES[val]
    end
    return nil
end

local function toEasingStyle(val: any, fallback: Enum.EasingStyle): Enum.EasingStyle
    if typeof(val) == "EnumItem" and val.EnumType == Enum.EasingStyle then
        return val
    elseif type(val) == "string" then
        local ok, item = pcall(function()
            return (Enum.EasingStyle :: any)[val]
        end)
        if ok and typeof(item) == "EnumItem" and item.EnumType == Enum.EasingStyle then
            return item
        end
    end
    return fallback
end

local function toEasingDirection(val: any, fallback: Enum.EasingDirection): Enum.EasingDirection
    if typeof(val) == "EnumItem" and val.EnumType == Enum.EasingDirection then
        return val
    elseif type(val) == "string" then
        local ok, item = pcall(function()
            return (Enum.EasingDirection :: any)[val]
        end)
        if ok and typeof(item) == "EnumItem" and item.EnumType == Enum.EasingDirection then
            return item
        end
    end
    return fallback
end

local function toColorSequence(val: any): ColorSequence
    if typeof(val) == "ColorSequence" then
        return val
    elseif typeof(val) == "Color3" then
        return ColorSequence.new(val)
    elseif type(val) == "table" and #val > 0 then
        if typeof(val[1]) == "ColorSequenceKeypoint" then
            local kps: { ColorSequenceKeypoint } = {}
            for _, kp in ipairs(val) do
                if typeof(kp) == "ColorSequenceKeypoint" then
                    table.insert(kps, kp)
                end
            end
            if #kps >= 2 then
                local ok, seq = pcall(ColorSequence.new, kps)
                if ok then
                    return seq
                end
            elseif #kps == 1 then
                return ColorSequence.new(kps[1].Value)
            end
        else
            local colors: { Color3 } = {}
            for _, entry in ipairs(val) do
                if typeof(entry) == "Color3" then
                    table.insert(colors, entry)
                end
            end
            if #colors == 1 then
                return ColorSequence.new(colors[1])
            elseif #colors == 2 then
                return ColorSequence.new(colors[1], colors[2])
            elseif #colors > 2 then
                local kps: { ColorSequenceKeypoint } = {}
                local last = #colors - 1
                for i, c in ipairs(colors) do
                    table.insert(kps, ColorSequenceKeypoint.new((i - 1) / last, c))
                end
                return ColorSequence.new(kps)
            end
        end
    end
    return ColorSequence.new(Color3.fromRGB(255, 255, 255))
end

local function toNumberSequence(val: any, fallback: number): NumberSequence
    local safeFallback = toNumber(fallback, 1)
    if typeof(val) == "NumberSequence" then
        return val
    elseif type(val) == "number" or type(val) == "string" then
        local n = tonumber(val)
        if n ~= nil and n == n and n ~= math.huge and n ~= -math.huge then
            return NumberSequence.new(n)
        end
    elseif type(val) == "table" and #val > 0 then
        if typeof(val[1]) == "NumberSequenceKeypoint" then
            local kps: { NumberSequenceKeypoint } = {}
            for _, kp in ipairs(val) do
                if typeof(kp) == "NumberSequenceKeypoint" then
                    table.insert(kps, kp)
                end
            end
            if #kps >= 2 then
                local ok, seq = pcall(NumberSequence.new, kps)
                if ok then
                    return seq
                end
            elseif #kps == 1 then
                return NumberSequence.new(kps[1].Value)
            end
        else
            local nums: { number } = {}
            for _, entry in ipairs(val) do
                local n = tonumber(entry)
                if n ~= nil and n == n and n ~= math.huge and n ~= -math.huge then
                    table.insert(nums, n)
                end
            end
            if #nums == 1 then
                return NumberSequence.new(nums[1])
            elseif #nums == 2 then
                return NumberSequence.new(nums[1], nums[2])
            elseif #nums > 2 then
                local kps: { NumberSequenceKeypoint } = {}
                local last = #nums - 1
                for i, n in ipairs(nums) do
                    table.insert(kps, NumberSequenceKeypoint.new((i - 1) / last, n))
                end
                return NumberSequence.new(kps)
            end
        end
    end
    return NumberSequence.new(safeFallback)
end

local function toNumberRange(val: any, fallbackMin: number, fallbackMax: number): NumberRange
    local safeMin = toNumber(fallbackMin, 0.4)
    local safeMax = toNumber(fallbackMax, safeMin)
    if safeMin > safeMax then
        safeMin, safeMax = safeMax, safeMin
    end
    if typeof(val) == "NumberRange" then
        return val
    elseif type(val) == "number" or type(val) == "string" then
        local n = tonumber(val)
        if n ~= nil and n == n and n ~= math.huge and n ~= -math.huge then
            return NumberRange.new(n, n)
        end
    elseif type(val) == "table" and #val > 0 then
        local a = tonumber(val[1])
        local b = tonumber(val[2])
        if a ~= nil and a == a and a ~= math.huge and a ~= -math.huge then
            if b ~= nil and b == b and b ~= math.huge and b ~= -math.huge then
                if a > b then
                    a, b = b, a
                end
                return NumberRange.new(a, b)
            end
            return NumberRange.new(a, a)
        end
    end
    return NumberRange.new(safeMin, safeMax)
end

function HelperKit.part(props: { [string]: any }?): Part
    local cfg: { [string]: any } = if type(props) == "table" then props else {}
    local p = Instance.new("Part")
    p.Name = tostring(cfg.Name or "Part")
    local shape = toPartType(cfg.Shape)
    if shape then
        p.Shape = shape
    end
    local rawSize = toVector3(cfg.Size, Vector3.new(1, 1, 1))
    p.Size = Vector3.new(
        math.max(0.001, toNumber(rawSize.X, 1)),
        math.max(0.001, toNumber(rawSize.Y, 1)),
        math.max(0.001, toNumber(rawSize.Z, 1))
    )
    if typeof(cfg.CFrame) == "CFrame" then
        p.CFrame = cfg.CFrame
    elseif cfg.Position ~= nil then
        p.Position = toVector3(cfg.Position, Vector3.zero)
    end
    p.Color = toColor3(cfg.Color, Color3.fromRGB(200, 200, 200))
    p.Material = toMaterial(cfg.Material, Enum.Material.SmoothPlastic)
    p.Transparency = math.clamp(toNumber(cfg.Transparency, 0), 0, 1)
    p.Anchored = if type(cfg.Anchored) == "boolean" then cfg.Anchored else true
    p.CanCollide = if type(cfg.CanCollide) == "boolean" then cfg.CanCollide else false
    p.CanQuery = if type(cfg.CanQuery) == "boolean" then cfg.CanQuery else false
    p.CanTouch = if type(cfg.CanTouch) == "boolean" then cfg.CanTouch else false
    p.CastShadow = if type(cfg.CastShadow) == "boolean" then cfg.CastShadow else false
    if isInstance(cfg.Parent) then
        p.Parent = cfg.Parent
    end
    return p
end

-- Upright cylinder helper (avoids Roblox local-X axis trap).
-- Supports both positional (parent, bottomPos, radius, height, color, material, transparency)
-- and props-table calls ({ Parent, Name, BottomPos/Position/CFrame, Radius, Height, Color, Material, Transparency }).
function HelperKit.uprightCylinder(
    parent: any,
    bottomPos: any?,
    radius: any?,
    height: any?,
    color: any?,
    material: any?,
    transparency: any?
): Part
    if type(parent) == "table" and not isInstance(parent) then
        local cfg = parent
        local r = math.max(0.001, toNumber(cfg.Radius or cfg.radius, 1))
        local h = math.max(0.001, toNumber(cfg.Height or cfg.height, 1))
        local cf: CFrame
        if typeof(cfg.CFrame) == "CFrame" then
            cf = cfg.CFrame * CFrame.Angles(0, 0, math.pi * 0.5)
        else
            local basePos = toVector3(cfg.BottomPos or cfg.bottomPos or cfg.Position or cfg.position, Vector3.zero)
            cf = CFrame.new(basePos + Vector3.new(0, h * 0.5, 0)) * CFrame.Angles(0, 0, math.pi * 0.5)
        end
        return HelperKit.part({
            Parent = cfg.Parent,
            Name = cfg.Name or "Cylinder",
            Shape = Enum.PartType.Cylinder,
            Size = Vector3.new(h, r * 2, r * 2),
            CFrame = cf,
            Color = cfg.Color or cfg.color,
            Material = cfg.Material or cfg.material,
            Transparency = cfg.Transparency or cfg.transparency,
            Anchored = cfg.Anchored,
            CanCollide = cfg.CanCollide,
            CanQuery = cfg.CanQuery,
            CanTouch = cfg.CanTouch,
            CastShadow = cfg.CastShadow,
        })
    end

    local bPos = toVector3(bottomPos, Vector3.zero)
    local r = math.max(0.001, toNumber(radius, 1))
    local h = math.max(0.001, toNumber(height, 1))
    return HelperKit.part({
        Parent = parent,
        Name = "Cylinder",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(h, r * 2, r * 2),
        CFrame = CFrame.new(bPos + Vector3.new(0, h * 0.5, 0)) * CFrame.Angles(0, 0, math.pi * 0.5),
        Color = color,
        Material = material,
        Transparency = transparency,
    })
end

function HelperKit.spatialSound(
    parent: any,
    soundId: any?,
    volume: any?,
    speed: any?,
    looped: any?,
    maxDist: any?
): Sound
    local s = Instance.new("Sound")
    s.SoundId = if type(soundId) == "string" then soundId else ""
    s.Volume = math.clamp(toNumber(volume, 0.5), 0, 10)
    s.PlaybackSpeed = math.clamp(toNumber(speed, 1), 0.05, 20)
    s.Looped = looped == true
    local rollMax = math.max(1, toNumber(maxDist, 180))
    s.RollOffMode = Enum.RollOffMode.InverseTapered
    s.RollOffMinDistance = math.min(12, rollMax)
    s.RollOffMaxDistance = rollMax
    if isInstance(parent) then
        s.Parent = parent
    end
    return s
end

function HelperKit.emitter(
    parent: any,
    texture: any?,
    color: any?,
    size: any?,
    lifetime: any?,
    lightEmission: any?
): ParticleEmitter
    local pe = Instance.new("ParticleEmitter")
    pe.Texture = if type(texture) == "string" then texture else ""
    pe.Color = toColorSequence(color)
    pe.Size = toNumberSequence(size, 1)
    pe.Lifetime = toNumberRange(lifetime, 0.4, 1.0)
    pe.LightEmission = math.clamp(toNumber(lightEmission, 0), 0, 1)
    pe.RotSpeed = NumberRange.new(-90, 90)
    pe.Enabled = false
    if isInstance(parent) then
        pe.Parent = parent
    end
    return pe
end

function HelperKit.trail(
    parent: any,
    att0: any?,
    att1: any?,
    color: any?,
    widthScale: any?,
    lifetime: any?
): Trail
    local tr = Instance.new("Trail")
    if isAttachment(att0) then
        tr.Attachment0 = att0
    else
        warn("[HelperKit.trail] Attachment0 expected Attachment, got " .. typeof(att0))
    end
    if isAttachment(att1) then
        tr.Attachment1 = att1
    else
        warn("[HelperKit.trail] Attachment1 expected Attachment, got " .. typeof(att1))
    end
    tr.Color = toColorSequence(color)
    tr.WidthScale = toNumberSequence(widthScale, 1)
    tr.Lifetime = math.clamp(toNumber(lifetime, 0.4), 0.01, 20)
    if isInstance(parent) then
        tr.Parent = parent
    end
    return tr
end

function HelperKit.beam(
    parent: any,
    att0: any?,
    att1: any?,
    color: any?,
    width0: any?,
    width1: any?,
    texture: any?
): Beam
    local b = Instance.new("Beam")
    if isAttachment(att0) then
        b.Attachment0 = att0
    else
        warn("[HelperKit.beam] Attachment0 expected Attachment, got " .. typeof(att0))
    end
    if isAttachment(att1) then
        b.Attachment1 = att1
    else
        warn("[HelperKit.beam] Attachment1 expected Attachment, got " .. typeof(att1))
    end
    b.Color = toColorSequence(color)
    b.Width0 = math.max(0, toNumber(width0, 1))
    b.Width1 = math.max(0, toNumber(width1, 1))
    if type(texture) == "string" then
        b.Texture = texture
    end
    if isInstance(parent) then
        b.Parent = parent
    end
    return b
end

function HelperKit.tween(
    inst: any,
    duration: any?,
    style: any?,
    dir: any?,
    goal: any?,
    repeatCount: any?,
    reverses: any?
): Tween?
    if not isInstance(inst) or type(goal) ~= "table" then
        warn("[HelperKit.tween] Invalid instance or goal table")
        return nil
    end
    local dur = math.max(0.01, toNumber(duration, 0.25))
    local eStyle = toEasingStyle(style, Enum.EasingStyle.Quad)
    local eDir = toEasingDirection(dir, Enum.EasingDirection.Out)
    local rep = math.max(-1, math.floor(toNumber(repeatCount, 0)))
    local rev = reverses == true
    local ok, tw = pcall(function()
        return TweenService:Create(inst, TweenInfo.new(dur, eStyle, eDir, rep, rev, 0), goal)
    end)
    if not ok or not tw then
        warn("[HelperKit.tween] TweenService:Create failed: " .. tostring(tw))
        return nil
    end
    tw:Play()
    return tw
end

function HelperKit.cleanup(inst: any, delaySec: any?)
    if not isInstance(inst) then
        return
    end
    Debris:AddItem(inst, math.max(0, toNumber(delaySec, 0)))
end

local function makeWedgeBase(cls: string, props: { [string]: any }?): BasePart
    local cfg: { [string]: any } = if type(props) == "table" then props else {}
    local w = Instance.new(cls) :: BasePart
    w.Name = tostring(cfg.Name or cls)
    local rawSize = toVector3(cfg.Size, Vector3.new(1, 1, 1))
    w.Size = Vector3.new(
        math.max(0.001, toNumber(rawSize.X, 1)),
        math.max(0.001, toNumber(rawSize.Y, 1)),
        math.max(0.001, toNumber(rawSize.Z, 1))
    )
    if typeof(cfg.CFrame) == "CFrame" then
        w.CFrame = cfg.CFrame
    elseif cfg.Position ~= nil then
        w.Position = toVector3(cfg.Position, Vector3.zero)
    end
    w.Color = toColor3(cfg.Color, Color3.fromRGB(200, 200, 200))
    w.Material = toMaterial(cfg.Material, Enum.Material.SmoothPlastic)
    w.Transparency = math.clamp(toNumber(cfg.Transparency, 0), 0, 1)
    w.Anchored = if type(cfg.Anchored) == "boolean" then cfg.Anchored else true
    w.CanCollide = if type(cfg.CanCollide) == "boolean" then cfg.CanCollide else false
    w.CanQuery = if type(cfg.CanQuery) == "boolean" then cfg.CanQuery else false
    w.CanTouch = if type(cfg.CanTouch) == "boolean" then cfg.CanTouch else false
    w.CastShadow = if type(cfg.CastShadow) == "boolean" then cfg.CastShadow else true
    if isInstance(cfg.Parent) then
        w.Parent = cfg.Parent
    end
    return w
end

function HelperKit.wedge(props: { [string]: any }?): WedgePart
    return makeWedgeBase("WedgePart", props) :: WedgePart
end

function HelperKit.cornerWedge(props: { [string]: any }?): CornerWedgePart
    return makeWedgeBase("CornerWedgePart", props) :: CornerWedgePart
end

function HelperKit.groundModel(model: any, floorY: any?): number
    if not isInstance(model) or not model:IsA("Model") then
        warn("[HelperKit.groundModel] Expected Model, got " .. typeof(model))
        return 0
    end
    local targetY = toNumber(floorY, 0)
    local minY = math.huge
    for _, inst in ipairs(model:GetDescendants()) do
        if inst:IsA("BasePart") then
            local cf = inst.CFrame
            local s = inst.Size
            local extY = (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) * 0.5
            local partMinY = cf.Position.Y - extY
            if partMinY < minY then
                minY = partMinY
            end
        end
    end
    if minY == math.huge then
        return 0
    end
    local deltaY = targetY - minY
    model:PivotTo(model:GetPivot() + Vector3.new(0, deltaY, 0))
    return deltaY
end

HelperKit.alignModelToFloor = HelperKit.groundModel

function HelperKit.weldModel(model: any, anchorPart: any?): number
    if not isInstance(model) or not model:IsA("Model") then
        return 0
    end
    local root: BasePart? = if isInstance(anchorPart) and anchorPart:IsA("BasePart")
        then anchorPart
        elseif model.PrimaryPart then model.PrimaryPart
        else model:FindFirstChildWhichIsA("BasePart", true)
    if not root then
        return 0
    end
    local count = 0
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") and d ~= root then
            local wc = Instance.new("WeldConstraint")
            wc.Part0 = root
            wc.Part1 = d
            wc.Parent = root
            count += 1
        end
    end
    return count
end

return HelperKit
