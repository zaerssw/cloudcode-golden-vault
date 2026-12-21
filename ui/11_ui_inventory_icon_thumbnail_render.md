# Inventory icons from 3D assets

Use for shop thumbnails, gear previews and collectible cards. Work from project assets the creator can use. Preserve the object's distinguishing shape at the displayed size.

## Compose one family
1. Choose one view per item class. A blade needs visible tip and guard. A helmet needs a readable face opening. Keep each class's camera, light direction and apparent weight consistent.
2. Center the visible bounds, independent of the model pivot. Leave a safety band around the widest projected feature. Check that the outline, tier badge and quantity have separate space.
3. Render the main mass against both the lightest and darkest tile colors. Use a broad high key, a weaker fill and a restrained edge highlight. Separate dark edges before increasing glow. Remove tiny surface marks that turn into noise.
4. Keep art separate from price, rarity and ownership. Those fields change independently. Export with transparent edges. Check for a fringe after downsampling.

## Runtime choice
Use an existing approved image for repeated catalog entries. If a live 3D view adds information, reserve one ViewportFrame for the selected object. Clone only renderable content, fit a dedicated camera and discard the previous preview on selection change. Keep the list usable while art loads. On missing art show a short text label. Never invent asset IDs.

Inspect a six-item row at actual phone size. Hide labels temporarily. If two different items look identical, change the view or silhouette before adding another outline.
