# Cleanup, Janitor/Trove & Performance

Memory leaks from undisconnected `RBXScriptConnection`s and orphaned VFX parts are the #1 cause of late-session lag in Roblox games.

## Lightweight Trove / Janitor Pattern
Track every `Instance`, `RBXScriptConnection`, `Tween`, and cleanup callback in one scoped collector, then wipe everything on `Destroy`, respawn, or round end:

```lua
--!strict
local Trove = {}
Trove.__index = Trove

function Trove.new()
	return setmetatable({ _items = {} :: { any } }, Trove)
end

function Trove:Add<T>(item: T): T
	table.insert(self._items, item)
	return item
end

function Trove:Clean()
	for i = #self._items, 1, -1 do
		local item = self._items[i]
		self._items[i] = nil
		local t = typeof(item)
		if t == "RBXScriptConnection" then
			item:Disconnect()
		elseif t == "Instance" then
			if item:IsA("TweenBase") then item:Cancel() end
			item:Destroy()
		elseif t == "function" then
			item()
		elseif t == "table" and type(item.Destroy) == "function" then
			item:Destroy()
		end
	end
end

return Trove
```
Call `trove:Clean()` inside `character.AncestryChanged`, `tool.Unequipped`, or when tearing down a UI screen.

## Timed Disposal (`Debris:AddItem`)
For fire-and-forget projectiles, hit sparks, or temporary sound parts, never leave manual `task.wait` threads alive if the part might already be gone:
- Call `HelperKit.cleanup(inst, delaySec)` (wraps `Debris:AddItem(inst, delaySec)`).
- `Debris:AddItem` safely ignores already-destroyed instances and does not throw errors.
- Cancel or destroy active `Tween`s before destroying/re-tweening the same property on the same part.

## Modern `task` Library (Never Legacy Globals)
| Legacy (Deprecated / Avoid) | Modern `task` Library |
|---|---|
| `wait(n)` | `task.wait(n)` |
| `spawn(fn)` | `task.spawn(fn, ...)` (immediate, preserves traceback) |
| `delay(n, fn)` | `task.delay(n, fn, ...)` (cancellable via `task.cancel(thread)`) |
| unthrottled `while true do` | `RunService.Heartbeat` or `task.wait(interval)` |

## `RunService` Loop Rules
- **`RenderStepped`** *(Client ONLY)*: Camera overrides and screen-locked visual polish right before frame render. Keep under **< 0.5 ms**! Never call from Server.
- **`Heartbeat`**: Gameplay simulation, cooldown ticks, AI/physics follow-ups, server animations. Always multiply movement/rates by `dt` (delta time) for frame-rate independence.
- **`Stepped`**: Rarely needed—only forces/velocities right before physics solver runs.
- **Idle cost rule**: Disconnect `Heartbeat` when sleeping/stopped; event signals beat polling loops.
- **2026 Perf**: Enable `Workspace.PlayerCharacterDestroyBehavior`; use `--!native`/`@native` only for hot math loops (never one-shot scripts); never call `require()` inside Parallel Luau `desynchronize()` phases.
