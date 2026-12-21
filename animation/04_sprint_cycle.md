# Athletic Sprint Cycle (`Loop = true`, `0.56s`)

Aggressive forward drive, crisp flight phase (both feet airborne briefly), high knee lift, compact 90° elbow pump. All angles in **DEGREES** (`[rx, ry, rz]`), pelvis `py` in **studs**.

## Core Sprint Rules
- **Forward lean**: `LowerTorso` `-16°` to `-20°` X + `UpperTorso` `-8°` to `-12°` X (`Head` compensates **`+22°` to `+26°` X** to stay level on horizon).
- **Double-frequency bob**: 2 dips + 2 airborne peaks per full stride (`0.56s` = 280ms per step; ~17–24 studs/s run speed).
- **High arm pump**: Arms stay bent (`LowerArm` **`+70°` to `+95°` X**); elbows drive straight forward/back, minimal Z swing.
- **No foot drag**: Rear knee folds tight (`-85°` to `-105°` X) on recovery passing frame.
- **Easing**: `Enum.PoseEasingStyle.CubicV2` + `InOut` between contact/flight; scale `AnimationTrack:AdjustSpeed(walkSpeed / 22)`.

## Right-Step Keyframe Table (`0.00–0.28s`; mirror L↔R for `0.28–0.56s`)
| `Part1` Pose | `0.00s` R Strike | `0.07s` R Squash | `0.14s` R Push | `0.21s` Flight |
|---|---|---|---|---|
| `LowerTorso` (`py`) | `-0.14` | `-0.28` | `-0.02` | `+0.16` |
| `LowerTorso` rot | `[-18, 10, -4]` | `[-20, 6, -5]` | `[-16, -8, 2]` | `[-18, -12, 3]` |
| `UpperTorso` | `[-10, -14, 3]` | `[-12, -10, 4]` | `[-8, 10, -2]` | `[-10, 14, -3]` |
| `Head` | `[24, 4, 0]` | `[26, 4, 0]` | `[22, -2, 0]` | `[24, -2, 0]` |
| `RightUpperLeg` | `[48, 0, 0]` | `[28, 0, 0]` | `[-38, 0, 0]` | `[-46, 0, 0]` |
| `RightLowerLeg` | `[-22, 0, 0]` | `[-46, 0, 0]` | `[-18, 0, 0]` | `[-68, 0, 0]` |
| `RightFoot` | `[10, 0, 0]` | `[2, 0, 0]` | `[-28, 0, 0]` | `[-22, 0, 0]` |
| `LeftUpperLeg` | `[-40, 0, 0]` | `[10, 0, 0]` | `[54, 0, 0]` | `[62, 0, 0]` |
| `LeftLowerLeg` | `[-54, 0, 0]` | `[-98, 0, 0]` | `[-76, 0, 0]` | `[-36, 0, 0]` |
| `LeftFoot` | `[-24, 0, 0]` | `[-12, 0, 0]` | `[6, 0, 0]` | `[12, 0, 0]` |
| `LeftUpperArm` | `[52, 0, -6]` | `[30, 0, -8]` | `[-28, 0, -6]` | `[-46, 0, -5]` |
| `LeftLowerArm` | `[88, 0, 0]` | `[84, 0, 0]` | `[74, 0, 0]` | `[68, 0, 0]` |
| `RightUpperArm` | `[-42, 0, 6]` | `[-20, 0, 7]` | `[34, 0, 6]` | `[56, 0, 5]` |
| `RightLowerArm` | `[70, 0, 0]` | `[76, 0, 0]` | `[86, 0, 0]` | `[92, 0, 0]` |

## Compact Degree JSON Schema (Sprint Flight Key)
```json
{
  "name": "R15_Sprint",
  "units": "degrees",
  "loop": true,
  "length": 0.56,
  "priority": "Movement",
  "keyframes": [
    {
      "t": 0.21,
      "style": "CubicV2",
      "dir": "InOut",
      "rootY": 0.16,
      "poses": {
        "LowerTorso": [-18, -12, 3],
        "UpperTorso": [-10, 14, -3],
        "Head": [24, -2, 0],
        "RightUpperLeg": [-46, 0, 0],
        "RightLowerLeg": [-68, 0, 0],
        "LeftUpperLeg": [62, 0, 0],
        "LeftLowerLeg": [-36, 0, 0],
        "LeftUpperArm": [-46, 0, -5],
        "LeftLowerArm": [68, 0, 0],
        "RightUpperArm": [56, 0, 5],
        "RightLowerArm": [92, 0, 0]
      }
    }
  ]
}
```
*Signs verified: knees `-68°`/`-36°` (bend back), elbows `+68°`/`+92°` (bend forward), torso `-18°`/`-10°` (lean forward).*
