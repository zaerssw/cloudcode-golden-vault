# CloudCode Golden Vault v2

Compact, verified, **universal** Roblox Studio reference cards for CloudCode AI agents (**56 cards**, strictly **<= 3,200 bytes** each so free-tier LLM providers never overflow or hit HTTP 502).

v2 expands beyond single-preset recipes into **generalized design methodology** so AI models can build *unseen* VFX, creatures, vehicles, non-R15 animations, UI systems, NPC AI, and secure game economies from first principles.

## Categories (9)

- `vfx/` (15) — principles, 11 core archetypes + **universal composer**, **element/color math**, **flipbook & mobile optimization**
- `animation/` (10) — easing/R15 signs, locomotion/combat + **universal motion design**, **quadruped/dragon/boss rigs**, **procedural IK & springs**
- `sfx/` (6) — layering, combat/magic/explosion/spatial + **modern modular Audio API (`AudioPlayer → Wire → AudioEmitter`)**
- `modelling/` (7) — silhouette/greatsword/props/organic + **form decomposition**, **creatures & vehicles**, **welds/PBR/rotated grounding**
- `building/` (4) — modular grids, real materials/palettes, interior framing + **universal level topology & flow**
- `map_lighting/` (4) — golden day, night cyber, dark fantasy (`LightingStyle`), Q10 mobile budgets
- `scripting/` (4) — typed ModuleScripts, 2026 API guardrails, cleanup/Native/Parallel Luau, 4-gate self-check loop
- `ui/` (3) — **design tokens**, **HUD/inventory/safe-area layouts**, **motion & feedback**
- `ai_gameplay/` (3) — **NPC FSM & Pathfinding**, **server-authoritative combat/hitboxes**, **ProfileStore economy security**
- `INDEX.json` — machine-readable manifest (version, category subtotals, bytes, SHA-256, keywords, summary)
- `SOURCES.md` — 47 host-verified Roblox Creator Docs, DevForum & GitHub URLs
- `tools/HelperKit.luau` — hardened type-safe Roblox builder/VFX/audio helper module

## Zero-Download Cloud Hosting (0 MB Local Footprint)

Verified against `Source/internal/cloudvault/github.go`:

1. Public GitHub URL: `https://github.com/zaerssw/cloudcode-golden-vault`
2. Add it to `cloudVaultUrls` in CloudCode settings (do **not** use `raw.githubusercontent.com` directly; `ParseGitHubURL` requires `github.com`).
3. **v2 upgrade:** `github.go` now automatically falls back to `raw.githubusercontent.com/<owner>/<repo>/<branch>/INDEX.json` when `api.github.com` hits HTTP `403`/`429` rate limits, so the entire 56-card vault indexes and streams reliably even without `GITHUB_TOKEN`.

Also natively supported in `cloudVaultUrls`: public **pCloud**, **MEGA.nz**, and **Google Drive** links.
