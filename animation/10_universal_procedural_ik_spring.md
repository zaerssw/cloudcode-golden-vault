# Universal Procedural Layer (Springs, Tilt, Look-At & IK)

Add alive, responsive secondary motion—breathing, landing squash, weapon sway, camera recoil, banking lean, head tracking, and ground planting—on top of any keyframed rig.

## Critically Damped Spring Math
Critically damped springs (`ζ = 1`) settle fast with zero jittery oscillation, adapting cleanly to variable `dt` (clamp `dt <= 0.05`).
- **Breathing**: `freq = 1.6`, tiny vertical/pitch pulse (`±1.5°`).
- **Landing Squash**: velocity impulse into Y-offset spring (`freq = 10`, target `0`).
- **Weapon Sway / Camera Recoil**: inject mouse delta or shot kick (`freq = 14-18`).

## Velocity-Banked Tilt & Clamped Head Look-At
- **Banking**: Measure lateral velocity `localVel.X = hrp.CFrame:VectorToObjectSpace(hrp.AssemblyLinearVelocity).X`; roll root/waist by `math.clamp(-localVel.X * 0.6, -12, 12)` degrees.
- **Head Look-At**: Convert target direction into torso object space; clamp yaw to `±65°`, pitch to `±35°` so necks never twist backward. Blend alpha `0` during death/ragdoll or `Action4` lock.

## `IKControl` Foot & Hand Planting
Attach `IKControl` under `Humanoid` (or `AnimationController`) with `ChainRoot`, `EndEffector`, `Target` (an `Attachment` placed via downward raycast), and `Type = Enum.IKControlType.Position` (feet) or `Transform` (hands gripping weapons/ledges). Keep `SmoothTime = 0.08-0.15` and fade `Weight` cleanly (`0` airborne -> `1` grounded).

## Blending With `AnimationTrack`
Do not fight authored animations:
- Keyframed combat/emotes win via `track:AdjustWeight(w, fadeTime)` (drop idle procedural sway while attack weight > `0.5`).
- Multiply procedural offsets onto `joint.Transform` in `RunService.PreSimulation`: `joint.Transform = joint.Transform * offsetCF`.

## Spring + Banked Lean Helper (Luau)
```lua
local RunService = game:GetService("RunService")

local function newSpring(freq: number)
    return { pos = 0, vel = 0, freq = freq }
end

local function stepSpring(s: { pos: number, vel: number, freq: number }, target: number, dt: number): number
    local cdt = math.min(dt, 0.05)
    local w = s.freq * math.pi * 2
    local x = s.pos - target
    local exp = math.exp(-w * cdt)
    local c1 = x
    local c2 = s.vel + w * x
    s.pos = target + (c1 + c2 * cdt) * exp
    s.vel = (c2 - w * (c1 + c2 * cdt)) * exp
    return s.pos
end

local function bindProceduralLean(hrp: BasePart, waist: Motor6D | AnimationConstraint): RBXScriptConnection
    local bank = newSpring(8)
    return RunService.PreSimulation:Connect(function(dt: number)
        local localVel = hrp.CFrame:VectorToObjectSpace(hrp.AssemblyLinearVelocity)
        local targetRad = math.clamp(math.rad(-localVel.X * 0.7), math.rad(-12), math.rad(12))
        local roll = stepSpring(bank, targetRad, dt)
        waist.Transform = waist.Transform * CFrame.Angles(0, 0, roll)
    end)
end
```
