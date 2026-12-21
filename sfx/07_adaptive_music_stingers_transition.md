# Adaptive music transitions and stingers

Use for lobby, exploration, tension and result music. Give continuous states and one-time events different playback rules.

## Cue plan
For every state specify a loop, its entry condition and the event that ends it. Choose one owner for the active state. Debounce rapid boundary changes. A victory cue belongs to a unique round result, so replaying the same result should not trigger a second fanfare.

- Unrelated tracks: use two playback paths and crossfade. Start the incoming fade only when the next clip is available. Keep the existing bed if loading fails.
- Synchronized layers: use matching tempo, loop lengths and start alignment. Start related layers together and adjust the mix as intensity changes. If alignment is uncertain, use a simpler crossfade.
- Brief accent: play one short sting over the bed. Reduce the bed slightly during the cue and restore the current user mix afterward. A cancelled transition must never unmute a player who just muted music.

## Verify
Trigger a state change during a fade, then return immediately. Simulate a missing incoming clip. Repeat a result event. Check for stacked loops, abrupt restarts and gain left low after interruption. Listen on headphones and phone speakers with effects active. Preserve warning readability with music muted. Record which assets actually loaded and which tests were only simulated.
