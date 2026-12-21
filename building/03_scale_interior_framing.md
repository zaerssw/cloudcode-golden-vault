# Scale & Interior Framing

Good interiors guide the player's eye from spawn to the goal within **1 second** without floating UI arrows.

## Spawn Sightlines & Framing
- **Instant focal anchor**: Align the spawn camera vector with a landmark (altar, arched exit, glowing portal, hero statue) Framed between two pillars or an archway.
- **Layering depth (FG / MG / BG)**:
  - **Foreground (0–12 studs)**: Framing arch, banner pair, or doorway jambs pulling focus inward.
  - **Midground (12–40 studs)**: Walkable lane, carpet runner, flanking props, stairs.
  - **Background (40+ studs)**: Hero centerpiece illuminated stronger than its surroundings (value contrast!).
- Never spawn the player facing a blank wall or closer than **6 studs** to an obstacle.

## Leading Lines
Pull eyes naturally across the room toward doors, chests, or bosses:
- **Floor strips**: Carpet runners (`Fabric`, `0.06` thick, `5–6` studs wide) or inlaid stone bands pointing straight to exits.
- **Overhead rhythm**: Repeating ceiling beams, arches, or hanging lanterns spaced every **8 or 12 studs**.
- **Edge lighting**: Alternating low warm lamps along the main path; leave side alcoves darker to reduce visual competition.

## Window Light Pools
Light pools carve flat interiors into memorable spaces:
- Place tall windows on **one dominant wall** so light washes diagonally across the floor rather than evenly flattening everything.
- Create visible contrast: bright floor zone beneath the window vs cool ambient fill on the opposite wall.
- Where real shadow beams feel weak, add a very faint diagonal translucent wedge (`Transparency = 0.90–0.94`, `Color3.fromRGB(255, 238, 198)`, `CanCollide = false`, `CastShadow = false`) aligned to `Lighting:GetSunDirection()`—subtle, never milky!
- Put key props (lectern, sword pedestal, table) **inside or at the edge** of a light pool.

## Prop Spacing & Negative Space
- **Walkway rule**: Keep a continuous **`>= 8`-stud clear path** along primary traffic lanes (two R15 players pass cleanly).
- **Cluster rule (40% open floor)**: Group props along walls, corners, and pillar bases (`crates + barrel + lantern` vignette). Leave **at least 35–45% of floor area open** so silhouettes read clearly and camera movement stays clean.
- **Wall standoff**: Push tables/shelves `0.2–0.5` studs off baseboard trim so shadows separate them cleanly.
- **Height stepping**: Avoid placing five chest-high props in a row; mix tall (`6–9` studs), medium (`3–4`), and low (`1–2`) pieces inside each cluster.

## Quick Interior Audit
1. Playtest in third-person (`12–16` stud zoom): does camera clip walls or ceiling?
2. Stand at entrance: is the next goal obvious within 1 second?
3. Turn on greybox view mentally: is floor navigation wide, unobstructed, and asymmetric?
