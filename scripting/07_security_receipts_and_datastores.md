# Security, Receipts, DataStores & Matchmaking

## RemoteEvent / RemoteFunction Security
- Treat every client call as **hostile intent, never state changes**.
- Server owns state and computes prices, damage, cooldowns, targets, and privileges.
- Validate cheaply before expensive queries: **type checks, bounds, finite numbers (reject `NaN`/`inf`), ownership, server context, string/table length caps**.
- Reject arbitrary client-supplied Instances or paths; never invoke clients synchronously for authoritative decisions.
- Use a **bounded per-player/per-action token bucket**; clean up on `PlayerRemoving`.
- **Never yield** before reserving state/cooldowns (prevents duplicate-burst race exploits).
- Log bounded anomaly counts — never dump sensitive payloads.

## ProcessReceipt Idempotency (Developer Products)
- Keep **exactly one** authoritative `MarketplaceService.ProcessReceipt` handler.
- Store `PurchaseId` deduplication + grant in the **same durable `UpdateAsync` transform** (pure, bounded, replay-safe).
- Return `Enum.ProductPurchaseDecision.PurchaseGranted` **only after durable commit succeeds**; otherwise return `NotProcessedYet`.
- Test repeated receipts, unknown product IDs, missing profiles, DataStore failures before/after commit, concurrent servers, and rejoins.

## Profile Persistence & Migrations
- Use a **versioned schema** with defaults and explicit migration steps.
- **Distinguish missing data from failed load** — never overwrite existing player data with defaults after a failed `GetAsync`/`UpdateAsync`.
- Use `pcall` + bounded retry/backoff + `UpdateAsync` (no yields inside transform!) with a **session lock** (owner token, expiry/renewal, stale-session protection).
- Separate test DataStore namespaces from production; back up before destructive migrations.

## Matchmaking & Reserved Servers
- `MemoryStoreService` is **ephemeral** (queues/tickets/leases with expiry + idempotent removal), never durable profile storage.
- Never trust `TeleportData` for currency, inventory, or permissions.
- Handle `TeleportInitFailed`, stale leases, cancel-while-matching, partial party transitions, and player disconnects so no player stays stuck in queue.
