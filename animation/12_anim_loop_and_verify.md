# Seamless Loop Closing & Rig Verification

Use when a looping animation pauses/pops at the wrap, an `AnimationConstraint` rig ignores `Motor6D` code, or to verify a `KeyframeSequence` in Studio.

## 1. Joint Transform Contract (Rebuild Invariant)
`child = parent * C0 * Transform * C1:Inverse()`
- `Pose.CFrame` holds joint `Transform` (never world `CFrame`).
- `Pose.Name` = `Part1.Name` (`Motor6D`) or `Attachment1.Parent.Name` (`AnimationConstraint`).
- Root `Pose` (`HumanoidRootPart`) uses `Weight = 0`.
- Reject/fix any sequence whose FK rebuild drifts `> 0.01` studs.

## 2. Timestamp Normalization Contract
- Store keyframe `t` normalized `0..1`, **or** pair seconds with `duration` and sample at `t / duration`.
- Mixing raw seconds into a `0..1` player cuts off the second half of the cycle.

## 3. Velocity-Matched Loop Wrap (Cubic Hermite)
Naive easing toward frame `0` kills end velocity (visible stutter). Add a Hermite offset over the last `n` frames (`u = k / n`, `k = 1..n`) so the end hits pose `0` at pose `0`'s speed:
- `h01 = u*u*(3 - 2*u)` (gap) · `h11 = u*u*u - u*u` (velocity)
- `gap = rotDiff(R[last], R[0])`; `dv = rotDiff(R[0], R[1]) - rotDiff(R[last-1], R[last])`
- `R[k] = R[k] * fromRotVec(h01*gap + h11*n*dv)`
- Apply identically to `LowerTorso` translation (`tGap`, `tDv`). Use `n = math.min(math.floor(0.5*fps), math.floor(F/3))`.

## 4. Dual Rig Lookup & Studio Angle Check
New R15 avatars (`AvatarJointUpgrade`) spawn `AnimationConstraint`s (`0` `Motor6D`s). Index both:
```lua
local function mapJoints(rig: Model)
	local j = {}
	for _, d in rig:GetDescendants() do
		if d:IsA("Motor6D") and d.Part1 then
			j[d.Part1.Name] = d
		elseif d:IsA("AnimationConstraint") and d.Attachment1 and d.Attachment1.Parent then
			j[d.Attachment1.Parent.Name] = d
		end
	end
	return j
end
```
Measure worst playback error against a `KeyframeSequence` (target `< 1°`):
```lua
local function checkErrorDeg(rig: Model, seq: KeyframeSequence, track: AnimationTrack): number
	local joints = mapJoints(rig)
	local frames = seq:GetKeyframes()
	table.sort(frames, function(a, b) return a.Time < b.Time end)
	track.Priority = Enum.AnimationPriority.Action4
	track:Play(0); track:AdjustSpeed(0)
	local worst = 0
	for i = 1, #frames, math.max(1, #frames // 8) do
		track.TimePosition = frames[i].Time
		task.wait(0.15)
		for _, p in frames[i]:GetDescendants() do
			local j = p:IsA("Pose") and p.Weight > 0 and joints[p.Name]
			if j then
				local _, ang = (j.Transform:Inverse() * p.CFrame):ToAxisAngle()
				worst = math.max(worst, math.deg(ang))
			end
		end
	end
	return worst
end
```
- No-upload preview: `KeyframeSequenceProvider:RegisterKeyframeSequence(seq)` (session-only ID).
- Raw procedural previews: drive `joint.Transform` (fallback `Motor6D.C0`) on `RunService.Stepped` with `Animator` disabled/destroyed.
