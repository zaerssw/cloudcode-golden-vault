# Animation Principles & Roblox Easing Curves

Core motion rules for weighty R15 `KeyframeSequence` / `CurveAnimation` clips. Timings: seconds (ms). Angles in companion cards: **DEGREES**.

## 6 Core Principles
1. **Anticipation** (80-220ms): Brief counter-motion before action (crouch before jump, coil torso before slash).
2. **Arcs**: Swing hands/weapons on curved paths (combine X+Y+Z); straight-line moves look robotic.
3. **Weight Shift**: Move `LowerTorso` position (studs) over the planted foot before lifting the other leg; drop pelvis Y on contact.
4. **Follow-Through & Overlap**: Delay distal joints (`LowerArm`, `Hand`, `Head`) 1-3 frames (30-80ms) behind torso.
5. **Overshoot & Settle**: Push 5-12% past target on fast snaps, then settle over 80-150ms.
6. **Hold & Spacing**: Hold anticipation/impact peaks 30-60ms; cluster keys at slow ends, wide apart on snaps.

## `Enum.PoseEasingStyle`
| Style | Val | Best Use |
|---|---:|---|
| `Linear` | 0 | Steady mechanical loops; avoid on body limbs |
| `Constant` | 1 | Instant snap/smear hold (no blend) |
| `Elastic` | 2 | Spring overshoot, bouncy stylized rigs |
| `Bounce` | 4 | Heavy slam rebound, playful pop |
| `CubicV2` | 5 | **Default** for organic R15 body motion |

> **NEVER use `Enum.PoseEasingStyle.Cubic` (3)** - deprecated legacy alias with a direction-reversal bug. Use `CubicV2`.

## `Enum.PoseEasingDirection` Quirk (CRITICAL)
Reversed vs `TweenService` `Enum.EasingDirection` for legacy compatibility:
- `In` (0): Starts slow, accelerates into target (windups).
- `Out` (1): Starts fast, slows into target (snaps/settles).
- `InOut` (2): Smooth S-curve (idle/locomotion).

## Timing Targets (60 FPS)
| Beat | Duration | Notes |
|---|---|---|
| Snap / smear | 0.05-0.10s (50-100ms) | 3-6 frames; slash arc, dash |
| Anticipation | 0.10-0.22s (100-220ms) | Longer for heavier attacks |
| Follow-through | 0.10-0.18s (100-180ms) | Decelerate into overshoot |
| Recovery | 0.14-0.30s (140-300ms) | Blend back to guard/idle |
| Hit-stop | 0.03-0.07s (30-70ms) | Brief `AdjustSpeed(0.05)` |

## `AnimationPriority` & Events
`Action4 > Action3 > Action2 > Action > Movement > Idle > Core`.
- Locomotion: `Idle` / `Movement` (`Loop = true`).
- Attacks / dashes / parries: `Action`-`Action3` (`Loop = false`).
- Stagger / cinematic lock: `Action4`.
- **Events**: `KeyframeReached` is deprecated — use `track:GetMarkerReachedSignal(name)`.

## Pose Helper (Luau, Degrees)
```lua
local function makePose(name: string, rx: number, ry: number, rz: number,
    offset: Vector3?, style: Enum.PoseEasingStyle?, dir: Enum.PoseEasingDirection?): Pose
    local p = Instance.new("Pose")
    p.Name = name
    local t = if offset then CFrame.new(offset) else CFrame.identity
    p.CFrame = t * CFrame.Angles(math.rad(rx), math.rad(ry), math.rad(rz))
    p.EasingStyle = style or Enum.PoseEasingStyle.CubicV2
    p.EasingDirection = dir or Enum.PoseEasingDirection.InOut
    return p
end
```
