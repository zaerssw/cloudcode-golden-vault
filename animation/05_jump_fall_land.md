# Jump, Fall & Impact Landing (R15)

3 clips so fall duration adapts to drop height. Angles: **DEGREES** `[rx, ry, rz]`; `py`: studs. Knees `-X`, elbows `+X`, torso forward lean `-X`.

## 1. Jump Launch (`Loop=false`, `0.36s`, `Priority=Action`)
Keep crouch <= 0.08s so jump feels snappy. Easing: `0.00-0.08` `CubicV2`/`Out`, `0.08-0.36` `CubicV2`/`In`.

| `Part1` | `0.00s` Crouch | `0.08s` Launch | `0.22s` Tuck | `0.36s` Apex |
|---|---|---|---|---|
| `LowerTorso` `py` | `-0.42` | `+0.10` | `+0.04` | `0.00` |
| `LowerTorso` | `[-16,0,0]` | `[4,0,0]` | `[-6,0,0]` | `[-8,4,0]` |
| `UpperTorso` | `[-12,0,0]` | `[8,0,0]` | `[-4,0,0]` | `[-6,-4,0]` |
| `Head` | `[22,0,0]` | `[-6,0,0]` | `[8,0,0]` | `[10,0,0]` |
| `LeftUpperLeg` | `[48,0,-4]` | `[-12,0,-3]` | `[52,0,-5]` | `[32,0,-5]` |
| `LeftLowerLeg` | `[-86,0,0]` | `[-8,0,0]` | `[-78,0,0]` | `[-46,0,0]` |
| `RightUpperLeg` | `[48,0,4]` | `[-12,0,3]` | `[26,0,5]` | `[16,0,5]` |
| `RightLowerLeg` | `[-86,0,0]` | `[-8,0,0]` | `[-44,0,0]` | `[-28,0,0]` |
| `L/RFoot` | `[24,0,0]` | `[-32,0,0]` | `[-18,0,0]` | `[-16,0,0]` |
| `LeftUpperArm` | `[-38,0,-10]` | `[115,0,-16]` | `[92,0,-24]` | `[68,0,-30]` |
| `RightUpperArm` | `[-38,0,10]` | `[115,0,16]` | `[92,0,24]` | `[68,0,30]` |
| `L/RLowerArm` | `[28,0,0]` | `[18,0,0]` | `[28,0,0]` | `[34,0,0]` |

## 2. Fall Loop (`Loop=true`, `0.50s`, `Priority=Movement`)
- `LowerTorso`: `[-10, 4, 3]` <-> `[-10, -4, -3]`, `py=0`
- `UpperTorso`: `[-8, -6, -3]` <-> `[-8, 6, 3]`, `Head`: `[-18, 0, 0]`
- `Left/RightUpperArm`: `[48,0,-48]` / `[42,0,48]` (drift 8 deg X)
- `Left/RightLowerArm`: `[28,0,0]` (drift 10 deg X)
- `Left/RightUpperLeg`: `[18,0,-6]` / `[8,0,6]`; `LowerLeg`: `[-34,0,0]` / `[-22,0,0]`
- `Left/RightFoot`: `[-26,0,0]` (toes pointed down)

## 3. Impact Landing (`Loop=false`, `0.32s`, `Priority=Action`)
Scale weight by `vy = math.abs(hrp.AssemblyLinearVelocity.Y)`: `<35` studs/s -> `0.5` weight; `>=55` -> full squash + dust + cam shake.

| `Part1` | `0.00s` Hit | `0.07s` Squash | `0.18s` Rebound | `0.32s` Idle |
|---|---|---|---|---|
| `LowerTorso` `py` | `-0.12` | `-0.55` | `-0.08` | `0.00` |
| `LowerTorso` | `[-8,0,0]` | `[-24,0,0]` | `[-6,0,0]` | `[0,0,0]` |
| `UpperTorso` | `[-6,0,0]` | `[-18,0,0]` | `[-4,0,0]` | `[0,0,0]` |
| `Head` | `[12,0,0]` | `[32,0,0]` | `[8,0,0]` | `[0,0,0]` |
| `L/RUpperLeg` | `[24,0,-5/5]` | `[64,0,-10/10]` | `[14,0,-4/4]` | `[0,0,0]` |
| `L/RLowerLeg` | `[-36,0,0]` | `[-104,0,0]` | `[-22,0,0]` | `[0,0,0]` |
| `L/RUpperArm` | `[28,0,-28/28]` | `[-22,0,-38/38]` | `[12,0,-16/16]` | `[0,0,0]` |
| `L/RLowerArm` | `[22,0,0]` | `[42,0,0]` | `[16,0,0]` | `[0,0,0]` |

*Hook `Humanoid.StateChanged`: `Freefall` plays Fall (`0.15s` fade); `Landed` stops Fall & plays Land.*
