# Stud UI for chunky simulator windows

Use for explicit StudUI, studded toy panels or a chunky simulator reference. Leave unrelated HUDs alone. Check whether the project already includes StudUI. Never assume its modules or texture IDs exist.

## Make the depth readable
1. Start a reward tile at 224 by 100 design units. Stack a dark silhouette, a colored lower lip about 7 units high and a bright inset face. Bring the face down 3 units on press while leaving the silhouette fixed.
2. Give the face a white base and a top-to-bottom UIGradient in one hue. Repeat one soft, low-contrast stud pattern inside the face. Reserve a clean region behind the price. Keep stickers and the close button outside any clipped pattern layer.
3. Set a short title in a heavy rounded face, one dark outline around the glyphs and a clean numeric reward. Give the action a stronger hue than the surrounding tile. Keep the same close target across windows.

## Fit whole studs
For a tileable texture with one stud per cell, use the pattern region's final inner pixel size. Choose integer rows and columns. Set a tiled ImageLabel's TileSize to UDim2.fromScale(1/columns,1/rows). Recompute on resize, never every frame.

```lua
local function grid(w, h, pitch)
    if w <= 0 or h <= 0 or pitch <= 0 then return end
    local rows = math.max(1, math.round(h / pitch))
    local cols = math.max(1, math.round(w / (h / rows)))
    return cols, rows
end
```

Use an approved texture or omit the pattern. Never spawn a frame per stud. With the upstream library already installed, use UI.fitStuds and the window handle's Open/Close functions. Give a confirmation dialog its own layer. Test switching between two main windows, clipped corners at half size, and a long reward name.
