-- TACTICAL F3X GRAVITY GUN (ZERO-POINT ENERGY MANIPULATOR) + HEV OPERATOR RIG + REFINED VFX + MOBILE FPS HUD
-- Controls (PC):
--   F or 1        : Draw Gravity Gun (1P) / Holster to back (3P)
--   Right Click   : Hold Beam (Pull/Hold Prop)  |  Q: Toggle Beam  |  Wheel: Adjust Hold Distance
--   Left Click    : Kinetic Punt (Launch held prop / Close-range blast wave)
--   G             : Toggle Supercharged Blue Mode (Grabs Anchored Props & Player Parts + AoE Blast!)
--   R             : Spin/Rotate Held Prop (or Core Vent Pulse)  |  V: Inspect  |  T: Cycle Theme  |  B: Rescan  |  F6: Stop
--   LeftShift     : Tactical Walk  |  LeftCtrl / C: Crouch  |  Z / X: Peek Lean  |  Space: Jump
-- Globals:
--   _G.WuzGravMobile = false/true | _G.WuzGravSmooth = true/false | _G.WuzGravCustomMove = true/false
--   _G.WuzGravSeeBody = false/true | _G.WuzGravGrabAnchored = false/true | _G.WuzGravVolume = 0.85 | _G.WuzGravMute = false
--   _G.WuzGravSoundMode = "synth"|"roblox"|"classic" | _G.WuzGravStop = true | _G.WuzGravRemove()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")

assert(typeof(Drawing) == "table" and Drawing.new, "[WuzGrav] Drawing API nao suportada neste executor!")

local plr = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.WuzGravCleanup then pcall(env.WuzGravCleanup) end

_G.WuzGravStop = false
if _G.WuzGravMobile == nil then _G.WuzGravMobile = false end
if _G.WuzGravSmooth == nil then _G.WuzGravSmooth = true end
if _G.WuzGravCustomMove == nil then _G.WuzGravCustomMove = true end
if _G.WuzGravSeeBody == nil then _G.WuzGravSeeBody = false end
if _G.WuzGravGrabAnchored == nil then _G.WuzGravGrabAnchored = false end
if _G.WuzGravVolume == nil then _G.WuzGravVolume = 0.85 end
if _G.WuzGravMute == nil then _G.WuzGravMute = false end

local function isMobileMode()
	return UIS.TouchEnabled or (_G.WuzGravMobile == true)
end

local CAM_PRE_STEP_NAME = "WuzGrav_CamPre"
local RENDER_STEP_NAME = "WuzGrav_FPSRender"

-------------------------------------------------------------------
-- THEMES & ARTICULATED HEV OPERATOR + GRAVITY GUN GEOMETRY
-------------------------------------------------------------------
local THEMES = {
	{
		name = "Black Mesa HEV (Zero-Point Amber)",
		armor = Color3.fromRGB(214, 118, 28), frame = Color3.fromRGB(48, 52, 60),
		trim = Color3.fromRGB(162, 168, 178), piston = Color3.fromRGB(122, 130, 144),
		glow = Color3.fromRGB(255, 146, 28), core = Color3.fromRGB(255, 224, 138),
		gearDark = Color3.fromRGB(26, 28, 34), gearCloth = Color3.fromRGB(44, 48, 56),
		gearArmor = Color3.fromRGB(184, 96, 24), gearAccent = Color3.fromRGB(82, 88, 100),
		visor = Color3.fromRGB(255, 154, 42), optic = Color3.fromRGB(44, 72, 92),
	},
	{
		name = "Citadel Overcharge (Cobalt)",
		armor = Color3.fromRGB(40, 56, 82), frame = Color3.fromRGB(32, 38, 48),
		trim = Color3.fromRGB(128, 168, 220), piston = Color3.fromRGB(142, 160, 186),
		glow = Color3.fromRGB(48, 212, 255), core = Color3.fromRGB(214, 248, 255),
		gearDark = Color3.fromRGB(22, 26, 34), gearCloth = Color3.fromRGB(36, 44, 58),
		gearArmor = Color3.fromRGB(52, 74, 108), gearAccent = Color3.fromRGB(92, 128, 176),
		visor = Color3.fromRGB(56, 220, 255), optic = Color3.fromRGB(32, 86, 118),
	},
	{
		name = "Combine Elite (Arctic)",
		armor = Color3.fromRGB(224, 228, 234), frame = Color3.fromRGB(42, 46, 54),
		trim = Color3.fromRGB(152, 158, 168), piston = Color3.fromRGB(134, 142, 154),
		glow = Color3.fromRGB(255, 76, 68), core = Color3.fromRGB(255, 214, 184),
		gearDark = Color3.fromRGB(24, 26, 32), gearCloth = Color3.fromRGB(178, 186, 198),
		gearArmor = Color3.fromRGB(210, 216, 226), gearAccent = Color3.fromRGB(96, 104, 118),
		visor = Color3.fromRGB(255, 64, 58), optic = Color3.fromRGB(68, 32, 36),
	},
	{
		name = "Xen Bio-Hazard (Emerald)",
		armor = Color3.fromRGB(54, 72, 52), frame = Color3.fromRGB(30, 34, 32),
		trim = Color3.fromRGB(134, 146, 132), piston = Color3.fromRGB(108, 118, 112),
		glow = Color3.fromRGB(82, 255, 118), core = Color3.fromRGB(212, 255, 198),
		gearDark = Color3.fromRGB(22, 26, 24), gearCloth = Color3.fromRGB(46, 56, 48),
		gearArmor = Color3.fromRGB(64, 86, 58), gearAccent = Color3.fromRGB(92, 114, 86),
		visor = Color3.fromRGB(88, 255, 124), optic = Color3.fromRGB(28, 84, 54),
	},
	{
		name = "Dark Matter (Obsidian)",
		armor = Color3.fromRGB(28, 26, 36), frame = Color3.fromRGB(48, 42, 66),
		trim = Color3.fromRGB(148, 96, 214), piston = Color3.fromRGB(146, 140, 172),
		glow = Color3.fromRGB(204, 72, 255), core = Color3.fromRGB(242, 206, 255),
		gearDark = Color3.fromRGB(20, 18, 26), gearCloth = Color3.fromRGB(40, 36, 56),
		gearArmor = Color3.fromRGB(36, 32, 48), gearAccent = Color3.fromRGB(108, 72, 158),
		visor = Color3.fromRGB(208, 76, 255), optic = Color3.fromRGB(56, 36, 92),
	},
}

local CFG = {
	themeIdx = 1, baseFOV = 74, equipTime = 0.44, holsterTime = 0.36, inspectTime = 2.60,
	thirdPersonZoom = 11.0, zoomOutTime = 0.32,
	batchSize = 64, maxInflightBatches = 5, sendTick = 0.022, armStyle = "glove",
	holdDistMin = 5.5, holdDistMax = 28.0, grabRange = 80.0, grabRangeSuper = 125.0,
	puntSpeed = 140.0, puntSpeedSuper = 225.0, blastRange = 24.0,
	runSpeed = 21.0, walkSpeed = 11.0, crouchSpeed = 9.5,
	groundAccel = 14.0, groundFriction = 9.0, stopSpeed = 6.5, airAccel = 16.5, airWishCap = 12.5,
}

local STATE = {
	alive = true, epoch = 0, blocks = {}, connections = {}, cachedTool = nil, cachedEndpoint = nil,
	checkedBackpack = false, mustEquipTool = false, nextAutoEquipAt = 0, unsupportedShapes = {},
	savedBToolsGuis = {}, inFlightBatches = 0, lastSendAt = 0, avgRTT = 0,
	sentParts = 0, sentBatches = 0, rejectCount = 0,
}

local CTRL = {
	equipped = false, transition = nil, transAlpha = 0, equipSettle = 0,
	superMode = false, beamHold = false, beamToggle = false, beamAlpha = 0,
	rotatingHeld = false, inspecting = false, inspectTimer = 0,
	blastTimer = 0, blastDuration = 0.14, blastSeed = 0, blastOrigin = Vector3.zero, blastDir = Vector3.zAxis,
	clawSnap = 0, slideRecoil = 0,
	holdDist = 11.0, held = nil, launched = {},
	recoilPos = Vector3.zero, recoilRot = Vector3.zero,
	camKickPitch = 0, camKickYaw = 0, camKickRoll = 0, fovKick = 0,
	camHasOffset = false, camAppliedRot = CFrame.identity, camLastLook = nil, camLastUp = nil,
	swayYaw = 0, swayPitch = 0, prevCamLook = nil, timeAcc = 0,
	lastMuzzleCF = nil, lastMuzzlePos = nil, lastCorePos = nil,
	clawTips = { Vector3.zero, Vector3.zero, Vector3.zero },
	hitMarkerTimer = 0, hitMarkerSuper = false, statusBanner = "", statusBannerAt = 0,
	walking = false, crouchHold = false, crouchToggle = false, crouching = false,
	crouchAlpha = 0, leanAlpha = 0, touchLean = 0,
	jumpBuffer = 0, wasInAir = false, inAir = false,
	inAirAlpha = 0, airVelYSmooth = 0, landDip = 0,
	moveVelXZ = Vector3.zero, localFwdSmooth = 0, localStrafeSmooth = 0,
	gaitPhase = 0, gaitAmp = 0, lastStepIdx = -999, wallStuckTimer = 0, lowerYaw = nil,
	rayParams = nil, rayDirty = true, lastLocalAimCF = nil,
	controlModule = nil, controlChecked = false,
	moveRestored = true, savedWalkSpeed = nil, savedJumpPower = nil, savedJumpHeight = nil,
	savedUseJumpPower = nil, savedAutoRotate = nil, savedCamOffset = nil, savedDefaultSounds = {},
	camRestored = true, savedCamMode = nil, savedMinZoom = nil, savedMaxZoom = nil,
	savedZoomDist = nil, zoomOutActive = false, zoomOutAlpha = 0, zoomOutTarget = 11.0,
	savedFOV = nil, savedMouseIcon = nil, savedSens = nil,
	savedRealProps = {}, charDescConn = nil,
	serverBodyHidden = nil, bodyMaterialBusy = false, bodyMaterialNextAt = 0,
}

local V, C = Vector3.new, CFrame.new
local function degCF(x, y, z, rx, ry, rz)
	return C(x or 0, y or 0, z or 0) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
end
local function cylCF(axis, x, y, z, rx, ry, rz)
	local a = (axis == "Y") and CFrame.Angles(0, 0, math.rad(90))
		or ((axis == "Z") and CFrame.Angles(0, math.rad(90), 0) or CFrame.identity)
	return degCF(x, y, z, rx, ry, rz) * a
end

local ARM_UPPER_LEN, ARM_FORE_LEN, LEG_THIGH_LEN, LEG_SHIN_LEN = 1.18, 1.20, 1.22, 1.20

local MODEL_SPEC = {}
do
	local function M(bone, name, shape, cf, sz, role, prio, flags)
		flags = flags or ""
		MODEL_SPEC[#MODEL_SPEC + 1] = {
			bone = bone, name = name, shape = shape, localCF = cf, localSize = sz, role = role, prio = prio,
			isBody = string.find(flags, "B", 1, true) ~= nil,
			isHead = string.find(flags, "H", 1, true) ~= nil,
			isArm  = string.find(flags, "A", 1, true) ~= nil,
			fxType = string.match(flags, "FX:([%w_]+)"),
		}
	end

	-- Pelvis & Belt (5)
	M("Pelvis", "PelvisCore", "Normal", degCF(0, 0.04, 0), V(1.30, 0.44, 0.78), "gearCloth", 4, "B")
	M("Pelvis", "PelvisGroin", "Wedge", degCF(0, -0.22, -0.10, 0, 180, 180), V(0.56, 0.30, 0.50), "gearDark", 3, "B")
	M("Pelvis", "TacticalBelt", "Normal", degCF(0, 0.22, 0), V(1.42, 0.16, 0.90), "gearDark", 4, "B")
	M("Pelvis", "BeltBuckle", "Normal", degCF(0, 0.22, -0.46), V(0.30, 0.20, 0.08), "trim", 3, "B")
	M("Pelvis", "BatteryHipPack", "Normal", degCF(-0.75, 0.16, 0.04), V(0.22, 0.38, 0.44), "gearArmor", 3, "B")

	-- HEV / Tactical Operator Torso (15)
	M("Torso", "WaistCore", "Normal", degCF(0, 0.24, 0), V(1.22, 0.44, 0.72), "gearCloth", 5, "B")
	M("Torso", "AbPlate1", "Normal", degCF(0, 0.22, -0.38, 6, 0, 0), V(0.86, 0.16, 0.10), "gearDark", 4, "B")
	M("Torso", "AbPlate2", "Normal", degCF(0, 0.40, -0.40, 4, 0, 0), V(0.96, 0.16, 0.12), "gearArmor", 4, "B")
	M("Torso", "ChestCore", "Normal", degCF(0, 0.74, 0), V(1.50, 0.68, 0.86), "gearCloth", 5, "B")
	M("Torso", "HEVChestPlate", "Normal", degCF(0, 0.76, -0.43), V(1.26, 0.62, 0.16), "gearArmor", 5, "B")
	M("Torso", "HEVChestSlope", "Wedge", degCF(0, 1.08, -0.42, 0, 180, 0), V(1.10, 0.14, 0.16), "gearArmor", 4, "B")
	M("Torso", "HEVChestBezel", "Cylinder", cylCF("Z", 0, 0.80, -0.49), V(0.08, 0.34, 0.34), "frame", 4, "B")
	M("Torso", "HEVChestEmblem", "Cylinder", cylCF("Z", 0, 0.80, -0.51), V(0.06, 0.22, 0.22), "glow", 4, "B")
	M("Torso", "HEVCollarL", "Wedge", degCF(-0.56, 1.12, 0.02, 0, 90, 0), V(0.60, 0.20, 0.36), "gearArmor", 3, "B")
	M("Torso", "HEVCollarR", "Wedge", degCF(0.56, 1.12, 0.02, 0, -90, 0), V(0.60, 0.20, 0.36), "gearArmor", 3, "B")
	M("Torso", "PauldronL", "Normal", degCF(-0.90, 0.96, 0, 0, 0, 16), V(0.34, 0.36, 0.66), "gearArmor", 4, "B")
	M("Torso", "PauldronR", "Normal", degCF(0.90, 0.96, 0, 0, 0, -16), V(0.34, 0.36, 0.66), "gearArmor", 4, "B")
	M("Torso", "HEVPowerPack", "Normal", degCF(0, 0.72, 0.50), V(0.94, 0.80, 0.28), "frame", 4, "B")
	M("Torso", "HEVCellL", "Cylinder", cylCF("Y", -0.28, 0.72, 0.62), V(0.66, 0.22, 0.22), "piston", 3, "B")
	M("Torso", "HEVChargeStrip", "Normal", degCF(0, 0.74, 0.65), V(0.14, 0.56, 0.06), "glow", 3, "B")

	-- Helmet & Visor Head (10)
	M("Head", "Neck", "Cylinder", cylCF("Y", 0, -0.34, 0.02), V(0.34, 0.38, 0.38), "gearDark", 4, "BH")
	M("Head", "HelmetCore", "Ball", degCF(0, 0.06, 0.02), V(0.92, 0.94, 0.96), "gearDark", 5, "BH")
	M("Head", "HelmetDome", "Ball", degCF(0, 0.16, 0.04), V(1.02, 0.86, 1.04), "gearArmor", 5, "BH")
	M("Head", "HelmetCrest", "Normal", degCF(0, 0.54, 0.04), V(0.20, 0.14, 0.76), "frame", 3, "BH")
	M("Head", "HelmetBrow", "Normal", degCF(0, 0.24, -0.44, -14, 0, 0), V(0.86, 0.16, 0.16), "frame", 4, "BH")
	M("Head", "VisorPlate", "Normal", degCF(0, 0.08, -0.46, 6, 0, 0), V(0.76, 0.22, 0.12), "visor", 5, "BH")
	M("Head", "RespiratorMask", "Wedge", degCF(0, -0.14, -0.44, 0, 180, 180), V(0.56, 0.26, 0.22), "frame", 4, "BH")
	M("Head", "HeadsetL", "Cylinder", cylCF("X", -0.52, 0.06, 0.02), V(0.12, 0.34, 0.34), "gearDark", 3, "BH")
	M("Head", "HeadsetR", "Cylinder", cylCF("X", 0.52, 0.06, 0.02), V(0.12, 0.34, 0.34), "gearDark", 3, "BH")
	M("Head", "CommsAntenna", "Cylinder", cylCF("Y", -0.54, 0.34, 0.12, -10, 0, 0), V(0.46, 0.04, 0.04), "trim", 3, "BH")

	-- Legs & Boots (16)
	for _, s in ipairs({ { "L", -1 }, { "R", 1 } }) do
		local id, sg = s[1], s[2]
		local thBone, shBone, ftBone = "Thigh" .. id, "Shin" .. id, "Foot" .. id
		M(thBone, "Thigh" .. id .. "_Upper", "Normal", degCF(0, 0, -0.60), V(0.56, 0.56, 1.18), "gearCloth", 4, "B")
		M(thBone, "Thigh" .. id .. "_Armor", "Normal", degCF(sg * 0.24, 0, -0.56), V(0.14, 0.44, 0.72), "gearArmor", 3, "B")
		M(thBone, "KneePad" .. id, "Normal", degCF(0, 0.25, -1.16, 10, 0, 0), V(0.38, 0.16, 0.30), "gearDark", 3, "B")
		M(shBone, "Shin" .. id .. "_Lower", "Normal", degCF(0, 0, -0.60), V(0.46, 0.46, 1.18), "gearCloth", 4, "B")
		M(shBone, "Shin" .. id .. "_Greave", "Normal", degCF(0, 0.18, -0.58), V(0.38, 0.14, 0.80), "gearArmor", 3, "B")
		M(ftBone, "Boot" .. id .. "_Main", "Normal", degCF(0, 0.06, -0.18), V(0.46, 0.28, 0.66), "gearDark", 4, "B")
		M(ftBone, "Boot" .. id .. "_Sole", "Normal", degCF(0, -0.09, -0.26), V(0.48, 0.08, 0.82), "frame", 3, "B")
		M(ftBone, "Boot" .. id .. "_Toe", "Wedge", degCF(0, 0.03, -0.56, 0, 180, 0), V(0.42, 0.20, 0.20), "gearDark", 3, "B")
	end

	-- Articulated Arms & HEV Gauntlets (20)
	for _, s in ipairs({ { "L", -1 }, { "R", 1 } }) do
		local id, sg = s[1], s[2]
		local upBone, foBone, hdBone = "UpperArm" .. id, "Forearm" .. id, "Hand" .. id
		local slRole = "sleeve" .. id
		M(upBone, "UpperArm" .. id .. "_Core", "Normal", degCF(0, 0, -0.58), V(0.44, 0.44, 1.16), slRole, 5, "BA")
		M(upBone, "UpperArm" .. id .. "_Armor", "Normal", degCF(sg * 0.19, 0, -0.54), V(0.14, 0.36, 0.66), "gearArmor", 4, "BA")
		M(upBone, "Elbow" .. id, "Ball", degCF(0, -0.06, -1.18), V(0.44, 0.44, 0.44), "gearDark", 4, "BA")
		M(foBone, "Forearm" .. id .. "_Core", "Normal", degCF(0, 0, -0.58), V(0.38, 0.38, 1.16), slRole, 6, "BA")
		M(foBone, "Forearm" .. id .. "_Gauntlet", "Normal", degCF(sg * 0.14, 0.06, -0.62), V(0.14, 0.32, 0.80), "gearArmor", 5, "BA")
		M(foBone, "WristStrip" .. id, "Normal", degCF(0, 0.20, -0.94), V(0.16, 0.05, 0.24), "glow", 6, "BA")
		M(hdBone, "Hand" .. id .. "_Palm", "Normal", degCF(0, 0, -0.10), V(0.14, 0.26, 0.26), "glove", 6, "BA")
		M(hdBone, "Hand" .. id .. "_Knuckle", "Normal", degCF(sg * 0.05, 0.06, -0.18), V(0.08, 0.24, 0.14), "gearArmor", 5, "BA")
		M(hdBone, "Hand" .. id .. "_Fingers", "Normal", degCF(sg * 0.04, -0.01, -0.25, 0, sg * 12, 0), V(0.14, 0.22, 0.16), "glove", 5, "BA")
		M(hdBone, "Hand" .. id .. "_Thumb", "Normal", degCF(-sg * 0.06, 0.12, -0.14, -22, 0, 0), V(0.08, 0.09, 0.18), "glove", 5, "BA")
	end

	-- Zero-Point Energy Field Manipulator (Gun Bone — 38 detailed parts)
	M("Gun", "GunGrip", "Normal", degCF(0, -0.32, 0.56, 20, 0, 0), V(0.15, 0.44, 0.20), "gearDark", 7, "")
	M("Gun", "GunTriggerGuard", "Normal", degCF(0, -0.28, 0.38), V(0.06, 0.04, 0.22), "frame", 6, "")
	M("Gun", "GunTrigger", "Normal", degCF(0, -0.20, 0.42, 18, 0, 0), V(0.04, 0.12, 0.05), "trim", 6, "")
	M("Gun", "GunStockButt", "Normal", degCF(0, -0.06, 0.92), V(0.28, 0.42, 0.14), "gearDark", 7, "")
	M("Gun", "GunStockBody", "Normal", degCF(0, -0.04, 0.72), V(0.32, 0.36, 0.36), "frame", 7, "")
	M("Gun", "GunStockCheek", "Normal", degCF(0, 0.16, 0.74, -8, 0, 0), V(0.24, 0.12, 0.34), "armor", 6, "")
	M("Gun", "GunBatteryPack", "Normal", degCF(0, -0.26, 0.76), V(0.26, 0.22, 0.32), "armor", 6, "")

	M("Gun", "GunBodyMain", "Cylinder", cylCF("Z", 0, 0, 0.12), V(0.92, 0.54, 0.54), "frame", 8, "")
	M("Gun", "GunRearCollar", "Cylinder", cylCF("Z", 0, 0, 0.54), V(0.14, 0.60, 0.60), "piston", 7, "")
	M("Gun", "GunFrontCollar", "Cylinder", cylCF("Z", 0, 0, -0.32), V(0.16, 0.62, 0.62), "piston", 8, "")
	M("Gun", "GunArmorTop", "Normal", degCF(0, 0.25, 0.12), V(0.40, 0.15, 0.86), "armor", 7, "")
	M("Gun", "GunArmorTopBevel", "Normal", degCF(0, 0.34, 0.12), V(0.26, 0.08, 0.72), "frame", 7, "")
	M("Gun", "GunArmorBot", "Normal", degCF(0, -0.25, 0.14), V(0.36, 0.14, 0.82), "armor", 7, "")
	M("Gun", "GunTopArchRear", "Normal", degCF(0, 0.46, 0.50, -28, 0, 0), V(0.12, 0.28, 0.12), "trim", 6, "")
	M("Gun", "GunTopArchBar", "Normal", degCF(0, 0.58, 0.14), V(0.14, 0.11, 0.60), "trim", 6, "")
	M("Gun", "GunTopArchFront", "Normal", degCF(0, 0.46, -0.22, 28, 0, 0), V(0.12, 0.28, 0.12), "trim", 6, "")
	M("Gun", "GunDorsalConduit", "Cylinder", cylCF("Z", 0, 0.38, 0.14), V(0.68, 0.08, 0.08), "glow", 7, "")

	M("Gun", "GunChargeCell1", "Normal", degCF(-0.15, 0.35, 0.32), V(0.06, 0.06, 0.12), "glow", 7, "")
	M("Gun", "GunChargeCell2", "Normal", degCF(-0.15, 0.35, 0.14), V(0.06, 0.06, 0.12), "glow", 7, "")
	M("Gun", "GunChargeCell3", "Normal", degCF(-0.15, 0.35, -0.04), V(0.06, 0.06, 0.12), "glow", 7, "")

	for k, zOff in ipairs({ 0.30, 0.12, -0.06 }) do
		M("Gun", "GunHeatSinkL" .. k, "Normal", degCF(-0.29, 0.14, zOff, 0, 0, 14), V(0.08, 0.16, 0.07), "trim", 6, "")
		M("Gun", "GunHeatSinkR" .. k, "Normal", degCF(0.29, 0.14, zOff, 0, 0, -14), V(0.08, 0.16, 0.07), "trim", 6, "")
	end
	M("Gun", "GunSideTubeL", "Cylinder", cylCF("Z", -0.30, -0.04, -0.02), V(0.62, 0.08, 0.08), "glow", 7, "")
	M("Gun", "GunSideTubeR", "Cylinder", cylCF("Z", 0.30, -0.04, -0.02), V(0.62, 0.08, 0.08), "glow", 7, "")
	M("Gun", "GunGaugeBezel", "Cylinder", cylCF("X", -0.31, 0.10, 0.44), V(0.06, 0.22, 0.22), "trim", 6, "")
	M("Gun", "GunGaugeFace", "Cylinder", cylCF("X", -0.33, 0.10, 0.44), V(0.04, 0.15, 0.15), "core", 7, "")
	M("Gun", "GunSideRailL", "Normal", degCF(-0.32, -0.04, -0.46), V(0.09, 0.11, 0.88), "piston", 7, "")
	M("Gun", "GunSideRailR", "Normal", degCF(0.32, -0.04, -0.46), V(0.09, 0.11, 0.88), "piston", 7, "")

	M("Gun", "GunFrontMount", "Normal", degCF(-0.22, -0.20, -0.16, 0, 0, -28), V(0.18, 0.12, 0.22), "frame", 6, "")
	M("Gun", "GunFrontHandle", "Normal", degCF(-0.32, -0.32, -0.16, 10, 0, -24), V(0.13, 0.34, 0.15), "gearDark", 7, "")

	M("Gun", "GunChamberRearPlate", "Cylinder", cylCF("Z", 0, 0, -0.40), V(0.08, 0.54, 0.54), "piston", 7, "")
	M("Gun", "GunCageGlass", "Cylinder", cylCF("Z", 0, 0, -0.68), V(0.56, 0.46, 0.46), "optic", 7, "")
	M("Gun", "GunMuzzleRing", "Cylinder", cylCF("Z", 0, 0, -1.00), V(0.18, 0.64, 0.64), "piston", 8, "")
	M("Gun", "GunMuzzleLip", "Cylinder", cylCF("Z", 0, 0, -1.10), V(0.10, 0.48, 0.48), "trim", 8, "")
	M("Gun", "GunEmitterNozzle", "Cylinder", cylCF("Z", 0, 0, -1.14), V(0.10, 0.30, 0.30), "glow", 8, "")

	for _, ang in ipairs({ 0, 120, 240 }) do
		local r = math.rad(ang)
		local sx, sy = math.sin(r) * 0.28, math.cos(r) * 0.28
		M("Gun", "GunStrut_" .. ang, "Normal", degCF(sx, sy, -0.68, 0, 0, -ang), V(0.10, 0.10, 0.68), "trim", 7, "")
		M("Gun", "GunFin_" .. ang, "Normal", degCF(sx * 1.15, sy * 1.15, 0.08, 0, 0, -ang), V(0.08, 0.14, 0.64), "armor", 6, "")
		M("Gun", "GunCoil_" .. ang, "Normal", degCF(sx * 1.06, sy * 1.06, -0.68, 0, 0, -ang), V(0.12, 0.05, 0.18), "glow", 7, "")
	end

	-- Multi-Part Gyroscopic Core (Core Bone — 4 parts)
	M("Core", "CoreCrystal", "Ball", degCF(0, 0, 0), V(0.24, 0.24, 0.24), "core", 8, "")
	M("Core", "CoreShard", "Normal", degCF(0, 0, 0, 45, 45, 0), V(0.26, 0.26, 0.26), "glow", 8, "")
	M("Core", "CoreGimbal1", "Cylinder", cylCF("Y", 0, 0, 0, 25, 0, 0), V(0.04, 0.40, 0.40), "trim", 7, "")
	M("Core", "CoreGimbal2", "Cylinder", cylCF("X", 0, 0, 0, 0, 0, 35), V(0.04, 0.34, 0.34), "glow", 7, "")

	-- 3 Heavy Articulated Mechanical Gravity Claws (6 parts each = 18)
	for i = 1, 3 do
		local cb = "Claw" .. i
		M(cb, cb .. "_Knuckle", "Cylinder", cylCF("X", 0, 0.02, -0.02), V(0.14, 0.14, 0.14), "frame", 8, "")
		M(cb, cb .. "_Base", "Normal", degCF(0, 0.04, -0.18, -12, 0, 0), V(0.13, 0.12, 0.30), "trim", 8, "")
		M(cb, cb .. "_Armor", "Normal", degCF(0, 0.11, -0.22, -16, 0, 0), V(0.15, 0.06, 0.24), "armor", 7, "")
		M(cb, cb .. "_Prong", "Normal", degCF(0, -0.04, -0.44, 24, 0, 0), V(0.09, 0.10, 0.36), "piston", 8, "")
		M(cb, cb .. "_Rail", "Normal", degCF(0, -0.09, -0.44, 24, 0, 0), V(0.04, 0.04, 0.32), "glow", 8, "")
		M(cb, cb .. "_Tip", "Ball", degCF(0, -0.12, -0.60), V(0.11, 0.11, 0.11), "glow", 8, "")
	end

	-- Sleek, Restrained 3D Procedural FX (10 parts: 3x2 thin plasma filaments + tight muzzle core + 3 prong-flash streaks)
	for c = 1, 3 do
		for s = 1, 2 do
			M("FX", string.format("FX_Arc_%d_%d", c, s), "Cylinder", cylCF("Z", 0, 0, 0), V(0.14, 0.03, 0.03), (s == 2) and "core" or "glow", 9, string.format("FX:arc_%d_%d", c, s))
		end
	end
	M("FX", "FX_BlastCore", "Ball", degCF(0, 0, 0), V(0.14, 0.14, 0.14), "core", 9, "FX:blast_core")
	for k = 1, 3 do
		M("FX", "FX_Spark" .. k, "Cylinder", cylCF("Z", 0, 0, 0), V(0.18, 0.03, 0.03), (k == 2) and "core" or "glow", 9, "FX:spark_" .. k)
	end
end
local TOTAL = #MODEL_SPEC

-------------------------------------------------------------------
-- SYNTHESIZED ZERO-POINT WAV SFX ENGINE + FALLBACK BANKS
-------------------------------------------------------------------
local SFX = {
	mode = _G.WuzGravSoundMode or "synth",
	folder = nil, sounds = {}, synthAssets = {},
	roblox = {
		pickup = "rbxassetid://12221967", hold = "rbxasset://sounds/electronicpingshort.mp3",
		drop = "rbxasset://sounds/switch.mp3", punt = "rbxassetid://1112730119",
		dry_blast = "rbxasset://sounds/swordslash.mp3", super_on = "rbxassetid://4817809188",
		super_off = "rbxasset://sounds/clickfast.mp3", claw = "rbxasset://sounds/snap.mp3",
		equip = "rbxasset://sounds/unsheath.mp3", holster = "rbxasset://sounds/SWITCH3.mp3",
		step = "rbxasset://sounds/action_footsteps_plastic.mp3", land = "rbxasset://sounds/action_jump_land.mp3",
	},
	classic = {
		pickup = "rbxasset://sounds/electronicpingshort.mp3", hold = "rbxasset://sounds/clickfast.mp3",
		drop = "rbxasset://sounds/switch.mp3", punt = "rbxasset://sounds/collide.mp3",
		dry_blast = "rbxasset://sounds/swordslash.mp3", super_on = "rbxasset://sounds/flashbulb.mp3",
		super_off = "rbxasset://sounds/button.mp3", claw = "rbxasset://sounds/snap.mp3",
		equip = "rbxasset://sounds/unsheath.mp3", holster = "rbxasset://sounds/SWITCH3.mp3",
		step = "rbxasset://sounds/action_footsteps_plastic.mp3", land = "rbxasset://sounds/action_jump_land.mp3",
	},
}

local function writeWAV(path, dur, sampleFn)
	local sr = 22050
	local n = math.floor(sr * dur)
	local dataLen = n * 2
	local fileLen = 44 + dataLen
	local u16 = function(x) return string.char(x % 256, math.floor(x / 256) % 256) end
	local u32 = function(x) return string.char(x % 256, math.floor(x / 256) % 256, math.floor(x / 65536) % 256, math.floor(x / 16777216) % 256) end
	local hdr = "RIFF" .. u32(fileLen - 8) .. "WAVEfmt " .. u32(16) .. u16(1) .. u16(1) .. u32(sr) .. u32(sr * 2) .. u16(2) .. u16(16) .. "data" .. u32(dataLen)
	local bufCreate = buffer and buffer.create
	if bufCreate then
		local b = bufCreate(fileLen)
		buffer.writestring(b, 0, hdr, 44)
		for i = 0, n - 1 do
			local v = math.clamp(sampleFn(i / sr, i / math.max(1, n - 1)), -1, 1)
			buffer.writei16(b, 44 + i * 2, math.floor(v * 32767))
		end
		writefile(path, buffer.tostring(b))
	else
		local out = { hdr }
		for i = 0, n - 1 do
			local s = math.floor(math.clamp(sampleFn(i / sr, i / math.max(1, n - 1)), -1, 1) * 32767)
			if s < 0 then s += 65536 end
			out[#out + 1] = string.char(s % 256, math.floor(s / 256))
		end
		writefile(path, table.concat(out))
	end
end

local function initSounds()
	local old = SoundService:FindFirstChild("WuzGrav_SFX")
	if old then pcall(function() old:Destroy() end) end
	SFX.folder = Instance.new("Folder")
	SFX.folder.Name = "WuzGrav_SFX"
	SFX.folder.Parent = SoundService
	SFX.sounds, SFX.synthAssets = {}, {}

	local canSynth = (type(writefile) == "function") and (type(getcustomasset or getsynasset) == "function")
	if canSynth then
		local getAsset = getcustomasset or getsynasset
		pcall(function()
			if makefolder and (not isfolder or not isfolder("WuzGravSFX")) then makefolder("WuzGravSFX") end
			local p1, p2, s = 0, 0, 12345
			local function n01() s = (s * 1664525 + 1013904223) % 4294967296; return (s / 2147483648) - 1 end
			local specs = {
				pickup = { 0.30, function(t, u)
					local f = 140 + 420 * (u ^ 0.7)
					p1 += f / 22050
					local snap = (t < 0.03) and (n01() * 0.45) or 0
					return math.tanh((math.sin(p1 * 6.283) * 0.65 + math.sin(p1 * 12.566) * 0.35 + snap) * (1 - u ^ 1.8) * 1.6) * 0.82
				end },
				hold = { 0.24, function(t, u)
					p1 += (95 + 18 * math.sin(u * 6.283)) / 22050
					return math.sin(p1 * 6.283) * 0.28 * math.sin(u * math.pi)
				end },
				drop = { 0.22, function(t, u)
					p1 += (380 - 270 * u) / 22050
					local clack = (t < 0.025) and (n01() * 0.35) or 0
					return (math.sin(p1 * 6.283) * 0.55 + clack) * (1 - u) * 0.75
				end },
				punt = { 0.52, function(t, u)
					p1 += (165 * math.exp(-t * 14) + 38) / 22050
					p2 += (880 * math.exp(-t * 9) + 180) / 22050
					local boom = math.sin(p1 * 6.283) * math.exp(-t * 6.5) * 1.6
					local zap = math.sin(p2 * 6.283 + math.sin(t * 240) * 1.4) * math.exp(-t * 11) * 0.8
					local air = n01() * math.exp(-t * 13) * 0.65
					return math.tanh((boom + zap + air) * 1.45) * 0.92
				end },
				dry_blast = { 0.26, function(t, u)
					p1 += (140 * math.exp(-t * 18) + 46) / 22050
					local thump = math.sin(p1 * 6.283) * math.exp(-t * 12) * 1.1
					local air = n01() * math.exp(-t * 15) * 0.5
					return math.tanh((thump + air) * 1.2) * 0.8
				end },
				super_on = { 0.45, function(t, u)
					p1 += (180 + 680 * u) / 22050
					p2 += (360 + 920 * (u ^ 1.3)) / 22050
					return math.tanh((math.sin(p1 * 6.283) * 0.55 + math.sin(p2 * 6.283) * 0.45) * math.sin(u * math.pi) * 1.5) * 0.85
				end },
				super_off = { 0.30, function(t, u)
					p1 += (620 - 480 * u) / 22050
					return (math.sin(p1 * 6.283) * 0.6 + math.sin(p1 * 3.141) * 0.4) * (1 - u) * 0.72
				end },
				claw = { 0.08, function(t) p1 += 720 / 22050; return (math.sin(p1 * 6.283) + n01() * 0.4) * math.exp(-t * 48) * 0.7 end },
				equip = { 0.16, function(t) p1 += (240 + 280 * t) / 22050; return (math.sin(p1 * 6.283) * 0.4 + n01() * 0.45) * math.exp(-t * 18) * 0.72 end },
				holster = { 0.14, function(t) p1 += 180 / 22050; return (math.sin(p1 * 6.283) * 0.35 + n01() * 0.55) * math.exp(-t * 22) * 0.65 end },
				step = { 0.09, function(t) p1 += (108 * math.exp(-t * 24) + 46) / 22050; return (math.sin(p1 * 6.283) * 0.65 + n01() * 0.42) * math.exp(-t * 36) * 0.68 end },
				land = { 0.18, function(t) p1 += (95 * math.exp(-t * 18) + 38) / 22050; return (math.sin(p1 * 6.283) * 0.8 + n01() * 0.55) * math.exp(-t * 19) * 0.88 end },
			}
			for name, sp in pairs(specs) do
				p1, p2 = 0, 0
				local fpath = "WuzGravSFX/WuzGrav_" .. name .. ".wav"
				writeWAV(fpath, sp[1], sp[2])
				SFX.synthAssets[name] = getAsset(fpath)
			end
		end)
	end
	if SFX.mode == "synth" and not next(SFX.synthAssets) then SFX.mode = "roblox" end
	_G.WuzGravSoundMode = SFX.mode
end

local function playSFX(name, volMul, pitch)
	if not STATE.alive or _G.WuzGravMute or not SFX.folder then return end
	local bank = (SFX.mode == "synth") and SFX.synthAssets or ((SFX.mode == "classic") and SFX.classic or SFX.roblox)
	local id = bank[name] or SFX.roblox[name]
	if not id then return end
	local snd = SFX.sounds[name]
	if not snd or not snd.Parent then
		snd = Instance.new("Sound")
		snd.Name = name
		snd.Parent = SFX.folder
		SFX.sounds[name] = snd
	end
	if snd.SoundId ~= id then snd.SoundId = id end
	local baseVol = (name == "punt") and 0.95 or ((name == "step") and 0.34 or 0.68)
	snd.Volume = math.clamp(baseVol * (volMul or 1) * (tonumber(_G.WuzGravVolume) or 0.85), 0, 2)
	snd.PlaybackSpeed = pitch or 1.0
	snd:Play()
end

-------------------------------------------------------------------
-- CHARACTER, F3X ENDPOINT & RIG BUILDER
-------------------------------------------------------------------
local function getChar() return plr.Character end

local function getCharParts(c)
	if not c then return nil end
	local torso = c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso")
	local hrp = c:FindFirstChild("HumanoidRootPart")
	local hum = c:FindFirstChildOfClass("Humanoid")
	local head = c:FindFirstChild("Head")
	local realParts, realVisuals = {}, {}
	for _, d in ipairs(c:GetDescendants()) do
		if d.Name ~= "WuzGrav" and d.Name ~= "WuzSniper" then
			if d:IsA("BasePart") and d ~= hrp then
				realParts[#realParts + 1] = d
			elseif d:IsA("Decal") or d:IsA("Texture") then
				realVisuals[#realVisuals + 1] = { obj = d, kind = "trans" }
			elseif d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Light") then
				realVisuals[#realVisuals + 1] = { obj = d, kind = "enabled" }
			end
		end
	end
	return { torso = torso, hrp = hrp, hum = hum, head = head, realParts = realParts, realVisuals = realVisuals }
end

local function refreshRayParams()
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.RespectCanCollide, rp.IgnoreWater = false, true
	local ex = {}
	if getChar() then ex[#ex + 1] = getChar() end
	for i = 1, TOTAL do
		local b = STATE.blocks[i]
		if b and b.part and b.part.Parent then ex[#ex + 1] = b.part end
	end
	rp.FilterDescendantsInstances = ex
	CTRL.rayParams = rp
	CTRL.rayDirty = false
end

local function getF3XTool()
	if STATE.cachedTool and STATE.cachedTool.Parent then return STATE.cachedTool end
	local c = getChar()
	local t = (c and c:FindFirstChild("Building Tools")) or plr.Backpack:FindFirstChild("Building Tools")
	STATE.cachedTool = t
	return t
end

local function getF3XEndpoint(allowAutoEquip)
	if STATE.cachedEndpoint and STATE.cachedEndpoint.Parent then
		if STATE.mustEquipTool and allowAutoEquip then
			local t = getF3XTool()
			local c, hum = getChar(), getChar() and getChar():FindFirstChildOfClass("Humanoid")
			if t and c and hum and t.Parent ~= c and os.clock() >= STATE.nextAutoEquipAt then
				STATE.nextAutoEquipAt = os.clock() + 0.35
				pcall(function() hum:EquipTool(t) end)
			end
		end
		return STATE.cachedEndpoint
	end
	local t = getF3XTool()
	if not t then return nil end
	local syncAPI = t:FindFirstChild("SyncAPI")
	local ep = syncAPI and syncAPI:FindFirstChild("ServerEndpoint")
	if ep then
		STATE.cachedEndpoint = ep
		if not STATE.checkedBackpack and t.Parent == plr.Backpack then
			STATE.checkedBackpack = true
			task.spawn(function()
				local ok, res = pcall(function() return ep:InvokeServer("CreatePart", "Normal", C(0, -450, 0), workspace) end)
				if ok and typeof(res) == "Instance" then
					pcall(function() ep:InvokeServer("Remove", { res }) end)
					STATE.mustEquipTool = false
				else
					STATE.mustEquipTool = true
				end
			end)
		end
	end
	return ep
end

local function suppressBToolsUI(hide)
	local pg = plr:FindFirstChildOfClass("PlayerGui")
	if not pg then return end
	if hide then
		for _, g in ipairs(pg:GetChildren()) do
			if g:IsA("ScreenGui") and g.Name ~= "WuzGrav_MobileHUD" then
				local n = string.lower(g.Name)
				if string.find(n, "btools", 1, true) or string.find(n, "f3x", 1, true) or string.find(n, "building", 1, true) then
					if STATE.savedBToolsGuis[g] == nil then STATE.savedBToolsGuis[g] = g.Enabled end
					g.Enabled = false
				end
			end
		end
	else
		for g, was in pairs(STATE.savedBToolsGuis) do
			if g and g.Parent then g.Enabled = was end
		end
		STATE.savedBToolsGuis = {}
	end
end

local function resolveBlockColor(b, th)
	if CTRL.superMode then
		if b.role == "glow" or b.role == "visor" then return Color3.fromRGB(48, 212, 255) end
		if b.role == "core" then return Color3.fromRGB(214, 248, 255) end
	end
	if b.role == "sleeveL" or b.role == "sleeveR" then
		return (CFG.armStyle == "pure") and th.armor or th.gearCloth
	elseif b.role == "glove" then
		return (CFG.armStyle == "pure") and th.frame or th.gearDark
	end
	return th[b.role] or th.frame
end

local function resolveBlockMaterial(b)
	if b.role == "glow" or b.role == "core" or b.role == "visor" then return Enum.Material.Neon, 0
	elseif b.role == "optic" then return Enum.Material.Glass, 0.28
	elseif b.role == "piston" or b.role == "trim" then return Enum.Material.Metal, 0
	elseif b.role == "gearCloth" or b.role == "sleeveL" or b.role == "sleeveR" then return Enum.Material.Fabric, 0
	elseif b.role == "gearDark" or b.role == "glove" then return Enum.Material.Plastic, 0
	else return Enum.Material.SmoothPlastic, 0 end
end

local function isFxBlockActive(b)
	if not b.fxType then return false end
	if string.sub(b.fxType, 1, 4) == "arc_" then
		return (CTRL.held ~= nil) or (CTRL.blastTimer > 0.002)
	elseif b.fxType == "blast_core" or string.sub(b.fxType, 1, 6) == "spark_" then
		return CTRL.blastTimer > 0.002
	end
	return false
end

local function desiredFxTransparency(b)
	if not isFxBlockActive(b) then return 1 end
	if b.fxType == "blast_core" then
		local u = 1 - math.clamp(CTRL.blastTimer / CTRL.blastDuration, 0, 1)
		return math.clamp(0.15 + u * 0.80, 0.15, 0.95)
	end
	return 0.14
end

local function paintAll(idx, fxOnly)
	if idx then CFG.themeIdx = ((idx - 1) % #THEMES) + 1 end
	local th = THEMES[CFG.themeIdx]
	local ep = getF3XEndpoint(false)
	local colItems, matItems = {}, {}
	for i = 1, TOTAL do
		local b = STATE.blocks[i]
		if b and b.part and b.part.Parent then
			if not fxOnly or b.role == "glow" or b.role == "core" or b.role == "visor" then
				local col = resolveBlockColor(b, th)
				local mat, wantTrans = resolveBlockMaterial(b)
				if b.fxType then wantTrans = desiredFxTransparency(b) end
				b.part.Color = col; b.part.Material = mat; b.part.Transparency = wantTrans
				b.serverTrans = wantTrans
				colItems[#colItems + 1] = { Part = b.part, Color = col, UnionColoring = false }
				if not fxOnly then matItems[#matItems + 1] = { Part = b.part, Material = mat, Transparency = wantTrans } end
			end
		end
	end
	if ep and #colItems > 0 then
		task.spawn(function()
			for i = 1, #colItems, CFG.batchSize do
				local slice = {}
				for k = i, math.min(#colItems, i + CFG.batchSize - 1) do slice[#slice + 1] = colItems[k] end
				pcall(function() ep:InvokeServer("SyncColor", slice) end)
			end
			for i = 1, #matItems, CFG.batchSize do
				local slice = {}
				for k = i, math.min(#matItems, i + CFG.batchSize - 1) do slice[#slice + 1] = matItems[k] end
				pcall(function() ep:InvokeServer("SyncMaterial", slice) end)
			end
		end)
	end
end

local function calibrateAll(ep)
	local colItems, ancItems, rszItems = {}, {}, {}
	for i = 1, TOTAL do
		local b = STATE.blocks[i]
		if b and b.part and b.part.Parent then
			b.part.CanCollide = false; b.part.CanQuery = false; b.part.CanTouch = false; b.part.CastShadow = false
			colItems[#colItems + 1] = { Part = b.part, CanCollide = false }
			if not b.part.Anchored then ancItems[#ancItems + 1] = { Part = b.part, Anchored = true } end
			if (b.part.Size - b.localSize).Magnitude > 0.03 then rszItems[#rszItems + 1] = { Part = b.part, Size = b.localSize, CFrame = b.part.CFrame } end
		end
	end
	for i = 1, #colItems, CFG.batchSize do local s = {}; for k = i, math.min(#colItems, i + CFG.batchSize - 1) do s[#s + 1] = colItems[k] end; pcall(function() ep:InvokeServer("SyncCollision", s) end) end
	for i = 1, #ancItems, CFG.batchSize do local s = {}; for k = i, math.min(#ancItems, i + CFG.batchSize - 1) do s[#s + 1] = ancItems[k] end; pcall(function() ep:InvokeServer("SyncAnchor", s) end) end
	for i = 1, #rszItems, CFG.batchSize do local s = {}; for k = i, math.min(#rszItems, i + CFG.batchSize - 1) do s[#s + 1] = rszItems[k] end; pcall(function() ep:InvokeServer("SyncResize", s) end) end
end

local function buildOrScan()
	local ep = getF3XEndpoint(true)
	assert(ep, "[WuzGrav] F3X Building Tools nao encontrado!")
	local byIdx = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "WuzGrav" then
			local idx = d:GetAttribute("WuzGravIdx")
			if type(idx) == "number" and idx >= 1 and idx <= TOTAL and not byIdx[idx] then byIdx[idx] = d end
		end
	end

	local missing = {}
	for i = 1, TOTAL do if not byIdx[i] then missing[#missing + 1] = i end end
	if #missing > 0 then
		local spawnOrigin = (getChar() and getChar():FindFirstChild("HumanoidRootPart") and getChar().HumanoidRootPart.Position or V(0, 12, 0)) + V(0, 18, 0)
		local created = 0
		for bStart = 1, #missing, 18 do
			local bEnd = math.min(#missing, bStart + 17)
			local done = 0
			for k = bStart, bEnd do
				local idx = missing[k]
				local spec = MODEL_SPEC[idx]
				local reqShape = STATE.unsupportedShapes[spec.shape] and "Normal" or spec.shape
				task.spawn(function()
					local ok, part = pcall(function() return ep:InvokeServer("CreatePart", reqShape, C(spawnOrigin + V((idx % 12) * 1.4, math.floor(idx / 12) * 1.4, 0)), workspace) end)
					if (not ok or typeof(part) ~= "Instance") and reqShape ~= "Normal" then
						STATE.unsupportedShapes[reqShape] = true
						ok, part = pcall(function() return ep:InvokeServer("CreatePart", "Normal", C(spawnOrigin + V(0, 2, 0)), workspace) end)
					end
					if ok and typeof(part) == "Instance" then
						part.Name = "WuzGrav"
						part:SetAttribute("WuzGravIdx", idx)
						part:SetAttribute("WuzGravShape", spec.shape)
						byIdx[idx] = part
						created += 1
					end
					done += 1
				end)
			end
			local t0 = os.clock()
			while done < (bEnd - bStart + 1) and (os.clock() - t0) < 6 do RunService.Heartbeat:Wait() end
		end
		if created == 0 and #missing == TOTAL then
			error("[WuzGrav] F3X CreatePart falhou! Verifique permissoes do F3X.")
		end
	end

	STATE.blocks = {}
	local count = 0
	for i = 1, TOTAL do
		local spec = MODEL_SPEC[i]
		local part = byIdx[i]
		if part and part.Parent then count += 1 end
		STATE.blocks[i] = {
			idx = i, name = spec.name, shape = spec.shape, localCF = spec.localCF, localSize = spec.localSize,
			role = spec.role, prio = spec.prio, isBody = spec.isBody, isHead = spec.isHead, isArm = spec.isArm,
			fxType = spec.fxType, bone = spec.bone, part = part,
			serverCF = part and part.CFrame or CFrame.identity, serverSize = part and part.Size or spec.localSize,
			serverTrans = part and part.Transparency or 0, targetCF = nil, targetSize = spec.localSize,
			inTransit = false, matInTransit = false, lastSentAt = 0, retryAt = 0, failCount = 0,
		}
	end

	calibrateAll(ep)
	paintAll(CFG.themeIdx)
	refreshRayParams()
	return count
end

-------------------------------------------------------------------
-- REFINED SCREEN-SPACE PROCEDURAL VFX ENGINE (LINES ONLY, NO CIRCLES)
-------------------------------------------------------------------
local DRAW = { objs = {}, isSunc = false, lastVP = Vector2.zero, topInset = 36 }
local VFX = {
	particles = {}, maxParticles = 32, pDraw = {},
	bolts = {}, boltSegments = 3,
	pulseWaves = {}, pulseSides = 6, pulseLines = {},
}

local function detectDrawingPolarity()
	local ok, p = pcall(Drawing.new, "Square")
	if ok and p then
		local t = p.Transparency
		pcall(function() if p.Remove then p:Remove() else p:Destroy() end end)
		DRAW.isSunc = (t == 0)
	end
end

local function dAlpha(opacity)
	local a = math.clamp(opacity, 0, 1)
	return DRAW.isSunc and (1 - a) or a
end

local function D(kind, props)
	local obj = Drawing.new(kind)
	if props then
		for k, v in pairs(props) do if k ~= "Opacity" then obj[k] = v end end
		if props.Opacity ~= nil then obj.Transparency = dAlpha(props.Opacity) end
	end
	DRAW.objs[#DRAW.objs + 1] = obj
	return obj
end

local function activeColors()
	local th = THEMES[CFG.themeIdx]
	if CTRL.superMode then
		return Color3.fromRGB(48, 212, 255), Color3.fromRGB(214, 248, 255)
	end
	return th.glow, th.core
end

local function spawnParticle(pos, vel, maxLife, thick, isCore, drag, grav)
	if #VFX.particles >= VFX.maxParticles then table.remove(VFX.particles, 1) end
	VFX.particles[#VFX.particles + 1] = {
		pos = pos, prevPos = pos, vel = vel, life = maxLife, maxLife = maxLife,
		thick = thick or 1.4, isCore = isCore or false, drag = drag or 3.6, grav = grav or -8,
	}
end

local function spawnBurst(origin, dir, count, speedMin, speedMax, coneSpread, lifeMin, lifeMax, grav)
	local up = (math.abs(dir.Y) < 0.9) and Vector3.yAxis or Vector3.xAxis
	local right = dir:Cross(up).Unit
	local realUp = right:Cross(dir).Unit
	for i = 1, count do
		local a = math.random() * math.pi * 2
		local r = (math.random() ^ 0.7) * coneSpread
		local vDir = (dir + right * (math.cos(a) * r) + realUp * (math.sin(a) * r)).Unit
		local spd = speedMin + math.random() * (speedMax - speedMin)
		local life = lifeMin + math.random() * (lifeMax - lifeMin)
		spawnParticle(origin, vDir * spd, life, 1.3 + math.random() * 0.6, (i % 3 == 0), 4.0, grav or -12)
	end
end

local function spawnPulseWave(origin, dir, maxRadius, duration)
	VFX.pulseWaves[#VFX.pulseWaves + 1] = {
		origin = origin, dir = dir.Unit, maxRadius = maxRadius, age = 0, dur = duration, rotOff = math.random() * math.pi,
	}
	if #VFX.pulseWaves > 3 then table.remove(VFX.pulseWaves, 1) end
end

local function updateProceduralDrawingVFX(dt, cam)
	if not cam or #VFX.pDraw == 0 then return end
	local glowCol, coreCol = activeColors()
	local t = CTRL.timeAcc

	if CTRL.equipped and CTRL.held and CTRL.held.part and CTRL.held.part.Parent then
		if math.random() < math.min(1, dt * 11) then
			local tip = CTRL.clawTips[math.random(1, 3)]
			if tip and tip.Magnitude > 0.1 then
				local toTarget = (CTRL.held.pos - tip).Unit
				spawnParticle(tip, toTarget * (22 + math.random() * 14) + V((math.random() - 0.5) * 2.5, (math.random() - 0.5) * 2.5, (math.random() - 0.5) * 2.5), 0.14, 1.3, true, 1.6, 0)
			end
		end
	elseif CTRL.equipped and CTRL.superMode and CTRL.lastMuzzlePos then
		if math.random() < math.min(1, dt * 5) then
			local tip = CTRL.clawTips[math.random(1, 3)]
			if tip and tip.Magnitude > 0.1 then
				local toMuz = (CTRL.lastMuzzlePos - tip)
				spawnParticle(tip, toMuz * 5.0 + V((math.random() - 0.5) * 1.2, 0.8, (math.random() - 0.5) * 1.2), 0.13, 1.2, math.random() < 0.4, 2.4, 0)
			end
		end
	end

	local i = 1
	while i <= #VFX.particles do
		local p = VFX.particles[i]
		p.life -= dt
		if p.life <= 0 then
			table.remove(VFX.particles, i)
		else
			p.prevPos = p.pos
			p.vel += V(0, p.grav * dt, 0)
			p.vel *= math.exp(-p.drag * dt)
			p.pos += p.vel * dt
			i += 1
		end
	end

	for k = 1, VFX.maxParticles do
		local ln = VFX.pDraw[k]
		local p = VFX.particles[k]
		if p then
			local sp, onScr = cam:WorldToViewportPoint(p.pos)
			local tail3D = p.pos - p.vel * 0.022
			local spTail, onTail = cam:WorldToViewportPoint(tail3D)
			if onScr and onTail and sp.Z > 0.35 and spTail.Z > 0.35 then
				local u = math.clamp(p.life / p.maxLife, 0, 1)
				local pA = Vector2.new(spTail.X, spTail.Y)
				local pB = Vector2.new(sp.X, sp.Y)
				if (pB - pA).Magnitude < 3.0 then
					local d2 = (pB - pA)
					local dir2 = (d2.Magnitude > 0.01) and d2.Unit or Vector2.new(0, -1)
					pA = pB - dir2 * 3.5
				end
				ln.Visible = true
				ln.From, ln.To = pA, pB
				ln.Color = p.isCore and coreCol or glowCol
				ln.Thickness = math.max(1.0, p.thick * (0.5 + 0.5 * u))
				ln.Transparency = dAlpha(u * 0.85)
			else
				ln.Visible = false
			end
		else
			ln.Visible = false
		end
	end

	local showBolts = CTRL.equipped and (CTRL.held ~= nil or CTRL.blastTimer > 0.002)
	local seedStep = math.floor(t * 28)
	for bIdx = 1, 3 do
		local segLines = VFX.bolts[bIdx]
		local pStart = CTRL.clawTips[bIdx]
		local pEnd
		if CTRL.held and CTRL.held.part and CTRL.held.part.Parent then
			pEnd = CTRL.held.pos
		elseif CTRL.blastTimer > 0.002 and CTRL.lastMuzzleCF then
			local a = 1 - (CTRL.blastTimer / CTRL.blastDuration)
			pEnd = CTRL.lastMuzzleCF:PointToWorldSpace(V(0, 0, -1.6 - a * 5.2))
		end

		if showBolts and pStart and pEnd then
			local dir = pEnd - pStart
			local len = dir.Magnitude
			if len > 0.15 then
				local dirU = dir / len
				local up = (math.abs(dirU.Y) < 0.9) and Vector3.yAxis or Vector3.xAxis
				local rVec = dirU:Cross(up).Unit
				local uVec = rVec:Cross(dirU).Unit
				local jitterAmp = (CTRL.held and 0.16 or 0.10) * math.min(1.6, len * 0.10)
				local pts = { pStart }
				for s = 1, VFX.boltSegments - 1 do
					local frac = s / VFX.boltSegments
					local ph = seedStep * 11.3 + bIdx * 4.1 + s * 6.7
					local envAmp = math.sin(frac * math.pi) * jitterAmp
					local j1 = math.sin(ph * 1.7 + math.cos(ph * 0.6)) * envAmp
					local j2 = math.cos(ph * 2.1 - math.sin(ph * 0.9)) * envAmp
					pts[s + 1] = pStart:Lerp(pEnd, frac) + rVec * j1 + uVec * j2
				end
				pts[VFX.boltSegments + 1] = pEnd

				for s = 1, VFX.boltSegments do
					local a3, b3 = pts[s], pts[s + 1]
					local s1, ok1 = cam:WorldToViewportPoint(a3)
					local s2, ok2 = cam:WorldToViewportPoint(b3)
					local ln = segLines[s]
					if ok1 and ok2 and s1.Z > 0.35 and s2.Z > 0.35 then
						ln.Visible = true
						ln.From = Vector2.new(s1.X, s1.Y)
						ln.To = Vector2.new(s2.X, s2.Y)
						ln.Color = (s == 2) and coreCol or glowCol
						ln.Thickness = CTRL.held and 1.5 or 1.3
						ln.Transparency = dAlpha(CTRL.held and 0.68 or 0.55)
					else
						ln.Visible = false
					end
				end
			else
				for s = 1, VFX.boltSegments do segLines[s].Visible = false end
			end
		else
			for s = 1, VFX.boltSegments do segLines[s].Visible = false end
		end
	end

	local sIdx = 1
	while sIdx <= #VFX.pulseWaves do
		VFX.pulseWaves[sIdx].age += dt
		if VFX.pulseWaves[sIdx].age >= VFX.pulseWaves[sIdx].dur then
			table.remove(VFX.pulseWaves, sIdx)
		else
			sIdx += 1
		end
	end

	local wave = VFX.pulseWaves[#VFX.pulseWaves]
	if wave then
		local u = math.clamp(wave.age / wave.dur, 0, 1)
		local rad = 0.25 + (u ^ 0.65) * wave.maxRadius
		local center = wave.origin + wave.dir * (u * 4.5)
		local up = (math.abs(wave.dir.Y) < 0.9) and Vector3.yAxis or Vector3.xAxis
		local rVec = wave.dir:Cross(up).Unit
		local uVec = rVec:Cross(wave.dir).Unit
		local n = VFX.pulseSides
		for k = 1, n do
			local a1 = wave.rotOff + ((k - 1) / n) * math.pi * 2
			local a2 = wave.rotOff + (k / n) * math.pi * 2
			local w1 = center + (rVec * math.cos(a1) + uVec * math.sin(a1)) * rad
			local w2 = center + (rVec * math.cos(a2) + uVec * math.sin(a2)) * rad
			local p1, ok1 = cam:WorldToViewportPoint(w1)
			local p2, ok2 = cam:WorldToViewportPoint(w2)
			local ln = VFX.pulseLines[k]
			if ok1 and ok2 and p1.Z > 0.35 and p2.Z > 0.35 then
				ln.Visible = true
				ln.From = Vector2.new(p1.X, p1.Y)
				ln.To = Vector2.new(p2.X, p2.Y)
				ln.Color = (u < 0.30) and coreCol or glowCol
				ln.Thickness = math.max(1.0, 2.0 * (1 - u))
				ln.Transparency = dAlpha((1 - u) * 0.72)
			else
				ln.Visible = false
			end
		end
	else
		for k = 1, VFX.pulseSides do VFX.pulseLines[k].Visible = false end
	end
end

-------------------------------------------------------------------
-- CUSTOM SOURCE-INSPIRED MOVEMENT (PC + MOBILE THUMBSTICK)
-------------------------------------------------------------------
local function saveAndSetupMovement(parts)
	if not parts or not parts.hum or not CTRL.moveRestored then return end
	local hum = parts.hum
	CTRL.savedWalkSpeed, CTRL.savedJumpPower, CTRL.savedJumpHeight = hum.WalkSpeed, hum.JumpPower, hum.JumpHeight
	CTRL.savedUseJumpPower, CTRL.savedAutoRotate, CTRL.savedCamOffset = hum.UseJumpPower, hum.AutoRotate, hum.CameraOffset
	CTRL.moveRestored = false
	hum.AutoRotate = false
	if parts.hrp then
		for _, ch in ipairs(parts.hrp:GetChildren()) do
			if ch:IsA("Sound") and CTRL.savedDefaultSounds[ch] == nil then
				CTRL.savedDefaultSounds[ch] = ch.Volume
				ch.Volume = 0
			end
		end
	end
end

local function restoreMovement()
	if CTRL.moveRestored then return end
	CTRL.moveRestored = true
	local parts = getCharParts(getChar())
	if parts and parts.hum then
		local hum = parts.hum
		pcall(function()
			if CTRL.savedWalkSpeed ~= nil then hum.WalkSpeed = CTRL.savedWalkSpeed end
			if CTRL.savedJumpPower ~= nil then hum.JumpPower = CTRL.savedJumpPower end
			if CTRL.savedJumpHeight ~= nil then hum.JumpHeight = CTRL.savedJumpHeight end
			if CTRL.savedUseJumpPower ~= nil then hum.UseJumpPower = CTRL.savedUseJumpPower end
			if CTRL.savedAutoRotate ~= nil then hum.AutoRotate = CTRL.savedAutoRotate end
			if CTRL.savedCamOffset ~= nil then hum.CameraOffset = CTRL.savedCamOffset end
		end)
	end
	for snd, vol in pairs(CTRL.savedDefaultSounds) do
		if snd and snd.Parent then pcall(function() snd.Volume = vol end) end
	end
	CTRL.savedDefaultSounds = {}
end

local function getControlModule()
	if CTRL.controlChecked then return CTRL.controlModule end
	CTRL.controlChecked = true
	pcall(function()
		local ps = plr:FindFirstChildOfClass("PlayerScripts")
		local pm = ps and ps:FindFirstChild("PlayerModule")
		if pm then
			local mod = require(pm)
			if mod and mod.GetControls then CTRL.controlModule = mod:GetControls() end
		end
	end)
	return CTRL.controlModule
end

local function getMoveWishDir(cam, hum)
	local noFocus = UIS:GetFocusedTextBox() or GuiService.MenuIsOpen
	if noFocus then return Vector3.zero end
	local f = ((UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.Up)) and 1 or 0)
		- ((UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.Down)) and 1 or 0)
	local r = ((UIS:IsKeyDown(Enum.KeyCode.D) or UIS:IsKeyDown(Enum.KeyCode.Right)) and 1 or 0)
		- ((UIS:IsKeyDown(Enum.KeyCode.A) or UIS:IsKeyDown(Enum.KeyCode.Left)) and 1 or 0)

	local camF = V(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	camF = (camF.Magnitude > 1e-4) and camF.Unit or V(0, 0, -1)
	local camR = V(-camF.Z, 0, camF.X)

	if f ~= 0 or r ~= 0 then
		local d = camF * f + camR * r
		return (d.Magnitude > 1e-4) and d.Unit or Vector3.zero
	end

	local cm = getControlModule()
	if cm and cm.GetMoveVector then
		local ok, mv = pcall(function() return cm:GetMoveVector() end)
		if ok and typeof(mv) == "Vector3" and mv.Magnitude > 0.05 then
			local d = camF * (-mv.Z) + camR * mv.X
			return (d.Magnitude > 1e-4) and d.Unit or Vector3.zero
		end
	end
	if hum and hum.MoveDirection.Magnitude > 0.05 then
		local md = V(hum.MoveDirection.X, 0, hum.MoveDirection.Z)
		return (md.Magnitude > 1e-4) and md.Unit or Vector3.zero
	end
	return Vector3.zero
end

local function stepCustomMovement(dt, cam, parts)
	local hum, hrp = parts.hum, parts.hrp
	if not hum or not hrp then return end
	saveAndSetupMovement(parts)

	local noFocus = UIS:GetFocusedTextBox() or GuiService.MenuIsOpen
	local wantWalk = (not noFocus) and UIS:IsKeyDown(Enum.KeyCode.LeftShift)
	local wantCrouch = CTRL.crouchHold or CTRL.crouchToggle
	local wantLean = 0
	if CTRL.equipped and not noFocus then
		if UIS:IsKeyDown(Enum.KeyCode.Z) then wantLean -= 1 end
		if UIS:IsKeyDown(Enum.KeyCode.X) then wantLean += 1 end
		if CTRL.touchLean ~= 0 then wantLean = CTRL.touchLean end
	end
	CTRL.walking, CTRL.crouching = wantWalk, wantCrouch
	CTRL.crouchAlpha += ((wantCrouch and 1 or 0) - CTRL.crouchAlpha) * (1 - math.exp(-11.5 * dt))
	CTRL.leanAlpha += (wantLean - CTRL.leanAlpha) * (1 - math.exp(-13 * dt))
	CTRL.landDip = math.max(0, CTRL.landDip - dt * 3.4)
	if CTRL.jumpBuffer > 0 then CTRL.jumpBuffer = math.max(0, CTRL.jumpBuffer - dt) end

	local st = hum:GetState()
	local isAir = (hum.FloorMaterial == Enum.Material.Air) or (st == Enum.HumanoidStateType.Jumping) or (st == Enum.HumanoidStateType.Freefall)
	CTRL.inAir = isAir
	local rawVelY = hrp.AssemblyLinearVelocity.Y
	CTRL.airVelYSmooth += (math.clamp(rawVelY / 38, -1, 1) - CTRL.airVelYSmooth) * (1 - math.exp(-12 * dt))

	if CTRL.wasInAir and not isAir then
		local impact = math.clamp(math.abs(rawVelY) / 48, 0.25, 1.0)
		CTRL.landDip = impact
		playSFX("land", 0.35 + impact * 0.65, 0.94 + math.random() * 0.12)
	end
	CTRL.wasInAir = isAir
	CTRL.inAirAlpha += ((isAir and 1 or 0) - CTRL.inAirAlpha) * (1 - math.exp(-11 * dt))

	if not _G.WuzGravCustomMove then
		local v = hrp.AssemblyLinearVelocity
		CTRL.moveVelXZ = V(v.X, 0, v.Z); hum.AutoRotate = true; return
	end

	local maxSpd = CFG.runSpeed
	if wantCrouch then maxSpd = CFG.crouchSpeed elseif CTRL.walking then maxSpd = CFG.walkSpeed end
	local wishDir = getMoveWishDir(cam, hum)
	local actualVelXZ = V(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)

	if not isAir then
		local spd = CTRL.moveVelXZ.Magnitude
		if spd > 0.01 then
			local drop = math.max(spd, CFG.stopSpeed) * CFG.groundFriction * dt
			CTRL.moveVelXZ *= math.max(0, spd - drop) / spd
		end
		if wishDir.Magnitude > 0.01 then
			local curSpd = CTRL.moveVelXZ:Dot(wishDir)
			local addSpd = maxSpd - curSpd
			if addSpd > 0 then
				local boost = (curSpd < -0.5) and 1.55 or 1.0
				CTRL.moveVelXZ += wishDir * math.min(CFG.groundAccel * boost * maxSpd * dt, addSpd)
			end
		end
		if CTRL.moveVelXZ.Magnitude > 3.0 and actualVelXZ.Magnitude < CTRL.moveVelXZ.Magnitude * 0.35 then
			CTRL.wallStuckTimer += dt
			if CTRL.wallStuckTimer > 0.12 then CTRL.moveVelXZ = CTRL.moveVelXZ:Lerp(actualVelXZ, 0.5) end
		else CTRL.wallStuckTimer = 0 end
		local spdOut = CTRL.moveVelXZ.Magnitude
		if spdOut > 0.08 then hum.WalkSpeed = spdOut; hum:Move(CTRL.moveVelXZ / spdOut, false)
		else hum.WalkSpeed = 0; hum:Move(V(), false) end
		if CTRL.jumpBuffer > 0 then CTRL.jumpBuffer = 0; hum.Jump = true; playSFX("equip", 0.3, 1.35) end
	else
		if wishDir.Magnitude > 0.01 then
			local curSpd = CTRL.moveVelXZ:Dot(wishDir)
			local addSpd = math.min(maxSpd, CFG.airWishCap) - curSpd
			if addSpd > 0 then CTRL.moveVelXZ += wishDir * math.min(CFG.airAccel * maxSpd * dt, addSpd) end
		end
		hrp.AssemblyLinearVelocity = V(CTRL.moveVelXZ.X, hrp.AssemblyLinearVelocity.Y, CTRL.moveVelXZ.Z)
	end

	local flatLook = V(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	flatLook = (flatLook.Magnitude > 1e-4) and flatLook.Unit or V(0, 0, -1)
	local camYaw = math.atan2(-flatLook.X, -flatLook.Z)
	local targetHrpYaw = (CTRL.equipped or CTRL.transition == "equip" or CTRL.moveVelXZ.Magnitude <= 1.2)
		and camYaw or math.atan2(-CTRL.moveVelXZ.X, -CTRL.moveVelXZ.Z)
	local hrpLook = V(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	local curHrpYaw = (hrpLook.Magnitude > 1e-4) and math.atan2(-hrpLook.X, -hrpLook.Z) or targetHrpYaw
	local diffYaw = math.atan2(math.sin(targetHrpYaw - curHrpYaw), math.cos(targetHrpYaw - curHrpYaw))
	local rotAlpha = CTRL.equipped and (1 - math.exp(-22 * dt)) or (1 - math.exp(-10 * dt))
	hrp.CFrame = C(hrp.Position) * CFrame.Angles(0, curHrpYaw + diffYaw * rotAlpha, 0)
	hum.CameraOffset = V(CTRL.leanAlpha * 0.78, -1.24 * CTRL.crouchAlpha - CTRL.landDip * 0.34, 0)
end

-------------------------------------------------------------------
-- 2-BONE IK, FLUID LOCOMOTION RIG & NATURAL ARM ANIMATION
-------------------------------------------------------------------
local function solveTwoBoneIK(rootPos, targetPos, bendHintDir, L1, L2, anchorAtTarget)
	local delta = targetPos - rootPos
	local rawDist = delta.Magnitude
	local fwdDir = (rawDist > 1e-4) and (delta / rawDist) or V(0, -1, 0)
	local bendDir = bendHintDir - fwdDir * bendHintDir:Dot(fwdDir)
	if bendDir.Magnitude < 1e-4 then bendDir = fwdDir:Cross((math.abs(fwdDir.Y) < 0.9) and Vector3.yAxis or Vector3.xAxis) end
	bendDir = bendDir.Unit
	local d = math.clamp(rawDist, math.abs(L1 - L2) + 0.05, (L1 + L2) * 0.996)
	local cosA = math.clamp((L1 * L1 + d * d - L2 * L2) / (2 * L1 * d), -1, 1)
	local jointPos = rootPos + fwdDir * (L1 * cosA) + bendDir * (L1 * math.sqrt(math.max(0, 1 - cosA * cosA)))
	local upperDir = (jointPos - rootPos).Magnitude > 1e-4 and (jointPos - rootPos).Unit or fwdDir
	local sideVec = upperDir:Cross(bendDir); sideVec = (sideVec.Magnitude > 1e-4) and sideVec.Unit or Vector3.xAxis
	local upperCF = CFrame.lookAt(rootPos, rootPos + upperDir, sideVec:Cross(upperDir).Unit)
	local foreDir = (targetPos - jointPos).Magnitude > 1e-4 and (targetPos - jointPos).Unit or fwdDir
	local lowerOrigin = anchorAtTarget and (targetPos - foreDir * L2) or jointPos
	local lowerCF = CFrame.lookAt(lowerOrigin, lowerOrigin + foreDir, sideVec:Cross(foreDir).Unit)
	return upperCF, lowerCF, lowerOrigin + foreDir * L2
end

-- Biomechanical gait curve: flat planted stance (heel-strike -> mid-stance -> toe-off) + smooth swing arc
local function evalFootCycle(phase)
	local u = (phase % (math.pi * 2)) / (math.pi * 2) -- 0..1
	local stride, lift, pitchDeg
	if u < 0.5 then
		-- Stance phase: foot planted on ground, sweeps smoothly from front (+1) to back (-1)
		local s = u * 2 -- 0..1
		stride = 1 - 2 * s
		lift = 0
		if s < 0.20 then
			-- Heel-strike settle into flat foot
			local k = 1 - (s / 0.20)
			pitchDeg = 16 * k * k
		elseif s > 0.72 then
			-- Toe-off push roll
			local k = (s - 0.72) / 0.28
			pitchDeg = -24 * (k * k)
		else
			pitchDeg = 0
		end
	else
		-- Swing phase: foot lifts in asymmetric arc and swings from back (-1) to front (+1)
		local s = (u - 0.5) * 2 -- 0..1
		local eased = s * s * (3 - 2 * s)
		stride = -1 + 2 * eased
		lift = math.sin(s * math.pi) ^ 0.82
		pitchDeg = (-22 * (1 - s)) + (16 * s) + math.sin(s * math.pi) * 6
	end
	return stride, lift, math.rad(pitchDeg)
end

local function computeHolsterCF(torsoCF)
	return torsoCF * C(0.08, 0.72, 0.70) * CFrame.Angles(0, 0, math.rad(42)) * CFrame.Angles(0, math.rad(-90), 0)
end

local function evaluateRig(dt, cam, parts)
	local t, hrp, hum, camCF = CTRL.timeAcc, parts.hrp, parts.hum, cam.CFrame
	local floorOffset = (hum.RigType == Enum.HumanoidRigType.R15) and (hrp.Size.Y * 0.5 + hum.HipHeight) or (hrp.Size.Y * 0.5 + 2.0)
	local groundPos = hrp.Position - V(0, floorOffset, 0)

	local flatCamLook = V(camCF.LookVector.X, 0, camCF.LookVector.Z)
	flatCamLook = (flatCamLook.Magnitude > 1e-4) and flatCamLook.Unit or V(0, 0, -1)
	local camYaw = math.atan2(-flatCamLook.X, -flatCamLook.Z)
	local camPitch = math.asin(math.clamp(camCF.LookVector.Y, -0.98, 0.98))

	local speed = CTRL.moveVelXZ.Magnitude
	local speedNorm = math.clamp(speed / CFG.runSpeed, 0, 1.2)
	local walkBlend = math.clamp(speed / 2.2, 0, 1)
	CTRL.gaitAmp += (speedNorm - CTRL.gaitAmp) * (1 - math.exp(-10 * dt))

	-- Advance gait phase cleanly with speed (slow walk, crouch walk, normal run)
	if CTRL.gaitAmp > 0.015 and not CTRL.inAir then
		local freq = 4.4 + CTRL.gaitAmp * 5.2 + CTRL.crouchAlpha * 0.8
		CTRL.gaitPhase += dt * freq
		local stepIdx = math.floor(CTRL.gaitPhase / math.pi)
		if stepIdx ~= CTRL.lastStepIdx then
			CTRL.lastStepIdx = stepIdx
			if speed > 2.0 then
				playSFX("step", CTRL.walking and 0.16 or (CTRL.crouching and 0.24 or 0.62), 0.92 + math.random() * 0.16)
			end
		end
	elseif CTRL.inAir then
		CTRL.gaitPhase += dt * 1.2
	end

	-- Facing yaw: follow movement naturally when unequipped, track aim smoothly when armed
	local armed = (CTRL.equipped or CTRL.transition == "equip")
	local desiredYaw = (not armed and speed > 1.2) and math.atan2(-CTRL.moveVelXZ.X, -CTRL.moveVelXZ.Z) or camYaw
	if CTRL.lowerYaw == nil then CTRL.lowerYaw = desiredYaw end
	local yawDelta = math.atan2(math.sin(desiredYaw - CTRL.lowerYaw), math.cos(desiredYaw - CTRL.lowerYaw))
	if speed > 0.6 or armed or math.abs(yawDelta) > math.rad(28) then
		CTRL.lowerYaw += yawDelta * (1 - math.exp(-(armed and 12 or 9.5) * dt))
	end
	local lowerTwist = math.atan2(math.sin(desiredYaw - CTRL.lowerYaw), math.cos(desiredYaw - CTRL.lowerYaw))

	local localVel = CFrame.Angles(0, -desiredYaw, 0):VectorToObjectSpace(CTRL.moveVelXZ)
	local targetFwd = math.clamp(-localVel.Z / CFG.runSpeed, -1, 1)
	local targetStrafe = math.clamp(localVel.X / CFG.runSpeed, -1, 1)
	CTRL.localFwdSmooth += (targetFwd - CTRL.localFwdSmooth) * (1 - math.exp(-10 * dt))
	CTRL.localStrafeSmooth += (targetStrafe - CTRL.localStrafeSmooth) * (1 - math.exp(-10 * dt))

	-- Natural pelvis bob (double frequency: dips at stride, rises at passing stance), subtle hip weight shift & twist
	local cA = CTRL.crouchAlpha
	local airA = CTRL.inAirAlpha
	local landA = CTRL.landDip
	local velYS = CTRL.airVelYSmooth

	local idleBreath = math.sin(t * 1.45)
	local idleWeightX = math.sin(t * 0.62) * 0.032 * (1 - walkBlend) * (1 - airA)
	local walkBobY = (math.cos(CTRL.gaitPhase * 2) * 0.075 - 0.045) * CTRL.gaitAmp * (1 - airA)
	local walkSwayX = -math.cos(CTRL.gaitPhase) * 0.055 * CTRL.gaitAmp * (1 - airA)
	local walkHipYaw = math.sin(CTRL.gaitPhase) * math.rad(5.5) * CTRL.gaitAmp * (1 - airA)
	local walkHipRoll = math.sin(CTRL.gaitPhase) * math.rad(2.8) * CTRL.gaitAmp * (1 - airA)
	local airPelvisShift = velYS * 0.10 * airA

	local pelvisH = 2.48 - 1.06 * cA + walkBobY - landA * 0.34 + airPelvisShift
	local pelvisCF = C(groundPos.X, groundPos.Y + pelvisH, groundPos.Z)
		* CFrame.Angles(0, CTRL.lowerYaw + walkHipYaw * 0.6, 0)
		* C(CTRL.leanAlpha * 0.24 + idleWeightX + walkSwayX, 0, cA * 0.08)
		* CFrame.Angles(math.rad(-8 * cA - 8 * landA), 0, walkHipRoll)

	-- Natural torso posture: subtle organic forward pitch on crouch/run/land, NO stiff chest-puff
	local torsoPitch = -math.rad(16 * cA + 8 * math.max(0, CTRL.localFwdSmooth) * (1 - airA) + 9 * landA - velYS * 6 * airA)
	local torsoAimPitch = armed and math.clamp(camPitch * 0.34, math.rad(-18), math.rad(18)) or 0
	local torsoRoll = -CTRL.leanAlpha * math.rad(14) - CTRL.localStrafeSmooth * math.rad(3.2)
	local torsoYawCounter = -walkHipYaw * 0.45 + lowerTwist
	local torsoCF = pelvisCF * C(0, 0.20, 0)
		* CFrame.Angles(0, torsoYawCounter, 0)
		* CFrame.Angles(torsoPitch + torsoAimPitch + idleBreath * math.rad(1.1), 0, torsoRoll)

	local headPitch = armed and (camPitch - torsoAimPitch) or math.clamp(camPitch * 0.52, math.rad(-24), math.rad(24))
	local headRelYaw = (not armed and speed > 1.2)
		and math.clamp(math.atan2(math.sin(camYaw - desiredYaw), math.cos(camYaw - desiredYaw)), math.rad(-48), math.rad(48))
		or (-torsoYawCounter + lowerTwist)
	local headCF = torsoCF * C(0, 1.16, 0.02)
		* CFrame.Angles(0, headRelYaw, 0)
		* CFrame.Angles(headPitch - torsoPitch * 0.35, 0, -torsoRoll * 0.4)

	-- Fluid Legs IK (Heel-strike/Toe-off gait + Crouch stance + Dynamic Jump/Fall)
	local hipL = pelvisCF:PointToWorldSpace(V(-0.42, -0.08, 0))
	local hipR = pelvisCF:PointToWorldSpace(V(0.42, -0.08, 0))
	local lowerBasis = C(groundPos) * CFrame.Angles(0, CTRL.lowerYaw, 0)
	local moveDirUnit = (speed > 0.4) and (CTRL.moveVelXZ / speed) or lowerBasis.LookVector

	local pL, pR = CTRL.gaitPhase, CTRL.gaitPhase + math.pi
	local sL, liftL, pitchL = evalFootCycle(pL)
	local sR, liftR, pitchR = evalFootCycle(pR)

	local strideDist = CTRL.gaitAmp * (1.06 - 0.28 * cA)
	local footLiftH = CTRL.gaitAmp * (0.46 - 0.14 * cA)
	local stanceW = 0.43 + 0.06 * cA
	-- Subtle natural staggered foot placement when standing/crouching idle
	local idleStaggerL = (1 - walkBlend) * (-0.12 * cA - 0.05)
	local idleStaggerR = (1 - walkBlend) * (0.18 * cA + 0.06)

	local groundAnkleL = lowerBasis:PointToWorldSpace(V(-stanceW, 0.25, idleStaggerL))
		+ moveDirUnit * (sL * strideDist)
		+ Vector3.yAxis * (liftL * footLiftH)
	local groundAnkleR = lowerBasis:PointToWorldSpace(V(stanceW, 0.25, idleStaggerR))
		+ moveDirUnit * (sR * strideDist)
		+ Vector3.yAxis * (liftR * footLiftH)

	-- Dynamic air pose driven by vertical velocity (tuck on takeoff, extend/balance on fall)
	local riseK = math.clamp(velYS, 0, 1)
	local fallK = math.clamp(-velYS, 0, 1)
	local airAnkleL = lowerBasis:PointToWorldSpace(V(-0.44, 0.96 + riseK * 0.28 - fallK * 0.22, -0.34 - riseK * 0.14 + fallK * 0.12))
	local airAnkleR = lowerBasis:PointToWorldSpace(V(0.44, 0.54 + riseK * 0.08 + fallK * 0.20, 0.26 - fallK * 0.18))

	local ankleL = groundAnkleL:Lerp(airAnkleL, airA)
	local ankleR = groundAnkleR:Lerp(airAnkleR, airA)

	-- Knee bend direction follows travel/facing cleanly without bowing outward awkwardly
	local kneeTravel = (speed > 1.2) and lowerBasis.LookVector:Lerp(moveDirUnit, 0.28).Unit or lowerBasis.LookVector
	local kneeHintL = (kneeTravel - lowerBasis.RightVector * (0.14 + 0.10 * cA)).Unit
	local kneeHintR = (kneeTravel + lowerBasis.RightVector * (0.14 + 0.10 * cA)).Unit
	local thighL_CF, shinL_CF, footAnchorL = solveTwoBoneIK(hipL, ankleL, kneeHintL, LEG_THIGH_LEN, LEG_SHIN_LEN, false)
	local thighR_CF, shinR_CF, footAnchorR = solveTwoBoneIK(hipR, ankleR, kneeHintR, LEG_THIGH_LEN, LEG_SHIN_LEN, false)

	local footPitchL = pitchL * CTRL.gaitAmp * (1 - airA) + math.rad(-22 * riseK - 10 * fallK) * airA
	local footPitchR = pitchR * CTRL.gaitAmp * (1 - airA) + math.rad(-26 * riseK - 8 * fallK) * airA
	local footL_CF = C(footAnchorL) * CFrame.Angles(0, CTRL.lowerYaw + math.rad(4), 0) * CFrame.Angles(footPitchL, 0, 0)
	local footR_CF = C(footAnchorR) * CFrame.Angles(0, CTRL.lowerYaw - math.rad(4), 0) * CFrame.Angles(footPitchR, 0, 0)

	-- First-Person Gravity Gun Viewmodel
	local holsterCF = computeHolsterCF(torsoCF)
	local aimFrameCF = camCF
	if CTRL.equipped then CTRL.lastLocalAimCF = torsoCF:ToObjectSpace(camCF)
	elseif CTRL.transition == "holster" then aimFrameCF = torsoCF * (CTRL.lastLocalAimCF or C(0, 1.5, 0))
	elseif CTRL.transition == "equip" then aimFrameCF = C(headCF:PointToWorldSpace(V(0, 0.46, 0))) * camCF.Rotation end

	local curLook = aimFrameCF.LookVector
	if CTRL.prevCamLook and dt > 0 then
		local ld = aimFrameCF:VectorToObjectSpace(CTRL.prevCamLook)
		local damp = 1 - math.exp(-13 * dt)
		CTRL.swayYaw += (math.clamp(ld.X * 1.6, -0.14, 0.14) - CTRL.swayYaw) * damp
		CTRL.swayPitch += (math.clamp(-ld.Y * 1.6, -0.14, 0.14) - CTRL.swayPitch) * damp
	end
	CTRL.prevCamLook = curLook

	if dt > 0 then
		local rd = 1 - math.exp(-11 * dt)
		CTRL.recoilPos = CTRL.recoilPos:Lerp(V(), rd)
		CTRL.recoilRot = CTRL.recoilRot:Lerp(V(), rd)
		CTRL.equipSettle = math.max(0, CTRL.equipSettle - dt * 3.8)
		CTRL.clawSnap = math.max(0, CTRL.clawSnap - dt * 4.5)
		CTRL.slideRecoil = math.max(0, CTRL.slideRecoil - dt * 5.2)
	end

	local bobScale = CTRL.gaitAmp * (1 - airA)
	local settleDip = math.sin(CTRL.equipSettle * math.pi)
	local holdPull = CTRL.held and -0.07 or 0
	local holdJitter = CTRL.held and V(math.sin(t * 42) * 0.004, math.cos(t * 37) * 0.004, 0) or Vector3.zero
	local baseOffset = C(0.40, -0.54, -1.14 + holdPull) * CFrame.Angles(0, math.rad(4), 0)
		* C(math.cos(CTRL.gaitPhase) * 0.024 * bobScale + holdJitter.X,
			math.sin(CTRL.gaitPhase * 2) * 0.018 * bobScale - landA * 0.08 - settleDip * 0.04 + holdJitter.Y,
			settleDip * 0.04)
		* C(CTRL.recoilPos)
		* CFrame.Angles(CTRL.recoilRot.X + CTRL.swayPitch, CTRL.recoilRot.Y + CTRL.swayYaw,
			CTRL.recoilRot.Z + CTRL.swayYaw * 0.5 + math.rad(-CTRL.localStrafeSmooth * 3.2 - CTRL.leanAlpha * 10))

	if CTRL.inspecting then
		local p = 1 - (CTRL.inspectTimer / CFG.inspectTime)
		local s1 = math.sin(math.min(1, p / 0.5) * math.pi)
		local s2 = (p > 0.45) and math.sin(math.min(1, (p - 0.45) / 0.55) * math.pi) or 0
		baseOffset *= degCF(-0.24 * s1 + 0.14 * s2, 0.12 * (s1 + s2), -0.06 * s1, 14 * s1, 44 * s1 - 36 * s2, -28 * s1 + 22 * s2)
	end

	local fpsGunCF = aimFrameCF * baseOffset
	local gunCF, rightHandBack = fpsGunCF, 0
	if CTRL.transition == "equip" then
		local u = CTRL.transAlpha
		if u < 0.35 then rightHandBack = math.sin((u / 0.35) * math.pi * 0.5); gunCF = holsterCF
		else local k = (u - 0.35) / 0.65; local s = k * k * (3 - 2 * k); gunCF = holsterCF:Lerp(fpsGunCF, s) + aimFrameCF:VectorToWorldSpace(V(0.84, 0.25, -0.32) * math.sin(s * math.pi)); rightHandBack = 1 - s end
	elseif CTRL.transition == "holster" then
		local u = 1 - CTRL.transAlpha
		if u < 0.65 then local k = u / 0.65; local s = k * k * (3 - 2 * k); gunCF = fpsGunCF:Lerp(holsterCF, s) + aimFrameCF:VectorToWorldSpace(V(0.84, 0.25, -0.32) * math.sin(s * math.pi)); rightHandBack = s
		else rightHandBack = 1 - ((u - 0.65) / 0.35); gunCF = holsterCF end
	elseif not CTRL.equipped then gunCF = holsterCF end

	-- Core Spin & 3-Claw Flare Articulation
	local spinRate = CTRL.superMode and 5.2 or (CTRL.held and 4.4 or 1.4)
	if CTRL.inspecting then spinRate += 5.5 end
	local corePulse = 1 + 0.08 * math.sin(t * (CTRL.held and 15 or 4.5))
	local coreCF = gunCF * C(0, 0, -0.68) * CFrame.Angles(t * spinRate, t * spinRate * 1.35, t * 0.85)
	CTRL.lastCorePos = coreCF.Position

	local flareDeg = -8
	if CTRL.held then flareDeg = 14 + math.sin(t * 10) * 3.0
	elseif CTRL.blastTimer > 0 then flareDeg = 38 * (CTRL.blastTimer / CTRL.blastDuration)
	elseif CTRL.beamAlpha > 0.05 then flareDeg = 12 + 16 * CTRL.beamAlpha
	elseif CTRL.superMode then flareDeg = 6 + math.sin(t * 5) * 3.0 end
	flareDeg += CTRL.clawSnap * 22

	local clawCFs = {}
	local clawAngles = { 0, 120, 240 }
	local slideZ = CTRL.slideRecoil * 0.14
	for i = 1, 3 do
		local rotZ = math.rad(-clawAngles[i])
		local cCF = gunCF * C(0, 0, -1.04 + slideZ) * CFrame.Angles(0, 0, rotZ) * C(0, 0.30, 0) * CFrame.Angles(math.rad(flareDeg), 0, 0)
		clawCFs[i] = cCF
		CTRL.clawTips[i] = cCF:PointToWorldSpace(V(0, -0.12, -0.60))
	end

	local boneCFs = {
		Pelvis = pelvisCF, Torso = torsoCF, Head = headCF,
		ThighL = thighL_CF, ShinL = shinL_CF, FootL = footL_CF,
		ThighR = thighR_CF, ShinR = shinR_CF, FootR = footR_CF,
		Gun = gunCF, Core = coreCF, Claw1 = clawCFs[1], Claw2 = clawCFs[2], Claw3 = clawCFs[3],
		FX = gunCF, corePulse = corePulse,
	}

	-- Natural Relaxed Arms IK (full ~2.18 stud natural hang at thighs; elbows bent slightly backward, NO flared "confident" pose)
	local shoulderL = torsoCF:PointToWorldSpace(V(-0.88, 0.94, 0.02))
	local shoulderR = torsoCF:PointToWorldSpace(V(0.88, 0.94, 0.02))
	local handL_T, handR_T, handL_CF, handR_CF
	local upL, foL, endL, upR, foR, endR

	if not CTRL.equipped and CTRL.transition == nil then
		-- Natural pendulum arm swing (forward swing raises & bends slightly, backswing trails naturally)
		local swingWave = math.sin(CTRL.gaitPhase)
		local swingZ = swingWave * 0.86 * CTRL.gaitAmp * (1 - airA)
		local swingLiftL = (math.max(0, swingWave) * 0.24 + math.max(0, -swingWave) * 0.08) * CTRL.gaitAmp * (1 - airA)
		local swingLiftR = (math.max(0, -swingWave) * 0.24 + math.max(0, swingWave) * 0.08) * CTRL.gaitAmp * (1 - airA)

		-- Subtle crouch / landing / air arm counterbalance (close to body, relaxed)
		local idleSwayL = idleBreath * 0.025 * (1 - walkBlend)
		local idleSwayR = idleBreath * 0.025 * (1 - walkBlend)
		local crouchArmY = 0.34 * cA + 0.16 * landA
		local crouchArmZ = -0.22 * cA - 0.18 * landA
		local airArmY = (0.48 * riseK + 0.56 * fallK) * airA
		local airArmZ = (-0.28 * riseK - 0.14 * fallK) * airA
		local airArmX = 0.14 * fallK * airA

		local restX = 0.81 + 0.05 * cA + airArmX
		local baseY = -1.24 + crouchArmY + airArmY

		handL_T = torsoCF:PointToWorldSpace(V(-restX - idleSwayL, baseY + swingLiftL, -0.10 + swingZ + crouchArmZ + airArmZ))
		handR_T = torsoCF:PointToWorldSpace(V(restX + idleSwayR, baseY + swingLiftR, -0.10 - swingZ + crouchArmZ + airArmZ))

		-- Elbows point naturally BACKWARD (+Z in torso space) and only barely outward (±0.14)
		local elbowHintL = torsoCF:VectorToWorldSpace(V(-0.14, -0.18, 0.97))
		local elbowHintR = torsoCF:VectorToWorldSpace(V(0.14, -0.18, 0.97))
		upL, foL, endL = solveTwoBoneIK(shoulderL, handL_T, elbowHintL, ARM_UPPER_LEN, ARM_FORE_LEN, false)
		upR, foR, endR = solveTwoBoneIK(shoulderR, handR_T, elbowHintR, ARM_UPPER_LEN, ARM_FORE_LEN, false)

		-- Natural palm-inward, thumb-forward wrist orientation with soft follow-through
		local wristFollowL = math.rad(-swingWave * 10 * CTRL.gaitAmp * (1 - airA))
		local wristFollowR = math.rad(swingWave * 10 * CTRL.gaitAmp * (1 - airA))
		handL_CF = C(endL) * foL.Rotation * CFrame.Angles(0, math.rad(10), math.rad(172)) * CFrame.Angles(wristFollowL, 0, 0)
		handR_CF = C(endR) * foR.Rotation * CFrame.Angles(0, math.rad(-10), math.rad(-172)) * CFrame.Angles(wristFollowR, 0, 0)
	else
		local gripW = gunCF:PointToWorldSpace(V(0.02, -0.32, 0.56))
		local foreW = gunCF:PointToWorldSpace(V(-0.32, -0.32, -0.16))
		local backG = torsoCF:PointToWorldSpace(V(0.42, 1.38, 0.62))
		handR_T = gripW:Lerp(backG, rightHandBack)
		handL_T = foreW
		if CTRL.transition == "equip" and CTRL.transAlpha < 0.35 then
			handL_T = torsoCF:PointToWorldSpace(V(-0.81, -1.24, -0.10)):Lerp(foreW, CTRL.transAlpha / 0.35)
		elseif CTRL.transition == "holster" and (1 - CTRL.transAlpha) > 0.65 then
			local k = ((1 - CTRL.transAlpha) - 0.65) / 0.35
			handL_T = foreW:Lerp(torsoCF:PointToWorldSpace(V(-0.81, -1.24, -0.10)), k)
			handR_T = backG:Lerp(torsoCF:PointToWorldSpace(V(0.81, -1.24, -0.10)), k)
		end

		local armBasis = armed and aimFrameCF or torsoCF
		upL, foL, endL = solveTwoBoneIK(shoulderL, handL_T, armBasis:VectorToWorldSpace(V(-0.44, -0.78, 0.52)), ARM_UPPER_LEN, ARM_FORE_LEN, armed or CTRL.transition ~= nil)
		upR, foR, endR = solveTwoBoneIK(shoulderR, handR_T, armBasis:VectorToWorldSpace(V(0.44, -0.78, 0.52)), ARM_UPPER_LEN, ARM_FORE_LEN, armed or CTRL.transition ~= nil)
		handL_CF = C(endL) * (gunCF * CFrame.Angles(math.rad(12), math.rad(-26), math.rad(55))).Rotation
		handR_CF = C(endR) * (gunCF * CFrame.Angles(math.rad(-18), math.rad(8), math.rad(82))).Rotation
	end

	boneCFs.UpperArmL, boneCFs.ForearmL, boneCFs.HandL = upL, foL, handL_CF
	boneCFs.UpperArmR, boneCFs.ForearmR, boneCFs.HandR = upR, foR, handR_CF

	local muzzleCF = gunCF * C(0, 0, -1.30)
	CTRL.lastMuzzleCF = muzzleCF
	CTRL.lastMuzzlePos = muzzleCF.Position
	return boneCFs
end

local function computeBlockTarget(b, boneCFs)
	local t = CTRL.timeAcc
	if b.fxType then
		local arcC, arcS = string.match(b.fxType, "^arc_(%d+)_(%d+)$")
		if arcC and arcS then
			local cIdx, sIdx = tonumber(arcC), tonumber(arcS)
			local p0 = CTRL.clawTips[cIdx] or boneCFs.Gun.Position
			local pEnd
			if CTRL.held and CTRL.held.part and CTRL.held.part.Parent then
				local ang = t * 4.5 + cIdx * 2.094
				local r = math.min(1.4, CTRL.held.part.Size.Magnitude * 0.16)
				pEnd = CTRL.held.pos + V(math.cos(ang) * r, math.sin(ang * 1.5) * r * 0.4, math.sin(ang) * r)
			elseif CTRL.blastTimer > 0.002 then
				local u = 1 - (CTRL.blastTimer / CTRL.blastDuration)
				pEnd = (CTRL.lastMuzzleCF or boneCFs.Gun):PointToWorldSpace(V(0, 0, -1.5 - u * 4.5))
			else
				return boneCFs.Gun, V(0.06, 0.025, 0.025)
			end

			local span = pEnd - p0
			local lenTot = span.Magnitude
			if lenTot < 0.12 then return boneCFs.Gun, V(0.06, 0.025, 0.025) end
			local dirU = span / lenTot
			local upRef = (math.abs(dirU.Y) < 0.9) and Vector3.yAxis or Vector3.xAxis
			local rVec = dirU:Cross(upRef).Unit
			local uVec = rVec:Cross(dirU).Unit
			local amp = (CTRL.held and 0.16 or 0.08) * math.min(1.5, lenTot * 0.10)
			local ph = t * 24 + cIdx * 3.1
			local mid = p0:Lerp(pEnd, 0.5) + rVec * (math.sin(ph) * amp) + uVec * (math.cos(ph * 1.3) * amp)
			local a = (sIdx == 1) and p0 or mid
			local d = (sIdx == 1) and mid or pEnd
			local segLen = math.max(0.10, (d - a).Magnitude)
			local thick = CTRL.held and 0.028 or 0.024
			return CFrame.lookAt(a:Lerp(d, 0.5), d) * CFrame.Angles(0, math.rad(90), 0), V(segLen, thick, thick)

		elseif b.fxType == "blast_core" then
			if CTRL.blastTimer > 0.002 then
				local a = CTRL.blastTimer / CTRL.blastDuration
				local sz = 0.16 + (1 - a) * (CTRL.superMode and 0.44 or 0.32)
				return (CTRL.lastMuzzleCF or boneCFs.Gun) * C(0, 0, -0.15), V(sz, sz, sz)
			end
			return boneCFs.Gun, V(0.08, 0.08, 0.08)

		else
			local spIdx = tonumber(string.match(b.fxType, "^spark_(%d+)$"))
			if spIdx then
				if CTRL.blastTimer > 0.002 then
					local u = 1 - (CTRL.blastTimer / CTRL.blastDuration)
					local ang = math.rad((spIdx - 1) * 120) + CTRL.blastSeed * 0.15
					local spread = 0.22 * (CTRL.superMode and 1.25 or 1.0)
					local mCF = CTRL.lastMuzzleCF or boneCFs.Gun
					local localDir = V(math.cos(ang) * spread, math.sin(ang) * spread, -1).Unit
					local wDir = mCF:VectorToWorldSpace(localDir)
					local dist = 0.35 + u * (CTRL.superMode and 4.4 or 3.2)
					local pos = mCF.Position + wDir * dist
					local len = math.max(0.18, 0.75 * (1 - u * 0.65))
					return CFrame.lookAt(pos, pos + wDir) * CFrame.Angles(0, math.rad(90), 0), V(len, 0.028, 0.028)
				end
				return boneCFs.Gun, V(0.06, 0.025, 0.025)
			end
		end
	elseif b.bone == "Core" then
		if b.name == "CoreGimbal1" then
			return boneCFs.Core * CFrame.Angles(t * 2.4, t * 1.2, 0) * b.localCF, b.localSize * (boneCFs.corePulse or 1)
		elseif b.name == "CoreGimbal2" then
			return boneCFs.Core * CFrame.Angles(-t * 3.1, 0, t * 2.1) * b.localCF, b.localSize * (boneCFs.corePulse or 1)
		end
		return boneCFs.Core * b.localCF, b.localSize * (boneCFs.corePulse or 1)
	end
	return boneCFs[b.bone] * b.localCF, b.localSize
end

local function applyLocalVisuals(boneCFs)
	local in1P = CTRL.equipped or CTRL.transition == "equip"
	local hideBody1P = in1P and not _G.WuzGravSeeBody
	for i = 1, TOTAL do
		local b = STATE.blocks[i]
		if b and b.part and b.part.Parent then
			local gCF, gSz = computeBlockTarget(b, boneCFs)
			b.targetCF, b.targetSize = gCF, gSz
			if _G.WuzGravSmooth then b.part.CFrame = gCF; b.part.Size = gSz end
			if b.fxType then
				local activeFx = isFxBlockActive(b)
				b.part.Transparency = desiredFxTransparency(b)
				b.part.LocalTransparencyModifier = activeFx and 0 or 1
			elseif b.isHead then
				b.part.LocalTransparencyModifier = in1P and 1 or 0
			elseif b.isArm then
				if hideBody1P and (b.bone == "UpperArmL" or b.bone == "UpperArmR") then
					b.part.LocalTransparencyModifier = 1
				else
					b.part.LocalTransparencyModifier = 0
				end
			elseif b.isBody then
				b.part.LocalTransparencyModifier = hideBody1P and 1 or 0
			else
				b.part.LocalTransparencyModifier = 0
			end
		end
	end
end

-------------------------------------------------------------------
-- CAMERA & REAL BODY VISIBILITY SYNC
-------------------------------------------------------------------
local function undoCameraOffset()
	if not CTRL.camHasOffset then return end
	local cam = workspace.CurrentCamera
	if cam and CTRL.camLastLook and CTRL.camLastUp
		and cam.CFrame.LookVector:Dot(CTRL.camLastLook) > 0.999
		and cam.CFrame.UpVector:Dot(CTRL.camLastUp) > 0.999 then
		cam.CFrame = cam.CFrame * CTRL.camAppliedRot:Inverse()
	end
	CTRL.camHasOffset = false; CTRL.camAppliedRot = CFrame.identity; CTRL.camLastLook = nil; CTRL.camLastUp = nil
end

local function restoreCameraAndMouse(instant)
	if CTRL.camRestored then return end
	undoCameraOffset()
	CTRL.camRestored = true
	if CTRL.savedCamMode ~= nil then pcall(function() plr.CameraMode = CTRL.savedCamMode end) end
	if instant or CTRL.savedCamMode == Enum.CameraMode.LockFirstPerson then
		CTRL.zoomOutActive = false
		if CTRL.savedMinZoom ~= nil then pcall(function() plr.CameraMinZoomDistance = CTRL.savedMinZoom end) end
		if CTRL.savedMaxZoom ~= nil then pcall(function() plr.CameraMaxZoomDistance = CTRL.savedMaxZoom end) end
	else
		local targetZoom = math.clamp(CTRL.savedZoomDist or CFG.thirdPersonZoom, CTRL.savedMinZoom or 0.5, CTRL.savedMaxZoom or 400)
		CTRL.zoomOutTarget = targetZoom
		CTRL.zoomOutAlpha = 0
		CTRL.zoomOutActive = true
		pcall(function()
			plr.CameraMaxZoomDistance = math.max(CTRL.savedMaxZoom or 128, targetZoom)
			plr.CameraMinZoomDistance = 0.5
		end)
	end
	local cam = workspace.CurrentCamera
	if cam and CTRL.savedFOV ~= nil then cam.FieldOfView = CTRL.savedFOV end
	if CTRL.savedMouseIcon ~= nil then pcall(function() UIS.MouseIconEnabled = CTRL.savedMouseIcon end) end
	if CTRL.savedSens ~= nil then pcall(function() UIS.MouseDeltaSensitivity = CTRL.savedSens end) end
	local t = getF3XTool(); local h = t and t:FindFirstChild("Handle")
	if h and h:IsA("BasePart") then h.LocalTransparencyModifier = 0 end
	suppressBToolsUI(false)
end

local function enterFirstPerson()
	local cam = workspace.CurrentCamera
	CTRL.zoomOutActive = false
	if CTRL.camRestored then
		CTRL.savedCamMode = plr.CameraMode; CTRL.savedMinZoom = plr.CameraMinZoomDistance
		CTRL.savedMaxZoom = plr.CameraMaxZoomDistance; CTRL.savedFOV = cam and cam.FieldOfView or CFG.baseFOV
		CTRL.savedMouseIcon = UIS.MouseIconEnabled; CTRL.savedSens = UIS.MouseDeltaSensitivity
		local camDist = (cam and cam.Focus) and (cam.CFrame.Position - cam.Focus.Position).Magnitude or 0
		CTRL.savedZoomDist = (camDist > 2.0) and math.clamp(camDist, 4, 24) or CFG.thirdPersonZoom
		CTRL.camRestored = false
	end
	plr.CameraMode = Enum.CameraMode.LockFirstPerson
	plr.CameraMinZoomDistance, plr.CameraMaxZoomDistance = 0.5, 0.5
	UIS.MouseIconEnabled = (_G.WuzGravMobile == true and not UIS.TouchEnabled)
	suppressBToolsUI(true)
end

local function hideLocalRealBody(parts, hide)
	if not parts then return end
	if hide then
		for _, p in ipairs(parts.realParts) do
			if CTRL.savedRealProps[p] == nil then
				CTRL.savedRealProps[p] = { trans = p.Transparency, shadow = p.CastShadow, ltm = p.LocalTransparencyModifier }
			end
			p.LocalTransparencyModifier = 1
			p.Transparency = 1
			p.CastShadow = false
		end
		for _, v in ipairs(parts.realVisuals) do
			local o = v.obj
			if o and o.Parent then
				if v.kind == "trans" then
					if CTRL.savedRealProps[o] == nil then CTRL.savedRealProps[o] = { trans = o.Transparency } end
					o.Transparency = 1
				elseif v.kind == "enabled" then
					if CTRL.savedRealProps[o] == nil then CTRL.savedRealProps[o] = { enabled = o.Enabled } end
					o.Enabled = false
				end
			end
		end
	else
		for obj, saved in pairs(CTRL.savedRealProps) do
			if obj and obj.Parent then
				pcall(function()
					if saved.trans ~= nil then obj.Transparency = saved.trans end
					if saved.shadow ~= nil then obj.CastShadow = saved.shadow end
					if saved.ltm ~= nil then obj.LocalTransparencyModifier = saved.ltm end
					if saved.enabled ~= nil then obj.Enabled = saved.enabled end
				end)
			end
		end
		CTRL.savedRealProps = {}
	end
end

local function syncRealBodyVisibility(hide)
	if CTRL.bodyMaterialBusy or CTRL.serverBodyHidden == hide or os.clock() < CTRL.bodyMaterialNextAt then return end
	local ep, parts = getF3XEndpoint(true), getCharParts(getChar())
	if not ep or not parts then return end
	local matItems, targetT = {}, hide and 1 or 0
	for _, p in ipairs(parts.realParts) do
		local tVal = targetT
		if not hide and CTRL.savedRealProps[p] and CTRL.savedRealProps[p].trans ~= nil then
			tVal = CTRL.savedRealProps[p].trans
		end
		matItems[#matItems + 1] = { Part = p, Transparency = tVal }
	end
	local t = getF3XTool(); local h = t and t:FindFirstChild("Handle")
	if h and h:IsA("BasePart") then matItems[#matItems + 1] = { Part = h, Transparency = targetT } end
	if #matItems == 0 then CTRL.serverBodyHidden = hide; return end
	CTRL.bodyMaterialBusy = true
	local epEpoch = STATE.epoch
	task.spawn(function()
		local allOk = true
		for i = 1, #matItems, CFG.batchSize do
			local slice = {}
			for k = i, math.min(#matItems, i + CFG.batchSize - 1) do slice[#slice + 1] = matItems[k] end
			local ok, res = pcall(function() return ep:InvokeServer("SyncMaterial", slice) end)
			if not ok or res == false then allOk = false end
		end
		CTRL.bodyMaterialBusy = false
		if STATE.alive and epEpoch == STATE.epoch then
			if allOk then CTRL.serverBodyHidden = hide; CTRL.bodyMaterialNextAt = os.clock() + 0.12
			else CTRL.bodyMaterialNextAt = os.clock() + 0.35 end
		end
	end)
end

local function hookCharDescendants(c)
	if CTRL.charDescConn then pcall(function() CTRL.charDescConn:Disconnect() end); CTRL.charDescConn = nil end
	if not c then return end
	CTRL.charDescConn = c.DescendantAdded:Connect(function(d)
		if not STATE.alive or _G.WuzGravStop then return end
		if d.Name == "WuzGrav" or d.Name == "WuzSniper" then return end
		if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
			CTRL.serverBodyHidden = nil
			CTRL.rayDirty = true
		end
	end)
end

-------------------------------------------------------------------
-- GRAVITY GUN TELEKINESIS, PUNTING & BLAST WAVE
-------------------------------------------------------------------
local function canGrabPart(p)
	if not p or not p:IsA("BasePart") or not p.Parent then return false end
	if p:IsA("Terrain") or p.Name == "WuzGrav" or p.Name == "WuzSniper" then return false end
	if getChar() and p:IsDescendantOf(getChar()) then return false end
	if p.Size.Magnitude > 95 then return false end
	local allowAnc = CTRL.superMode or _G.WuzGravGrabAnchored
	if p.Anchored and not allowAnc then return false end
	local mod = p:FindFirstAncestorOfClass("Model")
	if mod and mod:FindFirstChildOfClass("Humanoid") and not CTRL.superMode then return false end
	return true
end

local function raycastTarget(origin, dir, maxDist)
	if CTRL.rayDirty or not CTRL.rayParams then refreshRayParams() end
	local hit = workspace:Raycast(origin, dir.Unit * maxDist, CTRL.rayParams)
	if hit and canGrabPart(hit.Instance) then return hit end
	local ok, spHit = pcall(function()
		return workspace:Spherecast(origin, 0.9, dir.Unit * maxDist, CTRL.rayParams)
	end)
	if ok and spHit and canGrabPart(spHit.Instance) then return spHit end
	return hit
end

local function releaseHeld(throwVel)
	local h = CTRL.held
	if not h then return end
	CTRL.held = nil
	CTRL.beamHold = false; CTRL.beamToggle = false; CTRL.rotatingHeld = false
	local p = h.part
	if not p or not p.Parent then return end
	if throwVel and throwVel.Magnitude > 10 then
		CTRL.launched[#CTRL.launched + 1] = {
			part = p, pos = h.pos, vel = throwVel, rot = h.rot,
			angVel = V((math.random() - 0.5) * 14, (math.random() - 0.5) * 14, (math.random() - 0.5) * 14),
			origAnchored = h.origAnchored, origCanCollide = h.origCanCollide,
			age = 0, maxAge = 3.2, bounces = 0,
		}
		local ep = getF3XEndpoint(true)
		if ep then
			task.spawn(function() pcall(function() ep:InvokeServer("SyncCollision", { { Part = p, CanCollide = h.origCanCollide } }) end) end)
		end
	else
		local ep = getF3XEndpoint(true)
		if ep then
			task.spawn(function()
				pcall(function() ep:InvokeServer("SyncMove", { { Part = p, CFrame = C(h.pos) * h.rot } }) end)
				pcall(function() ep:InvokeServer("SyncCollision", { { Part = p, CanCollide = h.origCanCollide } }) end)
				if not h.origAnchored then pcall(function() ep:InvokeServer("SyncAnchor", { { Part = p, Anchored = false } }) end) end
			end)
		end
		playSFX("drop")
	end
end

local function tryGrab(cam)
	if CTRL.held or not cam then return false end
	local maxR = CTRL.superMode and CFG.grabRangeSuper or CFG.grabRange
	local hit = raycastTarget(cam.CFrame.Position, cam.CFrame.LookVector, maxR)
	if not hit or not canGrabPart(hit.Instance) then return false end
	local p = hit.Instance
	CTRL.holdDist = math.clamp((p.Position - cam.CFrame.Position).Magnitude, CFG.holdDistMin, math.min(CFG.holdDistMax, 16))
	CTRL.held = {
		part = p, pos = p.Position, rot = p.CFrame.Rotation, vel = Vector3.zero,
		origAnchored = p.Anchored, origCanCollide = p.CanCollide, name = p.Name,
	}
	CTRL.clawSnap = 1.0
	CTRL.statusBanner = "LOCKED: " .. p.Name; CTRL.statusBannerAt = os.clock()
	playSFX("pickup", 1.0, CTRL.superMode and 1.22 or 1.0)
	local muzzle = CTRL.lastMuzzlePos or (cam.CFrame.Position + cam.CFrame.LookVector * 2)
	spawnBurst(p.Position, (muzzle - p.Position).Unit, 8, 20, 34, 0.35, 0.12, 0.22, 0)
	local ep = getF3XEndpoint(true)
	if ep then
		task.spawn(function()
			pcall(function() ep:InvokeServer("SyncAnchor", { { Part = p, Anchored = true } }) end)
			pcall(function() ep:InvokeServer("SyncCollision", { { Part = p, CanCollide = false } }) end)
		end)
	end
	return true
end

local function puntOrBlast(cam)
	if not CTRL.equipped or CTRL.transition ~= nil or not cam then return end
	local dir = cam.CFrame.LookVector
	local muzzle = CTRL.lastMuzzlePos or (cam.CFrame.Position + dir * 2)
	CTRL.blastSeed = math.random() * 100
	CTRL.blastOrigin = muzzle
	CTRL.blastDir = dir
	CTRL.slideRecoil = 1.0

	if CTRL.held then
		local spd = CTRL.superMode and CFG.puntSpeedSuper or CFG.puntSpeed
		local h = CTRL.held
		CTRL.recoilPos += V(0, 0.07, 0.36)
		CTRL.recoilRot += V(math.rad(11), math.rad((math.random() - 0.5) * 2.5), 0)
		CTRL.camKickPitch += math.rad(2.6); CTRL.fovKick = 5.2
		CTRL.blastTimer = CTRL.blastDuration; CTRL.clawSnap = 1.0
		CTRL.hitMarkerTimer = 0.22; CTRL.hitMarkerSuper = CTRL.superMode
		CTRL.statusBanner = "PUNTED: " .. h.name; CTRL.statusBannerAt = os.clock()
		spawnBurst(muzzle, dir, 14, 34, 68, 0.26, 0.14, 0.28, -10)
		spawnPulseWave(muzzle, dir, CTRL.superMode and 3.4 or 2.4, 0.16)
		playSFX("punt", 1.0, CTRL.superMode and 1.18 or 0.98)
		releaseHeld(dir * spd + V(0, 8, 0))
		return
	end

	CTRL.recoilPos += V(0, 0.05, 0.26)
	CTRL.recoilRot += V(math.rad(7.5), 0, 0)
	CTRL.camKickPitch += math.rad(1.6); CTRL.fovKick = 3.2
	CTRL.blastTimer = CTRL.blastDuration; CTRL.clawSnap = 0.90
	spawnBurst(muzzle, dir, 12, 26, 54, 0.30, 0.12, 0.24, -8)
	spawnPulseWave(muzzle, dir, CTRL.superMode and 3.0 or 2.1, 0.15)

	local hit = raycastTarget(cam.CFrame.Position, dir, CFG.blastRange)
	local blastedList = {}
	if hit and canGrabPart(hit.Instance) then blastedList[hit.Instance] = true end

	if CTRL.superMode then
		local ov = OverlapParams.new()
		ov.FilterType = Enum.RaycastFilterType.Exclude
		ov.FilterDescendantsInstances = CTRL.rayParams and CTRL.rayParams.FilterDescendantsInstances or {}
		local ok, nearParts = pcall(function()
			return workspace:GetPartBoundsInRadius(cam.CFrame.Position + dir * (CFG.blastRange * 0.5), CFG.blastRange * 0.55, ov)
		end)
		if ok and type(nearParts) == "table" then
			local nFound = 0
			for _, np in ipairs(nearParts) do
				if canGrabPart(np) and (np.Position - cam.CFrame.Position).Unit:Dot(dir) > 0.65 then
					if not blastedList[np] then
						blastedList[np] = true
						nFound += 1
						if nFound >= 6 then break end
					end
				end
			end
		end
	end

	local count = 0
	local firstName = nil
	local ep = getF3XEndpoint(true)
	local ancItems = {}
	for p in pairs(blastedList) do
		count += 1
		if not firstName then firstName = p.Name end
		local spd = CTRL.superMode and CFG.puntSpeedSuper or CFG.puntSpeed
		local origAnc, origCol = p.Anchored, p.CanCollide
		if ep then ancItems[#ancItems + 1] = { Part = p, Anchored = true } end
		CTRL.launched[#CTRL.launched + 1] = {
			part = p, pos = p.Position, vel = dir * (spd * 0.9) + V(0, 10, 0), rot = p.CFrame.Rotation,
			angVel = V((math.random() - 0.5) * 16, (math.random() - 0.5) * 16, (math.random() - 0.5) * 16),
			origAnchored = origAnc, origCanCollide = origCol, age = 0, maxAge = 3.0, bounces = 0,
		}
	end
	if ep and #ancItems > 0 then
		task.spawn(function() pcall(function() ep:InvokeServer("SyncAnchor", ancItems) end) end)
	end

	if count > 0 then
		CTRL.hitMarkerTimer = 0.22; CTRL.hitMarkerSuper = CTRL.superMode
		CTRL.statusBanner = (count > 1) and ("BLASTED " .. count .. " PROPS") or ("BLASTED: " .. firstName)
		CTRL.statusBannerAt = os.clock()
		playSFX("punt", 0.94, CTRL.superMode and 1.18 or 1.02)
	else
		playSFX("dry_blast", 0.85, CTRL.superMode and 1.15 or 1.0)
	end
end

local function toggleSuperMode()
	CTRL.superMode = not CTRL.superMode
	CTRL.clawSnap = 1.0
	CTRL.statusBanner = CTRL.superMode and "OVERCHARGE: CITADEL BLUE" or "STANDARD: ZERO-POINT AMBER"
	CTRL.statusBannerAt = os.clock()
	playSFX(CTRL.superMode and "super_on" or "super_off")
	paintAll(CFG.themeIdx, true)
	if CTRL.equipped and CTRL.lastCorePos then
		spawnBurst(CTRL.lastCorePos, (CTRL.lastMuzzleCF and CTRL.lastMuzzleCF.LookVector or Vector3.zAxis), 8, 10, 20, 0.7, 0.14, 0.24, 0)
	end
end

local function toggleEquip()
	if not STATE.alive or _G.WuzGravStop then return end
	if CTRL.equipped then releaseHeld(nil) end
	if CTRL.transition == "equip" then
		CTRL.transition = "holster"; CTRL.beamHold, CTRL.beamToggle, CTRL.inspecting = false, false, false
		playSFX("holster"); return
	elseif CTRL.transition == "holster" then
		CTRL.transition = "equip"; playSFX("equip"); return
	end
	if not CTRL.equipped then
		CTRL.transition = "equip"; CTRL.transAlpha = 0; CTRL.inspecting = false
		playSFX("equip")
	else
		CTRL.equipped = false; CTRL.transition = "holster"; CTRL.transAlpha = 1
		CTRL.beamHold, CTRL.beamToggle, CTRL.beamAlpha, CTRL.inspecting = false, false, 0, false
		restoreCameraAndMouse(); playSFX("holster")
	end
end

local function stepPhysicsProps(dt, cam)
	if CTRL.held then
		local h = CTRL.held
		if not h.part or not h.part.Parent then
			CTRL.held = nil; CTRL.beamHold = false; CTRL.beamToggle = false
		else
			local sizePad = math.min(6, h.part.Size.Magnitude * 0.35)
			local targetPos = cam.CFrame.Position + cam.CFrame.LookVector * (CTRL.holdDist + sizePad)
			local prevPos = h.pos
			h.pos = h.pos:Lerp(targetPos, 1 - math.exp(-16 * dt))
			h.vel = (h.pos - prevPos) / math.max(dt, 1e-3)
			if CTRL.rotatingHeld then
				h.rot = h.rot * CFrame.Angles(dt * 2.2, dt * 3.1, 0)
			else
				h.rot = h.rot:Lerp(cam.CFrame.Rotation, 1 - math.exp(-7 * dt))
			end
			h.part.CFrame = C(h.pos) * h.rot
		end
	end

	local list = CTRL.launched
	local i = 1
	while i <= #list do
		local pr = list[i]
		if not pr.part or not pr.part.Parent then
			table.remove(list, i)
		else
			pr.age += dt
			pr.vel += V(0, -44 * dt, 0)
			local stepV = pr.vel * dt
			if stepV.Magnitude > 1e-4 then
				if CTRL.rayDirty or not CTRL.rayParams then refreshRayParams() end
				local hit = workspace:Raycast(pr.pos, stepV, CTRL.rayParams)
				if hit and hit.Instance ~= pr.part then
					pr.pos = hit.Position + hit.Normal * math.max(0.4, pr.part.Size.Y * 0.4)
					local vDot = pr.vel:Dot(hit.Normal)
					if vDot < 0 then pr.vel -= hit.Normal * (1.42 * vDot) end
					pr.vel *= 0.56; pr.angVel *= 0.5; pr.bounces += 1
					if pr.bounces <= 2 then
						spawnBurst(hit.Position, hit.Normal, 6, 12, 24, 0.65, 0.12, 0.24, -18)
						if pr.bounces == 1 then playSFX("drop", 0.75, 0.85) end
					end
				else
					pr.pos += stepV
				end
			end
			pr.rot = pr.rot * CFrame.Angles(pr.angVel.X * dt, pr.angVel.Y * dt, pr.angVel.Z * dt)
			pr.part.CFrame = C(pr.pos) * pr.rot
			if pr.age >= pr.maxAge or (pr.bounces >= 3 and pr.vel.Magnitude < 6) or pr.pos.Y < -450 then
				local finished = pr
				table.remove(list, i)
				local ep = getF3XEndpoint(true)
				if ep and finished.part and finished.part.Parent then
					task.spawn(function()
						pcall(function() ep:InvokeServer("SyncMove", { { Part = finished.part, CFrame = C(finished.pos) * finished.rot } }) end)
						pcall(function() ep:InvokeServer("SyncCollision", { { Part = finished.part, CanCollide = finished.origCanCollide } }) end)
						if not finished.origAnchored then pcall(function() ep:InvokeServer("SyncAnchor", { { Part = finished.part, Anchored = false } }) end) end
					end)
				end
			else
				i += 1
			end
		end
	end
end

-------------------------------------------------------------------
-- DRAWING API HUD (HEV / ZERO-POINT STYLE + VFX POOLS)
-------------------------------------------------------------------
local FONT_UI = (Drawing.Fonts and (Drawing.Fonts.Plex or Drawing.Fonts.UI)) or 2
local FONT_MONO = (Drawing.Fonts and Drawing.Fonts.Monospace) or 3

local function buildHUD()
	for _, o in ipairs(DRAW.objs) do pcall(function() if o.Remove then o:Remove() else o:Destroy() end end) end
	DRAW.objs = {}; DRAW.lastVP = Vector2.zero; detectDrawingPolarity()
	VFX.particles, VFX.pDraw, VFX.bolts, VFX.pulseLines, VFX.pulseWaves = {}, {}, {}, {}, {}

	local hevBg = Color3.fromRGB(14, 14, 18)
	local hevAmber = Color3.fromRGB(255, 166, 36)

	for k = 1, VFX.maxParticles do
		VFX.pDraw[k] = D("Line", { Thickness = 1.4, Color = hevAmber, Opacity = 0.85, ZIndex = 24, Visible = false })
	end
	for b = 1, 3 do
		VFX.bolts[b] = {}
		for s = 1, VFX.boltSegments do
			VFX.bolts[b][s] = D("Line", { Thickness = 1.5, Color = hevAmber, Opacity = 0.75, ZIndex = 26, Visible = false })
		end
	end
	for k = 1, VFX.pulseSides do
		VFX.pulseLines[k] = D("Line", { Thickness = 1.8, Color = hevAmber, Opacity = 0.75, ZIndex = 27, Visible = false })
	end

	DRAW.pillBg = D("Square", { Filled = true, Color = hevBg, Opacity = 0.80, ZIndex = 40, Visible = false })
	DRAW.pillBar = D("Square", { Filled = true, Size = Vector2.new(3, 38), Color = hevAmber, Opacity = 0.95, ZIndex = 41, Visible = false })
	DRAW.pillTxt = D("Text", { Size = 14, Font = FONT_UI, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = hevAmber, Opacity = 1, ZIndex = 42, Visible = false })

	DRAW.hpBg = D("Square", { Filled = true, Color = hevBg, Opacity = 0.74, ZIndex = 40, Visible = false })
	DRAW.hpBar = D("Square", { Filled = true, Size = Vector2.new(3, 52), Color = hevAmber, Opacity = 0.95, ZIndex = 41, Visible = false })
	DRAW.hpTag = D("Text", { Size = 12, Font = FONT_MONO, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = hevAmber, Text = "HEALTH", Opacity = 0.9, ZIndex = 42, Visible = false })
	DRAW.hpNum = D("Text", { Size = 28, Font = FONT_UI, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = hevAmber, Opacity = 1, ZIndex = 42, Visible = false })
	DRAW.modeTag = D("Text", { Size = 12, Font = FONT_MONO, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = hevAmber, Opacity = 0.95, ZIndex = 42, Visible = false })

	DRAW.gunBg = D("Square", { Filled = true, Color = hevBg, Opacity = 0.76, ZIndex = 40, Visible = false })
	DRAW.gunBar = D("Square", { Filled = true, Size = Vector2.new(3, 74), Color = hevAmber, Opacity = 0.95, ZIndex = 41, Visible = false })
	DRAW.gunTitle = D("Text", { Size = 18, Font = FONT_UI, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = hevAmber, Opacity = 1, ZIndex = 42, Visible = false })
	DRAW.gunSub = D("Text", { Size = 13, Font = FONT_MONO, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = Color3.fromRGB(224, 230, 240), Opacity = 0.95, ZIndex = 42, Visible = false })
	DRAW.gunHint = D("Text", { Size = 12, Font = FONT_UI, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = Color3.fromRGB(172, 178, 190), Text = "[LMB] Punt  •  [RMB/Q] Grab  •  [Wheel] Dist  •  [R] Spin  •  [G] Overcharge", Opacity = 0.9, ZIndex = 42, Visible = false })

	DRAW.retOut, DRAW.retFg = {}, {}
	for i = 1, 3 do
		DRAW.retOut[i] = D("Line", { Thickness = 3.2, Color = Color3.fromRGB(8, 10, 14), Opacity = 0.85, ZIndex = 30, Visible = false })
		DRAW.retFg[i]  = D("Line", { Thickness = 1.6, Color = hevAmber, Opacity = 0.96, ZIndex = 31, Visible = false })
	end
	DRAW.retPip = D("Square", { Filled = true, Size = Vector2.new(3, 3), Color = hevAmber, Opacity = 0.96, ZIndex = 32, Visible = false })
	DRAW.hitLines = {}
	for i = 1, 4 do DRAW.hitLines[i] = D("Line", { Thickness = 2.0, Color = hevAmber, Opacity = 1, ZIndex = 35, Visible = false }) end
	DRAW.banner = D("Text", { Size = 14, Font = FONT_MONO, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = hevAmber, Opacity = 1, ZIndex = 45, Visible = false })
end

local function layoutStaticViewport(vp)
	DRAW.lastVP = vp
	local insetOk, topLeft = pcall(function() return (GuiService:GetGuiInset()) end)
	DRAW.topInset = (insetOk and typeof(topLeft) == "Vector2") and topLeft.Y or 36
	local cx, cy = vp.X * 0.5, vp.Y * 0.5
	local mob = isMobileMode()

	if mob then
		local rx = vp.X - 16
		local hy = DRAW.topInset + 8
		DRAW.hpBg.Position, DRAW.hpBg.Size = Vector2.new(rx - 220, hy), Vector2.new(220, 48)
		DRAW.hpBar.Position, DRAW.hpBar.Size = Vector2.new(rx - 220, hy), Vector2.new(3, 48)
		DRAW.hpTag.Position = Vector2.new(rx - 208, hy + 5)
		DRAW.hpNum.Position = Vector2.new(rx - 208, hy + 19)
		DRAW.modeTag.Position = Vector2.new(rx - 140, hy + 26)

		local py = hy + 54
		DRAW.pillBg.Position, DRAW.pillBg.Size = Vector2.new(rx - 260, py), Vector2.new(260, 36)
		DRAW.pillBar.Position, DRAW.pillBar.Size = Vector2.new(rx - 260, py), Vector2.new(3, 36)
		DRAW.pillTxt.Position = Vector2.new(rx - 248, py + 11)

		local gw, gh = 260, 54
		DRAW.gunBg.Position, DRAW.gunBg.Size = Vector2.new(rx - gw, py), Vector2.new(gw, gh)
		DRAW.gunBar.Position, DRAW.gunBar.Size = Vector2.new(rx - gw, py), Vector2.new(3, gh)
		DRAW.gunTitle.Position = Vector2.new(rx - gw + 12, py + 7)
		DRAW.gunSub.Position = Vector2.new(rx - gw + 12, py + 31)
	else
		DRAW.pillBg.Position, DRAW.pillBg.Size = Vector2.new(vp.X - 310, vp.Y - 58), Vector2.new(290, 38)
		DRAW.pillBar.Position, DRAW.pillBar.Size = Vector2.new(vp.X - 310, vp.Y - 58), Vector2.new(3, 38)
		DRAW.pillTxt.Position = Vector2.new(vp.X - 296, vp.Y - 46)

		DRAW.hpBg.Position, DRAW.hpBg.Size = Vector2.new(20, vp.Y - 74), Vector2.new(210, 52)
		DRAW.hpBar.Position, DRAW.hpBar.Size = Vector2.new(20, vp.Y - 74), Vector2.new(3, 52)
		DRAW.hpTag.Position = Vector2.new(32, vp.Y - 68)
		DRAW.hpNum.Position = Vector2.new(32, vp.Y - 52)
		DRAW.modeTag.Position = Vector2.new(100, vp.Y - 44)

		local gw, gh = 382, 74
		local gx, gy = vp.X - gw - 20, vp.Y - gh - 20
		DRAW.gunBg.Position, DRAW.gunBg.Size = Vector2.new(gx, gy), Vector2.new(gw, gh)
		DRAW.gunBar.Position, DRAW.gunBar.Size = Vector2.new(gx, gy), Vector2.new(3, gh)
		DRAW.gunTitle.Position = Vector2.new(gx + 14, gy + 8)
		DRAW.gunSub.Position = Vector2.new(gx + 14, gy + 32)
		DRAW.gunHint.Position = Vector2.new(gx + 14, gy + 52)
	end
	DRAW.banner.Position = Vector2.new(cx, cy + 48)
end

local function updateHUD(cam)
	if not cam or #DRAW.objs == 0 then return end
	local vp = cam.ViewportSize
	if (vp - DRAW.lastVP).Magnitude > 1 then layoutStaticViewport(vp) end

	local active = CTRL.equipped
	local mob = isMobileMode()
	local accent = CTRL.superMode and Color3.fromRGB(64, 218, 255) or Color3.fromRGB(255, 166, 36)
	local cx, cy = vp.X * 0.5, vp.Y * 0.5

	local hum = getChar() and getChar():FindFirstChildOfClass("Humanoid")
	local hp = hum and math.clamp(math.floor(hum.Health + 0.5), 0, 999) or 100
	local hpCol = (hp <= 25) and Color3.fromRGB(255, 68, 64) or accent

	DRAW.hpBg.Visible = true; DRAW.hpBar.Visible = true; DRAW.hpBar.Color = hpCol
	DRAW.hpTag.Visible = true; DRAW.hpTag.Color = hpCol
	DRAW.hpNum.Visible = true; DRAW.hpNum.Text = tostring(hp); DRAW.hpNum.Color = hpCol
	DRAW.modeTag.Visible = true; DRAW.modeTag.Color = accent
	DRAW.modeTag.Text = CTRL.superMode and "OVERCHARGE" or "ZERO-POINT"

	DRAW.pillBg.Visible = not active; DRAW.pillBar.Visible = not active; DRAW.pillBar.Color = accent
	DRAW.pillTxt.Visible = not active; DRAW.pillTxt.Color = accent
	if not active then
		DRAW.pillTxt.Text = (CTRL.transition == "equip") and "EQUIPPING GRAVITY GUN..."
			or (mob and "GRAVITY GUN [HOLSTERED]" or "[F / 1] Equip Gravity Gun  •  [G] Mode")
	end

	DRAW.gunBg.Visible = active; DRAW.gunBar.Visible = active; DRAW.gunBar.Color = accent
	DRAW.gunTitle.Visible = active; DRAW.gunTitle.Color = accent
	DRAW.gunSub.Visible = active; DRAW.gunHint.Visible = active and (not mob)

	if active then
		local maxR = CTRL.superMode and CFG.grabRangeSuper or CFG.grabRange
		local aimHit = not CTRL.held and raycastTarget(cam.CFrame.Position, cam.CFrame.LookVector, maxR) or nil
		local canGrabAim = aimHit and canGrabPart(aimHit.Instance)
		local targetTxt = CTRL.held and ("HOLD: " .. CTRL.held.name) or (canGrabAim and ("LOCK: " .. aimHit.Instance.Name) or "READY")
		DRAW.gunTitle.Text = CTRL.superMode and "GRAVITY GUN  [BLUE]" or "GRAVITY GUN  [MK-II]"
		DRAW.gunSub.Text = string.format("%s  •  %.1f st", targetTxt, CTRL.held and CTRL.holdDist or (aimHit and (aimHit.Position - cam.CFrame.Position).Magnitude or 0))

		local rad = CTRL.held and 11 or (canGrabAim and 14 or 18)
		local rotOff = CTRL.held and (CTRL.timeAcc * 2.2) or 0
		local prongCol = (CTRL.held or canGrabAim) and accent or Color3.fromRGB(230, 236, 246)
		for i = 1, 3 do
			local a = rotOff + math.rad((i - 1) * 120 - 90)
			local p1 = Vector2.new(cx + math.cos(a) * (rad - 6), cy + math.sin(a) * (rad - 6))
			local p2 = Vector2.new(cx + math.cos(a) * (rad + 5), cy + math.sin(a) * (rad + 5))
			DRAW.retOut[i].Visible = true; DRAW.retOut[i].From, DRAW.retOut[i].To = p1, p2
			DRAW.retFg[i].Visible = true; DRAW.retFg[i].From, DRAW.retFg[i].To = p1, p2; DRAW.retFg[i].Color = prongCol
		end
		DRAW.retPip.Visible = true; DRAW.retPip.Position = Vector2.new(cx - 1.5, cy - 1.5); DRAW.retPip.Color = prongCol
	else
		for i = 1, 3 do DRAW.retOut[i].Visible = false; DRAW.retFg[i].Visible = false end
		DRAW.retPip.Visible = false
	end

	if active and CTRL.hitMarkerTimer > 0 then
		local op = math.clamp(CTRL.hitMarkerTimer / 0.14, 0, 1)
		local r1, r2 = 5, 13
		local segs = { { cx - r2, cy - r2, cx - r1, cy - r1 }, { cx + r1, cy - r1, cx + r2, cy - r2 }, { cx - r2, cy + r2, cx - r1, cy + r1 }, { cx + r1, cy + r1, cx + r2, cy + r2 } }
		for i = 1, 4 do
			local l = DRAW.hitLines[i]
			l.Visible = true; l.Color = accent; l.Transparency = dAlpha(op)
			l.From, l.To = Vector2.new(segs[i][1], segs[i][2]), Vector2.new(segs[i][3], segs[i][4])
		end
	else
		for i = 1, 4 do DRAW.hitLines[i].Visible = false end
	end

	local since = os.clock() - CTRL.statusBannerAt
	if since < 1.6 and CTRL.statusBanner ~= "" then
		DRAW.banner.Visible = true; DRAW.banner.Text = CTRL.statusBanner; DRAW.banner.Color = accent
		DRAW.banner.Transparency = dAlpha(1 - math.clamp((since - 1.0) / 0.6, 0, 1))
	else
		DRAW.banner.Visible = false
	end
end

-------------------------------------------------------------------
-- TACTICAL FPS MOBILE TOUCH HUD (CS:GO / TACTICAL FPS STYLE)
-------------------------------------------------------------------
local MOBILE = { gui = nil, btns = {}, conns = {} }

local function destroyMobileHUD()
	for _, c in ipairs(MOBILE.conns) do pcall(function() c:Disconnect() end) end
	MOBILE.conns = {}; MOBILE.btns = {}
	if MOBILE.gui then pcall(function() MOBILE.gui:Destroy() end); MOBILE.gui = nil end
end

local function makeTacButton(parent, name, label, subLabel, pos, size, accentPos, onDown, onUp)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
	btn.BackgroundTransparency = 0.24
	btn.BorderSizePixel = 0
	btn.Position = pos
	btn.Size = size
	btn.ZIndex = 10
	btn.Active = true
	btn.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 3)
	corner.Parent = btn

	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Color3.fromRGB(72, 78, 92)
	stroke.Thickness = 1
	stroke.Transparency = 0.2
	stroke.Parent = btn

	local bar = Instance.new("Frame")
	bar.Name = "AccentBar"
	bar.BorderSizePixel = 0
	bar.BackgroundColor3 = Color3.fromRGB(255, 166, 36)
	bar.ZIndex = 11
	if accentPos == "top" then
		bar.Position = UDim2.new(0, 0, 0, 0)
		bar.Size = UDim2.new(1, 0, 0, 2)
	else
		bar.Position = UDim2.new(0, 0, 0, 0)
		bar.Size = UDim2.new(0, 3, 1, 0)
	end
	bar.Parent = btn

	local lbl = Instance.new("TextLabel")
	lbl.Name = "MainLabel"
	lbl.BackgroundTransparency = 1
	lbl.Size = subLabel and UDim2.new(1, -6, 0.62, 0) or UDim2.new(1, -6, 1, 0)
	lbl.Position = UDim2.new(0, 4, 0, subLabel and 3 or 0)
	lbl.Font = Enum.Font.GothamBold
	lbl.Text = label
	lbl.TextColor3 = Color3.fromRGB(232, 236, 244)
	lbl.TextSize = (size.Y.Offset >= 64) and 15 or 12
	lbl.TextStrokeTransparency = 0.65
	lbl.ZIndex = 12
	lbl.Parent = btn

	local sub
	if subLabel then
		sub = Instance.new("TextLabel")
		sub.Name = "SubLabel"
		sub.BackgroundTransparency = 1
		sub.Size = UDim2.new(1, -6, 0.34, 0)
		sub.Position = UDim2.new(0, 4, 0.62, -2)
		sub.Font = Enum.Font.RobotoMono
		sub.Text = subLabel
		sub.TextColor3 = Color3.fromRGB(168, 176, 190)
		sub.TextSize = 10
		sub.ZIndex = 12
		sub.Parent = btn
	end

	local pressed = false
	MOBILE.conns[#MOBILE.conns + 1] = btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			pressed = true
			btn.BackgroundTransparency = 0.08
			if onDown then onDown() end
		end
	end)
	MOBILE.conns[#MOBILE.conns + 1] = btn.InputEnded:Connect(function(input)
		if pressed and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
			pressed = false
			btn.BackgroundTransparency = 0.24
			if onUp then onUp() end
		end
	end)

	return { btn = btn, stroke = stroke, bar = bar, lbl = lbl, sub = sub }
end

local function buildMobileHUD()
	destroyMobileHUD()
	if not isMobileMode() then return end

	local gui = Instance.new("ScreenGui")
	gui.Name = "WuzGrav_MobileHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 50
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local parentOk = pcall(function()
		if typeof(gethui) == "function" then gui.Parent = gethui()
		else gui.Parent = plr:FindFirstChildOfClass("PlayerGui") end
	end)
	if not parentOk or not gui.Parent then
		gui.Parent = plr:FindFirstChildOfClass("PlayerGui")
	end
	MOBILE.gui = gui

	MOBILE.btns.equip = makeTacButton(gui, "BtnEquip", "GRAVITY GUN", "[1] EQUIP",
		UDim2.new(1, -138, 0, 126), UDim2.new(0, 122, 0, 38), "left",
		function() toggleEquip() end)
	if _G.WuzGravMobile == true and not UIS.TouchEnabled then
		MOBILE.btns.equip.btn.Modal = true
	end

	MOBILE.btns.mode = makeTacButton(gui, "BtnMode", "MODE", "AMBER",
		UDim2.new(1, -226, 0, 126), UDim2.new(0, 82, 0, 38), "left",
		function() toggleSuperMode() end)

	MOBILE.btns.punt = makeTacButton(gui, "BtnPunt", "PUNT", "BLAST",
		UDim2.new(1, -104, 1, -238), UDim2.new(0, 88, 0, 74), "top",
		function() puntOrBlast(workspace.CurrentCamera) end)

	MOBILE.btns.grab = makeTacButton(gui, "BtnGrab", "GRAB", "HOLD",
		UDim2.new(1, -198, 1, -230), UDim2.new(0, 86, 0, 66), "top",
		function()
			if CTRL.equipped and CTRL.transition == nil then
				CTRL.beamToggle = not CTRL.beamToggle; CTRL.inspecting = false
				if not CTRL.beamToggle and CTRL.held then releaseHeld(nil)
				elseif CTRL.beamToggle then playSFX("claw", 0.5) end
			end
		end)

	MOBILE.btns.spin = makeTacButton(gui, "BtnSpin", "SPIN", "ROTATE",
		UDim2.new(1, -198, 1, -286), UDim2.new(0, 86, 0, 46), "left",
		function()
			if CTRL.held then
				CTRL.rotatingHeld = true
			elseif CTRL.equipped and CTRL.transition == nil and CTRL.lastCorePos then
				CTRL.clawSnap = 0.75; playSFX("claw", 0.7, 1.15)
				spawnBurst(CTRL.lastCorePos, (CTRL.lastMuzzleCF and CTRL.lastMuzzleCF.LookVector or Vector3.zAxis), 8, 10, 20, 0.6, 0.14, 0.24, 0)
			end
		end,
		function() CTRL.rotatingHeld = false end)

	MOBILE.btns.distMinus = makeTacButton(gui, "BtnDistMinus", "DIST -", nil,
		UDim2.new(1, -104, 1, -286), UDim2.new(0, 42, 0, 40), "top",
		function() CTRL.holdDist = math.clamp(CTRL.holdDist - 2.5, CFG.holdDistMin, CFG.holdDistMax) end)

	MOBILE.btns.distPlus = makeTacButton(gui, "BtnDistPlus", "DIST +", nil,
		UDim2.new(1, -58, 1, -286), UDim2.new(0, 42, 0, 40), "top",
		function() CTRL.holdDist = math.clamp(CTRL.holdDist + 2.5, CFG.holdDistMin, CFG.holdDistMax) end)

	MOBILE.btns.crouch = makeTacButton(gui, "BtnCrouch", "CROUCH", "OFF",
		UDim2.new(1, -198, 1, -152), UDim2.new(0, 86, 0, 42), "left",
		function() CTRL.crouchToggle = not CTRL.crouchToggle; playSFX("claw", 0.35, 0.9) end)

	MOBILE.btns.inspect = makeTacButton(gui, "BtnInspect", "INSPECT", nil,
		UDim2.new(1, -104, 1, -152), UDim2.new(0, 88, 0, 42), "left",
		function()
			if CTRL.equipped and CTRL.transition == nil then
				CTRL.inspecting = not CTRL.inspecting; CTRL.inspectTimer = CTRL.inspecting and CFG.inspectTime or 0
				if CTRL.inspecting then playSFX("equip", 0.6, 1.2) end
			end
		end)

	MOBILE.btns.leanL = makeTacButton(gui, "BtnLeanL", "LEAN L", nil,
		UDim2.new(0, 16, 0.5, -48), UDim2.new(0, 68, 0, 40), "left",
		function() CTRL.touchLean = -1 end,
		function() if CTRL.touchLean == -1 then CTRL.touchLean = 0 end end)

	MOBILE.btns.leanR = makeTacButton(gui, "BtnLeanR", "LEAN R", nil,
		UDim2.new(0, 16, 0.5, 0), UDim2.new(0, 68, 0, 40), "left",
		function() CTRL.touchLean = 1 end,
		function() if CTRL.touchLean == 1 then CTRL.touchLean = 0 end end)
end

local function updateMobileHUD()
	if not MOBILE.gui then
		if isMobileMode() then buildMobileHUD() end
		return
	end
	if not isMobileMode() then destroyMobileHUD(); return end

	local active = CTRL.equipped
	local accent = CTRL.superMode and Color3.fromRGB(64, 218, 255) or Color3.fromRGB(255, 166, 36)
	local idleBorder = Color3.fromRGB(72, 78, 92)
	local idleText = Color3.fromRGB(232, 236, 244)

	local eqTop = DRAW.topInset + 108
	MOBILE.btns.equip.btn.Position = UDim2.new(1, -138, 0, eqTop)
	MOBILE.btns.mode.btn.Position = UDim2.new(1, -226, 0, eqTop)

	MOBILE.btns.equip.bar.BackgroundColor3 = accent
	MOBILE.btns.equip.lbl.Text = active and "HOLSTER" or "EQUIP GUN"
	MOBILE.btns.equip.sub.Text = active and "[1] ACTIVE" or "[1] DRAW"
	MOBILE.btns.equip.stroke.Color = active and accent or idleBorder

	MOBILE.btns.mode.bar.BackgroundColor3 = accent
	MOBILE.btns.mode.sub.Text = CTRL.superMode and "BLUE" or "AMBER"
	MOBILE.btns.mode.stroke.Color = CTRL.superMode and accent or idleBorder
	MOBILE.btns.mode.lbl.TextColor3 = CTRL.superMode and accent or idleText

	local combatKeys = { "punt", "grab", "spin", "distMinus", "distPlus", "inspect", "leanL", "leanR" }
	for _, k in ipairs(combatKeys) do
		local b = MOBILE.btns[k]
		if b then
			b.btn.Visible = active
			b.bar.BackgroundColor3 = accent
		end
	end

	MOBILE.btns.crouch.btn.Visible = true
	MOBILE.btns.crouch.bar.BackgroundColor3 = CTRL.crouchToggle and accent or Color3.fromRGB(110, 118, 134)
	MOBILE.btns.crouch.stroke.Color = CTRL.crouchToggle and accent or idleBorder
	MOBILE.btns.crouch.sub.Text = CTRL.crouchToggle and "ON" or "OFF"
	MOBILE.btns.crouch.lbl.TextColor3 = CTRL.crouchToggle and accent or idleText

	if active then
		local beamOn = CTRL.beamToggle or CTRL.beamHold or (CTRL.held ~= nil)
		MOBILE.btns.grab.stroke.Color = beamOn and accent or idleBorder
		MOBILE.btns.grab.lbl.TextColor3 = beamOn and accent or idleText
		MOBILE.btns.grab.sub.Text = CTRL.held and "LOCKED" or (beamOn and "SCANNING" or "HOLD")

		MOBILE.btns.punt.stroke.Color = CTRL.held and accent or idleBorder
		MOBILE.btns.punt.sub.Text = CTRL.held and "LAUNCH" or "BLAST"
	end
end

-------------------------------------------------------------------
-- F3X DELTA REPLICATOR (RIG + HELD / LAUNCHED PROPS + 3D FX)
-------------------------------------------------------------------
local function angleBetween(a, b)
	return math.max(math.acos(math.clamp(a.LookVector:Dot(b.LookVector), -1, 1)), math.acos(math.clamp(a.UpVector:Dot(b.UpVector), -1, 1)))
end
local function needsSync(cfA, szA, cfB, szB, posT, szT, rotT)
	return (cfA.Position - cfB.Position).Magnitude >= posT or (szA - szB).Magnitude >= szT or angleBetween(cfA, cfB) >= rotT
end

local function dispatchF3X(now)
	if (now - STATE.lastSendAt) < CFG.sendTick then return end
	local ep = getF3XEndpoint(true)
	if not ep then return end
	local effMax = (STATE.avgRTT > 0.25) and math.max(1, math.floor(CFG.maxInflightBatches * (0.25 / STATE.avgRTT))) or CFG.maxInflightBatches
	if STATE.inFlightBatches >= effMax then return end

	local moveCands, resizeCands, matEntries = {}, {}, {}
	local settling = (STATE.inFlightBatches == 0)

	for i = 1, TOTAL do
		local b = STATE.blocks[i]
		if b and b.part and b.part.Parent and b.targetCF then
			local effPrio = b.prio
			local posT, szT, rotT = settling and 0.035 or 0.075, 0.04, settling and math.rad(1.2) or math.rad(2.2)
			if b.fxType then
				local activeFx = isFxBlockActive(b)
				local wantT = desiredFxTransparency(b)
				if math.abs((b.serverTrans or 1) - wantT) > 0.08 and not b.matInTransit then
					b.matInTransit = true
					matEntries[#matEntries + 1] = { block = b, wantT = wantT, item = { Part = b.part, Transparency = wantT } }
				end
				if not activeFx then effPrio, posT, szT, rotT = 0.12, 0.45, 0.20, math.rad(14) end
			end
			if not b.inTransit and now >= b.retryAt and needsSync(b.targetCF, b.targetSize, b.serverCF, b.serverSize, posT, szT, rotT) then
				local sc = (b.targetCF.Position - b.serverCF.Position).Magnitude / posT + angleBetween(b.targetCF, b.serverCF) / rotT + (b.targetSize - b.serverSize).Magnitude / szT
				local item = { block = b, cf = b.targetCF, sz = b.targetSize, score = sc * effPrio * (1 + math.min(4.0, (now - b.lastSentAt) * 3.0)) }
				if (b.targetSize - b.serverSize).Magnitude >= szT then resizeCands[#resizeCands + 1] = item else moveCands[#moveCands + 1] = item end
			end
		end
	end

	local propMove = {}
	if CTRL.held and CTRL.held.part and CTRL.held.part.Parent then
		propMove[#propMove + 1] = { Part = CTRL.held.part, CFrame = C(CTRL.held.pos) * CTRL.held.rot }
	end
	for _, pr in ipairs(CTRL.launched) do
		if pr.part and pr.part.Parent then
			propMove[#propMove + 1] = { Part = pr.part, CFrame = C(pr.pos) * pr.rot }
		end
	end
	if #propMove > 0 then
		task.spawn(function() pcall(function() ep:InvokeServer("SyncMove", propMove) end) end)
	end

	if #matEntries > 0 then
		local matPayload = {}
		for _, m in ipairs(matEntries) do matPayload[#matPayload + 1] = m.item end
		task.spawn(function()
			local ok, res = pcall(function() return ep:InvokeServer("SyncMaterial", matPayload) end)
			for _, m in ipairs(matEntries) do m.block.matInTransit = false; if ok and res ~= false then m.block.serverTrans = m.wantT end end
		end)
	end

	if #moveCands == 0 and #resizeCands == 0 then return end
	STATE.lastSendAt = now

	local function sendQueue(actionName, list)
		if #list == 0 then return end
		table.sort(list, function(a, b) return a.score > b.score end)
		local idx = 1
		while idx <= #list and STATE.inFlightBatches < effMax do
			local payload, sentBlocks = {}, {}
			local batchEnd = math.min(#list, idx + CFG.batchSize - 1)
			for k = idx, batchEnd do
				local c = list[k]
				c.block.inTransit = true; c.block.lastSentAt = now
				payload[#payload + 1] = (actionName == "SyncResize") and { Part = c.block.part, Size = c.sz, CFrame = c.cf } or { Part = c.block.part, CFrame = c.cf }
				sentBlocks[#sentBlocks + 1] = c
			end
			idx = batchEnd + 1
			STATE.inFlightBatches += 1
			local sAt = now
			task.spawn(function()
				local ok, res = pcall(function() return ep:InvokeServer(actionName, payload) end)
				STATE.inFlightBatches -= 1
				local doneAt = os.clock(); local rtt = doneAt - sAt
				STATE.avgRTT = (STATE.avgRTT == 0) and rtt or (STATE.avgRTT * 0.85 + rtt * 0.15)
				for _, e in ipairs(sentBlocks) do
					local b = e.block; b.inTransit = false
					if STATE.alive then
						if ok and res ~= false then b.serverCF, b.serverSize, b.failCount = e.cf, e.sz, 0
						else b.failCount += 1; b.retryAt = doneAt + math.min(0.8, 0.06 * 2 ^ math.min(b.failCount, 4)) end
					end
				end
				if STATE.alive then
					if ok and res ~= false then STATE.sentParts += #payload; STATE.sentBatches += 1 else STATE.rejectCount += 1 end
				end
			end)
		end
	end
	sendQueue("SyncResize", resizeCands)
	sendQueue("SyncMove", moveCands)
end

-------------------------------------------------------------------
-- INIT, RENDER LOOP, INPUTS & CLEANUP
-------------------------------------------------------------------
initSounds()
local builtCount = buildOrScan()
buildHUD()
buildMobileHUD()
hookCharDescendants(getChar())
print(string.format("[WuzGrav] Zero-Point Gravity Gun + HEV Operator + Fluid Rig + SFX (%s) Ready! %d/%d parts | [F/1] Equip", SFX.mode, builtCount, TOTAL))

local function cleanup()
	if not STATE.alive then return end
	STATE.alive = false; _G.WuzGravStop = true; STATE.epoch += 1
	pcall(function() RunService:UnbindFromRenderStep(CAM_PRE_STEP_NAME) end)
	pcall(function() RunService:UnbindFromRenderStep(RENDER_STEP_NAME) end)
	if CTRL.charDescConn then pcall(function() CTRL.charDescConn:Disconnect() end); CTRL.charDescConn = nil end
	restoreCameraAndMouse(true)
	restoreMovement()
	destroyMobileHUD()
	local parts = getCharParts(getChar())
	hideLocalRealBody(parts, false)

	local ep = getF3XEndpoint(false)
	if ep then
		if CTRL.held and CTRL.held.part and CTRL.held.part.Parent then
			local h = CTRL.held
			pcall(function() ep:InvokeServer("SyncCollision", { { Part = h.part, CanCollide = h.origCanCollide } }) end)
			if not h.origAnchored then pcall(function() ep:InvokeServer("SyncAnchor", { { Part = h.part, Anchored = false } }) end) end
		end
		for _, pr in ipairs(CTRL.launched) do
			if pr.part and pr.part.Parent then
				pcall(function() ep:InvokeServer("SyncCollision", { { Part = pr.part, CanCollide = pr.origCanCollide } }) end)
				if not pr.origAnchored then pcall(function() ep:InvokeServer("SyncAnchor", { { Part = pr.part, Anchored = false } }) end) end
			end
		end
		local restoreItems = {}
		if parts then for _, p in ipairs(parts.realParts) do restoreItems[#restoreItems + 1] = { Part = p, Transparency = 0 } end end
		for i = 1, TOTAL do local b = STATE.blocks[i]; if b and b.part and b.part.Parent then restoreItems[#restoreItems + 1] = { Part = b.part, Transparency = 1 } end end
		local t = getF3XTool(); local h = t and t:FindFirstChild("Handle")
		if h and h:IsA("BasePart") then restoreItems[#restoreItems + 1] = { Part = h, Transparency = 0 } end
		if #restoreItems > 0 then
			for i = 1, #restoreItems, CFG.batchSize do
				local slice = {}
				for k = i, math.min(#restoreItems, i + CFG.batchSize - 1) do slice[#slice + 1] = restoreItems[k] end
				pcall(function() ep:InvokeServer("SyncMaterial", slice) end)
			end
		end
	end
	CTRL.held = nil; CTRL.launched = {}

	for _, conn in ipairs(STATE.connections) do pcall(function() conn:Disconnect() end) end
	STATE.connections = {}
	for _, o in ipairs(DRAW.objs) do pcall(function() if o.Remove then o:Remove() else o:Destroy() end end) end
	DRAW.objs = {}
	if SFX.folder then pcall(function() SFX.folder:Destroy() end); SFX.folder = nil end
	if env.WuzGravCleanup == cleanup then env.WuzGravCleanup = nil end
end
env.WuzGravCleanup = cleanup
_G.WuzGravCleanup = cleanup

_G.WuzGravRemove = function()
	local toDelete = {}
	for i = 1, TOTAL do local b = STATE.blocks[i]; if b and b.part and b.part.Parent then toDelete[#toDelete + 1] = b.part end end
	local ep = getF3XEndpoint(false)
	cleanup()
	if ep and #toDelete > 0 then pcall(function() ep:InvokeServer("Remove", toDelete) end) end
end

_G.WuzGravSetTheme = function(idxOrName)
	local chosen = tonumber(idxOrName)
	if not chosen and type(idxOrName) == "string" then
		local q = string.lower(idxOrName)
		for i, th in ipairs(THEMES) do if string.find(string.lower(th.name), q, 1, true) then chosen = i; break end end
	end
	if chosen then paintAll(chosen); playSFX("claw"); print("[WuzGrav] Theme:", THEMES[CFG.themeIdx].name) end
	return THEMES[CFG.themeIdx].name
end

RunService:BindToRenderStep(CAM_PRE_STEP_NAME, Enum.RenderPriority.Camera.Value - 1, function()
	if not STATE.alive or _G.WuzGravStop then return end
	undoCameraOffset()
end)

RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not STATE.alive or _G.WuzGravStop then return end
	local cdt = math.min(dt, 0.05)
	CTRL.timeAcc += cdt
	local c = getChar(); local parts = getCharParts(c); local cam = workspace.CurrentCamera
	if not parts or not parts.torso or not parts.hrp or not parts.hum or not cam then return end

	if CTRL.blastTimer > 0 then CTRL.blastTimer = math.max(0, CTRL.blastTimer - cdt) end
	if CTRL.hitMarkerTimer > 0 then CTRL.hitMarkerTimer = math.max(0, CTRL.hitMarkerTimer - cdt) end
	if CTRL.inspectTimer > 0 then CTRL.inspectTimer = math.max(0, CTRL.inspectTimer - cdt); if CTRL.inspectTimer <= 0 then CTRL.inspecting = false end end

	if CTRL.transition == "equip" then
		CTRL.transAlpha = math.min(1, CTRL.transAlpha + cdt / CFG.equipTime)
		if CTRL.transAlpha >= 1 then CTRL.transition = nil; CTRL.equipped = true; CTRL.equipSettle = 1.0; enterFirstPerson() end
	elseif CTRL.transition == "holster" then
		CTRL.transAlpha = math.max(0, CTRL.transAlpha - cdt / CFG.holsterTime)
		if CTRL.transAlpha <= 0 then CTRL.transition = nil; CTRL.equipped = false end
	end

	if CTRL.zoomOutActive and not CTRL.equipped and CTRL.transition ~= "equip" then
		CTRL.zoomOutAlpha = math.min(1, CTRL.zoomOutAlpha + cdt / CFG.zoomOutTime)
		local s = 1 - (1 - CTRL.zoomOutAlpha) ^ 3
		pcall(function() plr.CameraMinZoomDistance = 0.5 + (CTRL.zoomOutTarget - 0.5) * s end)
		if CTRL.zoomOutAlpha >= 1 then
			CTRL.zoomOutActive = false
			pcall(function()
				if CTRL.savedMinZoom ~= nil then plr.CameraMinZoomDistance = CTRL.savedMinZoom end
				if CTRL.savedMaxZoom ~= nil then plr.CameraMaxZoomDistance = CTRL.savedMaxZoom end
			end)
		end
	end

	if CTRL.zoomOutActive and not CTRL.equipped and CTRL.transition ~= "equip" then
		CTRL.zoomOutAlpha = math.min(1, CTRL.zoomOutAlpha + cdt / CFG.zoomOutTime)
		local s = 1 - (1 - CTRL.zoomOutAlpha) ^ 3
		pcall(function() plr.CameraMinZoomDistance = 0.5 + (CTRL.zoomOutTarget - 0.5) * s end)
		if CTRL.zoomOutAlpha >= 1 then
			CTRL.zoomOutActive = false
			pcall(function()
				if CTRL.savedMinZoom ~= nil then plr.CameraMinZoomDistance = CTRL.savedMinZoom end
				if CTRL.savedMaxZoom ~= nil then plr.CameraMaxZoomDistance = CTRL.savedMaxZoom end
			end)
		end
	end

	local kd = 1 - math.exp(-10 * cdt)
	CTRL.camKickPitch *= (1 - kd); CTRL.camKickYaw *= (1 - kd); CTRL.camKickRoll *= (1 - kd)
	CTRL.fovKick *= (1 - math.min(1, cdt * 12))

	if CTRL.equipped then
		if plr.CameraMode ~= Enum.CameraMode.LockFirstPerson then enterFirstPerson() end
		local wantBeam = (CTRL.beamHold or CTRL.beamToggle)
		CTRL.beamAlpha += ((wantBeam and 1 or 0) - CTRL.beamAlpha) * (1 - math.exp(-14 * cdt))
		if wantBeam and not CTRL.held then tryGrab(cam) end
		if not wantBeam and CTRL.held then releaseHeld(CTRL.held.vel * 0.25) end
		cam.FieldOfView += ((CFG.baseFOV + CTRL.fovKick) - cam.FieldOfView) * (1 - math.exp(-16 * cdt))

		local px, py, pz = CTRL.camKickPitch, CTRL.camKickYaw, CTRL.camKickRoll + CTRL.leanAlpha * math.rad(-4.5)
		if math.abs(px) > 1e-5 or math.abs(py) > 1e-5 or math.abs(pz) > 1e-5 then
			local rot = CFrame.Angles(px, py, pz)
			cam.CFrame = cam.CFrame * rot
			CTRL.camAppliedRot = rot; CTRL.camLastLook = cam.CFrame.LookVector; CTRL.camLastUp = cam.CFrame.UpVector; CTRL.camHasOffset = true
		end
	end

	stepCustomMovement(cdt, cam, parts)
	stepPhysicsProps(cdt, cam)
	hideLocalRealBody(parts, true)
	applyLocalVisuals(evaluateRig(cdt, cam, parts))
	updateProceduralDrawingVFX(cdt, cam)
	updateHUD(cam)
	updateMobileHUD()
end)

STATE.connections[#STATE.connections + 1] = RunService.Heartbeat:Connect(function()
	if not STATE.alive then return end
	if _G.WuzGravStop then cleanup(); return end
	if CTRL.serverBodyHidden ~= true then syncRealBodyVisibility(true) end
	dispatchF3X(os.clock())
end)

STATE.connections[#STATE.connections + 1] = UIS.JumpRequest:Connect(function()
	if not STATE.alive or _G.WuzGravStop or UIS:GetFocusedTextBox() or GuiService.MenuIsOpen then return end
	CTRL.jumpBuffer = 0.14
end)

STATE.connections[#STATE.connections + 1] = UIS.InputBegan:Connect(function(input, processed)
	if not STATE.alive or _G.WuzGravStop or UIS:GetFocusedTextBox() or GuiService.MenuIsOpen then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if not processed then puntOrBlast(workspace.CurrentCamera) end
		return
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		if not processed and CTRL.equipped and CTRL.transition == nil then
			CTRL.beamHold = true; CTRL.inspecting = false; playSFX("claw", 0.5)
		end
		return
	end
	if processed then return end
	local k = input.KeyCode
	if k == Enum.KeyCode.F or k == Enum.KeyCode.One then toggleEquip()
	elseif k == Enum.KeyCode.Q then
		if CTRL.equipped and CTRL.transition == nil then
			CTRL.beamToggle = not CTRL.beamToggle; CTRL.inspecting = false
			if not CTRL.beamToggle and CTRL.held then releaseHeld(nil) end
		end
	elseif k == Enum.KeyCode.G then toggleSuperMode()
	elseif k == Enum.KeyCode.R then
		if CTRL.held then
			CTRL.rotatingHeld = true
		elseif CTRL.equipped and CTRL.transition == nil and CTRL.lastCorePos then
			CTRL.clawSnap = 0.75; playSFX("claw", 0.7, 1.15)
			spawnBurst(CTRL.lastCorePos, (CTRL.lastMuzzleCF and CTRL.lastMuzzleCF.LookVector or Vector3.zAxis), 8, 10, 20, 0.6, 0.14, 0.24, 0)
		end
	elseif k == Enum.KeyCode.V then
		if CTRL.equipped and CTRL.transition == nil then
			CTRL.inspecting = not CTRL.inspecting; CTRL.inspectTimer = CTRL.inspecting and CFG.inspectTime or 0
			if CTRL.inspecting then playSFX("equip", 0.6, 1.2) end
		end
	elseif k == Enum.KeyCode.LeftControl then CTRL.crouchHold = true
	elseif k == Enum.KeyCode.C then CTRL.crouchToggle = not CTRL.crouchToggle
	elseif k == Enum.KeyCode.Space then CTRL.jumpBuffer = 0.14
	elseif k == Enum.KeyCode.T then paintAll(CFG.themeIdx + 1); playSFX("claw"); print("[WuzGrav] Theme:", THEMES[CFG.themeIdx].name)
	elseif k == Enum.KeyCode.B then builtCount = buildOrScan(); print(string.format("[WuzGrav] Rescan: %d/%d", builtCount, TOTAL))
	elseif k == Enum.KeyCode.F6 then cleanup() end
end)

STATE.connections[#STATE.connections + 1] = UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then CTRL.beamHold = false
	elseif input.KeyCode == Enum.KeyCode.R then CTRL.rotatingHeld = false
	elseif input.KeyCode == Enum.KeyCode.LeftControl then CTRL.crouchHold = false end
end)

STATE.connections[#STATE.connections + 1] = UIS.WindowFocusReleased:Connect(function() CTRL.beamHold = false; CTRL.rotatingHeld = false; CTRL.crouchHold = false; CTRL.touchLean = 0 end)

STATE.connections[#STATE.connections + 1] = UIS.InputChanged:Connect(function(input)
	if not STATE.alive or not CTRL.equipped then return end
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		CTRL.holdDist = math.clamp(CTRL.holdDist + input.Position.Z * 1.8, CFG.holdDistMin, CFG.holdDistMax)
	end
end)

STATE.connections[#STATE.connections + 1] = plr.CharacterAdded:Connect(function(newChar)
	STATE.cachedTool, STATE.cachedEndpoint, STATE.checkedBackpack = nil, nil, false
	CTRL.rayDirty, CTRL.serverBodyHidden, CTRL.moveRestored = true, nil, true
	CTRL.savedRealProps, CTRL.savedDefaultSounds, CTRL.moveVelXZ, CTRL.lowerYaw = {}, {}, V(), nil
	CTRL.controlChecked, CTRL.controlModule = false, nil
	hookCharDescendants(newChar)
	if CTRL.equipped or CTRL.transition ~= nil then
		releaseHeld(nil)
		CTRL.equipped, CTRL.transition, CTRL.beamHold, CTRL.beamToggle, CTRL.beamAlpha = false, nil, false, false, 0
		restoreCameraAndMouse()
	end
	task.delay(0.5, function() if STATE.alive and not _G.WuzGravStop then paintAll(CFG.themeIdx); syncRealBodyVisibility(true) end end)
end)

return {
	started = true, blocks = builtCount, total = TOTAL,
	theme = THEMES[CFG.themeIdx].name, soundMode = SFX.mode,
	drawingMode = DRAW.isSunc and "sUNC" or "UNC", mustEquipTool = STATE.mustEquipTool,
	mobileHUD = isMobileMode(),
}