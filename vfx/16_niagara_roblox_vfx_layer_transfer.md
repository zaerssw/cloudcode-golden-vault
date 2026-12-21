# Transferring layered effects from Niagara to Roblox

Use for a creator-owned effect or permitted reference. Reconstruct the visible behavior of each layer. An engine-specific shader graph cannot run directly in Studio.

## Make a layer sheet
At anticipation, peak and decay, note each layer's start, duration, apparent size against a known object, attachment, depth and motion. Separate camera movement from emitter movement. Keep the floor contact, traveling volume and distant glow separate.

- A ground wave follows the hit plane. Use a thin expanding ring or compatible mesh with a short fade.
- A moving edge needs a real path. Use a Trail between moving attachments or a Beam for a controlled curve.
- Bursting fragments need individual velocity and gravity. Use particles. Reserve a flipbook for changing detail inside a layer, such as a turbulent core.
- For unavailable shader features, choose a documented approximation and state what was lost. Avoid flattening a whole 3D event into a single facing card.

## Validate
Match camera framing, subject scale and sample times. Compare silhouettes on dark and bright scenes. Inspect from the side to catch floating rings or a flat core. Fix timing and depth before compensating for brightness. Keep gameplay direction readable at low effects quality by dropping secondary dust first.

Trigger overlapping copies, interrupt one and wait beyond the longest particle lifetime. Check attachment and effect counts against baseline. Record missing textures separately from timing differences.
