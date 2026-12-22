# CloudCode Golden Vault 2.3.0

90 focused Roblox & Blender/CloudCode3D development cards across 10 categories. Each fits within 3,200 UTF-8 bytes. Index files and helper code are separate. The size cap controls retrieval cost. A provider can still limit or reject a request.

## Retrieve a small context

1. Add https://github.com/zaerssw/cloudcode-golden-vault to CloudCode's cloudVaultUrls. Refresh the index after an update.
2. Search with short terms from the paths below. For an index-aware client, rank titles, keywords and summaries locally. Read one relevant card, then add a second only for a missing constraint. Avoid injecting the full manifest or a whole category.
3. For an unfamiliar subject choose the closest general method and state assumptions. Use only styles requested or supported by the brief.

| Category | Cards | Topics |
|---|---:|---|
| vfx | 16 | Layered effects, flipbooks and Niagara transfer |
| animation | 13 | R15, procedural rigs, marker sync, loop closing, weapon grip and joint verification |
| sfx | 7 | Spatial audio, mixing and adaptive music |
| modelling | 13 | Props, creatures, reference matching, cylinder axes, wheels, foliage and R6 fit |
| building | 7 | Architecture, soffit/eave curves, z-fight prevention, wayfinding and generated map validation |
| map_lighting | 4 | Lighting presets, biomes and performance |
| scripting | 6 | Luau, engine limits, 2025–2026 API renames, module startup, cleanup and diagnostics |
| ui | 15 | Visual direction, HUDs, shops, icons/upload rules, navigation, localization and optional Stud UI |
| ai_gameplay | 4 | NPCs, combat, economy and onboarding |
| blender | 5 | Blender 5 headless gotchas, FBX/GLB pivots, A15–A18 gates, gradient atlases and CloudCode3D parametric specs |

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
| Sword grip & wrist limits | weapon grip | animation 13 |
| Quotas & 2026 API renames | engine limits | scripting 06 |
| Cylinder axes & trace gates | trace cylinder | modelling 13 |
| Curved roofs & z-fighting | soffit sori | building 07 |
| Icon upload & readability | icon rules | ui 15 |
| Blender 5 headless traps | blender headless | blender 01 |
| FBX/GLB export & pivots | export pivot | blender 02 |
| Mesh gates A15–A18 | mesh gates | blender 03 |
| Gradient palette atlas | gradient atlas | blender 04 |
| CloudCode3D parametric | parametric glb | blender 05 |
| Crossfade a soundtrack | adaptive music | sfx 07 |

Search for `studui` as one word in Smart Retrieval. The shorter term `stud` also matches Studio filenames. Stud UI is opt-in. The linked library is optional. No external assets or scripts are automatically installed. The general UI entry point is [UI art direction](ui/04_ui_visual_design_style_reference.md).

[INDEX.json](INDEX.json) lists paths, sizes, checksums, keywords and summaries. [SOURCES.md](SOURCES.md) maps the expansion to source revisions. The hosted repository also includes tools/HelperKit.luau.
