# Parametric Weapon Architecture (Hero / Villain / Katana / Heavy)

Never copy-paste one hardcoded sword! Pick archetype ratios below so every weapon is unique. Build along **+Y** from pommel (`0`) to tip (`L`).

## Archetype Matrix (`L = 6.0–9.0` studs)
| Type | `L` | Blade W:T | Guard | Material / Silhouette | Glow |
| --- | --- | --- | --- | --- | --- |
| **Hero Sword** | `7.5` | `0.72:0.12` | Winged brass | Symmetric steel + `WedgePart` tip | Sky/gold |
| **Villain Cleaver** | `8.5` | `1.35:0.20` | Asymmetric horns | `Basalt`/`Slate` notched spikes | Crimson |
| **Katana** | `7.0` | `0.26:0.06` | Round `Metal` tsuba | Curved 5-seg taper, long `Fabric` grip | Cyan |
| **Waraxe / Mace** | `8.0` | `2.20:0.35` | Collar spikes | Thick haft + dual `WedgePart` heads | Amber |

## Builder (`require(HelperKit)`)
```lua
--!strict
export type WeaponCfg = {
	name: string, length: number, bladeW: number, bladeT: number,
	guardW: number, gripH: number, primary: Color3, trim: Color3,
	glow: Color3, mat: Enum.Material, asymSpike: boolean?,
}
local function buildWeapon(origin: CFrame, cfg: WeaponCfg, parent: Instance?): Model
	local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
	local m = Instance.new("Model"); m.Name = cfg.name
	local V3, CF, CA, M = Vector3.new, CFrame.new, CFrame.Angles, Enum.Material
	local rz = CA(0, 0, math.pi * 0.5)
	local function add(n: string, s: Vector3, cf: CFrame, c: Color3, mat: Enum.Material, sh: Enum.PartType?)
		return HK.part({ Parent = m, Name = n, Shape = sh, Size = s, CFrame = origin * cf, Color = c, Material = mat, CastShadow = true })
	end
	local pomH = 0.42
	add("Pommel", V3(pomH, pomH, pomH), CF(0, pomH * 0.5, 0), cfg.trim, M.Metal, Enum.PartType.Ball)
	add("Grip", V3(cfg.gripH, 0.22, 0.22), CF(0, pomH + cfg.gripH * 0.5, 0) * rz, Color3.fromRGB(48, 38, 34), M.Fabric, Enum.PartType.Cylinder)
	local gY = pomH + cfg.gripH + 0.14
	add("Guard", V3(cfg.guardW, 0.28, 0.34), CF(0, gY, 0), cfg.trim, M.Metal)
	for _, s in { -1, 1 } do
		local t = if cfg.asymSpike and s > 0 then 0.55 else 0.30
		add("Q" .. s, V3(cfg.guardW * 0.45, 0.2, 0.24), CF(s * cfg.guardW * 0.62, gY + 0.12, 0) * CA(0, 0, s * t), cfg.trim, M.Metal)
	end
	local tipH, bY = 1.05, gY + 0.14
	local bH = math.max(2, cfg.length - bY - tipH)
	add("Blade", V3(cfg.bladeW, bH, cfg.bladeT), CF(0, bY + bH * 0.5, 0), cfg.primary, cfg.mat)
	add("Glow", V3(cfg.bladeW * 0.16, bH * 0.78, cfg.bladeT + 0.05), CF(0, bY + bH * 0.5 - 0.1, 0), cfg.glow, M.Neon)
	for _, s in { -1, 1 } do
		local w = Instance.new("WedgePart")
		w.Name, w.Size = "Tip" .. s, V3(cfg.bladeT, tipH, cfg.bladeW * 0.5)
		w.CFrame = origin * CF(s * cfg.bladeW * 0.25, bY + bH + tipH * 0.5, 0) * CA(0, -s * math.pi * 0.5, 0)
		w.Color, w.Material, w.Anchored, w.CanCollide, w.CastShadow = cfg.primary, cfg.mat, true, false, true
		w.Parent = m
	end
	m.PrimaryPart, m.Parent = m:FindFirstChild("Blade") :: BasePart, parent or workspace
	return m
end
return buildWeapon
```
*Vary silhouette, curves, notches & palette per prompt—never clone identical dimensions.*
