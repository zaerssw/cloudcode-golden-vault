# CanvasGroup clipping, fades and cost

Use when a rounded panel leaks art, a fade darkens overlapping children or an invisible menu still absorbs clicks.

## Pick the smallest working boundary
- Use a normal Frame for an opaque layout. A rectangular clip can crop a scrolling strip. A UICorner on the parent alone does not mask all descendants to the rounded edge.
- For a rounded portrait mask, place only the portrait and its overlays in a small CanvasGroup with a UICorner. Keep the outer shadow and badge as siblings so they can cross the edge. Use Sibling ZIndexBehavior on the containing screen.
- For overlapping artwork that must fade as one image, animate GroupTransparency on the smallest coherent group. Keep rotated decoration inside a stationary container. Avoid nesting large groups over a full-screen background.

## Define interaction separately
At close start, disable activation and remove focus from the closing controls. At completion hide the root. During a rapid reopen, cancel the old transition and invalidate its completion callback before showing the screen. Transparency alone does not define input behavior.

## Check the cost
Compare the same busy scene with the window closed, open and fading at low graphics quality. Look for blurred text, texture disappearance and frame spikes while resizing. If cost grows, reduce grouped pixel area, remove redundant masks or use a pre-shaped image for static decoration. Recheck the final corner, badge, focus and click behavior across five open-close cycles.
