# CloudCode Golden Vault 2.1.2

80 focused Roblox development cards across 9 categories. Each fits within 3,200 UTF-8 bytes. Index files and helper code are separate. The size cap controls retrieval cost. A provider can still limit or reject a request.

## Retrieve a small context

1. Add https://github.com/zaerssw/cloudcode-golden-vault to CloudCode's cloudVaultUrls. Refresh the index after an update.
2. Search with short terms from the paths below. For an index-aware client, rank titles, keywords and summaries locally. Read one relevant card, then add a second only for a missing constraint. Avoid injecting the full manifest or a whole category.
3. For an unfamiliar subject choose the closest general method and state assumptions. Use only styles requested or supported by the brief.

| Category | Cards | Topics |
|---|---:|---|
| vfx | 16 | Layered effects, flipbooks and Niagara transfer |
| animation | 12 | R15, procedural rigs, marker sync, loop closing and joint verification |
| sfx | 7 | Spatial audio, mixing and adaptive music |
| modelling | 12 | Props, creatures, reference matching, wheel alignment, foliage and R6 fit |
| building | 6 | Architecture, wayfinding and generated map validation |
| map_lighting | 4 | Lighting presets, biomes and performance |
| scripting | 5 | Luau, module startup, cleanup and diagnostics |
| ui | 14 | Visual direction, HUDs, shops, navigation, localization and optional Stud UI |
| ai_gameplay | 4 | NPCs, combat, economy and onboarding |

## Example lookups

| Need | Search | First card |
|---|---|---|
| Improve a generic screen | ui visual design | ui 04 |
| Chunky simulator treatment | studui | ui 05 |
| Store with pending purchases | shop | ui 06 |
| Match overlay | pvp hud | ui 07 |
| Inventory thumbnails | inventory icon | ui 11 |
| Different tree crowns | leaf orientation | modelling 11 |
| Replay a broken dungeon | procedural map | building 06 |
| Sync a footstep | animation marker | animation 11 |
| Seamless loop & joint check | loop verify | animation 12 |
| Crossfade a soundtrack | adaptive music | sfx 07 |

Search for `studui` as one word in Smart Retrieval. The shorter term `stud` also matches Studio filenames. Stud UI is opt-in. The linked library is optional. No external assets or scripts are automatically installed. The general UI entry point is [UI art direction](ui/04_ui_visual_design_style_reference.md).

[INDEX.json](INDEX.json) lists paths, sizes, checksums, keywords and summaries. [SOURCES.md](SOURCES.md) maps the expansion to source revisions. The hosted repository also includes tools/HelperKit.luau.
