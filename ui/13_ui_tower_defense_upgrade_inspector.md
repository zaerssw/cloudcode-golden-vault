# Tower defense upgrade inspector

Use when players select a placed tower, compare upgrades and change targets without losing sight of the lane.

## Selection
Attach the panel to one selected tower ID and its current revision. Mark that tower in the world. Keep attack range distinct from placement range. Cancel stale previews when the player changes selection or the tower disappears.

## Read downward
- Identity row with name, level, close action and a small type icon.
- One line for current targeting mode. Show the selected mode immediately after confirmation. Describe what the mode does in plain language.
- Compare current and next damage, interval and range in aligned columns. Show units. An interval falling from 1.0 s to 0.8 s is faster. Use direction-aware labels rather than coloring every increase green. Compare sustained damage only when the burst and reload model is known.
- Keep cost and Upgrade reachable below scrolling details. At max level show the actual cap state and remove the next-level column. Separate Sell from Upgrade to avoid accidental taps.

Dock to the side on wide displays. On a phone use a short bottom sheet with a collapsed summary that preserves the lane. Move it if it covers the selected tower. Keep currency and wave status visible.

Test switching A to B while A's upgrade is pending, losing ownership, max level, insufficient funds and the end of a wave. Do not let a stale reply spend currency twice or change the selected tower.
