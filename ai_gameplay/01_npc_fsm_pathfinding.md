# Server-Side NPC FSM & Pathfinding

Run all NPC decisions on the server with a clear finite-state machine, throttled pathfinding, and distance-scaled ticks.

## Finite-State Machine (FSM)
| State | Enters When | Action | Exits To |
|---|---|---|---|
| `Idle` | Spawn / leash return | Pause briefly, scan nearest target | `Patrol`, `Chase` |
| `Patrol` | Patrol timer elapsed | Walk to next waypoint | `Idle`, `Chase` |
| `Chase` | Target within `aggroRadius` | Path/move toward target | `Attack`, `Idle` (leash) |
| `Attack` | Dist <= `attackRange` & CD ready | Face target, run windup/hit | `Chase`, `Stagger` |
| `Stagger` | Heavy hit / parry | Halt movement for `staggerSec` | `Chase`, `Dead` |
| `Dead` | HP <= 0 | Disable collision, play death, despawn | *(terminal)* |

- **Aggro/leash hysteresis**: enter `Chase` at `aggroRadius` (e.g. `28` studs), drop back to `Idle` only past `leashRadius` (e.g. `55` studs from spawn **or** `40` studs from target) to stop edge flickering.

## Pathfinding Throttling & Blocked Handling
- Never call `Path:ComputeAsync` every frame. Gate recomputes with `PATH_COOLDOWN = 0.45–0.75s` and skip pathing when target moved `< 4` studs or direct line-of-sight is clear.
- Always wrap `ComputeAsync` in `pcall`; reuse a single `Path` per NPC.
- Connect `path.Blocked:Connect(function(idx) if idx >= curIdx then needsRecompute = true end end)` to recover from dynamic obstacles.
- Guard `Humanoid:MoveTo(pos)` with a **timeout** (`~2.0s` or `MoveToFinished` with fallback timer) so stuck NPCs don't freeze forever.

```lua
--!strict
local PathfindingService = game:GetService("PathfindingService")

type NpcState = "Idle" | "Patrol" | "Chase" | "Attack" | "Stagger" | "Dead"

local function computePathSafe(
	path: Path,
	fromPos: Vector3,
	toPos: Vector3
): { PathWaypoint }?
	local ok = pcall(function()
		path:ComputeAsync(fromPos, toPos)
	end)
	if not ok or path.Status ~= Enum.PathStatus.Success then
		return nil
	end
	return path:GetWaypoints()
end

local function nextTickInterval(minPlayerDist: number): number
	if minPlayerDist <= 45 then
		return 0.08 -- close combat (~12 Hz)
	elseif minPlayerDist <= 110 then
		return 0.25 -- mid range (4 Hz)
	end
	return 0.75 -- distant / idle (<2 Hz)
end

local function shouldKeepChase(
	npcPos: Vector3,
	spawnPos: Vector3,
	targetPos: Vector3,
	aggroRadius: number,
	leashRadius: number,
	chasing: boolean
): boolean
	local targetDist = (targetPos - npcPos).Magnitude
	local homeDist = (npcPos - spawnPos).Magnitude
	if chasing then
		return homeDist <= leashRadius and targetDist <= leashRadius * 0.75
	end
	return targetDist <= aggroRadius
end
```

## Scaling Large NPC Counts
- Drive all NPCs from **one** central `Heartbeat` scheduler (not 100 separate loops calling `task.wait`).
- Scale tick rate by distance to nearest player (`nextTickInterval` above).
- For direct melee line-of-sight, skip `PathfindingService` completely and call `MoveTo(targetPos)` directly.
- Call `root:SetNetworkOwner(nil)` on spawned NPC `PrimaryPart`s so server authority stays deterministic and clients never warp NPCs.
- Clean up `path.Blocked` connections and AI table entries on `Dead` / `Destroying`.
