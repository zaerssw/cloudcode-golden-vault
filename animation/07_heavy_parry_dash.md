# Heavy Slam, Crisp Parry & Directional Dash (R15)

Angles: **DEGREES** `[rx, ry, rz]`; `py`: studs. Knees `-X`, elbows `+X`, torso forward lean `-X`.

## 1. Heavy Slam Telegraph (`Loop=false`, `0.95s`, `Priority=Action3`)
Readable 0.38s windup -> brutal 0.08s drop -> grounded hold. (`L` uses `-Z`, `R` uses `+Z` arm/leg splay.)

| `Part1` | `0.24s` Rise | `0.38s` Peak | `0.46s` Impact | `0.64s` Hold |
|---|---|---|---|---|
| `LowerTorso` (`py`) | `[8,0,0]` (`-.06`) | `[18,0,0]` (`+.08`) | `[-28,0,0]` (`-.62`) | `[-22,0,0]` (`-.54`) |
| `UpperTorso` | `[12,0,0]` | `[22,0,0]` | `[-28,0,0]` | `[-22,0,0]` |
| `Head` | `[-6,0,0]` | `[-12,0,0]` | `[24,0,0]` | `[18,0,0]` |
| `L/RUpperArm` | `[145,0,-14/14]` | `[172,0,-10/10]` | `[18,0,-12/12]` | `[14,0,-14/14]` |
| `L/RLowerArm` | `[40,0,0]` | `[26,0,0]` | `[14,0,0]` | `[22,0,0]` |
| `L/RUpperLeg` | `[12,0,-6/6]` | `[-10,0,-5/5]` | `[68,0,-12/12]` | `[60,0,-12/12]` |
| `L/RLowerLeg` | `[-20,0,0]` | `[-14,0,0]` | `[-106,0,0]` | `[-96,0,0]` |

Markers: `TelegraphVFX` (`0.10s`), `Impact` (`0.46s`, crater + shake + `0.08s` hit-stop), `RecoverEnd` (`0.95s`).

## 2. Crisp Parry Stance (`Loop=false`, `0.38s`, `Priority=Action3`)
Instant raise (`0.06s` `CubicV2`/`Out`), compact crossed guard, recoil pop on deflect.

| `Part1` | `0.06s` Lock | `0.18s` Deflect | `0.38s` Return |
|---|---|---|---|
| `LowerTorso` (`py`) | `[-6,-24,0]` (`-.24`) | `[4,-36,2]` (`-.20`) | `[0,0,0]` (`0`) |
| `UpperTorso` | `[-6,-18,4]` | `[8,-28,6]` | `[0,0,0]` |
| `Head` | `[10,26,0]` | `[4,34,0]` | `[0,0,0]` |
| `RightUpperArm` | `[76,-34,-18]` | `[106,-42,22]` | `[0,0,0]` |
| `RightLowerArm` | `[72,0,0]` | `[32,0,0]` | `[0,0,0]` |
| `LeftUpperArm` | `[68,28,16]` | `[52,36,-12]` | `[0,0,0]` |
| `LeftLowerArm` | `[66,0,0]` | `[48,0,0]` | `[0,0,0]` |
| `R/LUpperLeg` | `[28,0,6]`/`[-24,0,-6]` | `[18,0,6]`/`[-28,0,-6]` | `[0,0,0]` |
| `R/LLowerLeg` | `[-40,0,0]`/`[-30,0,0]` | `[-26,0,0]`/`[-38,0,0]` | `[0,0,0]` |

## 3. Directional Dash (`Loop=false`, `0.36s`, `Priority=Action2`)
Snappy `0.05s` launch, `0.05-0.20s` glide hold, `0.20-0.36s` slide-brake.

| Variant | `LowerTorso` (`0.05s`) | `UpperTorso` | `Head` | `L / R UpperArm` |
|---|---|---|---|---|
| **Forward** | `[-28,0,0]` (`-.30`) | `[-18,0,0]` | `[36,0,0]` | `[-48,0,-18]` / `[-48,0,18]` |
| **Backstep** | `[22,0,0]` (`-.26`) | `[14,0,0]` | `[-26,0,0]` | `[46,0,-20]` / `[46,0,20]` |
| **Right** | `[-8,-10,-24]` (`-.28`) | `[-6,8,-14]` | `[10,4,24]` | `[24,0,-36]` / `[-28,0,28]` |
| **Left** | `[-8,10,24]` (`-.28`) | `[-6,-8,14]` | `[10,-4,-24]` | `[-28,0,-28]` / `[24,0,36]` |

Forward legs (`0.05s`): `RightUpperLeg [56,0,0]`, `RightLowerLeg [-58,0,0]`, `LeftUpperLeg [-46,0,0]`, `LeftLowerLeg [-32,0,0]`. Pair with `LinearVelocity` (`0.18s`) + afterimage Trail.
