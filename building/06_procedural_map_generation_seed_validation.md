# Procedural maps with repeatable seeds and reachable objectives

Use for generated rooms, obstacle courses, dungeons or terrain routes. Define a playable contract before scattering details.

1. Record a generator version, configuration revision and seed. Keep separate random streams for layout, optional encounters and dressing. Sort candidate sockets by stable ID. Adding grass should not move a doorway.
2. Build the route graph first. Mark spawn, mandatory objectives, keys, gates and exit. Validate reachability with the current set of unlocks. A key behind its own lock is unreachable even if all rooms share a connected graph.
3. Fit modules at matched sockets. Check clearance with the intended character or vehicle, including turning space, headroom, floor steps and usable interaction distance. Reserve these volumes from later decoration.
4. Add props, then repeat the route test with final collision. Keep the candidate isolated until it passes. Set a finite attempt and time budget. Fall back to a previously tested layout on exhaustion.

## Test sheet
Run a fixed seed twice and compare room IDs, transforms and links. Change only the decoration seed and compare the main route again. Test a short route, maximum room count and an impossible constraint. Record failures with the first blocked segment and a replayable seed. A path in a graph does not prove the avatar can cross the geometry.
