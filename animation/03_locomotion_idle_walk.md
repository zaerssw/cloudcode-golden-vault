# Locomotion: Idle & Grounded Walk (R15)

Angles: **DEGREES** `[rx, ry, rz]`; `py`: pelvis studs. Knees `-X`, elbows `+X`, torso forward lean `-X`.

## 1. Breathing Idle (`Loop=true`, `2.40s`, `Priority=Idle`)
Subtle chest rise, soft knee unlock, head counter-balance. Delay `Head`/`UpperArm` peak +0.10s for overlap.

| `Part1` | `0.00s` Exhale | `1.10s` Inhale | `2.40s` Return |
|---|---|---|---|
| `LowerTorso` (`py`) | `[0,0,0]` (`-0.04`) | `[0,0,0]` (`-0.02`) | `[0,0,0]` (`-0.04`) |
| `UpperTorso` | `[-2,0,0]` | `[2,0,0]` | `[-2,0,0]` |
| `Head` | `[2,0,0]` | `[-1.5,0,0]` | `[2,0,0]` |
| `LeftUpperArm` | `[2,0,-6]` | `[5,0,-9]` | `[2,0,-6]` |
| `RightUpperArm` | `[2,0,6]` | `[5,0,9]` | `[2,0,6]` |
| `L/RLowerArm` | `[12,0,0]` | `[15,0,0]` | `[12,0,0]` |
| `L/RUpperLeg` | `[4,0,-2]`/`[4,0,2]` | `[3,0,-2]`/`[3,0,2]` | `[4,0,-2]`/`[4,0,2]` |
| `L/RLowerLeg` | `[-6,0,0]` | `[-4,0,0]` | `[-6,0,0]` |

## 2. Walk Cycle (`Loop=true`, `0.80s`, `Priority=Movement`)
Half-cycle keys; mirror Left/Right at `0.40s`-`0.70s`. `UpperTorso` counter-twists Y against `LowerTorso`.

| `Part1` | `0.00s` Contact | `0.10s` Down | `0.20s` Passing | `0.30s` Push |
|---|---|---|---|---|
| `LowerTorso` `py` | `-0.08` | `-0.16` | `+0.06` | `-0.02` |
| `LowerTorso` | `[-4,6,-2]` | `[-5,4,-3]` | `[-3,0,0]` | `[-5,-4,2]` |
| `UpperTorso` | `[-3,-8,2]` | `[-4,-6,3]` | `[-2,0,0]` | `[-4,6,-2]` |
| `Head` | `[6,2,0]` | `[7,2,0]` | `[4,0,0]` | `[6,-2,0]` |
| `RightUpperLeg` | `[28,0,0]` | `[18,0,0]` | `[-6,0,0]` | `[-26,0,0]` |
| `RightLowerLeg` | `[-6,0,0]` | `[-24,0,0]` | `[-12,0,0]` | `[-18,0,0]` |
| `RightFoot` | `[12,0,0]` | `[4,0,0]` | `[0,0,0]` | `[-20,0,0]` |
| `LeftUpperLeg` | `[-26,0,0]` | `[-18,0,0]` | `[18,0,0]` | `[26,0,0]` |
| `LeftLowerLeg` | `[-18,0,0]` | `[-38,0,0]` | `[-46,0,0]` | `[-14,0,0]` |
| `LeftFoot` | `[-18,0,0]` | `[-10,0,0]` | `[6,0,0]` | `[10,0,0]` |
| `LeftUpperArm` | `[24,0,-4]` | `[16,0,-4]` | `[0,0,-5]` | `[-20,0,-4]` |
| `LeftLowerArm` | `[26,0,0]` | `[22,0,0]` | `[16,0,0]` | `[14,0,0]` |
| `RightUpperArm` | `[-22,0,4]` | `[-16,0,4]` | `[0,0,5]` | `[24,0,4]` |
| `RightLowerArm` | `[14,0,0]` | `[16,0,0]` | `[22,0,0]` | `[28,0,0]` |

## Luau Degree-to-Pose Helper
```lua
local function applyPoseTable(kf: Keyframe, data: {[string]: {number}},
    py: number?, style: Enum.PoseEasingStyle?, dir: Enum.PoseEasingDirection?)
    local s = style or Enum.PoseEasingStyle.CubicV2
    local d = dir or Enum.PoseEasingDirection.InOut
    for name, deg in data do
        local p = Instance.new("Pose")
        p.Name = name
        local off = if name == "LowerTorso" and py then CFrame.new(0, py, 0) else CFrame.identity
        p.CFrame = off * CFrame.Angles(math.rad(deg[1]), math.rad(deg[2]), math.rad(deg[3]))
        p.EasingStyle = s
        p.EasingDirection = d
        p.Parent = kf
    end
end
```
*(Nest child `Pose`s under their R15 parent `Pose` in final `KeyframeSequence` assets.)*
