--[[
    SlimeUI 2.0.0
    Roblox UI library with one Game HUD look and three palettes (Slime, Sakura, Blaze).
    https://github.com/SlimexDev/SlimeUI

    local SlimeUI = loadstring(game:HttpGet("<raw link to dist/SlimeUI2.lua>"))()
    local Window = SlimeUI:CreateWindow({ Title = "My Hub", Palette = "Slime" })  -- or "Sakura" / "Blaze"
]]

-- >>> Core.lua
---------------------------------------------------------------------
-- Core: library table, services, fonts, shared colours
---------------------------------------------------------------------
local SlimeUI = {
    Version = "2.0.0",
    Author = "SlimexDev",
    Repository = "https://github.com/SlimexDev/SlimeUI",
    -- the Slime Hub logo is downloaded from here once (SlimeUI/assets/logo.png) when a window has no Logo
    AssetsUrl = "https://raw.githubusercontent.com/SlimexDev/SlimeUI/main/assets/",
    Folder = "SlimeUI",
    Flags = {},
    Options = {},
    KeyInfo = nil,
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local env = (typeof(getgenv) == "function" and getgenv()) or _G
local NSK = NumberSequenceKeypoint.new
local CSK = ColorSequenceKeypoint.new
local RGB = Color3.fromRGB

local W_REG, W_MED, W_SEMI, W_BOLD =
    Enum.FontWeight.Regular, Enum.FontWeight.Medium, Enum.FontWeight.SemiBold, Enum.FontWeight.Bold
-- Font families: Roblox fonts until Fonts.Load() (Fonts.lua) swaps in the web fonts
-- Chakra Petch (titles), Barlow (body) and JetBrains Mono (numbers, chips)
local Fonts = {
    Body = "rbxasset://fonts/families/BuilderSans.json",
    Title = "rbxasset://fonts/families/Sarpanch.json",
    Mono = "rbxasset://fonts/families/RobotoMono.json",
    Scale = {},
    Space = {},
    Adv = {},
}

-- Body font in a weight (titles use Theme.Style.Title, numbers and chips Theme.Style.Mono)
local function F(weight, family)
    return Font.new(family or Fonts.Body, weight or W_REG)
end

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local RED = RGB(255, 92, 92)
local AMBER = RGB(255, 210, 63)

-- >>> Icons.lua
---------------------------------------------------------------------
-- Icons (Lucide)
---------------------------------------------------------------------
local IconIds = {
    ["accessibility"]=10709751939,["activity"]=10709752035,["air-vent"]=10709752131,["airplay"]=10709752254,["alarm-check"]=10709752405,["alarm-clock"]=10709752630,
    ["alarm-clock-off"]=10709752508,["alarm-minus"]=10709752732,["alarm-plus"]=10709752825,["album"]=10709752906,["alert-circle"]=10709752996,["alert-octagon"]=10709753064,
    ["alert-triangle"]=10709753149,["align-center"]=10709753570,["align-center-horizontal"]=10709753272,["align-center-vertical"]=10709753421,["align-end-horizontal"]=10709753692,["align-end-vertical"]=10709753808,
    ["align-horizontal-distribute-center"]=10747779791,["align-horizontal-distribute-end"]=10747784534,["align-horizontal-distribute-start"]=10709754118,["align-horizontal-justify-center"]=10709754204,["align-horizontal-justify-end"]=10709754317,["align-horizontal-justify-start"]=10709754436,
    ["align-horizontal-space-around"]=10709754590,["align-horizontal-space-between"]=10709754749,["align-justify"]=10709759610,["align-left"]=10709759764,["align-right"]=10709759895,["align-start-horizontal"]=10709760051,
    ["align-start-vertical"]=10709760244,["align-vertical-distribute-center"]=10709760351,["align-vertical-distribute-end"]=10709760434,["align-vertical-distribute-start"]=10709760612,["align-vertical-justify-center"]=10709760814,["align-vertical-justify-end"]=10709761003,
    ["align-vertical-justify-start"]=10709761176,["align-vertical-space-around"]=10709761324,["align-vertical-space-between"]=10709761434,["anchor"]=10709761530,["angry"]=10709761629,["annoyed"]=10709761722,
    ["aperture"]=10709761813,["apple"]=10709761889,["archive"]=10709762233,["archive-restore"]=10709762058,["armchair"]=10709762327,["arrow-big-down"]=10747796644,
    ["arrow-big-left"]=10709762574,["arrow-big-right"]=10709762727,["arrow-big-up"]=10709762879,["arrow-down"]=10709767827,["arrow-down-circle"]=10709763034,["arrow-down-left"]=10709767656,
    ["arrow-down-right"]=10709767750,["arrow-left"]=10709768114,["arrow-left-circle"]=10709767936,["arrow-left-right"]=10709768019,["arrow-right"]=10709768347,["arrow-right-circle"]=10709768226,
    ["arrow-up"]=10709768939,["arrow-up-circle"]=10709768432,["arrow-up-down"]=10709768538,["arrow-up-left"]=10709768661,["arrow-up-right"]=10709768787,["asterisk"]=10709769095,
    ["at-sign"]=10709769286,["award"]=10709769406,["axe"]=10709769508,["axis-3d"]=10709769598,["baby"]=10709769732,["backpack"]=10709769841,
    ["baggage-claim"]=10709769935,["banana"]=10709770005,["banknote"]=10709770178,["bar-chart"]=10709773755,["bar-chart-2"]=10709770317,["bar-chart-3"]=10709770431,
    ["bar-chart-4"]=10709770560,["bar-chart-horizontal"]=10709773669,["barcode"]=10747360675,["baseline"]=10709773863,["bath"]=10709773963,["battery"]=10709774640,
    ["battery-charging"]=10709774068,["battery-full"]=10709774206,["battery-low"]=10709774370,["battery-medium"]=10709774513,["beaker"]=10709774756,["bed"]=10709775036,
    ["bed-double"]=10709774864,["bed-single"]=10709774968,["beer"]=10709775167,["bell"]=10709775704,["bell-minus"]=10709775241,["bell-off"]=10709775320,
    ["bell-plus"]=10709775448,["bell-ring"]=10709775560,["bike"]=10709775894,["binary"]=10709776050,["bitcoin"]=10709776126,["bluetooth"]=10709776655,
    ["bluetooth-connected"]=10709776240,["bluetooth-off"]=10709776344,["bluetooth-searching"]=10709776501,["bold"]=10747813908,["bomb"]=10709781460,["bone"]=10709781605,
    ["book"]=10709781824,["book-open"]=10709781717,["bookmark"]=10709782154,["bookmark-minus"]=10709781919,["bookmark-plus"]=10709782044,["bot"]=10709782230,
    ["box"]=10709782497,["box-select"]=10709782342,["boxes"]=10709782582,["briefcase"]=10709782662,["brush"]=10709782758,["bug"]=10709782845,
    ["building"]=10709783051,["building-2"]=10709782939,["bus"]=10709783137,["cake"]=10709783217,["calculator"]=10709783311,["calendar"]=10709789505,
    ["calendar-check"]=10709783474,["calendar-check-2"]=10709783392,["calendar-clock"]=10709783577,["calendar-days"]=10709783673,["calendar-heart"]=10709783835,["calendar-minus"]=10709783959,
    ["calendar-off"]=10709788784,["calendar-plus"]=10709788937,["calendar-range"]=10709789053,["calendar-search"]=10709789200,["calendar-x"]=10709789407,["calendar-x-2"]=10709789329,
    ["camera"]=10709789686,["camera-off"]=10747822677,["car"]=10709789810,["carrot"]=10709789960,["cast"]=10709790097,["charge"]=10709790202,
    ["check"]=10709790644,["check-circle"]=10709790387,["check-circle-2"]=10709790298,["check-square"]=10709790537,["chef-hat"]=10709790757,["cherry"]=10709790875,
    ["chevron-down"]=10709790948,["chevron-first"]=10709791015,["chevron-last"]=10709791130,["chevron-left"]=10709791281,["chevron-right"]=10709791437,["chevron-up"]=10709791523,
    ["chevrons-down"]=10709796864,["chevrons-down-up"]=10709791632,["chevrons-left"]=10709797151,["chevrons-left-right"]=10709797006,["chevrons-right"]=10709797382,["chevrons-right-left"]=10709797274,
    ["chevrons-up"]=10709797622,["chevrons-up-down"]=10709797508,["chrome"]=10709797725,["circle"]=10709798174,["circle-dot"]=10709797837,["circle-ellipsis"]=10709797985,
    ["circle-slashed"]=10709798100,["citrus"]=10709798276,["clapperboard"]=10709798350,["clipboard"]=10709799288,["clipboard-check"]=10709798443,["clipboard-copy"]=10709798574,
    ["clipboard-edit"]=10709798682,["clipboard-list"]=10709798792,["clipboard-signature"]=10709798890,["clipboard-type"]=10709798999,["clipboard-x"]=10709799124,["clock"]=10709805144,
    ["clock-1"]=10709799535,["clock-10"]=10709799718,["clock-11"]=10709799818,["clock-12"]=10709799962,["clock-2"]=10709803876,["clock-3"]=10709803989,
    ["clock-4"]=10709804164,["clock-5"]=10709804291,["clock-6"]=10709804435,["clock-7"]=10709804599,["clock-8"]=10709804784,["clock-9"]=10709804996,
    ["cloud"]=10709806740,["cloud-cog"]=10709805262,["cloud-drizzle"]=10709805371,["cloud-fog"]=10709805477,["cloud-hail"]=10709805596,["cloud-lightning"]=10709805727,
    ["cloud-moon"]=10709805942,["cloud-moon-rain"]=10709805838,["cloud-off"]=10709806060,["cloud-rain"]=10709806277,["cloud-rain-wind"]=10709806166,["cloud-snow"]=10709806374,
    ["cloud-sun"]=10709806631,["cloud-sun-rain"]=10709806475,["cloudy"]=10709806859,["clover"]=10709806995,["code"]=10709810463,["code-2"]=10709807111,
    ["codepen"]=10709810534,["codesandbox"]=10709810676,["coffee"]=10709810814,["cog"]=10709810948,["coins"]=10709811110,["columns"]=10709811261,
    ["command"]=10709811365,["compass"]=10709811445,["component"]=10709811595,["concierge-bell"]=10709811706,["connection"]=10747361219,["contact"]=10709811834,
    ["contrast"]=10709811939,["cookie"]=10709812067,["copy"]=10709812159,["copyleft"]=10709812251,["copyright"]=10709812311,["corner-down-left"]=10709812396,
    ["corner-down-right"]=10709812485,["corner-left-down"]=10709812632,["corner-left-up"]=10709812784,["corner-right-down"]=10709812939,["corner-right-up"]=10709813094,["corner-up-left"]=10709813185,
    ["corner-up-right"]=10709813281,["cpu"]=10709813383,["croissant"]=10709818125,["crop"]=10709818245,["cross"]=10709818399,["crosshair"]=10709818534,
    ["crown"]=10709818626,["cup-soda"]=10709818763,["curly-braces"]=10709818847,["currency"]=10709818931,["database"]=10709818996,["delete"]=10709819059,
    ["diamond"]=10709819149,["dice-1"]=10709819266,["dice-2"]=10709819361,["dice-3"]=10709819508,["dice-4"]=10709819670,["dice-5"]=10709819801,
    ["dice-6"]=10709819896,["dices"]=10723343321,["diff"]=10723343416,["disc"]=10723343537,["divide"]=10723343805,["divide-circle"]=10723343636,
    ["divide-square"]=10723343737,["dollar-sign"]=10723343958,["download"]=10723344270,["download-cloud"]=10723344088,["droplet"]=10723344432,["droplets"]=10734883356,
    ["drumstick"]=10723344737,["edit"]=10734883598,["edit-2"]=10723344885,["edit-3"]=10723345088,["egg"]=10723345518,["egg-fried"]=10723345347,
    ["electricity"]=10723345749,["electricity-off"]=10723345643,["equal"]=10723345990,["equal-not"]=10723345866,["eraser"]=10723346158,["euro"]=10723346372,
    ["expand"]=10723346553,["external-link"]=10723346684,["eye"]=10723346959,["eye-off"]=10723346871,["factory"]=10723347051,["fan"]=10723354359,
    ["fast-forward"]=10723354521,["feather"]=10723354671,["figma"]=10723354801,["file"]=10723374641,["file-archive"]=10723354921,["file-audio"]=10723355148,
    ["file-audio-2"]=10723355026,["file-axis-3d"]=10723355272,["file-badge"]=10723355622,["file-badge-2"]=10723355451,["file-bar-chart"]=10723355887,["file-bar-chart-2"]=10723355746,
    ["file-box"]=10723355989,["file-check"]=10723356210,["file-check-2"]=10723356100,["file-clock"]=10723356329,["file-code"]=10723356507,["file-cog"]=10723356830,
    ["file-cog-2"]=10723356676,["file-diff"]=10723357039,["file-digit"]=10723357151,["file-down"]=10723357322,["file-edit"]=10723357495,["file-heart"]=10723357637,
    ["file-image"]=10723357790,["file-input"]=10723357933,["file-json"]=10723364435,["file-json-2"]=10723364361,["file-key"]=10723364605,["file-key-2"]=10723364515,
    ["file-line-chart"]=10723364725,["file-lock"]=10723364957,["file-lock-2"]=10723364861,["file-minus"]=10723365254,["file-minus-2"]=10723365086,["file-output"]=10723365457,
    ["file-pie-chart"]=10723365598,["file-plus"]=10723365877,["file-plus-2"]=10723365766,["file-question"]=10723365987,["file-scan"]=10723366167,["file-search"]=10723366550,
    ["file-search-2"]=10723366340,["file-signature"]=10723366741,["file-spreadsheet"]=10723366962,["file-symlink"]=10723367098,["file-terminal"]=10723367244,["file-text"]=10723367380,
    ["file-type"]=10723367606,["file-type-2"]=10723367509,["file-up"]=10723367734,["file-video"]=10723373884,["file-video-2"]=10723367834,["file-volume"]=10723374172,
    ["file-volume-2"]=10723374030,["file-warning"]=10723374276,["file-x"]=10723374544,["file-x-2"]=10723374378,["files"]=10723374759,["film"]=10723374981,
    ["filter"]=10723375128,["fingerprint"]=10723375250,["flag"]=10723375890,["flag-off"]=10723375443,["flag-triangle-left"]=10723375608,["flag-triangle-right"]=10723375727,
    ["flame"]=10723376114,["flashlight"]=10723376471,["flashlight-off"]=10723376365,["flask-conical"]=10734883986,["flask-round"]=10723376614,["flip-horizontal"]=10723376884,
    ["flip-horizontal-2"]=10723376745,["flip-vertical"]=10723377138,["flip-vertical-2"]=10723377026,["flower"]=10747830374,["flower-2"]=10723377305,["focus"]=10723377537,
    ["folder"]=10723387563,["folder-archive"]=10723384478,["folder-check"]=10723384605,["folder-clock"]=10723384731,["folder-closed"]=10723384893,["folder-cog"]=10723385213,
    ["folder-cog-2"]=10723385036,["folder-down"]=10723385338,["folder-edit"]=10723385445,["folder-heart"]=10723385545,["folder-input"]=10723385721,["folder-key"]=10723385848,
    ["folder-lock"]=10723386005,["folder-minus"]=10723386127,["folder-open"]=10723386277,["folder-output"]=10723386386,["folder-plus"]=10723386531,["folder-search"]=10723386787,
    ["folder-search-2"]=10723386674,["folder-symlink"]=10723386930,["folder-tree"]=10723387085,["folder-up"]=10723387265,["folder-x"]=10723387448,["folders"]=10723387721,
    ["form-input"]=10723387841,["forward"]=10723388016,["frame"]=10723394389,["framer"]=10723394565,["frown"]=10723394681,["fuel"]=10723394846,
    ["function-square"]=10723395041,["gamepad"]=10723395457,["gamepad-2"]=10723395215,["gauge"]=10723395708,["gavel"]=10723395896,["gem"]=10723396000,
    ["ghost"]=10723396107,["gift"]=10723396402,["gift-card"]=10723396225,["git-branch"]=10723396676,["git-branch-plus"]=10723396542,["git-commit"]=10723396812,
    ["git-compare"]=10723396954,["git-fork"]=10723397049,["git-merge"]=10723397165,["git-pull-request"]=10723397431,["git-pull-request-closed"]=10723397268,["git-pull-request-draft"]=10734884302,
    ["glass"]=10723397788,["glass-2"]=10723397529,["glass-water"]=10723397678,["glasses"]=10723397895,["globe"]=10723404337,["globe-2"]=10723398002,
    ["grab"]=10723404472,["graduation-cap"]=10723404691,["grape"]=10723404822,["grid"]=10723404936,["grip-horizontal"]=10723405089,["grip-vertical"]=10723405236,
    ["hammer"]=10723405360,["hand"]=10723405649,["hand-metal"]=10723405508,["hard-drive"]=10723405749,["hard-hat"]=10723405859,["hash"]=10723405975,
    ["haze"]=10723406078,["headphones"]=10723406165,["heart"]=10723406885,["heart-crack"]=10723406299,["heart-handshake"]=10723406480,["heart-off"]=10723406662,
    ["heart-pulse"]=10723406795,["help-circle"]=10723406988,["hexagon"]=10723407092,["highlighter"]=10723407192,["history"]=10723407335,["home"]=10723407389,
    ["hourglass"]=10723407498,["ice-cream"]=10723414308,["image"]=10723415040,["image-minus"]=10723414487,["image-off"]=10723414677,["image-plus"]=10723414827,
    ["import"]=10723415205,["inbox"]=10723415335,["indent"]=10723415494,["indian-rupee"]=10723415642,["infinity"]=10723415766,["info"]=10723415903,
    ["inspect"]=10723416057,["italic"]=10723416195,["japanese-yen"]=10723416363,["joystick"]=10723416527,["key"]=10723416652,["keyboard"]=10723416765,
    ["lamp"]=10723417513,["lamp-ceiling"]=10723416922,["lamp-desk"]=10723417016,["lamp-floor"]=10723417131,["lamp-wall-down"]=10723417240,["lamp-wall-up"]=10723417356,
    ["landmark"]=10723417608,["languages"]=10723417703,["laptop"]=10723423881,["laptop-2"]=10723417797,["lasso"]=10723424235,["lasso-select"]=10723424058,
    ["laugh"]=10723424372,["layers"]=10723424505,["layout"]=10723425376,["layout-dashboard"]=10723424646,["layout-grid"]=10723424838,["layout-list"]=10723424963,
    ["layout-template"]=10723425187,["leaf"]=10723425539,["library"]=10723425615,["life-buoy"]=10723425685,["lightbulb"]=10723425852,["lightbulb-off"]=10723425762,
    ["line-chart"]=10723426393,["link"]=10723426722,["link-2"]=10723426595,["link-2-off"]=10723426513,["list"]=10723433811,["list-checks"]=10734884548,
    ["list-end"]=10723426886,["list-minus"]=10723426986,["list-music"]=10723427081,["list-ordered"]=10723427199,["list-plus"]=10723427334,["list-start"]=10723427494,
    ["list-video"]=10723427619,["list-x"]=10723433655,["loader"]=10723434070,["loader-2"]=10723433935,["locate"]=10723434557,["locate-fixed"]=10723434236,
    ["locate-off"]=10723434379,["lock"]=10723434711,["log-in"]=10723434830,["log-out"]=10723434906,["luggage"]=10723434993,["magnet"]=10723435069,
    ["mail"]=10734885430,["mail-check"]=10723435182,["mail-minus"]=10723435261,["mail-open"]=10723435342,["mail-plus"]=10723435443,["mail-question"]=10723435515,
    ["mail-search"]=10734884739,["mail-warning"]=10734885015,["mail-x"]=10734885247,["mails"]=10734885614,["map"]=10734886202,["map-pin"]=10734886004,
    ["map-pin-off"]=10734885803,["maximize"]=10734886735,["maximize-2"]=10734886496,["medal"]=10734887072,["megaphone"]=10734887454,["megaphone-off"]=10734887311,
    ["meh"]=10734887603,["menu"]=10734887784,["message-circle"]=10734888000,["message-square"]=10734888228,["mic"]=10734888864,["mic-2"]=10734888430,
    ["mic-off"]=10734888646,["microscope"]=10734889106,["microwave"]=10734895076,["milestone"]=10734895310,["minimize"]=10734895698,["minimize-2"]=10734895530,
    ["minus"]=10734896206,["minus-circle"]=10734895856,["minus-square"]=10734896029,["monitor"]=10734896881,["monitor-off"]=10734896360,["monitor-speaker"]=10734896512,
    ["moon"]=10734897102,["more-horizontal"]=10734897250,["more-vertical"]=10734897387,["mountain"]=10734897956,["mountain-snow"]=10734897665,["mouse"]=10734898592,
    ["mouse-pointer"]=10734898476,["mouse-pointer-2"]=10734898194,["mouse-pointer-click"]=10734898355,["move"]=10734900011,["move-3d"]=10734898756,["move-diagonal"]=10734899164,
    ["move-diagonal-2"]=10734898934,["move-horizontal"]=10734899414,["move-vertical"]=10734899821,["music"]=10734905958,["music-2"]=10734900215,["music-3"]=10734905665,
    ["music-4"]=10734905823,["navigation"]=10734906744,["navigation-2"]=10734906332,["navigation-2-off"]=10734906144,["navigation-off"]=10734906580,["network"]=10734906975,
    ["newspaper"]=10734907168,["octagon"]=10734907361,["option"]=10734907649,["outdent"]=10734907933,["package"]=10734909540,["package-2"]=10734908151,
    ["package-check"]=10734908384,["package-minus"]=10734908626,["package-open"]=10734908793,["package-plus"]=10734909016,["package-search"]=10734909196,["package-x"]=10734909375,
    ["paint-bucket"]=10734909847,["paintbrush"]=10734910187,["paintbrush-2"]=10734910030,["palette"]=10734910430,["palmtree"]=10734910680,["paperclip"]=10734910927,
    ["party-popper"]=10734918735,["pause"]=10734919336,["pause-circle"]=10735024209,["pause-octagon"]=10734919143,["pen-tool"]=10734919503,["pencil"]=10734919691,
    ["percent"]=10734919919,["person-standing"]=10734920149,["phone"]=10734921524,["phone-call"]=10734920305,["phone-forwarded"]=10734920508,["phone-incoming"]=10734920694,
    ["phone-missed"]=10734920845,["phone-off"]=10734921077,["phone-outgoing"]=10734921288,["pie-chart"]=10734921727,["piggy-bank"]=10734921935,["pin"]=10734922324,
    ["pin-off"]=10734922180,["pipette"]=10734922497,["pizza"]=10734922774,["plane"]=10734922971,["play"]=10734923549,["play-circle"]=10734923214,
    ["plus"]=10734924532,["plus-circle"]=10734923868,["plus-square"]=10734924219,["podcast"]=10734929553,["pointer"]=10734929723,["pound-sterling"]=10734929981,
    ["power"]=10734930466,["power-off"]=10734930257,["printer"]=10734930632,["puzzle"]=10734930886,["quote"]=10734931234,["radio"]=10734931596,
    ["radio-receiver"]=10734931402,["rectangle-horizontal"]=10734931777,["rectangle-vertical"]=10734932081,["recycle"]=10734932295,["redo"]=10734932822,["redo-2"]=10734932586,
    ["refresh-ccw"]=10734933056,["refresh-cw"]=10734933222,["refrigerator"]=10734933465,["regex"]=10734933655,["repeat"]=10734933966,["repeat-1"]=10734933826,
    ["reply"]=10734934252,["reply-all"]=10734934132,["rewind"]=10734934347,["rocket"]=10734934585,["rocking-chair"]=10734939942,["rotate-3d"]=10734940107,
    ["rotate-ccw"]=10734940376,["rotate-cw"]=10734940654,["rss"]=10734940825,["ruler"]=10734941018,["russian-ruble"]=10734941199,["sailboat"]=10734941354,
    ["save"]=10734941499,["scale"]=10734941912,["scale-3d"]=10734941739,["scaling"]=10734942072,["scan"]=10734942565,["scan-face"]=10734942198,
    ["scan-line"]=10734942351,["scissors"]=10734942778,["screen-share"]=10734943193,["screen-share-off"]=10734942967,["scroll"]=10734943448,["search"]=10734943674,
    ["send"]=10734943902,["separator-horizontal"]=10734944115,["separator-vertical"]=10734944326,["server"]=10734949856,["server-cog"]=10734944444,["server-crash"]=10734944554,
    ["server-off"]=10734944668,["settings"]=10734950309,["settings-2"]=10734950020,["share"]=10734950813,["share-2"]=10734950553,["sheet"]=10734951038,
    ["shield"]=10734951847,["shield-alert"]=10734951173,["shield-check"]=10734951367,["shield-close"]=10734951535,["shield-off"]=10734951684,["shirt"]=10734952036,
    ["shopping-bag"]=10734952273,["shopping-cart"]=10734952479,["shovel"]=10734952773,["shower-head"]=10734952942,["shrink"]=10734953073,["shrub"]=10734953241,
    ["shuffle"]=10734953451,["sidebar"]=10734954301,["sidebar-close"]=10734953715,["sidebar-open"]=10734954000,["sigma"]=10734954538,["signal"]=10734961133,
    ["signal-high"]=10734954807,["signal-low"]=10734955080,["signal-medium"]=10734955336,["signal-zero"]=10734960878,["siren"]=10734961284,["skip-back"]=10734961526,
    ["skip-forward"]=10734961809,["skull"]=10734962068,["slack"]=10734962339,["slash"]=10734962600,["slice"]=10734963024,["sliders"]=10734963400,
    ["sliders-horizontal"]=10734963191,["smartphone"]=10734963940,["smartphone-charging"]=10734963671,["smile"]=10734964441,["smile-plus"]=10734964188,["snowflake"]=10734964600,
    ["sofa"]=10734964852,["sort-asc"]=10734965115,["sort-desc"]=10734965287,["speaker"]=10734965419,["sprout"]=10734965572,["square"]=10734965702,
    ["star"]=10734966248,["star-half"]=10734965897,["star-off"]=10734966097,["stethoscope"]=10734966384,["sticker"]=10734972234,["sticky-note"]=10734972463,
    ["stop-circle"]=10734972621,["stretch-horizontal"]=10734972862,["stretch-vertical"]=10734973130,["strikethrough"]=10734973290,["subscript"]=10734973457,["sun"]=10734974297,
    ["sun-dim"]=10734973645,["sun-medium"]=10734973778,["sun-moon"]=10734973999,["sun-snow"]=10734974130,["sunrise"]=10734974522,["sunset"]=10734974689,
    ["superscript"]=10734974850,["swiss-franc"]=10734975024,["switch-camera"]=10734975214,["sword"]=10734975486,["swords"]=10734975692,["syringe"]=10734975932,
    ["table"]=10734976230,["table-2"]=10734976097,["tablet"]=10734976394,["tag"]=10734976528,["tags"]=10734976739,["target"]=10734977012,
    ["tent"]=10734981750,["terminal"]=10734982144,["terminal-square"]=10734981995,["text-cursor"]=10734982395,["text-cursor-input"]=10734982297,["thermometer"]=10734983134,
    ["thermometer-snowflake"]=10734982571,["thermometer-sun"]=10734982771,["thumbs-down"]=10734983359,["thumbs-up"]=10734983629,["ticket"]=10734983868,["timer"]=10734984606,
    ["timer-off"]=10734984138,["timer-reset"]=10734984355,["toggle-left"]=10734984834,["toggle-right"]=10734985040,["tornado"]=10734985247,["toy-brick"]=10747361919,
    ["train"]=10747362105,["trash"]=10747362393,["trash-2"]=10747362241,["tree-deciduous"]=10747362534,["tree-pine"]=10747362748,["trees"]=10747363016,
    ["trending-down"]=10747363205,["trending-up"]=10747363465,["triangle"]=10747363621,["trophy"]=10747363809,["truck"]=10747364031,["tv"]=10747364593,
    ["tv-2"]=10747364302,["type"]=10747364761,["umbrella"]=10747364971,["underline"]=10747365191,["undo"]=10747365484,["undo-2"]=10747365359,
    ["unlink"]=10747365771,["unlink-2"]=10747397871,["unlock"]=10747366027,["upload"]=10747366434,["upload-cloud"]=10747366266,["usb"]=10747366606,
    ["user"]=10747373176,["user-check"]=10747371901,["user-cog"]=10747372167,["user-minus"]=10747372346,["user-plus"]=10747372702,["user-x"]=10747372992,
    ["users"]=10747373426,["utensils"]=10747373821,["utensils-crossed"]=10747373629,["venetian-mask"]=10747374003,["verified"]=10747374131,["vibrate"]=10747374489,
    ["vibrate-off"]=10747374269,["video"]=10747374938,["video-off"]=10747374721,["view"]=10747375132,["voicemail"]=10747375281,["volume"]=10747376008,
    ["volume-1"]=10747375450,["volume-2"]=10747375679,["volume-x"]=10747375880,["wallet"]=10747376205,["wand"]=10747376565,["wand-2"]=10747376349,
    ["watch"]=10747376722,["waves"]=10747376931,["webcam"]=10747381992,["wifi"]=10747382504,["wifi-off"]=10747382268,["wind"]=10747382750,
    ["wrap-text"]=10747383065,["wrench"]=10747383470,["x"]=10747384394,["x-circle"]=10747383819,["x-octagon"]=10747384037,["x-square"]=10747384217,
    ["zoom-in"]=10747384552,["zoom-out"]=10747384679,
}
SlimeUI.Icons = IconIds

-- Newer Lucide names -> names in this icon set
local IconAliases = {
    ["circle-check"] = "check-circle",
    ["circle-x"] = "x-circle",
    ["triangle-alert"] = "alert-triangle",
    ["key-round"] = "key",
    ["house"] = "home",
    ["gear"] = "settings",
    ["close"] = "x",
    ["discord"] = "message-circle",
    ["discord-lg"] = "message-circle",
}

local function GetIcon(name)
    if name == nil or name == "" then
        return nil
    end
    if type(name) == "number" then
        return "rbxassetid://" .. name
    end
    name = tostring(name)
    if string.find(name, "rbxasset", 1, true) then
        return name
    end
    local key = (string.gsub(string.lower(name), "^lucide%-", ""))
    local make = SlimeUI.ImageIcons and SlimeUI.ImageIcons[key]
    local img = make and make()
    if img then
        return img
    end
    local id = IconIds[key] or IconIds[IconAliases[key] or ""]
    return id and ("rbxassetid://" .. id) or nil
end

function SlimeUI:GetIcon(name)
    return GetIcon(name)
end

-- >>> Util.lua
---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
-- Letter spacing like CSS letter-spacing (em): a small RichText space after each letter.
-- Set with New({ Tracking = 0.12, ... }); later text changes go through Track(label, text).
local function Track(obj, text)
    text = tostring(text or "")
    local em = obj:GetAttribute("Tracking")
    obj:SetAttribute("PlainText", text)
    if type(em) ~= "number" or em <= 0 or text == "" then
        obj.Text = text
        return
    end
    local adv = Fonts.Space[obj.FontFace.Family] or 250
    local gap = '<font size="' .. math.max(1, math.floor(em * 1000 / adv * obj.TextSize + 0.5)) .. '"> </font>'
    local out = {}
    for _, c in utf8.codes(text) do
        local ch = utf8.char(c)
        table.insert(out, (ch == "&" and "&amp;") or (ch == "<" and "&lt;") or (ch == ">" and "&gt;") or ch)
    end
    obj.RichText = true
    obj.Text = table.concat(out, gap)
end

-- TextSize is given in CSS pixels (as in the mockups): web fonts are scaled to match (Fonts.Px)
local function New(class, props, children)
    local obj = Instance.new(class)
    local parent
    props = props or {}
    local face = props.FontFace
    local scale = face and props.TextSize and Fonts.Scale[face.Family]
    for k, v in pairs(props) do
        if k == "Parent" then
            parent = v
        elseif k == "Tracking" then
            obj:SetAttribute("Tracking", v)
        elseif scale and k == "TextSize" then
            obj.TextSize = math.min(100, math.floor(v * scale + 0.5))
        else
            obj[k] = v
        end
    end
    if props.Tracking then
        Track(obj, props.Text or "")
        obj:GetPropertyChangedSignal("TextSize"):Connect(function()
            Track(obj, obj:GetAttribute("PlainText"))
        end)
    end
    for _, child in ipairs(children or {}) do
        child.Parent = obj
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

-- Corner(12) = 12 px, Corner("full") = pill / circle, Corner(0.5, true) = 50 % of the short side
local function Corner(r, scale)
    if r == "full" then
        return New("UICorner", { CornerRadius = UDim.new(1, 0) })
    end
    if scale then
        return New("UICorner", { CornerRadius = UDim.new(r, 0) })
    end
    return New("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function Stroke(color, transparency, thickness, parent)
    return New("UIStroke", {
        Color = color or WHITE,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function Pad(t, r, b, l)
    return New("UIPadding", {
        PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0),
        PaddingBottom = UDim.new(0, b or 0),
        PaddingLeft = UDim.new(0, l or 0),
    })
end

local function List(padding, direction, halign, valign)
    return New("UIListLayout", {
        Padding = UDim.new(0, padding or 0),
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
        VerticalAlignment = valign or Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
end

local function Tween(obj, time, props, style, direction)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- Back and forth forever (bobbing, pulsing)
local function Loop(obj, time, props, style)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), props)
    t:Play()
    return t
end

-- One way forever (scrolling waves, moving grids)
local function Scroll(obj, time, props)
    local t = TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false), props)
    t:Play()
    return t
end

local function Text(props, children)
    props.BackgroundTransparency = 1
    props.FontFace = props.FontFace or F(W_REG)
    props.TextSize = props.TextSize or 14
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return New("TextLabel", props, children)
end

local function Icon(name, props)
    props.BackgroundTransparency = 1
    props.Image = GetIcon(name) or ""
    props.ScaleType = Enum.ScaleType.Fit
    return New("ImageLabel", props)
end

local function Trim(s)
    s = tostring(s or "")
    s = (string.gsub(s, "^%s+", ""))
    return (string.gsub(s, "%s+$", ""))
end

local function ViewportSize()
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local function IsTouch()
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function IsClick(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- Width of a text in pixels at a CSS size: kind = "title", "mono", "bold", "semi", else body.
-- Web fonts use their advance tables (Fonts.Adv), Roblox fonts ask TextService. em = letter spacing.
local function TextWidth(text, size, kind, em)
    text = tostring(text)
    if em and em > 0 and #text > 1 then
        return TextWidth(text, size, kind) + math.ceil(em * size * (utf8.len(text) or #text))
    end
    local adv = Fonts.Adv[kind or "body"] or (kind ~= "title" and kind ~= "mono" and Fonts.Adv.body)
    if adv then
        local sum = 0
        for i = 1, #text do
            local b = string.byte(text, i)
            if b < 128 then
                sum += adv[b - 31] or adv[1]
            elseif b >= 192 then
                sum += adv.Wide
            end
        end
        -- TextSize is whole pixels, so the drawn size is the rounded CSS size
        local k = adv.Scale or 1
        local drawn = math.min(100, math.floor(size * k + 0.5)) / k
        return math.ceil(sum / 1000 * drawn * (kind == "title" and 1.01 or 1.04) + 1)
    end
    if kind == "title" then
        local ok, v = pcall(function()
            return TextService:GetTextSize(text, size, Enum.Font.Sarpanch, Vector2.new(4000, 400)).X
        end)
        return math.ceil((ok and v or #text * size * 0.6) * 1.08)
    end
    local font = (kind == "mono" and Enum.Font.RobotoMono)
        or (kind == "bold" and Enum.Font.BuilderSansBold)
        or (kind == "semi" and Enum.Font.BuilderSansBold)
        or Enum.Font.BuilderSansMedium
    local ok, v = pcall(function()
        return TextService:GetTextSize(text, size, font, Vector2.new(4000, 400)).X
    end)
    return math.ceil(ok and v or #text * size * 0.55)
end

-- 352 -> "352", 12500 -> "12,500"; "short": 2540000 -> "2.54M", 75000 -> "75K"
local function FormatNumber(v, mode)
    v = tonumber(v) or 0
    local a = math.abs(v)
    if mode == "short" or (mode == nil and a >= 100000) then
        if a >= 1e9 then
            return string.format("%.2fB", v / 1e9)
        elseif a >= 1e7 then
            return string.format("%.1fM", v / 1e6)
        elseif a >= 1e6 then
            return string.format("%.2fM", v / 1e6)
        elseif a >= 1e4 then
            return string.format("%.0fK", v / 1e3)
        elseif a >= 1e3 then
            return string.format("%.1fK", v / 1e3)
        end
        return tostring(math.floor(v + 0.5))
    end
    local s = tostring(math.floor(v + 0.5))
    local k
    repeat
        s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
    until k == 0
    return s
end

local function GuiParent()
    local ok, hui = pcall(function()
        return gethui and gethui()
    end)
    if ok and typeof(hui) == "Instance" and not hui:IsA("ScreenGui") then
        return hui
    end
    local ok2, core = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok2 and core then
        local can = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = core
            probe:Destroy()
        end)
        if can then
            return core
        end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function NewScreenGui(name, order)
    local gui = New("ScreenGui", {
        Name = name,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = order,
    })
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(gui)
        end
    end)
    gui.Parent = GuiParent()
    return gui
end

local function EnsureFolder(path)
    if typeof(makefolder) ~= "function" or typeof(isfolder) ~= "function" then
        return
    end
    local acc = ""
    for part in string.gmatch(path, "[^/]+") do
        acc = acc == "" and part or (acc .. "/" .. part)
        pcall(function()
            if not isfolder(acc) then
                makefolder(acc)
            end
        end)
    end
end

local function ReadJSON(path)
    local ok, data = pcall(function()
        if typeof(isfile) ~= "function" or not isfile(path) then
            return nil
        end
        return HttpService:JSONDecode(readfile(path))
    end)
    return ok and type(data) == "table" and data or nil
end

local function WriteJSON(path, data)
    return (pcall(function()
        local folder = string.match(path, "^(.*)/[^/]+$")
        if folder then
            EnsureFolder(folder)
        end
        writefile(path, HttpService:JSONEncode(data))
    end))
end

-- Object returned when the key screen is closed: any field is a function that returns it again,
-- so `Window:Tab(...)` and friends never error in scripts that forget to check.
local Null
Null = setmetatable({}, {
    __index = function()
        return function()
            return Null
        end
    end,
})

-- >>> Theme.lua
---------------------------------------------------------------------
-- Style, palettes and the theme engine
-- One look (game HUD): dark navy panels with cut corners, Chakra Petch titles, mono numbers, accent gradients.
-- A palette only changes the accent (A -> B gradient, Ink on top of it, AText for accent text).
---------------------------------------------------------------------
local Styles = {
    HUD = {
        Name = "HUD",
        Size = Vector2.new(960, 600),
        SideW = 196,
        HeadH = 64,
        TabH = 44,
        TabGap = 6,
        R = { Window = 6, Card = 3, Tile = 3, Tab = 2, Search = 2, Button = 2, Field = 2, Menu = 3, Chip = 2 },
        Title = Font.new(Fonts.Title, W_BOLD),
        TitleItalic = Font.new(Fonts.Title, W_BOLD, Enum.FontStyle.Italic),
        Mono = Font.new(Fonts.Mono, W_MED),
        MonoBold = Font.new(Fonts.Mono, W_BOLD),
        C = {
            Window = RGB(10, 14, 24),
            Head = RGB(15, 22, 40),
            HeadB = RGB(13, 19, 34),
            Sidebar = RGB(11, 16, 28),
            SideLine = RGB(28, 39, 64),
            Plate = RGB(18, 26, 43),
            PlateHover = RGB(23, 32, 56),
            Card = RGB(17, 26, 44),
            CardLine = RGB(30, 42, 66),
            RowLine = RGB(30, 42, 66),
            Field = RGB(12, 19, 34),
            FieldLine = RGB(34, 48, 77),
            Inset = RGB(12, 19, 34),
            Control = RGB(24, 34, 58),
            Button = RGB(20, 28, 48),
            Hover = RGB(27, 38, 64),
            Track = RGB(38, 50, 77),
            Off = RGB(38, 50, 77),
            OffLine = RGB(38, 50, 77),
            KnobOff = RGB(139, 152, 181),
            Knob = RGB(255, 255, 255),
            Text = RGB(238, 243, 255),
            Heading = RGB(223, 230, 245),
            Label = RGB(182, 194, 220),
            Body = RGB(195, 203, 220),
            Sub = RGB(139, 152, 181),
            Faint = RGB(86, 98, 127),
            Ghost = RGB(29, 40, 67),
            Border = RGB(34, 48, 77),
            Edge = RGB(42, 58, 92),
            Chip = RGB(26, 37, 64),
            Menu = RGB(17, 26, 44),
            MenuLine = RGB(34, 48, 77),
            MenuSel = RGB(27, 38, 64),
            Island = RGB(13, 19, 34),
            IdleBg = RGB(24, 34, 58),
            Yellow = RGB(255, 210, 63),
            YellowInk = RGB(26, 19, 0),
            Danger = RGB(42, 21, 32),
            DangerText = RGB(255, 154, 166),
            Discord = RGB(124, 140, 255),
        },
    },
}
SlimeUI.Styles = Styles

SlimeUI.Palettes = {
    Order = { "Slime", "Sakura", "Blaze" },
    Slime = { A = RGB(61, 220, 151), B = RGB(34, 211, 238), Ink = RGB(3, 20, 14), Text = RGB(116, 240, 189) },
    Sakura = { A = RGB(255, 111, 177), B = RGB(176, 123, 255), Ink = RGB(42, 6, 24), Text = RGB(255, 163, 207) },
    Blaze = { A = RGB(255, 138, 61), B = RGB(255, 207, 90), Ink = RGB(42, 20, 0), Text = RGB(255, 178, 127) },
}
-- names from older versions still work
local PaletteAlias = { Matrix = "Slime", Ocean = "Slime", Ice = "Slime", Berry = "Sakura", Neon = "Sakura", Honey = "Blaze", Ember = "Blaze" }

-- Theme.T holds the current colours: the style's tokens plus A, B, Ink, AText from the palette
local Theme = { Style = Styles.HUD, Palette = "Slime", T = {}, Binds = setmetatable({}, { __mode = "k" }), Hooks = {} }

function Theme.PaletteName(name)
    name = PaletteAlias[name or ""] or name
    local set = SlimeUI.Palettes
    return (type(name) == "string" and name ~= "Order" and set[name]) and name or nil
end

function Theme.Build(paletteName)
    local set = SlimeUI.Palettes
    local name = Theme.PaletteName(paletteName) or set.Order[1]
    local p = set[name]
    local T = table.clone(Styles.HUD.C)
    T.A, T.B, T.Ink, T.AText = p.A, p.B, p.Ink, p.Text
    Theme.Style = Styles.HUD
    Theme.Palette = name
    Theme.T = T
    return T
end

-- Bind(inst, { BackgroundColor3 = "Card", TextColor3 = function(T) return T.A end })
local function Bind(inst, map)
    Theme.Binds[inst] = map
    local T = Theme.T
    for prop, key in pairs(map) do
        local v
        if type(key) == "function" then
            v = key(T)
        else
            v = T[key]
        end
        if v ~= nil then
            inst[prop] = v
        end
    end
    return inst
end

-- Hook(fn): fn(T, animated) runs now and after every palette change
local function Hook(fn)
    table.insert(Theme.Hooks, fn)
    fn(Theme.T, false)
end

local function Repaint(animated)
    local T = Theme.T
    for inst, map in pairs(Theme.Binds) do
        if inst.Parent then
            local props = {}
            for prop, key in pairs(map) do
                local v
                if type(key) == "function" then
                    v = key(T)
                else
                    v = T[key]
                end
                props[prop] = v
            end
            if animated then
                Tween(inst, 0.35, props)
            else
                for p, v in pairs(props) do
                    inst[p] = v
                end
            end
        end
    end
    for _, fn in ipairs(Theme.Hooks) do
        pcall(fn, T, animated)
    end
end

-- A UIGradient in the accent colours that follows the palette
local function AccentGradient(parent, rotation)
    local g = New("UIGradient", { Rotation = rotation or 0, Parent = parent })
    Hook(function(T)
        g.Color = ColorSequence.new(T.A, T.B)
    end)
    return g
end

-- >>> Fonts.lua
---------------------------------------------------------------------
-- Web fonts: Chakra Petch (titles), Barlow (body), JetBrains Mono (numbers).
-- Downloaded once to SlimeUI/fonts, registered as font families every session.
-- Roblox sizes text by line height, CSS by em: Fonts.Scale turns a CSS size into a TextSize.
-- Any family that fails to load keeps the Roblox font (Sarpanch / BuilderSans / RobotoMono).
---------------------------------------------------------------------
Fonts.Dir = "SlimeUI/fonts"
Fonts.Files = {
    { Family = "ChakraPetch", Face = "Bold", Weight = 700, Style = "normal", Url = "https://raw.githubusercontent.com/google/fonts/main/ofl/chakrapetch/ChakraPetch-Bold.ttf" },
    { Family = "ChakraPetch", Face = "BoldItalic", Weight = 700, Style = "italic", Url = "https://raw.githubusercontent.com/google/fonts/main/ofl/chakrapetch/ChakraPetch-BoldItalic.ttf" },
    { Family = "Barlow", Face = "Medium", Weight = 500, Style = "normal", Url = "https://raw.githubusercontent.com/google/fonts/main/ofl/barlow/Barlow-Medium.ttf" },
    { Family = "Barlow", Face = "SemiBold", Weight = 600, Style = "normal", Url = "https://raw.githubusercontent.com/google/fonts/main/ofl/barlow/Barlow-SemiBold.ttf" },
    { Family = "Barlow", Face = "Bold", Weight = 700, Style = "normal", Url = "https://raw.githubusercontent.com/google/fonts/main/ofl/barlow/Barlow-Bold.ttf" },
    { Family = "JetBrainsMono", Face = "Medium", Weight = 500, Style = "normal", Url = "https://raw.githubusercontent.com/JetBrains/JetBrainsMono/master/fonts/ttf/JetBrainsMono-Medium.ttf" },
    { Family = "JetBrainsMono", Face = "Bold", Weight = 700, Style = "normal", Url = "https://raw.githubusercontent.com/JetBrains/JetBrainsMono/master/fonts/ttf/JetBrainsMono-Bold.ttf" },
}
-- Kind: which Fonts field the family replaces. Scale: (ascender - descender) / units per em.
-- Adv: advance widths of ASCII 32..126 in units per 1000 em (TextWidth)
Fonts.Families = {
    ChakraPetch = {
        Kind = "Title",
        Scale = 1.3,
        Adv = {
            title = "272,274,460,717,637,875,662,256,348,348,349,564,238,432,238,522,652,382,574,603,579,606,622,522,638,627,232,232,614,564,614,562,835,646,670,655,688,606,576,676,698,276,580,651,561,801,697,700,646,700,675,637,584,700,650,879,652,634,592,344,537,344,657,482,240,575,600,558,602,583,400,602,594,272,287,567,262,861,592,592,602,595,409,536,414,591,510,729,528,593,498,377,264,377,586",
        },
    },
    Barlow = {
        Kind = "Body",
        Scale = 1.2,
        Adv = {
            body = "200,328,297,669,563,839,675,145,291,291,398,495,264,400,275,426,566,352,544,524,570,523,523,481,527,525,348,312,495,495,495,482,823,630,624,607,618,598,565,613,645,260,579,616,570,715,673,622,593,582,613,588,574,641,601,878,604,585,551,393,426,393,458,498,209,517,553,526,553,536,367,543,542,255,248,512,235,826,542,555,558,558,371,487,369,538,491,743,499,476,451,329,179,329,513",
            semi = "200,335,325,677,567,833,688,155,316,316,398,491,265,404,273,447,568,353,551,531,585,530,529,488,533,527,355,314,491,491,491,500,821,648,622,608,618,592,563,613,637,262,581,620,571,715,669,621,595,587,613,591,579,636,610,878,616,599,554,403,447,403,465,509,219,522,559,531,559,541,376,549,544,255,251,522,239,829,544,556,563,563,376,493,374,541,504,761,516,489,455,350,190,350,522",
            bold = "200,344,359,687,572,825,705,168,347,347,399,486,265,409,270,473,570,354,560,540,605,539,537,496,541,531,364,316,486,486,486,521,819,671,620,608,618,584,560,612,628,263,583,626,572,715,665,621,597,593,614,595,585,629,622,877,631,617,557,416,473,416,473,523,233,528,566,537,566,546,387,556,547,255,254,533,244,835,547,557,568,568,383,502,380,545,520,783,538,504,460,376,203,376,534",
        },
    },
    JetBrainsMono = { Kind = "Mono", Scale = 1.32, Adv = { mono = 600 } },
}

-- CSS size -> TextSize for a font (for labels whose size changes after they are made)
function Fonts.Px(size, face)
    local k = face and Fonts.Scale[face.Family]
    return k and math.min(100, math.floor(size * k + 0.5)) or size
end

local function FontTable(spec)
    local t = {}
    if type(spec) == "number" then
        for i = 1, 95 do
            t[i] = spec
        end
        t.Wide = spec
        return t
    end
    for v in string.gmatch(spec, "%d+") do
        table.insert(t, tonumber(v))
    end
    t.Wide = 1000
    return t
end

-- Download (first run) and register the families; returns { Family = contentId }
function Fonts.Fetch()
    if typeof(writefile) ~= "function" or typeof(isfile) ~= "function" or typeof(getcustomasset) ~= "function" then
        return {}
    end
    EnsureFolder(Fonts.Dir)
    local pending = 0
    for _, f in ipairs(Fonts.Files) do
        local path = Fonts.Dir .. "/" .. f.Family .. "-" .. f.Face .. ".ttf"
        f.Path = path
        local have = false
        pcall(function()
            have = isfile(path)
        end)
        if not have then
            pending += 1
            task.spawn(function()
                pcall(function()
                    local data = game:HttpGet(f.Url)
                    if type(data) == "string" and #data > 10000 and string.sub(data, 1, 4) == "\0\1\0\0" then
                        writefile(path, data)
                    end
                end)
                pending -= 1
            end)
        end
    end
    local t0 = os.clock()
    while pending > 0 and os.clock() - t0 < 15 do
        task.wait(0.05)
    end
    local ids = {}
    for family in pairs(Fonts.Families) do
        local faces = {}
        for _, f in ipairs(Fonts.Files) do
            if f.Family == family then
                local ok, asset = pcall(function()
                    return isfile(f.Path) and getcustomasset(f.Path) or nil
                end)
                if ok and asset then
                    table.insert(faces, { name = f.Face, weight = f.Weight, style = f.Style, assetId = asset })
                end
            end
        end
        if #faces > 0 then
            pcall(function()
                local json = Fonts.Dir .. "/" .. family .. ".json"
                writefile(json, HttpService:JSONEncode({ name = family, faces = faces }))
                ids[family] = getcustomasset(json)
            end)
        end
    end
    return ids
end

-- Load once per session (shared by every copy of the library); opts.WebFonts = false keeps Roblox fonts
function Fonts.Load(opts)
    if (opts and opts.WebFonts == false) or SlimeUI.WebFonts == false or Fonts.Loaded then
        return
    end
    local shared = rawget(env, "__SlimeUIFonts")
    if type(shared) ~= "table" then
        shared = { Busy = true }
        env.__SlimeUIFonts = shared
        local ok, ids = pcall(Fonts.Fetch)
        shared.Ids = ok and ids or {}
        shared.Busy = false
    else
        local t0 = os.clock()
        while shared.Busy and os.clock() - t0 < 20 do
            task.wait(0.05)
        end
    end
    Fonts.Loaded = true
    for family, info in pairs(Fonts.Families) do
        local id = shared.Ids and shared.Ids[family]
        if type(id) == "string" then
            Fonts[info.Kind] = id
            Fonts.Scale[id] = info.Scale
            for kind, spec in pairs(info.Adv) do
                local t = FontTable(spec)
                t.Scale = info.Scale
                Fonts.Adv[kind] = t
                Fonts.Space[id] = Fonts.Space[id] or t[1]
            end
        end
    end
    local H = Styles.HUD
    H.Title = Font.new(Fonts.Title, W_BOLD)
    H.TitleItalic = Font.new(Fonts.Title, W_BOLD, Enum.FontStyle.Italic)
    H.Mono = Font.new(Fonts.Mono, W_MED)
    H.MonoBold = Font.new(Fonts.Mono, W_BOLD)
end

-- >>> Shapes.lua
---------------------------------------------------------------------
-- Shapes: the HUD's cut corners, slanted plates, parallelograms and hexagons.
-- Each shape is a small white PNG made here (drawn at 2x, cached in SlimeUI/assets)
-- and 9-sliced under the frame. UI.Shape keeps the frame's own colour, transparency,
-- gradient and stroke working, so theme binds, hovers and tweens need no changes.
---------------------------------------------------------------------
local Shapes = { Dir = "SlimeUI/assets", K = 2, Version = 2 }

-- Pixels per CSS px of a shape's image. Slanted shapes (para, plate, hex) are sliced only
-- left to right, and Roblox draws such a slice at the image's own height whatever the
-- SliceScale: at 2x it showed only the top half of the shape. They are drawn 1:1 instead.
function Shapes.Kof(kind)
    return kind == "cut" and Shapes.K or 1
end

function Shapes.Ok()
    if Shapes._ok == nil then
        Shapes._ok = typeof(writefile) == "function" and typeof(isfile) == "function" and typeof(getcustomasset) == "function"
        if Shapes._ok then
            EnsureFolder(Shapes.Dir)
        end
    end
    return Shapes._ok and SlimeUI.ShapesEnabled ~= false
end

-- PNG writer: RGBA, no compression (stored deflate blocks)
function Shapes.Crc(s)
    local tbl = Shapes.CrcTable
    if not tbl then
        tbl = {}
        for i = 0, 255 do
            local c = i
            for _ = 1, 8 do
                if bit32.band(c, 1) == 1 then
                    c = bit32.bxor(0xEDB88320, bit32.rshift(c, 1))
                else
                    c = bit32.rshift(c, 1)
                end
            end
            tbl[i] = c
        end
        Shapes.CrcTable = tbl
    end
    local crc = 0xFFFFFFFF
    for i = 1, #s do
        crc = bit32.bxor(tbl[bit32.band(bit32.bxor(crc, string.byte(s, i)), 0xFF)], bit32.rshift(crc, 8))
    end
    return bit32.bxor(crc, 0xFFFFFFFF)
end

function Shapes.Png(w, h, rows)
    local lines = table.create(h)
    for y = 1, h do
        lines[y] = "\0" .. rows[y]
    end
    local raw = table.concat(lines)
    local n = #raw
    local parts = { "\120\1" }
    local pos = 1
    while pos <= n do
        local len = math.min(65535, n - pos + 1)
        local final = (pos + len > n) and 1 or 0
        table.insert(parts, string.pack("<BI2I2", final, len, 65535 - len))
        table.insert(parts, string.sub(raw, pos, pos + len - 1))
        pos += len
    end
    local a, b = 1, 0
    for i = 1, n do
        a = (a + string.byte(raw, i)) % 65521
        b = (b + a) % 65521
    end
    table.insert(parts, string.pack(">I4", b * 65536 + a))
    local function chunk(kind, data)
        return string.pack(">I4", #data) .. kind .. data .. string.pack(">I4", Shapes.Crc(kind .. data))
    end
    return "\137PNG\r\n\26\n"
        .. chunk("IHDR", string.pack(">I4I4BBBBB", w, h, 8, 6, 0, 0, 0))
        .. chunk("IDAT", table.concat(parts))
        .. chunk("IEND", "")
end

-- a*x + b*y + c >= 0 inside; normalised so the value is the distance in pixels
local function Plane(a, b, c)
    local l = math.sqrt(a * a + b * b)
    return { a / l, b / l, c / l }
end

-- Half-planes of a shape in a w x h box (image pixels), moved by (ox, oy)
function Shapes.Planes(kind, w, h, p, ox, oy)
    ox, oy = ox or 0, oy or 0
    local list = { Plane(1, 0, 0), Plane(-1, 0, w), Plane(0, 1, 0), Plane(0, -1, h) }
    if kind == "cut" then
        local c = p.C
        if p.TL then
            table.insert(list, Plane(1, 1, -c))
        end
        if p.TR then
            table.insert(list, Plane(-1, 1, w - c))
        end
        if p.BR then
            table.insert(list, Plane(-1, -1, w + h - c))
        end
        if p.BL then
            table.insert(list, Plane(1, -1, h - c))
        end
    elseif kind == "para" or kind == "plate" then
        local s = p.S
        if kind == "para" then
            table.insert(list, Plane(h, s, -s * h))
        end
        table.insert(list, Plane(-h, -s, h * w))
    elseif kind == "hex" then
        local q, m = p.P, h / 2
        table.insert(list, Plane(m, q, -q * m))
        table.insert(list, Plane(m, -q, q * m))
        table.insert(list, Plane(-m, q, m * w - q * m))
        table.insert(list, Plane(-m, -q, m * w + q * m))
    end
    for _, pl in ipairs(list) do
        pl[3] -= pl[1] * ox + pl[2] * oy
    end
    return list
end

-- mode "fill", "line" (border `arg` pixels wide) or "glow" (fades out over `arg` pixels)
function Shapes.Render(w, h, planes, mode, arg)
    local rows = table.create(h)
    local px = table.create(w)
    local np = #planes
    for y = 0, h - 1 do
        local cy = y + 0.5
        for x = 0, w - 1 do
            local cx = x + 0.5
            local d = math.huge
            for i = 1, np do
                local pl = planes[i]
                local v = pl[1] * cx + pl[2] * cy + pl[3]
                if v < d then
                    d = v
                end
            end
            local a
            if mode == "line" then
                a = math.clamp(d + 0.5, 0, 1) - math.clamp(d - arg + 0.5, 0, 1)
            elseif mode == "glow" then
                if d >= 0 then
                    a = 1
                else
                    local t = math.max(0, 1 + d / arg)
                    a = t * t * t
                end
            else
                a = math.clamp(d + 0.5, 0, 1)
            end
            px[x + 1] = string.char(255, 255, 255, math.floor(a * 255 + 0.5))
        end
        rows[y + 1] = table.concat(px)
    end
    return Shapes.Png(w, h, rows)
end

-- Image for a shape: returns contentId, slice Rect (nil = stretch), image size in CSS px
-- kind: "cut" { C, TL, TR, BR, BL } | "para" { S } | "plate" { S } | "hex" { P }
-- size: element size in CSS px (W, H; nil when unknown), mode: fill / line / glow, arg: line width or glow radius
function Shapes.Get(kind, p, W, H, mode, arg)
    local K = Shapes.Kof(kind)
    local w, h, slice, pad
    pad = mode == "glow" and arg or 0
    if kind == "cut" then
        local c = p.C
        local s = 2 * c + 4
        if (W and W < s) or (H and H < s) then
            w, h = math.max(4, math.floor(W or s)), math.max(4, math.floor(H or s))
        else
            w, h = s, s
            slice = { c + 1, c + 1, c + 3, c + 3 }
        end
    else
        local edge = kind == "hex" and p.P or p.S
        local s = kind == "plate" and edge + 8 or 2 * edge + 4
        h = math.max(2, math.floor(H or 32))
        if W and W < s then
            w = math.max(2, math.floor(W))
        else
            w = s
            local x0 = kind == "plate" and 2 or edge + 1
            slice = { x0, 0, x0 + 2, h }
        end
    end
    local corners = kind == "cut" and ((p.TL and "a" or "") .. (p.TR and "b" or "") .. (p.BR and "c" or "") .. (p.BL and "d" or "")) or ""
    local name = string.format("v%d_%s%s_%s_%s_%dx%d_%s%s", Shapes.Version, kind, corners, tostring(p.C or p.S or p.P), mode, w, h, tostring(arg or 0), slice and "" or "x")
    name = string.gsub(name, "%.", "p")
    local cache = rawget(env, "__SlimeUIAssets")
    if type(cache) ~= "table" then
        cache = {}
        env.__SlimeUIAssets = cache
    end
    local id = cache[name]
    if id == nil then
        id = false
        pcall(function()
            local path = Shapes.Dir .. "/" .. name .. ".png"
            if not isfile(path) then
                local iw, ih = (w + 2 * pad) * K, (h + 2 * pad) * K
                local pk = { C = p.C and p.C * K, S = p.S and p.S * K, P = p.P and p.P * K, TL = p.TL, TR = p.TR, BR = p.BR, BL = p.BL }
                local planes = Shapes.Planes(kind, w * K, h * K, pk, pad * K, pad * K)
                writefile(path, Shapes.Render(iw, ih, planes, mode, (arg or 1) * K))
            end
            id = getcustomasset(path)
        end)
        cache[name] = id
    end
    if not id then
        return nil
    end
    local rect
    if slice and kind == "cut" then
        rect = Rect.new((slice[1] + pad) * K, (slice[2] + pad) * K, (slice[3] + pad) * K, (slice[4] + pad) * K)
    elseif slice then
        -- slanted shapes stretch only in the middle column, over the full height
        rect = Rect.new((slice[1] + pad) * K, 0, (slice[3] + pad) * K, (h + 2 * pad) * K)
    end
    return id, rect, K
end

-- 14 x 1 tile for dashed lines: a 6 px dash and an 8 px gap
function Shapes.Dash()
    if not Shapes.Ok() then
        return nil
    end
    if Shapes._dash == nil then
        Shapes._dash = false
        pcall(function()
            local path = Shapes.Dir .. "/v" .. Shapes.Version .. "_dash6_14.png"
            if not isfile(path) then
                writefile(path, Shapes.Png(14, 1, { string.rep("\255\255\255\255", 6) .. string.rep("\255\255\255\0", 8) }))
            end
            Shapes._dash = getcustomasset(path)
        end)
    end
    return Shapes._dash or nil
end

-- Diagonal stripes, as the mockup's repeating-linear-gradient(135deg, c 0 width, transparent width period):
-- a white n x n tile (n = period * sqrt 2, so the pattern repeats across tiles), anti-aliased
function Shapes.Stripes(period, width)
    if not Shapes.Ok() then
        return nil
    end
    local n = math.floor(period * math.sqrt(2) + 0.5)
    local key = "stripes" .. period .. "_" .. width
    Shapes._img = Shapes._img or {}
    if Shapes._img[key] == nil then
        Shapes._img[key] = false
        pcall(function()
            local K = Shapes.K
            local path = string.format("%s/v%d_stripes%d_%d.png", Shapes.Dir, Shapes.Version, period, width)
            if not isfile(path) then
                local m, band = n * K, width * math.sqrt(2)
                local rows = table.create(m)
                for py = 0, m - 1 do
                    local row = table.create(m)
                    for px = 0, m - 1 do
                        local cov = 0
                        for sy = 0, 3 do
                            for sx = 0, 3 do
                                if ((px + (sx + 0.5) / 4 + py + (sy + 0.5) / 4) / K) % n < band then
                                    cov += 1
                                end
                            end
                        end
                        row[px + 1] = "\255\255\255" .. string.char(math.floor(cov / 16 * 255 + 0.5))
                    end
                    rows[py + 1] = table.concat(row)
                end
                writefile(path, Shapes.Png(m, m, rows))
            end
            Shapes._img[key] = getcustomasset(path)
        end)
    end
    return Shapes._img[key] or nil, n
end

-- base64 -> bytes
function Shapes.B64(s)
    local map = Shapes._b64
    if not map then
        map = {}
        local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        for i = 1, 64 do
            map[string.byte(abc, i)] = i - 1
        end
        Shapes._b64 = map
    end
    local out, bits, n = {}, 0, 0
    for i = 1, #s do
        local v = map[string.byte(s, i)]
        if v then
            bits = bits * 64 + v
            n += 6
            if n >= 8 then
                n -= 8
                local p = 2 ^ n
                table.insert(out, string.char(math.floor(bits / p) % 256))
                bits %= p
            end
        end
    end
    return table.concat(out)
end

-- Small images shipped inside the library (white PNGs, tinted with ImageColor3): the Discord mark
-- at 48 px (icons) and 128 px (the Discord card watermark)
Shapes.Images = {
    discord = "iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAQAAAD9CzEMAAAEdklEQVR42u2Yy29VVRSHv33OhVIeRR5C8DFoJDycwAxNsFGbiDpVICExSnACRJgYY+KAxDAl/AsaY0wYOiCBRFGDFQw+BsSKGIIpLfFVaFIhtPecz8HZPT2399y2xDox7p3c3Lt/a6+1X+u31rpB/t2W8F83EEhnkUlICXMosJPihECG81pkguT1snUGUgLN+H0dvfzONRIkAAEQkEBOL2v5hd+ibAPJ2rTZ2lODiF32e8xzjqqfSByt9kT8TB31nMd82i4Rg2mrXOsOEnJgJ3t4js1xLCOljy9ZzQOkrATGmGSMUXbyBRlplLvCWU5xvtRSs4NE3O15i5Y5adPc3Nxhf3LUZkRyJxz1R4cj2nTSLGKfu7t1v9XDwSdL1VMTZrbcvAMyPWt71NZiIJjY7Q/mTtSqzeJqp4wUI+3tnrkXDOVdlgYa4lF10n/amurh6T0UlxwIrGSQBxfAt0XG2cpNAvmUuoSct1mPC0AdgZwe3pzSFYQEeZgrLCHM5fjz3APcYhOjgAmFgaMsJV8Q9RDIWM1hJIVgQFZxldWRCBai5QRusoXxgg9hD2sWbP1Td/oQe5G0cOtXOrKmLW5ft9bOM/cAeRAeY5BGzQHl8dHmHR7vbLgE7rKRkYRAP4vIatQnJNxkmGQGfVXxYW7W4oEm3bxY+MWHNR6cqV+7y5Uu93m/jSOt+AX7XW6PL/hdG1549MeCK7yhM3glUy+5rCTCbr9qUdFUB+wu8WVeMi/Zdoq/9IbL8KkahszM3SEuNhhcJG72bkUu0wq+WOyr2UNu0x34VlxR6/oHxVDyeiqeKeWa6sUYP6YjycU2PU31cMLW2tfxPYGkfIKBwFAkgeLzMqHychICl0u82h5PeKTG1aGnIPNKW9zya2kLLrK0Vs8WHGw7vVz91SUm8YiKQD4tl6lDdpdBJZja7VCtnmH8o+0NFad3UOwyNXWx+FLbKzpQ4l3igbYbKLSO0CHyZv7lrvISn/BWy1vLzRyzr8T7HOsUQoN2YJJAxvucJaOf11gSE68qfo/3+RR4llfpmoFXMrvOZBU6/poPPqcBMDKUHVLcufBZDWSzT6s1ldYbyGeJZBlhjjhd3HLaOToXO8haRAQ+YoK9dJe7mWkoJj1x3l1OsYyXZ9xERooJBxknpTnDL4d4g/W8zgATpDRISaKRoidxdIIBDrCOQ1yb4dtNUsY5hLjNAVUny5ecq6O+66PiRvd53NNe9XZMGnNve9XTHnefG8Ve3/FWxV3zGF0G3CZF0ph4xJFoJCt9VS9WGDN1rZtjX1upAhpeqszIovIRj5iIjYJsg7jBk45F0aa5kzbtExfZsFExNE3RDRsuEp8xc9LcZjQy5kk3xIS6JfnFXk94vTyk96ppuMFgEnuoVACp+EF5QNc9YW9FY6U+mCp+etzvGe/4p6tMalbevpPENd7yjmfcb09LIVZTQoVYxm1iBd8Q5lVlBmQ74/wcS8iWXKq9ygyxKGWe6iklE5L2wrdTnTyVUN1PQZ/fTyH+/58hZfsbMczSOrHfrOoAAAAASUVORK5CYII=",
    ["discord-lg"] = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAQAAABpN6lAAAAMnUlEQVR42u2de4xVxR3HPzPnLqAgUBcIDxdBBQtVo7CU+MCqqNQX/qEYV22stmpqG0PSGDU1tdbWxKRNrE1aU2t9xEdNaysSrUGjIka0Ilq1ID7wUVCUtwLC3nPOt3+cx72793UeF2TXO+efvXfPmZnfd37zm5nvfM9cI77eydICoAVAC4AWAC0AWgC0AGgB0AKgBUALgK9jKuyGPA0WA/gINSU/gwWET9PXbkbNNtxjdy4wDU5zgWgGAIHhPn74eSSTOIwjOJwrWYGJv8+SHHxmcgtv8Cqv8wHr465rmwNEPgAC1/TCT2OZxkxOYgrfCL95ilOwuQCw+DzDCeGnzazkaV5iOR/HAJEPhqwAlJveznSmcTIzGBr+V3iAaONEFmNjiNK3v8cc/oWLARxM+P3nvMiTLGM5n+eGQekvKyf8a7Dm6WGtV5RcFeXKjz9JS4RsRQ4mvqxs2afKktCSMCdJ8sMSorRWD2qeBod3O1VKanil8wCDgwvA/pzK6XyH8QD4+HHsL08+MJvFOCj8XzAu+HUGZRPfaXE5miVVBuug99vw+49YzOMsYlM4rqUKw8kBCCI8GGZwEecyBsJOUGl4lDwcnmdWlbyGYhGDGApsoRvw2Volh2c4AQ+npvv6YQeAT3iIe3kNQThSNBWAIJR1cB4XclRoXKkN6vew2bzN4XRwAGMZzWAGMpJ2LDCAwcAXuIDLJj7FZSuf8jFrWcubHMjzUBPekp/5GBxAvMYD3M8ncY2bBIDF52CupouhYYhzGlYrAsCwC499M4SnHYjBKYKZF07rNnEvt/F+MgiSAODgcSuXsw/gJmj1Wq1E3JqmKnzRvFHxSJ+tnAKwnT8zPwkEjQFw8DiThYCbuN17G8Yefi7whbksxGk0BDcCwGAYwgrGoJqhaG9MHoa1TGVHo/WITdD7b2ZcHzM/mEJ38Cv8RvWu7wEOHtN5Gb/OULe3JuFjmMmy+t3A1nV/gN9jMvbFrzYZwPLHcHKVCQCLx6UcXWcisrd3A49OLqtf/9pdwGDYj7cY1Yd5Ix/YyBQ2155+27rh7wZG4/dh2swiRnITfu1OUMsDLGIKr+L0wfBXGQo7ebVWKLQ1O4C4hQF9MvxVhsJbMShNF3DwOIUz+2z4623L8cytNSOo3gUsYhnT+gUA4GF5lc7q7KStMYua22/MD+yZVssHqnlA0P5HNZ5G9gcfsDXbv/+YX9cHKj3AIl7uZwAEPrCcGZU+YCuwErOY3udWf419QExnVqVdtsrUYX4d3rbvJh+YXzkb6NkFLGIyb1Do8xOg6vySy1Te7UmU2Yr531W04fU788Hg0cYVvW0u9wCLzzjeYnA/bP+Iod7IJLbExGsvNCzQxZB+2f6RD7TT1TMQ2h5DBZzfT1u/5AWX9dystT0GiiM5qt8NgL0HwyPpLLfR9lg4np9jK7vvDIaXlnt5FAQNYgCrmNCnGaAkAFg+5hC+jBgCW+YJs/u9+cFIN5ZZJcvLzb0o+aZyn/YBcW6pEwRdwCAGs5pRsZDha9MJbOwHxzGqHnuakohstqKveXlaPMYyJxJW2HgEOLsJSyAfF2GwoXDObUKVhYcX5wlu7nFKiHOi2WA0CjisYHKuECgUPr2J9QxiNANjmUyedXzw9C7Ws50RtPcqK2snWMMkdkYAWHymsSzXHDCo6Gv8jUW8zyYGMIYpdHEG++PXEEQkq+oOnuB+lvMZXzKcDk7iPI7OCawwzOTfOHgIFYTmSyoqaypKWqN5VWRqB+i2UOCWNvnyJN2nQ6uI207Vf3PX99rA8kBfh/5RpsZLm1xJz6tDyKgQ6/6snFBPeI62yU8JQWD+T0P9n1OWa0FWaKj+mbPGjwU6RGSEBmmNJC9TZp6kR7Vv6EmVksg2oe/KKxNQJjHflXShCM3tfQUlPZgZAl/SZxoiZAI1ZmcmJw3M9/WOBoR+VP0aIHR5qsq6kq4XaqujVrVCyzND4Ek6TsixOMBxZZLn9OkKuinUeb6bAn/i4caCpbLQ9x9uphCqUqvfY4DLcGvv+jVcFHUCNuDHTsg4AnhYFvB0LKCtV91rKWITVtbwo4avW3gUeIU7cqjRZ0ZSaUerM0aAwJFMHfcnFjKjvyeK3K6kl2QSCJ+tjCaoO3WAjWq+UiaYToxmbCYP8LH8j5cTLaEMhrsTlSLgnkQTHR/4gOWZXskwwETGBlPhgxiYaRXgA4vZRSGBY3uIpWzFaXCvKODzbMJpuYNhUTnFmQIAn4FMCQCYnGMVsDTFvRv5KFFlk94XALYyBzd0RADA1Byv3K1IWNWAhXu/4d2BW29LLMWG1bFgPn36VmDElByrACdVr9uQCK6tIUORDIDNie+urM/BgSZ7Qg4AtBte07SpDcnqvwcyyNLOqIzZ+MC4xM/6kGC0McBoTMKgbIAx8bQofRrBKMsYhuVYrx+cIuq2cWgiAMYxPNVglj2E78tYSweFjEygAY5K2A0McCjjG5ZkEMOYHL6WlyQdSdaNMh/LgUEE8DP3ouMZlmgv0QKdmAT3esBpiZrE4OFwWmYpr4AOm9iJq1dgOKckGgt84MpE8cICl7Bvgn5tEacyCS8HPTbe0kE+HeYN2IbtVcCnixmJaCyLx3jmJ9AoGeC6nATpQej5zFRItHS5ru7KPXjTtE3vhixPMjZok0ZUfee0dLUJ/SAHKxRYvQytzAWAL1euTqwDgVFB6A+pCZEFMe1BDU5oqjan4pmqAfAKWpeZDSpxQlvUKdRWpboBefXz1C3lSro9zMFUpdnGZF7ElxNja9FnOQEIKrFNp4fuXpATXoXwBet7MjG4RUmPa1TIJhTiPAOQv613c7l/BMA61IwUtMMdFRT2QJ2p1zNXtCjpQ10Qvx0eXeN1o3bmbP0IgI+N1DQRmqGb51jIKnZhGMExnMGkXFsYwZMf8QTP8QkeA5jI6ZzM4JCOyZ+6mwVArU0wP+cbR9Wf95r3HkszASi911/av7NN2dAuba5VP6dgrwGA1kFKLQBaALQAaAHQ53RzX9ckYLNlU6adlf6StucDQLi7+fS4xuW7uTxgQ4GNudRWwcE1WY9XySufK4TlZ5d3fmFZl/HYQ2ER1/MARQoYvD3mC5FysECR2/llxp2hYLK+Dt0rqTuThutNnSiEDtPtWhcvYb2c7EKjUiNmYZ1u12FC6Gy9k0kj0C3pXtSl7gyEhSvpmpibQ+26RE/GQLoq5l6t92YcSqfIdetJXaL2stJ/k4FzKErqVhdCx2iVJDdllX1JL+j4WAaF0FTdqKXaHt9RzOkRQYsX4xy2a6lu1NQyWhSdpWdTc1qeXEmrdIwIxCvDdWeMStq0UMeG1Ylo0Qm6QHfpvR7+UlRRrryGrurLlxffX0rv6S5doAmx6UFZ39GjGWSYgZV3ariQQyxwO0tvSfJS+UHUugt0SiyJMzEd1qkrdJdWaFcV/ItVrkofLGqV7teVmqGBMSEaeduxWhCC66au8Vs6K1IuRe8LWDyG8mt+knpQi9iZF7mHv7IlPARXsSTOMpFpHMQEDqaD0Q03Pr/gU9bwHu/wHq+zOh7nHUyoHBvBaVzM7JCAcVIOnOK33MTnOIH83qj8qAmYw618MzWPF4HwIbfyu1C01BuIAOh2RtDOKIYhRjMoPKbRZQ2GrWxgPZvZ0OOZkuHBZtjP+DGjUxsfWfQ6V7E4trbXmaKB3G2IrtHGOFCkca6dkm6okMwG+t5CDdFrrb2k6AlTscvwC0k7U+8yeJI26hrt03unoZqeD03QQ6FRXqre9bbaqh6OWn6Yqg35/cqrJIqu93yb3k68yVZuw0NhCO2laay1lYVO0qJUILiSumpIppt3FYS6Eo/6Ud0X6aQau0zUPzh3jpaWuVAj819psJ3ZnMsKLQv15I3Hemmp5tQ7dLeeuNWGILwQb4P6dbZIuzWrrma8WZcjdGJdHyiB80JovK1dr0aFGSGri7WkbK5ffWpx2253/3II7q4BQWmtsEQXy8ahnWwAlAeN43RfOMl1e/mCJ0/rNarOZnazO4HRcG3pFZ38eEq0TX9RZ6/a5wCg5Aloom7Q+3Gvj2AoSpq3R9y/vFFKodAvmw2u1tU6MB7UTeO80hQaGLif5ukRfRnDsEvS3XvM/XvL73fFpu/QI5qnIWlPGU/rfJGZh+hyPamdkqQ12n+PuX/5KzMjtSE0/TF9XxPjgdKkySl90aYM34P0Qz2lk/eo+5f7wFwt0vfiNaJN5vR5Tpcvp9NtGQVmvhJitFSqxZb9wsUe/IWJoGB9ZbywDXc2/L3jR1ZaW2MtAFoAtABoAdACoAVAC4AWAC0AWgC0AOgz6f+5hFzAChgadgAAAABJRU5ErkJggg==",
}

function Shapes.Image(name)
    Shapes.Ok()
    if not Shapes._ok or not Shapes.Images[name] then
        return nil
    end
    Shapes._img = Shapes._img or {}
    local key = "img_" .. name
    if Shapes._img[key] == nil then
        Shapes._img[key] = false
        pcall(function()
            local path = Shapes.Dir .. "/v" .. Shapes.Version .. "_" .. name .. ".png"
            if not isfile(path) then
                writefile(path, Shapes.B64(Shapes.Images[name]))
            end
            Shapes._img[key] = getcustomasset(path)
        end)
    end
    return Shapes._img[key] or nil
end

-- GetIcon("discord") / Icon("discord-lg", ...) use these; without file access they fall back to a Lucide icon
SlimeUI.ImageIcons = {
    discord = function()
        return Shapes.Image("discord")
    end,
    ["discord-lg"] = function()
        return Shapes.Image("discord-lg")
    end,
}

-- "tl br" -> { TL = true, BR = true }
function Shapes.Corners(spec)
    local t = {}
    for c in string.gmatch(string.upper(spec or "TL BR"), "%a%a") do
        t[c] = true
    end
    return t
end

---------------------------------------------------------------------
-- UI.Shape(obj, kind, o) = Shapes.Apply: put a shape under obj (Frame, TextButton, TextLabel or CanvasGroup)
--   kind "cut": o.C = corner size (7), o.Corners = "tl br"
--   kind "para" / "plate": o.S = slant (7 / 14);  kind "hex": o.P = point width (16)
--   o.H / o.W = size in CSS px when obj's size is not a fixed offset
--   o.Line = false to drop obj's UIStroke instead of drawing it as a shaped border
-- Returns { Fill, Line } (ImageLabels) or nil when shapes are off (obj then keeps its corners).
---------------------------------------------------------------------
function Shapes.Apply(obj, kind, o)
    o = o or {}
    if not Shapes.Ok() or not obj then
        return nil
    end
    local K = Shapes.Kof(kind)
    local p
    if kind == "cut" then
        p = Shapes.Corners(o.Corners)
        p.C = o.C or 7
    elseif kind == "hex" then
        p = { P = o.P or 16 }
    else
        p = { S = o.S or (kind == "plate" and 14 or 7) }
    end
    local size = obj.Size
    local W = o.W or (size.X.Scale == 0 and size.X.Offset > 0 and size.X.Offset) or nil
    local H = o.H or (size.Y.Scale == 0 and size.Y.Offset > 0 and size.Y.Offset) or nil
    if kind ~= "cut" and not H then
        H = 32
    end
    local fillId, fillRect = Shapes.Get(kind, p, W, H, "fill")
    if not fillId then
        return nil
    end
    for _, ch in ipairs(obj:GetChildren()) do
        if ch:IsA("UICorner") then
            ch:Destroy()
        end
    end
    local holder = obj:FindFirstChild("Shape")
    if holder then
        holder:Destroy()
    end
    holder = New("Folder", { Name = "Shape", Parent = obj })
    local function image(name, id, rect, z)
        return New("ImageLabel", {
            Name = name,
            BackgroundTransparency = 1,
            Image = id,
            ScaleType = rect and Enum.ScaleType.Slice or Enum.ScaleType.Stretch,
            SliceCenter = rect or Rect.new(0, 0, 0, 0),
            SliceScale = 1 / K,
            ZIndex = z,
            Parent = holder,
        })
    end
    local fill = image("Fill", fillId, fillRect, -1000)
    local shape = { Fill = fill, Folder = holder, Kind = kind }
    local images = { fill }
    local function sync(src, prop, dst, dprop)
        dst[dprop] = src[prop]
        src:GetPropertyChangedSignal(prop):Connect(function()
            dst[dprop] = src[prop]
        end)
    end
    local function hider(parent)
        local g = parent:FindFirstChild("ShapeHide")
        if not g then
            New("UIGradient", { Name = "ShapeHide", Transparency = NumberSequence.new(1), Parent = parent })
        end
    end
    -- gradients move from obj / its stroke to the image that now draws them
    local function adopt(from, to)
        local function take(ch)
            if ch:IsA("UIGradient") and ch.Name ~= "ShapeHide" then
                ch.Parent = to
            end
        end
        for _, ch in ipairs(from:GetChildren()) do
            take(ch)
        end
        from.ChildAdded:Connect(function(ch)
            task.defer(take, ch)
        end)
    end

    -- fill: colour and transparency follow obj's background
    sync(obj, "BackgroundColor3", fill, "ImageColor3")
    adopt(obj, fill)
    if obj:IsA("CanvasGroup") or obj:IsA("TextBox") then
        -- a gradient here would hide the whole group / the typed text: drop the background instead
        fill.ImageTransparency = o.Transparency or obj.BackgroundTransparency
        obj.BackgroundTransparency = 1
    else
        sync(obj, "BackgroundTransparency", fill, "ImageTransparency")
        -- obj's own text would be hidden with its background: draw it with a label on top
        if (obj:IsA("TextButton") or obj:IsA("TextLabel")) and obj.Text ~= "" then
            local label = New("TextLabel", { Name = "ShapeText", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = obj.ZIndex, Parent = obj })
            for _, prop in ipairs({ "Text", "TextColor3", "TextTransparency", "FontFace", "TextSize", "TextXAlignment", "TextYAlignment", "TextWrapped", "TextTruncate", "RichText", "TextScaled", "TextStrokeTransparency", "TextStrokeColor3", "LineHeight" }) do
                sync(obj, prop, label, prop)
            end
            shape.Text = label
        end
        hider(obj)
    end

    -- border: each UIStroke becomes a shaped line
    local strokes = {}
    for _, st in ipairs(obj:GetChildren()) do
        if st:IsA("UIStroke") then
            table.insert(strokes, st)
        end
    end
    for _, st in ipairs(strokes) do
        hider(st)
        if o.Line ~= false then
            local lineId, lineRect = Shapes.Get(kind, p, W, H, "line", math.max(1, math.floor(st.Thickness + 0.5)))
            if lineId then
                local line = image("Line", lineId, lineRect, -999)
                sync(st, "Color", line, "ImageColor3")
                sync(st, "Transparency", line, "ImageTransparency")
                sync(st, "Enabled", line, "Visible")
                adopt(st, line)
                table.insert(images, line)
                shape.Line = shape.Line or line
            end
        end
    end

    -- images cover obj's full box, outside its UIPadding
    local function fit()
        local pad = obj:FindFirstChildOfClass("UIPadding")
        local l, r, t, b = 0, 0, 0, 0
        if pad then
            l, r, t, b = pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset
        end
        for _, img in ipairs(images) do
            img.Position = UDim2.fromOffset(-l, -t)
            img.Size = UDim2.new(1, l + r, 1, t + b)
        end
    end
    fit()
    local pad = obj:FindFirstChildOfClass("UIPadding")
    if pad then
        pad.Changed:Connect(fit)
    end
    obj.ChildAdded:Connect(function(ch)
        if ch:IsA("UIPadding") then
            task.defer(fit)
            ch.Changed:Connect(fit)
        end
    end)
    return shape
end

-- A soft glow in the shape of obj, drawn behind it as a sibling (follows obj's position and size)
-- o = { Key = colour token ("A"), Radius = 14, Transparency = 0.55 } plus the shape options
function Shapes.Glow(obj, kind, o)
    o = o or {}
    if not Shapes.Ok() or not obj or not obj.Parent then
        return nil
    end
    local p
    if kind == "cut" then
        p = Shapes.Corners(o.Corners)
        p.C = o.C or 7
    elseif kind == "hex" then
        p = { P = o.P or 16 }
    else
        p = { S = o.S or 7 }
    end
    local r = o.Radius or 14
    local H = o.H or (obj.Size.Y.Scale == 0 and obj.Size.Y.Offset) or 32
    local id, rect = Shapes.Get(kind, p, nil, H, "glow", r)
    if not id then
        return nil
    end
    local glow = New("ImageLabel", {
        Name = obj.Name .. "Glow",
        BackgroundTransparency = 1,
        Image = id,
        ScaleType = rect and Enum.ScaleType.Slice or Enum.ScaleType.Stretch,
        SliceCenter = rect or Rect.new(0, 0, 0, 0),
        SliceScale = 1 / Shapes.Kof(kind),
        ImageTransparency = o.Transparency or 0.55,
        ZIndex = math.max(0, obj.ZIndex - 1),
        Parent = obj.Parent,
    })
    Bind(glow, { ImageColor3 = o.Key or "A" })
    -- the glow's box is obj's box grown by r on every side, around the same anchor
    local function place()
        local pos, sz, ap = obj.Position, obj.Size, obj.AnchorPoint
        glow.AnchorPoint = ap
        glow.Position = UDim2.new(pos.X.Scale, pos.X.Offset + (ap.X * 2 - 1) * r, pos.Y.Scale, pos.Y.Offset + (ap.Y * 2 - 1) * r)
        glow.Size = UDim2.new(sz.X.Scale, sz.X.Offset + 2 * r, sz.Y.Scale, sz.Y.Offset + 2 * r)
        glow.Visible = obj.Visible
        glow.Rotation = obj.Rotation
    end
    place()
    for _, prop in ipairs({ "Position", "Size", "AnchorPoint", "Visible", "Rotation" }) do
        obj:GetPropertyChangedSignal(prop):Connect(place)
    end
    obj.AncestryChanged:Connect(function()
        if not obj.Parent then
            glow:Destroy()
        elseif glow.Parent ~= obj.Parent then
            glow.Parent = obj.Parent
        end
    end)
    return glow
end

-- >>> Controls.lua
---------------------------------------------------------------------
-- Shared building blocks (internal): cards, corner brackets, diamonds, cell bars,
-- switches, press feedback, pop-in and the logo
---------------------------------------------------------------------
local UI = {}
UI.Shape = Shapes.Apply
UI.ShapeGlow = Shapes.Glow
UI.DashImage = Shapes.Dash

-- Diagonal stripes over a frame, the mockup's repeating-linear-gradient(135deg, ...):
-- o = { Period = 12, Width = 2, Color = white, Alpha = 0.012, ZIndex }; nil when shapes are off
function UI.Stripes(parent, o)
    o = o or {}
    local id, n = Shapes.Stripes(o.Period or 12, o.Width or 2)
    if not id then
        return nil
    end
    return New("ImageLabel", {
        Name = "Stripes",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = id,
        ImageColor3 = o.Color or WHITE,
        ImageTransparency = 1 - (o.Alpha or 0.012),
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(n, n),
        ZIndex = o.ZIndex or 1,
        Parent = parent,
    })
end

-- Card: panel in the card colour with a faint hairline.
-- props.Shape: "ch" (default: cut top right and bottom left, brackets) or "cf" (cut top left and bottom right) or false
function UI.Card(parent, props)
    props = props or {}
    local S = Theme.Style
    local card = New(props.Class or "Frame", {
        Name = props.Name or "Card",
        Position = props.Position,
        Size = props.Size or UDim2.new(1, 0, 0, props.Height or 60),
        AutomaticSize = props.AutomaticSize,
        LayoutOrder = props.LayoutOrder or 0,
        ClipsDescendants = props.Clip == true,
        Parent = parent,
    }, { Corner(props.Radius or S.R.Card) })
    Bind(card, { BackgroundColor3 = props.Fill or "Card" })
    local st = Stroke(WHITE, props.LineTransparency or 0.55, 1, card)
    Bind(st, { Color = props.Line or "CardLine" })
    local shape = props.Shape == nil and "ch" or props.Shape
    if shape == "cf" then
        UI.Shape(card, "cut", { C = props.Cut or 7, Corners = "tl br" })
    elseif shape then
        UI.Shape(card, "cut", { C = props.Cut or 16, Corners = "tr bl" })
    end
    if props.Brackets ~= false and shape ~= "cf" then
        UI.Brackets(card)
    end
    return card
end

-- Accent corner brackets: top left in A, bottom right in B
function UI.Brackets(frame, len, thick)
    len, thick = len or 12, thick or 2
    local parts = {}
    -- in a Folder, so a UIListLayout in the frame does not stack the pieces
    local holder = frame:FindFirstChild("Brackets") or New("Folder", { Name = "Brackets", Parent = frame })
    local function piece(ax, ay, w, h, key)
        local f = New("Frame", {
            Name = "Bracket",
            AnchorPoint = Vector2.new(ax, ay),
            Position = UDim2.fromScale(ax, ay),
            Size = UDim2.fromOffset(w, h),
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            ZIndex = 5,
            Parent = holder,
        })
        Bind(f, { BackgroundColor3 = key })
        table.insert(parts, f)
    end
    piece(0, 0, len, thick, "A")
    piece(0, 0, thick, len, "A")
    piece(1, 1, len, thick, "B")
    piece(1, 1, thick, len, "B")
    -- a UIPadding moves children inward: push the pieces back out to the frame's corners
    local function place()
        local pad = frame:FindFirstChildOfClass("UIPadding")
        local l, r, t, b = 0, 0, 0, 0
        if pad then
            l, r, t, b = pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset
        end
        for _, f in ipairs(parts) do
            local ax, ay = f.AnchorPoint.X, f.AnchorPoint.Y
            f.Position = UDim2.new(ax, ax == 0 and -l or r, ay, ay == 0 and -t or b)
        end
    end
    place()
    local pad = frame:FindFirstChildOfClass("UIPadding")
    if pad then
        pad.Changed:Connect(place)
    end
    frame.ChildAdded:Connect(function(ch)
        if ch:IsA("UIPadding") then
            task.defer(place)
            ch.Changed:Connect(place)
        end
    end)
    return parts
end

-- A small rotated square (section and tile markers)
function UI.Diamond(parent, size, key, props)
    props = props or {}
    local d = New("Frame", {
        Name = "Diamond",
        AnchorPoint = props.AnchorPoint or Vector2.new(0, 0.5),
        Position = props.Position or UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(size, size),
        Rotation = 45,
        BorderSizePixel = 0,
        ZIndex = props.ZIndex,
        LayoutOrder = props.LayoutOrder,
        Parent = parent,
    })
    if type(key) == "string" or type(key) == "function" then
        Bind(d, { BackgroundColor3 = key })
    else
        d.BackgroundColor3 = key or WHITE
    end
    return d
end

-- Title underline: a gradient bar and two fading stubs
function UI.Underline(parent, pos, z)
    local row = New("Frame", {
        Name = "Underline",
        Position = pos,
        Size = UDim2.fromOffset(86, 4),
        BackgroundTransparency = 1,
        ZIndex = z,
        Parent = parent,
    })
    local a = New("Frame", { Size = UDim2.fromOffset(56, 4), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = z, Parent = row })
    AccentGradient(a, 0)
    local b = New("Frame", { Position = UDim2.fromOffset(60, 0), Size = UDim2.fromOffset(14, 4), BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = z, Parent = row })
    local c = New("Frame", { Position = UDim2.fromOffset(78, 0), Size = UDim2.fromOffset(8, 4), BackgroundTransparency = 0.75, BorderSizePixel = 0, ZIndex = z, Parent = row })
    Bind(b, { BackgroundColor3 = "B" })
    Bind(c, { BackgroundColor3 = "B" })
    for _, bar in ipairs({ a, b, c }) do
        UI.Shape(bar, "para")
    end
    return row
end

-- A row of n slanted cells (meters, sliders, loaders). Returns the holder and the cells.
-- props.Slant = slant of each cell (7), props.Shape = false for plain squares
function UI.Cells(parent, n, w, h, gap, props)
    props = props or {}
    local holder = New("Frame", {
        Name = props.Name or "Cells",
        AnchorPoint = props.AnchorPoint,
        Position = props.Position,
        Size = w and UDim2.fromOffset(n * w + (n - 1) * gap, h) or props.Size,
        BackgroundTransparency = 1,
        ZIndex = props.ZIndex,
        LayoutOrder = props.LayoutOrder,
        Parent = parent,
    })
    local size = holder.Size
    local cw = w or (size.X.Scale == 0 and size.X.Offset > 0 and (size.X.Offset + gap) / n - gap) or nil
    local chh = h or (size.Y.Scale == 0 and size.Y.Offset > 0 and size.Y.Offset) or nil
    local img, rect
    if props.Shape ~= false and Shapes.Ok() then
        img, rect = Shapes.Get("para", { S = props.Slant or 7 }, cw and math.floor(cw + 0.5), chh or 10, "fill")
    end
    local off = props.Off or Theme.T.Track
    local cells = {}
    for i = 1, n do
        local pos = w and UDim2.fromOffset((i - 1) * (w + gap), 0) or UDim2.new((i - 1) / n, 0, 0, 0)
        local sz = w and UDim2.fromOffset(w, h) or UDim2.new(1 / n, -gap, 1, 0)
        if img then
            cells[i] = New("ImageLabel", {
                Name = "Cell",
                Position = pos,
                Size = sz,
                BackgroundTransparency = 1,
                Image = img,
                ScaleType = rect and Enum.ScaleType.Slice or Enum.ScaleType.Stretch,
                SliceCenter = rect or Rect.new(0, 0, 0, 0),
                SliceScale = 1 / Shapes.Kof("para"),
                ImageColor3 = off,
                ZIndex = props.ZIndex,
                Parent = holder,
            })
        else
            cells[i] = New("Frame", {
                Name = "Cell",
                Position = pos,
                Size = sz,
                BackgroundColor3 = off,
                BorderSizePixel = 0,
                ZIndex = props.ZIndex,
                Parent = holder,
            })
        end
    end
    return holder, cells
end

-- Fill cells for a 0..1 value: lit cells in `on`, the last lit cell in `edge`
function UI.PaintCells(cells, frac, on, off, edge)
    local n = #cells
    frac = math.clamp(frac, 0, 1)
    local lit = frac > 0 and math.max(1, math.ceil(frac * n - 1e-6)) or 0
    for i, c in ipairs(cells) do
        local prop = c:IsA("ImageLabel") and "ImageColor3" or "BackgroundColor3"
        if i < lit then
            c[prop] = on
        elseif i == lit then
            c[prop] = edge or on
        else
            c[prop] = off
        end
    end
end

-- Colour of a cell from UI.Cells
function UI.CellColor(cell)
    return cell:IsA("ImageLabel") and cell.ImageColor3 or cell.BackgroundColor3
end

-- ON / OFF switch. o = { W, H, KW, KH, Labels = true, Parent, Position, AnchorPoint, ZIndex }
function UI.Switch(o)
    local W, H, KW, KH = o.W or 58, o.H or 24, o.KW or 20, o.KH or 18
    local z = o.ZIndex or 2
    local track = New("TextButton", {
        Name = "Switch",
        AnchorPoint = o.AnchorPoint or Vector2.new(1, 0.5),
        Position = o.Position,
        Size = UDim2.fromOffset(W, H),
        AutoButtonColor = false,
        Text = "",
        ZIndex = z,
        Parent = o.Parent,
    }, { Corner(2) })
    local grad = New("UIGradient", { Enabled = false, Parent = track })
    local label = o.Labels ~= false and Text({
        Name = "State",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 28, 0.5, 0),
        Size = UDim2.fromOffset(24, 14),
        Text = "OFF",
        TextSize = 10,
        FontFace = Theme.Style.MonoBold,
        ZIndex = z + 1,
        Parent = track,
    }) or nil
    local knob = New("Frame", {
        Name = "Knob",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 4, 0.5, 0),
        Size = UDim2.fromOffset(KW, KH),
        BorderSizePixel = 0,
        ZIndex = z + 2,
        Parent = track,
    }, { Corner(2) })
    UI.Shape(track, "para")
    UI.Shape(knob, "para")
    local sw = { Frame = track, Knob = knob, Label = label, State = false }
    local onX, offX = W - KW - 4, 4
    function sw.Paint(state, animated)
        sw.State = state
        local T = Theme.T
        grad.Color = ColorSequence.new(T.A, T.B)
        grad.Enabled = state
        local bg = state and WHITE or T.Off
        local kc = state and T.Knob or T.KnobOff
        local kp = UDim2.new(0, state and onX or offX, 0.5, 0)
        if animated then
            Tween(track, 0.25, { BackgroundColor3 = bg })
            Tween(knob, 0.25, { BackgroundColor3 = kc })
            Tween(knob, 0.32, { Position = kp }, Enum.EasingStyle.Back)
        else
            track.BackgroundColor3, knob.BackgroundColor3, knob.Position = bg, kc, kp
        end
        if label then
            label.Text = state and "ON" or "OFF"
            label.TextColor3 = state and T.Ink or T.Sub
            label.Position = UDim2.new(0, state and 11 or (o.LabelOff or (W - 30)), 0.5, 0)
        end
    end
    Hook(function()
        sw.Paint(sw.State, false)
    end)
    return sw
end

-- Press feedback: shrink on press, spring back on release
-- Short key name for chips: RightShift -> RSHIFT, LeftControl -> LCTRL
function UI.KeyShort(key)
    if typeof(key) ~= "EnumItem" then
        return ""
    end
    local n = string.gsub(key.Name, "^Right", "R")
    n = string.gsub(n, "^Left", "L")
    n = string.gsub(n, "Control", "CTRL")
    return string.upper(n)
end

function UI.Press(button, amount)
    local sc = button:FindFirstChild("PressScale") or New("UIScale", { Name = "PressScale", Parent = button })
    button.MouseButton1Down:Connect(function()
        Tween(sc, 0.1, { Scale = amount or 0.95 })
    end)
    button.MouseButton1Up:Connect(function()
        Tween(sc, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    button.MouseLeave:Connect(function()
        Tween(sc, 0.25, { Scale = 1 })
    end)
    return sc
end

-- Hover tint for an element that has a background
function UI.Hover(button, target, base, over)
    target = target or button
    button.MouseEnter:Connect(function()
        Tween(target, 0.15, { BackgroundTransparency = over })
    end)
    button.MouseLeave:Connect(function()
        Tween(target, 0.25, { BackgroundTransparency = base })
    end)
end

-- Hover colour swap between two theme tokens
function UI.HoverColor(button, target, baseKey, overKey)
    target = target or button
    button.MouseEnter:Connect(function()
        Tween(target, 0.15, { BackgroundColor3 = Theme.T[overKey] })
    end)
    button.MouseLeave:Connect(function()
        Tween(target, 0.25, { BackgroundColor3 = Theme.T[baseKey] })
    end)
end

-- Children of a container slide in one after another (intro, tab switch)
function UI.Pop(container)
    local kids = {}
    for _, ch in ipairs(container:GetChildren()) do
        if ch:IsA("GuiObject") and ch.Visible then
            table.insert(kids, ch)
        end
    end
    table.sort(kids, function(a, b)
        return a.LayoutOrder < b.LayoutOrder
    end)
    for i, ch in ipairs(kids) do
        if i > 12 then
            break
        end
        local sc = ch:FindFirstChild("PopScale") or New("UIScale", { Name = "PopScale", Parent = ch })
        sc.Scale = 0.97
        task.delay((i - 1) * 0.05, function()
            Tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Quint)
        end)
    end
end

---------------------------------------------------------------------
-- The hub logo: opts.Logo (rbxassetid / number / workspace file), else the Slime Hub logo
-- (downloaded once to SlimeUI/assets/logo.png); opts.Logo = false or no file access gives the accent diamond
---------------------------------------------------------------------
local function IsImageData(data)
    return type(data) == "string" and #data > 8
        and (string.sub(data, 1, 8) == "\137PNG\r\n\26\n" or string.sub(data, 1, 3) == "\255\216\255")
end

function UI.LogoImage(opts)
    opts = opts or {}
    local src = opts.Logo
    if src == false then
        return nil
    end
    if type(src) == "number" then
        return "rbxassetid://" .. src
    end
    if typeof(isfile) ~= "function" or typeof(getcustomasset) ~= "function" then
        return (type(src) == "string" and string.find(src, "rbxasset", 1, true)) and src or nil
    end
    if src == nil or src == "" then
        src = Shapes.Dir .. "/logo.png"
        local url = opts.LogoUrl or (SlimeUI.AssetsUrl and SlimeUI.AssetsUrl .. "logo.png")
        pcall(function()
            if (isfile(src) and IsImageData(readfile(src))) or not url or Shapes._logoTried or typeof(writefile) ~= "function" then
                return
            end
            Shapes._logoTried = true
            EnsureFolder(Shapes.Dir)
            local data = game:HttpGet(url)
            if IsImageData(data) then
                writefile(src, data)
            end
        end)
    end
    if type(src) ~= "string" then
        return nil
    end
    if string.find(src, "rbxasset", 1, true) then
        return src
    end
    local ok, data = pcall(function()
        return isfile(src) and readfile(src) or nil
    end)
    if not (ok and IsImageData(data)) then
        return nil
    end
    local ok2, asset = pcall(getcustomasset, src)
    return ok2 and asset or nil
end

-- props: Size, Position, AnchorPoint, ZIndex, Hole (colour key of the centre). W can be a window or { Opts = keySystemOptions }
function UI.Logo(parent, W, size, props)
    props = props or {}
    if W._logoImage == nil then
        W._logoImage = UI.LogoImage(W.Opts) or false
    end
    local img = W._logoImage
    if img then
        return New("ImageLabel", {
            Name = "Logo",
            AnchorPoint = props.AnchorPoint,
            Position = props.Position,
            Size = size,
            BackgroundTransparency = 1,
            Image = img,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = props.ZIndex or 1,
            Parent = parent,
        })
    end
    local z = props.ZIndex or 1
    local box = New("Frame", {
        Name = "Logo",
        AnchorPoint = props.AnchorPoint,
        Position = props.Position,
        Size = size,
        BackgroundTransparency = 1,
        ZIndex = z,
        Parent = parent,
    })
    local d = New("Frame", {
        Name = "Mark",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.72, 0.72),
        Rotation = 45,
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = z,
        Parent = box,
    })
    -- CSS 135deg on the turned square: the accent runs from the top point to the bottom point
    AccentGradient(d, 45)
    local hole = New("Frame", {
        Name = "Hole",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.38, 0.38),
        BorderSizePixel = 0,
        ZIndex = z + 1,
        Parent = d,
    })
    Bind(hole, { BackgroundColor3 = props.Hole or "Window" })
    return box
end

-- >>> Window.lua
---------------------------------------------------------------------
-- Window: shell, header bar, sidebar, page header, pages, dragging, scaling, show / hide
---------------------------------------------------------------------
local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

function SlimeUI:CreateWindow(opts)
    opts = opts or {}
    -- several copies of a hub can load at once (stacked queue_on_teleport): only the newest one gets a window
    local load = {}
    env.__SlimeUILoad = load
    local function replaced()
        return env.__SlimeUILoad ~= load
    end
    if env.__SlimeUIWindow then
        pcall(function()
            env.__SlimeUIWindow:Destroy()
        end)
    end
    if opts.Folder then
        SlimeUI.Folder = opts.Folder
    end

    Fonts.Load(opts)
    if opts.KeySystem then
        local ks = opts.KeySystem == true and {} or opts.KeySystem
        ks.Title = ks.Title or opts.Title
        ks.Game = ks.Game or opts.Subtitle
        ks.Palette = ks.Palette or opts.Palette
        if ks.Logo == nil then
            ks.Logo = opts.Logo
        end
        ks.LogoUrl = ks.LogoUrl or opts.LogoUrl
        if not self:KeySystem(ks, replaced) then
            return Null
        end
    end

    -- a custom logo may be read here; nothing may yield between this check and the end of CreateWindow
    local logoImage = UI.LogoImage(opts) or false
    if replaced() then
        return Null
    end

    local look = ReadJSON(SlimeUI.Folder .. "/look.json") or {}
    Theme.Binds = setmetatable({}, { __mode = "k" })
    Theme.Hooks = {}
    Theme.Build(look.Palette or opts.Palette)
    table.clear(SlimeUI.Flags)
    table.clear(SlimeUI.Options)

    local key = opts.ToggleKey or Enum.KeyCode.RightShift
    if type(key) == "string" then
        key = Enum.KeyCode[key]
    end
    local W = setmetatable({
        Title = opts.Title or "Slime Hub",
        Subtitle = opts.Subtitle or ("by " .. SlimeUI.Author),
        Style = "HUD",
        S = Styles.HUD,
        Opts = opts,
        Tabs = {},
        Flags = SlimeUI.Flags,
        Options = SlimeUI.Options,
        ToggleKey = key,
        Visible = false,
        UserScale = 1,
        BlurEnabled = opts.Blur == true,
        Palette = Theme.Palette,
        -- feature on/off notes in the island: off unless CreateWindow({ IslandNotify = true }) or the player turns them on
        IslandNotify = (look.IslandNotes == nil and opts.IslandNotify == true) or look.IslandNotes == true,
        KeyInfo = opts.KeyInfo or SlimeUI.KeyInfo or (type(rawget(env, "SlimeKey")) == "table" and env.SlimeKey) or nil,
        _conns = {},
        _toggles = {},
        _cmds = {},
        _columns = {},
        _activity = 0,
        _logoImage = logoImage,
    }, Window)
    env.__SlimeUIWindow = W
    W:_build()
    if opts.SettingsTab ~= false then
        W:_buildSettings()
    end
    W:_start()
    return W
end

function Window:_on(signal, fn)
    local c = signal:Connect(fn)
    table.insert(self._conns, c)
    return c
end

-- Base size, scale and whether the sidebar is an icon rail (small screens)
function Window:_metrics()
    local vp = ViewportSize()
    local compact = self.Opts.Compact
    if compact == nil then
        compact = vp.X < 900 or vp.Y < 520 or IsTouch()
    end
    local base = compact and Vector2.new(700, 440) or (self.Opts.Size or self.S.Size)
    if self.Zoomed then
        base = base * 1.12
    end
    local fit = math.min((vp.X - 24) / base.X, (vp.Y - 24) / base.Y)
    local scale = math.clamp(math.min(self.UserScale, fit), 0.45, 1.5)
    return base, scale, compact
end

-- A light that runs along a 1 px line forever
function UI.Sweep(parent, z, frac, dur)
    frac = frac or 0.25
    local clip = New("Frame", {
        Name = "Sweep",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = z,
        Parent = parent,
    })
    local dot = New("Frame", {
        Position = UDim2.fromScale(-frac, 0),
        Size = UDim2.fromScale(frac, 1),
        BorderSizePixel = 0,
        ZIndex = z,
        Parent = clip,
    }, { New("UIGradient", { Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0), NSK(1, 1) }) }) })
    Bind(dot, { BackgroundColor3 = "A" })
    Scroll(dot, dur or 3.2, { Position = UDim2.fromScale(1, 0) })
    return clip
end

---------------------------------------------------------------------
-- Build
---------------------------------------------------------------------
function Window:_build()
    local S = self.S
    local base, scale, compact = self:_metrics()
    self.Compact = compact
    self.Base = base

    local Gui = NewScreenGui("SlimeUI2", 9999)
    self.Gui = Gui
    local Holder = New("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(base.X, base.Y),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = Gui,
    })
    self.Holder = Holder
    self.Scale = New("UIScale", { Scale = scale, Parent = Holder })

    local Main = New("CanvasGroup", {
        Name = "Main",
        Size = UDim2.fromScale(1, 1),
        GroupTransparency = 1,
        ZIndex = 2,
        Parent = Holder,
    }, { Corner(S.R.Window) })
    Bind(Main, { BackgroundColor3 = "Window" })
    self.Main = Main
    -- frame: accent at the top left and bottom right corners
    local edge = Stroke(WHITE, 0, 1, Main)
    local eg = New("UIGradient", { Rotation = 35, Parent = edge })
    Hook(function(T)
        eg.Color = ColorSequence.new({ CSK(0, T.A), CSK(0.2, T.Border), CSK(0.8, T.Border), CSK(1, T.B) })
    end)
    self.Edge = edge
    UI.Shape(Main, "cut", { C = 24, Corners = "tl br" })

    -- the bright line the window turns into while hiding / showing
    self.Flash = New("Frame", {
        Name = "Flash",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Holder,
    }, { Corner(2) })
    local fg = New("UIGradient", { Parent = self.Flash })
    Hook(function(T)
        fg.Color = ColorSequence.new({ CSK(0, T.B), CSK(0.5, T.A), CSK(1, T.B) })
    end)

    self:_buildHeader()
    self:_buildSidebar()
    self:_buildContent()

    -- Move bar under the window (drag it to move)
    local bar = New("Frame", {
        Name = "MoveBar",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 12),
        Size = UDim2.fromOffset(120, 4),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = Holder,
    }, { Corner(2) })
    Bind(bar, { BackgroundColor3 = "Track" })
    local barHit = New("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 40, 0, 24),
        BackgroundTransparency = 1,
        Text = "",
        Parent = bar,
    })
    self.MoveBar = bar
    self:_on(barHit.MouseEnter, function()
        Tween(bar, 0.25, { Size = UDim2.fromOffset(150, 4), BackgroundColor3 = Theme.T.A })
    end)
    self:_on(barHit.MouseLeave, function()
        Tween(bar, 0.3, { Size = UDim2.fromOffset(120, 4), BackgroundColor3 = Theme.T.Track })
    end)
    self:_on(barHit.InputBegan, function(input)
        self:_dragStart(input)
    end)

    -- Resize corner: a bracket that lights up on hover
    local grip = New("TextButton", {
        Name = "Resize",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 6, 1, 6),
        Size = UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 5,
        Visible = self.Opts.Resizable ~= false,
        Parent = Holder,
    })
    local gl = {
        New("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4), Size = UDim2.fromOffset(14, 2), BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 5, Parent = grip }),
        New("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4), Size = UDim2.fromOffset(2, 14), BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 5, Parent = grip }),
    }
    for _, f in ipairs(gl) do
        Bind(f, { BackgroundColor3 = "B" })
    end
    local function gripLight(t)
        for _, f in ipairs(gl) do
            Tween(f, 0.2, { BackgroundTransparency = t })
        end
    end
    self:_on(grip.MouseEnter, function()
        gripLight(0.1)
    end)
    self:_on(grip.MouseLeave, function()
        if not self._resizing then
            gripLight(1)
        end
    end)
    self:_on(grip.InputBegan, function(input)
        if not IsClick(input) then
            return
        end
        self._resizing = { start = input.Position, base = self.Base }
        local c
        c = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                c:Disconnect()
                self._resizing = nil
                gripLight(1)
            end
        end)
    end)
    self.Grip = grip

    -- dragging and resizing follow the pointer
    self:_on(UserInputService.InputChanged, function(input)
        if not IsMove(input) then
            return
        end
        if self._drag then
            local d = input.Position - self._drag.start
            local p = self._drag.pos
            Tween(Holder, 0.1, { Position = UDim2.new(p.X.Scale, p.X.Offset + d.X, p.Y.Scale, p.Y.Offset + d.Y) })
        elseif self._resizing then
            local d = (input.Position - self._resizing.start) / self.Scale.Scale
            local b = self._resizing.base
            local minS = self.Compact and Vector2.new(560, 360) or Vector2.new(760, 480)
            self.Opts.Size = Vector2.new(math.max(minS.X, b.X + d.X * 2), math.max(minS.Y, b.Y + d.Y * 2))
            self:_applyLayout(false)
        end
    end)

    -- Toggle key
    self:_on(UserInputService.InputBegan, function(input, gpe)
        if gpe or self._binding then
            return
        end
        if self.ToggleKey and input.KeyCode == self.ToggleKey then
            self:Toggle()
        end
    end)

    if workspace.CurrentCamera then
        self:_on(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
            self:_applyLayout(false)
        end)
    end
    self:_applyLayout(false)
end

function Window:_dragStart(input)
    if not IsClick(input) then
        return
    end
    self._drag = { start = input.Position, pos = self.Holder.Position }
    self:_closeMenu()
    local c
    c = input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then
            c:Disconnect()
            self._drag = nil
            self:_clampPosition()
        end
    end)
end

-- Keep the window on screen
function Window:_clampPosition()
    local vp = self.Gui.AbsoluteSize
    local s = self.Scale.Scale
    local w, h = self.Base.X * s, self.Base.Y * s
    local p = self.Holder.Position
    local x = math.clamp(p.X.Offset, -vp.X / 2 + 60 - w / 2, vp.X / 2 - 60 + w / 2)
    local y = math.clamp(p.Y.Offset, -vp.Y / 2 + h / 2, math.max(-vp.Y / 2 + h / 2, vp.Y / 2 + h / 2 - 60))
    if x ~= p.X.Offset or y ~= p.Y.Offset then
        Tween(self.Holder, 0.3, { Position = UDim2.new(0.5, x, 0.5, y) })
    end
end

---------------------------------------------------------------------
-- Header bar: logo, title, game name, search, hide
---------------------------------------------------------------------
function Window:_buildHeader()
    local S, Main = self.S, self.Main
    local head = New("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, S.HeadH),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = Main,
    })
    local hg = New("UIGradient", { Rotation = 90, Parent = head })
    Hook(function(T)
        hg.Color = ColorSequence.new(T.Head, T.HeadB)
    end)
    UI.Shape(head, "cut", { C = 24, Corners = "tl" })
    Bind(New("Frame", {
        Name = "Line",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = head,
    }), { BackgroundColor3 = "SideLine" })
    UI.Sweep(head, 4)
    self.Head = head
    local dragHit = New("TextButton", { Name = "Drag", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = head })
    self:_on(dragHit.InputBegan, function(input)
        self:_dragStart(input)
    end)

    self.Logo = UI.Logo(head, self, UDim2.fromOffset(34, 34), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 24, 0.5, 0), ZIndex = 4 })
    self.TitleLabel = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(72, 13),
        Size = UDim2.new(1, -360, 0, 22),
        Text = string.upper(self.Title),
        Tracking = 0.04,
        TextSize = 21,
        FontFace = S.TitleItalic,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 4,
        Parent = head,
    }), { TextColor3 = "Text" })
    self.SubLabel = Bind(Text({
        Name = "Subtitle",
        Position = UDim2.fromOffset(72, 36),
        Size = UDim2.new(1, -360, 0, 15),
        Text = string.upper(self.Subtitle),
        Tracking = 0.12,
        TextSize = 12,
        FontFace = F(W_SEMI),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 4,
        Parent = head,
    }), { TextColor3 = "Sub" })

    -- Hide button
    local hide = New("TextButton", {
        Name = "Hide",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(34, 34),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 4,
        Parent = head,
    }, { Corner(S.R.Button) })
    Bind(hide, { BackgroundColor3 = "Button" })
    Bind(Icon("minus", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(16, 16),
        ZIndex = 5,
        Parent = hide,
    }), { ImageColor3 = "Label" })
    UI.HoverColor(hide, hide, "Button", "Hover")
    UI.Press(hide)
    UI.Shape(hide, "cut")
    self:_on(hide.MouseButton1Click, function()
        self:_hideToIsland()
    end)
    self.HideButton = hide

    -- Search: opens the command palette (also Ctrl+K)
    local search = New("TextButton", {
        Name = "Search",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -62, 0.5, 0),
        Size = UDim2.fromOffset(200, 34),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 4,
        Parent = head,
    }, { Corner(S.R.Search) })
    Bind(search, { BackgroundColor3 = "Button" })
    Bind(Icon("search", {
        Name = "Glass",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(15, 15),
        ZIndex = 5,
        Parent = search,
    }), { ImageColor3 = "Sub" })
    local searchText = Bind(Text({
        Name = "Label",
        Position = UDim2.fromOffset(36, 0),
        Size = UDim2.new(1, -96, 1, 0),
        Text = "Search features",
        TextSize = 13,
        FontFace = F(W_SEMI),
        ZIndex = 5,
        Parent = search,
    }), { TextColor3 = "Sub" })
    local chip = New("Frame", {
        Name = "Shortcut",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(46, 18),
        ZIndex = 5,
        Parent = search,
    }, { Corner(2) })
    Bind(chip, { BackgroundColor3 = "Chip" })
    Bind(Text({
        Size = UDim2.fromScale(1, 1),
        Text = "CTRL K",
        TextSize = 10,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 6,
        Parent = chip,
    }), { TextColor3 = "Label" })
    UI.Shape(search, "cut")
    UI.HoverColor(search, search, "Button", "Hover")
    UI.Press(search, 0.97)
    self:_on(search.MouseButton1Click, function()
        self:OpenSearch()
    end)
    self.Search, self.SearchText, self.SearchChip = search, searchText, chip
end

---------------------------------------------------------------------
-- Sidebar: numbered tab plates and the key card
---------------------------------------------------------------------
function Window:_buildSidebar()
    local S, Main = self.S, self.Main
    local side = New("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, S.HeadH),
        Size = UDim2.new(0, S.SideW, 1, -S.HeadH),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = Main,
    })
    Bind(side, { BackgroundColor3 = "Sidebar" })
    Bind(New("Frame", {
        Name = "Line",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = side,
    }), { BackgroundColor3 = "SideLine" })
    self.Side = side

    local list = New("ScrollingFrame", {
        Name = "Tabs",
        Position = UDim2.fromOffset(0, 18),
        Size = UDim2.new(1, 0, 1, -18 - 104),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        ZIndex = 3,
        Parent = side,
    })
    self.TabList = list
    -- the selected plate: a gradient bar as wide as the sidebar
    local ind = New("Frame", {
        Name = "Indicator",
        Size = UDim2.new(1, 0, 0, S.TabH),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = list,
    }, { Corner(S.R.Tab) })
    AccentGradient(ind, 0)
    UI.Shape(ind, "plate", { S = 14 })
    self.Indicator = ind

    self.KeyCard = UI.KeyCard(side, self)
end

---------------------------------------------------------------------
-- Content: page header (number, title, underline, description, ghost number) and pages
---------------------------------------------------------------------
function Window:_buildContent()
    local S, Main = self.S, self.Main
    local content = New("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(S.SideW, S.HeadH),
        Size = UDim2.new(1, -S.SideW, 1, -S.HeadH),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 1,
        Parent = Main,
    })
    self.Content = content
    -- faint diagonal stripes behind the cards (white .012, 2 px every 12)
    self.Stripes = UI.Stripes(content, { Period = 12, Width = 2, Alpha = 0.012, ZIndex = 0 })
    self.Ghost = Bind(Text({
        Name = "Ghost",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -20, 0, -8),
        Size = UDim2.fromOffset(260, 96),
        Text = "",
        TextSize = 92,
        FontFace = S.TitleItalic,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 1,
        Parent = content,
    }), { TextColor3 = "Window" })
    -- outline only, like -webkit-text-stroke in the mockup
    Bind(New("UIStroke", { Name = "Outline", Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = self.Ghost }), { Color = "Ghost" })
    local ph = New("Frame", {
        Name = "PageHead",
        Size = UDim2.new(1, 0, 0, 70),
        BackgroundTransparency = 1,
        ZIndex = 2,
        Parent = content,
    })
    self.PageHead = ph
    self.PageNum = Bind(Text({
        Name = "Number",
        Position = UDim2.fromOffset(22, 25),
        Size = UDim2.fromOffset(24, 16),
        Text = "",
        TextSize = 13,
        FontFace = S.MonoBold,
        ZIndex = 2,
        Parent = ph,
    }), { TextColor3 = "AText" })
    self.HeadTitle = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(50, 14),
        Size = UDim2.new(1, -90, 0, 32),
        Text = "",
        TextSize = 30,
        FontFace = S.TitleItalic,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 2,
        Parent = ph,
    }), { TextColor3 = "Text" })
    UI.Underline(ph, UDim2.fromOffset(22, 52), 2)
    self.HeadSub = Bind(Text({
        Name = "Description",
        Position = UDim2.fromOffset(0, 30),
        Size = UDim2.new(1, -120, 0, 18),
        Text = "",
        TextSize = 13,
        FontFace = F(W_MED),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 2,
        Parent = ph,
    }), { TextColor3 = "Sub" })

    self.Pages = New("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(0, 70),
        Size = UDim2.new(1, 0, 1, -70),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 2,
        Parent = content,
    })
end

-- the description sits to the right of the page title, on the line of the underline
-- (mockup: flex-end next to the title block, 14 + 8 px after it)
function Window:_placeHeadSub()
    local tw = TextWidth(self.HeadTitle.Text, self.Compact and 24 or 30, "title")
    local x = 48 + math.max(tw, 60) + 22
    self.HeadSub.Position = UDim2.fromOffset(x, self.Compact and 34 or 43)
    self.HeadSub.Size = UDim2.new(1, -x - 120, 0, 18)
end

---------------------------------------------------------------------
-- Layout: sizes everything for the current screen; re-runs when the screen size changes
---------------------------------------------------------------------
function Window:_applyLayout(animated)
    local S = self.S
    local base, scale, compact = self:_metrics()
    local changed = compact ~= self.Compact
    self.Compact, self.Base = compact, base
    local sideW = compact and 60 or S.SideW
    local headH = compact and 52 or S.HeadH

    if self.Visible and not self._animating then
        if animated then
            Tween(self.Holder, 0.4, { Size = UDim2.fromOffset(base.X, base.Y) })
            Tween(self.Scale, 0.4, { Scale = scale })
        else
            self.Holder.Size = UDim2.fromOffset(base.X, base.Y)
            self.Scale.Scale = scale
        end
    elseif not self._animating then
        self.Holder.Size = UDim2.fromOffset(base.X, base.Y)
        self.Scale.Scale = scale
    end

    -- header
    self.Head.Size = UDim2.new(1, 0, 0, headH)
    self.Logo.Position = UDim2.new(0, compact and 13 or 24, 0.5, 0)
    local tx = compact and 58 or 72
    self.TitleLabel.TextSize = Fonts.Px(compact and 17 or 21, self.TitleLabel.FontFace)
    -- the box is the drawn line height (CSS 21 px with line-height 1 sits 3 px inside it)
    self.TitleLabel.Position = UDim2.fromOffset(tx, compact and 7 or 10)
    self.TitleLabel.Size = UDim2.new(1, -tx - (compact and 110 or 290), 0, compact and 22 or 27)
    self.SubLabel.Position = UDim2.fromOffset(tx, compact and 28 or 36)
    self.SubLabel.TextSize = Fonts.Px(compact and 11 or 12, self.SubLabel.FontFace)
    self.SubLabel.Size = UDim2.new(1, -tx - (compact and 110 or 290), 0, 15)
    self.Search.Size = compact and UDim2.fromOffset(34, 34) or UDim2.fromOffset(200, 34)
    self.Search.Position = UDim2.new(1, compact and -60 or -62, 0.5, 0)
    self.SearchText.Visible = not compact
    self.SearchChip.Visible = not compact
    self.HideButton.Position = UDim2.new(1, compact and -14 or -18, 0.5, 0)

    -- sidebar: numbered plates or an icon rail
    self.Side.Position = UDim2.fromOffset(0, headH)
    self.Side.Size = UDim2.new(0, sideW, 1, -headH)
    local keyH = (self.KeyCard and not compact) and 104 or 14
    self.TabList.Position = UDim2.fromOffset(0, compact and 10 or 18)
    self.TabList.Size = UDim2.new(1, 0, 1, -(compact and 10 or 18) - keyH)
    if self.KeyCard then
        self.KeyCard.Visible = not compact
    end

    -- content
    self.Content.Position = UDim2.fromOffset(sideW, headH)
    self.Content.Size = UDim2.new(1, -sideW, 1, -headH)
    local phH = compact and 60 or 72
    self.PageHead.Size = UDim2.new(1, 0, 0, phH)
    self.HeadTitle.TextSize = Fonts.Px(compact and 24 or 30, self.HeadTitle.FontFace)
    self.HeadTitle.Position = UDim2.fromOffset(48, compact and 12 or 17)
    self.PageNum.Position = UDim2.fromOffset(22, compact and 24 or 31)
    self.PageHead.Underline.Position = UDim2.fromOffset(22, compact and 45 or 56)
    self.Ghost.TextSize = Fonts.Px(compact and 70 or 92, self.Ghost.FontFace)
    self.Pages.Position = UDim2.fromOffset(0, phH)
    self.Pages.Size = UDim2.new(1, 0, 1, -phH)
    self:_placeHeadSub()

    for _, c in ipairs(self._columns) do
        c.Apply(compact)
    end
    if changed or self._tabsDirty then
        self._tabsDirty = false
        for _, t in ipairs(self.Tabs) do
            t:_layoutButton()
        end
    end
    self:_relayoutTabs()
    if self.Island then
        self.Island:Refresh()
    end
end

---------------------------------------------------------------------
-- Tabs list
---------------------------------------------------------------------
function Window:_relayoutTabs()
    local S = self.S
    local sorted = table.clone(self.Tabs)
    table.sort(sorted, function(a, b)
        return a.Order < b.Order
    end)
    local h = self.Compact and 44 or S.TabH
    local gap = self.Compact and 6 or S.TabGap
    local y = 0
    for i, t in ipairs(sorted) do
        t.Number = i
        t.TabButton.Position = UDim2.fromOffset(self.Compact and 8 or 0, y)
        t._y = y
        if t.IndexLabel then
            t.IndexLabel.Text = string.format("%02d", i)
        end
        y += h + gap
    end
    self.TabList.CanvasSize = UDim2.fromOffset(0, y)
    self:_moveIndicator(false)
    if self.Current then
        local n = string.format("%02d", self.Current.Number or 1)
        self.PageNum.Text = n
        self.Ghost.Text = n
    end
end

function Window:_moveIndicator(animated)
    local S, ind, cur = self.S, self.Indicator, self.Current
    if not cur then
        ind.BackgroundTransparency = 1
        return
    end
    local h = self.Compact and 44 or S.TabH
    local target = UDim2.fromOffset(0, cur._y or 0)
    ind.BackgroundTransparency = 0
    if animated then
        Tween(ind, 0.35, { Position = target, Size = UDim2.new(1, 0, 0, h) }, Enum.EasingStyle.Quint)
    else
        ind.Position = target
        ind.Size = UDim2.new(1, 0, 0, h)
    end
end

function Window:SelectTab(tab)
    if type(tab) == "string" then
        for _, t in ipairs(self.Tabs) do
            if t.Name == tab then
                tab = t
                break
            end
        end
    end
    if type(tab) ~= "table" or self.Current == tab then
        return
    end
    local prev = self.Current
    self.Current = tab
    self:_closeMenu()
    for _, t in ipairs(self.Tabs) do
        t.Page.Visible = t == tab
        t:_paint()
    end
    self:_moveIndicator(prev ~= nil)

    local title = string.upper(tab.Name)
    local n = string.format("%02d", tab.Number or 1)
    self.HeadTitle.Text = title
    self.PageNum.Text = n
    self.Ghost.Text = n
    self.HeadSub.Text = tab.Description or ""
    self:_placeHeadSub()
    if prev then
        UI.Scramble(self.HeadTitle, title, 0.36)
        tab.Page.Position = UDim2.fromOffset(18, 0)
        Tween(tab.Page, 0.45, { Position = UDim2.fromOffset(0, 0) })
        UI.Pop(tab.Page)
    end
end

---------------------------------------------------------------------
-- Show / hide
---------------------------------------------------------------------
function Window:_islandCenter()
    local isl = self.Island
    local h = isl and isl.Root.Size.Y.Offset or 44
    local x = isl and isl.X or 0
    return UDim2.new(0.5, x, 0, 14 + h / 2)
end

function Window:_blur(on)
    if on then
        if not self.BlurFx or not self.BlurFx.Parent then
            self.BlurFx = New("BlurEffect", { Name = "SlimeUIBlur", Size = 0, Parent = Lighting })
        end
        Tween(self.BlurFx, 0.45, { Size = 10 })
    elseif self.BlurFx then
        Tween(self.BlurFx, 0.3, { Size = 0 })
    end
end

function Window:SetVisible(v)
    v = v and true or false
    if v == self.Visible or self.Destroyed then
        return
    end
    self.Visible = v
    self:_closeMenu()
    if self.Cmd then
        self.Cmd:Close()
    end
    local Holder, Main = self.Holder, self.Main
    local _, s = self:_metrics()
    local useIsland = self.Island ~= nil and self.Island.Root.Visible
    self._animating = true
    local token = {}
    self._visToken = token
    local function done(after)
        task.delay(after, function()
            if self._visToken == token then
                self._animating = false
                if not self.Visible then
                    Holder.Visible = false
                end
                self:_applyLayout(false)
            end
        end)
    end
    if v then
        self:_blur(self.BlurEnabled)
        local back = self._restore or UDim2.fromScale(0.5, 0.5)
        Holder.Size = UDim2.fromOffset(self.Base.X, self.Base.Y)
        Holder.Visible = true
        if useIsland and self._collapsed then
            local isl = self.Island
            isl:Gulp()
            Holder.Position = self:_islandCenter()
            -- CRT on: a line leaves the island, widens, then opens up
            local iw = isl.Root.Size.X.Offset
            self.Scale.Scale = s
            Holder.Size = UDim2.fromOffset(iw / s, 3 / s)
            Main.GroupTransparency = 0.5
            self.Flash.BackgroundTransparency = 0
            Tween(Holder, 0.3, { Position = back, Size = UDim2.fromOffset(self.Base.X, 3 / s) }, Enum.EasingStyle.Quint)
            task.delay(0.3, function()
                if self._visToken == token then
                    Tween(Holder, 0.34, { Size = UDim2.fromOffset(self.Base.X, self.Base.Y) }, Enum.EasingStyle.Quint)
                    Tween(Main, 0.3, { GroupTransparency = 0 })
                    Tween(self.Flash, 0.35, { BackgroundTransparency = 1 })
                end
            end)
            done(0.7)
        else
            Holder.Position = back
            if self._introShow then
                -- the intro already placed and is animating the window
                self._introShow = nil
                Main.GroupTransparency = 0
                done(0.1)
            else
                self.Scale.Scale = s * 0.96
                Tween(self.Scale, 0.45, { Scale = s }, Enum.EasingStyle.Quint)
                Tween(Main, 0.3, { GroupTransparency = 0 })
                done(0.5)
            end
        end
        self._collapsed = false
        if self.Island then
            self.Island:Refresh()
        end
    else
        self:_blur(false)
        self._restore = Holder.Position
        if useIsland then
            self._collapsed = true
            local isl = self.Island
            local target = self:_islandCenter()
            -- CRT off: squash to a bright line, then the line flies into the island
            self.Flash.BackgroundTransparency = 1
            Tween(self.Flash, 0.16, { BackgroundTransparency = 0 })
            Tween(Holder, 0.22, { Size = UDim2.fromOffset(self.Base.X, 3 / s) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween(Main, 0.22, { GroupTransparency = 0.5 })
            task.delay(0.22, function()
                if self._visToken ~= token then
                    return
                end
                Tween(Holder, 0.36, { Position = target, Size = UDim2.fromOffset(isl.Root.Size.X.Offset / s, 2 / s) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
                Tween(Main, 0.25, { GroupTransparency = 1 })
                task.delay(0.26, function()
                    Tween(self.Flash, 0.12, { BackgroundTransparency = 1 })
                end)
            end)
            task.delay(0.55, function()
                if self._visToken == token then
                    isl:Gulp()
                    isl:Refresh()
                end
            end)
            done(0.62)
        else
            self._collapsed = self.Island ~= nil
            Tween(self.Scale, 0.22, { Scale = s * 0.93 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween(Main, 0.22, { GroupTransparency = 1 })
            done(0.25)
        end
        if self.Island then
            self.Island:Refresh()
        end
    end
end

function Window:Toggle()
    self:SetVisible(not self.Visible)
end

function Window:_hideToIsland()
    self:SetVisible(false)
    if not self._hintShown and self.IslandNotify then
        self._hintShown = true
        local how = self.Island and "Click the island at the top" or "Use the floating button"
        if self.ToggleKey then
            how = how .. " or press " .. self.ToggleKey.Name
        end
        self:Notify({ Title = self.Title .. " is hidden", Content = how .. " to open it again.", Icon = "eye-off", Duration = 4 })
    end
end

function Window:SetScale(s)
    self.UserScale = math.clamp(tonumber(s) or 1, 0.5, 1.5)
    self:_applyLayout(true)
end

function Window:SetBlur(on)
    self.BlurEnabled = on and true or false
    if self.Visible then
        self:_blur(self.BlurEnabled)
    end
end

function Window:Zoom(on)
    if on == nil then
        on = not self.Zoomed
    end
    self.Zoomed = on
    self:_applyLayout(true)
end

-- Accent palette: Slime / Sakura / Blaze
function Window:SetPalette(name)
    name = Theme.PaletteName(name)
    if not name then
        return false
    end
    Theme.Build(name)
    self.Palette = name
    Repaint(true)
    self:_saveLook()
    return true
end

function Window:_saveLook()
    if typeof(writefile) == "function" then
        WriteJSON(SlimeUI.Folder .. "/look.json", { Palette = self.Palette, IslandNotes = self.IslandNotify })
    end
end

-- How many feature toggles are on (Settings toggles and sub-options do not count)
function Window:_runningCount(tab)
    local n = 0
    for _, t in ipairs(self._toggles) do
        if t.Api.Value and not t.Tab.IsSettings and not t.Sub and (tab == nil or t.Tab == tab) then
            n += 1
        end
    end
    return n
end

-- something was switched on or off: counts on plates, sections and the island
function Window:_countsChanged()
    for _, t in ipairs(self.Tabs) do
        if t._paintCount then
            t:_paintCount()
        end
        for _, sec in ipairs(t.Sections) do
            if sec._paintCount then
                sec:_paintCount()
            end
        end
    end
    if self.Island then
        self.Island:Refresh()
    end
    for _, fn in ipairs(self._countHooks or {}) do
        task.spawn(pcall, fn)
    end
end

function Window:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self:_closeMenu()
    for _, c in ipairs(self._conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    table.clear(self._conns)
    if self.BlurFx then
        local fx = self.BlurFx
        Tween(fx, 0.25, { Size = 0 })
        task.delay(0.3, function()
            fx:Destroy()
        end)
    end
    Tween(self.Main, 0.25, { GroupTransparency = 1 })
    Tween(self.Scale, 0.25, { Scale = self.Scale.Scale * 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    local gui = self.Gui
    task.delay(0.3, function()
        gui:Destroy()
    end)
    if env.__SlimeUIWindow == self then
        env.__SlimeUIWindow = nil
    end
end

-- >>> Elements.lua
---------------------------------------------------------------------
-- Tabs, sections and elements (sizes and colours follow the game HUD mockups)
---------------------------------------------------------------------
local ElementNames = { "Toggle", "Slider", "Button", "Dropdown", "Segmented", "Keybind", "Input", "Label", "Paragraph", "KeyStatus" }

function Window:Tab(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Icon = b, Description = c }
    local S = self.S
    self._tabN = (self._tabN or 0) + 1
    local t = setmetatable({
        Window = self,
        Name = o.Name or ("Tab " .. self._tabN),
        Icon = o.Icon,
        Description = o.Description or "",
        Order = o.Order or o._order or self._tabN,
        IsSettings = o._settings == true,
        -- sections go in two columns unless the tab (or the window) asks for one
        OneColumn = (o.Columns or self.Opts.Columns) == 1,
        Index = self._tabN,
        Number = self._tabN,
        Sections = {},
        Elements = {},
    }, Tab)

    local btn = New("TextButton", {
        Name = "Tab",
        Size = UDim2.fromOffset(182, S.TabH),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 4,
        Parent = self.TabList,
    }, { Corner(S.R.Tab) })
    Bind(btn, { BackgroundColor3 = "Plate" })
    UI.Shape(btn, "plate", { S = 14 })
    t.IndexLabel = Text({
        Name = "Index",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 16, 0.5, 0),
        Size = UDim2.fromOffset(20, 14),
        Text = string.format("%02d", t.Index),
        TextSize = 11,
        FontFace = S.Mono,
        ZIndex = 5,
        Parent = btn,
    })
    local iconBox = New("Frame", {
        Name = "Icon",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = btn,
    })
    t.IconScale = New("UIScale", { Parent = iconBox })
    local img = GetIcon(o.Icon)
    if img then
        t.Glyph = New("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = img,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 5,
            Parent = iconBox,
        })
    else
        t.Glyph = Text({
            Size = UDim2.fromScale(1, 1),
            Text = string.upper(string.sub(t.Name, 1, 1)),
            TextSize = 15,
            FontFace = S.Title,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 5,
            Parent = iconBox,
        })
    end
    t.NameLabel = Text({
        Name = "Name",
        Position = UDim2.fromOffset(68, 0),
        Size = UDim2.new(1, -86, 1, 0),
        Text = string.upper(t.Name),
        Tracking = 0.08,
        TextSize = 15,
        FontFace = S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
        Parent = btn,
    })
    t.CountLabel = Text({
        Name = "Count",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(44, 14),
        Text = "",
        TextSize = 11,
        FontFace = S.MonoBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        Visible = false,
        ZIndex = 5,
        Parent = btn,
    })
    t.TabButton, t.IconBox = btn, iconBox

    t.Page = New("ScrollingFrame", {
        Name = "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageTransparency = 0.4,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false,
        ZIndex = 2,
        Parent = self.Pages,
    }, { List(14), Pad(4, 22, 22, 22) })
    Bind(t.Page, { ScrollBarImageColor3 = "Track" })

    local function baseX()
        return self.Compact and 8 or 0
    end
    self:_on(btn.MouseEnter, function()
        if self.Current ~= t then
            Tween(btn, 0.2, { Position = UDim2.fromOffset(baseX() + (self.Compact and 0 or 5), t._y or 0), BackgroundColor3 = Theme.T.PlateHover })
        end
        Tween(t.IconScale, 0.3, { Scale = 1.12 }, Enum.EasingStyle.Back)
    end)
    self:_on(btn.MouseLeave, function()
        Tween(btn, 0.25, { Position = UDim2.fromOffset(baseX(), t._y or 0), BackgroundColor3 = Theme.T.Plate })
        Tween(t.IconScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    self:_on(btn.MouseButton1Click, function()
        btn.Position = UDim2.fromOffset(baseX(), t._y or 0)
        btn.BackgroundColor3 = Theme.T.Plate
        self:SelectTab(t)
    end)

    table.insert(self.Tabs, t)
    if not t.IsSettings then
        table.insert(self._cmds, {
            Title = "Open " .. t.Name,
            Group = "Tab",
            Rank = 3,
            Run = function()
                if not self.Visible then
                    self:SetVisible(true)
                end
                self:SelectTab(t)
            end,
        })
    end
    t:_layoutButton()
    Hook(function()
        t:_paint()
    end)
    self:_relayoutTabs()
    if not self.Current and not t.IsSettings then
        self:SelectTab(t)
    end
    return t
end
Window.AddTab = Window.Tab

function Tab:_layoutButton()
    local W = self.Window
    local compact = W.Compact
    if compact then
        self.TabButton.Size = UDim2.fromOffset(44, 44)
        self.IconBox.AnchorPoint = Vector2.new(0.5, 0.5)
        self.IconBox.Position = UDim2.fromScale(0.5, 0.5)
    else
        self.TabButton.Size = UDim2.fromOffset(182, W.S.TabH)
        self.IconBox.AnchorPoint = Vector2.new(0, 0.5)
        self.IconBox.Position = UDim2.new(0, 42, 0.5, 0)
    end
    self.NameLabel.Visible = not compact
    self.IndexLabel.Visible = not compact
    self:_paintCount()
end

function Tab:_paint()
    local W, T = self.Window, Theme.T
    local on = W.Current == self
    local fg = on and T.Ink or T.Label
    self.TabButton.BackgroundTransparency = on and 1 or 0
    Tween(self.NameLabel, 0.25, { TextColor3 = fg })
    if self.Glyph:IsA("ImageLabel") then
        Tween(self.Glyph, 0.25, { ImageColor3 = fg })
    else
        self.Glyph.TextColor3 = fg
    end
    self.IndexLabel.TextColor3 = on and T.Ink or T.Sub
    self.IndexLabel.TextTransparency = on and 0.3 or 0
    self:_paintCount()
end

-- "3 ON" on the plate (feature toggles only)
function Tab:_paintCount()
    local W = self.Window
    local n = self.IsSettings and 0 or W:_runningCount(self)
    local on = W.Current == self
    self.CountLabel.Text = n .. " ON"
    self.CountLabel.Visible = n > 0 and not W.Compact
    self.CountLabel.TextColor3 = on and Theme.T.Ink or Theme.T.AText
end

function Tab:Select()
    self.Window:SelectTab(self)
end

function Tab:_next()
    self._n = (self._n or 0) + 1
    return self._n
end

-- Things added to a tab go into its page, or into a column (see Tab:Columns)
function Tab:_host()
    return self._column or self.Page
end

-- Section: a card with a header row (diamond, title, "x/n ON") and rows
-- opts = { Color = token or Color3 for the diamond, Chip = fixed text for the right chip }
function Tab:Section(name, opts)
    local S = Theme.Style
    if type(name) == "table" then
        opts, name = name, name.Name or name.Title
    end
    opts = opts or {}
    -- a section added straight to the tab goes into a pair of columns (the mockup's 2-column grid):
    -- the column that is shorter so far. Anything else added in between starts a new pair.
    if not self._column and not self.OneColumn and not opts.Full then
        local grid = self._grid
        if not grid or grid.Order ~= self._n then
            grid = { Cols = { self:Columns(2) }, Secs = { {}, {} } }
            self._grid = grid
        end
        local function load(i)
            local h = 0
            for _, s in ipairs(grid.Secs[i]) do
                h += (s.HasHead and 41 or 0) + 60 * #s.Rows + 14
            end
            return h
        end
        local pick = load(2) < load(1) and 2 or 1
        local sec = grid.Cols[pick]:Section(name, opts)
        table.insert(grid.Secs[pick], sec)
        grid.Order = self._n
        self._section = sec
        return sec
    end
    local sec = setmetatable({ Tab = self, Window = self.Window, Rows = {}, Name = name, _toggles = {} }, Section)
    local holder = New("Frame", {
        Name = "Section",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    local card = UI.Card(holder, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    List(0).Parent = card
    -- the last row has 14 px under it in the mockup, the others 12
    New("Frame", { Name = "End", Size = UDim2.new(1, 0, 0, 2), BackgroundTransparency = 1, LayoutOrder = 1e6, Parent = card })
    sec.Holder, sec.Card = holder, card
    table.insert(self.Sections, sec)
    if name and name ~= "" then
        local head = New("Frame", {
            Name = "Head",
            Size = UDim2.new(1, 0, 0, 42),
            BackgroundTransparency = 1,
            LayoutOrder = 0,
            Parent = card,
        })
        UI.Diamond(head, 8, opts.Color or (#self.Sections % 2 == 1 and "A" or "B"), { Position = UDim2.new(0, 16, 0.5, 2) })
        Bind(Text({
            Name = "Title",
            Position = UDim2.fromOffset(34, 4),
            Size = UDim2.new(1, -130, 1, -4),
            Text = string.upper(name),
            Tracking = 0.16,
            TextSize = 13,
            FontFace = S.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = head,
        }), { TextColor3 = "Heading" })
        local chip = New("Frame", {
            Name = "Count",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -16, 0.5, 2),
            Size = UDim2.fromOffset(0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            Visible = false,
            Parent = head,
        }, { Corner(2), Pad(0, 10, 0, 10) })
        Bind(chip, { BackgroundColor3 = "Chip" })
        UI.Shape(chip, "para")
        sec.CountText = Bind(Text({
            Size = UDim2.fromScale(0, 1),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = "",
            TextSize = 11,
            FontFace = S.MonoBold,
            Parent = chip,
        }), { TextColor3 = "AText" })
        sec.CountChip = chip
        sec.HasHead = true
        if opts.Chip then
            sec:SetChip(opts.Chip)
        end
    end
    self._section = sec
    return sec
end
Tab.AddSection = Tab.Section

-- Fixed text in the header chip (nil hides it again)
function Section:SetChip(text)
    self._chipText = text
    if self.CountChip then
        self.CountChip.Visible = text ~= nil
        self.CountText.Text = text and tostring(text) or ""
    end
end

function Section:_paintCount()
    if not self.CountChip or self._chipText then
        return
    end
    local n, on = #self._toggles, 0
    for _, api in ipairs(self._toggles) do
        if api.Value then
            on += 1
        end
    end
    self.CountChip.Visible = n > 0 and not self.Tab.IsSettings
    self.CountText.Text = on .. "/" .. n .. " ON"
end

function Tab:_current()
    if not self._section then
        self:Section(nil, { Full = true })
    end
    return self._section
end

for _, n in ipairs(ElementNames) do
    Tab[n] = function(self, ...)
        local s = self:_current()
        return s[n](s, ...)
    end
    Tab["Add" .. n] = Tab[n]
end
Tab.Textbox = Tab.Input
Tab.AddTextbox = Tab.Input

---------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------
-- o = { Name, Description, Height, Right (px kept free on the right), Top, Kind, SearchName, Auto }
-- In a toggle's options panel (sec.Sub) rows are 30 px: an uppercase label left, the control right.
local function Row(sec, o)
    local S = Theme.Style
    if sec.Sub then
        local row = New("Frame", {
            Name = o.Kind or "Row",
            Size = UDim2.new(1, 0, 0, o.Auto and 0 or 30),
            AutomaticSize = o.Auto and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            LayoutOrder = #sec.Rows + 1,
            Parent = sec.Card,
        })
        local nameL
        if o.Name then
            nameL = Bind(Text({
                Name = "Name",
                Size = UDim2.new(1, -(o.SubRight or o.Right or 120), 1, 0),
                Text = string.upper(o.Name),
                Tracking = 0.08,
                TextSize = 12,
                FontFace = F(W_SEMI),
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            }), { TextColor3 = "Label" })
        end
        local entry = { Row = row, Name = string.lower(o.SearchName or o.Name or "") }
        table.insert(sec.Rows, entry)
        if sec.Added then
            sec.Added()
        end
        return row, nameL, nil, 0
    end
    local px = 16
    local desc = o.Description
    local h = o.Height or (desc and 60 or 48)
    local row = New("Frame", {
        Name = o.Kind or "Row",
        Size = UDim2.new(1, 0, 0, o.Auto and 0 or h),
        AutomaticSize = o.Auto and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
        BackgroundTransparency = 1,
        LayoutOrder = #sec.Rows + 1,
        Parent = sec.Card,
    })
    local sep = New("Frame", {
        Name = "Sep",
        Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0,
        Visible = sec.HasHead == true or #sec.Rows > 0,
        Parent = row,
    })
    Bind(sep, { BackgroundColor3 = "RowLine" })
    local nameL, descL
    if o.Name then
        local top = o.Top or (desc and 12 or 0)
        nameL = Bind(Text({
            Name = "Name",
            Position = UDim2.fromOffset(px, top),
            Size = UDim2.new(1, -px - (o.Right or 120), 0, (desc or o.Top) and 19 or h),
            Text = o.Name,
            TextSize = 15,
            FontFace = F(W_BOLD),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = row,
        }), { TextColor3 = "Text" })
        if desc then
            descL = Bind(Text({
                Name = "Desc",
                Position = UDim2.fromOffset(px, top + 21),
                Size = UDim2.new(1, -px - (o.Right or 120), 0, 16),
                Text = desc,
                TextSize = 12.5,
                FontFace = F(W_MED),
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            }), { TextColor3 = "Sub" })
        end
    end
    local entry = { Row = row, Sep = sep, Name = string.lower(o.SearchName or o.Name or "") }
    table.insert(sec.Rows, entry)
    table.insert(sec.Tab.Elements, entry)
    return row, nameL, descL, px
end
UI.Row = Row

local function Flag(o, api, value)
    if o.Flag then
        SlimeUI.Flags[o.Flag] = value
        SlimeUI.Options[o.Flag] = api
    end
end

local function SetFlag(o, value)
    if o.Flag then
        SlimeUI.Flags[o.Flag] = value
    end
end

---------------------------------------------------------------------
-- Toggle: 58x24 ON / OFF switch. Options added to it (api:Slider(...), api:Dropdown(...), ...)
-- go in a panel under the row that opens when the toggle turns on.
---------------------------------------------------------------------
local SubNames = { "Toggle", "Slider", "Dropdown", "Segmented", "Keybind", "Input", "Button", "Label" }

function Section:Toggle(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Default = b, Callback = c }
    local W, sec = self.Window, self
    local sub = self.Sub
    local row, nameL, descL, px = Row(self, {
        Name = o.Name,
        Description = (not sub) and o.Description or nil,
        Right = 84,
        SubRight = 60,
        Kind = "Toggle",
    })
    local baseH = sub and 30 or row.Size.Y.Offset
    local hit = New("TextButton", { Name = "Hit", Size = UDim2.new(1, 0, 0, baseH), BackgroundTransparency = 1, Text = "", Parent = row })
    local sw = UI.Switch(sub and {
        Parent = row,
        Position = UDim2.new(1, 0, 0, baseH / 2),
        W = 42, H = 20, KW = 18, KH = 14,
        Labels = false,
    } or {
        Parent = row,
        Position = UDim2.new(1, -px, 0, baseH / 2),
    })
    local state = o.Default == true
    local api = { Type = "Toggle", Value = state, Switch = sw.Frame }

    -- options panel (made when the first option is added)
    local panel, opts, panelH, opened = nil, nil, 0, false
    local chev
    local function setOpen(v, animated)
        if not panel then
            return
        end
        opened = v
        local h = baseH + (v and (panelH + 11) or 0)
        if animated then
            Tween(row, 0.32, { Size = UDim2.new(1, 0, 0, h) }, Enum.EasingStyle.Quint)
            Tween(chev, 0.3, { Rotation = v and 180 or 0 })
        else
            row.Size = UDim2.new(1, 0, 0, h)
            chev.Rotation = v and 180 or 0
        end
    end
    local function ensurePanel()
        if panel then
            return
        end
        row.ClipsDescendants = true
        local cb = New("TextButton", {
            Name = "Expand",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -px - 66, 0, baseH / 2),
            Size = UDim2.fromOffset(30, 30),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 2,
            Parent = row,
        }, { Corner(2) })
        Bind(cb, { BackgroundColor3 = "Hover" })
        UI.Shape(cb, "cut")
        chev = Bind(Icon("chevron-down", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(15, 15),
            ZIndex = 3,
            Parent = cb,
        }), { ImageColor3 = "Sub" })
        UI.Hover(cb, cb, 1, 0)
        W:_on(cb.MouseButton1Click, function()
            setOpen(not opened, true)
        end)
        for _, l in ipairs({ nameL, descL }) do
            if l then
                l.Size = UDim2.new(1, -px - 84 - 40, 0, l.Size.Y.Offset)
            end
        end
        panel = New("CanvasGroup", {
            Name = "Options",
            Position = UDim2.fromOffset(px, baseH - 1),
            Size = UDim2.new(1, -px * 2, 0, 0),
            GroupTransparency = state and 0 or 0.55,
            Parent = row,
        }, { Corner(2) })
        Bind(panel, { BackgroundColor3 = "Inset" })
        UI.Shape(panel, "cut")
        opts = New("Frame", {
            Name = "List",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Parent = panel,
        }, { List(6), Pad(8, 12, 8, 12) })
        api.Options = setmetatable({ Tab = sec.Tab, Window = W, Rows = {}, Card = opts, Sub = true, _toggles = {} }, Section)
        api.Options.Added = function()
            local n = #api.Options.Rows
            panelH = 16 + n * 30 + math.max(0, n - 1) * 6
            panel.Size = UDim2.new(1, -px * 2, 0, panelH)
            if opened then
                setOpen(true, false)
            end
        end
        if state then
            opened = true
        end
    end
    for _, n in ipairs(SubNames) do
        api[n] = function(_, ...)
            ensurePanel()
            local r = api.Options[n](api.Options, ...)
            setOpen(opened, false)
            return r
        end
    end

    function api:Set(v, silent)
        state = v and true or false
        api.Value = state
        SetFlag(o, state)
        sw.Paint(state, true)
        if panel then
            Tween(panel, 0.25, { GroupTransparency = state and 0 or 0.55 })
            setOpen(state, true)
        end
        if not sub then
            sec:_paintCount()
            W:_countsChanged()
        end
        if not silent and o.Callback then
            task.spawn(o.Callback, state)
        end
    end
    local function flip()
        api:Set(not state)
        if not sub then
            W:_feature(sec.Tab, o, state)
        end
    end
    W:_on(sw.Frame.MouseButton1Click, flip)
    W:_on(hit.MouseButton1Click, flip)
    sw.Paint(state, false)
    Flag(o, api, state)
    table.insert(W._toggles, { Api = api, Tab = self.Tab, Sub = sub, Opts = o })
    table.insert(self._toggles, api)
    if not sub then
        self:_paintCount()
        if self.Tab._paintCount then
            self.Tab:_paintCount()
        end
    end
    if not self.Tab.IsSettings and not sub then
        table.insert(W._cmds, {
            Title = o.Name or "Toggle",
            Group = "Toggle",
            Rank = 1,
            Right = function()
                return api.Value and "On" or "Off"
            end,
            Hot = function()
                return api.Value
            end,
            Run = flip,
        })
    end
    return api
end

---------------------------------------------------------------------
-- Slider: a row of cells and the value (type in it to set an exact number)
---------------------------------------------------------------------
function Section:Slider(a, b, c, d, e)
    local o = type(a) == "table" and a or { Name = a, Min = b, Max = c, Default = d, Callback = e }
    local S, W = Theme.Style, self.Window
    local sub = self.Sub
    local min, max = tonumber(o.Min) or 0, tonumber(o.Max) or 100
    if max < min then
        min, max = max, min
    end
    local inc = tonumber(o.Increment) or 1
    if inc <= 0 then
        inc = 1
    end
    local decimals = 0
    local dot = string.find(tostring(inc), ".", 1, true)
    if dot then
        decimals = #tostring(inc) - dot
    end
    local value = math.clamp(tonumber(o.Default) or min, min, max)
    local suffix = Trim(o.Suffix or "")
    local n, cw, ch, gap, vw, vgap = 10, 10, 16, 2, 44, 10
    if sub then
        cw, ch, vgap = 9, 12, 9
        vw = suffix == "" and 26 or math.max(34, TextWidth(tostring(max) .. " " .. suffix, 12, "mono") + 4)
    end
    local cellsW = n * cw + (n - 1) * gap
    local right = cellsW + vgap + vw
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = right + 12, SubRight = right + 8, Kind = "Slider" })
    local box = New("TextBox", {
        Name = "Box",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(vw, 22),
        BackgroundTransparency = 1,
        Text = "",
        TextSize = 12,
        FontFace = S.MonoBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        ClearTextOnFocus = false,
        Parent = row,
    })
    Bind(box, { TextColor3 = "Text" })
    local holder, cells = UI.Cells(row, n, cw, ch, gap, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px - vw - vgap, 0.5, 0),
    })
    local hit = New("TextButton", {
        Name = "Hit",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 12, 1, 14),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 3,
        Parent = holder,
    })

    local api = { Type = "Slider" }
    local function fmt(v)
        return string.format("%." .. decimals .. "f", v)
    end
    local function render()
        local alpha = (max > min) and (value - min) / (max - min) or 0
        local T = Theme.T
        UI.PaintCells(cells, alpha, T.A, T.Track, T.B)
        local sp = suffix == "" and "" or ((string.sub(suffix, 1, 1) == "%" and "" or " ") .. suffix)
        box.Text = fmt(value) .. sp
    end
    Hook(function()
        render()
    end)
    function api:Set(v, silent)
        v = tonumber(v) or value
        v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
        v = tonumber(fmt(v))
        local changed = v ~= value
        value = v
        api.Value = v
        SetFlag(o, v)
        render()
        if changed and not silent and o.Callback then
            task.spawn(o.Callback, v)
        end
    end
    local sliding = false
    local function fromX(x)
        local alpha = math.clamp((x - holder.AbsolutePosition.X) / math.max(1, holder.AbsoluteSize.X), 0, 1)
        api:Set(min + (max - min) * alpha)
    end
    W:_on(hit.InputBegan, function(input)
        if not IsClick(input) then
            return
        end
        sliding = true
        self.Tab.Page.ScrollingEnabled = false
        fromX(input.Position.X)
        local cn
        cn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                cn:Disconnect()
                sliding = false
                self.Tab.Page.ScrollingEnabled = true
            end
        end)
    end)
    W:_on(UserInputService.InputChanged, function(input)
        if sliding and IsMove(input) then
            fromX(input.Position.X)
        end
    end)
    W:_on(box.FocusLost, function()
        local num = tonumber((string.gsub(box.Text, "[^%d%.%-]", "")))
        if num then
            api:Set(num)
        else
            render()
        end
    end)
    api.Value = value
    render()
    Flag(o, api, value)
    return api
end

---------------------------------------------------------------------
-- Button: Default = dark plate, Primary = accent gradient, Danger = red
---------------------------------------------------------------------
function Section:Button(a, b)
    local o = type(a) == "table" and a or { Name = a, Callback = b }
    local S, W = Theme.Style, self.Window
    local sub = self.Sub
    local kind = o.Style or (o.Primary and "Primary") or (o.Danger and "Danger") or "Default"
    -- the name and description get all the room the button does not use
    local reserve = TextWidth(string.upper(o.ButtonText or "Run"), 12, "title", 0.12) + (o.ButtonIcon and 21 or 0) + (sub and 24 or 32) + 14
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = reserve, SubRight = reserve, Kind = "Button" })
    local btn = New("TextButton", {
        Name = "Button",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(0, sub and 26 or 32),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.R.Button), Pad(0, sub and 12 or 16, 0, sub and 12 or 16) })
    UI.Shape(btn, "cut")
    local inner = New("Frame", {
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Parent = btn,
    }, { List(7, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    local icon = Icon(o.ButtonIcon or "", {
        Size = UDim2.fromOffset(14, 14),
        Visible = o.ButtonIcon ~= nil and GetIcon(o.ButtonIcon) ~= nil,
        LayoutOrder = 1,
        Parent = inner,
    })
    local label = Text({
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = string.upper(o.ButtonText or "Run"),
        Tracking = 0.12,
        TextSize = 12,
        FontFace = S.Title,
        LayoutOrder = 2,
        Parent = inner,
    })
    local grad = New("UIGradient", { Enabled = kind == "Primary", Parent = btn })
    local base
    Hook(function(T)
        grad.Color = ColorSequence.new(T.A, T.B)
        local fg
        if kind == "Primary" then
            base, fg = WHITE, T.Ink
        elseif kind == "Danger" then
            base, fg = T.Danger, T.DangerText
        else
            base, fg = T.Button, T.Label
        end
        btn.BackgroundColor3 = base
        label.TextColor3 = fg
        icon.ImageColor3 = fg
    end)
    UI.Press(btn)
    W:_on(btn.MouseEnter, function()
        if kind == "Default" then
            Tween(btn, 0.15, { BackgroundColor3 = Theme.T.Hover })
        else
            Tween(btn, 0.15, { BackgroundTransparency = 0.12 })
        end
    end)
    W:_on(btn.MouseLeave, function()
        Tween(btn, 0.2, { BackgroundColor3 = base, BackgroundTransparency = 0 })
    end)
    W:_on(btn.MouseButton1Click, function()
        if o.Callback then
            task.spawn(o.Callback)
        end
    end)
    if not self.Tab.IsSettings and not sub then
        table.insert(W._cmds, {
            Title = o.Name or "Button",
            Group = self.Tab.Name,
            Rank = 2,
            Right = function()
                return o.ButtonText or "Run"
            end,
            Run = function()
                if o.Callback then
                    o.Callback()
                end
            end,
        })
    end
    return {
        Type = "Button",
        Button = btn,
        SetText = function(_, t)
            Track(label, string.upper(tostring(t)))
        end,
    }
end

---------------------------------------------------------------------
-- Popup menu (dropdowns)
---------------------------------------------------------------------
function Window:_closeMenu()
    local m = self._menu
    if not m then
        return
    end
    self._menu = nil
    if m.OnClose then
        m.OnClose()
    end
    Tween(m.Scale, 0.12, { Scale = 0.96 })
    Tween(m.Menu, 0.12, { GroupTransparency = 1 })
    m.Overlay.Active = false
    task.delay(0.14, function()
        m.Overlay:Destroy()
    end)
end

function Window:_openMenu(anchor, options, isSelected, onPick, onClose)
    self:_closeMenu()
    local S, T = self.S, Theme.T
    local overlay = New("TextButton", {
        Name = "MenuOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 60,
        Parent = self.Gui,
    })
    overlay.MouseButton1Click:Connect(function()
        self:_closeMenu()
    end)
    local itemH, pad = 32, 5
    local height = math.min(math.max(#options, 1) * (itemH + 2) + pad * 2, 260)
    local width = math.max(anchor.AbsoluteSize.X, 200)
    local rel = anchor.AbsolutePosition - self.Gui.AbsolutePosition
    local x = math.clamp(rel.X + anchor.AbsoluteSize.X - width, 8, math.max(8, self.Gui.AbsoluteSize.X - width - 8))
    local y = rel.Y + anchor.AbsoluteSize.Y + 6
    local up = y + height > self.Gui.AbsoluteSize.Y - 8
    if up then
        y = rel.Y - 6
    end
    local menu = New("CanvasGroup", {
        Name = "Menu",
        AnchorPoint = up and Vector2.new(0, 1) or Vector2.new(0, 0),
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = T.Menu,
        GroupTransparency = 1,
        Active = true,
        ZIndex = 61,
        Parent = overlay,
    }, { Corner(S.R.Menu) })
    Stroke(T.MenuLine, 0, 1, menu)
    UI.Shape(menu, "cut")
    local sc = New("UIScale", { Scale = 0.96, Parent = menu })
    Tween(sc, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
    Tween(menu, 0.18, { GroupTransparency = 0 })
    self._menu = { Overlay = overlay, Menu = menu, Scale = sc, OnClose = onClose }
    local scroll = New("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Sub,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 62,
        Parent = menu,
    }, { List(2), Pad(pad, pad, pad, pad) })
    if #options == 0 then
        Text({ Size = UDim2.new(1, 0, 0, itemH), Text = "No options", TextColor3 = T.Sub, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 63, Parent = scroll })
    end
    for i, opt in ipairs(options) do
        local item = New("TextButton", {
            Name = "Option",
            Size = UDim2.new(1, 0, 0, itemH),
            BackgroundColor3 = T.MenuSel,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = i,
            ZIndex = 63,
            Parent = scroll,
        }, { Corner(2) })
        local check = Icon("check", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            ImageColor3 = T.AText,
            ImageTransparency = isSelected(opt) and 0 or 1,
            ZIndex = 64,
            Parent = item,
        })
        local label = Text({
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -40, 1, 0),
            Text = tostring(opt),
            TextColor3 = isSelected(opt) and T.Text or T.Label,
            TextSize = 13,
            FontFace = F(W_SEMI),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 64,
            Parent = item,
        })
        item.MouseEnter:Connect(function()
            item.BackgroundTransparency = 0
        end)
        item.MouseLeave:Connect(function()
            item.BackgroundTransparency = 1
        end)
        item.MouseButton1Click:Connect(function()
            local close = onPick(opt)
            if close then
                self:_closeMenu()
            else
                local on = isSelected(opt)
                Tween(check, 0.15, { ImageTransparency = on and 0 or 1 })
                label.TextColor3 = on and T.Text or T.Label
            end
        end)
    end
end

---------------------------------------------------------------------
-- Dropdown
---------------------------------------------------------------------
function Section:Dropdown(a, b, c, d)
    local o = type(a) == "table" and a or { Name = a, Options = b, Default = c, Callback = d }
    local S, W = Theme.Style, self.Window
    local sub = self.Sub
    local options = o.Options or o.Values or {}
    local multi = o.Multi == true
    local value
    if multi then
        value = {}
        for _, v in ipairs(type(o.Default) == "table" and o.Default or {}) do
            value[v] = true
        end
    else
        value = o.Default
    end
    local bw = sub and 150 or 180
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 200, SubRight = bw + 10, Kind = "Dropdown" })
    local btn = New("TextButton", {
        Name = "Select",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(bw, sub and 28 or 32),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.R.Field) })
    Bind(btn, { BackgroundColor3 = "Control" })
    local edge = Bind(Stroke(WHITE, 1, 1, btn), { Color = "A" })
    UI.Shape(btn, "cut")
    local label = Bind(Text({
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -41, 1, 0),
        Text = "",
        TextSize = 13,
        FontFace = F(W_SEMI),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
        Parent = btn,
    }), { TextColor3 = "Text" })
    local chev = Bind(Icon("chevron-down", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -9, 0.5, 0),
        Size = UDim2.fromOffset(12, 12),
        ZIndex = 3,
        Parent = btn,
    }), { ImageColor3 = "Label" })
    UI.HoverColor(btn, btn, "Control", "Hover")
    UI.Press(btn, 0.97)

    local api = { Type = "Dropdown" }
    local function output()
        if multi then
            local list = {}
            for _, opt in ipairs(options) do
                if value[opt] then
                    table.insert(list, opt)
                end
            end
            return list
        end
        return value
    end
    local function display()
        if multi then
            local list = output()
            label.Text = #list == 0 and "None" or table.concat(list, ", ")
        else
            label.Text = value ~= nil and tostring(value) or "Select"
        end
        btn.Size = UDim2.fromOffset(math.clamp(TextWidth(label.Text, 13, "semi") + 41, sub and 64 or 96, bw), btn.Size.Y.Offset)
    end
    function api:Set(v, silent)
        if multi then
            value = {}
            for _, x in ipairs(type(v) == "table" and v or { v }) do
                value[x] = true
            end
        else
            value = v
        end
        api.Value = output()
        SetFlag(o, api.Value)
        display()
        if not silent and o.Callback then
            task.spawn(o.Callback, api.Value)
        end
    end
    function api:Refresh(newOptions, keep)
        options = newOptions or {}
        if not keep then
            api:Set(multi and {} or nil, true)
        end
        display()
    end
    W:_on(btn.MouseButton1Click, function()
        Tween(chev, 0.25, { Rotation = 180 })
        edge.Transparency = 0.3
        W:_openMenu(btn, options, function(opt)
            return multi and value[opt] == true or value == opt
        end, function(opt)
            if multi then
                value[opt] = not value[opt] or nil
                api:Set(output())
                return false
            end
            api:Set(opt)
            return true
        end, function()
            Tween(chev, 0.25, { Rotation = 0 })
            edge.Transparency = 1
        end)
    end)
    api.Value = output()
    display()
    Flag(o, api, api.Value)
    return api
end

---------------------------------------------------------------------
-- Segmented: a full-width bar with a sliding gradient pill;
-- in a toggle's options it is a row of small pills on the right
---------------------------------------------------------------------
function Section:Segmented(a, b, c, d)
    local o = type(a) == "table" and a or { Name = a, Options = b, Default = c, Callback = d }
    local S, W = Theme.Style, self.Window
    local options = o.Options or {}
    local value = table.find(options, o.Default) and o.Default or options[1]
    local api = { Type = "Segmented" }
    local buttons = {}
    local place, paint

    if self.Sub then
        local widths, total = {}, 0
        for i, opt in ipairs(options) do
            widths[i] = TextWidth(string.upper(tostring(opt)), 12, "title", 0.08) + 26
            total += widths[i] + (i > 1 and 3 or 0)
        end
        local row = Row(self, { Name = o.Name, SubRight = total + 8, Kind = "Segmented" })
        local x = 0
        for i = #options, 1, -1 do
            local opt = options[i]
            local b = New("TextButton", {
                Name = "Option",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -x, 0.5, 0),
                Size = UDim2.fromOffset(widths[i], 26),
                AutoButtonColor = false,
                Text = string.upper(tostring(opt)),
                Tracking = 0.08,
                TextSize = 12,
                FontFace = S.Title,
                ZIndex = 2,
                Parent = row,
            }, { Corner(2) })
            UI.Shape(b, "para")
            x += widths[i] + 3
            buttons[opt] = b
        end
        place = function() end
        paint = function()
            local T = Theme.T
            for opt, b in pairs(buttons) do
                local on = opt == value
                Tween(b, 0.2, { BackgroundColor3 = on and T.Text or T.Control, TextColor3 = on and T.Window or T.Label })
            end
        end
    else
        local barH = 34
        local h = (o.Description and 18 or 0) + 14 + 19 + 10 + barH + 14
        local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Height = h, Top = 13, Right = 20, Kind = "Segmented" })
        local bar = New("Frame", {
            Name = "Bar",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, px, 1, -14),
            Size = UDim2.new(1, -px * 2, 0, barH),
            Parent = row,
        }, { Corner(2) })
        Bind(bar, { BackgroundColor3 = "Inset" })
        Bind(Stroke(WHITE, 0, 1, bar), { Color = "CardLine" })
        UI.Shape(bar, "cut")
        local inset = 3
        local n = math.max(1, #options)
        local pill = New("Frame", {
            Name = "Pill",
            Position = UDim2.fromOffset(inset, inset),
            Size = UDim2.new(1 / n, -inset * 2 / n, 1, -inset * 2),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = bar,
        }, { Corner(2) })
        AccentGradient(pill, 0)
        UI.Shape(pill, "para", { H = barH - inset * 2 })
        for i, opt in ipairs(options) do
            local b = New("TextButton", {
                Name = "Option",
                Position = UDim2.new((i - 1) / n, 0, 0, 0),
                Size = UDim2.new(1 / n, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = string.upper(tostring(opt)),
                Tracking = 0.08,
                TextSize = 12,
                FontFace = S.Title,
                ZIndex = 2,
                Parent = bar,
            })
            buttons[opt] = b
        end
        place = function(animated)
            local idx = table.find(options, value) or 1
            local pos = UDim2.new((idx - 1) / n, inset + (idx - 1) * (-inset * 2 / n), 0, inset)
            if animated then
                Tween(pill, 0.4, { Position = pos }, Enum.EasingStyle.Quint)
            else
                pill.Position = pos
            end
        end
        paint = function()
            local T = Theme.T
            for opt, b in pairs(buttons) do
                Tween(b, 0.25, { TextColor3 = opt == value and T.Ink or T.Label })
            end
        end
    end
    for opt, b in pairs(buttons) do
        W:_on(b.MouseButton1Click, function()
            if value ~= opt then
                api:Set(opt)
            end
        end)
    end
    function api:Set(v, silent)
        if not table.find(options, v) then
            return
        end
        value = v
        api.Value = v
        SetFlag(o, v)
        place(true)
        paint()
        if not silent and o.Callback then
            task.spawn(o.Callback, v)
        end
    end
    Hook(function()
        paint()
    end)
    api.Value = value
    place(false)
    paint()
    Flag(o, api, value)
    return api
end

---------------------------------------------------------------------
-- Keybind: a key chip; click it and press a key to change it
---------------------------------------------------------------------
function Section:Keybind(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Default = b, Callback = c }
    local S, W = Theme.Style, self.Window
    local key = o.Default
    if type(key) == "string" then
        key = Enum.KeyCode[key]
    end
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 140, SubRight = 110, Kind = "Keybind" })
    local chip = New("TextButton", {
        Name = "Key",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(0, self.Sub and 24 or 28),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.R.Chip), Pad(0, 12, 0, 12) })
    Bind(chip, { BackgroundColor3 = "Control" })
    New("UISizeConstraint", { MinSize = Vector2.new(self.Sub and 0 or 112, 0), Parent = chip })
    local edge = Stroke(Theme.T.Track, 0, 1, chip)
    UI.Shape(chip, "cut")
    local label = Bind(Text({
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = "",
        Tracking = 0.06,
        TextSize = 12,
        FontFace = S.MonoBold,
        ZIndex = 3,
        Parent = chip,
    }), { TextColor3 = "Text" })
    UI.Press(chip)
    local api = { Type = "Keybind" }
    local function display()
        -- "RightShift" -> "RIGHT SHIFT"
        Track(label, key and string.upper((string.gsub(key.Name, "(%l)(%u)", "%1 %2"))) or "NONE")
    end
    function api:Set(k, silent)
        if type(k) == "string" then
            k = Enum.KeyCode[k]
        end
        key = k
        api.Value = k
        SetFlag(o, k)
        display()
        if not silent and o.Changed then
            task.spawn(o.Changed, k)
        end
    end
    W:_on(chip.MouseButton1Click, function()
        if W._binding then
            return
        end
        W._binding = true
        Track(label, "PRESS A KEY")
        edge.Color, edge.Transparency = Theme.T.A, 0
        local cn
        cn = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            cn:Disconnect()
            edge.Color, edge.Transparency = Theme.T.Track, 0
            if input.KeyCode == Enum.KeyCode.Escape then
                display()
            elseif input.KeyCode == Enum.KeyCode.Backspace then
                api:Set(nil)
            else
                api:Set(input.KeyCode)
            end
            task.defer(function()
                W._binding = false
            end)
        end)
    end)
    W:_on(UserInputService.InputBegan, function(input, gpe)
        if gpe or W._binding then
            return
        end
        if key and input.KeyCode == key and o.Callback then
            task.spawn(o.Callback)
        end
    end)
    api.Value = key
    display()
    Flag(o, api, key)
    return api
end

---------------------------------------------------------------------
-- Input: a text field on the right
---------------------------------------------------------------------
function Section:Input(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Placeholder = b, Callback = c }
    local S, W = Theme.Style, self.Window
    local sub = self.Sub
    -- rows sit in half-width columns: the field leaves the name and description about 170 px
    local bw = 150
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = bw + 14, SubRight = bw + 10, Kind = "Input" })
    local box = New("TextBox", {
        Name = "Box",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(bw, sub and 28 or 32),
        Text = tostring(o.Default or ""),
        PlaceholderText = o.Placeholder or "",
        TextSize = 13,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = o.ClearOnFocus == true,
        ClipsDescendants = true,
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.R.Field), Pad(0, 12, 0, 12) })
    Bind(box, { BackgroundColor3 = "Field", TextColor3 = "Text", PlaceholderColor3 = "Faint" })
    local edge = Bind(Stroke(WHITE, 0, 1, box), { Color = "FieldLine" })
    UI.Shape(box, "cut")
    local api = { Type = "Input", Value = box.Text, Box = box }
    function api:Set(t, silent)
        box.Text = tostring(t or "")
        api.Value = box.Text
        SetFlag(o, api.Value)
        if not silent and o.Callback then
            task.spawn(o.Callback, api.Value)
        end
    end
    W:_on(box.Focused, function()
        Tween(edge, 0.15, { Color = Theme.T.A })
    end)
    W:_on(box.FocusLost, function(enter)
        Tween(edge, 0.25, { Color = Theme.T.FieldLine })
        local t = box.Text
        if o.Numeric then
            t = string.gsub(t, "[^%d%.%-]", "")
            box.Text = t
        end
        api.Value = t
        SetFlag(o, t)
        if o.Callback then
            task.spawn(o.Callback, t, enter)
        end
    end)
    if o.Numeric then
        W:_on(box:GetPropertyChangedSignal("Text"), function()
            local clean = string.gsub(box.Text, "[^%d%.%-]", "")
            if clean ~= box.Text then
                box.Text = clean
            end
        end)
    end
    Flag(o, api, api.Value)
    return api
end

---------------------------------------------------------------------
-- Label and Paragraph
---------------------------------------------------------------------
function Section:Label(a)
    local o = type(a) == "table" and a or { Text = a }
    local row, _, _, px = Row(self, { Auto = true, Kind = "Label", SearchName = o.Text })
    local label = Bind(Text({
        Name = "Text",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Text or ""),
        TextSize = 13,
        FontFace = F(W_MED),
        TextWrapped = true,
        Parent = row,
    }, { Pad(self.Sub and 6 or 13, px, self.Sub and 6 or 13, px) }), { TextColor3 = "Label" })
    return {
        Type = "Label",
        Label = label,
        Set = function(_, t)
            label.Text = tostring(t)
        end,
    }
end

function Section:Paragraph(a, b)
    local o = type(a) == "table" and a or { Title = a, Content = b }
    local row, _, _, px = Row(self, { Auto = true, Kind = "Paragraph", SearchName = o.Title })
    local box = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = row,
    }, { List(3), Pad(13, px, 14, px) })
    local title = Bind(Text({
        Name = "Title",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Title or ""),
        TextSize = 15,
        FontFace = F(W_BOLD),
        TextWrapped = true,
        LayoutOrder = 1,
        Parent = box,
    }), { TextColor3 = "Text" })
    local content = Bind(Text({
        Name = "Content",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Content or ""),
        TextSize = 13,
        FontFace = F(W_MED),
        TextWrapped = true,
        Visible = (o.Content or "") ~= "",
        LayoutOrder = 2,
        Parent = box,
    }), { TextColor3 = "Sub" })
    return {
        Type = "Paragraph",
        Set = function(_, t, c)
            if t ~= nil then
                title.Text = tostring(t)
            end
            if c ~= nil then
                content.Text = tostring(c)
                content.Visible = tostring(c) ~= ""
            end
        end,
    }
end

---------------------------------------------------------------------
-- KeyStatus: tier, time left, expiry, masked key and a copy button
---------------------------------------------------------------------
function Section:KeyStatus(o)
    o = o or {}
    local W = self.Window
    local info = o.Info or W.KeyInfo or SlimeUI.KeyInfo
    if type(info) ~= "table" or type(info.Key) ~= "string" then
        local empty = self:Label(o.EmptyText or "No key info: this script was started without the key system.")
        return { Type = "KeyStatus", Refresh = function() end, TimeLeft = function() return nil end, Label = empty }
    end
    local startedAt = os.time()
    local expiresAt = tonumber(info.ExpiresAt) or (tonumber(info.Remaining) and startedAt + tonumber(info.Remaining)) or nil
    local function mask(k)
        if #k <= 8 then
            return string.rep("•", #k)
        end
        return string.sub(k, 1, 4) .. string.rep("•", math.min(10, #k - 8)) .. string.sub(k, -4)
    end
    local function left(s)
        local d, h, m = math.floor(s / 86400), math.floor(s % 86400 / 3600), math.floor(s % 3600 / 60)
        if d > 0 then
            return d .. "d " .. h .. "h"
        elseif h > 0 then
            return h .. "h " .. m .. "m"
        end
        return math.max(1, m) .. "m"
    end
    self:Label("Type: " .. (info.Tier == "premium" and "Premium" or "Free"))
    local status = self:Label("Status: Active")
    local leftL = self:Label("Time left: …")
    self:Label("Expires: " .. (expiresAt and os.date("%Y-%m-%d %H:%M", expiresAt) or "Never (lifetime)"))
    if o.ShowKey ~= false then
        self:Label("Key: " .. mask(info.Key))
    end
    local api = { Type = "KeyStatus" }
    function api:TimeLeft()
        return expiresAt and math.max(0, expiresAt - os.time()) or nil
    end
    function api:Refresh()
        local s = api:TimeLeft()
        if not s then
            leftL:Set("Time left: Lifetime")
        elseif s <= 0 then
            status:Set("Status: Expired")
            leftL:Set("Time left: 0m (get a new key to keep playing)")
        else
            status:Set(s <= 3600 and "Status: Expiring soon" or "Status: Active")
            leftL:Set("Time left: " .. left(s))
        end
    end
    if o.CopyButton ~= false then
        self:Button({
            Name = "Copy Key",
            Description = "Copy your key to the clipboard",
            ButtonText = "Copy",
            ButtonIcon = "copy",
            Callback = function()
                local ok = type(setclipboard) == "function" and pcall(setclipboard, info.Key)
                W:Notify({ Title = o.Title or W.Title, Content = ok and "Key copied to clipboard!" or "Could not copy the key.", Ok = ok == true, Duration = 3 })
            end,
        })
    end
    api:Refresh()
    task.spawn(function()
        while W.Gui and W.Gui.Parent do
            task.wait(30)
            pcall(api.Refresh, api)
        end
    end)
    return api
end

for _, n in ipairs(ElementNames) do
    Section["Add" .. n] = Section[n]
end
Section.Textbox = Section.Input
Section.AddTextbox = Section.Input

-- >>> Island.lua
---------------------------------------------------------------------
-- Island (top pill), its feature panel, notifications and the sidebar key card
---------------------------------------------------------------------

-- "23 days left" / "5h 12m left" / "Lifetime" / "Expired", plus how full the meter is (0..1)
function UI.KeyLeft(info)
    local premium = info.Tier == "premium"
    local expiresAt = tonumber(info.ExpiresAt) or (tonumber(info.Remaining) and (info._t0 or os.time()) + tonumber(info.Remaining)) or nil
    if not expiresAt then
        return 1, "Lifetime", premium
    end
    local rem = expiresAt - os.time()
    if rem <= 0 then
        return 0, "Expired", premium
    end
    local d, h, m = math.floor(rem / 86400), math.floor(rem % 86400 / 3600), math.floor(rem % 3600 / 60)
    local text
    if d > 0 then
        text = d .. (d == 1 and " day left" or " days left")
    elseif h > 0 then
        text = string.format("%dh %dm left", h, m)
    else
        text = string.format("%dm left", math.max(1, m))
    end
    return math.clamp(rem / (premium and 30 * 86400 or 72 * 3600), 0.08, 1), text, premium, rem
end

---------------------------------------------------------------------
-- Sidebar key card: tier, a big number with its unit and 8 cells.
-- Premium is yellow, free uses the accent. Without key info it shows the player.
---------------------------------------------------------------------
function UI.KeyCard(side, W)
    local S = W.S
    local info = W.KeyInfo
    if type(info) == "table" then
        info._t0 = info._t0 or os.time()
    end
    local card = UI.Card(side, {
        Name = "KeyCard",
        Size = UDim2.new(1, -28, 0, 78),
        Fill = "Plate",
        Brackets = false,
        Clip = true,
        Shape = "cf",
    })
    card.AnchorPoint = Vector2.new(0, 1)
    card.Position = UDim2.new(0, 14, 1, -14)
    card.ZIndex = 3
    local tint = New("Frame", {
        Name = "Tint",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = card,
    }, { Corner(S.R.Card) })
    local tg = New("UIGradient", { Rotation = 35, Transparency = NumberSequence.new({ NSK(0, 0.86), NSK(0.7, 1), NSK(1, 1) }), Parent = tint })
    UI.Shape(tint, "cut")
    -- premium: yellow diagonal stripes (.05, 2 px every 9)
    local stripes = UI.Stripes(card, { Period = 9, Width = 2, Alpha = 0.05, ZIndex = 3 })
    if stripes then
        stripes.Visible = false
    end

    if type(info) ~= "table" then
        -- the player: avatar, display name, @name
        local av = New("ImageLabel", {
            Name = "Avatar",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 12, 0.5, 0),
            Size = UDim2.fromOffset(40, 40),
            BackgroundTransparency = 0,
            ZIndex = 4,
            Parent = card,
        }, { Corner(2) })
        Bind(av, { BackgroundColor3 = "Control" })
        task.spawn(function()
            local ok, img = pcall(function()
                return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and av.Parent then
                av.Image = img
            end
        end)
        Bind(Text({
            Position = UDim2.fromOffset(62, 20),
            Size = UDim2.new(1, -70, 0, 18),
            Text = LocalPlayer.DisplayName,
            TextSize = 14,
            FontFace = F(W_BOLD),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 4,
            Parent = card,
        }), { TextColor3 = "Text" })
        Bind(Text({
            Position = UDim2.fromOffset(62, 40),
            Size = UDim2.new(1, -70, 0, 14),
            Text = "@" .. LocalPlayer.Name,
            TextSize = 11,
            FontFace = S.Mono,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 4,
            Parent = card,
        }), { TextColor3 = "Sub" })
        Hook(function(T)
            tg.Color = ColorSequence.new(T.A, T.A)
        end)
        return card
    end

    local head = New("Frame", {
        Position = UDim2.fromOffset(14, 11),
        Size = UDim2.new(1, -28, 0, 14),
        BackgroundTransparency = 1,
        ZIndex = 4,
        Parent = card,
    })
    local crown = Icon("crown", { Size = UDim2.fromOffset(13, 13), ZIndex = 4, Parent = head })
    local tierL = Text({
        Position = UDim2.fromOffset(19, 0),
        Size = UDim2.new(1, -19, 1, 0),
        Text = "",
        Tracking = 0.14,
        TextSize = 11,
        FontFace = S.Title,
        ZIndex = 4,
        Parent = head,
    })
    local bigL = Bind(Text({
        Name = "Value",
        Position = UDim2.fromOffset(14, 29),
        Size = UDim2.fromOffset(60, 26),
        Text = "",
        TextSize = 26,
        FontFace = S.TitleItalic,
        ZIndex = 4,
        Parent = card,
    }), { TextColor3 = "Text" })
    local unitL = Bind(Text({
        Name = "Unit",
        Position = UDim2.fromOffset(50, 38),
        Size = UDim2.new(1, -60, 0, 14),
        Text = "",
        TextSize = 11,
        FontFace = S.MonoBold,
        ZIndex = 4,
        Parent = card,
    }), { TextColor3 = "Label" })
    local _, cells = UI.Cells(card, 8, nil, nil, 3, {
        Position = UDim2.fromOffset(14, 61),
        Size = UDim2.new(1, -25, 0, 6),
        ZIndex = 4,
    })
    local function paint()
        local T = Theme.T
        local frac, text, premium, rem = UI.KeyLeft(info)
        local col = premium and T.Yellow or T.AText
        Track(tierL, premium and "PREMIUM KEY" or "FREE KEY")
        tierL.TextColor3 = col
        crown.ImageColor3 = col
        crown.Image = GetIcon(premium and "crown" or "key") or crown.Image
        tg.Color = ColorSequence.new(premium and T.Yellow or T.A, T.Plate)
        if stripes then
            stripes.Visible = premium
            stripes.ImageColor3 = T.Yellow
        end
        local big, unit
        if not rem then
            big, unit = text == "Expired" and "0" or "∞", text == "Expired" and "EXPIRED" or "LIFETIME"
        elseif rem >= 86400 then
            big, unit = tostring(math.floor(rem / 86400)), math.floor(rem / 86400) == 1 and "DAY LEFT" or "DAYS LEFT"
        elseif rem >= 3600 then
            big, unit = tostring(math.floor(rem / 3600)), "HOURS LEFT"
        else
            big, unit = tostring(math.max(1, math.floor(rem / 60))), "MIN LEFT"
        end
        bigL.Text = big
        unitL.Text = unit
        unitL.Position = UDim2.fromOffset(14 + TextWidth(big, 26, "title") + 6, 38)
        UI.PaintCells(cells, frac, col, T.Track, col)
    end
    Hook(paint)
    task.spawn(function()
        while card.Parent do
            task.wait(30)
            pcall(paint)
        end
    end)
    return card
end

---------------------------------------------------------------------
-- Island: idle (logo, title, toggle key), live (a Task widget is running)
-- and note (notifications). Drag the grip to move it left or right.
---------------------------------------------------------------------
local Island = {}
Island.__index = Island

function UI.Island(W)
    local S = W.S
    local H, NH = 48, 64
    local isl = setmetatable({ W = W, Queue = {}, H = H, NH = NH, Top = 16, Mode = nil, Width = 0, Height = 0, X = 0 }, Island)

    local root = New("Frame", {
        Name = "Island",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, isl.Top),
        Size = UDim2.fromOffset(300, H),
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 45,
        Parent = W.Gui,
    }, { Corner(6) })
    Bind(root, { BackgroundColor3 = "Island" })
    -- 1 px border: accent at the ends, a dim line in the middle
    local edge = Stroke(WHITE, 0, 1, root)
    local eg = New("UIGradient", { Parent = edge })
    Hook(function(T)
        eg.Color = ColorSequence.new({ CSK(0, T.A), CSK(0.3, T.Edge), CSK(0.7, T.Edge), CSK(1, T.B) })
    end)
    UI.Shape(root, "hex", { P = 16 })
    isl.Glow = UI.ShapeGlow(root, "hex", { P = 16, H = H, Radius = 10, Transparency = 0.6 })
    -- stronger glow while the island is dragged
    isl.DragGlow = UI.ShapeGlow(root, "hex", { P = 16, H = H, Radius = 20, Transparency = 1 })
    local sweep = UI.Sweep(root, 49, 0.2, 2.8)
    sweep.Position = UDim2.new(0, 16, 1, -1)
    sweep.Size = UDim2.new(1, -32, 0, 1)
    isl.Root = root
    isl.Scale = New("UIScale", { Parent = root })

    local function layer(name)
        return New("CanvasGroup", {
            Name = name,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            GroupTransparency = 1,
            ZIndex = 46,
            Parent = root,
        })
    end
    isl.Layers = { idle = layer("Idle"), live = layer("Live"), note = layer("Note") }
    local L = isl.Layers

    -- idle: [grip] [logo TITLE | RSHIFT]   (1 px border + 16 px padding on the left, 12 + 10 on the right)
    local grip = New("TextButton", {
        Name = "Grip",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 17, 0.5, 0),
        Size = UDim2.fromOffset(24, 32),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 47,
        Parent = L.idle,
    }, { Corner(2) })
    Bind(grip, { BackgroundColor3 = "Hover" })
    UI.Shape(grip, "cut")
    for r = 0, 2 do
        for c = 0, 1 do
            Bind(New("Frame", {
                Position = UDim2.fromOffset(7 + c * 6, 8 + r * 6),
                Size = UDim2.fromOffset(3, 3),
                BorderSizePixel = 0,
                ZIndex = 48,
                Parent = grip,
            }), { BackgroundColor3 = "Sub" })
        end
    end
    UI.Hover(grip, grip, 1, 0)
    isl.Grip = grip
    local body = New("TextButton", {
        Name = "Open",
        Position = UDim2.fromOffset(41, 0),
        Size = UDim2.new(1, -41 - 11, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 47,
        Parent = L.idle,
    })
    isl.Body = body
    -- an 18 px diamond (25 px box) with a 7 px hole, 8 px in
    isl.Logo = UI.Logo(body, W, UDim2.fromOffset(25, 25), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 17, 0.5, 0), ZIndex = 48, Hole = "Island" })
    isl.IdleTitle = Bind(Text({
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 36, 0.5, 0),
        Size = UDim2.fromOffset(120, 22),
        Text = string.upper(W.Title),
        TextSize = 16,
        FontFace = S.TitleItalic,
        Tracking = 0.05,
        ZIndex = 48,
        Parent = body,
    }), { TextColor3 = "Text" })
    isl.Divider = Bind(New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(1, 18),
        BorderSizePixel = 0,
        ZIndex = 48,
        Parent = body,
    }), { BackgroundColor3 = "Edge" })
    isl.KeyCap = New("Frame", {
        Name = "Key",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(48, 19),
        BorderSizePixel = 0,
        ZIndex = 48,
        Parent = body,
    })
    Bind(isl.KeyCap, { BackgroundColor3 = "Control" })
    isl.KeyText = Bind(Text({
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextSize = 10,
        FontFace = S.MonoBold,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 49,
        Parent = isl.KeyCap,
    }), { TextColor3 = "Label" })

    -- dashed rail across the screen, shown while dragging
    isl.Rail = New("ImageLabel", {
        Name = "IslandRail",
        Position = UDim2.new(0, 40, 0, isl.Top + H / 2 - 1),
        Size = UDim2.new(1, -80, 0, 1),
        BackgroundTransparency = 1,
        Image = UI.DashImage() or "",
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(14, 1),
        ImageTransparency = 1,
        Visible = false,
        ZIndex = 43,
        Parent = W.Gui,
    })
    Bind(isl.Rail, { ImageColor3 = "A" })

    -- live: what the task is doing right now
    UI.Diamond(L.live, 8, "A", { Position = UDim2.new(0, 18, 0.5, 0), ZIndex = 47 })
    isl.LiveTitle = Bind(Text({
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 36, 0.5, 0),
        Size = UDim2.fromOffset(100, 20),
        Text = "",
        TextSize = 15,
        FontFace = S.Title,
        ZIndex = 47,
        Parent = L.live,
    }), { TextColor3 = "Text" })
    isl.LiveStep = Bind(Text({
        Name = "Step",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(80, 18),
        Text = "",
        TextSize = 11,
        FontFace = S.MonoBold,
        ZIndex = 47,
        Parent = L.live,
    }), { TextColor3 = "Sub" })
    isl.LiveCount = Bind(Text({
        Name = "Count",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(60, 18),
        Text = "",
        TextSize = 12,
        FontFace = S.MonoBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 47,
        Parent = L.live,
    }), { TextColor3 = "AText" })
    isl.LiveTrack, isl.LiveBars = UI.Cells(L.live, 12, nil, nil, 2, {
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(80, 10),
        ZIndex = 47,
    })

    -- note: icon tile, title, text and a draining bar
    isl.NoteScale = New("UIScale", { Parent = L.note })
    isl.NoteIcon = New("Frame", {
        Name = "Icon",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 17, 0.5, 0),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 47,
        Parent = L.note,
    }, { Corner(3) })
    isl.NoteGrad = AccentGradient(isl.NoteIcon, 45)
    UI.Shape(isl.NoteIcon, "cut")
    isl.NoteGlyph = Icon("check", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(18, 18),
        ZIndex = 48,
        Parent = isl.NoteIcon,
    })
    isl.NoteX = 63
    isl.NoteTitle = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(isl.NoteX, 13),
        Size = UDim2.new(1, -isl.NoteX - 80, 0, 20),
        Text = "",
        TextSize = 15,
        FontFace = F(W_BOLD),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 47,
        Parent = L.note,
    }), { TextColor3 = "Text" })
    isl.NoteSub = Bind(Text({
        Name = "Content",
        Position = UDim2.fromOffset(isl.NoteX, 35),
        Size = UDim2.new(1, -isl.NoteX - 80, 0, 16),
        Text = "",
        TextSize = 11,
        FontFace = S.Mono,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 47,
        Parent = L.note,
    }), { TextColor3 = "Label" })
    local drainTrack = New("Frame", {
        Name = "Drain",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -17, 0.5, 0),
        Size = UDim2.fromOffset(52, 4),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 47,
        Parent = L.note,
    })
    Bind(drainTrack, { BackgroundColor3 = "Track" })
    isl.Drain = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 48,
        Parent = drainTrack,
    })
    AccentGradient(isl.Drain, 0)
    Hook(function()
        isl:_paintNote()
    end)

    -- open / close the hub
    W:_on(body.MouseButton1Click, function()
        if not W.Destroyed and not W._introRunning then
            W:Toggle()
        end
    end)
    -- clicking a notification also opens the hub
    local noteHit = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 50, Parent = L.note })
    W:_on(noteHit.MouseButton1Click, function()
        if not W.Destroyed and not W._introRunning then
            W:Toggle()
        end
    end)
    local liveHit = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 50, Parent = L.live })
    W:_on(liveHit.MouseButton1Click, function()
        if not W.Destroyed and not W._introRunning then
            W:Toggle()
        end
    end)

    -- drag left / right by the grip; near the middle it snaps back to the centre
    W:_on(grip.InputBegan, function(input)
        if not IsClick(input) then
            return
        end
        isl._drag = { sx = input.Position.X, x0 = isl.X }
        isl:_dragLook(true)
        local c
        c = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                c:Disconnect()
                isl._drag = nil
                isl:_dragLook(false)
                if math.abs(isl.X) < 24 then
                    isl:SetX(0, true)
                end
            end
        end)
    end)
    W:_on(UserInputService.InputChanged, function(input)
        if isl._drag and IsMove(input) then
            isl:SetX(isl._drag.x0 + (input.Position.X - isl._drag.sx), false)
        end
    end)

    task.spawn(function()
        while root.Parent do
            task.wait(0.25)
            if root.Visible then
                pcall(isl.Refresh, isl)
            end
        end
    end)
    return isl
end

-- while dragging: a wider glow and a dashed rail across the screen
function Island:_dragLook(on)
    if self.DragGlow then
        Tween(self.DragGlow, 0.2, { ImageTransparency = on and 0.6 or 1 })
    end
    if self.Glow then
        Tween(self.Glow, 0.2, { ImageTransparency = on and 1 or 0.6 })
    end
    local rail = self.Rail
    if on then
        rail.Visible = true
    end
    Tween(rail, 0.2, { ImageTransparency = on and 0.4 or 1 })
    if not on then
        task.delay(0.21, function()
            if not self._drag then
                rail.Visible = false
            end
        end)
    end
end

-- horizontal offset from the centre, kept on screen
function Island:SetX(x, animated)
    local vp = self.W.Gui.AbsoluteSize
    local limit = math.max(0, vp.X / 2 - self.Root.Size.X.Offset / 2 - 12)
    self.X = math.clamp(x, -limit, limit)
    local pos = UDim2.new(0.5, self.X, 0, self.Top)
    if animated then
        Tween(self.Root, 0.35, { Position = pos }, Enum.EasingStyle.Quint)
    else
        self.Root.Position = pos
    end
end

function Island:_paintNote()
    local T = Theme.T
    local o = self.Note
    local kind = o and o.Kind
    if kind == "Error" or kind == "Warning" then
        self.NoteGrad.Enabled = false
        self.NoteIcon.BackgroundColor3 = kind == "Error" and RED or AMBER
        self.NoteGlyph.ImageColor3 = kind == "Error" and WHITE or T.YellowInk
    elseif o and o.Ok == false then
        self.NoteGrad.Enabled = false
        self.NoteIcon.BackgroundColor3 = T.Control
        self.NoteGlyph.ImageColor3 = T.Label
    else
        self.NoteGrad.Enabled = true
        self.NoteIcon.BackgroundColor3 = WHITE
        self.NoteGlyph.ImageColor3 = T.Ink
    end
end

function Island:_want()
    if self.Note then
        return "note"
    end
    -- while the hub is open the island keeps the hub name; the task shows once it is hidden
    local t = self.W._task
    if not self.W.Visible and t and t.Running and not t.Paused then
        return "live"
    end
    return "idle"
end

function Island:Refresh(force)
    local W, T = self.W, Theme.T

    -- idle: [grip] [logo TITLE | RSHIFT]; x is measured inside the body (which starts at 41)
    local title = string.upper(W.Title)
    if self.IdleTitle:GetAttribute("PlainText") ~= title then
        Track(self.IdleTitle, title)
    end
    local tw = TextWidth(title, 16, "title", 0.05)
    self.IdleTitle.Size = UDim2.fromOffset(tw + 4, 22)
    local x = 36 + tw + 10
    self.Divider.Position = UDim2.new(0, x, 0.5, 0)
    local key = UI.KeyShort(W.ToggleKey)
    self.KeyText.Text = key
    self.KeyCap.Visible = key ~= ""
    self.Divider.Visible = key ~= ""
    if key ~= "" then
        x += 11
        local kw = TextWidth(key, 10, "mono") + 12
        self.KeyCap.Size = UDim2.fromOffset(kw, 19)
        self.KeyCap.Position = UDim2.new(0, x, 0.5, 0)
        x += kw
    else
        x -= 10
    end
    local idleW = 41 + x + 12 + 11

    local liveW = 360
    local t = W._task
    if t then
        local step = t.Paused and "PAUSED" or string.upper(t.Steps and t.Steps[t.Step] or "")
        self.LiveTitle.Text = string.upper(t.Title or "Working")
        self.LiveStep.Text = step
        self.LiveCount.Text = "x" .. tostring(t.Cycles or 0)
        local x0 = 36
        local w1 = TextWidth(self.LiveTitle.Text, 15, "title")
        local w2 = TextWidth(step, 11, "mono")
        local w3 = TextWidth(self.LiveCount.Text, 12, "mono")
        self.LiveTitle.Size = UDim2.fromOffset(w1 + 4, 20)
        self.LiveStep.Position = UDim2.new(0, x0 + w1 + 10, 0.5, 0)
        local trackX = x0 + w1 + 10 + w2 + 12
        local trackW = math.max(84, liveW - trackX - w3 - 28)
        liveW = trackX + trackW + 12 + w3 + 16
        self.LiveTrack.Position = UDim2.new(0, trackX, 0.5, 0)
        self.LiveTrack.Size = UDim2.fromOffset(trackW, 10)
        UI.PaintCells(self.LiveBars, math.clamp(t.Progress or 0, 0, 1), T.A, T.Track, T.B)
    end

    local mode = self:_want()
    if mode ~= self.Mode or force then
        self.Mode = mode
        for name, l in pairs(self.Layers) do
            l.Visible = true
            if name == mode then
                task.delay(0.06, function()
                    if self.Mode == name then
                        Tween(l, 0.3, { GroupTransparency = 0 })
                    end
                end)
            else
                Tween(l, 0.15, { GroupTransparency = 1 })
                task.delay(0.16, function()
                    if self.Mode ~= name then
                        l.Visible = false
                    end
                end)
            end
        end
        if mode == "note" then
            self.NoteScale.Scale = 0.92
            Tween(self.NoteScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
        end
    end
    local w, h
    if mode == "note" then
        w, h = self.NoteW or 392, self.NH
    elseif mode == "live" then
        w, h = liveW, self.H
    else
        w, h = idleW, self.H
    end
    if w ~= self.Width or h ~= self.Height then
        self.Width, self.Height = w, h
        Tween(self.Root, 0.45, { Size = UDim2.fromOffset(w, h) }, Enum.EasingStyle.Quint)
        task.delay(0.46, function()
            if not self._drag then
                self:SetX(self.X, true)
            end
        end)
    end
end

function Island:_next()
    local o = table.remove(self.Queue, 1)
    if not o then
        self.Note = nil
        self:Refresh()
        return
    end
    self.Note = o
    local token = {}
    self._tok = token
    self.NoteTitle.Text = o.Title or self.W.Title
    self.NoteSub.Text = o.Content or ""
    local glyph = (o.Icon and GetIcon(o.Icon))
        or (o.Kind == "Error" and GetIcon("x"))
        or (o.Kind == "Warning" and GetIcon("alert-triangle"))
        or (o.Ok == false and GetIcon("minus"))
        or GetIcon("check")
    self.NoteGlyph.Image = glyph or ""
    self:_paintNote()
    local tw = math.max(TextWidth(self.NoteTitle.Text, 15, "bold"), TextWidth(self.NoteSub.Text, 11, "mono"))
    self.NoteW = math.clamp(self.NoteX + tw + 16 + 52 + 17, 392, 560)
    local dur = math.clamp(tonumber(o.Duration) or 2.6, 1.2, 10)
    if #self.Queue > 0 then
        dur = math.min(dur, 1.6)
    end
    self.Drain.Size = UDim2.fromScale(1, 1)
    Tween(self.Drain, dur, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
    self:Refresh()
    task.delay(dur, function()
        if self._tok == token then
            self:_next()
        end
    end)
end

-- o = { Title, Content, Ok, Kind = "Error" | "Warning", Icon, Duration }
function Island:Notify(o)
    table.insert(self.Queue, o)
    while #self.Queue > 4 do
        table.remove(self.Queue, 1)
    end
    if not self.Root.Visible then
        return -- shown once the island appears
    end
    if not self.Note then
        self:_next()
    elseif #self.Queue == 1 then
        local token = {}
        self._tok = token
        task.delay(0.9, function()
            if self._tok == token then
                self:_next()
            end
        end)
    end
end

-- First appearance: extends from a thin line
function Island:Bud()
    local root = self.Root
    root.Visible = true
    self:Refresh(true)
    root.Size = UDim2.fromOffset(self.Width * 0.06, 2)
    Tween(root, 0.5, { Size = UDim2.fromOffset(self.Width, self.Height) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
    if #self.Queue > 0 and not self.Note then
        task.delay(0.6, function()
            if not self.Note then
                self:_next()
            end
        end)
    end
end

-- Taking in / giving back the window
function Island:Gulp()
    if not self.Root.Visible then
        return
    end
    Tween(self.Scale, 0.14, { Scale = 1.08 }, Enum.EasingStyle.Quad)
    task.delay(0.14, function()
        Tween(self.Scale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
end

---------------------------------------------------------------------
-- Notifications: through the island, or a toast when the island is off
---------------------------------------------------------------------
function Window:Notify(a, b, c)
    local o = type(a) == "table" and a or { Title = a, Content = b, Duration = c }
    local n = {
        Title = o.Title or self.Title,
        Content = o.Content or o.Text,
        Ok = o.Ok,
        Kind = (o.Type == "Error" or o.Type == "Warning") and o.Type or nil,
        Icon = o.Icon,
        Duration = o.Duration,
    }
    if self.Island then
        self.Island:Notify(n)
        return
    end
    -- toast in the top right
    local S, T = self.S, Theme.T
    self._toasts = self._toasts or New("Frame", {
        Name = "Toasts",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 16),
        Size = UDim2.new(0, 340, 1, -32),
        BackgroundTransparency = 1,
        Parent = self.Gui,
    }, { List(10) })
    local toast = UI.Card(self._toasts, { Height = 64, Fill = "Card" })
    toast.LayoutOrder = -os.clock() * 1000
    local sc = New("UIScale", { Scale = 0.9, Parent = toast })
    Tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
    Text({ Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 20), Text = n.Title, TextColor3 = T.Text, TextSize = 15, FontFace = F(W_BOLD), TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    Text({ Position = UDim2.fromOffset(16, 34), Size = UDim2.new(1, -32, 0, 16), Text = n.Content or "", TextColor3 = T.Label, TextSize = 12, FontFace = S.Mono, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    task.delay(math.clamp(tonumber(n.Duration) or 3, 1, 10), function()
        Tween(sc, 0.25, { Scale = 0.9 })
        Tween(toast, 0.25, { BackgroundTransparency = 1 })
        task.delay(0.26, function()
            toast:Destroy()
        end)
    end)
end

-- A feature toggle was flipped by the user: say so in the island
function Window:_feature(tab, o, on)
    if tab.IsSettings then
        return
    end
    if self._log then
        self._log:Log((o.Name or "Feature") .. (on and " enabled" or " disabled"))
    end
    if not self.Island or self.IslandNotify == false then
        return
    end
    self.Island:Notify({
        Title = (o.Name or "Feature") .. (on and " on" or " off"),
        Content = on and (o.Description or "Running") or "Stopped",
        Ok = on,
        Duration = 2.6,
    })
end

-- >>> Widgets.lua
---------------------------------------------------------------------
-- Widgets: columns, status tiles, "Turned on", "What's new", the task behind the island,
-- session chart, counters, session goal, activity log, places and Discord.
-- Every widget can go in a tab or in a column: Tab:Columns(2) returns columns
-- that take the same calls as a tab. Columns stack when the window is compact.
---------------------------------------------------------------------

-- local left, right = Tab:Columns(2)
-- Widths can be weighted: Tab:Columns({ 1.35, 1 }) makes the left column 1.35 times as wide.
-- o = { Gap = 14 }
function Tab:Columns(n, o)
    o = o or {}
    local weights
    if type(n) == "table" then
        weights = {}
        for _, v in ipairs(n) do
            table.insert(weights, math.max(0.05, tonumber(v) or 1))
        end
        n = math.max(1, #weights)
    else
        n = math.max(1, math.floor(tonumber(n) or 2))
    end
    local sum = 0
    for i = 1, n do
        sum += weights and weights[i] or 1
    end
    local W = self.Window
    local gap = tonumber(o.Gap) or 14
    local function width(i)
        local f = (weights and weights[i] or 1) / sum
        return UDim2.new(f, -math.ceil(gap * (n - 1) * f), 0, 0)
    end
    local row = New("Frame", {
        Name = "Columns",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    local layout = New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, gap),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        Parent = row,
    })
    local frames, cols = {}, {}
    for i = 1, n do
        local f = New("Frame", {
            Name = "Column" .. i,
            Size = width(i),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = i,
            Parent = row,
        }, { List(gap) })
        frames[i] = f
        cols[i] = setmetatable({ Tab = self, Frame = f }, {
            __index = function(_, k)
                local fn = Tab[k]
                if type(fn) ~= "function" then
                    return nil
                end
                return function(col, ...)
                    local tab = col.Tab
                    local oldCol, oldSec = tab._column, tab._section
                    tab._column, tab._section = col.Frame, rawget(col, "_section")
                    local res = table.pack(pcall(fn, tab, ...))
                    rawset(col, "_section", tab._section)
                    tab._column, tab._section = oldCol, oldSec
                    if not res[1] then
                        error(res[2], 2)
                    end
                    return table.unpack(res, 2, res.n)
                end
            end,
        })
    end
    local entry = { Frame = row, Stacked = false }
    function entry.Apply(compact)
        local stack = compact == true and n > 1
        entry.Stacked = stack
        layout.FillDirection = stack and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
        for i, f in ipairs(frames) do
            f.Size = stack and UDim2.new(1, 0, 0, 0) or width(i)
        end
    end
    entry.Apply(W.Compact)
    table.insert(W._columns, entry)
    return table.unpack(cols)
end

---------------------------------------------------------------------
-- Status tiles: name + diamond, a big number with its unit, 8 cells.
-- No items: FPS, Ping, Key and Executor, kept up to date.
-- Tab:Stats({ { Name = "Coins", Value = "1.2M", Unit = "", Bar = 0.6, Color = "B" } }) -> api:Set(name, props)
---------------------------------------------------------------------
function Tab:Stats(items)
    local S, W = Theme.Style, self.Window
    local auto = items == nil
    if auto then
        items = {
            { Name = "FPS", Value = "60", Color = "A" },
            { Name = "Ping", Value = "0", Unit = "ms", Color = "B" },
            { Name = "Key", Value = "-", Color = "Yellow" },
            { Name = "Executor", Value = "-", Color = "A" },
        }
    end
    local n = #items
    local h = 92
    local holder = New("Frame", {
        Name = "Stats",
        Size = UDim2.new(1, 0, 0, h),
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / n, -math.ceil(12 * (n - 1) / n), 1, 0),
        CellPadding = UDim2.fromOffset(12, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = holder,
    })
    local tiles = {}
    for i, it in ipairs(items) do
        local tile = UI.Card(holder, { Name = "Tile", LayoutOrder = i, Radius = S.R.Tile })
        Bind(Text({
            Name = "Label",
            Position = UDim2.fromOffset(14, 13),
            Size = UDim2.new(1, -44, 0, 14),
            Text = string.upper(it.Name or ""),
            Tracking = 0.16,
            TextSize = 11,
            FontFace = S.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = tile,
        }), { TextColor3 = "Label" })
        local dot = UI.Diamond(tile, 7, WHITE, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -18, 0, 20) })
        dot.Name = "Dot"
        local value = Bind(Text({
            Name = "Value",
            Position = UDim2.fromOffset(14, 32),
            Size = UDim2.new(1, -28, 0, 30),
            Text = tostring(it.Value or ""),
            TextSize = 28,
            FontFace = S.TitleItalic,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = tile,
        }), { TextColor3 = "Text" })
        local unit = Bind(Text({
            Name = "Unit",
            Position = UDim2.fromOffset(14, 44),
            Size = UDim2.fromOffset(60, 14),
            Text = it.Unit or "",
            TextSize = 12,
            FontFace = S.MonoBold,
            Parent = tile,
        }), { TextColor3 = "Sub" })
        local _, cells = UI.Cells(tile, 8, nil, nil, 2, { Name = "Bar", Position = UDim2.new(0, 14, 1, -20), Size = UDim2.new(1, -26, 0, 7) })
        local t = { Frame = tile, Item = it, Value = value, Unit = unit, Cells = cells, Dot = dot }
        function t.paint()
            local T = Theme.T
            local key = t.Item.Color or "A"
            local col = typeof(key) == "Color3" and key or T[key] or T.A
            if t.Item.Good == false then
                col = T.DangerText
            end
            dot.BackgroundColor3 = col
            UI.PaintCells(cells, tonumber(t.Item.Bar) or 0, col, T.Track)
            local css = #value.Text > 6 and 21 or 28
            value.TextSize = Fonts.Px(css, value.FontFace)
            value.Position = UDim2.fromOffset(14, #value.Text > 6 and 36 or 32)
            local w = TextWidth(value.Text, css, "title")
            unit.Position = UDim2.fromOffset(14 + w + 5, 46)
        end
        Hook(t.paint)
        tiles[i] = t
        tiles[it.Name or i] = t
    end
    local api = { Tiles = tiles }
    function api:Set(which, props)
        local t = tiles[which]
        if not t then
            return
        end
        for k, v in pairs(props) do
            t.Item[k] = v
        end
        if props.Value ~= nil then
            t.Value.Text = tostring(props.Value)
        end
        if props.Unit ~= nil then
            t.Unit.Text = tostring(props.Unit)
        end
        t.paint()
    end
    if auto then
        task.spawn(function()
            local frames, last = 0, os.clock()
            local conn = RunService.Heartbeat:Connect(function()
                frames += 1
            end)
            local exec
            pcall(function()
                if identifyexecutor then
                    exec = tostring((identifyexecutor()))
                end
            end)
            while holder.Parent do
                task.wait(1)
                local now = os.clock()
                local fps = math.floor(frames / math.max(0.001, now - last) + 0.5)
                frames, last = 0, now
                api:Set("FPS", { Value = tostring(fps), Bar = fps / 60, Good = fps >= 30, Sub = fps >= 55 and "Smooth" or "A bit slow" })
                local ping
                pcall(function()
                    ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
                end)
                if ping then
                    api:Set("Ping", { Value = tostring(ping), Bar = math.clamp(1 - ping / 150, 0.125, 1), Good = ping < 250, Sub = ping < 120 and "Stable" or "High" })
                end
                local info = W.KeyInfo
                if type(info) == "table" then
                    local frac, _, premium, rem = UI.KeyLeft(info)
                    local val, u = "Lifetime", ""
                    if rem then
                        if rem >= 86400 then
                            val, u = tostring(math.floor(rem / 86400)), "days"
                        elseif rem >= 3600 then
                            val, u = tostring(math.floor(rem / 3600)), "hours"
                        else
                            val, u = tostring(math.floor(rem / 60)), "min"
                        end
                    end
                    api:Set("Key", { Value = val, Unit = u, Bar = frac, Good = frac > 0.05, Sub = premium and "Premium" or "Free" })
                else
                    api:Set("Key", { Value = "None", Unit = "", Bar = 0, Sub = "No key system" })
                end
                api:Set("Executor", { Value = exec or "Unknown", Bar = exec and 1 or 0.25, Sub = exec or "Unknown" })
            end
            conn:Disconnect()
        end)
    end
    return api
end

---------------------------------------------------------------------
-- "Turned on": every feature that is on right now, with the tab it lives in.
-- Tab:TurnedOn({ Max = 6 }). The header button jumps to the tab with the most features on.
---------------------------------------------------------------------
function Tab:TurnedOn(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local max = o.Max or 6
    local card = UI.Card(self:_host(), { Name = "TurnedOn", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_next() })
    List(0).Parent = card
    local head = New("Frame", { Name = "Head", Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, LayoutOrder = 0, Parent = card })
    UI.Diamond(head, 8, "A", { Position = UDim2.new(0, 16, 0.5, 0) })
    Bind(Text({ Name = "Title", Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -190, 1, 0), Text = string.upper(o.Title or "Turned on"), Tracking = 0.16, TextSize = 13, FontFace = S.Title, Parent = head }), { TextColor3 = "Heading" })
    local jump = New("TextButton", {
        Name = "Open",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        Visible = false,
        Parent = head,
    }, { Corner(S.R.Chip), Pad(0, 12, 0, 12) })
    Bind(jump, { BackgroundColor3 = "Chip" })
    UI.Shape(jump, "cut")
    local jumpText = Bind(Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "", Tracking = 0.1, TextSize = 11, FontFace = S.Title, Parent = jump }), { TextColor3 = "AText" })
    UI.Press(jump)
    UI.HoverColor(jump, jump, "Chip", "Hover")
    local api = { Rows = {} }
    local target
    W:_on(jump.MouseButton1Click, function()
        if target then
            W:SelectTab(target)
        end
    end)
    local function row(i, t)
        local r = New("Frame", { Name = "Item", Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, LayoutOrder = i, Parent = card })
        Bind(New("Frame", { Name = "Sep", Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = r }), { BackgroundColor3 = "RowLine" })
        Bind(Text({ Name = "Num", Position = UDim2.fromOffset(16, 0), Size = UDim2.new(0, 22, 1, 0), Text = string.format("%02d", i), TextSize = 11, FontFace = S.MonoBold, Parent = r }), { TextColor3 = "AText" })
        local o2 = t.Opts or {}
        local hasDesc = o2.Description and o2.Description ~= ""
        -- the text takes the room left of the tab chip (12 px gap), as the mockup's flex row
        local tabName = string.upper(t.Tab.Name or "")
        local reserve = 46 + 12 + 20 + math.ceil(TextWidth(tabName, 10, "title", 0.12)) + 16
        Bind(Text({ Name = "Name", Position = UDim2.fromOffset(46, hasDesc and 11 or 0), Size = UDim2.new(1, -reserve, 0, hasDesc and 17 or 54), Text = o2.Name or t.Api.Name or "Feature", TextSize = 14, FontFace = F(W_BOLD), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r }), { TextColor3 = "Text" })
        if hasDesc then
            Bind(Text({ Name = "Desc", Position = UDim2.fromOffset(46, 29), Size = UDim2.new(1, -reserve, 0, 15), Text = o2.Description, TextSize = 12.5, FontFace = F(W_MED), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r }), { TextColor3 = "Sub" })
        end
        local chip = New("Frame", { Name = "Tab", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(0, 17), AutomaticSize = Enum.AutomaticSize.X, Parent = r }, { Corner(S.R.Chip), Pad(0, 10, 0, 10) })
        UI.Shape(chip, "para")
        Bind(chip, { BackgroundColor3 = "Chip" })
        Bind(Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = tabName, Tracking = 0.12, TextSize = 10, FontFace = S.Title, Parent = chip }), { TextColor3 = "Label" })
        return r
    end
    function api:Refresh()
        for _, r in ipairs(self.Rows) do
            r:Destroy()
        end
        table.clear(self.Rows)
        local on, perTab = {}, {}
        for _, t in ipairs(W._toggles) do
            if t.Api.Value and not t.Sub and not t.Tab.IsSettings then
                table.insert(on, t)
                perTab[t.Tab] = (perTab[t.Tab] or 0) + 1
            end
        end
        target = nil
        local best = 0
        for tab, c in pairs(perTab) do
            if c > best or (c == best and target and tab.Order < target.Order) then
                target, best = tab, c
            end
        end
        jump.Visible = target ~= nil
        Track(jumpText, target and ("OPEN " .. string.upper(target.Name) .. " →") or "")
        for i, t in ipairs(on) do
            if i > max then
                break
            end
            table.insert(self.Rows, row(i, t))
        end
        if #on == 0 or #on > max then
            local r = New("Frame", { Name = "Empty", Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, LayoutOrder = 99, Parent = card })
            Bind(New("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = r }), { BackgroundColor3 = "RowLine" })
            Bind(Text({ Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 1, 0), Text = #on == 0 and (o.Empty or "Nothing is turned on yet") or ("+" .. (#on - max) .. " more"), TextSize = 12, FontFace = S.Mono, Parent = r }), { TextColor3 = "Sub" })
            table.insert(self.Rows, r)
        end
        self.Count = #on
    end
    W._countHooks = W._countHooks or {}
    table.insert(W._countHooks, function()
        if card.Parent then
            api:Refresh()
        end
    end)
    task.defer(function()
        api:Refresh()
    end)
    return api
end

---------------------------------------------------------------------
-- "What's new": Tab:Changelog({ Version = "V2.4", Items = { "+ Auto Rebirth", "~ Auto Sell keeps Epic items" } })
-- A leading + is new, ~ is changed, - is removed.
---------------------------------------------------------------------
function Tab:Changelog(o)
    o = o or {}
    local S = Theme.Style
    local items = o.Items or {}
    local card = UI.Card(self:_host(), { Name = "Changelog", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_next() })
    New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })
    Pad(14, 16, 15, 16).Parent = card
    -- head: 19 px of content plus 4, so the 6 px list gap makes the 10 px space before the items
    local head = New("Frame", { Name = "Head", Size = UDim2.new(1, 0, 0, 23), BackgroundTransparency = 1, LayoutOrder = 0, Parent = card })
    UI.Diamond(head, 8, "Yellow", { Position = UDim2.new(0, 0, 0, 9.5) })
    Bind(Text({ Name = "Title", Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -90, 0, 19), Text = string.upper(o.Title or "What's new"), Tracking = 0.16, TextSize = 13, FontFace = S.Title, Parent = head }), { TextColor3 = "Heading" })
    if o.Version then
        local chip = New("Frame", { Name = "Version", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(0, 19), AutomaticSize = Enum.AutomaticSize.X, Parent = head }, { Corner(S.R.Chip), Pad(0, 10, 0, 10) })
        UI.Shape(chip, "para")
        Bind(chip, { BackgroundColor3 = "Yellow" })
        Bind(Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = string.upper(tostring(o.Version)), TextSize = 11, FontFace = S.MonoBold, Parent = chip }), { TextColor3 = "YellowInk" })
    end
    local marks = { ["+"] = "AText", ["~"] = "Yellow", ["-"] = "DangerText" }
    for i, line in ipairs(items) do
        line = tostring(line)
        local mark, rest = string.match(line, "^%s*([%+~%-])%s*(.*)$")
        mark = mark or "+"
        rest = rest or line
        local r = New("Frame", { Name = "Item", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i + 1, Parent = card })
        Bind(Text({ Name = "Mark", Size = UDim2.fromOffset(14, 16), Text = mark, TextSize = 13, FontFace = F(W_BOLD), Parent = r }), { TextColor3 = marks[mark] })
        Bind(Text({ Name = "Text", Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, Text = rest, TextSize = 13, FontFace = F(W_MED), TextWrapped = true, Parent = r }), { TextColor3 = "Body" })
    end
    return card
end

---------------------------------------------------------------------
-- Task: what the script is working on, shown in the island's live view (no card in the tab).
-- Tab:Task({ Title = "Auto farm", Steps = { "Find", "Move", "Work", "Collect" } })
-- api: SetStep(i, text), SetText(t), SetProgress(0..1), SetRunning(bool), Done(), Running, Paused, Cycles
---------------------------------------------------------------------
function Tab:Task(o)
    o = o or {}
    local W = self.Window
    local api = { Title = o.Title or self.Name, Steps = o.Steps or { "Find", "Move", "Work", "Collect" }, Step = 1, Progress = 0, Running = true, Paused = false, Cycles = 0, Text = o.Text or "" }
    local queued = false
    local function refresh()
        if queued or not W.Island then
            return
        end
        queued = true
        task.defer(function()
            queued = false
            if W.Island and not W.Destroyed then
                pcall(W.Island.Refresh, W.Island)
            end
        end)
    end
    function api:SetStep(i, newText)
        self.Step = math.clamp(tonumber(i) or 1, 1, #self.Steps)
        if newText then
            self.Text = tostring(newText)
        end
        refresh()
    end
    function api:SetText(t)
        self.Text = tostring(t or "")
    end
    function api:SetProgress(p)
        self.Progress = math.clamp(tonumber(p) or 0, 0, 1)
        refresh()
    end
    function api:SetRunning(on)
        self.Running = on and true or false
        if not self.Running then
            self.Paused = false
            self.Progress = 0
        end
        refresh()
    end
    function api:SetPaused(on)
        self.Paused = on and true or false
        refresh()
    end
    function api:Done()
        self.Cycles += 1
        W._activity += 1
        refresh()
    end
    W._task = W._task or api
    return api
end

---------------------------------------------------------------------
-- Session: time in the game + an activity chart. api:Push(0..100), api:SetNote(text)
---------------------------------------------------------------------
function Tab:Session(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local h = o.Height or 138
    local card = UI.Card(self:_host(), { Name = "Session", Height = h, LayoutOrder = self:_next(), Clip = true })
    Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(18, 15),
        Size = UDim2.new(1, -36, 0, 16),
        Text = string.upper(o.Title or "Session"),
        TextSize = 12,
        FontFace = S.Title,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local note = Bind(Text({
        Name = "Note",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 15),
        Size = UDim2.fromOffset(220, 16),
        Text = o.Note or ((#Players:GetPlayers() .. " / " .. Players.MaxPlayers .. " players")),
        TextSize = 11,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = card,
    }), { TextColor3 = "Faint" })
    local clock = Bind(Text({
        Name = "Clock",
        Position = UDim2.fromOffset(18, 37),
        Size = UDim2.new(1, -36, 0, 40),
        Text = "00:00:00",
        TextSize = 34,
        FontFace = S.Mono,
        Parent = card,
    }), { TextColor3 = "Text" })
    -- activity as rounded bars (a smooth line can't be drawn cleanly with frames)
    local CH = 52
    local chart = New("Frame", {
        Name = "Chart",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 18, 1, -14),
        Size = UDim2.new(1, -36, 0, CH),
        BackgroundTransparency = 1,
        Parent = card,
    })
    local N = 24
    local values = {}
    for i = 1, N do
        values[i] = (o.Values and tonumber(o.Values[i])) or 6
    end
    local bars = {}
    for i = 1, N do
        bars[i] = New("Frame", {
            Name = "Bar",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new((i - 1) / N, 0, 1, 0),
            Size = UDim2.new(1 / N, -4, 0, 4),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = chart,
        }, { Corner(2), New("UIGradient", { Rotation = 90 }) })
    end
    local api = { Values = values }
    local function render(animated)
        local T = Theme.T
        for i, b in ipairs(bars) do
            local h = math.max(4, math.clamp(values[i], 0, 100) / 100 * CH)
            local col = T.A:Lerp(T.B, (i - 1) / (N - 1))
            b.UIGradient.Color = ColorSequence.new(col, col:Lerp(T.Card, 0.35))
            b.BackgroundTransparency = i == N and 0 or (0.15 + 0.5 * (1 - i / N))
            local size = UDim2.new(1 / N, -4, 0, h)
            if animated then
                Tween(b, 0.5, { Size = size }, Enum.EasingStyle.Back)
            else
                b.Size = size
            end
        end
    end
    function api:Push(v)
        table.remove(values, 1)
        table.insert(values, math.clamp(tonumber(v) or 0, 0, 100))
        render(true)
    end
    function api:SetNote(t)
        note.Text = tostring(t)
    end
    Hook(function()
        render(false)
    end)
    task.spawn(function()
        local tick = 0
        while card.Parent do
            -- time() is how long this client has been in the game; o.Start = an os.time() to count from instead
            local e = o.Start and math.max(0, math.floor(os.time() - o.Start)) or math.floor(time())
            clock.Text = string.format("%02d:%02d:%02d", math.floor(e / 3600), math.floor(e / 60) % 60, e % 60)
            tick += 1
            if not o.Note and tick % 5 == 0 then
                note.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers .. " players"
            end
            if o.Auto ~= false and tick % 3 == 0 then
                local ev = W._activity
                W._activity = 0
                local running = W:_runningCount()
                local level = 8 + running * 9 + ev * 14
                if running > 0 then
                    level += math.random(-4, 4)
                end
                api:Push(math.clamp(level, 3, 96))
            end
            task.wait(1)
        end
    end)
    return api
end

---------------------------------------------------------------------
-- Counters side by side: Tab:Counters({ { Name = "Tasks done" }, { Name = "Money earned", Format = "short" } })
-- returns apis: api:Set(v), api:Add(n), api.Value. The rate line works itself out.
---------------------------------------------------------------------
function Tab:Counters(list)
    list = list or {}
    local S, W = Theme.Style, self.Window
    local h = list.Height or 138
    local n = math.max(1, #list)
    local holder = New("Frame", {
        Name = "Counters",
        Size = UDim2.new(1, 0, 0, h),
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / n, -math.ceil(12 * (n - 1) / n), 1, 0),
        CellPadding = UDim2.fromOffset(12, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = holder,
    })
    local apis = {}
    for i, it in ipairs(list) do
        local card = UI.Card(holder, { Name = "Counter", LayoutOrder = i })
        Bind(Text({
            Name = "Label",
            Position = UDim2.fromOffset(16, 15),
            Size = UDim2.new(1, -32, 0, 16),
            Text = string.upper(it.Name or ""),
            TextSize = 11,
            FontFace = S.Mono,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        }), { TextColor3 = "Sub" })
        local value = Bind(Text({
            Name = "Value",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 16, 0.5, 4),
            Size = UDim2.new(1, -24, 0, 40),
            Text = "0",
            TextSize = 30,
            FontFace = S.Mono,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        }), { TextColor3 = "Text" })
        local vs = New("UIScale", { Parent = value })
        local rate = Text({
            Name = "Rate",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 16, 1, -15),
            Size = UDim2.new(1, -32, 0, 16),
            Text = "",
            TextSize = 11,
            FontFace = S.Mono,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        })
        local api = { Value = tonumber(it.Value) or 0, Name = it.Name, _hist = {} }
        local function rateText()
            local now = os.clock()
            local hist = api._hist
            while #hist > 1 and now - hist[1][1] > 60 do
                table.remove(hist, 1)
            end
            local first = hist[1]
            if not first or now - first[1] < 4 then
                return it.Hint or ("WAITING"), false
            end
            local per = (api.Value - first[2]) / (now - first[1]) * 60
            if per <= 0 then
                return "PAUSED", false
            end
            return "+" .. FormatNumber(per, "short") .. (" / min"), true
        end
        local function paintRate()
            local text, good = rateText()
            rate.Text = text
            rate.TextColor3 = good and Theme.T.AText or (Theme.T.Faint)
        end
        local function show(pop)
            if type(it.Format) == "function" then
                value.Text = tostring(it.Format(api.Value))
            else
                value.Text = FormatNumber(api.Value, it.Format)
            end
            if pop then
                vs.Scale = 1.16
                Tween(vs, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
            end
        end
        function api:Set(v)
            v = tonumber(v) or 0
            local changed = v ~= self.Value
            self.Value = v
            table.insert(self._hist, { os.clock(), v })
            show(changed)
            paintRate()
            if changed then
                W._activity += 1
            end
        end
        function api:Add(d)
            self:Set(self.Value + (tonumber(d) or 1))
        end
        table.insert(api._hist, { os.clock(), api.Value })
        Hook(function()
            paintRate()
        end)
        show(false)
        task.spawn(function()
            while card.Parent do
                task.wait(2)
                pcall(paintRate)
            end
        end)
        apis[i] = api
        apis[it.Name or i] = api
    end
    return apis
end

function Tab:Counter(o)
    return self:Counters({ o or {} })[1]
end

---------------------------------------------------------------------
-- Session goal: a ring of 40 ticks.
-- Tab:Goal({ Title = "Finish 10 tasks", Max = 10, Repeat = true }) -> api:Add(1), api:Set(n)
---------------------------------------------------------------------
function Tab:Goal(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local card = UI.Card(self:_host(), { Name = "Goal", Height = o.Height or 108, LayoutOrder = self:_next() })
    local x = 116
    local head = Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(x, 24),
        Size = UDim2.new(1, -x - 110, 0, 16),
        Text = string.upper(o.Label or "Session goal"),
        TextSize = 11,
        FontFace = S.Mono,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local title = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(x, 46),
        Size = UDim2.new(1, -x - (18), 0, 22),
        Text = o.Title or "Finish 10 tasks",
        TextSize = 15,
        FontFace = F(W_SEMI),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Text" })
    local noteL = Bind(Text({
        Name = "Note",
        AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.fromOffset(x, 72),
        Size = UDim2.new(1, -x - 18, 0, 16),
        Text = o.Note or "Each game decides what a task is",
        TextSize = 11,
        FontFace = S.Mono,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local api = { Value = 0, Max = math.max(1, tonumber(o.Max) or 10), Done = 0 }
    local count, cs, fill, ticks
    local ring = New("Frame", {
        Name = "Ring",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 18, 0.5, 0),
        Size = UDim2.fromOffset(80, 80),
        BackgroundTransparency = 1,
        Parent = card,
    })
    ticks = {}
    for i = 0, 39 do
        local a = i / 40 * math.pi * 2 - math.pi / 2
        local r = 35 / 88 * 80
        ticks[i + 1] = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r),
            Size = UDim2.fromOffset(7, 2),
            Rotation = math.deg(a),
            BackgroundColor3 = Theme.T.Track,
            BorderSizePixel = 0,
            Parent = ring,
        }, { Corner(1) })
    end
    count = Bind(Text({
        Name = "Count",
        Size = UDim2.fromScale(1, 1),
        Text = "0/10",
        TextSize = 15,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = ring,
    }), { TextColor3 = "Text" })
    cs = New("UIScale", { Parent = count })
    local function show(pop)
        local shown = api.Value
        if o.Repeat ~= false then
            shown = api.Value % api.Max
        end
        count.Text = shown .. "/" .. api.Max
        if fill then
            Tween(fill, 0.7, { Size = UDim2.fromScale(math.max(0.08, shown / api.Max), 1) }, Enum.EasingStyle.Back)
        end
        if ticks then
            local lit = math.floor(shown / api.Max * 40 + 0.5)
            for i, t in ipairs(ticks) do
                Tween(t, 0.3, { BackgroundColor3 = i <= lit and Theme.T.A or Theme.T.Track })
            end
        end
        if pop then
            cs.Scale = 1.2
            Tween(cs, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
        end
    end
    function api:Set(v)
        local before = math.floor(self.Value / self.Max)
        self.Value = math.max(0, tonumber(v) or 0)
        local after = math.floor(self.Value / self.Max)
        show(true)
        W._activity += 1
        if after > before then
            self.Done += after - before
            if W.Island and W.IslandNotify ~= false then
                W.Island:Notify({ Title = "Goal reached", Content = title.Text, Ok = true, Duration = 2.6 })
            end
            if o.Reached then
                task.spawn(o.Reached, self.Done)
            end
        end
    end
    function api:Add(d)
        self:Set(self.Value + (tonumber(d) or 1))
    end
    function api:SetMax(m)
        self.Max = math.max(1, tonumber(m) or self.Max)
        show(false)
    end
    function api:SetTitle(t)
        title.Text = tostring(t)
    end
    Hook(function()
        show(false)
    end)
    return api
end

---------------------------------------------------------------------
-- Activity log: newest line at the bottom, older lines fade out at the top.
-- api:Log(text). Toggles flipped by the user are logged too.
---------------------------------------------------------------------
function Tab:Activity(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local card = UI.Card(self:_host(), { Name = "Activity", Height = o.Height or 128, LayoutOrder = self:_next() })
    Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(16, 14),
        Size = UDim2.new(1, -32, 0, 14),
        Text = "ACTIVITY",
        TextSize = 12,
        FontFace = S.Title,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local box = New("CanvasGroup", {
        Name = "Lines",
        Position = UDim2.fromOffset(16, 36),
        Size = UDim2.new(1, -32, 1, -48),
        BackgroundTransparency = 1,
        Parent = card,
    })
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.45, 0), NSK(1, 0) }), Parent = box })
    local list = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = box,
    }, { List(5, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Bottom) })
    local api = { Lines = {} }
    local n = 0
    function api:Log(text)
        n += 1
        local e = math.floor(time())
        local line = New("Frame", {
            Size = UDim2.new(1, 0, 0, 15),
            BackgroundTransparency = 1,
            LayoutOrder = n,
            Parent = list,
        })
        Text({
            Size = UDim2.fromOffset(62, 15),
            Text = string.format("%02d:%02d:%02d", math.floor(e / 3600), math.floor(e / 60) % 60, e % 60),
            TextSize = 11,
            FontFace = S.Mono,
            TextColor3 = Theme.T.Faint,
            Parent = line,
        })
        local t = Text({
            Position = UDim2.fromOffset(68, 0),
            Size = UDim2.new(1, -68, 1, 0),
            Text = tostring(text),
            TextSize = 11,
            FontFace = S.Mono,
            TextColor3 = Theme.T.Label,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = line,
        })
        t.TextTransparency = 1
        t.Position = UDim2.fromOffset(68, 8)
        Tween(t, 0.35, { TextTransparency = 0, Position = UDim2.fromOffset(68, 0) })
        table.insert(self.Lines, line)
        while #self.Lines > 8 do
            table.remove(self.Lines, 1):Destroy()
        end
    end
    W._log = W._log or api
    if o.Welcome ~= false then
        api:Log("Session started")
    end
    return api
end

---------------------------------------------------------------------
-- Places (teleport list): compact cards with a GO button.
-- Tab:Places({ Items = { { Name = "Starter Island", Sub = "Lv 1" }, ... }, Current = 1, Callback = function(item, i) end })
---------------------------------------------------------------------
function Tab:Places(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local items = o.Items or {}
    local api = { Current = o.Current or 1, Items = items }
    local cards, mapDots = {}, {}
    local host = self:_host()

    local marker

    local grid = New("Frame", {
        Name = "Places",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = host,
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / 3, -7, 0, 58),
        CellPadding = UDim2.fromOffset(10, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = grid,
    })
    local function paint()
        local T = Theme.T
        for i, c in ipairs(cards) do
            local here = i == api.Current
            c.BtnText.Text = here and ("HERE") or ("GO")
            if here then
                c.Grad.Enabled = false
                c.Btn.BackgroundColor3 = T.A
                c.Btn.BackgroundTransparency = 0.88
                c.Edge.Color, c.Edge.Transparency = T.A, 0.66
                c.BtnText.TextColor3 = T.AText
            else
                c.Grad.Enabled = false
                c.Btn.BackgroundTransparency = 1
                c.Edge.Color, c.Edge.Transparency = WHITE, 0.9
                c.BtnText.TextColor3 = T.Label
            end
            if c.Here then
                c.Here.Visible = here
            end
        end
        for i, d in ipairs(mapDots) do
            d.BackgroundColor3 = i == api.Current and T.A or T.Track
        end
        if marker and api._spots[api.Current] then
            local m = api._spots[api.Current]
            Tween(marker, 0.6, { Position = UDim2.fromScale(m[1] / 100, m[2] / 100) }, Enum.EasingStyle.Back)
        end
        for i, c in ipairs(cards) do
            c.Btn.Size = UDim2.fromOffset(TextWidth(c.BtnText.Text, 11, "mono") + (22), 28)
        end
    end
    for i, it in ipairs(items) do
        local card = UI.Card(grid, { Name = "Place", LayoutOrder = i, Clip = false })
        local c = {}
        Bind(Text({ Position = UDim2.fromOffset(12, 11), Size = UDim2.new(1, -90, 0, 18), Text = it.Name, TextSize = 14, FontFace = F(W_SEMI), TextTruncate = Enum.TextTruncate.AtEnd, Parent = card }), { TextColor3 = "Text" })
        Bind(Text({ Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -90, 0, 14), Text = it.Sub or "", TextSize = 11, FontFace = S.Mono, Parent = card }), { TextColor3 = "Sub" })
        local btn = New("TextButton", {
            Name = "Go",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(52, 28),
            AutoButtonColor = false,
            Text = "",
            Parent = card,
        }, { Corner(S.R.Button) })
        c.Grad = AccentGradient(btn, 0)
        c.Edge = Stroke(WHITE, 1, 1, btn)
        UI.Shape(btn, "cut")
        c.BtnText = Text({ Size = UDim2.fromScale(1, 1), Text = "Go", TextSize = 11, FontFace = S.Mono, TextXAlignment = Enum.TextXAlignment.Center, Parent = btn })
        c.Btn = btn
        UI.Press(btn)
        W:_on(btn.MouseButton1Click, function()
            if api.Current == i then
                return
            end
            api:Set(i)
            if o.Callback then
                task.spawn(o.Callback, it, i)
            end
        end)
        cards[i] = c
    end
    function api:Set(i)
        if type(i) == "string" then
            for k, it in ipairs(items) do
                if it.Name == i then
                    i = k
                end
            end
        end
        self.Current = tonumber(i) or self.Current
        paint()
    end
    Hook(function()
        paint()
    end)
    return api
end

---------------------------------------------------------------------
-- Discord card: "COMMUNITY / Join the Discord", a line about it and COPY INVITE.
-- Copy puts the invite on the clipboard and asks the Discord app (if it's open) to show it.
-- Tab:Discord({ Invite = "https://discord.gg/xxxx", Name = "Community", Title = "Join the Discord", Text = "Keys, updates and new games first." })
---------------------------------------------------------------------
function Tab:Discord(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local BLURPLE = RGB(88, 101, 242)
    local invite = tostring(o.Invite or "")
    local code = string.match(invite, "discord%.gg/([%w%-]+)") or string.match(invite, "invite/([%w%-]+)") or invite
    local card = New("Frame", {
        Name = "Discord",
        Size = UDim2.new(1, 0, 0, 145),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    }, {
        Corner(S.R.Card),
        New("UIGradient", { Rotation = 35, Color = ColorSequence.new({ CSK(0, RGB(35, 42, 94)), CSK(0.7, RGB(21, 27, 58)), CSK(1, RGB(21, 27, 58)) }) }),
    })
    Stroke(RGB(62, 72, 150), 0.5, 1, card)
    UI.Shape(card, "cut")
    Icon("discord-lg", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 16, 1, 24),
        Size = UDim2.fromOffset(118, 118),
        Rotation = -12,
        ImageColor3 = WHITE,
        ImageTransparency = 0.93,
        Parent = card,
    })
    local tile = New("Frame", {
        Position = UDim2.fromOffset(16, 15),
        Size = UDim2.fromOffset(42, 42),
        BackgroundColor3 = BLURPLE,
        Parent = card,
    }, { Corner(S.R.Tile) })
    UI.Shape(tile, "cut")
    Icon("discord", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(24, 24),
        ImageColor3 = WHITE,
        Parent = tile,
    })
    Text({
        Name = "Label",
        Position = UDim2.fromOffset(70, 17),
        Size = UDim2.new(1, -86, 0, 14),
        Text = string.upper(o.Name or "Community"),
        Tracking = 0.16,
        TextSize = 11,
        FontFace = S.Title,
        TextColor3 = RGB(185, 195, 255),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    Text({
        Name = "Title",
        Position = UDim2.fromOffset(70, 33),
        Size = UDim2.new(1, -86, 0, 22),
        Text = o.Title or "Join the Discord",
        TextSize = 19,
        FontFace = S.TitleItalic,
        TextColor3 = Theme.T.Text,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    Text({
        Name = "Text",
        Position = UDim2.fromOffset(16, 67),
        Size = UDim2.new(1, -32, 0, 16),
        Text = o.Text or "Keys, updates and new games first.",
        TextSize = 13,
        FontFace = F(W_MED),
        TextColor3 = RGB(195, 203, 230),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    local btn = New("TextButton", {
        Name = "Join",
        Position = UDim2.fromOffset(16, 95),
        Size = UDim2.fromOffset(0, 34),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = RGB(124, 140, 255),
        AutoButtonColor = false,
        Text = "",
        Parent = card,
    }, { Corner(S.R.Button), Pad(0, 18, 0, 18), List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center) })
    UI.Shape(btn, "para")
    Icon("copy", { Size = UDim2.fromOffset(15, 15), ImageColor3 = RGB(10, 14, 24), LayoutOrder = 1, Parent = btn })
    Text({
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = string.upper(o.ButtonText or "Copy invite"),
        Tracking = 0.1,
        TextSize = 12,
        FontFace = S.Title,
        TextColor3 = RGB(10, 14, 24),
        LayoutOrder = 2,
        Parent = btn,
    })
    UI.Press(btn)
    UI.Hover(btn, btn, 0, 0.12)
    local api = { Invite = invite, Frame = card }
    function api:Join()
        local copied = type(setclipboard) == "function" and pcall(setclipboard, "https://discord.gg/" .. code)
        -- ask a running Discord app to open the invite (does nothing if Discord is closed)
        task.spawn(function()
            local req = (syn and syn.request) or (http and http.request) or http_request or request
            if type(req) == "function" then
                pcall(req, {
                    Url = "http://127.0.0.1:6463/rpc?v=1",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
                    Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", nonce = HttpService:GenerateGUID(false), args = { code = code } }),
                })
            end
        end)
        W:Notify({
            Title = copied and "Discord invite copied" or "Join our Discord",
            Content = copied and "Paste it in your browser to join" or ("discord.gg/" .. code),
            Icon = "discord",
            Ok = true,
        })
        if o.Callback then
            task.spawn(o.Callback)
        end
    end
    W:_on(btn.MouseButton1Click, function()
        api:Join()
    end)
    table.insert(W._cmds, { Title = "Join Discord", Group = self.Name, Rank = 2, Right = function()
        return "Copy"
    end, Run = function()
        api:Join()
    end })
    return api
end

-- >>> Extras.lua
---------------------------------------------------------------------
-- Extras: text scramble and the command palette
---------------------------------------------------------------------

-- Letters resolve from random glyphs into the real text
function UI.Scramble(label, text, duration)
    local glyphs = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/<>#_"
    local token = {}
    UI._scramble = UI._scramble or setmetatable({}, { __mode = "k" })
    UI._scramble[label] = token
    task.spawn(function()
        local start = os.clock()
        while UI._scramble[label] == token do
            local p = math.clamp((os.clock() - start) / (duration or 0.4), 0, 1)
            local shown = math.floor(#text * p)
            local out = string.sub(text, 1, shown)
            for i = shown + 1, #text do
                local ch = string.sub(text, i, i)
                if ch == " " then
                    out ..= " "
                else
                    local r = math.random(1, #glyphs)
                    out ..= string.sub(glyphs, r, r)
                end
            end
            label.Text = out
            if p >= 1 then
                break
            end
            task.wait(0.03)
        end
        if UI._scramble[label] == token then
            label.Text = text
        end
    end)
end

-- Kept for older scripts: the HUD look has no backdrop
function Window:SetBackdrop(on)
    self.BackdropOn = on and true or false
end

---------------------------------------------------------------------
-- Command palette (Search / Ctrl+K): find toggles, buttons and tabs and run them
---------------------------------------------------------------------
function UI.CommandPalette(W)
    local S = W.S
    local pal = { Open = false, Sel = 1, Items = {}, Rows = {} }
    local overlay = New("TextButton", {
        Name = "Search",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = RGB(5, 7, 13),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        Visible = false,
        ZIndex = 40,
        Parent = W.Main,
    })
    local panel = New("Frame", {
        Name = "Panel",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 34),
        Size = UDim2.fromOffset(480, 66),
        ClipsDescendants = true,
        ZIndex = 41,
        Parent = overlay,
    }, { Corner(S.R.Menu) })
    Bind(panel, { BackgroundColor3 = "Card" })
    local pedge = Stroke(WHITE, 0, 1, panel)
    local pg = New("UIGradient", { Rotation = 20, Parent = pedge })
    Hook(function(T)
        pg.Color = ColorSequence.new({ CSK(0, T.A), CSK(0.3, T.Border), CSK(0.7, T.Border), CSK(1, T.B) })
    end)
    UI.Shape(panel, "cut", { C = 16, Corners = "tr bl" })
    local psc = New("UIScale", { Parent = panel })
    Bind(Icon("search", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 16, 0, 27),
        Size = UDim2.fromOffset(18, 18),
        ZIndex = 42,
        Parent = panel,
    }), { ImageColor3 = "Sub" })
    local box = New("TextBox", {
        Name = "Query",
        Position = UDim2.fromOffset(46, 0),
        Size = UDim2.new(1, -110, 0, 54),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Search features, tabs, places",
        TextSize = 15,
        FontFace = F(W_SEMI),
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 42,
        Parent = panel,
    })
    Bind(box, { TextColor3 = "Text", PlaceholderColor3 = "Sub" })
    local esc = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0, 27),
        Size = UDim2.fromOffset(34, 20),
        ZIndex = 42,
        Parent = panel,
    }, { Corner(2) })
    Bind(esc, { BackgroundColor3 = "Chip" })
    Bind(Text({ Size = UDim2.fromScale(1, 1), Text = "ESC", TextSize = 10, FontFace = S.MonoBold, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 43, Parent = esc }), { TextColor3 = "Label" })
    Bind(New("Frame", { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, ZIndex = 42, Parent = panel }), { BackgroundColor3 = "RowLine" })
    local list = New("Frame", {
        Name = "Results",
        Position = UDim2.fromOffset(6, 60),
        Size = UDim2.new(1, -12, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 42,
        Parent = panel,
    }, { List(2) })
    local empty = Bind(Text({
        Position = UDim2.fromOffset(18, 60),
        Size = UDim2.new(1, -36, 0, 44),
        Text = "Nothing matches that.",
        TextSize = 13,
        FontFace = F(W_MED),
        Visible = false,
        ZIndex = 42,
        Parent = panel,
    }), { TextColor3 = "Sub" })

    local function paintSel()
        for i, r in ipairs(pal.Rows) do
            r.BackgroundTransparency = i == pal.Sel and 0 or 1
        end
    end
    local function build()
        for _, r in ipairs(pal.Rows) do
            r:Destroy()
        end
        table.clear(pal.Rows)
        local q = string.lower(Trim(box.Text))
        local sorted = table.clone(W._cmds)
        for i, c in ipairs(sorted) do
            c._i = c._i or i
        end
        table.sort(sorted, function(a, b)
            if (a.Rank or 9) ~= (b.Rank or 9) then
                return (a.Rank or 9) < (b.Rank or 9)
            end
            return a._i < b._i
        end)
        local out = {}
        for _, c in ipairs(sorted) do
            if q == "" or string.find(string.lower(c.Title), q, 1, true) then
                table.insert(out, c)
            end
            if (q == "" and #out >= 6) or #out >= 7 then
                break
            end
        end
        pal.Items = out
        pal.Sel = math.clamp(pal.Sel, 1, math.max(1, #out))
        local T = Theme.T
        for i, c in ipairs(out) do
            local r = New("TextButton", {
                Name = "Result",
                Size = UDim2.new(1, 0, 0, 42),
                BackgroundColor3 = T.MenuSel,
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                LayoutOrder = i,
                ZIndex = 43,
                Parent = list,
            }, { Corner(2) })
            Text({ Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -170, 1, 0), Text = c.Title, TextSize = 14, FontFace = F(W_BOLD), TextColor3 = T.Text, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 44, Parent = r })
            Text({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -54, 0, 0),
                Size = UDim2.fromOffset(110, 42),
                Text = string.upper(c.Group or ""),
                TextSize = 11,
                FontFace = S.Title,
                TextColor3 = T.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 44,
                Parent = r,
            })
            Text({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 0),
                Size = UDim2.fromOffset(36, 42),
                Text = c.Right and string.upper(c.Right()) or "",
                TextSize = 11,
                FontFace = S.MonoBold,
                TextColor3 = (c.Hot and c.Hot()) and T.AText or T.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 44,
                Parent = r,
            })
            r.MouseEnter:Connect(function()
                pal.Sel = i
                paintSel()
            end)
            r.MouseButton1Click:Connect(function()
                pal:Run(c)
            end)
            pal.Rows[i] = r
        end
        empty.Visible = #out == 0
        Tween(panel, 0.25, { Size = UDim2.fromOffset(480, 60 + (#out == 0 and 48 or #out * 44) + 6) })
        paintSel()
    end
    function pal:Run(c)
        self:Close()
        task.spawn(function()
            pcall(c.Run)
        end)
    end
    function pal:Show()
        if self.Open then
            return
        end
        if not W.Visible then
            W:SetVisible(true)
        end
        self.Open = true
        box.Text = ""
        self.Sel = 1
        overlay.Visible = true
        overlay.BackgroundTransparency = 1
        Tween(overlay, 0.25, { BackgroundTransparency = 0.28 })
        psc.Scale = 0.92
        Tween(psc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
        build()
        task.defer(function()
            box:CaptureFocus()
        end)
    end
    function pal:Close()
        if not self.Open then
            return
        end
        self.Open = false
        box:ReleaseFocus()
        Tween(overlay, 0.2, { BackgroundTransparency = 1 })
        Tween(psc, 0.2, { Scale = 0.95 })
        task.delay(0.2, function()
            if not self.Open then
                overlay.Visible = false
            end
        end)
    end
    overlay.MouseButton1Click:Connect(function()
        pal:Close()
    end)
    box:GetPropertyChangedSignal("Text"):Connect(function()
        if pal.Open then
            pal.Sel = 1
            build()
        end
    end)
    box.FocusLost:Connect(function(enter)
        if enter and pal.Open and pal.Items[pal.Sel] then
            pal:Run(pal.Items[pal.Sel])
        end
    end)
    W:_on(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        local k = input.KeyCode
        if pal.Open then
            if k == Enum.KeyCode.Escape then
                pal:Close()
            elseif k == Enum.KeyCode.Down then
                pal.Sel = math.min(pal.Sel + 1, #pal.Items)
                paintSel()
            elseif k == Enum.KeyCode.Up then
                pal.Sel = math.max(pal.Sel - 1, 1)
                paintSel()
            end
        elseif k == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            pal:Show()
        end
    end)
    pal.Box = box
    return pal
end

function Window:OpenSearch()
    if self.Cmd then
        self.Cmd:Show()
    end
end

-- >>> Settings.lua
---------------------------------------------------------------------
-- Built-in Settings tab in two columns: Appearance + About on the left,
-- Behaviour + Config on the right. Columns stack when the window is compact.
---------------------------------------------------------------------

-- "Hub colour": one card per palette, the picked one has a gradient edge and a check
function Section:Swatches()
    local S, W = Theme.Style, self.Window
    local set = SlimeUI.Palettes
    local row = UI.Row(self, {
        Name = "Hub colour",
        Description = "Tints tabs, toggles, bars and the island",
        Height = 120,
        Right = 16,
        Kind = "Swatches",
    })
    local grid = New("Frame", {
        Name = "Swatches",
        Position = UDim2.fromOffset(16, 62),
        Size = UDim2.new(1, -32, 0, 44),
        BackgroundTransparency = 1,
        Parent = row,
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / 3, -6, 1, 0),
        CellPadding = UDim2.fromOffset(8, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = grid,
    })
    local buttons = {}
    local api = { Buttons = buttons }
    local function paint()
        local T = Theme.T
        for name, b in pairs(buttons) do
            local on = W.Palette == name
            b.Grad.Enabled = on
            b.Stroke.Color = on and WHITE or T.Track
            b.Label.TextColor3 = on and T.Text or T.Sub
            b.Check.Visible = on
        end
    end
    for i, name in ipairs(set.Order) do
        local p = set[name]
        local b = New("TextButton", {
            Name = name,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = i,
            Parent = grid,
        }, { Corner(S.R.Field) })
        Bind(b, { BackgroundColor3 = "Field" })
        local st = Stroke(WHITE, 0, 1, b)
        local grad = New("UIGradient", { Color = ColorSequence.new(p.A, p.B), Parent = st })
        UI.Shape(b, "cut")
        UI.Shape(New("Frame", {
            Name = "Bar",
            Position = UDim2.fromOffset(8, 7),
            Size = UDim2.new(1, -16, 0, 12),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = b,
        }, { Corner(2), New("UIGradient", { Color = ColorSequence.new(p.A, p.B) }) }), "para")
        local label = Text({
            Name = "Label",
            Position = UDim2.fromOffset(8, 23),
            Size = UDim2.new(1, -30, 0, 14),
            Text = string.upper(name),
            Tracking = 0.12,
            TextSize = 11,
            FontFace = S.Title,
            Parent = b,
        })
        local check = Icon("check", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -8, 0, 23),
            Size = UDim2.fromOffset(13, 13),
            ImageColor3 = p.A,
            Visible = false,
            Parent = b,
        })
        UI.Press(b)
        buttons[name] = { Frame = b, Stroke = st, Grad = grad, Label = label, Check = check or New("Frame", { Visible = false }) }
        W:_on(b.MouseButton1Click, function()
            api:Set(name)
        end)
    end
    function api:Set(name)
        if W.Palette == name or not W:SetPalette(name) then
            return
        end
        if W.Island then
            W.Island:Notify({ Title = "Colour: " .. name, Content = "Applied to every control", Ok = true })
        end
    end
    Hook(function()
        paint()
    end)
    return api
end

-- Config name field, SAVE / LOAD, the saved configs as chips and a status line
function Section:ConfigBox()
    local S, W = Theme.Style, self.Window
    local sec = self
    local row = UI.Row(self, { Height = 134, Kind = "Config", SearchName = "Config name save load" })
    Bind(Text({
        Name = "Label",
        Position = UDim2.fromOffset(16, 13),
        Size = UDim2.new(1, -32, 0, 14),
        Text = "CONFIG NAME",
        Tracking = 0.16,
        TextSize = 11,
        FontFace = S.Title,
        Parent = row,
    }), { TextColor3 = "Label" })
    local field = New("Frame", {
        Name = "Field",
        Position = UDim2.fromOffset(16, 33),
        Size = UDim2.new(1, -32 - 156, 0, 36),
        Parent = row,
    }, { Corner(S.R.Field) })
    Bind(field, { BackgroundColor3 = "Field" })
    local fst = Stroke(WHITE, 0, 1, field)
    UI.Shape(field, "cut")
    local box = New("TextBox", {
        Name = "Box",
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -20, 1, 0),
        BackgroundTransparency = 1,
        Text = "default",
        PlaceholderText = "default",
        ClearTextOnFocus = false,
        TextSize = 14,
        FontFace = F(W_SEMI),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = field,
    })
    Bind(box, { TextColor3 = "Text", PlaceholderColor3 = "Faint" })
    local function button(name, x, primary)
        local b = New("TextButton", {
            Name = name,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, x, 0, 33),
            Size = UDim2.fromOffset(72, 36),
            AutoButtonColor = false,
            Text = "",
            Parent = row,
        }, { Corner(S.R.Button) })
        local label = Text({
            Size = UDim2.fromScale(1, 1),
            Text = string.upper(name),
            Tracking = 0.12,
            TextSize = 12,
            FontFace = S.Title,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = b,
        })
        UI.Shape(b, "para")
        if primary then
            b.BackgroundColor3 = WHITE
            AccentGradient(b, 0)
            Bind(label, { TextColor3 = "Ink" })
        else
            Bind(b, { BackgroundColor3 = "Button" })
            Bind(label, { TextColor3 = "Heading" })
            UI.HoverColor(b, b, "Button", "Hover")
        end
        UI.Press(b)
        return b
    end
    local saveBtn = button("Save", -16 - 78, true)
    local loadBtn = button("Load", -16, false)
    local chips = New("Frame", {
        Name = "Saved",
        Position = UDim2.fromOffset(16, 79),
        Size = UDim2.new(1, -32, 0, 20),
        BackgroundTransparency = 1,
        Parent = row,
    }, { List(5, Enum.FillDirection.Horizontal) })
    local dot = UI.Diamond(row, 6, Theme.T.Sub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(20, 116) })
    local note = Text({
        Name = "Note",
        Position = UDim2.fromOffset(32, 109),
        Size = UDim2.new(1, -48, 0, 14),
        Text = "Stores every option that has a flag",
        TextSize = 11,
        FontFace = S.Mono,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = row,
    })
    local api = { Box = box, SaveButton = saveBtn, LoadButton = loadBtn, Note = note, Saved = {} }
    local noteKind = "idle"
    local function paint()
        local T = Theme.T
        local col = noteKind == "ok" and T.AText or (noteKind == "bad" and T.DangerText or T.Sub)
        note.TextColor3 = col
        dot.BackgroundColor3 = col
        fst.Color = box:IsFocused() and T.A or T.FieldLine
        for _, c in ipairs(chips:GetChildren()) do
            if c:IsA("TextButton") then
                local on = c.Name == box.Text
                c.BackgroundColor3 = on and T.MenuSel or T.Control
                c.Label.TextColor3 = on and T.AText or T.Label
            end
        end
    end
    local function setNote(text, kind)
        note.Text = text
        noteKind = kind or "idle"
        paint()
    end
    local function name()
        local n = Trim(box.Text)
        n = string.gsub(n, "[^%w%s%-_]", "")
        return n ~= "" and n or "default"
    end
    function api:Refresh()
        for _, c in ipairs(chips:GetChildren()) do
            if c:IsA("TextButton") then
                c:Destroy()
            end
        end
        table.clear(self.Saved)
        if typeof(listfiles) == "function" then
            local ok, files = pcall(listfiles, SlimeUI.Folder .. "/configs")
            if ok and type(files) == "table" then
                for _, f in ipairs(files) do
                    local n = string.match(tostring(f), "([^/\\]+)%.json$")
                    if n then
                        table.insert(self.Saved, n)
                    end
                end
            end
        end
        table.sort(self.Saved)
        for i, n in ipairs(self.Saved) do
            if i > 5 then
                break
            end
            local c = New("TextButton", {
                Name = n,
                Size = UDim2.fromOffset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                AutoButtonColor = false,
                Text = "",
                LayoutOrder = i,
                Parent = chips,
            }, { Corner(S.R.Chip), Pad(0, 12, 0, 12) })
            UI.Shape(c, "para")
            Text({ Name = "Label", Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = n, TextSize = 12, FontFace = F(W_SEMI), Parent = c })
            W:_on(c.MouseButton1Click, function()
                box.Text = n
                paint()
            end)
        end
        sec:SetChip(#self.Saved .. " SAVED")
        paint()
    end
    function api:Save()
        local n = name()
        local ok = W:SaveConfig(n)
        setNote(ok and ("Saved \"" .. n .. "\"") or ("Couldn't save \"" .. n .. "\""), ok and "ok" or "bad")
        self:Refresh()
        return ok
    end
    function api:Load()
        local n = name()
        local ok = W:LoadConfig(n)
        setNote(ok and ("Loaded \"" .. n .. "\"") or ("No config called \"" .. n .. "\""), ok and "ok" or "bad")
        return ok
    end
    W:_on(saveBtn.MouseButton1Click, function()
        api:Save()
    end)
    W:_on(loadBtn.MouseButton1Click, function()
        api:Load()
    end)
    W:_on(box.Focused, paint)
    W:_on(box.FocusLost, paint)
    W:_on(box:GetPropertyChangedSignal("Text"), paint)
    Hook(function()
        paint()
    end)
    api:Refresh()
    return api
end

function Window:_buildSettings()
    local tab = self:Tab({
        Name = "Settings",
        Icon = "sliders-horizontal",
        Description = "How the hub looks and behaves. Saved on this device.",
        _order = 1e6,
        _settings = true,
    })
    self.SettingsTab = tab
    local left, right = tab:Columns(2)

    local look = left:Section("Appearance", { Color = "A" })
    self.Swatches = look:Swatches()
    look:Slider({
        Name = "UI scale",
        Description = "Window size on screen",
        Min = 60,
        Max = 130,
        Increment = 5,
        Default = 100,
        Suffix = "%",
        Callback = function(v)
            self:SetScale(v / 100)
        end,
    })
    look:Toggle({
        Name = "Background blur",
        Description = "Blur the game behind the window",
        Default = self.BlurEnabled,
        Callback = function(v)
            self:SetBlur(v)
        end,
    })
    Hook(function()
        look:SetChip(string.upper(self.Palette or Theme.Palette))
    end)

    local about = left:Section("About", { Color = "DangerText", Chip = "V" .. tostring(SlimeUI.Version) })
    about:Button({
        Name = "Unload",
        Description = "Close the hub and stop every feature",
        ButtonText = "Unload",
        Style = "Danger",
        Callback = function()
            self:Destroy()
        end,
    })

    local beh = right:Section("Behaviour", { Color = "B" })
    beh:Toggle({
        Name = "Island notifications",
        Description = "Show feature changes in the top pill",
        Default = self.IslandNotify,
        Callback = function(v)
            self.IslandNotify = v
            self:_saveLook()
            if v and self.Island then
                self.Island:Notify({ Title = "Notifications on", Content = "Changes show up here", Ok = true })
            end
        end,
    })
    beh:Keybind({
        Name = "Show / hide key",
        Description = "Opens and closes the window",
        Default = self.ToggleKey,
        Changed = function(k)
            self.ToggleKey = k
        end,
    })
    beh:Button({
        Name = "Intro",
        Description = "Play the opening animation again",
        ButtonText = "Replay",
        ButtonIcon = "rotate-ccw",
        Callback = function()
            self:ReplayIntro()
        end,
    })

    if typeof(writefile) == "function" then
        local cfg = right:Section("Config", { Color = "Yellow", Chip = "0 SAVED" })
        self.ConfigBox = cfg:ConfigBox()
    end
end

---------------------------------------------------------------------
-- Config: every option with a Flag is saved as JSON in <Folder>/configs/<name>.json
---------------------------------------------------------------------
function Window:SaveConfig(name)
    if typeof(writefile) ~= "function" then
        return false
    end
    local data = {}
    for flag, api in pairs(SlimeUI.Options) do
        local v = api.Value
        if typeof(v) == "EnumItem" then
            v = { __enum = "KeyCode", name = v.Name }
        end
        if v ~= nil then
            data[flag] = v
        end
    end
    return WriteJSON(SlimeUI.Folder .. "/configs/" .. tostring(name or "default") .. ".json", data)
end

function Window:LoadConfig(name)
    local data = ReadJSON(SlimeUI.Folder .. "/configs/" .. tostring(name or "default") .. ".json")
    if not data then
        return false
    end
    for flag, v in pairs(data) do
        local api = SlimeUI.Options[flag]
        if api and api.Set then
            if type(v) == "table" and v.__enum == "KeyCode" then
                v = Enum.KeyCode[v.name]
            end
            pcall(api.Set, api, v)
        end
    end
    return true
end

-- >>> Intro.lua
---------------------------------------------------------------------
-- Startup and the intro (mockup "Intro load UI"): logo in a turning ring, title, game,
-- a boot panel with four steps and 24 cells counting to 100 %, then the window opens
-- from a line and the island extends at the top.
---------------------------------------------------------------------
function Window:_start()
    local opts = self.Opts
    if opts.Island ~= false then
        self.Island = UI.Island(self)
    end
    self.Cmd = UI.CommandPalette(self)
    table.insert(self._cmds, {
        Title = "Replay intro",
        Group = "Look",
        Rank = 4,
        Run = function()
            self:ReplayIntro()
        end,
    })
    task.defer(function()
        if not self.Current then
            local first
            for _, t in ipairs(self.Tabs) do
                if not first or t.Order < first.Order then
                    first = t
                end
            end
            if first then
                self:SelectTab(first)
            end
        end
    end)
    if opts.Intro == false or opts.Loader == false then
        task.defer(function()
            self:_open(false)
        end)
    else
        task.defer(function()
            self:_intro()
        end)
    end
end

function Window:_open(fromIntro)
    if self.Destroyed then
        return
    end
    self._introShow = fromIntro
    self:SetVisible(true)
    self._introRunning = false
    self:_afterOpen()
end

-- after the window is up: cards slide in, the island appears
function Window:_afterOpen()
    task.delay(0.1, function()
        if self.Current and not self.Destroyed then
            UI.Pop(self.Current.Page)
            UI.Scramble(self.HeadTitle, string.upper(self.Current.Name), 0.42)
        end
    end)
    if self.Island then
        task.delay(0.6, function()
            if self.Destroyed then
                return
            end
            if self.Island.Root.Visible then
                self.Island:Gulp()
                self.Island:Refresh()
            else
                self.Island:Bud()
            end
        end)
    end
end

function Window:_intro()
    if self.Destroyed then
        return
    end
    self._introRunning = true
    self:_blur(self.BlurEnabled)
    local S, T = self.S, Theme.T
    local cx, cy = self:_screenRect()
    local vpH = self.Gui.AbsoluteSize.Y
    local fit = math.clamp((vpH - 40) / 450, 0.6, 1)
    local root = New("Frame", { Name = "Intro", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 60, Parent = self.Gui })
    local dim = New("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(5, 7, 13), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 60, Parent = root })
    Tween(dim, 0.4, { BackgroundTransparency = 0.45 })
    local loader = New("CanvasGroup", {
        Name = "Loader",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(cx, cy + 14),
        Size = UDim2.fromOffset(400, 452),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        ZIndex = 61,
        Parent = root,
    })
    New("UIScale", { Scale = fit, Parent = loader })
    self.IntroLoader = loader

    -- logo in a turning ring, title, game, underline
    local mark = New("Frame", { Name = "Mark", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1, ZIndex = 62, Parent = loader })
    local markScale = New("UIScale", { Scale = 0.4, Parent = mark })
    local ring = New("Frame", { Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(46, 46), Rotation = 45, BackgroundTransparency = 1, ZIndex = 62, Parent = mark })
    Bind(Stroke(WHITE, 0.45, 1, ring), { Color = "A" })
    Scroll(ring, 3.6, { Rotation = 405 })
    UI.Logo(mark, self, UDim2.fromOffset(42, 42), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 63, Hole = "Window" })
    Text({ Name = "Title", Position = UDim2.fromOffset(0, 71), Size = UDim2.new(1, 0, 0, 42), Text = string.upper(self.Title), Tracking = 0.06, TextSize = 32, FontFace = S.TitleItalic, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 62, Parent = loader })
    Text({ Name = "Game", Position = UDim2.fromOffset(0, 113), Size = UDim2.new(1, 0, 0, 16), Text = string.upper(self.Subtitle), Tracking = 0.18, TextSize = 12, FontFace = F(W_SEMI), TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 62, Parent = loader })
    local stubs = New("Frame", { Name = "Underline", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 138), Size = UDim2.fromOffset(116, 4), BackgroundTransparency = 1, ZIndex = 62, Parent = loader })
    local sx = 0
    for i, sw in ipairs({ 8, 14, 56, 14, 8 }) do
        local bar = New("Frame", { Position = UDim2.fromOffset(sx, 0), Size = UDim2.fromOffset(sw, 4), BackgroundColor3 = WHITE, BackgroundTransparency = (i == 3 and 0) or ((i == 2 or i == 4) and 0.5) or 0.75, BorderSizePixel = 0, ZIndex = 62, Parent = stubs })
        if i == 3 then
            AccentGradient(bar, 0)
        else
            Bind(bar, { BackgroundColor3 = i < 3 and "A" or "B" })
        end
        UI.Shape(bar, "para")
        sx += sw + 4
    end

    -- boot panel
    -- card: 1 px border, 40 px head + line, steps (padding 8 16 4, 35 px rows), then progress (padding 10 16 16)
    local panel = New("Frame", { Name = "Boot", Position = UDim2.fromOffset(0, 164), Size = UDim2.new(1, 0, 0, 261), ZIndex = 62, Parent = loader })
    Bind(panel, { BackgroundColor3 = "Island" })
    local pedge = Stroke(WHITE, 0, 1, panel)
    local pg = New("UIGradient", { Rotation = 35, Parent = pedge })
    Hook(function(TT)
        pg.Color = ColorSequence.new({ CSK(0, TT.A), CSK(0.22, TT.Border), CSK(0.78, TT.Border), CSK(1, TT.B) })
    end)
    UI.Shape(panel, "cut", { C = 16, Corners = "tr bl" })
    UI.Brackets(panel)
    local head = New("Frame", { Name = "Head", Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 62, Parent = panel })
    local hg = New("UIGradient", { Rotation = 90, Parent = head })
    Hook(function(TT)
        hg.Color = ColorSequence.new(TT.Head, TT.Island)
    end)
    UI.Shape(head, "cut", { C = 16, Corners = "tr" })
    Bind(New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, ZIndex = 63, Parent = head }), { BackgroundColor3 = "SideLine" })
    UI.Sweep(head, 64)
    UI.Diamond(head, 7, "A", { Position = UDim2.new(0, 17, 0.5, 0), ZIndex = 63 })
    Text({ Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -150, 1, 0), Text = "BOOT SEQUENCE", Tracking = 0.16, TextSize = 12, FontFace = S.Title, TextColor3 = T.Heading, ZIndex = 63, Parent = head })
    local info = self.KeyInfo
    local tier = type(info) == "table" and (info.Tier == "premium" and "PREMIUM" or "FREE") or "NO KEY"
    local chip = New("Frame", { Name = "Tier", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(0, 21), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = tier == "PREMIUM" and T.Yellow or (tier == "FREE" and WHITE or T.Chip), ZIndex = 63, Parent = head }, { Pad(0, 12, 0, 12) })
    if tier == "FREE" then
        AccentGradient(chip, 0)
    end
    UI.Shape(chip, "para")
    Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = tier, Tracking = 0.08, TextSize = 11, FontFace = S.MonoBold, TextColor3 = tier == "PREMIUM" and T.YellowInk or (tier == "FREE" and T.Ink or T.Label), ZIndex = 64, Parent = chip })

    local function featureCount()
        local n = 0
        for _ in pairs(self.Options) do
            n += 1
        end
        return n
    end
    local function tabCount()
        local n = 0
        for _, t in ipairs(self.Tabs) do
            if not t.IsSettings then
                n += 1
            end
        end
        return n
    end
    local steps = {
        { Name = "CHECKING GAME", Msg = "Reading the game", Value = function()
            return string.upper(self.Subtitle)
        end },
        { Name = "LOADING FEATURES", Msg = "Loading features", Value = function()
            local n = featureCount()
            return n .. (n == 1 and " FEATURE" or " FEATURES")
        end },
        { Name = "BUILDING WINDOW", Msg = "Building the window", Value = function()
            local n = tabCount()
            return n .. (n == 1 and " TAB" or " TABS")
        end },
        { Name = "ISLAND", Msg = "Placing the island", Value = function()
            return self.Island and "TOP CENTRE" or "OFF"
        end },
    }
    for i, st in ipairs(steps) do
        local r = New("Frame", { Name = "Step", Position = UDim2.fromOffset(17, 50 + (i - 1) * 35), Size = UDim2.new(1, -34, 0, 35), BackgroundTransparency = 1, ZIndex = 63, Parent = panel })
        if i < #steps then
            Bind(New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, ZIndex = 63, Parent = r }), { BackgroundColor3 = "RowLine" })
        end
        st.Num = Text({ Size = UDim2.fromOffset(20, 34), Text = string.format("%02d", i), TextSize = 11, FontFace = S.MonoBold, TextColor3 = T.Faint, ZIndex = 64, Parent = r })
        st.Label = Text({ Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -190, 0, 34), Text = st.Name, Tracking = 0.12, TextSize = 12, FontFace = S.Title, TextColor3 = T.Faint, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 64, Parent = r })
        st.Val = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -30, 0, 0), Size = UDim2.fromOffset(150, 34), Text = "...", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Faint, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 64, Parent = r })
        st.Check = Icon("check", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(1, -9, 0, 10), Size = UDim2.fromOffset(14, 14), ImageColor3 = T.A, Visible = false, ZIndex = 64, Parent = r })
        st.Spin = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -9, 0, 17), Size = UDim2.fromOffset(8, 8), Rotation = 45, BackgroundTransparency = 1, Visible = false, ZIndex = 64, Parent = r })
        Stroke(T.B, 0, 2, st.Spin)
        Scroll(st.Spin, 0.8, { Rotation = 405 })
        st.Dot = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -9, 0, 17), Size = UDim2.fromOffset(5, 5), Rotation = 45, BackgroundColor3 = T.Track, BorderSizePixel = 0, ZIndex = 64, Parent = r })
    end
    local msg = Text({ Name = "Message", Position = UDim2.fromOffset(17, 204), Size = UDim2.new(1, -120, 0, 22), Text = "", Tracking = 0.08, TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, ZIndex = 63, Parent = panel })
    local caret = Text({ Name = "Caret", Position = UDim2.fromOffset(17, 204), Size = UDim2.fromOffset(10, 22), Text = "_", TextSize = 11, FontFace = S.MonoBold, TextColor3 = T.A, ZIndex = 63, Parent = panel })
    Loop(caret, 0.5, { TextTransparency = 0.75 })
    local pctBox = New("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -17, 0, 194), Size = UDim2.fromOffset(90, 32), BackgroundTransparency = 1, ZIndex = 63, Parent = panel }, {
        List(2, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom),
    })
    local pct = Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "0", TextSize = 22, FontFace = S.TitleItalic, TextColor3 = T.AText, LayoutOrder = 1, ZIndex = 64, Parent = pctBox })
    Text({ Size = UDim2.fromOffset(10, 18), Text = "%", TextSize = 12, FontFace = S.MonoBold, TextColor3 = T.Sub, LayoutOrder = 2, ZIndex = 64, Parent = pctBox })
    local _, cells = UI.Cells(panel, 24, nil, nil, 2, { Name = "Progress", Position = UDim2.fromOffset(17, 234), Size = UDim2.fromOffset(368, 10), ZIndex = 63, Off = T.Track })
    Text({ Name = "Version", Position = UDim2.fromOffset(0, 437), Size = UDim2.new(0.5, 0, 0, 14), Text = "SLIMEUI V" .. string.match(SlimeUI.Version, "^%d+"), Tracking = 0.1, TextSize = 10.5, FontFace = S.Mono, TextColor3 = T.Faint, ZIndex = 62, Parent = loader })
    local keyName = self.ToggleKey and UI.KeyShort(self.ToggleKey) or "THE KEY"
    Text({ Name = "Hint", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 437), Size = UDim2.new(0.5, 0, 0, 14), Text = keyName .. " HIDES THE HUB", Tracking = 0.1, TextSize = 10.5, FontFace = S.Mono, TextColor3 = T.Faint, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 62, Parent = loader })

    local function paintSteps(p)
        local TT = Theme.T
        local at = math.min(#steps, math.floor(p / 25) + 1)
        for i, st in ipairs(steps) do
            local done = p >= i * 25
            local active = not done and i == at
            if done and not st.Done then
                st.Done = true
                local ok, v = pcall(st.Value)
                st.Val.Text = ok and tostring(v) or "OK"
            elseif active then
                st.Val.Text = "RUNNING"
            end
            st.Check.Visible, st.Spin.Visible, st.Dot.Visible = done, active, not done and not active
            st.Num.TextColor3 = (done or active) and TT.AText or TT.Faint
            st.Label.TextColor3 = done and TT.Heading or (active and TT.Text or TT.Faint)
            st.Val.TextColor3 = done and TT.Sub or (active and TT.B or TT.Faint)
        end
        local m = p >= 100 and "Ready" or steps[at].Msg
        if msg:GetAttribute("PlainText") ~= m then
            Track(msg, m)
        end
        caret.Position = UDim2.fromOffset(17 + TextWidth(m, 11, "mono", 0.08), 204)
        pct.Text = tostring(p)
        UI.PaintCells(cells, p / 100, TT.A, TT.Track, p < 100 and TT.B or TT.A)
    end
    paintSteps(0)
    Tween(loader, 0.45, { GroupTransparency = 0, Position = UDim2.fromOffset(cx, cy) })
    Tween(markScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
    task.spawn(function()
        local p = 0
        task.wait(0.25)
        while p < 100 and not self.Destroyed do
            p = math.min(100, p + 2 + math.random(0, 2))
            paintSteps(p)
            task.wait(0.045)
        end
        task.wait(0.35)
        if self.Destroyed then
            return
        end
        Tween(loader, 0.28, { GroupTransparency = 1, Position = UDim2.fromOffset(cx, cy - 12) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween(dim, 0.5, { BackgroundTransparency = 1 })
        task.wait(0.16)
        self:_crtOpen()
        task.delay(0.5, function()
            root:Destroy()
            if self.IntroLoader == loader then
                self.IntroLoader = nil
            end
        end)
    end)
end

-- first open after the intro: a line widens from the centre, then opens up into the window
function Window:_crtOpen()
    if self.Destroyed then
        return
    end
    self:_open(true)
    local token = {}
    self._visToken = token
    self._animating = true
    local Holder, Main = self.Holder, self.Main
    local _, s = self:_metrics()
    self.Scale.Scale = s
    Holder.Size = UDim2.fromOffset(self.Base.X * 0.36, 3 / s)
    Main.GroupTransparency = 0.5
    self.Flash.BackgroundTransparency = 0
    Tween(Holder, 0.28, { Size = UDim2.fromOffset(self.Base.X, 3 / s) }, Enum.EasingStyle.Quint)
    task.delay(0.28, function()
        if self._visToken ~= token then
            return
        end
        Tween(Holder, 0.36, { Size = UDim2.fromOffset(self.Base.X, self.Base.Y) }, Enum.EasingStyle.Quint)
        Tween(Main, 0.3, { GroupTransparency = 0 })
        Tween(self.Flash, 0.35, { BackgroundTransparency = 1 })
        task.delay(0.4, function()
            if self._visToken == token then
                self._animating = false
                self:_applyLayout(false)
            end
        end)
    end)
end

function Window:ReplayIntro()
    if self._introRunning or self.Destroyed then
        return
    end
    if self.Cmd then
        self.Cmd:Close()
    end
    self._visToken = {}
    self.Visible = false
    self._collapsed = false
    self._animating = false
    self.Holder.Visible = false
    self.Main.GroupTransparency = 1
    if self.Island then
        self.Island:Refresh()
    end
    self:_intro()
end

-- where the window will sit on screen (absolute pixels)
function Window:_screenRect()
    local _, s = self:_metrics()
    local vp = self.Gui.AbsoluteSize
    local pos = self._restore or UDim2.fromScale(0.5, 0.5)
    local cx = vp.X * pos.X.Scale + pos.X.Offset
    local cy = vp.Y * pos.Y.Scale + pos.Y.Offset
    local w, h = self.Base.X * s, self.Base.Y * s
    return cx, cy, w, h, s
end

-- >>> KeySystem.lua
---------------------------------------------------------------------
-- Key system: the key check (local list, key server or your own Validate)
-- and the Get Key screen from the mockups.
-- SlimeUI:KeySystem({ Title, Game, Key = { ... } | Api = url | Validate = fn, Link, Discord, Premium, SaveKey, FileName })
-- returns true, info when the key is good, false when the player closed the screen
-- or cancelled() turned true (CreateWindow uses it when a newer run takes over).
---------------------------------------------------------------------
function SlimeUI:KeySystem(o, cancelled)
    o = o or {}
    local file = o.FileName or (SlimeUI.Folder .. "/key.txt")
    local keys = o.Key or o.Keys
    if type(keys) == "string" then
        keys = { keys }
    end
    local apiUrl, apiHwid, apiTimeout = nil, nil, 10
    if type(o.Api) == "string" then
        apiUrl = o.Api
    elseif type(o.Api) == "table" then
        apiUrl, apiHwid = o.Api.Url, o.Api.Hwid
        apiTimeout = tonumber(o.Api.Timeout) or apiTimeout
    end
    if type(apiUrl) == "string" then
        apiUrl = string.gsub(apiUrl, "/+$", "")
    else
        apiUrl = nil
    end
    local NETWORK = "Couldn't reach the key server. Try again."
    local WRONG = "This key is not valid or has expired"
    local info

    local function hwid()
        if type(apiHwid) == "function" then
            local ok, h = pcall(apiHwid)
            if ok and h ~= nil and tostring(h) ~= "" then
                return tostring(h)
            end
        end
        if typeof(gethwid) == "function" then
            local ok, h = pcall(gethwid)
            if ok and h ~= nil and tostring(h) ~= "" then
                return tostring(h)
            end
        end
        local ok, id = pcall(function()
            return game:GetService("RbxAnalyticsService"):GetClientId()
        end)
        return ok and id or "unknown"
    end

    -- returns valid, message, networkError
    local function remote(k)
        local url = apiUrl .. "/verify?key=" .. HttpService:UrlEncode(k) .. "&hwid=" .. HttpService:UrlEncode(hwid())
        local finished, ok, body = false, false, nil
        task.spawn(function()
            ok, body = pcall(function()
                return game:HttpGet(url)
            end)
            finished = true
        end)
        local started = os.clock()
        while not finished and os.clock() - started < apiTimeout do
            task.wait(0.05)
        end
        if not finished or not ok or type(body) ~= "string" then
            return false, NETWORK, true
        end
        local decoded, data = pcall(function()
            return HttpService:JSONDecode(body)
        end)
        if not decoded or type(data) ~= "table" then
            return false, NETWORK, true
        end
        if data.valid == true then
            info = { Key = data.key or k, Tier = data.tier or "free", ExpiresAt = tonumber(data.expiresAt), Remaining = tonumber(data.remaining) }
            return true
        end
        return false, type(data.message) == "string" and data.message or WRONG
    end

    local function check(k)
        k = Trim(k)
        if k == "" then
            return false, "Paste a key first."
        end
        if o.Validate then
            local ok, res, msg = pcall(o.Validate, k)
            if not ok then
                return false, "Couldn't check the key. Try again."
            end
            if res then
                return true
            end
            return false, msg or WRONG
        end
        if apiUrl then
            return remote(k)
        end
        for _, v in ipairs(keys or {}) do
            if Trim(v) == k then
                return true
            end
        end
        return false, WRONG
    end

    -- a key saved last time skips the screen
    local savedKey, savedMsg
    if o.SaveKey ~= false and typeof(isfile) == "function" and typeof(readfile) == "function" then
        local ok, saved = pcall(function()
            return isfile(file) and readfile(file) or nil
        end)
        if ok and saved and Trim(saved) ~= "" then
            local valid, msg = check(saved)
            if valid then
                SlimeUI.KeyInfo = info
                return true, info
            end
            savedKey, savedMsg = Trim(saved), msg
        end
    end
    Fonts.Load(o)
    if cancelled and cancelled() then
        return false
    end

    local look = ReadJSON(SlimeUI.Folder .. "/look.json") or {}
    Theme.Binds = setmetatable({}, { __mode = "k" })
    Theme.Hooks = {}
    Theme.Build(look.Palette or o.Palette)

    local screen = {
        o = o,
        S = Styles.HUD,
        Check = check,
        Info = function()
            return info
        end,
        File = file,
        SavedKey = savedKey,
        SavedMsg = savedMsg,
        Result = nil,
    }
    local gui = NewScreenGui("SlimeUIKey", 10000)
    screen.Gui = gui
    screen.Conns = {}
    UI.KeyScreen(screen)
    while screen.Result == nil do
        if cancelled and cancelled() then
            screen.Result = false
            gui:Destroy()
        else
            task.wait(0.05)
        end
    end
    for _, c in ipairs(screen.Conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    SlimeUI._KeyScreen = nil
    if screen.Result then
        SlimeUI.KeyInfo = info
    end
    return screen.Result, screen.Result and info or nil
end

---------------------------------------------------------------------
-- pieces of the key screen
---------------------------------------------------------------------
local function KeyOn(screen, sig, fn)
    local c = sig:Connect(fn)
    table.insert(screen.Conns, c)
    return c
end

-- copy a link and say so
local function KeyCopy(screen, url, title, sub)
    local ok = false
    if type(setclipboard) == "function" and type(url) == "string" then
        ok = pcall(setclipboard, url)
    end
    screen.Toast(ok and title or "Couldn't copy the link", ok and sub or tostring(url or ""))
end

-- runs the check; 3 wrong keys in a row lock Verify for 5 seconds
local function KeyVerify(screen, key, onResult)
    if screen.Busy then
        return
    end
    if screen.LockedUntil and os.clock() < screen.LockedUntil then
        onResult(false, string.format("Too many tries. Wait %ds.", math.ceil(screen.LockedUntil - os.clock())), false)
        return
    end
    screen.Busy = true
    task.spawn(function()
        local started = os.clock()
        local ok, msg, network = screen.Check(key)
        local minTime = 1.3
        if os.clock() - started < minTime then
            task.wait(minTime - (os.clock() - started))
        end
        screen.Busy = false
        if ok then
            screen.Fails = 0
            if screen.o.SaveKey ~= false and typeof(writefile) == "function" then
                pcall(function()
                    local folder = string.match(screen.File, "^(.*)/[^/]+$")
                    if folder then
                        EnsureFolder(folder)
                    end
                    writefile(screen.File, Trim(key))
                end)
            end
        else
            screen.Fails = (screen.Fails or 0) + 1
            if screen.Fails >= 3 then
                screen.Fails = 0
                screen.LockedUntil = os.clock() + 5
            end
        end
        onResult(ok, msg, network)
    end)
end

local function KeyClose(screen, result, delay)
    task.delay(delay or 0, function()
        screen.Result = result
        task.delay(0.4, function()
            screen.Gui:Destroy()
        end)
    end)
end

-- link buttons under the form (Discord, Premium)
local function KeyLinks(screen)
    local o, list = screen.o, {}
    if type(o.Discord) == "string" and o.Discord ~= "" then
        table.insert(list, { Text = "Discord", Icon = "discord", Color = RGB(124, 140, 255), TextColor = RGB(179, 188, 255), Url = o.Discord, Title = "Discord invite copied", Sub = "Paste it in your browser to join" })
    end
    if type(o.Premium) == "string" and o.Premium ~= "" then
        table.insert(list, { Text = "Premium", Icon = "crown", Color = RGB(255, 210, 63), TextColor = RGB(255, 210, 63), Url = o.Premium, Title = "Premium link copied", Sub = "Premium keys never expire" })
    end
    return list
end

---------------------------------------------------------------------
-- Key screen: header with a lock chip, KEY REQUIRED form, then ACCESS GRANTED with a loader
---------------------------------------------------------------------
function UI.KeyScreen(screen)
    local o, S, gui = screen.o, screen.S, screen.Gui
    local T = Theme.T
    local vp = ViewportSize()
    local links = KeyLinks(screen)
    -- read (or download) the logo before anything is drawn
    local LW = { Opts = o }
    LW._logoImage = UI.LogoImage(o) or false
    local W0 = 480
    local PX = 26
    local IW = W0 - PX * 2
    -- heights from the mockup: body ends 20 px under the last button row, then a 39 px footer and the 1 px border
    local bodyEnd = #links > 0 and 417 or 369
    local H0 = bodyEnd + 40
    local H1 = 374 + 40 -- ACCESS GRANTED view

    local dim = New("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(5, 7, 13), BackgroundTransparency = 1, Parent = gui })
    Tween(dim, 0.4, { BackgroundTransparency = 0.28 })
    local fit = math.min(1, (vp.Y - 60) / H0, (vp.X - 24) / W0)
    local holder = New("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 16), Size = UDim2.fromOffset(W0, H0), BackgroundTransparency = 1, Parent = gui })
    New("UIScale", { Scale = fit, Parent = holder })
    local card = New("CanvasGroup", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Window, GroupTransparency = 1, Parent = holder }, { Corner(6) })
    local edge = Stroke(WHITE, 0, 1, card)
    New("UIGradient", { Rotation = 35, Color = ColorSequence.new({ CSK(0, T.A), CSK(0.24, T.Border), CSK(0.76, T.Border), CSK(1, T.B) }), Parent = edge })
    UI.Shape(card, "cut", { C = 24, Corners = "tl br" })
    local glow = UI.ShapeGlow(card, "cut", { C = 24, Corners = "tl br", Radius = 22, Transparency = 1 })
    if glow then
        Tween(glow, 0.6, { ImageTransparency = 0.6 })
    end
    Tween(holder, 0.5, { Position = UDim2.fromScale(0.5, 0.5) })
    Tween(card, 0.4, { GroupTransparency = 0 })

    -- header
    local head = New("Frame", { Name = "Header", Size = UDim2.new(1, 0, 0, 60), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = card })
    New("UIGradient", { Rotation = 90, Color = ColorSequence.new(T.Head, T.HeadB), Parent = head })
    UI.Shape(head, "cut", { C = 24, Corners = "tl" })
    New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.SideLine, BorderSizePixel = 0, Parent = head })
    UI.Sweep(head, 2)
    UI.Logo(head, LW, UDim2.fromOffset(30, 30), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 27, 0.5, 0), ZIndex = 2 })
    Text({ Position = UDim2.fromOffset(69, 11), Size = UDim2.new(1, -235, 0, 24), Text = string.upper(o.Title or "Slime Hub"), TextSize = 18, FontFace = S.TitleItalic, Tracking = 0.04, TextColor3 = T.Text, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
    local gameName = o.Game or o.Subtitle or "Key system"
    Text({ Position = UDim2.fromOffset(69, 34), Size = UDim2.new(1, -235, 0, 14), Text = string.upper(gameName), TextSize = 11, FontFace = F(W_SEMI), Tracking = 0.12, TextColor3 = T.Sub, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
    local close = New("TextButton", { Name = "Close", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -17, 0.5, 0), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = T.Button, AutoButtonColor = false, Text = "", Parent = head }, { Corner(2) })
    Icon("x", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(14, 14), ImageColor3 = T.Label, Parent = close })
    UI.Shape(close, "cut")
    UI.Hover(close, close, 0, 0.3)
    local lock = New("Frame", { Name = "Lock", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -61, 0.5, 0), Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = T.Chip, Parent = head }, { Corner(2), Pad(0, 12, 0, 12), List(6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center) })
    UI.Shape(lock, "para", { S = 5 })
    local lockIcon = Icon("lock", { Size = UDim2.fromOffset(12, 12), ImageColor3 = T.Label, LayoutOrder = 1, Parent = lock })
    local lockText = Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "LOCKED", Tracking = 0.08, TextSize = 11, FontFace = S.MonoBold, TextColor3 = T.Label, LayoutOrder = 2, Parent = lock })

    -- form
    local form = New("Frame", { Name = "Form", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = card })
    Text({ Position = UDim2.fromOffset(PX, 90), Size = UDim2.fromOffset(22, 16), Text = "00", TextSize = 12, FontFace = S.MonoBold, TextColor3 = T.AText, Parent = form })
    local title = Text({ Position = UDim2.fromOffset(PX + 26, 78), Size = UDim2.fromOffset(IW - 26, 36), Text = "KEY REQUIRED", Tracking = 0.05, TextSize = 28, FontFace = S.TitleItalic, TextColor3 = T.Text, Parent = form })
    UI.Underline(form, UDim2.fromOffset(PX, 118))
    Text({ Position = UDim2.fromOffset(PX, 132), Size = UDim2.fromOffset(IW, 40), Text = o.Note or "Get a free key, paste it below and verify. One key works in every Slime Hub game.", TextSize = 13.5, LineHeight = 1.2, FontFace = F(W_MED), TextColor3 = T.Sub, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = form })
    Text({ Position = UDim2.fromOffset(PX, 189), Size = UDim2.fromOffset(200, 15), Text = "ACCESS KEY", Tracking = 0.16, TextSize = 11, FontFace = S.Title, TextColor3 = T.Label, Parent = form })
    local lenL = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(W0 - PX, 189), Size = UDim2.fromOffset(80, 15), Text = "0 / 19", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Faint, TextXAlignment = Enum.TextXAlignment.Right, Parent = form })
    local field = New("Frame", { Name = "Field", Position = UDim2.fromOffset(PX, 212), Size = UDim2.fromOffset(IW, 50), BackgroundColor3 = T.Field, Parent = form }, { Corner(2) })
    local fieldEdge = Stroke(T.FieldLine, 0, 1, field)
    local fieldGrad = New("UIGradient", { Enabled = false, Color = ColorSequence.new(T.A, T.B), Parent = fieldEdge })
    UI.Shape(field, "cut")
    Text({ Position = UDim2.fromOffset(14, 0), Size = UDim2.fromOffset(14, 50), Text = ">", TextSize = 15, FontFace = S.MonoBold, TextColor3 = T.A, Parent = field })
    local box = New("TextBox", {
        Name = "KeyBox",
        Position = UDim2.fromOffset(34, 0),
        Size = UDim2.new(1, -48, 1, 0),
        BackgroundTransparency = 1,
        Text = screen.SavedKey or "",
        PlaceholderText = o.Placeholder or "SLIME-XXXX-XXXX-XXX",
        PlaceholderColor3 = T.Faint,
        TextColor3 = T.Text,
        TextSize = 16,
        FontFace = S.MonoBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        Parent = field,
    })
    local noteDot = UI.Diamond(form, 6, T.Faint, { Position = UDim2.fromOffset(PX + 1, 278) })
    local note = Text({ Position = UDim2.fromOffset(PX + 14, 270), Size = UDim2.fromOffset(IW - 14, 16), Text = "", TextSize = 11.5, FontFace = S.Mono, TextColor3 = T.Faint, TextTruncate = Enum.TextTruncate.AtEnd, Parent = form })

    local bw = (IW - 10) / 2
    local function bigButton(name, x, text, icon, primary)
        local b = New("TextButton", { Name = name, Position = UDim2.fromOffset(x, 303), Size = UDim2.fromOffset(bw, 46), BackgroundColor3 = primary and WHITE or T.Button, AutoButtonColor = false, Text = "", Parent = form }, { Corner(2) })
        local inner = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b }, { List(9, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
        local fg = primary and T.Ink or T.Heading
        local ic = Icon(icon, { Size = UDim2.fromOffset(15, 15), ImageColor3 = fg, LayoutOrder = primary and 3 or 1, Parent = inner })
        local tl = Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = text, Tracking = 0.12, TextSize = 14, FontFace = S.Title, TextColor3 = fg, LayoutOrder = 2, Parent = inner })
        UI.Press(b)
        return b, inner, ic, tl
    end
    local getKey = bigButton("GetKey", PX, "GET KEY", "link", false)
    UI.Hover(getKey, getKey, 0, 0.2)
    local verify, vin, varrow, vtext = bigButton("Verify", PX + bw + 10, "VERIFY", "arrow-right", true)
    New("UIGradient", { Color = ColorSequence.new(T.A, T.B), Parent = verify })
    UI.Shape(getKey, "cut")
    UI.Shape(verify, "cut")
    local spinner = New("Frame", { Size = UDim2.fromOffset(9, 9), Rotation = 45, BackgroundTransparency = 1, Visible = false, LayoutOrder = 1, Parent = vin })
    Stroke(T.Ink, 0, 2, spinner)
    Scroll(spinner, 0.8, { Rotation = 405 })

    for i, l in ipairs(links) do
        local lw = #links == 1 and IW or bw
        local b = New("TextButton", { Name = l.Text, Position = UDim2.fromOffset(PX + (i - 1) * (bw + 10), 359), Size = UDim2.fromOffset(lw, 38), BackgroundColor3 = l.Color, BackgroundTransparency = 0.87, AutoButtonColor = false, Text = "", Parent = form }, { Corner(2) })
        local inner = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
        Icon(l.Icon, { Size = UDim2.fromOffset(l.Icon == "discord" and 16 or 15, l.Icon == "discord" and 16 or 15), ImageColor3 = l.TextColor, LayoutOrder = 1, Parent = inner })
        Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = l.Text, TextSize = 13, FontFace = F(W_BOLD), TextColor3 = l.TextColor, LayoutOrder = 2, Parent = inner })
        UI.Shape(b, "cut")
        UI.Hover(b, b, 0.87, 0.78)
        KeyOn(screen, b.MouseButton1Click, function()
            KeyCopy(screen, l.Url, l.Title, l.Sub)
        end)
    end

    -- granted view
    local okView = New("Frame", { Name = "Granted", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = card })
    local badge = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(PX + 29, 109), Size = UDim2.fromOffset(58, 50), BackgroundColor3 = WHITE, Parent = okView }, { Corner(3), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B) }) })
    local badgeScale = New("UIScale", { Parent = badge })
    Icon("check", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(24, 24), ImageColor3 = T.Ink, Parent = badge })
    Text({ Position = UDim2.fromOffset(PX + 74, 85), Size = UDim2.fromOffset(200, 15), Text = "KEY VERIFIED", Tracking = 0.16, TextSize = 11, FontFace = S.MonoBold, TextColor3 = T.AText, Parent = okView })
    local grant = Text({ Position = UDim2.fromOffset(PX + 74, 103), Size = UDim2.fromOffset(IW - 74, 32), Text = "ACCESS GRANTED", TextSize = 30, FontFace = S.TitleItalic, TextColor3 = T.Text, Parent = okView })
    local chipVals, chipTint, chipStripes = {}, nil, nil
    local cw = (IW - 16) / 3
    for i, name in ipairs({ "TIER", "EXPIRES", "DEVICE" }) do
        local c = New("Frame", { Position = UDim2.fromOffset(PX + (i - 1) * (cw + 8), 154), Size = UDim2.fromOffset(cw, 59), BackgroundColor3 = T.Card, ClipsDescendants = true, Parent = okView }, { Corner(2) })
        UI.Shape(c, "cut")
        if i == 1 then
            chipTint = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Yellow, BorderSizePixel = 0, Visible = false, Parent = c }, { New("UIGradient", { Rotation = 35, Transparency = NumberSequence.new({ NSK(0, 0.86), NSK(0.75, 1), NSK(1, 1) }) }) })
            UI.Shape(chipTint, "cut")
            chipStripes = UI.Stripes(c, { Period = 9, Width = 2, Color = T.Yellow, Alpha = 0.05 })
            if chipStripes then
                chipStripes.Visible = false
            end
        end
        Text({ Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 14), Text = name, Tracking = 0.08, TextSize = 10.5, FontFace = S.Mono, TextColor3 = T.Sub, Parent = c })
        chipVals[i] = Text({ Position = UDim2.fromOffset(12, 27), Size = UDim2.new(1, -24, 0, 22), Text = "", TextSize = 17, FontFace = S.TitleItalic, TextColor3 = T.Text, TextTruncate = Enum.TextTruncate.AtEnd, Parent = c })
    end
    Text({ Position = UDim2.fromOffset(PX, 233), Size = UDim2.fromOffset(IW - 60, 16), Text = string.upper("Loading " .. gameName), Tracking = 0.16, TextSize = 11, FontFace = S.Title, TextColor3 = T.Label, TextTruncate = Enum.TextTruncate.AtEnd, Parent = okView })
    local loadPct = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(W0 - PX, 233), Size = UDim2.fromOffset(60, 16), Text = "0%", TextSize = 12, FontFace = S.MonoBold, TextColor3 = T.AText, TextXAlignment = Enum.TextXAlignment.Right, Parent = okView })
    local _, loadCells = UI.Cells(okView, 20, nil, nil, 2, { Position = UDim2.fromOffset(PX, 257), Size = UDim2.fromOffset(IW + 2, 10), Off = T.Track, Slant = 5 })
    local stepText = Text({ Position = UDim2.fromOffset(PX, 275), Size = UDim2.fromOffset(IW, 16), Text = "", TextSize = 11.5, FontFace = S.Mono, TextColor3 = T.Sub, Parent = okView })
    local aw = 36 + math.ceil(TextWidth("USE ANOTHER KEY", 13, "title", 0.1))
    local again = New("TextButton", { Name = "Again", Position = UDim2.fromOffset(PX, 308), Size = UDim2.fromOffset(aw, 46), BackgroundColor3 = T.Button, AutoButtonColor = false, Text = "USE ANOTHER KEY", Tracking = 0.1, TextSize = 13, FontFace = S.Title, TextColor3 = T.Label, Parent = okView }, { Corner(2) })
    UI.Press(again)
    local go = New("TextButton", { Name = "Open", Position = UDim2.fromOffset(PX + aw + 10, 308), Size = UDim2.fromOffset(IW - aw - 10, 46), BackgroundColor3 = T.Card, AutoButtonColor = false, Text = "PLEASE WAIT", Tracking = 0.12, TextSize = 14, FontFace = S.Title, TextColor3 = T.Faint, Parent = okView }, { Corner(2) })
    local goGrad = New("UIGradient", { Enabled = false, Color = ColorSequence.new(T.A, T.B), Parent = go })
    UI.Shape(again, "cut")
    UI.Shape(go, "cut")
    UI.Shape(badge, "hex", { P = 14.5 })

    -- footer
    local foot = New("Frame", { Name = "Footer", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Parent = card })
    New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.SideLine, BorderSizePixel = 0, Parent = foot })
    Text({ Position = UDim2.fromOffset(PX, 2), Size = UDim2.new(0.5, -PX, 0, 36), Text = "SLIMEUI V" .. SlimeUI.Version, Tracking = 0.1, TextSize = 10.5, FontFace = S.Mono, TextColor3 = T.Faint, Parent = foot })
    Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -PX, 0, 2), Size = UDim2.new(0.5, -PX, 0, 36), Text = "1 KEY · EVERY GAME", Tracking = 0.1, TextSize = 10.5, FontFace = S.Mono, TextColor3 = T.Faint, TextXAlignment = Enum.TextXAlignment.Right, Parent = foot })

    -- toast at the bottom of the screen
    local toast = New("CanvasGroup", { Name = "Toast", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(330, 56), BackgroundColor3 = T.Card, GroupTransparency = 1, Visible = false, Parent = gui }, { Corner(3) })
    Stroke(T.CardLine, 0, 1, toast)
    UI.Shape(toast, "cut", { C = 14, Corners = "tr bl" })
    UI.Brackets(toast, 10)
    local tIcon = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = WHITE, Parent = toast }, { Corner(3), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B) }) })
    UI.Shape(tIcon, "cut")
    Icon("link", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), ImageColor3 = T.Ink, Parent = tIcon })
    local tTitle = Text({ Position = UDim2.fromOffset(58, 12), Size = UDim2.new(1, -74, 0, 17), Text = "", TextSize = 14, FontFace = F(W_BOLD), TextColor3 = T.Text, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    local tSub = Text({ Position = UDim2.fromOffset(58, 30), Size = UDim2.new(1, -74, 0, 15), Text = "", TextSize = 12, FontFace = F(W_MED), TextColor3 = T.Sub, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    -- the mockup's toast has no timer bar: it stays hidden and only times the toast
    local dTrack = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(52, 4), BackgroundColor3 = T.Track, ClipsDescendants = true, Visible = false, Parent = toast })
    local drain = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = dTrack }, { New("UIGradient", { Color = ColorSequence.new(T.A, T.B) }) })
    local toastToken
    function screen.Toast(t1, t2)
        tTitle.Text, tSub.Text = t1, t2 or ""
        local tok = {}
        toastToken = tok
        toast.Visible = true
        toast.Position = UDim2.new(0.5, 0, 1, 2)
        Tween(toast, 0.3, { GroupTransparency = 0, Position = UDim2.new(0.5, 0, 1, -22) }, Enum.EasingStyle.Back)
        drain.Size = UDim2.fromScale(1, 1)
        Tween(drain, 2.6, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
        task.delay(2.6, function()
            if toastToken == tok then
                Tween(toast, 0.2, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 1, -10) })
            end
        end)
    end

    local phase = "idle"
    local function setLock(state)
        local col = state == "UNLOCKED" and T.AText or (state == "DENIED" and T.DangerText or (state == "VERIFYING" and T.AText or T.Label))
        lock.BackgroundColor3 = state == "UNLOCKED" and T.A or (state == "DENIED" and RED or T.Chip)
        lock.BackgroundTransparency = (state == "UNLOCKED" or state == "DENIED") and 0.85 or 0
        Track(lockText, state)
        lockText.TextColor3 = col
        lockIcon.ImageColor3 = col
        lockIcon.Image = GetIcon(state == "UNLOCKED" and "unlock" or "lock") or lockIcon.Image
    end
    local function paintField()
        local n = #box.Text
        lenL.Text = math.min(n, 99) .. " / 19"
        lenL.TextColor3 = n >= 19 and T.AText or T.Faint
        local focused = box:IsFocused()
        local bad = phase == "bad"
        fieldGrad.Enabled = focused and not bad
        fieldEdge.Color = bad and RED or (focused and WHITE or T.FieldLine)
    end
    local function setNote(text, kind)
        note.Text = text
        local col = kind == "bad" and T.DangerText or (kind == "ok" and T.AText or T.Faint)
        note.TextColor3 = col
        noteDot.BackgroundColor3 = kind == "bad" and RED or (kind == "ok" and T.A or T.Faint)
    end
    local function setPhase(p, msg)
        phase = p
        local checking = p == "checking"
        varrow.Visible = not checking
        spinner.Visible = checking
        Track(vtext, checking and "CHECKING" or "VERIFY")
        setLock(p == "ok" and "UNLOCKED" or (p == "bad" and "DENIED" or (checking and "VERIFYING" or "LOCKED")))
        if p == "bad" then
            setNote(msg or "This key is not valid or has expired", "bad")
            local base = UDim2.fromScale(0.5, 0.5)
            task.spawn(function()
                for _, dx in ipairs({ -7, 6, -4, 2, 0 }) do
                    Tween(holder, 0.07, { Position = base + UDim2.fromOffset(dx, 0) }, Enum.EasingStyle.Sine)
                    task.wait(0.07)
                end
                holder.Position = base
            end)
        elseif checking then
            setNote("Checking the key...", "idle")
        elseif p == "ok" then
            setNote("Key accepted", "ok")
        else
            setNote(screen.o.SaveKey == false and "Paste the key from the key page" or "Saved on this device after verifying", "idle")
        end
        paintField()
    end

    local function granted()
        local i = screen.Info() or {}
        local premium = i.Tier == "premium"
        local _, left = UI.KeyLeft(i)
        chipVals[1].Text = premium and "PREMIUM" or "FREE"
        chipVals[1].TextColor3 = premium and T.Yellow or T.AText
        chipTint.Visible = premium
        if chipStripes then
            chipStripes.Visible = premium
        end
        chipVals[2].Text = (i.ExpiresAt or i.Remaining) and string.upper((string.gsub(left, " left", ""))) or "NEVER"
        chipVals[3].Text = "BOUND"
        chipVals[3].TextColor3 = T.AText
        form.Visible = false
        okView.Visible = true
        Tween(holder, 0.35, { Size = UDim2.fromOffset(W0, H1) }, Enum.EasingStyle.Quint)
        badgeScale.Scale = 0.5
        Tween(badgeScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
        UI.Scramble(grant, "ACCESS GRANTED", 0.45)
        local token = {}
        screen.LoadToken = token
        Track(go, "PLEASE WAIT")
        go.TextColor3, go.BackgroundColor3, goGrad.Enabled = T.Faint, T.Card, false
        local steps = { "Checking the game", "Loading features", "Building the window", "Ready" }
        task.spawn(function()
            for p = 0, 100, 5 do
                if screen.LoadToken ~= token then
                    return
                end
                loadPct.Text = p .. "%"
                UI.PaintCells(loadCells, p / 100, T.A, T.Track, T.B)
                stepText.Text = steps[math.min(4, math.floor(p / 26) + 1)]
                task.wait(0.07)
            end
            if screen.LoadToken ~= token then
                return
            end
            Track(go, "OPEN HUB")
            go.TextColor3, go.BackgroundColor3, goGrad.Enabled = T.Ink, WHITE, true
            task.wait(1.2)
            if screen.LoadToken == token and screen.Result == nil then
                screen.Finish(true)
            end
        end)
    end

    function screen.Finish(ok)
        if screen.Closing then
            return
        end
        screen.Closing = true
        screen.LoadToken = nil
        Tween(holder, 0.25, { Position = UDim2.new(0.5, 0, 0.5, ok and -12 or 12) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween(card, 0.25, { GroupTransparency = 1 })
        Tween(dim, 0.3, { BackgroundTransparency = 1 })
        Tween(toast, 0.2, { GroupTransparency = 1 })
        KeyClose(screen, ok, 0.3)
    end

    local function doVerify()
        if phase == "checking" or phase == "ok" or screen.Closing then
            return
        end
        local k = Trim(box.Text)
        if k == "" then
            setPhase("bad", "Paste a key first")
            return
        end
        setPhase("checking")
        KeyVerify(screen, k, function(ok, msg)
            if not ok then
                setPhase("bad", msg or "This key is not valid or has expired")
                return
            end
            setPhase("ok")
            task.wait(0.2)
            granted()
        end)
    end
    KeyOn(screen, verify.MouseButton1Click, doVerify)
    KeyOn(screen, box.FocusLost, function(enter)
        paintField()
        if enter then
            doVerify()
        end
    end)
    KeyOn(screen, box.Focused, paintField)
    KeyOn(screen, box:GetPropertyChangedSignal("Text"), function()
        local up = string.upper(box.Text)
        if up ~= box.Text then
            box.Text = up
            return
        end
        if phase == "bad" then
            setPhase("idle")
        else
            paintField()
        end
    end)
    KeyOn(screen, getKey.MouseButton1Click, function()
        KeyCopy(screen, o.Link, "Key link copied", "Open it in your browser and finish the steps")
    end)
    KeyOn(screen, go.MouseButton1Click, function()
        if goGrad.Enabled then
            screen.Finish(true)
        end
    end)
    KeyOn(screen, again.MouseButton1Click, function()
        screen.LoadToken = nil
        okView.Visible = false
        form.Visible = true
        Tween(holder, 0.35, { Size = UDim2.fromOffset(W0, H0) }, Enum.EasingStyle.Quint)
        box.Text = ""
        setPhase("idle")
    end)
    KeyOn(screen, close.MouseButton1Click, function()
        screen.Finish(false)
    end)
    setPhase(screen.SavedMsg and "bad" or "idle", screen.SavedMsg and ("Saved key failed: " .. screen.SavedMsg) or nil)
    SlimeUI._KeyScreen = {
        Gui = gui,
        KeyBox = box,
        Verify = doVerify,
        Close = function()
            screen.Finish(false)
        end,
        Phase = function()
            return phase
        end,
        Note = note,
        Lock = lockText,
        Granted = okView,
        Open = go,
    }
end

-- >>> Init.lua
---------------------------------------------------------------------
-- Library entry
---------------------------------------------------------------------
SlimeUI.Theme = Theme
SlimeUI._UI = UI
SlimeUI._Fonts = Fonts
SlimeUI._Shapes = Shapes
SlimeUI._TextWidth = TextWidth
env.SlimeUI2 = SlimeUI
return SlimeUI
