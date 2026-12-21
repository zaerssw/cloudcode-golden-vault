# R15 Joint Hierarchy & Rotation Signs

All angles are **DEGREES** (never raw radians in JSON/tables). Convert inside Luau via `math.rad(deg)`.

## Coordinate Frame (Character Space)
- Origin: `HumanoidRootPart` center (floor `Y = -hip_height`, usually `-3` studs).
- **`+X` Right, `+Y` Up, `+Z` Back** (character faces **`-Z`**). Right-hand rule applies.

## 15 R15 `Motor6D` Hierarchy
In `KeyframeSequence`, **`Pose.Name` = `Part1`**, NOT the `Motor6D` name (`Waist`, `Neck`, etc.).

| # | `Motor6D` | `Part0` | `Part1` (`Pose.Name`) | Main Axis |
|---:|---|---|---|---|
| 1 | `Root` | `HumanoidRootPart` | `LowerTorso` | Pos + Y/X |
| 2 | `Waist` | `LowerTorso` | `UpperTorso` | X/Y/Z |
| 3 | `Neck` | `UpperTorso` | `Head` | X/Y/Z |
| 4 | `LeftShoulder` | `UpperTorso` | `LeftUpperArm` | X swing, Z |
| 5 | `LeftElbow` | `LeftUpperArm` | `LeftLowerArm` | X bend |
| 6 | `LeftWrist` | `LeftLowerArm` | `LeftHand` | X/Y |
| 7 | `RightShoulder` | `UpperTorso` | `RightUpperArm` | X swing, Z |
| 8 | `RightElbow` | `RightUpperArm` | `RightLowerArm` | X bend |
| 9 | `RightWrist` | `RightLowerArm` | `RightHand` | X/Y |
| 10 | `LeftHip` | `LowerTorso` | `LeftUpperLeg` | X swing, Z |
| 11 | `LeftKnee` | `LeftUpperLeg` | `LeftLowerLeg` | X bend |
| 12 | `LeftAnkle` | `LeftLowerLeg` | `LeftFoot` | X pitch |
| 13 | `RightHip` | `LowerTorso` | `RightUpperLeg` | X swing, Z |
| 14 | `RightKnee` | `RightUpperLeg` | `RightLowerLeg` | X bend |
| 15 | `RightAnkle` | `RightLowerLeg` | `RightFoot` | X pitch |

## Verified Sign Table (Degrees)
Torso/head point `+Y` (up); limbs hang `-Y` (down), so `+X` rotates them opposite directions:

| `Part1` Group | `+X` | `-X` | `+Y` | `+Z` |
|---|---|---|---|---|
| `Lower/UpperTorso` | Lean back | Lean forward | Twist L | Tilt L |
| `Head` | Look up | Look down | Turn L | Tilt L |
| `UpperArm` | Swing fwd | Swing back | Turn | Out R* |
| `LowerArm` (elbow) | Bend fwd/up | *Bug* | - | - |
| `UpperLeg` (hip) | Thigh fwd | Thigh back | Turn L | Splay R |
| `LowerLeg` (knee) | *Bug* | Bend back | - | - |
| `Foot` (ankle) | Toes up | Toes down | Turn L | Roll R |

*Abduction: **`RightUpperArm` out = `+Z`**, **`LeftUpperArm` out = `-Z`**.

## Common Bugs to Avoid
- **Knee flip**: Knees MUST bend **`-X`** (never `+X`).
- **Elbow flip**: Elbows MUST bend **`+X`** (never `-X`).
- **Torso lean flip**: Forward lean is **`-X`** (not `+X`).
- **Radians in JSON**: `-0.6` gives a 0.6 deg twitch; always author **DEGREES**.
- **Runtime overlays**: Write `Transform` in `RunService.PreSimulation` (not `C0`/`C1`); watch `animator.EvaluationThrottled` (`PreferLodEnabled = false` disables LOD throttling on hero rigs).
- **AvatarJointUpgrade**: New R15 avatars spawn `AnimationConstraint` — query `FindFirstChildWhichIsA("AnimationConstraint")` with `Motor6D` fallback.
- **Grounding**: Drop `LowerTorso` `Y` (`-0.1` to `-0.6` studs) when knees bend.
