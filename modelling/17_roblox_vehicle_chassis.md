# Roblox Vehicle Chassis & Proportions

## Proportions (Studs — Never Tall Blobs)
- Build cars **wide, low, and grounded** (`width ~7–8`, `length ~14–16`, `height ~4.5–5.5` studs).
- Anchor bottom of tires flush on `Y=0` (tire radius `R=1.35`, wheel center `Y=R`).
- Keep **every body part touching its parent with zero air gaps**:
  - `Chassis` (center `Y=R+0.2`, size `7×1.4×14`, bottom clears ground cleanly)
  - `Hood` / `Trunk` sit flush on chassis top (`topY = chassisCenterY + chassisSizeY/2`)
  - `Cabin` / `Roof` / `Windshield` / `RearWindow` rest directly on top of chassis (`bottomY == chassisTopY`, **never floating!**)
  - **All 4 wheels** (`Wheel_FL`, `Wheel_FR`, `Wheel_RL`, `Wheel_RR`) symmetrically at `±X` (`width/2 + 0.2`) and `±Z` (`length*0.32`).
  - Both mirrors, headlights (front), and taillights (rear) symmetrically paired in `±X`.

## Roblox Cylinder Wheel Orientation
- `Enum.PartType.Cylinder` axis runs along **local X**.
- To roll cleanly on the ground, keep wheel `Size = Vector3.new(width, diameter, diameter)` (e.g. `(1.0, 2.7, 2.7)`) so the flat circular faces point left/right (`±X`)! Add smaller inner metallic rim cylinders (`width+0.08, diameter*0.6, diameter*0.6`) so wheels read clearly.

## Physics Chassis & Constraints
- Treat the assembly as a **rigid simulation body** (keep collision/rig helpers separate from visual trim; `CanCollide=false` on tiny trim).
- **Suspension:** connect each wheel to the chassis via `SpringConstraint` (`FreeLength=2.2`, `Stiffness=4500`, `Damping=450`) + `PrismaticConstraint` vertical travel limit.
- **Drive & Steering:** `HingeConstraint` (`ActuatorType=Motor`) on rear/all wheels for torque (`MotorMaxTorque`); `HingeConstraint` (`ActuatorType=Servo`) on front knuckles for steering (`TargetAngle`).
- **Anti-Flip Center of Mass:** low heavy `ChassisWeight` part (`CustomPhysicalProperties` `Density=3.0`) beneath the floor prevents flipping in tight turns.
- **Network Ownership:** `primaryPart:SetNetworkOwner(driverPlayer)` when seated for responsive steering; reset to `nil` on exit.

## Materials & QA Gate
- Use distinct, non-white materials: glossy metallic body paint (`Reflectance=0.15`), dark matte rubber tires (`RGB 28,28,32`, `SmoothPlastic`/`Rubber`), metallic rims, dark tinted glass (`Transparency=0.35–0.45`), subtle glowing headlights/taillights (`Neon`).
- Test under multiple players, slopes, collisions, vehicle reset, and driver exit before marking done.
