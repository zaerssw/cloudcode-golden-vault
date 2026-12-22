# Engine Limits, Quotas & 2025–2026 API Renames

Verified vs Creator Hub docs (2026-10-29 via LihFolk V2, CC BY 4.0). Prefer these limits and names over pre-2025 habits.

## Key Quotas & Defaults
| System | Limit / Default | Note |
|---|---|---|
| DataStore key/name/scope | `50` chars | Max value `4,194,304` B JSON |
| DataStore throughput | `25 MB/m` R, `4 MB/m` W/key | Queue `30`; `GetAsync` cache `4s` |
| DataStore budget/srv | R/W `60+40*p`/m | Ordered W `30+5*p`; List `5+2*p` |
| MemoryStore | `1000+120*CCU`/m | `32 KB` val, `128`c key, `45d` TTL |
| MessagingService | `1 KB`, `80`c topic | Recv `40+80*srv`/m per topic |
| HttpService | `500`/m ext | Open Cloud: `2,500`/m separate |
| RemoteEvent | `~500`/s/client | Unreliable drops `> 1,000 B` |
| TeleportAsync | `50` players | Teleport data visible to client |
| Instance/Attr/Ray | `100`c name | No spaces/`RBX`; Ray `15,000` st |
| Physics/Stream | `g=196.2`, `WS=16` | Stream `64`/`1024` st (default ON) |
| ParticleEmitter | `400`/s PC, `100` mob | Life `<=20s`; `LightInf` `1`/`0` |
| Audio/Mesh/Place | `<20MB`, `<7m` | `20k` tris; voxel `4`st; `100 MB` |

## 2025–2026 API Renames & Deprecations
| Deprecated / Removed | Write Instead |
|---|---|
| `Chat` / `LegacyChatService` | `TextChatService` (`TextChatCommand`) |
| `AwardBadge` / `UserHasBadge` | `AwardBadgeAsync` / `UserHasBadgeAsync` |
| `GetProductInfo` / `PlayerOwnsAsset` | `GetProductInfoAsync` / `PlayerOwnsAssetAsync` |
| `LoadCharacter` / `IsInGroup` / `IsFriendsWith` | `...Async` variants |
| `GetRankInGroup` / `GetRoleInGroup` | `GroupService:GetRolesInGroupAsync` |
| `ApplyDescription` / `PlayEmote` | `ApplyDescriptionAsync` / `PlayEmoteAsync` |
| `CreateHumanoidModelFromDescription` | `CreateHumanoidModelFromDescriptionAsync` |
| `ReserveServer(Async)` / `ShouldReserveServer` | `TeleportOptions.ReservedServerId = GUID` |
| Client `Teleport` / `TeleportPartyAsync` | Server `TeleportAsync` (1 routing field) |
| `PromptPremiumPurchase` / `MembershipType` | `PromptRobloxSubscriptionPurchase` / `HasRobloxSubscription` |
| `AudioPlayer.AssetId` | `AudioPlayer.Asset` |
| `PlayerModule:GetControls()` | `InputContext` / `InputAction` / `InputBinding` |
| `tick()` / `os.clock()` in rollback sim | `time()` inside `BindToSimulation` |
| `GuiService:IsTenFootInterface` | `GuiService.ViewportDisplaySize` |
| `PromptCreateAssetAsync` (removed) | `PromptCreatePlatformContentAsync` |

*Not deprecated: `UnreliableRemoteEvent`, `Sound`, `ContextActionService:BindAction`, `WaitForChild`, `InvokeServer`.*
