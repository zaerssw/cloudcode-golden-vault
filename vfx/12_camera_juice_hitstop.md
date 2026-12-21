# Camera Juice, Hitstop & Post Flash

## When to Use
Client-only polish on hits, parries, explosions, ultimates. Prefer `Sleitnick/RbxUtil` (`Shake` + `Spring`) over unmaintained legacy `RbxCameraShaker`. For 3D debris/particle hitstop, pair `spectralwiz/prisma` (`TimeScale`) with `AnimationTrack:AdjustSpeed(0)`.

## Tuning Table
| Effect | Light | Heavy | Ult | Math / Duration |
| --- | --- | --- | --- | --- |
| Hitstop | `0.035s` | `0.075s` | `0.11s` | `AdjustSpeed(0)` + `TimeScale=0` |
| FOV Punch | `+3 deg` | `+6 deg` | `+10 deg` | `0.26s` Quad Out to base |
| Trauma Add | `0.22` | `0.55` | `0.90` | `decay=1.8/s`, clamp `[0,1]` |
| Shake Mag | `.45st/.8d` | `1.1st/2.4d` | `1.8st/3.8d` | `shake = trauma^2` |
| Bloom / CC | `+.15/+.08` | `+.35/+.18` | `+.60/+.28` | `0.16–0.18s` Quad Out |

## Luau Recipe (LocalScript Module)
```lua
local Lighting, RunService = game:GetService("Lighting"), game:GetService("RunService")
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local Q, O = Enum.EasingStyle.Quad, Enum.EasingDirection.Out

local Juice, trauma, baseFov, clock = {}, 0, 70, 0
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "JuiceCC"; cc.Enabled = true; cc.Parent = Lighting
local bloom = Instance.new("BloomEffect")
bloom.Name = "JuiceBloom"; bloom.Intensity = 0.25; bloom.Threshold = 1.1; bloom.Parent = Lighting

function Juice.hitstop(animator: Animator, duration: number)
    local saved: { [AnimationTrack]: number } = {}
    for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
        saved[tr] = tr.Speed; tr:AdjustSpeed(0)
    end
    task.delay(duration, function()
        for tr, spd in pairs(saved) do
            if tr.IsPlaying then tr:AdjustSpeed(spd) end
        end
    end)
end

function Juice.impact(addTrauma: number, fovDelta: number, bloomBump: number)
    local cam = workspace.CurrentCamera
    trauma = math.clamp(trauma + addTrauma, 0, 1)
    if cam then
        cam.FieldOfView = baseFov + fovDelta
        HK.tween(cam, 0.26, Q, O, { FieldOfView = baseFov })
    end
    bloom.Intensity = 0.25 + bloomBump
    cc.Contrast = math.clamp(bloomBump * 0.5, 0, 0.28)
    HK.tween(bloom, 0.18, Q, O, { Intensity = 0.25 })
    HK.tween(cc, 0.16, Q, O, { Contrast = 0 })
end

RunService:BindToRenderStep("CloudCodeJuiceShake", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if trauma <= 0.001 then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    clock += dt * 38
    local s = trauma * trauma
    cam.CFrame = cam.CFrame * CFrame.new(math.sin(clock * 1.3) * s * 1.1, math.cos(clock * 1.7) * s * 1.1, 0) * CFrame.Angles(0, 0, math.sin(clock * 2.1) * math.rad(s * 2.8))
    trauma = math.max(0, trauma - 1.8 * dt)
end)

return Juice
```
