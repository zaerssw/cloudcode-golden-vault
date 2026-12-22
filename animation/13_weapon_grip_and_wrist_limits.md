# Weapon Grip Geometry & Wrist Limits (R15)

Fixes floating/backwards swords, snapped wrists, and blades clipping through the head or torso during melee clips. Adapted from LihFolk V2 (CC BY 4.0).

## 1. Exact R15 Grip Math
- R15 `RightGripAttachment` (block rig, scale `1`): Position `(0, -0.162, 0)`, Orientation `(-90, 0, 0)`.
- Roblox weld formula:
  `Handle.CFrame = RightHand.CFrame * RightGripAttachment.CFrame * Tool.Grip:Inverse()`
- **Weapon modelling convention:** Blade extends along **`Handle +Y`**, true cutting edge faces **`Handle -Z`** (same side as middle knuckles), crossguard quillons align along the blade plane (edges).
- **Recommended `Tool.Grip`:**
  ```lua
  tool.Grip = CFrame.Angles(math.rad(30), 0, 0) -- 60 deg forward tilt from forearm (natural fist)
  ```
  - Default identity `Tool.Grip` puts the blade stiffly at `90°` to the forearm.
  - Real fist grip leans `~65° ± 7°` off the forearm axis; `30°` tilt yields `60°` (natural combat feel).
  - Some UGC rigs ship rotated grip attachments `(90, 178.6, 0)` that hold weapons backwards — normalize attachment orientation on load if needed.

## 2. Anatomical Wrist Limits (Degrees)
| Axis | Safe Range | What It Does to the Blade |
|---|---|---|
| Flexion / Extension | `65°` / `60°` | Rolls the edge angle |
| Radial / Ulnar deviation | `20°` / `38°` | Tilts blade between `~22°–80°` off forearm |
| Pronation / Supination | `80°` / `85°` | Swings blade plane around forearm |

## 3. Blade Direction Rules per Combat Key
**Core rule:** Blade must sit **`25°–75°` off the shoulder-to-hand line on the thumb side**. Never ask a hammer-gripped blade to continue straight along the forearm line.

| Key Pose | Hand Placement (Torso Space) | Blade Direction |
|---|---|---|
| Guard | In front of hip, `~45°` elbow bend | Forward, `~35°` up, slightly inward |
| Overhead wind-up | Side/ear height, **`>= 1.2` studs** from shoulder | Up and back (closer folds R15 boxes into chest) |
| Diagonal contact | Extended forward-left (torso rotated) | At target, slightly right/above arm line |
| Follow-through | Low forward-left, **`>= 1.4` studs** out | Forward-low (never collinear with forearm) |

## 4. Common Failure Checks
- **Torso aims the cut, arm keeps shape:** Twist `UpperTorso`/`LowerTorso` (`~50°–60°` backhand wind-up) instead of forcing the arm across the chest.
- **Avoid head/shoulder clipping:** Keep `Head` yaw within `~±40°` relative to chest.
- **Edge leads travel:** True edge (`-Z`) points along swing velocity during contact frames; hold poses keep arrival edge.
- **Check in-betweens:** Sample `1/3`, `1/2`, `2/3` between wind-up and follow-through; insert a clearing breakdown key if blade/hand passes through torso or head.
- **Max acceptable blade error:** `< 5°` vs authored direction; body/blade overlap `< 0.05` studs.
