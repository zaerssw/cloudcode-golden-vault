# UI Motion, Feedback & Cleanup

Fast, predictable micro-interactions make Roblox interfaces feel responsive without blocking input or leaking tweens.

## Recommended Timing & Easing Curves
| Interaction | Duration | EasingStyle / Direction | Property |
|---|---|---|---|
| Hover highlight | `0.10–0.14s` | `Quad / Out` | `BackgroundColor3`, `UIStroke.Color` |
| Press squash | `0.06s` | `Quad / Out` (release `0.10s` `Back / Out`) | `UIScale.Scale` (`0.94` -> `1.0`) |
| Modal open | `0.20–0.24s` | `Back / Out` | `UIScale` (`0.90` -> `1.0`) + transparency |
| Modal close | `0.16–0.18s` | `Quint / In` | `UIScale` (`1.0` -> `0.94`) + hide on finish |
| Cooldown / bar lag | `0.25–0.35s` | `Quart / Out` | `Fill.Size` |

- Always animate a child `UIScale` (not `Frame.Size`) so layouts inside `UIListLayout`/`UIGridLayout` never reflow or jitter.
- **Reduced motion**: check a player flag (e.g. `reducedMotion: boolean`); when enabled, snap directly to target state or use instant fade (`0.08s`) with zero overshoot (`Back` disabled).

## Safe Tween Helper & Cleanup
```lua
--!strict
local TweenService = game:GetService("TweenService")
local activeTweens: { [Instance]: Tween } = {}

local function playTween(
	inst: Instance,
	info: TweenInfo,
	goals: { [string]: any },
	reducedMotion: boolean?
): Tween?
	local prev = activeTweens[inst]
	if prev then
		prev:Cancel()
	end
	if reducedMotion then
		for prop, val in goals do
			(inst :: any)[prop] = val
		end
		activeTweens[inst] = nil
		return nil
	end
	local tw = TweenService:Create(inst, info, goals)
	activeTweens[inst] = tw
	tw.Completed:Once(function()
		if activeTweens[inst] == tw then
			activeTweens[inst] = nil
		end
	end)
	tw:Play()
	return tw
end
```
- Cancel active tweens and `:Disconnect()` every `RBXScriptConnection` when destroying a screen or closing a dynamic list item; clear weak/map entries on `Destroying`.

## Cooldown Bar Math
- Compute `ratio = math.clamp((readyAt - os.clock()) / math.max(duration, 0.01), 0, 1)`.
- Drive a bottom-anchored overlay `Frame`: `overlay.Size = UDim2.fromScale(1, ratio)` (drains downward cleanly with zero extra assets) and show `string.format("%.1f", math.max(readyAt - os.clock(), 0))` while `ratio > 0`.
- For radial sweeps without custom sheets, pair two clipped half-circle frames rotating `0..180°` each (`left = math.clamp(p * 360 - 180, 0, 180)`, `right = math.clamp(p * 360, 0, 180)`).

## Toast Queue & Sound Cues
- **Queue rules**: keep at most `3` visible toasts in a top-right or bottom-center `UIListLayout` stack; buffer overflow in FIFO order. Auto-dismiss after `2.6s` (longer for errors: `4.0s`).
- Deduplicate identical consecutive messages by incrementing a `x2` counter badge instead of spamming the stack.
- **Audio cues**: play short non-intrusive sounds (`Volume = 0.15–0.30`, slight `PlaybackSpeed` jitter `0.97–1.03` on rapid hovers) via a centralized `UISound.play(cueName)` module whose sound IDs live in config (`Sound` created with 1-arg `Instance.new("Sound")`, `SoundGroup = uiGroup`). Use Roblox built-in `rbxasset://sounds/` clicks only if verified in Studio.
