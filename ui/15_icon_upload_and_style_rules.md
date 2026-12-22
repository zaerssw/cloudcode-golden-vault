# Game UI Icon Rules & Roblox Upload Reality

## 1. Critical Engine Rule: Local PNGs Cannot Load Directly
- Roblox `ImageLabel.Image` / `ImageButton.Image` **cannot** read raw `.png`, `.webp`, or `.svg` files from a GitHub repo, Vault folder, or local disk.
- Valid image sources at runtime:
  1. **`rbxassetid://<IMAGE_ID>`** — uploaded to the user's Roblox account/group (or a verified public Image ID; note Decal ID ≠ Image ID).
  2. **`rbxthumb://type=Asset&id=<ID>&w=150&h=150`** — Roblox thumbnail endpoint for existing catalog/uploaded assets.
  3. **`EditableImage`** (memory/API, subject to Studio/experience permissions).
- **Rule for Free AI:** **Never** invent `rbxassetid://` digits for missing icons, and never emit raw GitHub/local PNG URLs into Luau `Image` properties. If no verified ID is supplied in the prompt/config:
  - Keep a clean `ICONS = { sword = "", coin = "", gem = "" }` config table with `""` placeholder slots for the user to upload once and fill in, **or**
  - Draw a crisp **procedural vector/Frame icon** (layered `Frame` + `UICorner` + `UIStroke` + `UIGradient` / rotated accent bars) so the UI renders sharply with zero blank boxes!
- **SVG warning:** Roblox rejects `.svg` uploads — export PNG only.

## 2. Cartoon / Stud UI Icon Readability Rules (32px–64px)
When designing procedural placeholders, generating custom PNGs to upload, or picking icons from an owned pack:
- **One isolated object:** Chunky silhouette, recognizable holes/openings, no background clutter, no scenery, no microscopic text.
- **Outer contour slightly heavier:** Continuous dark/near-black outline (`10%–20%` heavier than inner seams); inset symbols (`$`, `!`, `+`) keep their own crisp stroke. Avoid blurry glows or white sticker halos replacing a real outline.
- **Controlled palette:** `1` dominant saturated fill, `1` clear accent, broad cel-shaded planes, upper-left specular highlight. Do **not** slap studs on every icon unless the UI theme specifically asks for studs.
- **View angle:** Front-facing for controls/HUD glyphs (gear, close, sound, arrow); 3/4 diagonal for inventory items (sword, potion, coin, gem, bag).
- **True transparency & optical padding:** Square canvas, transparent alpha, keep the full contour inside padding; match visual weight across a set (do not stretch a slender sword to fill a coin's width).

## 3. Resolution & Upload Hygiene
- Upload **only** the icons the current screen actually uses (never bulk-upload thousands).
- Store `name = "rbxassetid://..."` in **one** shared config module so no icon is uploaded twice.
- Hero/modal icons (`> 100px` display): source PNG **`>= 256×256` px** (upscaling `< 128px` gamepass icons looks blurry). Small HUD marks: `128px`–`256px`.
- Always verify final icons at **`64px` and `32px`** on both light and dark cards before shipping.
- **Licensing note:** Verify pack license before redistributing or publishing commercial games (proprietary icon packs stay local and out of public Vault repos).
