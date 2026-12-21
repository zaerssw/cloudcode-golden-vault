# Universal Non-R15 Rigs (Quadrupeds, Dragons, Bosses)

Animate any custom skeleton—wolves, horses, winged dragons, spiders, towering bosses, tails, chains, or FPS viewmodels—by layering phase-shifted FK waves over safe joint detection.

## Joint Detection (`AvatarJointUpgrade` Ready)
Modern Roblox rigs may use `AnimationConstraint` instead of `Motor6D`. Always query both and write `.Transform` on the resolved joint.

```lua
local RunService = game:GetService("RunService")

local function collectJoints(model: Model): { [string]: Motor6D | AnimationConstraint }
    local map: { [string]: Motor6D | AnimationConstraint } = {}
    for _, inst in ipairs(model:GetDescendants()) do
        if inst:IsA("Motor6D") or inst:IsA("AnimationConstraint") then
            map[inst.Name] = inst
        end
    end
    return map
end
```

## Procedural Runtime Timing Rule
- **Always write `joint.Transform` inside `RunService.PreSimulation`** (replaces legacy `Stepped` timing for joint transforms before physics/solver evaluation).
- **Disable unwanted LOD throttling** on hero/boss rigs so distant joints don't freeze mid-attack: `animator.PreferLodEnabled = false` and guard reads against `animator.EvaluationThrottled`.

## Phase Patterns by Creature Archetype
| Archetype | Pattern / Phase Offsets (`0..1` cycle) | Weight & Balance Rule |
|---|---|---|
| **Quadruped Trot** | Diagonal pairs: FL+RR = `0.0`, FR+RL = `0.5` | Spine bobs `2x` freq; low head extension |
| **Quadruped Gallop** | Rotary: RL `0.0`, RR `0.15`, FL `0.5`, FR `0.65` | Spine pitches deeply (compress on gather) |
| **Spider / Multi-leg** | Alternating tripods/groups (`0.0` vs `0.5`) | Keep >=50% feet planted each frame |
| **Winged / Dragon** | Downstroke: straight/broad, fast (`40%`); Upstroke: folded elbow/wrist, slower (`60%`) | Body rises on downstroke lag (~0.15 phase) |
| **Tail / Chain / Cape** | FK wave lag root -> tip: `phase - i * 0.45` | Scale amplitude up `1.0 -> 1.8` toward tip |
| **Towering Boss** | Heavy slow cadence (`0.55-0.85 Hz`), 250-400ms settle | Hip dip on every step + camera micro-shake |
| **FPS Viewmodel** | Sway lags camera delta; ADS blends alpha `0->1` | Isolate on `CurrentCamera` with `Action4` lock |

## FK Wave Lag Helper (Tails, Spines, Wings)
```lua
local function startFKWave(model: Model, chainNames: { string }, freq: number, ampDeg: number): RBXScriptConnection
    local joints = collectJoints(model)
    local animator = model:FindFirstChildWhichIsA("Animator", true)
    if animator then
        animator.PreferLodEnabled = false
    end
    local t = 0
    return RunService.PreSimulation:Connect(function(dt: number)
        if animator and animator.EvaluationThrottled then return end
        t += dt * freq * math.pi * 2
        for i, name in ipairs(chainNames) do
            local j = joints[name]
            if j then
                local phase = t - (i - 1) * 0.55
                local amp = math.rad(ampDeg) * (0.7 + i * 0.25)
                j.Transform = CFrame.Angles(0, math.sin(phase) * amp, math.cos(phase) * amp * 0.35)
            end
        end
    end)
end
```
