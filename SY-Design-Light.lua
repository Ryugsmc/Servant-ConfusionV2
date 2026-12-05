local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local DEFAULT_ADDON_URL = ""
local ADDON_LOCAL_FILE = "apex_presets_addon.json"
local WORK_FILE = "dmx_ui_work.json"
local SLOTS_FILE = "sy_design_slots.json"
local PREFS_FILE = "sy_design_prefs.json"

local guiParent = (gethui and gethui()) or CoreGui or Players.LocalPlayer:WaitForChild("PlayerGui")
if guiParent:FindFirstChild("SYDesignLightUI") then
    guiParent:FindFirstChild("SYDesignLightUI"):Destroy()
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

local ADDON_DB = {version=14,brand="SY-DESIGN-LIGHT",multiPresets={{name="Circle Putar",pattern="circle",rate=2.2,glide=0.45,duration=8,colorId="cyan"},{name="Circle Cepat",pattern="circle",rate=3.8,glide=0.35,duration=6,colorId="blue"},{name="Figure-8 Angka 8",pattern="fig8",rate=2.0,glide=0.45,duration=8,colorId="magenta"},{name="Figure-8 Kencang",pattern="fig8",rate=3.4,glide=0.3,duration=6,colorId="rainbow"},{name="Sapu Kiri-Kanan",pattern="wave_pan",rate=2.5,glide=0.4,duration=6,colorId="cyan"},{name="Sapu Pelan Halus",pattern="wave_pan",rate=1.3,glide=0.65,duration=8,colorId="blue"},{name="Ombak Naik-Turun",pattern="wave_tilt",rate=2.5,glide=0.4,duration=6,colorId="yellow"},{name="Fly-Out Tembak Atas",pattern="fly_out",rate=3.0,glide=0.25,duration=6,colorId="none"},{name="Diamond Wajik",pattern="diamond",rate=2.3,glide=0.4,duration=8,colorId="green"},{name="Kotak Square Path",pattern="box_path",rate=2.4,glide=0.3,duration=8,colorId="red"},{name="Heart / Hati",pattern="heart",rate=2.0,glide=0.45,duration=8,colorId="magenta"},{name="Zig-Zag Tajam",pattern="zigzag",rate=3.2,glide=0.15,duration=6,colorId="yellow"},{name="Flash Serempak",pattern="all_flash",rate=4.5,glide=0.0,duration=4,colorId="none"},{name="[FX] RGB Shift Circle",pattern="dyn_rgb_circle",rate=2.5,glide=0.4,duration=8,colorId="rainbow"},{name="[FX] Prism Drop",pattern="dyn_prism_drop",rate=2.6,glide=0.35,duration=8,colorId="cyan"},{name="[FX] Strobe Drop",pattern="dyn_strobe_drop",rate=3.0,glide=0.3,duration=8,colorId="red"},{name="[YT] Salima: Sapu & Prism 12",pattern="dyn_prism_drop",rate=2.8,glide=0.4,duration=8,colorId="magenta"},{name="[YT] Riswanda: Kipas Hijau-Kuning",pattern="dyn_rgb_circle",rate=2.8,glide=0.4,duration=8,colorId="green"},{name="[YT] Riswanda: Kedip Oranye Drop",pattern="dyn_strobe_drop",rate=4.2,glide=0.15,duration=6,colorId="red"},{name="[YT] Tejowangi: Tembak Langit",pattern="fly_out",rate=3.0,glide=0.25,duration=6,colorId="none"},{name="[YT] Tejowangi: Drop Flash Full",pattern="all_flash",rate=4.5,glide=0.0,duration=4,colorId="cyan"}},indepPresets={{name="Circle Chase Wave",pattern="circle",rate=2.4,glide=0.45,duration=8,colorId="cyan"},{name="Circle Cermin Wing",pattern="circle_mirror",rate=2.4,glide=0.45,duration=8,colorId="blue"},{name="Circle Selang-Seling",pattern="cross_x",rate=2.6,glide=0.35,duration=8,colorId="magenta"},{name="Kipas Cermin Fan",pattern="fan_io",rate=2.4,glide=0.4,duration=8,colorId="green"},{name="Kipas Silang X-Cross",pattern="cross_x",rate=2.8,glide=0.35,duration=8,colorId="cyan"},{name="Tilt Cermin Wing",pattern="tilt_mirror",rate=2.5,glide=0.4,duration=6,colorId="yellow"},{name="Tangga Tilt Naik",pattern="stair_tilt",rate=2.8,glide=0.3,duration=6,colorId="blue"},{name="Center Focus Pinch",pattern="center_pinch",rate=2.3,glide=0.4,duration=8,colorId="magenta"},{name="Silang Ping-Pong",pattern="pingpong",rate=3.0,glide=0.25,duration=6,colorId="red"},{name="Ballyhoo Acak",pattern="ballyhoo",rate=2.6,glide=0.35,duration=8,colorId="rainbow"},{name="Ganjil / Genap",pattern="odd_even",rate=4.0,glide=0.0,duration=4,colorId="cyan"},{name="Lampu Lari (Runner)",pattern="runner",rate=4.5,glide=0.1,duration=6,colorId="rainbow"},{name="Bounce Kiri-Kanan",pattern="bounce_lr",rate=4.0,glide=0.15,duration=6,colorId="yellow"},{name="Police Split",pattern="police_split",rate=6.0,glide=0.0,duration=4,colorId="none"},{name="[FX] Beam -> Prism 8",pattern="dyn_prism_drop",rate=2.4,glide=0.35,duration=8,colorId="blue"},{name="[FX] Sweep -> Strobe",pattern="dyn_strobe_drop",rate=2.8,glide=0.3,duration=8,colorId="red"},{name="[FX] Gobo Morph",pattern="dyn_gobo_morph",rate=2.2,glide=0.35,duration=8,colorId="magenta"},{name="[YT] Salima: Beam Kipas Ungu-Biru",pattern="fan_io",rate=2.8,glide=0.4,duration=8,colorId="blue"},{name="[YT] Salima: Jari-Jari Ular Putar",pattern="runner",rate=3.8,glide=0.15,duration=6,colorId="magenta"},{name="[YT] Riswanda: Roda Prism 12 Cermin",pattern="circle_mirror",rate=3.0,glide=0.4,duration=8,colorId="green"},{name="[YT] Riswanda: Jari Kedip Ganjil-Genap",pattern="odd_even",rate=4.2,glide=0.0,duration=6,colorId="yellow"},{name="[YT] Tejowangi: Silang X Rainbow",pattern="cross_x",rate=3.0,glide=0.35,duration=8,colorId="rainbow"},{name="[YT] Tejowangi: Kotak Luar Runner",pattern="runner",rate=4.0,glide=0.15,duration=6,colorId="red"},{name="[YT] Tejowangi: Hexagon Bounce",pattern="bounce_lr",rate=3.8,glide=0.2,duration=6,colorId="cyan"},{name="[YT] Tejowangi: Kelopak Ganjil-Genap",pattern="odd_even",rate=3.6,glide=0.0,duration=6,colorId="blue"}},dmxLayoutTemplates={{name="Tataan Riswanda: 12 Clara Circle + 12 Strobebar Jari + 4 Blinder",desc="12 Clara Circle Luar + 12 Strobebar Jari-Jari Radial + 4 Blinder Sudut",rig={{u=1,a=1,t="clara",x=0.5,y=0.08},{u=1,a=17,t="clara",x=0.71,y=0.14},{u=1,a=33,t="clara",x=0.86,y=0.29},{u=1,a=49,t="clara",x=0.92,y=0.5},{u=1,a=65,t="clara",x=0.86,y=0.71},{u=1,a=81,t="clara",x=0.71,y=0.86},{u=1,a=97,t="clara",x=0.5,y=0.92},{u=1,a=113,t="clara",x=0.29,y=0.86},{u=1,a=129,t="clara",x=0.14,y=0.71},{u=1,a=145,t="clara",x=0.08,y=0.5},{u=1,a=161,t="clara",x=0.14,y=0.29},{u=1,a=177,t="clara",x=0.29,y=0.14},{u=1,a=193,t="sbar",x=0.5,y=0.22},{u=1,a=201,t="sbar",x=0.64,y=0.26},{u=1,a=209,t="sbar",x=0.74,y=0.36},{u=1,a=217,t="sbar",x=0.78,y=0.5},{u=1,a=225,t="sbar",x=0.74,y=0.64},{u=1,a=233,t="sbar",x=0.64,y=0.74},{u=1,a=241,t="sbar",x=0.5,y=0.78},{u=1,a=249,t="sbar",x=0.36,y=0.74},{u=1,a=257,t="sbar",x=0.26,y=0.64},{u=1,a=265,t="sbar",x=0.22,y=0.5},{u=1,a=273,t="sbar",x=0.26,y=0.36},{u=1,a=281,t="sbar",x=0.36,y=0.26},{u=1,a=289,t="blinder",x=0.12,y=0.12},{u=1,a=293,t="blinder",x=0.88,y=0.12},{u=1,a=297,t="blinder",x=0.88,y=0.88},{u=1,a=301,t="blinder",x=0.12,y=0.88}},previewCounts={}},{name="Tataan Tejowangi: 8 Clara + Kotak + Double Hexagon + Kelopak",desc="8 Clara Sayap + 8 Strobebar Kotak Luar + 6 Strobebar Hexagon Utama + 6 Hexagon Atas + 6 Retro Kelopak Tengah",rig={{u=1,a=1,t="clara",x=0.1,y=0.24},{u=1,a=17,t="clara",x=0.1,y=0.42},{u=1,a=33,t="clara",x=0.1,y=0.6},{u=1,a=49,t="clara",x=0.1,y=0.78},{u=1,a=65,t="clara",x=0.9,y=0.24},{u=1,a=81,t="clara",x=0.9,y=0.42},{u=1,a=97,t="clara",x=0.9,y=0.6},{u=1,a=113,t="clara",x=0.9,y=0.78},{u=1,a=129,t="sbar",x=0.34,y=0.22},{u=1,a=137,t="sbar",x=0.66,y=0.22},{u=1,a=145,t="sbar",x=0.8,y=0.38},{u=1,a=153,t="sbar",x=0.8,y=0.66},{u=1,a=161,t="sbar",x=0.66,y=0.82},{u=1,a=169,t="sbar",x=0.34,y=0.82},{u=1,a=177,t="sbar",x=0.2,y=0.66},{u=1,a=185,t="sbar",x=0.2,y=0.38},{u=1,a=193,t="sbar",x=0.5,y=0.3},{u=1,a=201,t="sbar",x=0.69,y=0.41},{u=1,a=209,t="sbar",x=0.69,y=0.63},{u=1,a=217,t="sbar",x=0.5,y=0.74},{u=1,a=225,t="sbar",x=0.31,y=0.63},{u=1,a=233,t="sbar",x=0.31,y=0.41},{u=1,a=241,t="sbar",x=0.5,y=0.06},{u=1,a=249,t="sbar",x=0.6,y=0.1},{u=1,a=257,t="sbar",x=0.6,y=0.17},{u=1,a=265,t="sbar",x=0.5,y=0.2},{u=1,a=273,t="sbar",x=0.4,y=0.17},{u=1,a=281,t="sbar",x=0.4,y=0.1},{u=1,a=289,t="retro",x=0.5,y=0.43},{u=1,a=300,t="retro",x=0.58,y=0.48},{u=1,a=311,t="retro",x=0.58,y=0.56},{u=1,a=322,t="retro",x=0.5,y=0.61},{u=1,a=333,t="retro",x=0.42,y=0.56},{u=1,a=344,t="retro",x=0.42,y=0.48}},previewCounts={}},{name="Tataan Foto: 16 Clara Circle + 8 Strobebar Palang",desc="16 Clara melingkar (A1-A241) + 8 Strobebar palang tengah kosong (A257-A313)",rig={{u=1,a=1,t="clara",x=0.5,y=0.1},{u=1,a=17,t="clara",x=0.65,y=0.13},{u=1,a=33,t="clara",x=0.78,y=0.22},{u=1,a=49,t="clara",x=0.87,y=0.35},{u=1,a=65,t="clara",x=0.9,y=0.5},{u=1,a=81,t="clara",x=0.87,y=0.65},{u=1,a=97,t="clara",x=0.78,y=0.78},{u=1,a=113,t="clara",x=0.65,y=0.87},{u=1,a=129,t="clara",x=0.5,y=0.9},{u=1,a=145,t="clara",x=0.35,y=0.87},{u=1,a=161,t="clara",x=0.22,y=0.78},{u=1,a=177,t="clara",x=0.13,y=0.65},{u=1,a=193,t="clara",x=0.1,y=0.5},{u=1,a=209,t="clara",x=0.13,y=0.35},{u=1,a=225,t="clara",x=0.22,y=0.22},{u=1,a=241,t="clara",x=0.35,y=0.13},{u=1,a=257,t="sbar",x=0.38,y=0.28},{u=1,a=265,t="sbar",x=0.62,y=0.28},{u=1,a=273,t="sbar",x=0.74,y=0.42},{u=1,a=281,t="sbar",x=0.74,y=0.58},{u=1,a=289,t="sbar",x=0.62,y=0.72},{u=1,a=297,t="sbar",x=0.38,y=0.72},{u=1,a=305,t="sbar",x=0.26,y=0.58},{u=1,a=313,t="sbar",x=0.26,y=0.42}},previewCounts={}},{name="Tataan Sayap: 8 Clara + 4 Pixel Bar",desc="8 Clara sayap kiri-kanan (A1-A113) + 4 Pixel Bar atas (A129-A189)",rig={{u=1,a=1,t="clara",x=0.14,y=0.2},{u=1,a=17,t="clara",x=0.14,y=0.38},{u=1,a=33,t="clara",x=0.14,y=0.56},{u=1,a=49,t="clara",x=0.14,y=0.74},{u=1,a=65,t="clara",x=0.86,y=0.2},{u=1,a=81,t="clara",x=0.86,y=0.38},{u=1,a=97,t="clara",x=0.86,y=0.56},{u=1,a=113,t="clara",x=0.86,y=0.74},{u=1,a=129,t="pixel",x=0.32,y=0.16},{u=1,a=149,t="pixel",x=0.44,y=0.16},{u=1,a=169,t="pixel",x=0.56,y=0.16},{u=1,a=189,t="pixel",x=0.68,y=0.16}},previewCounts={}},{name="Tataan Multi: Clara + Strobe + Parled",desc="Mode Multi U1: Clara (A1), Strobe 1000W (A17), Parled (A25)",rig={{u=1,a=1,t="clara",x=0.5,y=0.22},{u=1,a=17,t="strobe",x=0.5,y=0.5},{u=1,a=25,t="parled",x=0.5,y=0.78}},previewCounts={["1"]=8,["2"]=4,["3"]=6}}},fullPackagesMulti={{name="Carnival Multi: Clara + Strobe + Parled",desc="Mode Multi U1: Clara (A1), Strobe 1000W (A17), Parled (A25) | Preview 18 Unit",rig={{u=1,a=1,t="clara",x=0.5,y=0.22},{u=1,a=17,t="strobe",x=0.5,y=0.5},{u=1,a=25,t="parled",x=0.5,y=0.78}},previewCounts={["1"]=8,["2"]=4,["3"]=6},tracks={["1"]={{kind="preset",pattern="wave_pan",label="Sapu Intro",colorId="cyan",duration=6,rate=2.4,syncMode="bareng"},{kind="preset",pattern="circle",label="Circle Drop",colorId="rainbow",duration=8,rate=2.8,quickFx="clara_prism_8_rot",syncMode="bareng"}},["2"]={{kind="preset",pattern="all_flash",label="Strobe Matrix",colorId="red",duration=14,rate=4.0,quickFx="strobe_fx_matrix",syncMode="bareng"}},["3"]={{kind="preset",pattern="odd_even",label="Parled Kedip",colorId="magenta",duration=14,rate=3.5,syncMode="bareng"}}}}},fullPackagesIndep={{name="Riswanda x Vino: Roda Jari-Jari Hijau-Kuning (Spek Premium)",desc="12 Clara Circle Luar + 12 Strobebar Jari-Jari Radial + 4 Blinder Sudut • Sapuan Kipas Hijau-Kuning -> Kedip Oranye -> Drop Prism 12",rate=3.0,glide=0.4,rig={{u=1,a=1,t="clara",x=0.5,y=0.08},{u=1,a=17,t="clara",x=0.71,y=0.14},{u=1,a=33,t="clara",x=0.86,y=0.29},{u=1,a=49,t="clara",x=0.92,y=0.5},{u=1,a=65,t="clara",x=0.86,y=0.71},{u=1,a=81,t="clara",x=0.71,y=0.86},{u=1,a=97,t="clara",x=0.5,y=0.92},{u=1,a=113,t="clara",x=0.29,y=0.86},{u=1,a=129,t="clara",x=0.14,y=0.71},{u=1,a=145,t="clara",x=0.08,y=0.5},{u=1,a=161,t="clara",x=0.14,y=0.29},{u=1,a=177,t="clara",x=0.29,y=0.14},{u=1,a=193,t="sbar",x=0.5,y=0.22},{u=1,a=201,t="sbar",x=0.64,y=0.26},{u=1,a=209,t="sbar",x=0.74,y=0.36},{u=1,a=217,t="sbar",x=0.78,y=0.5},{u=1,a=225,t="sbar",x=0.74,y=0.64},{u=1,a=233,t="sbar",x=0.64,y=0.74},{u=1,a=241,t="sbar",x=0.5,y=0.78},{u=1,a=249,t="sbar",x=0.36,y=0.74},{u=1,a=257,t="sbar",x=0.26,y=0.64},{u=1,a=265,t="sbar",x=0.22,y=0.5},{u=1,a=273,t="sbar",x=0.26,y=0.36},{u=1,a=281,t="sbar",x=0.36,y=0.26},{u=1,a=289,t="blinder",x=0.12,y=0.12},{u=1,a=293,t="blinder",x=0.88,y=0.12},{u=1,a=297,t="blinder",x=0.88,y=0.88},{u=1,a=301,t="blinder",x=0.12,y=0.88}},tracks={["1"]={{kind="preset",pattern="fan_io",label="Kipas Hijau-Kuning",colorId="green",duration=6,rate=2.8,quickFx="clara_prism_8_rot",syncMode="wave"},{kind="preset",pattern="center_pinch",label="Jeda Fokus Oranye",colorId="yellow",duration=3,rate=3.0,quickFx="clara_prism_5",syncMode="bareng"},{kind="preset",pattern="circle_mirror",label="Drop Prism 12 Hijau",colorId="green",duration=8,rate=3.2,quickFx="clara_prism_12_rot",syncMode="wave"}},["13"]={{kind="preset",pattern="runner",label="Jari-Jari Putar Kuning",colorId="yellow",duration=6,rate=4.0,quickFx="sbar_snake_rgb",syncMode="wave"},{kind="preset",pattern="all_flash",label="Kedip Oranye Cepat",colorId="red",duration=3,rate=5.0,quickFx="sbar_wave_fast",syncMode="bareng"},{kind="preset",pattern="odd_even",label="Drop Jari Hijau-Kuning",colorId="green",duration=8,rate=4.5,quickFx="sbar_illusion",syncMode="wave"}},["25"]={{kind="fade_dim",pattern="fade_dim",label="Blinder Intro",colorId="yellow",duration=6,rate=2.5,syncMode="bareng"},{kind="preset",pattern="all_flash",label="Blinder Drop Hit",colorId="yellow",duration=11,rate=4.5,syncMode="bareng"}}}},{name="Tejowangi Full Fuso: Kotak Luar + Double Hexagon + Kelopak Tengah",desc="8 Clara Sayap + 8 Strobebar Kotak Luar + 6 Strobebar Hexagon Utama + 6 Hexagon Atas + 6 Retro Kelopak Tengah",rate=3.0,glide=0.35,rig={{u=1,a=1,t="clara",x=0.1,y=0.24},{u=1,a=17,t="clara",x=0.1,y=0.42},{u=1,a=33,t="clara",x=0.1,y=0.6},{u=1,a=49,t="clara",x=0.1,y=0.78},{u=1,a=65,t="clara",x=0.9,y=0.24},{u=1,a=81,t="clara",x=0.9,y=0.42},{u=1,a=97,t="clara",x=0.9,y=0.6},{u=1,a=113,t="clara",x=0.9,y=0.78},{u=1,a=129,t="sbar",x=0.34,y=0.22},{u=1,a=137,t="sbar",x=0.66,y=0.22},{u=1,a=145,t="sbar",x=0.8,y=0.38},{u=1,a=153,t="sbar",x=0.8,y=0.66},{u=1,a=161,t="sbar",x=0.66,y=0.82},{u=1,a=169,t="sbar",x=0.34,y=0.82},{u=1,a=177,t="sbar",x=0.2,y=0.66},{u=1,a=185,t="sbar",x=0.2,y=0.38},{u=1,a=193,t="sbar",x=0.5,y=0.3},{u=1,a=201,t="sbar",x=0.69,y=0.41},{u=1,a=209,t="sbar",x=0.69,y=0.63},{u=1,a=217,t="sbar",x=0.5,y=0.74},{u=1,a=225,t="sbar",x=0.31,y=0.63},{u=1,a=233,t="sbar",x=0.31,y=0.41},{u=1,a=241,t="sbar",x=0.5,y=0.06},{u=1,a=249,t="sbar",x=0.6,y=0.1},{u=1,a=257,t="sbar",x=0.6,y=0.17},{u=1,a=265,t="sbar",x=0.5,y=0.2},{u=1,a=273,t="sbar",x=0.4,y=0.17},{u=1,a=281,t="sbar",x=0.4,y=0.1},{u=1,a=289,t="retro",x=0.5,y=0.43},{u=1,a=300,t="retro",x=0.58,y=0.48},{u=1,a=311,t="retro",x=0.58,y=0.56},{u=1,a=322,t="retro",x=0.5,y=0.61},{u=1,a=333,t="retro",x=0.42,y=0.56},{u=1,a=344,t="retro",x=0.42,y=0.48}},tracks={["1"]={{kind="preset",pattern="fly_out",label="Beam Putih Tembak Langit",colorId="none",duration=5,rate=2.8,quickFx="clara_prism_5",syncMode="wave"},{kind="preset",pattern="cross_x",label="Drop Silang X Rainbow",colorId="rainbow",duration=9,rate=3.2,quickFx="clara_prism_12_rot",syncMode="wave"}},["9"]={{kind="preset",pattern="runner",label="Kotak Luar Merah-Biru",colorId="red",duration=5,rate=3.8,quickFx="sbar_arrows",syncMode="wave"},{kind="preset",pattern="odd_even",label="Drop Kotak Hijau-Ungu",colorId="green",duration=9,rate=4.2,quickFx="sbar_snake_rgb",syncMode="wave"}},["17"]={{kind="preset",pattern="bounce_lr",label="Hexagon Tengah Cyan-Ungu",colorId="cyan",duration=5,rate=3.5,quickFx="sbar_wave_fast",syncMode="wave"},{kind="preset",pattern="all_flash",label="Drop Hexagon Merah-Putih",colorId="magenta",duration=9,rate=4.5,quickFx="sbar_illusion",syncMode="bareng"}},["23"]={{kind="blackout",pattern="blackout",label="Jeda Mahkota Atas",colorId="none",duration=4,rate=2.0,syncMode="bareng"},{kind="preset",pattern="runner",label="Mahkota Hexagon Nyala",colorId="cyan",duration=10,rate=4.0,quickFx="sbar_snake_rgb",syncMode="wave"}},["29"]={{kind="preset",pattern="odd_even",label="Kelopak Bunga Tengah",colorId="cyan",duration=14,rate=3.6,quickFx="retro_spin_1",syncMode="wave"}}}},{name="Salima x Prapto: Roda Ferris 16 Beam + 16 Jari-Jari",desc="16 Clara Lingkar Luar + 16 Strobebar Jari-Jari Radial (Tengah Kosong) • Ungu/Biru Sapuan + Drop Flash",rate=2.8,glide=0.4,rig={{u=1,a=1,t="clara",x=0.5,y=0.08},{u=1,a=17,t="clara",x=0.66,y=0.11},{u=1,a=33,t="clara",x=0.8,y=0.2},{u=1,a=49,t="clara",x=0.89,y=0.34},{u=1,a=65,t="clara",x=0.92,y=0.5},{u=1,a=81,t="clara",x=0.89,y=0.66},{u=1,a=97,t="clara",x=0.8,y=0.8},{u=1,a=113,t="clara",x=0.66,y=0.89},{u=1,a=129,t="clara",x=0.5,y=0.92},{u=1,a=145,t="clara",x=0.34,y=0.89},{u=1,a=161,t="clara",x=0.2,y=0.8},{u=1,a=177,t="clara",x=0.11,y=0.66},{u=1,a=193,t="clara",x=0.08,y=0.5},{u=1,a=209,t="clara",x=0.11,y=0.34},{u=1,a=225,t="clara",x=0.2,y=0.2},{u=1,a=241,t="clara",x=0.34,y=0.11},{u=1,a=257,t="sbar",x=0.5,y=0.24},{u=1,a=265,t="sbar",x=0.6,y=0.26},{u=1,a=273,t="sbar",x=0.68,y=0.32},{u=1,a=281,t="sbar",x=0.74,y=0.4},{u=1,a=289,t="sbar",x=0.76,y=0.5},{u=1,a=297,t="sbar",x=0.74,y=0.6},{u=1,a=305,t="sbar",x=0.68,y=0.68},{u=1,a=313,t="sbar",x=0.6,y=0.74},{u=1,a=321,t="sbar",x=0.5,y=0.76},{u=1,a=329,t="sbar",x=0.4,y=0.74},{u=1,a=337,t="sbar",x=0.32,y=0.68},{u=1,a=345,t="sbar",x=0.26,y=0.6},{u=1,a=353,t="sbar",x=0.24,y=0.5},{u=1,a=361,t="sbar",x=0.26,y=0.4},{u=1,a=369,t="sbar",x=0.32,y=0.32},{u=1,a=377,t="sbar",x=0.4,y=0.26}},tracks={["1"]={{kind="preset",pattern="fan_io",label="Beam Biru-Ungu Kipas",colorId="blue",duration=6,rate=2.6,quickFx="clara_prism_8_rot",syncMode="wave"},{kind="preset",pattern="circle_mirror",label="Drop Prism 12 Muter",colorId="magenta",duration=8,rate=3.0,quickFx="clara_prism_12_rot",syncMode="wave"}},["17"]={{kind="preset",pattern="runner",label="Jari-Jari Ungu Putar",colorId="magenta",duration=6,rate=3.5,quickFx="sbar_snake_rgb",syncMode="wave"},{kind="preset",pattern="odd_even",label="Drop Kedip Putih-Ungu",colorId="cyan",duration=8,rate=4.2,quickFx="sbar_wave_fast",syncMode="wave"}}}},{name="Circle Truss + 8 Palang Diamond (Tengah Kosong)",desc="16 Clara Melingkar + 8 Strobebar Palang Berlian Tengah Kosong (Split Gerak & Warna)",rig={{u=1,a=1,t="clara",x=0.5,y=0.1},{u=1,a=17,t="clara",x=0.65,y=0.13},{u=1,a=33,t="clara",x=0.78,y=0.22},{u=1,a=49,t="clara",x=0.87,y=0.35},{u=1,a=65,t="clara",x=0.9,y=0.5},{u=1,a=81,t="clara",x=0.87,y=0.65},{u=1,a=97,t="clara",x=0.78,y=0.78},{u=1,a=113,t="clara",x=0.65,y=0.87},{u=1,a=129,t="clara",x=0.5,y=0.9},{u=1,a=145,t="clara",x=0.35,y=0.87},{u=1,a=161,t="clara",x=0.22,y=0.78},{u=1,a=177,t="clara",x=0.13,y=0.65},{u=1,a=193,t="clara",x=0.1,y=0.5},{u=1,a=209,t="clara",x=0.13,y=0.35},{u=1,a=225,t="clara",x=0.22,y=0.22},{u=1,a=241,t="clara",x=0.35,y=0.13},{u=1,a=257,t="sbar",x=0.38,y=0.28},{u=1,a=265,t="sbar",x=0.62,y=0.28},{u=1,a=273,t="sbar",x=0.74,y=0.42},{u=1,a=281,t="sbar",x=0.74,y=0.58},{u=1,a=289,t="sbar",x=0.62,y=0.72},{u=1,a=297,t="sbar",x=0.38,y=0.72},{u=1,a=305,t="sbar",x=0.26,y=0.58},{u=1,a=313,t="sbar",x=0.26,y=0.42}},tracks={["1"]={{kind="preset",pattern="circle_mirror",label="Lingkar Cyan",colorId="cyan",duration=10,rate=2.6,quickFx="clara_prism_12_rot",syncMode="wave"}},["17"]={{kind="preset",pattern="runner",label="Palang Ular",colorId="rainbow",duration=10,rate=3.5,quickFx="sbar_snake_rgb",syncMode="wave"}}}}},previewTemplates={{name="Lingkaran (Circle)",shape="circle"},{name="Circle + Palang (Kosong Tengah)",shape="circle_palang"},{name="Baris Lurus",shape="line"},{name="Sayap Kiri-Kanan",shape="wings"},{name="Kotak (Square)",shape="square"},{name="Segitiga",shape="triangle"},{name="Segi Lima",shape="pentagon"},{name="Segi Enam",shape="hexagon"},{name="X-Cross Stage",shape="xcross"}}}

local uiPrefs = {
    lang = "Indo",
    themeName = "RK Minimalist",
    uiScale = 1.0,
    winWidth = 530,
    winHeight = 365,
    iconScale = 1.0,
    autoSave = true,
    activeSlot = 1,
    addonUrl = DEFAULT_ADDON_URL
}

local function loadPrefs()
    if isfile and readfile and isfile(PREFS_FILE) then
        local ok, raw = pcall(readfile, PREFS_FILE)
        if ok and type(raw) == "string" and #raw > 0 then
            local ok2, dec = pcall(function() return HttpService:JSONDecode(raw) end)
            if ok2 and type(dec) == "table" then
                for k, v in pairs(dec) do if uiPrefs[k] ~= nil then uiPrefs[k] = v end end
                uiPrefs.uiScale = math.clamp(tonumber(uiPrefs.uiScale) or 1.0, 0.35, 1.40)
                uiPrefs.winWidth = math.clamp(math.floor(tonumber(uiPrefs.winWidth) or 530), 360, 920)
                uiPrefs.winHeight = math.clamp(math.floor(tonumber(uiPrefs.winHeight) or 365), 260, 720)
            end
        end
    end
end
local function savePrefs()
    if writefile then
        local ok, enc = pcall(function() return HttpService:JSONEncode(uiPrefs) end)
        if ok then pcall(writefile, PREFS_FILE, string.gsub(enc, "[\n]", "")) end
    end
end
loadPrefs()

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
loadAddonData()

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

-- PALET MINIMALIS ALA RKDESIGN + OPSI TEMA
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
loadSlots()

local workData = slotStore.slots[tostring(uiPrefs.activeSlot)].data
local previewCounts = slotStore.slots[tostring(uiPrefs.activeSlot)].previewCounts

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
    dmxUniverse = 1
}

local UI = {themeBindings = {}, chips = {}, pages = {}, tabs = {}, fn = {}, activeTab = "dmx"}

local function getTheme()
    return THEMES[uiPrefs.themeName] or THEMES["RK Minimalist"]
end

local function bindTheme(obj, role, prop)
    table.insert(UI.themeBindings, {obj = obj, role = role, prop = prop})
end

local function styleBox(guiObj, rad)
    local th = getTheme()
    local st = guiObj:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
    st.Color = th.stroke; st.Thickness = 1; st.Parent = guiObj
    local cr = guiObj:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
    cr.CornerRadius = UDim.new(0, rad or 4); cr.Parent = guiObj
end

local screen = Instance.new("ScreenGui")
screen.Name = "SYDesignLightUI"; screen.ResetOnSpawn = false; screen.IgnoreGuiInset = true; screen.ZIndexBehavior = Enum.ZIndexBehavior.Global; screen.Parent = guiParent
local uiScaleObj = Instance.new("UIScale", screen); uiScaleObj.Scale = uiPrefs.uiScale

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
            target.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X / math.max(0.1, uiScaleObj.Scale), sPos.Y.Scale, sPos.Y.Offset + d.Y / math.max(0.1, uiScaleObj.Scale))
        end
    end)
end

local function makeSection(parent, title)
    local box = Instance.new("Frame", parent)
    box.Size = UDim2.new(1, -2, 0, 0); box.AutomaticSize = Enum.AutomaticSize.Y
    box.BackgroundTransparency = 0; box.BorderSizePixel = 0; box.ZIndex = 4
    bindTheme(box, "surface", "BackgroundColor3"); styleBox(box, 5)
    local pad = Instance.new("UIPadding", box); pad.PaddingTop = UDim.new(0, 6); pad.PaddingBottom = UDim.new(0, 6); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8)
    local lay = Instance.new("UIListLayout", box); lay.Padding = UDim.new(0, 5); lay.SortOrder = Enum.SortOrder.LayoutOrder
    local hdr = Instance.new("TextLabel", box); hdr.Size = UDim2.new(1, 0, 0, 14); hdr.BackgroundTransparency = 1; hdr.Text = string.upper(title); hdr.Font = Enum.Font.GothamBold; hdr.TextSize = 9; hdr.TextXAlignment = Enum.TextXAlignment.Left; hdr.ZIndex = 5
    bindTheme(hdr, "subInk", "TextColor3")
    return box
end

local function makeBtn(parent, txt, x, w, role, cb)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(0, w, 0, 22); b.Position = UDim2.new(0, x, 0, 0); b.Text = string.upper(txt); b.Font = Enum.Font.GothamMedium; b.TextSize = 9; b.BorderSizePixel = 0; b.ZIndex = 5
    bindTheme(b, role, "BackgroundColor3")
    if role == "danger" then b.TextColor3 = Color3.fromRGB(255, 255, 255)
    elseif role == "surface" or role == "chipBg" then bindTheme(b, "ink", "TextColor3")
    else bindTheme(b, "btnText", "TextColor3") end
    styleBox(b, 4); b.MouseButton1Click:Connect(cb)
    return b
end

local function makeSlider(parent, label, minV, maxV, defV, isInt, cb)
    local row = Instance.new("Frame", parent); row.Size = UDim2.new(1, 0, 0, 22); row.BackgroundTransparency = 1; row.ZIndex = 5
    local lbl = Instance.new("TextLabel", row); lbl.Size = UDim2.new(0, 114, 1, 0); lbl.BackgroundTransparency = 1; lbl.Text = label; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 9; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextTruncate = Enum.TextTruncate.AtEnd; lbl.ZIndex = 5
    bindTheme(lbl, "ink", "TextColor3")
    local trk = Instance.new("TextButton", row); trk.Size = UDim2.new(1, -162, 0, 6); trk.Position = UDim2.new(0, 116, 0.5, -3); trk.Text = ""; trk.AutoButtonColor = false; trk.BorderSizePixel = 0; trk.ZIndex = 5
    bindTheme(trk, "chipBg", "BackgroundColor3"); styleBox(trk, 3)
    local fill = Instance.new("Frame", trk); fill.Size = UDim2.new(0, 0, 1, 0); fill.BorderSizePixel = 0; fill.ZIndex = 6; bindTheme(fill, "accent", "BackgroundColor3")
    local fc = Instance.new("UICorner", fill); fc.CornerRadius = UDim.new(0, 3)
    local box = Instance.new("TextBox", row); box.Size = UDim2.new(0, 42, 0, 19); box.Position = UDim2.new(1, -42, 0.5, -9); box.Font = Enum.Font.Code; box.TextSize = 9; box.ClearTextOnFocus = false; box.BorderSizePixel = 0; box.ZIndex = 5
    bindTheme(box, "bg", "BackgroundColor3"); bindTheme(box, "ink", "TextColor3"); styleBox(box, 4)

    local cur = defV
    local function setV(v, fire)
        v = math.clamp(v, minV, maxV); v = isInt and math.floor(v + 0.5) or (math.floor(v * 100 + 0.5) / 100); cur = v
        fill.Size = UDim2.new((maxV > minV) and ((v - minV) / (maxV - minV)) or 0, 0, 1, 0)
        box.Text = isInt and tostring(v) or string.format("%.2f", v)
        if fire and cb then cb(v) end
    end
    setV(defV, false)
    local sl = false
    local function upd(i) setV(minV + math.clamp((i.Position.X - trk.AbsolutePosition.X) / math.max(1, trk.AbsoluteSize.X), 0, 1) * (maxV - minV), true) end
    trk.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then sl = true; upd(i) end end)
    UserInputService.InputChanged:Connect(function(i) if sl and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i) end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then sl = false end end)
    box.FocusLost:Connect(function() local n = tonumber(box.Text); if n then setV(n, true) else setV(cur, false) end end)
    return {row = row, set = function(v) setV(v, false) end}
end

local function makeChips(parent, label, opts, initV, cb)
    local h = Instance.new("Frame", parent); h.Size = UDim2.new(1, 0, 0, 0); h.AutomaticSize = Enum.AutomaticSize.Y; h.BackgroundTransparency = 1; h.ZIndex = 5
    local lbl = Instance.new("TextLabel", h); lbl.Size = UDim2.new(1, 0, 0, 13); lbl.BackgroundTransparency = 1; lbl.Text = label; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 9; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ZIndex = 5; bindTheme(lbl, "subInk", "TextColor3")
    local w = Instance.new("Frame", h); w.Size = UDim2.new(1, 0, 0, 0); w.Position = UDim2.new(0, 0, 0, 15); w.AutomaticSize = Enum.AutomaticSize.Y; w.BackgroundTransparency = 1; w.ZIndex = 5
    local g = Instance.new("UIGridLayout", w); g.CellSize = UDim2.new(0, 72, 0, 21); g.CellPadding = UDim2.new(0, 4, 0, 4)
    local btns, cur = {}, initV
    local function ref(v)
        cur = v; local th = getTheme()
        for ov, b in pairs(btns) do b.BackgroundColor3 = (ov == cur) and th.accent or th.chipBg; b.TextColor3 = (ov == cur) and th.btnText or th.ink end
    end
    for _, o in ipairs(opts) do
        local b = Instance.new("TextButton", w); b.Text = tostring(o); b.Font = Enum.Font.GothamMedium; b.TextSize = 8; b.BorderSizePixel = 0; b.ZIndex = 5; styleBox(b, 4); btns[o] = b
        b.MouseButton1Click:Connect(function() ref(o); if cb then cb(o) end end)
    end
    ref(initV)
    local ctrl = {set = ref, retheme = function() ref(cur) end}
    table.insert(UI.chips, ctrl)
    return ctrl
end

-- 1. SPLASH SCREEN MINIMALIS (3 DETIK)
local splashFrame = Instance.new("Frame", screen)
splashFrame.AnchorPoint = Vector2.new(0.5, 0.5); splashFrame.Size = UDim2.new(0, 300, 0, 200); splashFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
splashFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 16); splashFrame.BorderSizePixel = 0; splashFrame.ZIndex = 20; styleBox(splashFrame, 8)

local spStrip = Instance.new("Frame", splashFrame); spStrip.Size = UDim2.new(0, 4, 0, 34); spStrip.Position = UDim2.new(0.5, -92, 0, 46); spStrip.BackgroundColor3 = Color3.fromRGB(255, 92, 57); spStrip.BorderSizePixel = 0; spStrip.ZIndex = 21
local spLogoTxt = Instance.new("TextLabel", splashFrame); spLogoTxt.Size = UDim2.new(0, 190, 0, 36); spLogoTxt.Position = UDim2.new(0.5, -80, 0, 45); spLogoTxt.BackgroundTransparency = 1; spLogoTxt.Text = "SY DESIGN-LIGHT"; spLogoTxt.Font = Enum.Font.GothamBlack; spLogoTxt.TextSize = 18; spLogoTxt.TextColor3 = Color3.fromRGB(236, 236, 238); spLogoTxt.TextXAlignment = Enum.TextXAlignment.Left; spLogoTxt.ZIndex = 21
local spSubTxt = Instance.new("TextLabel", splashFrame); spSubTxt.Size = UDim2.new(1, 0, 0, 16); spSubTxt.Position = UDim2.new(0, 0, 0, 86); spSubTxt.BackgroundTransparency = 1; spSubTxt.Text = "DMX LIGHTING STUDIO"; spSubTxt.Font = Enum.Font.Code; spSubTxt.TextSize = 10; spSubTxt.TextColor3 = Color3.fromRGB(132, 132, 142); spSubTxt.ZIndex = 21

local spBarBg = Instance.new("Frame", splashFrame); spBarBg.AnchorPoint = Vector2.new(0.5, 0); spBarBg.Size = UDim2.new(0.76, 0, 0, 6); spBarBg.Position = UDim2.new(0.5, 0, 0, 132); spBarBg.BackgroundColor3 = Color3.fromRGB(33, 33, 38); spBarBg.BorderSizePixel = 0; spBarBg.ZIndex = 21; styleBox(spBarBg, 3)
local spBarFill = Instance.new("Frame", spBarBg); spBarFill.Size = UDim2.new(0, 0, 1, 0); spBarFill.BackgroundColor3 = Color3.fromRGB(255, 92, 57); spBarFill.BorderSizePixel = 0; spBarFill.ZIndex = 22; styleBox(spBarFill, 3)
local spStatus = Instance.new("TextLabel", splashFrame); spStatus.Size = UDim2.new(1, 0, 0, 18); spStatus.Position = UDim2.new(0, 0, 0, 146); spStatus.BackgroundTransparency = 1; spStatus.Text = "LOADING..."; spStatus.Font = Enum.Font.Code; spStatus.TextSize = 9; spStatus.TextColor3 = Color3.fromRGB(132, 132, 142); spStatus.ZIndex = 21

-- 2. HALAMAN BERANDA MINIMALIS
local homeFrame = Instance.new("Frame", screen)
homeFrame.AnchorPoint = Vector2.new(0.5, 0.5); homeFrame.Size = UDim2.new(0, 350, 0, 225); homeFrame.Position = UDim2.new(0.5, 0, 0.5, 0); homeFrame.Visible = false; homeFrame.BorderSizePixel = 0; homeFrame.ZIndex = 10
bindTheme(homeFrame, "bg", "BackgroundColor3"); styleBox(homeFrame, 6); makeDraggable(homeFrame, homeFrame, nil)

local homePoster = Instance.new("Frame", homeFrame)
homePoster.Size = UDim2.new(0, 136, 0, 146); homePoster.Position = UDim2.new(0, 16, 0.5, -73); homePoster.BorderSizePixel = 0; homePoster.ZIndex = 11
bindTheme(homePoster, "surface", "BackgroundColor3"); styleBox(homePoster, 6)
local hpBar = Instance.new("Frame", homePoster); hpBar.Size = UDim2.new(0, 3, 0, 28); hpBar.Position = UDim2.new(0, 12, 0, 16); hpBar.BorderSizePixel = 0; hpBar.ZIndex = 12; bindTheme(hpBar, "accent", "BackgroundColor3")
local hpSY = Instance.new("TextLabel", homePoster); hpSY.Size = UDim2.new(1, -22, 0, 36); hpSY.Position = UDim2.new(0, 20, 0, 12); hpSY.BackgroundTransparency = 1; hpSY.Text = "SY"; hpSY.Font = Enum.Font.GothamBlack; hpSY.TextSize = 32; hpSY.TextXAlignment = Enum.TextXAlignment.Left; hpSY.ZIndex = 12; bindTheme(hpSY, "ink", "TextColor3")
local hpSub = Instance.new("TextLabel", homePoster); hpSub.Size = UDim2.new(1, -20, 0, 32); hpSub.Position = UDim2.new(0, 12, 0, 52); hpSub.BackgroundTransparency = 1; hpSub.Text = "DESIGN-LIGHT\nDMX STUDIO"; hpSub.Font = Enum.Font.GothamBold; hpSub.TextSize = 10; hpSub.TextXAlignment = Enum.TextXAlignment.Left; hpSub.ZIndex = 12; bindTheme(hpSub, "subInk", "TextColor3")
local hpVer = Instance.new("TextLabel", homePoster); hpVer.Size = UDim2.new(1, -20, 0, 16); hpVer.Position = UDim2.new(0, 12, 1, -24); hpVer.BackgroundTransparency = 1; hpVer.Text = "v14 MINIMAL"; hpVer.Font = Enum.Font.Code; hpVer.TextSize = 9; hpVer.TextXAlignment = Enum.TextXAlignment.Left; hpVer.ZIndex = 12; bindTheme(hpVer, "accent", "TextColor3")

local homeTitle = Instance.new("TextLabel", homeFrame); homeTitle.Size = UDim2.new(0, 170, 0, 20); homeTitle.Position = UDim2.new(0, 166, 0, 20); homeTitle.BackgroundTransparency = 1; homeTitle.Text = "MENU UTAMA"; homeTitle.Font = Enum.Font.GothamBlack; homeTitle.TextSize = 13; homeTitle.TextXAlignment = Enum.TextXAlignment.Left; homeTitle.ZIndex = 11; bindTheme(homeTitle, "ink", "TextColor3")
local homeSub = Instance.new("TextLabel", homeFrame); homeSub.Size = UDim2.new(0, 170, 0, 14); homeSub.Position = UDim2.new(0, 166, 0, 40); homeSub.BackgroundTransparency = 1; homeSub.Text = "SLOT AKTIF: #" .. tostring(uiPrefs.activeSlot); homeSub.Font = Enum.Font.Code; homeSub.TextSize = 9; homeSub.TextXAlignment = Enum.TextXAlignment.Left; homeSub.ZIndex = 11; bindTheme(homeSub, "accent", "TextColor3")

-- HALAMAN SETTING BERANDA TERSENDIRI
local homeSetFrame = Instance.new("Frame", screen)
homeSetFrame.AnchorPoint = Vector2.new(0.5, 0.5); homeSetFrame.Size = UDim2.new(0, 390, 0, 275); homeSetFrame.Position = UDim2.new(0.5, 0, 0.5, 0); homeSetFrame.Visible = false; homeSetFrame.BorderSizePixel = 0; homeSetFrame.ZIndex = 2
bindTheme(homeSetFrame, "bg", "BackgroundColor3"); styleBox(homeSetFrame, 6); makeDraggable(homeSetFrame, homeSetFrame, nil)
local hsHdr = Instance.new("Frame", homeSetFrame); hsHdr.Size = UDim2.new(1, 0, 0, 30); hsHdr.BorderSizePixel = 0; hsHdr.ZIndex = 3; bindTheme(hsHdr, "header", "BackgroundColor3"); styleBox(hsHdr, 6)
local hsTit = Instance.new("TextLabel", hsHdr); hsTit.Size = UDim2.new(1, -110, 1, 0); hsTit.Position = UDim2.new(0, 10, 0, 0); hsTit.BackgroundTransparency = 1; hsTit.Text = "SETTING BERANDA"; hsTit.Font = Enum.Font.GothamBold; hsTit.TextSize = 11; hsTit.TextXAlignment = Enum.TextXAlignment.Left; hsTit.ZIndex = 4; bindTheme(hsTit, "headerText", "TextColor3")
local hsBack = makeBtn(hsHdr, "◄ KEMBALI", 0, 82, "accent", function() homeSetFrame.Visible = false; homeFrame.Visible = true end)
hsBack.Position = UDim2.new(1, -88, 0, 4); hsBack.ZIndex = 5

local hsScroll = Instance.new("ScrollingFrame", homeSetFrame); hsScroll.Size = UDim2.new(1, -12, 1, -38); hsScroll.Position = UDim2.new(0, 6, 0, 34); hsScroll.BackgroundTransparency = 1; hsScroll.BorderSizePixel = 0; hsScroll.ScrollBarThickness = 3; hsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; hsScroll.CanvasSize = UDim2.new(0, 0, 0, 0); hsScroll.ZIndex = 3
local hsLay = Instance.new("UIListLayout", hsScroll); hsLay.Padding = UDim.new(0, 5)

local dataModal = Instance.new("Frame", screen)
dataModal.AnchorPoint = Vector2.new(0.5, 0.5); dataModal.Size = UDim2.new(0, 400, 0, 265); dataModal.Position = UDim2.new(0.5, 0, 0.5, 0); dataModal.Visible = false; dataModal.ZIndex = 70
bindTheme(dataModal, "bg", "BackgroundColor3"); styleBox(dataModal, 6)
local dmHdr = Instance.new("Frame", dataModal); dmHdr.Size = UDim2.new(1, 0, 0, 30); dmHdr.ZIndex = 71; bindTheme(dmHdr, "header", "BackgroundColor3"); styleBox(dmHdr, 6)
local dmTitle = Instance.new("TextLabel", dmHdr); dmTitle.Size = UDim2.new(1, -34, 1, 0); dmTitle.Position = UDim2.new(0, 10, 0, 0); dmTitle.BackgroundTransparency = 1; dmTitle.Text = "DATA SLOT (TIMPA & SIMPAN WORK.JSON)"; dmTitle.Font = Enum.Font.GothamBold; dmTitle.TextSize = 10; dmTitle.TextXAlignment = Enum.TextXAlignment.Left; dmTitle.ZIndex = 72; bindTheme(dmTitle, "headerText", "TextColor3")
local dmCls = makeBtn(dmHdr, "X", 0, 24, "danger", function() dataModal.Visible = false end); dmCls.Position = UDim2.new(1, -28, 0, 3); dmCls.ZIndex = 72

local dmList = Instance.new("ScrollingFrame", dataModal); dmList.Size = UDim2.new(1, -12, 1, -38); dmList.Position = UDim2.new(0, 6, 0, 34); dmList.BackgroundTransparency = 1; dmList.BorderSizePixel = 0; dmList.ScrollBarThickness = 3; dmList.AutomaticCanvasSize = Enum.AutomaticSize.Y; dmList.CanvasSize = UDim2.new(0, 0, 0, 0); dmList.ZIndex = 71
local dmLay = Instance.new("UIListLayout", dmList); dmLay.Padding = UDim.new(0, 5)

-- 3. MAIN STUDIO WINDOW (GAYA MINIMALIS RKDESIGN)
local main = Instance.new("Frame", screen)
main.Name = "Main"; main.AnchorPoint = Vector2.new(0.5, 0.5); main.Size = UDim2.new(0, uiPrefs.winWidth, 0, uiPrefs.winHeight)
main.Position = UDim2.new(0.5, 0, 0.5, 0); main.BackgroundTransparency = 0; main.BorderSizePixel = 0; main.Visible = false; main.ZIndex = 2
bindTheme(main, "bg", "BackgroundColor3"); styleBox(main, 6)

local function setStatus(msg, isErr)
    if UI.statusLbl then
        UI.statusLbl.Text = tostring(msg)
        UI.statusLbl.TextColor3 = isErr and Color3.fromRGB(230, 72, 72) or getTheme().subInk
    end
end

local function refreshDataSlotsUI()
    local th = getTheme()
    for _, c in ipairs(dmList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    for i = 1, 6 do
        local k = tostring(i)
        local sl = slotStore.slots[k]
        local isAct = (uiPrefs.activeSlot == i)
        local row = Instance.new("Frame", dmList); row.Size = UDim2.new(1, -2, 0, 32); row.BackgroundColor3 = isAct and th.chipBg or th.surface; row.ZIndex = 72; styleBox(row, 4)
        local lbl = Instance.new("TextLabel", row); lbl.Size = UDim2.new(1, -152, 1, 0); lbl.Position = UDim2.new(0, 8, 0, 0); lbl.BackgroundTransparency = 1
        lbl.Text = string.format("Slot #%d: %s (%d Rig)", i, sl.name, #sl.data.rig); lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 9; lbl.TextColor3 = th.ink; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ZIndex = 73

        local btnLoad = makeBtn(row, isAct and "AKTIF" or "PILIH", 0, 52, isAct and "accent" or "chipBg", function()
            uiPrefs.activeSlot = i; savePrefs()
            workData = slotStore.slots[k].data
            previewCounts = slotStore.slots[k].previewCounts
            state.activeTrackRigIdx = 1
            homeSub.Text = "SLOT AKTIF: #" .. k
            if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
            refreshDataSlotsUI()
            setStatus("Slot #" .. k .. " dimuat", false)
        end)
        btnLoad.Position = UDim2.new(1, -146, 0.5, -11); btnLoad.ZIndex = 73

        local btnOverwrite = makeBtn(row, "TIMPA WORK", 0, 86, "secondary", function()
            uiPrefs.activeSlot = i; savePrefs()
            workData = slotStore.slots[k].data
            previewCounts = slotStore.slots[k].previewCounts
            local ok, msg = saveToWorkAndSlot(true)
            setStatus(msg, not ok)
        end)
        btnOverwrite.Position = UDim2.new(1, -90, 0.5, -11); btnOverwrite.ZIndex = 73
    end
end
refreshDataSlotsUI()

local btnHomeStart = Instance.new("TextButton", homeFrame); btnHomeStart.Size = UDim2.new(0, 166, 0, 34); btnHomeStart.Position = UDim2.new(0, 166, 0, 68); btnHomeStart.Text = "▶  MULAI"; btnHomeStart.Font = Enum.Font.GothamBlack; btnHomeStart.TextSize = 11; btnHomeStart.BorderSizePixel = 0; btnHomeStart.ZIndex = 11
bindTheme(btnHomeStart, "accent", "BackgroundColor3"); bindTheme(btnHomeStart, "btnText", "TextColor3"); styleBox(btnHomeStart, 4)
btnHomeStart.MouseButton1Click:Connect(function() homeFrame.Visible = false; main.Visible = true end)

local btnHomeData = Instance.new("TextButton", homeFrame); btnHomeData.Size = UDim2.new(0, 166, 0, 32); btnHomeData.Position = UDim2.new(0, 166, 0, 110); btnHomeData.Text = "DATA SLOT"; btnHomeData.Font = Enum.Font.GothamBold; btnHomeData.TextSize = 10; btnHomeData.BorderSizePixel = 0; btnHomeData.ZIndex = 11
bindTheme(btnHomeData, "surface", "BackgroundColor3"); bindTheme(btnHomeData, "ink", "TextColor3"); styleBox(btnHomeData, 4)
btnHomeData.MouseButton1Click:Connect(function() refreshDataSlotsUI(); dataModal.Visible = true end)

local btnHomeSet = Instance.new("TextButton", homeFrame); btnHomeSet.Size = UDim2.new(0, 166, 0, 32); btnHomeSet.Position = UDim2.new(0, 166, 0, 150); btnHomeSet.Text = "SETTING"; btnHomeSet.Font = Enum.Font.GothamBold; btnHomeSet.TextSize = 10; btnHomeSet.BorderSizePixel = 0; btnHomeSet.ZIndex = 11
bindTheme(btnHomeSet, "surface", "BackgroundColor3"); bindTheme(btnHomeSet, "ink", "TextColor3"); styleBox(btnHomeSet, 4)
btnHomeSet.MouseButton1Click:Connect(function() homeFrame.Visible = false; homeSetFrame.Visible = true end)

do
    local hsSec = makeSection(hsScroll, "BAHASA, TEMA & SKALA")
    makeChips(hsSec, "Bahasa:", {"Indo", "Gen Z", "Inggris", "Jawa", "Sunda", "India"}, uiPrefs.lang, function(v)
        uiPrefs.lang = v; savePrefs(); UI.fn.applyLanguage()
    end)
    makeChips(hsSec, "Tema UI:", {"RK Minimalist", "SY Violet", "OLED Pure"}, uiPrefs.themeName, function(v)
        uiPrefs.themeName = v; savePrefs(); UI.fn.applyTheme()
    end)
    makeSlider(hsSec, "Skala UI", 0.35, 1.40, uiPrefs.uiScale, false, function(v) uiPrefs.uiScale = v; uiScaleObj.Scale = v; savePrefs() end)
    makeSlider(hsSec, "Skala Ikon Lampu", 0.5, 1.8, uiPrefs.iconScale, false, function(v) uiPrefs.iconScale = v; savePrefs(); if UI.fn.rebuildPreview then UI.fn.rebuildPreview() end end)
end

-- TOP BAR MINIMALIS RKDESIGN (STRIP AKSEN KIRI, JUDUL, BERANDA, A-/A+, DOT STATUS, MINIMIZE, CLOSE)
do
    local bubble = Instance.new("TextButton", screen)
    bubble.Size = UDim2.new(0, 44, 0, 44); bubble.Position = UDim2.new(0.03, 0, 0.25, 0); bubble.Text = "SY"; bubble.Font = Enum.Font.GothamBlack; bubble.TextSize = 13; bubble.Visible = false; bubble.ZIndex = 20
    bindTheme(bubble, "accent", "BackgroundColor3"); bindTheme(bubble, "btnText", "TextColor3"); styleBox(bubble, 22)
    UI.bubble = bubble
    makeDraggable(bubble, bubble, function() bubble.Visible = false; main.Visible = true end)

    local top = Instance.new("Frame", main); top.Size = UDim2.new(1, 0, 0, 30); top.BorderSizePixel = 0; top.ZIndex = 3
    bindTheme(top, "header", "BackgroundColor3"); styleBox(top, 6); makeDraggable(top, main, nil)

    local strip = Instance.new("Frame", top); strip.Size = UDim2.new(0, 3, 0, 16); strip.Position = UDim2.new(0, 8, 0.5, -8); strip.BorderSizePixel = 0; strip.ZIndex = 4
    bindTheme(strip, "accent", "BackgroundColor3")

    local tLbl = Instance.new("TextLabel", top); tLbl.Size = UDim2.new(0, 128, 1, 0); tLbl.Position = UDim2.new(0, 16, 0, 0); tLbl.BackgroundTransparency = 1; tLbl.Text = "SYDESIGN"; tLbl.Font = Enum.Font.GothamBlack; tLbl.TextSize = 13; tLbl.TextXAlignment = Enum.TextXAlignment.Left; tLbl.ZIndex = 4
    bindTheme(tLbl, "headerText", "TextColor3")

    local homeBackBtn = makeBtn(top, "BERANDA", 104, 58, "chipBg", function() main.Visible = false; homeFrame.Visible = true end)
    homeBackBtn.Position = UDim2.new(0, 102, 0.5, -11); homeBackBtn.ZIndex = 4

    local dotConn = Instance.new("Frame", top); dotConn.Size = UDim2.new(0, 8, 0, 8); dotConn.Position = UDim2.new(1, -138, 0.5, -4); dotConn.BackgroundColor3 = Color3.fromRGB(82, 196, 122); dotConn.BorderSizePixel = 0; dotConn.ZIndex = 4
    local dcCr = Instance.new("UICorner", dotConn); dcCr.CornerRadius = UDim.new(0, 4)

    local btnAminus = makeBtn(top, "A-", 0, 24, "chipBg", function()
        uiPrefs.uiScale = math.clamp(math.floor((uiPrefs.uiScale - 0.1) * 10 + 0.5) / 10, 0.35, 1.40)
        uiScaleObj.Scale = uiPrefs.uiScale; savePrefs(); setStatus("Skala " .. math.floor(uiPrefs.uiScale * 100) .. "%", false)
    end)
    btnAminus.Position = UDim2.new(1, -124, 0.5, -11); btnAminus.ZIndex = 4

    local btnAplus = makeBtn(top, "A+", 0, 24, "chipBg", function()
        uiPrefs.uiScale = math.clamp(math.floor((uiPrefs.uiScale + 0.1) * 10 + 0.5) / 10, 0.35, 1.40)
        uiScaleObj.Scale = uiPrefs.uiScale; savePrefs(); setStatus("Skala " .. math.floor(uiPrefs.uiScale * 100) .. "%", false)
    end)
    btnAplus.Position = UDim2.new(1, -96, 0.5, -11); btnAplus.ZIndex = 4

    local minB = makeBtn(top, "-", 0, 24, "chipBg", function() main.Visible = false; bubble.Visible = true end)
    minB.Position = UDim2.new(1, -66, 0.5, -11); minB.ZIndex = 4
    local clsB = makeBtn(top, "x", 0, 24, "danger", function() screen:Destroy() end)
    clsB.Position = UDim2.new(1, -36, 0.5, -11); clsB.ZIndex = 4

    local body = Instance.new("Frame", main); body.Size = UDim2.new(1, 0, 1, -30); body.Position = UDim2.new(0, 0, 0, 30); body.BackgroundTransparency = 1; body.ZIndex = 3

    local nav = Instance.new("Frame", body); nav.Size = UDim2.new(1, -14, 0, 26); nav.Position = UDim2.new(0, 7, 0, 5); nav.BackgroundTransparency = 1; nav.ZIndex = 3
    local nl = Instance.new("UIListLayout", nav); nl.FillDirection = Enum.FillDirection.Horizontal; nl.Padding = UDim.new(0, 3); nl.VerticalAlignment = Enum.VerticalAlignment.Center
    UI.nav = nav

    local pageContainer = Instance.new("Frame", body); pageContainer.Size = UDim2.new(1, -14, 1, -68); pageContainer.Position = UDim2.new(0, 7, 0, 35); pageContainer.BackgroundTransparency = 1; pageContainer.ZIndex = 3
    UI.pageContainer = pageContainer

    local foot = Instance.new("Frame", body); foot.Size = UDim2.new(1, -14, 0, 26); foot.Position = UDim2.new(0, 7, 1, -29); foot.BorderSizePixel = 0; foot.ZIndex = 3
    bindTheme(foot, "surface", "BackgroundColor3"); styleBox(foot, 4); makeDraggable(foot, main, nil)
    UI.foot = foot
end

UI.fn.switchTab = function(key)
    UI.activeTab = key
    local th = getTheme()
    for k, pg in pairs(UI.pages) do pg.Visible = (k == key) end
    for k, b in pairs(UI.tabs) do
        b.BackgroundColor3 = (k == key) and th.accent or th.chipBg
        b.TextColor3 = (k == key) and th.btnText or th.ink
    end
end

local function addTab(key, titleKey)
    local b = Instance.new("TextButton", UI.nav); b.Size = UDim2.new(1 / 7, -3, 1, 0); b.Text = tr(titleKey); b.Font = Enum.Font.GothamMedium; b.TextSize = 9; b.BorderSizePixel = 0; b.ZIndex = 4; styleBox(b, 4)
    local pg = Instance.new("ScrollingFrame", UI.pageContainer); pg.Size = UDim2.fromScale(1, 1); pg.BackgroundTransparency = 1; pg.BorderSizePixel = 0; pg.ScrollBarThickness = 3; pg.AutomaticCanvasSize = Enum.AutomaticSize.Y; pg.CanvasSize = UDim2.new(0, 0, 0, 0); pg.Visible = false; pg.ZIndex = 4
    local l = Instance.new("UIListLayout", pg); l.Padding = UDim.new(0, 6); l.SortOrder = Enum.SortOrder.LayoutOrder
    UI.pages[key] = pg; UI.tabs[key] = b
    b.MouseButton1Click:Connect(function() UI.fn.switchTab(key) end)
    return pg
end

local pgDmx = addTab("dmx", "dmx")
local pgArrange = addTab("arrange", "arrange")
local pgPreset = addTab("preset", "preset")
local pgMove = addTab("move", "move")
local pgCue = addTab("cue", "cue")
local pgPreview = addTab("preview", "preview")
local pgSetting = addTab("setting", "setting")

local function applyColorOv(ov, r, g, b, cw)
    ov.color = cw; ov.col1 = cw; ov.acol = cw; ov.bcol = cw
    ov.r = r; ov.g = g; ov.b = b; ov.mr = r; ov.mg = g; ov.mb = b
    ov.r1 = r; ov.g1 = g; ov.b1 = b; ov.r2 = r; ov.g2 = g; ov.b2 = b
end

local function applyDimOv(ov, val)
    ov.dim = val; ov.int = val; ov.r = val; ov.g = val; ov.b = val
    ov.d1 = val; ov.d2 = val; ov.d3 = val; ov.d4 = val
    ov.mdim = val; ov.adim = val; ov.rdim = val; ov.bdim = val
    ov.dins = val; ov.dref = val; ov.dring = val
end

local function applyStrobeOv(ov, val)
    ov.strobe = val; ov.str = val; ov.shutter = val
    ov.astrobe = val; ov.rstrobe = val; ov.mstrb = val; ov.astrb = val
end

-- ENGINE GERAKAN SESUAI KEMAMPUAN FISIK TIAP JENIS LAMPU
local function generateStepsForChip(rigIdx, chip)
    local fix = workData.rig[rigIdx]
    if not fix then return {} end
    local fType = string.lower(fix.t or "clara")
    local caps = FIXTURE_CAPABILITIES[fType] or FIXTURE_CAPABILITIES.clara

    local dur = math.clamp(tonumber(chip.duration) or 6, 1, 60)
    local rate = math.clamp(tonumber(chip.rate) or 2.4, 0.2, 8.0)
    local numSteps = math.clamp(math.floor(dur * rate + 0.5), 2, 24)
    local colObj = PRESET_COLORS[1]
    for _, c in ipairs(PRESET_COLORS) do if c.id == chip.colorId then colObj = c break end end
    local qFx = QUICK_FX_CATALOG[1]
    for _, q in ipairs(QUICK_FX_CATALOG) do if q.id == chip.quickFx then qFx = q break end end
    local noteFxOv = nil
    if type(ADDON_DB.notesEffects0To255) == "table" then
        for _, nf in ipairs(ADDON_DB.notesEffects0To255) do
            if nf.id == chip.quickFx and (nf.fixture == "all" or nf.fixture == fType) then
                noteFxOv = nf.ov
                break
            end
        end
    end

    local sameTypeList = {}
    for idxR, fR in ipairs(workData.rig) do
        if fR.t == fix.t then table.insert(sameTypeList, idxR) end
    end
    local posInGroup, totalInGroup = 1, math.max(1, #sameTypeList)
    for idxG, rId in ipairs(sameTypeList) do if rId == rigIdx then posInGroup = idxG break end end
    local phaseOff = (chip.syncMode == "wave") and ((posInGroup - 1) / totalInGroup) or 0

    local out = {}
    for s = 1, numSteps do
        local prog = (s - 1) / numSteps
        local isSecondHalf = (s > math.floor(numSteps / 2))
        local ang = (prog + phaseOff) * math.pi * 2
        local ov = {}

        if colObj.isRainbow then
            local hue = (prog + phaseOff) % 1; local c3 = Color3.fromHSV(hue, 1, 1)
            applyColorOv(ov, c3.R, c3.G, c3.B, hue)
        elseif colObj.id ~= "none" then
            applyColorOv(ov, colObj.r, colObj.g, colObj.b, colObj.cw)
        end

        qFx.apply(ov)
        if type(noteFxOv) == "table" then
            for kVal, vVal in pairs(noteFxOv) do ov[kVal] = vVal end
        end

        local pat = chip.pattern
        if chip.kind == "fade_dim" or pat == "fade_dim" then
            applyDimOv(ov, math.max(0.05, 1 - (s / numSteps)))
        elseif chip.kind == "blackout" or pat == "blackout" then
            applyDimOv(ov, 0)
        elseif chip.kind == "custom_pose" and chip.pose then
            if caps.hasPanTilt then ov.pan = chip.pose.pan; ov.tilt = chip.pose.tilt
            elseif caps.hasTiltOnly then ov.tilt = chip.pose.tilt end
            applyDimOv(ov, chip.pose.dim)
            applyColorOv(ov, chip.pose.dim, chip.pose.dim, chip.pose.dim, chip.pose.color)
            applyStrobeOv(ov, chip.pose.strobe)
        elseif pat == "all_flash" then
            applyDimOv(ov, (s % 2 == 1) and 1 or 0.05); applyStrobeOv(ov, 0.75)
        elseif pat == "odd_even" then
            local act = ((s % 2 == 1) and (posInGroup % 2 == 1)) or ((s % 2 == 0) and (posInGroup % 2 == 0))
            applyDimOv(ov, act and 1 or 0)
        elseif pat == "runner" then
            applyDimOv(ov, (posInGroup == (((s - 1) % totalInGroup) + 1)) and 1 or 0)
        elseif pat == "bounce_lr" then
            local sp = math.max(1, totalInGroup - 1); local cyc = (s - 1) % (sp * 2)
            local tp = (cyc <= sp) and (cyc + 1) or ((sp * 2 - cyc) + 1)
            applyDimOv(ov, (posInGroup == tp) and 1 or 0)
        elseif pat == "police_split" then
            local isL = (posInGroup <= totalInGroup / 2); local fL = (s % 2 == 1); local act = (isL and fL) or ((not isL) and (not fL))
            applyDimOv(ov, act and 1 or 0)
            if isL then applyColorOv(ov, act and 1 or 0, 0, 0, 0.15) else applyColorOv(ov, 0, 0, act and 1 or 0, 0.45) end
        elseif caps.hasPanTilt then
            if pat == "circle" then ov.pan = 0.5 + math.cos(ang) * 0.35; ov.tilt = 0.5 + math.sin(ang) * 0.35
            elseif pat == "circle_mirror" then
                local sg = (posInGroup > totalInGroup / 2) and -1 or 1
                ov.pan = 0.5 + math.cos(ang) * 0.35 * sg; ov.tilt = 0.5 + math.sin(ang) * 0.35
            elseif pat == "fig8" then ov.pan = 0.5 + math.sin(ang) * 0.40; ov.tilt = 0.5 + math.sin(ang * 2) * 0.30
            elseif pat == "wave_pan" then ov.pan = 0.5 + math.sin(ang) * 0.42; ov.tilt = 0.5
            elseif pat == "fan_io" then
                local mid = (totalInGroup + 1) / 2; local dist = (posInGroup - mid) / math.max(1, totalInGroup / 2)
                ov.pan = 0.5 + dist * 0.40 * math.sin(prog * math.pi * 2); ov.tilt = 0.5 + 0.25 * math.cos(prog * math.pi * 2)
            elseif pat == "cross_x" then
                local sg = (posInGroup % 2 == 1) and 1 or -1
                ov.pan = 0.5 + math.sin(ang) * 0.38 * sg; ov.tilt = 0.5 + math.cos(ang) * 0.35
            elseif pat == "wave_tilt" then ov.pan = 0.5; ov.tilt = 0.5 + math.sin(ang) * 0.40
            elseif pat == "tilt_mirror" then
                local sg = (posInGroup % 2 == 1) and 1 or -1
                ov.pan = 0.5; ov.tilt = 0.5 + math.sin(ang) * 0.38 * sg
            elseif pat == "stair_tilt" then ov.pan = 0.5; ov.tilt = 0.18 + (((prog + phaseOff) % 1) * 0.68)
            elseif pat == "fly_out" then
                local cyc = (prog + phaseOff) % 1; ov.pan = 0.5; ov.tilt = 0.20 + cyc * 0.68
                applyDimOv(ov, (cyc < 0.72) and 1 or 0)
            elseif pat == "diamond" then
                local t4 = ((prog + phaseOff) % 1) * 4; local seg = math.floor(t4); local f = t4 - seg
                local pts = {{0.5,0.85},{0.85,0.5},{0.5,0.15},{0.15,0.5}}; local pA, pB = pts[seg+1], pts[((seg+1)%4)+1]
                ov.pan = pA[1] + (pB[1]-pA[1])*f; ov.tilt = pA[2] + (pB[2]-pA[2])*f
            elseif pat == "box_path" then
                local t4 = ((prog + phaseOff) % 1) * 4; local seg = math.floor(t4); local f = t4 - seg
                local pts = {{0.18,0.82},{0.82,0.82},{0.82,0.18},{0.18,0.18}}; local pA, pB = pts[seg+1], pts[((seg+1)%4)+1]
                ov.pan = pA[1] + (pB[1]-pA[1])*f; ov.tilt = pA[2] + (pB[2]-pA[2])*f
            elseif pat == "zigzag" then ov.pan = 0.15 + ((prog + phaseOff) % 1) * 0.70; ov.tilt = (s % 2 == 1) and 0.75 or 0.25
            elseif pat == "heart" then
                local hx = 16 * (math.sin(ang)^3); local hy = 13 * math.cos(ang) - 5 * math.cos(2 * ang) - 2 * math.cos(3 * ang) - math.cos(4 * ang)
                ov.pan = 0.5 + (hx / 16) * 0.36; ov.tilt = 0.52 + (hy / 16) * 0.34
            elseif pat == "center_pinch" then
                local mid = (totalInGroup + 1) / 2; local norm = (posInGroup - mid) / math.max(1, totalInGroup / 2); local p = 0.5 + 0.5 * math.cos(prog * math.pi * 2)
                ov.pan = 0.5 + norm * 0.42 * p; ov.tilt = 0.45 + 0.25 * (1 - p)
            elseif pat == "pingpong" then
                local dir = (s % 2 == 1) and 1 or -1; local side = (posInGroup % 2 == 1) and 1 or -1
                ov.pan = 0.5 + 0.36 * dir * side; ov.tilt = 0.5 + 0.26 * dir
            elseif pat == "ballyhoo" then ov.pan = 0.5 + math.sin(ang * 1.5 + rigIdx) * 0.40; ov.tilt = 0.5 + math.cos(ang * 2.1 - rigIdx) * 0.38
            elseif pat == "dyn_prism_drop" then
                ov.pan = 0.5 + math.cos(ang) * 0.35; ov.tilt = 0.5 + math.sin(ang) * 0.35
                if isSecondHalf then ov.prism = 56/255; ov.prot = 0.45 end
            elseif pat == "dyn_strobe_drop" then
                ov.pan = 0.5 + math.sin(ang) * 0.40; ov.tilt = 0.5 + math.cos(ang) * 0.25
                if isSecondHalf then applyStrobeOv(ov, 0.85) end
            elseif pat == "dyn_rgb_circle" then
                ov.pan = 0.5 + math.cos(ang) * 0.35; ov.tilt = 0.5 + math.sin(ang) * 0.35
                local pal = {{1,0,0,0.15},{0,1,0,0.30},{0,0,1,0.45},{1,0,1,0.70}}; local pk = pal[((s - 1) % 4) + 1]
                applyColorOv(ov, pk[1], pk[2], pk[3], pk[4])
            elseif pat == "dyn_gobo_morph" then
                ov.pan = 0.5 + math.sin(ang) * 0.35; ov.tilt = 0.5 + math.cos(ang) * 0.35
                ov.gobo = isSecondHalf and (255/255) or (80/255); ov.focus = isSecondHalf and 1.0 or 0.2
            end
        elseif caps.hasTiltOnly then
            ov.tilt = 0.5 + math.sin(ang) * 0.38
            if isSecondHalf then ov.meff = 165/255; ov.mespd = 0.70 end
        else
            local pulse = 0.5 + 0.5 * math.sin(ang)
            applyDimOv(ov, (pulse > 0.35) and 1 or 0.08)
            if pat == "dyn_strobe_drop" or pat == "dyn_prism_drop" then
                if isSecondHalf then applyStrobeOv(ov, 0.85) end
            elseif pat == "dyn_rgb_circle" then
                local pal = {{1,0,0,0.15},{0,1,0,0.30},{0,0,1,0.45},{1,0,1,0.70}}; local pk = pal[((s - 1) % 4) + 1]
                applyColorOv(ov, pk[1], pk[2], pk[3], pk[4])
            end
        end

        table.insert(out, {t = fType, v = makeFullV(fType, ov)})
    end
    return out
end

UI.fn.compileAllAddressTracks = function()
    state.compiledSteps = {}
    state.stepTimelineLabels = {}
    local perRigFrames = {}
    local maxLen = 0

    for rigIdx, fix in ipairs(workData.rig) do
        local trk = state.addressTracks[tostring(rigIdx)]
        if trk and #trk > 0 then
            local seqFrames = {}
            local names = {}
            for _, ch in ipairs(trk) do
                local seg = generateStepsForChip(rigIdx, ch)
                for _, f in ipairs(seg) do table.insert(seqFrames, f) end
                table.insert(names, ch.label)
            end
            perRigFrames[tostring(rigIdx)] = seqFrames
            if #seqFrames > maxLen then maxLen = #seqFrames end
            table.insert(state.stepTimelineLabels, string.format("A:%d (%s) -> %s", fix.a, FIXTURE_LABELS[fix.t] or fix.t, table.concat(names, " > ")))
        end
    end

    if maxLen > 0 then
        for s = 1, maxLen do
            local combinedFrame = {}
            for rKey, fList in pairs(perRigFrames) do
                if #fList > 0 then combinedFrame[rKey] = deepCopy(fList[((s - 1) % #fList) + 1]) end
            end
            table.insert(state.compiledSteps, combinedFrame)
        end
    end

    state.layoutEditMode = false
    state.livePreviewOn = true
    if UI.fn.refreshMiniPreview then UI.fn.refreshMiniPreview() end
end

-- A. HALAMAN DMX
do
    local secDmx = makeSection(pgDmx, "TAMBAH FIXTURE DMX (UNIVERSE OTOMATIS >32 & ANTI BENTROK)")
    makeChips(secDmx, "1. Jenis Lampu (13 Fixture):", {
        "clara", "blinder2", "mapple", "retro", "pixel", "sbar", "wall", "flower", "windmill", "strobe", "parled", "blinder", "fogger"
    }, state.dmxType, function(v) state.dmxType = v end)

    makeChips(secDmx, "2. Mode Alamat:", {"independen", "multi"}, state.dmxMode, function(v)
        state.dmxMode = v
        setStatus(v == "multi" and "Mode Multi: 1 entri DMX" or "Mode Independen: terpisah per unit", false)
    end)

    local slQty = makeSlider(secDmx, "Jumlah Unit", 1, 64, state.dmxCount, true, function(v) state.dmxCount = v end)
    local slAddr = makeSlider(secDmx, "Alamat Awal", 1, 512, state.dmxStartAddr, true, function(v) state.dmxStartAddr = v end)
    local slUniv = makeSlider(secDmx, "Universe", 1, 8, state.dmxUniverse, true, function(v) state.dmxUniverse = v end)

    local function getNextFreeAddress(uTarget)
        local maxEnd = 0
        for _, fix in ipairs(workData.rig) do
            if (fix.u or 1) == uTarget then
                local endCh = fix.a + (FIXTURE_FOOTPRINTS[fix.t] or 16) - 1
                if endCh > maxEnd then maxEnd = endCh end
            end
        end
        return math.min(512, maxEnd + 1)
    end

    local function hasAddressCollision(uTarget, aTarget)
        for _, fix in ipairs(workData.rig) do
            if (fix.u or 1) == uTarget and fix.a == aTarget then return true end
        end
        return false
    end

    local dmxBtnRow = Instance.new("Frame", secDmx); dmxBtnRow.Size = UDim2.new(1, 0, 0, 22); dmxBtnRow.BackgroundTransparency = 1; dmxBtnRow.ZIndex = 5
    makeBtn(dmxBtnRow, "+ TAMBAH", 0, 92, "accent", function()
        local t = state.dmxType
        local fp = FIXTURE_FOOTPRINTS[t] or 16
        local u = state.dmxUniverse
        local a = state.dmxStartAddr
        local qty = state.dmxCount

        if state.dmxMode == "multi" then
            if hasAddressCollision(u, a) then setStatus("Bentrok U:" .. u .. " DMX:" .. a, true); return end
            table.insert(workData.rig, {u = u, a = a, x = 0.5, y = 0.25, t = t, v = makeFullV(t)})
            previewCounts[tostring(#workData.rig)] = qty
            setStatus("Multi U:" .. u .. " A:" .. a .. " (" .. qty .. "x)", false)
        else
            local curU, curA, added, indepInCurU = u, a, 0, 0
            for _, f in ipairs(workData.rig) do if (f.u or 1) == curU then indepInCurU = indepInCurU + 1 end end
            for i = 1, qty do
                if indepInCurU >= 32 or (curA + fp - 1) > 512 then curU = curU + 1; curA = 1; indepInCurU = 0 end
                while hasAddressCollision(curU, curA) and curA <= 512 do curA = curA + fp end
                if curA <= 512 then
                    local px = (qty == 1) and 0.5 or (0.10 + ((i - 1) * (0.80 / math.max(1, qty - 1))))
                    table.insert(workData.rig, {u = curU, a = curA, x = math.floor(px * 100 + 0.5)/100, y = 0.25, t = t, v = makeFullV(t)})
                    added = added + 1; indepInCurU = indepInCurU + 1; curA = curA + fp
                end
            end
            setStatus("Ditambah " .. added .. " unit (U:" .. curU .. ")", false)
        end

        state.dmxStartAddr = getNextFreeAddress(state.dmxUniverse)
        slAddr.set(state.dmxStartAddr)
        if uiPrefs.autoSave then saveToWorkAndSlot(true) end
        if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
    end)

    makeBtn(dmxBtnRow, "AUTO AMAN", 96, 86, "chipBg", function()
        state.dmxStartAddr = getNextFreeAddress(state.dmxUniverse)
        slAddr.set(state.dmxStartAddr)
        setStatus("Alamat aman: " .. state.dmxStartAddr, false)
    end)

    makeBtn(dmxBtnRow, "RESET RIG", 186, 78, "danger", function()
        workData.rig = {}; previewCounts = {}; state.addressTracks = {}; state.activeTrackRigIdx = 1
        state.dmxStartAddr = 1; state.dmxUniverse = 1; slAddr.set(1); slUniv.set(1)
        if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
        setStatus("Rig dikosongkan", false)
    end)

    local tplDmxBox = makeSection(pgDmx, "TEMPLATE TATAAN DMX")
    local tdGrid = Instance.new("Frame", tplDmxBox); tdGrid.Size = UDim2.new(1, 0, 0, 0); tdGrid.AutomaticSize = Enum.AutomaticSize.Y; tdGrid.BackgroundTransparency = 1; tdGrid.ZIndex = 5
    local tdLay = Instance.new("UIListLayout", tdGrid); tdLay.Padding = UDim.new(0, 4)

    for _, dTpl in ipairs(ADDON_DB.dmxLayoutTemplates) do
        local tb = Instance.new("TextButton", tdGrid)
        tb.Size = UDim2.new(1, 0, 0, 24); tb.Text = "  " .. string.upper(dTpl.name)
        tb.Font = Enum.Font.GothamMedium; tb.TextSize = 8; tb.TextXAlignment = Enum.TextXAlignment.Left; tb.TextTruncate = Enum.TextTruncate.AtEnd; tb.ZIndex = 5
        bindTheme(tb, "chipBg", "BackgroundColor3"); bindTheme(tb, "ink", "TextColor3"); styleBox(tb, 4)
        tb.MouseButton1Click:Connect(function()
            workData.rig = sanitizeWorkStructure({rig = deepCopy(dTpl.rig)}).rig
            previewCounts = deepCopy(dTpl.previewCounts or {})
            state.addressTracks = {}; state.activeTrackRigIdx = 1; state.selectedChipIdx = nil
            state.dmxStartAddr = getNextFreeAddress(1); slAddr.set(state.dmxStartAddr)
            if uiPrefs.autoSave then saveToWorkAndSlot(true) end
            if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
            setStatus("Tataan dimuat (" .. #workData.rig .. " DMX)", false)
        end)
    end

    local rigListBox = makeSection(pgDmx, "DAFTAR RIG AKTIF")
    local rigWrap = Instance.new("Frame", rigListBox); rigWrap.Size = UDim2.new(1, 0, 0, 0); rigWrap.AutomaticSize = Enum.AutomaticSize.Y; rigWrap.BackgroundTransparency = 1; rigWrap.ZIndex = 5
    local rwLay = Instance.new("UIListLayout", rigWrap); rwLay.Padding = UDim.new(0, 3)

    UI.fn.refreshRigList = function()
        local th = getTheme()
        for _, c in ipairs(rigWrap:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for i, fix in ipairs(workData.rig) do
            local r = Instance.new("Frame", rigWrap); r.Size = UDim2.new(1, 0, 0, 22); r.BackgroundColor3 = th.bg; r.ZIndex = 5; styleBox(r, 4)
            local visCnt = previewCounts[tostring(i)]
            local tagTxt = visCnt and (" [MULTI:" .. visCnt .. "x]") or ""
            local l = Instance.new("TextLabel", r); l.Size = UDim2.new(1, -34, 1, 0); l.Position = UDim2.new(0, 6, 0, 0); l.BackgroundTransparency = 1
            l.Text = string.format("#%d  U:%d  Ch:%d  |  %s%s", i, fix.u or 1, fix.a, FIXTURE_LABELS[fix.t] or fix.t, tagTxt)
            l.Font = Enum.Font.Code; l.TextSize = 8; l.TextColor3 = th.ink; l.TextXAlignment = Enum.TextXAlignment.Left; l.ZIndex = 5
            local del = makeBtn(r, "x", 0, 22, "danger", function()
                table.remove(workData.rig, i); previewCounts[tostring(i)] = nil
                if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
            end)
            del.Position = UDim2.new(1, -26, 0.5, -10); del.Size = UDim2.new(0, 22, 0, 20)
        end
    end
end

-- B. HALAMAN ARRANGE (FULL PAKET 1 KLIK)
do
    local secArrHdr = makeSection(pgArrange, "ARRANGE FULL PAKET (DMX + TATAAN PREVIEW + KOREOGRAFI)")
    local arrListWrap = Instance.new("Frame", secArrHdr)
    arrListWrap.Size = UDim2.new(1, 0, 0, 0); arrListWrap.AutomaticSize = Enum.AutomaticSize.Y; arrListWrap.BackgroundTransparency = 1; arrListWrap.ZIndex = 5
    local alLay = Instance.new("UIListLayout", arrListWrap); alLay.Padding = UDim.new(0, 6)

    local function applyArrangePackage(pkg)
        workData.rig = sanitizeWorkStructure({rig = deepCopy(pkg.rig)}).rig
        previewCounts = deepCopy(pkg.previewCounts or {})
        state.addressTracks = deepCopy(pkg.tracks or {})
        state.activeTrackRigIdx = 1; state.selectedChipIdx = nil
        if pkg.rate then state.stepRate = pkg.rate end
        if pkg.glide then state.stepGlide = pkg.glide end
        if uiPrefs.autoSave then saveToWorkAndSlot(true) end
        if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
        UI.fn.compileAllAddressTracks()
        setStatus("Paket aktif: " .. pkg.name, false)
    end

    UI.fn.refreshArrangeList = function()
        local th = getTheme()
        for _, c in ipairs(arrListWrap:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local allPkgs = {}
        for _, p in ipairs(ADDON_DB.fullPackagesIndep or {}) do table.insert(allPkgs, {mode = "INDEP", pkg = p}) end
        for _, p in ipairs(ADDON_DB.fullPackagesMulti or {}) do table.insert(allPkgs, {mode = "MULTI", pkg = p}) end

        for _, entry in ipairs(allPkgs) do
            local p = entry.pkg
            local card = Instance.new("Frame", arrListWrap)
            card.Size = UDim2.new(1, 0, 0, 0); card.AutomaticSize = Enum.AutomaticSize.Y
            card.BackgroundColor3 = th.bg; card.BorderSizePixel = 0; card.ZIndex = 5; styleBox(card, 4)
            local cPad = Instance.new("UIPadding", card); cPad.PaddingTop = UDim.new(0, 6); cPad.PaddingBottom = UDim.new(0, 6); cPad.PaddingLeft = UDim.new(0, 8); cPad.PaddingRight = UDim.new(0, 8)
            local cLay = Instance.new("UIListLayout", card); cLay.Padding = UDim.new(0, 4)

            local tit = Instance.new("TextLabel", card)
            tit.Size = UDim2.new(1, 0, 0, 14); tit.BackgroundTransparency = 1
            tit.Text = string.format("[%s] %s", entry.mode, p.name)
            tit.Font = Enum.Font.GothamBold; tit.TextSize = 9; tit.TextXAlignment = Enum.TextXAlignment.Left; tit.ZIndex = 6
            bindTheme(tit, "accent", "TextColor3")

            local desc = Instance.new("TextLabel", card)
            desc.Size = UDim2.new(1, 0, 0, 0); desc.AutomaticSize = Enum.AutomaticSize.Y; desc.BackgroundTransparency = 1
            desc.Text = p.desc or ("Total " .. tostring(#(p.rig or {})) .. " Alamat DMX")
            desc.Font = Enum.Font.Gotham; desc.TextSize = 8; desc.TextWrapped = true; desc.TextXAlignment = Enum.TextXAlignment.Left; desc.ZIndex = 6
            bindTheme(desc, "subInk", "TextColor3")

            local btnRow = Instance.new("Frame", card); btnRow.Size = UDim2.new(1, 0, 0, 22); btnRow.BackgroundTransparency = 1; btnRow.ZIndex = 6
            makeBtn(btnRow, "▶ PASANG & PREVIEW", 0, 134, "accent", function()
                applyArrangePackage(p)
                UI.fn.switchTab("preview")
            end).ZIndex = 7
            makeBtn(btnRow, "EDIT DI PRESET", 138, 102, "chipBg", function()
                applyArrangePackage(p)
                UI.fn.switchTab("preset")
            end).ZIndex = 7
        end
    end
end

-- C. HALAMAN PRESET & PROGRAM (BEBAS JUMLAH DMX)
do
    local secQuick = makeSection(pgPreset, "TARGET & JALUR GERAKAN")
    local targetMode = "all"
    local tModeRow = Instance.new("Frame", secQuick); tModeRow.Size = UDim2.new(1, 0, 0, 22); tModeRow.BackgroundTransparency = 1; tModeRow.ZIndex = 5
    local btnTAll = makeBtn(tModeRow, "SEMUA DMX (BEBAS)", 0, 136, "accent", function() end)
    local btnTSingle = makeBtn(tModeRow, "1 ALAMAT SAJA", 140, 114, "chipBg", function() end)

    local addrBar = Instance.new("ScrollingFrame", secQuick)
    addrBar.Size = UDim2.new(1, 0, 0, 24); addrBar.BackgroundTransparency = 1; addrBar.BorderSizePixel = 0; addrBar.ScrollBarThickness = 0; addrBar.ScrollingDirection = Enum.ScrollingDirection.X; addrBar.AutomaticCanvasSize = Enum.AutomaticSize.X; addrBar.CanvasSize = UDim2.new(0, 0, 0, 0); addrBar.ZIndex = 5
    local abLay = Instance.new("UIListLayout", addrBar); abLay.FillDirection = Enum.FillDirection.Horizontal; abLay.Padding = UDim.new(0, 4)

    local trackTitleLbl = Instance.new("TextLabel", secQuick); trackTitleLbl.Size = UDim2.new(1, 0, 0, 14); trackTitleLbl.BackgroundTransparency = 1; trackTitleLbl.Text = "FOKUS: -"; trackTitleLbl.Font = Enum.Font.GothamBold; trackTitleLbl.TextSize = 9; trackTitleLbl.TextXAlignment = Enum.TextXAlignment.Left; trackTitleLbl.ZIndex = 5; bindTheme(trackTitleLbl, "accent", "TextColor3")

    local chipStrip = Instance.new("ScrollingFrame", secQuick)
    chipStrip.Size = UDim2.new(1, 0, 0, 34); chipStrip.BorderSizePixel = 0; chipStrip.ScrollBarThickness = 2; chipStrip.ScrollingDirection = Enum.ScrollingDirection.X; chipStrip.AutomaticCanvasSize = Enum.AutomaticSize.X; chipStrip.CanvasSize = UDim2.new(0, 0, 0, 0); chipStrip.ZIndex = 5
    bindTheme(chipStrip, "canvas", "BackgroundColor3"); styleBox(chipStrip, 4)
    local csLay = Instance.new("UIListLayout", chipStrip); csLay.FillDirection = Enum.FillDirection.Horizontal; csLay.Padding = UDim.new(0, 4); csLay.VerticalAlignment = Enum.VerticalAlignment.Center
    local csPad = Instance.new("UIPadding", chipStrip); csPad.PaddingLeft = UDim.new(0, 4); csPad.PaddingRight = UDim.new(0, 4)

    -- PANEL PROGRAM
    local progBox = makeSection(pgPreset, "PROGRAM (SPEED, DURASI, POLA, WARNA & QUICK-FX)")
    local ciTitle = Instance.new("TextLabel", progBox); ciTitle.Size = UDim2.new(1, 0, 0, 14); ciTitle.BackgroundTransparency = 1; ciTitle.Text = "PROGRAM: KLIK PRESET DI BAWAH"; ciTitle.Font = Enum.Font.GothamBold; ciTitle.TextSize = 8; ciTitle.TextXAlignment = Enum.TextXAlignment.Left; ciTitle.ZIndex = 5; bindTheme(ciTitle, "accent", "TextColor3")

    local syncRow = Instance.new("Frame", progBox); syncRow.Size = UDim2.new(1, 0, 0, 22); syncRow.BackgroundTransparency = 1; syncRow.ZIndex = 5
    local btnSyncBareng = makeBtn(syncRow, "POLA: BARENG", 0, 96, "accent", function() end)
    local btnSyncWave = makeBtn(syncRow, "POLA: GELOMBANG", 100, 114, "chipBg", function() end)
    local btnClearTrk = makeBtn(syncRow, "RESET", 218, 58, "danger", function() end)

    local slDur = makeSlider(progBox, "Durasi (Detik)", 1, 60, 8, true, function(v)
        local trk = state.addressTracks[tostring(state.activeTrackRigIdx)]
        if trk and state.selectedChipIdx and trk[state.selectedChipIdx] then
            trk[state.selectedChipIdx].duration = v; UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks()
        end
    end)
    local slSpd = makeSlider(progBox, "Speed", 0.2, 8.0, 2.4, false, function(v)
        local trk = state.addressTracks[tostring(state.activeTrackRigIdx)]
        if trk and state.selectedChipIdx and trk[state.selectedChipIdx] then
            trk[state.selectedChipIdx].rate = v; UI.fn.compileAllAddressTracks()
        end
    end)

    local ciColorRow = Instance.new("Frame", progBox); ciColorRow.Size = UDim2.new(1, 0, 0, 20); ciColorRow.BackgroundTransparency = 1; ciColorRow.ZIndex = 5
    local cicLay = Instance.new("UIListLayout", ciColorRow); cicLay.FillDirection = Enum.FillDirection.Horizontal; cicLay.Padding = UDim.new(0, 3)
    for _, sw in ipairs(PRESET_COLORS) do
        local cb = Instance.new("TextButton", ciColorRow); cb.Size = UDim2.new(0, 34, 0, 19); cb.BackgroundColor3 = sw.swatch; cb.Text = string.sub(sw.name, 1, 4); cb.Font = Enum.Font.GothamBold; cb.TextSize = 7; cb.ZIndex = 5
        local lum = sw.swatch.R * 0.3 + sw.swatch.G * 0.59 + sw.swatch.B * 0.11
        cb.TextColor3 = (lum > 0.65) and Color3.fromRGB(15, 15, 15) or Color3.fromRGB(255, 255, 255); styleBox(cb, 4)
        cb.MouseButton1Click:Connect(function()
            local trk = state.addressTracks[tostring(state.activeTrackRigIdx)]
            if trk and state.selectedChipIdx and trk[state.selectedChipIdx] then
                trk[state.selectedChipIdx].colorId = sw.id; UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks()
            end
        end)
    end

    local qfxGrid = Instance.new("Frame", progBox); qfxGrid.Size = UDim2.new(1, 0, 0, 0); qfxGrid.AutomaticSize = Enum.AutomaticSize.Y; qfxGrid.BackgroundTransparency = 1; qfxGrid.ZIndex = 5
    local qgLay = Instance.new("UIGridLayout", qfxGrid); qgLay.CellSize = UDim2.new(0.49, 0, 0, 20); qgLay.CellPadding = UDim2.new(0.02, 0, 0, 3)

    local ciActRow = Instance.new("Frame", progBox); ciActRow.Size = UDim2.new(1, 0, 0, 22); ciActRow.BackgroundTransparency = 1; ciActRow.ZIndex = 5
    makeBtn(ciActRow, "< GESER", 0, 62, "chipBg", function()
        local trk = state.addressTracks[tostring(state.activeTrackRigIdx)]
        local idx = state.selectedChipIdx
        if trk and idx and idx > 1 then
            trk[idx], trk[idx - 1] = trk[idx - 1], trk[idx]; state.selectedChipIdx = idx - 1
            UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks()
        end
    end)
    makeBtn(ciActRow, "GESER >", 66, 62, "chipBg", function()
        local trk = state.addressTracks[tostring(state.activeTrackRigIdx)]
        local idx = state.selectedChipIdx
        if trk and idx and idx < #trk then
            trk[idx], trk[idx + 1] = trk[idx + 1], trk[idx]; state.selectedChipIdx = idx + 1
            UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks()
        end
    end)
    makeBtn(ciActRow, "SAMAKAN SEMUA", 132, 108, "secondary", function()
        local trk = state.addressTracks[tostring(state.activeTrackRigIdx)]
        if trk then
            for i = 1, #workData.rig do state.addressTracks[tostring(i)] = deepCopy(trk) end
            UI.fn.compileAllAddressTracks(); setStatus("Disalin ke semua DMX", false)
        end
    end)
    makeBtn(ciActRow, "HAPUS", 244, 52, "danger", function()
        local trk = state.addressTracks[tostring(state.activeTrackRigIdx)]
        if trk and state.selectedChipIdx then
            table.remove(trk, state.selectedChipIdx); state.selectedChipIdx = nil
            UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks()
        end
    end)

    local function addChip(rigIdx, cfg)
        local key = tostring(rigIdx)
        local fix = workData.rig[rigIdx]
        local caps = fix and FIXTURE_CAPABILITIES[fix.t] or FIXTURE_CAPABILITIES.clara
        if not state.addressTracks[key] then state.addressTracks[key] = {} end
        table.insert(state.addressTracks[key], {
            kind = cfg.kind or "preset", pattern = cfg.pattern or "circle", label = cfg.label or "Gerak",
            colorId = cfg.colorId or "none", duration = cfg.duration or 8, rate = cfg.rate or 2.4,
            quickFx = cfg.quickFx or caps.defaultFx or "none", syncMode = cfg.syncMode or "bareng"
        })
        if rigIdx == state.activeTrackRigIdx then state.selectedChipIdx = #state.addressTracks[key] end
    end

    local function applyPresetFreedom(cfg)
        if #workData.rig == 0 then setStatus("Tambah lampu dulu di tab DMX", true); return end
        if targetMode == "all" then
            for i = 1, #workData.rig do addChip(i, cfg) end
            setStatus(cfg.label .. " -> Semua (" .. #workData.rig .. " DMX)", false)
        else
            addChip(state.activeTrackRigIdx, cfg)
            setStatus(cfg.label .. " -> Alamat #" .. state.activeTrackRigIdx, false)
        end
        UI.fn.renderTrackUI()
        UI.fn.compileAllAddressTracks()
    end

    btnSyncBareng.MouseButton1Click:Connect(function()
        local trk = state.addressTracks[tostring(state.activeTrackRigIdx)]
        if trk and state.selectedChipIdx and trk[state.selectedChipIdx] then
            trk[state.selectedChipIdx].syncMode = "bareng"; UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks()
        end
    end)
    btnSyncWave.MouseButton1Click:Connect(function()
        local trk = state.addressTracks[tostring(state.activeTrackRigIdx)]
        if trk and state.selectedChipIdx and trk[state.selectedChipIdx] then
            trk[state.selectedChipIdx].syncMode = "wave"; UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks()
        end
    end)
    btnClearTrk.MouseButton1Click:Connect(function()
        state.addressTracks = {}; state.selectedChipIdx = nil
        UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks()
        setStatus("Gerak dikosongkan", false)
    end)

    UI.fn.renderTrackUI = function()
        local th = getTheme()
        btnTAll.BackgroundColor3 = (targetMode == "all") and th.accent or th.chipBg
        btnTAll.TextColor3 = (targetMode == "all") and th.btnText or th.ink
        btnTSingle.BackgroundColor3 = (targetMode == "single") and th.accent or th.chipBg
        btnTSingle.TextColor3 = (targetMode == "single") and th.btnText or th.ink

        for _, c in ipairs(addrBar:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for _, c in ipairs(chipStrip:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for _, c in ipairs(qfxGrid:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end

        if #workData.rig == 0 then trackTitleLbl.Text = "BELUM ADA LAMPU DI DMX"; return end
        if state.activeTrackRigIdx > #workData.rig then state.activeTrackRigIdx = 1 end

        for i, fix in ipairs(workData.rig) do
            local isSel = (i == state.activeTrackRigIdx)
            local cnt = state.addressTracks[tostring(i)] and #state.addressTracks[tostring(i)] or 0
            local ab = Instance.new("TextButton", addrBar)
            ab.Size = UDim2.new(0, 92, 0, 20)
            ab.Text = string.format("U%d:A%d %s (%d)", fix.u or 1, fix.a, string.sub(fix.t, 1, 4), cnt)
            ab.Font = Enum.Font.GothamMedium; ab.TextSize = 8; ab.ZIndex = 5
            ab.BackgroundColor3 = isSel and th.accent or th.chipBg
            ab.TextColor3 = isSel and th.btnText or th.ink; styleBox(ab, 4)
            ab.MouseButton1Click:Connect(function() state.activeTrackRigIdx = i; state.selectedChipIdx = nil; UI.fn.renderTrackUI() end)
        end

        local curFix = workData.rig[state.activeTrackRigIdx]
        trackTitleLbl.Text = string.format("Fokus U%d:A%d (%s) | Total %d DMX", curFix.u or 1, curFix.a, FIXTURE_LABELS[curFix.t] or curFix.t, #workData.rig)

        local trk = state.addressTracks[tostring(state.activeTrackRigIdx)] or {}
        if #trk > 0 and not state.selectedChipIdx then state.selectedChipIdx = #trk end

        for idx, ch in ipairs(trk) do
            local isChSel = (idx == state.selectedChipIdx)
            local pill = Instance.new("TextButton", chipStrip)
            pill.Size = UDim2.new(0, 74, 0, 26)
            pill.Text = string.format("%d.%s\n%ds", idx, string.sub(ch.label, 1, 9), ch.duration or 8)
            pill.Font = Enum.Font.GothamBold; pill.TextSize = 7; pill.ZIndex = 6
            local bgCol = isChSel and th.accent or th.chipBg
            for _, sw in ipairs(PRESET_COLORS) do if sw.id == ch.colorId and sw.id ~= "none" then bgCol = sw.swatch break end end
            pill.BackgroundColor3 = bgCol
            local lum = bgCol.R * 0.3 + bgCol.G * 0.59 + bgCol.B * 0.11
            pill.TextColor3 = (lum > 0.65) and Color3.fromRGB(15, 15, 15) or Color3.fromRGB(255, 255, 255)
            styleBox(pill, 4)
            pill.MouseButton1Click:Connect(function() state.selectedChipIdx = idx; UI.fn.renderTrackUI() end)
        end

        local selCh = (state.selectedChipIdx and trk[state.selectedChipIdx]) or nil
        if selCh then
            ciTitle.Text = string.format("PROGRAM #%d: %s", state.selectedChipIdx, string.upper(selCh.label))
            slDur.set(selCh.duration or 8); slSpd.set(selCh.rate or 2.4)
            local isBareng = (selCh.syncMode ~= "wave")
            btnSyncBareng.BackgroundColor3 = isBareng and th.accent or th.chipBg; btnSyncBareng.TextColor3 = isBareng and th.btnText or th.ink
            btnSyncWave.BackgroundColor3 = (not isBareng) and th.accent or th.chipBg; btnSyncWave.TextColor3 = (not isBareng) and th.btnText or th.ink
        else
            ciTitle.Text = "PROGRAM: KLIK PRESET DI BAWAH"
        end

        local activeFxList = {}
        for _, q in ipairs(QUICK_FX_CATALOG) do table.insert(activeFxList, {id = q.id, label = q.label}) end
        for _, nf in ipairs(ADDON_DB.notesEffects0To255 or {}) do
            if nf.id ~= "none" and (nf.fixture == "all" or nf.fixture == curFix.t) then
                table.insert(activeFxList, {id = nf.id, label = nf.label})
            end
        end
        for _, q in ipairs(activeFxList) do
            local isQ = selCh and (selCh.quickFx == q.id)
            local qb = Instance.new("TextButton", qfxGrid); qb.Text = q.label; qb.Font = Enum.Font.GothamMedium; qb.TextSize = 7; qb.TextTruncate = Enum.TextTruncate.AtEnd; qb.ZIndex = 5
            qb.BackgroundColor3 = isQ and th.accent or th.chipBg; qb.TextColor3 = isQ and th.btnText or th.ink; styleBox(qb, 4)
            qb.MouseButton1Click:Connect(function()
                if selCh then selCh.quickFx = q.id; UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks() end
            end)
        end
    end

    btnTAll.MouseButton1Click:Connect(function() targetMode = "all"; UI.fn.renderTrackUI() end)
    btnTSingle.MouseButton1Click:Connect(function() targetMode = "single"; UI.fn.renderTrackUI() end)

    local secPresetList = makeSection(pgPreset, "KOLEKSI PRESET (BEBAS JUMLAH DMX)")
    local catRow = Instance.new("Frame", secPresetList); catRow.Size = UDim2.new(1, 0, 0, 22); catRow.BackgroundTransparency = 1; catRow.ZIndex = 5
    local bCatMulti = makeBtn(catRow, "BARENG", 0, 84, "accent", function() end)
    local bCatIndep = makeBtn(catRow, "GELOMBANG", 88, 96, "chipBg", function() end)
    local bCatJeda = makeBtn(catRow, "JEDA / FLASH", 188, 92, "chipBg", function() end)

    local presetGrid = Instance.new("Frame", secPresetList); presetGrid.Size = UDim2.new(1, 0, 0, 0); presetGrid.AutomaticSize = Enum.AutomaticSize.Y; presetGrid.BackgroundTransparency = 1; presetGrid.ZIndex = 5
    local pgLay = Instance.new("UIGridLayout", presetGrid); pgLay.CellSize = UDim2.new(0.49, 0, 0, 22); pgLay.CellPadding = UDim2.new(0.02, 0, 0, 4)

    local function renderPresetGrid()
        local th = getTheme()
        bCatMulti.BackgroundColor3 = (state.presetCat == "multi") and th.accent or th.chipBg; bCatMulti.TextColor3 = (state.presetCat == "multi") and th.btnText or th.ink
        bCatIndep.BackgroundColor3 = (state.presetCat == "indep") and th.accent or th.chipBg; bCatIndep.TextColor3 = (state.presetCat == "indep") and th.btnText or th.ink
        bCatJeda.BackgroundColor3 = (state.presetCat == "jeda") and th.accent or th.chipBg; bCatJeda.TextColor3 = (state.presetCat == "jeda") and th.btnText or th.ink

        for _, c in ipairs(presetGrid:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        if state.presetCat == "jeda" then
            local jedas = {
                {name="Redup / Dim Down", pattern="fade_dim", rate=2.0, duration=3, colorId="none"},
                {name="Blackout / Mati", pattern="blackout", rate=2.0, duration=2, colorId="none"},
                {name="Flash Serempak", pattern="all_flash", rate=4.5, duration=4, colorId="none"},
                {name="Ganjil / Genap", pattern="odd_even", rate=4.0, duration=4, colorId="cyan"}
            }
            for _, pr in ipairs(jedas) do
                local b = Instance.new("TextButton", presetGrid); b.Text = "▶ " .. pr.name; b.Font = Enum.Font.GothamMedium; b.TextSize = 8; b.TextTruncate = Enum.TextTruncate.AtEnd; b.ZIndex = 5
                bindTheme(b, "secondary", "BackgroundColor3"); bindTheme(b, "btnText", "TextColor3"); styleBox(b, 4)
                b.MouseButton1Click:Connect(function() applyPresetFreedom({kind="preset", pattern=pr.pattern, label=pr.name, colorId=pr.colorId, duration=pr.duration, rate=pr.rate, syncMode="bareng"}) end)
            end
            return
        end

        local src = (state.presetCat == "multi") and ADDON_DB.multiPresets or ADDON_DB.indepPresets
        local sMode = (state.presetCat == "multi") and "bareng" or "wave"
        for _, pr in ipairs(src) do
            local b = Instance.new("TextButton", presetGrid); b.Text = "▶ " .. pr.name; b.Font = Enum.Font.GothamMedium; b.TextSize = 8; b.TextTruncate = Enum.TextTruncate.AtEnd; b.ZIndex = 5
            bindTheme(b, "chipBg", "BackgroundColor3"); bindTheme(b, "ink", "TextColor3"); styleBox(b, 4)
            b.MouseButton1Click:Connect(function()
                applyPresetFreedom({kind="preset", pattern=pr.pattern, label=pr.name, colorId=pr.colorId or "none", duration=pr.duration or 8, rate=pr.rate or 2.4, syncMode=sMode})
            end)
        end
    end
    bCatMulti.MouseButton1Click:Connect(function() state.presetCat = "multi"; renderPresetGrid() end)
    bCatIndep.MouseButton1Click:Connect(function() state.presetCat = "indep"; renderPresetGrid() end)
    bCatJeda.MouseButton1Click:Connect(function() state.presetCat = "jeda"; renderPresetGrid() end)
    renderPresetGrid()
end

-- D. HALAMAN MOVEMENT
do
    local secMove = makeSection(pgMove, "CUSTOM MOVEMENT (XY PAD)")
    local xyPad = Instance.new("TextButton", secMove); xyPad.Size = UDim2.new(1, 0, 0, 96); xyPad.Text = ""; xyPad.AutoButtonColor = false; xyPad.ZIndex = 5
    bindTheme(xyPad, "canvas", "BackgroundColor3"); styleBox(xyPad, 4)
    local lineH = Instance.new("Frame", xyPad); lineH.Size = UDim2.new(1, 0, 0, 1); lineH.Position = UDim2.new(0, 0, 0.5, 0); lineH.BorderSizePixel = 0; lineH.ZIndex = 5; bindTheme(lineH, "stroke", "BackgroundColor3")
    local lineV = Instance.new("Frame", xyPad); lineV.Size = UDim2.new(0, 1, 1, 0); lineV.Position = UDim2.new(0.5, 0, 0, 0); lineV.BorderSizePixel = 0; lineV.ZIndex = 5; bindTheme(lineV, "stroke", "BackgroundColor3")
    local dot = Instance.new("Frame", xyPad); dot.Size = UDim2.new(0, 12, 0, 12); dot.AnchorPoint = Vector2.new(0.5, 0.5); dot.Position = UDim2.new(0.5, 0, 0.5, 0); dot.ZIndex = 6; bindTheme(dot, "accent", "BackgroundColor3"); styleBox(dot, 6)

    local slPan, slTilt
    local pd = false
    local function updXY(i)
        local rx = math.clamp((i.Position.X - xyPad.AbsolutePosition.X) / math.max(1, xyPad.AbsoluteSize.X), 0, 1)
        local ry = math.clamp((i.Position.Y - xyPad.AbsolutePosition.Y) / math.max(1, xyPad.AbsoluteSize.Y), 0, 1)
        state.curPan = math.floor(rx * 100 + 0.5)/100; state.curTilt = math.floor((1 - ry) * 100 + 0.5)/100
        dot.Position = UDim2.new(state.curPan, 0, 1 - state.curTilt, 0)
        if slPan then slPan.set(state.curPan) end; if slTilt then slTilt.set(state.curTilt) end
    end
    xyPad.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then pd = true; updXY(i) end end)
    UserInputService.InputChanged:Connect(function(i) if pd and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then updXY(i) end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then pd = false end end)

    slPan = makeSlider(secMove, "Pan (X)", 0, 1, 0.5, false, function(v) state.curPan = v; dot.Position = UDim2.new(v, 0, 1 - state.curTilt, 0) end)
    slTilt = makeSlider(secMove, "Tilt (Y)", 0, 1, 0.5, false, function(v) state.curTilt = v; dot.Position = UDim2.new(state.curPan, 0, 1 - v, 0) end)
    makeSlider(secMove, "Dimmer", 0, 1, 1, false, function(v) state.curDim = v end)
    makeSlider(secMove, "Color", 0, 1, 0, false, function(v) state.curColor = v end)
    makeSlider(secMove, "Strobe", 0, 1, 0, false, function(v) state.curStrobe = v end)

    local mAct = Instance.new("Frame", secMove); mAct.Size = UDim2.new(1, 0, 0, 22); mAct.BackgroundTransparency = 1; mAct.ZIndex = 5
    makeBtn(mAct, "+ REKAM KE ALAMAT AKTIF", 0, 175, "accent", function()
        local key = tostring(state.activeTrackRigIdx)
        if not state.addressTracks[key] then state.addressTracks[key] = {} end
        local idx = #state.addressTracks[key] + 1
        table.insert(state.addressTracks[key], {
            kind = "custom_pose", pattern = "custom_pose", label = "Pose #" .. idx, colorId = "none", duration = 2, rate = 2.0,
            pose = {pan = state.curPan, tilt = state.curTilt, dim = state.curDim, color = state.curColor, strobe = state.curStrobe}
        })
        state.selectedChipIdx = idx; UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks()
        setStatus("Pose #" .. idx .. " direkam", false)
    end)
end

-- E. HALAMAN CUE (18 HALAMAN X 24 CUE = 432 SLOT)
do
    local secCue = makeSection(pgCue, "SLOT CUE (432 SLOT)")
    local cNavRow = Instance.new("Frame", secCue); cNavRow.Size = UDim2.new(1, 0, 0, 22); cNavRow.BackgroundTransparency = 1; cNavRow.ZIndex = 5
    local pgLbl = Instance.new("TextLabel", cNavRow); pgLbl.Size = UDim2.new(0, 74, 1, 0); pgLbl.Position = UDim2.new(0, 44, 0, 0); pgLbl.BackgroundTransparency = 1; pgLbl.Text = "Hal 1/18"; pgLbl.Font = Enum.Font.GothamBold; pgLbl.TextSize = 9; pgLbl.ZIndex = 5; bindTheme(pgLbl, "accent", "TextColor3")

    makeBtn(cNavRow, "<", 0, 38, "chipBg", function()
        state.cuePage = (state.cuePage > 1) and (state.cuePage - 1) or 18
        pgLbl.Text = "Hal " .. state.cuePage .. "/18"; UI.fn.refreshCueGrid()
    end)
    makeBtn(cNavRow, ">", 120, 38, "chipBg", function()
        state.cuePage = (state.cuePage < 18) and (state.cuePage + 1) or 1
        pgLbl.Text = "Hal " .. state.cuePage .. "/18"; UI.fn.refreshCueGrid()
    end)
    local filterBtn = makeBtn(cNavRow, "SEMUA", 164, 68, "chipBg", function()
        state.cueOnlyFilled = not state.cueOnlyFilled
        filterBtn.Text = state.cueOnlyFilled and "TERISI" or "SEMUA"
        UI.fn.refreshCueGrid()
    end)

    local searchBox = Instance.new("TextBox", secCue); searchBox.Size = UDim2.new(1, 0, 0, 22); searchBox.PlaceholderText = "Cari Nomor Cue (1-432)..."; searchBox.Text = ""; searchBox.Font = Enum.Font.Code; searchBox.TextSize = 9; searchBox.ClearTextOnFocus = false; searchBox.ZIndex = 5
    bindTheme(searchBox, "bg", "BackgroundColor3"); bindTheme(searchBox, "ink", "TextColor3"); styleBox(searchBox, 4)
    searchBox:GetPropertyChangedSignal("Text"):Connect(function() state.cueSearch = searchBox.Text; UI.fn.refreshCueGrid() end)

    local cGrid = Instance.new("Frame", secCue); cGrid.Size = UDim2.new(1, 0, 0, 0); cGrid.AutomaticSize = Enum.AutomaticSize.Y; cGrid.BackgroundTransparency = 1; cGrid.ZIndex = 5
    local cgLay = Instance.new("UIGridLayout", cGrid); cgLay.CellSize = UDim2.new(0.24, 0, 0, 26); cgLay.CellPadding = UDim2.new(0.013, 0, 0, 4)

    local cueIoRow = Instance.new("Frame", secCue); cueIoRow.Size = UDim2.new(1, 0, 0, 22); cueIoRow.BackgroundTransparency = 1; cueIoRow.ZIndex = 5
    local ioModal = Instance.new("Frame", main); ioModal.AnchorPoint = Vector2.new(0.5, 0.5); ioModal.Size = UDim2.new(0.84, 0, 0.68, 0); ioModal.Position = UDim2.new(0.5, 0, 0.5, 0); ioModal.Visible = false; ioModal.ZIndex = 45
    bindTheme(ioModal, "bg", "BackgroundColor3"); styleBox(ioModal, 6)
    local ioHdr = Instance.new("Frame", ioModal); ioHdr.Size = UDim2.new(1, 0, 0, 28); ioHdr.ZIndex = 46; bindTheme(ioHdr, "header", "BackgroundColor3"); styleBox(ioHdr, 6)
    local ioTit = Instance.new("TextLabel", ioHdr); ioTit.Size = UDim2.new(1, -30, 1, 0); ioTit.Position = UDim2.new(0, 8, 0, 0); ioTit.BackgroundTransparency = 1; ioTit.Text = "EKSPOR / IMPOR KODE CUE"; ioTit.Font = Enum.Font.GothamBold; ioTit.TextSize = 9; ioTit.TextXAlignment = Enum.TextXAlignment.Left; ioTit.ZIndex = 47; bindTheme(ioTit, "headerText", "TextColor3")
    makeBtn(ioHdr, "x", 0, 24, "danger", function() ioModal.Visible = false end).Position = UDim2.new(1, -28, 0, 3)

    local ioBox = Instance.new("TextBox", ioModal); ioBox.Size = UDim2.new(1, -12, 1, -66); ioBox.Position = UDim2.new(0, 6, 0, 32); ioBox.MultiLine = true; ioBox.TextWrapped = true; ioBox.ClearTextOnFocus = false; ioBox.Font = Enum.Font.Code; ioBox.TextSize = 8; ioBox.ZIndex = 46
    bindTheme(ioBox, "surface", "BackgroundColor3"); bindTheme(ioBox, "ink", "TextColor3"); styleBox(ioBox, 4)
    local ioFoot = Instance.new("Frame", ioModal); ioFoot.Size = UDim2.new(1, -12, 0, 22); ioFoot.Position = UDim2.new(0, 6, 1, -28); ioFoot.BackgroundTransparency = 1; ioFoot.ZIndex = 46
    makeBtn(ioFoot, "SALIN KODE", 0, 88, "chipBg", function() if setclipboard then setclipboard(ioBox.Text); setStatus("Kode Cue disalin", false) end end)
    makeBtn(ioFoot, "TERAPKAN IMPOR", 92, 118, "accent", function()
        local ok, dec = pcall(function() return HttpService:JSONDecode(ioBox.Text) end)
        if ok and type(dec) == "table" and dec.layer then
            workData.cues[state.cueId] = dec
            if uiPrefs.autoSave then saveToWorkAndSlot(true) end
            ioModal.Visible = false; UI.fn.refreshCueGrid(); setStatus("Cue #" .. state.cueId .. " diimpor", false)
        else
            setStatus("JSON Cue tidak valid", true)
        end
    end)

    makeBtn(cueIoRow, "EKSPOR", 0, 64, "accent", function()
        local c = workData.cues[state.cueId]
        if not c then setStatus("Cue #" .. state.cueId .. " kosong", true); return end
        local ok, enc = pcall(function() return HttpService:JSONEncode(c) end)
        if ok then ioTit.Text = "EKSPOR CUE #" .. state.cueId; ioBox.Text = string.gsub(enc, "[\n]", ""); ioModal.Visible = true end
    end)
    makeBtn(cueIoRow, "IMPOR", 68, 64, "chipBg", function()
        ioTit.Text = "IMPOR KE CUE #" .. state.cueId; ioBox.Text = ""; ioModal.Visible = true
    end)
    makeBtn(cueIoRow, "EDIT PREVIEW", 136, 94, "secondary", function()
        local c = workData.cues[state.cueId]
        if not c then setStatus("Cue #" .. state.cueId .. " kosong", true); return end
        if type(c._syTracks) == "table" then
            state.addressTracks = deepCopy(c._syTracks)
            state.activeTrackRigIdx = 1; state.selectedChipIdx = nil
            if c.chase then state.stepRate = c.chase.rate or 2.4; state.stepGlide = c.chase.glide or 0.35 end
            UI.fn.renderTrackUI(); UI.fn.compileAllAddressTracks(); UI.fn.switchTab("preset")
            setStatus("Cue #" .. state.cueId .. " siap diedit", false)
        elseif c.chase and type(c.chase.steps) == "table" and #c.chase.steps > 0 then
            state.compiledSteps = deepCopy(c.chase.steps)
            state.stepRate = c.chase.rate or 2.4; state.stepGlide = c.chase.glide or 0.35
            state.addressTracks = {}
            local firstFrame = c.chase.steps[1] or {}
            for rKey, _ in pairs(firstFrame) do
                local rNum = tonumber(rKey)
                if rNum and workData.rig[rNum] then
                    state.addressTracks[rKey] = {{kind="preset", pattern="circle", label="Cue#"..state.cueId, colorId="none", duration=6, rate=state.stepRate, quickFx="none", syncMode="bareng"}}
                end
            end
            state.stepTimelineLabels = {"Cue #" .. state.cueId .. " (" .. #state.compiledSteps .. "s)"}
            state.livePreviewOn = true; state.layoutEditMode = false
            UI.fn.renderTrackUI(); UI.fn.refreshMiniPreview(); UI.fn.switchTab("preview")
            setStatus("Cue #" .. state.cueId .. " dimuat", false)
        else
            setStatus("Cue #" .. state.cueId .. " kosong", true)
        end
    end)
    makeBtn(cueIoRow, "HAPUS", 234, 58, "danger", function()
        workData.cues[state.cueId] = nil
        if uiPrefs.autoSave then saveToWorkAndSlot(true) end
        UI.fn.refreshCueGrid(); setStatus("Cue #" .. state.cueId .. " dihapus", false)
    end)

    UI.fn.refreshCueGrid = function()
        local th = getTheme()
        for _, c in ipairs(cGrid:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        local startIdx = ((state.cuePage - 1) * 24) + 1
        local endIdx = startIdx + 23
        for i = startIdx, endIdx do
            local k = tostring(i)
            local c = workData.cues[k]
            local matchSearch = (#state.cueSearch == 0) or string.find(k, state.cueSearch, 1, true)
            local matchFilter = (not state.cueOnlyFilled) or (c ~= nil)
            if matchSearch and matchFilter then
                local isSel = (k == state.cueId)
                local b = Instance.new("TextButton", cGrid); b.BackgroundColor3 = isSel and th.accent or (c and th.secondary or th.chipBg)
                b.Text = "Cue " .. i .. "\n" .. (c and ((c.chase and c.chase.steps and (#c.chase.steps .. "s")) or string.upper(c.layer)) or "-"); b.Font = Enum.Font.GothamMedium; b.TextSize = 8; b.TextColor3 = (isSel or c) and th.btnText or th.ink; b.ZIndex = 5; styleBox(b, 4)
                b.MouseButton1Click:Connect(function() state.cueId = k; if UI.cueBox then UI.cueBox.Text = k end; UI.fn.refreshCueGrid() end)
            end
        end
    end
end

-- F. HALAMAN PREVIEW (VISUAL 13 JENIS LAMPU SESUAI KARAKTER FISIK & BENTUKNYA)
local FIXTURE_VISUALS = {
    clara    = {w = 18, h = 18, rad = 9,  tag = "C",  sub = "lens"},
    blinder2 = {w = 26, h = 14, rad = 7,  tag = "B2", sub = "dual_ring"},
    mapple   = {w = 20, h = 20, rad = 10, tag = "M",  sub = "3leaf"},
    retro    = {w = 20, h = 20, rad = 10, tag = "R",  sub = "hex_ring"},
    pixel    = {w = 34, h = 9,  rad = 2,  tag = "PX", sub = "bar4"},
    sbar     = {w = 34, h = 8,  rad = 2,  tag = "SB", sub = "bar4"},
    wall     = {w = 30, h = 9,  rad = 2,  tag = "WL", sub = "bar3"},
    flower   = {w = 20, h = 20, rad = 10, tag = "FL", sub = "flower"},
    windmill = {w = 20, h = 20, rad = 10, tag = "WM", sub = "blades"},
    strobe   = {w = 24, h = 12, rad = 2,  tag = "ST", sub = "strobe_tube"},
    parled   = {w = 16, h = 16, rad = 8,  tag = "PL", sub = "par"},
    blinder  = {w = 18, h = 18, rad = 3,  tag = "BL", sub = "quad4"},
    fogger   = {w = 20, h = 13, rad = 2,  tag = "FG", sub = "fog"}
}

local function computeDynamicShapePoints(shapeName, count, aspectRatio)
    local pts = {}
    if count <= 0 then return pts end
    local rx = (aspectRatio >= 1) and (0.40 / aspectRatio) or 0.40
    local ry = (aspectRatio < 1) and (0.40 * aspectRatio) or 0.40

    if shapeName == "line" then
        for i = 1, count do table.insert(pts, {x = (count == 1) and 0.5 or (0.08 + (i - 1) * (0.84 / math.max(1, count - 1))), y = 0.24}) end
    elseif shapeName == "wings" then
        local half = math.ceil(count / 2)
        for i = 1, count do
            if i <= half then table.insert(pts, {x = 0.14, y = 0.16 + ((i - 1) * (0.68 / math.max(1, half - 1)))})
            else local j = i - half; table.insert(pts, {x = 0.86, y = 0.16 + ((j - 1) * (0.68 / math.max(1, (count - half) - 1)))}) end
        end
    elseif shapeName == "circle_palang" then
        local outerN = math.max(4, math.floor(count * 0.67))
        local innerN = count - outerN
        for i = 0, outerN - 1 do
            local rad = math.rad(-90 + (i * (360 / outerN)))
            table.insert(pts, {x = 0.5 + math.cos(rad) * rx, y = 0.5 + math.sin(rad) * ry})
        end
        for i = 0, innerN - 1 do
            local rad = math.rad(-45 + (i * (360 / math.max(1, innerN))))
            table.insert(pts, {x = 0.5 + math.cos(rad) * (rx * 0.52), y = 0.5 + math.sin(rad) * (ry * 0.52)})
        end
    elseif shapeName == "xcross" then
        local half = math.ceil(count / 2)
        for i = 1, count do
            if i <= half then
                local t = (half == 1) and 0.5 or ((i - 1) / (half - 1))
                table.insert(pts, {x = 0.16 + t * 0.68, y = 0.16 + t * 0.68})
            else
                local j = i - half; local rem = math.max(1, count - half)
                local t = (rem == 1) and 0.5 or ((j - 1) / (rem - 1))
                table.insert(pts, {x = 0.84 - t * 0.68, y = 0.16 + t * 0.68})
            end
        end
    else
        local sides, startDeg = 32, -90
        if shapeName == "square" then sides = 4; startDeg = 45
        elseif shapeName == "triangle" then sides = 3
        elseif shapeName == "pentagon" then sides = 5
        elseif shapeName == "hexagon" then sides = 6; startDeg = 0 end

        local verts = {}
        for i = 0, sides - 1 do
            local rad = math.rad(startDeg + (i * (360 / sides)))
            table.insert(verts, {x = 0.5 + math.cos(rad) * rx, y = 0.5 + math.sin(rad) * ry})
        end
        local segLens, totalLen = {}, 0
        for i = 1, sides do
            local a, b = verts[i], verts[(i % sides) + 1]
            local d = math.sqrt((b.x - a.x)^2 + (b.y - a.y)^2)
            segLens[i] = d; totalLen = totalLen + d
        end
        for k = 0, count - 1 do
            local targetDist, acc = (k / count) * totalLen, 0
            for i = 1, sides do
                local d = segLens[i]
                if acc + d >= targetDist or i == sides then
                    local a, b = verts[i], verts[(i % sides) + 1]
                    local t = (d > 0) and ((targetDist - acc) / d) or 0
                    table.insert(pts, {x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t})
                    break
                end
                acc = acc + d
            end
        end
    end
    return pts
end

do
    local secPv = makeSection(pgPreview, "STAGE PREVIEW (13 FIXTURE VISUAL)")
    local pvTools = Instance.new("Frame", secPv); pvTools.Size = UDim2.new(1, 0, 0, 22); pvTools.BackgroundTransparency = 1; pvTools.ZIndex = 5
    local pvToggle = makeBtn(pvTools, "LIVE: ON", 0, 68, "accent", function() end)
    makeBtn(pvTools, "ATAS", 72, 48, "chipBg", function() state.previewView = "top" end)
    makeBtn(pvTools, "DEPAN", 124, 52, "chipBg", function() state.previewView = "front" end)
    local geserBtn = makeBtn(pvTools, "GESER: OFF", 180, 74, "chipBg", function()
        state.layoutEditMode = not state.layoutEditMode
        if state.layoutEditMode then state.livePreviewOn = false end
        UI.fn.refreshMiniPreview()
    end)

    local pvCanvas = Instance.new("Frame", secPv); pvCanvas.Size = UDim2.new(1, 0, 0, 178); pvCanvas.ClipsDescendants = true; pvCanvas.ZIndex = 5
    bindTheme(pvCanvas, "canvas", "BackgroundColor3"); styleBox(pvCanvas, 4)

    -- Grid garis bantu ala RKDESIGN Layout
    for n = 1, 5 do
        local gv = Instance.new("Frame", pvCanvas); gv.Position = UDim2.fromScale(n / 6, 0); gv.Size = UDim2.new(0, 1, 1, 0); gv.BackgroundColor3 = Color3.fromRGB(28, 28, 33); gv.BorderSizePixel = 0; gv.ZIndex = 5
        local gh = Instance.new("Frame", pvCanvas); gh.Position = UDim2.fromScale(0, n / 6); gh.Size = UDim2.new(1, 0, 0, 1); gh.BackgroundColor3 = Color3.fromRGB(28, 28, 33); gh.BorderSizePixel = 0; gh.ZIndex = 5
    end

    local tplGrid = Instance.new("Frame", secPv); tplGrid.Size = UDim2.new(1, 0, 0, 0); tplGrid.AutomaticSize = Enum.AutomaticSize.Y; tplGrid.BackgroundTransparency = 1; tplGrid.ZIndex = 5
    local tgLay = Instance.new("UIGridLayout", tplGrid); tgLay.CellSize = UDim2.new(0.32, 0, 0, 21); tgLay.CellPadding = UDim2.new(0.02, 0, 0, 4)

    local dots = {}
    UI.fn.rebuildPreview = function()
        local th = getTheme()
        for _, d in ipairs(dots) do d.head:Destroy(); d.beam:Destroy(); d.spot:Destroy() end; dots = {}
        local visualList = {}
        for rigIdx, fix in ipairs(workData.rig) do
            local vCnt = math.max(1, tonumber(previewCounts[tostring(rigIdx)]) or 1)
            for sub = 1, vCnt do
                local offX = (vCnt == 1) and fix.x or math.clamp(fix.x + ((sub - (vCnt + 1)/2) * 0.08), 0.06, 0.94)
                table.insert(visualList, {rigIdx = rigIdx, fix = fix, vx = offX, vy = fix.y})
            end
        end

        for idx, item in ipairs(visualList) do
            local sh = FIXTURE_VISUALS[item.fix.t] or FIXTURE_VISUALS.clara
            local sc = uiPrefs.iconScale * 0.85
            local wPx = math.max(12, math.floor(sh.w * sc)); local hPx = math.max(8, math.floor(sh.h * sc))

            local beam = Instance.new("Frame", pvCanvas); beam.Size = UDim2.new(0, math.max(6, wPx - 4), 0, 32); beam.AnchorPoint = Vector2.new(0.5, 0.5); beam.BackgroundColor3 = th.accent; beam.BackgroundTransparency = 0.52; beam.BorderSizePixel = 0; beam.ZIndex = 6
            local head = Instance.new("TextButton", pvCanvas); head.Size = UDim2.new(0, wPx, 0, hPx); head.AnchorPoint = Vector2.new(0.5, 0.5); head.Text = sh.tag; head.Font = Enum.Font.GothamBold; head.TextSize = 7; head.BackgroundColor3 = th.chipBg; head.TextColor3 = th.ink; head.AutoButtonColor = false; head.ZIndex = 8; styleBox(head, math.floor(sh.rad * sc))
            local spot = Instance.new("Frame", pvCanvas); spot.Size = UDim2.new(0, 8, 0, 8); spot.AnchorPoint = Vector2.new(0.5, 0.5); spot.BackgroundColor3 = th.accent; spot.ZIndex = 7; styleBox(spot, 4)

            -- Detail elemen internal ikon per jenis lampu
            local subNodes = {}
            if sh.sub == "bar4" or sh.sub == "bar3" then
                local segs = (sh.sub == "bar4") and 4 or 3
                for sIdx = 1, segs do
                    local seg = Instance.new("Frame", head)
                    seg.Size = UDim2.new((1 / segs) - 0.06, 0, 0.55, 0)
                    seg.Position = UDim2.new((sIdx - 1) / segs + 0.03, 0, 0.22, 0)
                    seg.BackgroundColor3 = th.accent; seg.BorderSizePixel = 0; seg.ZIndex = 9
                    table.insert(subNodes, seg)
                end
            elseif sh.sub == "quad4" then
                for qIdx = 1, 4 do
                    local q = Instance.new("Frame", head)
                    q.Size = UDim2.new(0.38, 0, 0.38, 0)
                    q.Position = UDim2.new(((qIdx - 1) % 2) * 0.46 + 0.08, 0, math.floor((qIdx - 1) / 2) * 0.46 + 0.08, 0)
                    q.BackgroundColor3 = Color3.fromRGB(255, 225, 130); q.BorderSizePixel = 0; q.ZIndex = 9
                    table.insert(subNodes, q)
                end
            elseif sh.sub == "dual_ring" then
                for rIdx = 1, 2 do
                    local rng = Instance.new("Frame", head)
                    rng.Size = UDim2.new(0.38, 0, 0.72, 0)
                    rng.Position = UDim2.new((rIdx == 1) and 0.08 or 0.54, 0, 0.14, 0)
                    rng.BackgroundColor3 = Color3.fromRGB(255, 200, 90); rng.BorderSizePixel = 0; rng.ZIndex = 9
                    styleBox(rng, 6); table.insert(subNodes, rng)
                end
            elseif sh.sub == "hex_ring" then
                local core = Instance.new("Frame", head)
                core.Size = UDim2.new(0.45, 0, 0.45, 0); core.AnchorPoint = Vector2.new(0.5, 0.5); core.Position = UDim2.new(0.5, 0, 0.5, 0)
                core.BackgroundColor3 = Color3.fromRGB(255, 190, 90); core.BorderSizePixel = 0; core.ZIndex = 9
                styleBox(core, 5); table.insert(subNodes, core)
            end

            head.Position = UDim2.new(item.vx, 0, item.vy, 0); spot.Position = UDim2.new(item.vx, 0, item.vy, 0); beam.Position = UDim2.new(item.vx, 0, item.vy, 0)

            local dr = false
            head.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    if state.layoutEditMode then dr = true end
                end
            end)
            UserInputService.InputChanged:Connect(function(inp)
                if dr and state.layoutEditMode and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                    local nx = math.clamp(math.floor(((inp.Position.X - pvCanvas.AbsolutePosition.X) / math.max(1, pvCanvas.AbsoluteSize.X)) * 100 + 0.5)/100, 0.05, 0.95)
                    local ny = math.clamp(math.floor(((inp.Position.Y - pvCanvas.AbsolutePosition.Y) / math.max(1, pvCanvas.AbsoluteSize.Y)) * 100 + 0.5)/100, 0.08, 0.92)
                    dots[idx].vx = nx; dots[idx].vy = ny; item.fix.x = nx; item.fix.y = ny
                    head.Position = UDim2.new(nx, 0, ny, 0)
                end
            end)
            UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dr = false end end)

            dots[idx] = {head = head, beam = beam, spot = spot, subNodes = subNodes, rigIdx = item.rigIdx, fix = item.fix, vx = item.vx, vy = item.vy}
        end
    end

    for _, pTpl in ipairs(ADDON_DB.previewTemplates) do
        local b = Instance.new("TextButton", tplGrid); b.Text = pTpl.name; b.Font = Enum.Font.GothamMedium; b.TextSize = 7; b.TextTruncate = Enum.TextTruncate.AtEnd; b.ZIndex = 5
        bindTheme(b, "chipBg", "BackgroundColor3"); bindTheme(b, "ink", "TextColor3"); styleBox(b, 4)
        b.MouseButton1Click:Connect(function()
            if #dots == 0 then UI.fn.rebuildPreview() end
            local cw = math.max(1, pvCanvas.AbsoluteSize.X); local ch = math.max(1, pvCanvas.AbsoluteSize.Y)
            local pts = pTpl.points or computeDynamicShapePoints(pTpl.shape or "circle", #dots, cw / ch)
            for idx, d in ipairs(dots) do
                local p = pts[((idx - 1) % #pts) + 1]
                d.vx = p.x; d.vy = p.y; d.fix.x = p.x; d.fix.y = p.y
                d.head.Position = UDim2.new(p.x, 0, p.y, 0)
            end
            setStatus("Formasi (" .. #dots .. " lampu): " .. pTpl.name, false)
        end)
    end

    local tlBox = Instance.new("TextLabel", secPv); tlBox.Size = UDim2.new(1, 0, 0, 0); tlBox.AutomaticSize = Enum.AutomaticSize.Y; tlBox.BackgroundTransparency = 1; tlBox.Text = "Jalur aktif: -"; tlBox.Font = Enum.Font.Code; tlBox.TextSize = 8; tlBox.TextWrapped = true; tlBox.TextXAlignment = Enum.TextXAlignment.Left; tlBox.ZIndex = 5; bindTheme(tlBox, "subInk", "TextColor3")

    UI.fn.refreshMiniPreview = function()
        local th = getTheme()
        pvToggle.Text = state.livePreviewOn and "LIVE: ON" or "LIVE: OFF"
        pvToggle.BackgroundColor3 = state.livePreviewOn and th.accent or th.danger
        geserBtn.Text = state.layoutEditMode and "GESER: ON" or "GESER: OFF"
        geserBtn.BackgroundColor3 = state.layoutEditMode and th.secondary or th.chipBg
        if #state.stepTimelineLabels == 0 then tlBox.Text = "Jalur aktif: Kosong (pilih preset di tab Preset)"
        else tlBox.Text = table.concat(state.stepTimelineLabels, "\n") end
    end
    pvToggle.MouseButton1Click:Connect(function()
        state.livePreviewOn = not state.livePreviewOn
        if state.livePreviewOn then state.layoutEditMode = false end
        UI.fn.refreshMiniPreview()
    end)

    RunService.RenderStepped:Connect(function()
        if not main.Visible or not pgPreview.Visible then return end
        local th = getTheme()
        local isLive = state.livePreviewOn and (not state.layoutEditMode)
        local totalSteps = #state.compiledSteps
        local f1, f2, frac = nil, nil, 0
        if isLive and totalSteps > 0 then
            local raw = (os.clock() * state.stepRate) % totalSteps
            local i1 = math.floor(raw) + 1; local i2 = (i1 % totalSteps) + 1
            frac = raw - math.floor(raw); f1 = state.compiledSteps[i1]; f2 = state.compiledSteps[i2]
        end
        local cw = pvCanvas.AbsoluteSize.X; if cw < 10 then cw = 320 end
        local ch = pvCanvas.AbsoluteSize.Y; if ch < 10 then ch = 178 end
        for i, d in ipairs(dots) do
            local caps = FIXTURE_CAPABILITIES[d.fix.t] or FIXTURE_CAPABILITIES.clara
            local canMove = caps.hasPanTilt or caps.hasTiltOnly
            d.beam.Visible = isLive and canMove
            d.spot.Visible = isLive and canMove
            if not isLive then
                d.head.Rotation = 0
            else
                local pan, tilt = 0.5, 0.5
                local vTbl = d.fix.v
                local rk = tostring(d.rigIdx)
                if f1 and f1[rk] and f1[rk].v then
                    vTbl = f1[rk].v; pan = vTbl.pan or 0.5; tilt = vTbl.tilt or 0.5
                    if state.stepGlide > 0 and f2 and f2[rk] and f2[rk].v then
                        local v2 = f2[rk].v; local g = frac * state.stepGlide
                        pan = pan + ((v2.pan or pan) - pan) * g; tilt = tilt + ((v2.tilt or tilt) - tilt) * g
                    end
                elseif totalSteps == 0 then
                    local wv = os.clock() * 2 + (i * 0.45)
                    pan = 0.5 + math.cos(wv) * 0.30; tilt = 0.5 + math.sin(wv) * 0.30
                end
                local dim = vTbl.dim or vTbl.int or vTbl.mdim or vTbl.rdim or vTbl.d1 or vTbl.dins or vTbl.fog or 1
                local col = th.accent
                if vTbl.r ~= nil and not (vTbl.r == 1 and vTbl.g == 1 and vTbl.b == 1 and (vTbl.color or 0) == 0) then
                    col = Color3.new(vTbl.r, vTbl.g, vTbl.b)
                elseif (vTbl.color or vTbl.col1 or 0) > 0.02 then
                    col = Color3.fromHSV((vTbl.color or vTbl.col1) % 1, 0.95, 1)
                end

                for sIdx, sn in ipairs(d.subNodes or {}) do
                    if dim <= 0.05 then
                        sn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
                    else
                        local chaseGlow = ((math.floor(os.clock() * 8) + sIdx) % math.max(1, #d.subNodes) == 0)
                        sn.BackgroundColor3 = chaseGlow and Color3.new(1, 1, 1) or col
                    end
                end

                if canMove then
                    d.head.BackgroundColor3 = col; d.head.TextColor3 = th.btnText
                    local tx = caps.hasPanTilt and math.clamp(d.vx + (pan - 0.5) * 0.36, 0.04, 0.96) or d.vx
                    local ty = (state.previewView == "top") and math.clamp(d.vy + 0.16 + (0.5 - tilt) * 0.42, 0.08, 0.92) or math.clamp(d.vy + 0.46 - tilt * 0.42, 0.15, 0.92)
                    d.spot.Position = UDim2.new(tx, 0, ty, 0)
                    local dx, dy = (tx - d.vx) * cw, (ty - d.vy) * ch
                    local deg = math.deg(math.atan2(dy, dx)) - 90
                    d.beam.Position = UDim2.new(d.vx, dx * 0.5, d.vy, dy * 0.5); d.beam.Size = UDim2.new(0, 7, 0, math.max(8, math.sqrt(dx*dx + dy*dy)))
                    d.beam.Rotation = deg; d.head.Rotation = deg
                    d.beam.BackgroundTransparency = (dim <= 0.05) and 0.96 or 0.48
                    d.beam.BackgroundColor3 = col; d.spot.BackgroundColor3 = col
                else
                    d.head.Rotation = 0
                    if dim <= 0.05 then
                        d.head.BackgroundColor3 = Color3.fromRGB(28, 28, 34); d.head.TextColor3 = Color3.fromRGB(120, 120, 130)
                    else
                        d.head.BackgroundColor3 = col; d.head.TextColor3 = th.btnText
                    end
                end
            end
        end
    end)
end

-- G. HALAMAN SETTING STUDIO
do
    local secSet = makeSection(pgSetting, "PENGATURAN SY-DESIGN-LIGHT")
    makeChips(secSet, "Bahasa:", {"Indo", "Gen Z", "Inggris", "Jawa", "Sunda", "India"}, uiPrefs.lang, function(v)
        uiPrefs.lang = v; savePrefs(); UI.fn.applyLanguage(); setStatus("Bahasa: " .. v, false)
    end)
    makeChips(secSet, "Tema:", {"RK Minimalist", "SY Violet", "OLED Pure"}, uiPrefs.themeName, function(v)
        uiPrefs.themeName = v; savePrefs(); UI.fn.applyTheme()
    end)
    makeSlider(secSet, "Skala UI", 0.35, 1.40, uiPrefs.uiScale, false, function(v) uiPrefs.uiScale = v; uiScaleObj.Scale = v; savePrefs() end)
    makeSlider(secSet, "Lebar Window", 360, 920, uiPrefs.winWidth, true, function(v) uiPrefs.winWidth = v; main.Size = UDim2.new(0, v, 0, uiPrefs.winHeight); savePrefs() end)
    makeSlider(secSet, "Tinggi Window", 260, 720, uiPrefs.winHeight, true, function(v) uiPrefs.winHeight = v; main.Size = UDim2.new(0, uiPrefs.winWidth, 0, v); savePrefs() end)
    makeSlider(secSet, "Skala Ikon Lampu", 0.5, 1.8, uiPrefs.iconScale, false, function(v) uiPrefs.iconScale = v; savePrefs(); if UI.fn.rebuildPreview then UI.fn.rebuildPreview() end end)

    local urlBox = Instance.new("TextBox", secSet); urlBox.Size = UDim2.new(1, 0, 0, 22); urlBox.PlaceholderText = "URL Raw GitHub apex_presets_addon.json..."; urlBox.Text = uiPrefs.addonUrl or ""; urlBox.Font = Enum.Font.Code; urlBox.TextSize = 8; urlBox.ClearTextOnFocus = false; urlBox.ZIndex = 5
    bindTheme(urlBox, "bg", "BackgroundColor3"); bindTheme(urlBox, "ink", "TextColor3"); styleBox(urlBox, 4)
    makeBtn(secSet, "UPDATE ADDON DARI GITHUB", 0, 210, "accent", function()
        uiPrefs.addonUrl = urlBox.Text; savePrefs()
        local ok = loadAddonData(urlBox.Text)
        if ok and UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
        setStatus(ok and "Addon diperbarui" or "Gagal memuat URL", not ok)
    end)
end

-- FOOTER BAR MINIMALIS (STATUS KIRI + CUE + SIMPAN CUE + TIMPA WORK.JSON)
do
    local stLbl = Instance.new("TextLabel", UI.foot); stLbl.Size = UDim2.new(1, -280, 1, 0); stLbl.Position = UDim2.new(0, 8, 0, 0); stLbl.BackgroundTransparency = 1; stLbl.Text = "Siap"; stLbl.Font = Enum.Font.Gotham; stLbl.TextSize = 9; stLbl.TextXAlignment = Enum.TextXAlignment.Left; stLbl.TextTruncate = Enum.TextTruncate.AtEnd; stLbl.ZIndex = 4
    bindTheme(stLbl, "subInk", "TextColor3"); UI.statusLbl = stLbl

    local cBox = Instance.new("TextBox", UI.foot); cBox.Size = UDim2.new(0, 34, 0, 20); cBox.Position = UDim2.new(1, -268, 0.5, -10); cBox.Text = state.cueId; cBox.Font = Enum.Font.Code; cBox.TextSize = 9; cBox.ClearTextOnFocus = false; cBox.ZIndex = 4; bindTheme(cBox, "chipBg", "BackgroundColor3"); bindTheme(cBox, "ink", "TextColor3"); styleBox(cBox, 4)
    UI.cueBox = cBox
    cBox.FocusLost:Connect(function()
        local n = math.clamp(math.floor(tonumber(cBox.Text) or 1), 1, 432)
        state.cueId = tostring(n); cBox.Text = state.cueId; UI.fn.refreshCueGrid()
    end)

    local saveCueBtn = makeBtn(UI.foot, "SIMPAN CUE", 0, 96, "secondary", function()
        if #state.compiledSteps == 0 then setStatus("Pilih preset dulu", true); return end
        workData.cues[state.cueId] = {
            layer = "chs", fx = {}, eff = {},
            _syTracks = deepCopy(state.addressTracks),
            chase = {glide = state.stepGlide, dir = ">", seq = false, off = 0, rate = state.stepRate, steps = deepCopy(state.compiledSteps)}
        }
        if uiPrefs.autoSave then saveToWorkAndSlot(true) end
        UI.fn.refreshCueGrid(); setStatus("Disimpan ke Cue #" .. state.cueId, false)
    end)
    saveCueBtn.Position = UDim2.new(1, -228, 0.5, -11); saveCueBtn.Size = UDim2.new(0, 96, 0, 22); saveCueBtn.ZIndex = 4

    local expBtn = makeBtn(UI.foot, "TIMPA WORK.JSON", 0, 122, "accent", function()
        local ok, m = saveToWorkAndSlot(true); setStatus(m, not ok)
    end)
    expBtn.Position = UDim2.new(1, -126, 0.5, -11); expBtn.Size = UDim2.new(0, 120, 0, 22); expBtn.ZIndex = 4
end

UI.fn.applyLanguage = function()
    btnHomeStart.Text = "▶  " .. tr("start")
    btnHomeData.Text = tr("data")
    btnHomeSet.Text = tr("setting")
    for k, btn in pairs(UI.tabs) do btn.Text = tr(k) end
end

UI.fn.applyTheme = function()
    local th = getTheme()
    for _, b in ipairs(UI.themeBindings) do if b.obj and b.obj.Parent then b.obj[b.prop] = th[b.role] end end
    for _, c in ipairs(UI.chips) do c.retheme() end
    UI.fn.switchTab(UI.activeTab)
    if UI.fn.fullRefreshAll then UI.fn.fullRefreshAll() end
end

UI.fn.fullRefreshAll = function()
    if UI.fn.refreshRigList then UI.fn.refreshRigList() end
    if UI.fn.refreshArrangeList then UI.fn.refreshArrangeList() end
    if UI.fn.renderTrackUI then UI.fn.renderTrackUI() end
    if UI.fn.refreshCueGrid then UI.fn.refreshCueGrid() end
    if UI.fn.rebuildPreview then UI.fn.rebuildPreview() end
    if UI.fn.refreshMiniPreview then UI.fn.refreshMiniPreview() end
end

UI.fn.applyLanguage()
UI.fn.applyTheme()
UI.fn.switchTab("dmx")

-- SPLASH LOADING 3 DETIK -> HALAMAN BERANDA
task.spawn(function()
    local steps = 30
    for i = 1, steps do
        spBarFill.Size = UDim2.new(i / steps, 0, 1, 0)
        task.wait(0.1)
    end
    splashFrame.Visible = false
    homeFrame.Visible = true
end)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

if _G.SY_GAME_LINK_STOP then
	pcall(_G.SY_GAME_LINK_STOP)
end

local SY_GameLink = {
	remoteName = "UDP_DMXDATA",
	remoteNames = {"UDP_DMXDATA"},
	extraSearchPaths = {},
	scanInterval = 1.0,
	lastScan = -10,
	vehicle = nil,
	remotes = {},
	connected = false,
	status = "Menunggu koneksi...",
	onStatusChanged = nil,
}

local function sySetStatus(newStatus, isConn)
	SY_GameLink.connected = (isConn == true)
	if SY_GameLink.status ~= newStatus then
		SY_GameLink.status = newStatus
		if type(SY_GameLink.onStatusChanged) == "function" then
			pcall(SY_GameLink.onStatusChanged, SY_GameLink.status, SY_GameLink.connected, SY_GameLink.remotes, SY_GameLink.vehicle)
		end
	end
end

local function syIsRemoteMatch(nameStr)
	if type(nameStr) ~= "string" then return false end
	local low = string.lower(nameStr)
	if SY_GameLink.remoteName and SY_GameLink.remoteName ~= "" then
		if low == string.lower(SY_GameLink.remoteName) then
			return true
		end
	end
	for _, n in ipairs(SY_GameLink.remoteNames or {}) do
		if type(n) == "string" and low == string.lower(n) then
			return true
		end
	end
	return false
end

local function syFindModelFromSeat()
	local char = LocalPlayer and LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	local cur = seat
	while cur and cur ~= workspace do
		if cur:IsA("Model") then
			return cur
		end
		cur = cur.Parent
	end
	return nil
end

function SY_GameLink.connect(force)
	local now = os.clock()
	if not force and (now - SY_GameLink.lastScan < SY_GameLink.scanInterval) then
		return SY_GameLink.remotes, SY_GameLink.vehicle
	end
	SY_GameLink.lastScan = now

	local found = {}
	local seen = {}
	local function addRem(r)
		if r and r:IsA("RemoteEvent") and syIsRemoteMatch(r.Name) and not seen[r] then
			seen[r] = true
			table.insert(found, r)
		end
	end

	local veh = syFindModelFromSeat()
	SY_GameLink.vehicle = veh

	if veh and veh.Parent then
		for _, d in ipairs(veh:GetDescendants()) do
			addRem(d)
		end
	end

	if #found == 0 then
		for _, pathName in ipairs(SY_GameLink.extraSearchPaths or {}) do
			local root = workspace:FindFirstChild(pathName, true) or ReplicatedStorage:FindFirstChild(pathName, true)
			if root then
				for _, d in ipairs(root:GetDescendants()) do
					addRem(d)
				end
			end
		end
	end

	if #found == 0 then
		for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
			addRem(d)
		end
	end

	if #found == 0 then
		for _, d in ipairs(workspace:GetDescendants()) do
			addRem(d)
		end
	end

	SY_GameLink.remotes = found

	if #found > 0 then
		local vLabel = veh and veh.Name or "Game"
		sySetStatus("Nyambung: " .. vLabel .. " (" .. #found .. " remote)", true)
	elseif veh then
		sySetStatus("Kendaraan terdeteksi (" .. veh.Name .. "), remote belum ada", false)
	else
		sySetStatus("Belum nyambung ke game", false)
	end

	return found, veh
end

function SY_GameLink.fire(payload)
	local rems = SY_GameLink.remotes
	if #rems == 0 then
		rems = SY_GameLink.connect(true)
	end
	local sent = 0
	for _, r in ipairs(rems) do
		if r and r.Parent then
			if pcall(r.FireServer, r, payload) then
				sent += 1
			end
		end
	end
	return sent > 0, sent
end

SY_GameLink.connect(true)

local hbConn = RunService.Heartbeat:Connect(function()
	SY_GameLink.connect(false)
end)

_G.SY_GAME_LINK_STOP = function()
	if hbConn then
		pcall(function() hbConn:Disconnect() end)
	end
end
