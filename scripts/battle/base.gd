extends Node2D
## Battle-scene director in the style of 16-bit tactics-RPG battle animations:
## snappy key-frame poses, dash-in melee, slash arcs, white hit flashes,
## screen shake, HP that drains tick by tick, critical wind-ups with
## afterimages, a "go-through" critical counter, and a ranged wind blade.
##
## Keys: 1-9 pick a scene, 0 toggles random-only mode, E cycles the foe, P the player, B the stage, V its look (time of day or weather), H the HP bar (hold Shift on
## any of these, or on 9, to go backward), R replays, TAB cycles normal, slow and fast speed.

signal tick

const Fighter = preload("res://scripts/fighter.gd")

const W := 256
const H := 224
const GROUND := 150.0
const PANEL_Y := 168.0
const SHORTS_H := 455  # the phone layout's screen height: 256x455 is 9:16
const SHORTS_TOP := 80.0  # where the fight sits in it: the match info above, the cards and skills from its PANEL_Y down,
	# leaving the bottom ~70 px free for YouTube's title and buttons
# health bar presets to compare: [HP in one full bar, bar pixels per HP]; H cycles
const HP_STYLES := [[35, 2], [30, 3], [40, 2]]

const REACH := 34.0      # default striking distance (each fighter has .reach)
const BANNER_PAD := 16.0  # the empty margin each side of the big flashing text in mid-screen
const RUN_SLACK := 10.0  # farther than reach + this -> run up first (also: this near counts as "close" for a critical)
## How far a dodge steps back. The first stays inside RUN_SLACK, so a foe can strike again at
## once; the two together are past it, so the third strike has to run up.
const DODGE1_STEP := 6.0
const DODGE2_STEP := 12.0
## Against a shot or a spell, which nobody has to run up to, the default dodge goes back farther.
const DODGE1_FAR_STEP := 12.0
const DODGE2_FAR_STEP := 20.0

const SKILL_COLORS := {
	"again": Color(1, 0.85, 0.3), "astra": Color(0.6, 0.85, 1.0),
	"luna": Color(0.8, 0.8, 1.0), "sol": Color(1, 0.7, 0.3),
	"aegis": Color(0.45, 0.85, 1.0), "wrath": Color(1.0, 0.35, 0.3),
	"grudge": Color(0.9, 0.45, 1.0), "parry": Color(0.85, 0.95, 1.0),
	"miracle": Color(1.0, 0.95, 0.55), "silencer": Color(0.75, 0.55, 1.0),
	"ignis": Color(1.0, 0.5, 0.2), "leech": Color(0.95, 0.3, 0.4),
	"bane": Color(0.6, 0.35, 0.8), "triforce": Color(1.0, 0.9, 0.4),
	"resolve": Color(0.55, 1.0, 0.5), "cancel": Color(0.3, 0.95, 0.9),
	"ward": Color(0.75, 0.65, 1.0), "phase": Color(0.6, 0.95, 0.95),
	"sever": Color(0.9, 0.2, 0.35), "deadeye": Color(1.0, 0.55, 0.55),
	"grace": Color(1.0, 0.8, 0.95), "meteor": Color(1.0, 0.45, 0.1),
	"eclipse": Color(0.45, 0.4, 0.8), "counter": Color(0.4, 0.6, 1.0),
	"lock-in": Color(0.9, 1.0, 0.4),
	"endure": Color(1.0, 0.7, 0.45), "favor": Color(0.5, 1.0, 0.85),
	"luck": Color(0.55, 1.0, 0.45), "sidestep": Color(0.7, 0.95, 1.0), "veteran": Color(0.8, 0.7, 0.5),
	"perfection": Color(1.0, 1.0, 0.75), "all-out": Color(1.0, 0.4, 0.55),
	"echo": Color(0.65, 0.75, 1.0), "topple": Color(0.85, 0.6, 0.3),
	"bravado": Color(1.0, 0.85, 0.5), "regen": Color(0.45, 1.0, 0.6),
	"bloodthirst": Color(0.85, 0.1, 0.2), "headshot": Color(1.0, 0.3, 0.2),
	"pursuit": Color(0.6, 0.9, 1.0), "grit": Color(0.75, 0.6, 0.45),
	"desperado": Color(1.0, 0.6, 0.15), "aether": Color(0.85, 0.85, 1.0),
	"rally": Color(0.6, 1.0, 0.3), "momentum": Color(1.0, 0.4, 0.85),
	"petrify": Color(0.75, 0.8, 0.6),
	"terra": Color(0.75, 0.55, 0.25), "reversal": Color(1.0, 0.75, 0.35),
	"absorb": Color(0.35, 0.95, 0.75), "reflect": Color(0.95, 0.95, 0.6),
	"vantage": Color(0.4, 1.0, 0.95), "disarm": Color(0.9, 0.65, 0.45), "hex": Color(0.7, 0.35, 1.0),
	"dread": Color(0.65, 0.3, 0.45), "impact": Color(1.0, 0.75, 0.2),
	"poise": Color(0.7, 1.0, 0.9), "equality": Color(0.5, 0.75, 0.95),
	"karma": Color(1.0, 0.35, 0.8), "nox": Color(0.5, 0.45, 0.95),
	"freeze": Color(0.6, 0.9, 1.0), "thorn": Color(0.55, 0.8, 0.3),
	"sap": Color(0.7, 0.85, 0.25), "riposte": Color(0.95, 0.85, 1.0),
	"spite": Color(1.0, 0.45, 0.25), "focus": Color(0.45, 0.9, 1.0),
	"hype": Color(1.0, 0.9, 0.2),
	"crush": Color(0.9, 0.35, 0.15), "finisher": Color(0.95, 0.4, 0.6),
	"shock": Color(0.6, 0.8, 0.3), "assay": Color(0.95, 0.85, 0.45),
	"rattle": Color(0.95, 0.65, 0.3), "awe": Color(0.8, 0.65, 1.0),
	"mimic": Color(0.85, 0.6, 1.0),
	"pendulum": Color(0.55, 0.85, 0.8), "zen": Color(0.65, 0.95, 0.75),
	"alert": Color(1.0, 0.95, 0.4), "predator": Color(0.95, 0.5, 0.3),
	"dominate": Color(0.8, 0.3, 0.7), "revive": Color(1.0, 0.6, 0.25),
	"seal": Color(0.6, 0.6, 0.75), "surge": Color(0.4, 0.95, 1.0),
	"deathmatch": Color(1.0, 0.25, 0.25), "encore": Color(1.0, 0.7, 0.9),
	"hurrah": Color(1.0, 0.5, 0.35), "roulette": Color(1.0, 0.8, 0.35),
	"abscond": Color(0.75, 0.85, 0.95), "detonate": Color(1.0, 0.5, 0.15),
	"chaos": Color(0.95, 0.45, 0.95), "dull": Color(0.6, 0.6, 0.55),
	"omen": Color(0.55, 0.35, 0.75), "blight": Color(0.55, 0.7, 0.3),
	"mirror": Color(0.8, 0.95, 1.0), "emulate": Color(0.7, 0.75, 1.0),
}

const SCENES := ["chain", "dodge", "crit", "counter", "ranged", "random", "aftercut", "again", "skills", "skills2", "skills3", "skills4", "skills5", "skills6", "skills7", "skills8", "skills9", "skills10", "skills11", "skills12", "skills13", "skills14", "skills15", "skills16", "skills17", "skills18", "skills19", "skills20", "skills21", "skills22", "skills23", "skills24", "skills25", "skills26", "skills27", "skills28", "skills29", "skills30", "skills31", "skills32", "skills33", "skills34", "skills35", "skills36", "skills37", "skills38", "skills39", "skills40", "skills41", "skills42", "skills43"]
const TITLES := {
	"chain": "1 HIT CHAIN",
	"dodge": "2 DODGE AND RUN-UP",
	"crit": "3 FAR CRITICAL - DASH",
	"counter": "4 CLOSE CRITICAL - CROSS CUT",
	"ranged": "5 RANGED",
	"random": "6 RANDOM BATTLE",
	"aftercut": "7 CROSS CUT - BATTLE GOES ON",
	"again": "8 SKILL PROC - AGAIN",
	"skills": "9 SKILLS - LUNA SOL ASTRA",
	"skills2": "9 SKILLS - AEGIS WRATH GRUDGE",
	"skills3": "9 SKILLS - PARRY MIRACLE",
	"skills4": "9 SKILLS - SILENCER",
	"skills5": "9 SKILLS - IGNIS LEECH BANE TRIFORCE",
	"skills6": "9 SKILLS - RESOLVE CANCEL",
	"skills7": "9 SKILLS - WARD",
	"skills8": "9 SKILLS - GRACE DEADEYE SEVER METEOR",
	"skills9": "9 SKILLS - LOCK-IN COUNTER ECLIPSE",
	"skills10": "9 SKILLS - ENDURE VETERAN SIDESTEP",
	"skills11": "9 SKILLS - ALL-OUT PERFECTION FAVOR",
	"skills12": "9 SKILLS - BRAVADO TOPPLE ECHO",
	"skills13": "9 SKILLS - HEADSHOT PURSUIT BLOODTHIRST",
	"skills14": "9 SKILLS - GRIT DESPERADO AETHER",
	"skills15": "9 SKILLS - MOMENTUM RALLY",
	"skills16": "9 SKILLS - PETRIFY",
	"skills17": "9 SKILLS - TERRA REVERSAL ABSORB REFLECT",
	"skills18": "9 SKILLS - VANTAGE DISARM HEX",
	"skills19": "9 SKILLS - IMPACT DREAD",
	"skills20": "9 SKILLS - EQUALITY KARMA",
	"skills21": "9 SKILLS - POISE NOX",
	"skills22": "9 SKILLS - FREEZE",
	"skills23": "9 SKILLS - THORN SAP RIPOSTE",
	"skills24": "9 SKILLS - SPITE FOCUS HYPE",
	"skills25": "9 SKILLS - SHOCK ASSAY RATTLE AWE",
	"skills26": "9 SKILLS - PENDULUM CRUSH FINISHER",
	"skills27": "9 SKILLS - ZEN",
	"skills28": "9 SKILLS - ALERT",
	"skills29": "9 SKILLS - PREDATOR DOMINATE",
	"skills30": "9 SKILLS - REVIVE SEAL",
	"skills31": "9 SKILLS - SURGE DEATHMATCH",
	"skills32": "9 SKILLS - ENCORE HURRAH",
	"skills33": "9 SKILLS - HURRAH SAVED BY LEECH",
	"skills34": "9 SKILLS - ROULETTE",
	"skills35": "9 SKILLS - MIMIC",
	"skills36": "9 SKILLS - DETONATE",
	"skills37": "9 SKILLS - ABSCOND",
	"skills38": "9 SKILLS - DULL CHAOS",
	"skills39": "9 SKILLS - OMEN BLIGHT",
	"skills40": "9 SKILLS - MIRROR",
	"skills41": "9 SKILLS - EMULATE",
	"skills42": "9 SKILLS - FREEZE CHAOS DRAW",
	"skills43": "9 SKILLS - FREEZE CHAOS ASTRA",
}

## Random-only mode: loop random battles forever and skip the scripted demos.
## Turn it on with the "Random Only" checkbox on the Battle node (Inspector),
## the 0 key at runtime, or by launching with `godot -- --random`.
@export var random_only := false

static var start_with := ""
## TAB: index into SPEEDS (normal, slow motion, fast)
static var game_speed := 0
const SPEEDS := [1.0, 0.3, 2.0]
const SPEED_NAMES := ["SPEED", "SLOW", "FAST"]
const SPEED_PITCH := [1.0, 0.75, 1.2]  # sounds drop or rise along with the action
var tick_dt := 0.0  # game time that each tick stands for
static var random_override := -1  # -1 = use export/cmdline, 0/1 = set by the 0 key

## Which fighter stands on the enemy side: "sword" (Vorn), "axe" (Brakk),
## "spear" (Halde), "bow" (Wynn), "staff" (Pell), "mage" (Serin), "horse"
## (Brenn, a lance knight), "horsesword" (Kael), "horseaxe" (Rusk),
## "horsebow" (Nessa), "horsestaff" (Tamsin), "camel" (Adeya, a staff-wielding
## camel rider), "drake" (Torvik, an axe rider on a flightless drake), "pegasus" (Skye), "armor" (Thorne), "rogue"
## (Vex), "fencer" (Luce), "witch" (Hesper), "dancer" (Amara), "priest"
## (Osric), "armoraxe" (Gorm), "armorbow" (Bastia), "armorsword" (Odran), "armorstaff" (Marek), "armormage" (Isolde), "bear" (Ursok,
## a bear that bites), "assassin" (Shae), "gryphon" (Galen, a sword
## knight on a gryphon), "phantom" (Roux, a phantom thief),
## "elephant" (Kesh, whose elephant gores with its tusks),
## "wolf" (Ashfang), "viking" (Sigrun, sword and round shield),
## "dragon" (Vaernyx, fangs and fire), "werewolf" (Fenrik, claws), "reaper" (Morvain, a scythe
## on a thestral; a 3% Silencer and Leech), "psychic" (Nyssa, an axe
## wielded by telekinesis), "gladiator" (Cassian, spear and round shield),
## "reindeer" (Tuva, whose reindeer fights with its antlers), "flail" (Baldric,
## a plate knight with a flail), "fishrider" (Marel, a harpoon from the back
## of a giant flying fish), "ninja" (Hayate, ninjato, shuriken and shadow clones),
## "minotaur" (Astera, who gores with her horns), "jester" (Jinx, juggling knives and acrobatics), "pirate" (Brannock, saber, peg leg and parrot), "horsemage" (Liora, a mage knight casting from
## horseback), "dragoon" (Draven, a lance on a drake), "einherjar"
## (Hilde, a sword on a pegasus), "camelsword" (Tariq, shamshir and shield on a camel),
## "crab" (Scuttle, a giant enemy crab with a great claw; Aegis, Counter), "triceratops" (Trigg, three horns and a frill; Momentum, Aegis), "cerberus" (Brimstone, the three-headed hound; Echo, Triforce, Leech), "frosttroll" (Hrimm, a blue troll with an ice club; Grit, Cancel), "janissary" (Kasim, yatagan and matchlock musket), "musketeer" (Gaspard, rapier and musket), "nightlady" (Selene, a lady of the night with a whip), "lizard" (Sserra, a lizardfolk who bites), "goblin" (Snik, a goblin with a rusty axe), "bearrider" (Bjorn, a spear from bearback), "crossbow" (Ulric, a crossbowman), "bayonet" (Holt, a fusilier with a fixed bayonet), "martial" (Lin, a martial artist with punches and kicks), "gunslinger" (Della, two revolvers), "birdrider" (Wren, a sword from the back of a giant running bird), "magigirl" (Mira, a magical girl with a star wand), "wolfrider" (Talla, a bow from wolfback), "bard" (Orla, a bard whose lute casts spells), "inquisitor" (Severin, sword and lantern; Ward halves magic), "artificer" (Brixa, a repeating crossbow on clockwork wings), "merchant" (Gilbert, an axe and a fat purse), "miko" (Sayo, a shrine maiden's bow; Ward and Miracle), "elder" (Old Tobias, a gnarled staff), "gnome" (Pip, a garden gnome with an axe), "birdarcher" (Iona, a bow from the back of a giant running bird), "zulu" (Themba, iklwa spear and cowhide shield), "mistress" (Cordelia, a bullwhip; Grace), "kunoichi" (Ayame, a kusarigama), "sohei" (Genkai, a warrior monk with a naginata), "deepcaller" (Nhala, an eldritch caster on an anglerfish), "plaguedoc" (Corvus, a plague doctor with a scythe), "witchhunter" (Mathilde, a crossbow; Ward), "ringmaster" (Augustus, a ringmaster with a whip), "yeti" (Kangri, a yeti who fights with his fists), "occultist" (Malachai, a grimoire of forbidden rites), "monk" (Brother Anselm, a brawling friar who fights with his fists), "gazer" (Vorloth, a floating eye that casts with its gaze), "landsknecht" (Jorg, a flamberge zweihander), "cowboy" (Dusty, a six-shooter and a lasso from horseback), "adventurer" (Vera, an explorer with a whip and a torch), "kobold" (Rik, a kobold with a dagger), "lord" (Alaric, a young lord with a royal spear), "pharaoh" (Sethepra, a pharaoh with a was-sceptre), "exorcist" (Ambrose, a priest who casts out spirits), "horsesamurai" (Munetaka, a mounted samurai with a tachi), "druid" (Caerwyn, a druid with an oak staff), "immortal" (Kaveh, a Persian Immortal with spear and wicker shield), "deathknight" (Valdrak, a death knight with a scythe), "blacksmith" (Brom, a blacksmith with a forge hammer), "farmer" (Hobb, a farmer with a pitchfork), "tiger" (Sunstripe, a tiger), "judge" (Aldous, a judge with a great gavel), "slime" (Gloop, a slime), "demon" (Azrath, a winged demon swordsman), "imp" (Fitch, a winged imp with a spear), "succubus" (Velvette, a succubus with a whip), "banshee" (Moira, a banshee who sings like the bard; Phase), "acrobat" (Anya, an acrobat with a balancing pole), "clown" (Boffo, a clown with a blunderbuss), "slimegirl" (Gella, a slime girl who casts), "harpy" (Kestra, a harpy archer), "angel" (Auriel, a white-winged angel with a sword), "fury" (Nemessa, a red-winged fury with a whip), "valkyrie" (Brynja, a gold-winged valkyrie with an axe), "necromancer" (Mordecai, a necromancer with a skull staff; Silencer), "merman" (Nerios, a merman with a trident), "lamia" (Zahira, a lamia with a shamshir), "balrog" (Skorgath, a winged demon of flame with a fire whip), "centaur" (Thessor, a centaur with a labrys), "hussar" (Stanislaw, a winged hussar with a lance), "hoplite" (Adamon, a hoplite with dory and aspis), "executioner" (Voss, a hooded headsman with a great axe), "slinger" (Isko, a Balearic slinger), "amazon" (Kalliste, a centaur amazon with a xyston spear), "centauress" (Ilyra, a centauress with kopis and buckler), "caveman" (Thag, a caveman with a club), "oni" (Akagane, an oni with a kanabo), "dullahan" (Sir Averil, a headless suit of armour), "horseman" (Absalom, a headless horseman with a scythe), "kitsune" (Kohaku, a fox spirit that bites; dodges with illusions), "gorgon" (Euryale, a gorgon who casts with her gaze; Petrify), "siren" (Ligeia, a winged siren who sings), "mermaid" (Coralie, a mermaid with cutlass and shell shield), "basilisk" (Ophirax, a giant crowned serpent; Petrify), "cockatrice" (Gallix, a cockatrice; Petrify), "tengu" (Tarobo, a crow-winged tengu with a katana), "alchemist" (Thaddeus, axe and potions), "gravedigger" (Ebenezer, a spade), "miner" (Durgan, a pickaxe), "fallen" (Noctiel, a fallen angel who casts), "eaglewarrior" (Cuauhtli, an Aztec eagle warrior with a macuahuitl), "vampire" (Lucien, rapier; turns into bats), "minoknight" (Damarion, an armoured minotaur with a warhammer), "horseknight" (Bayard, a horse-headed knight with a flail), "demonlord" (Zorgrath, a demon lord with a doom blade), "saboteur" (Vesk, a sneaky hatchet unit with bombs), "maori" (Tamati, a Maori warrior with a taiaha), "maid" (Maisie, a maid who throws knives), "archmage" (Meridius, an old archmage with a crystal staff), "buccaneer" (Silas, a buccaneer with flintlock pistols), "skald" (Einar, a Norse skald whose lyre casts songs), "abyssal" (Scylla, an octopus-bodied sea-witch who casts), "kraken" (Krakaur, a giant octopus), "snailknight" (Sir Limax, a lance from the saddle of a giant snail), "lizwitch" (Kooka, a lizardman witch who casts), "lizbandit" (Skarz, a lizardman bandit with two axes), "golem" (Korrum, a stone golem with huge fists), "skeleton" (Calaver, a skeleton with a rusted scimitar; Leech, Luna, Again), "skelarcher" (Ossia, a hooded skeleton archer; Leech), "skelrider" (Mortis, a skeleton with a scythe on a skeleton horse; Leech, Sever), "matador" (Esteban, estoque and muleta; Bravado, Sidestep), "poledancer" (Roxy, a chrome pole; Grace, All-Out), "prisoner" (Dutch, a ball and chain), "blowdart" (Itzel, a jungle hunter with a blowgun), "mamluk" (Baybars, a kilij and round shield on horseback), "muaythai" (Sombat, fists, knees and elbows), "rajput" (Vikram, khanda and dhal), "hashashin" (Hassan, a jambiya; Silencer), "vamphunter" (Gideon, a vampire hunter with a silver-tipped whip; Ward), "lionman" (Khamar, a lionman who bites), "treant" (Oakheart, a walking tree with gnarled fists; Sol, Regen), "hydra" (Hyrrax, a three-headed serpent; Leech, Rally, Regen, Echo), "zombie" (Barnaby, a zombie who fights bare-handed; Leech), "wyvern" (Vespix, a wyvern that bites, with a stinger tail), "gobtower" (Grib Grot, a goblin with a spear riding on another goblin; Echo), "urumi" (Nila, a kalari warrior with an urumi whip-sword), "mummy" (Amenkhet, a mummy who fights bare-handed; Reflect), "onmyoji" (Haruaki, an onmyoji who casts with paper talismans; Ward, Terra), "koboldshaman" (Yipzik, a kobold shaman with a crystal staff who casts), "faceless" (Nobody, a tall faceless stalker with long claws), "vandal" (Gunderic, a Vandal raider with a sling), "telekinetic" (Ezra, who flings the foe about with his mind), "mimic" (Lockjaw, a treasure chest with fangs), "slimey" (Pudlet, a very small slime), "outlaw" (Rennick, a hooded forest outlaw with a longbow), "spy" (Nashwick, a cloaked spy with a stiletto), "gobslinger" (Skab, a goblin with a sling), "highlander" (Duncan, kilt and claymore), "berserker" (Grimkel, bear pelt and two axes), "magitek" (Zelka, a magitek engineer with a crystal hand cannon), "mgolem" (MK-IX, a magitek golem with piston fists; Lock-In, Cancel), "khan" (Ulagai, a khan with a recurve bow from horseback), "centurion" (Varro, gladius and scutum), "jitte" (Heisuke, a constable with a jitte; Disarm, Parry), "elfmage" (Saelir, a high elf magitek swordsman with an energy blade; Ignis, Bravado, Disarm), "yamabushi" (Jogen, a mountain ascetic with a shakujo), "jaguar" (Yaotl, an Aztec jaguar warrior with a tepoztopilli), "dogsoldier" (Iron Hawk, a Cheyenne dog soldier with a gunstock war club), "dryad" (Xyris, a dryad with a thorn whip; Regen, Leech), "cossack" (Bohdan, a Cossack with a shashka), "magister" (Isariel, a high elf magister with a star grimoire), "spider" (Silkmaw, a giant spider), "ox" (Hornsby, an ox who fights with his horns), "gnomeng" (Fizzwick, a gnome engineer with a cannon and a claw on magitek arms), "sasquatch" (Mossback, a sasquatch with a tree for a club), "xiaolin" (Wei Long, a xiaolin monk with a bo staff), "drider" (Xylith, a woman from the waist up and a spider below, with a silk whip), "meteorhammer" (Shen Yue, two iron balls on one long cord), "nun" (Agnes, a nun with a pair of daggers; Miracle), "plainsrider" (Swift Elk, a Great Plains warrior with a feathered lance on a painted horse; Vantage), "spiderrider" (Nibgrub, a goblin with a fang-tipped spear on a giant spider), "skelpirate" (Saltbones, a skeleton pirate with a flintlock; Leech), "chirurgion" (Theodoric, a surgeon with a bone saw; Sol, Luna), "wuxia" (Yun Feng, a swordsman in white with a jian), "sphinx" (Neferis, a winged sphinx who fights with her claws; Triforce, Hex), "brigand" (Hakon, axe), "corsair" (Sable, cutlass and flintlock), "samurai" (Kaito,
## katana and quickdraw), "hero" (Corin) or "mix" (random every
## battle). E cycles it.
@export_enum("hero", "sword", "axe",  "axeman", "spear", "footman", "bow", "bowman", "staff", "bostaff", "mage", "horse", "horsesword", "horseaxe", "horsebow", "horsestaff", "camel", "drake", "pegasus", "armor", "rogue", "fencer", "witch", "dancer", "priest", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "bear", "polarbear", "assassin", "gryphon", "phantom", "elephant", "wolf", "direwolf", "viking", "brigand", "corsair", "dragon", "werewolf", "reaper", "psychic", "gladiator", "reindeer", "flail", "fishrider", "ninja", "minotaur", "jester", "harlequin", "pirate", "horsemage", "dragoon", "einherjar", "camelsword", "janissary", "musketeer", "nightlady", "lizard", "goblin", "bearrider", "crossbow", "bayonet", "martial", "gunslinger", "birdrider", "magigirl", "dmagigirl", "wolfrider", "bard", "inquisitor", "artificer", "merchant", "miko", "elder", "gnome", "birdarcher", "zulu", "mistress", "kunoichi", "sohei", "deepcaller", "plaguedoc", "witchhunter", "ringmaster", "yeti", "occultist", "monk", "gazer", "landsknecht", "cowboy", "adventurer", "kobold", "lord", "pharaoh", "exorcist", "horsesamurai", "druid", "immortal", "deathknight", "blacksmith", "farmer", "tiger", "wtiger", "judge", "slime", "demon", "imp", "succubus", "banshee", "acrobat", "clown", "slimegirl", "harpy", "angel", "fury", "valkyrie", "necromancer", "merman", "lamia", "samurai", "balrog", "centaur", "hussar", "hoplite", "executioner", "slinger", "amazon", "centauress", "caveman", "oni", "dullahan", "horseman", "kitsune", "gorgon", "siren", "mermaid", "basilisk", "cockatrice", "tengu", "alchemist", "gravedigger", "miner", "fallen", "eaglewarrior", "vampire", "minoknight", "horseknight", "demonlord", "saboteur", "maori", "maid", "archmage", "buccaneer", "skald", "abyssal", "kraken", "snailknight", "lizwitch", "lizbandit", "golem", "skeleton", "skelarcher", "skelrider", "matador", "poledancer", "prisoner", "blowdart", "mamluk", "muaythai", "rajput", "hashashin", "vamphunter", "lionman", "treant", "hydra", "zombie", "wyvern", "gobtower", "urumi", "mummy", "onmyoji", "koboldshaman", "faceless", "vandal", "telekinetic", "mimic", "slimey", "outlaw", "spy", "gobslinger", "highlander", "berserker", "magitek", "mgolem", "khan", "centurion", "jitte", "elfmage", "yamabushi", "jaguar", "dogsoldier", "dryad", "cossack", "magister", "spider", "ox", "gnomeng", "sasquatch", "xiaolin", "drider", "meteorhammer", "nun", "plainsrider", "spiderrider", "skelpirate", "chirurgion", "wuxia", "sphinx", "trex", "diver", "katar", "draugr", "opera", "flower", "paladin", "trooper", "agojie", "shotelai", "chasqui", "maasai", "taseti", "luchador", "sharktooth", "falxman", "hwarang", "nihang", "capoeirista", "scribe", "varangian", "tlingit", "praetorian", "woodelf", "seaelf", "lowelf", "darkelf", "fairy", "cyclops", "ogre", "hobgoblin", "fairylady", "orc", "jiangshi", "gnomemech", "wyrm", "troll", "caveelf", "holidayelf", "zebrarider", "fairyknight", "abomination", "orcarcher", "sheriff", "lumberjack", "knuckleduster", "hussite", "cataphract", "inuit", "henshin", "henshinpink", "mime", "frankenstein", "crab", "triceratops", "cerberus", "frosttroll", "sumo", "platokles", "jeetkunedo", "drunkenfist", "kungfu", "nunchaku", "monkeyking", "boxer", "bodyguard", "superhero", "kensei", "hookswords", "nuxia", "persianrogue", "kopesh", "gentleman", "keyblader", "kyoshi", "goblinrogue", "goblinduelist", "akuso", "halberdier", "swissguard", "templar", "secutor", "retiarius", "pharaonguard", "demigod", "amazonwarrior", "toysoldier", "goblinberserker", "gambler", "caveelfsentinel", "lowelfthief", "darkelfrogue", "seaelfwitch", "snowelf", "snowelfknight", "fireelf", "starelf", "greenelf", "yukionna", "fangtian", "tiefutu", "slinghorse", "flailhorse", "chariot", "centaurknight", "unicorn", "pegasusmage", "harrier", "tigerrider", "elkrider", "sledrider", "lizdrake", "demonrider", "tritonrider", "triton", "chukonu", "cangaceiro", "bandeirante", "hitman", "mafiadon", "detective", "astronaut", "alien", "magidrone", "boomerang", "satyr", "komuso", "maestro", "conch", "harpyharpist", "demonguitar", "bellydancer", "illusionist", "dominatrix", "gaucho", "philosopher", "strategist", "enlightened", "saci", "shaman", "orcshaman", "medium", "ifrit", "nereid", "pyriad", "nymph", "ghost", "poltergeist", "genie", "ghoul", "giantghoul", "ghoulpoderio", "ghoullorde", "lich", "scarecrow", "cupid", "harpyknight", "garuda", "owly", "owlysamurai", "apis", "gargoyle", "giantbat", "eagle", "phoenix", "giantrat", "shark", "mammoth", "giantscorpion", "lion", "killerrabbit", "rhino", "hippo", "boar", "jellyfish", "manticore", "kangaroo", "kyubi", "tanuki", "nekomata", "wildborn", "pigman", "moleman", "saurian", "saurianf", "reptilian", "leprechaun", "gnomewitch", "kaiju", "tarrasque", "sandworm", "dracolich", "behemoth", "fiend", "hekatonkheir", "asura", "wargod", "boogieman", "doppelganger", "slimeshifter", "mushroom", "ikkoikki", "onnabugeisha", "terracotta", "princess", "stratioti", "ghostmage", "prophet", "standuser", "fireworker", "magitekknight", "lindworm", "hellbound", "kasaobake", "eldritch", "serialkiller", "enigma", "giantboomerang", "sludge", "chainsawelf", "hylian", "apparition", "barbarian", "painter", "warden", "saint", "fisherman", "gnoll", "stegosaur", "imposter", "ankylosaur", "cactus", "mandrake", "seaserpent", "giantfrog", "chimera", "bugbear", "knight", "squire", "spellsword", "runeknight", "ranger", "hunter", "trapper", "thief", "scissor", "chef", "seamstress", "ronin", "pikeman", "flagbearer", "sniper", "sidekick", "longbowman", "delinquent", "willowisp", "wraith", "specter", "shinigami", "pureone", "revenant", "wight", "skelknight", "darkmage", "warlock", "sorcerer", "wizard", "mathemagician", "sylph", "sprite", "snowman", "icelady", "livingmirror", "mirrorknight", "mirrorslime", "thespian", "disguisemaster", "mix") var enemy_class := "mix"
static var enemy_override := ""
const CLASSES := ["hero", "sword", "axe", "axeman", "spear", "footman", "bow", "bowman", "staff", "bostaff", "mage", "horse", "horsesword", "horseaxe", "horsebow", "horsestaff", "camel", "drake", "pegasus", "armor", "rogue", "fencer", "witch", "dancer", "priest", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "bear", "polarbear", "assassin", "gryphon", "phantom", "elephant", "wolf", "direwolf", "viking", "brigand", "corsair", "dragon", "werewolf", "reaper", "psychic", "gladiator", "reindeer", "flail", "fishrider", "ninja", "minotaur", "jester", "harlequin", "pirate", "horsemage", "dragoon", "einherjar", "camelsword", "janissary", "musketeer", "nightlady", "lizard", "goblin", "bearrider", "crossbow", "bayonet", "martial", "gunslinger", "birdrider", "magigirl", "dmagigirl", "wolfrider", "bard", "inquisitor", "artificer", "merchant", "miko", "elder", "gnome", "birdarcher", "zulu", "mistress", "kunoichi", "sohei", "deepcaller", "plaguedoc", "witchhunter", "ringmaster", "yeti", "occultist", "monk", "gazer", "landsknecht", "cowboy", "adventurer", "kobold", "lord", "pharaoh", "exorcist", "horsesamurai", "druid", "immortal", "deathknight", "blacksmith", "farmer", "tiger", "wtiger", "judge", "slime", "demon", "imp", "succubus", "banshee", "acrobat", "clown", "slimegirl", "harpy", "angel", "fury", "valkyrie", "necromancer", "merman", "lamia", "samurai", "balrog", "centaur", "hussar", "hoplite", "executioner", "slinger", "amazon", "centauress", "caveman", "oni", "dullahan", "horseman", "kitsune", "gorgon", "siren", "mermaid", "basilisk", "cockatrice", "tengu", "alchemist", "gravedigger", "miner", "fallen", "eaglewarrior", "vampire", "minoknight", "horseknight", "demonlord", "saboteur", "maori", "maid", "archmage", "buccaneer", "skald", "abyssal", "kraken", "snailknight", "lizwitch", "lizbandit", "golem", "skeleton", "skelarcher", "skelrider", "matador", "poledancer", "prisoner", "blowdart", "mamluk", "muaythai", "rajput", "hashashin", "vamphunter", "lionman", "treant", "hydra", "zombie", "wyvern", "gobtower", "urumi", "mummy", "onmyoji", "koboldshaman", "faceless", "vandal", "telekinetic", "mimic", "slimey", "outlaw", "spy", "gobslinger", "highlander", "berserker", "magitek", "mgolem", "khan", "centurion", "jitte", "elfmage", "yamabushi", "jaguar", "dogsoldier", "dryad", "cossack", "magister", "spider", "ox", "gnomeng", "sasquatch", "xiaolin", "drider", "meteorhammer", "nun", "plainsrider", "spiderrider", "skelpirate", "chirurgion", "wuxia", "sphinx", "trex", "diver", "katar", "draugr", "opera", "flower", "paladin", "trooper", "agojie", "shotelai", "chasqui", "maasai", "taseti", "luchador", "sharktooth", "falxman", "hwarang", "nihang", "capoeirista", "scribe", "varangian", "tlingit", "praetorian", "woodelf", "seaelf", "lowelf", "darkelf", "fairy", "cyclops", "ogre", "hobgoblin", "fairylady", "orc", "jiangshi", "gnomemech", "wyrm", "troll", "caveelf", "holidayelf", "zebrarider", "fairyknight", "abomination", "orcarcher", "sheriff", "lumberjack", "knuckleduster", "hussite", "cataphract", "inuit", "henshin", "henshinpink", "mime", "frankenstein", "crab", "triceratops", "cerberus", "frosttroll", "sumo", "platokles", "jeetkunedo", "drunkenfist", "kungfu", "nunchaku", "monkeyking", "boxer", "bodyguard", "superhero", "kensei", "hookswords", "nuxia", "persianrogue", "kopesh", "gentleman", "keyblader", "kyoshi", "goblinrogue", "goblinduelist", "akuso", "halberdier", "swissguard", "templar", "secutor", "retiarius", "pharaonguard", "demigod", "amazonwarrior", "toysoldier", "goblinberserker", "gambler", "caveelfsentinel", "lowelfthief", "darkelfrogue", "seaelfwitch", "snowelf", "snowelfknight", "fireelf", "starelf", "greenelf", "yukionna", "fangtian", "tiefutu", "slinghorse", "flailhorse", "chariot", "centaurknight", "unicorn", "pegasusmage", "harrier", "tigerrider", "elkrider", "sledrider", "lizdrake", "demonrider", "tritonrider", "triton", "chukonu", "cangaceiro", "bandeirante", "hitman", "mafiadon", "detective", "astronaut", "alien", "magidrone", "boomerang", "satyr", "komuso", "maestro", "conch", "harpyharpist", "demonguitar", "bellydancer", "illusionist", "dominatrix", "gaucho", "philosopher", "strategist", "enlightened", "saci", "shaman", "orcshaman", "medium", "ifrit", "nereid", "pyriad", "nymph", "ghost", "poltergeist", "genie", "ghoul", "giantghoul", "ghoulpoderio", "ghoullorde", "lich", "scarecrow", "cupid", "harpyknight", "garuda", "owly", "owlysamurai", "apis", "gargoyle", "giantbat", "eagle", "phoenix", "giantrat", "shark", "mammoth", "giantscorpion", "lion", "killerrabbit", "rhino", "hippo", "boar", "jellyfish", "manticore", "kangaroo", "kyubi", "tanuki", "nekomata", "wildborn", "pigman", "moleman", "saurian", "saurianf", "reptilian", "leprechaun", "gnomewitch", "kaiju", "tarrasque", "sandworm", "dracolich", "behemoth", "fiend", "hekatonkheir", "asura", "wargod", "boogieman", "doppelganger", "slimeshifter", "mushroom", "ikkoikki", "onnabugeisha", "terracotta", "princess", "stratioti", "ghostmage", "prophet", "standuser", "fireworker", "magitekknight", "lindworm", "hellbound", "kasaobake", "eldritch", "serialkiller", "enigma", "giantboomerang", "sludge", "chainsawelf", "hylian", "apparition", "barbarian", "painter", "warden", "saint", "fisherman", "gnoll", "stegosaur", "imposter", "ankylosaur", "cactus", "mandrake", "seaserpent", "giantfrog", "chimera", "bugbear", "knight", "squire", "spellsword", "runeknight", "ranger", "hunter", "trapper", "thief", "scissor", "chef", "seamstress", "ronin", "pikeman", "flagbearer", "sniper", "sidekick", "longbowman", "delinquent", "willowisp", "wraith", "specter", "shinigami", "pureone", "revenant", "wight", "skelknight", "darkmage", "warlock", "sorcerer", "wizard", "mathemagician", "sylph", "sprite", "snowman", "icelady", "livingmirror", "mirrorknight", "mirrorslime", "thespian", "disguisemaster"]
## What E and P cycle through: every class, then "mix". The two @export_enum
## lists must match it word for word (Godot needs them written out); battle.gd
## checks that at startup in debug builds.
static var CLASS_MODES: Array = CLASSES + ["mix"]  # a var only because GDScript cannot add const arrays
## Attacks of the newer characters, by class id, checked before the older chains in
## exchange(), run_scene(), anim_melee(), anim_ranged(), _close_in() and _dodge(). "far" and "close" name the
## melee criticals (in crits.gd) and the _title keys their captions. The rest is optional:
##   "open_far": true: scene 3 opens with the far critical (for melee fighters)
##   "melee", "ranged": the basic attacks, func(a, d, outcome), if not the weapon type's own
##   "close_only": true: has nothing to throw, and always closes in
##   "rear": true: strikes rump-first (a tail) and stays turned away; _face() leaves it so while the foe is in reach
##   "close_in": the run-up to a blow, func(a, x), in place of running to x
##   "dodge": the dodge, func(d, away), in place of the backstep
##   "silencer": a Silencer kill of their own, func(a, d), in place of anim_silencer()
##   "detonate", "abscond": a Detonate or Abscond of their own (see anim_detonate()/anim_abscond())
##   "block": pose extras over "ready" for when Aegis, Absorb or Reflect takes a blow (a shield raised)
## A "bow" or "magitek" user with a "ranged" attack gets its criticals through it too:
## exchange() plays the charge-up, then calls it with outcome "crit", and it hands over
## to "far" or "close" (see _ranged_crit() in crits.gd).
const CRITS := {
	"sumo": {"far": "anim_tachiai", "close": "anim_out_of_the_ring",
		"far_title": "3 FAR SUMO CRITICAL - TACHIAI", "close_title": "4 CLOSE SUMO CRITICAL - OUT OF THE RING",
		"open_far": true, "melee": "_martial_strike", "close_only": true},
	"platokles": {"far": "anim_ideal_fist", "close": "anim_socratic_method",
		"far_title": "3 FAR PANKRATIAST CRITICAL - THE IDEAL FIST", "close_title": "4 CLOSE PANKRATIAST CRITICAL - SOCRATIC METHOD",
		"open_far": true, "melee": "_martial_strike", "close_only": true},
	"jeetkunedo": {"far": "anim_be_water", "close": "anim_one_inch_punch",
		"far_title": "3 FAR JEET KUNE DO CRITICAL - BE WATER", "close_title": "4 CLOSE JEET KUNE DO CRITICAL - ONE INCH PUNCH",
		"open_far": true, "melee": "_martial_strike", "close_only": true},
	"drunkenfist": {"far": "anim_one_for_the_road", "close": "anim_last_orders",
		"far_title": "3 FAR DRUNKEN MASTER CRITICAL - ONE FOR THE ROAD", "close_title": "4 CLOSE DRUNKEN MASTER CRITICAL - LAST ORDERS",
		"open_far": true, "melee": "_martial_strike", "ranged": "_gourd_toss"},
	"kungfu": {"far": "anim_whirlwind_legs", "close": "anim_five_points",
		"far_title": "3 FAR KUNG FU CRITICAL - WHIRLWIND LEGS", "close_title": "4 CLOSE KUNG FU CRITICAL - FIVE POINTS",
		"open_far": true, "melee": "_martial_strike", "ranged": "_ki_blast"},
	"nunchaku": {"far": "anim_hurricane", "close": "anim_chain_reaction",
		"far_title": "3 FAR NUNCHAKU CRITICAL - HURRICANE", "close_title": "4 CLOSE NUNCHAKU CRITICAL - CHAIN REACTION",
		"open_far": true, "close_only": true},
	"monkeyking": {"far": "anim_pillar_of_the_sea", "close": "anim_thousand_hairs",
		"far_title": "3 FAR MONKEY KING CRITICAL - PILLAR OF THE SEA", "close_title": "4 CLOSE MONKEY KING CRITICAL - A THOUSAND HAIRS",
		"open_far": true, "ranged": "_staff_reach"},
	"boxer": {"far": "anim_gazelle_hook", "close": "anim_figure_eight",
		"far_title": "3 FAR BOXER CRITICAL - GAZELLE HOOK", "close_title": "4 CLOSE BOXER CRITICAL - FIGURE EIGHT",
		"open_far": true, "melee": "_martial_strike", "close_only": true},
	"bodyguard": {"far": "anim_get_down", "close": "anim_shown_the_door",
		"far_title": "3 FAR BODYGUARD CRITICAL - GET DOWN", "close_title": "4 CLOSE BODYGUARD CRITICAL - SHOWN THE DOOR",
		"open_far": true, "melee": "_martial_strike", "close_only": true},
	"superhero": {"far": "anim_up_and_away", "close": "anim_kapow",
		"far_title": "3 FAR SUPERHERO CRITICAL - UP AND AWAY", "close_title": "4 CLOSE SUPERHERO CRITICAL - KAPOW",
		"open_far": true, "melee": "_martial_strike", "ranged": "_eye_beams"},
	"kensei": {"far": "anim_five_steps", "close": "anim_moon_in_the_water",
		"far_title": "3 FAR KENSEI CRITICAL - FIVE STEPS", "close_title": "4 CLOSE KENSEI CRITICAL - MOON IN THE WATER",
		"open_far": true, "close_in": "_vanish_in", "dodge": "_vanish_dodge"},
	"hookswords": {"far": "anim_linked_hooks", "close": "anim_open_the_gate",
		"far_title": "3 FAR HOOK SWORDS CRITICAL - LINKED HOOKS", "close_title": "4 CLOSE HOOK SWORDS CRITICAL - OPEN THE GATE",
		"open_far": true},
	"nuxia": {"far": "anim_cloud_stair", "close": "anim_through_the_veil",
		"far_title": "3 FAR NUXIA CRITICAL - THE CLOUD STAIR", "close_title": "4 CLOSE NUXIA CRITICAL - THROUGH THE VEIL",
		"open_far": true},
	"persianrogue": {"far": "anim_flying_carpet", "close": "anim_over_and_under",
		"far_title": "3 FAR PERSIAN ROGUE CRITICAL - FLYING CARPET", "close_title": "4 CLOSE PERSIAN ROGUE CRITICAL - OVER AND UNDER",
		"open_far": true},
	"kopesh": {"far": "anim_out_of_the_sun", "close": "anim_smite",
		"far_title": "3 FAR KHOPESH CRITICAL - OUT OF THE SUN", "close_title": "4 CLOSE KHOPESH CRITICAL - SMITE",
		"open_far": true},
	"gentleman": {"far": "anim_after_you", "close": "anim_mind_your_manners",
		"far_title": "3 FAR GENTLEMAN CRITICAL - AFTER YOU", "close_title": "4 CLOSE GENTLEMAN CRITICAL - MIND YOUR MANNERS",
		"open_far": true, "ranged": "_hat_toss"},
	"keyblader": {"far": "anim_unlock", "close": "anim_both_keys",
		"far_title": "3 FAR KEYBLADER CRITICAL - UNLOCK", "close_title": "4 CLOSE KEYBLADER CRITICAL - BOTH KEYS",
		"open_far": true, "ranged": "_key_toss"},
	"kyoshi": {"far": "anim_crosswind", "close": "anim_your_own_weight",
		"far_title": "3 FAR KYOSHI WARRIOR CRITICAL - CROSSWIND", "close_title": "4 CLOSE KYOSHI WARRIOR CRITICAL - YOUR OWN WEIGHT",
		"open_far": true, "ranged": "_fan_toss"},
	"goblinrogue": {"far": "anim_barrel_run", "close": "anim_cut_down_to_size",
		"far_title": "3 FAR GOBLIN ROGUE CRITICAL - BARREL RUN", "close_title": "4 CLOSE GOBLIN ROGUE CRITICAL - CUT DOWN TO SIZE",
		"open_far": true},
	"goblinduelist": {"far": "anim_hold_my_hat", "close": "anim_signed_in_steel",
		"far_title": "3 FAR GOBLIN DUELIST CRITICAL - HOLD MY HAT", "close_title": "4 CLOSE GOBLIN DUELIST CRITICAL - SIGNED IN STEEL",
		"open_far": true},
	"akuso": {"far": "anim_seven_tools", "close": "anim_many_hands",
		"far_title": "3 FAR AKUSO CRITICAL - SEVEN TOOLS", "close_title": "4 CLOSE AKUSO CRITICAL - MANY HANDS",
		"open_far": true, "ranged": "_tool_toss"},
	"halberdier": {"far": "anim_dragged_edge", "close": "anim_all_three_ends",
		"far_title": "3 FAR HALBERDIER CRITICAL - DRAGGED EDGE", "close_title": "4 CLOSE HALBERDIER CRITICAL - ALL THREE ENDS",
		"open_far": true},
	"swissguard": {"far": "anim_push_of_pike", "close": "anim_three_colours",
		"far_title": "3 FAR SWISS GUARD CRITICAL - PUSH OF PIKE", "close_title": "4 CLOSE SWISS GUARD CRITICAL - THREE COLOURS",
		"open_far": true},
	"templar": {"far": "anim_brothers_in_arms", "close": "anim_sign_of_the_cross",
		"far_title": "3 FAR TEMPLAR CRITICAL - BROTHERS IN ARMS", "close_title": "4 CLOSE TEMPLAR CRITICAL - SIGN OF THE CROSS",
		"open_far": true},
	"secutor": {"far": "anim_the_chaser", "close": "anim_thumbs_down",
		"far_title": "3 FAR SECUTOR CRITICAL - THE CHASER", "close_title": "4 CLOSE SECUTOR CRITICAL - THUMBS DOWN",
		"open_far": true},
	"retiarius": {"far": "anim_cast_the_net", "close": "anim_catch_of_the_day",
		"far_title": "3 FAR RETIARIUS CRITICAL - CAST THE NET", "close_title": "4 CLOSE RETIARIUS CRITICAL - CATCH OF THE DAY",
		"open_far": true, "ranged": "_net_toss"},
	"pharaonguard": {"far": "anim_weighing_of_the_heart", "close": "anim_obelisk",
		"far_title": "3 FAR PHARAONIC GUARD CRITICAL - WEIGHING OF THE HEART", "close_title": "4 CLOSE PHARAONIC GUARD CRITICAL - OBELISK",
		"open_far": true},
	"demigod": {"far": "anim_son_of_thunder", "close": "anim_thirteenth_labor",
		"far_title": "3 FAR DEMIGOD CRITICAL - SON OF THUNDER", "close_title": "4 CLOSE DEMIGOD CRITICAL - THIRTEENTH LABOR",
		"open_far": true, "ranged": "_club_toss"},
	"amazonwarrior": {"far": "anim_springboard", "close": "anim_both_edges",
		"far_title": "3 FAR AMAZON CRITICAL - SPRINGBOARD", "close_title": "4 CLOSE AMAZON CRITICAL - BOTH EDGES",
		"open_far": true},
	"toysoldier": {"far": "anim_wound_too_tight", "close": "anim_jack_in_the_box",
		"far_title": "3 FAR TOY SOLDIER CRITICAL - WOUND TOO TIGHT", "close_title": "4 CLOSE TOY SOLDIER CRITICAL - JACK IN THE BOX",
		"open_far": true, "ranged": "_pop_gun", "close_in": "_toy_march", "detonate": "anim_overwound"},
	"goblinberserker": {"far": "anim_axe_first", "close": "anim_stuck_fast",
		"far_title": "3 FAR GOBLIN BERSERKER CRITICAL - AXE FIRST", "close_title": "4 CLOSE GOBLIN BERSERKER CRITICAL - STUCK FAST",
		"open_far": true, "ranged": "_bigaxe_toss"},
	"gambler": {"far": "anim_boxcars", "close": "anim_royal_flush",
		"far_title": "3 FAR GAMBLER CRITICAL - BOXCARS", "close_title": "4 CLOSE GAMBLER CRITICAL - ROYAL FLUSH",
		"open_far": true, "ranged": "_deal"},
	"caveelfsentinel": {"far": "anim_rolling_stone", "close": "anim_nowhere_to_go",
		"far_title": "3 FAR CAVE ELF SENTINEL CRITICAL - ROLLING STONE", "close_title": "4 CLOSE CAVE ELF SENTINEL CRITICAL - NOWHERE TO GO",
		"open_far": true},
	"lowelfthief": {"far": "anim_hook_line_and_sinker", "close": "anim_shakedown",
		"far_title": "3 FAR LOW ELF THIEF CRITICAL - HOOK LINE AND SINKER", "close_title": "4 CLOSE LOW ELF THIEF CRITICAL - SHAKEDOWN",
		"open_far": true},
	"darkelfrogue": {"far": "anim_cast_a_shadow", "close": "anim_into_my_parlour",
		"far_title": "3 FAR DARK ELF ROGUE CRITICAL - CAST A SHADOW", "close_title": "4 CLOSE DARK ELF ROGUE CRITICAL - INTO MY PARLOUR",
		"open_far": true},
	"snowelfknight": {"far": "anim_the_frozen_road", "close": "anim_white_weight",
		"far_title": "3 FAR SNOW ELF KNIGHT CRITICAL - THE FROZEN ROAD", "close_title": "4 CLOSE SNOW ELF KNIGHT CRITICAL - WHITE WEIGHT",
		"open_far": true},
	"fireelf": {"far": "anim_dance_of_sparks", "close": "anim_the_burning_knot",
		"far_title": "3 FAR FIRE ELF CRITICAL - DANCE OF SPARKS", "close_title": "4 CLOSE FIRE ELF CRITICAL - THE BURNING KNOT",
		"open_far": true},
	"fangtian": {"far": "anim_unmatched_rider", "close": "anim_crescent_hook",
		"far_title": "3 FAR HALBERD WARLORD CRITICAL - UNMATCHED RIDER", "close_title": "4 CLOSE HALBERD WARLORD CRITICAL - CRESCENT HOOK",
		"open_far": true},
	"tiefutu": {"far": "anim_iron_tide", "close": "anim_pagoda_falls",
		"far_title": "3 FAR IRON PAGODA CRITICAL - IRON TIDE", "close_title": "4 CLOSE IRON PAGODA CRITICAL - THE PAGODA FALLS",
		"open_far": true, "close_only": true},
	"flailhorse": {"far": "anim_wrecking_ball", "close": "anim_round_the_head",
		"far_title": "3 FAR FLAIL RIDER CRITICAL - WRECKING BALL", "close_title": "4 CLOSE FLAIL RIDER CRITICAL - ROUND THE HEAD",
		"open_far": true},
	"chariot": {"far": "anim_scythe_run", "close": "anim_rearing_team",
		"far_title": "3 FAR CHARIOTEER CRITICAL - SCYTHE RUN", "close_title": "4 CLOSE CHARIOTEER CRITICAL - REARING TEAM",
		"open_far": true},
	"centaurknight": {"far": "anim_thunder_hooves", "close": "anim_shield_and_hammer",
		"far_title": "3 FAR CENTAUR KNIGHT CRITICAL - THUNDER HOOVES", "close_title": "4 CLOSE CENTAUR KNIGHT CRITICAL - SHIELD AND HAMMER",
		"open_far": true, "close_only": true},
	"tigerrider": {"far": "anim_tiger_leap", "close": "anim_claw_and_crescent",
		"far_title": "3 FAR TIGER RIDER CRITICAL - TIGER LEAP", "close_title": "4 CLOSE TIGER RIDER CRITICAL - CLAW AND CRESCENT",
		"open_far": true},
	"elkrider": {"far": "anim_wild_hunt", "close": "anim_rear_and_rake",
		"far_title": "3 FAR ELK RIDER CRITICAL - THE WILD HUNT", "close_title": "4 CLOSE ELK RIDER CRITICAL - REAR AND RAKE",
		"open_far": true, "close_only": true},
	"sledrider": {"far": "anim_sleigh_ride", "close": "anim_sled_delivery",
		"far_title": "3 FAR SLED RIDER CRITICAL - SLEIGH RIDE", "close_title": "4 CLOSE SLED RIDER CRITICAL - SPECIAL DELIVERY",
		"open_far": true, "close_only": true},
	"lizdrake": {"far": "anim_raptor_leap", "close": "anim_twin_jaws",
		"far_title": "3 FAR LIZARDMAN RIDER CRITICAL - RAPTOR LEAP", "close_title": "4 CLOSE LIZARDMAN RIDER CRITICAL - TWIN JAWS",
		"open_far": true},
	"demonrider": {"far": "anim_nightmare_dive", "close": "anim_hellfire_cleave",
		"far_title": "3 FAR DEMON RIDER CRITICAL - NIGHTMARE DIVE", "close_title": "4 CLOSE DEMON RIDER CRITICAL - HELLFIRE CLEAVE",
		"open_far": true},
	"tritonrider": {"far": "anim_feeding_frenzy", "close": "anim_jaws_of_the_deep", "melee": "_piranha_bite",
		"far_title": "3 FAR TRITON FISH RIDER CRITICAL - FEEDING FRENZY", "close_title": "4 CLOSE TRITON FISH RIDER CRITICAL - JAWS OF THE DEEP",
		"open_far": true, "close_only": true},
	"triton": {"far": "anim_harpoon_and_line", "close": "anim_breaker",
		"far_title": "3 FAR TRITON CRITICAL - HARPOON AND LINE", "close_title": "4 CLOSE TRITON CRITICAL - BREAKER",
		"open_far": true},
	"komuso": {"far": "anim_empty_bell", "close": "anim_root_end", "ranged": "_b8_cast",
		"far_title": "3 FAR KOMUSO CRITICAL - EMPTY BELL", "close_title": "4 CLOSE KOMUSO CRITICAL - ROOT END"},
	"maestro": {"far": "anim_fortissimo", "close": "anim_cut_off", "ranged": "_b8_cast",
		"far_title": "3 FAR MAESTRO CRITICAL - FORTISSIMO", "close_title": "4 CLOSE MAESTRO CRITICAL - CUT-OFF"},
	"conch": {"far": "anim_conch_call", "close": "anim_undertow", "ranged": "_b8_cast",
		"far_title": "3 FAR CONCH CALLER CRITICAL - CALL OF THE DEEP", "close_title": "4 CLOSE CONCH CALLER CRITICAL - UNDERTOW"},
	"harpyharpist": {"far": "anim_feather_glissando", "close": "anim_talon_arpeggio", "ranged": "_b8_cast",
		"far_title": "3 FAR HARPY HARPIST CRITICAL - FEATHER GLISSANDO", "close_title": "4 CLOSE HARPY HARPIST CRITICAL - TALON ARPEGGIO"},
	"demonguitar": {"far": "anim_wall_of_sound", "close": "anim_smash_the_stage", "ranged": "_b8_cast",
		"far_title": "3 FAR DEMON GUITARIST CRITICAL - WALL OF SOUND", "close_title": "4 CLOSE DEMON GUITARIST CRITICAL - SMASH THE STAGE"},
	"bellydancer": {"far": "anim_desert_whirl", "close": "anim_seven_veils", "ranged": "_b8_cast",
		"far_title": "3 FAR BELLY DANCER CRITICAL - DESERT WHIRL", "close_title": "4 CLOSE BELLY DANCER CRITICAL - SEVEN VEILS"},
	"illusionist": {"far": "anim_vanishing_act", "close": "anim_card_spring", "ranged": "_b8_cast", "dodge": "_vanish_dodge",
		"far_title": "3 FAR ILLUSIONIST CRITICAL - VANISHING ACT", "close_title": "4 CLOSE ILLUSIONIST CRITICAL - CARD SPRING"},
	"dominatrix": {"far": "anim_on_your_knees", "close": "anim_stiletto",
		"far_title": "3 FAR DOMINATRIX CRITICAL - ON YOUR KNEES", "close_title": "4 CLOSE DOMINATRIX CRITICAL - STILETTO",
		"open_far": true},
	"gaucho": {"far": "anim_boleadoras", "close": "anim_facon",
		"far_title": "3 FAR GAUCHO CRITICAL - BOLEADORAS", "close_title": "4 CLOSE GAUCHO CRITICAL - FACON",
		"open_far": true},
	"philosopher": {"far": "anim_golden_ratio", "close": "anim_qed", "ranged": "_b9_cast",
		"far_title": "3 FAR PHILOSOPHER CRITICAL - GOLDEN RATIO", "close_title": "4 CLOSE PHILOSOPHER CRITICAL - Q.E.D."},
	"strategist": {"far": "anim_east_wind", "close": "anim_eight_trigrams", "ranged": "_b9_cast",
		"far_title": "3 FAR SCHOLAR GENERAL CRITICAL - EAST WIND", "close_title": "4 CLOSE SCHOLAR GENERAL CRITICAL - EIGHT TRIGRAMS"},
	"enlightened": {"far": "anim_thousand_hands", "close": "anim_lotus_seal", "ranged": "_b9_cast",
		"far_title": "3 FAR ENLIGHTENED ONE CRITICAL - THOUSAND HANDS", "close_title": "4 CLOSE ENLIGHTENED ONE CRITICAL - LOTUS SEAL"},
	"saci": {"far": "anim_redemoinho", "close": "anim_cachimbo", "ranged": "_b9_cast",
		"far_title": "3 FAR SACI CRITICAL - REDEMOINHO", "close_title": "4 CLOSE SACI CRITICAL - CACHIMBO"},
	"shaman": {"far": "anim_spirit_wolf", "close": "anim_bear_spirit", "ranged": "_b9_cast",
		"far_title": "3 FAR SHAMAN CRITICAL - SPIRIT WOLF", "close_title": "4 CLOSE SHAMAN CRITICAL - BEAR SPIRIT"},
	"orcshaman": {"far": "anim_green_lightning", "close": "anim_skull_bite", "ranged": "_b9_cast",
		"far_title": "3 FAR ORC SHAMAN CRITICAL - GREEN LIGHTNING", "close_title": "4 CLOSE ORC SHAMAN CRITICAL - SKULL BITE"},
	"medium": {"far": "anim_seance", "close": "anim_crystal_gaze", "ranged": "_b9_cast",
		"far_title": "3 FAR MEDIUM CRITICAL - SEANCE", "close_title": "4 CLOSE MEDIUM CRITICAL - CRYSTAL GAZE"},
	"ifrit": {"far": "anim_inferno_pillar", "close": "anim_flame_scimitar", "ranged": "_b9_cast",
		"far_title": "3 FAR IFRIT CRITICAL - PILLAR OF FIRE", "close_title": "4 CLOSE IFRIT CRITICAL - FLAME SCIMITAR"},
	"nereid": {"far": "anim_tidal_wave", "close": "anim_sea_tresses", "ranged": "_b9_cast",
		"far_title": "3 FAR NEREID CRITICAL - TIDAL WAVE", "close_title": "4 CLOSE NEREID CRITICAL - SEA TRESSES"},
	"pyriad": {"far": "anim_wildfire_lash", "close": "anim_blown_kiss", "ranged": "_b9_cast",
		"far_title": "3 FAR PYRIAD CRITICAL - WILDFIRE LASH", "close_title": "4 CLOSE PYRIAD CRITICAL - BLOWN KISS"},
	"nymph": {"far": "anim_overgrowth", "close": "anim_bramble_lash", "ranged": "_b9_cast",
		"far_title": "3 FAR NYMPH CRITICAL - OVERGROWTH", "close_title": "4 CLOSE NYMPH CRITICAL - BRAMBLE LASH"},
	"giantrat": {"far": "anim_plague_swarm", "close": "anim_gnaw", "melee": "_b12_strike",
		"far_title": "3 FAR GIANT RAT CRITICAL - PLAGUE SWARM", "close_title": "4 CLOSE GIANT RAT CRITICAL - GNAW",
		"open_far": true, "close_only": true},
	"shark": {"far": "anim_blood_in_the_water", "close": "anim_death_roll", "melee": "_b12_strike",
		"far_title": "3 FAR SHARK CRITICAL - BLOOD IN THE WATER", "close_title": "4 CLOSE SHARK CRITICAL - DEATH ROLL",
		"open_far": true, "close_only": true},
	"mammoth": {"far": "anim_stampede", "close": "anim_tusk_heave", "melee": "_b12_strike",
		"far_title": "3 FAR MAMMOTH CRITICAL - STAMPEDE", "close_title": "4 CLOSE MAMMOTH CRITICAL - TUSK HEAVE",
		"open_far": true, "close_only": true},
	"giantscorpion": {"far": "anim_burrow_strike", "close": "anim_pincer_and_sting", "melee": "_b12_strike",
		"far_title": "3 FAR GIANT SCORPION CRITICAL - BURROW STRIKE", "close_title": "4 CLOSE GIANT SCORPION CRITICAL - PINCER AND STING",
		"open_far": true, "close_only": true},
	"lion": {"far": "anim_kings_roar", "close": "anim_maul", "melee": "_b12_strike",
		"far_title": "3 FAR LION CRITICAL - KING'S ROAR", "close_title": "4 CLOSE LION CRITICAL - MAUL",
		"open_far": true, "close_only": true},
	"killerrabbit": {"far": "anim_leap_of_death", "close": "anim_frenzy", "melee": "_b12_strike", "close_in": "_b12_hop_in",
		"far_title": "3 FAR KILLER RABBIT CRITICAL - LEAP OF DEATH", "close_title": "4 CLOSE KILLER RABBIT CRITICAL - FRENZY",
		"open_far": true, "close_only": true},
	"rhino": {"far": "anim_living_ram", "close": "anim_horn_hook", "melee": "_b12_strike",
		"far_title": "3 FAR RHINO CRITICAL - LIVING RAM", "close_title": "4 CLOSE RHINO CRITICAL - HORN HOOK",
		"open_far": true, "close_only": true},
	"hippo": {"far": "anim_river_surge", "close": "anim_crushing_yawn", "melee": "_b12_strike",
		"far_title": "3 FAR HIPPO CRITICAL - RIVER SURGE", "close_title": "4 CLOSE HIPPO CRITICAL - CRUSHING YAWN",
		"open_far": true, "close_only": true},
	"boar": {"far": "anim_bristling_charge", "close": "anim_tusk_flurry", "melee": "_b12_strike",
		"far_title": "3 FAR BOAR CRITICAL - BRISTLING CHARGE", "close_title": "4 CLOSE BOAR CRITICAL - TUSK FLURRY",
		"open_far": true, "close_only": true},
	"jellyfish": {"far": "anim_living_current", "close": "anim_stinging_bloom", "melee": "_b12_strike",
		"far_title": "3 FAR GIANT JELLYFISH CRITICAL - LIVING CURRENT", "close_title": "4 CLOSE GIANT JELLYFISH CRITICAL - STINGING BLOOM",
		"open_far": true, "close_only": true},
	"manticore": {"far": "anim_stinger_volley", "close": "anim_venom_pounce", "melee": "_b12_strike",
		"far_title": "3 FAR MANTICORE CRITICAL - STINGER VOLLEY", "close_title": "4 CLOSE MANTICORE CRITICAL - VENOM POUNCE",
		"open_far": true, "close_only": true},
	"kangaroo": {"far": "anim_bounding_blitz", "close": "anim_one_two_kick", "melee": "_b12_strike", "close_in": "_b12_hop_in",
		"far_title": "3 FAR KANGAROO CRITICAL - BOUNDING BLITZ", "close_title": "4 CLOSE KANGAROO CRITICAL - ONE-TWO KICK",
		"open_far": true, "close_only": true},
	"kyubi": {"far": "anim_ninefold_flame", "close": "anim_foxfire_pillar", "ranged": "_b13_cast", "dodge": "_fox_dodge",
		"far_title": "3 FAR KYUBI CRITICAL - NINEFOLD FLAME", "close_title": "4 CLOSE KYUBI CRITICAL - FOXFIRE PILLAR"},
	"tanuki": {"far": "anim_statue_drop", "close": "anim_belly_drum", "melee": "_b12_strike", "dodge": "_b13_leaf_dodge",
		"far_title": "3 FAR TANUKI CRITICAL - STATUE DROP", "close_title": "4 CLOSE TANUKI CRITICAL - BELLY DRUM",
		"open_far": true, "close_only": true},
	"nekomata": {"far": "anim_puppet_dance", "close": "anim_shoulder_bite", "melee": "_b12_strike", "dodge": "_fox_dodge",
		"far_title": "3 FAR NEKOMATA CRITICAL - PUPPET DANCE", "close_title": "4 CLOSE NEKOMATA CRITICAL - SHOULDER BITE",
		"open_far": true, "close_only": true},
	"wildborn": {"far": "anim_wolf_within", "close": "anim_savage_rend",
		"far_title": "3 FAR WILDBORN CRITICAL - THE WOLF WITHIN", "close_title": "4 CLOSE WILDBORN CRITICAL - SAVAGE REND",
		"open_far": true, "close_only": true},
	"pigman": {"far": "anim_hog_wild", "close": "anim_snout_and_cleaver",
		"far_title": "3 FAR PIGMAN CRITICAL - HOG WILD", "close_title": "4 CLOSE PIGMAN CRITICAL - SNOUT AND CLEAVER",
		"open_far": true, "close_only": true},
	"moleman": {"far": "anim_tunnel_ambush", "close": "anim_dig_frenzy",
		"far_title": "3 FAR MOLEMAN CRITICAL - TUNNEL AMBUSH", "close_title": "4 CLOSE MOLEMAN CRITICAL - DIG FRENZY",
		"open_far": true, "close_only": true},
	"saurian": {"far": "anim_horn_charge", "close": "anim_skull_cracker",
		"far_title": "3 FAR HORNED SAURIAN CRITICAL - HORN CHARGE", "close_title": "4 CLOSE HORNED SAURIAN CRITICAL - SKULL CRACKER",
		"open_far": true, "close_only": true},
	"saurianf": {"far": "anim_thunder_stomp", "close": "anim_wrecking_neck", "melee": "_martial_strike",
		"far_title": "3 FAR LONGNECK SAURIAN CRITICAL - THUNDER STOMP", "close_title": "4 CLOSE LONGNECK SAURIAN CRITICAL - WRECKING NECK",
		"open_far": true, "close_only": true},
	"reptilian": {"far": "anim_boulder_hurl", "close": "anim_stone_gauntlet", "ranged": "_b13_cast",
		"far_title": "3 FAR REPTILIAN CRITICAL - BOULDER HURL", "close_title": "4 CLOSE REPTILIAN CRITICAL - STONE GAUNTLET"},
	"leprechaun": {"far": "anim_over_the_rainbow", "close": "anim_shillelagh_jig",
		"far_title": "3 FAR LEPRECHAUN CRITICAL - OVER THE RAINBOW", "close_title": "4 CLOSE LEPRECHAUN CRITICAL - SHILLELAGH JIG",
		"open_far": true, "close_only": true},
	"gnomewitch": {"far": "anim_hex_doll", "close": "anim_cauldron_kick", "ranged": "_b13_cast",
		"far_title": "3 FAR GNOME WITCH CRITICAL - HEX DOLL", "close_title": "4 CLOSE GNOME WITCH CRITICAL - CAULDRON KICK"},
	"kaiju": {"far": "anim_magma_breath", "close": "anim_tail_hammer", "melee": "_b12_strike", "ranged": "_b14_magma_spit",
		"far_title": "3 FAR KAIJU CRITICAL - MAGMA BREATH", "close_title": "4 CLOSE KAIJU CRITICAL - TAIL HAMMER",
		"open_far": true},
	"tarrasque": {"far": "anim_shell_roll", "close": "anim_tail_spike", "melee": "_b12_strike",
		"far_title": "3 FAR TARRASQUE CRITICAL - SHELL ROLL", "close_title": "4 CLOSE TARRASQUE CRITICAL - TAIL SPIKE",
		"open_far": true, "close_only": true},
	"sandworm": {"far": "anim_swallowed_whole", "close": "anim_sand_crush", "melee": "_b12_strike", "close_in": "_b14_burrow_in", "dodge": "_b14_sink_dodge",
		"far_title": "3 FAR SANDWORM CRITICAL - SWALLOWED WHOLE", "close_title": "4 CLOSE SANDWORM CRITICAL - SAND CRUSH",
		"open_far": true, "close_only": true},
	"dracolich": {"far": "anim_death_breath", "close": "anim_soul_harvest", "melee": "_b12_strike", "ranged": "_b14_grave_breath",
		"far_title": "3 FAR DRACOLICH CRITICAL - DEATH BREATH", "close_title": "4 CLOSE DRACOLICH CRITICAL - SOUL HARVEST",
		"open_far": true},
	"behemoth": {"far": "anim_hellfire_stampede", "close": "anim_doomhorn", "melee": "_b12_strike",
		"far_title": "3 FAR BEHEMOTH CRITICAL - HELLFIRE STAMPEDE", "close_title": "4 CLOSE BEHEMOTH CRITICAL - DOOMHORN",
		"open_far": true, "close_only": true},
	"fiend": {"far": "anim_infernal_swoop", "close": "anim_hellfire_rend", "melee": "_b12_strike",
		"far_title": "3 FAR FIEND CRITICAL - INFERNAL SWOOP", "close_title": "4 CLOSE FIEND CRITICAL - HELLFIRE REND",
		"open_far": true, "close_only": true},
	"hekatonkheir": {"far": "anim_titan_volley", "close": "anim_hundred_hands", "melee": "_martial_strike", "ranged": "_b14_boulder_toss",
		"far_title": "3 FAR HEKATONKHEIR CRITICAL - TITAN VOLLEY", "close_title": "4 CLOSE HEKATONKHEIR CRITICAL - HUNDRED HANDS",
		"open_far": true},
	"asura": {"far": "anim_halo_descent", "close": "anim_six_armed_fury", "melee": "_martial_strike",
		"far_title": "3 FAR ASURA CRITICAL - HALO DESCENT", "close_title": "4 CLOSE ASURA CRITICAL - SIX-ARMED FURY",
		"open_far": true, "close_only": true},
	"wargod": {"far": "anim_arsenal_of_heaven", "close": "anim_four_armed_war", "melee": "_b14_spear_strike", "ranged": "_b14_thunder_javelin",
		"far_title": "3 FAR GOD OF COMBAT CRITICAL - ARSENAL OF HEAVEN", "close_title": "4 CLOSE GOD OF COMBAT CRITICAL - FOUR-ARMED WAR",
		"open_far": true},
	"boogieman": {"far": "anim_lights_out", "close": "anim_boo", "melee": "_b15_claw",
		"far_title": "3 FAR BOOGIEMAN CRITICAL - LIGHTS OUT", "close_title": "4 CLOSE BOOGIEMAN CRITICAL - BOO!",
		"open_far": true, "close_only": true},
	"doppelganger": {"far": "anim_split_image", "close": "anim_white_out", "melee": "_b15_claw",
		"far_title": "3 FAR DOPPELGANGER CRITICAL - SPLIT IMAGE", "close_title": "4 CLOSE DOPPELGANGER CRITICAL - WHITE OUT",
		"open_far": true, "close_only": true},
	"slimeshifter": {"far": "anim_goo_hammer", "close": "anim_spike_out",
		"far_title": "3 FAR SLIME SHIFTER CRITICAL - GOO HAMMER", "close_title": "4 CLOSE SLIME SHIFTER CRITICAL - SPIKE OUT",
		"open_far": true, "close_only": true},
	"mushroom": {"far": "anim_mycelium", "close": "anim_cap_slam", "melee": "_b12_strike",
		"far_title": "3 FAR MUSHROOM MONSTER CRITICAL - MYCELIUM", "close_title": "4 CLOSE MUSHROOM MONSTER CRITICAL - CAP SLAM",
		"open_far": true, "close_only": true},
	# batch 16, soldiers
	"ikkoikki": {"far": "anim_into_the_smoke", "close": "anim_point_blank", "ranged": "_b16_matchlock_shot",
		"far_title": "3 FAR IKKO-IKKI CRITICAL - INTO THE SMOKE", "close_title": "4 CLOSE IKKO-IKKI CRITICAL - POINT BLANK"},
	"onnabugeisha": {"far": "anim_shin_cutter", "close": "anim_water_wheel",
		"far_title": "3 FAR ONNA-BUGEISHA CRITICAL - SHIN CUTTER", "close_title": "4 CLOSE ONNA-BUGEISHA CRITICAL - WATER WHEEL",
		"open_far": true},
	"terracotta": {"far": "anim_army_of_clay", "close": "anim_falling_statue",
		"far_title": "3 FAR TERRACOTTA WARRIOR CRITICAL - ARMY OF CLAY", "close_title": "4 CLOSE TERRACOTTA WARRIOR CRITICAL - FALLING STATUE",
		"open_far": true},
	"princess": {"far": "anim_grand_waltz", "close": "anim_curtsy",
		"far_title": "3 FAR PRINCESS CRITICAL - GRAND WALTZ", "close_title": "4 CLOSE PRINCESS CRITICAL - CURTSY",
		"open_far": true},
	"stratioti": {"far": "anim_feigned_flight", "close": "anim_hooves_and_steel",
		"far_title": "3 FAR STRATIOTI CRITICAL - FEIGNED FLIGHT", "close_title": "4 CLOSE STRATIOTI CRITICAL - HOOVES AND STEEL",
		"open_far": true},
	# batch 16, odd bodies
	"lindworm": {"far": "anim_serpent_lunge", "close": "anim_tail_and_fang", "melee": "_b12_strike",
		"far_title": "3 FAR LINDWORM CRITICAL - SERPENT LUNGE", "close_title": "4 CLOSE LINDWORM CRITICAL - TAIL AND FANG",
		"open_far": true, "close_only": true},
	"hellbound": {"far": "anim_bound_below", "close": "anim_burning_wheel",
		"far_title": "3 FAR HELLBOUND CRITICAL - BOUND BELOW", "close_title": "4 CLOSE HELLBOUND CRITICAL - BURNING WHEEL",
		"open_far": true},
	"kasaobake": {"far": "anim_parasol_spin", "close": "anim_long_tongue", "melee": "_b16c_lick", "close_in": "_b12_hop_in",
		"far_title": "3 FAR KASA-OBAKE CRITICAL - PARASOL SPIN", "close_title": "4 CLOSE KASA-OBAKE CRITICAL - LONG TONGUE",
		"open_far": true, "close_only": true},
	"eldritch": {"far": "anim_elder_sign", "close": "anim_grasp_of_madness", "melee": "_b12_strike",
		"far_title": "3 FAR ELDRITCH TERROR CRITICAL - ELDER SIGN", "close_title": "4 CLOSE ELDRITCH TERROR CRITICAL - GRASP OF MADNESS",
		"open_far": true, "close_only": true},
	# batch 16, casters and shooters
	"ghostmage": {"far": "anim_soul_lantern", "close": "anim_deaths_chill", "ranged": "_b16_cast", "dodge": "_b10_phase_dodge",
		"abscond": "anim_snuffed_out",
		"far_title": "3 FAR GHOST MAGE CRITICAL - SOUL LANTERN", "close_title": "4 CLOSE GHOST MAGE CRITICAL - DEATH'S CHILL"},
	"prophet": {"far": "anim_revelation", "close": "anim_laying_on_hands", "ranged": "_b16_cast",
		"far_title": "3 FAR PROPHET CRITICAL - REVELATION", "close_title": "4 CLOSE PROPHET CRITICAL - LAYING ON OF HANDS"},
	"standuser": {"far": "anim_barrage", "close": "anim_hammer_fist", "melee": "_b16_stand_strike",
		"far_title": "3 FAR STAND USER CRITICAL - BARRAGE", "close_title": "4 CLOSE STAND USER CRITICAL - HAMMER FIST",
		"open_far": true, "close_only": true},
	"fireworker": {"far": "anim_thousand_flowers", "close": "anim_firecracker_string", "ranged": "_b16_rocket",
		"detonate": "anim_rack_finale",
		"far_title": "3 FAR FIREWORKER CRITICAL - THOUSAND FLOWERS", "close_title": "4 CLOSE FIREWORKER CRITICAL - FIRECRACKER STRING"},
	"magitekknight": {"far": "anim_full_charge", "close": "anim_vent_strike", "ranged": "_b16_blade_shot",
		"far_title": "3 FAR MAGITEK KNIGHT CRITICAL - FULL CHARGE", "close_title": "4 CLOSE MAGITEK KNIGHT CRITICAL - VENT STRIKE",
		"open_far": true},
	# batch 17
	"serialkiller": {"far": "anim_flicker", "close": "anim_final_cut", "melee": "_b17_saw_strike", "close_in": "_b17_stalk_in",
		"far_title": "3 FAR SERIAL KILLER CRITICAL - FLICKER", "close_title": "4 CLOSE SERIAL KILLER CRITICAL - FINAL CUT",
		"open_far": true, "close_only": true},
	"enigma": {"far": "anim_stop_motion", "close": "anim_backbend", "melee": "_b15_claw", "close_in": "_b17_jerk_in",
		"abscond": "anim_empty_coat",
		"far_title": "3 FAR ENIGMA CRITICAL - STOP MOTION", "close_title": "4 CLOSE ENIGMA CRITICAL - BACKBEND",
		"open_far": true, "close_only": true},
	"giantboomerang": {"far": "anim_return_flight", "close": "anim_hook_and_smash", "ranged": "_b17_big_throw",
		"far_title": "3 FAR GIANT BOOMERANG CRITICAL - RETURN FLIGHT", "close_title": "4 CLOSE GIANT BOOMERANG CRITICAL - HOOK AND SMASH",
		"open_far": true},
	"sludge": {"far": "anim_low_tide", "close": "anim_sludge_slam", "melee": "_b12_strike",
		"far_title": "3 FAR SLUDGE MONSTER CRITICAL - LOW TIDE", "close_title": "4 CLOSE SLUDGE MONSTER CRITICAL - SLUDGE SLAM",
		"open_far": true, "close_only": true},
	"chainsawelf": {"far": "anim_ground_ripper", "close": "anim_overclock", "melee": "_b17_saw_strike", "close_in": "_b17_saw_drag_in",
		"far_title": "3 FAR CHAINSAW LOW ELF CRITICAL - GROUND RIPPER", "close_title": "4 CLOSE CHAINSAW LOW ELF CRITICAL - OVERCLOCK",
		"open_far": true, "close_only": true},
	"hylian": {"far": "anim_sword_beam", "close": "anim_spin_attack", "block": {"guard": 1.0, "lean": -6},
		"far_title": "3 FAR HYLIAN HERO CRITICAL - SWORD BEAM", "close_title": "4 CLOSE HYLIAN HERO CRITICAL - SPIN ATTACK",
		"open_far": true},
	# batch 18
	"apparition": {"far": "anim_unveiled", "close": "anim_last_embrace", "melee": "_b15_claw", "close_in": "_b10_glide", "dodge": "_b10_phase_dodge",
		"far_title": "3 FAR APPARITION CRITICAL - UNVEILED", "close_title": "4 CLOSE APPARITION CRITICAL - LAST EMBRACE", "open_far": true, "close_only": true},
	"barbarian": {"far": "anim_leaping_cleave", "close": "anim_skull_splitter",
		"far_title": "3 FAR BARBARIAN CRITICAL - LEAPING CLEAVE", "close_title": "4 CLOSE BARBARIAN CRITICAL - SKULL SPLITTER", "open_far": true, "close_only": true},
	"painter": {"far": "anim_broad_stroke", "close": "anim_still_life", "ranged": "_b18_cast",
		"far_title": "3 FAR PAINTER CRITICAL - BROAD STROKE", "close_title": "4 CLOSE PAINTER CRITICAL - STILL LIFE"},
	"warden": {"far": "anim_shackled", "close": "anim_lockdown",
		"far_title": "3 FAR WARDEN CRITICAL - SHACKLED", "close_title": "4 CLOSE WARDEN CRITICAL - LOCKDOWN", "open_far": true},
	"saint": {"far": "anim_heavens_light", "close": "anim_halo_ring", "ranged": "_b18_cast",
		"far_title": "3 FAR SAINT CRITICAL - HEAVEN'S LIGHT", "close_title": "4 CLOSE SAINT CRITICAL - HALO RING"},
	"fisherman": {"far": "anim_reel_in", "close": "anim_fish_slap",
		"far_title": "3 FAR FISHERMAN CRITICAL - REEL IN", "close_title": "4 CLOSE FISHERMAN CRITICAL - FISH SLAP", "open_far": true},
	"gnoll": {"far": "anim_run_down", "close": "anim_cackle",
		"far_title": "3 FAR GNOLL CRITICAL - RUN DOWN", "close_title": "4 CLOSE GNOLL CRITICAL - CACKLE", "open_far": true},
	"stegosaur": {"far": "anim_thagomizer", "close": "anim_plate_flare", "melee": "_b18_tail_swipe",
		"far_title": "3 FAR STEGOSAUR CRITICAL - THAGOMIZER", "close_title": "4 CLOSE STEGOSAUR CRITICAL - PLATE FLARE", "open_far": true, "close_only": true, "rear": true},
	# batch 19
	"imposter": {"far": "anim_from_below", "close": "anim_unmasked", "ranged": "_b19_long_lash",
		"far_title": "3 FAR IMPOSTER CRITICAL - FROM BELOW", "close_title": "4 CLOSE IMPOSTER CRITICAL - UNMASKED", "open_far": true},
	"ankylosaur": {"far": "anim_full_swing", "close": "anim_bone_breaker", "melee": "_b18_tail_swipe",
		"far_title": "3 FAR ANKYLOSAURUS CRITICAL - FULL SWING", "close_title": "4 CLOSE ANKYLOSAURUS CRITICAL - BONE BREAKER", "open_far": true, "close_only": true, "rear": true},
	"cactus": {"far": "anim_needle_storm", "close": "anim_prickly_hug", "melee": "_b12_strike", "ranged": "_b19_needles",
		"far_title": "3 FAR CACTUS MONSTER CRITICAL - NEEDLE STORM", "close_title": "4 CLOSE CACTUS MONSTER CRITICAL - PRICKLY HUG", "open_far": true},
	"mandrake": {"far": "anim_uprooted", "close": "anim_earful", "ranged": "_b19_shriek", "silencer": "anim_death_scream",
		"far_title": "3 FAR MANDRAKE CRITICAL - UPROOTED", "close_title": "4 CLOSE MANDRAKE CRITICAL - EARFUL"},
	"seaserpent": {"far": "anim_rogue_wave", "close": "anim_coiled", "melee": "_b12_strike", "close_in": "_b19_swim_in", "dodge": "_b19_dive_dodge", "abscond": "anim_under_the_waves",
		"far_title": "3 FAR SEA SERPENT CRITICAL - ROGUE WAVE", "close_title": "4 CLOSE SEA SERPENT CRITICAL - COILED", "open_far": true, "close_only": true},
	"giantfrog": {"far": "anim_belly_flop", "close": "anim_gulp", "ranged": "_b19_long_lash", "close_in": "_b12_hop_in",
		"far_title": "3 FAR GIANT FROG CRITICAL - BELLY FLOP", "close_title": "4 CLOSE GIANT FROG CRITICAL - GULP", "open_far": true},
	"chimera": {"far": "anim_chimera_flame", "close": "anim_threefold", "melee": "_b12_strike",
		"far_title": "3 FAR CHIMERA CRITICAL - CHIMERA FLAME", "close_title": "4 CLOSE CHIMERA CRITICAL - THREEFOLD", "open_far": true, "close_only": true},
	"bugbear": {"far": "anim_ambush", "close": "anim_sacked", "close_in": "_b19_sneak_in",
		"far_title": "3 FAR BUGBEAR CRITICAL - AMBUSH", "close_title": "4 CLOSE BUGBEAR CRITICAL - SACKED", "open_far": true, "close_only": true},
	# batch 21
	"scissor": {"far": "anim_crescent_reap", "close": "anim_sine_missione",
		"far_title": "3 FAR SCISSOR CRITICAL - CRESCENT REAP", "close_title": "4 CLOSE SCISSOR CRITICAL - SINE MISSIONE", "open_far": true},
	"chef": {"far": "anim_flambe", "close": "anim_julienne",
		"far_title": "3 FAR CHEF CRITICAL - FLAMBE", "close_title": "4 CLOSE CHEF CRITICAL - JULIENNE", "open_far": true, "close_only": true},
	"seamstress": {"far": "anim_pinned", "close": "anim_stitch_up",
		"far_title": "3 FAR SEAMSTRESS CRITICAL - PINNED", "close_title": "4 CLOSE SEAMSTRESS CRITICAL - STITCH UP", "open_far": true},
	"ronin": {"far": "anim_crossroads", "close": "anim_hat_trick", "silencer": "anim_ronin_silencer",
		"far_title": "3 FAR RONIN CRITICAL - CROSSROADS", "close_title": "4 CLOSE RONIN CRITICAL - THROWN HAT", "open_far": true},
	"pikeman": {"far": "anim_level_pikes", "close": "anim_short_pike",
		"far_title": "3 FAR PIKEMAN CRITICAL - LEVEL PIKES", "close_title": "4 CLOSE PIKEMAN CRITICAL - SHORT PIKE", "open_far": true},
	"flagbearer": {"far": "anim_plant_the_colours", "close": "anim_colour_wrap",
		"far_title": "3 FAR FLAGBEARER CRITICAL - PLANT THE COLOURS", "close_title": "4 CLOSE FLAGBEARER CRITICAL - COLOUR WRAP", "open_far": true},
	"sniper": {"far": "anim_snowfall", "close": "anim_rifle_butt", "ranged": "_b21_rifle_shot", "silencer": "anim_sniper_silencer",
		"far_title": "3 FAR SNIPER CRITICAL - SNOWFALL", "close_title": "4 CLOSE SNIPER CRITICAL - RIFLE BUTT"},
	"sidekick": {"far": "anim_leap_of_faith", "close": "anim_biff",
		"far_title": "3 FAR SIDEKICK CRITICAL - LEAP OF FAITH", "close_title": "4 CLOSE SIDEKICK CRITICAL - BIFF", "open_far": true,
		"melee": "_martial_strike", "close_only": true},
	"longbowman": {"far": "anim_bodkin", "close": "anim_maul_and_loose", "ranged": "_b20_shot",
		"far_title": "3 FAR LONGBOWMAN CRITICAL - BODKIN", "close_title": "4 CLOSE LONGBOWMAN CRITICAL - MAUL AND LOOSE"},
	"delinquent": {"far": "anim_coat_toss", "close": "anim_collar_grab",
		"far_title": "3 FAR DELINQUENT CRITICAL - COAT TOSS", "close_title": "4 CLOSE DELINQUENT CRITICAL - HEADBUTT", "open_far": true, "close_only": true},
	# batch 22
	"willowisp": {"far": "anim_led_astray", "close": "anim_kindled", "ranged": "_b22_foxfire", "dodge": "_b10_phase_dodge",
		"far_title": "3 FAR WILL-O'-WISP CRITICAL - LED ASTRAY", "close_title": "4 CLOSE WILL-O'-WISP CRITICAL - KINDLED"},
	"wraith": {"far": "anim_black_tide", "close": "anim_torn_to_ribbons", "melee": "_b15_claw", "close_in": "_b10_glide", "dodge": "_b10_phase_dodge", "close_only": true,
		"far_title": "3 FAR WRAITH CRITICAL - BLACK TIDE", "close_title": "4 CLOSE WRAITH CRITICAL - TORN TO RIBBONS", "open_far": true},
	"specter": {"far": "anim_dragged_in", "close": "anim_face_to_face", "melee": "_b15_claw", "ranged": "_b22_far_hand", "close_in": "_b10_glide", "dodge": "_b10_phase_dodge", "abscond": "anim_snuffed_out",
		"far_title": "3 FAR SPECTER CRITICAL - DRAGGED IN", "close_title": "4 CLOSE SPECTER CRITICAL - FACE TO FACE", "open_far": true},
	"shinigami": {"far": "anim_river_crossing", "close": "anim_paddled", "close_in": "_b10_glide", "dodge": "_b10_phase_dodge", "silencer": "anim_shinigami_silencer",
		"far_title": "3 FAR SHINIGAMI CRITICAL - RIVER CROSSING", "close_title": "4 CLOSE SHINIGAMI CRITICAL - PADDLED", "open_far": true},
	"pureone": {"far": "anim_one_stroke", "close": "anim_what_it_was", "dodge": "_b10_phase_dodge",
		"far_title": "3 FAR PURE ONE CRITICAL - ONE STROKE", "close_title": "4 CLOSE PURE ONE CRITICAL - WHAT IT WAS", "open_far": true},
	"revenant": {"far": "anim_axe_to_grind", "close": "anim_bury_the_hatchet",
		"far_title": "3 FAR REVENANT CRITICAL - AXE TO GRIND", "close_title": "4 CLOSE REVENANT CRITICAL - BURY THE HATCHET", "open_far": true},
	"wight": {"far": "anim_tip_of_the_hat", "close": "anim_last_waltz",
		"far_title": "3 FAR WIGHT CRITICAL - TIP OF THE HAT", "close_title": "4 CLOSE WIGHT CRITICAL - LAST WALTZ", "open_far": true},
	"skelknight": {"far": "anim_ghost_charger", "close": "anim_loose_joints", "block": {"guard": 1.0, "lean": -6},
		"far_title": "3 FAR SKELETON KNIGHT CRITICAL - GHOST CHARGER", "close_title": "4 CLOSE SKELETON KNIGHT CRITICAL - LOOSE JOINTS", "open_far": true},
	# batch 23
	"darkmage": {"far": "anim_event_horizon", "close": "anim_closed_book", "ranged": "_b23_cast",
		"far_title": "3 FAR DARK MAGE CRITICAL - EVENT HORIZON", "close_title": "4 CLOSE DARK MAGE CRITICAL - CLOSED BOOK"},
	"warlock": {"far": "anim_infernal", "close": "anim_fine_print", "ranged": "_b23_cast",
		"far_title": "3 FAR WARLOCK CRITICAL - INFERNAL", "close_title": "4 CLOSE WARLOCK CRITICAL - THE FINE PRINT"},
	"sorcerer": {"far": "anim_prismatic_spray", "close": "anim_wild_surge", "ranged": "_b23_cast",
		"far_title": "3 FAR SORCERER CRITICAL - PRISMATIC SPRAY", "close_title": "4 CLOSE SORCERER CRITICAL - WILD SURGE"},
	"wizard": {"far": "anim_four_elements", "close": "anim_no_further", "ranged": "_b23_cast",
		"far_title": "3 FAR WIZARD CRITICAL - FOUR ELEMENTS", "close_title": "4 CLOSE WIZARD CRITICAL - NO FURTHER"},
	"mathemagician": {"far": "anim_long_division", "close": "anim_carry_the_one", "ranged": "_b23_cast",
		"far_title": "3 FAR MATHEMAGICIAN CRITICAL - LONG DIVISION", "close_title": "4 CLOSE MATHEMAGICIAN CRITICAL - CARRY THE ONE"},
	"sylph": {"far": "anim_wind_shear", "close": "anim_updraft", "ranged": "_b23_cast",
		"far_title": "3 FAR SYLPH CRITICAL - WIND SHEAR", "close_title": "4 CLOSE SYLPH CRITICAL - UPDRAFT", "dodge": "_b11_fly_dodge"},
	"sprite": {"far": "anim_flash_fire", "close": "anim_strike_a_light", "ranged": "_b23_cast",
		"far_title": "3 FAR SPRITE CRITICAL - FLASH FIRE", "close_title": "4 CLOSE SPRITE CRITICAL - STRIKE A LIGHT", "dodge": "_b11_fly_dodge"},
	"snowman": {"far": "anim_snowball_effect", "close": "anim_keep_a_cool_head", "melee": "_b23_branch", "ranged": "_snowball_throw",
		"far_title": "3 FAR SNOWMAN CRITICAL - SNOWBALL EFFECT", "close_title": "4 CLOSE SNOWMAN CRITICAL - KEEP A COOL HEAD", "open_far": true},
	"icelady": {"far": "anim_icefall", "close": "anim_black_frost", "ranged": "_b23_cast",
		"far_title": "3 FAR ICELADY CRITICAL - ICEFALL", "close_title": "4 CLOSE ICELADY CRITICAL - BLACK FROST"},
	# batch 24
	"livingmirror": {"far": "anim_seven_years", "close": "anim_looking_glass", "ranged": "_b24_cast", "block": {"glow": 1.0, "tilt": 5},
		"far_title": "3 FAR LIVING MIRROR CRITICAL - SEVEN YEARS", "close_title": "4 CLOSE LIVING MIRROR CRITICAL - LOOKING GLASS"},
	"mirrorknight": {"far": "anim_hall_of_mirrors", "close": "anim_blinding_polish", "block": {"guard": 1.0, "shine": 1.0, "lean": -6},
		"far_title": "3 FAR MIRROR KNIGHT CRITICAL - HALL OF MIRRORS", "close_title": "4 CLOSE MIRROR KNIGHT CRITICAL - BLINDING POLISH",
		"open_far": true},
	"mirrorslime": {"far": "anim_quicksilver", "close": "anim_silver_ball",
		"far_title": "3 FAR MIRROR SLIME CRITICAL - QUICKSILVER", "close_title": "4 CLOSE MIRROR SLIME CRITICAL - SILVER BALL",
		"open_far": true, "close_only": true},
	"thespian": {"far": "anim_grand_entrance", "close": "anim_comedy_and_tragedy", "ranged": "_b24_alas",
		"far_title": "3 FAR THESPIAN CRITICAL - GRAND ENTRANCE", "close_title": "4 CLOSE THESPIAN CRITICAL - COMEDY AND TRAGEDY",
		"open_far": true},
	"disguisemaster": {"far": "anim_quick_change", "close": "anim_try_this_on",
		"far_title": "3 FAR MASTER OF DISGUISE CRITICAL - QUICK CHANGE", "close_title": "4 CLOSE MASTER OF DISGUISE CRITICAL - TRY THIS ON",
		"open_far": true},
	# batch 20
	"knight": {"far": "anim_bulwark_charge", "close": "anim_murder_stroke", "block": {"guard": 1.0, "lean": -6},
		"far_title": "3 FAR KNIGHT CRITICAL - BULWARK CHARGE", "close_title": "4 CLOSE KNIGHT CRITICAL - MURDER STROKE", "open_far": true},
	"squire": {"far": "anim_borrowed_lance", "close": "anim_sweep_and_stab",
		"far_title": "3 FAR SQUIRE CRITICAL - BORROWED LANCE", "close_title": "4 CLOSE SQUIRE CRITICAL - SWEEP AND STAB", "open_far": true},
	"spellsword": {"far": "anim_flame_crescent", "close": "anim_three_edges", "ranged": "_b20_spell_bolt",
		"far_title": "3 FAR SPELLSWORD CRITICAL - FLAME CRESCENT", "close_title": "4 CLOSE SPELLSWORD CRITICAL - THREE EDGES", "open_far": true},
	"runeknight": {"far": "anim_rune_circle", "close": "anim_bind_rune",
		"far_title": "3 FAR RUNE KNIGHT CRITICAL - RUNE CIRCLE", "close_title": "4 CLOSE RUNE KNIGHT CRITICAL - BIND RUNE", "open_far": true},
	"ranger": {"far": "anim_arrow_rain", "close": "anim_tumble_shot", "ranged": "_b20_shot",
		"far_title": "3 FAR RANGER CRITICAL - ARROW RAIN", "close_title": "4 CLOSE RANGER CRITICAL - TUMBLE SHOT"},
	"hunter": {"far": "anim_falcon_stoop", "close": "anim_hunting_knife", "ranged": "_b20_shot",
		"far_title": "3 FAR HUNTER CRITICAL - FALCON STOOP", "close_title": "4 CLOSE HUNTER CRITICAL - HUNTING KNIFE"},
	"trapper": {"far": "anim_leghold", "close": "anim_snare_line", "ranged": "_b20_shot",
		"far_title": "3 FAR TRAPPER CRITICAL - LEGHOLD", "close_title": "4 CLOSE TRAPPER CRITICAL - SNARE LINE"},
	"thief": {"far": "anim_cutpurse", "close": "anim_dirty_trick", "abscond": "anim_smoke_bomb",
		"far_title": "3 FAR THIEF CRITICAL - CUTPURSE", "close_title": "4 CLOSE THIEF CRITICAL - DIRTY TRICK", "open_far": true},
	"cupid": {"far": "anim_heartseeker", "close": "anim_heartbreak", "ranged": "_b11_heart_shot", "dodge": "_b11_fly_dodge",
		"far_title": "3 FAR CUPID CRITICAL - HEARTSEEKER", "close_title": "4 CLOSE CUPID CRITICAL - HEARTBREAK"},
	"harpyknight": {"far": "anim_skimming_charge", "close": "anim_shield_gust",
		"far_title": "3 FAR HARPY KNIGHT CRITICAL - SKIMMING CHARGE", "close_title": "4 CLOSE HARPY KNIGHT CRITICAL - SHIELD GUST",
		"open_far": true},
	"garuda": {"far": "anim_sun_dive", "close": "anim_golden_gale",
		"far_title": "3 FAR GARUDA CRITICAL - SUN DIVE", "close_title": "4 CLOSE GARUDA CRITICAL - GOLDEN GALE",
		"open_far": true},
	"owly": {"far": "anim_silent_swoop", "close": "anim_wide_eyes", "melee": "_b11_talons", "close_in": "_b11_fly_in", "dodge": "_b11_fly_dodge",
		"far_title": "3 FAR OWLY CRITICAL - SILENT SWOOP", "close_title": "4 CLOSE OWLY CRITICAL - WIDE EYES",
		"open_far": true, "close_only": true},
	"owlysamurai": {"far": "anim_feather_flash", "close": "anim_rising_cut",
		"far_title": "3 FAR OWLY SAMURAI CRITICAL - FEATHER FLASH", "close_title": "4 CLOSE OWLY SAMURAI CRITICAL - RISING CUT",
		"open_far": true},
	"apis": {"far": "anim_hive_call", "close": "anim_stinger_drill", "melee": "_b11_sting", "close_in": "_b11_fly_in", "dodge": "_b11_fly_dodge",
		"far_title": "3 FAR APIS CRITICAL - HIVE CALL", "close_title": "4 CLOSE APIS CRITICAL - STINGER DRILL",
		"open_far": true, "close_only": true},
	"gargoyle": {"far": "anim_pinning_drop", "close": "anim_horn_and_haft",
		"far_title": "3 FAR GARGOYLE CRITICAL - PINNING DROP", "close_title": "4 CLOSE GARGOYLE CRITICAL - HORN AND HAFT",
		"open_far": true},
	"giantbat": {"far": "anim_sonar_screech", "close": "anim_blood_drain", "melee": "_b11_bite", "close_in": "_b11_fly_in", "dodge": "_b11_fly_dodge",
		"far_title": "3 FAR GIANT BAT CRITICAL - SONAR SCREECH", "close_title": "4 CLOSE GIANT BAT CRITICAL - BLOOD DRAIN",
		"open_far": true, "close_only": true},
	"eagle": {"far": "anim_raptor_strike", "close": "anim_snatch_and_drop", "melee": "_b11_talons", "close_in": "_b11_fly_in", "dodge": "_b11_fly_dodge",
		"far_title": "3 FAR EAGLE CRITICAL - RAPTOR STRIKE", "close_title": "4 CLOSE EAGLE CRITICAL - SNATCH AND DROP",
		"open_far": true, "close_only": true},
	"phoenix": {"far": "anim_firebird", "close": "anim_pyre_nova", "melee": "_b11_talons", "ranged": "_b11_fireball", "close_in": "_b11_fly_in", "dodge": "_b11_fly_dodge",
		"far_title": "3 FAR PHOENIX CRITICAL - FIREBIRD", "close_title": "4 CLOSE PHOENIX CRITICAL - PYRE NOVA",
		"open_far": true},
	"ghost": {"far": "anim_passing_through", "close": "anim_dead_weight", "close_in": "_b10_glide", "dodge": "_b10_phase_dodge",
		"far_title": "3 FAR GHOST CRITICAL - PASSING THROUGH", "close_title": "4 CLOSE GHOST CRITICAL - DEAD WEIGHT",
		"open_far": true},
	"poltergeist": {"far": "anim_flying_furniture", "close": "anim_cutlery_storm", "ranged": "_b10_cast", "dodge": "_b10_phase_dodge",
		"far_title": "3 FAR POLTERGEIST CRITICAL - FLYING FURNITURE", "close_title": "4 CLOSE POLTERGEIST CRITICAL - CUTLERY STORM"},
	"genie": {"far": "anim_mighty_fist", "close": "anim_smoke_cyclone", "ranged": "_b10_cast", "dodge": "_b10_phase_dodge",
		"far_title": "3 FAR GENIE CRITICAL - MIGHTY FIST", "close_title": "4 CLOSE GENIE CRITICAL - SMOKE CYCLONE"},
	"ghoul": {"far": "anim_cero", "close": "anim_devour", "melee": "_b10_bite", "close_in": "_b10_glide", "dodge": "_b10_phase_dodge",
		"far_title": "3 FAR GHOUL CRITICAL - CERO", "close_title": "4 CLOSE GHOUL CRITICAL - DEVOUR",
		"open_far": true, "close_only": true},
	"giantghoul": {"far": "anim_legion", "close": "anim_engulf", "melee": "_b10_maul", "close_in": "_b10_glide", "dodge": "_b10_phase_dodge",
		"far_title": "3 FAR GIANT GHOUL CRITICAL - LEGION", "close_title": "4 CLOSE GIANT GHOUL CRITICAL - ENGULF",
		"open_far": true, "close_only": true},
	"ghoulpoderio": {"far": "anim_howling_cero", "close": "anim_rending_claws", "close_in": "_b10_glide", "dodge": "_b10_phase_dodge",
		"far_title": "3 FAR GHOUL PODERIO CRITICAL - HOWLING CERO", "close_title": "4 CLOSE GHOUL PODERIO CRITICAL - RENDING CLAWS",
		"open_far": true, "close_only": true},
	"ghoullorde": {"far": "anim_black_pyre", "close": "anim_burning_grip", "ranged": "_b10_cast", "dodge": "_b10_phase_dodge",
		"far_title": "3 FAR GHOUL LORDE CRITICAL - BLACK PYRE", "close_title": "4 CLOSE GHOUL LORDE CRITICAL - BURNING GRIP"},
	"lich": {"far": "anim_skull_storm", "close": "anim_soul_rend", "ranged": "_b10_cast",
		"far_title": "3 FAR LICH CRITICAL - SKULL STORM", "close_title": "4 CLOSE LICH CRITICAL - SOUL REND"},
	"scarecrow": {"far": "anim_murder_of_crows", "close": "anim_harvest",
		"far_title": "3 FAR SCARECROW CRITICAL - MURDER OF CROWS", "close_title": "4 CLOSE SCARECROW CRITICAL - HARVEST",
		"open_far": true},
	"chukonu": {"far": "anim_rain_of_bolts", "close": "anim_ten_in_a_breath", "ranged": "_repeater_shot",
		"far_title": "3 FAR CHU-KO-NU CRITICAL - RAIN OF BOLTS", "close_title": "4 CLOSE CHU-KO-NU CRITICAL - TEN IN A BREATH"},
	"cangaceiro": {"far": "anim_lever_spin", "close": "anim_peixeira", "ranged": "_lever_shot",
		"far_title": "3 FAR CANGACEIRO CRITICAL - LEVER SPIN", "close_title": "4 CLOSE CANGACEIRO CRITICAL - PEIXEIRA"},
	"bandeirante": {"far": "anim_slow_match", "close": "anim_trailblazer", "ranged": "_arquebus_shot",
		"far_title": "3 FAR BANDEIRANTE CRITICAL - SLOW MATCH", "close_title": "4 CLOSE BANDEIRANTE CRITICAL - TRAILBLAZER"},
	"phantom": {"far": "anim_sleight_of_hand", "close": "anim_stolen_moment", "abscond": "anim_curtain_call",
		"far_title": "3 FAR PHANTOM THIEF CRITICAL - SLEIGHT OF HAND", "close_title": "4 CLOSE PHANTOM THIEF CRITICAL - STOLEN MOMENT"},
	"sasquatch": {"far": "anim_blurry_footage", "close": "anim_tree_hugger", "abscond": "anim_only_footprints",
		"far_title": "3 FAR SASQUATCH CRITICAL - BLURRY FOOTAGE", "close_title": "4 CLOSE SASQUATCH CRITICAL - TREE HUGGER"},
	"praetorian": {"far": "anim_lancea_and_shield", "close": "anim_guard_drill", "silencer": "anim_praetorian_silencer",
		"far_title": "3 FAR PRAETORIAN CRITICAL - LANCEA AND SHIELD", "close_title": "4 CLOSE PRAETORIAN CRITICAL - GUARD DRILL"},
	"hitman": {"far": "anim_clean_shot", "close": "anim_double_tap", "ranged": "_hitman_shot", "silencer": "anim_hitman_silencer",
		"far_title": "3 FAR HITMAN CRITICAL - CLEAN SHOT", "close_title": "4 CLOSE HITMAN CRITICAL - DOUBLE TAP"},
	"mafiadon": {"far": "anim_typewriter", "close": "anim_family_business", "ranged": "_drum_shot",
		"far_title": "3 FAR DON CRITICAL - TYPEWRITER", "close_title": "4 CLOSE DON CRITICAL - FAMILY BUSINESS"},
	"detective": {"far": "anim_deduction", "close": "anim_case_closed", "ranged": "_revolver_shot",
		"far_title": "3 FAR DETECTIVE CRITICAL - DEDUCTION", "close_title": "4 CLOSE DETECTIVE CRITICAL - CASE CLOSED"},
	"astronaut": {"far": "anim_orbital_strike", "close": "anim_zero_g", "ranged": "_ray_shot",
		"far_title": "3 FAR ASTRONAUT CRITICAL - ORBITAL STRIKE", "close_title": "4 CLOSE ASTRONAUT CRITICAL - ZERO G"},
	"alien": {"far": "anim_abduction", "close": "anim_mind_blast", "ranged": "_ray_shot",
		"far_title": "3 FAR ALIEN CRITICAL - ABDUCTION", "close_title": "4 CLOSE ALIEN CRITICAL - MIND BLAST"},
	"magidrone": {"far": "anim_target_lock", "close": "anim_rotor_ram", "ranged": "_turret_shot", "detonate": "anim_crash_dive",
		"far_title": "3 FAR MAGITEK DRONE CRITICAL - TARGET LOCK", "close_title": "4 CLOSE MAGITEK DRONE CRITICAL - ROTOR RAM"},
	"boomerang": {"far": "anim_crossfire", "close": "anim_from_behind", "ranged": "_boomerang_shot",
		"far_title": "3 FAR BOOMERANG HUNTER CRITICAL - CROSSFIRE", "close_title": "4 CLOSE BOOMERANG HUNTER CRITICAL - FROM BEHIND"},
	"satyr": {"far": "anim_goat_leap", "close": "anim_headbutt", "ranged": "_satyr_sling",
		"far_title": "3 FAR SATYR CRITICAL - GOAT LEAP", "close_title": "4 CLOSE SATYR CRITICAL - HEADBUTT"},
}
## The name each class goes by on screen ("VORN THE SWORDSMAN WINS!").
## Font glyphs only: A-Z, 0-9, space and - : / ! .
const CLASS_TITLES := {
	"hero": "HERO", "sword": "SWORDSMAN", "axe": "AXEMAN", "axeman": "AXE FIGHTER", "spear": "SOLDIER", "footman": "FOOTMAN", "bow": "ARCHER",
	"bowman": "BOWMAN", "staff": "STAFF WIELDER", "bostaff": "BO FIGHTER", "mage": "MAGE", "horse": "LANCE KNIGHT", "horsesword": "CAVALIER",
	"horseaxe": "AXE KNIGHT", "horsebow": "HORSE ARCHER", "horsestaff": "TROUBADOUR",
	"camel": "CAMEL RIDER", "drake": "DRAKE RIDER", "pegasus": "PEGASUS KNIGHT", "armor": "ARMOR KNIGHT",
	"rogue": "ROGUE", "fencer": "FENCER", "witch": "WITCH", "dancer": "DANCER", "priest": "PRIEST",
	"armoraxe": "AXE ARMOR", "armorbow": "ARMORED ARCHER", "armorsword": "SWORD ARMOR",
	"armorstaff": "WAR CLERIC", "armormage": "BATTLE MAGE", "bear": "BEAR", "polarbear": "POLAR BEAR", "assassin": "ASSASSIN",
	"gryphon": "GRYPHON KNIGHT", "phantom": "PHANTOM THIEF", "elephant": "ELEPHANT RIDER",
	"wolf": "WOLF", "direwolf": "DIREWOLF", "viking": "VIKING", "brigand": "BRIGAND", "corsair": "CORSAIR", "dragon": "DRAGON",
	"werewolf": "WEREWOLF", "reaper": "REAPER", "psychic": "PSYCHIC", "gladiator": "GLADIATOR",
	"reindeer": "REINDEER RIDER", "flail": "FLAIL KNIGHT", "fishrider": "FISH RIDER", "ninja": "NINJA",
	"minotaur": "MINOTAUR", "jester": "JESTER", "harlequin":"HARLEQUIN", "pirate": "PIRATE", "horsemage": "MAGE KNIGHT",
	"dragoon": "DRAGOON", "einherjar": "SKY KNIGHT", "camelsword": "DESERT RIDER",
	"janissary": "JANISSARY", "musketeer": "MUSKETEER", "nightlady": "LADY OF THE NIGHT",
	"lizard": "LIZARDFOLK", "goblin": "GOBLIN", "bearrider": "BEAR RIDER", "crossbow": "CROSSBOWMAN",
	"bayonet": "FUSILIER", "martial": "MARTIAL ARTIST", "gunslinger": "GUNSLINGER",
	"birdrider": "BIRD RIDER", "magigirl": "MAGICAL GIRL", "dmagigirl": "DARK MAGICAL GIRL", "wolfrider": "WOLF RIDER", "bard": "BARD",
	"inquisitor": "INQUISITOR", "artificer": "ARTIFICER", "merchant": "MERCHANT",
	"miko": "SHRINE MAIDEN", "elder": "ELDER", "gnome": "GNOME", "birdarcher": "BIRD ARCHER",
	"zulu": "ZULU WARRIOR", "mistress": "WHIP MISTRESS", "kunoichi": "KUNOICHI", "sohei": "SOHEI",
	"deepcaller": "DEEPCALLER", "plaguedoc": "PLAGUE DOCTOR", "witchhunter": "WITCH HUNTER",
	"ringmaster": "RINGMASTER", "yeti": "YETI", "occultist": "OCCULTIST", "monk": "MONK",
	"gazer": "GAZER", "landsknecht": "LANDSKNECHT", "cowboy": "COWBOY", "adventurer": "ADVENTURER",
	"kobold": "KOBOLD", "lord": "LORD", "pharaoh": "PHARAOH", "exorcist": "EXORCIST",
	"horsesamurai": "MOUNTED SAMURAI", "druid": "DRUID", "immortal": "IMMORTAL",
	"deathknight": "DEATH KNIGHT", "blacksmith": "BLACKSMITH", "farmer": "FARMER", "tiger": "TIGER", "wtiger": "WHITE TIGER",
	"judge": "JUDGE", "slime": "SLIME", "demon": "DEMON", "imp": "IMP", "succubus": "SUCCUBUS",
	"banshee": "BANSHEE", "acrobat": "ACROBAT", "clown": "CLOWN", "slimegirl": "SLIME GIRL",
	"harpy": "HARPY", "angel": "ANGEL", "fury": "FURY", "valkyrie": "VALKYRIE",
	"necromancer": "NECROMANCER", "merman": "MERMAN", "lamia": "LAMIA", "samurai": "SAMURAI",
	"balrog": "BALROG", "centaur": "CENTAUR", "hussar": "WINGED HUSSAR", "hoplite": "HOPLITE",
	"executioner": "EXECUTIONER", "slinger": "SLINGER", "amazon": "CENTAUR AMAZON", "centauress": "CENTAURESS",
	"caveman": "CAVEMAN", "oni": "ONI", "dullahan": "DULLAHAN", "horseman": "HEADLESS HORSEMAN",
	"kitsune": "KITSUNE", "gorgon": "GORGON", "siren": "SIREN", "mermaid": "MERMAID", "basilisk": "BASILISK", "cockatrice": "COCKATRICE", "tengu": "TENGU", "alchemist": "ALCHEMIST", "gravedigger": "GRAVEDIGGER", "miner": "MINER", "fallen": "FALLEN ANGEL", "eaglewarrior": "EAGLE WARRIOR", "vampire": "VAMPIRE", "minoknight": "MINOTAUR KNIGHT", "horseknight": "HORSE KNIGHT", "demonlord": "DEMON LORD", "saboteur": "SABOTEUR", "maori": "MAORI WARRIOR", "maid": "MAID", "archmage": "ARCHMAGE", "buccaneer": "BUCCANEER", "skald": "SKALD", "abyssal": "ABYSSAL", "kraken": "KRAKEN", "snailknight": "SNAIL KNIGHT", "lizwitch": "LIZARDMAN WITCH", "lizbandit": "LIZARDMAN BANDIT", "golem": "GOLEM", "skeleton": "SKELETON", "skelarcher": "SKELETON ARCHER", "skelrider": "SKELETON RIDER", "matador": "MATADOR", "poledancer": "POLE DANCER", "prisoner": "PRISONER", "blowdart": "BLOWDART HUNTER", "mamluk": "MAMLUK", "muaythai": "MUAY THAI FIGHTER", "rajput": "RAJPUT", "hashashin": "HASHASHIN", "vamphunter": "VAMPIRE HUNTER", "lionman": "LIONMAN", "treant": "TREANT", "hydra": "HYDRA", "zombie": "ZOMBIE", "wyvern": "WYVERN", "gobtower": "GOBLIN TOWER", "urumi": "URUMI WARRIOR", "mummy": "MUMMY", "onmyoji": "ONMYOJI", "koboldshaman": "KOBOLD SHAMAN", "faceless": "FACELESS", "vandal": "VANDAL", "telekinetic": "TELEKINETIC", "mimic": "MIMIC", "slimey": "SLIMEY", "outlaw": "OUTLAW", "spy": "SPY", "gobslinger": "GOBLIN SLINGER", "highlander": "HIGHLANDER", "berserker": "BERSERKER", "magitek": "MAGITEK ENGINEER", "mgolem": "MAGITEK GOLEM", "khan": "KHAN", "centurion": "CENTURION", "jitte": "JITTE OFFICER", "elfmage": "HIGH ELF MAGITEK SWORDSMAN", "yamabushi": "YAMABUSHI", "jaguar": "JAGUAR WARRIOR", "dogsoldier": "DOG SOLDIER", "dryad": "DRYAD", "cossack": "COSSACK", "magister": "HIGH ELF MAGISTER", "spider": "GIANT SPIDER", "ox": "OX", "gnomeng": "GNOME ENGINEER", "sasquatch": "SASQUATCH", "xiaolin": "XIAOLIN",
	"drider": "DRIDER", "meteorhammer": "METEOR HAMMER", "nun": "NUN", "plainsrider": "PLAINS RIDER",
	"spiderrider": "GOBLIN SPIDER RIDER", "skelpirate": "SKELETON PIRATE", "chirurgion": "CHIRURGION", "wuxia": "WUXIA", "sphinx": "SPHINX", "trex": "T-REX", "diver": "DIVER", "katar": "KATAR MASTER", "draugr": "DRAUGR",
	"opera": "VIKING OPERA SINGER", "flower": "FLOWER MONSTER", "paladin": "PALADIN", "trooper": "MAGITEK TROOPER",
	"agojie": "AGOJIE", "shotelai": "SHOTELAI", "chasqui": "CHASQUI", "maasai": "MAASAI WARRIOR", "taseti": "TA-SETI",
	"luchador": "LUCHADOR", "sharktooth": "SHARK-TOOTH WARRIOR", "falxman": "FALXMAN", "hwarang": "HWARANG", "nihang": "NIHANG",
	"capoeirista": "CAPOEIRISTA", "scribe": "SCRIBE", "varangian": "VARANGIAN GUARD", "tlingit": "TLINGIT WARRIOR", "praetorian": "PRAETORIAN GUARD",
	"woodelf": "WOOD ELF", "seaelf": "SEA ELF CORSAIR", "lowelf": "LOW-ELF", "darkelf": "DARK ELF",
	"fairy": "FAIRY", "cyclops": "CYCLOPS", "ogre": "OGRE", "hobgoblin": "HOBGOBLIN",
	"fairylady": "FAIRY LADY", "orc": "ORC", "jiangshi": "JIANGSHI", "gnomemech": "GNOME MECHANIST",
	"wyrm": "WYRM", "troll": "TROLL", "caveelf": "CAVE ELF", "holidayelf": "HOLIDAY ELF",
	"zebrarider": "ZEBRA RIDER", "fairyknight": "FAIRY KNIGHT", "abomination": "ABOMINATION", "orcarcher": "ORC ARCHER", "sheriff": "SHERIFF", "lumberjack": "LUMBERJACK",
	"knuckleduster": "KNUCKLEDUSTER", "hussite": "HUSSITE", "cataphract": "CATAPHRACT", "inuit": "INUIT",
	"crab": "GIANT ENEMY CRAB", "triceratops": "TRICERATOPS", "cerberus": "CERBERUS", "frosttroll": "FROST TROLL",
	"henshin": "HENSHIN HERO", "henshinpink": "HENSHIN HEROINE", "mime": "MIME", "frankenstein": "FRANKENSTEIN",
	"sumo": "SUMO WRESTLER", "platokles": "PANKRATIAST", "jeetkunedo": "JEET KUNE DO FIGHTER", "drunkenfist": "DRUNKEN MASTER", "kungfu": "KUNG FU MASTER", "nunchaku": "NUNCHAKU FIGHTER", "monkeyking": "MONKEY KING", "boxer": "BOXER", "bodyguard": "BODYGUARD", "superhero": "SUPERHERO",
	"kensei": "KENSEI", "hookswords": "HOOK SWORD MASTER", "nuxia": "NUXIA", "persianrogue": "PERSIAN ROGUE", "kopesh": "KHOPESH WARRIOR", "gentleman": "GENTLEMAN", "keyblader": "KEYBLADER", "kyoshi": "KYOSHI WARRIOR", "goblinrogue": "GOBLIN ROGUE", "goblinduelist": "GOBLIN DUELIST",
	"akuso": "AKUSO", "halberdier": "HALBERDIER", "swissguard": "SWISS GUARD", "templar": "TEMPLAR", "secutor": "SECUTOR", "retiarius": "RETIARIUS", "pharaonguard": "PHARAONIC GUARD", "demigod": "DEMIGOD", "amazonwarrior": "AMAZON", "toysoldier": "TOY SOLDIER",
	"goblinberserker": "GOBLIN BERSERKER", "gambler": "GAMBLER",
	"caveelfsentinel": "CAVE ELF SENTINEL", "lowelfthief": "LOW ELF THIEF", "darkelfrogue": "DARK ELF ROGUE", "seaelfwitch": "SEA ELF WITCH", "snowelf": "SNOW ELF MAIDEN", "snowelfknight": "SNOW ELF KNIGHT", "fireelf": "FIRE ELF", "starelf": "STAR ELF SHAMAN", "greenelf": "GREEN ELF", "yukionna": "YUKI-ONNA", "fangtian": "HALBERD WARLORD", "tiefutu": "IRON PAGODA", "slinghorse": "SLING RIDER", "flailhorse": "FLAIL RIDER", "chariot": "CHARIOTEER", "centaurknight": "CENTAUR KNIGHT", "unicorn": "UNICORN MAIDEN", "pegasusmage": "PEGASUS SAGE", "harrier": "HARRIER", "tigerrider": "TIGER RIDER", "elkrider": "ELK RIDER", "sledrider": "SLED RIDER", "lizdrake": "LIZARDMAN RIDER", "demonrider": "DEMON RIDER", "tritonrider": "TRITON FISH RIDER", "triton": "TRITON",
	"komuso": "KOMUSO", "maestro": "MAESTRO", "conch": "CONCH CALLER", "harpyharpist": "HARPY HARPIST", "demonguitar": "DEMON GUITARIST", "bellydancer": "BELLY DANCER", "illusionist": "ILLUSIONIST", "dominatrix": "DOMINATRIX", "gaucho": "GAUCHO",
	"philosopher": "PHILOSOPHER", "strategist": "SCHOLAR GENERAL", "enlightened": "ENLIGHTENED ONE", "saci": "SACI", "shaman": "SHAMAN", "orcshaman": "ORC SHAMAN", "medium": "MEDIUM", "ifrit": "IFRIT", "nereid": "NEREID", "pyriad": "PYRIAD", "nymph": "NYMPH", "ghost": "GHOST", "poltergeist": "POLTERGEIST", "genie": "GENIE", "ghoul": "GHOUL", "giantghoul": "GIANT GHOUL", "ghoulpoderio": "GHOUL PODERIO", "ghoullorde": "GHOUL LORDE", "lich": "LICH", "scarecrow": "SCARECROW",
	"giantrat": "GIANT RAT", "shark": "SHARK", "mammoth": "MAMMOTH", "giantscorpion": "GIANT SCORPION", "lion": "LION", "killerrabbit": "KILLER RABBIT", "rhino": "RHINO", "hippo": "HIPPO", "boar": "BOAR", "jellyfish": "JELLYFISH", "manticore": "MANTICORE", "kangaroo": "KANGAROO",
	"kaiju": "KAIJU", "tarrasque": "TARRASQUE", "sandworm": "SANDWORM", "dracolich": "DRACOLICH", "behemoth": "BEHEMOTH", "fiend": "FIEND", "hekatonkheir": "HEKATONKHEIR", "asura": "ASURA", "wargod": "GOD OF COMBAT",
	"boogieman": "BOOGIEMAN", "doppelganger": "DOPPELGANGER", "slimeshifter": "SLIME SHIFTER", "mushroom": "MUSHROOM MONSTER",
	"ikkoikki": "IKKO-IKKI", "onnabugeisha": "ONNA-BUGEISHA", "terracotta": "TERRACOTTA WARRIOR", "princess": "PRINCESS", "stratioti": "STRATIOTI",
	"ghostmage": "GHOST MAGE", "prophet": "PROPHET", "standuser": "STAND USER", "fireworker": "FIREWORKER", "magitekknight": "MAGITEK KNIGHT", "lindworm": "LINDWORM", "hellbound": "HELLBOUND", "kasaobake": "KASA-OBAKE", "eldritch": "ELDRITCH TERROR",
	"serialkiller": "SERIAL KILLER", "enigma": "ENIGMA", "giantboomerang": "GIANT BOOMERANG", "sludge": "SLUDGE MONSTER", "chainsawelf": "CHAINSAW LOW ELF", "hylian": "HYLIAN HERO",
	"apparition": "APPARITION", "barbarian": "BARBARIAN", "painter": "PAINTER", "warden": "WARDEN", "saint": "SAINT", "fisherman": "FISHERMAN", "gnoll": "GNOLL", "stegosaur": "STEGOSAUR",
	"imposter": "IMPOSTER", "ankylosaur": "ANKYLOSAURUS", "cactus": "CACTUS MONSTER", "mandrake": "MANDRAKE", "seaserpent": "SEA SERPENT", "giantfrog": "GIANT FROG", "chimera": "CHIMERA", "bugbear": "BUGBEAR",
	"scissor": "SCISSOR", "chef": "CHEF", "seamstress": "SEAMSTRESS", "ronin": "RONIN", "pikeman": "PIKEMAN", "flagbearer": "FLAGBEARER", "sniper": "SNIPER", "sidekick": "SIDEKICK", "longbowman": "LONGBOWMAN", "delinquent": "DELINQUENT",
	"willowisp": "WILL-O'-WISP", "wraith": "WRAITH", "specter": "SPECTER", "shinigami": "SHINIGAMI", "pureone": "PURE ONE", "revenant": "REVENANT", "wight": "WIGHT", "skelknight": "SKELETON KNIGHT",
	"darkmage": "DARK MAGE", "warlock": "WARLOCK", "sorcerer": "SORCERER", "wizard": "WIZARD", "mathemagician": "MATHEMAGICIAN", "sylph": "SYLPH", "sprite": "SPRITE", "snowman": "SNOWMAN", "icelady": "ICELADY",
	"livingmirror": "LIVING MIRROR", "mirrorknight": "MIRROR KNIGHT", "mirrorslime": "MIRROR SLIME", "thespian": "THESPIAN", "disguisemaster": "MASTER OF DISGUISE",
	"knight": "KNIGHT", "squire": "SQUIRE", "spellsword": "SPELLSWORD", "runeknight": "RUNE KNIGHT", "ranger": "RANGER", "hunter": "HUNTER", "trapper": "TRAPPER", "thief": "THIEF",
	"kyubi": "KYUBI", "tanuki": "TANUKI", "nekomata": "NEKOMATA", "wildborn": "WILDBORN", "pigman": "PIGMAN", "moleman": "MOLEMAN", "saurian": "HORNED SAURIAN", "saurianf": "LONGNECK SAURIAN", "reptilian": "REPTILIAN", "leprechaun": "LEPRECHAUN", "gnomewitch": "GNOME WITCH",
	"cupid": "CUPID", "harpyknight": "HARPY KNIGHT", "garuda": "GARUDA", "owly": "OWLY", "owlysamurai": "OWLY SAMURAI", "apis": "APIS", "gargoyle": "GARGOYLE", "giantbat": "GIANT BAT", "eagle": "EAGLE", "phoenix": "PHOENIX",
	"chukonu": "CHU-KO-NU", "cangaceiro": "CANGACEIRO", "bandeirante": "BANDEIRANTE", "hitman": "HITMAN", "mafiadon": "DON", "detective": "DETECTIVE", "astronaut": "ASTRONAUT", "alien": "ALIEN", "magidrone": "MAGITEK DRONE", "boomerang": "BOOMERANG HUNTER", "satyr": "SATYR",
}
## Who the player controls (right side), same names as above; default Corin.
## P cycles it.
@export_enum("hero", "sword", "axe", "axeman", "spear", "footman", "bow", "bowman","staff", "bostaff", "mage", "horse", "horsesword", "horseaxe", "horsebow", "horsestaff", "camel", "drake", "pegasus", "armor", "rogue", "fencer", "witch", "dancer", "priest", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "bear", "polarbear", "assassin", "gryphon", "phantom", "elephant", "wolf", "direwolf", "viking", "brigand", "corsair", "dragon", "werewolf", "reaper", "psychic", "gladiator", "reindeer", "flail", "fishrider", "ninja", "minotaur", "jester", "harlequin", "pirate", "horsemage", "dragoon", "einherjar", "camelsword", "janissary", "musketeer", "nightlady", "lizard", "goblin", "bearrider", "crossbow", "bayonet", "martial", "gunslinger", "birdrider", "magigirl", "dmagigirl", "wolfrider", "bard", "inquisitor", "artificer", "merchant", "miko", "elder", "gnome", "birdarcher", "zulu", "mistress", "kunoichi", "sohei", "deepcaller", "plaguedoc", "witchhunter", "ringmaster", "yeti", "occultist", "monk", "gazer", "landsknecht", "cowboy", "adventurer", "kobold", "lord", "pharaoh", "exorcist", "horsesamurai", "druid", "immortal", "deathknight", "blacksmith", "farmer", "tiger", "wtiger", "judge", "slime", "demon", "imp", "succubus", "banshee", "acrobat", "clown", "slimegirl", "harpy", "angel", "fury", "valkyrie", "necromancer", "merman", "lamia", "samurai", "balrog", "centaur", "hussar", "hoplite", "executioner", "slinger", "amazon", "centauress", "caveman", "oni", "dullahan", "horseman", "kitsune", "gorgon", "siren", "mermaid", "basilisk", "cockatrice", "tengu", "alchemist", "gravedigger", "miner", "fallen", "eaglewarrior", "vampire", "minoknight", "horseknight", "demonlord", "saboteur", "maori", "maid", "archmage", "buccaneer", "skald", "abyssal", "kraken", "snailknight", "lizwitch", "lizbandit", "golem", "skeleton", "skelarcher", "skelrider", "matador", "poledancer", "prisoner", "blowdart", "mamluk", "muaythai", "rajput", "hashashin", "vamphunter", "lionman", "treant", "hydra", "zombie", "wyvern", "gobtower", "urumi", "mummy", "onmyoji", "koboldshaman", "faceless", "vandal", "telekinetic", "mimic", "slimey", "outlaw", "spy", "gobslinger", "highlander", "berserker", "magitek", "mgolem", "khan", "centurion", "jitte", "elfmage", "yamabushi", "jaguar", "dogsoldier", "dryad", "cossack", "magister", "spider", "ox", "gnomeng", "sasquatch", "xiaolin", "drider", "meteorhammer", "nun", "plainsrider", "spiderrider", "skelpirate", "chirurgion", "wuxia", "sphinx", "trex", "diver", "katar", "draugr", "opera", "flower", "paladin", "trooper", "agojie", "shotelai", "chasqui", "maasai", "taseti", "luchador", "sharktooth", "falxman", "hwarang", "nihang", "capoeirista", "scribe", "varangian", "tlingit", "praetorian", "woodelf", "seaelf", "lowelf", "darkelf", "fairy", "cyclops", "ogre", "hobgoblin", "fairylady", "orc", "jiangshi", "gnomemech", "wyrm", "troll", "caveelf", "holidayelf", "zebrarider", "fairyknight", "abomination", "orcarcher", "sheriff", "lumberjack", "knuckleduster", "hussite", "cataphract", "inuit", "henshin", "henshinpink", "mime", "frankenstein", "crab", "triceratops", "cerberus", "frosttroll", "sumo", "platokles", "jeetkunedo", "drunkenfist", "kungfu", "nunchaku", "monkeyking", "boxer", "bodyguard", "superhero", "kensei", "hookswords", "nuxia", "persianrogue", "kopesh", "gentleman", "keyblader", "kyoshi", "goblinrogue", "goblinduelist", "akuso", "halberdier", "swissguard", "templar", "secutor", "retiarius", "pharaonguard", "demigod", "amazonwarrior", "toysoldier", "goblinberserker", "gambler", "caveelfsentinel", "lowelfthief", "darkelfrogue", "seaelfwitch", "snowelf", "snowelfknight", "fireelf", "starelf", "greenelf", "yukionna", "fangtian", "tiefutu", "slinghorse", "flailhorse", "chariot", "centaurknight", "unicorn", "pegasusmage", "harrier", "tigerrider", "elkrider", "sledrider", "lizdrake", "demonrider", "tritonrider", "triton", "chukonu", "cangaceiro", "bandeirante", "hitman", "mafiadon", "detective", "astronaut", "alien", "magidrone", "boomerang", "satyr", "komuso", "maestro", "conch", "harpyharpist", "demonguitar", "bellydancer", "illusionist", "dominatrix", "gaucho", "philosopher", "strategist", "enlightened", "saci", "shaman", "orcshaman", "medium", "ifrit", "nereid", "pyriad", "nymph", "ghost", "poltergeist", "genie", "ghoul", "giantghoul", "ghoulpoderio", "ghoullorde", "lich", "scarecrow", "cupid", "harpyknight", "garuda", "owly", "owlysamurai", "apis", "gargoyle", "giantbat", "eagle", "phoenix", "giantrat", "shark", "mammoth", "giantscorpion", "lion", "killerrabbit", "rhino", "hippo", "boar", "jellyfish", "manticore", "kangaroo", "kyubi", "tanuki", "nekomata", "wildborn", "pigman", "moleman", "saurian", "saurianf", "reptilian", "leprechaun", "gnomewitch", "kaiju", "tarrasque", "sandworm", "dracolich", "behemoth", "fiend", "hekatonkheir", "asura", "wargod", "boogieman", "doppelganger", "slimeshifter", "mushroom", "ikkoikki", "onnabugeisha", "terracotta", "princess", "stratioti", "ghostmage", "prophet", "standuser", "fireworker", "magitekknight", "lindworm", "hellbound", "kasaobake", "eldritch", "serialkiller", "enigma", "giantboomerang", "sludge", "chainsawelf", "hylian", "apparition", "barbarian", "painter", "warden", "saint", "fisherman", "gnoll", "stegosaur", "imposter", "ankylosaur", "cactus", "mandrake", "seaserpent", "giantfrog", "chimera", "bugbear", "knight", "squire", "spellsword", "runeknight", "ranger", "hunter", "trapper", "thief", "scissor", "chef", "seamstress", "ronin", "pikeman", "flagbearer", "sniper", "sidekick", "longbowman", "delinquent", "willowisp", "wraith", "specter", "shinigami", "pureone", "revenant", "wight", "skelknight", "darkmage", "warlock", "sorcerer", "wizard", "mathemagician", "sylph", "sprite", "snowman", "icelady", "livingmirror", "mirrorknight", "mirrorslime", "thespian", "disguisemaster", "mix") var player_class := "hero"
static var player_override := ""
## Battle backdrop: "plains", "desert", "snow" (a snowy mountain pass),
## "forest", "colosseum", "castle" (a torch-lit hall), "cave", "volcano",
## "bridge" (a rope bridge over a canyon), "swamp", "throne" (the throne room),
## "town", "beach", "ship" (the deck of a ship at sea), "garden" (a hedge
## garden), "foyer" (a mansion foyer), "graveyard", "ruins" (temple ruins),
## "skyisle" (a floating island), "frozenlake" (under the aurora), "bamboo",
## "sakura" (cherry blossoms), "autumn", "dungeon", "library", "tavern", "mine",
## "underwater", "airship", "crystal" (a crystal cave), "wheat", "pyramid",
## "crossroads", "western", "abyss", "battlefield" (an old battlefield),
## "ramparts" (castle ramparts), "tomb" (a pharaoh's tomb), "pineforest",
## "catacombs", "warzone" (a battle in full swing), "bifrost" (the rainbow
## bridge), "valhalla", "dojo", "jungle", "icepalace", "haunted" (a haunted
## mansion), "traintop" (on a speeding train), "alley", "spacestation",
## "coralreef", "clocktower" (inside the clockwork), "cathedral", "starfountain"
## (a fountain under the stars), "faerie" (a faerie glade), "volcanofort"
## (a volcano fortress), "oasis" (a desert oasis), "sunkenship", "arena" (a
## night tournament ring), "hauntedforest", "skytemple", "glacier", "bazaar"
## (a market bazaar), "shaolin" (a shaolin temple courtyard),
## "succubuscity" (a neon cyberpunk city in the underworld), "piratecove",
## "mushroomforest", "canyon" (a desert canyon), "lighthouse", "fairykingdom",
## "ghostship" (a haunted pirate ship), "volcanoisland", "skycastle", "circus",
## "underworldwastes", "hauntedcastle", "snowvillage", "swamptemple",
## "clifftop" (a cliff overlook), "crystalcity" (an underworld city of crystal
## towers), "gnometown", "dragonlair", "ancientlibrary", "nightbazaar" (a
## desert bazaar at night), "sandpit" (a cave pit under the desert), "leviathan"
## (inside a leviathan), "babel" (the tower of babel), "elvencity", "tundra"
## (a frozen tundra), "steamfactory" (a steampunk factory), "wizardtower",
## "hauntedlighthouse", "skyport" (a sky pirate port), "coralpalace", "ropebridge"
## (over a misty ravine), "farmtown", "taiga" (taiga woods), "labyrinth" (the
## minotaur's), "icecave", "burningtown", "sunkentemple", "tentaclepit",
## "warroom", "ghoulwastes" (endless night over white sand), "necropolis" (a
## ruined city overrun by the dead), "onsen" (a mountain hot spring), "dohyo"
## (a sumo ring), "cloister" (a monastery's), "whitevoid" (an ink-and-paper
## afterlife), "carnaval" (a parade at night), "caatinga" (the dry backlands),
## "pampas", "classroom", "magicschool" (its practice yard), "gallery" (an old
## salon), "hauntedhouse" (outside one), "manorgarden" (a manor's front garden),
## "catwalk" (a fashion runway), "fleshcave" (inside a tentacle pit), "slimebirth"
## (a grotto where slimes are born), "underworldocean" (a shoreless black sea),
## "sanctum" (a temple's sealed heart), "wildfire", "worldtree" (on a root of it),
## "olympus", "moon" (its surface, with a palace and a rabbit), "cyberspace",
## "submarine" (its control room), "winecellar", "attic", "skyscraper" (its roof),
## "underisle" (a rope town under a floating island), "icewall", "frozenkingdom",
## "giantskeleton", "punishment" (the fields of), "magitekundercity", "terracotta"
## (the army's pit), "ufocornfield", "prisoncell", "stands" (a stadium's seats),
## "shadyundercity" (a black market in old tunnels), "watermirror" (a dream lake,
## apart from "saltflats"), "dinolands" (a lost-world plateau, apart from
## "prehistoric") or "mix" (random every battle). B cycles it.
@export_enum("plains", "desert", "snow", "forest", "colosseum", "castle", "cave", "volcano", "bridge", "swamp", "throne", "town", "beach", "ship", "garden", "foyer", "graveyard", "ruins", "skyisle", "frozenlake", "bamboo", "sakura", "autumn", "dungeon", "library", "tavern", "mine", "underwater", "airship", "crystal", "wheat", "pyramid", "crossroads", "western", "abyss", "battlefield", "ramparts", "tomb", "pineforest", "catacombs", "warzone", "bifrost", "valhalla", "dojo", "jungle", "icepalace", "haunted", "traintop", "alley", "spacestation", "coralreef", "clocktower", "cathedral", "starfountain", "faerie", "volcanofort", "oasis", "sunkenship", "arena", "hauntedforest", "skytemple", "glacier", "bazaar", "shaolin", "succubuscity", "piratecove", "mushroomforest", "canyon", "lighthouse", "fairykingdom", "ghostship", "volcanoisland", "skycastle", "circus", "underworldwastes", "hauntedcastle", "snowvillage", "swamptemple", "clifftop", "crystalcity", "gnometown", "dragonlair", "ancientlibrary", "nightbazaar", "sandpit", "leviathan", "babel", "elvencity", "tundra", "steamfactory", "wizardtower", "hauntedlighthouse", "skyport", "coralpalace", "ropebridge", "farmtown", "taiga", "labyrinth", "icecave", "burningtown", "sunkentemple", "tentaclepit", "warroom", "ghoulwastes", "necropolis", "ninjavillage", "backrooms", "stonebridge", "stream", "northpole", "christmasplaza", "candymountain", "cathedralsquare", "ritualchamber", "duelinghall", "foggylake", "savannah", "islandturtle", "steppe", "demoncastle", "bonfire", "canalcity", "highlands", "underworldfreeze", "cagematch", "festival", "bullring", "foxshrine", "aztectemple", "alamut", "kraal", "oniisland", "legioncamp", "mountainpass", "marae", "courtgarden", "ballroom", "prisonyard", "nightclub", "rooftops", "chapelyard", "mamlukcitadel", "forge", "manorkitchen", "tengupeak", "eldertree", "snowglobe", "mirrorhall", "magitekfoundry", "courthouse", "greatwall", "treasurevault", "caldera", "cloudsea", "searock", "favela", "toybox", "dungeonpunk", "theater", "escher", "spiderparlor", "alchemylab", "gorgongarden", "prehistoric", "angkor", "riceterraces", "giantchess", "museum", "saltflats", "tulipfields", "dreamscape", "demonsubway", "dragonvalley", "lakepalace", "hornocal", "socotra", "aquarium", "planetarium", "novisvania", "swamptown", "logcabin", "magitekcity", "skyline", "greenhouse", "deathcage", "styx", "flyloft", "diveheart", "westtracks", "trainstation", "onsen", "dohyo", "cloister", "whitevoid", "carnaval", "caatinga", "pampas", "classroom", "magicschool", "gallery", "hauntedhouse", "manorgarden", "catwalk", "fleshcave", "slimebirth", "underworldocean", "sanctum", "wildfire", "worldtree", "olympus", "moon", "cyberspace", "submarine", "winecellar", "attic", "skyscraper", "underisle", "icewall", "frozenkingdom", "giantskeleton", "punishment", "magitekundercity", "terracotta", "ufocornfield", "prisoncell", "stands", "shadyundercity", "bloodswamp", "treehouse", "playground", "hideout", "wonderland", "firearena", "beachresort", "hive", "watermirror", "iceberg", "giantstatue", "castlesiege", "funhouse", "stonehenge", "easterisland", "dinolands", "canvas", "fishingdocks", "bladefield", "maelstrom", "karstriver", "lavender", "fairychimneys", "glowshore", "meteorcrater", "tornadoeye", "junkyard", "oilrig", "cloudterraces", "hanggardens", "saltcathedral", "rosefacade", "arcade", "diner", "hospital", "witchhut", "banquet", "musicbox", "lilypond", "heavensgate", "asteroids", "eventhorizon", "psychiclab", "worldsend", "dripstone", "geysers", "yomi", "waterfall", "windmill", "dam", "fireflymeadow", "kowloon", "burrows", "parlorcar", "supermarket", "underworldabyss", "avalon", "guerrillatunnel", "caravan", "igloo", "voidbetween", "rookery", "menagerie", "gallows", "mix") var stage_choice := "plains"
static var stage_override := ""
## The stage's look: another time of day or other weather, for the stages that
## have one (STAGE_LOOKS in looks.gd). "day" is the stage as painted; "auto" is
## that too, except that a "mix" stage rolls a look now and then. V cycles it.
@export_enum("auto", "day", "dusk", "night", "rain", "snow", "fog") var look_choice := "auto"
static var look_override := ""
static var hp_style := 0  # index into HP_STYLES
static var battle_seed := 0  # the seed of the current random battle (or Best of X match); G shows it
static var replay_seed := false  # the next random battle reuses battle_seed (R, or --seed N)
static var header_hidden := false  # T hides the caption strip at the top
static var shorts := false  # L (or `-- --shorts`): the tall 9:16 phone layout, the fight in the middle (ui.gd)
## The title screen (title.gd): up at launch, and Esc from a battle brings it back. Like select_step it survives the reload.
static var title_on := false
static var title_page := ""  # "" = the menu, "records" = the records page
static var title_bo := 3  # the Best of X length the title starts
static var title_seed := ""  # a seed typed on the title: the next battle or match uses it ("" = a fresh one)
static var next_mode: Dictionary = {}  # the mode _main() starts next: a new one from the title, or a saved one (RESUME)
static var title_koth := 10  # King of the Hill: how many fighters (0 = the whole pool)
static var title_robin := 8  # round robin: how many fighters
static var title_bracket := 16  # bracket: how many fighters (0 = the whole pool)
static var tourney_len := 0  # tournament fights: 0 = single battles, else Best of 3, 5 or 7
static var robin_legs := 1  # round robin: how many times each pairing meets
static var bracket_seeding := "random"  # bracket seeds: "random", "sim" (tools/balance results) or "pool" (the pool's order)
static var stage_rule := ""  # the stages modes roll from: "" = as chosen (stage select), "random" = any, else a STAGE_TAGS tag
static var archive_file := ""  # the archived tournament the title's archive page has open
## The fighter pool (the select screen's POOL page): random picks of fighter come from it. Empty = the whole cast.
static var fighter_pool: Array = []
static var pool_n := 8  # how many fighters RANDOM N puts in the pool
static var settings_loaded := false
static var records := {}  # random-battle records, saved in RECORDS_FILE (see _load_records in scenes.gd)
static var records_loaded := false
const RECORDS_FILE := "user://records.json"
const SETTINGS_FILE := "user://settings.json"  # speed, HP bar, layout, Best of X length, the fighter pool
const ARCHIVE_DIR := "user://archive"  # finished tournaments, one JSON file each (see _archive_mode in scenes.gd)
const SIM_RATES_FILE := "res://data/sim_winrates.json"  # class id -> sim win %, from tools/balance/export_winrates.py
const MODE_FILE := "user://mode.json"  # the mode in progress, saved after every fight (see _run_mode in scenes.gd)
const RULES_VERSION := 1  # raise when the battle rules change: saved modes and seeds from older rules will not replay
static var match_len := 0 # Best of X: 0 = single battles, else 3, 5 or 7 rounds (the M key)
const MATCH_LENS := [0, 3, 5, 7]
## The character select screen (select.gd). select_step: 0 = not up, 1 = choosing YOU, 2 = choosing the FOE, 3 = editing the fighter pool.
## All of it lives in statics so it survives the scene reload that opens and closes the screen.
static var select_step := 0
static var select_query := ""  # the search box
static var select_sort := 0  # index into SEL_SORTS
static var select_pick := "mix"  # the YOU pick, held while choosing the foe
static var select_id := ""  # the class under the cursor
static var select_return := ""  # the scene C was pressed in; Esc goes back to it
static var select_booted := false  # the first _ready() has run (--select only opens the screen then)
static var stagesel_on := false  # the stage select screen is up (select.gd); like select_step, it survives the reload
static var stagesel_query := ""
static var stagesel_id := ""  # the stage under the cursor
static var stagesel_look := "day"  # the look being previewed on it
static var select_fit: Dictionary = {}  # class id -> the Rect2 its idle figure covers, measured once per run
const STAGE_MODES := ["plains", "desert", "snow", "forest", "colosseum", "castle", "cave", "volcano", "bridge", "swamp", "throne", "town", "beach", "ship", "garden", "foyer", "graveyard", "ruins", "skyisle", "frozenlake", "bamboo", "sakura", "autumn", "dungeon", "library", "tavern", "mine", "underwater", "airship", "crystal", "wheat", "pyramid", "crossroads", "western", "abyss", "battlefield", "ramparts", "tomb", "pineforest", "catacombs", "warzone", "bifrost", "valhalla", "dojo", "jungle", "icepalace", "haunted", "traintop", "alley", "spacestation", "coralreef", "clocktower", "cathedral", "starfountain", "faerie", "volcanofort", "oasis", "sunkenship", "arena", "hauntedforest", "skytemple", "glacier", "bazaar", "shaolin", "succubuscity", "piratecove", "mushroomforest", "canyon", "lighthouse", "fairykingdom", "ghostship", "volcanoisland", "skycastle", "circus", "underworldwastes", "hauntedcastle", "snowvillage", "swamptemple", "clifftop", "crystalcity", "gnometown", "dragonlair", "ancientlibrary", "nightbazaar", "sandpit", "leviathan", "babel", "elvencity", "tundra", "steamfactory", "wizardtower", "hauntedlighthouse", "skyport", "coralpalace", "ropebridge", "farmtown", "taiga", "labyrinth", "icecave", "burningtown", "sunkentemple", "tentaclepit", "warroom", "ghoulwastes", "necropolis", "ninjavillage", "backrooms", "stonebridge", "stream", "northpole", "christmasplaza", "candymountain", "cathedralsquare", "ritualchamber", "duelinghall", "foggylake", "savannah", "islandturtle", "steppe", "demoncastle", "bonfire", "canalcity", "highlands", "underworldfreeze", "cagematch", "festival", "bullring", "foxshrine", "aztectemple", "alamut", "kraal", "oniisland", "legioncamp", "mountainpass", "marae", "courtgarden", "ballroom", "prisonyard", "nightclub", "rooftops", "chapelyard", "mamlukcitadel", "forge", "manorkitchen", "tengupeak", "eldertree", "snowglobe", "mirrorhall", "magitekfoundry", "courthouse", "greatwall", "treasurevault", "caldera", "cloudsea", "searock", "favela", "toybox", "dungeonpunk", "theater", "escher", "spiderparlor", "alchemylab", "gorgongarden", "prehistoric", "angkor", "riceterraces", "giantchess", "museum", "saltflats", "tulipfields", "dreamscape", "demonsubway", "dragonvalley", "lakepalace", "hornocal", "socotra", "aquarium", "planetarium", "novisvania", "swamptown", "logcabin", "magitekcity", "skyline", "greenhouse", "deathcage", "styx", "flyloft", "diveheart", "westtracks", "trainstation", "onsen", "dohyo", "cloister", "whitevoid", "carnaval", "caatinga", "pampas", "classroom", "magicschool", "gallery", "hauntedhouse", "manorgarden", "catwalk", "fleshcave", "slimebirth", "underworldocean", "sanctum", "wildfire", "worldtree", "olympus", "moon", "cyberspace", "submarine", "winecellar", "attic", "skyscraper", "underisle", "icewall", "frozenkingdom", "giantskeleton", "punishment", "magitekundercity", "terracotta", "ufocornfield", "prisoncell", "stands", "shadyundercity", "bloodswamp", "treehouse", "playground", "hideout", "wonderland", "firearena", "beachresort", "hive", "watermirror", "iceberg", "giantstatue", "castlesiege", "funhouse", "stonehenge", "easterisland", "dinolands", "canvas", "fishingdocks", "bladefield", "maelstrom", "karstriver", "lavender", "fairychimneys", "glowshore", "meteorcrater", "tornadoeye", "junkyard", "oilrig", "cloudterraces", "hanggardens", "saltcathedral", "rosefacade", "arcade", "diner", "hospital", "witchhut", "banquet", "musicbox", "lilypond", "heavensgate", "asteroids", "eventhorizon", "psychiclab", "worldsend", "dripstone", "geysers", "yomi", "waterfall", "windmill", "dam", "fireflymeadow", "kowloon", "burrows", "parlorcar", "supermarket", "underworldabyss", "avalon", "guerrillatunnel", "caravan", "igloo", "voidbetween", "rookery", "menagerie", "gallows", "mix"]
var stage := "plains"
var foes := {}
var allies := {}

var player: Fighter
var enemy: Fighter
var fx_layer := Node2D.new()
var ui_layer := Node2D.new()
var fx: Array = []
var flash := 0.0
var dim := 0.0
var fade := 1.0
var shake := 0.0
var t := 0.0
var caption := ""
var current := "chain"
var banner := ""
var banner_t := 0.0
# Best of X (see _run_match): one match is many rounds inside a single _main(), so these are not static
var match_on := false  # a match is being fought
var match_keep := false  # the next round keeps the same fighters and stage
var match_round := 0  # 1-based; past match_len it is Sudden Death
var match_p_wins := 0
var match_e_wins := 0
var match_draws := 0
var match_log: Array = []  # each finished round, in order: "p" (player won), "e" (foe won) or "d" (draw)
var match_done := false  # this round decided the match
var standings: Dictionary = {}  # while not empty: the mode between fights, shown by _draw_standings (ui.gd)
var run_mode: Dictionary = {}  # the mode _run_mode() is playing ({} = none); the HUD reads it
var standings_hold := false  # an arrow key was pressed over the standings: they stay up until Enter
var standings_go := false  # Enter: the standings close now
var bracket_col := 0  # the bracket view: the first round shown (Left/Right zoom out and in)
var bracket_top := 0  # the bracket view: the first entry shown of that round (Up/Down pan)
var first_striker: Fighter = null  # opens the next random battle unless Vantage decides (King of the Hill's champion)
var round_over := false  # the round reported its result (_round_result)
var round_winner: Fighter = null  # null = a draw
var battle_result := ""  # how the current battle ended: "p" (player won), "e" (foe won), "d" (draw), "" (not yet)
var replayed := false  # this random battle (or match) is a replay of a seed, so it is not added to the records
var in_fight := false # run_scene() is between its start and the end of its turns (Enter can skip then)
var skipping := 0  # Enter: 0 = watching, 1 = skipping this battle, 2 = skipping the rest of the Best of X match
const SKIP_SPEED := 120.0  # how fast a skipped battle runs (time_scale): hidden and silent, but the same fight
var active: Object = null
var dodge_far := false  # the blow being dodged is a shot or a spell (set by exchange()): dodges go back farther
var rng := RandomNumberGenerator.new()  # visuals only (sparks, shake, which animation plays); never decides a fight
var battle_rng := RandomNumberGenerator.new()  # every roll that can change a fight's outcome, seeded by battle_seed
var cancelled := {}  # Fighter -> true: their next attack is cancelled (Cancel)
var crit_at := -100.0  # when (in t) the last critical landed; stages can react to it
var landed := false  # some blow of the current turn connected


## Sound effects, from res://sfx/ (made by tools/sfx_synth.py; a missing file
## just stays silent).
## sfx("death") plays sfx/death.wav (or .ogg) on a free voice with a slight
## random pitch. A name in SFX_TUNING can instead pick one of several files and
## set its own volume (dB), pitch and gap. The same name asked for again within
## its gap (default SFX_GAP seconds) is skipped, so a burst of arcs or a flurry
## of light hits sounds once instead of stacking up.
const SFX_VOICES := 12
const SFX_GAP := 0.045
const SFX_TUNING := {
	"swing": {"files": ["swing1", "swing2", "swing3", "swing4"], "db": -3.0},
	"whoosh": {"files": ["swing2"], "pitch": 0.7, "db": -6.0, "gap": 0.25},
	"arrow": {"db": -2.0},
	"handaxe": {"db": -2.0},
	"throw": {"db": -2.0},
	"knife": {"files": ["handaxe"], "pitch": 1.3, "db": -3.0},
	"hit": {"files": ["hit1", "hit2", "hit3", "hit4"]},
	"light": {"files": ["hit1", "hit2"], "pitch": 1.2, "db": -7.0, "gap": 0.06},
	"miss": {"files": ["miss1", "miss2", "miss3"]},
	"crit": {"files": ["crit1", "crit2"]},
	"block": {"files": ["nodamage"]},
	"parry": {"files": ["nodamage"], "pitch": 1.15},
	"armor": {"db": -6.0},
	"coin": {"db": -4.0, "gap": 0.08},
	"click": {"db": -6.0},
	"cast": {"db": -4.0, "gap": 0.3},
	"thunder": {"gap": 0.5},
	"roar": {"gap": 0.6},
	"skill": {"db": -5.0, "gap": 0.2},
	"heal": {"db": -6.0, "gap": 0.02},
	"charge": {"db": -4.0},
	"leech": {"db": -5.0},
	"saw": {"db": -6.0, "gap": 0.12},
}
var _sfx_streams := {}  # file name -> AudioStream (null if missing)
var _sfx_voices: Array[AudioStreamPlayer] = []
var _sfx_next := 0
var _sfx_last := {}  # name -> msec it last played


func sfx(sound: String, pitch: float = 1.0, db: float = 0.0) -> void:
	if skipping > 0:
		return  # a skipped battle is silent
	var tune: Dictionary = SFX_TUNING.get(sound, {})
	var now := Time.get_ticks_msec()
	if now - int(_sfx_last.get(sound, -100000)) < float(tune.get("gap", SFX_GAP)) * 1000.0:
		return
	var files: Array = tune.get("files", [sound])
	var stream := _sfx_stream(files[randi() % files.size()])
	if stream == null:
		return
	_sfx_last[sound] = now
	if _sfx_voices.is_empty():
		for i in SFX_VOICES:
			var p := AudioStreamPlayer.new()
			add_child(p)
			_sfx_voices.append(p)
	var v := _sfx_voices[_sfx_next]
	_sfx_next = (_sfx_next + 1) % SFX_VOICES
	v.stream = stream
	v.volume_db = float(tune.get("db", 0.0)) + db
	v.pitch_scale = pitch * float(tune.get("pitch", 1.0)) * randf_range(0.95, 1.05) * SPEED_PITCH[game_speed]
	v.play()


func _sfx_stream(file: String) -> AudioStream:
	if not _sfx_streams.has(file):
		var found: AudioStream = null
		for ext in [".wav", ".ogg"]:
			if ResourceLoader.exists("res://sfx/" + file + ext):
				found = load("res://sfx/" + file + ext)
				break
		if found == null:
			push_warning("sfx: no res://sfx/%s.wav or .ogg" % file)
		_sfx_streams[file] = found
	return _sfx_streams[file]


## Wait a number of 60fps frames (respects the TAB speed). Awaiting our own
## signal means pending coroutines simply die when the scene is reloaded.
func wait(frames: float) -> void:
	var target := frames / 60.0 - 0.0001
	var el := 0.0
	while el < target:
		await tick
		el += tick_dt


## The time_scale to run at when not paused: the TAB speed, or SKIP_SPEED while a battle is skipped.
func _time_scale() -> float:
	return SKIP_SPEED if skipping > 0 else SPEEDS[game_speed]


## Start a random battle's (or a whole Best of X match's) rolls: reuse battle_seed when replaying, else draw a new one.
func _seed_battle() -> void:
	replayed = replay_seed
	if replay_seed:
		replay_seed = false
	else:
		battle_seed = randi()
	battle_rng.seed = battle_seed


# 3x5 pixel font
const FONT := {
	"0": "111101101101111", "1": "010110010010111", "2": "111001111100111", "3": "111001111001111",
	"4": "101101111001001", "5": "111100111001111", "6": "111100111101111", "7": "111001001010010",
	"8": "111101111101111", "9": "111101111001111",
	"A": "010101111101101", "B": "110101110101110", "C": "011100100100011", "D": "110101101101110",
	"E": "111100110100111", "F": "111100110100100", "G": "011100101101011", "H": "101101111101101",
	"I": "111010010010111", "J": "001001001101010", "K": "101101110101101", "L": "100100100100111",
	"M": "101111111101101", "N": "110101101101101", "O": "010101101101010", "P": "110101110100100",
	"Q": "010101101110011", "R": "110101110101101", "S": "011100010001110", "T": "111010010010010",
	"U": "101101101101111", "V": "101101101101010", "W": "101101111111101", "X": "101101010101101",
	"Y": "101101010010010", "Z": "111001010100111",
	"-": "000000111000000", ":": "000010000010000", "/": "001001010100100", "!": "010010010000010",
	".": "000000000000010", "'": "010010000000000",
}


func _text(ci: CanvasItem, s: String, pos: Vector2, sc: int, col: Color, outline: bool = false) -> void:
	if outline:
		var oc := Color(0.05, 0.03, 0.1, col.a)
		for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
			_text(ci, s, pos + o, sc, oc)
	var x := pos.x
	for ch in s:
		var g: String = FONT.get(ch, "")
		for i in g.length():
			if g[i] == "1":
				ci.draw_rect(Rect2(x + (i % 3) * sc, pos.y + int(i / 3.0) * sc, sc, sc), col)
		x += 4 * sc
