-- Lithium / visual preview for Matcha. No server calls, asset downloads or game edits.
-- Click the key name to rebind. Escape cancels. Settings > unload removes the overlay.
assert(Drawing and Drawing.new and Vector2 and Color3,"Lithium needs Drawing, Vector2 and Color3")
assert(iskeypressed and ismouse1pressed and wait,"Lithium needs keyboard, mouse and wait support")
local mouse = game:GetService("Players").LocalPlayer:GetMouse()
local vec, rgb = Vector2.new, Color3.fromRGB
local groups = {
        rifles = "Assault Rifle|Burst Rifle|Energy Rifle|Paintball Gun|Uzi|Wildcat",
        marksman = "Bow|Crossbow|Sniper",
        shotguns = "Shotgun|Shorty",
        pistols = "Energy Pistols|Exogun|Flare Gun|Handgun|Revolver|Slingshot|Spray",
        heavy = "Distortion|Flamethrower|Freeze Ray|Grenade Launcher|Minigun|Permafrost|RPG",
        melee = "Battle Axe|Chainsaw|Daggers|Fists|Gunblade|Katana|Knife|Maul|Riot Shield|Scythe|Spear|Trowel",
        utility = "Flashbang|Grappler|Grenade|Holodome|Jump Pad|Medkit|Molotov|Satchel|Smoke Grenade|Subspace Tripmine|War Horn|Warper|Warpstone",
}
local names,kind={},{}
for k,line in pairs(groups) do
    for name in line:gmatch("[^|]+") do
        names[#names+1]=name
        kind[name]=k
    end
end
table.sort(names)
local tabs={"skins","wraps","charms","kill effects","settings"}
local categories={"all","rifles","marksman","shotguns","pistols","heavy","melee","utility"}
-- Catalog snapshot: https://periastron.gg/games/rivals/skins (also wraps, charms, finishers)
-- Weapon mapping: https://robloxrivals.wiki/skins/ and per-item subtype listings.
local function split(s)
    local result={}
    for v in s:gmatch("[^|]+") do result[#result+1]=v end
    return result
end
local skins={
    ["Assault Rifle"]=split("10B Visits|AK-47|AKEY-47|Augmented Rifle|Boneclaw Rifle|Drum Gun|Gingerbread Augmented Rifle|Glorious Assault Rifle|Gothic Rifle|Pearl Rifle|Phoenix Rifle"),
    ["Battle Axe"]=split("Balloon Axe|Ban Axe|Cerulean Axe|Glorious Battle Axe|Keyttle Axe|Mimic Axe|Nordic Axe|Street Sign|The Shred|Tiki Axe"),
    ["Bow"]=split("Balloon Bow|Bat Bow|Beloved Bow|Compound Bow|Dream Bow|Frostbite Bow|Glorious Bow|Key Bow|Palm Bow|Raven Bow"),
    ["Burst Rifle"]=split("Aqua Burst|Bullpup Burst|Electro Rifle|Glorious Burst Rifle|Keyst Rifle|Pine Burst|Pixel Burst|Sand Bullpup Burst|Shady Chicken Burst|Spectral Burst"),
    ["Chainsaw"]=split("Blobsaw|Buzzsaw|Festive Buzzsaw|Glorious Chainsaw|Handsaws|Mega Drill|Sharksaw"),
    ["Crossbow"]=split("Arch Crossbow|Campfire Crossbow|Crossbone|Frostbite Crossbow|Glorious Crossbow|Harpoon Crossbow|Pixel Crossbow|Spider Crossbow|Violin Crossbow"),
    ["Daggers"]=split("Aces|Bat Daggers|Broken Hearts|Cookies|Crystal Daggers|Cursed Daggers|Glorious Daggers|Keynais|Paper Planes|Shurikens|Starfish|Toaster"),
    ["Distortion"]=split("Bubble Distortion|Cyber Distortion|Electropunk Distortion|Experiment D15|Glorious Distortion|Magma Distortion|Plasma Distortion|Sleighstortion"),
    ["Energy Pistols"]=split("Apex Pistols|Enerkey Pistols|Glorious Energy Pistols|Hacker Pistols|Hydro Pistols|Hyperlaser Guns|New Year Energy Pistols|Sol Pistols|Soul Pistols|Void Pistols"),
    ["Energy Rifle"]=split("Apex Rifle|Arch Energy Rifle|Enerkey Rifle|Glorious Energy Rifle|Hacker Rifle|Hydro Rifle|New Year Energy Rifle|Sol Rifle|Soul Rifle|Void Rifle"),
    ["Exogun"]=split("Exogourd|Glorious Exogun|Gothic Exogun|Midnight Festive Exogun|Pearl Exogun|Ray Gun|Redman Exogun|Repulsor|Singularity|Wondergun"),
    ["Fists"]=split("Boxing Gloves|Brass Knuckles|Crab Claws|Festive Fists|Fist|Fists of Hurt|Glorious Fists|Pirate Hook|Pumpkin Claws|Spy Gloves|Towerstone Fists"),
    ["Flamethrower"]=split("Bubblethrower|Extinguisher|Glitterthrower|Glorious Flamethrower|Jack O'Thrower|Keythrower|Lamethrower|Pixel Flamethrower|Rainbowthrower|Snowblower"),
    ["Flare Gun"]=split("Banana Flare|Dynamite Gun|Firework Gun|Glorious Flare Gun|Pocket Volcano|Vexed Flare Gun|Wrapped Flare Gun"),
    ["Flashbang"]=split("Camera|Disco Ball|Glorious Flashbang|Lightbulb|Pixel Flashbang|Shining Star|Skullbang|Sol"),
    ["Freeze Ray"]=split("Bubble Ray|Cooler|Glorious Freeze Ray|Gum Ray|Spider Ray|Temporal Ray|Wrapped Freeze Ray"),
    ["Grappler"]=split("Arcade Claw|Fishing Rod|Genie Lamp|Glorious Grappler|Lasso|Lifeguard Grappler|Web Shooters"),
    ["Grenade"]=split("Batnade|Cuddle Bomb|Dynamite|Fizz Bomb|Frozen Grenade|Glorious Grenade|Jingle Grenade|Keynade|Soul Grenade|Water Balloon|Whoopee Cushion"),
    ["Grenade Launcher"]=split("Balloon Launcher|Coconut Launcher|Gearnade Launcher|Glorious Grenade Launcher|Mineralite Launcher|Skull Launcher|Snowball Launcher|Swashbuckler|Uranium Launcher"),
    ["Gunblade"]=split("Batblade|Boneblade|Crude Gunblade|Elf's Gunblade|Glorious Gunblade|Gunsaw|Hyper Gunblade|Keyblade|Sharkbite"),
    ["Handgun"]=split("Blaster|Gingerbread Handgun|Glorious Handgun|Gumball Handgun|Hand Gun|Pixel Handgun|Pumpkin Handgun|Sandgun|Towerstone Handgun|Warp Handgun"),
    ["Holodome"]=split("Glorious Holodome"),
    ["Jump Pad"]=split("Bounce House|Flamingo Floatie|Glorious Jump Pad|Jolly Man|Shady Chicken Sandwich|Spider Web|Trampoline"),
    ["Katana"]=split("Arch Katana|Crystal Katana|Cutlass|Evil Trident|Glorious Katana|Keytana|Lightning Bolt|Linked Sword|New Year Katana|Pixel Katana|Riptide Katana|Saber|Stellar Katana|Swordfish"),
    ["Knife"]=split("Balisong|Birthday Candle|Caladbolg|Candy Cane|Chancla|Glorious Knife|Gothic Knife|Karambat|Karambit|Keylisong|Keyrambit|Machete|Pencil|Shark Tooth|Trophy Knife"),
    ["Maul"]=split("Ban Hammer|Clown Hammer|Excalibur|Giant Popsicle|Glorious Maul|Ice Maul|Jeremiah|Sleigh Maul|Starforge Maul"),
    ["Medkit"]=split("Box of Chocolates|Briefcase|Bucket of Candy|Glorious Medkit|Ice Cream|Laptop|Medkitty|Milk & Cookies|Sandwich"),
    ["Minigun"]=split("Fighter Jet|Glorious Minigun|Lasergun 3000|Pixel Minigun|Pumpkin Minigun|Shark Minigun|Wrapped Minigun"),
    ["Molotov"]=split("Arch Molotov|Campfire Stick|Coffee|Glorious Molotov|Hot Coals|Lava Lamp|Ship In A Bottle|Torch|Vexed Candle"),
    ["Paintball Gun"]=split("Boba Gun|Brain Gun|Glorious Paintball Gun|Ketchup Gun|Lemonade Gun|Paintballoon Gun|Slime Gun|Snowball Gun"),
    ["Permafrost"]=split("Glorious Permafrost|Ice Permafrost|Permafrost.rbxm|Permasand|Snowman Permafrost|Starforge Permafrost|Temporal Permafrost|Xenofrost"),
    ["RPG"]=split("Cupcake Launcher|DIY RPKEY|Firework Launcher|Glorious RPG|Nuke Launcher|Pencil Launcher|Pumpkin Launcher|RPKEY|Rocket Launcher|Spaceship Launcher|Squid Launcher|Sundae Launcher"),
    ["Revolver"]=split("Boneclaw Revolver|Cruise Revolver|Desert Eagle|Glorious Revolver|Keyvolver|Peppergun|Peppermint Sheriff|Sheriff"),
    ["Riot Shield"]=split("Arena Wall|Broken Surfboard|Door|Energy Shield|Glorious Riot Shield|Masterpiece|Sled|Tombstone Shield"),
    ["Satchel"]=split("Advanced Satchel|Bag o' Money|Glorious Satchel|Lifeguard Satchel|Notebook Satchel|Pizza Box|Potion Satchel|Suspicious Gift"),
    ["Scythe"]=split("Anchor|Bat Scythe|Bug Net|Cryo Scythe|Crystal Scythe|Glorious Scythe|Gothic Pickaxe|Keythe|Palm Scythe|Plastic Flamingo|Sakura Scythe|Scythe of Death"),
    ["Shorty"]=split("Balloon Shorty|Bubble Shorty|Cannon Shorty|Demon Shorty|Glorious Shorty|Lovely Shorty|Not So Shorty|Too Shorty|Wrapped Shorty"),
    ["Shotgun"]=split("Balloon Shotgun|Broomstick|Cactus Shotgun|Glorious Shotgun|Hyper Shotgun|Shark Shotgun|Shotkey|Wrapped Shotgun"),
    ["Slingshot"]=split("Boneshot|Glorious Slingshot|Goalpost|Harp|Keyshot|Lucky Horseshoe|Palmshot|Reindeer Slingshot|Slingshotula|Stick"),
    ["Smoke Grenade"]=split("Balance|Beach Ball|Emoji Cloud|Eyeball|Glorious Smoke Grenade|Hourglass|Snowglobe"),
    ["Sniper"]=split("Campfire Sniper|Event Horizon|Eyething Sniper|Gingerbread Sniper|Glorious Sniper|Hyper Sniper|Keyper|Kraken Sniper|Light Fifty|Pixel Sniper"),
    ["Spear"]=split("Chark Kebab|Fork|Giant Pencil|Glorious Spear|Gravelight|Plunger|Studio Light|Thunderpike"),
    ["Spray"]=split("Boneclaw Spray|Campfire Spray|Glorious Spray|Key Spray|Lovely Spray|Nail Gun|Pine Spray|Spray Bottle"),
    ["Subspace Tripmine"]=split("DIY Tripmine|Dev-in-the-Box|Don't Press|Glorious Subspace Tripmine|Hazard Sign|Pot o' Keys|Spring|Trick or Treat"),
    ["Trowel"]=split("Garden Shovel|Glorious Trowel|Paintbrush|Plastic Shovel|Pumpkin Carver|Scooper|Snow Shovel"),
    ["Uzi"]=split("Arch Uzi|Demon Uzi|Ducky Uzi|Electro Uzi|Glorious Uzi|Keyzi|Money Gun|Pine Uzi|Water Uzi"),
    ["War Horn"]=split("Air Horn|Boneclaw Horn|Glorious War Horn|Gothic Horn|Lifeguard Whistle|Mammoth Horn|Megaphone|Trumpet"),
    ["Warper"]=split("Arcane Warper|Bubbler|Electropunk Warper|Experiment W4|Frost Warper|Glitter Warper|Glorious Warper|Hotel Bell"),
    ["Warpstone"]=split("Cyber Warpstone|Electropunk Warpstone|Glorious Warpstone|Teleport Disc|Unstable Warpstone|Warp Juice|Warpbone|Warpeye|Warpstar"),
    ["Wildcat"]=split("Glorious Wildcat|Mimic Wildcat|Plasma Wildcat|Shadow Wildcat|Towerstone Wildcat"),
}
local catalog={
    [2]=split(".dll|.exe|1B Visits|2025 Wrapping|2026 Wrapping|A5|Aegis|Amber|Ancient|Antimatter|Aqua Sparkle|Arabesque|Arbiter|Arctic Camo|Arena|Arena Targets|Aurora|Aurum|Bat Flock|Beach|Bee|Beggar|Beige|Birthday Wrapping|Black|Black Damascus|Black Glass|Black Granite|Black Iron|Black Opal|Blaze|Bliss|Blizzard|Blue|Bluesteel|Blush|Blush Wrapping|Bombastic|Boomore|Borealis|Brain|Brewery|Brianore|Bright|Brimstone|Brown|Bubbles|Bunsen|Cactus|Candlelight|Candy Apple|Caned Wrapping|Carbon Fiber|Carbon Wrapping|Cardboard|Cardinal|Carmine|Carpet|Cartoony Paint|Cashmere Wrapping|Celestial|Celtic|Cerulean|Cheese|Chilled Wrapping|Chrome|Chrome Webs|Circuit|Clamshell|Clashing|Classic|Clouds|Clovers|Cold Metal|Community|Conduction|Confetti Cake|Cool|Cool Crochet|Copper|Cork|Cream|Creamsicle|Creme Wrapping|Crime Scene|Crimson|Crimson Art|Crossed|Crystallized|Cursed|DIY Nosnite|DIY Sensite|Damascus|Danger|Dark|Dark Arena|Dark Matter|Dawn|Desert Camo|Devourer|Diamond|Digital Camo|Disco|Dunes|Dusky Wrapping|Dutchman|Eco|Egg Fried Rice|Empress|Encroached|Encrypt|Energy Ward|Evergreen Wrapping|Experience|Facility|Fall Camo|Fame Stars|Festive Lights|Fiery|Fire|Fire Horse|Fish Scales|Forest Camo|Forest Wrapping|Fortune Wrapping|Fracture|Frankenstein|Frigid|Frostbite|Frosted|Frosty Wrapping|Galvanized|Geometric|Gingerbread|Glacier|Glamour|Glass|Glisten|Glorious|Glossy|Gold|Grass|Green|Green Goo|Green Sparkle|Greenflame|Groove|Gunmetal|Hallow|Hammered Copper|Haunted|Heartfelt|Heatwave|Heirloom|Hesper|Highlighter|Holly Wrapping|Holochrome|Hologram|Hologram Arena|Honey|Honeycomb|Hot Cocoa|Hyperdrive|Hypnotic|Ice Queen|Igneous|Indigo Sparkle|Indigo Wrapping|Inlets|Insidious|Insignia|Iridescent|Jean|Jolly Wrapping|Ladybug|Lapis|Lavish Crystal|Leafy Grass|Lemon|Lemonade|Lighthouse|Lightning|Liquid Chrome|Liquid Gold|Lovely Leopard|Lucid Halftone|Lucre|Lumber|Lustrous|Luxe|Luxurious|Luxury Wrapping|MaGGenta|Machine|Magma|Magnetite|Mahogany|Mainframe|Maize|Malachite|Malevolent|Maroon|Medium stone grey|Merlot Wrapping|Mesa|Mesh|Messis|Midnight|Mint|Mint Choco Chip|Mintbread|Minty Wrapping|Mischief|Mocha Wrapping|Model|Money|Moonstone|Mossy Stone|Mousse Wrapping|Mummy|Mustard|Navy|Neapolitan|Nebula|Necromancer|Nekore|Neo|Neon Lights|Net|Nightmare|Noir|Normal|Nosnite|Nova|Nuclear Damascus|Obsidian|Ocean Camo|Olive|Olo|Omnisand|Only Six|OranGG|Orange|Orichalcum|Ornamented|Ornate|Overseer|PB & J|Paint|Paparazzi|Patriot|Pearlescent|Pearly Wrapping|Peppermint|Peppermint Wrapping|Peril|Periwinkle Wrapping|Pine|Pink|Pink Crochet|Pink Glitter|Pink Lemonade|Pixel Blight|Plaid Pajama|Plasma|Plastic|Playful|Polar Wrapping|Polaris|Popcorn|Popsicle|Portal|Purple|Purple Goo|Purpleize|Quartz|Quasar|RIVALS Wrapping|Rafflesia|Rage|Ravensoul|Red|Red Carpet|Red Moon|Red Rubber|Regal|Regal Wrapping|Reptile|Resolute|Rift|Rivalry|Rug|Ruined Pillars|Rust|Rustic|Salmon|Scales|Scorched|Scourge|Scribble|Sea Glass|Sensite|Sentinel|Serenity|Shadore|Shadow Halftone|Shadow Ink|Shady Feathers|Shore|Signature Red|Simulation|Sky|Sleet|Slime|Slush|Snowfall|Snowy Night|Solar|Soul Scourge|Spartan|Spectral|Speed|Spellslinger|Spiral|Splattered|Stained|Starblaze|Starfall|Starfire|Steel|Stocking Fur|Storm|Street Camo|Strobe|Studded|Studs|Sunset|Sunset Sparkle|Supernova|Surge|Swirls|Synthwave|TIX|TV Error|Tawny|Teal|Tealur|Tempest|Termination|The Heights|Thunderburst|Tidal|Tiger|Titanium|Toxin|Toy|Triplaser|Trophy|Tungsten|Tusky|Ugly Sweater|Universal|Urban Camo|Venom|Vexed|Vigor|Vile|Violet|Voltaic|Waffle Cone|Waste|Water|Water Blaster|Watermelon|Wealth|Webbed|Well Done|Werewolf Fur|White|Winter Solstice|Winter Wrapping|Wintergreen|Wintry|Woven|Yang|Yellow|Yin|Zombie"),
    [3]=split("10 Gallon Hat|100M Visits|1st Birthday Cake|2nd Birthday Cake|3D Glasses|8sty|Alien Head|Alpha Coin|Ancient Stool|Anvil|Applino|Arenabot|Armchair|Balloon Dog|Bandites|Basketball|Bat Wing|Bell|Bitster|Black Cat|Blizmid|Blobfish|BobbVX|Bone|Bowling Pin|Box TV|Brian1KB|Bungeoppang|Cactus Buddy|Cage|Candy|Candy Bucket|Candy Corn|Caramel Apple|CarbonMeister|Cauldron|Chex|Chibi Assault Rifle|Chibi Battle Axe|Chibi Bow|Chibi Burst Rifle|Chibi Chainsaw|Chibi Crossbow|Chibi Daggers|Chibi Distortion|Chibi Energy Pistols|Chibi Energy Rifle|Chibi Exogun|Chibi Fists|Chibi Flamethrower|Chibi Flare Gun|Chibi Flashbang|Chibi Freeze Ray|Chibi Grappler|Chibi Grenade|Chibi Grenade Launcher|Chibi Gunblade|Chibi Handgun|Chibi Holodome|Chibi Jump Pad|Chibi Katana|Chibi Knife|Chibi Maul|Chibi Medkit|Chibi Minigun|Chibi Molotov|Chibi Paintball Gun|Chibi Permafrost|Chibi RPG|Chibi Revolver|Chibi Riot Shield|Chibi Satchel|Chibi Scythe|Chibi Shorty|Chibi Shotgun|Chibi Slingshot|Chibi Smoke Grenade|Chibi Sniper|Chibi Spear|Chibi Spray|Chibi Subspace Tripmine|Chibi Trowel|Chibi Uzi|Chibi War Horn|Chibi Warper|Chibi Warpstone|Chibi Wildcat|Chillman|Chocolate Scoop|Chombie Head|Cobweb|Coconut|Cog|Coinbama|Cookie|Cruz|Cryo Capsule|Crystal|Crystal Heart|Cupcake|DV|D_reamz|Darktru|Day 1|Decorated Tree|Devious Pumpkin|Dice|Diorama Arena|Diorama Backrooms|Diorama Battleground|Diorama Big Arena|Diorama Big Backrooms|Diorama Big Crossroads|Diorama Big Graveyard|Diorama Big Onyx|Diorama Big Splash|Diorama Big Station|Diorama Bridge|Diorama Chess|Diorama Construction|Diorama Crossroads|Diorama Dimension|Diorama Docks|Diorama Graveyard|Diorama Iceberg|Diorama Museum|Diorama Onyx|Diorama Playground|Diorama Sandbox|Diorama Shooting Range|Diorama Splash|Diorama Station|Diorama Studio|Diorama Village|Diorama Westown|Duely Award|Dumbkin|EZ|Elf Hat|Emoji: Hot|Emoji: Imp|Emoji: Nauseated|Emoji: Nerd|Emoji: Weary|Energy Cell|Explosion|Eyeclipse|Fame Star|Fedora Stack|Festive Light|Fireplace|Firework|First Aid|Flip Flop|Football|Four-Leaf Clover|Frankenblob|Frozen Gaming Chair|Gaming Headset|Gargoyle Head|Ghost|Gingerbread Cat|Gingerbread Man|Glory Coin|Golf Ball|Gothic Ring|Gravestone|GreatGuyBoom|Hammer|Happy Gingerbread|Happy Home|Heart|Hidden Pearl|Hook|Hoopie|Horseshoe|Hot Chocolate|Hotdog|Hunt Token|I Survived Season 0|Ice Cube|Incublox|Jellyfish|Jerm|Jingle Bell|Jolly Chair|Jolly Hat|KaiM|Karful|Kashy|Kaye|Keycard 3|Khayri|Lemon Juice|Lemon Slice|Life Buoy|Long Lost Treasure|Magnet|Mega Token|Melonkin|Milo|Mini Ban Hammer|Mini Beach Ball|Mini Candy Cane|Mini Disco Ball|Mini Flamingo Floatie|Mini Key|Mini Portal|Mini Present|Mini Shining Star|Mini Snowglobe|Mini Starfish|Mini Unstable Portal|MiniBloxia|Mixedify|Moai|Money Bag|Money Duffle|Mud|Mystery Block|Ninja Star|Nosniy|Nosniy Games|Ornament|Paparazzi Camera|Participation Trophy|Pawn|Penguin|Peppermint Candy|Pierced Heart|Police Siren|Potion|Potted Cactus|Potted Flower|Pufferfish|Pumpkin Cat|RIA25 Best Shooter|RIA26 Best Shooter|RIVALS|RODNY|Rainbow|Redman|Roblox Plus|Rocket Popsicle|Rocket Ship|Rubber Duck|Rune Ring|Runes|Sand Bucket|Sand Castle|Season 0|Season 1|Season 2|Season 3|Season 3 Stomp|Season 4|Season 4 Stomp|SenseiWarrior|ShadowTrojan|Shady Fried Chicken|Shark|SharkTactics|Shiny Pearl|Ship Wheel|Shooting Star|Shredding Artwork|Skull|Skullgourd|SlingshotBwai|Sneaker|Snorkel Goggles|Snowblob|Snowflake|Snowflake Ring|Snowflakes|Snowman|Soda Can|Spider|Star|Stefan|Stocking|Streamer Microphone|Summer Cooler|Surfboard|Table Lamp|TanqR|Team Crown|Tennis Ball|The Head of Nosniy Bot|The Head of Sensei Bot|Thorn Circle|TinyDude|Traffic Cone|UFO|WE1RD|Warp Disc|Watermelon Slice|Witch Hat|Wreath|Yeti|atorix|elixir (Charm)|enriquebruv|hoppy819|nekoanims|oPixel|philhood|viecti"),
    [4]=split("5B Visits|Acid Splash|Arenafy|Ascend|BANG!|BONK!|Bad Mood|Balloons|Batsplosion|Beach Day|Beacon|Become Bat|Bite|Blip|Bogey|Bonesplosion|Boogie|Broom Ride|Bubble Ball|Caked|Chalked|Chark Attack|Chill Out|Clammed|Clapped|Coalify|Collapse|Confetti|Crushed|Curtain Call|DRIP|Darkheart|David|Decorated Player|Delete|Dematerialize|Diamond Hands|Digitize|Director's Cut|Disintegrate|Electrocute|Elfify|Enlightened|Erased|Faceplant|Falling Icicles|Festive Confetti|Finial|Firework Show|Flick|Flop|Folded|For Glory|Freeze|Frozen|GOOAAALLLL|Giant Ice Spike|Giant Snowball|Gingerbreadify|Goofy Brawl|Grapple Hooked|Hacked|Heartbeat|Heavy Head|High Gravity|Hooked|Ignite|Impact Frame|Impaled|Inflate|Instability|Jolly Judgement|Kiddie Pool|Leprechaunify|Loose Coconut|Lost Soul|Low Gravity|Midas Touch|Mow Them Down|Northern Light Show|OOF|Opulent|Orbital Strike|Paparazzi Flash|Petrify|Pixel Coins|Plushify|Poof|RIP|Rainbow Barf|Reaper|Redify|Rising Star|Roadrunner|Rush|Sizzled|Sleigh Away|Snowballed|Snowmanify|Spaghettified|Spectralized|Splatter|Spooky Confetti|Spotlight|Squawk|Standing Ovation|Stiff|Sun Rays|Swept Away|Those Who Know|Toot|Tough Crowd|Tremble|Tumbleweed|Very Tragic Banana Peel Accident|Warp Sickness|Warped Away|Water Balloons|Whack A Mole|Whirlpool|Wrapped|Yoink|Zombified"),
}
local hashes,palette={},{}
local function hash(s)
    if not s then return 0 end
    if not hashes[s] then
        local val=37
        for i=1,#s do val=(val*131+s:byte(i))%16777213 end
        hashes[s]=val
    end
    return hashes[s]
end
-- Original color studies, not game textures or meshes.
local themes={{"gold",248,195,74},{"glorious",255,215,119},{"key",255,187,78},
    {"frost",111,212,255},{"ice",149,220,246},{"void",152,96,245},
    {"lava",249,100,51},{"fire",255,137,53},{"pearl",223,214,246},
    {"green",113,213,94},{"red",249,81,85},{"blue",74,148,249},
    {"pink",255,145,212},{"black",78,79,94},{"white",229,232,240},
    {"gothic",148,101,177},{"hacker",85,231,122},{"sand",227,182,122}}
local function swatch(s)
    if not s then return rgb(144,151,172) end
    if palette[s] then return palette[s] end
    local h=hash(s)
    local r,g,b=75+h%178,75+math.floor(h/178)%178,75+math.floor(h/31684)%178
    for _,v in ipairs(themes) do
        if s:lower():find(v[1],1,true) then r,g,b=v[2],v[3],v[4] break end
    end
    palette[s]=rgb(r,g,b)
    return palette[s]
end
local itemPage,lastContext=1,nil
local colors={rgb(177,144,250),rgb(255,139,85),rgb(83,210,197),rgb(118,128,154),rgb(226,224,210),rgb(250,154,190)}
local bg,dark,edge,sel=rgb(23,23,25),rgb(16,16,18),rgb(59,59,61),rgb(57,52,78)
local fg,muted,gold=rgb(229,226,235),rgb(155,151,165),rgb(255,214,117)
local accents={rgb(174,160,242),colors[3],colors[2],colors[6],colors[5]}
local function defaults()
    return {key=161,accent=1,enabled=true,preview=true,anim=true,auto=false,
        speed=1,scale=1,opacity=1,stars={},items={},layers={true,true,true,true}}
end
local function copy(v)
    if type(v)~="table" then return v end
    local t={}
    for k,x in pairs(v) do t[k]=copy(x) end
    return t
end
local cfg,saved=defaults(),nil
local tab,cat,page,weapon=1,"all",1,names[1]
local visible,running,dirty,favs=true,true,true,false
local focus,query,status=nil,"","ready  /  visual preview"
local main={x=28,y=76,w=662,h=440}
local side={x=704,y=76,w=202,h=228}
local panel={x=28,y=30,w=243,h=32}
local angle,zoom,clock,burst=0,1,0,-5
local active,drag,px,py,buttons,pressed=nil,nil,0,0,{},{}
local keyNames={[161]="RightShift",[160]="LeftShift",[162]="LeftCtrl",[163]="RightCtrl",
    [45]="Insert",[36]="Home",[35]="End",[46]="Delete",[9]="Tab",[32]="Space"}
for i=65,90 do keyNames[i]=string.char(i) end
for i=48,57 do keyNames[i]=string.char(i) end
for i=112,123 do keyNames[i]="F"..(i-111) end
local function changed(msg)
    if cfg.auto then saved=copy(cfg) end
    status=msg or "updated"
    dirty=true
end
local function toggle()
    visible=not visible
    focus=nil
    drag=nil
    dirty=true
end
local function bind()
    if focus=="key" then focus=nil else focus="key" end
    dirty=true
end
local function clamp(x,a,b) return math.max(a,math.min(b,x)) end

-- Reuse primitives and update only properties that changed.
local pools={Square={},Text={},Line={}}
local counts={}
local function put(o,k,v)
    if o[k]~=v then o.obj[k]=v o[k]=v end
end
local function point(o,k,x,y)
    x,y=math.floor(x+.5),math.floor(y+.5)
    if o[k.."X"]~=x or o[k.."Y"]~=y then
        o.obj[k]=vec(x,y)
        o[k.."X"],o[k.."Y"]=x,y
    end
end
local base,scale,accent
local function primitive(t,color,z)
    counts[t]=counts[t]+1
    local idx=counts[t]
    local o=pools[t][idx]
    if not o then
        o={obj=Drawing.new(t)}
        pools[t][idx]=o
        if t=="Square" then o.obj.Filled=true end
        if t=="Text" then
            pcall(function() o.obj.Font=Drawing.Fonts.Monospace end)
        end
    end
    put(o,"Color",color)
    put(o,"Transparency",t=="Square" and cfg.opacity or 1)
    put(o,"ZIndex",base+z)
    put(o,"Visible",true)
    return o
end
local function start(win,z)
    active,base,scale=win,z,win==panel and 1 or cfg.scale
end
local function rect(x,y,w,h,c,z)
    local o=primitive("Square",c,z or 2)
    point(o,"Position",active.x+x*scale,active.y+y*scale)
    point(o,"Size",math.max(1,w*scale),math.max(1,h*scale))
end
local function text(x,y,s,c)
    local o=primitive("Text",c or fg,12)
    put(o,"Text",tostring(s))
    if o.size~=scale then
        local n=math.floor(14*scale+.5)
        if not pcall(function() o.obj.FontSize=n end) then o.obj.Size=n end
        o.size=scale
    end
    point(o,"Position",active.x+x*scale,active.y+y*scale)
end
local function line(x,y,a,b,c,width,z)
    local o=primitive("Line",c,z or 6)
    point(o,"From",active.x+x*scale,active.y+y*scale)
    point(o,"To",active.x+a*scale,active.y+b*scale)
    put(o,"Thickness",math.max(1,width*scale))
end
local function hit(x,y,w,h,fn)
    buttons[#buttons+1]={active.x+x*scale,active.y+y*scale,w*scale,h*scale,fn}
end
local function button(x,y,w,h,s,fn,on)
    rect(x,y,w,h,on and accent or edge,4)
    rect(x+1,y+1,w-2,h-2,dark,5)
    text(x+math.max(4,(w-#s*7.6)*.5),y+(h-16)*.5,s,on and accent or fg)
    hit(x,y,w,h,fn)
end
local function window(win,z,title)
    start(win,z)
    rect(-2,-2,win.w+4,win.h+4,rgb(49,44,67),0)
    rect(-1,-1,win.w+2,win.h+2,edge,1)
    rect(0,0,win.w,win.h,bg,2)
    hit(0,0,win.w,win.h,function() end)
    hit(0,0,win.w,30,function() drag={win,px-win.x,py-win.y} end)
    if title then
        text(12,7,title)
        rect(0,30,win.w,1,edge,3)
    end
end
local function selection(name)
    return cfg.items[name] or {}
end
local function set(name,t,value)
    local row=selection(name)
    row[t]=value
    cfg.items[name]=next(row) and row or nil
end
local function option(t)
    if cfg.enabled and cfg.layers[t] then return selection(weapon)[t] end
end
local function showPreview()
    window(side,30,"preview")
    button(144,5,22,20,"-",function() zoom=clamp(zoom-.1,.6,1.15) end)
    button(172,5,22,20,"+",function() zoom=clamp(zoom+.1,.6,1.15) end)
    rect(6,36,190,185,dark,3)
    hit(6,36,190,185,function() drag={"turn",px,angle} end)
    local skin,wrap,charm,fx=option(1),option(2),option(3),option(4)
    local color=swatch(skin)
    local tint=wrap and swatch(wrap) or color
    local a=angle-.28
    local cs,sn=math.cos(a)*zoom,math.sin(a)*zoom
    local function xy(x,y) return 101+x*cs-y*sn,121+x*sn+y*cs end
    local function bar(x,y,u,v,w,c,z)
        local ax,ay=xy(x,y)
        local bx,by=xy(u,v)
        line(ax,ay,bx,by,c,w*zoom,z)
    end
    local steel=rgb(67,71,89)
    local k=kind[weapon]
    if k=="melee" then
        bar(-65,0,54,0,9,steel)
        bar(-60,0,-25,0,10,tint,7)
        if weapon=="Battle Axe" or weapon=="Maul" then
            bar(35,-27,35,27,25,color,7)
            for _,d in ipairs({-1,1}) do
                bar(23,19*d,51,32*d,13,tint,8)
                bar(20,24*d,51,37*d,3,fg,9)
            end
        else
            bar(-18,-16,-18,16,6,tint,7)
            bar(-13,0,57,0,14,color,7)
            bar(-11,-5,60,-5,2,fg,8)
            bar(54,5,69,-6,3,tint,8)
        end
    elseif k=="utility" then
        bar(-21,0,21,0,43,steel)
        bar(-15,-25,15,-25,11,tint,7)
        bar(-19,0,19,0,29,color,7)
        bar(-12,0,12,0,6,tint,8)
        bar(0,-12,0,12,6,tint,8)
    else
        local short=k=="pistols"
        local endX=short and 36 or 68
        bar(-20,3,-28,34,13,steel)
        if not short then
            bar(-62,6,-27,0,17,steel)
            bar(-62,-4,-62,18,5,color,7)
            bar(6,0,14,30,16,tint,7)
        end
        bar(14,-4,endX,-4,k=="heavy" and 16 or 7,steel,7)
        bar(-32,0,short and 27 or 39,0,21,color,8)
        bar(-30,-8,25,-8,4,tint,9)
        for i=0,4 do bar(4+i*5,-4,2+i*5,5,2,steel,9) end
        if k=="marksman" then bar(-23,-18,15,-18,9,tint,9) end
    end
    if skin then
        local seed=hash(skin)
        local trim=swatch(skin.." trim")
        local len=k=="utility" and 14 or k=="melee" and 34 or 22
        bar(-len,-3,len,-3,2,trim,9)
        for j=0,seed%4 do
            local x=-len+4+j*5
            bar(x,-4,x+1,4,2,trim,9)
        end
    end
    if wrap then
        local seed=hash(wrap)
        local width=k=="utility" and 16 or k=="melee" and 29 or 23
        local contrast=swatch(wrap.." pattern")
        local step=4+seed%5
        for x=-width,width,step do
            local y=(x+width)/step
            local skew=math.floor(seed/8)%7-3
            if seed%3==0 then
                bar(x,-4,x+skew,4,3,tint,10)
            elseif seed%3==1 then
                bar(x,-4,x+step,0,2,tint,10)
                bar(x+step,0,x,4,2,contrast,10)
            else
                bar(x,-4,x,4,step,y%2==0 and tint or contrast,10)
            end
        end
    end
    if charm then
        local x,y=xy(-12,6)
        local dx=cfg.anim and math.sin(clock*4)*5 or 0
        local seed=hash(charm)
        local sides=3+seed%6
        local rad=6+math.floor(seed/6)%4
        line(x,y,x+dx,y+21-rad,fg,1,10)
        local u,v=x+dx,y+21
        for j=1,sides do
            local t=(j-1)*math.pi*2/sides-1.57
            local b=t+math.pi*2/sides
            line(u+rad*math.cos(t),v+rad*math.sin(t),u+rad*math.cos(b),v+rad*math.sin(b),swatch(charm),2,11)
        end
        line(u-2,v,u+2,v,swatch(charm.." gem"),4,11)
    end
    if fx and clock-burst<1 then
        for i=1,18 do
            local t=i*math.pi/9
            local r=(clock-burst)*67
            line(101+math.sin(t)*r,121+math.cos(t)*r,101+math.sin(t)*(r+8),121+math.cos(t)*(r+8),swatch(fx),2,11)
        end
    end
    text(12,184,weapon,muted)
    local title=option(tab) or skin or "(default)"
    text(12,201,#title>21 and title:sub(1,19)..".." or title,accent)
end

local function settings()
    text(16,102,"toggle key",muted)
    button(149,97,153,26,focus=="key" and "press key..." or keyNames[cfg.key],bind,true)
    for i,entry in ipairs({{"scale","ui scale",.1,.7,1.3},{"opacity","opacity",.1,.5,1},{"speed","rotation",.25,0,3}}) do
        local k,y=entry[1],104+i*41
        local function adjust(sign)
            cfg[k]=clamp(cfg[k]+entry[3]*sign,entry[4],entry[5])
            changed()
        end
        text(16,y,entry[2],muted)
        button(149,y-5,30,25,"-",function() adjust(-1) end)
        text(200,y,math.floor(cfg[k]*100+.5).."%",accent)
        button(272,y-5,30,25,"+",function() adjust(1) end)
    end
    text(16,270,"accent",muted)
    for i,c in ipairs(accents) do
        local x=149+(i-1)*32
        rect(x,268,24,18,c,5)
        hit(x,268,24,18,function() cfg.accent=i changed() end)
    end
    for i,entry in ipairs({{"preview","show preview"},{"anim","animate preview"},{"auto","auto-save in memory"}}) do
        local k=entry[1]
        button(347,97+(i-1)*41,286,26,(cfg[k] and "[x] " or "[ ] ")..entry[2],function()
            cfg[k]=not cfg[k] changed()
        end,cfg[k])
    end
    text(347,226,"saves last until unload",muted)
    text(347,250,"preview changes only",muted)
    button(16,317,145,27,"save",function() saved=copy(cfg) status="saved in memory" end)
    button(177,317,145,27,"load",function()
        if saved then cfg=copy(saved) status="loaded" else status="no save yet" end
    end)
    button(338,317,145,27,"reset",function()
        cfg=defaults() angle=0 zoom=1 query="" favs=false changed("reset")
    end)
    button(499,317,145,27,"unload",function() running=false end)
end
local function matches(s)
    return query=="" or string.find(string.lower(s),query,1,true)~=nil
end
local function browser()
    for i,k in ipairs(categories) do
        local x=13+(i-1)*80
        text(x+4,82,k,cat==k and accent or muted)
        if cat==k then rect(x,103,74,1,accent,4) end
        hit(x,78,78,28,function() cat=k page=1 end)
    end
    local list={}
    local function starKey(t,n,s)
        return t.."/"..(t==1 and n or "").."/"..s
    end
    local function fits(n,s)
        return (not favs or cfg.stars[starKey(tab,n,s)]) and (matches(n) or matches(s))
    end
    local shared=false
    if tab~=1 then
        for _,s in ipairs(catalog[tab]) do
            if matches(s) and (not favs or cfg.stars[starKey(tab,"",s)]) then shared=true break end
        end
    end
    for _,name in ipairs(names) do
        if cat=="all" or cat==kind[name] then
            local ok=shared or (matches(name) and not favs)
            if tab==1 and not ok then
                for _,s in ipairs(skins[name]) do if fits(name,s) then ok=true break end end
            elseif tab~=1 and not ok and matches(name) then
                for _,s in ipairs(catalog[tab]) do if fits(name,s) then ok=true break end end
            end
            if ok then list[#list+1]=name end
        end
    end
    local pages=math.max(1,math.ceil(#list/12))
    page=clamp(page,1,pages)
    local first=(page-1)*12+1
    local found=false
    for i=first,first+11 do if list[i]==weapon then found=true end end
    if not found and list[first] then weapon=list[first] end
    rect(13,114,282,244,edge,3)
    rect(14,115,280,242,dark,4)
    rect(306,114,343,213,edge,3)
    rect(307,115,341,211,dark,4)
    for i=first,math.min(first+11,#list) do
        local name,y=list[i],116+(i-first)*18
        if weapon==name then rect(15,y,278,18,sel,5) end
        text(23,y+1,name)
        if cfg.enabled and next(selection(name)) then text(266,y+1,"on",accent) end
        hit(15,y,278,18,function() weapon=name angle=0 status="preview  /  "..name end)
    end
    button(91,334,25,21,"<",function() page=(page-2)%pages+1 end)
    text(140,336,page.."/"..pages,muted)
    button(187,334,25,21,">",function() page=page%pages+1 end)
    if #list==0 then text(25,125,"no matches",muted) return end
    local row=selection(weapon)
    local choices={}
    local entries=tab==1 and skins[weapon] or catalog[tab]
    for _,s in ipairs(entries) do
        if fits(weapon,s) then choices[#choices+1]=s end
    end
    local context=tab.."|"..weapon.."|"..query.."|"..tostring(favs)
    if context~=lastContext then
        lastContext=context
        itemPage=1
        for i,s in ipairs(choices) do if row[tab]==s then itemPage=math.ceil(i/8) end end
    end
    local total=math.max(1,math.ceil(#choices/8))
    itemPage=clamp(itemPage,1,total)
    local function entry(i,s)
        local y=116+i*21
        local on=row[tab]==s
        if on then rect(308,y,339,21,sel,5) end
        text(317,y+2,s or "(default)",on and accent or fg)
        hit(308,y,302,21,function()
            set(weapon,tab,s)
            if tab==4 then burst=clock end
            changed(weapon.."  /  "..(s or "default"))
        end)
        if s then
            local id=starKey(tab,weapon,s)
            rect(584,y+5,11,11,swatch(s),6)
            text(618,y+2,"*",cfg.stars[id] and gold or muted)
            hit(610,y,37,21,function()
                cfg.stars[id]=not cfg.stars[id] or nil
                changed("favorites updated")
            end)
        end
    end
    entry(0,nil)
    for i=1,8 do
        local s=choices[(itemPage-1)*8+i]
        if s then entry(i,s) end
    end
    if #choices==0 then text(318,149,"no catalog entries",muted) end
    text(317,306,#choices.." items",muted)
    button(467,305,29,20,"<",function() itemPage=(itemPage-2)%total+1 end)
    text(524,307,itemPage.."/"..total,accent)
    button(609,305,29,20,">",function() itemPage=itemPage%total+1 end)
    button(307,333,44,24,cfg.layers[tab] and "[x]" or "[ ]",function()
        cfg.layers[tab]=not cfg.layers[tab] changed()
    end,cfg.layers[tab])
    if tab==1 then
        button(358,333,90,24,"equipped",function()
            itemPage=1
            for i,s in ipairs(choices) do if s==row[tab] then itemPage=math.ceil(i/8) end end
            status=row[tab] or "default"
        end)
    else
        button(358,333,90,24,"apply all",function()
            for _,name in ipairs(names) do set(name,tab,row[tab]) end
            changed("updated all previews")
        end)
    end
    button(455,333,86,24,"random",function()
        if #choices==0 then status="no matching items" return end
        local i=math.random(#choices)
        itemPage=math.ceil(i/8)
        set(weapon,tab,choices[i])
        if tab==4 then burst=clock end
        changed("preview  /  "..choices[i])
    end)
    if tab==4 then
        button(548,333,100,24,"preview",function()
            if option(4) then cfg.preview=true burst=clock else status="select and enable an effect" end
        end)
    end
end
local function paint()
    buttons={}
    for k in pairs(pools) do counts[k]=0 end
    accent=accents[cfg.accent]
    if visible then
        window(main,1,"lithium skin changer")
        text(487,7,"RIVALS  /  preview",muted)
        for i,k in ipairs(tabs) do
            button(13+(i-1)*129,41,119,26,k,function()
                tab=i query="" page=1
            end,tab==i)
        end
        if tab==5 then settings() else browser() end
        button(13,369,109,26,cfg.enabled and "[x] enabled" or "[ ] enabled",function()
            cfg.enabled=not cfg.enabled changed(cfg.enabled and "enabled" or "disabled")
        end,cfg.enabled)
        local s=query
        if focus=="search" then s=s.."_" elseif s=="" then s="search ( / )" end
        button(130,369,182,26,s,function()
            if tab==5 then tab=1 end
            focus="search"
        end,focus=="search")
        button(320,369,65,26,"favs",function() favs=not favs if tab==5 then tab=1 end end,favs)
        button(443,369,96,26,"restore",function() cfg.items[weapon]=nil changed("restored") end)
        button(547,369,101,26,"clear all",function() cfg.items={} changed("cleared") end)
        rect(13,405,635,1,edge,4)
        rect(15,420,6,6,accent,4)
        text(30,414,status,muted)
        if cfg.preview then showPreview() end
    end
    window(panel,60)
    text(6,7,"::",muted)
    button(26,5,92,22,visible and "hide menu" or "show menu",toggle)
    button(124,5,113,22,focus=="key" and "press key..." or keyNames[cfg.key],bind,true)
    for k,pool in pairs(pools) do
        for i=counts[k]+1,#pool do put(pool[i],"Visible",false) end
    end
    dirty=false
end

local function edgeDown(k)
    local down=iskeypressed(k)
    local result=down and not pressed[k]
    pressed[k]=down
    return result
end
local function keyboard()
    if focus=="key" then
        if edgeDown(27) then focus=nil dirty=true return end
        for k in pairs(keyNames) do
            if edgeDown(k) then cfg.key=k focus=nil changed("menu key  /  "..keyNames[k]) return end
        end
    elseif focus=="search" then
        if edgeDown(27) then query="" focus=nil
        elseif edgeDown(13) then focus=nil
        elseif edgeDown(8) then query=query:sub(1,-2)
        else
            for i=32,90 do
                if (i==32 or (i>=48 and i<=57) or i>=65) and edgeDown(i) and #query<20 then
                    query=query..string.char(i):lower()
                end
            end
        end
        page=1 dirty=true
    else
        if edgeDown(cfg.key) then toggle() end
        if visible and edgeDown(191) then
            focus="search" if tab==5 then tab=1 end dirty=true
        end
    end
end
local wasDown=false
local function pointer()
    px,py=mouse.X,mouse.Y
    local down=ismouse1pressed()
    if down and not wasDown then
        focus=nil
        for i=#buttons,1,-1 do
            local b=buttons[i]
            if px>=b[1] and py>=b[2] and px<b[1]+b[3] and py<b[2]+b[4] then
                b[5]() break
            end
        end
        dirty=true
    elseif down and drag then
        if drag[1]=="turn" then angle=drag[3]+(px-drag[2])*.018
        else
            drag[1].x=math.max(0,px-drag[2])
            drag[1].y=math.max(0,py-drag[3])
        end
        dirty=true
    elseif not down then drag=nil end
    wasDown=down
end
local function update()
    keyboard()
    pointer()
    clock=clock+1/30
    if visible and cfg.preview then
        if cfg.anim and not drag and cfg.speed>0 then angle=angle+.009*cfg.speed dirty=true end
        if clock-burst<1.1 then dirty=true end
    end
    if dirty then paint() end
end
local function clean()
    for _,pool in pairs(pools) do
        for _,o in ipairs(pool) do pcall(function() o.obj:Remove() end) end
    end
end
while running do
    local ok,err=pcall(update)
    if not ok then clean() error("Lithium visual menu: "..tostring(err)) end
    wait(1/30)
end
clean()
