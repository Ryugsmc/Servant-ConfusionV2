local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local DEFAULT_ADDON_URL = ""
local ADDON_LOCAL_FILE = "apex_presets_addon.json"
local WORK_FILE = "dmx_ui_work.json"
local SLOTS_FILE = "sy_design_slots.json"
local PREFS_FILE = "sy_design_prefs.json"

local guiParent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
if guiParent:FindFirstChild("SYDesignLightUI") then
    guiParent:FindFirstChild("SYDesignLightUI"):Destroy()
end
if _G.SY_DMX_BRIDGE_CLEANUP then
    pcall(_G.SY_DMX_BRIDGE_CLEANUP)
end

local FIXTURE_FOOTPRINTS = {
    clara = 16, strobe = 8, mapple = 16, parled = 6, fogger = 1, blinder = 4,
    flower = 18, pixel = 20, retro = 11, wall = 8, windmill = 8, sbar = 8, blinder2 = 12
}

local FIXTURE_LABELS = {
    clara = "Clara S19", strobe = "Strobe 1000W", mapple = "3 Daun Apel", parled = "Parled",
    fogger = "1000W Fogger", blinder = "Blinder 4x100", flower = "DMX Flower 150W",
    pixel = "Pixel Beam Bar", retro = "Retro Hex", wall = "Pencuci Dinding",
    windmill = "Kincir Angin", sbar = "Strobebar 142", blinder2 = "Blinder Ring 2x50W"
}

local FIXTURE_CAPABILITIES = {
    clara    = {hasPanTilt = true,  hasTiltOnly = false, isStatic = false, hasColor = true,  defaultFx = "clara_prism_8_rot"},
    pixel    = {hasPanTilt = false, hasTiltOnly = true,  isStatic = false, hasColor = true,  defaultFx = "pixel_rgb_alt"},
    strobe   = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = true,  defaultFx = "strobe_fx_matrix"},
    mapple   = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = true,  defaultFx = "mapple_rgb_cycle"},
    parled   = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = true,  defaultFx = "none"},
    fogger   = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = false, defaultFx = "none"},
    blinder  = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = false, defaultFx = "none"},
    flower   = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = true,  defaultFx = "none"},
    retro    = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = true,  defaultFx = "retro_spin_1"},
    wall     = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = true,  defaultFx = "wall_mix"},
    windmill = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = true,  defaultFx = "none"},
    sbar     = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = true,  defaultFx = "sbar_snake_rgb"},
    blinder2 = {hasPanTilt = false, hasTiltOnly = false, isStatic = true,  hasColor = true,  defaultFx = "none"}
}

local FIXTURE_DEFAULTS = {
    clara = {tilt=0.5, gobor=0, color=0, strobe=0, prism=0, pan=0.5, frost=0, ctrl=0, dim=1, focus=0.5, speed=0, gobo=0, prot=0, prism2=0},
    strobe = {shutter=0, col1=0, int=1, cont2=0, fx2=0, pos6=0.5, macro2=0, macro1=0},
    mapple = {rc3=0, mpos=0.5, rc1=0, rmac=0, mmode=0, astrobe=0, amac=0, acol=0, rstrobe=0, rdim=1, adim=1, rc2=0, bdim=1, bmac=0, bcol=0},
    parled = {strobe=0, dim=1, r=1, b=1, w=0, g=1},
    fogger = {fog=1},
    blinder = {d2=1, d3=1, d1=1, d4=1},
    flower = {str=0, b1=1, b2=1, d2=1, d1=1, g1=0, ms2=0, g2=0, mo2=0, mo1=0, m2=0, m1=0, ms1=0, s1=0, r1=1, r2=1, s2=0},
    pixel = {meff=0, astrb=0, astat=0, teff=0, mstrb=0, mdim=1, tilt=0.5, mmac=0, aeff=0, mb=1, mstat=0, mr=1, mespd=0, tspd=0, aespd=0, mg=1, adim=1, tsprd=0, zoom=0.5},
    retro = {str=0, mref=0, r=1, g=1, dins=1, eref=0, dref=1, mring=0, dring=1, ering=0, b=1},
    wall = {strobe=0, dim=1, r=1, b=1, eff=0, g=1, spd=0},
    windmill = {str=0, eo=0, dim=1, b=1, ei=0, rot=0, g=1, r=1},
    sbar = {strobe=0, dim=1, r=1, b=1, eff=0, g=1, spd=0},
    blinder2 = {strobe=0, bl=1, pod1=1, g=1, reff=0, b=1, dim=1, rspd=0, amb=1, r=1, ring=1, pod2=1}
}

local FIXTURE_DIM_KEYS = {
    clara = {"dim"},
    strobe = {"int"},
    mapple = {"rdim", "adim", "bdim"},
    parled = {"dim"},
    fogger = {"fog"},
    blinder = {"d1", "d2", "d3", "d4"},
    flower = {"d1", "d2"},
    pixel = {"mdim", "adim"},
    retro = {"dins", "dref", "dring"},
    wall = {"dim"},
    windmill = {"dim"},
    sbar = {"dim"},
    blinder2 = {"dim", "ring", "pod1", "pod2"}
}

local QUICK_FX_CATALOG = {
    {id="none", label="Normal (Off)", apply=function(ov) end},
    {id="clara_prism_5", label="Clara: Prism 5 Lurus", apply=function(ov) ov.prism = 18/255; ov.prot = 0 end},
    {id="clara_prism_8_rot", label="Clara: Prism 8 Muter", apply=function(ov) ov.prism = 56/255; ov.prot = 0.45 end},
    {id="clara_prism_12_rot", label="Clara: Prism 12 Muter", apply=function(ov) ov.prism = 80/255; ov.prot = 0.55 end},
    {id="clara_prism_20", label="Clara: Prism 20 Full", apply=function(ov) ov.prism = 140/255; ov.prot = 0.60 end},
    {id="clara_gobo_purple", label="Clara: Gobo Ungu Putih", apply=function(ov) ov.gobo = 80/255; ov.focus = 0.2 end},
    {id="clara_gobo_red", label="Clara: Gobo Merah Putih", apply=function(ov) ov.gobo = 132/255; ov.focus = 0.2 end},
    {id="clara_gobo_4split", label="Clara: Gobo 4 Bagian", apply=function(ov) ov.gobo = 255/255; ov.focus = 1.0 end},
    {id="strobe_fx_matrix", label="Strobe: Matriks Kotak", apply=function(ov) ov.fx2 = 89/255; ov.shutter = 0.65 end},
    {id="strobe_fx_boxline", label="Strobe: Garis Kotak", apply=function(ov) ov.fx2 = 111/255; ov.shutter = 0.70 end},
    {id="strobe_fx_zig", label="Strobe: Zig-Zag N", apply=function(ov) ov.fx2 = 118/255; ov.shutter = 0.75 end},
    {id="strobe_fx_fire", label="Strobe: Muncul Api", apply=function(ov) ov.fx2 = 134/255; ov.shutter = 0.80 end},
    {id="strobe_fx_wave", label="Strobe: Gelombang/Tangga", apply=function(ov) ov.fx2 = 205/255; ov.shutter = 0.80 end},
    {id="mapple_rgb_cycle", label="3 Daun: Ganti RGB", apply=function(ov) ov.mmode = 134/255; ov.rmac = 100/255; ov.amac = 100/255; ov.bmac = 100/255 end},
    {id="mapple_ybp", label="3 Daun: Kuning-Biru-Ungu", apply=function(ov) ov.mmode = 255/255 end},
    {id="pixel_6b_6r", label="Pixel: 6 Biru 6 Merah", apply=function(ov) ov.meff = 67/255; ov.mespd = 0.65 end},
    {id="pixel_rgb_alt", label="Pixel: RGB Ganti", apply=function(ov) ov.meff = 165/255; ov.mespd = 0.70 end},
    {id="pixel_dots_step", label="Pixel: Titik Berkurang", apply=function(ov) ov.mmac = 160/255; ov.mespd = 0.75 end},
    {id="pixel_arrow", label="Pixel: Panah Jalan", apply=function(ov) ov.mmac = 255/255; ov.mespd = 0.80 end},
    {id="retro_alt_center", label="Retro: Pinggir-Tengah Ganti", apply=function(ov) ov.ering = 26/255; ov.eref = 26/255 end},
    {id="retro_spin_1", label="Retro: Ring Muter 1-1", apply=function(ov) ov.ering = 79/255; ov.eref = 79/255 end},
    {id="retro_spin_3", label="Retro: Ring Muter 3-3", apply=function(ov) ov.ering = 113/255; ov.eref = 113/255 end},
    {id="retro_slide", label="Retro: Animasi Geser", apply=function(ov) ov.ering = 139/255; ov.eref = 139/255 end},
    {id="sbar_snake_rgb", label="Strobebar: Ular Warna", apply=function(ov) ov.eff = 44/255; ov.spd = 0.70 end},
    {id="sbar_wave_fast", label="Strobebar: Ombak Cepat", apply=function(ov) ov.eff = 132/255; ov.spd = 0.80 end},
    {id="sbar_wave_low", label="Strobebar: Ombak Rendah", apply=function(ov) ov.eff = 141/255; ov.spd = 0.75 end},
    {id="sbar_arrows", label="Strobebar: Panah Sapuan", apply=function(ov) ov.eff = 175/255; ov.spd = 0.80 end},
    {id="sbar_illusion", label="Strobebar: Kotak Ilusi", apply=function(ov) ov.eff = 227/255; ov.spd = 0.75 end},
    {id="wall_mix", label="Wallwasher: Mix Warna", apply=function(ov) ov.eff = 255/255; ov.spd = 0.65 end}
}

local ADDON_DB = {
    version = 15,
    brand = "SY-DESIGN-LIGHT",
    multiPresets = {
        {name="[YT] K5 Maximal: Sapu Kiri Putih-Biru",pattern="wave_pan",rate=2.6,glide=0.4,duration=6,colorId="cyan"},
        {name="[YT] K5 Maximal: Prism 12 Kuning-Hijau",pattern="dyn_prism_drop",rate=3.0,glide=0.35,duration=8,colorId="yellow"},
        {name="[YT] K5 Maximal: Drop Blinder Kuning",pattern="all_flash",rate=4.8,glide=0.0,duration=4,colorId="yellow"},
        {name="Circle Putar",pattern="circle",rate=2.2,glide=0.45,duration=8,colorId="cyan"},
        {name="Circle Cepat",pattern="circle",rate=3.8,glide=0.35,duration=6,colorId="blue"},
        {name="Figure-8 Angka 8",pattern="fig8",rate=2.0,glide=0.45,duration=8,colorId="magenta"},
        {name="Figure-8 Kencang",pattern="fig8",rate=3.4,glide=0.3,duration=6,colorId="rainbow"},
        {name="Sapu Kiri-Kanan",pattern="wave_pan",rate=2.5,glide=0.4,duration=6,colorId="cyan"},
        {name="Sapu Pelan Halus",pattern="wave_pan",rate=1.3,glide=0.65,duration=8,colorId="blue"},
        {name="Ombak Naik-Turun",pattern="wave_tilt",rate=2.5,glide=0.4,duration=6,colorId="yellow"},
        {name="Fly-Out Tembak Atas",pattern="fly_out",rate=3.0,glide=0.25,duration=6,colorId="none"},
        {name="Diamond Wajik",pattern="diamond",rate=2.3,glide=0.4,duration=8,colorId="green"},
        {name="Kotak Square Path",pattern="box_path",rate=2.4,glide=0.3,duration=8,colorId="red"},
        {name="Heart / Hati",pattern="heart",rate=2.0,glide=0.45,duration=8,colorId="magenta"},
        {name="Zig-Zag Tajam",pattern="zigzag",rate=3.2,glide=0.15,duration=6,colorId="yellow"},
        {name="Flash Serempak",pattern="all_flash",rate=4.5,glide=0.0,duration=4,colorId="none"},
        {name="[FX] RGB Shift Circle",pattern="dyn_rgb_circle",rate=2.5,glide=0.4,duration=8,colorId="rainbow"},
        {name="[FX] Prism Drop",pattern="dyn_prism_drop",rate=2.6,glide=0.35,duration=8,colorId="cyan"},
        {name="[FX] Strobe Drop",pattern="dyn_strobe_drop",rate=3.0,glide=0.3,duration=8,colorId="red"},
        {name="[YT] Salima: Sapu & Prism 12",pattern="dyn_prism_drop",rate=2.8,glide=0.4,duration=8,colorId="magenta"},
        {name="[YT] Riswanda: Kipas Hijau-Kuning",pattern="dyn_rgb_circle",rate=2.8,glide=0.4,duration=8,colorId="green"},
        {name="[YT] Riswanda: Kedip Oranye Drop",pattern="dyn_strobe_drop",rate=4.2,glide=0.15,duration=6,colorId="red"},
        {name="[YT] Tejowangi: Tembak Langit",pattern="fly_out",rate=3.0,glide=0.25,duration=6,colorId="none"},
        {name="[YT] Tejowangi: Drop Flash Full",pattern="all_flash",rate=4.5,glide=0.0,duration=4,colorId="cyan"}
    },
    indepPresets = {
        {name="[YT] K5 Maximal: Kipas Kuning-Ungu Prism",pattern="fan_io",rate=2.8,glide=0.4,duration=8,colorId="yellow"},
        {name="[YT] K5 Maximal: Silang X Kuning-Hijau",pattern="cross_x",rate=3.0,glide=0.35,duration=8,colorId="green"},
        {name="[YT] K5 Maximal: Strobe X Merah-Putih",pattern="odd_even",rate=4.5,glide=0.0,duration=6,colorId="red"},
        {name="[YT] K5 Maximal: Sapu Miring Putih Es",pattern="stair_tilt",rate=2.8,glide=0.4,duration=6,colorId="none"},
        {name="Circle Chase Wave",pattern="circle",rate=2.4,glide=0.45,duration=8,colorId="cyan"},
        {name="Circle Cermin Wing",pattern="circle_mirror",rate=2.4,glide=0.45,duration=8,colorId="blue"},
        {name="Circle Selang-Seling",pattern="cross_x",rate=2.6,glide=0.35,duration=8,colorId="magenta"},
        {name="Kipas Cermin Fan",pattern="fan_io",rate=2.4,glide=0.4,duration=8,colorId="green"},
        {name="Kipas Silang X-Cross",pattern="cross_x",rate=2.8,glide=0.35,duration=8,colorId="cyan"},
        {name="Tilt Cermin Wing",pattern="tilt_mirror",rate=2.5,glide=0.4,duration=6,colorId="yellow"},
        {name="Tangga Tilt Naik",pattern="stair_tilt",rate=2.8,glide=0.3,duration=6,colorId="blue"},
        {name="Center Focus Pinch",pattern="center_pinch",rate=2.3,glide=0.4,duration=8,colorId="magenta"},
        {name="Silang Ping-Pong",pattern="pingpong",rate=3.0,glide=0.25,duration=6,colorId="red"},
        {name="Ballyhoo Acak",pattern="ballyhoo",rate=2.6,glide=0.35,duration=8,colorId="rainbow"},
        {name="Ganjil / Genap",pattern="odd_even",rate=4.0,glide=0.0,duration=4,colorId="cyan"},
        {name="Lampu Lari (Runner)",pattern="runner",rate=4.5,glide=0.1,duration=6,colorId="rainbow"},
        {name="Bounce Kiri-Kanan",pattern="bounce_lr",rate=4.0,glide=0.15,duration=6,colorId="yellow"},
        {name="Police Split",pattern="police_split",rate=6.0,glide=0.0,duration=4,colorId="none"},
        {name="[FX] Beam -> Prism 8",pattern="dyn_prism_drop",rate=2.4,glide=0.35,duration=8,colorId="blue"},
        {name="[FX] Sweep -> Strobe",pattern="dyn_strobe_drop",rate=2.8,glide=0.3,duration=8,colorId="red"},
        {name="[FX] Gobo Morph",pattern="dyn_gobo_morph",rate=2.2,glide=0.35,duration=8,colorId="magenta"},
        {name="[YT] Salima: Beam Kipas Ungu-Biru",pattern="fan_io",rate=2.8,glide=0.4,duration=8,colorId="blue"},
        {name="[YT] Salima: Jari-Jari Ular Putar",pattern="runner",rate=3.8,glide=0.15,duration=6,colorId="magenta"},
        {name="[YT] Riswanda: Roda Prism 12 Cermin",pattern="circle_mirror",rate=3.0,glide=0.4,duration=8,colorId="green"},
        {name="[YT] Riswanda: Jari Kedip Ganjil-Genap",pattern="odd_even",rate=4.2,glide=0.0,duration=6,colorId="yellow"},
        {name="[YT] Tejowangi: Silang X Rainbow",pattern="cross_x",rate=3.0,glide=0.35,duration=8,colorId="rainbow"},
        {name="[YT] Tejowangi: Kotak Luar Runner",pattern="runner",rate=4.0,glide=0.15,duration=6,colorId="red"},
        {name="[YT] Tejowangi: Hexagon Bounce",pattern="bounce_lr",rate=3.8,glide=0.2,duration=6,colorId="cyan"},
        {name="[YT] Tejowangi: Kelopak Ganjil-Genap",pattern="odd_even",rate=3.6,glide=0.0,duration=6,colorId="blue"}
    },
    dmxLayoutTemplates = {},
    fullPackagesMulti = {},
    fullPackagesIndep = {},
    notesEffects0To255 = {},
    previewTemplates = {
        {name="K5 X-Silang + Sayap",shape="xcross"},
        {name="Lingkaran (Circle)",shape="circle"},
        {name="Circle + Palang (Kosong Tengah)",shape="circle_palang"},
        {name="Baris Lurus",shape="line"},
        {name="Sayap Kiri-Kanan",shape="wings"},
        {name="Kotak (Square)",shape="square"},
        {name="Segitiga",shape="triangle"},
        {name="Segi Lima",shape="pentagon"},
        {name="Segi Enam",shape="hexagon"},
        {name="X-Cross Stage",shape="xcross"}
    }
}

local uiPrefs = {
    lang = "Indo",
    themeName = "RK Minimalist",
    uiScale = 1.0,
    winWidth = 530,
    winHeight = 365,
    iconScale = 1.0,
    autoSave = true,
    activeSlot = 1,
    addonUrl = DEFAULT_ADDON_URL,
    dmxLinkEnabled = true,
    dmxDimMaxOnStart = true,
    vehiclesFolder = "Vehicles",
    vehicleName = "",
    remoteName = "UDP_DMXDATA",
    maxUniverses = 8,
    dmxTickRate = 30,
    dmxKeepalive = 0.25
}

local function deepCopy(orig)
    if type(orig) ~= "table" then return orig end
    local copy = {}
    for k, v in pairs(orig) do copy[deepCopy(k)] = deepCopy(v) end
    return copy
end

local function makeFullV(fixtureType, overrides)
    local t = string.lower(tostring(fixtureType or "clara"))
    local base = FIXTURE_DEFAULTS[t] or FIXTURE_DEFAULTS.clara
    local v = deepCopy(base)
    if type(overrides) == "table" then
        for k, val in pairs(overrides) do
            if v[k] ~= nil then v[k] = math.clamp(tonumber(val) or 0, 0, 1) end
        end
    end
    return v
end

-- KONEKSI GAME (KENDARAAN + BOUNDINGBOX + DIMMER MAX + UDP_DMXDATA)
local SY_GAME_LINK = {
    vehicle = nil,
    remotes = {},
    lastScan = -10,
    connected = false,
    status = "Menunggu kendaraan...",
    dimmerMaxActive = true,
    blackout = false,
    packetsSent = 0
}

local TYPEBOX_TO_TYPE = {
    ClaraS14 = "clara", Clara_S14 = "clara", ClaraS19 = "clara",
    Blinder_4X100 = "blinder", Blinder4x100 = "blinder",
    Parled = "parled", STROBE_1000W = "strobe", Strobe_1000W = "strobe",
    DMX_900W_Fogger = "fogger", Fogger_1000W = "fogger",
    Mapple = "mapple", Maple = "mapple", Flower = "flower",
    Pixel = "pixel", Retro = "retro", Wall = "wall",
    Windmill = "windmill", SBar = "sbar", Strobebar = "sbar", Blinder2 = "blinder2"
}

local function sySetDimmerMax(fix, isMax)
    if not fix then return end
    local t = string.lower(tostring(fix.t or "clara"))
    fix.v = fix.v or makeFullV(t)
    local val = (isMax ~= false) and 1 or 0
    for _, dk in ipairs(FIXTURE_DIM_KEYS[t] or {"dim"}) do
        if fix.v[dk] ~= nil then fix.v[dk] = val end
    end
end

local function sySetAllDimmerMax(isMax, rigList)
    SY_GAME_LINK.dimmerMaxActive = (isMax ~= false)
    for _, fix in ipairs(rigList or {}) do
        sySetDimmerMax(fix, SY_GAME_LINK.dimmerMaxActive)
    end
end

local function syFindVehicle()
    local fname = tostring(uiPrefs.vehiclesFolder or "Vehicles")
    local root = (fname ~= "" and workspace:FindFirstChild(fname)) or workspace
    local vn = string.lower(tostring(uiPrefs.vehicleName or ""))
    local me = LocalPlayer and string.lower(LocalPlayer.Name) or ""
    local dn = LocalPlayer and string.lower(LocalPlayer.DisplayName) or ""
    local uid = LocalPlayer and tostring(LocalPlayer.UserId) or ""

    local function owned(m)
        if not m or not LocalPlayer then return false end
        local mn = string.lower(m.Name)
        if (me ~= "" and string.find(mn, me, 1, true)) or (dn ~= "" and mn == dn) then return true end
        for _, attr in ipairs({"Owner", "OwnerName", "Player", "PlayerName", "OwnerUserId", "UserId"}) do
            local av = m:GetAttribute(attr)
            if av ~= nil then
                local s = string.lower(tostring(av))
                if s == me or s == dn or s == uid then return true end
            end
        end
        local ov = m:FindFirstChild("Owner")
        if ov then
            if ov:IsA("ObjectValue") and ov.Value == LocalPlayer then return true end
            if ov:IsA("StringValue") and string.lower(ov.Value) == me then return true end
        end
        return false
    end

    local char = LocalPlayer and LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    local cur = seat
    while cur and cur ~= workspace do
        if cur.Parent == root then
            if (owned(cur) or (seat and seat:IsA("VehicleSeat"))) and (vn == "" or string.lower(cur.Name) == vn) then
                SY_GAME_LINK.vehicle = cur
                return cur
            end
            break
        end
        cur = cur.Parent
    end

    local now = os.clock()
    if now - SY_GAME_LINK.lastScan < 2.0 and SY_GAME_LINK.vehicle and SY_GAME_LINK.vehicle.Parent then
        return SY_GAME_LINK.vehicle
    end
    SY_GAME_LINK.lastScan = now

    for _, child in ipairs(root:GetChildren()) do
        if child:IsA("Model") and (vn == "" or string.lower(child.Name) == vn) and owned(child) then
            SY_GAME_LINK.vehicle = child
            return child
        end
    end

    SY_GAME_LINK.vehicle = nil
    return nil
end

local function syScanRemotes()
    local veh = syFindVehicle()
    local list = {}
    local rName = tostring(uiPrefs.remoteName or "UDP_DMXDATA")
    if veh and veh.Parent then
        for _, d in ipairs(veh:GetDescendants()) do
            if d:IsA("RemoteEvent") and d.Name == rName then
                table.insert(list, d)
            end
        end
    end
    SY_GAME_LINK.remotes = list
    SY_GAME_LINK.connected = (#list > 0)
    if SY_GAME_LINK.connected then
        SY_GAME_LINK.status = "Terhubung: " .. veh.Name
    elseif veh then
        SY_GAME_LINK.status = "Remote tidak ada di " .. veh.Name
    else
        SY_GAME_LINK.status = "Kendaraan belum terdeteksi"
    end
    return list
end

local function syImportBoundingBoxes()
    local veh = syFindVehicle()
    if not veh then return nil, "Kendaraan tidak ditemukan" end
    local boxes = {}
    for _, d in ipairs(veh:GetDescendants()) do
        if d.Name == "BoundingBox" and d:GetAttribute("TypeBox") then
            table.insert(boxes, d)
        end
    end
    table.sort(boxes, function(a, b)
        local ua = tonumber(a:GetAttribute("DMXUniverse")) or 1
        local ub = tonumber(b:GetAttribute("DMXUniverse")) or 1
        if ua ~= ub then return ua < ub end
        return (tonumber(a:GetAttribute("DMXAddress")) or 1) < (tonumber(b:GetAttribute("DMXAddress")) or 1)
    end)

    local maxU = math.clamp(math.floor(tonumber(uiPrefs.maxUniverses) or 8), 1, 16)
    local rig = {}
    for i, box in ipairs(boxes) do
        local ftype = TYPEBOX_TO_TYPE[tostring(box:GetAttribute("TypeBox"))]
        if ftype then
            local u = math.clamp(math.floor(tonumber(box:GetAttribute("DMXUniverse")) or 1), 1, maxU)
            local a = math.clamp(math.floor(tonumber(box:GetAttribute("DMXAddress")) or 1), 1, 512)
            local vInit = makeFullV(ftype)
            if SY_GAME_LINK.dimmerMaxActive then
                sySetDimmerMax({t = ftype, v = vInit}, true)
            end
            table.insert(rig, {
                u = u, a = a, t = ftype,
                x = math.clamp(0.15 + ((i - 1) % 6) * 0.14, 0.05, 0.95),
                y = math.clamp(0.18 + math.floor((i - 1) / 6) * 0.22, 0.08, 0.92),
                v = vInit
            })
        end
    end
    if #rig == 0 then return nil, "Tidak ada BoundingBox valid di kendaraan" end
    return rig, "Impor " .. #rig .. " fixture dari " .. veh.Name
end

local function syWriteFixtureChannels(unis, ftype, uni, addr, vals, scale)
    local t = string.lower(tostring(ftype or "clara"))
    local maxU = math.clamp(math.floor(tonumber(uiPrefs.maxUniverses) or 8), 1, 16)
    local u = math.clamp(math.floor(tonumber(uni) or 1), 1, maxU)
    local a = math.clamp(math.floor(tonumber(addr) or 1), 1, 512)
    local v = vals or makeFullV(t)

    local dimSet = {}
    for _, k in ipairs(FIXTURE_DIM_KEYS[t] or {"dim"}) do dimSet[k] = true end

    local function chVal(key, defVal)
        local n = math.clamp(tonumber(v[key]) or (defVal or 0), 0, 1)
        if dimSet[key] then n = math.clamp(n * scale, 0, 1) end
        return n
    end

    local function put(off, bVal)
        local ch = a + off - 1
        if ch >= 1 and ch <= 512 then
            unis[u] = unis[u] or table.create(512, 0)
            unis[u][ch] = math.clamp(math.floor((bVal or 0) + 0.5), 0, 255)
        end
    end

    if t == "clara" then
        local p16 = math.floor(chVal("pan", 0.5) * 65535 + 0.5)
        local t16 = math.floor(chVal("tilt", 0.5) * 65535 + 0.5)
        put(1, p16 // 256); put(2, t16 // 256); put(3, p16 % 256); put(4, t16 % 256)
        put(5, chVal("speed", 0) * 255); put(6, chVal("frost", 0) * 255); put(7, chVal("strobe", 0) * 255)
        put(8, chVal("dim", 1) * 255); put(9, chVal("color", 0) * 255); put(10, chVal("gobo", 0) * 255)
        put(11, chVal("gobor", 0) * 255); put(12, chVal("prism", 0) * 255); put(13, chVal("focus", 0.5) * 255)
        put(14, chVal("prism2", 0) * 255); put(15, chVal("prot", 0) * 255); put(16, chVal("ctrl", 0) * 255)
    elseif t == "strobe" then
        put(1, chVal("int", 1) * 255); put(2, chVal("shutter", 0) * 255); put(3, chVal("macro1", 0) * 255)
        put(4, chVal("macro2", 0) * 255); put(5, chVal("cont2", 0) * 255); put(6, chVal("fx2", 0) * 255)
        put(7, chVal("pos6", 0.5) * 255); put(8, chVal("col1", 0) * 255)
    elseif t == "parled" then
        put(1, chVal("dim", 1) * 255); put(2, chVal("r", 1) * 255); put(3, chVal("g", 1) * 255)
        put(4, chVal("b", 1) * 255); put(5, chVal("w", 0) * 255); put(6, chVal("strobe", 0) * 255)
    elseif t == "fogger" then
        put(1, chVal("fog", 1) * 255)
    elseif t == "blinder" then
        put(1, chVal("d1", 1) * 255); put(2, chVal("d2", 1) * 255)
        put(3, chVal("d3", 1) * 255); put(4, chVal("d4", 1) * 255)
    elseif t == "mapple" then
        put(1, chVal("rdim", 1) * 255); put(2, chVal("rstrobe", 0) * 255); put(3, chVal("rmac", 0) * 255)
        put(4, chVal("rc1", 0) * 255); put(5, chVal("rc2", 0) * 255); put(6, chVal("rc3", 0) * 255)
        put(7, chVal("adim", 1) * 255); put(8, chVal("astrobe", 0) * 255); put(9, chVal("amac", 0) * 255)
        put(10, chVal("acol", 0) * 255); put(11, chVal("bdim", 1) * 255); put(12, chVal("bmac", 0) * 255)
        put(13, chVal("bcol", 0) * 255); put(14, chVal("mmode", 0) * 255); put(15, chVal("mpos", 0.5) * 255)
    elseif t == "retro" then
        put(1, chVal("dins", 1) * 255); put(2, chVal("r", 1) * 255); put(3, chVal("g", 1) * 255)
        put(4, chVal("b", 1) * 255); put(5, chVal("str", 0) * 255); put(6, chVal("dring", 1) * 255)
        put(7, chVal("ering", 0) * 255); put(8, chVal("mring", 0) * 255); put(9, chVal("dref", 1) * 255)
        put(10, chVal("eref", 0) * 255); put(11, chVal("mref", 0) * 255)
    elseif t == "sbar" or t == "wall" then
        put(1, chVal("dim", 1) * 255); put(2, chVal("r", 1) * 255); put(3, chVal("g", 1) * 255)
        put(4, chVal("b", 1) * 255); put(5, chVal("strobe", 0) * 255); put(6, chVal("eff", 0) * 255)
        put(7, chVal("spd", 0) * 255)
    elseif t == "windmill" then
        put(1, chVal("dim", 1) * 255); put(2, chVal("r", 1) * 255); put(3, chVal("g", 1) * 255)
        put(4, chVal("b", 1) * 255); put(5, chVal("str", 0) * 255); put(6, chVal("rot", 0) * 255)
        put(7, chVal("ei", 0) * 255); put(8, chVal("eo", 0) * 255)
    elseif t == "flower" then
        put(1, chVal("d1", 1) * 255); put(2, chVal("d2", 1) * 255); put(3, chVal("str", 0) * 255)
        put(4, chVal("r1", 1) * 255); put(5, chVal("g1", 0) * 255); put(6, chVal("b1", 1) * 255)
        put(7, chVal("r2", 1) * 255); put(8, chVal("g2", 0) * 255); put(9, chVal("b2", 1) * 255)
        put(10, chVal("m1", 0) * 255); put(11, chVal("m2", 0) * 255); put(12, chVal("s1", 0) * 255)
        put(13, chVal("s2", 0) * 255)
    elseif t == "pixel" then
        put(1, chVal("tilt", 0.5) * 255); put(2, chVal("tspd", 0) * 255); put(3, chVal("mdim", 1) * 255)
        put(4, chVal("mr", 1) * 255); put(5, chVal("mg", 1) * 255); put(6, chVal("mb", 1) * 255)
        put(7, chVal("mstrb", 0) * 255); put(8, chVal("mmac", 0) * 255); put(9, chVal("meff", 0) * 255)
        put(10, chVal("mespd", 0) * 255); put(11, chVal("adim", 1) * 255); put(12, chVal("astrb", 0) * 255)
        put(13, chVal("aeff", 0) * 255); put(14, chVal("aespd", 0) * 255); put(15, chVal("zoom", 0.5) * 255)
    elseif t == "blinder2" then
        put(1, chVal("dim", 1) * 255); put(2, chVal("r", 1) * 255); put(3, chVal("g", 1) * 255)
        put(4, chVal("b", 1) * 255); put(5, chVal("amb", 1) * 255); put(6, chVal("bl", 1) * 255)
        put(7, chVal("strobe", 0) * 255); put(8, chVal("ring", 1) * 255); put(9, chVal("pod1", 1) * 255)
        put(10, chVal("pod2", 1) * 255); put(11, chVal("reff", 0) * 255); put(12, chVal("rspd", 0) * 255)
    end
end

local function syToBuf512(arr)
    local b = buffer.create(512)
    for i = 1, 512 do
        local v = arr[i]
        if v and v > 0 then buffer.writeu8(b, i - 1, v) end
    end
    return b
end

local function syStartBridge(getRigFn, getFrameFn, getMasterFn)
    local lastTick, lastSend, prevArr, prevBuf = 0, {}, {}, {}
    local scanT = task.spawn(function()
        while true do
            if uiPrefs.dmxLinkEnabled ~= false then
                syScanRemotes()
            else
                SY_GAME_LINK.connected = false
                SY_GAME_LINK.status = "DMX Link Nonaktif"
            end
            task.wait(1.5)
        end
    end)

    local hb = RunService.Heartbeat:Connect(function()
        if uiPrefs.dmxLinkEnabled == false then return end
        local tickRate = math.clamp(tonumber(uiPrefs.dmxTickRate) or SY_GAME_LINK.tickRate or 30, 10, 60)
        local keepalive = tonumber(uiPrefs.dmxKeepalive) or SY_GAME_LINK.keepalive or 0.25
        local now = os.clock()
        if now - lastTick < (1 / tickRate) then return end
        lastTick = now
        if #SY_GAME_LINK.remotes == 0 then return end

        local rig = getRigFn and getRigFn() or {}
        local frameMap = getFrameFn and getFrameFn() or nil
        local gm = getMasterFn and getMasterFn() or 100
        local scale = SY_GAME_LINK.blackout and 0 or math.clamp((tonumber(gm) or 100) / 100, 0, 1)

        local unis = {}
        for idx, fix in ipairs(rig) do
            local fEntry = frameMap and frameMap[tostring(idx)]
            local vTbl = (fEntry and fEntry.v) or fix.v
            if SY_GAME_LINK.dimmerMaxActive and not SY_GAME_LINK.blackout then
                local dims = FIXTURE_DIM_KEYS[string.lower(tostring(fix.t or "clara"))] or {"dim"}
                local anyDim = false
                for _, dk in ipairs(dims) do
                    if (vTbl[dk] or 0) > 0 then anyDim = true; break end
                end
                if not anyDim then
                    for _, dk in ipairs(dims) do
                        if vTbl[dk] ~= nil then vTbl[dk] = 1 end
                    end
                end
            end
            syWriteFixtureChannels(unis, fix.t, fix.u or 1, fix.a or 1, vTbl, scale)
        end

        local hi = 0
        for u, arr in pairs(unis) do
            local p, chg = prevArr[u], false
            if not p then
                chg = true
            else
                for i = 1, 512 do
                    if p[i] ~= arr[i] then chg = true; break end
                end
            end
            if chg or not prevBuf[u] then
                prevBuf[u] = syToBuf512(arr)
                prevArr[u] = arr
            end
            if (chg or (now - (lastSend[u] or 0)) >= keepalive) and u > hi then
                hi = u
            end
        end

        if hi > 0 then
            local payload = {}
            for u = 1, hi do
                if unis[u] and prevBuf[u] then
                    payload[u] = prevBuf[u]
                    lastSend[u] = now
                end
            end
            for _, rem in ipairs(SY_GAME_LINK.remotes) do
                if rem.Parent then
                    local ok = pcall(rem.FireServer, rem, payload)
                    if ok then SY_GAME_LINK.packetsSent = SY_GAME_LINK.packetsSent + 1 end
                end
            end
        end
    end)

    return function()
        pcall(task.cancel, scanT)
        if hb then pcall(function() hb:Disconnect() end) end
    end
end
local function loadPrefs()
    if isfile and readfile and isfile(PREFS_FILE) then
        local ok, raw = pcall(readfile, PREFS_FILE)
        if ok and type(raw) == "string" and #raw > 0 then
            local ok2, dec = pcall(function() return HttpService:JSONDecode(raw) end)
            if ok2 and type(dec) == "table" then
                for k, v in pairs(dec) do
                    if uiPrefs[k] ~= nil then uiPrefs[k] = v end
                end
                uiPrefs.uiScale = math.clamp(tonumber(uiPrefs.uiScale) or 1.0, 0.35, 1.40)
                uiPrefs.winWidth = math.clamp(math.floor(tonumber(uiPrefs.winWidth) or 530), 360, 920)
                uiPrefs.winHeight = math.clamp(math.floor(tonumber(uiPrefs.winHeight) or 365), 260, 720)
                uiPrefs.maxUniverses = math.clamp(math.floor(tonumber(uiPrefs.maxUniverses) or 8), 1, 16)
                uiPrefs.dmxTickRate = math.clamp(math.floor(tonumber(uiPrefs.dmxTickRate) or 30), 10, 60)
            end
        end
    end
    if uiScaleObj then uiScaleObj.Scale = uiPrefs.uiScale end
    SY_GAME_LINK.dimmerMaxActive = (uiPrefs.dmxDimMaxOnStart ~= false)
end

local function savePrefs()
    if writefile then
        local ok, enc = pcall(function() return HttpService:JSONEncode(uiPrefs) end)
        if ok then pcall(writefile, PREFS_FILE, string.gsub(enc, "[\n]", "")) end
    end
end

local function loadAddonData(customUrl)
    local raw = nil
    local targetUrl = (customUrl and #customUrl > 0) and customUrl or uiPrefs.addonUrl
    if targetUrl and #targetUrl > 0 then
        local ok, res = pcall(function() return game:HttpGet(targetUrl) end)
        if ok and type(res) == "string" and #res > 0 then
            raw = res
            if writefile then pcall(writefile, ADDON_LOCAL_FILE, raw) end
        end
    end
    if not raw and isfile and readfile and isfile(ADDON_LOCAL_FILE) then
        local ok, data = pcall(readfile, ADDON_LOCAL_FILE)
        if ok and type(data) == "string" and #data > 0 then raw = data end
    end
    if raw then
        local ok, dec = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok and type(dec) == "table" then
            ADDON_DB.version = tonumber(dec.version) or ADDON_DB.version
            if type(dec.multiPresets) == "table" and #dec.multiPresets > 0 then ADDON_DB.multiPresets = dec.multiPresets end
            if type(dec.indepPresets) == "table" and #dec.indepPresets > 0 then ADDON_DB.indepPresets = dec.indepPresets end
            if type(dec.dmxLayoutTemplates) == "table" and #dec.dmxLayoutTemplates > 0 then ADDON_DB.dmxLayoutTemplates = dec.dmxLayoutTemplates end
            if type(dec.fullPackagesMulti) == "table" then ADDON_DB.fullPackagesMulti = dec.fullPackagesMulti end
            if type(dec.fullPackagesIndep) == "table" then ADDON_DB.fullPackagesIndep = dec.fullPackagesIndep end
            if type(dec.previewTemplates) == "table" and #dec.previewTemplates > 0 then ADDON_DB.previewTemplates = dec.previewTemplates end
            if type(dec.notesEffects0To255) == "table" and #dec.notesEffects0To255 > 0 then ADDON_DB.notesEffects0To255 = dec.notesEffects0To255 end
            return true
        end
    end
    return false
end

local function createBlankWorkData()
    return {
        v = 3, gm = 100, fade = 0, sg = {}, keys = {}, eff = {},
        chase = {off = 0, seq = false, dir = ">", scope = "all", glide = 0, rate = 1, steps = {}},
        cues = {},
        rig = {
            {u = 1, a = 1,   x = 0.14, y = 0.18, t = "clara",    v = makeFullV("clara")},
            {u = 1, a = 17,  x = 0.32, y = 0.18, t = "blinder2", v = makeFullV("blinder2")},
            {u = 1, a = 29,  x = 0.50, y = 0.18, t = "mapple",   v = makeFullV("mapple")},
            {u = 1, a = 45,  x = 0.68, y = 0.18, t = "retro",    v = makeFullV("retro")},
            {u = 1, a = 56,  x = 0.86, y = 0.18, t = "pixel",    v = makeFullV("pixel")},
            {u = 1, a = 76,  x = 0.14, y = 0.48, t = "sbar",     v = makeFullV("sbar")},
            {u = 1, a = 84,  x = 0.38, y = 0.48, t = "wall",     v = makeFullV("wall")},
            {u = 1, a = 92,  x = 0.62, y = 0.48, t = "flower",   v = makeFullV("flower")},
            {u = 1, a = 110, x = 0.86, y = 0.48, t = "windmill", v = makeFullV("windmill")},
            {u = 1, a = 118, x = 0.14, y = 0.78, t = "strobe",   v = makeFullV("strobe")},
            {u = 1, a = 126, x = 0.38, y = 0.78, t = "parled",   v = makeFullV("parled")},
            {u = 1, a = 132, x = 0.62, y = 0.78, t = "blinder",  v = makeFullV("blinder")},
            {u = 1, a = 136, x = 0.86, y = 0.78, t = "fogger",   v = makeFullV("fogger")}
        }
    }
end

local function sanitizeWorkStructure(data)
    if type(data) ~= "table" then data = createBlankWorkData() end
    data.v = 3
    data.gm = math.clamp(tonumber(data.gm) or 100, 0, 100)
    data.fade = math.max(0, tonumber(data.fade) or 0)
    data.sg = data.sg or {}
    data.keys = data.keys or {}
    data.eff = type(data.eff) == "table" and data.eff or {}
    data.rig = type(data.rig) == "table" and data.rig or {}
    local seenUA = {}
    local cleanRig = {}
    for _, fix in ipairs(data.rig) do
        local u = math.max(1, math.floor(tonumber(fix.u) or 1))
        local a = math.clamp(math.floor(tonumber(fix.a) or 1), 1, 512)
        local key = u .. ":" .. a
        if not seenUA[key] then
            seenUA[key] = true
            local t = string.lower(tostring(fix.t or "clara"))
            table.insert(cleanRig, {
                u = u, a = a, t = t,
                x = math.clamp(tonumber(fix.x) or 0.5, 0.05, 0.95),
                y = math.clamp(tonumber(fix.y) or 0.5, 0.08, 0.92),
                v = makeFullV(t, fix.v)
            })
        end
    end
    data.rig = cleanRig
    data.chase = data.chase or {off = 0, seq = false, dir = ">", scope = "all", glide = 0, rate = 1, steps = {}}
    if type(data.cues) ~= "table" then data.cues = {} end
    return data
end

local slotStore = {
    slots = {
        ["1"] = {name = "Project Utama", previewCounts = {}, data = createBlankWorkData()},
        ["2"] = {name = "Show Carnival", previewCounts = {}, data = createBlankWorkData()},
        ["3"] = {name = "Backup Rig 3", previewCounts = {}, data = createBlankWorkData()},
        ["4"] = {name = "Backup Rig 4", previewCounts = {}, data = createBlankWorkData()},
        ["5"] = {name = "Backup Rig 5", previewCounts = {}, data = createBlankWorkData()},
        ["6"] = {name = "Backup Rig 6", previewCounts = {}, data = createBlankWorkData()}
    }
}

local function loadSlots()
    if isfile and readfile and isfile(SLOTS_FILE) then
        local ok, raw = pcall(readfile, SLOTS_FILE)
        if ok and type(raw) == "string" and #raw > 0 then
            local ok2, dec = pcall(function() return HttpService:JSONDecode(raw) end)
            if ok2 and type(dec) == "table" and type(dec.slots) == "table" then
                for k, v in pairs(dec.slots) do
                    if slotStore.slots[k] and type(v) == "table" then
                        slotStore.slots[k].name = v.name or slotStore.slots[k].name
                        slotStore.slots[k].previewCounts = type(v.previewCounts) == "table" and v.previewCounts or {}
                        slotStore.slots[k].data = sanitizeWorkStructure(v.data)
                    end
                end
            end
        end
    end
    if isfile and readfile and isfile(WORK_FILE) then
        local ok, raw = pcall(readfile, WORK_FILE)
        if ok and type(raw) == "string" and #raw > 0 then
            local ok2, dec = pcall(function() return HttpService:JSONDecode(raw) end)
            if ok2 and type(dec) == "table" then
                local curS = tostring(uiPrefs.activeSlot)
                if slotStore.slots[curS] then
                    slotStore.slots[curS].data = sanitizeWorkStructure(dec)
                end
            end
        end
    end
end

loadPrefs()
loadAddonData()
loadSlots()

local workData = slotStore.slots[tostring(uiPrefs.activeSlot)].data
local previewCounts = slotStore.slots[tostring(uiPrefs.activeSlot)].previewCounts
if SY_GAME_LINK.dimmerMaxActive then
    sySetAllDimmerMax(true, workData.rig)
end

local function saveToWorkAndSlot(overwriteWork)
    workData = sanitizeWorkStructure(workData)
    local curKey = tostring(uiPrefs.activeSlot)
    slotStore.slots[curKey].data = workData
    slotStore.slots[curKey].previewCounts = previewCounts
    if writefile then
        local okS, encS = pcall(function() return HttpService:JSONEncode(slotStore) end)
        if okS then pcall(writefile, SLOTS_FILE, string.gsub(encS, "[\n]", "")) end
        if overwriteWork then
            local exportPayload = deepCopy(workData)
            for _, fix in ipairs(exportPayload.rig) do fix.u = nil end
            for _, cObj in pairs(exportPayload.cues) do
                if type(cObj) == "table" then cObj._syTracks = nil end
            end
            local okW, encW = pcall(function() return HttpService:JSONEncode(exportPayload) end)
            if not okW then return false, "ENCODE ERROR" end
            local okF, err = pcall(writefile, WORK_FILE, string.gsub(encW, "[\n]", ""))
            if not okF then return false, tostring(err) end
            return true, "TIMPA & SIMPAN -> " .. WORK_FILE
        end
        return true, "SLOT #" .. curKey .. " TERSIMPAN"
    end
    return false, "EXECUTOR TANPA WRITEFILE"
end

local state = {
    cuePage = 1,
    cueId = "1",
    cueSearch = "",
    cueOnlyFilled = false,
    stepRate = 2.4,
    stepGlide = 0.35,
    presetCat = "multi",
    activeTrackRigIdx = 1,
    selectedChipIdx = nil,
    addressTracks = {},
    compiledSteps = {},
    stepTimelineLabels = {},
    curPan = 0.5, curTilt = 0.5, curDim = 1.0, curColor = 0.0, curStrobe = 0.0,
    livePreviewOn = true,
    previewView = "top",
    layoutEditMode = false,
    dmxType = "clara",
    dmxMode = "independen",
    dmxCount = 4,
    dmxStartAddr = 1,
    dmxUniverse = 1,
    runtimeRig = {}
}

local UI = {themeBindings = {}, chips = {}, pages = {}, tabs = {}, fn = {}, activeTab = "dmx"}

local LANG_PACK = {
    ["Indo"] = {start="MULAI", data="DATA SLOT", setting="SETTING", dmx="DMX", arrange="ARRANGE", preset="PRESET", move="MOVEMENT", cue="CUE", preview="PREVIEW", set="SETTING"},
    ["Gen Z"] = {start="GASKEUN", data="SAVE SLOT", setting="ATUR-ATUR", dmx="DMX", arrange="PAKET GG", preset="PRESET", move="GERAK", cue="CUE", preview="PREVIEW", set="SETELAN"},
    ["Inggris"] = {start="START", data="SLOTS", setting="SETTINGS", dmx="DMX", arrange="ARRANGE", preset="PRESETS", move="MOVE", cue="CUES", preview="PREVIEW", set="SETTINGS"},
    ["Jawa"] = {start="MIWITI", data="DATA SLOT", setting="SETELAN", dmx="DMX", arrange="ARRANGE", preset="PRESET", move="OBAH", cue="CUE", preview="PREVIEW", set="SETELAN"},
    ["Sunda"] = {start="MIMITI", data="DATA SLOT", setting="SETELAN", dmx="DMX", arrange="ARRANGE", preset="PRESET", move="GERAK", cue="CUE", preview="PREVIEW", set="SETELAN"},
    ["India"] = {start="SHURU", data="DATA SLOT", setting="SETTING", dmx="DMX", arrange="ARRANGE", preset="PRESET", move="CHAL", cue="CUE", preview="PREVIEW", set="SETTING"}
}

local function tr(key)
    local p = LANG_PACK[uiPrefs.lang] or LANG_PACK["Indo"]
    return p[key] or string.upper(key)
end

local THEMES = {
    ["RK Minimalist"] = {
        bg = Color3.fromRGB(14, 14, 16), surface = Color3.fromRGB(22, 22, 25), header = Color3.fromRGB(22, 22, 25),
        accent = Color3.fromRGB(255, 92, 57), secondary = Color3.fromRGB(82, 196, 122), danger = Color3.fromRGB(230, 72, 72),
        ink = Color3.fromRGB(236, 236, 238), subInk = Color3.fromRGB(132, 132, 142), chipBg = Color3.fromRGB(33, 33, 38),
        canvas = Color3.fromRGB(10, 10, 12), btnText = Color3.fromRGB(14, 14, 16), headerText = Color3.fromRGB(236, 236, 238),
        stroke = Color3.fromRGB(50, 50, 57)
    },
    ["SY Violet"] = {
        bg = Color3.fromRGB(15, 14, 21), surface = Color3.fromRGB(24, 22, 34), header = Color3.fromRGB(30, 24, 46),
        accent = Color3.fromRGB(168, 85, 247), secondary = Color3.fromRGB(236, 72, 153), danger = Color3.fromRGB(239, 68, 68),
        ink = Color3.fromRGB(242, 240, 250), subInk = Color3.fromRGB(150, 145, 175), chipBg = Color3.fromRGB(34, 31, 48),
        canvas = Color3.fromRGB(10, 9, 14), btnText = Color3.fromRGB(255, 255, 255), headerText = Color3.fromRGB(245, 243, 255),
        stroke = Color3.fromRGB(64, 52, 92)
    },
    ["OLED Pure"] = {
        bg = Color3.fromRGB(8, 8, 10), surface = Color3.fromRGB(16, 17, 20), header = Color3.fromRGB(16, 17, 20),
        accent = Color3.fromRGB(46, 168, 255), secondary = Color3.fromRGB(245, 176, 65), danger = Color3.fromRGB(230, 72, 72),
        ink = Color3.fromRGB(238, 240, 244), subInk = Color3.fromRGB(135, 140, 150), chipBg = Color3.fromRGB(26, 28, 34),
        canvas = Color3.fromRGB(4, 4, 5), btnText = Color3.fromRGB(10, 10, 12), headerText = Color3.fromRGB(238, 240, 244),
        stroke = Color3.fromRGB(44, 47, 56)
    }
}

local PRESET_COLORS = {
    {id="none", name="Def", swatch=Color3.fromRGB(220, 225, 235), r=1, g=1, b=1, cw=0.0},
    {id="red", name="Merah", swatch=Color3.fromRGB(240, 50, 50), r=1, g=0, b=0, cw=0.15},
    {id="green", name="Hijau", swatch=Color3.fromRGB(45, 215, 90), r=0, g=1, b=0, cw=0.30},
    {id="blue", name="Biru", swatch=Color3.fromRGB(50, 120, 250), r=0, g=0, b=1, cw=0.45},
    {id="cyan", name="Cyan", swatch=Color3.fromRGB(40, 225, 235), r=0, g=1, b=1, cw=0.55},
    {id="magenta", name="Ungu", swatch=Color3.fromRGB(190, 75, 250), r=0.8, g=0.2, b=1, cw=0.70},
    {id="yellow", name="Kuning", swatch=Color3.fromRGB(250, 210, 40), r=1, g=0.85, b=0, cw=0.22},
    {id="rainbow", name="RGB", swatch=Color3.fromRGB(255, 130, 210), r=1, g=1, b=1, cw=0.5, isRainbow=true}
}

local function getColorObj(id)
    for _, c in ipairs(PRESET_COLORS) do
        if c.id == id then return c end
    end
    return PRESET_COLORS[1]
end

local function applyColorToFixV(fixType, vTbl, colorId, phase01)
    local t = string.lower(tostring(fixType or "clara"))
    local cObj = getColorObj(colorId or "none")
    local r, g, b, cw = cObj.r, cObj.g, cObj.b, cObj.cw
    if cObj.isRainbow then
        local hue = (phase01 or 0) % 1
        local col = Color3.fromHSV(hue, 1, 1)
        r, g, b = col.R, col.G, col.B
        cw = hue
    end
    if t == "clara" then
        if vTbl.color ~= nil then vTbl.color = cw end
    elseif t == "parled" or t == "sbar" or t == "wall" or t == "windmill" then
        if vTbl.r ~= nil then vTbl.r = r end
        if vTbl.g ~= nil then vTbl.g = g end
        if vTbl.b ~= nil then vTbl.b = b end
    elseif t == "retro" then
        if vTbl.r ~= nil then vTbl.r = r end
        if vTbl.g ~= nil then vTbl.g = g end
        if vTbl.b ~= nil then vTbl.b = b end
    elseif t == "pixel" then
        if vTbl.mr ~= nil then vTbl.mr = r end
        if vTbl.mg ~= nil then vTbl.mg = g end
        if vTbl.mb ~= nil then vTbl.mb = b end
    elseif t == "flower" then
        if vTbl.r1 ~= nil then vTbl.r1 = r end
        if vTbl.g1 ~= nil then vTbl.g1 = g end
        if vTbl.b1 ~= nil then vTbl.b1 = b end
        if vTbl.r2 ~= nil then vTbl.r2 = b end
        if vTbl.g2 ~= nil then vTbl.g2 = r end
        if vTbl.b2 ~= nil then vTbl.b2 = g end
    elseif t == "blinder2" then
        if vTbl.r ~= nil then vTbl.r = r end
        if vTbl.g ~= nil then vTbl.g = g end
        if vTbl.b ~= nil then vTbl.b = b end
    end
end

local function getQuickFxById(fxId)
    for _, q in ipairs(QUICK_FX_CATALOG) do
        if q.id == fxId then return q end
    end
    return QUICK_FX_CATALOG[1]
end

local function getDefaultFxForType(fixType)
    local cap = FIXTURE_CAPABILITIES[string.lower(tostring(fixType or "clara"))]
    return (cap and cap.defaultFx) or "none"
end

local function getTrackListForRig(rigList)
    local tracks = {}
    for idx, fix in ipairs(rigList or workData.rig) do
        local t = string.lower(tostring(fix.t or "clara"))
        local cap = FIXTURE_CAPABILITIES[t] or FIXTURE_CAPABILITIES.clara
        local u = tonumber(fix.u) or 1
        table.insert(tracks, {
            rigIdx = idx,
            label = string.format("U%d A%d", u, fix.a),
            shortLabel = string.format("A%d", fix.a),
            fixType = t,
            addr = fix.a,
            uni = u,
            caps = cap
        })
    end
    return tracks
end

local function makeChip(name, pattern, fxId, colorId, rate, glide, duration, targetScope)
    return {
        name = name or "Chip",
        pattern = pattern or "circle",
        fxId = fxId or "none",
        colorId = colorId or "none",
        rate = rate or state.stepRate or 2.4,
        glide = glide or state.stepGlide or 0.35,
        duration = duration or 6,
        targetScope = targetScope or "all",
        stepNotes = {}
    }
end

local function computePatternCoords(pattern, i, n, stepIdx, totalSteps)
    local tPhase = ((i - 1) / math.max(1, n)) + ((stepIdx - 1) / math.max(1, totalSteps))
    local ang = tPhase * math.pi * 2
    local pan, tilt = 0.5, 0.5
    if pattern == "circle" or pattern == "dyn_rgb_circle" then
        pan = 0.5 + math.cos(ang) * 0.35
        tilt = 0.5 + math.sin(ang) * 0.35
    elseif pattern == "circle_mirror" then
        local dir = (i % 2 == 0) and -1 or 1
        pan = 0.5 + math.cos(ang * dir) * 0.35
        tilt = 0.5 + math.sin(ang) * 0.32
    elseif pattern == "fig8" then
        pan = 0.5 + math.sin(ang) * 0.38
        tilt = 0.5 + math.sin(ang * 2) * 0.25
    elseif pattern == "wave_pan" or pattern == "dyn_prism_drop" then
        pan = 0.15 + ((tPhase) % 1) * 0.70
        tilt = 0.45 + math.sin(ang * 0.5) * 0.15
    elseif pattern == "wave_tilt" or pattern == "dyn_strobe_drop" then
        pan = 0.2 + ((i - 1) / math.max(1, n - 1)) * 0.6
        tilt = 0.5 + math.sin(ang) * 0.38
    elseif pattern == "fly_out" then
        local pNorm = (stepIdx - 1) / math.max(1, totalSteps - 1)
        pan = 0.2 + ((i - 1) / math.max(1, n - 1)) * 0.6
        tilt = 0.82 - pNorm * 0.68
    elseif pattern == "diamond" then
        local p2 = (tPhase * 4) % 4
        if p2 < 1 then pan, tilt = 0.5 + p2 * 0.3, 0.2 + p2 * 0.3
        elseif p2 < 2 then local k = p2 - 1; pan, tilt = 0.8 - k * 0.3, 0.5 + k * 0.3
        elseif p2 < 3 then local k = p2 - 2; pan, tilt = 0.5 - k * 0.3, 0.8 - k * 0.3
        else local k = p2 - 3; pan, tilt = 0.2 + k * 0.3, 0.5 - k * 0.3 end
    elseif pattern == "box_path" then
        local p4 = math.floor((tPhase * 4) % 4)
        local corners = {{0.2, 0.2}, {0.8, 0.2}, {0.8, 0.8}, {0.2, 0.8}}
        pan, tilt = corners[p4 + 1][1], corners[p4 + 1][2]
    elseif pattern == "heart" then
        local s = ang
        pan = 0.5 + (16 * (math.sin(s) ^ 3)) * 0.022
        tilt = 0.45 - (13 * math.cos(s) - 5 * math.cos(2 * s) - 2 * math.cos(3 * s) - math.cos(4 * s)) * 0.022
    elseif pattern == "zigzag" then
        pan = (stepIdx % 2 == 1) and 0.2 or 0.8
        tilt = 0.2 + ((i - 1) / math.max(1, n - 1)) * 0.6
    elseif pattern == "all_flash" then
        pan, tilt = 0.5, 0.35
    elseif pattern == "fan_io" then
        local mid = (n + 1) / 2
        local spread = (i - mid) / math.max(1, mid)
        local pulse = math.sin((stepIdx / math.max(1, totalSteps)) * math.pi * 2)
        pan = math.clamp(0.5 + spread * 0.38 * (0.6 + 0.4 * pulse), 0.1, 0.9)
        tilt = math.clamp(0.5 - math.abs(spread) * 0.25 + pulse * 0.15, 0.15, 0.85)
    elseif pattern == "cross_x" then
        local flip = ((i + stepIdx) % 2 == 0)
        pan = flip and 0.25 or 0.75
        tilt = (i % 2 == 0) and 0.25 or 0.75
    elseif pattern == "tilt_mirror" then
        local half = (i <= math.ceil(n / 2)) and 1 or -1
        pan = 0.25 + ((i - 1) / math.max(1, n - 1)) * 0.5
        tilt = math.clamp(0.5 + math.sin(ang) * 0.35 * half, 0.12, 0.88)
    elseif pattern == "stair_tilt" then
        local stepProg = ((i - 1 + stepIdx - 1) % math.max(1, n)) / math.max(1, n - 1)
        pan = 0.2 + ((i - 1) / math.max(1, n - 1)) * 0.6
        tilt = 0.82 - stepProg * 0.64
    elseif pattern == "center_pinch" then
        local mid = (n + 1) / 2
        local dist = (i - mid) / math.max(1, mid)
        local squeeze = math.cos(ang)
        pan = math.clamp(0.5 + dist * 0.38 * squeeze, 0.12, 0.88)
        tilt = 0.5 + math.sin(ang) * 0.2
    elseif pattern == "pingpong" then
        local dir = (stepIdx % 2 == 1) and 1 or -1
        pan = 0.5 + dir * 0.35
        tilt = 0.5 - dir * 0.25
    elseif pattern == "ballyhoo" then
        pan = 0.5 + math.sin(ang * (1 + (i % 3))) * 0.35
        tilt = 0.5 + math.cos(ang * (1 + ((i + 1) % 3))) * 0.35
    elseif pattern == "odd_even" or pattern == "runner" or pattern == "bounce_lr" or pattern == "police_split" or pattern == "dyn_gobo_morph" then
        pan = 0.2 + ((i - 1) / math.max(1, n - 1)) * 0.6
        tilt = 0.3 + math.sin(ang) * 0.25
    end
    return math.clamp(pan, 0.05, 0.95), math.clamp(tilt, 0.05, 0.95)
end

local function generateStepsForChip(chip, trackList)
    local steps = {}
    local n = math.max(1, #trackList)
    local totalSteps = 8
    local pat = chip.pattern or "circle"
    local qfx = getQuickFxById(chip.fxId or "none")
    for s = 1, totalSteps do
        local frame = {}
        for idx, trk in ipairs(trackList) do
            local rKey = tostring(trk.rigIdx)
            local fixOrig = workData.rig[trk.rigIdx]
            local vStep = makeFullV(trk.fixType, fixOrig and fixOrig.v)
            if SY_GAME_LINK.dimmerMaxActive then
                sySetDimmerMax({t = trk.fixType, v = vStep}, true)
            end
            local pan, tilt = computePatternCoords(pat, idx, n, s, totalSteps)
            if trk.caps.hasPanTilt then
                if vStep.pan ~= nil then vStep.pan = pan end
                if vStep.tilt ~= nil then vStep.tilt = tilt end
            elseif trk.caps.hasTiltOnly then
                if vStep.tilt ~= nil then vStep.tilt = tilt end
            end
            if pat == "odd_even" then
                local activeOdd = ((s + idx) % 2 == 0)
                for _, dk in ipairs(FIXTURE_DIM_KEYS[trk.fixType] or {"dim"}) do
                    if vStep[dk] ~= nil then vStep[dk] = activeOdd and 1 or 0.12 end
                end
            elseif pat == "runner" then
                local activeRun = (((s - 1) % n) + 1 == idx)
                for _, dk in ipairs(FIXTURE_DIM_KEYS[trk.fixType] or {"dim"}) do
                    if vStep[dk] ~= nil then vStep[dk] = activeRun and 1 or 0.15 end
                end
            elseif pat == "all_flash" then
                local fl = (s % 2 == 1) and 1 or 0.2
                for _, dk in ipairs(FIXTURE_DIM_KEYS[trk.fixType] or {"dim"}) do
                    if vStep[dk] ~= nil then vStep[dk] = fl end
                end
            end
            applyColorToFixV(trk.fixType, vStep, chip.colorId, ((s - 1) / totalSteps) + ((idx - 1) / (n * 4)))
            if qfx and qfx.apply then
                qfx.apply(vStep)
            end
            frame[rKey] = {t = trk.fixType, v = vStep}
        end
        table.insert(steps, frame)
    end
    return steps
end

local function compileFromChips()
    local tracks = getTrackListForRig(workData.rig)
    state.addressTracks = tracks
    if not state.activeTrackRigIdx or state.activeTrackRigIdx < 1 or state.activeTrackRigIdx > #workData.rig then
        state.activeTrackRigIdx = 1
    end
    local compiled = {}
    local labels = {}
    for _, ch in ipairs(UI.chips) do
        local chSteps = generateStepsForChip(ch, tracks)
        for sIdx, fMap in ipairs(chSteps) do
            table.insert(compiled, fMap)
            table.insert(labels, string.format("%s #%d", ch.name, sIdx))
        end
    end
    state.compiledSteps = compiled
    state.stepTimelineLabels = labels
end

local function applyChipInstantToRig(chip)
    if not chip then return end
    local tracks = getTrackListForRig(workData.rig)
    local n = math.max(1, #tracks)
    local qfx = getQuickFxById(chip.fxId or "none")
    for idx, trk in ipairs(tracks) do
        local fix = workData.rig[trk.rigIdx]
        if fix then
            fix.v = fix.v or makeFullV(trk.fixType)
            if SY_GAME_LINK.dimmerMaxActive then
                sySetDimmerMax(fix, true)
            end
            local pan, tilt = computePatternCoords(chip.pattern or "circle", idx, n, 1, 8)
            if trk.caps.hasPanTilt then
                if fix.v.pan ~= nil then fix.v.pan = pan end
                if fix.v.tilt ~= nil then fix.v.tilt = tilt end
            elseif trk.caps.hasTiltOnly then
                if fix.v.tilt ~= nil then fix.v.tilt = tilt end
            end
            applyColorToFixV(trk.fixType, fix.v, chip.colorId, (idx - 1) / n)
            if qfx and qfx.apply then
                qfx.apply(fix.v)
            end
        end
    end
end

local function addChip(name, pattern, fxId, colorId, rate, glide, duration, targetScope, instantApply)
    local ch = makeChip(name, pattern, fxId, colorId, rate, glide, duration, targetScope)
    table.insert(UI.chips, ch)
    state.selectedChipIdx = #UI.chips
    state.stepRate = ch.rate
    state.stepGlide = ch.glide
    compileFromChips()
    if instantApply then
        applyChipInstantToRig(ch)
    end
    if uiPrefs.autoSave then saveToWorkAndSlot(false) end
    if UI.fn.refreshChipList then UI.fn.refreshChipList() end
    if UI.fn.refreshPreview then UI.fn.refreshPreview() end
end

local function loadArrangementPackage(pkgName, catMode)
    local srcMap = (catMode == "indep") and ADDON_DB.fullPackagesIndep or ADDON_DB.fullPackagesMulti
    local pkg = srcMap and srcMap[pkgName]
    if type(pkg) == "table" then
        if type(pkg.rig) == "table" and #pkg.rig > 0 then
            workData.rig = sanitizeWorkStructure({rig = pkg.rig}).rig
            if SY_GAME_LINK.dimmerMaxActive then
                sySetAllDimmerMax(true, workData.rig)
            end
        end
        UI.chips = {}
        if type(pkg.chips) == "table" then
            for _, c in ipairs(pkg.chips) do
                table.insert(UI.chips, makeChip(c.name, c.pattern, c.fxId, c.colorId, c.rate, c.glide, c.duration, c.targetScope))
            end
        end
        state.selectedChipIdx = (#UI.chips > 0) and 1 or nil
        compileFromChips()
        if uiPrefs.autoSave then saveToWorkAndSlot(true) end
        if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
        return true
    end
    return false
end

local function applyDmxLayoutTemplate(tpl)
    if type(tpl) ~= "table" then return false end
    local newRig = {}
    local rows = tpl.rows or tpl.fixtures or {}
    if type(rows) == "table" and #rows > 0 then
        for i, item in ipairs(rows) do
            local t = string.lower(tostring(item.t or item.type or "clara"))
            local u = math.max(1, math.floor(tonumber(item.u) or state.dmxUniverse or 1))
            local a = math.clamp(math.floor(tonumber(item.a) or item.addr or ((i - 1) * 16 + 1)), 1, 512)
            local vInit = makeFullV(t, item.v)
            if SY_GAME_LINK.dimmerMaxActive then
                sySetDimmerMax({t = t, v = vInit}, true)
            end
            table.insert(newRig, {
                u = u, a = a, t = t,
                x = math.clamp(tonumber(item.x) or (0.14 + ((i - 1) % 6) * 0.14), 0.05, 0.95),
                y = math.clamp(tonumber(item.y) or (0.18 + math.floor((i - 1) / 6) * 0.22), 0.08, 0.92),
                v = vInit
            })
        end
        workData.rig = sanitizeWorkStructure({rig = newRig}).rig
        if uiPrefs.autoSave then saveToWorkAndSlot(true) end
        if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
        return true
    end
    return false
end

local function bindTheme(obj, role, prop)
    table.insert(UI.themeBindings, {obj = obj, role = role, prop = prop})
end

local function getTheme()
    return THEMES[uiPrefs.themeName] or THEMES["RK Minimalist"]
end

local function styleBox(guiObj, rad)
    local th = getTheme()
    local st = guiObj:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
    st.Color = th.stroke; st.Thickness = 1; st.Parent = guiObj
    local cr = guiObj:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
    cr.CornerRadius = UDim.new(0, rad or 4); cr.Parent = guiObj
end

local function applyTheme()
    local th = getTheme()
    for _, b in ipairs(UI.themeBindings) do
        if b.obj and b.obj.Parent then
            local col = th[b.role]
            if col then pcall(function() b.obj[b.prop] = col end) end
        end
    end
    for _, st in ipairs(guiParent:GetDescendants()) do
        if st:IsA("UIStroke") and st:IsDescendantOf(screen) then
            st.Color = th.stroke
        end
    end
end

local function makeDraggable(handle, target, onClick)
    local dragging, dragIn, dStart, sPos, moved
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; moved = false; dStart = i.Position; sPos = target.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onClick then onClick() end
                end
            end)
        end
    end)
    handle.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then dragIn = i end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if i == dragIn and dragging then
            local d = i.Position - dStart
            if d.Magnitude > 5 then moved = true end
            target.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
        end
    end)
end

local screen = Instance.new("ScreenGui")
screen.Name = "SYDesignLightUI"; screen.ResetOnSpawn = false; screen.IgnoreGuiInset = true; screen.ZIndexBehavior = Enum.ZIndexBehavior.Global; screen.Parent = guiParent
local uiScaleObj = Instance.new("UIScale", screen); uiScaleObj.Scale = uiPrefs.uiScale

local miniBtn = Instance.new("TextButton", screen)
miniBtn.Name = "SYMiniBtn"; miniBtn.Size = UDim2.new(0, 74, 0, 26); miniBtn.Position = UDim2.new(0, 14, 0, 72)
miniBtn.Text = "SY-DMX"; miniBtn.Font = Enum.Font.GothamBold; miniBtn.TextSize = 11; miniBtn.Visible = false
bindTheme(miniBtn, "header", "BackgroundColor3"); bindTheme(miniBtn, "headerText", "TextColor3"); styleBox(miniBtn, 6)

local win = Instance.new("Frame", screen)
win.Name = "SYMainWin"; win.Size = UDim2.new(0, uiPrefs.winWidth, 0, uiPrefs.winHeight); win.Position = UDim2.new(0.5, -uiPrefs.winWidth/2, 0.5, -uiPrefs.winHeight/2)
bindTheme(win, "bg", "BackgroundColor3"); styleBox(win, 6)

local topBar = Instance.new("Frame", win)
topBar.Size = UDim2.new(1, 0, 0, 28); bindTheme(topBar, "header", "BackgroundColor3")
local topLine = Instance.new("Frame", topBar); topLine.Size = UDim2.new(1, 0, 0, 1); topLine.Position = UDim2.new(0, 0, 1, -1); topLine.BorderSizePixel = 0; bindTheme(topLine, "stroke", "BackgroundColor3")

local titleLbl = Instance.new("TextLabel", topBar)
titleLbl.Size = UDim2.new(1, -210, 1, 0); titleLbl.Position = UDim2.new(0, 10, 0, 0); titleLbl.BackgroundTransparency = 1
titleLbl.Text = "SY-DESIGN-LIGHT"; titleLbl.Font = Enum.Font.GothamBold; titleLbl.TextSize = 11; titleLbl.TextXAlignment = Enum.TextXAlignment.Left
bindTheme(titleLbl, "headerText", "TextColor3")

local statusLbl = Instance.new("TextLabel", topBar)
statusLbl.Size = UDim2.new(0, 128, 1, 0); statusLbl.Position = UDim2.new(1, -206, 0, 0); statusLbl.BackgroundTransparency = 1
statusLbl.Text = SY_GAME_LINK.status; statusLbl.Font = Enum.Font.Gotham; statusLbl.TextSize = 9; statusLbl.TextXAlignment = Enum.TextXAlignment.Right; statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
bindTheme(statusLbl, "subInk", "TextColor3")

local dimMaxTopBtn = Instance.new("TextButton", topBar)
dimMaxTopBtn.Size = UDim2.new(0, 48, 0, 18); dimMaxTopBtn.Position = UDim2.new(1, -74, 0, 5); dimMaxTopBtn.Font = Enum.Font.GothamBold; dimMaxTopBtn.TextSize = 9
styleBox(dimMaxTopBtn, 3)

local function refreshDimMaxButton()
    local isOn = SY_GAME_LINK.dimmerMaxActive
    dimMaxTopBtn.Text = isOn and "DIM:MAX" or "DIM:0"
    dimMaxTopBtn.BackgroundColor3 = isOn and getTheme().secondary or getTheme().chipBg
    dimMaxTopBtn.TextColor3 = isOn and getTheme().btnText or getTheme().ink
end

dimMaxTopBtn.MouseButton1Click:Connect(function()
    sySetAllDimmerMax(not SY_GAME_LINK.dimmerMaxActive, workData.rig)
    uiPrefs.dmxDimMaxOnStart = SY_GAME_LINK.dimmerMaxActive
    savePrefs()
    refreshDimMaxButton()
    if UI.fn.refreshPreview then UI.fn.refreshPreview() end
end)

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 20, 0, 18); minBtn.Position = UDim2.new(1, -24, 0, 5); minBtn.Text = "-"; minBtn.Font = Enum.Font.GothamBold; minBtn.TextSize = 12
bindTheme(minBtn, "chipBg", "BackgroundColor3"); bindTheme(minBtn, "ink", "TextColor3"); styleBox(minBtn, 3)

minBtn.MouseButton1Click:Connect(function()
    win.Visible = false; miniBtn.Visible = true
end)
makeDraggable(miniBtn, miniBtn, function()
    miniBtn.Visible = false; win.Visible = true
end)
makeDraggable(topBar, win)

local tabBar = Instance.new("ScrollingFrame", win)
tabBar.Size = UDim2.new(1, -8, 0, 24); tabBar.Position = UDim2.new(0, 4, 0, 31); tabBar.BackgroundTransparency = 1; tabBar.ScrollBarThickness = 2
tabBar.CanvasSize = UDim2.new(0, 560, 0, 0); tabBar.AutomaticCanvasSize = Enum.AutomaticSize.X; tabBar.ScrollingDirection = Enum.ScrollingDirection.X
local tabLayout = Instance.new("UIListLayout", tabBar); tabLayout.FillDirection = Enum.FillDirection.Horizontal; tabLayout.Padding = UDim.new(0, 4); tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center

local bodyFrame = Instance.new("Frame", win)
bodyFrame.Size = UDim2.new(1, -8, 1, -61); bodyFrame.Position = UDim2.new(0, 4, 0, 58); bodyFrame.BackgroundTransparency = 1

local TAB_DEFS = {
    {id = "dmx",     key = "dmx"},
    {id = "arrange", key = "arrange"},
    {id = "preset",  key = "preset"},
    {id = "move",    key = "move"},
    {id = "cue",     key = "cue"},
    {id = "preview", key = "preview"},
    {id = "setting", key = "setting"}
}

local function switchTab(id)
    UI.activeTab = id
    for k, pg in pairs(UI.pages) do pg.Visible = (k == id) end
    local th = getTheme()
    for k, tb in pairs(UI.tabs) do
        local active = (k == id)
        tb.BackgroundColor3 = active and th.accent or th.chipBg
        tb.TextColor3 = active and th.btnText or th.ink
    end
end

for _, tdef in ipairs(TAB_DEFS) do
    local p = Instance.new("Frame", bodyFrame)
    p.Size = UDim2.new(1, 0, 1, 0); p.BackgroundTransparency = 1; p.Visible = false
    UI.pages[tdef.id] = p

    local b = Instance.new("TextButton", tabBar)
    b.Size = UDim2.new(0, 74, 0, 20); b.Font = Enum.Font.GothamBold; b.TextSize = 9
    styleBox(b, 4)
    b.MouseButton1Click:Connect(function() switchTab(tdef.id) end)
    UI.tabs[tdef.id] = b
end

-- TAB 1: DMX + KONEKSI KENDARAAN / BOUNDINGBOX / DIMMER MAX
do
    local p = UI.pages.dmx
    local topRow = Instance.new("Frame", p); topRow.Size = UDim2.new(1, 0, 0, 26); topRow.BackgroundTransparency = 1

    local typeLbl = Instance.new("TextLabel", topRow); typeLbl.Size = UDim2.new(0, 130, 1, 0); typeLbl.BackgroundTransparency = 1
    typeLbl.Font = Enum.Font.GothamBold; typeLbl.TextSize = 10; typeLbl.TextXAlignment = Enum.TextXAlignment.Left; bindTheme(typeLbl, "ink", "TextColor3")

    local cycleTypeBtn = Instance.new("TextButton", topRow); cycleTypeBtn.Size = UDim2.new(0, 118, 1, 0); cycleTypeBtn.Position = UDim2.new(0, 134, 0, 0)
    cycleTypeBtn.Font = Enum.Font.GothamBold; cycleTypeBtn.TextSize = 9; bindTheme(cycleTypeBtn, "chipBg", "BackgroundColor3"); bindTheme(cycleTypeBtn, "ink", "TextColor3"); styleBox(cycleTypeBtn, 4)

    local impBoxBtn = Instance.new("TextButton", topRow); impBoxBtn.Size = UDim2.new(0, 96, 1, 0); impBoxBtn.Position = UDim2.new(0, 258, 0, 0)
    impBoxBtn.Text = "IMPOR BOX"; impBoxBtn.Font = Enum.Font.GothamBold; impBoxBtn.TextSize = 9
    bindTheme(impBoxBtn, "secondary", "BackgroundColor3"); bindTheme(impBoxBtn, "btnText", "TextColor3"); styleBox(impBoxBtn, 4)

    local dim100Btn = Instance.new("TextButton", topRow); dim100Btn.Size = UDim2.new(0, 90, 1, 0); dim100Btn.Position = UDim2.new(0, 360, 0, 0)
    dim100Btn.Text = "DIMMER 100%"; dim100Btn.Font = Enum.Font.GothamBold; dim100Btn.TextSize = 9
    bindTheme(dim100Btn, "accent", "BackgroundColor3"); bindTheme(dim100Btn, "btnText", "TextColor3"); styleBox(dim100Btn, 4)

    local typeOrder = {"clara", "strobe", "mapple", "parled", "fogger", "blinder", "flower", "pixel", "retro", "wall", "windmill", "sbar", "blinder2"}
    local tIdx = 1
    local function syncTypeBtn()
        local ft = typeOrder[tIdx] or "clara"
        state.dmxType = ft
        typeLbl.Text = string.format("FP: %d CH | U:%d", FIXTURE_FOOTPRINTS[ft] or 16, state.dmxUniverse)
        cycleTypeBtn.Text = (FIXTURE_LABELS[ft] or ft):upper()
    end
    syncTypeBtn()

    cycleTypeBtn.MouseButton1Click:Connect(function()
        tIdx = (tIdx % #typeOrder) + 1
        syncTypeBtn()
    end)

    impBoxBtn.MouseButton1Click:Connect(function()
        local rigImported, msg = syImportBoundingBoxes()
        if rigImported then
            workData.rig = rigImported
            if uiPrefs.autoSave then saveToWorkAndSlot(true) end
            if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
        end
        statusLbl.Text = msg or ""
    end)

    dim100Btn.MouseButton1Click:Connect(function()
        sySetAllDimmerMax(true, workData.rig)
        refreshDimMaxButton()
        if UI.fn.refreshPreview then UI.fn.refreshPreview() end
        statusLbl.Text = "Semua Dimmer MAX (100%)"
    end)

    local rigListFrame = Instance.new("ScrollingFrame", p)
    rigListFrame.Size = UDim2.new(1, 0, 1, -32); rigListFrame.Position = UDim2.new(0, 0, 0, 32)
    rigListFrame.ScrollBarThickness = 3; bindTheme(rigListFrame, "surface", "BackgroundColor3"); styleBox(rigListFrame, 5)
    local rLayout = Instance.new("UIListLayout", rigListFrame); rLayout.Padding = UDim.new(0, 4)

    local function refreshRigList()
        for _, ch in ipairs(rigListFrame:GetChildren()) do
            if ch:IsA("Frame") then ch:Destroy() end
        end
        for idx, fix in ipairs(workData.rig) do
            local row = Instance.new("Frame", rigListFrame)
            row.Size = UDim2.new(1, -8, 0, 24); bindTheme(row, "chipBg", "BackgroundColor3"); styleBox(row, 4)
            local lbl = Instance.new("TextLabel", row)
            lbl.Size = UDim2.new(1, -110, 1, 0); lbl.Position = UDim2.new(0, 8, 0, 0); lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 9; lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Text = string.format("#%d %s | U%d A%d", idx, (FIXTURE_LABELS[fix.t] or fix.t):upper(), fix.u or 1, fix.a or 1)
            bindTheme(lbl, "ink", "TextColor3")

            local maxBtn = Instance.new("TextButton", row)
            maxBtn.Size = UDim2.new(0, 46, 0, 18); maxBtn.Position = UDim2.new(1, -98, 0, 3)
            maxBtn.Text = "MAX"; maxBtn.Font = Enum.Font.GothamBold; maxBtn.TextSize = 8
            bindTheme(maxBtn, "secondary", "BackgroundColor3"); bindTheme(maxBtn, "btnText", "TextColor3"); styleBox(maxBtn, 3)
            maxBtn.MouseButton1Click:Connect(function()
                sySetDimmerMax(fix, true)
                if UI.fn.refreshPreview then UI.fn.refreshPreview() end
            end)

            local delBtn = Instance.new("TextButton", row)
            delBtn.Size = UDim2.new(0, 42, 0, 18); delBtn.Position = UDim2.new(1, -48, 0, 3)
            delBtn.Text = "DEL"; delBtn.Font = Enum.Font.GothamBold; delBtn.TextSize = 8
            bindTheme(delBtn, "danger", "BackgroundColor3"); bindTheme(delBtn, "btnText", "TextColor3"); styleBox(delBtn, 3)
            delBtn.MouseButton1Click:Connect(function()
                table.remove(workData.rig, idx)
                compileFromChips()
                refreshRigList()
                if UI.fn.refreshPreview then UI.fn.refreshPreview() end
            end)
        end
        rigListFrame.CanvasSize = UDim2.new(0, 0, 0, #workData.rig * 28 + 6)
    end
    UI.fn.refreshRigList = refreshRigList
    refreshRigList()
end

-- TAB 2: ARRANGE / FULL PACKAGES
do
    local p = UI.pages.arrange
    local sc = Instance.new("ScrollingFrame", p); sc.Size = UDim2.new(1, 0, 1, 0); sc.ScrollBarThickness = 3
    bindTheme(sc, "surface", "BackgroundColor3"); styleBox(sc, 5)
    local lay = Instance.new("UIListLayout", sc); lay.Padding = UDim.new(0, 4)

    local function populateArrange()
        for _, ch in ipairs(sc:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        local count = 0
        for pkgName, _ in pairs(ADDON_DB.fullPackagesMulti or {}) do
            count += 1
            local btn = Instance.new("TextButton", sc)
            btn.Size = UDim2.new(1, -8, 0, 24); btn.Text = "[MULTI] " .. tostring(pkgName)
            btn.Font = Enum.Font.GothamBold; btn.TextSize = 9; btn.TextXAlignment = Enum.TextXAlignment.Left
            bindTheme(btn, "chipBg", "BackgroundColor3"); bindTheme(btn, "ink", "TextColor3"); styleBox(btn, 4)
            btn.MouseButton1Click:Connect(function()
                loadArrangementPackage(pkgName, "multi")
                statusLbl.Text = "Paket: " .. tostring(pkgName)
            end)
        end
        for pkgName, _ in pairs(ADDON_DB.fullPackagesIndep or {}) do
            count += 1
            local btn = Instance.new("TextButton", sc)
            btn.Size = UDim2.new(1, -8, 0, 24); btn.Text = "[INDEP] " .. tostring(pkgName)
            btn.Font = Enum.Font.GothamBold; btn.TextSize = 9; btn.TextXAlignment = Enum.TextXAlignment.Left
            bindTheme(btn, "chipBg", "BackgroundColor3"); bindTheme(btn, "ink", "TextColor3"); styleBox(btn, 4)
            btn.MouseButton1Click:Connect(function()
                loadArrangementPackage(pkgName, "indep")
                statusLbl.Text = "Paket: " .. tostring(pkgName)
            end)
        end
        sc.CanvasSize = UDim2.new(0, 0, 0, count * 28 + 8)
    end
    UI.fn.refreshArrange = populateArrange
    populateArrange()
end

-- TAB 3: PRESET KATALOG
do
    local p = UI.pages.preset
    local sc = Instance.new("ScrollingFrame", p); sc.Size = UDim2.new(1, 0, 1, 0); sc.ScrollBarThickness = 3
    bindTheme(sc, "surface", "BackgroundColor3"); styleBox(sc, 5)
    local lay = Instance.new("UIListLayout", sc); lay.Padding = UDim.new(0, 4)

    local function populatePresets()
        for _, ch in ipairs(sc:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        local all = {}
        for _, pr in ipairs(ADDON_DB.multiPresets or {}) do table.insert(all, {tag="MULTI", pr=pr}) end
        for _, pr in ipairs(ADDON_DB.indepPresets or {}) do table.insert(all, {tag="INDEP", pr=pr}) end
        for _, item in ipairs(all) do
            local pr = item.pr
            local btn = Instance.new("TextButton", sc)
            btn.Size = UDim2.new(1, -8, 0, 24)
            btn.Text = string.format("[%s] %s (%s)", item.tag, tostring(pr.name or "Preset"), tostring(pr.pattern or "circle"))
            btn.Font = Enum.Font.GothamBold; btn.TextSize = 9; btn.TextXAlignment = Enum.TextXAlignment.Left
            bindTheme(btn, "chipBg", "BackgroundColor3"); bindTheme(btn, "ink", "TextColor3"); styleBox(btn, 4)
            btn.MouseButton1Click:Connect(function()
                addChip(pr.name or "Preset", pr.pattern or "circle", getDefaultFxForType(state.dmxType), pr.colorId or "none", pr.rate or 2.5, pr.glide or 0.35, pr.duration or 6, "all", true)
                statusLbl.Text = "Aktif: " .. tostring(pr.name or "Preset")
            end)
        end
        sc.CanvasSize = UDim2.new(0, 0, 0, #all * 28 + 8)
    end
    UI.fn.refreshPresets = populatePresets
    populatePresets()
end

-- TAB 4: MOVEMENT & CHIPS
do
    local p = UI.pages.move
    local chipScroll = Instance.new("ScrollingFrame", p); chipScroll.Size = UDim2.new(1, 0, 1, -30); chipScroll.ScrollBarThickness = 3
    bindTheme(chipScroll, "surface", "BackgroundColor3"); styleBox(chipScroll, 5)
    local cLay = Instance.new("UIListLayout", chipScroll); cLay.Padding = UDim.new(0, 4)

    local addBtn = Instance.new("TextButton", p); addBtn.Size = UDim2.new(0, 120, 0, 24); addBtn.Position = UDim2.new(0, 0, 1, -24)
    addBtn.Text = "+ ADD CIRCLE CHIP"; addBtn.Font = Enum.Font.GothamBold; addBtn.TextSize = 9
    bindTheme(addBtn, "accent", "BackgroundColor3"); bindTheme(addBtn, "btnText", "TextColor3"); styleBox(addBtn, 4)
    addBtn.MouseButton1Click:Connect(function()
        addChip("Circle #" .. (#UI.chips + 1), "circle", "clara_prism_8_rot", "cyan", state.stepRate, state.stepGlide, 6, "all", true)
    end)

    local function refreshChipList()
        for _, ch in ipairs(chipScroll:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        for idx, ch in ipairs(UI.chips) do
            local b = Instance.new("TextButton", chipScroll)
            b.Size = UDim2.new(1, -8, 0, 24)
            b.Text = string.format("#%d %s | Pat:%s | Rate:%.1f", idx, ch.name, ch.pattern, ch.rate or 2.4)
            b.Font = Enum.Font.GothamBold; b.TextSize = 9; b.TextXAlignment = Enum.TextXAlignment.Left
            bindTheme(b, "chipBg", "BackgroundColor3"); bindTheme(b, "ink", "TextColor3"); styleBox(b, 4)
            b.MouseButton1Click:Connect(function()
                state.selectedChipIdx = idx
                state.stepRate = ch.rate or 2.4
                state.stepGlide = ch.glide or 0.35
                applyChipInstantToRig(ch)
                if UI.fn.refreshPreview then UI.fn.refreshPreview() end
            end)
        end
        chipScroll.CanvasSize = UDim2.new(0, 0, 0, #UI.chips * 28 + 6)
    end
    UI.fn.refreshChipList = refreshChipList
    refreshChipList()
end

-- TAB 5: CUE LIST
do
    local p = UI.pages.cue
    local cScroll = Instance.new("ScrollingFrame", p); cScroll.Size = UDim2.new(1, 0, 1, -30); cScroll.ScrollBarThickness = 3
    bindTheme(cScroll, "surface", "BackgroundColor3"); styleBox(cScroll, 5)
    local lLay = Instance.new("UIListLayout", cScroll); lLay.Padding = UDim.new(0, 4)

    local saveCueBtn = Instance.new("TextButton", p); saveCueBtn.Size = UDim2.new(0, 120, 0, 24); saveCueBtn.Position = UDim2.new(0, 0, 1, -24)
    saveCueBtn.Text = "SAVE CUE"; saveCueBtn.Font = Enum.Font.GothamBold; saveCueBtn.TextSize = 9
    bindTheme(saveCueBtn, "secondary", "BackgroundColor3"); bindTheme(saveCueBtn, "btnText", "TextColor3"); styleBox(saveCueBtn, 4)

    local function refreshCues()
        for _, ch in ipairs(cScroll:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        local idx = 0
        for cKey, cObj in pairs(workData.cues or {}) do
            if type(cObj) == "table" then
                idx += 1
                local btn = Instance.new("TextButton", cScroll)
                btn.Size = UDim2.new(1, -8, 0, 24)
                btn.Text = string.format("CUE %s - %s", tostring(cKey), tostring(cObj.name or "Scene"))
                btn.Font = Enum.Font.GothamBold; btn.TextSize = 9; btn.TextXAlignment = Enum.TextXAlignment.Left
                bindTheme(btn, "chipBg", "BackgroundColor3"); bindTheme(btn, "ink", "TextColor3"); styleBox(btn, 4)
                btn.MouseButton1Click:Connect(function()
                    if type(cObj.rig) == "table" then
                        workData.rig = sanitizeWorkStructure({rig = cObj.rig}).rig
                    end
                    if type(cObj.chips) == "table" then
                        UI.chips = deepCopy(cObj.chips)
                        compileFromChips()
                    end
                    if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
                end)
            end
        end
        cScroll.CanvasSize = UDim2.new(0, 0, 0, idx * 28 + 8)
    end
    saveCueBtn.MouseButton1Click:Connect(function()
        local nextId = tostring((tonumber(state.cueId) or 1))
        workData.cues[nextId] = {
            name = "Cue " .. nextId,
            rig = deepCopy(workData.rig),
            chips = deepCopy(UI.chips)
        }
        state.cueId = tostring((tonumber(nextId) or 1) + 1)
        if uiPrefs.autoSave then saveToWorkAndSlot(false) end
        refreshCues()
    end)
    UI.fn.refreshCues = refreshCues
    refreshCues()
end

-- TAB 6: LIVE PREVIEW RIG
do
    local p = UI.pages.preview
    local stage = Instance.new("Frame", p); stage.Size = UDim2.new(1, 0, 1, 0)
    bindTheme(stage, "canvas", "BackgroundColor3"); styleBox(stage, 6)

    local dots = {}
    local function refreshPreview()
        for _, d in ipairs(dots) do
            if d and d.Parent then d:Destroy() end
        end
        dots = {}
        local totalSteps = #state.compiledSteps
        local fMap = nil
        if totalSteps > 0 and state.livePreviewOn then
            local sIdx = (math.floor(os.clock() * state.stepRate) % totalSteps) + 1
            fMap = state.compiledSteps[sIdx]
        end
        for idx, fix in ipairs(workData.rig) do
            local dot = Instance.new("Frame", stage)
            dot.Size = UDim2.new(0, 18, 0, 18); dot.AnchorPoint = Vector2.new(0.5, 0.5)
            dot.Position = UDim2.new(math.clamp(fix.x or 0.5, 0.08, 0.92), 0, math.clamp(fix.y or 0.5, 0.12, 0.88), 0)
            local vUse = (fMap and fMap[tostring(idx)] and fMap[tostring(idx)].v) or fix.v or {}
            local dimVal = math.clamp(tonumber(vUse.dim or vUse.int or vUse.d1 or vUse.mdim or vUse.fog or 1) or 1, 0, 1)
            local baseCol = Color3.fromRGB(255, 160, 70)
            if vUse.r ~= nil or vUse.g ~= nil or vUse.b ~= nil then
                baseCol = Color3.fromRGB(
                    math.clamp((tonumber(vUse.r) or 1) * 255, 0, 255),
                    math.clamp((tonumber(vUse.g) or 1) * 255, 0, 255),
                    math.clamp((tonumber(vUse.b) or 1) * 255, 0, 255)
                )
            end
            dot.BackgroundColor3 = baseCol:Lerp(Color3.fromRGB(25, 25, 30), 1 - dimVal)
            styleBox(dot, 9)

            local tag = Instance.new("TextLabel", dot)
            tag.Size = UDim2.new(1, 0, 1, 0); tag.BackgroundTransparency = 1
            tag.Text = tostring(fix.a or idx); tag.Font = Enum.Font.GothamBold; tag.TextSize = 8
            tag.TextColor3 = Color3.fromRGB(255, 255, 255)
            table.insert(dots, dot)
        end
    end
    UI.fn.refreshPreview = refreshPreview
    refreshPreview()
end

-- TAB 7: SETTING (TEMA, BAHASA, SLOT & KONEKSI GAME)
do
    local p = UI.pages.setting
    local sc = Instance.new("ScrollingFrame", p); sc.Size = UDim2.new(1, 0, 1, 0); sc.ScrollBarThickness = 3
    bindTheme(sc, "surface", "BackgroundColor3"); styleBox(sc, 5)
    local lay = Instance.new("UIListLayout", sc); lay.Padding = UDim.new(0, 5)

    local themeBtn = Instance.new("TextButton", sc); themeBtn.Size = UDim2.new(1, -8, 0, 24)
    themeBtn.Font = Enum.Font.GothamBold; themeBtn.TextSize = 9
    bindTheme(themeBtn, "chipBg", "BackgroundColor3"); bindTheme(themeBtn, "ink", "TextColor3"); styleBox(themeBtn, 4)

    local themesList = {"RK Minimalist", "SY Violet", "OLED Pure"}
    local thIdx = 1
    local function updateThemeText()
        themeBtn.Text = "TEMA: " .. tostring(uiPrefs.themeName)
    end
    updateThemeText()
    themeBtn.MouseButton1Click:Connect(function()
        thIdx = (thIdx % #themesList) + 1
        uiPrefs.themeName = themesList[thIdx]
        savePrefs()
        applyTheme()
        refreshDimMaxButton()
        updateThemeText()
    end)

    local linkBtn = Instance.new("TextButton", sc); linkBtn.Size = UDim2.new(1, -8, 0, 24)
    linkBtn.Font = Enum.Font.GothamBold; linkBtn.TextSize = 9
    bindTheme(linkBtn, "chipBg", "BackgroundColor3"); bindTheme(linkBtn, "ink", "TextColor3"); styleBox(linkBtn, 4)
    local function updateLinkText()
        linkBtn.Text = "UDP_DMXDATA LINK: " .. ((uiPrefs.dmxLinkEnabled ~= false) and "AKTIF" or "MATI")
    end
    updateLinkText()
    linkBtn.MouseButton1Click:Connect(function()
        uiPrefs.dmxLinkEnabled = (uiPrefs.dmxLinkEnabled == false)
        savePrefs()
        updateLinkText()
    end)

    local saveBtn = Instance.new("TextButton", sc); saveBtn.Size = UDim2.new(1, -8, 0, 24)
    saveBtn.Text = "SIMPAN SLOT & WORK JSON"; saveBtn.Font = Enum.Font.GothamBold; saveBtn.TextSize = 9
    bindTheme(saveBtn, "secondary", "BackgroundColor3"); bindTheme(saveBtn, "btnText", "TextColor3"); styleBox(saveBtn, 4)
    saveBtn.MouseButton1Click:Connect(function()
        local _, msg = saveToWorkAndSlot(true)
        statusLbl.Text = msg or "Tersimpan"
    end)

    sc.CanvasSize = UDim2.new(0, 0, 0, 110)
end

UI.fn.fullRefreshAll = function()
    if UI.fn.refreshRigList then UI.fn.refreshRigList() end
    if UI.fn.refreshArrange then UI.fn.refreshArrange() end
    if UI.fn.refreshPresets then UI.fn.refreshPresets() end
    if UI.fn.refreshChipList then UI.fn.refreshChipList() end
    if UI.fn.refreshCues then UI.fn.refreshCues() end
    if UI.fn.refreshPreview then UI.fn.refreshPreview() end
    refreshDimMaxButton()
end

for _, tdef in ipairs(TAB_DEFS) do
    local b = UI.tabs[tdef.id]
    if b then b.Text = tr(tdef.key) end
end
applyTheme()
refreshDimMaxButton()
switchTab(UI.activeTab)

local stopBridge = syStartBridge(
    function() return workData.rig end,
    function()
        local totalSteps = #state.compiledSteps
        if totalSteps > 0 and state.livePreviewOn then
            local sIdx = (math.floor(os.clock() * state.stepRate) % totalSteps) + 1
            return state.compiledSteps[sIdx]
        end
        return nil
    end,
    function() return workData.gm end
)

local statusLoop = task.spawn(function()
    while screen and screen.Parent do
        statusLbl.Text = SY_GAME_LINK.status
        if state.livePreviewOn and #state.compiledSteps > 0 and UI.fn.refreshPreview then
            UI.fn.refreshPreview()
        end
        task.wait(0.12)
    end
end)

_G.SY_DMX_BRIDGE_CLEANUP = function()
    if stopBridge then pcall(stopBridge) end
    pcall(task.cancel, statusLoop)
    if screen and screen.Parent then pcall(function() screen:Destroy() end) end
end
