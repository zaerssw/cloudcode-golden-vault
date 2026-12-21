# Reference modeling with measurable silhouettes

Use when a mesh resembles the wrong object or a reference match keeps drifting. Define the target with landmarks before adding surface detail.

1. For each permitted reference record view, crop, perspective and one known dimension. Use the same object axes for every view. Calibrate separate drawings independently. A foreshortened photograph is unsuitable as an orthographic ruler.
2. Mark 4–8 landmarks, including extrema, junctions and at least one important opening. Normalize screen coordinates to the object's bounds. Label hidden geometry as an assumption.
3. Build a plain blockout and render from the matched camera. Compare the largest outline mismatch before working on bevels. A strong front view can still hide a paper-thin body. Check a second view and a three-quarter rotation.
4. With comparable masks, report intersection area divided by union area per view. For example, 780 shared pixels across 1000 union pixels gives 0.78. Empty masks are invalid. Report the worst landmark displacement too. A filled window can hide inside a high global overlap score.
5. Correct the largest measured discrepancy, repeat the same capture and check other angles for regression. If no masks or camera match exist, report a qualitative comparison only.

Record which measurements came from the reference and which dimensions were chosen. Preserve distinct variants instead of forcing all subjects into one starter shape.
