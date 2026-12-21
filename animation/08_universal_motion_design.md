# Universal Motion Design (Any Action or Genre)

Author readable, weighty animation for any rig or game genre—melee, shooters, sports, emotes, or creatures—before touching joint numbers.

## Blocking Pose-to-Pose Workflow
1. **Golden Poses First**: Set Contact, Anticipation, Peak/Strike, Overshoot, Recovery keys using `Enum.PoseEasingStyle.Constant` so timing reads cleanly with zero floaty interpolation.
2. **Breakdowns**: Add mid-frames that define the arc (curved wrist path, hip twist, spine counter-tilt).
3. **Spline Pass**: Switch smooth spans to `Enum.PoseEasingStyle.CubicV2` (keep `Constant` only on intentional 1-2 frame impact holds or smears).
4. **Polish**: Offset distal joints (head, forearm, hand, weapon, tail) by 1-3 frames (30-80ms) for overlapping drag.

## 3-Act Action Timing Ratios
Scale total clip duration `T` (e.g. `0.45s` light jab, `0.95s` heavy slam):
| Phase | Ratio of `T` | Feel & Purpose |
|---|---|---|
| **Anticipation** | `20-30%` | Counter-move coils energy (pull back, crouch, inhale) |
| **Strike / Active** | `10-15%` | Fast snap along arc; hitbox/VFX marker fires here |
| **Overshoot / Settle** | `15-25%` | Push 5-12% past peak, brake into recoil hold |
| **Recovery** | `35-45%` | Return smoothly to guard/idle; allow early cancel |

## Core Readability Rules
- **Law of Arc**: Drive limbs and weapons along curved 3D arcs (combine X+Y+Z); straight linear translations feel robotic.
- **Center of Mass & Line of Action**: Shift pelvis over the support foot before lifting the free foot. Tilt the spine into a single clear C- or S-curve from head through lead leg.
- **Silhouette Test**: Freeze key poses against a solid black fill—limbs and weapons must separate from the torso contour with clear negative space.
- **Easing Guardrails**: Use `Enum.PoseEasingStyle.CubicV2` and `Constant`. **Never use deprecated `Enum.PoseEasingStyle.Cubic`** (direction-reversal bug). Note `PoseEasingDirection` is legacy-reversed: `In` accelerates into key (windups), `Out` decelerates into hold (snaps/settles).
- **Markers**: Use `track:GetMarkerReachedSignal("Hit")` for VFX/SFX/damage sync—**never deprecated `KeyframeReached`**.

## `AnimationPriority` Order & Wiring
Highest wins: `Action4 > Action3 > Action2 > Action > Movement > Idle > Core`.
- `Core`/`Idle`: breathing, rest stance (loop).
- `Movement`: walk/run/swim/fly (loop).
- `Action`–`Action2`: reloads, light combos, interact.
- `Action3`: heavy specials, dash, parry.
- `Action4`: hit-stun, knockback, cutscene lock.

```lua
local function bindActionMarkers(track: AnimationTrack, onHit: () -> (), onVfx: () -> ())
    track.Priority = Enum.AnimationPriority.Action2
    track.Looped = false
    local c1 = track:GetMarkerReachedSignal("Hit"):Connect(onHit)
    local c2 = track:GetMarkerReachedSignal("VFX"):Connect(onVfx)
    track.Stopped:Once(function()
        c1:Disconnect()
        c2:Disconnect()
    end)
    track:Play(0.08, 1, 1)
end
```
