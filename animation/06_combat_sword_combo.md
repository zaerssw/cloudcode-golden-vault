# 3-Hit Combat Sword Combo (R15)

Alternating arcs so follow-through feeds next windup. Angles: **DEGREES** `[rx, ry, rz]`, `Priority=Action2`, `Loop=false`. Knees `-X`, elbows `+X`, forward lean `-X`.

## Rhythm Table (~1.45s Chained)
| Hit | Arc | Windup | Snap | Hold | Recover |
|---|---|---:|---:|---:|---:|
| 1 Right Diag | High-R to Low-L | `0.00-0.12` | `0.12-0.18` | `0.18-0.28` | `0.28-0.46` |
| 2 Backhand | Low-L to High-R | `0.00-0.10` | `0.10-0.16` | `0.16-0.26` | `0.26-0.44` |
| 3 Finisher | Overhead Split | `0.00-0.18` | `0.18-0.24` | `0.24-0.38` | `0.38-0.62` |

Easing: Wind `CubicV2`/`In`; Snap `Constant`/`CubicV2`/`Out`; Recov `CubicV2`/`Out`. Hitstop: `AdjustSpeed(0)` `45ms` (1-2), `75ms` (3).

## Hit 1: High-R to Low-L
| `Part1` | `0.12s` Wind | `0.18s` Hit | `0.28s` Follow |
|---|---|---|---|
| `LowerTorso` (`py`) | `[0,-28,0]` (`-.18`) | `[-8,30,0]` (`-.28`) | `[-6,40,-4]` (`-.24`) |
| `UpperTorso` | `[6,-34,6]` | `[-12,38,-8]` | `[-10,46,-10]` |
| `RightUpperArm` | `[135,-30,38]` | `[32,48,-32]` | `[-28,52,-40]` |
| `RightLowerArm` | `[48,0,0]` | `[12,0,0]` | `[26,0,0]` |
| `LeftUpperArm` | `[42,22,-16]` | `[-26,-12,-24]` | `[-34,-18,-28]` |
| `R/LLowerLeg` | `[-28,0,0]`/`[-22,0,0]` | `[-44,0,0]`/`[-24,0,0]` | `[-38,0,0]`/`[-26,0,0]` |

## Hit 2: Low-L to High-R
| `Part1` | `0.10s` Wind | `0.16s` Hit | `0.26s` Follow |
|---|---|---|---|
| `LowerTorso` (`py`) | `[-6,36,0]` (`-.22`) | `[-4,-28,0]` (`-.26`) | `[2,-38,4]` (`-.20`) |
| `UpperTorso` | `[-10,38,-6]` | `[4,-36,6]` | `[8,-44,8]` |
| `RightUpperArm` | `[18,58,-46]` | `[98,-32,34]` | `[128,-42,42]` |
| `RightLowerArm` | `[36,0,0]` | `[10,0,0]` | `[22,0,0]` |
| `LeftUpperArm` | `[-18,12,-18]` | `[38,-16,-26]` | `[44,-22,-30]` |

## Hit 3: Overhead Split Finisher
| `Part1` | `0.18s` Wind | `0.24s` Hit | `0.38s` Follow |
|---|---|---|---|
| `LowerTorso` (`py`) | `[12,-12,0]` (`-.10`) | `[-22,8,0]` (`-.46`) | `[-18,10,0]` (`-.42`) |
| `UpperTorso` | `[18,-10,0]` | `[-26,12,0]` | `[-22,12,0]` |
| `RightUpperArm` | `[168,-10,14]` | `[26,16,-8]` | `[-12,18,-12]` |
| `RightLowerArm` | `[28,0,0]` | `[8,0,0]` | `[18,0,0]` |
| `LeftUpperArm` | `[158,12,-14]` | `[22,-14,6]` | `[-16,-16,10]` |
| `LeftLowerArm` | `[32,0,0]` | `[12,0,0]` | `[24,0,0]` |
| `R/LUpperLeg` | `[14,0,6]`/`[-18,0,-6]` | `[54,0,6]`/`[-38,0,-6]` | `[48,0,6]`/`[-34,0,-6]` |
| `R/LLowerLeg` | `[-18,0,0]`/`[-16,0,0]` | `[-66,0,0]`/`[-48,0,0]` | `[-60,0,0]`/`[-42,0,0]` |

## `KeyframeMarker` & Hitbox Wiring (Luau)
Markers: `TrailOn`, `HitStart`, `HitEnd`, `TrailOff`, `ComboWindow`. Use `ShapecastHitbox` (`Blockcast`/`Spherecast`), not deprecated `Raycast Hitbox 4.01`.
```lua
track:GetMarkerReachedSignal("HitStart"):Connect(function() hitbox:Start() end)
track:GetMarkerReachedSignal("HitEnd"):Connect(function() hitbox:Stop() end)
track:GetMarkerReachedSignal("ComboWindow"):Connect(function() canChain = true end)
track:GetMarkerReachedSignal("TrailOn"):Connect(function() trail.Enabled = true end)
track:GetMarkerReachedSignal("TrailOff"):Connect(function() trail.Enabled = false end)
```
