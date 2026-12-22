-- janim v2: describe a rig's joints and part sizes as JSON, for  jn2.py export --rig rig.json
-- Select the rig Model in Studio (or set RIG below), run this in the command bar or with execute_luau,
-- and save the printed JSON as rig.json. Reads only; changes nothing.
local RIG = game:GetService("Selection"):Get()[1]
assert(RIG and RIG:IsA("Model"), "select the rig Model first")

local function comps(cf)
	local t = { cf:GetComponents() }
	for i, v in t do
		t[i] = math.round(v * 1e6) / 1e6
	end
	return t
end

local joints, sizes = {}, {}
for _, d in RIG:GetDescendants() do
	if d:IsA("BasePart") then
		sizes[d.Name] = { d.Size.X, d.Size.Y, d.Size.Z }
	end
	if d:IsA("Motor6D") and d.Part0 and d.Part1 then
		table.insert(joints, { part0 = d.Part0.Name, part1 = d.Part1.Name, c0 = comps(d.C0), c1 = comps(d.C1), name = d.Name })
	elseif d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
		table.insert(joints, {
			part0 = d.Attachment0.Parent.Name, part1 = d.Attachment1.Parent.Name,
			c0 = comps(d.Attachment0.CFrame), c1 = comps(d.Attachment1.CFrame), name = d.Name,
		})
	end
end
assert(#joints > 0, "no Motor6D or AnimationConstraint joints in this model")
local json = game:GetService("HttpService"):JSONEncode({ name = RIG.Name, joints = joints, sizes = sizes })
print(json)
return json
