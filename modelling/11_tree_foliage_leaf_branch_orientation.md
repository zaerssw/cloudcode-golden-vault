# Foliage orientation for distinct tree species

Use when leaves all face up, crowns repeat or branches appear detached. Start with the growth habit, then build geometry along branch directions.

- Broadleaf: split the trunk into a few unequal leaders. Create wide side fans and irregular open gaps between major clusters. Let the outer tips droop slightly under weight.
- Conifer: keep a central leader. Shorten successive outer branches toward the apex. Hang smaller sprays below the branch plane and turn only the growing tips upward. Avoid evenly stacked discs.
- Weeping form: route limbs outward before bending them down. Stagger endpoints so the outline has windows through it.

## Attach leaves in a local frame
Let t be the normalized direction from the parent node to its child. Ignore zero-length segments. Choose a helper axis h away from parallel, using X when abs(t dot Y) exceeds 0.95 and Y otherwise. Compute u = unit(t cross h), v = t cross u. At angle a around the stem, radial = u cos(a) + v sin(a). Place a petiole on the stem and orient its blade outward along radial with some forward bias along t. Roll around the petiole for surface variation.

Vary azimuth, lean and cluster size using a repeatable seed. Preserve contact at the stem when changing tilt. Vary the major branch layout before recoloring duplicates. Reduce hidden layers and alpha overdraw for distant trees.

Inspect front, side and overhead. Check leaf undersides, branch attachment, root contact and crown holes. Compare two seeds side by side at gameplay distance. A color swap alone fails the variation check.
