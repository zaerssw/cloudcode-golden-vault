# Vehicle wheel and axle contact audit

Use after vehicle blockout, especially when wheels float, overlap or point forward. Work in chassis-local coordinates. Assume Y up and travel along negative Z.

## Lay out the rolling gear
Record axle Z positions, each axle's track T between wheel centers, running radius R and wheel width. For a level surface at local y=g, the centers are (±T/2, g+R, axleZ). A six-wheel rover has three stations and two sides. Count unique stations and sides, excluding decorative hubs and spare wheels.

A Roblox cylinder rolls about local X. Test that its right vector is parallel to the intended axle after accounting for steering and camber. Mirroring a wheel must keep the outer face outward. Check hub recesses from both sides.

## Check physical plausibility
- For upright wheels on level ground, the contact residual is centerY - R - g. Positive means a gap, negative means penetration. With wheel radius 1.2 and center height 1.35, the gap is 0.15 studs. Measure mesh radius from the tire, excluding ornamental spikes.
- Trace each hub through a support to the body. A shared bounding box cannot prove a joint exists. For a moving build, inspect the intended rotating constraint and verify no rigid weld locks that axis.
- Sweep full steering and suspension travel through the fender clearance. Check the underbody at maximum compression. For a display model state that movement was not tested.

Deliver a per-wheel list of station, side, axis, gap and attachment. Fix the worst error before adding tread.
