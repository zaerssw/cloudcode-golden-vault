# R6 clothing and character fit checks

Use for a rigid R6 outfit, hair or armor that intersects limbs during play. Establish the target avatar's actual proportions and neutral pose. Preserve its joint hierarchy.

## Divide by motion
Mark which body segment owns each rigid detail. Split clothing at articulation boundaries. A shoulder plate may follow the arm while the collar follows the torso. Never bridge two independently moving rigid segments with one welded shell. Keep an editable source mesh separate from the export copy.

## Spend detail where it survives
Test a plain silhouette from front, side and behind. Keep the outer hair contour, collar height and sleeve width in geometry. Bake fine seams and shallow folds when supported. Check UV scale with a checker across visible seams. Inspect silhouettes and normal direction after simplifying the game mesh.

## Fit matrix
- Walk and sprint extremes: wrists clear the hem and arms clear side pouches.
- Overhead attack and cross-body swing: shoulder plates clear the jaw and collar. Check weapon clearance on both sides.
- Seated pose and jump: the thigh clears the coat flap. Hair stays attached during head turns.
- Respawn and re-equip: each accessory exists once and moves with its owner.

Compare the exported mesh on the actual rig against the neutral source. Log the first failing pose, intersecting pieces and intended parent. Repair the attachment or clearance first. Keep soft deformation or a custom skeleton as a separate requirement.
