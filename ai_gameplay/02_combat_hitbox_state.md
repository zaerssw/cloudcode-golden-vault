# Server-Authoritative Combat, Hitboxes & State

Keep damage, stamina, i-frames, and hit validation strictly on the server while dispatching crisp hitstop and VFX events to clients.

## Combat State Lock & Input Buffering
- Maintain one per-fighter state record: `state` (`Idle`, `Windup`, `Active`, `Recovery`, `Stun`, `Dodge`, `Parry`, `Dead`), `stateEndsAt`, `iFrameUntil`, `parryUntil`, `cooldowns`, and `bufferedAction` (`{ name, expiresAt }`).
- **Input buffer window** (`0.15–0.22s`): if player presses attack/dodge during late `Recovery`, store it and consume automatically once `os.clock() >= stateEndsAt`.
- **Timing windows** (tune per game feel):
  - Light attack: windup `0.10–0.14s`, active `0.08–0.12s`, recovery `0.18–0.26s`
  - Dodge roll: i-frames `0.22–0.32s` inside `0.40s` dash
  - Parry window: `0.14–0.20s` strict deflect; trigger attacker `Stun` on match

## Spatial Hitbox Queries (Never `.Touched` Melee)
- **Banned**: `BasePart.Touched` for melee (misses fast swings, breaks with lag). Note: `Raycast Hitbox 4.01` is **deprecated**.
- **Use**: `workspace:GetPartBoundsInBox`, `workspace:Blockcast`, `workspace:Spherecast`, or community `ShapecastHitbox`.
- Track `alreadyHit: { [Model]: boolean }` per swing so one swing hits each target **once**.

```lua
--!strict
export type Fighter = {
	model: Model,
	iFrameUntil: number,
	parryUntil: number,
	lastSwingAt: number,
}

local function queryMeleeBox(
	origin: CFrame,
	size: Vector3,
	attacker: Model
): { Model }
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { attacker }

	local parts = workspace:GetPartBoundsInBox(origin, size, params)
	local seen: { [Model]: boolean } = {}
	local targets: { Model } = {}
	for _, part in parts do
		local model = part:FindFirstAncestorOfClass("Model")
		if model and not seen[model] and model:FindFirstChildOfClass("Humanoid") then
			seen[model] = true
			table.insert(targets, model)
		end
	end
	return targets
end

local function applyKnockback(root: BasePart, dir: Vector3, speed: number)
	local flat = Vector3.new(dir.X, 0, dir.Z)
	if flat.Magnitude < 0.001 then
		return
	end
	local clamped = math.clamp(speed, 0, 75) -- cap anti-fling
	local cur = root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(
		flat.Unit.X * clamped,
		math.clamp(cur.Y + 14, -40, 45),
		flat.Unit.Z * clamped
	)
end
```

## Anti-Exploit Checks & VFX Dispatch
- Validate **every** attack intent on the server:
  1. Fighter is alive and not in `Stun`/`Windup`/`Active`.
  2. `os.clock() - lastSwingAt >= weapon.Cooldown * 0.90` (10% jitter tolerance).
  3. Target distance <= `weapon.Range + 4` studs (latency buffer) and optional dot-product cone check.
  4. Re-check `now < defender.parryUntil` (deflect) and `now < defender.iFrameUntil` (miss) before subtracting HP.
- On confirmed hit, fire a lightweight `CombatEvent:FireAllClients("Hit", { targetPos, normal, kind, hitstopSec })` for client-only hitstop (`0.04–0.07s`), camera punch, sparks, and SFX. Never let clients dictate damage numbers.
