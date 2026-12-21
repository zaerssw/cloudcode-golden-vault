# DataStore, Economy & Remote Security

Prevent dupes, data loss, and exploiters with session-locked persistence, server-only catalogs, and strict remote validation.

## Persistence: ProfileStore Pattern
- Use **`ProfileStore`** (session locking, **300s** auto-save, `BindToClose` flush) over legacy `ProfileService` or raw `SetAsync`.
- Custom fallback: always use `UpdateAsync` with exponential backoff (`1s`, `2s`, `4s`, max `4` tries); never overwrite newer session locks.
- On load failure, call `player:Kick("Data failed to load, please rejoin.")`—never run on empty defaults that risk overwriting saves.

```lua
--!strict
local Players = game:GetService("Players")

local DEFAULT_DATA = { Coins = 0, Inventory = {} :: { [string]: number } }

local function retryDataOp<T>(fn: () -> T, maxTries: number?): (boolean, T?)
	local tries = maxTries or 4
	local delaySec = 1
	for attempt = 1, tries do
		local ok, res = pcall(fn)
		if ok then
			return true, res
		end
		if attempt < tries then
			task.wait(delaySec)
			delaySec *= 2
		end
	end
	return false, nil
end

local function flushAllOnClose(saveFn: (Player) -> ())
	game:BindToClose(function()
		local active = Players:GetPlayers()
		local pending = #active
		for _, plr in active do
			task.spawn(function()
				pcall(saveFn, plr)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end
```

## Server-Only Catalog & Atomic Economy
- Keep item prices, drop rates, and max stacks in **`ServerScriptService`/`ServerStorage`** (or read-only shared display copy). **Never** accept `price`, `reward`, or `newBalance` from the client—accept only `itemId: string` and `qty: number`.
- Enforce **atomic** validate-then-mutate checks synchronously (zero `task.wait` or `pcall` yielding between checking balance and subtracting!).

```lua
--!strict
local CATALOG: { [string]: number } = { HealthPotion = 50, IronSword = 250 }

local function tryPurchase(
	data: typeof(DEFAULT_DATA),
	itemId: unknown,
	qtyRaw: unknown
): (boolean, string)
	if typeof(itemId) ~= "string" or typeof(qtyRaw) ~= "number" then
		return false, "InvalidArgs"
	end
	local qty = math.floor(qtyRaw)
	if qty ~= qtyRaw or qty < 1 or qty > 99 then -- blocks NaN/inf/negatives
		return false, "InvalidQty"
	end
	local unitPrice = CATALOG[itemId]
	if not unitPrice then
		return false, "UnknownItem"
	end
	local total = unitPrice * qty
	if data.Coins < total then
		return false, "InsufficientFunds"
	end
	data.Coins -= total
	data.Inventory[itemId] = (data.Inventory[itemId] or 0) + qty
	return true, "Ok"
end
```

## RemoteEvent Validation & Rate Limiting
- Validate every parameter with `typeof()`, finite check (`x == x and math.abs(x) < math.huge`), and string length cap (`#s <= 64`).
- Rate-limit per `(player, remoteName)` using `os.clock()` bucket or cooldown (`>= 0.1s` for actions, `>= 0.5s` for purchases/trades); silently drop or log repeat offenders and clear buckets on `PlayerRemoving`.
- Reconcile missing schema keys on load so new updates never crash old player saves.
