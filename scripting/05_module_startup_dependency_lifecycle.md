# Module startup, readiness and teardown

Use for intermittent startup hangs, duplicate listeners or a client that joins before the game is ready.

## Design the startup graph
List each module's dependencies and label each dependency required or optional. A circular dependency needs restructuring. Move a shared contract into a small third module, or inject the dependency explicitly. Keep module loading free of indefinite waits.

1. Construct services and validate configuration without starting background jobs.
2. Resolve required dependencies in a deterministic order. On failure include the exact missing path and phase. Give optional features a bounded wait and a usable fallback.
3. Connect listeners before requesting initial state. Merge an initial snapshot and subsequent updates using monotonically increasing revisions. Ignore a snapshot older than the last applied revision.
4. Start once. Mark readiness only after required handlers exist. Keep cleanup handles with the lifetime that owns them. The character can expire while player-level state remains valid.

## Race tests
Delay one dependency, omit an optional feature, deliver an update before its snapshot, respawn twice and close while a request is outstanding. Each case should end in a usable state or an explicit diagnostic. Count active listeners and pending jobs after teardown. A successful require alone does not prove that the system started.
