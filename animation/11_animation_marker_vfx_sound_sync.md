# Animation marker synchronization and cancellation

Use when a swing, footstep, reload or spell cue drifts as playback speed changes. Bind cosmetic cues to authored markers on the actual track.

## Establish the event contract
Write the marker names, allowed parameters and expected occurrences per loop before authoring. For a slash, the passing blade triggers a whoosh. A separate confirmed hit triggers impact sound and damage feedback. A miss can therefore have motion and air sound without a false hit.

1. Inspect the animation in the editor. Verify marker spelling, event parameters, clip owner and rig. A named keyframe is not automatically an event marker.
2. Connect GetMarkerReachedSignal before playing the track. Keep one set of connections per active playback. If a track is reused, disconnect the previous set. Route footstep parameters through a small known mapping of left and right contacts.
3. Tag delayed work with the playback generation. On stop, interruption, character change or unequip, invalidate the generation, disable trails, release temporary props and disconnect listeners. The closing marker may never fire.
4. Prevent a predicted cue and its replicated echo from playing twice. Never let a cosmetic marker award ammo, damage or a reward.

Run at half, normal and faster speed. Interrupt immediately before and after a marker. Repeat five loops and count cues per loop. Compare two clients. Distinguish a missing marker, a sound that failed to load and an event duplicated by multiple connections.
