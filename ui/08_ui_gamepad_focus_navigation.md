# Gamepad focus recovery for dynamic lists

Use when a player loses selection after filtering, scrolling, a modal or an input change. Treat focus as a stable item ID plus a region, independent of the recycled button instance.

1. Map the route from category tabs to the item grid, detail action, close button and back. Make every required action reachable in both directions. A disabled action needs a reachable explanation or alternate route.
2. On a list refresh, keep the focused ID if still enabled. Otherwise pick the nearest enabled neighbor in display order. With no results, focus Clear Filter or Back. Do this after positions settle.
3. On a modal, save the opener ID and scroll offset. Restrict selection to visible dialog actions. Default to the safe option for irreversible actions. Restore only if the opener still belongs to the current screen.
4. Keep pointer hover independent from gamepad focus. Use one activation handler per action. Let a player switch to touch without immediately forcing focus back.

## Reveal a selected row
Use coordinates from the same viewport. Let top be the button's screen Y minus the scrolling frame's screen Y. Let bottom be top plus the button height. For a margin m and visible height h, scroll by top-m if top<m, otherwise by bottom-(h-m) if bottom>h-m. Clamp the new scroll offset between zero and the canvas overflow. Leave the horizontal offset alone. Do not re-center rows already in view.

Test a final row with one item, filtering to zero, removal of a selected item, backing out twice, and switching to mouse while a dialog is open. Check that one activation produces one action.
