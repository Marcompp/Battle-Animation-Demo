extends "res://scripts/battle/roster.gd"
## The character select screen (and, at the end, the stage select): a grid of the whole cast, a search box, sorting,
## and a panel with the highlighted fighter's stats and skills. C opens it from a
## battle: pick YOU, then the FOE, and a random battle between the two starts.
## `select_step` (base.gd) says whether it is up, so the scene reload that opens
## and closes it needs no other state. Everything here is named sel_/_sel_/select_.

const SEL_COLS := 8
const SEL_ROWS := 4
const SEL_CELL := Vector2(32, 30)
const SEL_GRID_Y := 14.0
const SEL_PV_SIZE := Vector2(52, 72)  # the big preview box
const SEL_MAX_QUERY := 20
const SEL_SORTS := ["ROSTER", "NAME", "HP", "DMG", "HIT", "CRT", "DEF", "EVA"]  # Tab cycles these
const SEL_STAT_PROPS := {"HP": "max_hp", "DMG": "dmg", "HIT": "hit", "CRT": "crt", "DEF": "def", "EVA": "eva"}
const SEL_TYPEABLE := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -.'"
const SEL_PCT := "101001010100101"  # a % sign, drawn by hand: the pixel font has none

## Tags for the characters: each tag lists the classes it names directly. Tags overlap freely,
## and they nest: TAG_PARENTS says what a tag implies, so a GHOUL is also UNDEAD, GHOST, SPIRIT
## and UNDERWORLD, and search finds it by any of them. The panel shows only the direct tags.
## HUMAN and WORLDWARRIOR (a human from a real-world culture) are worked out when the tags
## are made: a new class goes in every group that fits, and in HUMAN if it is one.
## Every class is in exactly one of MALE, FEMALE and NOGENDER (only for the truly
## genderless: constructs, plants, slimes, aberrations, formless spirits. An animal is MALE or FEMALE).
## Search also looks at what the body and weapon say (SEL_FLAG_WORDS, SEL_WEAPON_WORDS).
const TAGS := {
	"GHOUL": ["ghoul", "giantghoul", "ghoulpoderio", "ghoullorde"],
	"GHOST": ["ghost", "poltergeist", "apparition", "banshee", "ghostmage", "willowisp", "wraith", "specter"],
	"POLTERGEIST": ["poltergeist"],
	"SKELETON": ["skeleton", "skelarcher", "skelrider", "skelpirate", "skelknight"],
	"ZOMBIE": ["zombie", "draugr", "mummy", "frankenstein", "abomination", "jiangshi", "revenant", "wight"],
	"MUMMY": ["mummy"],
	"DRAUGR": ["draugr"],
	"JIANGSHI": ["jiangshi"],
	"FRANKENSTEIN": ["frankenstein", "abomination"],
	"VAMPIRE": ["vampire"],
	"LICH": ["lich", "dracolich"],
	"DULLAHAN": ["dullahan", "horseman", "mirrorknight"],
	"DEATHKNIGHT": ["deathknight"],
	"REAPER": ["reaper", "shinigami"],
	"DEMON": ["demon", "imp", "succubus", "balrog", "demonlord", "demonrider", "demonguitar", "fiend", "ifrit", "hellbound", "oni", "fury", "behemoth", "fallen"],
	"IMP": ["imp"],
	"SUCCUBUS": ["succubus"],
	"BALROG": ["balrog"],
	"DEMONLORD": ["demonlord"],
	"FIEND": ["fiend", "behemoth"],
	"UNDERWORLD": ["cerberus", "fury", "hellbound", "reaper"],
	"SPIRIT": ["genie", "ifrit", "nereid", "pyriad", "nymph", "kasaobake", "yukionna", "saci", "pureone"],
	"ELEMENTAL": ["ifrit", "pyriad", "nereid", "genie", "yukionna", "phoenix", "sylph", "sprite", "snowman", "icelady"],
	"FIRE": ["ifrit", "pyriad", "phoenix", "fireelf", "balrog", "ghoullorde", "kaiju", "fireworker", "willowisp", "sprite"],
	"ICE": ["yukionna", "frosttroll", "snowelf", "snowelfknight", "polarbear", "yeti", "snowman", "icelady"],
	"OTHERWORLD": ["unicorn", "dullahan", "banshee", "leprechaun", "satyr", "genie", "saci"],
	"FAIRY": ["fairy", "fairylady", "fairyknight", "sprite"],
	"LEPRECHAUN": ["leprechaun"],
	"SATYR": ["satyr"],
	"NYMPH": ["nymph", "dryad"],
	"DRYAD": ["dryad"],
	"UNICORN": ["unicorn"],
	"HEAVENLY": ["angel", "cupid", "garuda", "wargod", "demigod", "asura"],
	"VALKYRIE": ["valkyrie"],
	"ANGEL": ["angel", "fallen"],
	"FALLEN": ["fallen"],
	"DEITY": ["wargod", "asura", "cupid", "garuda", "demigod"],
	"YOKAI": ["oni", "tengu", "kitsune", "kyubi", "tanuki", "nekomata", "kasaobake", "yukionna"],
	"SHAPESHIFTER": ["mimic", "doppelganger", "slimeshifter", "imposter", "kitsune", "kyubi", "tanuki", "nekomata", "werewolf", "disguisemaster"],
	"FOX": ["kitsune", "kyubi"],
	"HIGHELF": ["elfmage", "magister"],
	"LOWELF": ["lowelf", "lowelfthief", "chainsawelf"],
	"WOODELF": ["woodelf"],
	"DARKELF": ["darkelf", "darkelfrogue"],
	"CAVEELF": ["caveelf", "caveelfsentinel"],
	"SEAELF": ["seaelf", "seaelfwitch"],
	"SNOWELF": ["snowelf", "snowelfknight"],
	"HOLIDAYELF": ["holidayelf"],
	"FIREELF": ["fireelf"],
	"STARELF": ["starelf"],
	"GREENELF": ["greenelf"],
	"GOBLIN": ["goblin", "gobtower", "gobslinger", "spiderrider", "goblinrogue", "goblinduelist", "goblinberserker"],
	"HOBGOBLIN": ["hobgoblin"],
	"BUGBEAR": ["bugbear"],
	"KOBOLD": ["kobold", "koboldshaman"],
	"ORC": ["orc", "orcarcher", "orcshaman"],
	"OGRE": ["ogre"],
	"TROLL": ["troll", "frosttroll"],
	"CYCLOPS": ["cyclops"],
	"GIANT": ["hekatonkheir"],
	"GNOME": ["gnome", "gnomeng", "gnomemech", "gnomewitch"],
	"GNOLL": ["gnoll"],
	"MERMAN": ["merman"],
	"MERMAID": ["mermaid"],
	"TRITON": ["triton", "tritonrider"],
	"LIZARDFOLK": ["lizard", "lizwitch", "lizbandit", "lizdrake"],
	"REPTILIAN": ["reptilian"],
	"SAURIAN": ["saurian", "saurianf"],
	"LAMIA": ["lamia"],
	"SERPENT": ["basilisk", "seaserpent", "hydra", "lindworm", "cockatrice"],
	"CENTAUR": ["centaur", "centauress", "amazon", "centaurknight"],
	"HARPY": ["harpy", "harpyknight", "harpyharpist"],
	"BIRDFOLK": ["garuda", "tengu"],
	"SIREN": ["siren"],
	"MINOTAUR": ["minotaur", "minoknight"],
	"WEREWOLF": ["werewolf"],
	"LIONMAN": ["lionman"],
	"WILDBORN": ["wildborn"],
	"PIGMAN": ["pigman"],
	"MOLEMAN": ["moleman"],
	"HORSEHEAD": ["horseknight"],
	"HYBRID": ["chimera", "manticore", "sphinx", "drider", "cerberus"],
	"GORGON": ["gorgon"],
	"SPHINX": ["sphinx"],
	"DRAGON": ["dragon", "wyrm", "wyvern", "lindworm", "dracolich"],
	"ABERRATION": ["eldritch", "faceless", "enigma", "imposter", "doppelganger", "boogieman", "mimic", "gazer"],
	"SLIME": ["slime", "slimegirl", "slimey", "slimeshifter", "sludge", "mirrorslime"],
	"PLANT": ["treant", "flower", "cactus", "mandrake", "mushroom"],
	"TREANT": ["treant"],
	"FUNGUS": ["mushroom"],
	"CONSTRUCT": ["golem", "mgolem", "terracotta", "magidrone", "toysoldier", "gargoyle", "scarecrow", "snowman", "livingmirror"],
	"GOLEM": ["golem", "mgolem", "terracotta"],
	"ALIEN": ["alien", "reptilian"],
	"MONSTER": ["kraken", "hydra", "tarrasque", "kaiju", "sandworm", "giantscorpion", "crab", "sasquatch", "yeti", "giantfrog", "giantrat", "giantbat", "spider", "killerrabbit"],
	"KAIJU": ["kaiju", "tarrasque", "behemoth", "sandworm", "kraken"],
	"DINOSAUR": ["trex", "triceratops", "stegosaur", "ankylosaur", "saurian", "saurianf"],
	"BEAR": ["bear", "polarbear"],
	"CANINE": ["wolf", "direwolf", "cerberus", "gnoll"],
	"CAT": ["tiger", "wtiger", "lion", "manticore", "nekomata"],
	"BIRD": ["eagle", "owly", "owlysamurai", "phoenix", "cockatrice", "garuda"],
	"ARACHNID": ["spider", "giantscorpion", "drider"],
	"INSECT": ["apis"],
	"AMPHIBIAN": ["giantfrog"],
	"ELEPHANT": ["elephant", "mammoth"],
	"UNGULATE": ["ox", "boar", "rhino", "hippo"],
	"PRIMATE": ["monkeyking", "yeti", "sasquatch"],
	"RODENT": ["giantrat", "killerrabbit"],
	"MARSUPIAL": ["kangaroo"],
	"AQUATIC": ["shark", "jellyfish", "kraken", "seaserpent", "abyssal", "nereid", "crab"],
	"SHARK": ["shark", "sharktooth"],
	"CEPHALOPOD": ["kraken", "abyssal", "imposter"],
	"ANIMAL": ["wolf", "direwolf", "tiger", "wtiger", "lion", "mammoth", "giantbat", "eagle", "owly", "shark", "jellyfish", "kangaroo", "giantrat", "killerrabbit", "boar", "ox", "rhino", "hippo", "apis", "giantfrog", "spider", "giantscorpion", "elephant", "bear", "polarbear"],
	"SEAFARING": ["fisherman", "diver", "fishrider", "tritonrider"],
	"PIRATE": ["pirate", "buccaneer", "corsair", "skelpirate", "seaelf"],
	"HORSERIDER": ["horse", "horsesword", "horseaxe", "horsebow", "horsestaff", "horsemage", "horsesamurai", "mamluk", "khan", "cowboy", "plainsrider", "cataphract", "hussar", "slinghorse", "flailhorse"],
	"CAMELRIDER": ["camel", "camelsword"],
	"BIRDRIDER": ["birdrider", "birdarcher"],
	"WOLFRIDER": ["wolfrider"],
	"BEARRIDER": ["bearrider"],
	"TIGERRIDER": ["tigerrider"],
	"DRAGONRIDER": ["drake", "dragoon", "lizdrake"],
	"FISHRIDER": ["fishrider", "tritonrider"],
	"ELEPHANTRIDER": ["elephant"],
	"DEERRIDER": ["reindeer", "elkrider", "sledrider"],
	"SNAILRIDER": ["snailknight"],
	"SPIDERRIDER": ["spiderrider"],
	"GRYPHONRIDER": ["gryphon"],
	"PEGASUSRIDER": ["pegasus", "einherjar", "pegasusmage"],
	"UNICORNRIDER": ["unicorn"],
	"ZEBRARIDER": ["zebrarider"],
	"CHARIOT": ["chariot"],
	"DEMONRIDER": ["demonrider", "skelrider", "reaper", "horseman"],
	"RIDER": ["gobtower"],
	"KNIGHT": ["horse", "horsesword", "horseaxe", "horsemage", "armor", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "flail", "paladin", "templar", "cataphract", "snailknight", "fairyknight", "snowelfknight", "centaurknight", "magitekknight", "harpyknight", "gryphon", "pegasus", "einherjar", "dullahan", "knight", "runeknight", "skelknight", "mirrorknight"],
	"GLADIATOR": ["gladiator", "secutor", "retiarius", "scissor"],
	"SOLDIER": ["spear", "footman", "bayonet", "musketeer", "halberdier", "landsknecht", "swissguard", "centurion", "praetorian", "hoplite", "stratioti", "toysoldier", "trooper", "dogsoldier", "hussite", "immortal", "varangian", "falxman", "cossack", "highlander", "squire", "pikeman", "flagbearer", "sniper", "longbowman"],
	"MERCENARY": ["landsknecht", "brigand", "vandal", "barbarian", "ronin"],
	"THIEF": ["rogue", "phantom", "persianrogue", "goblinrogue", "lowelfthief", "darkelfrogue", "thief"],
	"ASSASSIN": ["assassin", "hashashin", "hitman", "ninja", "kunoichi"],
	"SPY": ["spy", "disguisemaster"],
	"ROGUE": ["saboteur"],
	"OUTLAW": ["brigand", "outlaw", "lizbandit", "cangaceiro", "vandal"],
	"GANGSTER": ["mafiadon", "hitman", "knuckleduster"],
	"CRIMINAL": ["prisoner", "serialkiller", "gambler", "delinquent"],
	"LAWMAN": ["sheriff", "warden", "detective", "jitte"],
	"JUSTICE": ["judge", "executioner", "inquisitor", "witchhunter"],
	"CLERGY": ["priest", "nun", "monk", "armorstaff", "exorcist", "saint", "prophet", "inquisitor"],
	"HOLYWARRIOR": ["paladin", "templar", "inquisitor", "witchhunter", "exorcist", "sohei"],
	"MONASTIC": ["monk", "xiaolin", "sohei", "yamabushi", "enlightened", "nun"],
	"SHRINE": ["miko", "sohei", "yamabushi", "onmyoji"],
	"WITCH": ["witch", "gnomewitch", "seaelfwitch", "lizwitch"],
	"WIZARD": ["mage", "archmage", "armormage", "horsemage", "magister", "elfmage", "pegasusmage", "spellsword", "darkmage", "sorcerer", "wizard"],
	"SHAMAN": ["shaman", "orcshaman", "koboldshaman", "starelf", "medium"],
	"NECROMANCER": ["necromancer", "lich"],
	"OCCULT": ["occultist", "necromancer", "medium", "exorcist", "deepcaller", "eldritch", "abyssal", "plaguedoc", "darkmage", "warlock"],
	"DRUID": ["druid", "dryad", "greenelf"],
	"NATURE": ["woodelf", "treant", "nymph", "wildborn"],
	"ALCHEMY": ["alchemist", "chirurgion", "plaguedoc"],
	"SPELLCASTER": ["occultist", "magigirl", "dmagigirl", "illusionist", "painter", "warlock", "mathemagician"],
	"PSIONIC": ["psychic", "telekinetic", "standuser", "prophet"],
	"CIRCUS": ["jester", "harlequin", "clown", "ringmaster", "acrobat", "mime", "illusionist"],
	"DANCER": ["dancer", "bellydancer", "poledancer"],
	"MUSICIAN": ["bard", "skald", "maestro", "opera", "komuso", "demonguitar", "harpyharpist", "conch"],
	"PERFORMER": ["luchador", "thespian", "disguisemaster"],
	"WORKER": ["blacksmith", "miner", "farmer", "lumberjack", "gravedigger", "fisherman", "merchant", "maid", "painter", "chef", "seamstress"],
	"SCHOLAR": ["scribe", "philosopher", "strategist", "elder", "archmage", "mathemagician"],
	"ENGINEER": ["artificer", "gnomeng", "gnomemech", "magitek", "fireworker"],
	"NOBILITY": ["lord", "princess", "pharaoh", "khan", "gentleman"],
	"MARTIALARTIST": ["martial", "sumo", "platokles", "jeetkunedo", "drunkenfist", "kungfu", "nunchaku", "boxer", "muaythai", "capoeirista", "luchador", "xiaolin", "monk", "monkeyking", "katar", "bodyguard"],
	"BOXING": ["boxer", "kangaroo"],
	"WRESTLING": ["sumo", "luchador", "platokles"],
	"KUNGFU": ["kungfu", "xiaolin", "drunkenfist", "monkeyking", "nunchaku"],
	"DUELIST": ["fencer", "musketeer", "matador", "goblinduelist", "kensei", "samurai", "ronin"],
	"SWASHBUCKLER": ["pirate", "corsair", "musketeer", "fencer", "phantom"],
	"HUNTER": ["wolfrider", "outlaw", "blowdart", "boomerang", "vamphunter", "witchhunter", "adventurer", "ranger", "hunter", "trapper"],
	"GUN": ["gunslinger", "musketeer", "janissary", "buccaneer", "bayonet", "cowboy", "sheriff", "outlaw", "hitman", "mafiadon", "cangaceiro", "bandeirante", "skelpirate", "detective", "ikkoikki", "clown", "toysoldier", "sniper"],
	"MAGITEK": ["magitek", "mgolem", "trooper", "magitekknight", "magidrone", "elfmage", "lowelf", "lowelfthief", "chainsawelf"],
	"STEAMPUNK": ["artificer", "gnomeng", "gnomemech"],
	"SCIFI": ["astronaut", "alien", "reptilian"],
	"NORSE": ["viking", "valkyrie", "einherjar", "berserker", "draugr", "skald", "varangian", "opera", "runeknight"],
	"GREEK": ["hoplite", "amazon", "amazonwarrior", "centaur", "centauress", "gorgon", "cyclops", "demigod", "philosopher", "hekatonkheir", "satyr", "minotaur", "platokles", "chariot", "siren", "fury", "nereid"],
	"ROMAN": ["gladiator", "secutor", "retiarius", "centurion", "praetorian", "scissor"],
	"BYZANTINE": ["cataphract", "stratioti", "varangian"],
	"CELTIC": ["druid", "highlander", "leprechaun", "banshee", "dullahan"],
	"SCOTTISH": ["highlander"],
	"IRISH": ["leprechaun", "banshee", "dullahan"],
	"ENGLISH": ["gentleman", "knuckleduster", "vamphunter", "pikeman", "longbowman", "thespian"],
	"FRENCH": ["musketeer", "mime", "phantom", "fencer", "chef", "seamstress"],
	"IBERIAN": ["matador", "slinger"],
	"GERMANIC": ["landsknecht", "halberdier", "livingmirror"],
	"SWISS": ["swissguard"],
	"ITALIAN": ["maestro", "mafiadon"],
	"SLAVIC": ["hussar", "cossack", "hussite"],
	"CRUSADER": ["templar", "paladin"],
	"JAPANESE": ["samurai", "ninja", "kunoichi", "sohei", "miko", "onmyoji", "yamabushi", "horsesamurai", "onnabugeisha", "kensei", "komuso", "ikkoikki", "jitte", "akuso", "owlysamurai", "henshin", "henshinpink", "nunchaku", "ronin", "delinquent"],
	"CHINESE": ["wuxia", "nuxia", "hookswords", "xiaolin", "monkeyking", "fangtian", "tiefutu", "meteorhammer", "jiangshi", "chukonu", "wyrm", "kungfu", "drunkenfist", "jeetkunedo", "strategist", "terracotta"],
	"KOREAN": ["hwarang", "tigerrider"],
	"INDIAN": ["rajput", "urumi", "nihang", "katar", "garuda", "asura", "enlightened"],
	"PERSIAN": ["immortal", "persianrogue"],
	"ARABIAN": ["camel", "camelsword", "bellydancer", "genie", "ifrit", "hashashin", "mamluk", "dancer", "lamia"],
	"OTTOMAN": ["janissary"],
	"MONGOL": ["khan"],
	"THAI": ["muaythai"],
	"ASIA": ["kyoshi"],
	"EGYPTIAN": ["pharaoh", "mummy", "sphinx", "pharaonguard", "scribe", "kopesh"],
	"NUBIAN": ["taseti"],
	"ZULU": ["zulu"],
	"MAASAI": ["maasai"],
	"ETHIOPIAN": ["shotelai"],
	"WESTAFRICAN": ["agojie"],
	"AFRICA": ["zebrarider", "lionman"],
	"WILDWEST": ["cowboy", "sheriff", "outlaw", "gunslinger"],
	"NATIVEAMERICAN": ["plainsrider", "dogsoldier", "tlingit"],
	"ARCTIC": ["inuit", "sniper"],
	"AMERICAN": ["boxer", "detective", "hitman", "bodyguard"],
	"AZTEC": ["eaglewarrior", "jaguar"],
	"MEXICAN": ["luchador"],
	"INCA": ["chasqui"],
	"BRAZILIAN": ["capoeirista", "cangaceiro", "bandeirante", "blowdart", "saci"],
	"ARGENTINE": ["gaucho"],
	"MAORI": ["maori"],
	"POLYNESIAN": ["sharktooth"],
	"AUSTRALIAN": ["boomerang", "giantboomerang"],
	"PREHISTORIC": ["caveman", "mammoth"],
	"BRONZEAGE": ["footman", "chariot", "pharaoh", "pharaonguard", "kopesh", "scribe"],
	"IRONAGE": ["falxman", "immortal", "druid"],
	"CLASSICAL": ["hoplite", "gladiator", "secutor", "retiarius", "centurion", "praetorian", "slinger", "philosopher", "platokles", "terracotta", "strategist", "scissor"],
	"VIKINGAGE": ["viking", "varangian", "berserker", "skald"],
	"MEDIEVAL": ["templar", "paladin", "horse", "horsesword", "horseaxe", "armor", "armoraxe", "armorbow", "armorsword", "flail", "cataphract", "stratioti", "hussar", "hussite", "swissguard", "khan", "mamluk", "hashashin", "samurai", "horsesamurai", "sohei", "yamabushi", "onnabugeisha", "ikkoikki", "hwarang", "rajput", "knight", "squire", "flagbearer", "longbowman"],
	"RENAISSANCE": ["landsknecht", "halberdier", "fencer", "matador", "thespian"],
	"EARLYMODERN": ["musketeer", "cossack", "bandeirante", "pirate", "buccaneer", "corsair", "janissary", "highlander", "bayonet", "ronin", "pikeman"],
	"NINETEENTH": ["cowboy", "sheriff", "outlaw", "gunslinger", "gaucho", "zulu", "plainsrider", "dogsoldier", "lumberjack", "knuckleduster", "vamphunter", "gentleman", "seamstress"],
	"MODERN": ["boxer", "bodyguard", "hitman", "mafiadon", "detective", "luchador", "cangaceiro", "chef", "sniper", "delinquent"],
	"NORSEMYTH": ["valkyrie", "einherjar", "draugr"],
	"EGYPTIANMYTH": ["mummy", "sphinx"],
	"HINDUMYTH": ["garuda", "asura"],
	"CHINESEMYTH": ["monkeyking", "wyrm", "jiangshi"],
	"JAPANESEMYTH": ["oni", "tengu", "kitsune", "kyubi", "tanuki", "nekomata", "kasaobake", "yukionna", "shinigami"],
	"MYTHOLOGY": ["cupid", "pegasus", "unicorn"],
	"FOLKLORE": ["leprechaun", "banshee", "dullahan", "horseman", "werewolf", "vampire", "jiangshi", "saci", "yeti", "sasquatch", "mandrake", "scarecrow", "gnome", "troll", "ogre", "willowisp", "wraith", "wight", "livingmirror"],
	"POPCULTURE": ["hylian", "keyblader", "superhero", "henshin", "henshinpink", "standuser", "magigirl", "dmagigirl", "serialkiller", "kyoshi", "owly", "owlysamurai", "sidekick", "shinigami", "pureone"],
	"HOLIDAY": ["holidayelf"],
	"ARCHER": ["bow", "bowman", "horsebow", "armorbow", "crossbow", "birdarcher", "outlaw", "taseti", "khan", "orcarcher", "skelarcher", "woodelf", "harpy", "wolfrider", "cupid", "ranger", "hunter", "trapper", "longbowman"],
	"SLINGER": ["slinger", "vandal", "gobslinger", "slinghorse"],
	"CROSSBOW": ["crossbow", "witchhunter", "artificer", "chukonu"],
	"HUMAN": ["hero", "sword", "axe", "axeman", "spear", "footman", "bow", "bowman", "staff", "bostaff", "mage", "horse", "horsesword", "horseaxe", "horsebow", "horsestaff", "camel", "drake", "pegasus", "armor", "rogue", "fencer", "witch", "dancer", "priest", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "assassin", "gryphon", "phantom", "viking", "brigand", "corsair", "psychic", "gladiator", "reindeer", "flail", "fishrider", "ninja", "jester", "harlequin", "pirate", "horsemage", "dragoon", "einherjar", "camelsword", "janissary", "musketeer", "nightlady", "bearrider", "crossbow", "bayonet", "martial", "gunslinger", "birdrider", "magigirl", "dmagigirl", "wolfrider", "bard", "inquisitor", "artificer", "merchant", "miko", "elder", "birdarcher", "zulu", "mistress", "kunoichi", "sohei", "deepcaller", "plaguedoc", "witchhunter", "ringmaster", "occultist", "monk", "landsknecht", "cowboy", "adventurer", "lord", "pharaoh", "exorcist", "horsesamurai", "druid", "immortal", "blacksmith", "farmer", "judge", "acrobat", "clown", "necromancer", "samurai", "hussar", "hoplite", "executioner", "slinger", "caveman", "alchemist", "gravedigger", "miner", "eaglewarrior", "saboteur", "maori", "maid", "archmage", "buccaneer", "skald", "snailknight", "matador", "poledancer", "prisoner", "blowdart", "mamluk", "muaythai", "rajput", "hashashin", "vamphunter", "urumi", "onmyoji", "vandal", "telekinetic", "outlaw", "spy", "highlander", "berserker", "magitek", "khan", "centurion", "jitte", "yamabushi", "jaguar", "dogsoldier", "cossack", "xiaolin", "meteorhammer", "nun", "plainsrider", "chirurgion", "wuxia", "diver", "katar", "opera", "paladin", "trooper", "agojie", "shotelai", "chasqui", "maasai", "taseti", "luchador", "sharktooth", "falxman", "hwarang", "nihang", "capoeirista", "scribe", "varangian", "tlingit", "praetorian", "zebrarider", "sheriff", "lumberjack", "knuckleduster", "hussite", "cataphract", "inuit", "henshin", "henshinpink", "mime", "sumo", "platokles", "jeetkunedo", "drunkenfist", "kungfu", "nunchaku", "monkeyking", "boxer", "bodyguard", "superhero", "kensei", "hookswords", "nuxia", "persianrogue", "kopesh", "gentleman", "keyblader", "kyoshi", "akuso", "halberdier", "swissguard", "templar", "secutor", "retiarius", "pharaonguard", "amazonwarrior", "gambler", "fangtian", "tiefutu", "slinghorse", "flailhorse", "chariot", "pegasusmage", "harrier", "tigerrider", "elkrider", "sledrider", "chukonu", "cangaceiro", "bandeirante", "hitman", "mafiadon", "detective", "astronaut", "boomerang", "komuso", "maestro", "conch", "bellydancer", "illusionist", "dominatrix", "gaucho", "philosopher", "strategist", "enlightened", "shaman", "medium", "ikkoikki", "onnabugeisha", "princess", "stratioti", "prophet", "standuser", "fireworker", "magitekknight", "serialkiller", "giantboomerang", "hylian", "barbarian", "painter", "warden", "saint", "fisherman", "knight", "squire", "spellsword", "runeknight", "ranger", "hunter", "trapper", "thief", "scissor", "chef", "seamstress", "ronin", "pikeman", "flagbearer", "sniper", "sidekick", "longbowman", "delinquent", "darkmage", "warlock", "sorcerer", "wizard", "mathemagician", "thespian", "disguisemaster"],
	"WORLDWARRIOR": ["camel", "fencer", "dancer", "phantom", "viking", "gladiator", "ninja", "camelsword", "janissary", "musketeer", "gunslinger", "miko", "zulu", "kunoichi", "sohei", "landsknecht", "cowboy", "pharaoh", "horsesamurai", "druid", "immortal", "samurai", "hussar", "hoplite", "slinger", "eaglewarrior", "maori", "skald", "matador", "blowdart", "mamluk", "muaythai", "rajput", "hashashin", "vamphunter", "urumi", "onmyoji", "outlaw", "highlander", "berserker", "khan", "centurion", "jitte", "yamabushi", "jaguar", "dogsoldier", "cossack", "xiaolin", "meteorhammer", "plainsrider", "wuxia", "katar", "opera", "paladin", "agojie", "shotelai", "chasqui", "maasai", "taseti", "luchador", "sharktooth", "hwarang", "nihang", "capoeirista", "scribe", "varangian", "tlingit", "praetorian", "zebrarider", "sheriff", "knuckleduster", "hussite", "cataphract", "inuit", "mime", "platokles", "jeetkunedo", "drunkenfist", "kungfu", "nunchaku", "boxer", "bodyguard", "kensei", "hookswords", "nuxia", "persianrogue", "kopesh", "gentleman", "akuso", "halberdier", "swissguard", "templar", "secutor", "retiarius", "pharaonguard", "amazonwarrior", "fangtian", "tiefutu", "chariot", "tigerrider", "chukonu", "cangaceiro", "bandeirante", "hitman", "mafiadon", "detective", "boomerang", "komuso", "maestro", "bellydancer", "gaucho", "philosopher", "strategist", "enlightened", "ikkoikki", "onnabugeisha", "stratioti", "giantboomerang", "scissor", "chef", "seamstress", "ronin", "pikeman", "flagbearer", "sniper", "longbowman", "delinquent", "thespian"],
	"MALE": ["hero", "sword", "axe", "axeman", "spear", "footman", "bowman", "staff", "horse", "horsesword", "horseaxe", "drake", "armor", "rogue", "priest", "armoraxe", "armorsword", "armorstaff", "bear", "polarbear", "gryphon", "phantom", "elephant", "wolf", "direwolf", "brigand", "werewolf", "reaper", "gladiator", "flail", "ninja", "pirate", "dragoon", "camelsword", "janissary", "musketeer", "goblin", "bearrider", "crossbow", "bayonet", "inquisitor", "merchant", "elder", "gnome", "zulu", "sohei", "plaguedoc", "ringmaster", "yeti", "occultist", "monk", "landsknecht", "cowboy", "kobold", "lord", "pharaoh", "exorcist", "horsesamurai", "druid", "immortal", "deathknight", "blacksmith", "farmer", "wtiger", "judge", "demon", "imp", "clown", "necromancer", "merman", "samurai", "balrog", "centaur", "hussar", "hoplite", "executioner", "slinger", "caveman", "oni", "dullahan", "horseman", "basilisk", "cockatrice", "tengu", "alchemist", "gravedigger", "miner", "eaglewarrior", "vampire", "minoknight", "horseknight", "demonlord", "saboteur", "maori", "archmage", "buccaneer", "skald", "kraken", "snailknight", "lizbandit", "skeleton", "skelrider", "matador", "prisoner", "blowdart", "mamluk", "muaythai", "rajput", "hashashin", "vamphunter", "lionman", "hydra", "zombie", "gobtower", "mummy", "onmyoji", "koboldshaman", "vandal", "telekinetic", "outlaw", "spy", "gobslinger", "highlander", "berserker", "khan", "centurion", "jitte", "elfmage", "yamabushi", "jaguar", "dogsoldier", "cossack", "ox", "gnomeng", "sasquatch", "xiaolin", "plainsrider", "spiderrider", "skelpirate", "chirurgion", "wuxia", "trex", "diver", "draugr", "paladin", "trooper", "shotelai", "chasqui", "maasai", "luchador", "sharktooth", "falxman", "hwarang", "nihang", "varangian", "tlingit", "praetorian", "darkelf", "cyclops", "ogre", "hobgoblin", "orc", "jiangshi", "wyrm", "troll", "fairyknight", "sheriff", "lumberjack", "knuckleduster", "hussite", "cataphract", "henshin", "mime", "frankenstein", "crab", "triceratops", "cerberus", "frosttroll", "sumo", "platokles", "jeetkunedo", "drunkenfist", "nunchaku", "monkeyking", "boxer", "bodyguard", "superhero", "hookswords", "persianrogue", "kopesh", "gentleman", "keyblader", "goblinduelist", "akuso", "halberdier", "swissguard", "templar", "secutor", "retiarius", "pharaonguard", "demigod", "toysoldier", "goblinberserker", "gambler", "snowelfknight", "fangtian", "tiefutu", "slinghorse", "flailhorse", "chariot", "centaurknight", "lizdrake", "demonrider", "tritonrider", "triton", "cangaceiro", "bandeirante", "hitman", "mafiadon", "detective", "boomerang", "satyr", "komuso", "maestro", "conch", "demonguitar", "illusionist", "gaucho", "philosopher", "strategist", "enlightened", "saci", "orcshaman", "ifrit", "ghost", "genie", "lich", "scarecrow", "harpyknight", "owly", "owlysamurai", "giantrat", "shark", "mammoth", "giantscorpion", "lion", "rhino", "hippo", "boar", "kangaroo", "tanuki", "pigman", "moleman", "saurian", "reptilian", "leprechaun", "kaiju", "dracolich", "behemoth", "fiend", "hekatonkheir", "asura", "wargod", "boogieman", "ikkoikki", "terracotta", "stratioti", "ghostmage", "prophet", "standuser", "fireworker", "magitekknight", "lindworm", "hellbound", "serialkiller", "giantboomerang", "hylian", "barbarian", "warden", "fisherman", "gnoll", "stegosaur", "ankylosaur", "giantfrog", "bugbear", "knight", "squire", "runeknight", "ranger", "hunter", "trapper", "thief", "scissor", "chef", "ronin", "pikeman", "sniper", "sidekick", "longbowman", "delinquent", "revenant", "wight", "skelknight", "warlock", "sorcerer", "wizard", "snowman", "mirrorknight", "thespian", "disguisemaster"],
	"FEMALE": ["bow", "bostaff", "mage", "horsebow", "horsestaff", "camel", "pegasus", "fencer", "witch", "dancer", "armorbow", "armormage", "assassin", "viking", "corsair", "dragon", "psychic", "reindeer", "fishrider", "minotaur", "jester", "harlequin", "horsemage", "einherjar", "nightlady", "lizard", "martial", "gunslinger", "birdrider", "magigirl", "dmagigirl", "wolfrider", "bard", "artificer", "miko", "birdarcher", "mistress", "kunoichi", "deepcaller", "witchhunter", "adventurer", "tiger", "succubus", "banshee", "acrobat", "slimegirl", "harpy", "angel", "fury", "valkyrie", "lamia", "amazon", "centauress", "kitsune", "gorgon", "siren", "mermaid", "fallen", "maid", "abyssal", "lizwitch", "skelarcher", "poledancer", "wyvern", "urumi", "magitek", "dryad", "magister", "spider", "drider", "meteorhammer", "nun", "sphinx", "katar", "opera", "agojie", "taseti", "capoeirista", "scribe", "woodelf", "seaelf", "lowelf", "fairy", "fairylady", "gnomemech", "caveelf", "holidayelf", "zebrarider", "orcarcher", "inuit", "henshinpink", "kungfu", "kensei", "nuxia", "kyoshi", "goblinrogue", "amazonwarrior", "caveelfsentinel", "lowelfthief", "darkelfrogue", "seaelfwitch", "snowelf", "fireelf", "starelf", "greenelf", "yukionna", "unicorn", "pegasusmage", "harrier", "tigerrider", "elkrider", "sledrider", "chukonu", "astronaut", "harpyharpist", "bellydancer", "dominatrix", "shaman", "medium", "nereid", "pyriad", "nymph", "cupid", "garuda", "apis", "giantbat", "eagle", "killerrabbit", "manticore", "kyubi", "nekomata", "wildborn", "saurianf", "gnomewitch", "tarrasque", "onnabugeisha", "princess", "chainsawelf", "apparition", "painter", "saint", "seaserpent", "chimera", "spellsword", "seamstress", "flagbearer", "shinigami", "darkmage", "mathemagician", "sylph", "sprite", "icelady"],
	"NOGENDER": ["gazer", "slime", "golem", "treant", "faceless", "mimic", "slimey", "mgolem", "flower", "abomination", "alien", "magidrone", "poltergeist", "ghoul", "giantghoul", "ghoulpoderio", "ghoullorde", "gargoyle", "phoenix", "jellyfish", "sandworm", "doppelganger", "slimeshifter", "mushroom", "kasaobake", "eldritch", "enigma", "sludge", "imposter", "cactus", "mandrake", "willowisp", "wraith", "specter", "pureone", "livingmirror", "mirrorslime"],
}

const TAG_PARENTS := {
	"GHOUL": ["UNDEAD", "GHOST", "UNDERWORLD"],
	"GHOST": ["UNDEAD", "SPIRIT"],
	"POLTERGEIST": ["GHOST"],
	"SKELETON": ["UNDEAD"],
	"ZOMBIE": ["UNDEAD"],
	"MUMMY": ["ZOMBIE"],
	"DRAUGR": ["ZOMBIE", "NORSE"],
	"JIANGSHI": ["ZOMBIE", "CHINESE"],
	"FRANKENSTEIN": ["ZOMBIE"],
	"VAMPIRE": ["UNDEAD"],
	"LICH": ["UNDEAD"],
	"DULLAHAN": ["UNDEAD", "OTHERWORLD"],
	"DEATHKNIGHT": ["UNDEAD", "UNDERWORLD", "KNIGHT"],
	"REAPER": ["UNDEAD", "UNDERWORLD"],
	"UNDEAD": ["INHUMAN", "FANTASY"],
	"DEMON": ["UNDERWORLD", "INHUMAN", "FANTASY"],
	"IMP": ["DEMON"],
	"SUCCUBUS": ["DEMON"],
	"BALROG": ["DEMON", "FIRE"],
	"DEMONLORD": ["DEMON"],
	"FIEND": ["DEMON"],
	"UNDERWORLD": ["INHUMAN"],
	"SPIRIT": ["INHUMAN"],
	"ELEMENTAL": ["SPIRIT"],
	"OTHERWORLD": ["INHUMAN", "FANTASY"],
	"FAIRY": ["FANTASYRACE", "OTHERWORLD"],
	"LEPRECHAUN": ["FANTASYRACE", "OTHERWORLD", "CELTIC"],
	"SATYR": ["FANTASYRACE", "OTHERWORLD", "GREEKMYTH"],
	"NYMPH": ["SPIRIT", "OTHERWORLD"],
	"DRYAD": ["NYMPH", "PLANT"],
	"UNICORN": ["OTHERWORLD"],
	"HEAVENLY": ["INHUMAN", "FANTASY"],
	"VALKYRIE": ["HEAVENLY", "NORSEMYTH"],
	"ANGEL": ["HEAVENLY"],
	"FALLEN": ["ANGEL", "DEMON"],
	"DEITY": ["HEAVENLY"],
	"YOKAI": ["JAPANESE", "OTHERWORLD", "FOLKLORE"],
	"HIGHELF": ["ELF"],
	"LOWELF": ["ELF"],
	"WOODELF": ["ELF"],
	"DARKELF": ["ELF"],
	"CAVEELF": ["ELF"],
	"SEAELF": ["ELF", "SEA"],
	"SNOWELF": ["ELF"],
	"HOLIDAYELF": ["ELF", "HOLIDAY"],
	"FIREELF": ["ELF"],
	"STARELF": ["ELF"],
	"GREENELF": ["ELF", "NATURE"],
	"ELF": ["FANTASYRACE"],
	"GOBLIN": ["GOBLINOID"],
	"HOBGOBLIN": ["GOBLINOID"],
	"BUGBEAR": ["GOBLINOID"],
	"GOBLINOID": ["FANTASYRACE"],
	"KOBOLD": ["FANTASYRACE"],
	"ORC": ["FANTASYRACE"],
	"OGRE": ["GIANT"],
	"TROLL": ["GIANT"],
	"CYCLOPS": ["GIANT", "GREEKMYTH"],
	"GIANT": ["FANTASYRACE"],
	"GNOME": ["FANTASYRACE"],
	"GNOLL": ["FANTASYRACE", "BEASTFOLK"],
	"FANTASYRACE": ["FANTASY"],
	"MERMAN": ["MERFOLK"],
	"MERMAID": ["MERFOLK"],
	"TRITON": ["MERFOLK"],
	"MERFOLK": ["FANTASYRACE", "AQUATIC"],
	"LIZARDFOLK": ["FANTASYRACE", "REPTILE"],
	"REPTILIAN": ["REPTILE", "ALIEN", "PSIONIC"],
	"SAURIAN": ["FANTASYRACE", "REPTILE", "DINOSAUR"],
	"LAMIA": ["SERPENT", "HYBRID", "GREEKMYTH"],
	"SERPENT": ["REPTILE", "MONSTER"],
	"CENTAUR": ["HYBRID", "GREEKMYTH", "FANTASYRACE"],
	"HARPY": ["BIRDFOLK", "HYBRID", "GREEKMYTH"],
	"BIRDFOLK": ["FANTASYRACE"],
	"SIREN": ["HYBRID", "OTHERWORLD", "GREEKMYTH", "AQUATIC"],
	"MINOTAUR": ["BEASTFOLK", "GREEKMYTH"],
	"WEREWOLF": ["BEASTFOLK", "CANINE"],
	"LIONMAN": ["BEASTFOLK", "CAT"],
	"WILDBORN": ["BEASTFOLK"],
	"PIGMAN": ["BEASTFOLK"],
	"MOLEMAN": ["BEASTFOLK"],
	"HORSEHEAD": ["BEASTFOLK", "KNIGHT"],
	"BEASTFOLK": ["INHUMAN", "FANTASY"],
	"HYBRID": ["MONSTER"],
	"GORGON": ["MONSTER", "GREEKMYTH", "SERPENT"],
	"SPHINX": ["HYBRID", "EGYPTIAN"],
	"DRAGON": ["MONSTER"],
	"ABERRATION": ["MONSTER"],
	"SLIME": ["INHUMAN", "FANTASY"],
	"PLANT": ["INHUMAN", "FANTASY"],
	"TREANT": ["PLANT"],
	"FUNGUS": ["PLANT"],
	"CONSTRUCT": ["INHUMAN"],
	"GOLEM": ["CONSTRUCT"],
	"ALIEN": ["SCIFI", "INHUMAN"],
	"MONSTER": ["INHUMAN", "FANTASY"],
	"KAIJU": ["MONSTER"],
	"DINOSAUR": ["BEAST", "PREHISTORIC", "REPTILE"],
	"BEAR": ["ANIMAL"],
	"BIRD": ["ANIMAL"],
	"INSECT": ["ANIMAL"],
	"AMPHIBIAN": ["ANIMAL"],
	"ELEPHANT": ["ANIMAL"],
	"UNGULATE": ["ANIMAL"],
	"RODENT": ["ANIMAL"],
	"MARSUPIAL": ["ANIMAL", "AUSTRALIAN"],
	"AQUATIC": ["SEA", "INHUMAN"],
	"CEPHALOPOD": ["AQUATIC"],
	"ANIMAL": ["BEAST"],
	"BEAST": ["INHUMAN"],
	"SEAFARING": ["SEA"],
	"PIRATE": ["SEAFARING", "CRIMINAL"],
	"HORSERIDER": ["RIDER"],
	"CAMELRIDER": ["RIDER"],
	"BIRDRIDER": ["RIDER"],
	"WOLFRIDER": ["RIDER"],
	"BEARRIDER": ["RIDER"],
	"TIGERRIDER": ["RIDER"],
	"DRAGONRIDER": ["RIDER"],
	"FISHRIDER": ["RIDER"],
	"ELEPHANTRIDER": ["RIDER"],
	"DEERRIDER": ["RIDER"],
	"SNAILRIDER": ["RIDER"],
	"SPIDERRIDER": ["RIDER"],
	"GRYPHONRIDER": ["RIDER"],
	"PEGASUSRIDER": ["RIDER"],
	"UNICORNRIDER": ["RIDER"],
	"ZEBRARIDER": ["RIDER"],
	"CHARIOT": ["RIDER"],
	"DEMONRIDER": ["RIDER"],
	"GLADIATOR": ["ROMAN"],
	"THIEF": ["ROGUE"],
	"ASSASSIN": ["ROGUE"],
	"SPY": ["ROGUE"],
	"OUTLAW": ["CRIMINAL"],
	"GANGSTER": ["CRIMINAL"],
	"LAWMAN": ["LAW"],
	"JUSTICE": ["LAW"],
	"CLERGY": ["RELIGIOUS"],
	"HOLYWARRIOR": ["RELIGIOUS"],
	"MONASTIC": ["RELIGIOUS"],
	"SHRINE": ["RELIGIOUS"],
	"WITCH": ["SPELLCASTER"],
	"WIZARD": ["SPELLCASTER"],
	"SHAMAN": ["SPELLCASTER"],
	"NECROMANCER": ["SPELLCASTER"],
	"DRUID": ["NATURE"],
	"ALCHEMY": ["SCHOLAR"],
	"CIRCUS": ["PERFORMER"],
	"DANCER": ["PERFORMER"],
	"MUSICIAN": ["PERFORMER"],
	"BOXING": ["MARTIALARTIST"],
	"WRESTLING": ["MARTIALARTIST"],
	"KUNGFU": ["MARTIALARTIST", "CHINESE"],
	"MAGITEK": ["FANTASY"],
	"STEAMPUNK": ["FANTASY"],
	"SCIFI": ["FICTIONAL"],
	"NORSE": ["EUROPE"],
	"GREEK": ["EUROPE"],
	"ROMAN": ["EUROPE"],
	"BYZANTINE": ["EUROPE"],
	"CELTIC": ["EUROPE"],
	"SCOTTISH": ["CELTIC"],
	"IRISH": ["CELTIC"],
	"ENGLISH": ["EUROPE"],
	"FRENCH": ["EUROPE"],
	"IBERIAN": ["EUROPE"],
	"GERMANIC": ["EUROPE"],
	"SWISS": ["EUROPE"],
	"ITALIAN": ["EUROPE"],
	"SLAVIC": ["EUROPE"],
	"CRUSADER": ["EUROPE"],
	"JAPANESE": ["ASIA"],
	"CHINESE": ["ASIA"],
	"KOREAN": ["ASIA"],
	"INDIAN": ["ASIA"],
	"PERSIAN": ["MIDDLEEAST"],
	"ARABIAN": ["MIDDLEEAST"],
	"OTTOMAN": ["MIDDLEEAST"],
	"MIDDLEEAST": ["ASIA"],
	"MONGOL": ["ASIA"],
	"THAI": ["ASIA"],
	"EGYPTIAN": ["AFRICA"],
	"NUBIAN": ["AFRICA"],
	"ZULU": ["AFRICA"],
	"MAASAI": ["AFRICA"],
	"ETHIOPIAN": ["AFRICA"],
	"WESTAFRICAN": ["AFRICA"],
	"WILDWEST": ["NORTHAMERICA"],
	"NATIVEAMERICAN": ["NORTHAMERICA"],
	"ARCTIC": ["NORTHAMERICA"],
	"AMERICAN": ["NORTHAMERICA"],
	"AZTEC": ["MESOAMERICA"],
	"MEXICAN": ["MESOAMERICA"],
	"MESOAMERICA": ["NORTHAMERICA"],
	"NORTHAMERICA": ["AMERICA"],
	"INCA": ["SOUTHAMERICA"],
	"BRAZILIAN": ["SOUTHAMERICA"],
	"ARGENTINE": ["SOUTHAMERICA"],
	"SOUTHAMERICA": ["AMERICA"],
	"MAORI": ["POLYNESIAN"],
	"POLYNESIAN": ["OCEANIA"],
	"AUSTRALIAN": ["OCEANIA"],
	"PREHISTORIC": ["HISTORICAL"],
	"BRONZEAGE": ["ANCIENT"],
	"IRONAGE": ["ANCIENT"],
	"CLASSICAL": ["ANCIENT"],
	"ANCIENT": ["HISTORICAL"],
	"VIKINGAGE": ["MEDIEVAL"],
	"MEDIEVAL": ["HISTORICAL"],
	"RENAISSANCE": ["HISTORICAL"],
	"EARLYMODERN": ["HISTORICAL"],
	"NINETEENTH": ["HISTORICAL"],
	"MODERN": ["HISTORICAL"],
	"GREEKMYTH": ["MYTHOLOGY"],
	"NORSEMYTH": ["MYTHOLOGY"],
	"EGYPTIANMYTH": ["MYTHOLOGY"],
	"HINDUMYTH": ["MYTHOLOGY"],
	"CHINESEMYTH": ["MYTHOLOGY"],
	"JAPANESEMYTH": ["MYTHOLOGY"],
	"MYTHOLOGY": ["FICTIONAL"],
	"FOLKLORE": ["FICTIONAL"],
	"POPCULTURE": ["FICTIONAL"],
	"FANTASY": ["FICTIONAL"],
}

## Tags for the stages, built like TAGS: each lists the stages it names directly, and
## STAGE_TAG_PARENTS says what a tag implies (HAUNTED implies SPOOKY, ICE implies COLD...), so
## search finds a stage by any of them. OUTDOOR is added to any stage that is not INDOOR,
## UNDERGROUND or SPACE. Search also looks at the stage's name, id and looks. A new stage goes
## in every group that fits it.
const STAGE_TAGS := {
	"INDOOR": ["castle", "throne", "foyer", "library", "tavern", "dungeon", "cathedral", "clocktower", "dojo", "haunted", "ballroom", "courthouse", "warroom", "treasurevault", "classroom", "magicschool", "gallery", "museum", "manorkitchen", "mirrorhall", "duelinghall", "ritualchamber", "nightclub", "theater", "flyloft", "aquarium", "planetarium", "logcabin", "attic", "winecellar", "prisoncell", "diner", "arcade", "hospital", "greenhouse", "sanctum", "forge", "magitekfoundry", "steamfactory", "alchemylab", "spiderparlor", "wizardtower", "toybox", "funhouse", "escher", "hideout", "banquet", "musicbox", "submarine", "backrooms", "ancientlibrary", "demoncastle", "hauntedcastle", "icepalace", "coralpalace", "lakepalace", "trainstation", "catwalk", "psychiclab", "parlorcar", "supermarket", "igloo"],
	"UNDERGROUND": ["cave", "crystal", "mine", "catacombs", "dungeon", "icecave", "sandpit", "tentaclepit", "fleshcave", "slimebirth", "labyrinth", "crystalcity", "magitekundercity", "shadyundercity", "leviathan", "tomb", "demonsubway", "hive", "guerrillatunnel"],
	"SPACE": ["spacestation", "moon", "asteroids", "eventhorizon", "planetarium"],
	"FOREST": ["forest", "pineforest", "jungle", "autumn", "hauntedforest", "mushroomforest", "taiga", "bamboo", "sakura", "treehouse", "faerie", "eldertree", "worldtree"],
	"PINEWOODS": ["pineforest", "taiga"],
	"JUNGLE": ["jungle"],
	"BLOSSOMS": ["sakura", "autumn", "tulipfields", "lavender"],
	"GRASSLAND": ["plains", "wheat", "farmtown", "pampas", "steppe", "highlands", "savannah", "caatinga", "tulipfields", "lavender", "riceterraces", "fireflymeadow"],
	"FIELD": ["wheat", "tulipfields", "lavender", "riceterraces", "ufocornfield"],
	"FARMLAND": ["farmtown", "wheat", "riceterraces", "pampas", "ufocornfield", "windmill", "rookery"],
	"DESERT": ["desert", "pyramid", "oasis", "canyon", "sandpit", "nightbazaar", "saltflats", "mamlukcitadel", "caatinga", "kraal", "caravan"],
	"CANYON": ["canyon", "hornocal", "karstriver", "dam"],
	"MOUNTAIN": ["snow", "mountainpass", "tengupeak", "highlands", "clifftop", "glacier", "alamut", "skyisle", "hornocal"],
	"CLIFF": ["clifftop", "searock", "tengupeak", "worldsend", "waterfall"],
	"SWAMP": ["swamp", "swamptemple", "swamptown", "bloodswamp"],
	"WETLAND": ["foggylake", "lilypond", "stream"],
	"VOLCANIC": ["volcano", "volcanofort", "volcanoisland", "caldera", "marae", "wildfire"],
	"CAVE": ["cave", "crystal", "icecave", "sandpit", "dripstone"],
	"ORGANIC": ["fleshcave", "tentaclepit", "slimebirth", "leviathan", "hive", "islandturtle"],
	"NATURAL": ["hornocal", "socotra", "karstriver", "saltflats", "fairychimneys", "glowshore", "meteorcrater", "caldera"],
	"WONDER": ["hornocal", "socotra", "karstriver", "saltflats", "fairychimneys", "glowshore", "meteorcrater", "caldera", "icewall", "dripstone", "geysers", "waterfall"],
	"LAKE": ["foggylake", "frozenlake", "lakepalace", "watermirror", "lilypond", "avalon"],
	"RIVER": ["stream", "karstriver", "styx", "stonebridge", "ropebridge", "waterfall", "dam"],
	"COAST": ["beach", "beachresort", "piratecove", "lighthouse", "searock", "fishingdocks", "glowshore", "easterisland", "volcanoisland", "marae", "hauntedlighthouse"],
	"OCEAN": ["ship", "ghostship", "sunkenship", "underworldocean", "maelstrom", "iceberg", "oilrig", "islandturtle", "submarine", "searock", "skyport"],
	"UNDERSEA": ["underwater", "coralreef", "coralpalace", "sunkenship", "sunkentemple", "leviathan", "diveheart", "aquarium", "submarine", "abyss", "underworldocean"],
	"WATER": ["canalcity"],
	"HOTSPRING": ["onsen", "geysers"],
	"ROAD": ["bridge", "crossroads", "mountainpass", "stonebridge", "ropebridge", "westtracks", "caravan"],
	"SNOW": ["snow", "snowvillage", "tundra", "northpole", "christmasplaza", "taiga", "snowglobe", "igloo"],
	"ICE": ["icepalace", "glacier", "icecave", "icewall", "frozenkingdom", "iceberg", "frozenlake", "underworldfreeze", "igloo"],
	"FIRE": ["volcano", "volcanofort", "volcanoisland", "burningtown", "caldera", "wildfire", "bonfire", "firearena", "demoncastle", "underworldwastes", "punishment", "marae", "dragonlair", "underworldabyss"],
	"CLOUDS": ["cloudsea", "cloudterraces", "heavensgate", "skyisle", "skycastle", "skytemple", "dreamscape", "tornadoeye"],
	"SKY": ["airship", "skyport", "underisle", "babel", "olympus", "bifrost", "valhalla", "skyscraper", "skyline", "rooftops"],
	"STORM": ["tornadoeye", "maelstrom"],
	"DISASTER": ["wildfire", "burningtown", "castlesiege", "meteorcrater"],
	"CASTLE": ["castle", "throne", "demoncastle", "hauntedcastle", "skycastle", "castlesiege", "ramparts"],
	"FORTRESS": ["volcanofort", "alamut", "mamlukcitadel", "ramparts", "castlesiege", "greatwall", "legioncamp"],
	"PALACE": ["icepalace", "coralpalace", "lakepalace", "throne", "ballroom", "menagerie"],
	"TOWER": ["clocktower", "wizardtower", "babel", "lighthouse", "hauntedlighthouse", "skyscraper", "tengupeak", "windmill"],
	"TEMPLE": ["shaolin", "skytemple", "sunkentemple", "swamptemple", "aztectemple", "angkor", "foxshrine"],
	"CHURCH": ["cathedral", "cathedralsquare", "chapelyard", "saltcathedral", "cloister", "sanctum"],
	"RITUAL": ["ritualchamber", "sanctum"],
	"HOME": ["foyer", "haunted", "hauntedhouse", "manorkitchen", "manorgarden", "attic", "winecellar", "logcabin", "treehouse", "ballroom", "witchhut", "banquet", "burrows", "igloo"],
	"MANSION": ["foyer", "haunted", "hauntedhouse", "ballroom", "manorkitchen", "manorgarden", "attic", "winecellar"],
	"LIBRARY": ["library", "ancientlibrary"],
	"SCHOOL": ["classroom", "magicschool"],
	"LEARNING": ["museum", "gallery"],
	"PRISON": ["prisoncell", "prisonyard", "dungeon"],
	"INDUSTRIAL": ["forge", "steamfactory", "magitekfoundry", "alchemylab", "oilrig", "junkyard", "mine", "fishingdocks", "dam"],
	"ENTERTAINMENT": ["theater", "flyloft", "circus", "arcade", "nightclub", "catwalk", "carnaval", "festival", "funhouse", "musicbox", "toybox", "tavern", "diner"],
	"ARENA": ["arena", "colosseum", "bullring", "dohyo", "stands", "cagematch", "deathcage", "firearena", "duelinghall", "bladefield"],
	"MILITARY": ["warzone", "castlesiege", "battlefield", "legioncamp", "warroom", "ramparts", "greatwall", "bladefield", "guerrillatunnel"],
	"COMBAT": ["dojo", "shaolin"],
	"PUBLIC": ["courthouse", "hospital", "trainstation", "museum", "gallery", "aquarium", "planetarium", "supermarket", "gallows"],
	"TRANSPORT": ["traintop", "trainstation", "westtracks", "airship", "ship", "ghostship", "submarine", "skyport"],
	"TRAIN": ["traintop", "trainstation", "westtracks", "demonsubway", "parlorcar"],
	"GARDEN": ["garden", "courtgarden", "manorgarden", "hanggardens", "gorgongarden", "greenhouse", "tulipfields", "lavender", "lilypond", "menagerie"],
	"RUINS": ["ruins", "angkor", "sunkentemple", "stonehenge", "easterisland", "necropolis", "burningtown", "punishment"],
	"VILLAGE": ["town", "farmtown", "snowvillage", "gnometown", "swamptown", "ninjavillage", "kraal", "burrows", "gallows"],
	"CITY": ["western", "alley", "bazaar", "nightbazaar", "canalcity", "favela", "elvencity", "crystalcity", "succubuscity", "magitekcity", "burningtown", "dungeonpunk", "demonsubway", "novisvania", "shadyundercity", "cathedralsquare", "christmasplaza", "skyline", "rooftops", "skyscraper", "underisle", "rosefacade", "kowloon"],
	"MARKET": ["bazaar", "nightbazaar", "supermarket"],
	"UNDERCITY": ["crystalcity", "magitekundercity", "shadyundercity", "demonsubway"],
	"METROPOLIS": ["magitekcity", "succubuscity", "novisvania", "skyline", "dungeonpunk", "skyscraper"],
	"HAUNTED": ["haunted", "hauntedforest", "hauntedcastle", "hauntedlighthouse", "hauntedhouse", "ghostship", "hospital", "backrooms", "psychiclab"],
	"DEADLANDS": ["graveyard", "necropolis", "ghoulwastes", "catacombs", "tomb", "bloodswamp", "punishment", "giantskeleton", "whitevoid", "chapelyard", "yomi"],
	"UNDERWORLD": ["succubuscity", "underworldwastes", "underworldfreeze", "bloodswamp", "underworldocean", "styx", "punishment", "demonsubway", "ritualchamber", "ghoulwastes", "yomi", "underworldabyss"],
	"FANTASY": ["wizardtower", "dragonlair", "dragonvalley", "giantchess", "candymountain", "witchhut", "wonderland", "worldsend", "burrows"],
	"FAERIE": ["faerie", "fairykingdom", "fairychimneys", "mushroomforest", "eldertree", "lilypond", "avalon"],
	"ELVEN": ["elvencity", "eldertree", "worldtree"],
	"MAGIC": ["wizardtower", "magicschool", "witchhut", "alchemylab", "ritualchamber", "sanctum", "voidbetween"],
	"DRAGONS": ["dragonlair", "dragonvalley", "volcanofort"],
	"LAIR": ["dragonlair", "spiderparlor", "tentaclepit", "slimebirth", "hive", "fleshcave", "labyrinth", "sandpit", "gorgongarden", "witchhut"],
	"SURREAL": ["whitevoid", "dreamscape", "escher", "wonderland", "canvas", "backrooms", "cyberspace", "giantchess", "musicbox", "toybox", "funhouse", "snowglobe", "worldsend", "voidbetween"],
	"GIANTSCALE": ["giantskeleton", "giantstatue", "giantchess", "banquet", "leviathan", "islandturtle", "playground"],
	"MAGITEK": ["magitekfoundry", "magitekcity", "magitekundercity"],
	"SCIFI": ["spacestation", "cyberspace", "ufocornfield", "asteroids", "eventhorizon", "moon", "psychiclab"],
	"STEAMPUNK": ["steamfactory", "skyport", "airship", "dungeonpunk", "clocktower"],
	"HOLIDAY": ["northpole", "christmasplaza", "candymountain", "festival", "carnaval", "snowglobe"],
	"PIRATE": ["piratecove", "ghostship", "sunkenship", "skyport"],
	"NIGHT": ["starfountain", "nightbazaar", "museum", "skyline", "diner", "nightclub", "carnaval", "ghoulwastes", "planetarium", "moon", "fireflymeadow"],
	"JAPANESE": ["sakura", "onsen", "dohyo", "foxshrine", "ninjavillage", "tengupeak", "oniisland", "bamboo", "yomi"],
	"CHINESE": ["shaolin", "greatwall", "terracotta", "riceterraces", "karstriver", "kowloon"],
	"SOUTHEASTASIAN": ["angkor", "guerrillatunnel"],
	"MIDDLEEAST": ["bazaar", "nightbazaar", "alamut", "mamlukcitadel", "oasis", "socotra", "caravan"],
	"EGYPTIAN": ["pyramid", "tomb", "sandpit"],
	"SAVANNA": ["savannah", "kraal"],
	"NORSE": ["bifrost", "valhalla"],
	"GREEK": ["olympus", "labyrinth", "giantstatue", "gorgongarden"],
	"ROMAN": ["legioncamp", "colosseum"],
	"CELTIC": ["highlands", "stonehenge", "avalon"],
	"IBERIAN": ["bullring"],
	"ITALIAN": ["canalcity"],
	"MEDIEVALEUROPE": ["castle", "ramparts", "cathedral", "cloister", "chapelyard", "cathedralsquare", "tavern", "avalon", "gallows", "rookery"],
	"WILDWEST": ["western", "westtracks"],
	"AZTEC": ["aztectemple"],
	"INCA": ["hornocal"],
	"LATIN": ["caatinga", "pampas", "favela", "carnaval"],
	"POLYNESIAN": ["marae", "easterisland"],
	"PREHISTORIC": ["prehistoric", "dinolands"],
	"ANCIENT": ["pyramid", "tomb", "angkor", "stonehenge", "easterisland", "aztectemple", "olympus", "colosseum", "terracotta", "greatwall", "ancientlibrary"],
	"MEDIEVAL": ["tavern", "catacombs", "gallows"],
	"NINETEENTH": ["western", "westtracks", "parlorcar", "menagerie"],
	"MODERN": ["skyscraper", "rooftops", "skyline", "diner", "arcade", "nightclub", "hospital", "museum", "aquarium", "planetarium", "trainstation", "junkyard", "oilrig", "classroom", "ufocornfield", "submarine", "courthouse", "psychiclab", "dam", "kowloon", "supermarket", "guerrillatunnel"],
}

const STAGE_TAG_PARENTS := {
	"FOREST": ["NATURAL"],
	"PINEWOODS": ["FOREST"],
	"JUNGLE": ["FOREST"],
	"BLOSSOMS": ["NATURAL"],
	"GRASSLAND": ["NATURAL"],
	"FIELD": ["GRASSLAND", "FARMLAND"],
	"DESERT": ["NATURAL"],
	"CANYON": ["MOUNTAIN"],
	"MOUNTAIN": ["NATURAL"],
	"CLIFF": ["MOUNTAIN"],
	"SWAMP": ["WETLAND"],
	"WETLAND": ["NATURAL", "WATER"],
	"VOLCANIC": ["NATURAL", "FIRE"],
	"CAVE": ["UNDERGROUND", "NATURAL"],
	"ORGANIC": ["LAIR"],
	"WONDER": ["NATURAL"],
	"LAKE": ["WATER"],
	"RIVER": ["WATER"],
	"COAST": ["WATER"],
	"OCEAN": ["WATER"],
	"UNDERSEA": ["WATER"],
	"HOTSPRING": ["WATER", "MOUNTAIN"],
	"SNOW": ["COLD"],
	"ICE": ["COLD"],
	"CLOUDS": ["SKY"],
	"STORM": ["DISASTER"],
	"CASTLE": ["BUILT", "MEDIEVAL"],
	"FORTRESS": ["BUILT", "MILITARY"],
	"PALACE": ["BUILT"],
	"TOWER": ["BUILT"],
	"TEMPLE": ["SACRED"],
	"CHURCH": ["SACRED"],
	"RITUAL": ["SACRED"],
	"SACRED": ["BUILT"],
	"HOME": ["BUILT"],
	"MANSION": ["HOME"],
	"LIBRARY": ["LEARNING"],
	"SCHOOL": ["LEARNING"],
	"LEARNING": ["BUILT"],
	"PRISON": ["BUILT"],
	"INDUSTRIAL": ["BUILT"],
	"ENTERTAINMENT": ["BUILT"],
	"ARENA": ["COMBAT"],
	"MILITARY": ["COMBAT"],
	"PUBLIC": ["BUILT"],
	"TRAIN": ["TRANSPORT"],
	"RUINS": ["ANCIENT"],
	"VILLAGE": ["SETTLEMENT"],
	"CITY": ["SETTLEMENT"],
	"SETTLEMENT": ["BUILT"],
	"MARKET": ["CITY"],
	"UNDERCITY": ["CITY", "UNDERGROUND"],
	"METROPOLIS": ["CITY"],
	"HAUNTED": ["SPOOKY"],
	"DEADLANDS": ["SPOOKY"],
	"FAERIE": ["FANTASY"],
	"ELVEN": ["FANTASY"],
	"MAGIC": ["FANTASY"],
	"DRAGONS": ["FANTASY"],
	"MAGITEK": ["FANTASY"],
	"PIRATE": ["OCEAN"],
	"JAPANESE": ["ASIA"],
	"CHINESE": ["ASIA"],
	"SOUTHEASTASIAN": ["ASIA"],
	"MIDDLEEAST": ["ASIA"],
	"EGYPTIAN": ["AFRICA"],
	"SAVANNA": ["AFRICA"],
	"NORSE": ["EUROPE"],
	"GREEK": ["EUROPE"],
	"ROMAN": ["EUROPE"],
	"CELTIC": ["EUROPE"],
	"IBERIAN": ["EUROPE"],
	"ITALIAN": ["EUROPE"],
	"MEDIEVALEUROPE": ["EUROPE", "MEDIEVAL"],
	"WILDWEST": ["NORTHAMERICA"],
	"AZTEC": ["MESOAMERICA"],
	"MESOAMERICA": ["NORTHAMERICA"],
	"INCA": ["SOUTHAMERICA"],
	"LATIN": ["SOUTHAMERICA"],
	"POLYNESIAN": ["OCEANIA"],
	"NORTHAMERICA": ["AMERICA"],
	"SOUTHAMERICA": ["AMERICA"],
	"PREHISTORIC": ["HISTORICAL"],
	"ANCIENT": ["HISTORICAL"],
	"MEDIEVAL": ["HISTORICAL"],
	"NINETEENTH": ["HISTORICAL"],
	"MODERN": ["HISTORICAL"],
}

## Fighter flags that say what the body is: the search words each one adds.
const SEL_FLAG_WORDS := {
	"mounted": "MOUNTED", "camel": "MOUNTED", "drake": "MOUNTED", "elephant": "MOUNTED", "reindeer": "MOUNTED",
	"fish": "MOUNTED FLYING", "gryphon": "MOUNTED WINGED FLYING", "winged": "MOUNTED WINGED FLYING", "thestral": "MOUNTED WINGED FLYING",
	"harpy": "WINGED FLYING", "dragon": "WINGED FLYING BEAST", "demon": "WINGED", "imp": "WINGED FLYING", "succubus": "WINGED",
	"balrog": "WINGED", "armored": "ARMORED", "bear": "BEAST", "wolf": "BEAST", "werewolf": "BEAST", "lizard": "BEAST",
}
## Words a weapon type adds (every type also searches as itself).
const SEL_WEAPON_WORDS := {
	"bow": "RANGED ARCHER", "magitek": "RANGED GUN MAGITEK", "tome": "MAGIC CASTER",
	"fang": "BEAST", "claw": "BEAST", "horn": "BEAST", "tail": "BEAST", "fist": "UNARMED BRAWLER",
}

var _sel_list: Array = []  # class ids shown, "mix" (random) first
var _sel_i := 0  # the cursor, an index into _sel_list
var _sel_scroll := 0  # the first visible grid row
var _sel_cells: Array = []  # the 32 grid cells (Node2D), each with one child: the fit node
var _sel_top: Node2D  # draws the cursor frame and scroll bar above the cells
var _sel_pv: Node2D  # the big preview box
var _sel_pv_fit: Node2D
var _sel_cur: Fighter  # the grid fighter under the cursor (the only animated one)
var _sel_pv_fighter: Fighter
var _sel_loading := false
var _sel_words := {}  # id -> the string that search looks through
var _sel_tags := {}  # id -> every tag search matches it by (shown tags and what they imply)
var _sel_direct := {}  # id -> the tags TAGS lists it under
var _sel_shown := {}  # id -> the tags the panel shows


## Open the screen: measure every fighter once (so each fits its cell), then build the grid.
func _select_open() -> void:
	Engine.time_scale = 1.0
	_sel_loading = true
	await _sel_measure()
	for f: Fighter in foes.values() + allies.values():
		f.process_mode = Node.PROCESS_MODE_DISABLED  # only the highlighted ones animate
	_sel_make_nodes()
	_sel_loading = false
	_sel_rebuild(select_id)


## Draw every fighter once, into one big transparent viewport, and keep each one's
## bounding box in select_fit. Giants then shrink to their cell and small fighters
## stay readable, with nothing to keep up to date by hand. A headless run draws
## nothing, so it skips this and the figures use a fixed scale.
func _sel_measure() -> void:
	if not select_fit.is_empty() or DisplayServer.get_name() == "headless":
		return
	var cell := 144
	var cols := 14
	var feet := 124.0
	var rows := ceili(CLASSES.size() / float(cols))
	var vp := SubViewport.new()
	vp.size = Vector2i(cols * cell, rows * cell)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	for n in CLASSES.size():
		var f: Fighter = foes[CLASSES[n]]
		f.get_parent().remove_child(f)
		vp.add_child(f)
		f.position = Vector2((n % cols) * cell + cell * 0.5, floorf(n / float(cols)) * cell + feet)
		f.ground_y = f.position.y
		f.visible = true
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	var fit := {}
	if img != null and not img.is_empty():
		for n in CLASSES.size():
			var r := Rect2i((n % cols) * cell, floori(n / float(cols)) * cell, cell, cell)
			var used := img.get_region(r).get_used_rect()
			if used.size.x > 0:
				fit[CLASSES[n]] = Rect2(Vector2(used.position) - Vector2(cell * 0.5, feet), Vector2(used.size))
	for id: String in CLASSES:
		var f: Fighter = foes[id]
		vp.remove_child(f)
		add_child(f)
		f.visible = false
	vp.queue_free()
	if fit.is_empty():
		fit[""] = Rect2()  # tried and failed: do not try again, use the fixed scale
	select_fit = fit


## Build the nodes once: 32 clipped grid cells (so a wing or tail cannot spill into the
## next cell), the preview box, and the top layer.
func _sel_make_nodes() -> void:
	for n in SEL_COLS * SEL_ROWS:
		var cell := Node2D.new()
		cell.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		cell.position = Vector2((n % SEL_COLS) * SEL_CELL.x, SEL_GRID_Y + floorf(n / float(SEL_COLS)) * SEL_CELL.y)
		cell.add_child(Node2D.new())
		cell.draw.connect(_sel_draw_cell.bind(cell))
		add_child(cell)
		_sel_cells.append(cell)
	_sel_pv = Node2D.new()
	_sel_pv.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_sel_pv.position = Vector2(4, 140)
	_sel_pv_fit = Node2D.new()
	_sel_pv.add_child(_sel_pv_fit)
	_sel_pv.draw.connect(_sel_draw_pv)
	add_child(_sel_pv)
	_sel_top = Node2D.new()
	_sel_top.draw.connect(_sel_draw_top)
	add_child(_sel_top)


## Does this class match every search term? Terms are separated by spaces and each must
## appear somewhere in the fighter's words (name, title, id, weapon, skills, tags).
func _sel_matches(id: String, terms: PackedStringArray) -> bool:
	if terms.is_empty():
		return true
	var words := _sel_words_of(id)
	for term in terms:
		if not words.contains(" MALE " if term == "MALE" else term):  # a whole word, or it would find FEMALE
			return false
	return true


## Everything search looks through for one class, in capitals.
func _sel_words_of(id: String) -> String:
	if not _sel_words.has(id):
		var f: Fighter = foes[id]
		var bag: Array = [f.display_name, f.class_title, id, f.weapon, f.weapon_type]
		bag.append_array(f.skills.keys())
		bag.append_array(_sel_tags_of(id))
		_sel_words[id] = " " + " ".join(bag).to_upper() + " "
	return _sel_words[id]


## The tags a class is listed under in TAGS, in TAGS order (the specific ones come first).
func _sel_direct_of(id: String) -> Array:
	if not _sel_direct.has(id):
		var out: Array = []
		for tag: String in TAGS:
			if id in TAGS[tag]:
				out.append(tag)
		_sel_direct[id] = out
	return _sel_direct[id]


## The words the panel shows: the direct tags, then what the body and weapon say
## (MOUNTED, WINGED, RANGED, MAGIC, MELEE, BEAST...).
func _sel_shown_tags(id: String) -> Array:
	if not _sel_shown.has(id):
		var f: Fighter = foes[id]
		var out: Array = _sel_direct_of(id).duplicate()
		for flag: String in SEL_FLAG_WORDS:
			if f.get(flag):
				_sel_add_words(out, SEL_FLAG_WORDS[flag])
		_sel_add_words(out, SEL_WEAPON_WORDS.get(f.weapon_type, ""))
		if CRITS.get(id, {}).has("ranged"):
			_sel_add_words(out, "RANGED")
		if not f.spells.is_empty():
			_sel_add_words(out, "MAGIC")
		if not ("RANGED" in out or "MAGIC" in out):
			_sel_add_words(out, "MELEE")
		_sel_add_words(out, _sel_system_words(id))
		_sel_add_words(out, _sel_batch_words(id))
		_sel_shown[id] = out
	return _sel_shown[id]


## The first class of each batch in next_character_batch.txt, in roster order. Everything before
## "sumo" is the original cast. A class belongs to the last batch that starts at or before it.
## Add a line here when a batch starts.
const BATCH_STARTS := {
	"sumo": 1, "kensei": 2, "akuso": 3, "caveelfsentinel": 4, "fangtian": 5, "tigerrider": 6,
	"chukonu": 7, "komuso": 8, "philosopher": 9, "ghost": 10, "cupid": 11, "giantrat": 12,
	"kyubi": 13, "kaiju": 14, "boogieman": 15, "ikkoikki": 16, "serialkiller": 17,
	"apparition": 18, "imposter": 19, "knight": 20, "scissor": 21, "willowisp": 22, "darkmage": 23, "livingmirror": 24,
}


## Search words for the batch a class was made in: BATCH7 and BATCHED, or ORIGINAL for the
## first cast. (Goblin Berserker and Gambler come between batches 3 and 4; they count as 3.)
func _sel_batch_words(id: String) -> String:
	var batch := 0
	for c: String in CLASSES:
		if BATCH_STARTS.has(c):
			batch = BATCH_STARTS[c]
		if c == id:
			break
	return "ORIGINAL" if batch == 0 else "BATCHED BATCH%d" % batch


## Which animation system a class uses, as search words. Two things can be old or new: the drawing
## (a file in scripts/characters/ is new, the flags in fighter.gd are old) and the criticals (a CRITS
## entry is new, the older chains in animations.gd are old). NEWSYSTEM and OLDSYSTEM mean both are;
## MIXEDSYSTEM is a new drawing with old criticals.
func _sel_system_words(id: String) -> String:
	var drawn: bool = (foes[id] as Fighter).look != null
	var crits := CRITS.has(id)
	var words := "NEWDRAW" if drawn else "OLDDRAW"
	words += " NEWCRIT" if crits else " OLDCRIT"
	if drawn and crits:
		return words + " NEWSYSTEM"
	return words + (" MIXEDSYSTEM" if drawn else " OLDSYSTEM")


## The short label shown beside the name: NEW SYSTEM, OLD SYSTEM or MIXED SYSTEM.
func _sel_system_label(id: String) -> String:
	var words := _sel_system_words(id)
	return "NEW SYSTEM" if "NEWSYSTEM" in words else ("MIXED SYSTEM" if "MIXEDSYSTEM" in words else "OLD SYSTEM")


## Everything search matches a class by: the shown tags and all the tags they imply
## through TAG_PARENTS, however far up.
func _sel_tags_of(id: String) -> Array:
	if not _sel_tags.has(id):
		var out: Array = _sel_shown_tags(id).duplicate()
		var i := 0
		while i < out.size():
			for parent: String in TAG_PARENTS.get(out[i], []):
				if not parent in out:
					out.append(parent)
			i += 1
		_sel_tags[id] = out
	return _sel_tags[id]


func _sel_add_words(out: Array, words: String) -> void:
	for w in words.split(" ", false):
		if not w in out:
			out.append(w)


## Rebuild the list from the search and the sort, and put the cursor back on keep
## (or on the first match, the one after RANDOM, if keep is gone).
func _sel_rebuild(keep: String) -> void:
	var terms := select_query.to_upper().split(" ", false)
	var ids: Array = []
	for id: String in CLASSES:
		if _sel_matches(id, terms):
			ids.append(id)
	var key: String = SEL_SORTS[select_sort]
	if key == "NAME":
		ids.sort_custom(func(a: String, b: String) -> bool:
			var x: String = foes[a].display_name
			var y: String = foes[b].display_name
			return x < y or (x == y and CLASSES.find(a) < CLASSES.find(b)))
	elif key != "ROSTER":
		var prop: String = SEL_STAT_PROPS[key]
		ids.sort_custom(func(a: String, b: String) -> bool:
			var x: int = foes[a].get(prop)
			var y: int = foes[b].get(prop)
			return x > y or (x == y and CLASSES.find(a) < CLASSES.find(b)))  # biggest first
	_sel_list = ["mix"] + ids
	var at := _sel_list.find(keep)
	_sel_i = at if at >= 0 else mini(1, _sel_list.size() - 1)
	_sel_scroll = 0
	_sel_show()


## Put the right fighters in the cells for the cursor and scroll position, and
## redraw. Only the fighter under the cursor animates.
func _sel_show() -> void:
	var rows := ceili(_sel_list.size() / float(SEL_COLS))
	var row := floori(_sel_i / float(SEL_COLS))
	if row < _sel_scroll:
		_sel_scroll = row
	elif row >= _sel_scroll + SEL_ROWS:
		_sel_scroll = row - SEL_ROWS + 1
	_sel_scroll = clampi(_sel_scroll, 0, maxi(0, rows - SEL_ROWS))
	select_id = _sel_list[_sel_i]
	for n in SEL_COLS * SEL_ROWS:
		var cell: Node2D = _sel_cells[n]
		var fit: Node2D = cell.get_child(0)
		for f: Fighter in fit.get_children():
			_sel_stow(f)
		var i := _sel_scroll * SEL_COLS + n
		cell.visible = i < _sel_list.size()
		cell.set_meta("id", _sel_list[i] if cell.visible else "")
		if cell.visible and _sel_list[i] != "mix":
			_sel_place(foes[_sel_list[i]], fit, Rect2(3, 3, 25, 24), 0.5, 0.4)
		cell.queue_redraw()
	if _sel_pv_fighter != null:
		_sel_stow(_sel_pv_fighter)
		_sel_pv_fighter = null
	if select_id != "mix":
		_sel_cur = foes[select_id]
		_sel_cur.process_mode = Node.PROCESS_MODE_INHERIT
		_sel_cur.set_pose("ready")
		_sel_pv_fighter = allies[select_id]
		_sel_place(_sel_pv_fighter, _sel_pv_fit, Rect2(2, 2, SEL_PV_SIZE.x - 4, SEL_PV_SIZE.y - 4), 1.3, 0.9)
		_sel_pv_fighter.process_mode = Node.PROCESS_MODE_INHERIT
		_sel_pv_fighter.set_pose("ready")
	else:
		_sel_cur = null
	_sel_pv.queue_redraw()
	_sel_top.queue_redraw()


## Move a fighter into a cell (or the preview box) scaled to fit the box, centred.
## The fit node's scale and position do the fitting: the fighter keeps its own.
func _sel_place(f: Fighter, fit: Node2D, box: Rect2, max_k: float, fallback_k: float) -> void:
	var bb: Rect2 = select_fit.get(f.cls, Rect2())
	var k := fallback_k
	var mid := Vector2(0, -26)
	if bb.size.x > 0.0 and bb.size.y > 0.0:
		k = minf(max_k, minf(box.size.x / bb.size.x, box.size.y / bb.size.y))
		mid = bb.get_center()
	fit.scale = Vector2.ONE * k
	fit.position = box.get_center() - mid * k
	f.get_parent().remove_child(f)
	fit.add_child(f)
	f.position = Vector2.ZERO
	f.ground_y = 0.0
	f.facing = 1
	f.scale = Vector2.ONE * Fighter.S * f.size  # (its _process, which sets this, is off)
	f.visible = true
	f.queue_redraw()


## Take a fighter back out of the grid, hidden and still.
func _sel_stow(f: Fighter) -> void:
	f.get_parent().remove_child(f)
	add_child(f)
	f.visible = false
	f.process_mode = Node.PROCESS_MODE_DISABLED
	f.set_pose("idle")


## Keys while the screen is up: arrows and page keys move, typing searches, Tab sorts,
## Enter picks, Esc goes back.
func _select_input(e: InputEvent) -> void:
	var ev := e as InputEventKey
	if ev == null or not ev.pressed or _sel_loading:
		return
	var k: int = ev.keycode
	var last := _sel_list.size() - 1
	var page := SEL_COLS * SEL_ROWS
	match k:
		KEY_LEFT:
			_sel_goto(_sel_i - 1)
		KEY_RIGHT:
			_sel_goto(_sel_i + 1)
		KEY_UP when select_step == 3 and ev.ctrl_pressed:
			pool_n = mini(pool_n + 1, CLASSES.size())
			sfx("click")
		KEY_DOWN when select_step == 3 and ev.ctrl_pressed:
			pool_n = maxi(pool_n - 1, 2)
			sfx("click")
		KEY_UP:
			if _sel_i >= SEL_COLS:
				_sel_goto(_sel_i - SEL_COLS)
		KEY_DOWN:
			if floori(_sel_i / float(SEL_COLS)) < floori(last / float(SEL_COLS)):
				_sel_goto(mini(_sel_i + SEL_COLS, last))
		KEY_PAGEUP:
			_sel_goto(_sel_i - page)
		KEY_PAGEDOWN:
			_sel_goto(_sel_i + page)
		KEY_HOME:
			_sel_goto(0)
		KEY_END:
			_sel_goto(last)
		KEY_ENTER, KEY_KP_ENTER:
			if not ev.echo:
				if select_step == 3 and (ev.shift_pressed or ev.ctrl_pressed):
					_pool_bulk(ev.shift_pressed)
				else:
					_sel_confirm()
		KEY_ESCAPE:
			if not ev.echo:
				_sel_back()
		KEY_BACKSPACE:
			if select_query != "":
				select_query = select_query.left(-1)
				_sel_rebuild(select_id)
		KEY_DELETE when select_step == 3 and ev.ctrl_pressed:
			fighter_pool.clear()
			sfx("click")
			_sel_redraw_cells()
		KEY_DELETE:
			if select_query != "":
				select_query = ""
				_sel_rebuild(select_id)
		KEY_TAB:
			select_sort = posmod(select_sort + (-1 if ev.shift_pressed else 1), SEL_SORTS.size())
			sfx("click")
			_sel_rebuild(select_id)
		_:
			if ev.unicode > 32 or (ev.unicode == 32 and select_query != "" and not select_query.ends_with(" ")):
				var ch := String.chr(ev.unicode).to_upper()
				if SEL_TYPEABLE.contains(ch) and not ev.ctrl_pressed and not ev.alt_pressed and select_query.length() < SEL_MAX_QUERY:
					select_query += ch
					_sel_rebuild(select_id)


## Move the cursor to index i (kept in range), with a click if it moved.
func _sel_goto(i: int) -> void:
	i = clampi(i, 0, _sel_list.size() - 1)
	if i != _sel_i:
		_sel_i = i
		sfx("click")
		_sel_show()


## Enter: the first time it picks YOU, the second the FOE, which starts the battle.
## On the pool page it adds the fighter to the pool or drops it (on RND: a random pool, see _pool_random).
func _sel_confirm() -> void:
	var id: String = _sel_list[_sel_i]
	sfx("skill")
	if select_step == 3:
		if id == "mix":
			_pool_random()
		elif id in fighter_pool:
			fighter_pool.erase(id)
		else:
			fighter_pool.append(id)
		_sel_redraw_cells()
	elif select_step == 1:
		select_pick = id
		select_step = 2
		for c: Node2D in _sel_cells:
			c.queue_redraw()
		_sel_top.queue_redraw()
	else:
		player_override = select_pick
		enemy_override = id
		random_override = 1  # random battles between these two, one after another
		start_with = ""
		select_step = 0
		get_tree().reload_current_scene()


## Esc: back from the foe to the YOU pick, or out of the screen into the battle it came from.
func _sel_back() -> void:
	sfx("click")
	if select_step == 2:
		select_step = 1
		for c: Node2D in _sel_cells:
			c.queue_redraw()
		var at := _sel_list.find(select_pick)
		if at >= 0:
			_sel_goto(at)
		_sel_top.queue_redraw()
	else:
		if select_step == 3:
			_save_settings()
		select_step = 0
		start_with = select_return
		if select_return == "title":
			title_on = true
			start_with = ""
		get_tree().reload_current_scene()


## Shift+Enter (add) or Ctrl+Enter (drop) on the pool page: every fighter the search shows.
func _pool_bulk(add: bool) -> void:
	for id: String in _sel_list:
		if id == "mix":
			continue
		if add and not id in fighter_pool:
			fighter_pool.append(id)
		elif not add:
			fighter_pool.erase(id)
	sfx("skill")
	_sel_redraw_cells()


## Enter on RND on the pool page: the pool becomes pool_n fighters picked at random from those
## the search shows. (A menu choice, not a fight's roll, so it does not use battle_rng.)
func _pool_random() -> void:
	var shown: Array = _sel_list.filter(func(id: String) -> bool: return id != "mix")
	shown.shuffle()
	fighter_pool = shown.slice(0, pool_n)


func _sel_redraw_cells() -> void:
	for c: Node2D in _sel_cells:
		c.queue_redraw()
	_sel_top.queue_redraw()


func _sel_edge() -> Color:
	return Color("#e07070") if select_step == 2 else (Color("#80d890") if select_step == 3 else Color("#80a8f0"))


func _sel_fill() -> Color:
	return Color("#702030") if select_step == 2 else (Color("#245a30") if select_step == 3 else Color("#203a78"))


## One grid cell's backdrop (the fighter is its child, drawn over it). RANDOM has a label.
func _sel_draw_cell(cell: Node2D) -> void:
	var id: String = cell.get_meta("id", "")
	var col := Color("#1c2244")
	if select_step == 2 and id == select_pick:
		col = Color("#2a4a9a")  # the YOU pick
	elif select_step == 3 and id in fighter_pool:
		col = Color("#2e7a3c")  # in the pool
	cell.draw_rect(Rect2(1, 1, 29, 28), col.darkened(0.2))
	cell.draw_rect(Rect2(1, 1, 29, 14), col)
	if id == "mix":
		_text(cell, "RND", Vector2(10, 12), 1, Color(1, 0.9, 0.4))


## The big preview box behind the highlighted fighter.
func _sel_draw_pv() -> void:
	_sel_pv.draw_rect(Rect2(Vector2.ZERO, SEL_PV_SIZE), _sel_fill().darkened(0.45))
	_sel_pv.draw_rect(Rect2(0, 0, SEL_PV_SIZE.x, SEL_PV_SIZE.y * 0.5), _sel_fill().darkened(0.2))
	if select_id == "mix":
		_text(_sel_pv, "RND", Vector2(8, 28), 3, Color(1, 0.9, 0.4), true)


## Above the cells: the cursor's pulsing frame, a YOU tag on the first pick, the scroll bar.
func _sel_draw_top() -> void:
	if _sel_loading or _sel_cells.is_empty():
		return
	var pulse := 0.5 + 0.5 * sin(t * 12.0)
	var n := _sel_i - _sel_scroll * SEL_COLS
	if n >= 0 and n < _sel_cells.size() and (_sel_cells[n] as Node2D).visible:
		var r := Rect2((_sel_cells[n] as Node2D).position, Vector2(31, 30))
		_sel_top.draw_rect(r, Color(0.05, 0.03, 0.1), false, 1.0)
		_sel_top.draw_rect(r.grow(-1), _sel_edge().lerp(Color.WHITE, 0.3 + 0.6 * pulse), false, 1.0)
	if select_step == 2:
		for c: Node2D in _sel_cells:
			if c.visible and c.get_meta("id", "") == select_pick:
				_text(_sel_top, "YOU", c.position + Vector2(3, 3), 1, Color.WHITE, true)
	var rows := ceili(_sel_list.size() / float(SEL_COLS))
	if rows > SEL_ROWS:
		var track := SEL_ROWS * SEL_CELL.y
		_sel_top.draw_rect(Rect2(W - 2, SEL_GRID_Y, 2, track), Color(0, 0, 0, 0.5))
		_sel_top.draw_rect(Rect2(W - 2, SEL_GRID_Y + track * _sel_scroll / rows, 2, track * SEL_ROWS / rows), _sel_edge())


## The select screen's own drawing, on ui_layer in place of the battle's HUD:
## header (what to pick, the search, the count), and the panel for the fighter under the cursor.
func _draw_select() -> void:
	var L := ui_layer
	var edge := _sel_edge()
	L.draw_rect(Rect2(0, 0, W, H), Color(0.04, 0.04, 0.09))
	L.draw_rect(Rect2(0, 0, W, 13), _sel_fill().darkened(0.2))
	L.draw_rect(Rect2(0, 12, W, 1), edge)
	_text(L, ["", "CHOOSE YOU", "CHOOSE FOE", "POOL"][select_step], Vector2(4, 4), 1, Color.WHITE)
	if _sel_loading or _sel_list.is_empty():
		_text(L, "LOADING...", Vector2(roundf((W - 40) * 0.5), 100), 1, Color(1, 0.9, 0.4))
		return
	var blink := fmod(t, 1.0) < 0.6
	_text(L, "FIND:" + select_query + ("_" if blink else ""), Vector2(52, 4), 1, Color(1, 0.95, 0.7))
	if select_query == "":
		_text(L, "TYPE TO SEARCH", Vector2(80, 4), 1, Color(0.5, 0.55, 0.7))
	var count := "TAB:%s %d/%d" % [SEL_SORTS[select_sort], _sel_list.size() - 1, CLASSES.size()]
	if select_step == 3:
		count = "IN POOL %d" % fighter_pool.size() if not fighter_pool.is_empty() else "POOL: ALL"
	_text(L, count, Vector2(W - 4 - count.length() * 4, 4), 1, Color(0.75, 0.8, 0.95))
	if _sel_list.size() == 1:
		_text(L, "NO MATCHES", Vector2(roundf((W - 40) * 0.5), 60), 1, Color(1, 0.5, 0.4))
	# the panel
	L.draw_rect(Rect2(0, 135, W, H - 135), _sel_fill().darkened(0.5))
	L.draw_rect(Rect2(0, 135, W, 1), edge)
	var id: String = _sel_list[_sel_i]
	var tx := 62.0
	if id == "mix" and select_step == 3:
		_draw_pool_panel(L, tx)
		return
	if id == "mix":
		_text(L, "RANDOM", Vector2(tx, 141), 2, Color.WHITE, true)
		_text(L, "A NEW FIGHTER EVERY BATTLE", Vector2(tx, 160), 1, Color(0.8, 0.85, 1.0))
		_text(L, "ANYONE IN THE CAST MAY TURN UP", Vector2(tx, 170), 1, Color(0.6, 0.65, 0.8))
		_draw_select_help(L, 218)
		return
	var f: Fighter = foes[id]
	_text(L, f.display_name, Vector2(tx, 140), 2, Color.WHITE, true)
	var sys := _sel_system_label(id)
	_text(L, sys, Vector2(W - 4 - sys.length() * 4, 141), 1, Color("#58e070") if sys.begins_with("NEW") else (Color("#f0c040") if sys.begins_with("OLD") else Color("#60d0f0")))
	var role := f.class_title + " - " + f.weapon
	_text(L, role, Vector2(tx, 152), 1, Color(0.8, 0.85, 1.0))
	# its random-battle record, right-aligned on that line (skipped if the line is too long for it)
	var rec := _record_line(id)
	if rec != "" and tx + role.length() * 4 + 6 <= W - 4 - rec.length() * 4:
		_text(L, rec, Vector2(W - 4 - rec.length() * 4, 152), 1, Color(1, 0.9, 0.4))
	var sorted: String = SEL_SORTS[select_sort]
	var stats := [["HP", f.max_hp], ["DMG", f.dmg], ["HIT", f.hit], ["CRT", f.crt], ["DEF", f.def], ["EVA", f.eva]]
	for i in stats.size():
		var lab: String = stats[i][0]
		var hot := lab == sorted
		_text(L, lab, Vector2(tx + i * 31, 161), 1, Color(1, 0.9, 0.4) if hot else Color(0.55, 0.6, 0.8))
		_text(L, str(stats[i][1]), Vector2(tx + i * 31 + lab.length() * 4 + 3, 161), 1, Color(1, 0.9, 0.4) if hot else Color.WHITE)
	# the tags: with room (up to 4 skills) every tag it matches by, on two lines; else just its own
	var roomy := f.skills.size() <= 4
	var rest: Array = (_sel_tags_of(id) if roomy else _sel_shown_tags(id)).duplicate()
	var y := 168.0
	for row in 2 if roomy else 1:
		var line := _sel_tag_line(rest, 47)
		_text(L, line, Vector2(tx, y), 1, Color(0.5, 0.55, 0.7) if row == 0 else Color(0.4, 0.45, 0.6))
		rest = rest.slice(line.split(" ", false).size())
		y += 8.0
	y += 0.0
	if f.skills.is_empty():
		_text(L, "NO SKILLS", Vector2(tx, y), 1, Color(0.5, 0.55, 0.7))
	for k: String in f.skills:
		var col: Color = SKILL_COLORS.get(k, Color.WHITE)
		_text(L, k.to_upper(), Vector2(tx, y), 1, col)
		var chance := int(f.skills[k])
		if chance > 0:
			var s := str(chance)
			_text(L, s, Vector2(tx + 46, y), 1, Color.WHITE)
			var gx := tx + 46 + s.length() * 4
			for j in SEL_PCT.length():
				if SEL_PCT[j] == "1":
					L.draw_rect(Rect2(gx + (j % 3), y + floorf(j / 3.0), 1, 1), Color.WHITE)
		_text(L, SKILL_INFO.get(k, ""), Vector2(tx + 66, y), 1, Color(0.7, 0.75, 0.9))
		y += 8.0
	if f.skills.size() <= 5:
		_draw_select_help(L, 218)


## As many of the tags as fit in n characters, whole words only.
func _sel_tag_line(tags: Array, n: int) -> String:
	var line := ""
	for w: String in tags:
		if line.length() + w.length() + (1 if line != "" else 0) > n:
			break
		line += (" " if line != "" else "") + w
	return line


func _draw_select_help(L: CanvasItem, y: float) -> void:
	var help := "ENTER ADD/DROP  SHIFT ENTER ADD SHOWN  CTRL DEL EMPTY  ESC" if select_step == 3 else "ARROWS MOVE  TAB SORT  ENTER PICK  ESC BACK"
	_text(L, help, Vector2(4, y), 1, Color(0.45, 0.5, 0.65))


## The pool page's panel when the cursor is on the RND cell: what the pool is and its keys.
func _draw_pool_panel(L: CanvasItem, tx: float) -> void:
	_text(L, "FIGHTER POOL", Vector2(tx, 141), 2, Color.WHITE, true)
	var said := "RANDOM FIGHTERS COME FROM THE %d IN IT" % fighter_pool.size() if not fighter_pool.is_empty() else "EMPTY: RANDOM FIGHTERS ARE ANYONE"
	_text(L, said, Vector2(tx, 158), 1, Color(0.8, 0.85, 1.0))
	var keys := ["ENTER HERE   POOL BECOMES %d OF THE SHOWN AT RANDOM" % pool_n, "CTRL UP/DOWN THAT NUMBER",
		"SHIFT ENTER  ADD ALL SHOWN", "CTRL ENTER   DROP ALL SHOWN", "CTRL DEL     EMPTY THE POOL", "TYPE A TAG OR NAME TO SHOW FEWER"]
	for i in keys.size():
		_text(L, keys[i], Vector2(tx, 168 + i * 8), 1, Color(0.6, 0.65, 0.8))
	_draw_select_help(L, 218)


# ---- the stage select screen (S): the live stage behind, a searchable list below

var _ss_list: Array = []  # stage ids shown, "mix" (random) first
var _ss_i := 0
var _ss_scroll := 0
var _ss_words := {}  # id -> the string that search looks through
var _ss_tags := {}  # id -> every tag the stage matches by
const SS_ROWS := 6


## Open the stage select: two fighters stand on the stage, and the list drives which stage
## (and which look of it) is drawn. Stages build what they need as they are shown, so
## changing `stage` live is safe.
func _stagesel_open() -> void:
	Engine.time_scale = 1.0
	_pick_enemy()
	reset()
	_ss_rebuild(stagesel_id)
	look = stagesel_look


## Everything search looks through for one stage: its name, id and the looks it has.
func _ss_words_of(id: String) -> String:
	if not _ss_words.has(id):
		_ss_words[id] = " " + (STAGE_NAMES[id] + " " + id + " " + " ".join(_looks_of(id)) + " " + " ".join(_ss_tags_of(id))).to_upper() + " "
	return _ss_words[id]


## A stage's tags: OUTDOOR if it applies, the groups it is listed under in STAGE_TAGS, then
## every tag those imply through STAGE_TAG_PARENTS (so the specific ones come first).
func _ss_tags_of(id: String) -> Array:
	if not _ss_tags.has(id):
		var out: Array = []
		for tag: String in STAGE_TAGS:
			if id in STAGE_TAGS[tag]:
				out.append(tag)
		var i := 0
		while i < out.size():
			for parent: String in STAGE_TAG_PARENTS.get(out[i], []):
				if not parent in out:
					out.append(parent)
			i += 1
		if not ("INDOOR" in out or "UNDERGROUND" in out or "SPACE" in out):
			out.push_front("OUTDOOR")
		_ss_tags[id] = out
	return _ss_tags[id]


## Rebuild the list from the search and put the cursor back on keep (or on the first match).
func _ss_rebuild(keep: String) -> void:
	var terms := stagesel_query.to_upper().split(" ", false)
	var ids: Array = []
	for id: String in STAGE_MODES:
		if id == "mix":
			continue
		var ok := true
		for term in terms:
			if not _ss_words_of(id).contains(term):
				ok = false
				break
		if ok:
			ids.append(id)
	_ss_list = ["mix"] + ids
	var at := _ss_list.find(keep)
	_ss_i = at if at >= 0 else mini(1, _ss_list.size() - 1)
	_ss_show(true)


## Show the stage under the cursor (a new stage starts on its "day" look).
func _ss_show(new_stage: bool) -> void:
	var id: String = _ss_list[_ss_i]
	if new_stage:
		stagesel_look = "day"
	stagesel_id = id
	stage = "plains" if id == "mix" else id
	_set_look(stagesel_look if stagesel_look in _looks_of(stage) else "day")
	stagesel_look = look
	if _ss_i < _ss_scroll:
		_ss_scroll = _ss_i
	elif _ss_i >= _ss_scroll + SS_ROWS:
		_ss_scroll = _ss_i - SS_ROWS + 1
	_ss_scroll = clampi(_ss_scroll, 0, maxi(0, _ss_list.size() - SS_ROWS))


func _ss_goto(i: int) -> void:
	i = clampi(i, 0, _ss_list.size() - 1)
	if i != _ss_i:
		_ss_i = i
		sfx("click")
		_ss_show(true)


## Keys on the stage select: up/down (and page keys) move, left/right change the look,
## typing searches, Enter picks the stage, Esc goes back to the battle.
func _stagesel_input(e: InputEvent) -> void:
	var ev := e as InputEventKey
	if ev == null or not ev.pressed or _ss_list.is_empty():
		return
	match ev.keycode:
		KEY_UP:
			_ss_goto(_ss_i - 1)
		KEY_DOWN:
			_ss_goto(_ss_i + 1)
		KEY_PAGEUP:
			_ss_goto(_ss_i - SS_ROWS)
		KEY_PAGEDOWN:
			_ss_goto(_ss_i + SS_ROWS)
		KEY_HOME:
			_ss_goto(0)
		KEY_END:
			_ss_goto(_ss_list.size() - 1)
		KEY_LEFT, KEY_RIGHT:
			var all := _looks_of(stage)
			if all.size() > 1:
				sfx("click")
				stagesel_look = all[posmod(all.find(look) + (1 if ev.keycode == KEY_RIGHT else -1), all.size())]
				_ss_show(false)
		KEY_ENTER, KEY_KP_ENTER:
			if not ev.echo:
				sfx("skill")
				if stagesel_id != "mix":
					stage_override = stagesel_id
					look_override = "" if look == "day" else look
				else:
					stage_override = "mix"
					look_override = ""
				_stagesel_leave()
		KEY_ESCAPE:
			if not ev.echo:
				sfx("click")
				_stagesel_leave()
		KEY_BACKSPACE:
			if stagesel_query != "":
				stagesel_query = stagesel_query.left(-1)
				_ss_rebuild(stagesel_id)
		KEY_DELETE:
			if stagesel_query != "":
				stagesel_query = ""
				_ss_rebuild(stagesel_id)
		_:
			if ev.unicode > 32 or (ev.unicode == 32 and stagesel_query != "" and not stagesel_query.ends_with(" ")):
				var ch := String.chr(ev.unicode).to_upper()
				if SEL_TYPEABLE.contains(ch) and not ev.ctrl_pressed and not ev.alt_pressed and stagesel_query.length() < SEL_MAX_QUERY:
					stagesel_query += ch
					_ss_rebuild(stagesel_id)


## Back to the battle the screen was opened from.
func _stagesel_leave() -> void:
	stagesel_on = false
	start_with = select_return
	if select_return == "title":
		title_on = true
		start_with = ""
	get_tree().reload_current_scene()


## The stage select's drawing on ui_layer, over the live stage: a title bar and a list panel.
func _draw_stagesel() -> void:
	var L := ui_layer
	var edge := Color("#80a8f0")
	var id: String = _ss_list[_ss_i]
	L.draw_rect(Rect2(0, 0, W, 13), Color(0.05, 0.08, 0.2, 0.9))
	L.draw_rect(Rect2(0, 12, W, 1), edge)
	_text(L, "CHOOSE STAGE", Vector2(4, 4), 1, Color.WHITE)
	_text(L, "FIND:" + stagesel_query + ("_" if fmod(t, 1.0) < 0.6 else ""), Vector2(64, 4), 1, Color(1, 0.95, 0.7))
	if stagesel_query == "":
		_text(L, "TYPE A NAME OR A LOOK", Vector2(92, 4), 1, Color(0.5, 0.55, 0.7))
	var count := "%d/%d" % [_ss_list.size() - 1, STAGE_MODES.size() - 1]
	_text(L, count, Vector2(W - 4 - count.length() * 4, 4), 1, Color(0.75, 0.8, 0.95))
	if id == "mix":
		L.draw_rect(Rect2(0, 13, W, 153), Color(0.02, 0.02, 0.06, 0.8))
		_text(L, "RANDOM STAGE", Vector2(roundf((W - 96) * 0.5), 70), 2, Color.WHITE, true)
		_text(L, "A NEW STAGE EVERY BATTLE", Vector2(roundf((W - 96) * 0.5), 90), 1, Color(0.8, 0.85, 1.0))
	if _ss_list.size() == 1:
		_text(L, "NO MATCHES", Vector2(roundf((W - 40) * 0.5), 40), 1, Color(1, 0.5, 0.4), true)
	# the list panel
	L.draw_rect(Rect2(0, 166, W, H - 166), Color(0.03, 0.03, 0.08, 0.93))
	L.draw_rect(Rect2(0, 166, W, 1), edge)
	for row in SS_ROWS:
		var i := _ss_scroll + row
		if i >= _ss_list.size():
			break
		var y := 170.0 + row * 8
		var sid: String = _ss_list[i]
		var name: String = "RANDOM" if sid == "mix" else STAGE_NAMES[sid]
		if i == _ss_i:
			L.draw_rect(Rect2(3, y - 2, 124, 8), Color("#203a78"))
			L.draw_rect(Rect2(3, y - 2, 1, 8), Color(1, 0.9, 0.4))
		_text(L, name.left(30), Vector2(7, y), 1, Color.WHITE if i == _ss_i else Color(0.6, 0.65, 0.8))
	if _ss_list.size() > SS_ROWS:
		var th := 48.0 * SS_ROWS / _ss_list.size()
		L.draw_rect(Rect2(129, 168, 1, 48), Color(1, 1, 1, 0.12))
		L.draw_rect(Rect2(129, 168 + 48.0 * _ss_scroll / _ss_list.size(), 1, maxf(th, 3.0)), edge)
	var tx := 136.0
	_text(L, "STAGE %d" % _ss_i if id != "mix" else "RANDOM", Vector2(tx, 170), 1, Color(1, 0.9, 0.4))
	if id != "mix":
		var x := tx
		var all := _looks_of(id)
		for l: String in all:
			var s := l.to_upper()
			_text(L, s, Vector2(x, 180), 1, Color(1, 0.9, 0.4) if l == look else Color(0.5, 0.55, 0.7))
			x += s.length() * 4 + 4
		var rest: Array = _ss_tags_of(id).duplicate()
		for row in 2:
			var line := _sel_tag_line(rest, 30)
			_text(L, line, Vector2(tx, 190.0 + row * 8), 1, Color(0.5, 0.55, 0.7) if row == 0 else Color(0.4, 0.45, 0.6))
			rest = rest.slice(line.split(" ", false).size())
		_text(L, "LEFT/RIGHT: LOOK" if all.size() > 1 else "ONE LOOK ONLY", Vector2(tx, 206), 1, Color(0.6, 0.65, 0.8))
	_text(L, "ENTER PICK  ESC BACK", Vector2(tx, 214), 1, Color(0.45, 0.5, 0.65))
