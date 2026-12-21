# Luau Architecture & Service Separation

Organize Roblox projects with clear authority boundaries so server state stays secure, client visuals stay snappy, and shared constants never drift.

## Service Directory Layout
| Container | Runs On | Owns |
|---|---|---|
| `ServerScriptService` | Server only | Combat validation, data persistence, spawning, state authority, `RemoteEvent` handlers |
| `ReplicatedStorage` | Server + Client | Shared `ModuleScript`s, configs, types, `HelperKit`, `Remotes` folder, reusable templates |
| `StarterPlayerScripts` | Client only | Camera, HUD/UI, input, VFX playback, sound polish, visual tweens |
| `ServerStorage` | Server only | Private maps, enemy templates, loot tables (never replicated to clients) |

**Trust rule**: Never let clients decide damage, currency, cooldowns, or ownership. Client sends **intent** (e.g., `"Attack"`), server validates state/distance/cooldown and broadcasts **results**.

## ModuleScript Patterns: Table vs Factory
1. **Service / Utility Module (returns table)** — single shared API (stateless helpers or singleton state):
```lua
--!strict
local WeaponConfig = {}

export type Spec = { Damage: number, Cooldown: number, Range: number }

WeaponConfig.Greatsword = { Damage = 35, Cooldown = 0.85, Range = 7.5 } :: Spec

function WeaponConfig.get(name: string): Spec?
	return (WeaponConfig :: any)[name]
end

return WeaponConfig
```
2. **Factory / Class Module (returns constructor function or `{ new = ... }`)** — per-entity instance with private cleanup:
```lua
--!strict
local function createSpinner(part: BasePart, speedRad: number)
	local active = true
	return {
		stop = function()
			active = false
		end,
		isActive = function(): boolean
			return active and part.Parent ~= nil
		end,
		speed = speedRad,
	}
end

return createSpinner
```

## Strict Typing Basics (`--!strict`)
- Put `--!strict` on line 1 of new modules so Studio catches nil dereferences and typos before Play mode.
- Define reusable shapes with `export type`.
- Guard optional lookups: `local blade = model:FindFirstChild("Blade") :: BasePart?` followed by `if not blade then return end`.
- Annotate public function params and return types: `function HelperKit.cleanup(inst: Instance, delaySec: number)`.

## Single-Responsibility Rules & 2026 Stack
- One module = one job (e.g., `LightingPreset`, `LootService`, `InputController`).
- Keep `require()` graphs **acyclic** (DAG): `Config` -> `Helpers` -> `Services` -> `Bootstrap`.
- Boot via thin `Main.server.luau` / `Main.client.luau` calling `Service.init()` then `Service.start()`.
- **Ecosystem**: `Sleitnick/Knit` is **archived/deprecated** (July 2024)—use plain typed `ModuleScript`s; `ProfileStore` (300s auto-save) replaces `ProfileService`; use `Ukendio/jecs` for high-entity ECS.
