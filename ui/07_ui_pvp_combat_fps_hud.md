# Combat HUD for melee PvP and FPS rounds

Use for a fight where players must track a target while reading health, action readiness and round state. Design around the camera's focal area.

## Arrange by urgency
- Keep a clear central window over the opponent. Place the match strip in the top safe band. Use two equal-width score columns around a stable timer. If the game has no rounds, omit the timer.
- Group current HP and stamina on a shared left rail outside touch controls. Give health the heavier line and a numeric value. Display an attack-cost tick on stamina at cost / maximum. Mark an unaffordable swing with a short cue as well as a change in tone.
- Use a single compact edge tag for kills. Separate the running total from a transient kill confirmation. On narrow displays remove decorative emblems before shrinking the timer or HP.
- In melee, show a small input prompt when the weapon becomes available. Hide it after the first successful swing. Keep a touch attack target clear of jump and movement.

## Make feedback truthful
Derive the clock from a shared end time. Read scores and phase from one round revision. A swing may play locally. Only confirmed damage produces a hit marker, and only the credited killer gets the kill notice. A blocked swing should remain distinguishable from a hit. Reset cues on death and rebind the new humanoid once.

Test with two players. Swing into air, hit a wall, damage an opponent, trade kills, respawn and switch input. Check that the reticle stays clear, stale low-health effects disappear and a second HUD never appears. Record what each side actually saw.
