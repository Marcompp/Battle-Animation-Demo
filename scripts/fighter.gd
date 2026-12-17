extends Node2D
## A procedurally drawn swordsman. Poses are snapped key-frames (no tweening),
## the way SNES-era battle animations hold each cel for a few frames.
## All pose angles are in degrees, for a fighter facing right:
## 0 = forward, 90 = down, -90 = up, 180 = behind.

const S := 1.35  # draw scale of the figure
## Petrify: greys everything the figure draws toward a pale stone colour.
const STONE_SHADER := """shader_type canvas_item;
uniform float amount = 0.0;
void fragment() {
	float l = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	vec3 st = vec3(l * 0.75 + 0.14) * vec3(1.0, 0.97, 0.91);
	COLOR.rgb = mix(COLOR.rgb, st, amount);
}
"""
static var _stone_shader: Shader
const PIVOT := Vector2(0, -13)

const POSES := {
	"idle":       {"lean": 4,   "crouch": 1, "stance": 4,  "arm": 60,   "sword": -50},
	"ready":      {"lean": 14,  "crouch": 3, "stance": 7,  "arm": 35,   "sword": -15},
	"run":        {"lean": 32,  "crouch": 3, "stance": 8,  "arm": 120,  "sword": 165, "hair": 4},
	"run2":       {"lean": 30,  "crouch": 1, "stance": 2,  "arm": 115,  "sword": 172, "hair": 5},
	"windup":     {"lean": -8,  "crouch": 2, "stance": 8,  "arm": -125, "sword": -155, "hair": 2},
	"slash":      {"lean": 30,  "crouch": 5, "stance": 11, "arm": 40,   "sword": 65,  "hair": 4},
	"lowwind":    {"lean": 22,  "crouch": 5, "stance": 10, "arm": 110,  "sword": 150, "hair": 3},
	"slash_up":   {"lean": -4,  "crouch": 1, "stance": 8,  "arm": -55,  "sword": -75, "hair": 3},
	"hurt":       {"lean": -22, "crouch": 3, "stance": 6,  "arm": 85,   "sword": 125, "hair": -2},
	"dodge":      {"lean": -32, "crouch": 4, "stance": 9,  "arm": 55,   "sword": -25, "hair": 6},
	"crit_ready": {"lean": 0,   "crouch": 0, "stance": 3,  "arm": -80,  "sword": -90},
	"crit_dash":  {"lean": 48,  "crouch": 6, "stance": 13, "arm": 150,  "sword": 178, "hair": 7},
	"jump":       {"lean": -10, "crouch": 0, "stance": 2,  "arm": -70,  "sword": -85, "hair": 2},
	"plunge":     {"lean": 32,  "crouch": 0, "stance": 4,  "arm": 50,   "sword": 95,  "hair": -4},
	"through":    {"lean": 42,  "crouch": 6, "stance": 13, "arm": 15,   "sword": 8,   "hair": 7},
	"flick":      {"lean": 2,   "crouch": 1, "stance": 6,  "arm": 75,   "sword": 110, "hair": 1},
	"thrust_wind": {"lean": -6, "crouch": 3, "stance": 9,  "arm": 165,  "sword": 0,   "hair": 1},
	"thrust":     {"lean": 26,  "crouch": 4, "stance": 13, "arm": 10,   "sword": 0,   "hair": 4},
	"charge":     {"lean": 40,  "crouch": 5, "stance": 12, "arm": 30,   "sword": 2,   "hair": 6},
	"crouch_low": {"lean": 12,  "crouch": 7, "stance": 9,  "arm": 140,  "sword": 170, "hair": 1},
	"fallen":     {"lean": -38, "crouch": 7, "stance": 8,  "arm": 100,  "sword": 150, "hair": -3},
}

var facing := 1
var home_facing := 1
var home_x := 0.0
var ground_y := 150.0
var buried := false  # part way into the ground: nothing outside the canvas item's custom rect is drawn (see _sink() in animations.gd)
var pose: Dictionary = {}
var pal: Dictionary = {}
var display_name := ""
var class_title := ""  # from CLASS_TITLES, set by _roster()
var weapon := ""
var max_hp := 30
var hp := 30
var shown_hp := 30
var pending_dmg := 0         # damage of the blow in flight, popped as a number when it lands
var pending_crit := false
var dmg := 8
var hit := 80
var crt := 10
var skills: Dictionary = {}  # skill name -> proc chance %
var base_skills: Dictionary = {}  # restored on every reset (demo scenes may add skills)
var shielded := false  # Pavise (or Absorb / Reflect) is blocking the current blow
var shield_skill := ""  # ...which one: "pavise", "absorb" or "reflect"
var warded := false    # Ward is halving the current (magic) blow
var gritted := false   # Grit is halving the current blow
var dreaded := false   # Dread is halving the current blow
var parried := false   # Parry is halving the current blow
var miracled := false  # Miracle is holding on at 1 HP through the current blow
var endured := false   # ...and that hold was Endure, not Miracle
var hits_landed := 0   # blows landed this battle (Momentum counts them)
var disarmed := false  # Disarm: this fighter's blows do half damage for the rest of the battle
var hexed := false     # Hex: this fighter's hit chance is halved for the rest of the battle
var disarm_t := 0.0    # >0 while the HUD's DMG number pulses after a Disarm
var hex_t := 0.0       # >0 while the HUD's HIT number pulses after a Hex
var proc_name := ""
# body / weapon build
var weapon_type := "sword"  # "sword", "axe", "spear", "bow", "staff" or "tome"
var reach := 34.0  # striking distance with this weapon
var helmet := false
var hood := false
var mounted := false   # rides a horse (drawn under the rider)
var camel := false     # the mount is a camel: taller, one hump, long curved neck
var drake := false     # the mount is a small flightless dragon running on two legs
var bear := false      # not a person at all: a bear that fights with its fangs
var wolf := false      # a wolf: drawn lean and long-legged, moves like the bear
var werewolf := false  # upright wolf-man: wolf head, mane, tail, claws for a weapon
var dragon := false    # a winged dragon that fights with its fangs; bear pose keys + wing/fly
var mask := false      # a cloth mask over the lower face, its tail streaming behind
var assassin := false  # has the assassin's own criticals
var gryphon := false   # the flying mount is a gryphon: eagle front, lion hindquarters
var phantom := false   # phantom thief: vanishes past the attacker to dodge
var top_hat := false   # a tall silk hat
var domino := false    # a white domino mask across the eyes
var elephant := false  # rides an elephant, and the elephant does the fighting
var front_pad := 0.0   # extra room attackers keep from this unit's body
var winged := false    # the mount is a pegasus: wings, and it hovers
var armored := false   # full plate: closed helm, tower shield, thick limbs
var horns := false     # horned great-helm (armored only)
var viking := false    # nasal helm, braids, fur collar and a painted round shield
var brigand := false   # bald with a topknot, shaggy beard, fur pelt on the shoulders
var corsair := false   # tricorn, sash, earring; curved cutlass; a flintlock for "pistol"
var reaper := false    # hooded skull, tattered black robe; wields a scythe
var thestral := false  # the winged mount is a thestral: skeletal black horse, bat wings, white eyes
var psychic := false   # levitates; the axe hangs ahead of the open palm, held by the mind
var gladiator := false # crested grille helm, bare chest, arm guard, greave, small bronze round shield
var reindeer := false  # rides a reindeer, and the reindeer fights with its antlers
var fish := false     # the mount is a giant fish swimming through the air
var harpoon := false  # the spear is a barbed harpoon with a rope tied to the butt
var ninja := false    # hooded shinobi: eye slit, headband tails, ninjato, empty scabbard on the back
var clones: Array = []  # shadow clones placed by the battle: {pos, pose, facing, a}; "shade" (a Color) draws one as a
                        # solid shadow with red eyes, "size" times as big
var minotaur := false  # bull-headed: horns, muzzle with a nose ring, tufted tail; gores with the horns
var jester := false  # belled two-point cap, white face paint, red/gold motley, ruff; a knife in each hand
var pirate := false  # bandana, eyepatch, beard, striped shirt, peg leg, a parrot on the shoulder; a saber
var parrot_away := false  # the parrot has left the shoulder (the battle draws it in flight)
var caparison := false  # the horse wears a long cloth drape with gold trim and an emblem
var dragoon := false    # dragon-crested helm with a snouted visor, pauldron; a pennant on the lance
var valkyrie := false  # winged helm with a nasal, two braids, a breastplate
var shamshir := false  # turban and veil; a deeply curved shamshir and a round painted shield
var janissary := false  # tall white bork cap with a back flap, mustache; a yatagan, and a matchlock
                         # musket slung on the back (pose key "musket" brings it to the hands, "butt" reverses it)
var musketeer := false  # plumed cavalier hat, tabard with a cross, cuffed boots; a rapier, and a musket
                         # on the back ("musket" pose key brings it to the hands; "doff" lifts the hat off)
var nightlady := false  # a courtesan of the night: gown, corset, feather boa, lace mask, a rose in her
                         # hair; fights with a whip ("whip" weapon: "lash", "wang", "wrap", "kiss" pose keys)
var lizard := false   # a lizardfolk: long toothed snout ("jaw" opens it, "tongue" flicks), crest
                       # spines, scaled belly, a long tail ("tail" 0..1 swings it up and out); bites
var goblin := false   # big drooping ears, hooked nose, tusks, rags; drawn small (see size)
var merchant := false   # a merchant: velvet cap, fur collar, gold chain, coin purse ("sack" pose key: the money sack in hand)
var miko := false       # a shrine maiden: white haori, red hakama, long black hair tied with a paper ribbon
var plaguedoc := false   # a plague doctor: beaked mask with red glass eyes, wide hat, waxed coat, a smoking censer; a scythe
var witchhunter := false # a witch hunter: crossbow, wide slouch hat with a silver band, red scarf, bandolier of silver bolts
var occultist := false  # an occultist: slicked hair, high-collared black coat, eye pendant, violet wisps; a grimoire
var monk := false  # a brawling friar: brown habit, tonsure, rope cord and beads; fists (pose "jug"/"swig")
var judge := false  # a judge: black gown with red facings, white bands, a long curled white wig, a chain of office; a great gavel
var slime := false  # a slime (set wolf too, for its moves): a quivering dome of green goo, beady eyes; bear pose keys squash and stretch it
var demon := false  # a demon swordsman: ashen skin, white hair, great black horns, burning eyes, black cuirass, bat wings and a tail ("fly": fast wingbeats)
var imp := false  # an imp (set goblin too, for the face): red skin, stubby horns, bat wings and a spade tail; it hovers
var succubus := false  # a succubus: curled ram horns, magenta bodice under a black corset, bat wings and a heart-tipped tail; a whip ("fly": fast wingbeats)
var banshee := false  # a banshee: wild white hair, hollow eyes, a grey shroud that trails off into wisps; she hovers and sings (the "tome"; "wail" opens her mouth)
var acrobat := false  # an acrobat: high bun with a streaming ribbon, a harlequin leotard, white tights and slippers; a balancing pole (the "staff")
var clown := false  # a clown: white greasepaint, red nose, orange curls round a bald pate, a polka-dot suit, giant shoes; a painted blunderbuss (the "bow")
var slimegirl := false  # a slime girl: a girl made of goo, hair in drips, a glowing core, melting into a puddle below the waist; casts (the "tome") with a ball of goo
var harpy := false  # a harpy: great feathered wings, a fan of tail feathers, feathered thighs, scaly shins and talons; she hovers ("fly": fast wingbeats)
var angel := false  # (with harpy) an angel: white wings, golden hair, a halo, a white robe with a gold sash
var fury := false  # (with harpy) a fury: crimson wings, black hair writhing with snakes, burning eyes, a black harness
var necromancer := false  # a necromancer: deep hood, gaunt grey face, green eyes, a necklace of little skulls; a skull-topped staff (the "tome")
var merman := false  # a merman: a scaly fish tail for legs ending in a fluke, fins on the arms and head, a shell pauldron; a trident (the "spear")
var lamia := false  # a lamia: a long snake tail for legs, a cobra hood behind the head ("hood" flares it), gold jewellery; a shamshir (the "sword")
var balrog := false  # a balrog: a hulking demon of shadow and flame, charcoal hide split by glowing cracks, great horns,
                      # a mane of fire, huge bat wings ("fly": fast wingbeats) and a tail; a burning whip
var centaur := false  # a centaur (set mounted too): a man's body rising from a horse's chest, wild hair and beard,
                       # a hide baldric; a great double-bitted axe (the "axe")
var centauress := false  # (with centaur) a woman's body on the horse's chest: long hair, a leather bodice, no beard
var amazon := false  # (with centauress) an amazon: a feathered headband, a long braid, war paint, scale bodice; a xyston
                      # spear (the "spear") and a quiver of javelins on the flank
var executioner := false  # an executioner: a black hood with eye holes over a bare, heavy chest, a leather apron,
                           # bracers; a broad-bladed headsman's axe (the "axe"), two-handed
var slinger := false  # a slinger: curly hair bound by a spare sling, a sheepskin vest, a pouch of stones; a sling
                       # (the "bow": "whirl" spins it overhead, "sling" sets the pouch's angle, "loaded" a stone in it)
var caveman := false  # a caveman: a shaggy mane and beard, heavy brow, a fur pelt over one shoulder, bare feet; a knobbly club (the "axe")
var oni := false  # an oni: red skin, two horns, a wild white mane, fangs, a tiger-skin loincloth, gold armbands; an iron-studded
                   # kanabo (the "axe"), two-handed
var headless := false  # no head at all: a ghostly wisp of flame burns where it should be (with armored, a dullahan; with
                        # mounted, the horse is headless too, a wisp at the end of its neck)
var hussar := false  # a winged hussar (set mounted too): a lobster-tail helm, steel breastplate, leopard pelt, a wooden
                      # frame of eagle feathers rising from the back; a long lance with a two-tailed pennant (the "spear")
var lance_broken := false  # the hussar's lance has shattered on a charge (only a stump is drawn)
var hoplite := false  # a hoplite: a crested Corinthian helm, bronze muscle cuirass, linen pteruges, greaves, red cloak;
                       # a great round aspis ("bash" punches it out) and a dory spear with a butt spike
var deathknight := false  # a death knight: black spiked plate, horned helm with a bone face and glowing eyes, ragged cape; a scythe
var blacksmith := false  # a blacksmith: bald, bushy black beard, bare arms, leather apron, tongs at the belt; a forge hammer ("hot": glowing)
var farmer := false  # a farmer: straw hat, a stalk of straw in the mouth, red shirt, blue overalls; a pitchfork
var tiger := false  # a tiger (set wolf too, for its moves): long striped body, round head, white ruff, ringed tail
var sphinx := false  # a sphinx (set wolf too, for its moves): a winged lioness with a woman's head in a striped nemes; strikes with her claws
var trex := false  # a tyrannosaur (set wolf too, for its moves): a huge toothy head, a heavy tail, two great legs, two tiny arms; see _trex for its pose keys
var diver := false  # a deep-sea diver: a brass helmet with round windows, a canvas suit, a bolted corselet, lead boots, an air
                     # tank and hose; a harpoon on a line (the "spear"); pose keys "flood" and "port", see _diver_helmet
var katar := false  # a katar fighter: a long black braid, a short blouse, loose trousers, a tiger pelt over the shoulder; a blade
                     # on each fist (the "katar"); pose keys "arm2" aims the rear one, "open" splits the blades in three
var opera := false  # a viking opera singer: a horned cap, two long gold braids, a breastplate with coiled cups, a floor-length gown,
                     # a round shield on her back; her voice is the weapon (the "tome"). Pose keys "sing" 0..1 opens her mouth,
                     # "breath" 0..1 fills her lungs, "wide" 0..1 flings the rear arm out
var flower := false  # (with wolf, for its moves) a flower monster: a toothed blossom on a stalk, walking on its roots; see _flower
                      # for its pose keys
var paladin := false  # a paladin: copper hair and beard, a gold circlet, plate under a white tabard with a gold sun, a kite shield
                       # (pose key "bash"); a winged longsword whose pose key "light" lengthens it with a blade of daylight
var agojie := false  # an Agojie of Dahomey: white cap with a crocodile, sleeveless blue tunic, striped shorts, a musket on her back
                      # ("musket" brings it to the hands); a machete, or with pose key "razor" (0..1 open) the great razor
var shotelai := false  # a Shotelai: white cotton, a lion's mane over the shoulders, a round hide shield ("bash"), a hooked shotel
var chasqui := false  # a Chasqui: white feather crown, checkerboard tunic, a bundle on his back, a star-headed mace (the "axe");
                       # pose keys "conch" (blows it) and "quipu" (holds out a knotted message)
var maasai := false  # a Maasai warrior: red shuka, bead collar, ochre braids, a long painted shield ("bash"), a lion spear (the
                      # "spear"); pose key "club" swaps the spear for a throwing club
var taseti := false  # a bowman of Ta-Seti: ostrich feather, gold collar, linen kilt with a red apron, a longbow taller than most
var luchador := false  # a Luchador: a blue and gold mask, bare chest, starry tights, a champion's belt, a short cape; pose key
                        # "armsup" lifts the rear arm too
var sharktooth := false  # a warrior of the atolls: coconut fibre armour with a tall back-board, a porcupinefish helmet (pose key
                          # "puff", 0..1, blows it up), a long sword edged with shark's teeth
var falxman := false  # a Dacian: long beard, peaked felt cap, green cloak, a two-handed falx hooked forward like a beak
var hwarang := false  # a Hwarang: silk robes, two pheasant plumes in his cap, a straight ring-pommel sword; pose keys "star" (the
                       # blade lit by a star) and "mask" (a dancer's mask)
var nihang := false  # a Nihang: tall dark blue turban with steel quoits on it, blue robe, a tulwar and a round dhal ("bash"); pose
                      # key "ring" puts the dhal away and spins a quoit on one finger
var capoeirista := false  # a Capoeirista: a cloud of curls, a white top and wide white trousers, a yellow and green cord; she
                           # never stands still ("ginga"), and pose key "arm2" angles the other arm
var scribe := false  # a scribe of Sumer: a tiered fleece robe, a wreath of gold leaves, lapis beads, a reed stylus and a clay tablet
                      # (the "tome"); pose keys "write" (the stylus at work) and "carry" (how many tablets are stacked in her arms)
var varangian := false  # a Varangian guardsman: a pointed helm with mail, gilded lamellar, a crimson cloak, a shield on his back; a
                         # two-handed Dane axe (the "axe")
var tlingit := false  # a Tlingit warrior: a carved raven helmet, a wooden collar to the eyes, slat armour; a dagger with a blade at
                       # each end ("flip" turns it round); pose key "box" holds out a bentwood box
var praetorian := false  # a Praetorian guardsman: a tall crest, a bronze muscle cuirass, a purple cloak, an oval shield with a
                          # scorpion ("bash"), a light spear
var woodelf := false  # a Wood Elf: small, a honey braid, leaf-green jerkin and cape; a bow of living wood (the "bow")
var seaelf := false  # a Sea Elf corsair: long aquamarine hair, pale blue skin, finned ears, a navy captain's coat; a curved saber
var lowelf := false  # a Low-Elf: small, dark blue skin, pale ponytail, brass goggles; a magitek gun (held and fired like the
                      # trooper's, with the same pose key "charge")
var darkelf := false  # a Dark Elf: dusky violet skin, straight white hair, black lacquer, a torn cape; a crescent glaive (the "spear")
var fairy := false  # a Fairy: gnome-sized, a leaf-green crop, a bellflower for a skirt, four glowing dragonfly wings; hovers; a dandelion
                     # clock for a wand ("wand" turns it, in degrees; "bare" once its seeds are gone)
var cyclops := false  # a Cyclops: oni-sized, slate-blue, one great eye, a smith's apron; a forge hammer
var ogre := false  # an Ogre: oni-sized, khaki skin, a huge gut, tusks, hides; a tree-felling axe ("flat" turns the blade side on)
var hobgoblin := false  # a Hobgoblin: a goblin's face and ears at a man's size and colour; steel cap, scales, a company tabard; a falchion
var wyrm := false  # (with dragon, for its moves) a Wyrm: a long golden serpent dragon of the east, red mane, antlers, whiskers; floats;
                   # a pearl in its claw; "spine" and "gaps" bend it to any shape (see _wyrm)
var troll := false  # a Troll: the biggest there is, stone-grey, a root of a nose, moss and a fir growing on his back; his tusks (the "horn")
var caveelf := false  # (with katar) a Cave Elf: small, tan, long dark hair, hides and ochre, a bat-leather mantle; crystal katars
var holidayelf := false  # (with slinger) a Holiday Elf: small, pale, ginger, a green santa suit; a candy-striped sling that throws baubles
var fairylady := false  # the Fairy Lady: a woman's height, golden hair, a moth's feathered antennae, a swallowtail's wings with eye-spots
                         # ("spread", "span", "eyes", "beat": see _swallowtail_wings), a ball gown; floats; a light in her palm (the "tome")
var zebrarider := false  # (mounted) a savanna rider in a red wrap and beads, her hair a crest like the zebra's mane; a many-bladed
                          # throwing knife (the "axe"). "buck" 0..1: the zebra kicks out behind; "herd": the zebra alone, "ph" its step
var fairyknight := false  # a Fairy Knight: beetle-shell plate, a stag beetle's jaws on the helm ("clench" 0..1), wings under hard cases
                           # ("open" 0..1); a hornet's sting (the "rapier")
var abomination := false  # corpses sewn together: no two limbs alike, a spare head, a third arm ("arm3" degrees), a "jaw" (0..1); fights with
                           # its hands ("noarm" and "club": it has torn one off and is holding it)
var orcarcher := false  # an Orc woman, lean, a red topknot, clay across the eyes; a bow of two tusks ("feet" degrees: she lies back and draws
                         # it with both feet; "stab" 0..1: an arrow in the fist)
var orc := false  # an Orc: a tall man's height, green, tusked, a black braid, a wolf's pelt and one spiked pauldron; a black iron axe
var jiangshi := false  # a jiangshi: a hopping corpse in a Qing official's robe and hat, arms held straight out, a paper seal on its
                        # face ("tag" 1..0, "wild" 0..1 for the eyes, "nails" 0..1); fights with its nails (the "fist")
var gnomemech := false  # a gnome in the cockpit of a two-legged magitek machine, a clamp on one arm and a drill on the other; drawn
                         # whole by _gnome_mech(), which lists its pose keys (a "fist" for its melee; set "armored" too, for the weight)
var trooper := false  # a magitek trooper: sealed helmet with three lenses, boxy plate with a glowing core, a power pack; a magitek
                       # gun (a "tome": it fires magic, but is held in the bow poses). Pose keys "scan" 0..1 lights the lenses, "charge" 0..1 the gun, "jet" 0..1 the pack's jets
var draugr := false  # a draugr: a swollen blue-black corpse in rusted mail, a spectacle helm with cold lights behind it, a frosted
                      # beard, a rotten fur mantle, half a shield; a runed old sword; pose key "stare" 0..1 makes the eyes blaze
var kitsune := false  # a kitsune (set wolf too, for its moves): a slim golden fox, five white-tipped tails, red face markings, blue foxfire
var basilisk := false  # a basilisk (set wolf too, for its moves): a giant serpent reared up from its coils, a crown of crimson spines, burning eyes, fangs
var cockatrice := false  # a cockatrice (set wolf too, for its moves): a rooster's head, comb and wattles, leathery wings, scaly legs, a serpent's tail
var gorgon := false  # a gorgon: a long snake tail for legs, a nest of hissing snakes for hair, burning green eyes; casts with her gaze (the "tome")
var siren := false  # (with merman) a siren: long sea-blue hair, a shell top, flying-fish wing-fins; she sings (the "tome"; "wail" opens her mouth)
var mermaid := false  # (with merman) a mermaid: coral-red hair, a shell top; a cutlass and a scallop-shell shield (the "sword")
var tengu := false  # a tengu: a red face with a long nose, a white mane under a small black tokin cap, black crow wings,
                    # a yamabushi's surplice with fluffy bonbori tassels; a katana ("fly": fast wingbeats)
var alchemist := false  # an alchemist: wild hair, brass goggles pushed up on the brow, a stained leather apron, a bandolier
                         # of bubbling vials; an axe
var gravedigger := false  # a gravedigger: a battered wide-brimmed hat, stubble, a patched waistcoat, rolled sleeves, a rope
                           # belt with a lantern; a spade (the "axe")
var miner := false  # a miner: a leather hard hat with a candle lamp, a soot-smudged face and moustache, braces over a grimy
                    # shirt, rolled sleeves; a pickaxe (the "axe")
var fallen := false  # (with harpy) a fallen angel: black wings, long black hair, a broken, dimmed halo, red eyes, a dark
                      # robe with a tarnished chain; casts from a bare glowing hand (the "tome")
var eaglewarrior := false  # an Aztec eagle warrior: an eagle helmet (the face looking out of the open beak), a feathered
                            # tunic and cape of eagle feathers, a feather-fringed round shield; a macuahuitl (the "sword")
var vampire := false  # a vampire: slicked black hair with a widow's peak, pale skin, red eyes and fangs, a stiff
                       # red-lined collar, a cravat, a black cape; a rapier
var minoknight := false  # (with minotaur and armored) a minotaur knight: the bull's head under a steel chanfron, full plate
                          # and a tower shield; a warhammer (the "axe")
var horseknight := false  # (with armored) a horse-headed knight: a long horse's head with a steel chanfron and a crest, a
                           # flowing mane and tail, full plate and a tower shield; a flail
var demonlord := false  # a demon lord: towering, ashen-red skin, great ram's horns and a spiked iron crown, burning eyes,
                         # black plate scored with glowing runes, a crimson cape; a jagged two-handed doom blade (the "sword")
var saboteur := false  # (with hood and mask) a saboteur: a dark hood and a scarf over the face, a bandolier of little bombs,
                        # a satchel of powder; a hatchet (the "axe")
var maori := false  # a Maori warrior: hair in a topknot with two black-and-white feathers, moko lines on the face, a
                     # greenstone pendant, a striped flax piupiu; a taiaha (the "spear")
var maid := false  # a maid: a black dress under a white apron, a frilled headdress over a bun; throws knives ("dagger")
var archmage := false  # an old archmage: a long white beard, a tall starry hat, robes; casts (the "tome") with a crystal-topped staff
var buccaneer := false  # a buccaneer: a tricorn over a bandana, a black beard, a sash; flintlock pistols (the "bow", with the
                         # gun poses; "both" draws the second pistol too)
var skald := false  # a Norse skald: braided hair and beard, a fur mantle; plays a lyre (the "tome") whose songs are spells
var abyssal := false  # an abyssal: a sea-witch with the lower body of an octopus, long sea-dark hair and a coral crown;
                       # casts (the "tome") with a glowing pearl
var kraken := false  # a kraken (set wolf too, for its moves): a giant octopus, a towering mantle, great eyes, a beak and
                      # a nest of tentacles; bear pose keys raise it (rise), lash a tentacle (paw), open the beak (maw)
var snailknight := false  # (with mounted and armored) a knight riding a giant snail: a great spiral shell with a
                           # saddle on its crown, a long glistening foot, eye stalks ("tuck" 0..1 draws them in)
var lizfolk := false  # a lizardman who fights with a weapon: the lizard's snout, crest, belly and tail, but no bite
var kooka := false  # (with lizfolk) Kooka, a lizardman witch: a battered crooked witch's hat, a bone-bead necklace,
                     # a ragged robe; casts (the "tome") with a horned-skull fetish staff
var lizbandit := false  # (with lizfolk) a lizardman bandit: a red head scarf, an eye patch, crossed belts and a sash;
                         # an axe, and a hatchet in the off hand
var golem := false  # a stone golem: a body of mortared blocks, a glowing rune in the chest, a squat block head with
                     # glowing eye slits, moss in the cracks; fights with huge stone fists (the "fist")
var skeleton := false  # a skeleton: bare bones (thin limb bones with knobbly joints, a ribcage hung off the spine, a
                        # pelvis), a grinning skull with a pinpoint of light in the socket ("jaw" 0..1 drops the jaw);
                        # a rusted scimitar (the "sword")
var skelarcher := false  # (with skeleton) a skeleton archer: a ragged hood and a quiver on the back; a bow
var skelhorse := false  # the horse is a skeleton too: bare ribs, spine and leg bones, a long horse's skull with burning eyes
var matador := false  # a matador: a black montera, a short gold-embroidered jacket with epaulettes, knee breeches, pink
                       # stockings; an estoque (the "rapier") and a red muleta cape in the off hand ("sweep" 0..1 swings it out)
var poledancer := false  # a pole dancer: a high ponytail, a glittering crop top and shorts, bare legs, platform heels;
                          # a chrome pole (the "staff")
var prisoner := false  # a prisoner: a striped convict suit and cap, stubble, an iron shackle on each wrist, a broken chain
                        # hanging from one; an iron ball on a chain (the "flail")
var blowdart := false  # a jungle hunter: a bowl cut under a red band, face paint, body paint, a loincloth, a dart tube
                        # at the hip; a long blowgun (the "bow": raised to the lips when nocked)
var mamluk := false  # a mamluk (set mounted too): a spiked steel helm wound with a turban, a mail aventail, a lamellar coat,
                      # a painted round shield; a kilij with a flared tip (the "sword")
var muaythai := false  # a muay thai fighter: a mongkhon headband, pra jiad armbands, red gloves, satin shorts, ankle wraps;
                        # fists and knees (the "fist")
var rajput := false  # a rajput warrior: a saffron turban with a plume, an upturned moustache, an angarkha coat with a sash;
                      # a khanda (the "sword") and a round dhal shield with gold bosses
var hashashin := false  # a hashashin: a white hood and robe, a black face veil, a red sash, a bandolier of knives;
                         # a curved jambiya (the "dagger")
var vamphunter := false  # a vampire hunter: a wide-brimmed hat, a long dark coat with a high collar, a cravat, a silver
                          # cross, stakes in a bandolier; a silver-tipped whip ("stake"/"cross" raise one in the off hand)
var treant := false  # (with golem, for its moves) a treant: a trunk of furrowed bark, root feet, a knot-hole face with
                      # glowing eyes, a leafy crown and branches at the shoulders; gnarled wooden fists
var hydra := false  # (with wolf, for its moves) a hydra: the basilisk's coiled serpent body with three necks and heads;
                     # "hk" (0..2) picks the one head that lunges, the others rear back
var zombie := false  # a zombie: grey-green skin, stringy hair, a slack jaw and a dead eye, a torn shirt over bare ribs,
                      # both arms reaching forward; fights with bare hands (the "fist")
var wyvern := false  # (with dragon, for its moves) a wyvern: a lean two-legged dragon standing on its hind legs, the
                      # wings its forelimbs, a crest of horns and a barbed stinger on the tail
var gobtower := false  # (with mounted and goblin) a goblin standing on another goblin's shoulders: the one below runs,
                        # grips its ankles and peers out between its knees; the one on top fights with a spear
var urumi := false  # an urumi fighter: a kalari warrior with a topknot, a red kacha wrapped at the hips, bare arms with
                     # armlets, a small round shield; a whip-sword of flexible steel ribbons (the "whip")
var mummy := false  # a mummy: wrapped head to foot in old linen, loose strips trailing, one burning eye in the gap of the
                     # wrappings, a gold scarab on the chest, arms reaching forward; fights bare-handed (the "fist")
var onmyoji := false  # an onmyoji: a court diviner in a white kariginu with wide sleeves over purple hakama, a tall
                       # black eboshi cap, a round crest on the chest; casts (the "tome") with a fan of paper talismans
var koboldshaman := false  # (with kobold) a kobold shaman: a hide cloak with a tooth necklace, a feathered headband
                            # with the candle stub; casts (the "tome") with a crooked staff crowned by a glowing crystal
var faceless := false  # a faceless stalker: very tall and gaunt, long limbs, a blank grey face with no features, a long
                        # ragged black coat; long crooked claws on both hands (the "fist")
var vandal := false  # (with slinger, for its sling) a Vandal raider: long fair hair tied up in a knot at the side, a
                      # drooping moustache, a wolf pelt over the shoulders, striped trousers, a sack of loot on the hip
var telekinetic := false  # a telekinetic: a shaven head with a glowing mark on the brow, glowing eyes, a long high-collared
                           # coat; levitates, pebbles drift round him; casts (the "tome") by lifting and flinging the foe
var mimic := false  # (with wolf, for its moves) a mimic: an iron-bound treasure chest whose lid is the jaw, rows of
                     # fangs, a long tongue, an eye glinting inside; bear pose keys: maw opens the lid, paw lashes the tongue
var slimey := false  # (with slime) a very small slime: a droplet with a curl on top, big shiny eyes and a little smile
var outlaw := false  # a forest outlaw: a green hood with a long tail and a red feather, a dark kerchief over the nose,
                      # a quiver on the back and a leather bracer; a longbow (the "bow")
var spy := false  # a spy: a wide-brimmed hat pulled low, a cloak with its high collar turned up over the mouth, a sealed
                   # letter tucked in the belt; a stiletto (the "dagger")
var spy_cloak := true  # the spy's cloak is on his back (a special throws it)
var gobslinger := false  # (with goblin and slinger) a goblin slinger: the goblin's face and rags, a sheepskin vest
                          # and a sling; a string of stones over the shoulder
var highlander := false  # a highlander: wild red hair and beard under a blue bonnet with a feather, a tartan kilt and a
                          # plaid over the shoulder, a sporran; a two-handed claymore (the "sword")
var berserker := false  # a berserker: a bear's pelt worn as a hood, its head over his own, a bare chest daubed with blue
                         # war paint, a wild beard; an axe in each hand (the "axe", the second drawn in the off hand)
var magitek := false  # a magitek engineer: a leather cap with brass goggles pushed up on the brow (pose key
                       # "goggles" pulls them down), a scorched work apron and a tool belt, a brass core pack on the
                       # back with a glowing crystal in it, piped to a crystal hand cannon (a "tome": the cannon casts)
var mgolem := false  # (with golem, for its moves) a magitek golem: riveted iron plates trimmed in brass, a crystal core
                      # glowing in a porthole in the chest, a smokestack on the back, a domed helm with one glowing eye;
                      # piston fists (pose key "nofist" fires the front one off: only the wrist socket is left)
var khan := false  # a khan of the steppe: a silk hat with an upturned fur brim and a red tassel, a drooping moustache,
                    # a brocade robe with a broad sash, a quiver at the hip; a recurve bow from horseback (the "bow")
var centurion := false  # a centurion: a galea with cheek guards and a transverse red crest, mail hung with phalerae, a
                         # studded belt apron, a red cloak; a gladius (the "sword") and a curved scutum (pose key "bash")
var jitte := false  # a jitte officer: a shaven crown and topknot, a white headband, a black haori over the kimono, white
                     # tasuki cords crossed over the chest, a coil of binding rope at the hip; a jitte (the "sword")
var elfmage := false  # a high elf magitek swordsman: long pale hair, a pointed ear, a jewelled circlet, a fitted white
                       # coat trimmed in azure with a crystal power cell at the belt; an energy blade (the "sword"):
                       # pose keys "blen" stretches the blade (1 = normal), "off" leaves only the hilt
var yamabushi := false  # a yamabushi: a little black tokin cap on the brow, a beard, a checked robe with a stole of pom-poms,
                         # a conch-shell horn at the hip (pose key "conch" raises it to the lips); a ringed shakujo (the "staff")
var jaguar := false  # an Aztec jaguar warrior: a spotted jaguar suit, the face looking out of the jaguar's open jaws, a
                      # tail; a tepoztopilli, a spear edged with obsidian (the "spear"), and the round chimalli shield
var dogsoldier := false  # a Cheyenne dog soldier: braids, a red roach crest and an eagle feather, a hairpipe breastplate,
                          # the dog-rope sash trailing to a stake behind him; a gunstock war club (the "axe")
var dryad := false  # a dryad: hair of leaves with two little leafing twigs growing out of it, a blossom at the temple,
                    # a gown of leaves with a flowering vine at the waist; a thorned vine whip (the "whip")
var cossack := false  # a cossack: a tall black papakha with a red crown, a forelock, long moustaches, a dark cherkeska
                      # with gazyri cartridges over a red beshmet, a kinzhal and a scabbard; a shashka (the "sword")
var magister := false  # a high elf magister: long golden hair, a pointed ear, a tall gold diadem, white robes of state
                       # with a standing collar and a green stole; a star grimoire floating over the palm (the "tome")
var spider := false  # (with wolf, for its moves) a giant spider: a fat marked abdomen, a cluster of red eyes, eight banded legs;
                      # pose key "spin" lifts the abdomen to shoot silk
var ox := false  # (with wolf) an ox: a humped barrel of a body, wide horns, a broken yoke with a bell; takes the elephant's pose
                  # keys instead of the bear's, plus "scrape" and "buck"
var gnomeng := false  # a gnome engineer: a pointed hat with a brass band and a cog, round goggles, a forked ginger moustache; a
                       # reactor pack with two magitek arms, worked from a control box: the front one carries an aether cannon
                       # (the "tome": the cannon casts), the rear one a claw. Pose keys: "claw" and "claw2" put the cannon's
                       # breech and the claw at a point, "ext" the front arm's reach, "aim" the cannon's angle, "grip" 0..1 opens
                       # the claw, "charge" 0..1 lights it all up
var sasquatch := false  # a sasquatch: the yeti's build in brown fur, a high crested skull, big feet, moss and leaves caught in the
                         # coat; a torn-up young tree for a club (the "axe"); pose key "look" turns the face to the camera
var xiaolin := false  # a xiaolin monk: shaven head with six burn marks, saffron robe, rust sash, big prayer beads, wrapped shins; a
                       # bo staff; pose keys "stow" slings it on the back, "pray" puts the palms together, "wings" spreads the arms
var drider := false  # a drider: a pale woman from the waist up, rising out of the body of a great spider; pose keys "gallop"
                      # (the legs scuttle), "rise" 0..1 (the front legs lift), "stab" and "stab2" 0..1 (one strikes), "down" 0..1
                      # (the legs curl up)
var meteorhammer := false  # a meteor hammer fighter: sleeveless red tunic, long braid; two iron balls on one long cord (the "flail").
                            # Pose keys: "whirl" 0..1 spins the ball, "wha" fixes where it is in the circle, "twin" spins the
                            # other ball too, "fire" 0..1 sets it alight, "bend" (a point) passes the cord round an elbow or knee,
                            # "feed" 0..1 raises the rear hand
var nun := false  # a nun: black habit and veil, white wimple, a silver cross and a rosary, a dagger in either hand; "pray" puts
                   # the daggers away and the hands together, "spread" opens the arms wide
var plainsrider := false  # (mounted) a Great Plains warrior: buckskin, eagle feathers, a painted hide shield and a feathered lance, on
                           # a pinto in war paint; pose key "flank" hangs the rider down the far side of the horse
var spiderrider := false  # (with goblin and mounted) a goblin on a giant spider, a spear tipped with a fang; the spider takes the giant
                           # spider's pose keys ("rise", "maw", "lunge", "dip", "spin"), and "hop" (a Vector2) is the goblin out of the saddle
var skelpirate := false  # (with skeleton) a skeleton pirate: a captain's hat and rotted coat, a seaweed beard, a hook; a flintlock (the "bow",
                          # with the buccaneer's poses); pose keys "jaw", and "nohead" for when he has taken it off
var chirurgion := false  # a chirurgion: black cap, brass loupe, grey beard, ruff and a stained apron, forceps; a bone saw (the "dagger");
                          # pose key "tool" puts a "mallet" or a "needle" in his hand instead
var wuxia := false  # a wuxia hero: white robes with wide sleeves, a blue sash, hair in a silver crown with long ribbons; a jian (the
                     # "sword") and its scabbard on the back; pose keys "stow" sheathes it, "seal" raises two fingers
var lionman := false  # a lionman: a great mane, a lion's muzzle with a hinged jaw ("jaw", like the lizard's), round ears,
                       # claws, a tufted tail, a leather harness and loincloth; bites with the fangs (the "fang")
var stone := 0.0  # 0..1: turned to stone by Petrify; greys the figure out and slows it to a stop
var exorcist := false  # an exorcist: black cassock, biretta, white collar, purple stole, silver pectoral cross, a rosary; a rituale (tome)
var kiba := false  # a mounted samurai: black lacquered armour laced red, horned kabuto and face mask, a banner on the back; a tachi
var druid := false  # a druid: oak-leaf crown on long white hair, long white beard, green robe, gold sickle; a living oak staff
var immortal := false  # a Persian Immortal: corded fillet, curled beard, long patterned robe over scales, wicker shield, quiver; a spear with a silver pomegranate butt
var kobold := false  # a kobold: small, a lizard's snout and crest (shares the lizard head), stubby horns, a candle stub on the head; a dagger
var lord := false  # a young lord: gold circlet, ermine-collared royal cape, breastplate with a crest; an ornate winged spear
var pharaoh := false  # a pharaoh: striped nemes headcloth with a cobra, false beard, broad gold collar, white kilt; a was-sceptre topped with an ankh
var gazer := false  # a floating eye: one huge eye, a crown of spines, tentacles below; casts ("grab": a point the front tentacles seize, "stare" 0..1)
var landsknecht := false  # a Landsknecht: slashed and puffed red and yellow, plumed beret, forked beard; a flamberge zweihander ("mord": held by the blade)
var cowboy := false  # a cowboy on a pinto: ten-gallon hat, moustache, tin star; one revolver and a lasso ("rope": "twirl" or a point)
var adventurer := false  # an explorer: pith helmet, khaki shirt, satchel, a torch in the off hand; a whip
var yeti := false  # a yeti: shaggy white fur, blue-grey face, short horns; fights with huge fists
var ringmaster := false  # a ringmaster: top hat, red tailcoat with gold frogging, curled moustache; a whip
var deepcaller := false  # a deep-sea cultist: ragged hood with darkness and two glowing eyes inside,
                          # tentacles hanging from under it; rides an anglerfish ("lure" 0..1 flares its light)
var kunoichi := false   # a kunoichi: high ponytail, half mask, red obi; a kusarigama (the "whip" is the
                         # weighted chain, the sickle stays in the fist)
var sohei := false      # a warrior monk: white cloth hood, black robes, a brown stole, big prayer beads; a naginata
var mistress := false   # the Mistress: riding habit, high collar, lace jabot, small veiled top hat, a bun; a bullwhip
var gnome := false      # a garden gnome: tall floppy pointed hat, huge white beard, round nose; drawn small
var zulu := false       # a Zulu warrior: iklwa stabbing spear, tall cowhide shield, fur headband,
                         # cow-tail fringes and a kilt of fur strips ("bash" punches the shield out)
var elder := false      # an old sage: bald crown, long white beard, stooped at rest
var artificer := false  # an artificer: a crossbow, flying on clockwork wings with a boiler on her back
var inquisitor := false  # an inquisitor: capotain hat, long black coat, a lantern in the off hand ("lantern" 0..1 raises it)
var wolfmount := false  # rides a wolf (the mount howls, bites, lunges: "howl", "maw", "lunge", "dip")
var bard := false       # a bard: plays a lute (her "tome"), feathered beret; "strum" pose key
var magigirl := false  # a magical girl: frilly dress, twin tails, a star wand ("twirl" pose key spins it)
var birdmount := false  # rides a giant running bird ("peck", "rake", "flare", "tuck" pose keys)
var bearmount := false  # rides a bear (the mount roars and bites: "maw", "lunge" pose keys)
var size := 1.0       # extra draw scale of the whole unit (a goblin is small)
var crossbow := false  # the bow is a crossbow: "spanned" (string cocked), "loaded" (bolt on), "crank"
                        # (windlass handle angle, degrees) pose keys; kettle hat and padded jack
var bayonet := false   # a flintlock musket with a fixed bayonet, used like a spear; tricorne, red coat
                        # with white crossbelts, gaiters ("musket" pose key levels it to fire)
var martial := false  # a barehanded martial artist: sleeveless gi, sash, headband, wrapped fists,
                       # bare feet ("fist" weapon; "kick" 0..1 + "kang" degrees swing the front leg up)
var gunslinger := false  # two revolvers (the "bow" weapon, fired from range): "holster" puts both on the
                          # hips, "both" levels the second one too, "fan" (0..1) fans the hammer with the
                          # off hand; cowboy hat, bandana, duster, gunbelt, spurred boots
var musket_away := false  # the musket has been left elsewhere (not drawn on the back)
var hover := 6.0       # pegasus float height (drawn only; shadow stays down)
var robe := false  # long skirt down to the ankles
var broom := false      # sits side-saddle on a flying broom (hovers)
var witch_hat := false  # tall pointed hat with a wide brim
var wand := false       # casts with a wand instead of a tome
var dancer := false     # sash ribbons, raised free arm, skirt flares ("flare" pose key)
var mitre := false      # priest: two-peaked mitre and a gold stole
var samurai := false    # topknot and headband, kimono collar; wears a scabbard ("katana")
var spells: Array = []  # tome users cycle through these
var spell_i := 0
var long_hair := true
var cape := true
var bulk := 0.0  # extra torso width
var def := 0  # subtracted from each blow's damage (Luna and magic ignore it)
var eva := 0  # evasion: subtracted from the attacker's HIT
var proc_t := 0.0  # >0 while a skill proc is being shown
var flash := 0.0
var alpha := 1.0
var glint := 0.0
var trail := false
var stance := "neutral"   # neutral / low / high / dodged -> picks the next strike
var reacting := false
var ghost_col := Color(0.6, 0.85, 1.0)
var ghosts: Array = []
var t := 0.0

var _rot := 0.0
var _fig_scale := 1.0  # more than 1 only while a big shade is being drawn
var _pivot := PIVOT
var _base := Vector2.ZERO
var _tip := Vector2.ZERO
var _core := Vector2.ZERO  # where the gnome's machine has its core, drawn like _tip
var _wing_eyes: Array = []  # where the Fairy Lady's four eye-spots were last drawn, like _tip
var _eye := Vector2.ZERO  # where the eyes (a siren: the mouth) were last drawn, like _tip


func _ready() -> void:
	scale = Vector2.ONE * S
	set_pose("idle")


## Spear users hold their weapon differently in the "resting" poses.
const SPEAR_POSES := {
	"idle":  {"lean": 2,  "crouch": 1, "stance": 4, "arm": 80,  "sword": -82},
	"ready": {"lean": 10, "crouch": 3, "stance": 8, "arm": 140, "sword": -8},
	"run":   {"lean": 30, "crouch": 3, "stance": 8, "arm": 130, "sword": -5, "hair": 4},
	"run2":  {"lean": 28, "crouch": 1, "stance": 2, "arm": 125, "sword": -3, "hair": 5},
}


## The holy staff is long: the smite ends with the head forward-down at the
## foe instead of buried in the ground.
const HOLY_POSES := {
	"slash": {"lean": 28, "crouch": 5, "stance": 11, "arm": 35, "sword": 28, "hair": 4},
}


## Fencers stand side-on, en garde: rapier point forward, free hand raised.
const RAPIER_POSES := {
	"idle":  {"lean": 0,  "crouch": 1, "stance": 6,  "arm": 60,  "sword": -55},
	"ready": {"lean": 4,  "crouch": 3, "stance": 11, "arm": 15,  "sword": -12},
	"thrust_wind": {"lean": -4, "crouch": 4, "stance": 9, "arm": 160, "sword": -4, "hair": 1},
	"thrust": {"lean": 22, "crouch": 5, "stance": 15, "arm": 5,  "sword": -2,  "hair": 4},
}


## Samurai: "sheathed" puts the katana in its scabbard with the hand on the
## hilt, and "out" (0..1) is how much blade shows while drawing or sheathing.
## At rest they stand sheathed; "ready" is a two-handed guard, blade forward.
## The minotaur fights with her head: strikes are gores (head driven down
## and forward) and hooks (head tossed up); the arms stay free, fists balled.
const HORN_POSES := {
	"ready":      {"lean": 18, "crouch": 4, "stance": 9,  "arm": 40,  "sword": 60},
	"windup":     {"lean": -14, "crouch": 2, "stance": 8, "arm": -110, "sword": -100, "hair": 2},
	"slash":      {"lean": 58, "crouch": 7, "stance": 14, "arm": 70,  "sword": 80,  "hair": 5},
	"lowwind":    {"lean": 44, "crouch": 8, "stance": 11, "arm": 100, "sword": 100, "hair": 3},
	"slash_up":   {"lean": -18, "crouch": 1, "stance": 9, "arm": -40, "sword": -60, "hair": 4},
	"thrust_wind": {"lean": -8, "crouch": 4, "stance": 9, "arm": 130, "sword": 120, "hair": 1},
	"thrust":     {"lean": 55, "crouch": 6, "stance": 15, "arm": 60,  "sword": 70,  "hair": 5},
	"charge":     {"lean": 60, "crouch": 6, "stance": 13, "arm": 110, "sword": 120, "hair": 7},
	"crit_ready": {"lean": -10, "crouch": 1, "stance": 5, "arm": -90, "sword": -90},
}


const KATANA_POSES := {
	"idle":    {"lean": 6,  "crouch": 2, "stance": 6,  "arm": 70, "sword": -20, "sheathed": true},
	"ready":   {"lean": 8,  "crouch": 3, "stance": 9,  "arm": 40, "sword": -35},
	"iai":     {"lean": 20, "crouch": 7, "stance": 13, "arm": 70, "sword": -20, "sheathed": true, "hair": 2},
	"iai_cut": {"lean": 34, "crouch": 7, "stance": 16, "arm": -5, "sword": -4,  "hair": 8},
	"sheathe": {"lean": 4,  "crouch": 2, "stance": 6,  "arm": 70, "sword": -20, "sheathed": true, "out": 1.0},
}


## A bear reads the shared pose names as body language:
## rise (rear up on the hind legs, 0..1), maw (jaw open, 0..1), lunge (px
## forward), dip (head lowered, 0..1), paw (forepaw raised, 0..1),
## gallop (bounding run), down (collapsed).
const BEAR_POSES := {
	"idle": {}, "ready": {"maw": 0.1},
	"run": {"gallop": true}, "run2": {"gallop": true},
	"windup": {"rise": 0.75, "maw": 0.6, "paw": 1.0},
	"slash": {"lunge": 7, "maw": 1.0, "dip": 0.6},
	"lowwind": {"lunge": -3, "dip": 1.0, "maw": 0.3},
	"slash_up": {"lunge": 5, "maw": 1.0, "rise": 0.3},
	"hurt": {"lunge": -3, "rise": 0.25, "maw": 0.3},
	"dodge": {"lunge": -6, "rise": 0.15},
	"crit_ready": {"rise": 1.0, "maw": 1.0, "paw": 1.0},
	"crit_dash": {"gallop": true, "maw": 0.5},
	"jump": {"rise": 0.5, "maw": 0.7, "paw": 1.0},
	"plunge": {"lunge": 8, "maw": 1.0, "dip": 0.5},
	"through": {"gallop": true, "maw": 1.0, "lunge": 4},
	"flick": {"maw": 0.2},
	"thrust_wind": {"lunge": -4, "maw": 0.4},
	"thrust": {"lunge": 8, "maw": 1.0},
	"charge": {"gallop": true, "maw": 0.7},
	"crouch_low": {"lunge": -2, "dip": 1.0},
	"fallen": {"down": 1.0},
}


## The flail's ball hangs on its chain unless a swing flings it out along
## the haft: "fling" (0..1) per pose; "chain" (degrees) sets it outright.
const FLAIL_FLING := {
	"slash": {"fling": 1.0}, "slash_up": {"fling": 1.0}, "thrust": {"fling": 1.0},
	"windup": {"fling": 0.6}, "lowwind": {"fling": 0.5}, "plunge": {"fling": 1.0},
	"through": {"fling": 0.9}, "flick": {"fling": 0.8}, "jump": {"fling": 0.5},
	"crit_dash": {"fling": 0.4}, "charge": {"fling": 0.3}, "thrust_wind": {"fling": 0.4},
}


## The whip: "lash" (0..1) unfurls it from the coil toward "wang" (degrees,
## figure space: 0 is straight at the foe); "wlen" its full length.
const WHIP_LASH := {
	"windup": {"lash": 0.75, "wang": -150.0}, "slash": {"lash": 1.0, "wang": -14.0},
	"lowwind": {"lash": 0.6, "wang": 165.0}, "slash_up": {"lash": 1.0, "wang": 4.0},
	"thrust_wind": {"lash": 0.5, "wang": -120.0}, "thrust": {"lash": 1.0, "wang": 0.0},
	"crit_ready": {"lash": 0.7, "wang": -95.0}, "plunge": {"lash": 1.0, "wang": 40.0},
	"through": {"lash": 1.0, "wang": 10.0}, "flick": {"lash": 0.9, "wang": 20.0},
	"jump": {"lash": 0.5, "wang": -140.0}, "crit_dash": {"lash": 0.4, "wang": 175.0},
	"charge": {"lash": 0.35, "wang": 170.0}, "hurt": {"lash": 0.3, "wang": 150.0},
	"dodge": {"lash": 0.3, "wang": 160.0},
}


## The gunslinger: guns holstered at rest, drawn and lowered when ready,
## levelled (both of them) to fire.
const GUN_POSES := {
	"idle":  {"lean": 2, "crouch": 1, "stance": 6, "arm": 75, "sword": 85, "holster": true},
	"ready": {"lean": 4, "crouch": 2, "stance": 8, "arm": 45, "sword": 50},
	"aim":   {"lean": 0, "crouch": 2, "stance": 8, "arm": 0,  "sword": 0, "both": true},
}


## Barehanded: guard up with the fists; "windup" chambers a punch, "slash" is a
## straight punch, "slash_up" a high kick, "lowwind" chambers the knee,
## "plunge" an axe kick coming down, "flick" an uppercut.
const FIST_POSES := {
	"idle":        {"lean": 4,   "crouch": 2, "stance": 7,  "arm": -35, "sword": 0},
	"ready":       {"lean": 10,  "crouch": 4, "stance": 9,  "arm": -25, "sword": 0},
	"run":         {"lean": 30,  "crouch": 3, "stance": 8,  "arm": -10, "sword": 0, "hair": 4},
	"run2":        {"lean": 28,  "crouch": 1, "stance": 2,  "arm": 20,  "sword": 0, "hair": 5},
	"windup":      {"lean": -6,  "crouch": 4, "stance": 9,  "arm": 160, "sword": 0, "hair": 2},
	"slash":       {"lean": 24,  "crouch": 4, "stance": 12, "arm": 2,   "sword": 0, "hair": 4},
	"lowwind":     {"lean": 4,   "crouch": 3, "stance": 6,  "arm": -40, "sword": 0, "kick": 0.45, "kang": 40.0},
	"slash_up":    {"lean": -22, "crouch": 1, "stance": 3,  "arm": -70, "sword": 0, "kick": 1.0, "kang": -35.0, "hair": 4},
	"thrust_wind": {"lean": -4,  "crouch": 4, "stance": 9,  "arm": 170, "sword": 0},
	"thrust":      {"lean": 28,  "crouch": 4, "stance": 13, "arm": 0,   "sword": 0, "hair": 4},
	"charge":      {"lean": 36,  "crouch": 4, "stance": 11, "arm": -10, "sword": 0, "hair": 6},
	"crit_ready":  {"lean": 0,   "crouch": 6, "stance": 11, "arm": -75, "sword": 0},
	"jump":        {"lean": -10, "crouch": 0, "stance": 2,  "arm": -60, "sword": 0, "kick": 0.5, "kang": 50.0},
	"plunge":      {"lean": 14,  "crouch": 0, "stance": 3,  "arm": -90, "sword": 0, "kick": 1.0, "kang": 50.0, "hair": -4},
	"flick":       {"lean": 8,   "crouch": 2, "stance": 9,  "arm": -80, "sword": 0, "hair": 3},
}


## How wide the lizard's jaws gape in each pose (merged as "jaw").
const LIZARD_JAW := {
	"ready": 0.1, "windup": 0.55, "slash": 1.0, "lowwind": 0.45, "slash_up": 1.0,
	"thrust_wind": 0.4, "thrust": 1.0, "charge": 0.6, "crit_ready": 1.0, "hurt": 0.35,
	"dodge": 0.2, "crit_dash": 0.5, "jump": 0.7, "plunge": 1.0,
}


## The wolf under a wolf rider bares its teeth along with the rider's moves.
const WOLFRIDE := {
	"ready": {"maw": 0.1}, "aim": {"maw": 0.2}, "hurt": {"lunge": -3, "maw": 0.4},
	"dodge": {"lunge": -6}, "crit_ready": {"maw": 0.8, "howl": 0.4},
}

## The bear under a bear rider snarls and lunges along with the rider's moves.
const BEARRIDE := {
	"ready": {"maw": 0.1}, "windup": {"maw": 0.45}, "slash": {"maw": 0.8, "lunge": 3},
	"slash_up": {"maw": 0.6, "lunge": 2}, "thrust_wind": {"maw": 0.3, "lunge": -2},
	"thrust": {"maw": 0.8, "lunge": 4}, "crit_ready": {"maw": 1.0}, "hurt": {"maw": 0.4, "lunge": -2},
	"charge": {"maw": 0.6}, "dodge": {"lunge": -4},
}

## The snail under a snail knight stretches its head out with the knight's
## thrusts and pulls its eye stalks in when either of them is hurt.
const SNAILRIDE := {
	"ready": {"stalk": 0.2}, "slash": {"lunge": 2}, "thrust": {"lunge": 3}, "crit_ready": {"stalk": 1.0},
	"hurt": {"tuck": 1.0, "lunge": -2}, "dodge": {"tuck": 0.7, "lunge": -3}, "charge": {"stalk": 0.6},
}


## The elephant (and the reindeer) fights, the rider just holds on. Keys: rear (degrees, the
## whole animal tips back), ox (lunge), gore (head down, tusks forward, 0..1),
## toss (head flung up, 0..1), trunk (trunk raised, 0..1), gallop, down.
const ELEPHANT_POSES := {
	"idle": {}, "ready": {"trunk": 0.1},
	"run": {"gallop": true}, "run2": {"gallop": true},
	"windup": {"toss": 1.0, "trunk": 1.0, "ox": -3},
	"slash": {"gore": 1.0, "ox": 8},
	"lowwind": {"gore": 0.6, "ox": -3},
	"slash_up": {"toss": 1.0, "ox": 6},
	"hurt": {"toss": 0.5, "ox": -3},
	"dodge": {"ox": -6, "toss": 0.3},
	"crit_ready": {"rear": -24.0, "trunk": 1.0, "toss": 0.6},
	"crit_dash": {"gallop": true, "gore": 0.5},
	"jump": {"rear": -14.0, "trunk": 1.0},
	"plunge": {"gore": 1.0, "ox": 8},
	"through": {"gallop": true, "gore": 0.5},
	"flick": {}, "thrust_wind": {"gore": 0.4, "ox": -4},
	"thrust": {"gore": 1.0, "ox": 10},
	"charge": {"gallop": true, "gore": 0.7},
	"crouch_low": {"gore": 0.5},
	"fallen": {"down": 1.0},
}


## Tome users hold the book in front; "open" spreads its pages while casting.
const TOME_POSES := {
	"idle":    {"lean": 2,  "crouch": 1, "stance": 4, "arm": 70,  "sword": 0},
	"ready":   {"lean": 4,  "crouch": 2, "stance": 5, "arm": 35,  "sword": 0},
	"cast":    {"lean": -4, "crouch": 2, "stance": 7, "arm": -5,  "sword": 0, "open": true, "hair": 2},
	"cast_up": {"lean": -8, "crouch": 1, "stance": 7, "arm": -60, "sword": 0, "open": true, "hair": 3},
}

## Bow users: "sword" is the aim direction, "draw" the string pull (0..1) and
## "nock" whether an arrow sits on the string.
const BOW_POSES := {
	"idle":  {"lean": 2, "crouch": 1, "stance": 4, "arm": 0, "sword": 70, "draw": 0.0},
	"ready": {"lean": 4, "crouch": 2, "stance": 6, "arm": 0, "sword": 15, "draw": 0.2, "nock": true},
	"aim":   {"lean": 0, "crouch": 2, "stance": 7, "arm": 0, "sword": 0,  "draw": 1.0, "nock": true},
}
## A slinger's arm: the sling hangs from the hand at rest; "aim" whirls it
## overhead; "release" is the arm swung through, the cords flying out after.
const SLING_POSES := {
	"idle":    {"lean": 4, "crouch": 1, "stance": 4, "arm": 75, "sword": 90, "loaded": true},
	"ready":   {"lean": 8, "crouch": 2, "stance": 7, "arm": 60, "sword": 90, "loaded": true},
	"aim":     {"lean": -4, "crouch": 2, "stance": 8, "arm": -48, "sword": -90, "whirl": 1.0, "loaded": true},
	"release": {"lean": 16, "crouch": 3, "stance": 10, "arm": -10, "sword": -10, "sling": -20.0, "loaded": false},
}


## What the drider's eight legs do in each pose.
const DRIDER_LEGS := {
	"run": {"gallop": true}, "run2": {"gallop": true}, "through": {"gallop": true}, "crit_dash": {"gallop": true},
	"charge": {"gallop": true}, "windup": {"rise": 0.35}, "crit_ready": {"rise": 0.7}, "jump": {"rise": 0.6},
	"hurt": {"rise": 0.3}, "plunge": {"rise": 0.8}, "fallen": {"down": 1.0},
}


## What the spider under the goblin does in each pose (and where the goblin
## aims: from up there, down).
const SPIDERRIDE := {
	"ready": {"maw": 0.1, "sword": 4}, "run": {"gallop": true}, "run2": {"gallop": true}, "through": {"gallop": true}, "crit_dash": {"gallop": true},
	"charge": {"gallop": true, "maw": 0.6}, "windup": {"rise": 0.4, "maw": 0.4}, "slash": {"lunge": 3, "maw": 0.8}, "slash_up": {"rise": 0.3, "lunge": 2, "maw": 0.6},
	"lowwind": {"dip": 0.5}, "thrust_wind": {"rise": 0.25, "lunge": -2}, "thrust": {"lunge": 4, "maw": 0.8, "sword": 16}, "crit_ready": {"rise": 0.8, "maw": 1.0},
	"jump": {"rise": 0.5, "paw": 0.6}, "plunge": {"maw": 1.0}, "crouch_low": {"dip": 1.0}, "hurt": {"rise": 0.25, "lunge": -3, "maw": 0.3},
	"dodge": {"rise": 0.15, "lunge": -5}, "fallen": {"down": 1.0, "hop": Vector2(-19, 15), "lean": -84},
}


## The sphinx merges these over the bear's: she strikes with her forepaws
## ("claw" / "claw2", see _sphinx), and at rest sits up on her haunches.
const SPHINX_POSES := {
	"idle": {"sit": 1.0, "wing": 0.0}, "ready": {"wing": 0.2, "maw": 0.0},
	"run": {"wing": 0.4}, "run2": {"wing": 0.4},
	"windup": {"rise": 0.6, "lunge": -2, "claw": -38, "wing": 0.7, "maw": 0.4},
	"slash": {"rise": 0.12, "lunge": 8, "claw": 28, "wing": 0.45, "maw": 0.7, "dip": 0.2},
	"lowwind": {"dip": 0.5, "claw": 125, "wing": 0.2, "maw": 0.0},
	"slash_up": {"rise": 0.4, "lunge": 7, "claw": -36, "wing": 0.8, "maw": 0.7},
	"hurt": {"dip": 0.4, "wing": 0.6, "maw": 0.5}, "dodge": {"lunge": -7, "rise": 0.2, "wing": 0.8},
	"crit_ready": {"rise": 0.95, "claw": -32, "claw2": -58, "wing": 1.0, "maw": 0.5},
	"crit_dash": {"wing": 0.9}, "charge": {"wing": 0.7, "maw": 0.4},
	"jump": {"rise": 0.5, "claw": -30, "claw2": -50, "wing": 1.0, "maw": 0.4},
	"plunge": {"rise": 0.1, "lunge": 6, "claw": 35, "claw2": 15, "wing": 0.9, "maw": 0.8, "dip": 0.2},
	"through": {"claw": 5, "wing": 0.8, "maw": 0.6}, "flick": {"claw": -30, "maw": 0.0},
	"thrust_wind": {"claw": 150, "maw": 0.2}, "thrust": {"claw": 0, "wing": 0.4, "maw": 0.7},
	"crouch_low": {"down": 0.35, "dip": 0.6, "wing": 0.1}, "fallen": {"wing": 0.3},
}


## The tyrannosaur merges these over the bear's: the head goes up to strike and
## comes right down to a person's height to bite.
const TREX_POSES := {
	"ready": {"maw": 0.15, "dip": 0.05},
	"run": {"dip": 0.15, "maw": 0.2}, "run2": {"dip": 0.15, "maw": 0.2},
	"windup": {"rise": 0.7, "maw": 0.9, "lunge": -3}, "slash": {"dip": 0.95, "maw": 0.8, "lunge": 6},
	"lowwind": {"dip": 1.0, "maw": 0.5, "lunge": -3}, "slash_up": {"rise": 0.0, "dip": 0.5, "howl": 0.3, "maw": 0.9, "lunge": 7},
	"crit_ready": {"rise": 0.8, "howl": 0.6, "maw": 1.0, "arms": 0.5}, "crit_dash": {"dip": 0.3, "maw": 0.6},
	"charge": {"dip": 0.3, "maw": 0.8}, "hurt": {"rise": 0.3, "howl": 0.3, "maw": 0.5}, "dodge": {"rise": 0.4, "lunge": -7},
	"jump": {"rise": 0.5, "maw": 0.7, "stomp": 0.6}, "plunge": {"dip": 0.9, "maw": 1.0}, "through": {"dip": 0.4, "maw": 1.0},
	"thrust_wind": {"rise": 0.4, "maw": 0.5}, "thrust": {"dip": 0.8, "maw": 1.0}, "crouch_low": {"dip": 0.8},
}


## The jiangshi cannot bend: these go over the fist poses. Both arms are held
## out together, along "arm".
const JIANGSHI_POSES := {
	"idle": {"lean": 0, "crouch": 0, "stance": 2, "arm": 2}, "ready": {"lean": 2, "crouch": 1, "stance": 2, "arm": 0},
	"run": {"lean": 6, "crouch": 0, "stance": 2, "arm": 0}, "run2": {"lean": 4, "crouch": 2, "stance": 2, "arm": 4},
	"windup": {"lean": -8, "crouch": 2, "stance": 3, "arm": -78}, "slash": {"lean": 16, "crouch": 3, "stance": 4, "arm": 24},
	"lowwind": {"lean": 6, "crouch": 5, "stance": 3, "arm": 62, "kick": 0.0}, "slash_up": {"lean": -4, "crouch": 0, "stance": 3, "arm": -48, "kick": 0.0},
	"thrust_wind": {"lean": -8, "crouch": 2, "stance": 3, "arm": -20}, "thrust": {"lean": 20, "crouch": 2, "stance": 4, "arm": 0},
	"crit_ready": {"lean": -4, "crouch": 0, "stance": 2, "arm": -40}, "jump": {"lean": 0, "crouch": 0, "stance": 1, "arm": -6, "kick": 0.0},
	"plunge": {"lean": 14, "crouch": 0, "stance": 1, "arm": 34, "kick": 0.0}, "hurt": {"lean": -18, "crouch": 1, "stance": 3, "arm": -14},
	"dodge": {"lean": -24, "crouch": 0, "stance": 2, "arm": -10}, "fallen": {"lean": -46, "crouch": 8, "stance": 5, "arm": -30},
}


## What the gnome's machine does in each pose, over the plain ones.
const MECH_POSES := {
	"idle": {"lean": 0, "crouch": 1, "stance": 7, "arm": 34, "claw": 22}, "ready": {"lean": 6, "crouch": 3, "stance": 9, "arm": 8, "claw": -18, "spin": 0.3},
	"run": {"lean": 14, "crouch": 2, "stance": 12, "arm": 12, "claw": -10}, "run2": {"lean": 10, "crouch": 0, "stance": 3, "arm": 18, "claw": 0},
	"windup": {"lean": -18, "crouch": 5, "stance": 10, "arm": -14, "ext": -5.0, "claw": -30, "spin": 1.0},
	"slash": {"lean": 22, "crouch": 4, "stance": 12, "arm": 6, "ext": 6.0, "claw": 30, "spin": 1.0},
	"lowwind": {"lean": 10, "crouch": 6, "stance": 10, "arm": 20, "ext": -2.0, "claw": 80},
	"slash_up": {"lean": -10, "crouch": 1, "stance": 10, "arm": 20, "claw": -42, "cext": 6.0, "grip": 0.8},
	"thrust_wind": {"lean": -18, "crouch": 5, "stance": 10, "arm": 0, "ext": -5.0, "claw": -20, "spin": 1.0},
	"thrust": {"lean": 22, "crouch": 4, "stance": 12, "arm": 0, "ext": 6.0, "claw": 24, "spin": 1.0},
	"crit_ready": {"lean": -8, "crouch": 2, "stance": 10, "arm": -52, "claw": -100, "spin": 1.0, "charge": 1.0, "cheer": true},
	"charge": {"lean": 26, "crouch": 4, "stance": 11, "arm": 0, "ext": 3.0, "claw": -20, "spin": 1.0},
	"hurt": {"lean": -24, "crouch": 4, "stance": 9, "arm": 46, "claw": 40}, "dodge": {"lean": -22, "crouch": 5, "stance": 10, "arm": 20, "claw": 0, "jet": 0.6},
	"jump": {"lean": -6, "crouch": 1, "stance": 5, "arm": 20, "claw": -40, "jet": 1.0}, "crouch_low": {"lean": 10, "crouch": 8, "stance": 10, "arm": 30, "claw": 20},
	"fallen": {"lean": -22, "crouch": 10, "stance": 12, "arm": 62, "claw": 70, "dead": true},
}


func set_pose(n: String, extra: Dictionary = {}) -> void:
	if weapon_type == "tome" and not trooper and not lowelf and TOME_POSES.has(n):
		pose = TOME_POSES[n].duplicate()
	elif (gunslinger or buccaneer or skelpirate) and GUN_POSES.has(n):
		pose = GUN_POSES[n].duplicate()
	elif slinger and SLING_POSES.has(n):
		pose = SLING_POSES[n].duplicate()
	elif (weapon_type == "bow" or trooper or lowelf) and BOW_POSES.has(n):
		pose = BOW_POSES[n].duplicate()
	elif weapon_type == "holystaff" and HOLY_POSES.has(n):
		pose = HOLY_POSES[n].duplicate()
	elif weapon_type == "katana" and KATANA_POSES.has(n):
		pose = KATANA_POSES[n].duplicate()
	elif weapon_type == "fist" and FIST_POSES.has(n):
		pose = FIST_POSES[n].duplicate()
	elif (weapon_type == "horn" or lizard or lionman) and HORN_POSES.has(n):
		pose = HORN_POSES[n].duplicate()
	elif weapon_type == "rapier" and RAPIER_POSES.has(n):
		pose = RAPIER_POSES[n].duplicate()
	elif katar and KATAR_POSES.has(n):
		pose = KATAR_POSES[n].duplicate()
	elif weapon_type == "spear" and SPEAR_POSES.has(n):
		pose = SPEAR_POSES[n].duplicate()
	else:
		pose = POSES[n].duplicate()
	if ox:
		pose.merge(ELEPHANT_POSES.get(n, {}), true)
	elif bear or wolf or dragon:
		pose.merge(BEAR_POSES.get(n, {}), true)
	elif elephant or reindeer:
		pose.merge(ELEPHANT_POSES.get(n, {}), true)
	if sphinx:
		pose.merge(SPHINX_POSES.get(n, {}), true)
	elif trex:
		pose.merge(TREX_POSES.get(n, {}), true)
	if weapon_type == "flail":
		pose.merge(FLAIL_FLING.get(n, {}), true)
	elif weapon_type == "whip":
		pose.merge(WHIP_LASH.get(n, {}), true)
	if (lizard or lionman) and LIZARD_JAW.has(n):
		pose["jaw"] = LIZARD_JAW[n]
	elif kobold and LIZARD_JAW.has(n):
		pose["jaw"] = LIZARD_JAW[n] * 0.7
	elif lizfolk and LIZARD_JAW.has(n):
		pose["jaw"] = LIZARD_JAW[n] * 0.5
	if troll:
		pose.merge(TROLL_POSES.get(n, {}), true)
	for id: String in BATCH27_POSES:
		if get(id):
			pose.merge(BATCH27_POSES[id].get(n, {}), true)
	if capoeirista:
		pose.merge(CAPOEIRA_POSES.get(n, {}), true)
	if jiangshi:
		pose.merge(JIANGSHI_POSES.get(n, {}), true)
	elif gnomemech:
		pose.merge(MECH_POSES.get(n, {}), true)
	if bearmount:
		pose.merge(BEARRIDE.get(n, {}), true)
	if snailknight:
		pose.merge(SNAILRIDE.get(n, {}), true)
	if wolfmount:
		pose.merge(WOLFRIDE.get(n, {}), true)
	if spiderrider:
		pose.merge(SPIDERRIDE.get(n, {}), true)
	if drider:
		pose.merge(DRIDER_LEGS.get(n, {}), true)
	elif meteorhammer and n in ["ready", "crit_ready"]:
		pose["whirl"] = 0.85 if n == "ready" else 1.0
	elif meteorhammer and n == "idle":
		pose["arm"] = 10  # the ball hangs clear of the legs
	elif opera and pose.get("open", false):
		pose["arm"] = 24  # held out low, clear of her mouth
	elif woodelf and n == "crit_ready":
		pose["sword"] = -40  # the bow raised, clear of her face
	elif lowelf and n == "crit_ready":
		pose["sword"] = -52  # the gun shouldered, not across her face
	elif darkelf and n == "idle":
		pose["arm"] = 20  # the glaive stood out in front, its head clear of the face
		pose["sword"] = -76
	elif darkelf and n == "crit_ready":
		pose["arm"] = -20
		pose["sword"] = -62
	elif fairylady and n == "crit_ready":
		pose["arm"] = -38
		pose["spread"] = 1.0
		pose["span"] = 1.3
	elif fairylady and n in ["hurt", "fallen"]:
		pose["beat"] = 0.0
	elif orc and n == "crit_ready":
		pose["arm"] = -28
		pose["sword"] = -76
	elif orc and n in ["slash", "hurt", "fallen"]:
		pose["sword"] = {"slash": 36, "hurt": 150, "fallen": 178}[n]
	elif fairy and n == "crit_ready":
		pose["arm"] = -45  # the wand up, clear of her face
	elif (cyclops or ogre or hobgoblin) and n == "crit_ready":
		pose["arm"] = -25  # fists out in front of the face, not over it
		pose["sword"] = -78
	elif (cyclops or ogre) and n in ["slash", "lowwind", "hurt", "fallen"]:
		# the haft is long: the head of it stops at the ground
		pose["sword"] = {"slash": 34, "lowwind": 172, "hurt": -20, "fallen": 178}[n]
	elif hobgoblin and n in ["slash", "hurt", "fallen"]:
		pose["sword"] = {"slash": 42, "hurt": 155, "fallen": 176}[n]
	elif taseti and n == "crit_ready":
		pose["sword"] = -35  # the longbow raised, but not across her face
	elif shotelai and n == "slash":
		pose["sword"] = 30  # the hook reaches down from there
	elif diver and n == "idle":
		pose["arm"] = 35  # the harpoon stands clear of the helmet's window
		pose["sword"] = -80
	if elder and n in ["idle", "ready"]:
		pose["lean"] = float(pose["lean"]) + 12.0  # stooped over the staff
		pose["crouch"] = float(pose["crouch"]) + 1.0
	pose.merge(extra, true)


func _process(delta: float) -> void:
	t += delta * (1.0 - stone)  # stone slows to a stop
	if stone > 0.0:
		if material == null:
			if _stone_shader == null:
				_stone_shader = Shader.new()
				_stone_shader.code = STONE_SHADER
			var sm := ShaderMaterial.new()
			sm.shader = _stone_shader
			material = sm
		(material as ShaderMaterial).set_shader_parameter("amount", stone)
	elif material != null:
		material = null
	scale = Vector2.ONE * S * size
	flash = maxf(0.0, flash - delta * 5.0)
	glint = maxf(0.0, glint - delta * 1.5)
	proc_t = maxf(0.0, proc_t - delta)
	disarm_t = maxf(0.0, disarm_t - delta)
	hex_t = maxf(0.0, hex_t - delta)
	if trail:
		ghosts.append({"pos": position, "pose": pose.duplicate(), "facing": facing, "life": 1.0})
	for g in ghosts:
		g["life"] -= delta * 4.0
	ghosts = ghosts.filter(func(g): return g["life"] > 0.0)
	queue_redraw()


func _draw() -> void:
	if buried:  # (every redraw clears the clip, so it is set here)
		RenderingServer.canvas_item_set_clip(get_canvas_item(), true)
	# ground shadow stays on the floor during jumps
	var gy := (ground_y - position.y) / S
	draw_set_transform(Vector2(0, gy), 0.0, Vector2(1, 0.3))
	draw_circle(Vector2.ZERO, 22.0 if elephant else (17.0 if mounted or bear or drider or sphinx or gnomemech else (20.0 if dragon or trex or flower else (13.0 if wolf else (12.0 if broom or gazer else 9.0)))), Color(0, 0, 0, 0.28 * alpha))

	for g in ghosts:
		var gc := ghost_col
		gc.a = g["life"] * 0.35 * alpha
		_figure(g["pose"], (g["pos"] - position) / (S * size), g["facing"], gc, true)
	for c in clones:
		var ca: float = c["a"]
		if ca > 0.01:
			var coff: Vector2 = (c["pos"] - position) / (S * size)
			if c.has("shade"):
				_draw_shade(c, coff, ca)
				continue
			for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
				_figure(c["pose"], coff + o / S, c["facing"], Color(0.07, 0.04, 0.1, ca), true)
			_figure(c["pose"], coff, c["facing"], Color(1, 1, 1, ca), false)

	if alpha > 0.01:
		var oc := Color(0.07, 0.04, 0.1, alpha)
		for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
			_figure(pose, o / S, facing, oc, true)
		_figure(pose, Vector2.ZERO, facing, Color(1, 1, 1, alpha), false)
		if flash > 0.0:
			_figure(pose, Vector2.ZERO, facing, Color(1, 1, 1, flash * alpha), true)
		if glint > 0.0:
			_star(_tip, 2.0 + glint * 6.0, Color(1, 1, 0.85, minf(1.0, glint * 1.5)))
	draw_set_transform(Vector2.ZERO)


## A clone with a "shade": the fighter as a solid shadow rimmed with paler
## light, two red eyes in it.
func _draw_shade(c: Dictionary, off: Vector2, a: float) -> void:
	var dark: Color = c["shade"]
	_fig_scale = float(c.get("size", 1.0))
	for o: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
		_figure(c["pose"], off + o / S, c["facing"], Color(dark.lerp(Color(0.7, 0.4, 1.0), 0.75), a), true)
	_eye = Vector2(8.0, -14.0)  # for a beast that keeps no eye point
	_figure(c["pose"], off, c["facing"], Color(dark, a), true)
	for x: float in [-1.2, 1.6]:
		draw_circle(_eye + Vector2(x, 0), 1.0, Color(1.0, 0.2, 0.25, a))
	_fig_scale = 1.0


func _c(k: String, col: Color, mono: bool) -> Color:
	if mono:
		return col
	var c: Color = pal[k]
	c.a *= col.a
	return c


func _figure(p: Dictionary, off: Vector2, fc: int, col: Color, mono: bool) -> void:
	if capoeirista and p.get("ginga", false):
		p = _ginga(p)
	draw_set_transform(off, 0.0, Vector2(fc, 1) * _fig_scale)
	_rot = deg_to_rad(float(p.get("rot", 0.0)))
	_base = Vector2(float(p.get("ox", 0.0)), float(p.get("oy", 0.0)))
	_pivot = PIVOT
	if mounted:
		# rearing tips horse and rider back around the hind hooves
		_pivot = Vector2(-9, -2)
		# (a tall camel only half-rears, or its head would leave the screen)
		if not spiderrider:
			_rot += deg_to_rad(float(p.get("rear", 0.0)) * (0.55 if camel else 1.0))
		else:
			_pivot = Vector2(0, -10.4)  # the spider rears by itself; the goblin's seat follows it
		if zebrarider and p.has("buck"):
			_pivot = Vector2(7, -2)  # up on the forelegs
			_rot += deg_to_rad(28.0 * float(p["buck"]))
	if winged or broom or psychic or fish or artificer or fairy or fairylady or gazer or imp or banshee or harpy or siren or telekinetic:
		_base.y -= hover + sin(t * 3.0) * 1.2 + (4.0 if p.get("gallop", false) else 0.0)
	if bear:
		_bear(p, col, mono)
		return
	if slime:
		_slime(p, col, mono)
		return
	if spider:
		_spider(p, col, mono)
		return
	if ox:
		_oxen(p, col, mono)
		return
	if mimic:
		_mimic(p, col, mono)
		return
	if kraken:
		_kraken(p, col, mono)
		return
	if hydra:
		_hydra(p, col, mono)
		return
	if wyrm:
		_wyrm(p, col, mono)
		return
	if basilisk:
		_basilisk(p, col, mono)
		return
	if cockatrice:
		_cockatrice(p, col, mono)
		return
	if sphinx:
		_sphinx(p, col, mono)
		return
	if trex:
		_trex(p, col, mono)
		return
	if gnomemech:
		_gnome_mech(p, col, mono)
		return
	if flower:
		_flower(p, col, mono)
		return
	if tiger:
		_tiger(p, col, mono)
		return
	if wolf:
		_wolf(p, col, mono)
		return
	if dragon:
		_dragon(p, col, mono)
		return
	if gazer:
		_gazer(p, col, mono)
		return
	if elephant or reindeer:
		# the rider keeps a steady seat whatever the mount is doing
		var rp: Dictionary = POSES["ready"].duplicate()
		for k in p:
			if not POSES["ready"].has(k):
				rp[k] = p[k]
		rp["lean"] = 6
		rp["arm"] = 20
		rp["noweapon"] = true
		p = rp
	var lean := deg_to_rad(float(p["lean"]))
	if centaur:
		lean *= 0.6  # the man bends at the waist; the horse body stays level
	var crouch := float(p["crouch"])
	var st := float(p["stance"]) * (0.65 if golem else 1.0)
	var hf := float(p.get("hair", 0.0)) + sin(t * 7.0) * 0.6
	var cf := hf * 0.6
	var up := Vector2(0, -1).rotated(lean)
	var fwd := Vector2(1, 0).rotated(lean)
	var hip := Vector2(-1, -25 + crouch * 0.3) if mounted else Vector2(0, -11 + crouch)
	var seat := Vector2.ZERO  # where a spider rider's saddle is, with or without the goblin in it
	if broom:
		hip = Vector2(0, -12 + crouch * 0.3)
	elif centaur:
		hip = Vector2(8, -24 + crouch * 0.3)  # the man's waist rises out of the horse's chest
	elif camel:
		hip = Vector2(-2, -35 + crouch * 0.3)  # perched on the hump
	elif drake:
		hip = Vector2(-4, -28 + crouch * 0.3)
	elif wolfmount:
		hip = Vector2(-2, -25 + crouch * 0.3)  # low on the wolf's back
	elif birdmount:
		hip = Vector2(-3, -36 + crouch * 0.3)  # in the saddle on the bird's back
	elif bearmount:
		hip = Vector2(-5, -31 + crouch * 0.3)  # astride the bear, behind the shoulder hump  # saddle behind the shoulders
	elif elephant:
		hip = Vector2(-3, -42 + crouch * 0.3)  # high on the elephant's back
	elif snailknight:
		hip = Vector2(-5, -31 + crouch * 0.3)  # in the saddle on the crown of the shell
	elif gobtower:
		hip = Vector2(-1, -23 + crouch * 0.3)  # astride the shoulders of the goblin below
	elif drider:
		hip = Vector2(5, -17 + crouch * 0.4)  # the waist rises out of the front of the spider
	elif faceless:
		hip = Vector2(0, -14 + crouch)  # long, long legs
	elif spiderrider:
		# on the spider's shoulders, tipping back with it as it rears
		var tip := -_spider_rise(p) * 0.6
		var hub := Vector2(-6.5, -10.4)
		hip = hub + (Vector2(1.0 + float(p.get("lunge", 0.0)) * 1.3, -21.5 + crouch * 0.3 + float(p.get("dip", 0.0)) * 3.0) - hub).rotated(tip)
		seat = hip
		lean += tip * 0.6
		hip += p.get("hop", Vector2.ZERO) as Vector2
		up = Vector2(0, -1).rotated(lean)
		fwd = Vector2(1, 0).rotated(lean)
	var sh := hip + up * (10.0 if centaur or faceless else 8.0)  # a centaur's man-half stands tall
	var head := sh + up * 4.2 + fwd * 0.4
	if golem:
		head = sh + up * 3.4 + fwd * 1.2  # the block head sits sunk between the shoulders
	var ff := Vector2(st, 0)
	var bf := Vector2(-st * 0.8, 0)
	var fk := (hip + ff) * 0.5 + Vector2(1.5 + crouch * 0.5, 0)
	var bk := (hip + bf) * 0.5 + Vector2(0.5 + crouch * 0.3, 0)
	if p.has("kick") and not mounted and not gnomeng and not drider:
		var kk := clampf(float(p["kick"]), 0.0, 1.0)
		var kd := Vector2.from_angle(deg_to_rad(float(p.get("kang", 0.0))))
		ff = ff.lerp(hip + kd * 12.5, kk)
		fk = fk.lerp(hip.lerp(ff, 0.5) + Vector2(kd.y, -kd.x) * 1.2, kk)
	if orcarcher and p.has("feet"):
		# both soles against the bow
		var fd := Vector2.from_angle(deg_to_rad(float(p["feet"])))
		ff = hip + fd * 12.6 + Vector2(0, 1.6)
		bf = hip + fd * 12.6 - Vector2(0, 1.8)
		fk = hip.lerp(ff, 0.5) + Vector2(0.6, -2.6)
		bk = hip.lerp(bf, 0.5) + Vector2(0.2, -3.4)
	var arm_d := Vector2.from_angle(deg_to_rad(float(p["arm"])))
	var hand := sh + fwd * 0.5 + arm_d * (8.6 if faceless or troll or abomination else 6.0)
	var sw_d := Vector2.from_angle(deg_to_rad(float(p["sword"])))
	if katar:
		sw_d = arm_d  # the blade stands straight out from the fist
	var perp := Vector2(-sw_d.y, sw_d.x)
	var back_hand := hand
	if slinger:
		back_hand = sh + fwd * 1.6 + Vector2(0, 5.4)  # the free hand dipping into the stone pouch at the hip
	elif weapon_type == "bow" or trooper or lowelf:
		# bow arm points along the aim; the string hand pulls back toward the chest
		hand = sh + fwd * 0.5 + sw_d * 6.0
		back_hand = hand - sw_d * (2.5 + float(p.get("draw", 0.0)) * 5.5)
		if trooper or lowelf:
			hand = sh + fwd * 1.8 - up * 3.0 + sw_d * 4.6  # the gun held low, at the chest, where it can be seen
			back_hand = hand - sw_d * 5.4
		elif crossbow:
			back_hand = hand - sw_d * 6.5  # the stock tucked to the cheek, finger on the trigger
		if blowdart and p.get("nock", false):
			# the blowgun raised to the lips: one hand by the mouth, one out along the tube
			var mouth := head + Vector2(2.6, 1.4)
			back_hand = mouth + sw_d * 2.6 + Vector2(0, 0.8)
			hand = mouth + sw_d * 8.5 + Vector2(0, 0.6)
	if orcarcher and p.has("feet"):
		hand = hip + Vector2.from_angle(deg_to_rad(float(p["feet"]))) * (11.0 - float(p.get("draw", 0.0)) * 13.0)
		back_hand = hand + Vector2(0.2, 1.4)
	if gunslinger:
		if p.has("fan"):
			# the off hand sweeping back across the hammer
			back_hand = hand - sw_d * 1.0 + up * (2.6 - float(p["fan"]) * 2.4) - fwd * 1.2
		elif p.get("both", false):
			back_hand = hand + up * 2.2 - fwd * 1.4  # the second gun levelled just above the first
		elif p.get("holster", false):
			back_hand = hip - fwd * 1.4 + up * 1.0  # hand hovering by the holster
		else:
			back_hand = sh - fwd * 1.0 + Vector2.from_angle(deg_to_rad(float(p["arm"]) + 25.0)) * 6.0
	if cowboy:
		var rp2: Variant = p.get("rope", null)
		if rp2 is String:
			back_hand = sh + up * 9.5 + fwd * 1.5  # twirling the loop overhead
		elif rp2 is Vector2:
			back_hand = sh + fwd * 4.5 + up * 2.0  # hauling on the rope
		else:
			back_hand = sh + fwd * 4.8 - up * 2.6  # the reins, low over the horse's neck
	var bw := bulk
	var lw := 1.0 if armored or diver else (2.2 if golem else (-1.5 if skeleton else (-1.0 if faceless else (1.4 if cyclops or ogre or troll or abomination else (0.7 if orc or orcarcher else (-0.8 if fairy else 0.0))))))  # a golem stands on stone pillars, a skeleton on bare bones
	# katana: the scabbard rides at the belt, mouth forward, tip back and down
	var sheathed := weapon_type == "katana" and bool(p.get("sheathed", false))
	var saya_m := hip + fwd * 2.5 + up * 1.5
	var saya_d := Vector2.from_angle(deg_to_rad(160.0) + lean)
	var tsuba := saya_m - saya_d * 12.0 * float(p.get("out", 0.0))
	if sheathed:
		hand = tsuba - saya_d * 1.8  # hand on the hilt, ready to draw
		back_hand = saya_m + saya_d * 1.2  # thumb on the scabbard mouth
	elif weapon_type == "katana":
		back_hand = hand - sw_d * 2.6  # two-handed grip
	if armored and not weapon_type in ["bow", "tome"]:
		back_hand = sh + fwd * 4.0 + Vector2(0, 3.5)  # shield arm held across the body
	elif viking or gladiator or shamshir or zulu or immortal or hoplite or mermaid or eaglewarrior or mamluk or rajput or centurion or jaguar or draugr or paladin or praetorian or shotelai or maasai or (nihang and not p.get("ring", false)) or (centauress and weapon_type == "sword"):
		# round shield held out front; "bash" punches it forward at the foe
		var bash := float(p.get("bash", 0.0))
		back_hand = sh + fwd * (4.0 + bash * 5.0) + Vector2(0, 3.5 - bash * 2.0)
	elif hussar:
		back_hand = sh + fwd * 4.8 - up * 2.6  # the reins, low over the horse's neck
	elif centaur and not centauress:
		back_hand = hand - sw_d * 3.4  # both hands on the long haft
	elif diver and not p.get("noweapon", false):
		back_hand = hand - sw_d * 4.6  # both gloves on the shaft
	elif diver:
		back_hand = sh + fwd * 4.6 - up * 1.0  # the line in the other hand
	elif zebrarider or fairyknight or abomination or orcarcher:
		back_hand = _batch27_hand(sh, back_hand, arm_d, fwd, up, p)
	elif capoeirista or scribe or varangian or tlingit:
		back_hand = _batch22_hand(hip, sh, hand, sw_d, arm_d, fwd, up, p)
	elif luchador and p.get("armsup", false):
		back_hand = sh - fwd * 2.6 + up * 6.0  # both arms up for the crowd
	elif luchador:
		back_hand = sh + fwd * 3.0 + up * 0.4 + arm_d * 0.8  # open hands, ready to grapple
	elif sharktooth:
		back_hand = sh + fwd * 3.0 - up * 1.4 + arm_d * 0.6
	elif falxman:
		back_hand = hand - sw_d * 4.4  # both hands on the long haft
	elif hwarang:
		back_hand = sh - fwd * 5.0 + up * 1.0  # the free sleeve trailing behind, for balance
	elif nihang and p.get("ring", false):
		back_hand = sh + up * 7.0 + fwd * 3.0
	elif agojie and p.get("musket", false):
		back_hand = hand + sw_d * 6.5  # free hand forward on the barrel
	elif agojie and p.has("razor"):
		back_hand = hand - sw_d * 4.0  # both hands on the great razor
	elif agojie:
		back_hand = sh + fwd * 2.8 - up * 1.0 + arm_d * 0.8  # rear fist up
	elif chasqui and p.get("conch", false):
		back_hand = head + Vector2(3.4, 2.0)  # the conch at his lips
	elif chasqui and p.get("quipu", false):
		back_hand = sh + fwd * 6.6 - up * 0.2  # the message held out
	elif chasqui:
		back_hand = sh - fwd * 3.2 - up * 3.6 - arm_d * 1.6  # pumping behind him as he runs
	elif opera and p.get("open", false):
		# one hand on her heart; "wide" (0..1) flings it out behind her
		back_hand = (sh + fwd * 3.6 - up * 2.4).lerp(sh - fwd * 5.4 + up * 2.6, clampf(float(p.get("wide", 0.0)), 0.0, 1.0))
	elif opera:
		back_hand = hip + fwd * 3.6 + up * 3.2  # held before her at the waist
	elif katar:
		back_hand = sh + fwd * 1.2 + Vector2.from_angle(deg_to_rad(float(p.get("arm2", 70.0)))) * 5.6
	elif amazon:
		back_hand = hand - sw_d * 4.0  # both hands on the spear shaft
	elif executioner:
		back_hand = hand - sw_d * 3.0  # both fists on the haft
	elif gravedigger:
		back_hand = hand - sw_d * 3.4  # both hands on the spade shaft
	elif demonlord:
		back_hand = hand - sw_d * 3.0  # both hands on the long hilt
	elif maori:
		back_hand = hand - sw_d * 6.0  # both hands well apart on the taiaha
	elif oni:
		back_hand = hand - sw_d * 3.2  # both fists on the kanabo
	elif troll:
		back_hand = sh - fwd * 1.6 + arm_d.rotated(0.3) * 8.2  # knuckles by the ground
	elif cyclops or ogre:
		back_hand = hand - sw_d * 3.6  # both fists on the haft
	elif fairylady and p.get("both", false):
		back_hand = hand + Vector2(0, 2.6) - fwd * 1.0  # both hands out at the foe
	elif fairylady:
		back_hand = sh - fwd * 5.0 + up * (2.2 if p.get("open", false) else -2.6)  # an arm held out, as if to curtsey
	elif orc and p.get("twohand", false):
		back_hand = hand - sw_d * 3.4
	elif orc:
		back_hand = sh + fwd * 3.6 - up * 1.6 + arm_d * 0.6  # the rear fist ready
	elif jiangshi:
		back_hand = hand + Vector2(-1.6, -2.4)  # both arms out stiff, side by side
	elif fairy:
		back_hand = sh - fwd * 3.4 + up * (2.4 if p.get("open", false) else -2.4) - arm_d * 0.8  # the free arm out for balance
	elif hobgoblin:
		back_hand = sh + fwd * 3.0 - up * 0.6 + arm_d * 0.8  # the rear fist up before the chest
	elif balrog:
		back_hand = sh + fwd * 2.4 + Vector2(0, 5.6)  # the free claw hanging, half clenched
	elif corsair and p.get("pistol", false):
		back_hand = sh + fwd * 8.5 + up * 1.0  # flintlock levelled at the foe
	elif martial or muaythai:
		back_hand = sh + fwd * 2.6 + up * 2.4 + arm_d * 0.6  # rear fist guarding the chin
	elif matador:
		# the muleta held out low in front; "sweep" swings it out to the side
		back_hand = (hip + fwd * 3.6 + up * 3.0).lerp(sh - fwd * 5.0 + up * 1.0, clampf(float(p.get("sweep", 0.0)), 0.0, 1.0))
	elif vamphunter and (p.get("stake", false) or p.get("cross", false)):
		back_hand = sh + fwd * 6.0 + up * (3.0 if p.get("cross", false) else 0.6)  # held out at the foe
	elif lionman:
		back_hand = sh + fwd * 3.4 + up * 1.4 + arm_d * 0.6  # the rear paw up, claws out
	elif blowdart and not p.get("nock", false):
		back_hand = hip + fwd * 1.0 + up * 2.6  # the free hand resting on the dart tube
	elif urumi:
		back_hand = sh + fwd * 2.6 + up * 0.4 + arm_d * 0.4  # the little shield held up before the chest
	elif faceless:
		back_hand = sh + fwd * 4.4 + up * 1.6 + arm_d * 1.2  # the rear hand raised, claws spread
	elif onmyoji:
		back_hand = sh + fwd * 3.2 + up * 2.8  # two fingers raised before the lips in the sword seal
	elif zombie or mummy:
		back_hand = sh + fwd * 6.6 + up * 0.2 + arm_d * 0.4  # both arms reaching out for the foe
	elif gnomeng:
		# both his own hands stay on the levers; "arm" swings the machine
		hand = sh + fwd * (5.6 + bulk * 0.6) - up * 2.6
		back_hand = sh + fwd * (3.8 + bulk * 0.6) - up * 2.6
	elif meteorhammer:
		# the rear hand pays out the cord
		back_hand = (hip - fwd * 4.2 + up * 2.6).lerp(sh + up * 6.0 - fwd * 1.0, clampf(float(p.get("feed", 0.0)), 0.0, 1.0))
	elif nun and p.get("pray", false):
		hand = sh + fwd * 4.2 + up * 0.2
		back_hand = hand - fwd * 0.4
	elif nun and p.get("spread", false):
		back_hand = sh - fwd * 5.6 + up * 2.4
	elif nun:
		back_hand = sh + fwd * 2.2 + (arm_d * 4.0 + Vector2(0, 2.6)).rotated(0.5)  # the second dagger, a little behind the first
	elif spiderrider:
		back_hand = sh + fwd * 4.6 - up * 2.8  # the reins
	elif skelpirate and not p.get("both", false):
		back_hand = sh + fwd * 3.4 - up * 3.0 + arm_d * 0.8  # the hook, held across him
	elif chirurgion:
		back_hand = sh + fwd * 3.8 - up * 0.4 + arm_d * 0.6  # forceps at the ready
	elif wuxia and p.get("seal", false):
		back_hand = sh + fwd * 3.4 + up * 2.2
	elif wuxia:
		back_hand = sh - fwd * 4.6 + up * 2.0 - arm_d * 0.8  # the free hand out behind, balancing the blade
	elif plainsrider:
		back_hand = sh + fwd * 3.6 - up * 3.0  # the shield on the rein arm
	elif xiaolin and p.get("pray", false):
		hand = sh + fwd * 4.4 + up * 0.6
		back_hand = hand - fwd * 0.4
	elif xiaolin and p.get("wings", false):
		back_hand = sh - fwd * 5.4 + up * 4.2  # the crane's other wing
	elif xiaolin and p.get("stow", false):
		back_hand = sh + fwd * 2.8 + up * 1.6  # rear hand guarding the centre
	elif yeti or golem or sasquatch:
		back_hand = sh + fwd * 3.2 + up * 1.0 + arm_d * 0.8  # the rear fist held up, knuckles out
	elif lizbandit:
		back_hand = hip + fwd * 2.8 + up * 2.4 + arm_d * 0.8  # the hatchet held low and ready in the off hand
	elif monk and p.get("swig", false):
		back_hand = head + fwd * 2.4 - up * 0.4  # the jug tipped up to his lips
	elif monk:
		back_hand = sh + fwd * 2.8 + up * 1.8 + arm_d * 0.6  # rear fist up by the chin
	elif highlander:
		back_hand = hand - sw_d * 3.4  # both hands on the claymore's long grip
	elif berserker:
		back_hand = sh + fwd * 2.6 + up * 0.8 + arm_d * 1.6  # the second axe raised alongside the first
	elif inquisitor:
		back_hand = (hip - fwd * 3.0 + up * 2.0).lerp(sh + fwd * 6.0 + up * 5.0, clampf(float(p.get("lantern", 0.0)), 0.0, 1.0))
	elif bard or skald:
		# strumming hand on the lute's belly
		var strum := 0.9 * sin(t * 22.0) if (p.get("open", false) or p.get("strum", false)) else 0.0
		back_hand = hip + up * (3.6 + strum) + fwd * 3.4
	elif nightlady and p.has("kiss"):
		# fingers to the lips, then flung out toward the foe ("blow" 0..1)
		back_hand = (head + fwd * 2.6 + up * -1.4).lerp(sh + fwd * 7.5 + up * 2.5, float(p.get("blow", 0.0)))
	elif nightlady:
		back_hand = hip - fwd * 3.6 + up * 1.8  # hand on the hip
	elif succubus:
		back_hand = hip - fwd * 3.4 + up * 2.0  # hand on the hip
	elif mistress:
		back_hand = hip - fwd * 2.4 + up * 3.2  # free hand folded behind the back
	elif plaguedoc:
		back_hand = hip - fwd * 2.2 + up * 2.6  # the censer hanging from the lowered hand
	elif ringmaster:
		back_hand = sh + fwd * 2.2 - up * 2.0  # thumb hooked in the lapel
	elif adventurer:
		back_hand = sh - fwd * 3.8 + up * 2.6  # the torch held up behind, lighting the way
	elif landsknecht:
		back_hand = hand - sw_d * 3.6  # both hands on the long grip (or on the blade, for the Mordhau)
	elif (musketeer or bayonet) and p.get("musket", false):
		back_hand = hand + sw_d * 6.5  # free hand forward on the barrel
	elif bayonet:
		back_hand = hand - sw_d * 6.0  # both hands on the musket, the rear one at the wrist of the stock
	elif musketeer and p.get("doff", false):
		back_hand = sh + fwd * 1.5 + up * 5.0  # the hat swept off and held up
	elif weapon_type == "rapier":
		back_hand = sh - fwd * 4.5 + up * 3.0  # free hand raised behind, en garde
	elif psychic:
		back_hand = sh + up * 6.0 + fwd * 2.6  # two fingers to the temple, concentrating
	elif yamabushi and p.get("conch", false):
		back_hand = head + fwd * 3.0 + Vector2(0, 1.4)  # the conch at his lips
	elif magitek:
		back_hand = hand + arm_d * 3.0 + Vector2(-arm_d.y, arm_d.x) * 1.2  # steadying the cannon's barrel from below
	elif telekinetic:
		back_hand = sh + fwd * 4.4 + up * (1.4 + (3.0 if p.get("open", false) else 0.0))  # the other palm out at the foe too
	elif dancer:
		back_hand = sh - fwd * 3.0 + up * 6.0  # free arm lifted high, palm to the sky
	elif pirate and p.get("rope", false):
		back_hand = sh + up * 6.5 + fwd * 0.6  # free hand up on the rope
	elif janissary and p.get("musket", false):
		back_hand = hand + sw_d * 6.5  # free hand forward on the barrel
	elif jester:
		# the off-hand knife, held reverse-grip; it follows the sword arm a little
		back_hand = sh + fwd * 2.0 + (arm_d * 4.5 + Vector2(0, 3.0)).rotated(0.6)
	if dancer:
		# silk sash ribbons streaming from the waist and the raised hand
		var w1 := sin(t * 5.0) * 1.5
		var w2 := sin(t * 5.0 + 1.3) * 2.0
		var rc := _c("ribbon", col, mono)
		var rc2 := _c("ribbon2", col, mono)
		_line(hip - fwd * 2.0, hip + Vector2(-8.0 - hf, 3.5 + w1), rc, 1.4)
		_line(hip + Vector2(-8.0 - hf, 3.5 + w1), hip + Vector2(-14.0 - hf * 1.5, 1.5 + w2), rc, 1.2)
		_line(hip - fwd * 1.5, hip + Vector2(-7.0 - hf, 6.0 + w2), rc2, 1.2)
		_line(hip + Vector2(-7.0 - hf, 6.0 + w2), hip + Vector2(-12.0 - hf * 1.5, 7.5 + w1), rc2, 1.0)
		_line(back_hand, back_hand + Vector2(-5.0 - hf, 2.0 + w1), rc2, 1.0)
		_line(back_hand + Vector2(-5.0 - hf, 2.0 + w1), back_hand + Vector2(-10.0 - hf * 1.4, 1.0 + w2), rc2, 0.9)

	if plainsrider and p.get("flank", false):
		_flank_ride(p, col, mono)
		return
	if zebrarider and p.get("herd", false):
		_zebra(p, col, mono)
		return
	if drider:
		_drider_body(p, col, mono)
	if mounted:
		if zebrarider:
			_zebra(p, col, mono)
		elif camel:
			_camel(p, col, mono)
		elif drake:
			_drake(p, col, mono)
		elif snailknight:
			_snail(p, col, mono)
		elif gobtower:
			_gob_base(p, col, mono)
		elif spiderrider:
			_spider_mount(p, seat, off, fc, col, mono)
		elif bearmount:
			# the bear mount: the standalone bear drawing, driven by maw / lunge
			_bear({"gallop": p.get("gallop", false), "maw": float(p.get("maw", 0.1)),
				"lunge": float(p.get("lunge", 0.0)), "dip": float(p.get("dip", 0.0))}, col, mono)
		elif wolfmount:
			_wolf({"gallop": p.get("gallop", false), "maw": float(p.get("maw", 0.1)), "howl": float(p.get("howl", 0.0)),
				"lunge": float(p.get("lunge", 0.0)), "dip": float(p.get("dip", 0.0))}, col, mono)
		elif birdmount:
			_runbird(p, col, mono)
		elif elephant:
			_elephant(p, col, mono)
		elif reindeer:
			_reindeer(p, col, mono)
		elif fish:
			_fish(p, col, mono)
		elif gryphon:
			_gryphon(p, col, mono)
		elif centaur:
			_centaur_body(p, col, mono)
		else:
			_horse(p, col, mono)
	elif broom:
		_broom(hip, p, col, mono)
	if artificer:
		_gearwings(sh, up, fwd, p, col, mono)
	# long hair flowing behind
	if long_hair:
		_poly([head + Vector2(0.5, -3.4), head + Vector2(-3.4, -1.5), head + Vector2(-5.5 - hf, 6.5),
			head + Vector2(-2.0 - hf * 0.5, 7.5), head + Vector2(-0.5, 1.5)], _c("hair", col, mono))
	if armored and weapon_type in ["bow", "tome"]:
		# an archer in plate slings a smaller tower shield across the back
		var bc := sh.lerp(hip, 0.4) - fwd * 4.0
		var bv := up * 6.0
		var bx := fwd * 3.0
		_poly([bc - bx + bv, bc + bx + bv, bc + bx - bv * 0.6, bc - bv * 1.05, bc - bx - bv * 0.6], _c("gold", col, mono))
		_poly([bc - bx * 0.7 + bv * 0.82, bc + bx * 0.7 + bv * 0.82, bc + bx * 0.7 - bv * 0.5,
			bc - bv * 0.86, bc - bx * 0.7 - bv * 0.5], _c("shield", col, mono))
		_line(bc + bv * 0.5, bc - bv * 0.5, _c("gold", col, mono), 1.0)
	if horseknight:
		# a long horse's tail streaming from under the plate skirt
		var hts := sin(t * 2.6) * 1.2
		var ht0 := hip - fwd * 2.0 + up * 0.4
		_poly_safe([ht0 + Vector2(0, -0.8), ht0 + Vector2(-5.0 - hf * 0.4, 3.0 + hts), ht0 + Vector2(-6.4 - hf * 0.6, 10.0 + hts * 1.4),
			ht0 + Vector2(-3.4 - hf * 0.3, 9.0 + hts), ht0 + Vector2(0.4, 1.2)], _c("hair", col, mono))
	if minotaur:
		# a thin bull's tail ending in a dark tuft
		var tsw2 := sin(t * 3.0) * 1.5
		var te := hip - fwd * 6.0 + Vector2(-hf * 0.3, 5.0 + tsw2)
		_line(hip - fwd * 1.5, te, _c("skin", col, mono), 0.9)
		_circ(te + Vector2(-0.3, 0.6), 1.3, _c("hair", col, mono))
	if lionman:
		# a lion's tail, swishing, with a dark tuft at the end
		var lts := sin(t * 2.4) * 1.6
		var lt1 := hip - fwd * 5.0 + Vector2(-hf * 0.3, 3.0 + lts * 0.5)
		var lt2 := hip - fwd * 9.0 + Vector2(-hf * 0.5, 1.0 + lts)
		_line(hip - fwd * 1.5, lt1, _c("skin", col, mono), 1.1)
		_line(lt1, lt2, _c("skin", col, mono), 0.9)
		_circ(lt2 + Vector2(-0.4, -0.4), 1.4, _c("hair", col, mono))
	if lizard or kobold or lizfolk:
		# a long scaled tail, thick at the hips; "tail" swings it up and out
		var tw := sin(t * 3.0) * 1.0
		var tu := float(p.get("tail", 0.0))
		var tsc := _c("skin", col, mono)
		var tm := hip + Vector2(-7.0 - hf * 0.2, 5.0 + tw - tu * 6.0)
		var te2 := hip + Vector2(-15.0 - hf * 0.5 - tu * 5.0, 10.0 + tw * 1.5 - tu * 14.0)
		_poly_safe([hip - fwd * 0.5 + up * 1.8, tm + Vector2(0, -1.6), te2, tm + Vector2(0.6, 1.8), hip + fwd * 0.6 - up * 1.2], tsc)
		for i in 3:
			var cq := (hip + up * 1.5).lerp(te2, 0.2 + i * 0.25)
			_poly([cq, cq + Vector2(-1.6, -2.0 + tu * 0.6), cq + Vector2(-2.2, -0.2)], _c("crest", col, mono))
	if werewolf:
		# bushy tail swinging behind the hips
		var tsw := sin(t * 4.0) * 1.2
		_poly([hip - fwd * 1.5, hip - fwd * 5.0 + Vector2(-hf * 0.3, 2.0 + tsw), hip - fwd * 10.0 + Vector2(-hf, 5.0 + tsw),
			hip - fwd * 8.5 + Vector2(-hf, 7.0 + tsw), hip - fwd * 3.0 + Vector2(0, 3.0)], _c("hair", col, mono))
	if (janissary or (musketeer and not musket_away)) and not p.get("musket", false):
		# the musket slung across the back, muzzle up over the shoulder
		var mtop := sh - fwd * 1.8 + up * 7.5
		var mbot := hip - fwd * 4.2 - up * 0.5
		_line(mtop, mtop.lerp(mbot, 0.62), _c("barrel", col, mono), 1.1)
		_line(mtop.lerp(mbot, 0.45), mbot, _c("stock", col, mono), 2.0)
	if lamia:
		# the cobra hood, spread behind the head; it flares wider in anger
		var hd2 := float(p.get("hood", 0.0))
		var hc := head + Vector2(-1.2, 1.6)
		var hw2 := 3.6 + hd2 * 2.4
		var hood := []
		for i in 13:
			var a3 := TAU * i / 13.0
			hood.append(hc + Vector2(cos(a3) * hw2, sin(a3) * (6.0 + hd2 * 1.0) - absf(cos(a3)) * 1.0))
		_poly(hood, _c("tail", col, mono))
		if not mono:
			var hm := _c("belly", col, mono)
			_circ(hc + Vector2(-hw2 * 0.45, -1.0), 0.8 + hd2 * 0.3, hm)
			_circ(hc + Vector2(hw2 * 0.45, -1.0), 0.8 + hd2 * 0.3, hm)
	if siren:
		# flying-fish wings: long ribbed fins fanned out from the shoulder
		# blades, the far one a shade darker; they beat fast in flight
		var sfast := bool(p.get("fly", false))
		var sfl := sin(t * (13.0 if sfast else 2.4)) * (0.6 if sfast else 0.22)
		var sroot := sh.lerp(hip, 0.25) - fwd * 1.6
		_finwing(sroot + fwd * 1.4, sfl + 0.3, _c("wing2", col, mono), col, mono)
		_finwing(sroot, sfl, _c("wing", col, mono), col, mono)
	if tengu:
		# black crow wings folded high on the back, the far one darker; they
		# open and beat fast in flight
		var tfast := bool(p.get("fly", false))
		var tfl := sin(t * (12.0 if tfast else 2.2)) * (0.9 if tfast else 0.18) + (0.0 if tfast else -0.35)
		var troot := sh - fwd * 1.8 - up * 0.6
		_featherwing(troot + fwd * 1.4, tfl + 0.3, _c("wing2", col, mono), 0.85)
		_featherwing(troot, tfl, _c("wing", col, mono), 0.85)
	if harpy:
		# great feathered wings from the shoulder blades, the far one a shade
		# darker; a fan of tail feathers spread behind the hips
		var hfast := bool(p.get("fly", false))
		var hfl := sin(t * (12.0 if hfast else 2.6)) * (0.9 if hfast else 0.3)
		var hroot := sh - fwd * 1.8 - up * 1.0
		_featherwing(hroot + fwd * 1.6, hfl + 0.3, _c("wing2", col, mono))
		_featherwing(hroot, hfl, _c("wing", col, mono))
		var tsw7 := sin(t * 2.0) * 0.6
		for k in 3:
			var ttp := hip + Vector2(-8.5 - k * 0.6 - hf * 0.15, 1.6 + k * 2.6 + tsw7)
			_poly([hip + Vector2(-1.5, -0.6), ttp + Vector2(0.4, -1.1), ttp + Vector2(-0.9, 0.0), ttp + Vector2(0.2, 1.1), hip + Vector2(-1.0, 1.0)],
				_c("wing2" if k != 1 else "wing", col, mono))
	if balrog:
		# fire licking up off the back and shoulders, behind everything else
		for k in 4:
			var fb := sh.lerp(hip, k / 4.0) - fwd * (2.4 + bw)
			var fh := 4.0 + sin(t * 9.0 + k * 1.7) * 1.2 + (3 - k) * 0.6
			var fl3 := -hf * 0.3 - 1.6 + sin(t * 7.0 + k) * 0.6
			_poly([fb - fwd * 1.4, fb + fwd * 1.2, fb + up * fh + fwd * fl3], col if mono else Color(0.95, 0.32, 0.06, col.a))
			if not mono:
				_poly([fb - fwd * 0.6, fb + fwd * 0.6, fb + up * fh * 0.6 + fwd * fl3 * 0.6], Color(1.0, 0.78, 0.25, col.a))
	if demon or imp or succubus or balrog:
		# leathery bat wings from the shoulder blades, the far one a shade
		# darker; and a thin tail ending in a spade (a heart, on a succubus)
		var fast := imp or bool(p.get("fly", false))
		var wf := sin(t * (15.0 if fast else 3.0)) * (0.8 if fast else 0.3)
		var wroot := sh - fwd * 2.0 - up * 1.4
		var wsc := 0.6 if imp else (0.75 if succubus else (0.85 if balrog else 0.9))
		_backwing(wroot + fwd * 1.4, wf + 0.35, wsc, _c("wing2", col, mono), _c("bone", col, mono))
		_backwing(wroot, wf, wsc, _c("wing", col, mono), _c("bone", col, mono))
		var ts := _c("tail", col, mono)
		var tw3 := sin(t * 3.0) * 1.2
		var t1 := hip + Vector2(-6.0 - hf * 0.2, 5.0 + tw3)
		var t2 := hip + Vector2(-11.0 - hf * 0.3, 2.0 + tw3)
		var t3 := hip + Vector2(-12.5 - hf * 0.3, -2.5 + tw3 * 0.5)
		_line(hip - fwd * 2.0, t1, ts, 0.9)
		_line(t1, t2, ts, 0.8)
		_line(t2, t3, ts, 0.7)
		if succubus:
			var hk := _c("lace", col, mono)
			_circ(t3 + Vector2(-0.85, -2.2), 1.0, hk)
			_circ(t3 + Vector2(0.85, -2.2), 1.0, hk)
			_poly([t3 + Vector2(-1.8, -1.9), t3 + Vector2(1.8, -1.9), t3], hk)
		else:
			_poly([t3 + Vector2(-1.6, 0.4), t3 + Vector2(0, -2.4), t3 + Vector2(1.6, 0.4), t3 + Vector2(0, -0.4)], ts)
	if deathknight or (skeleton and mounted):
		# the cape hangs in ragged strips behind
		var dr := _c("coat", col, mono)
		var w5 := sin(t * 4.0)
		_poly([sh - fwd * 3.0, hip - fwd * 2.0, hip + Vector2(-10.0 - cf * 1.4, 10.0 + w5)], dr)
		_poly([sh - fwd * 2.4, hip - fwd * 3.6, hip + Vector2(-14.0 - cf * 1.6, 5.5 + w5 * 1.3)], dr)
		_poly([sh - fwd * 2.8, sh.lerp(hip, 0.6) - fwd * 4.0, hip + Vector2(-7.0 - cf, 11.0 - w5)], dr.darkened(0.2))
	if hussar:
		# the wings: a wooden rail rising from the back in a tall arc over the
		# head, eagle feathers fanned along it; the far wing a shade darker
		var gal := bool(p.get("gallop", false))
		_hussar_wing(sh - fwd * 1.0, up, fwd, hf, gal, col, mono, true)
		_hussar_wing(sh - fwd * 2.4, up, fwd, hf, gal, col, mono, false)
	if kiba:
		# a sashimono: a banner on a pole slotted into the back of the armour
		var pb := sh - fwd * 2.6 - up * 1.0
		var pt := pb + up * 15.0 - fwd * 0.6
		_line(pb, pt, _c("grip", col, mono), 0.8)
		var fw := sin(t * 6.0) * 0.6 - hf * 0.25
		var f0 := pt - fwd * 0.3
		var f1 := pt - fwd * 4.6 + Vector2(fw, 0)
		var f2 := pt - fwd * 4.6 - up * 8.0 + Vector2(fw * 1.6, 0)
		var f3 := pt - up * 8.0
		_line(pt, pt - fwd * 4.8, _c("grip", col, mono), 0.6)
		_poly([f0, f1, f2, f3], _c("flag", col, mono))
		var fm := f0.lerp(f2, 0.5)
		_poly([fm - up * 1.6, fm - fwd * 1.4, fm + up * 1.6, fm + fwd * 1.4], _c("mon", col, mono))
	if immortal:
		# a bow case and quiver slung on the back
		var qb := sh - fwd * 3.4 + up * 2.4
		var qe := hip - fwd * 4.6 - up * 1.0
		_line(qb, qe, _c("belt", col, mono), 2.2)
		_line(qb, qb + (qb - qe).normalized() * 1.2, _c("gold", col, mono), 2.4)
		for i in 3:
			_line(qb + fwd * (i * 0.7 - 0.7), qb + fwd * (i * 0.7 - 0.9) + up * 2.2, _c("plume", col, mono), 0.6)
	if skelarcher:
		# a cracked leather quiver on the back, a few grey-fletched arrows in it
		var qt := sh - fwd * 3.2 + up * 2.6
		var qe2 := hip - fwd * 3.6 + up * 0.4
		_line(qt, qe2, _c("belt", col, mono), 2.0)
		for i in 3:
			var ab := qt + fwd * (i * 0.8 - 0.8)
			_line(ab, ab + up * 2.4 - fwd * 0.6, _c("grip", col, mono), 0.5)
			_poly([ab + up * 1.4 - fwd * 0.6, ab + up * 2.8 - fwd * 1.0, ab + up * 2.6 - fwd * 0.1], _c("fletch", col, mono))
	if ninja:
		# the empty scabbard slung across the back, its mouth over the shoulder
		_line(sh - fwd * 3.5 + up * 3.5, hip + fwd * 2.0 - up * 0.5, _c("saya", col, mono), 1.6)
		_line(sh - fwd * 3.5 + up * 3.5, sh - fwd * 3.0 + up * 2.6, _c("gold", col, mono), 2.0)
	if gnomeng:
		# the far magitek arm, folded up behind the shoulder unless it is at work
		var mr2 := sh - fwd * (4.4 + bulk) + up * 2.6
		_mech_arm(mr2, _mech_claw(mr2, p, "claw2", deg_to_rad(-158.0 + sin(t * 1.7) * 5.0) + lean * 0.5, 9.5),
			float(p.get("grip", 0.35 + 0.15 * sin(t * 2.3))),
			float(p.get("charge", 0.0)), col, mono, true, 0)
	if skelpirate or wuxia:
		_batch18_back(hip, sh, fwd, up, hf, cf, p, col, mono)
	if opera:
		_opera_back(hip, sh, fwd, bw, col, mono)
	if trooper:
		_trooper_back(hip, sh, fwd, up, bw, p, col, mono)
	if draugr:
		_draugr_back(hip, sh, fwd, bw, cf, col, mono)
	if zebrarider or fairyknight or abomination or orcarcher:
		_batch27_back(hip, sh, fwd, up, bw, hf, p, col, mono)
	if fairylady or orc or jiangshi:
		_batch25_back(sh, head, fwd, up, hf, p, col, mono)
	if fairy or cyclops or ogre or hobgoblin:
		_batch24_back(hip, sh, fwd, up, bw, hf, cf, col, mono)
	if woodelf or seaelf or lowelf or darkelf:
		_batch23_back(hip, sh, head, fwd, up, bw, hf, cf, col, mono)
	if capoeirista or scribe or varangian or tlingit or praetorian:
		_batch22_back(hip, sh, head, fwd, up, bw, hf, cf, col, mono)
	if luchador or sharktooth or falxman or hwarang or nihang:
		_batch21_back(hip, sh, head, fwd, up, bw, hf, cf, col, mono)
	if agojie or shotelai or chasqui or maasai or taseti:
		_batch20_back(hip, sh, head, fwd, up, bw, hf, cf, p, col, mono)
	if troll or caveelf or holidayelf:
		_batch26_back(hip, sh, head, fwd, up, bw, hf, cf, col, mono)
	elif diver or katar:
		_batch19_back(hip, sh, head, fwd, up, bw, hf, cf, col, mono)
	if xiaolin and p.get("stow", false):
		# slung crosswise on a cord, clear of the head at both ends
		var st0 := hip + fwd * 7.0 - up * 2.5
		var st1 := sh - fwd * 8.5 + up * 6.5
		_line(st0, st1, _c("grip", col, mono), 1.6)
		_line(st0, st0.lerp(st1, 0.12), _c("gold", col, mono), 2.0)
		_line(st1, st1.lerp(st0, 0.12), _c("gold", col, mono), 2.0)
	# back arm
	if skeleton:
		_bone_arm(sh - fwd * 1.5, back_hand, _c("bone2", col, mono))
	else:
		_line(sh - fwd * 1.5, back_hand, _c("arm2", col, mono), 2.0 + bw * 0.4)
	if skelpirate or chirurgion or wuxia:
		_batch18_off(sh, back_hand, fwd, up, p, col, mono)
	if martial:
		_circ(back_hand, 1.7, _c("wrap", col, mono).darkened(0.15))
	if muaythai:
		_circ(back_hand, 2.2, _c("wrap", col, mono).darkened(0.15))
	if prisoner:
		# an iron shackle on the wrist, a broken length of chain swinging from it
		var bsw2 := sin(t * 3.0) * 0.8
		for i in 4:
			_circ(back_hand + Vector2(-0.6 - i * 0.5 + bsw2 * i * 0.25, 1.4 + i * 1.3), 0.55, _c("iron", col, mono))
		_line(back_hand - Vector2(1.2, 0.2), back_hand + Vector2(1.2, 0.2), _c("iron", col, mono), 1.6)
	if yeti or sasquatch:
		_circ(back_hand, 2.3, _c("wrap", col, mono).darkened(0.12))
	if golem:
		_stone_fist(back_hand, col, mono, true)
	if lizbandit:
		_hatchet(back_hand, Vector2.from_angle(deg_to_rad(-60.0 + float(p["arm"]) * 0.2)), Vector2.from_angle(deg_to_rad(30.0 + float(p["arm"]) * 0.2)), col, mono, 0)
		_circ(back_hand, 1.1, _c("skin", col, mono))
	if monk:
		if p.get("jug", false):
			# a clay jug of the abbey's ale
			var jc := _c("jug", col, mono)
			var jb := back_hand + (fwd * 1.8 + up * 1.6 if p.get("swig", false) else Vector2(0, 2.4))
			_line(back_hand, jb, jc, 1.2)
			_circ(jb, 2.2, jc)
			_circ(jb + Vector2(-0.6, -0.6), 0.6, jc.lightened(0.25))
		_circ(back_hand, 1.8, _c("wrap", col, mono).darkened(0.12))
	if cowboy:
		var lc := _c("rope", col, mono)
		var rp3: Variant = p.get("rope", null)
		if rp3 is String:
			# the loop spinning flat overhead
			var lo := back_hand + up * 3.6
			var sp := t * 14.0
			_line(back_hand, lo + Vector2(cos(sp) * 5.5, sin(sp) * 1.3), lc, 0.6)
			_ellipse(lo, 7.0, 2.0, lc, 0.8)
		elif rp3 is Vector2:
			var T := _untp(rp3)
			var lsz := float(p.get("loop", 3.4))
			var prev := back_hand
			for i in range(1, 11):
				var f := i / 10.0
				var q := back_hand.lerp(T, f) + Vector2(0, sin(f * PI) * float(p.get("sag", 1.5)))
				_line(prev, q, lc, 0.6)
				prev = q
			_ellipse(T, lsz, lsz * 0.35, lc, 0.7)
			_ellipse(T + Vector2(0, 1.4), lsz * 0.9, lsz * 0.3, lc, 0.6)
		else:
			# coiled on the saddle horn
			var cc := hip + Vector2(4.6, 2.8)
			for k in 2:
				_ellipse(cc + Vector2(k * 0.5, k * 0.4), 1.8, 2.4, lc, 0.6)
		_circ(back_hand, 1.1, _c("skin", col, mono))
	if adventurer:
		# a pitch torch, its flame licking upward
		var tb := back_hand + Vector2(0.3, 2.6)
		var tt := back_hand - Vector2(0.3, 3.0)
		_line(tb, tt, _c("grip", col, mono), 1.1)
		_line(tt - Vector2(0.7, 0), tt + Vector2(0.7, 0), _c("belt", col, mono), 1.3)
		if not mono and not p.get("notorch", false):
			var fl2 := sin(t * 17.0) * 0.5
			draw_circle(_tp(tt - Vector2(0, 2.0)), 5.0, Color(1.0, 0.6, 0.2, 0.18 * col.a))
			_poly([tt + Vector2(-1.3, -0.4), tt + Vector2(1.3, -0.4), tt + Vector2(0.3 + fl2, -4.6)], Color(1.0, 0.45, 0.12, col.a))
			_poly([tt + Vector2(-0.7, -0.5), tt + Vector2(0.7, -0.5), tt + Vector2(0.1 - fl2 * 0.5, -3.0)], Color(1.0, 0.9, 0.4, col.a))
		_circ(back_hand, 1.1, _c("skin", col, mono))
	if landsknecht:
		_puffs(sh - fwd * 1.5, back_hand, _c("arm2", col, mono), _c("tunic2", col, mono).darkened(0.15))
	if gunslinger and not cowboy and not p.get("holster", false) and not p.has("fan"):
		var bd := sw_d if p.get("both", false) else Vector2.from_angle(deg_to_rad(float(p["sword"]) + 20.0))
		_revolver(back_hand, bd, Vector2(-bd.y, bd.x), col, mono, true)
		_circ(back_hand, 1.1, _c("skin", col, mono))
	if jester and not p.get("noweapon", false):
		var kd2 := Vector2.from_angle(deg_to_rad(float(p["sword"]) + 120.0))
		_dagger(back_hand, kd2, Vector2(-kd2.y, kd2.x), col, mono, 0)
		_circ(back_hand, 1.1, _c("skin", col, mono))
	if werewolf:
		_claws(back_hand + fwd * 0.8, col, mono)
	if plaguedoc:
		# a brass censer on a short chain, sickly green smoke curling out
		var cz := back_hand + Vector2(0, 3.0 + sin(t * 2.5) * 0.4)
		_line(back_hand, cz - Vector2(0, 1.2), _c("gold", col, mono), 0.5)
		_circ(cz, 1.6, _c("censer", col, mono))
		_line(cz - Vector2(1.6, 0), cz + Vector2(1.6, 0), _c("gold", col, mono), 0.5)
		if not mono:
			for i in 3:
				var ph := fmod(t * 0.5 + i * 0.33, 1.0)
				draw_circle(_tp(cz + Vector2(sin(t * 2.0 + i * 2.0) * 1.5, -2.0 - ph * 7.0)), (0.8 + ph * 1.4),
					Color(0.55, 0.85, 0.4, col.a * (1.0 - ph) * 0.45))
	if merchant and p.get("sack", false):
		# a fat leather money sack swung in the off hand, coins glinting at the neck
		var sk := back_hand + Vector2(0, 3.0)
		_circ(sk, 3.2, _c("purse", col, mono))
		_line(back_hand, sk - Vector2(0, 2.6), _c("purse", col, mono).darkened(0.3), 1.2)
		_circ(back_hand + Vector2(0, 0.4), 0.9, _c("gold", col, mono))
	if inquisitor:
		# an iron lantern on a short chain, a warm flame behind its panes
		var lt := back_hand + Vector2(0, 2.6 + sin(t * 3.0) * 0.3)
		_line(back_hand, lt, _c("iron", col, mono), 0.5)
		if not mono:
			draw_circle(_tp(lt + Vector2(0, 2.0)), 4.5, Color(1.0, 0.7, 0.3, 0.22 * col.a))
		_poly([lt + Vector2(-1.4, 0.2), lt + Vector2(1.4, 0.2), lt + Vector2(1.4, 3.6), lt + Vector2(-1.4, 3.6)], _c("iron", col, mono))
		_poly([lt + Vector2(-0.8, 0.8), lt + Vector2(0.8, 0.8), lt + Vector2(0.8, 3.0), lt + Vector2(-0.8, 3.0)],
			col if mono else Color(1.0, 0.8, 0.35, col.a))
		_poly([lt + Vector2(-1.0, 0.2), lt + Vector2(0, -1.0), lt + Vector2(1.0, 0.2)], _c("iron", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(lt + Vector2(0, 1.6)), Vector2(1, 1)), Color(1, 1, 0.85, col.a))
	if buccaneer and p.get("both", false):
		_flintlock(back_hand, sw_d, Vector2(-sw_d.y, sw_d.x), col, mono, true)
		_circ(back_hand, 1.1, _c("skin", col, mono))
	if corsair and p.get("pistol", false):
		_line(back_hand - fwd * 0.5, back_hand + fwd * 6.0 + up * 0.4, _c("gun", col, mono), 1.5)
		_line(back_hand, back_hand - fwd * 1.8 - up * 2.6, _c("grip", col, mono), 1.6)
		_circ(back_hand, 1.1, _c("skin", col, mono))
	if weapon_type == "bow" or trooper or lowelf:
		_circ(back_hand, 1.2, _c("skin", col, mono))
	if abyssal:
		_octo_skirt(hip, col, mono)
	elif merman or lamia or gorgon:
		_serpent_tail(hip, col, mono)
	elif centaur or drider:
		pass  # the horse's (or the spider's) body is the legs
	elif mounted or broom:
		# seated: only the near leg shows, thigh forward, shin down the flank
		var knee := hip + Vector2(4.5, 1.5)
		var foot := hip + Vector2(3.5, 7.5)
		_line(hip, knee, _c("skin" if skeleton else "pants", col, mono), 1.1 if skeleton else 2.6)
		_line(knee, foot, _c("skin" if skeleton else "pants", col, mono), 0.9 if skeleton else 2.4)
		if skeleton:
			_circ(knee, 0.9, _c("skin" if skeleton else "pants", col, mono))
		if robe:
			_poly([hip - fwd * 3.0, hip + fwd * 3.2, knee + Vector2(1.5, 3.5), hip + Vector2(-4.5 - cf, 7.0)], _c("coat", col, mono))
		_boot(foot + Vector2(0, 1), _c("boots", col, mono))
		if kiba:
			# kusazuri: hanging lames of lacquered armour, laced in red
			var kz := _c("tunic", col, mono)
			_poly([hip - fwd * 3.4 + up * 1.0, hip + fwd * 3.6 + up * 1.0, knee + Vector2(1.2, 1.2), hip + Vector2(-4.0, 5.0)], kz)
			for i in 3:
				var ky := float(i) * 1.4
				_line(hip + Vector2(-3.6, 0.6 + ky), hip + Vector2(3.8 - ky * 0.2, 0.2 + ky), _c("lace", col, mono), 0.5)
	else:
		# back leg
		var bpk := "pants2" if jester or landsknecht else ("bone2" if skeleton else "pants")
		_line(hip, bk, _c(bpk, col, mono), 2.6 + lw)
		_line(bk, bf + Vector2(0, -1), _c(bpk, col, mono), 2.4 + lw)
		_boot(bf, _c("boots", col, mono))
		if skeleton:
			_circ(bk, 0.9, _c(bpk, col, mono))  # a knobbly knee
		if hoplite:
			_line(bk.lerp(bf, 0.15), bf + Vector2(0, -1.8), _c("plate", col, mono).darkened(0.15) if not mono else col, 2.9)  # bronze greave
		if bayonet:
			_line(bk.lerp(bf, 0.35), bf + Vector2(0, -1), _c("gaiter", col, mono), 2.6)
		if musketeer:
			_line(bk.lerp(bf, 0.3), bf + Vector2(0, -1), _c("boots", col, mono), 2.6)
			_line(bk.lerp(bf, 0.3) - Vector2(1.7, 0), bk.lerp(bf, 0.3) + Vector2(1.7, 0), _c("boots", col, mono), 1.5)
		if jester:
			_curl_toe(bf, col, mono)
		if clown:
			_clown_shoe(bf, col, mono, true)
		if harpy:
			_talonfoot(bk, bf, col, mono)
		_leg_dress(hip, bk, bf, true, col, mono)
		# coat skirt (a robe reaches the ankles and covers both legs)
		var rl := 2.5 if robe else 0.0
		var fl := float(p.get("flare", 0.0))  # spinning lifts the hem outward
		var skirt := [hip - fwd * 3.2, hip + fwd * 3.2, hip + Vector2(4.5 + rl * 0.4 + fl, 7.5 + rl - fl * 0.5),
			hip + Vector2(-6.0 - cf - rl * 0.4 - fl, 8.5 + rl - fl * 0.5)]
		if jester:
			# a dagged hem: alternating red and gold points
			var hb := hip + Vector2(-6.0 - cf, 6.0)
			var hfr := hip + Vector2(4.5, 5.5)
			_poly([hip - fwd * 3.2, hip + fwd * 3.2, hfr, hb], _c("coat", col, mono))
			for i in 4:
				var u0 := float(i) / 4.0
				var u1 := float(i + 1) / 4.0
				var um := (u0 + u1) * 0.5
				_poly([hfr.lerp(hb, u0), hfr.lerp(hb, u1), hfr.lerp(hb, um) + Vector2(-cf * 0.2, 3.4)],
					_c("tunic" if i % 2 == 0 else "tunic2", col, mono))
		elif magigirl:
			# a short frilly bell skirt over a white petticoat
			var sk0 := hip + Vector2(6.0 + fl, 5.5 - fl * 0.4)
			var sk1 := hip + Vector2(-7.0 - cf - fl, 6.2 - fl * 0.4)
			_poly([hip - fwd * 3.0, hip + fwd * 3.0, sk0, sk1], _c("coat", col, mono))
			for i in 5:
				_circ(sk1.lerp(sk0, (i + 0.5) / 5.0) + Vector2(0, 0.4), 1.2, _c("frill", col, mono))
			_line(hip - fwd * 3.0 + Vector2(0, 2.0), hip + fwd * 3.0 + Vector2(1.6, 2.0), _c("coat", col, mono).lightened(0.2), 0.6)
		elif zebrarider or fairyknight or abomination or orcarcher or troll or caveelf or holidayelf or fairylady or orc or jiangshi or fairy or cyclops or ogre or hobgoblin or woodelf or seaelf or lowelf or darkelf or capoeirista or scribe or varangian or tlingit or praetorian or martial or yeti or sasquatch or xiaolin or meteorhammer or golem or zombie or mummy or urumi or landsknecht or adventurer or blacksmith or farmer or acrobat or executioner or caveman or oni or miner or maori or matador or poledancer or prisoner or muaythai or diver or katar or draugr or opera or paladin or trooper or agojie or shotelai or chasqui or maasai or taseti or luchador or sharktooth or falxman or hwarang or nihang:
			pass  # the gi jacket stops at the sash: legs free to kick (a yeti has only fur)
		elif skeleton:
			# a rotted rag of a loincloth hanging off the pelvis in tatters
			var rg0 := hip - fwd * 2.2 + up * 0.6
			var rg1 := hip + fwd * 2.4 + up * 0.6
			var rsw := sin(t * 3.0) * 0.4
			_poly([rg0, rg1, rg1 + Vector2(-0.2, 3.6), rg1.lerp(rg0, 0.35) + Vector2(rsw, 2.2), rg1.lerp(rg0, 0.6) + Vector2(rsw - cf * 0.2, 4.8),
				rg0 + Vector2(-0.4 - cf * 0.3, 3.0)], _c("coat", col, mono))
		elif hoplite:
			# pteruges: a fringe of stiffened linen strips hanging below the cuirass
			for i in 6:
				var q := hip + fwd * lerpf(-3.0 - bw * 0.6, 3.0 + bw * 0.6, (i + 0.5) / 6.0) + up * 1.0
				_line(q, q + Vector2(-cf * 0.2, 4.4), _c("linen", col, mono) if i % 2 == 0 else _c("linen2", col, mono), 1.3)
		elif balrog:
			# a ragged loincloth of scorched hide, smouldering at the hem
			var lc0 := hip - fwd * (2.6 + bw * 0.6) + up * 1.0
			var lc1 := hip + fwd * (2.8 + bw * 0.6) + up * 1.0
			var lch := _c("coat", col, mono)
			_poly([lc0, lc1, lc1.lerp(lc0, 0.25) + Vector2(0.4, 4.4), lc1.lerp(lc0, 0.55) + Vector2(-cf * 0.2, 5.6), lc0 + Vector2(-0.6 - cf * 0.3, 4.2)], lch)
			if not mono:
				_line(lc1.lerp(lc0, 0.25) + Vector2(0.4, 4.2), lc1.lerp(lc0, 0.55) + Vector2(-cf * 0.2, 5.4), Color(1.0, 0.45, 0.1, col.a), 0.5)
		elif lizard or kobold or lizbandit or blowdart or lionman:
			# just a small leather loincloth flap
			_poly([hip - fwd * 2.4, hip + fwd * 2.6, hip + fwd * 1.8 - up * 4.6, hip - fwd * 0.8 - up * 4.8], _c("coat", col, mono))
		else:
			_poly(skirt, _c("coat", col, mono))
		# front leg
		_line(hip, fk, _c("skin" if skeleton else "pants", col, mono), 2.6 + lw)
		if pirate:
			# a wooden peg below the knee
			_line(fk, fk.lerp(ff, 0.25), _c("pants", col, mono), 2.4)
			_line(fk.lerp(ff, 0.2), ff + Vector2(0, -0.3), _c("peg", col, mono), 1.3)
			_line(fk.lerp(ff, 0.22) - Vector2(1.0, 0), fk.lerp(ff, 0.22) + Vector2(1.0, 0), _c("peg", col, mono), 1.0)
		else:
			_line(fk, ff + Vector2(0, -1), _c("skin" if skeleton else "pants", col, mono), 2.4 + lw)
		if gladiator:
			_line(fk.lerp(ff, 0.15), ff + Vector2(0, -1.8), _c("helm", col, mono), 2.9)  # bronze greave
		if hoplite:
			_line(fk.lerp(ff, 0.12), ff + Vector2(0, -1.8), _c("plate", col, mono), 3.0)  # bronze greave
			_circ(fk, 1.6, _c("plate", col, mono))
		if armored:
			_circ(fk, 1.8, _c("helm", col, mono))  # knee cop
		if not pirate:
			_boot(ff, _c("boots", col, mono))
		if skeleton:
			_circ(fk, 0.9, _c("skin", col, mono))  # a knobbly knee
		if bayonet:
			_line(fk.lerp(ff, 0.35), ff + Vector2(0, -1), _c("gaiter", col, mono), 2.6)
		if gunslinger and not mono:
			_circ(ff + Vector2(-2.6, -0.8), 0.7, _c("gold", col, mono))
		if musketeer:
			_line(fk.lerp(ff, 0.3), ff + Vector2(0, -1), _c("boots", col, mono), 2.6)
			_line(fk.lerp(ff, 0.3) - Vector2(1.7, 0), fk.lerp(ff, 0.3) + Vector2(1.7, 0), _c("boots", col, mono), 1.5)
		if jester:
			_curl_toe(ff, col, mono)
		if clown:
			_clown_shoe(ff, col, mono, false)
		if harpy:
			_talonfoot(fk, ff, col, mono)
		_leg_dress(hip, fk, ff, false, col, mono)
		if robe:
			_poly(skirt, _c("coat", col, mono))
		if banshee:
			# the shroud trails away below into ragged wisps that never
			# quite touch the ground
			var wsk := _c("coat", col, mono)
			var sk3: Vector2 = skirt[3]
			var sk2: Vector2 = skirt[2]
			for i in 5:
				var bp := sk3.lerp(sk2, (i + 0.5) / 5.0)
				var wv := sin(t * 4.0 + i * 1.7) * 1.2
				_poly([bp + Vector2(-1.5, -0.6), bp + Vector2(1.5, -0.6), bp + Vector2(-2.6 - i * 0.5 + wv, 4.5 + (i % 2) * 1.8)], wsk)
		if slimegirl:
			# below the waist she melts into a pooling puddle of goo
			var gsk := _c("goo", col, mono)
			var gs3: Vector2 = skirt[3]
			var gs2: Vector2 = skirt[2]
			var gy := maxf(ff.y, bf.y) + 1.0
			var gx := (ff.x + bf.x) * 0.5
			var gw := sin(t * 3.0) * 0.6
			_poly([gs3, gs2, Vector2(gx + 6.0 + gw, gy - 1.0), Vector2(gx - 7.0 - gw, gy - 1.0)], gsk)
			var pud := []
			for i in 13:
				var a2 := TAU * i / 13.0
				pud.append(Vector2(gx - 0.5 + cos(a2) * (9.5 + gw), gy - 0.4 + sin(a2) * 1.6))
			_poly(pud, gsk)
			if not mono:
				_line(Vector2(gx - 6.0, gy - 1.0), Vector2(gx - 2.0, gy - 1.4), Color(1, 1, 1, 0.45 * col.a), 0.5)
				var dph := fmod(t * 0.9, 1.0)
				_circ(gs2.lerp(Vector2(gx + 6.0, gy - 1.0), dph), 0.7, gsk)
		if immortal:
			# a woven border at the hem and a scatter of rosettes on the robe
			var ih0: Vector2 = skirt[3]
			var ih1: Vector2 = skirt[2]
			_line(ih0 + Vector2(0.4, -0.6), ih1 + Vector2(-0.3, -0.6), _c("trim", col, mono), 1.1)
			for i in 3:
				var rz := hip.lerp(ih0.lerp(ih1, 0.3 + i * 0.25), 0.55 + (i % 2) * 0.2)
				_circ(rz, 0.7, _c("trim", col, mono))
		if druid:
			# a gold sickle hanging at the cord belt
			var sk2 := hip - fwd * 2.2 + Vector2(0, 1.0)
			_line(sk2, sk2 + Vector2(0, 2.2), _c("grip", col, mono), 0.8)
			_line(sk2 + Vector2(0, 2.2), sk2 + Vector2(-1.4, 3.8), _c("gold", col, mono), 0.8)
			_line(sk2 + Vector2(-1.4, 3.8), sk2 + Vector2(-3.0, 3.0), _c("gold", col, mono), 0.7)
		if landsknecht:
			# puffed and slashed trunk hose: yellow puffs under red slashes
			var tz := hip + up * 0.2
			_circ(tz - fwd * 1.4 + Vector2(0, 1.6), 3.0, _c("tunic2", col, mono))
			_circ(tz + fwd * 1.6 + Vector2(0, 1.8), 3.0, _c("tunic2", col, mono))
			for i in 4:
				var sx := tz + fwd * (-3.0 + i * 1.9) - Vector2(0, 0.6)
				_line(sx, sx + Vector2(0.4, 4.0), _c("tunic", col, mono), 0.9)
		if yeti or sasquatch:
			# a ragged fringe of fur hanging over the hips
			var yz0 := hip - fwd * (3.0 + bw * 0.6)
			var yz1 := hip + fwd * (3.0 + bw * 0.6)
			var yfc := _c("coat", col, mono)
			_poly([yz0 + up * 1.2, yz1 + up * 1.2, yz1 - up * 2.0, yz0 - up * 2.0], yfc)
			for i in 4:
				var gm6 := yz0.lerp(yz1, (i + 0.5) / 4.0) - up * 2.0
				_poly([gm6 - fwd * 1.3, gm6 + fwd * 1.3, gm6 - up * 2.2 - fwd * 0.3], yfc)
		if goblin:
			# a ragged hem: torn points hanging below the tunic
			var g0: Vector2 = skirt[3]
			var g1: Vector2 = skirt[2]
			for i in 3:
				var u3 := (i + 0.5) / 3.0
				var gm := g0.lerp(g1, u3)
				_poly([gm + Vector2(-1.6, -0.6), gm + Vector2(1.6, -0.6), gm + Vector2(0.3 - cf * 0.2, 2.4)], _c("coat", col, mono))
		if nightlady:
			# a crimson ruffle peeking out under the hem
			var h0: Vector2 = skirt[3]
			var h1: Vector2 = skirt[2]
			for i in 4:
				var u := (i + 0.5) / 4.0
				_circ(h0.lerp(h1, u) + Vector2(0, -0.3), 1.3, _c("tunic2", col, mono))
	# torso + coat back panel + belt (a skeleton has only its ribcage)
	if skeleton:
		_skel_torso(hip, sh, fwd, up, col, mono)
	else:
		_poly([hip - fwd * (2.6 + bw * 0.6), hip + fwd * (2.6 + bw * 0.6), sh + fwd * (3.0 + bw), sh - fwd * (3.0 + bw)], _c("tunic", col, mono))
	if cape:
		_poly([sh - fwd * 3.2, sh - fwd * 0.5, hip - fwd * 1.0, hip + Vector2(-6.0 - cf, 8.5), hip - fwd * 3.5], _c("coat", col, mono))
	if not skeleton:
		_line(hip - fwd * (2.8 + bw * 0.6) + up, hip + fwd * (2.8 + bw * 0.6) + up, _c("belt", col, mono), 1.5)
	if reaper:
		# the robe hangs in tatters, its rags streaming behind
		var rg := _c("coat", col, mono)
		var w3 := sin(t * 5.0)
		_poly([hip - fwd * 1.0, hip + Vector2(-9.0 - cf * 1.4, 11.0 + w3), hip + Vector2(-5.0 - cf, 8.0)], rg)
		_poly([hip - fwd * 2.5, hip + Vector2(-13.0 - cf * 1.6, 6.5 + w3 * 1.3), hip + Vector2(-7.0 - cf, 5.0)], rg)
		_poly([sh - fwd * 2.5, sh + Vector2(-9.0 - cf * 1.2, 3.0 - w3), sh.lerp(hip, 0.5) - fwd * 3.0], rg)
	if dragoon:
		# a steel pauldron edged in gold
		_circ(sh + fwd * 0.3 + up * 0.3, 2.9, _c("helm", col, mono))
		_line(sh - fwd * 2.2 - up * 1.4, sh + fwd * 2.6 - up * 1.4, _c("gold", col, mono), 0.8)
	if occultist:
		# a stiff high collar flaring up behind the head, a violet lapel, a
		# silver chain with an eye pendant, and three violet wisps circling him
		var oc := _c("coat", col, mono)
		_poly([sh - fwd * 2.6, sh + fwd * 0.6, sh + up * 5.4 - fwd * 0.6, sh + up * 4.6 - fwd * 3.8], oc)
		_line(sh + up * 5.2 - fwd * 0.8, sh + up * 4.4 - fwd * 3.6, _c("tunic2", col, mono), 0.6)
		_line(sh + fwd * (2.2 + bw), hip + fwd * (2.0 + bw * 0.6) + up * 1.2, _c("tunic2", col, mono), 0.8)
		var pd := sh.lerp(hip, 0.4) + fwd * 1.2
		_line(sh + fwd * 2.0 - up * 0.2, pd, _c("gold", col, mono), 0.4)
		_circ(pd, 1.1, _c("gold", col, mono))
		_circ(pd, 0.5, _c("band", col, mono))
		if not mono:
			for i in 3:
				var wa := t * 1.6 + i * TAU / 3.0
				var wq := sh.lerp(hip, 0.5) + Vector2(cos(wa) * 8.0, sin(wa) * 2.4 - 3.0 + sin(t * 4.0 + i) * 0.6)
				draw_circle(_tp(wq), 1.6, Color(0.7, 0.35, 1.0, 0.3 * col.a))
				draw_circle(_tp(wq), 0.8, Color(0.9, 0.7, 1.0, 0.9 * col.a))
	if monk:
		# the cowl down on the shoulders, a knotted rope cord, wooden beads
		_poly([sh - fwd * 3.4 + up * 0.6, sh + fwd * 1.2 + up * 0.8, sh + fwd * 0.4 - up * 1.6, sh - fwd * 3.0 - up * 2.4], _c("tunic2", col, mono))
		var rc := _c("belt", col, mono)
		var kn2 := hip + fwd * 1.8 + up * 1.0
		_line(kn2, kn2 - up * 6.0 + Vector2(sin(t * 3.0) * 0.4, 0), rc, 0.6)
		_circ(kn2 - up * 2.5, 0.6, rc)
		_circ(kn2 - up * 5.0, 0.6, rc)
		for i in 5:
			_circ(hip - fwd * 1.0 + Vector2(-0.4 * i, 1.4 + i * 0.9), 0.5, _c("gold", col, mono))
	if yeti or sasquatch:
		# shaggy fur: ragged tufts off the back, hunched shoulders, a streaked chest
		var fc6 := _c("tunic", col, mono)
		var fd6 := _c("tunic2", col, mono)
		for i in 4:
			var q6 := sh.lerp(hip, (i + 0.3) / 4.0) - fwd * (3.0 + bw * 0.8)
			_poly([q6 + up * 1.6, q6 - fwd * 2.2 + Vector2(-hf * 0.2, 0.6 + sin(t * 3.0 + i) * 0.4), q6 - up * 0.8], fd6)
		_circ(sh + up * 0.6 - fwd * 0.6, 3.4 + bw * 0.4, fc6)
		for i in 3:
			var c6 := sh.lerp(hip, 0.3 + i * 0.22) + fwd * (1.2 + bw * 0.4)
			_line(c6, c6 + Vector2(0.6, 1.4), fd6, 0.6)
	if necromancer:
		# a necklace of little skulls on a cord
		var nk2 := _c("bone", col, mono)
		for i in 5:
			var u := float(i) / 4.0
			var sq2 := (sh - fwd * (1.8 + bw * 0.5)).lerp(sh + fwd * (2.6 + bw * 0.7), u) - up * sin(u * PI) * 2.8
			_circ(sq2, 0.75, nk2)
			if not mono:
				draw_rect(Rect2(_tp(sq2 + Vector2(-0.2, 0)), Vector2(1, 1)), Color(0.1, 0.1, 0.1, col.a))
	if siren or mermaid:
		# a scallop-shell top on a cord, a string of pearls at the throat; the
		# mermaid also wears a kelp sash
		var stc := _c("shell", col, mono)
		var sc5 := sh.lerp(hip, 0.3) + fwd * (1.6 + bw * 0.6)
		_line(sc5 - fwd * 1.6 + up * 0.8, sh - fwd * (2.2 + bw * 0.5) - up * 0.2, stc.darkened(0.25) if not mono else stc, 0.5)
		_poly_safe([sc5 - fwd * 2.0 + up * 1.0, sc5 + fwd * 1.6 + up * 1.2, sc5 + fwd * 1.9 - up * 0.8, sc5 + fwd * 0.2 - up * 1.9,
			sc5 - fwd * 1.8 - up * 1.0], stc)
		if not mono:
			for k in 3:
				_line(sc5 + fwd * 0.1 - up * 1.6, sc5 + fwd * (-1.3 + k * 1.3) + up * 1.0, stc.darkened(0.2), 0.35)
			for k in 4:
				_circ(sh + up * 1.2 + fwd * (-0.6 + k * 0.9), 0.4, Color(0.96, 0.94, 0.9, col.a))
		if mermaid:
			_line(hip - fwd * (2.6 + bw * 0.6) + up * 0.6, hip + fwd * (2.8 + bw * 0.6) + up * 0.6, _c("belt", col, mono), 1.1)
			_line(hip + fwd * (2.2 + bw * 0.5) + up * 0.6, hip + fwd * (2.0 + bw * 0.5) - up * 2.8 + Vector2(sin(t * 2.5) * 0.6, 0), _c("belt", col, mono), 0.8)
	if demonlord:
		# black plate across the chest scored with glowing runes, spiked
		# pauldrons, and a mantle of the crimson cape thrown over them
		var dpl := _c("plate", col, mono)
		_poly([hip - fwd * (2.6 + bw * 0.6) + up * 1.0, hip + fwd * (2.8 + bw * 0.6) + up * 1.0, sh + fwd * (3.2 + bw), sh - fwd * (3.0 + bw)], dpl)
		if not mono:
			var rg := _c("glow", col, mono)
			rg.a = col.a * (0.7 + 0.3 * sin(t * 4.0))
			var rc := sh.lerp(hip, 0.45) + fwd * (0.4 + bw * 0.2)
			_line(rc - up * 2.0, rc + up * 2.0, rg, 0.5)
			_line(rc - fwd * 1.4 + up * 0.6, rc + fwd * 1.4 + up * 0.6, rg, 0.5)
			_line(rc - fwd * 1.0 - up * 1.4, rc + fwd * 1.0 + up * 1.8, rg, 0.4)
		for sd in [-1.0, 1.0]:
			var sp: Vector2 = sh + fwd * (sd * 1.6) + up * 0.6
			_circ(sp, 2.4, dpl)
			_poly([sp + fwd * (sd * 0.4) + up * 1.6, sp + fwd * (sd * 1.4) + up * 1.2, sp + fwd * (sd * 1.4) + up * 4.0], _c("horn", col, mono))
	if saboteur:
		# a bandolier of little round bombs, fuses curling, and a powder
		# satchel at the hip
		var sbd := _c("belt", col, mono)
		var sb0 := sh - fwd * (2.2 + bw * 0.5) - up * 0.2
		var sb1 := hip + fwd * (2.6 + bw * 0.6) + up * 1.2
		_line(sb0, sb1, sbd, 1.0)
		for k in 3:
			var bq := sb0.lerp(sb1, 0.25 + k * 0.25) + fwd * 0.6
			_circ(bq, 1.1, _c("bomb", col, mono))
			_line(bq - up * 0.9, bq - up * 1.9 + fwd * 0.6, _c("rope", col, mono), 0.4)
		var sat := hip - fwd * (2.4 + bw * 0.4) + Vector2(0, 2.4)
		_poly([sat + Vector2(-1.8, -1.6), sat + Vector2(1.8, -1.6), sat + Vector2(2.0, 1.8), sat + Vector2(-2.0, 1.8)], _c("satchel", col, mono))
		_line(sat + Vector2(-1.8, -1.6), sat + Vector2(1.8, -1.6), sbd, 0.6)
	if maori:
		# a greenstone pendant on a cord, and the piupiu: a skirt of rolled
		# flax strands banded black and gold, swinging as he moves
		_line(sh - fwd * 1.0 - up * 0.2, sh.lerp(hip, 0.32) + fwd * (1.4 + bw * 0.4), _c("cord", col, mono), 0.4)
		_line(sh + fwd * (2.0 + bw * 0.5) - up * 0.2, sh.lerp(hip, 0.32) + fwd * (1.4 + bw * 0.4), _c("cord", col, mono), 0.4)
		var pq := sh.lerp(hip, 0.34) + fwd * (1.4 + bw * 0.4)
		_poly([pq + Vector2(-0.8, -0.6), pq + Vector2(0.8, -0.6), pq + Vector2(0.9, 1.0), pq + Vector2(0.0, 1.8), pq + Vector2(-0.9, 1.0)], _c("jade", col, mono))
		_line(hip - fwd * (2.8 + bw * 0.6) + up * 0.8, hip + fwd * (3.0 + bw * 0.6) + up * 0.8, _c("belt", col, mono), 1.2)
		var pps := sin(t * 3.0) * 0.5
		for k in 9:
			var u := k / 8.0
			var top2 := (hip - fwd * (2.8 + bw * 0.6)).lerp(hip + fwd * (3.0 + bw * 0.6), u) + up * 0.4
			var bot := top2 + Vector2(-cf * 0.2 + pps * (0.5 + u * 0.5), 7.6 + absf(u - 0.5) * 0.8)
			_line(top2, bot, _c("flax", col, mono), 0.9)
			if not mono:
				_line(top2.lerp(bot, 0.35), top2.lerp(bot, 0.5), _c("flax2", col, mono), 0.9)
				_line(top2.lerp(bot, 0.7), top2.lerp(bot, 0.8), _c("flax2", col, mono), 0.9)
	if golem:
		_golem_body(hip, sh, fwd, up, bw, col, mono)
	if matador or poledancer or prisoner or blowdart or mamluk or muaythai or rajput:
		_batch7_torso(hip, sh, fwd, up, bw, hf, cf, col, mono)
	if hashashin or vamphunter or lionman or zombie or mummy or urumi:
		_batch8_torso(hip, sh, fwd, up, bw, hf, cf, col, mono)
	if onmyoji or koboldshaman or faceless:
		_batch9_torso(hip, sh, fwd, up, bw, hf, cf, col, mono)
	if vandal or telekinetic:
		_batch10_torso(hip, sh, fwd, up, bw, hf, cf, col, mono)
	if outlaw or spy or gobslinger or highlander or berserker:
		_batch11_torso(hip, sh, fwd, up, bw, hf, cf, col, mono)
	if magitek:
		_magitek_torso(hip, sh, fwd, up, bw, p, col, mono)
	if khan or centurion or jitte:
		_batch13_torso(hip, sh, fwd, up, bw, hf, cf, col, mono)
	if elfmage or yamabushi or jaguar or dogsoldier:
		_batch14_torso(hip, sh, fwd, up, bw, hf, cf, col, mono)
	if dryad or cossack or magister:
		_batch15_torso(hip, sh, fwd, up, bw, hf, cf, col, mono)
	if xiaolin:
		_xiaolin_wraps(bk, bf, col, mono)
		_xiaolin_wraps(fk, ff, col, mono)
	if gnomeng or sasquatch or xiaolin:
		_batch16_torso(hip, sh, fwd, up, bw, hf, cf, ff, bf, p, col, mono)
	if drider or meteorhammer or nun or plainsrider:
		_batch17_torso(hip, sh, fwd, up, bw, hf, cf, col, mono)
	if spiderrider or skelpirate or chirurgion or wuxia:
		_batch18_torso(hip, sh, fwd, up, bw, cf, col, mono)
	if opera:
		_opera_torso(hip, sh, fwd, up, bw, cf, p, col, mono)
		_line(sh + fwd * 0.5, back_hand, _c("arm2", col, mono), 2.6)
		_circ(back_hand, 1.4, _c("skin", col, mono))
	if paladin:
		_paladin_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_paladin_off(back_hand, col, mono)
	if trooper:
		_trooper_torso(hip, sh, fwd, up, bw, fk, bk, ff, bf, col, mono)
		_line(sh + fwd * 0.5, back_hand, _c("arm2", col, mono), 2.4)
	if draugr:
		_draugr_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_draugr_off(sh, back_hand, col, mono)
	if zebrarider or fairyknight or abomination or orcarcher:
		_batch27_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_batch27_off(sh, back_hand, p, col, mono)
	if fairylady or orc or jiangshi:
		_batch25_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_batch25_off(sh, back_hand, p, col, mono)
	if fairy or cyclops or ogre or hobgoblin:
		_batch24_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_batch24_off(sh, back_hand, fwd, bw, col, mono)
	if woodelf or seaelf or lowelf or darkelf:
		_batch23_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_batch23_off(sh, back_hand, col, mono)
	if capoeirista or scribe or varangian or tlingit or praetorian:
		_batch22_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_batch22_off(back_hand, fwd, up, p, col, mono)
	if luchador or sharktooth or falxman or hwarang or nihang:
		_batch21_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_batch21_off(sh, back_hand, p, col, mono)
	if agojie or shotelai or chasqui or maasai or taseti:
		_batch20_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_batch20_off(sh, back_hand, fwd, up, p, col, mono)
	if troll or caveelf or holidayelf:
		_batch26_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_batch26_off(sh, back_hand, fwd, bw, p, col, mono)
	elif diver or katar:
		_batch19_torso(hip, sh, fwd, up, bw, cf, fk, bk, ff, bf, col, mono)
		_batch19_off(sh, back_hand, p, col, mono)
	if kooka:
		# a necklace of bone beads and little teeth, and a herb pouch at the hip
		var bnc := _c("bone", col, mono)
		for k in 6:
			var u5 := float(k) / 5.0
			var bq5 := (sh - fwd * (1.8 + bw * 0.5)).lerp(sh + fwd * (2.6 + bw * 0.7), u5) - up * (0.6 + sin(u5 * PI) * 2.6)
			if k % 2 == 0:
				_circ(bq5, 0.6, bnc)
			else:
				_poly([bq5 - fwd * 0.5, bq5 + fwd * 0.5, bq5 - up * 1.4], bnc)
		var pch := hip + fwd * (2.6 + bw * 0.5) - up * 1.2
		_circ(pch, 1.4, _c("pouch", col, mono))
		_line(pch + up * 1.2, pch + up * 2.4 + fwd * 0.8, _c("herb", col, mono), 0.6)
	if lizbandit:
		# a second belt crossing the lizard's chest strap, and a red sash
		var blc := _c("belt", col, mono)
		_line(sh + fwd * (2.6 + bw * 0.8), hip - fwd * (2.6 + bw * 0.6) + up * 1.5, blc, 1.0)
		var sa := _c("sash", col, mono)
		_line(hip - fwd * (2.8 + bw * 0.6) + up * 0.8, hip + fwd * (2.8 + bw * 0.6) + up * 0.8, sa, 1.4)
		_line(hip - fwd * (2.6 + bw * 0.6) + up * 0.6, hip - fwd * (4.6 + bw * 0.6) - up * 3.4 + Vector2(-hf * 0.3, 0), sa, 0.9)
	if abyssal:
		# a string of pearls, and a shell clasp at the breast
		for k in 5:
			var pq2 := sh.lerp(hip, 0.12 + absf(k - 2) * -0.03 + 0.08) + fwd * (-1.2 + k * 0.9 + bw * 0.2)
			_circ(pq2, 0.45, _c("pearl", col, mono))
		_circ(sh.lerp(hip, 0.38) + fwd * (1.4 + bw * 0.4), 1.0, _c("coral", col, mono))
	if maid:
		# a white apron over the black dress: the bib, the skirt of it, the
		# ties bowed at the back, and a white collar
		var ap := _c("apron", col, mono)
		_poly([hip - fwd * 1.4 + up * 0.6, hip + fwd * (3.0 + bw * 0.6) + up * 0.6, hip + fwd * (3.6 + bw * 0.6) + Vector2(0, 6.8),
			hip - fwd * 1.0 + Vector2(-cf * 0.3, 7.0)], ap)
		_poly([hip + fwd * 0.4 + up * 0.8, hip + fwd * (2.8 + bw * 0.6) + up * 0.8, sh.lerp(hip, 0.3) + fwd * (2.6 + bw * 0.7),
			sh.lerp(hip, 0.3) + fwd * 0.6], ap)
		_line(hip - fwd * (2.6 + bw * 0.6) + up * 0.8, hip + fwd * (3.0 + bw * 0.6) + up * 0.8, ap, 0.8)
		var bwk := hip - fwd * (3.2 + bw * 0.6) + up * 0.8
		_poly([bwk, bwk + Vector2(-1.6, -1.2), bwk + Vector2(-1.6, 1.2)], ap)
		_line(bwk, bwk + Vector2(-1.0 - cf * 0.2, 3.6 + sin(t * 3.0) * 0.4), ap, 0.6)
		_circ(sh + fwd * 1.2 - up * 0.2, 1.1, ap)
		if not mono:
			_line(hip + fwd * 0.2 + Vector2(0, 6.4), hip + fwd * (3.4 + bw * 0.6) + Vector2(0, 6.2), ap.darkened(0.15), 0.4)
	if archmage:
		# a deep blue robe with a gold-trimmed stole and a rope belt
		var trm := _c("trim", col, mono)
		_line(sh + fwd * (1.4 + bw * 0.4) - up * 0.4, hip + fwd * (1.8 + bw * 0.4) + Vector2(0, 6.0), trm, 0.9)
		_line(sh - fwd * (1.4 + bw * 0.4) - up * 0.4, hip - fwd * (1.0 + bw * 0.3) + Vector2(0, 5.4), trm, 0.9)
		_line(hip - fwd * (2.6 + bw * 0.6) + up * 0.8, hip + fwd * (2.8 + bw * 0.6) + up * 0.8, _c("belt", col, mono), 0.8)
		_line(hip + fwd * 1.0 + up * 0.8, hip + fwd * 1.4 + Vector2(sin(t * 2.0) * 0.4, 4.4), _c("belt", col, mono), 0.6)
	if buccaneer:
		# a red sash knotted at the hip, its ends hanging, and a crossbelt
		# with a second pistol thrust through it
		var bsh := _c("sash", col, mono)
		_line(hip - fwd * (2.8 + bw * 0.6) + up * 1.0, hip + fwd * (3.0 + bw * 0.6) + up * 1.0, bsh, 1.6)
		var kn := hip - fwd * (2.0 + bw * 0.4) + up * 1.0
		_line(kn, kn + Vector2(-1.0 - cf * 0.2, 4.0 + sin(t * 3.0) * 0.3), bsh, 0.9)
		_line(kn, kn + Vector2(0.2, 4.6), bsh, 0.8)
		_line(sh - fwd * (2.0 + bw * 0.5) - up * 0.2, hip + fwd * (2.4 + bw * 0.6) + up * 1.4, _c("belt", col, mono), 0.9)
		if not p.get("both", false):
			var hp3 := hip + fwd * (0.8 + bw * 0.3) + up * 1.6
			_line(hp3 - fwd * 1.0 + up * 1.2, hp3 + fwd * 0.8 - up * 3.0, _c("barrel", col, mono), 0.8)
			_line(hp3 - fwd * 1.0 + up * 1.2, hp3 - fwd * 2.6 + up * 1.8, _c("stock", col, mono), 1.2)
		_circ(sh.lerp(hip, 0.3) + fwd * (0.6 + bw * 0.3), 0.5, _c("gold", col, mono))
	if skald:
		# a shaggy fur mantle over the shoulders held by a bronze brooch, and
		# the lyre's strap across the chest
		_circ(sh - fwd * 0.6 + up * 0.4, 3.0, _c("fur", col, mono))
		_circ(sh - fwd * 2.8 - up * 1.0, 2.2, _c("fur", col, mono))
		_circ(sh + fwd * 1.6 + up * 0.2, 1.8, _c("fur", col, mono))
		_circ(sh + fwd * 1.4 - up * 0.6, 0.7, _c("gold", col, mono))
		_line(sh - fwd * 2.6 + up * 0.6, hip + fwd * 3.2 + up * 1.0, _c("belt", col, mono), 0.8)
	if miner:
		# braces over a grimy shirt, smudges of coal dust, and a little
		# sack of ore at the belt
		var mbr := _c("braces", col, mono)
		_line(sh - fwd * (1.8 + bw * 0.5) - up * 0.2, hip - fwd * (1.4 + bw * 0.4) + up * 1.0, mbr, 0.8)
		_line(sh + fwd * (1.8 + bw * 0.5) - up * 0.2, hip + fwd * (1.6 + bw * 0.4) + up * 1.0, mbr, 0.8)
		if not mono:
			var soot := Color(0.12, 0.1, 0.1, 0.45 * col.a)
			_circ(sh.lerp(hip, 0.4) + fwd * (0.8 + bw * 0.2), 0.9, soot)
			_circ(sh.lerp(hip, 0.7) - fwd * (0.8 + bw * 0.2), 0.7, soot)
		var ms := hip - fwd * (2.2 + bw * 0.4) + Vector2(0, 2.2)
		_circ(ms, 1.5, _c("sack", col, mono))
		_line(ms + Vector2(-0.6, -1.4), ms + Vector2(0.6, -1.4), _c("belt", col, mono), 0.6)
	if fallen:
		# a tarnished chain slung across the dark robe, a cracked red gem at
		# the throat
		var fch := _c("chain", col, mono)
		for k in 7:
			var u := k / 6.0
			_circ((sh - fwd * (1.8 + bw * 0.6) - up * 0.2).lerp(hip + fwd * (2.4 + bw * 0.6) + up * 1.6, u), 0.45, fch)
		_circ(sh + fwd * (1.6 + bw * 0.5) - up * 0.4, 0.7, _c("gem", col, mono))
	if eaglewarrior:
		# a tunic sewn with rows of eagle feathers, and a cape of long brown
		# feathers hanging from the shoulders
		var ef1 := _c("feather", col, mono)
		var ef2 := _c("feather2", col, mono)
		var ecs := sin(t * 2.4) * 0.6
		for k in 5:
			var cq := sh - fwd * (2.2 + bw * 0.6) + up * 0.2 + Vector2(0, k * 0.4)
			_poly([cq + fwd * 0.8, cq - fwd * 0.6, cq + Vector2(-3.0 - cf * 0.4 - k * 0.8 + ecs, 9.0 + k * 0.4), cq + Vector2(-1.2 - cf * 0.2 - k * 0.6 + ecs, 9.6)],
				ef2 if k % 2 == 0 else ef1)
		for r in 3:
			for k in 3:
				var fq := sh.lerp(hip, 0.25 + r * 0.25) + fwd * lerpf(-1.6 - bw * 0.4, 1.8 + bw * 0.5, k / 2.0)
				_poly([fq - fwd * 0.9, fq + fwd * 0.9, fq + up * -1.4], ef1 if (r + k) % 2 == 0 else ef2)
	if vampire:
		# a stiff collar standing up behind the head, lined in red, and a
		# white cravat with a ruby pin
		var vc := _c("coat", col, mono)
		_poly([sh - fwd * 2.8, sh + fwd * 0.4, sh + up * 5.6 - fwd * 0.4, sh + up * 5.0 - fwd * 4.2], vc)
		_poly([sh - fwd * 2.2, sh - fwd * 0.2, sh + up * 4.6 - fwd * 0.8, sh + up * 4.2 - fwd * 3.4], _c("lining", col, mono))
		var cv := sh + fwd * (1.6 + bw * 0.5) - up * 0.6
		_poly([cv - up * 0.6 - fwd * 0.8, cv - up * 0.6 + fwd * 0.9, cv + up * 2.2 + fwd * 0.4, cv + up * 2.2 - fwd * 0.4], _c("cravat", col, mono))
		_circ(cv + up * 0.6, 0.45, _c("gem", col, mono))
	if tengu:
		# a yamabushi's surplice: a narrow band over the shoulder, hung with
		# fluffy bonbori tassels down the chest
		var yb := _c("sash", col, mono)
		var ya := sh - fwd * (1.6 + bw * 0.4) - up * 0.2
		var yz := hip + fwd * (2.4 + bw * 0.5) + up * 1.4
		_line(ya, yz, yb, 1.4)
		var pom := _c("pom", col, mono)
		for k in 3:
			var pq := ya.lerp(yz, 0.28 + k * 0.24) + fwd * 0.9
			_circ(pq, 1.25 - k * 0.12, pom)
			if not mono:
				_circ(pq + Vector2(-0.4, -0.4), 0.45, pom.lightened(0.3))
	if alchemist:
		# a stained leather apron from chest to knee, and a bandolier of
		# little vials, each a different bubbling colour
		var aap := _c("apron", col, mono)
		_poly([sh.lerp(hip, 0.25) - fwd * (0.6 + bw * 0.2), sh.lerp(hip, 0.25) + fwd * (2.6 + bw * 0.7), hip + fwd * (3.4 + bw * 0.7) + Vector2(0, 8.4),
			hip - fwd * 0.6 + Vector2(-cf * 0.2, 8.6)], aap)
		if not mono:
			_circ(hip + fwd * 2.0 + Vector2(0, 3.6), 0.8, Color(0.4, 0.7, 0.3, 0.55 * col.a))
			_circ(hip + fwd * 1.0 + Vector2(0, 6.2), 0.6, Color(0.6, 0.3, 0.7, 0.5 * col.a))
		var ab0 := sh - fwd * (2.2 + bw * 0.5) - up * 0.2
		var ab1 := hip + fwd * (2.8 + bw * 0.6) + up * 1.2
		_line(ab0, ab1, _c("belt", col, mono), 1.1)
		var vcs := [Color("#7af060"), Color("#c070f0"), Color("#f09a30"), Color("#50c8f0")]
		for k in 4:
			var vq := ab0.lerp(ab1, 0.2 + k * 0.2)
			_line(vq - up * 0.2, vq - up * 1.9, _c("glass", col, mono), 1.0)
			var vc: Color = vcs[k] if not mono else col
			if not mono:
				vc.a = col.a
			_line(vq - up * 0.1, vq - up * 1.1, vc, 0.9)
			if not mono and int(t * 3.0 + k) % 3 == 0:
				_circ(vq - up * (2.4 + fmod(t * 4.0 + k, 1.0) * 1.2), 0.3, vc.lightened(0.4))
	if gravedigger:
		# a patched waistcoat over the shirt, a rope belt, and a little iron
		# lantern swinging at the hip
		var gw := _c("vest", col, mono)
		_poly([sh - fwd * (3.0 + bw), sh - fwd * 0.4, hip - fwd * 0.4 + up * 1.4, hip - fwd * (2.8 + bw * 0.6) + up * 1.0], gw)
		_poly([sh + fwd * (3.0 + bw), sh + fwd * 1.2, hip + fwd * 1.0 + up * 1.4, hip + fwd * (3.0 + bw * 0.6) + up * 1.0], gw)
		if not mono:
			var gpq := sh.lerp(hip, 0.55) + fwd * (2.0 + bw * 0.4)
			_poly([gpq + Vector2(-0.8, -0.8), gpq + Vector2(0.9, -0.7), gpq + Vector2(0.8, 0.9), gpq + Vector2(-0.9, 0.8)], gw.lightened(0.25))
			for k in 3:
				_circ((sh + fwd * 1.0).lerp(hip + fwd * 0.9 + up * 1.4, (k + 0.5) / 3.0), 0.3, _c("gold", col, mono))
		_line(hip - fwd * (2.8 + bw * 0.6) + up * 0.8, hip + fwd * (3.0 + bw * 0.6) + up * 0.8, _c("rope", col, mono), 1.0)
		var lsw := sin(t * 2.6) * 0.8
		var lt := hip - fwd * (1.6 + bw * 0.3) + up * 0.6
		var lb := lt + Vector2(lsw, 4.6)
		_line(lt, lb - Vector2(0, 1.6), _c("iron", col, mono), 0.4)
		_poly([lb + Vector2(-1.3, -1.8), lb + Vector2(1.3, -1.8), lb + Vector2(1.1, 1.2), lb + Vector2(-1.1, 1.2)], _c("iron", col, mono))
		if not mono:
			_circ(lb + Vector2(0, -0.2), 0.8 + sin(t * 9.0) * 0.1, Color(1.0, 0.8, 0.35, col.a))
	if merman and not siren and not mermaid:
		# a great shell on the shoulder, a gold band on the arm, and a kelp sash
		var shc := _c("shell", col, mono)
		var spd := sh + fwd * 0.4 + up * 0.4
		_poly_safe([spd - fwd * 2.6, spd + fwd * 2.4, spd + fwd * 1.6 - up * 2.2, spd - fwd * 1.8 - up * 2.4], shc)
		for k in 3:
			_line(spd - fwd * (1.6 - k * 1.4) + up * 0.2, spd - fwd * (1.4 - k * 1.2) - up * 2.0, shc.darkened(0.2) if not mono else shc, 0.4)
		_line(hip - fwd * (2.6 + bw * 0.6) + up * 0.6, hip + fwd * (2.8 + bw * 0.6) + up * 0.6, _c("belt", col, mono), 1.1)
		_line(hip + fwd * (2.2 + bw * 0.5) + up * 0.6, hip + fwd * (2.0 + bw * 0.5) - up * 2.8 + Vector2(sin(t * 2.5) * 0.6, 0), _c("belt", col, mono), 0.8)
	if lamia:
		# a gold bandeau and a belt of gold coins at the waist
		var lg := _c("gold", col, mono)
		var bm := sh.lerp(hip, 0.3)
		_poly([bm - fwd * (2.6 + bw * 0.6) + up * 1.0, bm + fwd * (3.0 + bw * 0.8) + up * 1.0, bm + fwd * (2.9 + bw * 0.8) - up * 1.2,
			bm - fwd * (2.5 + bw * 0.6) - up * 1.2], _c("tunic", col, mono))
		_line(bm - fwd * (2.5 + bw * 0.6) + up * 1.0, bm + fwd * (3.0 + bw * 0.8) + up * 1.0, lg, 0.5)
		for i in 5:
			_circ((hip - fwd * (2.4 + bw * 0.5)).lerp(hip + fwd * (2.6 + bw * 0.5), i / 4.0) + up * 0.2, 0.55, lg)
	if gorgon:
		# a bronze scale bodice, a gold girdle and a snake armlet
		var gb := sh.lerp(hip, 0.3)
		_poly([gb - fwd * (2.6 + bw * 0.6) + up * 1.4, gb + fwd * (3.0 + bw * 0.8) + up * 1.4, gb + fwd * (2.9 + bw * 0.8) - up * 1.6,
			gb - fwd * (2.5 + bw * 0.6) - up * 1.6], _c("tunic", col, mono))
		if not mono:
			var gsk := _c("tunic", col, mono).darkened(0.3)
			for i in 2:
				for j in 3:
					_circ(gb + fwd * (-1.4 + j * 1.6 + i * 0.8) + up * (0.6 - i * 1.2), 0.35, gsk)
		_line(hip - fwd * (2.6 + bw * 0.6) + up * 0.8, hip + fwd * (2.8 + bw * 0.6) + up * 0.8, _c("gold", col, mono), 0.8)
	if harpy and not angel and not fury and not valkyrie and not fallen:
		# a ruff of feathers over the shoulders and breast
		var rf := _c("wing", col, mono)
		for i in 5:
			var rq := (sh - fwd * (2.6 + bw)).lerp(sh + fwd * (2.8 + bw), i / 4.0) - up * (0.6 + (i % 2) * 1.2)
			_poly([rq + up * 1.2 - fwd * 1.1, rq + up * 1.2 + fwd * 1.1, rq - up * 1.8], rf)
	if angel:
		# a gold sash across the white robe, a gold clasp at the throat
		var asg := _c("gold", col, mono)
		_line(sh - fwd * (1.8 + bw * 0.6) - up * 0.2, hip + fwd * (2.4 + bw * 0.6) + up * 1.6, asg, 0.9)
		_line(hip - fwd * (2.6 + bw * 0.6) + up * 1.0, hip + fwd * (2.8 + bw * 0.6) + up * 1.0, asg, 0.9)
		_circ(sh + fwd * (1.6 + bw * 0.5) - up * 0.4, 0.6, asg)
	if fury:
		# a black leather harness crossing the chest, studded in iron
		var fh := _c("belt", col, mono)
		_line(sh - fwd * (2.0 + bw * 0.6) - up * 0.2, hip + fwd * (2.4 + bw * 0.6) + up * 1.2, fh, 0.9)
		_line(sh + fwd * (2.4 + bw * 0.7) - up * 0.2, hip - fwd * (2.0 + bw * 0.6) + up * 1.2, fh, 0.9)
		if not mono:
			_circ(sh.lerp(hip, 0.45) + fwd * (0.3 + bw * 0.1), 0.6, Color(0.6, 0.6, 0.65, col.a))
	if succubus:
		# a black corset laced in pink over the magenta bodice, and a
		# little heart pendant at the throat
		var csp := _c("plate", col, mono)
		var cm := sh.lerp(hip, 0.42)
		_poly([hip - fwd * (2.5 + bw * 0.6) + up * 0.6, hip + fwd * (2.7 + bw * 0.6) + up * 0.6, cm + fwd * (2.9 + bw * 0.8),
			cm - fwd * (2.7 + bw * 0.8)], csp)
		var lcc := _c("lace", col, mono)
		for i in 3:
			var lq := cm.lerp(hip + up * 0.6, (i + 0.5) / 3.0) + fwd * (2.2 + bw * 0.7)
			_line(lq - up * 0.6 - fwd * 0.5, lq + up * 0.6 + fwd * 0.3, lcc, 0.4)
			_line(lq + up * 0.6 - fwd * 0.5, lq - up * 0.6 + fwd * 0.3, lcc, 0.4)
		var hpd := sh + fwd * (1.6 + bw * 0.5) - up * 0.8
		_circ(hpd + Vector2(-0.4, -0.2), 0.45, lcc)
		_circ(hpd + Vector2(0.4, -0.2), 0.45, lcc)
		_poly([hpd + Vector2(-0.8, -0.1), hpd + Vector2(0.8, -0.1), hpd + Vector2(0, 0.8)], lcc)
	if banshee:
		# a ragged shawl of grave-cloth over the shoulders
		var bsh := _c("shawl", col, mono)
		var sw6 := sin(t * 3.0) * 0.5
		var hem := []
		for i in 6:
			var u := float(i) / 5.0
			hem.append((sh - fwd * (3.4 + bw)).lerp(sh + fwd * (3.2 + bw), u) - up * (4.0 + (i % 2) * 2.0) + Vector2(sw6 * (1.0 - u), 0))
		var shp := [sh - fwd * (3.0 + bw) + up * 0.8, sh + fwd * (2.8 + bw) + up * 0.6]
		for i in range(5, -1, -1):
			shp.append(hem[i])
		_poly(shp, bsh)
	if acrobat:
		# a harlequin leotard: gold diamonds down the front, a pink sash
		var dm := _c("tunic2", col, mono)
		for i in 2:
			var dq := hip.lerp(sh, 0.3 + i * 0.36) + fwd * (0.9 + bw * 0.4)
			_poly([dq - up * 1.6, dq + fwd * 1.3, dq + up * 1.6, dq - fwd * 1.3], dm)
		_line(hip - fwd * (2.6 + bw * 0.6) + up * 0.8, hip + fwd * (2.8 + bw * 0.6) + up * 0.8, _c("band", col, mono), 1.0)
	if clown:
		# a baggy polka-dot suit, braces, two big pom-pom buttons and a
		# floppy bow tie
		var dt := _c("dot", col, mono)
		for q in [[0.2, -1.6], [0.45, 1.2], [0.7, -0.6], [0.25, 2.2], [0.6, -2.6]]:
			_circ(hip.lerp(sh, q[0]) + fwd * float(q[1]), 0.6, dt)
		var brc := _c("belt", col, mono)
		_line(sh + fwd * (1.8 + bw * 0.5) - up * 0.2, hip + fwd * (1.6 + bw * 0.4) + up * 0.8, brc, 0.6)
		_line(sh - fwd * (1.6 + bw * 0.5) - up * 0.2, hip - fwd * (1.4 + bw * 0.4) + up * 0.8, brc, 0.6)
		var pom := _c("pom", col, mono)
		_circ(hip.lerp(sh, 0.35) + fwd * (2.4 + bw * 0.6), 0.9, pom)
		_circ(hip.lerp(sh, 0.65) + fwd * (2.6 + bw * 0.7), 0.9, pom)
		var tie := sh + fwd * (2.2 + bw * 0.6) - up * 0.4
		var tw := sin(t * 4.0) * 0.4
		var tc := _c("tie", col, mono)
		_poly([tie, tie + Vector2(-1.4, -2.2 + tw), tie + Vector2(-1.4, 2.2 + tw)], tc)
		_poly([tie, tie + Vector2(1.6, -2.4 - tw), tie + Vector2(1.6, 2.0 - tw)], tc)
		_circ(tie, 0.7, tc.darkened(0.2) if not mono else tc)
	if slimegirl:
		# goo dripping off the shoulders and arms, a glowing pink core in
		# the chest
		var gg := _c("goo", col, mono)
		for i in 3:
			var dph2 := fmod(t * 0.6 + i * 0.37, 1.0)
			var dtop := (sh - fwd * (2.6 + bw)).lerp(sh + fwd * (2.6 + bw), i * 0.5)
			_line(dtop, dtop + Vector2(0, 2.0 + dph2 * 4.0), gg, 0.8)
			_circ(dtop + Vector2(0, 2.0 + dph2 * 4.0), 0.7, gg)
		if not mono:
			var cr6 := _c("core", col, mono)
			var cc6 := sh.lerp(hip, 0.38) + fwd * (0.6 + bw * 0.3)
			draw_circle(_tp(cc6), 2.6 + sin(t * 4.0) * 0.3, Color(cr6.r, cr6.g, cr6.b, 0.3 * col.a))
			_circ(cc6, 1.1, cr6)
			_line((sh + fwd * (2.0 + bw)).lerp(hip, 0.15), (sh + fwd * (2.0 + bw)).lerp(hip, 0.5), Color(1, 1, 1, 0.4 * col.a), 0.5)
	if judge:
		# a judge's black gown with red facings down the front, white
		# preaching bands at the throat, a gold chain of office
		_line(sh + fwd * (2.4 + bw) - up * 0.6, hip + fwd * (2.8 + bw * 0.6) - up * 3.0, _c("coat2", col, mono), 1.0)
		var nk := sh + fwd * (1.4 + bw * 0.6) - up * 0.2
		_poly([nk, nk + fwd * 1.6, nk + fwd * 1.4 - up * 3.2, nk + fwd * 0.2 - up * 3.2], _c("band", col, mono))
		if not mono:
			_line(nk + fwd * 0.8, nk + fwd * 0.8 - up * 3.2, Color(0.7, 0.7, 0.75, col.a), 0.3)
		var gch := _c("gold", col, mono)
		var gpd := sh.lerp(hip, 0.38) + fwd * (1.0 + bw * 0.4)
		_line(sh - fwd * (1.4 + bw * 0.5), gpd, gch, 0.5)
		_circ(gpd, 0.9, gch)
	if demon:
		# a black cuirass edged in crimson, a burning sigil over the heart
		var dpl2 := _c("plate", col, mono)
		_poly([hip - fwd * (2.6 + bw * 0.6) + up * 1.0, hip + fwd * (2.8 + bw * 0.6) + up * 1.0, sh + fwd * (3.0 + bw) - up * 0.4,
			sh - fwd * (2.8 + bw) - up * 0.4], dpl2)
		var dtr := _c("coat", col, mono)
		_line(sh + fwd * (3.0 + bw) - up * 0.4, hip + fwd * (2.8 + bw * 0.6) + up * 1.0, dtr, 0.6)
		_line(hip - fwd * (2.6 + bw * 0.6) + up * 1.0, hip + fwd * (2.8 + bw * 0.6) + up * 1.0, dtr, 0.8)
		if not mono:
			var sg := sh.lerp(hip, 0.4) + fwd * (0.8 + bw * 0.3)
			var gw := _c("glow", col, mono)
			draw_circle(_tp(sg), 2.2, Color(gw.r, gw.g, gw.b, 0.25 * col.a))
			_line(sg + Vector2(0, -1.2), sg + Vector2(0, 1.2), gw, 0.5)
			_line(sg + Vector2(-1.0, -0.4), sg + Vector2(1.0, -0.4), gw, 0.5)
	if balrog:
		# a charcoal hide split by cracks of glowing lava, a furnace heart, and
		# great hunched shoulders
		var bh := _c("tunic", col, mono)
		_circ(sh + up * 0.4 - fwd * 0.2, 3.6 + bw * 0.4, bh)
		if not mono:
			var lv := _c("glow", col, mono)
			var pulse := 0.75 + 0.25 * sin(t * 5.0)
			var hrt := sh.lerp(hip, 0.38) + fwd * (0.8 + bw * 0.3)
			draw_circle(_tp(hrt), 3.0, Color(lv.r, lv.g, lv.b, 0.22 * col.a * pulse))
			_line(sh + fwd * (2.2 + bw * 0.8) - up * 0.6, hrt, lv, 0.6)
			_line(hrt, hip + fwd * (1.6 + bw * 0.4) + up * 1.4, lv, 0.5)
			_line(hrt, sh - fwd * (1.6 + bw * 0.6) - up * 1.2, lv, 0.5)
			_line(sh.lerp(hip, 0.7) - fwd * (1.8 + bw * 0.4), sh.lerp(hip, 0.85) + fwd * 0.6, lv, 0.4)
			_circ(hrt, 0.9, Color(1.0, 0.85, 0.4, col.a * pulse))
	if centauress:
		# a fitted leather bodice (scale for an amazon), a sash where the woman
		# becomes horse; a bronze torque at the throat
		var bd2 := _c("tunic", col, mono)
		var bm2 := sh.lerp(hip, 0.12)
		_poly([hip - fwd * (2.4 + bw * 0.5) + up * 0.6, hip + fwd * (2.6 + bw * 0.5) + up * 0.6, bm2 + fwd * (3.0 + bw * 0.8),
			bm2 - fwd * (2.6 + bw * 0.7)], bd2)
		if not mono:
			if amazon:
				for r3 in 3:
					for c3 in 3:
						var sq := hip.lerp(bm2, (r3 + 0.6) / 3.6) + fwd * (-1.6 + c3 * 1.7 + (r3 % 2) * 0.8)
						draw_rect(Rect2(_tp(sq), Vector2(1, 1)), bd2.lightened(0.25))
			else:
				_line(bm2 + fwd * (0.4), hip + fwd * 0.6 + up * 1.0, bd2.darkened(0.3), 0.4)  # laced up the front
		_line(sh + fwd * 1.6 + up * 0.6, sh - fwd * 1.4 + up * 0.6, _c("gold", col, mono), 0.7)
		_line(hip - fwd * (3.0 + bw * 0.6) + up * 0.4, hip + fwd * (3.0 + bw * 0.6) + up * 0.4, _c("band", col, mono), 2.0)
		if amazon:
			# a quiver of javelins strapped to the horse's flank
			var qv := hip - fwd * 9.0 + Vector2(0, 5.0)
			for k in 3:
				_line(qv + Vector2(k * 0.9, 0), qv + Vector2(-3.6 + k * 1.2, -8.0 - k * 0.6), _c("grip", col, mono), 0.6)
				_poly([qv + Vector2(-3.6 + k * 1.2, -8.0 - k * 0.6) + Vector2(-0.6, 0.6), qv + Vector2(-3.6 + k * 1.2, -8.0 - k * 0.6) + Vector2(0.6, 0.6),
					qv + Vector2(-4.0 + k * 1.2, -9.8 - k * 0.6)], _c("blade", col, mono))
			_poly([qv + Vector2(-1.4, -3.2), qv + Vector2(1.8, -2.6), qv + Vector2(2.4, 2.6), qv + Vector2(-0.6, 2.4)], _c("belt", col, mono))
	elif centaur:
		# bare chest with a hint of muscle, a hide baldric across it, and a
		# band of shaggy hide where the man becomes horse
		if not mono:
			var sk2 := _c("skin", col, mono).darkened(0.18)
			_line(sh + fwd * (0.4 + bw * 0.2) - up * 1.6, sh + fwd * (2.4 + bw * 0.7) - up * 2.0, sk2, 0.4)
			_line(sh.lerp(hip, 0.55) + fwd * (0.6 + bw * 0.2), sh.lerp(hip, 0.75) + fwd * (0.7 + bw * 0.2), sk2, 0.4)
		_line(sh + fwd * (2.4 + bw * 0.8) + up * 0.4, hip - fwd * (2.6 + bw * 0.6) + up * 1.6, _c("belt", col, mono), 1.0)
		_circ(sh.lerp(hip, 0.5) + fwd * 0.1, 0.6, _c("gold", col, mono))
		_line(hip - fwd * (3.2 + bw * 0.6) + up * 0.4, hip + fwd * (3.2 + bw * 0.6) + up * 0.4, _c("mane", col, mono), 2.4)
	if caveman:
		# a shaggy fur pelt slung over one shoulder, belted at the waist, its
		# hem ragged over bare thighs
		var fu := _c("fur", col, mono)
		_poly([sh - fwd * (3.0 + bw), sh + fwd * (0.4), hip + fwd * (3.0 + bw * 0.6) + up * 0.6, hip + fwd * (3.4 + bw * 0.6) + Vector2(0, 5.2),
			hip + fwd * 1.0 + Vector2(-cf * 0.2, 6.2), hip - fwd * 1.4 + Vector2(-cf * 0.3, 5.0), hip - fwd * (3.4 + bw * 0.6) + Vector2(-cf * 0.3, 5.6),
			hip - fwd * (3.0 + bw * 0.6) + up * 0.6], fu)
		if not mono:
			for k in 4:
				_circ((sh - fwd * 1.6).lerp(hip + fwd * 1.6 + Vector2(0, 3.0), k / 3.0) + fwd * 0.6, 0.7, _c("spot", col, mono))
		_line(hip - fwd * (3.0 + bw * 0.6) + up * 1.0, hip + fwd * (3.0 + bw * 0.6) + up * 1.0, _c("belt", col, mono), 1.0)
	if oni:
		# a bare red chest and belly, a tiger-skin loincloth, a thick rope belt
		if not mono:
			var sk4 := _c("skin", col, mono).darkened(0.22)
			_line(sh + fwd * (0.2 + bw * 0.2) - up * 1.8, sh + fwd * (2.8 + bw * 0.8) - up * 2.2, sk4, 0.5)
			_line(sh.lerp(hip, 0.62) + fwd * (0.4 + bw * 0.3), sh.lerp(hip, 0.62) + fwd * (2.4 + bw * 0.6), sk4, 0.4)
			_line(sh.lerp(hip, 0.8) + fwd * (0.6 + bw * 0.3), sh.lerp(hip, 0.8) + fwd * (2.2 + bw * 0.6), sk4, 0.4)
		var tg := _c("tiger", col, mono)
		var l0 := hip - fwd * (3.0 + bw * 0.6) + up * 1.0
		var l1 := hip + fwd * (3.2 + bw * 0.6) + up * 1.0
		_poly([l0, l1, l1 + Vector2(0.6, 5.0), l1.lerp(l0, 0.5) + Vector2(-cf * 0.2, 6.2), l0 + Vector2(-0.8 - cf * 0.3, 5.0)], tg)
		if not mono:
			for k in 4:
				var sq2 := l0.lerp(l1, (k + 0.5) / 4.0)
				_line(sq2 + Vector2(0, 1.0), sq2 + Vector2(-0.6, 4.4), Color(0.08, 0.06, 0.05, col.a), 0.6)
		_line(l0, l1, _c("belt", col, mono), 1.4)
	if headless and not armored:
		# a blackened breastplate over the dark coat, a pauldron, and the long
		# cloak streaming behind
		var bpl := _c("plate", col, mono)
		_poly([hip - fwd * (2.4 + bw * 0.5) + up * 1.6, hip + fwd * (2.6 + bw * 0.5) + up * 1.6, sh + fwd * (3.0 + bw) - up * 0.4,
			sh - fwd * (2.8 + bw) - up * 0.4], bpl)
		if not mono:
			_line(sh + fwd * 0.4 - up * 0.6, hip + fwd * 0.6 + up * 1.8, bpl.lightened(0.18), 0.4)
		_circ(sh + fwd * 0.3 + up * 0.2, 2.8, bpl)
		_line(sh - fwd * 2.2 - up * 1.0, sh + fwd * 2.4 - up * 1.0, _c("gold", col, mono), 0.5)
	if executioner:
		# a bare, heavy chest; a thick leather strap across it and a long
		# leather apron hanging from the belt, dark with old stains
		if not mono:
			var sk3 := _c("skin", col, mono).darkened(0.2)
			_line(sh + fwd * (0.2 + bw * 0.2) - up * 1.8, sh + fwd * (2.6 + bw * 0.8) - up * 2.2, sk3, 0.5)
			_line(sh.lerp(hip, 0.6) + fwd * (0.4 + bw * 0.3), sh.lerp(hip, 0.6) + fwd * (2.2 + bw * 0.6), sk3, 0.4)
		_line(sh - fwd * (2.4 + bw * 0.6) + up * 0.2, hip + fwd * (2.6 + bw * 0.6) + up * 1.6, _c("belt", col, mono), 1.2)
		var ap := _c("coat", col, mono)
		_poly([hip - fwd * (1.4 + bw * 0.3) + up * 1.2, hip + fwd * (3.2 + bw * 0.6) + up * 1.2, hip + fwd * (3.8 + bw * 0.6) + Vector2(0, 8.6),
			hip + fwd * (0.0) + Vector2(-cf * 0.2, 8.8)], ap)
		if not mono:
			_circ(hip + fwd * 2.2 + Vector2(0, 5.4), 0.9, ap.darkened(0.25))
			_circ(hip + fwd * 1.2 + Vector2(0, 7.4), 0.6, ap.darkened(0.25))
		_circ(hip + fwd * 1.0 + up * 1.0, 0.8, _c("gold", col, mono))  # iron buckle
	if slinger and not vandal and not holidayelf:
		# an open sheepskin vest over the tunic, a pouch of sling stones at the hip
		var fl2 := _c("fleece", col, mono)
		_poly([sh - fwd * (3.0 + bw), sh - fwd * 0.2, hip - fwd * 0.6 + up * 1.6, hip - fwd * (2.8 + bw * 0.6) + up * 1.0], fl2)
		_poly([sh + fwd * (3.0 + bw), sh + fwd * 1.4, hip + fwd * 1.2 + up * 1.6, hip + fwd * (2.8 + bw * 0.6) + up * 1.0], fl2)
		if not mono:
			for k in 4:
				_circ((sh - fwd * 1.8).lerp(hip - fwd * 1.8 + up * 1.6, k / 3.0), 0.6, fl2.darkened(0.12))
		var pu := hip + fwd * 2.6 + Vector2(0, 1.6)
		_circ(pu, 1.7, _c("belt", col, mono))
		_line(pu + Vector2(-1.2, -1.4), pu + Vector2(1.2, -1.4), _c("grip", col, mono), 0.6)
	if hoplite:
		# a bronze muscle cuirass: pectorals and a ridged belly worked into the
		# metal, a shoulder flap, and the red cloak pinned at the shoulder
		var hpl := _c("plate", col, mono)
		_poly([hip - fwd * (2.7 + bw * 0.6) + up * 0.8, hip + fwd * (2.9 + bw * 0.6) + up * 0.8, sh + fwd * (3.1 + bw) - up * 0.2,
			sh - fwd * (2.9 + bw) - up * 0.2], hpl)
		if not mono:
			var hd3 := hpl.darkened(0.3)
			var pc := sh.lerp(hip, 0.32)
			_line(pc - fwd * (0.4), pc + fwd * (2.4 + bw * 0.7) + up * 0.6, hd3, 0.5)
			_line(pc - fwd * (0.4), pc - fwd * (2.2 + bw * 0.6) + up * 0.6, hd3, 0.5)
			for i in 2:
				var aq := sh.lerp(hip, 0.58 + i * 0.18) + fwd * (0.6 + bw * 0.2)
				_line(aq - fwd * 1.0, aq + fwd * 1.4, hd3, 0.4)
			_line(sh - fwd * 0.6 - up * 0.6, sh.lerp(hip, 0.75) - fwd * 0.2, hpl.lightened(0.35), 0.5)
		_line(hip - fwd * (2.9 + bw * 0.6) + up * 1.0, hip + fwd * (3.0 + bw * 0.6) + up * 1.0, hpl.darkened(0.2) if not mono else hpl, 1.0)
		_circ(sh - fwd * 1.8 + up * 0.4, 0.8, _c("gold", col, mono))
	if hussar:
		# a steel breastplate with brass rivets over the crimson zupan, and a
		# leopard skin slung over the far shoulder, its spots and a paw hanging
		var hb := _c("plate", col, mono)
		_poly([hip.lerp(sh, 0.25) - fwd * (2.4 + bw * 0.6), hip.lerp(sh, 0.25) + fwd * (2.8 + bw * 0.6), sh + fwd * (3.0 + bw) - up * 0.4,
			sh - fwd * (2.6 + bw) - up * 0.4], hb)
		if not mono:
			_line(sh + fwd * 0.6 - up * 0.8, hip.lerp(sh, 0.3) + fwd * 1.0, hb.lightened(0.35), 0.5)
			for i in 3:
				draw_rect(Rect2(_tp(sh.lerp(hip, 0.15 + i * 0.22) + fwd * (2.4 + bw * 0.6)), Vector2(1, 1)), _c("gold", col, mono))
		var lp := _c("pelt", col, mono)
		var lsw := sin(t * 3.0) * 0.4 - cf * 0.15
		var p0 := sh - fwd * (3.2 + bw) + up * 0.8
		var p1 := sh + fwd * (0.8 + bw * 0.3) + up * 0.8
		var p2 := hip - fwd * (1.4 + bw * 0.4) + Vector2(lsw, 0.4)
		var p3 := hip - fwd * (4.6 + bw * 0.6) + Vector2(lsw * 1.4, 1.0)
		_poly_safe([p0, p1, p2, p3], lp)
		_line(p3, p3 + Vector2(-0.6 + lsw, 2.6), lp, 1.1)
		if not mono:
			var spc := _c("spot", col, mono)
			for q in [[0.2, 0.3], [0.5, 0.2], [0.35, 0.6], [0.7, 0.55], [0.15, 0.8]]:
				var sq := p0.lerp(p1, q[0]).lerp(p3.lerp(p2, q[0]), q[1])
				_circ(sq, 0.5, spc)
	if deathknight:
		# black plate: a breastplate with a bone skull boss, a fauld of lames;
		# dark smoke curling off the armour
		var dpl := _c("plate", col, mono)
		_poly([hip - fwd * (2.6 + bw * 0.6) + up * 1.0, hip + fwd * (2.8 + bw * 0.6) + up * 1.0, sh + fwd * (3.0 + bw) - up * 0.4,
			sh - fwd * (2.8 + bw) - up * 0.4], dpl)
		for i in 2:
			_line(hip - fwd * (2.8 + bw * 0.6) - up * (0.4 + i * 1.6), hip + fwd * (3.0 + bw * 0.6) - up * (0.4 + i * 1.6), dpl.lightened(0.12), 1.4)
		var sk := sh.lerp(hip, 0.42) + fwd * (0.6 + bw * 0.3)
		_circ(sk, 1.3, _c("mask", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(sk + Vector2(-0.7, -0.4)), Vector2(1, 1)), Color(0.05, 0.05, 0.08, col.a))
			draw_rect(Rect2(_tp(sk + Vector2(0.3, -0.4)), Vector2(1, 1)), Color(0.05, 0.05, 0.08, col.a))
			for i in 3:
				var ph3 := fmod(t * 0.6 + i * 0.33, 1.0)
				draw_circle(_tp(sh.lerp(hip, 0.5) + Vector2(sin(t * 2.0 + i * 2.1) * 4.0, -ph3 * 14.0)), 1.0 + ph3 * 1.6,
					Color(0.2, 0.1, 0.28, col.a * (1.0 - ph3) * 0.5))
	if blacksmith:
		# a heavy leather apron from chest to knee, its neck strap, a pocket;
		# a pair of tongs hanging at the belt
		var ap := _c("apron", col, mono)
		_poly([sh + fwd * (2.6 + bw) - up * 1.0, sh - fwd * 0.6 - up * 1.0, hip - fwd * (1.8 + bw * 0.4) - up * 6.4,
			hip + fwd * (3.6 + bw * 0.6) - up * 6.4], ap)
		_line(sh - fwd * 0.6 - up * 1.0, sh - fwd * 1.6 + up * 1.4, ap.darkened(0.25), 0.6)
		_line(hip + fwd * 0.4 - up * 1.6, hip + fwd * 2.6 - up * 1.6, ap.darkened(0.3), 0.5)
		var tg := hip - fwd * (2.6 + bw * 0.5) + up * 0.6
		_line(tg, tg + Vector2(-0.8, 5.4), _c("iron", col, mono), 0.6)
		_line(tg, tg + Vector2(0.6, 5.6), _c("iron", col, mono), 0.6)
	if farmer:
		# blue overalls: a bib with brass buttons and a strap over the shoulder;
		# a red shirt with a faint check
		var ov := _c("overall", col, mono)
		if not mono:
			for i in 2:
				var cq := hip.lerp(sh, 0.55 + i * 0.25)
				_line(cq - fwd * (2.6 + bw * 0.6), cq + fwd * (2.8 + bw * 0.8), _c("tunic2", col, mono), 0.4)
		_poly([hip - fwd * (2.4 + bw * 0.5) + up * 0.4, hip + fwd * (2.8 + bw * 0.6) + up * 0.4, sh.lerp(hip, 0.4) + fwd * (2.6 + bw * 0.6),
			sh.lerp(hip, 0.4) - fwd * (0.6 + bw * 0.3)], ov)
		_line(sh.lerp(hip, 0.4) - fwd * 0.4, sh - fwd * 2.2 + up * 0.2, ov, 0.9)
		_circ(sh.lerp(hip, 0.42) + fwd * 2.0, 0.5, _c("gold", col, mono))
		_circ(sh.lerp(hip, 0.42) - fwd * 0.2, 0.5, _c("gold", col, mono))
	if exorcist:
		# a white clerical collar, a purple stole down the front ending in a
		# gold cross, and a silver pectoral cross on a chain
		var es := _c("stole", col, mono)
		var e0 := sh + fwd * 1.2 + up * 0.4
		var e1 := hip + fwd * 2.4 - up * 5.0
		_line(e0, e1, es, 1.3)
		_line(e1 + Vector2(0, -0.2), e1 + Vector2(0, 1.6), _c("gold", col, mono), 0.6)
		_line(e1 + Vector2(-0.8, 0.5), e1 + Vector2(0.8, 0.5), _c("gold", col, mono), 0.6)
		_line(sh - fwd * 1.0 + up * 0.6, sh + fwd * 2.0 + up * 0.5, _c("collar", col, mono), 0.9)
		var pc2 := sh.lerp(hip, 0.42) + fwd * (2.0 + bw * 0.4)
		_line(sh + fwd * 2.0, pc2, _c("silver", col, mono), 0.4)
		_line(pc2 + Vector2(0, -0.6), pc2 + Vector2(0, 2.0), _c("silver", col, mono), 0.7)
		_line(pc2 + Vector2(-0.9, 0.3), pc2 + Vector2(0.9, 0.3), _c("silver", col, mono), 0.7)
	if kiba:
		# o-yoroi: black lacquered lames bound with rows of red lacing, a
		# gilded plate at the chest
		var kl := _c("lace", col, mono)
		for i in 4:
			var kq := hip.lerp(sh, 0.12 + i * 0.24)
			_line(kq - fwd * (2.6 + bw * 0.6), kq + fwd * (2.8 + bw * 0.8), kl, 0.6)
		for i in 3:
			var kx := -1.8 + i * 1.8
			_line(hip + fwd * kx + up * 1.0, sh + fwd * kx - up * 0.4, kl.darkened(0.25), 0.4)
		_poly([sh + fwd * 0.2 - up * 0.4, sh + fwd * 2.6 - up * 0.4, sh + fwd * 2.4 - up * 2.4, sh + fwd * 0.4 - up * 2.4], _c("gold", col, mono))
	if druid:
		# a moss-green hood down on the shoulders, a cord belt, and the long
		# white beard spilling over it all
		_poly([sh - fwd * 3.6 + up * 0.8, sh + fwd * 1.0 + up * 0.8, sh + fwd * 0.2 - up * 1.8, sh - fwd * 3.2 - up * 2.6], _c("tunic2", col, mono))
		var dbc := _c("beard", col, mono)
		var dch := head + Vector2(2.0, 2.4)
		_poly([dch + Vector2(-1.4, -0.6), dch + Vector2(1.6, -0.4), sh.lerp(hip, 0.55) + fwd * (2.6 + bw * 0.4) + Vector2(sin(t * 3.0) * 0.3, 0),
			sh.lerp(hip, 0.62) + fwd * 0.8], dbc)
		_line(dch + Vector2(0.2, 0.4), sh.lerp(hip, 0.5) + fwd * 1.8, dbc.darkened(0.12), 0.5)
	if immortal:
		# bronze scales showing at the open neck, a wide sash, gold bracelets
		var isc := _c("scale", col, mono)
		_poly([sh - fwd * 1.0 + up * 0.4, sh + fwd * 2.6 + up * 0.2, sh + fwd * 1.6 - up * 3.0, sh + fwd * 0.2 - up * 3.0], isc)
		if not mono:
			for i in 3:
				for k in 2:
					draw_rect(Rect2(_tp(sh + fwd * (0.4 + k * 1.0 + (i % 2) * 0.5) - up * (0.2 + i * 1.0)), Vector2(1, 1)), isc.darkened(0.35))
		_line(hip - fwd * (2.8 + bw * 0.6) + up * 1.2, hip + fwd * (2.8 + bw * 0.6) + up * 1.2, _c("trim", col, mono), 1.6)
		for i in 3:
			_circ(sh.lerp(hip, 0.25 + i * 0.25) - fwd * (0.8 + bw * 0.3), 0.6, _c("trim", col, mono))
	if lord:
		# a steel breastplate with a gold crest over the tunic, and the white
		# ermine collar of the cape round the shoulders
		var bpc := _c("plate", col, mono)
		_poly([hip.lerp(sh, 0.3) - fwd * (2.2 + bw * 0.6), hip.lerp(sh, 0.3) + fwd * (2.6 + bw * 0.6), sh + fwd * (2.8 + bw) - up * 0.6,
			sh - fwd * (2.6 + bw) - up * 0.6], bpc)
		_circ(sh.lerp(hip, 0.4) + fwd * 0.6, 1.0, _c("gold", col, mono))
		if not mono:
			_line(sh - fwd * 0.6 - up * 1.0, sh.lerp(hip, 0.6) - fwd * 0.4, bpc.lightened(0.35), 0.5)
		var er := _c("ermine", col, mono)
		_line(sh - fwd * 3.4 + up * 0.4, sh + fwd * 2.2 + up * 0.4, er, 1.8)
		if not mono:
			for i in 3:
				draw_rect(Rect2(_tp(sh + fwd * (-2.6 + i * 1.9) + up * 0.6), Vector2(1, 1)), Color(0.08, 0.06, 0.08, col.a))
	if pharaoh:
		# a broad collar of gold and lapis bands across bare shoulders, gold
		# armbands, and a belt of gold over the white kilt
		var ng2 := _c("gold", col, mono)
		var nl := _c("lapis", col, mono)
		for i in 3:
			var cw := 3.4 + bw - i * 0.3
			var cy := up * (0.4 - i * 1.0)
			_line(sh - fwd * cw + cy, sh + fwd * cw + cy, ng2 if i % 2 == 0 else nl, 1.0)
		_line(hip - fwd * (2.8 + bw * 0.6) + up * 1.0, hip + fwd * (2.8 + bw * 0.6) + up * 1.0, ng2, 1.4)
		_poly([hip + fwd * 0.6 + up * 0.6, hip + fwd * 2.2 + up * 0.6, hip + fwd * 1.8 - up * 4.4, hip + fwd * 0.9 - up * 4.4], ng2)
	if landsknecht:
		# a slashed doublet, yellow showing through the red; the shirt at the
		# open neck; a crossbelt
		var sl2 := _c("tunic2", col, mono)
		for i in 3:
			var q2 := hip.lerp(sh, 0.22 + i * 0.26)
			_line(q2 - fwd * (1.8 + bw * 0.4), q2 - fwd * (0.8 + bw * 0.2) + up * 1.6, sl2, 0.8)
			_line(q2 + fwd * (0.6 + bw * 0.2), q2 + fwd * (1.6 + bw * 0.4) + up * 1.6, sl2, 0.8)
		_line(sh - fwd * 2.2 - up * 0.4, sh + fwd * 2.6 - up * 0.4, _c("shirt", col, mono), 1.1)
		_line(sh - fwd * (2.8 + bw), hip + fwd * (2.6 + bw * 0.6) + up * 1.2, _c("belt", col, mono), 0.9)
	if adventurer:
		# a khaki field shirt with a breast pocket, a satchel strap across the
		# chest to the bag at the hip, a green neckerchief
		var ab := _c("belt", col, mono)
		_line(sh + fwd * (2.4 + bw), hip - fwd * (2.6 + bw * 0.6) + up * 0.6, ab, 0.9)
		var bag := hip - fwd * (3.4 + bw * 0.6) - up * 0.6
		_poly([bag + Vector2(-1.8, -1.6), bag + Vector2(1.6, -1.6), bag + Vector2(1.8, 1.8), bag + Vector2(-2.0, 1.8)], ab)
		_line(bag + Vector2(-1.8, -0.8), bag + Vector2(1.6, -0.8), ab.darkened(0.25), 0.5)
		var pk := sh.lerp(hip, 0.3) + fwd * (1.2 + bw * 0.4)
		_line(pk - up * 0.6, pk + fwd * 1.0 - up * 0.6, _c("tunic2", col, mono), 0.6)
		_poly([sh - fwd * 1.4 + up * 0.4, sh + fwd * 2.4 + up * 0.2, sh + fwd * 0.8 - up * 1.8], _c("scarf", col, mono))
	if martial:
		# the crossed collar of the gi, a black sash knotted at the side, its ends flying
		var gc5 := _c("tunic2", col, mono)
		_line(sh - fwd * 1.8 + up * 0.2, sh.lerp(hip, 0.55) + fwd * 1.6, gc5, 0.8)
		_line(sh + fwd * 2.4 + up * 0.2, sh.lerp(hip, 0.45) - fwd * 0.4, gc5, 0.7)
		var sc7 := _c("belt", col, mono)
		_line(hip - fwd * (2.9 + bw * 0.6) + up * 1.2, hip + fwd * (2.9 + bw * 0.6) + up * 1.2, sc7, 1.8)
		var kn := hip - fwd * 2.4 + up * 1.2
		_line(kn, kn + Vector2(-3.0 - hf * 0.6, 3.6 + sin(t * 6.0) * 0.6), sc7, 0.9)
		_line(kn, kn + Vector2(-4.2 - hf * 0.8, 2.4 + sin(t * 6.0 + 1.0) * 0.6), sc7, 0.8)
	if bayonet:
		# white crossbelts over the red coat, a brass plate where they cross
		var wb := _c("cross", col, mono)
		_line(sh - fwd * (2.6 + bw * 0.8), hip + fwd * (2.6 + bw * 0.6) + up * 1.4, wb, 0.9)
		_line(sh + fwd * (2.8 + bw * 0.9), hip - fwd * (2.4 + bw * 0.6) + up * 1.4, wb, 0.9)
		_circ(sh.lerp(hip, 0.5) + fwd * 0.2, 0.7, _c("gold", col, mono))
		_line(sh - fwd * 2.4 + up * 0.4, sh + fwd * 3.0 + up * 0.4, _c("band", col, mono), 0.9)  # collar facing
	if gunslinger:
		# a vest over the shirt, the gunbelt slung low with a holster on each hip
		var vc := _c("vest", col, mono)
		_poly([sh - fwd * (2.8 + bw * 0.9), sh - fwd * 0.6, hip - fwd * 0.4 + up * 1.0, hip - fwd * (2.6 + bw * 0.6) + up * 1.0], vc)
		_poly([sh + fwd * 1.6, sh + fwd * (3.0 + bw), hip + fwd * (2.8 + bw * 0.6) + up * 1.0, hip + fwd * 1.4 + up * 1.0], vc)
		var gb := _c("belt", col, mono)
		_line(hip - fwd * (3.0 + bw * 0.6) + up * 0.4, hip + fwd * (3.0 + bw * 0.6) - up * 0.4, gb, 1.4)
		_circ(hip + fwd * 0.4, 0.6, _c("gold", col, mono))
		var hl := hip + fwd * 1.8 - up * 1.6
		_poly([hl + Vector2(-1.0, -0.6), hl + Vector2(1.4, -0.6), hl + Vector2(1.0, 3.6), hl + Vector2(-0.6, 3.6)], gb.darkened(0.2))
		if p.get("holster", false):
			_line(hl + Vector2(0.2, -0.6), hl + Vector2(-1.4, -2.4), _c("grip", col, mono), 1.1)
		# the bandana knotted at the throat
		_poly([sh - fwd * 1.6 + up * 0.6, sh + fwd * 2.6 + up * 0.4, sh + fwd * 1.0 - up * 1.6], _c("band", col, mono))
		if cowboy:
			# a tin star pinned on the vest
			var sp2 := sh.lerp(hip, 0.38) - fwd * (1.6 + bw * 0.6)
			_circ(sp2, 1.0, _c("gold", col, mono))
			if not mono:
				draw_rect(Rect2(_tp(sp2 + Vector2(-0.5, -0.5)), Vector2(1, 1)), Color(1, 1, 0.85, col.a))
	if artificer:
		# a leather harness crossing the shirt, a brass gear brooch, and a
		# tool belt with a wrench
		var hn := _c("belt", col, mono)
		_line(sh - fwd * (2.4 + bw * 0.6), hip + fwd * (2.6 + bw * 0.5) + up * 1.0, hn, 0.9)
		_line(sh + fwd * (2.4 + bw * 0.6), hip - fwd * (2.2 + bw * 0.5) + up * 1.0, hn, 0.9)
		var gb := hip.lerp(sh, 0.55) + fwd * 0.2
		_circ(gb, 1.2, _c("gold", col, mono))
		_circ(gb, 0.5, _c("belt", col, mono))
		_line(hip + fwd * 1.0 - up * 0.4, hip + fwd * 1.6 - up * 3.4, _c("barrel", col, mono), 0.8)
	if crossbow and not artificer and not witchhunter:
		# a quilted jack: rows of stitching down the padded coat, a bolt quiver at the hip
		var qc := _c("tunic2", col, mono)
		for i in 3:
			var jq := hip.lerp(sh, 0.2 + i * 0.28)
			_line(jq - fwd * (2.2 + bw * 0.5), jq + fwd * (2.6 + bw * 0.6), qc, 0.5)
		var qv := hip - fwd * 3.6 + up * 1.0
		_poly([qv + Vector2(-1.4, 0), qv + Vector2(1.4, 0), qv + Vector2(1.2, 5.0), qv + Vector2(-1.2, 5.0)], _c("belt", col, mono))
		for i in 3:
			_line(qv + Vector2(-0.8 + i * 0.8, 0), qv + Vector2(-1.0 + i * 0.8, -2.4), _c("blade", col, mono), 0.5)
	if lizard or kobold or lizfolk:
		# pale scaled belly plates down the front, a leather strap across the chest
		var bl := _c("belly", col, mono)
		for i in 3:
			var bq := hip.lerp(sh, 0.18 + i * 0.27) + fwd * (1.8 + bw * 0.5)
			_line(bq - up * 0.9, bq + up * 0.9, bl, 1.8)
		_line(sh - fwd * (2.6 + bw * 0.8), hip + fwd * (2.6 + bw * 0.6) + up * 1.5, _c("belt", col, mono), 1.0)
		if not mono:
			_circ(sh.lerp(hip, 0.5) + fwd * 0.2, 0.7, _c("gold", col, mono))
	if birdmount:
		# a long scarf streaming back in the wind, and a quill tucked in the hair
		var scf := _c("band", col, mono)
		var sw2 := sin(t * 9.0) * 0.8
		var s0 := sh + up * 0.8 - fwd * 1.2
		var s1 := s0 - fwd * (3.5 + hf * 0.6) + Vector2(0, 1.6 + sw2 * 0.5)
		var s2 := s1 - fwd * (3.5 + hf * 0.7) + Vector2(0, 1.4 - sw2)
		var s3 := s2 - fwd * (2.5 + hf * 0.5) + Vector2(0, 2.0 + sw2)
		_line(s0, s1, scf, 1.4)
		_line(s1, s2, scf, 1.1)
		_line(s2, s3, scf, 0.8)
		_line(head - fwd * 1.0 - up * 1.0, head - fwd * (6.0 + hf * 0.5) + up * 4.5, _c("mane", col, mono), 0.9)
	if bearmount:
		# a shaggy bear-fur mantle over the shoulders
		_circ(sh - fwd * 0.8 + up * 0.5, 3.2, _c("pelt", col, mono))
		_circ(sh - fwd * 2.6 - up * 1.4, 2.2, _c("pelt", col, mono))
	if goblin:
		# a frayed rope belt
		_line(hip - fwd * (2.8 + bw * 0.6) + up * 1.2, hip + fwd * (2.8 + bw * 0.6) + up * 1.2, _c("rope", col, mono), 0.9)
	if merchant:
		# a fur collar, a heavy gold chain over the doublet, and a fat purse
		# hanging from the belt
		var gc2 := _c("gold", col, mono)
		var c0 := sh - fwd * (1.8 + bw * 0.6) - up * 0.4
		var c1 := hip.lerp(sh, 0.5) + fwd * (1.6 + bw * 0.6)
		var c2 := sh + fwd * (2.6 + bw * 0.8) - up * 0.4
		_line(c0, c1, gc2, 0.6)
		_line(c1, c2, gc2, 0.6)
		_circ(c1, 0.9, gc2)
		_circ(sh - fwd * 0.6 + up * 0.6, 2.4, _c("fur", col, mono))
		var pu := hip + fwd * (2.2 + bw * 0.5) - up * 1.6
		_circ(pu, 1.8, _c("purse", col, mono))
		_line(pu + up * 1.4, pu + up * 2.6, _c("purse", col, mono).darkened(0.3), 0.6)
		if not mono:
			draw_rect(Rect2(_tp(pu + Vector2(0.4, -0.4)), Vector2(1, 1)), Color(1, 0.9, 0.4, col.a))
	if miko:
		# the white haori's wide sleeve hanging from the shoulder, red-lined
		# collar crossing at the chest
		var wsl := _c("tunic", col, mono)
		_poly_safe([sh - fwd * 1.6 + up * 0.6, sh + fwd * 1.4 + up * 0.2, sh + fwd * 1.0 - up * 6.6, sh - fwd * 2.8 - up * 5.4], wsl)
		_line(sh - fwd * 2.8 - up * 5.4, sh + fwd * 1.0 - up * 6.6, _c("tunic2", col, mono), 0.5)
		_line(sh + fwd * (1.8 + bw * 0.6) + up * 0.4, hip.lerp(sh, 0.45) + fwd * (0.6 + bw * 0.3), _c("band", col, mono), 0.7)
		_line(sh - fwd * (0.6) + up * 0.6, hip.lerp(sh, 0.45) + fwd * (0.6 + bw * 0.3), _c("band", col, mono), 0.7)
	if plaguedoc:
		# a leather belt hung with little glass vials
		var vc3 := [Color("#6ac84a"), Color("#c83a3a"), Color("#4a8ac8")]
		for i in 3:
			var vq := hip + fwd * (-1.6 + i * 1.6) + up * 0.4
			_poly([vq + Vector2(-0.5, 0), vq + Vector2(0.5, 0), vq + Vector2(0.5, 1.8), vq + Vector2(-0.5, 1.8)], col if mono else Color(vc3[i], col.a))
	if witchhunter:
		# a bandolier of silver-headed bolts across the chest, a vial of holy
		# water at the hip
		var bnd := _c("belt", col, mono)
		var b0 := sh + fwd * (2.4 + bw * 0.7) + up * 0.4
		var b1 := hip - fwd * (2.4 + bw * 0.6) + up * 1.0
		_line(b0, b1, bnd, 1.0)
		for i in 4:
			var bq2 := b0.lerp(b1, 0.15 + i * 0.2)
			_line(bq2, bq2 + up * 1.4 + fwd * 0.3, _c("band", col, mono), 0.5)
		_circ(hip + fwd * (2.2 + bw * 0.5) + up * 0.2, 0.8, _c("vial", col, mono))
	if ringmaster:
		# the tails of the coat, a white shirt-front with a black bow tie,
		# and gold frogging across the red coat
		_poly_safe([hip - fwd * (2.4 + bw * 0.6), hip - fwd * 0.8, hip + Vector2(-3.6 - cf, 7.0), hip + Vector2(-6.0 - cf, 6.0)], _c("tunic2", col, mono))
		_poly([sh + fwd * (0.8 + bw * 0.3) + up * 0.4, sh + fwd * (2.8 + bw * 0.8) + up * 0.4,
			hip.lerp(sh, 0.45) + fwd * (2.6 + bw * 0.6), hip.lerp(sh, 0.45) + fwd * (1.0 + bw * 0.4)], _c("collar", col, mono))
		var bt := sh + fwd * (1.9 + bw * 0.55) - up * 0.2
		_poly([bt, bt + Vector2(-1.1, -0.7), bt + Vector2(-1.1, 0.7)], _c("boots", col, mono))
		_poly([bt, bt + Vector2(1.1, -0.7), bt + Vector2(1.1, 0.7)], _c("boots", col, mono))
		for i in 3:
			var fq := hip.lerp(sh, 0.2 + i * 0.18)
			_line(fq - fwd * (1.6 + bw * 0.4), fq + fwd * (1.0 + bw * 0.3), _c("gold", col, mono), 0.5)
	if deepcaller:
		# strands of dripping kelp hanging from the shoulders, and an amulet
		# of black coral glowing with a sickly light
		var kc := _c("kelp", col, mono)
		var ksw := sin(t * 2.5) * 0.6
		for i in 3:
			var k0 := sh - fwd * (1.4 + i * 1.0) + up * 0.4
			_line(k0, k0 - up * (4.0 + i) + Vector2(-0.6 + ksw, 0), kc, 0.8)
			_line(k0 - up * (4.0 + i) + Vector2(-0.6 + ksw, 0), k0 - up * (7.0 + i * 1.4) + Vector2(0.4 - ksw, 0), kc, 0.6)
		var am := hip.lerp(sh, 0.7) + fwd * (1.8 + bw * 0.5)
		_line(sh - fwd * 0.6 + up * 0.6, am, _c("belt", col, mono), 0.5)
		_circ(am, 1.0, _c("lure", col, mono))
	if kunoichi:
		# a wide red obi knotted at the back, its tails fluttering, and the
		# kimono collar crossing at the chest
		var ob := _c("belt", col, mono)
		_poly([hip - fwd * (2.8 + bw * 0.6) + up * 0.4, hip + fwd * (2.8 + bw * 0.6) + up * 0.4,
			hip + fwd * (2.9 + bw * 0.7) + up * 2.6, hip - fwd * (2.9 + bw * 0.7) + up * 2.6], ob)
		var osw := sin(t * 7.0) * 0.8
		_line(hip - fwd * 3.0 + up * 1.6, hip - fwd * (7.0 + hf * 0.4) + up * (0.4 + osw), ob, 1.0)
		_line(hip - fwd * 3.0 + up * 1.2, hip - fwd * (6.0 + hf * 0.4) + up * (-1.4 - osw), ob, 0.9)
		_line(sh + fwd * (2.4 + bw * 0.7), hip.lerp(sh, 0.4) + fwd * (0.6 + bw * 0.3), _c("tunic2", col, mono), 0.6)
	if sohei:
		# a brown monk's stole across the chest over the black robe, and a
		# string of big wooden prayer beads
		var ks := _c("kesa", col, mono)
		_poly_safe([sh - fwd * (2.8 + bw * 0.8), sh - fwd * (1.2 + bw * 0.4), hip + fwd * (2.8 + bw * 0.6) + up * 1.0,
			hip + fwd * (1.0 + bw * 0.4) + up * 0.4], ks)
		_line(sh + fwd * (2.6 + bw * 0.8) + up * 0.4, hip.lerp(sh, 0.45) + fwd * (0.8 + bw * 0.3), _c("tunic2", col, mono), 0.8)
		_line(sh - fwd * 0.4 + up * 0.6, hip.lerp(sh, 0.45) + fwd * (0.8 + bw * 0.3), _c("tunic2", col, mono), 0.8)
		var bdc3 := _c("bead", col, mono)
		for i in 7:
			var u := float(i) / 6.0
			var bq := (sh - fwd * (1.6 + bw * 0.5) + up * 0.4).lerp(sh + fwd * (2.6 + bw * 0.7) + up * 0.2, u) - up * sin(u * PI) * 3.2
			_circ(bq, 0.65, bdc3)
	if mistress:
		# a fitted riding jacket: two rows of gold buttons, a white lace jabot
		# at the throat, and a stiff high collar standing behind the neck
		var gbc := _c("gold", col, mono)
		for i in 3:
			var bq := hip.lerp(sh, 0.2 + i * 0.25)
			_circ(bq + fwd * (0.4 + bw * 0.3), 0.45, gbc)
			_circ(bq + fwd * (1.9 + bw * 0.6), 0.45, gbc)
		_poly_safe([sh - fwd * 1.6 + up * 0.2, sh + fwd * 0.4 + up * 0.4, sh + fwd * 0.2 + up * 3.6, sh - fwd * 2.0 + up * 3.2], _c("tunic", col, mono))
		var jb := _c("collar", col, mono)
		_poly_safe([sh + fwd * (1.0 + bw * 0.3) + up * 0.8, sh + fwd * (2.8 + bw * 0.6) + up * 0.6,
			sh + fwd * (2.2 + bw * 0.5) - up * 2.6, sh + fwd * (1.2 + bw * 0.3) - up * 2.0], jb)
	if gnome:
		# the great white beard spills down over the chest to the belt
		var gbd := _c("beard", col, mono)
		var gsw := sin(t * 2.5) * 0.3
		_poly_safe([head + fwd * 0.2 + up * -1.0, head + fwd * 4.2 - up * 0.6, sh + fwd * (3.0 + bw * 0.4) - up * 3.6 + Vector2(gsw, 0),
			sh + fwd * (1.4 + bw * 0.3) - up * 6.4 + Vector2(gsw, 0), sh - fwd * 0.6 - up * 1.4], gbd)
		_line(hip - fwd * (2.6 + bw * 0.6) + up * 1.2, hip + fwd * (2.6 + bw * 0.6) + up * 1.2, _c("belt", col, mono), 1.2)
		if not mono:
			draw_rect(Rect2(_tp(hip + fwd * (0.4 + bw * 0.2) + up * 1.2), Vector2(1, 1)), _c("gold", col, mono))
	if zulu:
		# a kilt of hanging fur strips, white cow-tail fringes tied below the
		# knees, and strings of beads across the chest
		var fz := _c("fur", col, mono)
		var fz2 := _c("fur2", col, mono)
		for i in 6:
			var u := (i + 0.5) / 6.0
			var q := hip + fwd * lerpf(-3.0 - bw * 0.6, 3.0 + bw * 0.6, u) + up * 0.8
			_line(q, q + Vector2(-cf * 0.2 + (u - 0.5) * 0.8, 4.4 + (i % 2) * 0.8), fz if i % 2 == 0 else fz2, 1.3)
		var tlc := _c("tail", col, mono)
		for kq in [fk, bk]:
			var kv: Vector2 = kq
			_line(kv + Vector2(-0.8, 0.8), kv + Vector2(-1.4 - cf * 0.15, 4.2), tlc, 1.2)
			_line(kv + Vector2(0.6, 0.8), kv + Vector2(0.4 - cf * 0.15, 4.0), tlc, 1.1)
		var bdc2 := _c("bead", col, mono)
		_line(sh - fwd * (1.2 + bw * 0.5) + up * 0.6, hip.lerp(sh, 0.7) + fwd * (1.8 + bw * 0.5), bdc2, 0.7)
		_line(hip.lerp(sh, 0.7) + fwd * (1.8 + bw * 0.5), sh + fwd * (2.2 + bw * 0.7) + up * 0.6, bdc2, 0.7)
		_line(sh - fwd * (0.4 + bw * 0.4) + up * 0.8, sh + fwd * (2.0 + bw * 0.6) + up * 0.4, _c("bead2", col, mono), 0.7)
	if elder:
		# a rope belt and a long white beard hanging down the chest
		var bdc := _c("beard", col, mono)
		var bsw := sin(t * 2.0) * 0.4
		_poly_safe([head + fwd * 0.6 + up * -1.6, head + fwd * 3.8 - up * 1.6, sh + fwd * (2.6 + bw * 0.4) - up * 4.0 + Vector2(bsw, 0),
			sh + fwd * (1.2 + bw * 0.2) - up * 5.6 + Vector2(bsw, 0), sh - fwd * 0.4 - up * 1.0], bdc)
	if inquisitor:
		var stc := _c("stole", col, mono)
		_poly([sh + fwd * (1.0 + bw * 0.4), sh + fwd * (2.6 + bw * 0.8), hip + fwd * (2.6 + bw * 0.5) - up * 3.0,
			hip + fwd * (1.0 + bw * 0.3) - up * 3.0], stc)
		var sg := hip.lerp(sh, 0.55) + fwd * (1.8 + bw * 0.6)
		_circ(sg, 0.9, _c("gold", col, mono))
		_line(sg - up * 1.6, sg + up * 1.6, _c("gold", col, mono), 0.4)
		_line(sg - fwd * 1.2, sg + fwd * 1.2, _c("gold", col, mono), 0.4)
		var bd := sh + up * 0.6 + fwd * 1.8
		_poly([bd, bd + fwd * 1.4, bd + fwd * 1.0 - up * 2.4, bd + fwd * 0.2 - up * 2.4], _c("collar", col, mono))
	if wolfmount:
		# a shaggy wolf-fur mantle over the shoulders
		_circ(sh - fwd * 0.8 + up * 0.4, 3.0, _c("fur", col, mono))
		_circ(sh - fwd * 2.8 - up * 1.2, 2.0, _c("fur", col, mono))
	if bard:
		# a slashed doublet showing the gold lining, a puffed two-tone sleeve,
		# and the lute's strap across the chest
		var sl := _c("tunic2", col, mono)
		for i in 3:
			var q := hip.lerp(sh, 0.25 + i * 0.25) + fwd * (1.0 + bw * 0.5)
			_line(q - up * 0.9, q + up * 0.9, sl, 0.7)
		_circ(sh - fwd * 0.5 - up * 0.3, 2.0, _c("tunic", col, mono))
		_line(sh - fwd * 1.4 - up * 0.8, sh + fwd * 0.4 - up * 0.8, sl, 0.7)
		_line(sh - fwd * 2.6 + up * 0.6, hip + fwd * 3.2 + up * 1.0, _c("belt", col, mono), 0.8)
	if magigirl:
		# a sailor collar, a puffed sleeve, a bow on the chest with a heart
		# brooch, and a big bow at the back of the waist, its tails streaming
		var fr := _c("frill", col, mono)
		var bwc := _c("bow", col, mono)
		var sw4 := sin(t * 6.0) * 0.7
		var bb := hip + up * 1.4 - fwd * (2.8 + bw * 0.6)
		_line(bb, bb - fwd * (5.5 + hf) - up * (5.0 - sw4), bwc, 0.9)
		_line(bb, bb - fwd * (3.5 + hf * 0.7) - up * (6.5 + sw4), bwc, 0.9)
		_poly_safe([bb, bb - fwd * 3.6 + up * 2.4, bb - fwd * 3.8 - up * 0.2], bwc)
		_poly_safe([bb, bb - fwd * 3.2 - up * 2.2, bb - fwd * 1.4 - up * 2.8], bwc.darkened(0.15))
		_line(sh - fwd * 3.2 + up * 0.2, sh + fwd * 1.6 + up * 0.2, fr, 1.3)
		_circ(sh - fwd * 0.6 - up * 0.4, 1.9, fr)
		var bp := sh - up * 2.2 + fwd * (2.4 + bw * 0.7)
		_poly_safe([bp, bp + up * 1.9 + fwd * 0.2, bp + up * 1.4 + fwd * 1.6], bwc)
		_poly_safe([bp, bp - up * 1.9 + fwd * 0.2, bp - up * 1.4 + fwd * 1.6], bwc)
		_line(bp, bp - up * 3.8 + fwd * 0.8, bwc, 0.6)
		_circ(bp + fwd * 0.4, 0.9, _c("gem", col, mono))
	if nightlady:
		# a black corset laced in crimson over the bodice, a feather boa round
		# the shoulders, its ends trailing; a velvet choker
		var cs := _c("corset", col, mono)
		var cw0 := hip + up * 0.6
		var cw1 := hip.lerp(sh, 0.62)
		_poly_safe([cw0 - fwd * (2.5 + bw * 0.6), cw0 + fwd * (2.5 + bw * 0.6), cw1 + fwd * (3.0 + bw * 0.9),
			cw1 + fwd * 0.4 + up * 0.6, cw1 - fwd * (2.6 + bw * 0.8)], cs)
		var lc := _c("lacing", col, mono)
		for i in 3:
			var la := cw0.lerp(cw1, (i + 0.5) / 3.0) + fwd * 1.6
			_line(la - fwd * 0.8 - up * 0.6, la + fwd * 0.8 + up * 0.6, lc, 0.5)
			_line(la - fwd * 0.8 + up * 0.6, la + fwd * 0.8 - up * 0.6, lc, 0.5)
		var bo := _c("boa", col, mono)
		var bsw := sin(t * 4.0) * 0.8
		for i in 5:
			var u2 := float(i) / 4.0
			_circ((sh - fwd * 3.0 + up * 0.4).lerp(sh + fwd * 3.0 + up * 0.6, u2), 1.25, bo)
		for i in 4:
			_circ(sh - fwd * (3.4 + i * 1.3 + hf * 0.15 * i) + Vector2(0, 1.2 + i * 1.6 + bsw * i * 0.3), 1.15 - i * 0.12, bo)
		_line(head + Vector2(-1.4, 3.2), head + Vector2(1.6, 3.0), _c("corset", col, mono), 0.8)
		if not mono:
			_circ(head + Vector2(1.4, 3.4), 0.45, _c("lacing", col, mono))
	if musketeer:
		# the tabard: blue, hanging past the belt, a white cross on the front
		var tb2 := _c("tabard", col, mono)
		var cx2 := _c("cross", col, mono)
		_poly_safe([sh - fwd * (2.4 + bw * 0.6) + up * 0.3, sh + fwd * (2.8 + bw), hip + fwd * (2.8 + bw * 0.6) - up * 4.0,
			hip - fwd * (2.2 + bw * 0.5) - up * 4.5], tb2)
		var cc3 := sh.lerp(hip, 0.45) + fwd * 0.4
		_line(cc3 + up * 3.2, cc3 - up * 3.6, cx2, 1.0)
		_line(cc3 - fwd * 2.2 + up * 0.6, cc3 + fwd * 2.4 + up * 0.6, cx2, 1.0)
	if janissary:
		# a wide sash wound round the waist
		_line(hip - fwd * (3.0 + bw * 0.6) + up * 1.4, hip + fwd * (3.0 + bw * 0.6) + up * 1.4, _c("belt", col, mono), 2.4)
		_line(hip - fwd * 1.5 + up * 1.2, hip - fwd * 3.2 + Vector2(-0.6 - hf * 0.2, 5.5), _c("belt", col, mono), 1.1)
	if pirate:
		# sailor's stripes across the shirt
		for i in 3:
			var sp2 := hip.lerp(sh, 0.3 + i * 0.25)
			var sw6 := 2.7 + bw * 0.6 + i * 0.12
			_line(sp2 - fwd * sw6, sp2 + fwd * sw6, _c("tunic2", col, mono), 0.9)
	if jester:
		# motley: the front half of the doublet in gold, then a white ruff
		_poly([hip, hip + fwd * (2.6 + bw * 0.6), sh + fwd * (3.0 + bw), sh], _c("tunic2", col, mono))
		_circ(sh.lerp(hip, 0.55) + fwd * 1.3, 0.7, _c("gold", col, mono))
		for i in 5:
			_circ(sh + up * 0.6 + Vector2.from_angle(lean + PI * (0.1 + i * 0.2)) * Vector2(3.2, 1.2), 1.2, _c("ruff", col, mono))
	if samurai:
		# white under-collar crossing the kimono front
		_line(sh + fwd * 0.4 + up * 0.4, sh.lerp(hip, 0.45) + fwd * 2.2, _c("collar", col, mono), 1.0)
	if mitre:
		# stole hanging down the front of the robe
		_line(sh + fwd * 1.8, hip + fwd * 2.2 + Vector2(0, 7.0), _c("gold", col, mono), 1.2)
	if armored:
		# pauldron, then the tower shield on the far arm, in front of the body
		_circ(sh + fwd * 0.3, 3.2, _c("helm", col, mono))
	if armored and not weapon_type in ["bow", "tome"]:
		var sc := back_hand
		var sv := up * 7.0
		var sx := fwd * 4.2
		_poly([sc - sx + sv, sc + sx + sv, sc + sx - sv * 0.6, sc - sv * 1.05, sc - sx - sv * 0.6], _c("gold", col, mono))
		_poly([sc - sx * 0.75 + sv * 0.85, sc + sx * 0.75 + sv * 0.85, sc + sx * 0.75 - sv * 0.5,
			sc - sv * 0.88, sc - sx * 0.75 - sv * 0.5], _c("shield", col, mono))
		_line(sc + sv * 0.55, sc - sv * 0.55, _c("gold", col, mono), 1.0)
		_line(sc - sx * 0.45 + sv * 0.15, sc + sx * 0.45 + sv * 0.15, _c("gold", col, mono), 1.0)
	if brigand:
		# a ragged fur pelt slung over the shoulders
		_circ(sh - fwd * 1.2 + up * 0.4, 3.4, _c("fur", col, mono))
		_circ(sh + fwd * 1.4 + up * 0.2, 2.4, _c("fur", col, mono))
	if corsair:
		# red sash knotted at the hip, its ends swinging
		var sw2 := sin(t * 4.0) * 0.8
		_line(hip - fwd * 1.0 + up, hip - fwd * 3.5 + Vector2(-1.0 - hf * 0.3, 5.0 + sw2), _c("sash", col, mono), 1.4)
		_line(hip - fwd * 0.5 + up, hip - fwd * 2.0 + Vector2(-0.5 - hf * 0.2, 6.5 - sw2), _c("sash", col, mono), 1.1)
	if gladiator:
		# wide bronze belt, a leather strap over the shoulder, then the small
		# round parma: bronze rim, painted face, boss
		_line(hip - fwd * (3.0 + bw * 0.6) + up * 1.2, hip + fwd * (3.0 + bw * 0.6) + up * 1.2, _c("helm", col, mono), 2.4)
		_line(sh - fwd * 2.4, hip + fwd * 2.2 + up * 2.0, _c("strap", col, mono), 0.9)
		var gc := back_hand
		_circ(gc, 4.9, _c("helm", col, mono))
		_circ(gc, 4.0, _c("shield", col, mono))
		_circ(gc, 1.6, _c("gold", col, mono))
		_circ(gc + Vector2(-0.4, -0.4), 0.6, _c("blade_hi", col, mono))
	if centauress and weapon_type == "sword":
		# a small steel buckler with a raised boss, punched out at the foe
		var bk3 := back_hand + fwd * 0.6
		_circ(bk3, 3.4, _c("rim", col, mono))
		_circ(bk3, 2.7, _c("shield", col, mono))
		_circ(bk3, 1.1, _c("rim", col, mono))
		if not mono:
			_circ(bk3 + Vector2(-0.4, -0.4), 0.5, _c("blade_hi", col, mono))
			_line(bk3 + Vector2(-2.0, -1.4), bk3 + Vector2(-0.8, -2.4), Color(1, 1, 1, 0.4 * col.a), 0.5)
	if eaglewarrior or jaguar:
		# the chimalli: a round shield of woven reed faced with a stepped
		# design, a fringe of feathers hanging from its lower rim
		var ecc := back_hand + fwd * 0.4
		var ef3 := _c("feather", col, mono)
		var efs := sin(t * 2.6) * 0.4
		for k in 5:
			var fb := ecc + Vector2(-2.8 + k * 1.4, 3.0)
			_poly([fb + Vector2(-0.6, 0), fb + Vector2(0.6, 0), fb + Vector2(0.2 + efs, 4.0), fb + Vector2(-0.4 + efs, 4.2)], ef3 if k % 2 == 0 else _c("feather2", col, mono))
		_circ(ecc, 4.4, _c("rim", col, mono))
		_circ(ecc, 3.7, _c("shield", col, mono))
		if not mono:
			var sdc := _c("rim", col, mono)
			_line(ecc + Vector2(-2.6, 0.6), ecc + Vector2(-0.8, 0.6), sdc, 0.8)
			_line(ecc + Vector2(-0.8, 0.6), ecc + Vector2(-0.8, -1.0), sdc, 0.8)
			_line(ecc + Vector2(-0.8, -1.0), ecc + Vector2(1.0, -1.0), sdc, 0.8)
			_line(ecc + Vector2(1.0, -1.0), ecc + Vector2(1.0, 0.6), sdc, 0.8)
			_line(ecc + Vector2(1.0, 0.6), ecc + Vector2(2.6, 0.6), sdc, 0.8)
	if alchemist and not p.get("noflask", false):
		# a round-bottomed flask in the free hand, bubbling green
		var afk := back_hand + Vector2(0.4, -0.6)
		var afg := _c("glass", col, mono)
		_line(afk + Vector2(0, -1.0), afk + Vector2(0, -3.0), afg, 0.9)
		_circ(afk + Vector2(0, 0.6), 1.8, afg)
		if not mono:
			_circ(afk + Vector2(0, 1.0), 1.3, Color(0.48, 0.94, 0.38, col.a))
			_circ(afk + Vector2(-0.6, 0.0), 0.35, Color(1, 1, 1, 0.7 * col.a))
			var abph := fmod(t * 1.5, 1.0)
			_circ(afk + Vector2(sin(t * 5.0) * 0.4, -3.4 - abph * 3.0), 0.4, Color(0.6, 1.0, 0.5, (1.0 - abph) * 0.8 * col.a))
		_circ(back_hand, 1.0, _c("skin", col, mono))
	if mermaid:
		# a great scallop shell for a shield: fluted rim, ribs fanning from
		# the hinge, a pearl set at the hinge
		var mc2 := back_hand + fwd * 0.4
		var shl := _c("shield", col, mono)
		var hinge2 := mc2 + Vector2(0, 5.2)
		var edge := []
		for i in 9:
			edge.append(mc2 + Vector2.from_angle(deg_to_rad(-172.0 + i * 20.5)) * (6.8 if i % 2 == 0 else 6.1) + Vector2(0, 0.2))
		_poly_safe([hinge2 + Vector2(-1.6, 0.4)] + edge + [hinge2 + Vector2(1.6, 0.4)], shl)
		if not mono:
			var rb := shl.darkened(0.22)
			for i in range(0, 9, 2):
				_line(hinge2, Vector2(edge[i]).lerp(hinge2, 0.12), rb, 0.45)
			_line(Vector2(edge[1]).lerp(hinge2, 0.4), Vector2(edge[3]).lerp(hinge2, 0.5), Color(1, 1, 1, 0.35 * col.a), 0.5)
			_circ(hinge2, 0.9, Color(0.96, 0.94, 0.9, col.a))
	if hoplite:
		# the aspis: a great dished shield faced in bronze, a thick rim, and a
		# painted device; it covers the hoplite from chin to knee
		var ac := back_hand + fwd * 0.4
		_circ(ac, 6.4, _c("rim", col, mono))
		_circ(ac, 5.5, _c("shield", col, mono))
		var dv := _c("device", col, mono)
		var u2 := Vector2(0, -1)
		_line(ac + u2 * 3.2, ac - u2 * 2.6 - Vector2(2.2, 0), dv, 1.2)
		_line(ac + u2 * 3.2, ac - u2 * 2.6 + Vector2(2.2, 0), dv, 1.2)
		if not mono:
			_line(ac + Vector2(-3.8, -3.0), ac + Vector2(-1.4, -4.8), Color(1, 1, 1, 0.45 * col.a), 0.6)
	if matador or mamluk or rajput:
		_batch7_shield(back_hand, sh, hip, fwd, up, p, col, mono)
	if centurion:
		_scutum(back_hand, fwd, up, col, mono)
	if vamphunter or lionman or urumi:
		_batch8_off(back_hand, sh, fwd, up, p, col, mono)
	if onmyoji or faceless:
		_batch9_off(back_hand, sh, fwd, up, p, col, mono)
	if nun and not p.get("pray", false) and not p.get("noweapon", false):
		var od := Vector2(-fwd.x, 0.45).normalized() if p.get("spread", false) else sw_d.rotated(0.5)
		_dagger(back_hand, od, Vector2(-od.y, od.x), col, mono, 0)
	if plainsrider:
		_hide_shield(back_hand, col, mono)
	if berserker:
		# the second axe, held like the first but a little behind it
		_axe(back_hand, sw_d.rotated(-0.35), Vector2(-sw_d.rotated(-0.35).y, sw_d.rotated(-0.35).x), col, mono, int(p.get("echo", 0)))
	if valkyrie:
		# a breastplate over the tunic, gold-rimmed
		var bp := hip.lerp(sh, 0.4)
		_poly([sh - fwd * (2.2 + bw * 0.6), sh + fwd * (3.2 + bw), bp + fwd * (3.0 + bw * 0.8), bp - fwd * (1.8 + bw * 0.5)], _c("plate", col, mono))
		_line(bp - fwd * (1.8 + bw * 0.5), bp + fwd * (3.0 + bw * 0.8), _c("gold", col, mono), 0.7)
		_line(sh + up * 0.2 - fwd * 1.0, sh + up * 0.2 + fwd * 2.6, _c("gold", col, mono), 0.6)
	if shamshir:
		# a round shield: brass rim, painted face with a star of brass rays, boss
		var rc2 := back_hand
		_circ(rc2, 5.4, _c("gold", col, mono))
		_circ(rc2, 4.6, _c("shield", col, mono))
		for i in 8:
			_line(rc2 + Vector2.from_angle(i * TAU / 8.0) * 1.6, rc2 + Vector2.from_angle(i * TAU / 8.0) * 4.2, _c("shield2", col, mono), 0.6)
		_circ(rc2, 1.6, _c("gold", col, mono))
		_circ(rc2 + Vector2(-0.4, -0.4), 0.6, _c("blade_hi", col, mono))
	if viking:
		# fur collar, then the round shield: iron rim, painted boards, iron boss
		_circ(sh - fwd * 0.8 + up * 0.5, 3.0, _c("fur", col, mono))
		var rc := back_hand
		_circ(rc, 6.4, _c("rim", col, mono))
		_circ(rc, 5.5, _c("shield", col, mono))
		var q := Vector2(3.9, 3.9).rotated(_rot)
		_line(rc - q, rc + q, _c("shield2", col, mono), 2.2)
		_line(rc - Vector2(-q.y, q.x), rc + Vector2(-q.y, q.x), _c("shield2", col, mono), 2.2)
		_circ(rc, 1.8, _c("helm", col, mono))
		_circ(rc + Vector2(-0.5, -0.5), 0.7, _c("blade_hi", col, mono))
	if zulu:
		# the tall oval cowhide war shield: a stick laced up its back that
		# shows above and below, black-and-white patched hide, a rawhide lacing
		var zc := back_hand - up * 1.5
		_line(zc - up * 9.4, zc + up * 9.4, _c("grip", col, mono), 0.9)
		var ov: Array = []
		for i in 14:
			var a := i * TAU / 14.0
			ov.append(zc + up * cos(a) * 8.2 + fwd * sin(a) * 3.6)
		_poly(ov, _c("hide", col, mono))
		var hk := _c("hide2", col, mono)
		_circ(zc + up * 4.0 - fwd * 1.0, 1.9, hk)
		_circ(zc - up * 3.8 + fwd * 1.2, 1.5, hk)
		_circ(zc + fwd * 1.5 + up * 0.4, 1.0, hk)
		for i in 4:
			var lq := zc + up * (-5.4 + i * 3.6)
			_line(lq - fwd * 0.5, lq + fwd * 0.5, _c("lace", col, mono), 0.9)
	if immortal:
		# the spara: a waisted wicker shield, woven in rows, with a leather rim
		var ic := back_hand - up * 1.0 + fwd * float(p.get("bash", 0.0)) * 0.6
		var prof := [[-7.4, 0.0], [-7.0, 1.8], [-6.0, 3.0], [-4.5, 3.4], [-3.0, 3.0], [-1.5, 2.3], [0.0, 2.1],
			[1.5, 2.3], [3.0, 3.0], [4.5, 3.4], [6.0, 3.0], [7.0, 1.8], [7.4, 0.0]]
		var sp3: Array = []
		for q in prof:
			sp3.append(ic - up * float(q[0]) + fwd * float(q[1]))
		for i in range(prof.size() - 2, 0, -1):
			sp3.append(ic - up * float(prof[i][0]) - fwd * float(prof[i][1]))
		var rimp := PackedVector2Array()
		for v in sp3:
			rimp.append(_tp(v))
		_poly(sp3, _c("wicker", col, mono))
		var wk := _c("wicker2", col, mono)
		for i in 9:
			var yy := -6.0 + i * 1.5
			var ww := 3.2 - absf(absf(yy) - 4.5) * 0.45
			_line(ic - up * yy - fwd * ww * 0.9, ic - up * yy + fwd * ww * 0.9, wk, 0.4)
		rimp.append(rimp[0])
		draw_polyline(rimp, _c("belt", col, mono), 1.0)
		_circ(ic, 0.9, _c("gold", col, mono))
	# head
	if not headless and not p.get("nohead", false):
		_circ(head, 3.3, _c("skin", col, mono))
	if headless:
		# the gorget's open collar, dark inside, and the ghostly wisp burning up
		# out of it where the head should be
		var gc2 := sh + up * 1.4
		_poly([gc2 - fwd * 2.6, gc2 + fwd * 2.8, gc2 + fwd * 2.2 + up * 1.4, gc2 - fwd * 2.2 + up * 1.4], _c("helm", col, mono))
		_line(gc2 - fwd * 1.8 + up * 1.3, gc2 + fwd * 1.9 + up * 1.3, Color(0.04, 0.04, 0.06, col.a) if not mono else col, 0.9)
		_wisp(gc2 + up * 1.8, up, hf, col, mono, 1.0)
	elif skeleton:
		if not p.get("nohead", false):
			_skull(head, p, hf, col, mono)
	elif matador or poledancer or prisoner or blowdart or mamluk or muaythai or rajput:
		_batch7_head(head, hf, col, mono)
	elif hashashin or vamphunter or lionman or mummy or urumi:
		_batch8_head(head, p, hf, col, mono)
	elif onmyoji or faceless:
		_batch9_head(head, p, hf, col, mono)
	elif vandal or telekinetic:
		_batch10_head(head, p, hf, col, mono)
	elif outlaw or spy or highlander or berserker:
		_batch11_head(head, p, hf, col, mono)
	elif magitek:
		_magitek_head(head, p, hf, col, mono)
	elif mgolem:
		_mgolem_head(head, col, mono)
	elif khan or centurion or jitte:
		_batch13_head(head, p, hf, col, mono)
	elif elfmage or yamabushi or jaguar or dogsoldier:
		_batch14_head(head, p, hf, col, mono)
	elif dryad or cossack or magister:
		_batch15_head(head, p, hf, col, mono)
	elif gnomeng or sasquatch or xiaolin:
		_batch16_head(head, p, hf, col, mono)
	elif drider or meteorhammer or nun or plainsrider:
		_batch17_head(head, hf, col, mono)
	elif chirurgion or wuxia:
		_batch18_head(head, hf, col, mono)
	elif opera:
		_opera_head(head, p, hf, col, mono)
	elif paladin:
		_paladin_head(head, hf, col, mono)
	elif trooper:
		_trooper_head(head, sh, fwd, p, col, mono)
	elif draugr:
		_draugr_head(head, p, hf, col, mono)
	elif troll or caveelf or holidayelf:
		_batch26_head(head, lean, hf, p, col, mono)
	elif zebrarider or fairyknight or abomination or orcarcher:
		_batch27_head(head, lean, hf, p, col, mono)
	elif fairylady or orc or jiangshi:
		_batch25_head(head, hf, p, col, mono)
	elif fairy or cyclops or ogre or hobgoblin:
		_batch24_head(head, hf, col, mono)
	elif woodelf or seaelf or lowelf or darkelf:
		_batch23_head(head, hf, col, mono)
	elif capoeirista or scribe or varangian or tlingit or praetorian:
		_batch22_head(head, hf, col, mono)
	elif luchador or sharktooth or falxman or hwarang or nihang:
		_batch21_head(head, p, hf, col, mono)
	elif agojie or shotelai or chasqui or maasai or taseti:
		_batch20_head(head, hf, col, mono)
	elif diver or katar:
		_batch19_head(head, p, hf, col, mono)
	elif armored and not minotaur and not horseknight:
		# closed great-helm with a visor slit and a crest
		_poly([head + Vector2(-2.0, -3.8), head + Vector2(-7.0 - hf, -1.0), head + Vector2(-2.6, -1.8)], _c("band", col, mono))
		_circ(head + Vector2(-0.2, -0.3), 3.9, _c("helm", col, mono))
		_poly([head + Vector2(-3.4, 0.0), head + Vector2(3.9, -0.6), head + Vector2(3.6, 3.6), head + Vector2(-2.8, 3.8)], _c("helm", col, mono))
		_line(head + Vector2(0.3, 0.2), head + Vector2(3.8, -0.1), _c("eye", col, mono), 1.0)
		if horns:
			# a curved horn on each side of the helm, the far one darker
			var hc := _c("horn", col, mono)
			_line(head + Vector2(-2.6, -2.6), head + Vector2(-5.0, -6.0), hc.darkened(0.25), 1.6)
			_line(head + Vector2(-5.0, -6.0), head + Vector2(-3.6, -9.0), hc.darkened(0.25), 1.1)
			_line(head + Vector2(1.6, -3.2), head + Vector2(3.6, -6.8), hc, 1.7)
			_line(head + Vector2(3.6, -6.8), head + Vector2(2.4, -9.8), hc, 1.1)
	elif mitre:
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-3.2, -2.4), head + Vector2(3.0, -2.8), head + Vector2(2.6, -7.6),
			head + Vector2(0.3, -5.8), head + Vector2(-2.3, -8.6)], _c("helm", col, mono))
		_line(head + Vector2(-3.2, -2.6), head + Vector2(3.0, -3.0), _c("gold", col, mono), 1.2)
		_line(head + Vector2(0.1, -3.4), head + Vector2(-0.1, -6.2), _c("gold", col, mono), 0.9)
		_line(head + Vector2(-1.0, -5.0), head + Vector2(1.0, -5.2), _c("gold", col, mono), 0.9)
	elif top_hat:
		# hair, then a tall silk hat with a band, tipped back a touch
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-3.0, -2.6), head + Vector2(2.6, -3.2), head + Vector2(2.0, -10.0), head + Vector2(-3.4, -9.4)], _c("helm", col, mono))
		_line(head + Vector2(-3.0, -3.8), head + Vector2(2.5, -4.4), _c("band", col, mono), 1.3)
		_line(head + Vector2(-5.2, -2.4), head + Vector2(4.6, -3.4), _c("helm", col, mono), 1.4)
	elif witch_hat:
		# hair, then a wide brim and a tall cone that bends back in the wind
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-3.6, -2.2), head + Vector2(3.4, -3.0), head + Vector2(-0.6, -6.0),
			head + Vector2(-5.0 - hf * 0.6, -12.0), head + Vector2(-2.6, -5.5)], _c("helm", col, mono))
		_line(head + Vector2(-3.3, -3.0), head + Vector2(3.0, -3.6), _c("band", col, mono), 1.2)
		_line(head + Vector2(-6.5, -2.0), head + Vector2(6.2, -3.2), _c("helm", col, mono), 1.4)
	elif samurai:
		# topknot folded forward over the crown, a headband with streaming tails
		var hc4 := _c("hair", col, mono)
		_circ(head + Vector2(-0.9, -1.0), 3.0, hc4)
		_line(head + Vector2(-1.2, -3.6), head + Vector2(1.6, -4.8), hc4, 1.6)
		_circ(head + Vector2(-0.9, -3.8), 0.8, _c("band", col, mono))
		var bc2 := _c("band", col, mono)
		_line(head + Vector2(-3.2, -1.4), head + Vector2(3.1, -1.8), bc2, 1.1)
		_line(head + Vector2(-3.0, -1.2), head + Vector2(-7.5 - hf, 0.5 + sin(t * 6.0)), bc2, 1.0)
		_line(head + Vector2(-3.0, -1.0), head + Vector2(-6.5 - hf, 2.5 + sin(t * 6.0 + 1.0)), bc2, 0.9)
	elif occultist:
		# slicked-back black hair with a sharp widow's peak, shadowed eyes
		var oh := _c("hair", col, mono)
		_circ(head + Vector2(-1.2, -1.0), 2.8, oh)
		_poly([head + Vector2(-0.6, -3.3), head + Vector2(2.4, -2.8), head + Vector2(1.2, -1.2), head + Vector2(-0.4, -1.8)], oh)
		_poly([head + Vector2(-1.4, -3.4), head + Vector2(-5.0 - hf * 0.3, -1.8), head + Vector2(-3.4, 0.6)], oh)
		if not mono:
			_line(head + Vector2(1.0, 0.5), head + Vector2(2.8, 0.4), Color(0.3, 0.15, 0.4, 0.7 * col.a), 0.6)
	elif monk:
		# a tonsure: a bare crown ringed with hair; bushy brows, a ruddy nose,
		# stubble along the jaw
		var mh := _c("hair", col, mono)
		_poly([head + Vector2(-3.4, -2.0), head + Vector2(1.2, -2.6), head + Vector2(1.2, -1.4), head + Vector2(-2.4, 1.6), head + Vector2(-3.6, 0.4)], mh)
		_line(head + Vector2(1.6, -1.2), head + Vector2(3.4, -1.3), mh, 0.7)
		_line(head + Vector2(0.6, 2.7), head + Vector2(3.0, 2.6), mh, 0.6)
		_circ(head + Vector2(3.5, 0.5), 0.7, _c("nose", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(-0.4, -3.0)), Vector2(1, 1)), Color(1, 1, 1, 0.7 * col.a))  # the shine on the bare crown
	elif necromancer:
		# a deep black hood, the gaunt grey face shadowed inside it, two
		# points of green light for eyes
		var nh := _c("hood", col, mono)
		_poly([head + Vector2(-4.2, 4.6), head + Vector2(-4.4, -1.4), head + Vector2(-2.6, -4.2), head + Vector2(0.6, -4.8), head + Vector2(3.6, -3.4),
			head + Vector2(4.2, -1.2), head + Vector2(2.6, -2.0), head + Vector2(0.2, -1.6), head + Vector2(-0.6, 1.6), head + Vector2(-1.2, 4.8)], nh)
		if not mono:
			_line(head + Vector2(0.4, -1.4), head + Vector2(3.0, -1.8), Color(0, 0, 0, 0.45 * col.a), 1.0)
			var ng := _c("glow", col, mono)
			draw_circle(_tp(head + Vector2(2.2, -0.6)), 1.4, Color(ng.r, ng.g, ng.b, 0.35 * col.a))
			draw_rect(Rect2(_tp(head + Vector2(1.8, -0.8)), Vector2(1, 1)), ng)
			_line(head + Vector2(1.0, 1.6), head + Vector2(1.6, 2.6), Color(0.3, 0.32, 0.3, col.a), 0.4)
	elif siren:
		# long sea-blue hair flowing down the back, a fin for an ear, a shell
		# in the hair; her mouth opens wide when she sings
		var srh := _c("hair", col, mono)
		var sw8 := sin(t * 2.2)
		_circ(head + Vector2(-1.4, -1.7), 3.0, srh)
		_poly_safe([head + Vector2(-3.0, -2.8), head + Vector2(-0.4, -0.8), head + Vector2(-2.2 - hf * 0.3, 5.6 + sw8 * 0.5),
			head + Vector2(-4.6 - hf * 0.6, 7.6 + sw8 * 0.8), head + Vector2(-6.6 - hf * 0.6, 4.0 + sw8 * 0.8), head + Vector2(-5.6, -1.6)], srh)
		_poly([head + Vector2(-0.4, -3.6), head + Vector2(3.0, -2.8), head + Vector2(1.8, -2.0), head + Vector2(-0.2, -2.2)], srh)
		_poly_safe([head + Vector2(-0.6, 0.2), head + Vector2(-3.4, -1.6), head + Vector2(-3.0, 0.6), head + Vector2(-3.8, 1.8), head + Vector2(-0.8, 1.4)], _c("fin", col, mono))
		_circ(head + Vector2(-1.2, -3.6), 0.9, _c("shell", col, mono))
		if not mono:
			if p.get("wail", false) or p.get("open", false):
				_poly([head + Vector2(1.9, 1.2), head + Vector2(3.3, 1.0), head + Vector2(3.2, 3.4), head + Vector2(2.0, 3.2)], Color(0.2, 0.04, 0.1, col.a))
			else:
				draw_rect(Rect2(_tp(head + Vector2(2.4, 1.8)), Vector2(1, 1)), _c("lips", col, mono))
	elif horseknight:
		# a long horse's head: the mane falling down the neck, pricked ears,
		# a steel chanfron down the nose topped with a red crest
		var hkc := _c("skin", col, mono)
		var hkm := _c("hair", col, mono)
		var hms := sin(t * 3.0) * 0.5
		_poly_safe([head + Vector2(-1.0, -3.4), head + Vector2(-3.6 - hf * 0.3 + hms, 1.0), head + Vector2(-4.0 - hf * 0.5 + hms, 6.6),
			head + Vector2(-1.8, 5.4), head + Vector2(-1.2, -0.4)], hkm)
		_circ(head + Vector2(-0.4, -0.4), 3.4, hkc)
		_poly([head + Vector2(0.8, -2.4), head + Vector2(4.6, 1.6), head + Vector2(5.8, 5.4), head + Vector2(4.6, 7.0), head + Vector2(2.4, 6.4),
			head + Vector2(-0.2, 1.8)], hkc)
		_poly([head + Vector2(-1.4, -2.8), head + Vector2(-1.0, -6.4), head + Vector2(0.6, -3.0)], hkc.darkened(0.2) if not mono else hkc)
		_poly([head + Vector2(0.2, -3.0), head + Vector2(1.0, -6.6), head + Vector2(1.8, -2.8)], hkc)
		var hkp := _c("helm", col, mono)
		_poly([head + Vector2(-0.2, -3.2), head + Vector2(2.0, -3.0), head + Vector2(5.2, 2.0), head + Vector2(4.8, 3.2), head + Vector2(1.4, -0.2),
			head + Vector2(-0.6, -1.4)], hkp)
		_poly([head + Vector2(0.2, -3.4), head + Vector2(-4.0 - hf * 0.6, -4.6 + hms), head + Vector2(-3.4 - hf * 0.5, -2.6 + hms), head + Vector2(0.4, -2.4)],
			_c("band", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(1.6, -1.0)), Vector2(1, 1)), _c("eye", col, mono))
			draw_rect(Rect2(_tp(head + Vector2(4.8, 5.2)), Vector2(1, 1)), Color(0.1, 0.06, 0.05, col.a))
			_line(head + Vector2(2.8, 6.4), head + Vector2(5.0, 6.6), hkc.darkened(0.3), 0.4)
	elif demonlord:
		# long white hair, great ram's horns curling from the temples, an iron
		# crown of spikes between them, and burning eyes
		var dlh := _c("hair", col, mono)
		_circ(head + Vector2(-1.4, -1.4), 3.0, dlh)
		_poly_safe([head + Vector2(-2.4, -2.6), head + Vector2(-0.8, 0.0), head + Vector2(-3.0 - hf * 0.4, 7.0), head + Vector2(-5.6 - hf * 0.5, 5.6),
			head + Vector2(-4.4, -1.2)], dlh)
		var dhn := _c("horn", col, mono)
		var hp1 := [Vector2(-1.0, -2.8), Vector2(-4.0, -5.0), Vector2(-6.6, -3.6), Vector2(-6.2, -0.8), Vector2(-4.4, 0.0)]
		for i in 4:
			_line(head + hp1[i], head + hp1[i + 1], dhn.darkened(0.25) if not mono else dhn, 2.0 - i * 0.35)
		var hp2 := [Vector2(1.2, -3.0), Vector2(3.4, -6.0), Vector2(6.0, -5.6), Vector2(6.8, -3.0), Vector2(5.6, -1.6)]
		for i in 4:
			_line(head + hp2[i], head + hp2[i + 1], dhn, 2.0 - i * 0.35)
		var crn := _c("iron", col, mono)
		_line(head + Vector2(-2.6, -3.0), head + Vector2(2.6, -3.4), crn, 1.0)
		for k in 4:
			var cx := -2.0 + k * 1.4
			_poly([head + Vector2(cx - 0.5, -3.2), head + Vector2(cx + 0.5, -3.3), head + Vector2(cx, -5.6 - (k % 2) * 0.8)], crn)
		if not mono:
			var dg := _c("glow", col, mono)
			draw_circle(_tp(head + Vector2(2.0, -0.4)), 1.6, Color(dg.r, dg.g, dg.b, 0.35 * col.a))
			draw_rect(Rect2(_tp(head + Vector2(1.6, -0.6)), Vector2(1, 1)), dg)
			_line(head + Vector2(0.8, -1.4), head + Vector2(3.2, -1.0), Color(0.1, 0.02, 0.02, col.a), 0.5)
	elif maori:
		# black hair drawn up into a topknot, two long black feathers tipped
		# white standing from it, and curving moko lines on the face
		var mhh := _c("hair", col, mono)
		_poly([head + Vector2(-3.4, 1.0), head + Vector2(-3.6, -2.0), head + Vector2(-1.6, -3.6), head + Vector2(1.4, -3.4), head + Vector2(2.6, -2.4),
			head + Vector2(0.4, -2.4), head + Vector2(-1.2, -0.6), head + Vector2(-1.4, 1.4)], mhh)
		_circ(head + Vector2(-1.2, -4.2), 1.5, mhh)
		for k in 2:
			var fb := head + Vector2(-1.4 + k * 0.6, -4.8)
			var ft := fb + Vector2(-2.4 - k * 1.2 - hf * 0.3, -5.6 + k * 0.8)
			_line(fb, ft, Color(0.06, 0.06, 0.08, col.a) if not mono else col, 1.0)
			_line(ft.lerp(fb, 0.18), ft, Color(0.95, 0.95, 0.92, col.a) if not mono else col, 1.0)
		if not mono:
			var mk := _c("skin", col, mono).darkened(0.45)
			_line(head + Vector2(1.0, -2.2), head + Vector2(3.2, -1.6), mk, 0.4)
			_line(head + Vector2(1.6, 0.4), head + Vector2(3.0, 1.6), mk, 0.4)
			_line(head + Vector2(0.8, 1.0), head + Vector2(2.2, 2.6), mk, 0.4)
			_line(head + Vector2(0.4, -0.8), head + Vector2(0.8, 0.8), mk, 0.4)
	elif treant:
		_treant_head(head, hf, col, mono)
	elif zombie:
		_zombie_head(head, p, hf, col, mono)
	elif golem:
		# a squat block of a head: a heavy brow ledge, two glowing eye slits,
		# a crack across the crown and moss on top
		var gs := _c("skin", col, mono)
		var gd := _c("stone2", col, mono)
		_poly([head + Vector2(-3.6, -3.4), head + Vector2(3.8, -3.8), head + Vector2(4.2, 3.0), head + Vector2(-3.2, 3.4)], gs.lightened(0.12) if not mono else gs)
		_poly([head + Vector2(-0.4, -2.4), head + Vector2(4.8, -2.6), head + Vector2(4.8, -1.0), head + Vector2(-0.2, -0.8)], gd)
		if not mono:
			var gl := _c("glow", col, mono)
			draw_circle(_tp(head + Vector2(2.6, 0.2)), 1.8, Color(gl.r, gl.g, gl.b, 0.25 * col.a))
			_line(head + Vector2(0.8, 0.2), head + Vector2(2.2, 0.2), gl, 0.8)
			_line(head + Vector2(3.0, 0.1), head + Vector2(4.2, 0.0), gl, 0.8)
			_line(head + Vector2(-2.0, -3.4), head + Vector2(-1.0, -1.6), gd, 0.5)
			_line(head + Vector2(-1.0, -1.6), head + Vector2(-1.8, 0.6), gd, 0.5)
			_line(head + Vector2(-0.4, 2.0), head + Vector2(3.6, 1.8), gd, 0.4)
			_line(head + Vector2(-3.4, -3.7), head + Vector2(1.8, -4.0), _c("moss", col, mono), 0.9)
	elif abyssal:
		# long sea-dark hair drifting as if underwater, a crown of red coral
		# branches, and glowing pale eyes
		var abh := _c("hair", col, mono)
		var dw := sin(t * 1.6) * 0.8
		_circ(head + Vector2(-1.2, -1.2), 3.0, abh)
		_poly_safe([head + Vector2(-2.4, -2.8), head + Vector2(-0.8, 0.0), head + Vector2(-1.8 - hf * 0.3 + dw * 0.5, 4.0), head + Vector2(-3.4 - hf * 0.5 + dw, 8.4),
			head + Vector2(-6.4 - hf * 0.6 + dw, 6.4), head + Vector2(-5.6 + dw * 0.4, 1.0), head + Vector2(-4.4, -1.6)], abh)
		_poly_safe([head + Vector2(-0.4, -3.6), head + Vector2(3.0, -2.8), head + Vector2(2.6, -1.6), head + Vector2(0.4, -2.0)], abh)
		var crl := _c("coral", col, mono)
		_line(head + Vector2(-1.6, -3.4), head + Vector2(-2.4, -6.6), crl, 0.8)
		_line(head + Vector2(-2.1, -5.2), head + Vector2(-3.4, -6.0), crl, 0.6)
		_line(head + Vector2(0.2, -3.6), head + Vector2(0.6, -7.0), crl, 0.8)
		_line(head + Vector2(0.4, -5.4), head + Vector2(1.6, -6.4), crl, 0.6)
		_line(head + Vector2(-0.8, -3.6), head + Vector2(-1.0, -5.0), crl, 0.6)
	elif maid:
		# dark hair in a bun at the back, a straight fringe, and a white
		# frilled headdress
		var mdh := _c("hair", col, mono)
		_circ(head + Vector2(-1.0, -1.0), 3.0, mdh)
		_circ(head + Vector2(-3.6, -1.8), 1.7, mdh)
		_poly_safe([head + Vector2(-0.6, -3.6), head + Vector2(3.0, -2.8), head + Vector2(3.2, -1.0), head + Vector2(1.6, -1.6), head + Vector2(0.6, -1.4)], mdh)
		_poly_safe([head + Vector2(-2.0, 0.0), head + Vector2(-1.4, 3.4), head + Vector2(-2.8, 3.0), head + Vector2(-3.2, 0.4)], mdh)
		var frl := _c("apron", col, mono)
		_line(head + Vector2(-2.6, -3.0), head + Vector2(2.0, -3.8), frl, 1.1)
		for k in 4:
			_circ(head + Vector2(-2.2 + k * 1.3, -3.6 - k * 0.22), 0.6, frl)
	elif archmage:
		# long white hair and a beard to the belt, bushy brows, and a tall
		# blue hat with a broad brim, scattered with gold stars
		var amh := _c("hair", col, mono)
		var bsw := sin(t * 2.0) * 0.4
		_circ(head + Vector2(-1.2, -0.8), 2.9, amh)
		_poly_safe([head + Vector2(-2.8, -1.0), head + Vector2(-1.0, 1.0), head + Vector2(-2.4 - hf * 0.3, 6.0), head + Vector2(-4.6 - hf * 0.4, 5.0),
			head + Vector2(-4.0, -0.4)], amh)
		_poly_safe([head + Vector2(0.2, 1.0), head + Vector2(3.6, 0.4), head + Vector2(3.6, 3.4), head + Vector2(2.0 + bsw, 9.0), head + Vector2(0.6 + bsw, 8.0),
			head + Vector2(-0.4, 3.6)], amh)
		if not mono:
			_line(head + Vector2(1.4, 1.0), head + Vector2(3.8, 0.8), amh.darkened(0.15), 0.6)
			_line(head + Vector2(1.6, 4.0), head + Vector2(1.8 + bsw, 7.6), amh.darkened(0.12), 0.4)
		_line(head + Vector2(1.0, -1.8), head + Vector2(3.4, -1.5), amh, 0.7)
		var amt := _c("hat", col, mono)
		_poly([head + Vector2(-3.2, -2.6), head + Vector2(3.0, -3.2), head + Vector2(1.0, -7.0), head + Vector2(-2.4 - hf * 0.6, -12.6), head + Vector2(-1.6, -6.4)], amt)
		_line(head + Vector2(-5.6, -2.2), head + Vector2(5.4, -3.2), amt, 1.4)
		if not mono:
			var stc2 := _c("star", col, mono)
			draw_rect(Rect2(_tp(head + Vector2(0.0, -5.0)), Vector2(1, 1)), stc2)
			draw_rect(Rect2(_tp(head + Vector2(-1.4, -8.2)), Vector2(1, 1)), stc2)
			draw_rect(Rect2(_tp(head + Vector2(1.6, -3.8)), Vector2(1, 1)), stc2)
	elif buccaneer:
		# a red bandana with its tails flying, a black tricorn over it with
		# a gold edge, a thick black beard and a gold earring
		var bkh := _c("hair", col, mono)
		_circ(head + Vector2(-1.2, -0.6), 2.9, bkh)
		var bnd := _c("band", col, mono)
		_poly([head + Vector2(-3.4, -1.8), head + Vector2(3.2, -2.4), head + Vector2(3.0, -0.9), head + Vector2(-3.4, -0.2)], bnd)
		_line(head + Vector2(-3.2, -1.0), head + Vector2(-6.2 - hf, 0.6 + sin(t * 5.0)), bnd, 0.9)
		_line(head + Vector2(-3.2, -0.8), head + Vector2(-5.4 - hf, 2.4 + sin(t * 5.0 + 1.0)), bnd, 0.8)
		var bth := _c("hat", col, mono)
		_poly([head + Vector2(-5.0, -2.0), head + Vector2(4.8, -2.8), head + Vector2(2.6, -5.8), head + Vector2(-0.2, -4.8), head + Vector2(-3.0, -5.8)], bth)
		_line(head + Vector2(-5.0, -2.0), head + Vector2(4.8, -2.8), _c("gold", col, mono), 0.6)
		_poly_safe([head + Vector2(0.4, 0.8), head + Vector2(3.6, 0.6), head + Vector2(3.4, 2.8), head + Vector2(2.0, 4.4), head + Vector2(0.4, 3.4)], bkh)
		_circ(head + Vector2(-0.8, 1.6), 0.5, _c("gold", col, mono))
	elif skald:
		# long fair hair with a braid down the back, a braided beard with a
		# bronze bead, and a band across the brow
		var skh := _c("hair", col, mono)
		_circ(head + Vector2(-1.5, -1.4), 2.7, skh)
		_poly_safe([head + Vector2(-2.6, -2.0), head + Vector2(-1.6, 0.4), head + Vector2(-2.4 - hf * 0.3, 4.0), head + Vector2(-4.0 - hf * 0.4, 3.6),
			head + Vector2(-3.8, -0.6)], skh)
		_line(head + Vector2(-3.2, 3.4), head + Vector2(-3.6 - hf * 0.3, 6.8), skh, 0.9)
		_poly_safe([head + Vector2(0.8, 1.8), head + Vector2(3.4, 1.4), head + Vector2(3.0, 3.2), head + Vector2(1.8, 3.8), head + Vector2(0.8, 3.0)], skh)
		_line(head + Vector2(2.2, 3.4), head + Vector2(2.0, 6.4), skh, 0.9)
		_circ(head + Vector2(2.1, 5.2), 0.55, _c("gold", col, mono))
		_line(head + Vector2(1.4, 1.4), head + Vector2(3.6, 1.2), skh.darkened(0.15) if not mono else skh, 0.6)
		_line(head + Vector2(-3.0, -2.2), head + Vector2(2.8, -2.8), _c("band", col, mono), 0.7)
	elif miner:
		# a domed leather hard hat with a brim, a candle lamp burning at the
		# front; a thick moustache under a soot-smudged nose
		var mh := _c("hat", col, mono)
		_circ(head + Vector2(-0.6, -1.6), 3.2, mh)
		_line(head + Vector2(-4.4, -1.2), head + Vector2(4.2, -1.6), mh, 1.0)
		if not mono:
			_line(head + Vector2(-3.0, -3.6), head + Vector2(1.6, -4.4), mh.lightened(0.2), 0.5)
		_poly([head + Vector2(2.0, -3.0), head + Vector2(3.4, -3.2), head + Vector2(3.2, -4.6), head + Vector2(2.2, -4.6)], _c("gold", col, mono))
		if not mono:
			var mfl := 1.0 + sin(t * 11.0) * 0.2
			draw_circle(_tp(head + Vector2(2.7, -5.6)), 2.2, Color(1.0, 0.8, 0.3, 0.18 * col.a))
			_poly([head + Vector2(2.3, -4.6), head + Vector2(3.1, -4.6), head + Vector2(2.8 - hf * 0.1, -4.6 - 1.8 * mfl)], Color(1.0, 0.85, 0.35, col.a))
			draw_rect(Rect2(_tp(head + Vector2(2.6, 0.4)), Vector2(1, 1)), Color(0.12, 0.1, 0.1, 0.5 * col.a))
		_line(head + Vector2(1.4, 1.6), head + Vector2(3.8, 1.4), _c("hair", col, mono), 0.9)
	elif fallen:
		# long black hair falling down the back, and above it the broken
		# halo: a dull red ring with a piece missing, hanging askew
		var fhh := _c("hair", col, mono)
		var fsw := sin(t * 2.0) * 0.5
		_circ(head + Vector2(-1.4, -1.7), 3.0, fhh)
		_poly([head + Vector2(-0.4, -3.6), head + Vector2(3.0, -2.8), head + Vector2(2.0, -1.8), head + Vector2(0.0, -2.0)], fhh)
		_poly_safe([head + Vector2(-2.4, -3.0), head + Vector2(-0.6, -0.4), head + Vector2(-2.4 - hf * 0.4 + fsw, 7.6), head + Vector2(-5.2 - hf * 0.5 + fsw, 6.4),
			head + Vector2(-4.4, -1.0)], fhh)
		var fhl := _c("halo", col, mono)
		var fhy := -7.4 + sin(t * 1.6) * 0.4
		if not mono:
			draw_circle(_tp(head + Vector2(-0.6, fhy)), 3.6, Color(fhl.r, fhl.g, fhl.b, 0.1 * col.a))
		var tilt := 0.35
		var fpv := Vector2.ZERO
		for i in range(0, 14):
			var ha := TAU * i / 16.0
			var hpt := head + Vector2(-0.6 + cos(ha) * 3.4, fhy + sin(ha) * 1.0 + cos(ha) * tilt * 3.4)
			if i > 0:
				_line(fpv, hpt, fhl, 0.6)
			fpv = hpt
		if not mono:
			var feg := _c("eye", col, mono)
			draw_circle(_tp(head + Vector2(2.0, -0.4)), 1.4, Color(feg.r, feg.g, feg.b, 0.3 * col.a))
	elif eaglewarrior:
		# the eagle helmet: a feathered brown crown, the hooked beak arching
		# out over the brow, its lower jaw under the chin, and a crest of long
		# feathers streaming back; the warrior's face looks out between them
		var eh := _c("helm", col, mono)
		var ebk := _c("beak", col, mono)
		_circ(head + Vector2(-1.0, -1.4), 3.3, eh)
		_poly([head + Vector2(-0.4, -4.0), head + Vector2(3.6, -3.6), head + Vector2(6.4, -2.2), head + Vector2(6.0, -0.8), head + Vector2(4.4, -1.6),
			head + Vector2(1.0, -1.8)], ebk)
		_poly([head + Vector2(-1.0, 3.2), head + Vector2(3.4, 3.0), head + Vector2(4.8, 3.6), head + Vector2(-0.6, 4.4)], ebk.darkened(0.15) if not mono else ebk)
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(1.4, -3.4)), Vector2(1, 1)), Color(1.0, 0.85, 0.2, col.a))
			_line(head + Vector2(1.0, -2.0), head + Vector2(5.6, -1.2), ebk.darkened(0.3), 0.3)
		var ef := _c("feather", col, mono)
		var esw := sin(t * 3.0) * 0.5
		for k in 4:
			var eb := head + Vector2(-3.0, -2.6 + k * 1.4)
			_poly([eb + Vector2(0.6, -0.8), eb + Vector2(-5.6 - k * 0.6 - hf * 0.5 + esw, 1.0 + k * 0.8), eb + Vector2(0.4, 1.0)],
				ef if k % 2 == 0 else _c("feather2", col, mono))
		_line(head + Vector2(-3.6, 0.4), head + Vector2(-3.0, 3.2), eh, 1.6)
	elif vampire:
		# black hair slicked straight back to a widow's peak, pale as death,
		# red eyes, and two fangs over the lip
		var vh := _c("hair", col, mono)
		_circ(head + Vector2(-1.2, -1.4), 3.0, vh)
		_poly([head + Vector2(-0.6, -3.6), head + Vector2(2.6, -3.0), head + Vector2(1.4, -1.6), head + Vector2(0.4, -2.6), head + Vector2(-0.4, -1.4)], vh)
		_poly([head + Vector2(-3.0, -2.4), head + Vector2(-5.6 - hf * 0.3, -1.4), head + Vector2(-3.4, 0.6)], vh)
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(2.0, 1.8)), Vector2(1, 1)), Color(1, 1, 1, col.a))
			draw_rect(Rect2(_tp(head + Vector2(3.0, 1.8)), Vector2(1, 1)), Color(1, 1, 1, col.a))
			_line(head + Vector2(1.6, 1.4), head + Vector2(3.4, 1.4), Color(0.45, 0.05, 0.1, col.a), 0.4)
	elif tengu:
		# a shaggy white mane streaming back, bushy white brows, the long red
		# nose jutting out, and a little black tokin cap tied on the brow
		var tm := _c("hair", col, mono)
		_circ(head + Vector2(-1.4, -1.0), 3.0, tm)
		for k in 4:
			var tb := head + Vector2(-2.4 - k * 0.5, -2.6 + k * 1.7)
			_poly([tb + Vector2(0.8, -0.8), tb + Vector2(-4.2 - hf * 0.5 + sin(t * 3.0 + k) * 0.4, 0.8 + k * 0.3), tb + Vector2(0.4, 1.2)], tm)
		_line(head + Vector2(0.6, -1.6), head + Vector2(3.4, -1.0), tm, 0.9)
		var tn := _c("skin", col, mono)
		_poly([head + Vector2(2.4, -0.8), head + Vector2(8.6, 0.2), head + Vector2(8.8, 0.9), head + Vector2(2.6, 1.4)], tn)
		if not mono:
			_line(head + Vector2(3.0, 1.2), head + Vector2(8.4, 0.9), tn.darkened(0.3), 0.4)
		var tk := _c("cap", col, mono)
		_poly([head + Vector2(0.0, -3.0), head + Vector2(2.4, -3.0), head + Vector2(1.6, -5.4), head + Vector2(0.4, -5.2)], tk)
		_line(head + Vector2(-2.8, -1.8), head + Vector2(0.4, -3.0), _c("cord", col, mono), 0.4)
	elif alchemist:
		# wild hair sticking out every which way, singed at the tips, and a
		# pair of brass goggles pushed up on the brow
		var ah := _c("hair", col, mono)
		_circ(head + Vector2(-1.0, -1.4), 3.1, ah)
		for k in 6:
			var aa := deg_to_rad(-200.0 + k * 34.0)
			var ar := head + Vector2(-1.0, -1.4) + Vector2.from_angle(aa) * 2.4
			_poly([ar + Vector2.from_angle(aa + 1.4) * 0.9, ar + Vector2.from_angle(aa) * (2.6 + (k % 2) * 0.8), ar + Vector2.from_angle(aa - 1.4) * 0.9], ah)
		var ag := _c("gold", col, mono)
		_line(head + Vector2(-3.4, -2.2), head + Vector2(3.2, -2.6), _c("belt", col, mono), 0.8)
		for gx in [0.4, 2.6]:
			_circ(head + Vector2(gx, -2.8), 1.15, ag)
			_circ(head + Vector2(gx, -2.8), 0.7, _c("lens", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(2.4, -3.2)), Vector2(1, 1)), Color(1, 1, 1, 0.7 * col.a))
	elif gravedigger:
		# lank hair under a battered, dented wide-brimmed hat; a stubbled jaw
		var gh := _c("hat", col, mono)
		_circ(head + Vector2(-2.2, 0.2), 1.8, _c("hair", col, mono))
		_poly([head + Vector2(-2.8, -2.4), head + Vector2(2.6, -2.8), head + Vector2(2.0, -5.4), head + Vector2(0.2, -4.6), head + Vector2(-2.2, -5.6)], gh)
		_poly([head + Vector2(-6.6, -1.6), head + Vector2(-2.0, -2.8), head + Vector2(3.0, -3.0), head + Vector2(6.4, -1.6), head + Vector2(6.0, -1.0),
			head + Vector2(2.6, -2.2), head + Vector2(-2.0, -2.0), head + Vector2(-6.2, -0.9)], gh)
		_line(head + Vector2(-2.7, -3.2), head + Vector2(2.6, -3.5), _c("band", col, mono), 0.6)
		if not mono:
			var stb := _c("hair", col, mono)
			stb.a = 0.55 * col.a
			for k in 5:
				draw_rect(Rect2(_tp(head + Vector2(0.2 + k * 0.7, 2.0 + (k % 2) * 0.6)), Vector2(1, 1)), stb)
	elif mermaid:
		# a mane of wavy coral-red hair in three long locks, a fin for an ear,
		# a gold starfish pinned in it
		var mmh := _c("hair", col, mono)
		var mw2 := sin(t * 2.0)
		_circ(head + Vector2(-1.5, -1.8), 3.0, mmh)
		_poly([head + Vector2(-0.4, -3.6), head + Vector2(3.2, -2.6), head + Vector2(2.4, -1.6), head + Vector2(0.0, -2.0)], mmh)
		for k in 3:
			var lb := head + Vector2(-2.6 - k * 0.9, -1.4 + k * 1.2)
			_poly_safe([lb + Vector2(1.2, -1.0), lb + Vector2(-1.6, -0.8), lb + Vector2(-2.8 - hf * 0.3 + mw2 * 0.4, 4.2 + k),
				lb + Vector2(-1.2 - hf * 0.3 + mw2 * 0.5, 7.4 + k * 0.8), lb + Vector2(0.8, 3.6)], mmh)
		_poly_safe([head + Vector2(-0.6, 0.2), head + Vector2(-3.4, -1.6), head + Vector2(-3.0, 0.6), head + Vector2(-3.8, 1.8), head + Vector2(-0.8, 1.4)], _c("fin", col, mono))
		var sf := head + Vector2(-2.4, -3.6)
		for k in 5:
			_line(sf, sf + Vector2.from_angle(-PI * 0.5 + k * TAU / 5.0) * 1.3, _c("gold", col, mono), 0.6)
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(2.4, 1.8)), Vector2(1, 1)), _c("lips", col, mono))
	elif gorgon:
		# dark hair alive with green snakes: a crown of them rearing up and
		# hissing, two long ones hanging down the back; burning green eyes
		var gch := _c("hair", col, mono)
		var gop2 := bool(p.get("open", false))
		var snc2 := _c("snake", col, mono)
		var snd := snc2.darkened(0.3) if not mono else snc2
		for k in 2:
			var bb := head + Vector2(-3.2, -0.6 + k * 1.4)
			var pv := bb
			for j in range(1, 7):
				var nx3 := bb + Vector2(-0.9 - hf * 0.08, 1.3) * j + Vector2(sin(t * 4.0 + k * 2.0 + j * 0.9) * 0.8, 0)
				_line(pv, nx3, snd, 1.4 - j * 0.1)
				pv = nx3
			_circ(pv, 0.9, snd)
		_circ(head + Vector2(-1.5, -1.5), 3.0, gch)
		for k in 6:
			var sb2 := head + Vector2(-3.0 + k * 1.0, -3.2 + absf(k - 2.5) * 0.5)
			var prev4 := sb2
			var sdir2 := Vector2.from_angle(lerpf(deg_to_rad(-172.0 + k * 30.0), deg_to_rad(-8.0 + k * 3.0), float(p.get("strike", 0.0)) * (0.3 + k * 0.14)))
			var sc6 := snc2 if k % 2 == 0 else snd
			for j in range(1, 5 + (k % 2) + (1 if gop2 else 0) + int(float(p.get("strike", 0.0)) * 3.0 * (k / 5.0))):
				var nx2 := sb2 + sdir2 * (j * 1.4) + sdir2.orthogonal() * sin(t * 6.0 + k * 1.7 + j * 1.3) * 0.9
				_line(prev4, nx2, sc6, 1.5 - j * 0.12)
				prev4 = nx2
			_circ(prev4, 0.95, sc6)
			if not mono and fmod(t * 1.5 + k * 0.37, 1.0) < 0.25:
				_line(prev4, prev4 + sdir2 * 1.4, Color(0.9, 0.15, 0.15, col.a), 0.3)
		if not mono:
			var ggl := _c("glow", col, mono)
			draw_circle(_tp(head + Vector2(2.2, -0.6)), 2.8 if gop2 else 1.6, Color(ggl.r, ggl.g, ggl.b, (0.45 if gop2 else 0.3) * col.a))
			draw_rect(Rect2(_tp(head + Vector2(1.8, -0.8)), Vector2(1, 1)), ggl)
			draw_rect(Rect2(_tp(head + Vector2(2.4, 1.8)), Vector2(1, 1)), Color(0.3, 0.12, 0.16, col.a))
	elif merman:
		# long sea-green hair streaming back, a fin for an ear and a crest of
		# fin down the back of the head
		var mh := _c("hair", col, mono)
		var mw := sin(t * 2.2)
		_circ(head + Vector2(-1.5, -1.7), 2.9, mh)
		_poly_safe([head + Vector2(-3.0, -2.6), head + Vector2(-0.8, -0.2), head + Vector2(-4.0 - hf, 7.0 + mw), head + Vector2(-7.6 - hf, 5.4 + mw),
			head + Vector2(-6.0, -1.0)], mh)
		var mf := _c("fin", col, mono)
		_poly_safe([head + Vector2(-0.6, 0.2), head + Vector2(-3.4, -1.6), head + Vector2(-3.0, 0.6), head + Vector2(-3.8, 1.8), head + Vector2(-0.8, 1.4)], mf)
		_poly_safe([head + Vector2(-1.0, -3.6), head + Vector2(-4.0, -5.8), head + Vector2(-3.8, -4.0), head + Vector2(-5.6, -3.8), head + Vector2(-3.0, -2.6)], mf)
	elif lamia:
		# black hair under a gold circlet with a green stone; slit-pupilled
		# golden eyes
		var lh := _c("hair", col, mono)
		_circ(head + Vector2(-1.5, -1.6), 2.9, lh)
		_poly([head + Vector2(-3.0, -2.4), head + Vector2(-0.8, -0.4), head + Vector2(-3.0, 6.0), head + Vector2(-5.6 - hf * 0.5, 5.0)], lh)
		_poly([head + Vector2(-0.4, -3.4), head + Vector2(3.0, -2.8), head + Vector2(2.0, -2.0), head + Vector2(0.0, -2.2)], lh)
		_line(head + Vector2(-3.2, -2.0), head + Vector2(3.4, -2.6), _c("gold", col, mono), 0.6)
		if not mono:
			_circ(head + Vector2(2.8, -2.6), 0.5, Color(0.2, 0.75, 0.4, col.a))
			draw_rect(Rect2(_tp(head + Vector2(1.6, -0.6)), Vector2(1, 1)), Color(0.95, 0.8, 0.2, col.a))
			draw_rect(Rect2(_tp(head + Vector2(2.0, 1.8)), Vector2(1, 1)), Color(0.55, 0.15, 0.2, col.a))
	elif balrog:
		# a mane of fire streaming back off the skull, two great horns sweeping
		# out and forward, a heavy brow over burning eyes, a furnace for a mouth
		for k in 5:
			var mb := head + Vector2(-0.6 - k * 0.9, -3.0 + k * 1.3)
			var mt := mb + Vector2(-2.4 - k * 0.5 - hf * 0.4 + sin(t * 9.0 + k * 1.3) * 0.8, -4.6 + k * 0.4 + cos(t * 11.0 + k) * 0.9)
			_poly([mb + Vector2(0.9, 0.5), mb + Vector2(-0.4, -1.0), mt], col if mono else Color(0.95, 0.3, 0.05, col.a))
			if not mono:
				_poly([mb + Vector2(0.4, 0.2), mb + Vector2(-0.2, -0.5), mb.lerp(mt, 0.6)], Color(1.0, 0.8, 0.3, col.a))
		var bhn := _c("horn", col, mono)
		for k in 2:
			var ho := Vector2(-1.2, 0.3) if k == 0 else Vector2.ZERO
			var hcn := bhn.darkened(0.3) if (k == 0 and not mono) else bhn
			_poly([head + ho + Vector2(-1.4, -2.6), head + ho + Vector2(0.8, -3.2), head + ho + Vector2(1.2, -5.6), head + ho + Vector2(3.4, -8.2),
				head + ho + Vector2(6.0, -9.0), head + ho + Vector2(3.6, -6.4), head + ho + Vector2(2.6, -4.0), head + ho + Vector2(1.6, -2.0)], hcn)
		_line(head + Vector2(0.6, -1.8), head + Vector2(3.8, -1.2), _c("skin", col, mono).lightened(0.12) if not mono else col, 1.0)
		if not mono:
			var bgl := _c("glow", col, mono)
			draw_circle(_tp(head + Vector2(2.6, -0.8)), 1.3, Color(bgl.r, bgl.g, bgl.b, 0.35 * col.a))
			draw_rect(Rect2(_tp(head + Vector2(2.0, -1.0)), Vector2(2, 1)), Color(1.0, 0.9, 0.5, col.a))
			_line(head + Vector2(1.4, 2.0), head + Vector2(3.8, 1.6), bgl, 0.8)
			draw_rect(Rect2(_tp(head + Vector2(2.0, 1.2)), Vector2(1, 1)), Color(0.95, 0.9, 0.8, col.a))
			draw_rect(Rect2(_tp(head + Vector2(3.2, 1.0)), Vector2(1, 1)), Color(0.95, 0.9, 0.8, col.a))
	elif hoplite:
		# a Corinthian helm: a bronze bowl closing over the face, almond eye
		# holes, a nasal, cheek pieces with a slit between, a flared neck guard;
		# a tall horsehair crest on a stilt sweeping back over it
		var cr := _c("crest", col, mono)
		_line(head + Vector2(-0.6, -3.8), head + Vector2(-0.8, -5.2), _c("plate", col, mono), 0.8)
		_poly([head + Vector2(2.8, -4.4), head + Vector2(1.6, -7.6), head + Vector2(-1.6, -8.8), head + Vector2(-5.0, -7.8),
			head + Vector2(-7.6 - hf * 0.6, -4.4), head + Vector2(-6.8 - hf * 0.5, -2.6), head + Vector2(-4.0, -5.0), head + Vector2(-1.2, -5.8),
			head + Vector2(1.4, -4.6)], cr)
		if not mono:
			for i in 3:
				_line(head + Vector2(1.6 - i * 2.4, -7.2 - (1 - absf(i - 1.0)) * 0.8), head + Vector2(-1.0 - i * 2.6 - hf * 0.2, -6.0 + i * 0.4), cr.darkened(0.25), 0.4)
		var hm2 := _c("plate", col, mono)
		_poly([head + Vector2(-3.6, -0.4), head + Vector2(-5.0 - hf * 0.1, 3.4), head + Vector2(-2.2, 3.4)], hm2)
		_circ(head + Vector2(-0.3, -0.7), 3.8, hm2)
		_poly([head + Vector2(0.2, -1.8), head + Vector2(4.2, -1.6), head + Vector2(4.3, 2.4), head + Vector2(3.4, 4.4), head + Vector2(0.6, 3.8)], hm2)
		if not mono:
			var hol := Color(0.06, 0.04, 0.04, col.a)
			_line(head + Vector2(1.4, -0.7), head + Vector2(3.5, -0.9), hol, 1.0)
			_line(head + Vector2(3.6, 1.2), head + Vector2(3.8, 4.0), hol, 0.6)
			draw_rect(Rect2(_tp(head + Vector2(2.2, -1.0)), Vector2(1, 1)), Color(0.9, 0.9, 0.85, col.a))
			_line(head + Vector2(-3.0, -2.4), head + Vector2(1.6, -3.8), hm2.lightened(0.35), 0.6)
		_line(head + Vector2(3.9, -1.6), head + Vector2(4.1, 0.8), hm2, 0.9)
	elif hussar:
		# a szyszak: a steel pot with a little spike and a feather, a nasal bar,
		# and a lobster-tail of lames over the neck; a long drooping moustache
		var hs := _c("helm", col, mono)
		for i in 3:
			_line(head + Vector2(-2.6, 0.2 + i * 1.3), head + Vector2(-5.0 - i * 0.5 - hf * 0.15, 1.4 + i * 1.5), hs if (i % 2 == 0 or mono) else hs.darkened(0.2), 1.5)
		_poly([head + Vector2(-0.8, -5.0), head + Vector2(-5.4 - hf, -6.6), head + Vector2(-4.6 - hf, -5.2), head + Vector2(-1.4, -4.0)], _c("plume", col, mono))
		_circ(head + Vector2(-0.4, -1.0), 3.5, hs)
		_line(head + Vector2(-3.8, -0.6), head + Vector2(3.6, -1.3), hs, 1.2)
		_line(head + Vector2(-0.6, -4.2), head + Vector2(-0.8, -6.2), _c("gold", col, mono), 0.8)
		_line(head + Vector2(-3.4, -1.2), head + Vector2(3.0, -1.8), _c("gold", col, mono), 0.5)
		_line(head + Vector2(2.8, -1.4), head + Vector2(3.1, 1.6), hs, 0.8)
		var ms := _c("hair", col, mono)
		_line(head + Vector2(2.0, 1.6), head + Vector2(4.0, 1.4), ms, 0.8)
		_line(head + Vector2(4.0, 1.4), head + Vector2(4.6, 3.0), ms, 0.6)
	elif centauress:
		# long hair (an amazon's in one heavy braid, under a feathered band
		# with a stripe of war paint); a sword-maiden's loose, with a circlet
		var cw := _c("hair", col, mono)
		_circ(head + Vector2(-1.3, -1.5), 3.0, cw)
		_poly([head + Vector2(-0.4, -3.5), head + Vector2(3.0, -2.8), head + Vector2(2.2, -1.8), head + Vector2(0.0, -2.0)], cw)
		if amazon:
			for k in 6:
				_circ(head + Vector2(-3.0 - k * (0.5 + hf * 0.12), 0.6 + k * 1.6), 1.15 - k * 0.08, cw if k % 2 == 0 or mono else cw.lightened(0.12))
			_line(head + Vector2(-3.3, -2.0), head + Vector2(3.2, -2.5), _c("band", col, mono), 0.9)
			_poly([head + Vector2(-2.6, -2.4), head + Vector2(-3.4 - hf * 0.3, -7.6), head + Vector2(-1.8, -2.6)], _c("feather", col, mono))
			if not mono:
				_line(head + Vector2(-3.0 - hf * 0.3, -6.6), head + Vector2(-2.4, -3.0), _c("feather", col, mono).darkened(0.35), 0.4)
				_line(head + Vector2(1.2, 0.2), head + Vector2(3.4, 0.0), _c("paint", col, mono), 0.6)
		else:
			_poly([head + Vector2(-3.0, -2.6), head + Vector2(-0.6, -0.4), head + Vector2(-2.6, 7.0), head + Vector2(-6.4 - hf, 6.0 + sin(t * 4.0) * 0.5),
				head + Vector2(-5.4, -0.6)], cw)
			_line(head + Vector2(-3.3, -2.0), head + Vector2(3.3, -2.6), _c("gold", col, mono), 0.6)
			if not mono:
				_circ(head + Vector2(3.0, -2.6), 0.5, _c("gem", col, mono))
	elif caveman:
		# a great shaggy mane and beard round a heavy brow and a broad nose
		var cm := _c("hair", col, mono)
		_circ(head + Vector2(-1.4, -1.4), 3.2, cm)
		_poly([head + Vector2(-3.2, -2.4), head + Vector2(-0.4, -0.6), head + Vector2(-2.4, 5.4), head + Vector2(-6.0 - hf * 0.6, 4.4), head + Vector2(-5.4, -1.6)], cm)
		_poly([head + Vector2(-0.6, -3.6), head + Vector2(3.4, -3.0), head + Vector2(2.4, -1.6), head + Vector2(-0.4, -2.0)], cm)
		_poly([head + Vector2(-0.4, 0.8), head + Vector2(3.8, 1.0), head + Vector2(3.4, 4.0), head + Vector2(1.2, 5.6), head + Vector2(-0.8, 3.8)], cm)
		_line(head + Vector2(0.8, -1.6), head + Vector2(3.8, -1.8), _c("skin", col, mono).darkened(0.25) if not mono else col, 0.9)
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(1.8, -0.6)), Vector2(1, 1)), _c("eye", col, mono))
	elif oni:
		# a wild white mane, two horns (the far one darker), a heavy brow over
		# yellow eyes, and a wide fanged grin
		var om := _c("hair", col, mono)
		_circ(head + Vector2(-1.4, -1.5), 3.1, om)
		for k in 4:
			_poly([head + Vector2(-1.6 - k * 0.8, -3.2 + k * 1.4), head + Vector2(-0.6 - k * 0.8, -2.2 + k * 1.4),
				head + Vector2(-6.4 - k * 0.6 - hf * 0.5, -3.6 + k * 2.2 + sin(t * 5.0 + k) * 0.5)], om)
		var oh := _c("horn", col, mono)
		_poly([head + Vector2(-2.4, -2.6), head + Vector2(-1.2, -3.2), head + Vector2(-2.8, -7.0)], oh.darkened(0.25) if not mono else oh)
		_poly([head + Vector2(0.6, -3.0), head + Vector2(2.0, -2.8), head + Vector2(1.8, -7.4)], oh)
		if not mono:
			_line(head + Vector2(0.8, -1.4), head + Vector2(3.8, -1.8), _c("skin", col, mono).darkened(0.35), 0.8)
			draw_rect(Rect2(_tp(head + Vector2(1.8, -0.8)), Vector2(1, 1)), _c("eye", col, mono))
			_line(head + Vector2(1.0, 1.8), head + Vector2(3.6, 1.6), Color(0.1, 0.02, 0.02, col.a), 0.8)
			draw_rect(Rect2(_tp(head + Vector2(1.4, 1.2)), Vector2(1, 1)), Color(1, 1, 0.95, col.a))
			draw_rect(Rect2(_tp(head + Vector2(3.0, 1.0)), Vector2(1, 1)), Color(1, 1, 0.95, col.a))
	elif executioner:
		# a black hood pulled down over the whole head, pointed at the crown,
		# its hem falling on the shoulders; two eye holes and the eyes in them
		var eh := _c("hood", col, mono)
		_poly([head + Vector2(-3.6, 3.6), head + Vector2(-3.8, -1.0), head + Vector2(-2.6, -3.6), head + Vector2(-1.4 - hf * 0.2, -6.4),
			head + Vector2(1.6, -3.8), head + Vector2(3.6, -1.6), head + Vector2(3.9, 1.2), head + Vector2(3.2, 3.8)], eh)
		_poly([head + Vector2(-4.6, 3.2), head + Vector2(4.0, 3.0), head + Vector2(4.6, 5.0), head + Vector2(-5.0 - hf * 0.2, 5.4)], eh)
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(1.0, -0.9)), Vector2(2, 1)), _c("skin", col, mono))
			draw_rect(Rect2(_tp(head + Vector2(1.6, -0.6)), Vector2(1, 1)), _c("eye", col, mono))
			_line(head + Vector2(-2.6, -3.2), head + Vector2(-1.6, -5.4), eh.lightened(0.15), 0.4)
	elif slinger and not goblin:
		# a mop of dark curls, a spare sling wound round the brow as a band,
		# its tails hanging behind
		var sc2 := _c("hair", col, mono)
		_circ(head + Vector2(-1.2, -1.6), 3.0, sc2)
		for k in 5:
			_circ(head + Vector2(-3.0 + k * 1.4, -3.4 + absf(k - 2.0) * 0.4), 1.1, sc2)
		_circ(head + Vector2(-3.4, 0.0), 1.2, sc2)
		var sb2 := _c("cord", col, mono)
		_line(head + Vector2(-3.4, -2.0), head + Vector2(3.2, -2.6), sb2, 0.7)
		_line(head + Vector2(-3.2, -1.8), head + Vector2(-5.6 - hf, 1.6 + sin(t * 5.0) * 0.6), sb2, 0.5)
		_line(head + Vector2(-3.2, -1.6), head + Vector2(-5.0 - hf, 3.0 + sin(t * 5.0 + 1.0) * 0.6), sb2, 0.5)
	elif centaur:
		# wild hair streaming back, a full beard, a braided leather headband
		var ch := _c("hair", col, mono)
		_circ(head + Vector2(-1.0, -1.2), 3.0, ch)
		_poly([head + Vector2(-0.8, -3.6), head + Vector2(2.6, -2.8), head + Vector2(1.4, -1.6)], ch)
		_poly([head + Vector2(-0.4, 0.6), head + Vector2(3.8, 0.8), head + Vector2(3.2, 4.0), head + Vector2(1.0, 5.4), head + Vector2(-0.6, 3.4)], ch)
		_line(head + Vector2(-3.2, -1.8), head + Vector2(3.0, -2.2), _c("band", col, mono), 0.9)
		_line(head + Vector2(-3.0, -1.6), head + Vector2(-6.0 - hf, -0.4 + sin(t * 5.0) * 0.6), _c("band", col, mono), 0.6)
	elif angel:
		# golden hair to the shoulders, and a halo of light above
		var anh := _c("hair", col, mono)
		_circ(head + Vector2(-1.4, -1.7), 2.9, anh)
		_poly([head + Vector2(-0.4, -3.5), head + Vector2(3.0, -2.8), head + Vector2(2.0, -2.0), head + Vector2(0.0, -2.2)], anh)
		var hlc := _c("halo", col, mono)
		var hy := -7.2 + sin(t * 2.0) * 0.4
		if not mono:
			draw_circle(_tp(head + Vector2(-0.6, hy)), 4.0, Color(hlc.r, hlc.g, hlc.b, 0.15 * col.a))
		var hpv := head + Vector2(-0.6 + 3.4, hy)
		for i in range(1, 17):
			var ha := TAU * i / 16.0
			var hnx := head + Vector2(-0.6 + cos(ha) * 3.4, hy + sin(ha) * 1.0)
			_line(hpv, hnx, hlc, 0.6)
			hpv = hnx
	elif fury:
		# wild black hair, and in it a nest of green snakes writhing, tongues
		# flicking; burning red eyes
		var fyh := _c("hair", col, mono)
		_circ(head + Vector2(-1.5, -1.6), 3.0, fyh)
		_poly([head + Vector2(-3.0, -3.0), head + Vector2(-0.6, -0.6), head + Vector2(-4.4 - hf, 6.0), head + Vector2(-7.4 - hf, 3.4), head + Vector2(-6.2, -2.6)], fyh)
		var snc := _c("snake", col, mono)
		for k in 3:
			var sb := head + Vector2(-2.6 + k * 1.4, -3.4 + absf(k - 1.0) * 0.8)
			var prev := sb
			var sdir := Vector2.from_angle(deg_to_rad(-150.0 + k * 45.0))
			for j in range(1, 5):
				var nx := sb + sdir * (j * 1.5) + sdir.orthogonal() * sin(t * 6.0 + k * 2.0 + j * 1.3) * 0.9
				_line(prev, nx, snc, 0.9 - j * 0.1)
				prev = nx
			_circ(prev, 0.75, snc)
			if not mono and fmod(t * 1.5 + k * 0.4, 1.0) < 0.3:
				_line(prev, prev + sdir * 1.4, Color(0.9, 0.15, 0.15, col.a), 0.3)
		if not mono:
			var fgl := _c("glow", col, mono)
			draw_circle(_tp(head + Vector2(2.2, -0.6)), 1.6, Color(fgl.r, fgl.g, fgl.b, 0.3 * col.a))
			draw_rect(Rect2(_tp(head + Vector2(1.8, -0.8)), Vector2(1, 1)), fgl)
	elif harpy and not valkyrie:
		# a wild crest of feathers swept back from the brow
		var hph := _c("hair", col, mono)
		_circ(head + Vector2(-1.4, -1.6), 2.9, hph)
		var hsw := sin(t * 3.0) * 0.5
		for k in 4:
			var fb := head + Vector2(-1.0 - k * 0.9, -3.0 + k * 1.2)
			_poly([fb + Vector2(0.8, 0.4), fb + Vector2(-0.6, -0.8), fb + Vector2(-5.0 - k * 0.6 - hf * 0.3, -1.6 + k * 1.4 + hsw)], hph if k % 2 == 0 else _c("wing", col, mono))
	elif succubus:
		# long violet hair with a sweeping fringe; two black ram horns
		# curling back over the crown; dark lips and lashes
		var shr := _c("hair", col, mono)
		_circ(head + Vector2(-1.6, -1.8), 2.8, shr)
		_poly([head + Vector2(-0.6, -3.5), head + Vector2(3.0, -2.9), head + Vector2(2.2, -2.1), head + Vector2(0.2, -2.2)], shr)
		_ram_horn(head + Vector2(1.0, 0.2), _c("horn", col, mono).darkened(0.25) if not mono else _c("horn", col, mono))
		_ram_horn(head, _c("horn", col, mono))
		if not mono:
			_line(head + Vector2(1.0, -1.2), head + Vector2(2.6, -1.4), shr.darkened(0.3), 0.5)
			draw_rect(Rect2(_tp(head + Vector2(2.4, 1.6)), Vector2(1, 1)), _c("lips", col, mono))
	elif banshee:
		# wild white hair streaming up and back as if under water, a strand
		# across the face; hollow dark eyes; a black wailing mouth
		var bhr := _c("hair", col, mono)
		var hw := sin(t * 2.0)
		_circ(head + Vector2(-1.7, -1.7), 2.9, bhr)
		_poly([head + Vector2(-3.0, -3.0), head + Vector2(-0.4, -0.4), head + Vector2(-5.0 - hf, 8.4 + hw),
			head + Vector2(-9.6 - hf, 6.0 + hw * 1.4), head + Vector2(-9.0 - hf * 0.6, -1.0 + hw), head + Vector2(-6.0, -5.6 + hw * 0.6)], bhr)
		for i in 3:
			var sy := -4.0 + i * 3.0
			_line(head + Vector2(-5.0, sy), head + Vector2(-11.0 - hf, sy + 2.0 + sin(t * 3.0 + i) * 1.6), bhr, 0.6)
		_line(head + Vector2(0.2, -3.2), head + Vector2(-0.4, 3.6 + hw * 0.4), bhr, 0.6)
		if not mono:
			_circ(head + Vector2(2.2, -0.6), 0.9, Color(0.04, 0.06, 0.08, col.a))
			draw_rect(Rect2(_tp(head + Vector2(2.2, -0.8)), Vector2(1, 1)), _c("glow", col, mono))
			if p.get("wail", false) or p.get("open", false):
				_poly([head + Vector2(1.8, 1.0), head + Vector2(3.4, 0.8), head + Vector2(3.2, 3.8), head + Vector2(2.0, 3.6)], Color(0.04, 0.04, 0.06, col.a))
			else:
				_line(head + Vector2(2.2, 2.0), head + Vector2(3.4, 2.1), Color(0.3, 0.36, 0.4, col.a), 0.4)
	elif acrobat:
		# hair scraped up into a high bun, a long ribbon streaming from it;
		# a painted star by the eye
		var ahr := _c("hair", col, mono)
		_circ(head + Vector2(-0.8, -1.3), 3.2, ahr)
		_circ(head + Vector2(-1.6, -4.4), 1.8, ahr)
		var rbn := _c("band", col, mono)
		var rw := sin(t * 5.0)
		var r1 := head + Vector2(-6.0 - hf, -3.4 + rw)
		_line(head + Vector2(-2.4, -4.6), r1, rbn, 0.8)
		_line(r1, head + Vector2(-9.6 - hf * 1.4, -1.6 - rw), rbn, 0.7)
		if not mono:
			var stc := _c("gold", col, mono)
			_line(head + Vector2(2.4, 0.2), head + Vector2(2.4, 2.2), stc, 0.4)
			_line(head + Vector2(1.4, 1.2), head + Vector2(3.4, 1.2), stc, 0.4)
	elif clown:
		# white greasepaint, a big red nose and a painted grin, a blue
		# diamond through the eye; a bald pate ringed by great puffs of
		# orange curls, and a tiny hat perched on top
		_circ(head, 3.3, _c("paint", col, mono))
		var chr := _c("hair", col, mono)
		for q in [[-3.4, -1.4, 1.7], [-4.4, 0.6, 1.8], [-3.0, 2.2, 1.5], [-1.8, -2.8, 1.2]]:
			_circ(head + Vector2(q[0], q[1]), q[2], chr)
		var hc7 := _c("hat", col, mono)
		_line(head + Vector2(-2.6, -2.8), head + Vector2(1.8, -3.5), hc7, 0.8)
		_circ(head + Vector2(-0.4, -4.3), 1.4, hc7)
		if not mono:
			_circ(head + Vector2(0.7, -4.4), 0.5, _c("pom", col, mono))
			_poly([head + Vector2(1.7, -2.6), head + Vector2(2.4, -0.6), head + Vector2(1.7, 1.2), head + Vector2(1.0, -0.6)], _c("diamond", col, mono))
			var lp := _c("lips", col, mono)
			_line(head + Vector2(0.8, 1.6), head + Vector2(2.6, 2.6), lp, 0.7)
			_line(head + Vector2(2.6, 2.6), head + Vector2(3.6, 1.8), lp, 0.7)
		_circ(head + Vector2(3.7, 0.3), 1.3, _c("nose", col, mono))
	elif slimegirl:
		# hair of goo: a glossy cap that sags into drips at the back, a
		# droplet bobbing on top like a stray lock
		var ghr := _c("hair", col, mono)
		var gb6 := sin(t * 2.4)
		_circ(head + Vector2(-1.2, -1.5), 3.0, ghr)
		_poly([head + Vector2(-3.6, -1.4), head + Vector2(-0.8, 0.4), head + Vector2(-2.0, 5.6), head + Vector2(-4.4, 7.0 + gb6 * 0.6),
			head + Vector2(-5.8 - hf * 0.3, 3.6)], ghr)
		_circ(head + Vector2(-4.4, 7.4 + gb6 * 0.6), 0.9, ghr)
		_poly([head + Vector2(0.0, -3.6), head + Vector2(3.0, -2.8), head + Vector2(1.8, -1.9)], ghr)
		_line(head + Vector2(-0.6, -4.2), head + Vector2(0.8, -6.2 + gb6 * 0.5), ghr, 0.6)
		_circ(head + Vector2(1.0, -6.6 + gb6 * 0.5), 0.9, ghr)
		if not mono:
			_line(head + Vector2(-2.8, -3.0), head + Vector2(-0.8, -4.0), Color(1, 1, 1, 0.6 * col.a), 0.6)
			_circ(head + Vector2(2.0, -0.4), 0.9, _c("eye", col, mono))
			draw_rect(Rect2(_tp(head + Vector2(1.8, -1.0)), Vector2(1, 1)), Color(1, 1, 1, col.a))
	elif judge:
		# a long white wig: a smooth crown, rows of tight curls hanging to the
		# shoulders behind; heavy brows
		var wg := _c("hair", col, mono)
		_circ(head + Vector2(-1.0, -1.4), 3.4, wg)
		_poly([head + Vector2(-3.6, -2.0), head + Vector2(-0.4, -1.0), head + Vector2(-1.0, 6.4), head + Vector2(-5.0, 6.0)], wg)
		for i in 3:
			for j in 2:
				_circ(head + Vector2(-4.4 + j * 2.6, 0.6 + i * 2.2), 1.2, wg)
		if not mono:
			for i in 3:
				_line(head + Vector2(-5.2, 0.6 + i * 2.2), head + Vector2(-0.8, 0.6 + i * 2.2), wg.darkened(0.15), 0.3)
		_line(head + Vector2(1.6, -1.8), head + Vector2(3.6, -1.6), wg.darkened(0.3) if not mono else wg, 0.6)
	elif demon:
		# long white hair swept back, a pointed ear, two great black horns
		# curving back from the brow, eyes burning red
		var dhr := _c("hair", col, mono)
		_circ(head + Vector2(-1.8, -1.2), 2.6, dhr)
		_poly([head + Vector2(-3.4, -2.6), head + Vector2(-1.0, 0.4), head + Vector2(-5.0, 6.0), head + Vector2(-8.4 - hf * 0.4, 4.6)], dhr)
		_poly([head + Vector2(-0.4, -0.2), head + Vector2(-3.8, -2.8), head + Vector2(-1.0, 1.2)], _c("skin", col, mono))
		var dhn := _c("horn", col, mono)
		for k in 2:
			var ho := Vector2(1.4, 0.2) if k == 0 else Vector2.ZERO
			var hcn := dhn.darkened(0.3) if (k == 0 and not mono) else dhn
			_poly([head + ho + Vector2(0.2, -3.2), head + ho + Vector2(2.0, -3.6), head + ho + Vector2(1.6, -7.4), head + ho + Vector2(-0.6, -10.2),
				head + ho + Vector2(-3.4, -11.6), head + ho + Vector2(-1.4, -9.0), head + ho + Vector2(-0.4, -6.0)], hcn)
			if k == 1 and not mono:
				_line(head + Vector2(1.4, -4.0), head + Vector2(-0.2, -9.6), hcn.lightened(0.3), 0.5)
		if not mono:
			var dgl := _c("glow", col, mono)
			draw_circle(_tp(head + Vector2(2.6, -0.8)), 2.0, Color(dgl.r, dgl.g, dgl.b, 0.25 * col.a))
			draw_rect(Rect2(_tp(head + Vector2(2.0, -1.2)), Vector2(2, 1)), dgl)
	elif deathknight:
		# a black horned helm with a bone face-plate, the eye slits burning
		var dkh := _c("helm", col, mono)
		var dho := _c("horn", col, mono)
		_line(head + Vector2(-1.0, -3.2), head + Vector2(-5.0, -5.6), dho, 1.4)
		_line(head + Vector2(-5.0, -5.6), head + Vector2(-7.6 - hf * 0.2, -4.0), dho, 1.0)
		_circ(head + Vector2(-0.3, -0.5), 3.8, dkh)
		_poly([head + Vector2(-3.2, 0.2), head + Vector2(4.0, -0.4), head + Vector2(3.6, 3.8), head + Vector2(1.2, 4.6), head + Vector2(-2.6, 3.8)], dkh)
		_poly([head + Vector2(1.0, -2.2), head + Vector2(4.2, -2.2), head + Vector2(4.0, 2.6), head + Vector2(2.2, 3.6), head + Vector2(1.0, 2.0)], _c("mask", col, mono))
		_line(head + Vector2(-3.4, -2.6), head + Vector2(2.6, -3.9), dkh.lightened(0.18), 0.8)
		_line(head + Vector2(1.2, -2.6), head + Vector2(2.6, -6.0), dho, 0.9)
		if not mono:
			var gl := _c("glow", col, mono)
			draw_circle(_tp(head + Vector2(3.0, -0.6)), 2.4, Color(gl.r, gl.g, gl.b, 0.25 * col.a))
			draw_rect(Rect2(_tp(head + Vector2(2.0, -1.0)), Vector2(2, 1)), gl)
			_line(head + Vector2(2.2, 2.0), head + Vector2(4.0, 2.0), Color(0.08, 0.06, 0.1, col.a), 0.4)
	elif blacksmith:
		# a bald crown, a fringe at the back, heavy brows, a bushy black beard,
		# a smudge of soot on the cheek
		var bh2 := _c("hair", col, mono)
		_circ(head + Vector2(-2.6, 0.4), 1.6, bh2)
		_line(head + Vector2(0.8, -1.6), head + Vector2(3.2, -1.4), bh2, 0.8)
		_poly([head + Vector2(-1.6, 0.6), head + Vector2(3.8, 0.6), head + Vector2(4.0, 3.6), head + Vector2(2.0, 6.0), head + Vector2(-0.6, 5.0)], _c("beard", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(0.4, -0.2)), Vector2(1, 1)), Color(0.15, 0.12, 0.1, 0.6 * col.a))
			draw_rect(Rect2(_tp(head + Vector2(-0.6, -2.4)), Vector2(1, 1)), Color(1, 1, 1, 0.3 * col.a))
	elif farmer:
		# tousled hair under a wide straw hat with a red band, a stalk of
		# straw in the corner of the mouth
		var fs := _c("straw", col, mono)
		_circ(head + Vector2(-1.4, -0.4), 2.6, _c("hair", col, mono))
		_poly([head + Vector2(-3.0, -2.6), head + Vector2(2.6, -3.0), head + Vector2(2.0, -5.8), head + Vector2(-2.4, -5.4)], fs)
		_line(head + Vector2(-2.9, -3.2), head + Vector2(2.6, -3.6), _c("band", col, mono), 0.9)
		_line(head + Vector2(-6.8, -2.0), head + Vector2(6.4, -2.9), fs, 1.4)
		if not mono:
			_line(head + Vector2(-6.4, -1.6), head + Vector2(6.0, -2.4), fs.darkened(0.2), 0.4)
		_line(head + Vector2(3.0, 2.0), head + Vector2(6.4, 2.8), fs, 0.5)
	elif exorcist:
		# short grey hair, then a black biretta: a square cap with three ridges
		# and a pompom on top
		var xh := _c("hair", col, mono)
		_circ(head + Vector2(-1.6, -1.2), 2.4, xh)
		_line(head + Vector2(-2.8, 1.4), head + Vector2(-3.0, -0.4), xh, 1.0)
		var bh := _c("helm", col, mono)
		_poly([head + Vector2(-3.4, -1.8), head + Vector2(3.0, -2.4), head + Vector2(2.8, -5.0), head + Vector2(-3.2, -4.6)], bh)
		_line(head + Vector2(-2.0, -4.6), head + Vector2(-2.2, -6.2), bh, 1.0)
		_line(head + Vector2(0.0, -4.8), head + Vector2(0.0, -6.4), bh, 1.0)
		_line(head + Vector2(2.0, -4.9), head + Vector2(2.2, -6.2), bh, 1.0)
		_circ(head + Vector2(0.0, -6.6), 1.0, _c("stole", col, mono))
	elif kiba:
		# a menpo over the lower face, then the kabuto: a dark bowl, a flared
		# neck guard in tiers, turned-back side wings and a gold forked crest
		var kh := _c("helm", col, mono)
		_poly([head + Vector2(0.6, 0.6), head + Vector2(3.9, 0.2), head + Vector2(3.6, 3.2), head + Vector2(0.4, 3.6)], _c("menpo", col, mono))
		_line(head + Vector2(1.8, 1.6), head + Vector2(4.2, 2.6), _c("band", col, mono), 0.5)
		for i in 3:
			var sy2 := -1.4 + i * 1.6
			_line(head + Vector2(-2.6, sy2), head + Vector2(-5.6 - i * 0.6 - hf * 0.2, sy2 + 1.6), kh, 1.4)
			_line(head + Vector2(-3.0, sy2 + 0.6), head + Vector2(-5.6 - i * 0.6 - hf * 0.2, sy2 + 2.2), _c("lace", col, mono), 0.4)
		_poly([head + Vector2(-3.6, -0.8), head + Vector2(3.6, -1.6), head + Vector2(2.6, -4.2), head + Vector2(-0.2, -5.0), head + Vector2(-3.0, -3.6)], kh)
		_poly([head + Vector2(2.6, -1.6), head + Vector2(4.6, -3.0), head + Vector2(3.2, -0.6)], kh)
		_line(head + Vector2(2.6, -1.6), head + Vector2(4.6, -3.0), _c("gold", col, mono), 0.5)
		var kg := _c("gold", col, mono)
		_line(head + Vector2(2.4, -2.6), head + Vector2(5.4, -8.6), kg, 0.9)
		_line(head + Vector2(1.6, -2.8), head + Vector2(0.6, -9.2), kg, 0.9)
		_circ(head + Vector2(2.0, -2.4), 0.8, kg)
	elif druid:
		# long white hair under a crown of oak leaves with acorns
		var dh := _c("hair", col, mono)
		_circ(head + Vector2(-1.0, -1.0), 3.0, dh)
		_poly([head + Vector2(-1.0, -3.5), head + Vector2(2.4, -2.6), head + Vector2(1.0, -1.6)], dh)
		var dl := _c("leaf", col, mono)
		for i in 5:
			var lx := -3.4 + i * 1.6
			var lc2 := head + Vector2(lx, -2.6 - absf(lx) * 0.08)
			_poly([lc2 + Vector2(-0.9, 0.2), lc2 + Vector2(0.1, -1.6), lc2 + Vector2(0.9, 0.2), lc2 + Vector2(0, 0.8)], dl)
		_circ(head + Vector2(-1.0, -2.1), 0.5, _c("acorn", col, mono))
		_circ(head + Vector2(2.2, -2.5), 0.5, _c("acorn", col, mono))
	elif immortal:
		# thick curled black hair bound with a twisted cord fillet, a long
		# squared beard in rows of curls, a gold earring, kohl at the eye
		var ih := _c("hair", col, mono)
		_circ(head + Vector2(-1.0, -0.6), 3.1, ih)
		_circ(head + Vector2(-3.0, 1.4), 1.8, ih)
		_poly([head + Vector2(0.2, 1.0), head + Vector2(3.6, 1.2), head + Vector2(3.4, 5.0), head + Vector2(0.6, 5.6)], ih)
		if not mono:
			for i in 3:
				_line(head + Vector2(0.8, 2.2 + i * 1.1), head + Vector2(3.2, 2.2 + i * 1.1), ih.lightened(0.18), 0.4)
		_line(head + Vector2(-3.6, -1.8), head + Vector2(3.0, -2.2), _c("trim", col, mono), 1.0)
		_line(head + Vector2(-3.4, -1.6), head + Vector2(-6.0 - hf * 0.5, 0.8 + sin(t * 5.0) * 0.5), _c("trim", col, mono), 0.6)
		_circ(head + Vector2(-0.6, 1.4), 0.6, _c("gold", col, mono))
		if not mono:
			_line(head + Vector2(1.0, -0.4), head + Vector2(3.4, -0.5), Color(0.06, 0.05, 0.1, col.a), 0.5)
	elif lord:
		# swept blue-black hair and a thin gold circlet with a red gem
		var lh := _c("hair", col, mono)
		_circ(head + Vector2(-1.2, -1.2), 2.9, lh)
		_poly([head + Vector2(-1.0, -3.6), head + Vector2(3.0, -2.8), head + Vector2(2.4, -1.4), head + Vector2(0.6, -2.0)], lh)
		_poly([head + Vector2(-3.4, -1.2), head + Vector2(-5.6 - hf * 0.5, 1.0), head + Vector2(-3.0, 1.6)], lh)
		_line(head + Vector2(-3.2, -2.3), head + Vector2(3.2, -2.7), _c("gold", col, mono), 0.8)
		_poly([head + Vector2(1.6, -2.7), head + Vector2(2.2, -4.0), head + Vector2(2.8, -2.8)], _c("gold", col, mono))
		_circ(head + Vector2(2.2, -2.6), 0.5, _c("gem", col, mono))
	elif pharaoh:
		# the nemes: a striped headcloth with lappets falling over the
		# shoulders and a tail behind, a gold cobra at the brow; a false beard,
		# kohl round the eye
		var nb := _c("helm", col, mono)
		var ng := _c("gold", col, mono)
		_poly([head + Vector2(-2.0, -3.4), head + Vector2(-6.0 - hf * 0.3, 3.4), head + Vector2(-4.0, 4.2), head + Vector2(-1.8, 1.0)], nb)
		_poly([head + Vector2(-3.4, -3.0), head + Vector2(2.8, -3.6), head + Vector2(3.4, -1.6), head + Vector2(1.0, -1.4),
			head + Vector2(0.2, 3.8), head + Vector2(-2.0, 4.6), head + Vector2(-3.8, 0.6)], ng)
		for i in 4:
			var sy := -2.4 + i * 1.7
			_line(head + Vector2(-3.6 + i * 0.2, sy), head + Vector2(0.4 - i * 0.3, sy - 0.6 + i * 0.5), nb, 0.7)
		_line(head + Vector2(-3.2, -3.2), head + Vector2(3.0, -3.8), nb, 0.8)
		_line(head + Vector2(3.2, -3.0), head + Vector2(3.6, -4.8), ng, 0.8)
		_circ(head + Vector2(3.6, -5.0), 0.6, ng)
		_line(head + Vector2(2.8, 2.4), head + Vector2(3.0, 5.4), _c("hair", col, mono), 1.0)
		if not mono:
			_line(head + Vector2(1.0, -0.4), head + Vector2(3.4, -0.5), Color(0.06, 0.05, 0.1, col.a), 0.6)
	elif landsknecht:
		# a great forked ginger beard and moustache; a wide slashed beret
		# tipped over the brow, loaded with ostrich plumes
		var bh := _c("hair", col, mono)
		_circ(head + Vector2(-1.6, -0.6), 2.6, bh)
		_poly([head + Vector2(0.2, 1.0), head + Vector2(3.8, 0.8), head + Vector2(3.6, 3.4), head + Vector2(2.2, 5.8),
			head + Vector2(1.3, 4.4), head + Vector2(0.2, 6.0), head + Vector2(-0.8, 3.2)], bh)
		_line(head + Vector2(1.4, 1.1), head + Vector2(4.5, 1.5), bh.darkened(0.2), 0.8)
		var pw := sin(t * 4.0) * 0.5
		var bt := _c("helm", col, mono)
		_poly([head + Vector2(-6.8, -2.4), head + Vector2(-3.4, -5.4), head + Vector2(2.6, -5.8), head + Vector2(6.6, -3.6),
			head + Vector2(4.0, -2.2), head + Vector2(-4.0, -1.6)], bt)
		for i in 3:
			_line(head + Vector2(-3.2 + i * 2.6, -5.0), head + Vector2(-2.8 + i * 2.6, -2.6), _c("tunic", col, mono), 0.6)
		# ostrich plumes laid over the brim, sweeping back and drooping
		var tips := [Vector2(-11.0, -6.4), Vector2(-12.0, -3.6), Vector2(-9.6, -0.8)]
		for i in 3:
			var r0 := head + Vector2(-1.6 + i * 0.4, -5.6 + i * 0.6)
			var tp2: Vector2 = head + tips[i] + Vector2(-hf, pw * (1.0 + i * 0.3))
			var mid := r0.lerp(tp2, 0.5) + Vector2(0, -1.6)
			_poly_safe([r0, mid + Vector2(0, -1.0), tp2, mid + Vector2(0, 0.9)], _c("plume2" if i == 1 else "plume", col, mono))
	elif cowboy:
		# a drooping moustache and a ten-gallon hat: a tall creased crown, a
		# wide brim rolled up at the sides, a band with a silver concho
		var ch := _c("hair", col, mono)
		_circ(head + Vector2(-1.7, -0.6), 2.5, ch)
		_line(head + Vector2(1.6, 1.6), head + Vector2(3.8, 1.4), ch, 0.9)
		_line(head + Vector2(3.6, 1.4), head + Vector2(3.9, 3.0), ch, 0.7)
		var hc8 := _c("helm", col, mono)
		_poly([head + Vector2(-3.0, -2.2), head + Vector2(2.8, -2.6), head + Vector2(2.6, -6.8), head + Vector2(1.0, -6.0),
			head + Vector2(-0.4, -6.6), head + Vector2(-2.6, -6.4)], hc8)
		_line(head + Vector2(-2.9, -3.0), head + Vector2(2.8, -3.4), _c("hatband", col, mono), 0.8)
		if not mono:
			_circ(head + Vector2(0.4, -3.2), 0.45, Color(0.85, 0.88, 0.92, col.a))
		_poly([head + Vector2(-7.4, -4.0), head + Vector2(-5.2, -2.0), head + Vector2(5.0, -2.6), head + Vector2(7.2, -4.6),
			head + Vector2(5.4, -3.4), head + Vector2(-5.4, -2.8)], hc8)
	elif adventurer:
		# an auburn ponytail under a pith helmet: a pale dome, a brim all
		# round, a khaki band
		var ah := _c("hair", col, mono)
		_circ(head + Vector2(-1.4, -0.4), 2.6, ah)
		_poly([head + Vector2(-2.6, -1.4), head + Vector2(-6.2 - hf * 0.6, 2.4 + sin(t * 5.0) * 0.4),
			head + Vector2(-4.8 - hf * 0.5, 3.6), head + Vector2(-2.4, 0.6)], ah)
		var ph2 := _c("helm", col, mono)
		_poly([head + Vector2(-6.0, -1.8), head + Vector2(5.8, -2.4), head + Vector2(5.2, -1.3), head + Vector2(-5.6, -0.8)], ph2.darkened(0.12))
		_poly([head + Vector2(-4.0, -1.9), head + Vector2(-3.6, -4.6), head + Vector2(-1.4, -6.2), head + Vector2(1.6, -6.2),
			head + Vector2(3.8, -4.6), head + Vector2(4.2, -2.3)], ph2)
		_line(head + Vector2(-3.9, -2.7), head + Vector2(4.1, -3.1), _c("hatband", col, mono), 0.8)
	elif yeti:
		# a shaggy domed head: tufts on the crown, short horns, and a flat
		# blue-grey face with a heavy brow, small dark eyes and a fanged mouth
		var fz := _c("hair", col, mono)
		var hz := _c("horn", col, mono)
		_line(head + Vector2(-1.4, -3.0), head + Vector2(-3.4, -5.0), hz.darkened(0.25), 1.3)
		_line(head + Vector2(-3.4, -5.0), head + Vector2(-2.6, -6.6), hz.darkened(0.25), 0.9)
		var hcz := head + Vector2(-0.8, -0.8)
		_circ(hcz, 4.0, fz)
		for i in 5:
			var ta := deg_to_rad(-170.0 + i * 30.0)
			var tq := hcz + Vector2.from_angle(ta) * 3.6
			_poly([tq + Vector2.from_angle(ta - 0.6), tq + Vector2.from_angle(ta) * 2.0, tq + Vector2.from_angle(ta + 0.6)], fz)
		_poly([head + Vector2(0.6, -1.6), head + Vector2(3.8, -1.4), head + Vector2(4.0, 2.4), head + Vector2(2.6, 3.4), head + Vector2(0.6, 2.8)], _c("muzzle", col, mono))
		_line(head + Vector2(0.3, -1.9), head + Vector2(4.1, -1.7), fz, 1.0)
		_line(head + Vector2(0.6, -3.4), head + Vector2(2.6, -5.4), hz, 1.4)
		_line(head + Vector2(2.6, -5.4), head + Vector2(1.8, -7.0), hz, 1.0)
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(2.4, -0.7)), Vector2(1, 1)), Color(0.04, 0.06, 0.1, col.a))
			_line(head + Vector2(1.6, 1.7), head + Vector2(3.8, 1.5), Color(0.1, 0.08, 0.12, col.a), 0.6)
			_poly([head + Vector2(2.0, 1.5), head + Vector2(2.7, 1.5), head + Vector2(2.35, 2.6)], Color(1, 1, 1, col.a))
			_poly([head + Vector2(3.0, 1.4), head + Vector2(3.6, 1.4), head + Vector2(3.3, 2.4)], Color(1, 1, 1, col.a))
	elif minotaur:
		# a bull's head that tilts with her lunge: ear, forelock, muzzle with a
		# gold nose ring, and two curving horns, the far one darker
		var lr := lean * 0.6
		var H := func(v: Vector2) -> Vector2: return head + v.rotated(lr)
		var fur := _c("skin", col, mono)
		var hn := _c("horn", col, mono)
		# a lyre of horns: the near one sweeps back then hooks up and forward,
		# the far one sweeps forward then hooks up and back
		var hseg := [Vector2(-0.4, -3.0), Vector2(-3.0, -4.6), Vector2(-3.4, -7.4), Vector2(-1.4, -9.4)]
		var fseg := [Vector2(1.0, -3.0), Vector2(3.6, -4.4), Vector2(4.4, -7.0), Vector2(3.0, -9.0)]
		for i in 3:
			_line(H.call(fseg[i]), H.call(fseg[i + 1]), hn.darkened(0.3), 1.7 - i * 0.45)
		_poly([H.call(Vector2(-2.4, -1.4)), H.call(Vector2(-6.2, -0.2)), H.call(Vector2(-2.8, 0.8))], fur)
		_circ(H.call(Vector2(0, 0)), 3.7, fur)
		_poly([H.call(Vector2(1.4, -1.4)), H.call(Vector2(5.8, -0.2)), H.call(Vector2(6.2, 3.0)), H.call(Vector2(1.4, 3.8))], _c("muzzle", col, mono))
		_poly([H.call(Vector2(-1.2, -3.4)), H.call(Vector2(1.6, -3.2)), H.call(Vector2(0.4, -1.2))], _c("hair", col, mono))
		for i in 3:
			_line(H.call(hseg[i]), H.call(hseg[i + 1]), hn, 2.0 - i * 0.5)
		if not mono:
			_circ(H.call(Vector2(5.4, 1.0)), 0.5, Color(0.15, 0.08, 0.06, col.a))
			_line(H.call(Vector2(1.0, -1.4)), H.call(Vector2(2.6, -1.6)), Color(0.1, 0.05, 0.05, col.a), 0.5)
		_circ(H.call(Vector2(5.9, 3.2)), 1.0, _c("gold", col, mono))
		_circ(H.call(Vector2(5.9, 3.2)), 0.45, _c("muzzle", col, mono))
		if minoknight:
			# a steel chanfron over brow and nose, riveted, with eye slots
			var cfh := _c("helm", col, mono)
			_poly([H.call(Vector2(-1.6, -3.6)), H.call(Vector2(2.4, -3.4)), H.call(Vector2(5.6, -0.6)), H.call(Vector2(5.2, 0.6)),
				H.call(Vector2(1.6, 0.4)), H.call(Vector2(-1.8, -1.0))], cfh)
			if not mono:
				_line(H.call(Vector2(0.6, -1.0)), H.call(Vector2(2.2, -1.2)), Color(1.0, 0.3, 0.2, col.a), 0.6)
				_circ(H.call(Vector2(3.6, -1.6)), 0.35, cfh.lightened(0.4))
				_circ(H.call(Vector2(-0.6, -2.6)), 0.35, cfh.lightened(0.4))
		_tip = _tp(H.call(fseg[3]))
	elif gunslinger:
		# stubble, and a wide-brimmed hat with a pinched crown, its brim curled up at the sides
		_circ(head + Vector2(-1.7, -0.8), 2.5, _c("hair", col, mono))
		if not mono:
			_line(head + Vector2(1.0, 2.6), head + Vector2(3.0, 2.2), _c("hair", col, mono).lightened(0.15), 0.6)
		var hc9 := _c("helm", col, mono)
		_poly([head + Vector2(-2.8, -2.2), head + Vector2(2.6, -2.6), head + Vector2(2.0, -5.4), head + Vector2(0.0, -4.8),
			head + Vector2(-2.2, -5.4)], hc9)
		_line(head + Vector2(-2.7, -2.6), head + Vector2(2.6, -3.0), _c("band", col, mono).darkened(0.3), 0.7)
		_poly([head + Vector2(-6.4, -2.8), head + Vector2(-4.6, -1.8), head + Vector2(4.2, -2.4), head + Vector2(6.0, -3.6),
			head + Vector2(4.6, -2.9), head + Vector2(-4.8, -2.4)], hc9)
	elif martial:
		# a black top-knot and a red headband with long tails streaming behind
		var mh3 := _c("hair", col, mono)
		_circ(head + Vector2(-1.9, -1.5), 2.4, mh3)
		_poly([head + Vector2(-1.0, -3.4), head + Vector2(2.6, -2.6), head + Vector2(0.6, -1.8)], mh3)
		_circ(head + Vector2(-1.4, -4.2), 1.2, mh3)
		var hb2 := _c("band", col, mono)
		_line(head + Vector2(-3.2, -1.7), head + Vector2(3.1, -2.1), hb2, 1.0)
		_line(head + Vector2(-3.0, -1.6), head + Vector2(-8.5 - hf * 1.2, -0.4 + sin(t * 7.0) * 1.0), hb2, 0.8)
		_line(head + Vector2(-3.0, -1.4), head + Vector2(-7.5 - hf * 1.1, 1.6 + sin(t * 7.0 + 1.2) * 1.0), hb2, 0.7)
	elif bayonet:
		# powdered hair tied back in a queue, under a black tricorne with gold lace
		_circ(head + Vector2(-1.8, -0.8), 2.3, _c("hair", col, mono))
		_line(head + Vector2(-2.8, 0.0), head + Vector2(-4.2 - hf * 0.3, 3.4), _c("hair", col, mono), 1.1)
		_circ(head + Vector2(-3.3, 0.9), 0.6, _c("band", col, mono))
		var tc4 := _c("helm", col, mono)
		_poly([head + Vector2(-5.6, -1.6), head + Vector2(5.0, -2.4), head + Vector2(2.6, -4.6), head + Vector2(-0.4, -6.4),
			head + Vector2(-3.6, -4.8)], tc4)
		_line(head + Vector2(-5.6, -1.7), head + Vector2(5.0, -2.5), _c("gold", col, mono), 0.6)
		_line(head + Vector2(5.0, -2.5), head + Vector2(2.6, -4.6), _c("gold", col, mono), 0.5)
		_circ(head + Vector2(-0.6, -3.4), 0.7, _c("cross", col, mono))  # cockade
	elif artificer:
		# blonde curls under a leather aviator cap with an ear flap, brass
		# goggles pushed up on the brow
		var ah := _c("hair", col, mono)
		_circ(head + Vector2(-1.4, 0.4), 2.8, ah)
		_circ(head + Vector2(-3.2, 2.6), 1.4, ah)
		var lc2 := _c("helm", col, mono)
		_poly_safe([head + Vector2(-3.6, -0.2), head + Vector2(-2.4, -3.6), head + Vector2(1.2, -4.0), head + Vector2(3.2, -2.4),
			head + Vector2(2.6, -1.6), head + Vector2(-1.2, -1.2), head + Vector2(-1.4, 2.4), head + Vector2(-3.0, 2.2)], lc2)
		_line(head + Vector2(-3.4, -1.8), head + Vector2(2.8, -2.8), _c("gold", col, mono).darkened(0.35), 0.6)
		var gp := head + Vector2(1.8, -3.0)
		_circ(gp, 1.3, _c("gold", col, mono))
		_circ(gp, 0.75, _c("lens", col, mono))
		_circ(gp + Vector2(-2.2, -0.2), 1.1, _c("gold", col, mono).darkened(0.2))
		if not mono:
			draw_rect(Rect2(_tp(gp + Vector2(-0.3, -0.5)), Vector2(1, 1)), Color(1, 1, 1, col.a))
	elif crossbow:
		# a steel kettle hat with a broad brim over a coif
		_circ(head + Vector2(-1.7, -0.4), 2.5, _c("tunic2", col, mono))
		var kh := _c("helm", col, mono)
		_poly([head + Vector2(-2.8, -1.8), head + Vector2(2.6, -2.2), head + Vector2(1.6, -5.2), head + Vector2(-1.9, -5.0)], kh)
		_poly([head + Vector2(-5.4, -0.8), head + Vector2(5.0, -1.6), head + Vector2(4.4, -2.6), head + Vector2(-4.8, -2.0)], kh)
		_line(head + Vector2(-0.4, -5.0), head + Vector2(0.0, -2.2), kh.lightened(0.2), 0.5)
	elif lizard or kobold or lizfolk:
		# crest spines down the back of the skull, a long snout with a hinged
		# lower jaw, teeth when it gapes, a forked tongue, a slit-pupilled eye
		var sk2 := _c("skin", col, mono)
		var cr := _c("crest", col, mono)
		for i in 4:
			var cb := head + Vector2(-0.6 - i * 1.5, -3.0 + i * 1.5)
			_poly([cb, cb + Vector2(-1.6 - hf * 0.1, -2.6 + i * 0.3), cb + Vector2(-1.4, 0.4)], cr)
		var jaw := clampf(float(p.get("jaw", 0.0)), 0.0, 1.0)
		var hinge2 := head + Vector2(0.8, 1.2)
		var jd2 := Vector2(1, 0).rotated(jaw * 0.75)
		var jp2 := Vector2(-jd2.y, jd2.x)
		if jaw > 0.15 and not mono:
			_poly([hinge2, head + Vector2(8.2, 0.9), hinge2 + jd2 * 7.0], Color(0.5, 0.1, 0.14, col.a))
			for i in 3:
				var ut := head + Vector2(3.2 + i * 1.6, 0.9)
				_poly([ut, ut + Vector2(0.9, 0), ut + Vector2(0.45, 1.3)], Color(1, 0.98, 0.9, col.a))
				var lt := hinge2 + jd2 * (2.8 + i * 1.6)
				_poly([lt, lt + jd2 * 0.9, lt + jd2 * 0.45 - jp2 * 1.3], Color(1, 0.98, 0.9, col.a))
		if p.get("tongue", false) and not mono:
			var tg := Color(0.85, 0.25, 0.35, col.a)
			var tq := hinge2 + jd2 * 6.0 + Vector2(4.0 + sin(t * 40.0) * 0.8, 0.2)
			_line(hinge2 + jd2 * 3.0, tq, tg, 0.6)
			_line(tq, tq + Vector2(1.4, -0.8), tg, 0.5)
			_line(tq, tq + Vector2(1.4, 0.8), tg, 0.5)
		_poly([head + Vector2(-1.0, -2.8), head + Vector2(3.0, -2.6), head + Vector2(8.0, -0.4), head + Vector2(8.4, 1.0),
			hinge2 + Vector2(0, -0.2), head + Vector2(-1.6, 0.8)], sk2)
		_poly([hinge2, hinge2 + jd2 * 7.0, hinge2 + jd2 * 6.6 + jp2 * 1.3, hinge2 + jp2 * 1.9], _c("belly", col, mono))
		_circ(head + Vector2(7.4, -0.5), 0.35, _c("crest", col, mono).darkened(0.5))
		_circ(head + Vector2(1.5, -1.3), 1.0, _c("eye", col, mono))
		if not mono:
			_line(head + Vector2(1.5, -2.0), head + Vector2(1.5, -0.6), Color(0.05, 0.05, 0.02, col.a), 0.45)
		_tip = _tp(head + Vector2(8.0, 1.0))
		if kobold:
			# stubby horns swept back, and a stub of candle stuck to the skull
			var kh2 := _c("horn", col, mono)
			_line(head + Vector2(-0.6, -2.6), head + Vector2(-3.4, -4.4), kh2, 1.1)
			_line(head + Vector2(-3.4, -4.4), head + Vector2(-4.6, -4.0), kh2, 0.7)
			var cdl := head + Vector2(0.6, -3.0)
			_line(cdl, cdl + Vector2(0, -2.4), _c("wax", col, mono), 1.3)
			if not mono:
				var fk2 := sin(t * 19.0) * 0.3
				draw_circle(_tp(cdl + Vector2(0, -3.6)), 3.2, Color(1.0, 0.7, 0.3, 0.16 * col.a))
				_poly([cdl + Vector2(-0.6, -2.5), cdl + Vector2(0.6, -2.5), cdl + Vector2(fk2, -4.6)], Color(1.0, 0.75, 0.25, col.a))
				draw_rect(Rect2(_tp(cdl + Vector2(-0.5, -3.4)), Vector2(1, 1)), Color(1, 1, 0.8, col.a))
			if koboldshaman:
				_batch9_head(head, p, hf, col, mono)
		if kooka:
			# a battered witch's hat jammed on over the crest, the cone bent and
			# patched, a feather and a little bone charm in the band
			var wh := _c("helm", col, mono)
			_poly([head + Vector2(-3.4, -2.8), head + Vector2(2.8, -3.6), head + Vector2(0.8, -7.0),
				head + Vector2(-1.4 - hf * 0.3, -9.2), head + Vector2(-6.0 - hf * 0.6, -10.4), head + Vector2(-2.8, -7.4)], wh)
			_line(head + Vector2(-6.4, -2.4), head + Vector2(4.8, -3.6), wh, 1.4)
			_line(head + Vector2(-3.2, -3.4), head + Vector2(2.6, -4.2), _c("band", col, mono), 1.0)
			if not mono:
				_line(head + Vector2(-1.4, -6.2), head + Vector2(0.4, -5.8), wh.lightened(0.25), 0.9)
			_line(head + Vector2(-2.4, -3.8), head + Vector2(-5.4 - hf * 0.4, -7.2), _c("feather", col, mono), 0.8)
			_circ(head + Vector2(1.6, -4.0), 0.6, _c("bone", col, mono))
		elif lizbandit:
			# a red scarf knotted round the skull, its tails streaming, and a
			# black patch over the eye
			var scf := _c("scarf", col, mono)
			_poly([head + Vector2(-2.8, -3.4), head + Vector2(2.8, -3.0), head + Vector2(3.2, -1.8), head + Vector2(-3.0, -1.2)], scf)
			_line(head + Vector2(-2.8, -2.4), head + Vector2(-6.6 - hf, -0.8 + sin(t * 6.0)), scf, 1.0)
			_line(head + Vector2(-2.8, -2.0), head + Vector2(-5.8 - hf, 1.2 + sin(t * 6.0 + 1.0)), scf, 0.8)
			if not mono:
				_circ(head + Vector2(1.5, -1.3), 1.2, Color(0.08, 0.06, 0.05, col.a))
				_line(head + Vector2(-0.6, -2.8), head + Vector2(3.6, 0.4), Color(0.08, 0.06, 0.05, col.a), 0.4)
	elif goblin:
		# a scraggly tuft, huge pointed ears, a long hooked nose, two tusks
		# poking up from an underbite, big yellow eyes
		var gs := _c("skin", col, mono)
		_poly([head + Vector2(0.2, -2.6), head + Vector2(-3.8 - hf * 0.2, -8.0), head + Vector2(-1.4, -2.0)], gs.darkened(0.2))
		var hc8 := _c("hair", col, mono)
		_line(head + Vector2(-0.8, -3.0), head + Vector2(-2.6, -5.2), hc8, 0.8)
		_line(head + Vector2(0.2, -3.2), head + Vector2(-0.4, -5.8), hc8, 0.8)
		_poly([head + Vector2(-1.4, -1.4), head + Vector2(-9.4 - hf * 0.3, -4.6), head + Vector2(-8.0, -2.6),
			head + Vector2(-1.8, 1.0)], gs)
		if not mono:
			_line(head + Vector2(-2.4, -0.6), head + Vector2(-7.6 - hf * 0.3, -3.6), _c("ear", col, mono), 0.6)
		_poly([head + Vector2(2.4, -1.4), head + Vector2(6.4, 0.8), head + Vector2(5.8, 1.6), head + Vector2(2.8, 1.0)], gs)
		_circ(head + Vector2(1.6, -1.0), 1.0, _c("eye", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(1.8, -1.2)), Vector2(1, 1)), Color(0.05, 0.03, 0.02, col.a))
			_poly([head + Vector2(2.2, 2.8), head + Vector2(2.9, 2.8), head + Vector2(2.5, 1.6)], Color(1, 0.96, 0.82, col.a))
			_poly([head + Vector2(3.4, 2.7), head + Vector2(4.0, 2.7), head + Vector2(3.6, 1.8)], Color(1, 0.96, 0.82, col.a))
		if spiderrider:
			# a cap cut from a spider's shed skin, its dead eyes still on it
			_poly([head + Vector2(-3.8, -1.2), head + Vector2(3.4, -2.0), head + Vector2(2.6, -4.6), head + Vector2(-0.2, -5.6), head + Vector2(-3.2, -4.4)], _c("body2", col, mono))
			if not mono:
				for v in [Vector2(2.0, -3.4), Vector2(0.5, -3.9), Vector2(-1.1, -3.4)]:
					_circ(head + v, 0.6, _c("mark", col, mono))
		if imp:
			# two stubby horns
			var ihn := _c("horn", col, mono)
			_poly([head + Vector2(-1.2, -2.8), head + Vector2(0.6, -3.2), head + Vector2(-1.6, -6.6)], ihn)
			_poly([head + Vector2(1.4, -2.6), head + Vector2(3.0, -2.2), head + Vector2(2.6, -6.0)], ihn)
	elif bearmount:
		# a thick beard, and a bear-pelt hood: the bear's own head worn as a
		# cap, ears up, upper snout over the brow, the hide hanging down behind
		var pf := _c("pelt", col, mono)
		_poly([head + Vector2(0.4, 0.8), head + Vector2(3.6, 0.8), head + Vector2(2.8, 4.8), head + Vector2(0.0, 3.8)], _c("hair", col, mono))
		_poly([head + Vector2(-2.6, -1.4), head + Vector2(-6.0 - hf * 0.4, 6.0), head + Vector2(-2.6, 6.4), head + Vector2(-0.8, 1.0)], pf)
		_circ(head + Vector2(-0.4, -1.6), 3.4, pf)
		_circ(head + Vector2(-2.6, -4.4), 1.2, pf)
		_circ(head + Vector2(0.9, -4.8), 1.2, pf)
		_poly([head + Vector2(0.4, -3.8), head + Vector2(5.0, -2.8), head + Vector2(5.4, -1.2), head + Vector2(1.0, -1.0)], pf)
		_circ(head + Vector2(5.0, -2.2), 0.7, _c("mane", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(2.4, -1.1)), Vector2(1, 1)), Color(1, 0.97, 0.88, col.a))
			draw_rect(Rect2(_tp(head + Vector2(4.0, -1.0)), Vector2(1, 1)), Color(1, 0.97, 0.88, col.a))
	elif plaguedoc:
		# the beaked mask: pale waxed leather, a long hooked beak and round red
		# glass eyes, under a hood and a black wide-brimmed hat
		var mk2 := _c("mask", col, mono)
		_circ(head + Vector2(-0.8, -0.2), 3.4, _c("coat", col, mono))
		_circ(head + Vector2(0.5, -0.2), 2.9, mk2)
		_poly_safe([head + Vector2(2.2, -0.8), head + Vector2(6.0, 0.6), head + Vector2(9.0, 3.0), head + Vector2(9.2, 3.8),
			head + Vector2(6.0, 3.2), head + Vector2(2.0, 2.4)], mk2)
		_line(head + Vector2(3.0, 0.8), head + Vector2(8.4, 3.2), mk2.darkened(0.25), 0.4)
		_circ(head + Vector2(2.0, -0.9), 1.15, _c("gold", col, mono))
		_circ(head + Vector2(2.0, -0.9), 0.75, _c("lens", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(1.6, -1.4)), Vector2(1, 1)), Color(1, 0.85, 0.8, col.a))
		var pdh := _c("helm", col, mono)
		_poly_safe([head + Vector2(-6.0, -2.0), head + Vector2(6.0, -2.8), head + Vector2(6.2, -2.0), head + Vector2(-5.8, -1.2)], pdh)
		_poly([head + Vector2(-3.0, -2.3), head + Vector2(2.8, -2.7), head + Vector2(2.4, -6.4), head + Vector2(-2.6, -6.2)], pdh)
		_line(head + Vector2(-3.0, -2.9), head + Vector2(2.8, -3.3), _c("belt", col, mono), 0.7)
	elif witchhunter:
		# long grey hair, a red scarf drawn up over the mouth, and a wide
		# slouch hat with a silver band and buckle
		_circ(head + Vector2(-0.9, -0.8), 3.0, _c("hair", col, mono))
		var scf2 := _c("scarf", col, mono)
		_poly([head + Vector2(0.4, 0.4), head + Vector2(3.9, 0.2), head + Vector2(3.6, 3.2), head + Vector2(0.4, 3.4)], scf2)
		_line(head + Vector2(-1.0, 2.6), head + Vector2(-4.6 - hf * 0.5, 4.4 + sin(t * 6.0) * 0.6), scf2, 0.9)
		var wh := _c("helm", col, mono)
		_poly_safe([head + Vector2(-6.4, -1.2), head + Vector2(0.0, -2.4), head + Vector2(6.4, -2.2), head + Vector2(6.8, -1.2),
			head + Vector2(0.0, -1.4), head + Vector2(-6.2, -0.2)], wh)
		_poly([head + Vector2(-3.0, -1.9), head + Vector2(3.0, -2.3), head + Vector2(2.4, -5.6), head + Vector2(-2.4, -5.4)], wh)
		_line(head + Vector2(-3.0, -2.6), head + Vector2(3.0, -3.0), _c("band", col, mono), 0.8)
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(0.4, -3.2)), Vector2(1, 1)), _c("band", col, mono).lightened(0.3))
	elif ringmaster:
		# slicked dark hair, a curled waxed moustache, and a tall top hat
		# with a red band
		var rh := _c("hair", col, mono)
		_circ(head + Vector2(-1.0, -0.8), 2.9, rh)
		_line(head + Vector2(2.0, 1.6), head + Vector2(4.4, 1.2), rh, 0.8)
		_line(head + Vector2(4.4, 1.2), head + Vector2(5.0, 0.2), rh, 0.6)
		_line(head + Vector2(2.0, 1.6), head + Vector2(0.4, 1.0), rh, 0.7)
		_line(head + Vector2(0.4, 1.0), head + Vector2(0.2, 0.0), rh, 0.5)
		var th := _c("helm", col, mono)
		_line(head + Vector2(-3.6, -2.3), head + Vector2(3.8, -2.7), th, 1.0)
		_poly([head + Vector2(-2.4, -2.6), head + Vector2(2.6, -2.9), head + Vector2(2.8, -9.0), head + Vector2(-2.2, -8.8)], th)
		_line(head + Vector2(-2.4, -3.5), head + Vector2(2.6, -3.8), _c("band", col, mono), 1.2)
	elif deepcaller:
		# a deep ragged hood: nothing inside but dark and two glowing eyes;
		# pale tentacles hang from under it, writhing slowly
		var hdc2 := _c("hood", col, mono)
		_poly_safe([head + Vector2(-2.6, -2.0), head + Vector2(-6.4 - hf * 0.5, 3.4), head + Vector2(-5.2 - hf * 0.4, 4.4),
			head + Vector2(-3.8, 3.0), head + Vector2(-2.8, 5.0), head + Vector2(-1.0, 1.4)], hdc2)
		_circ(head + Vector2(-0.4, -0.6), 3.9, hdc2)
		_poly_safe([head + Vector2(3.6, -3.4), head + Vector2(5.0, -1.8), head + Vector2(3.2, -1.2)], hdc2)
		_poly([head + Vector2(0.8, -2.2), head + Vector2(3.8, -2.0), head + Vector2(3.6, 2.6), head + Vector2(0.6, 2.8)],
			col if mono else Color(0.03, 0.04, 0.05, col.a))
		if not mono:
			var ec := _c("glow", col, mono)
			draw_rect(Rect2(_tp(head + Vector2(1.6, -0.9)), Vector2(1, 1)), ec)
			draw_rect(Rect2(_tp(head + Vector2(3.0, -0.9)), Vector2(1, 1)), ec)
		var tn := _c("skin", col, mono)
		for i in 4:
			var t0 := head + Vector2(1.0 + i * 0.8, 2.4)
			var w := sin(t * 3.0 + i * 1.3)
			var t1 := t0 + Vector2(0.4 + w * 0.6, 2.0)
			var t2 := t1 + Vector2(-0.3 - w * 0.8, 2.0 + i * 0.4)
			_line(t0, t1, tn, 0.8)
			_line(t1, t2, tn, 0.6)
	elif kunoichi:
		# a high ponytail swinging behind, a red hair tie, and a dark half
		# mask over the nose and mouth
		var kh := _c("hair", col, mono)
		_circ(head + Vector2(-0.9, -1.0), 3.0, kh)
		_poly([head + Vector2(-0.8, -3.8), head + Vector2(3.2, -2.8), head + Vector2(3.2, -1.2), head + Vector2(0.4, -1.8)], kh)
		var pt := head + Vector2(-2.4, -3.4)
		var psw := sin(t * 5.0) * 0.8
		_poly_safe([pt + Vector2(0, -0.8), pt + Vector2(-4.0 - hf * 0.6, 1.0 + psw), pt + Vector2(-6.8 - hf, 5.2 + psw),
			pt + Vector2(-4.6 - hf * 0.6, 4.0 + psw), pt + Vector2(0.4, 0.9)], kh)
		_circ(pt, 0.8, _c("band", col, mono))
		_poly([head + Vector2(0.6, 0.0), head + Vector2(3.8, -0.2), head + Vector2(3.4, 3.2), head + Vector2(0.4, 3.4)], _c("mask", col, mono))
	elif sohei:
		# the white cloth hood wrapped round the head and over the mouth,
		# only the eyes showing, its end hanging down behind
		var hd2 := _c("hood", col, mono)
		_poly_safe([head + Vector2(-2.6, -1.0), head + Vector2(-5.2 - hf * 0.4, 4.6), head + Vector2(-2.8, 5.4), head + Vector2(-0.6, 1.4)], hd2)
		_circ(head + Vector2(-0.3, -0.4), 3.7, hd2)
		_poly([head + Vector2(0.4, -2.0), head + Vector2(4.1, -2.2), head + Vector2(4.1, 0.6), head + Vector2(0.5, 0.7)], _c("skin", col, mono))
		if not mono:
			_line(head + Vector2(1.0, -2.0), head + Vector2(3.8, -2.2), _c("hair", col, mono), 0.6)
		if not mono:
			_line(head + Vector2(-2.4, -2.8), head + Vector2(2.6, -3.0), hd2.darkened(0.08), 0.5)
	elif mistress:
		# black hair drawn back severely into a bun pierced by a gold hair
		# stick; a small top hat tilted forward, a short black veil over the eyes
		var mh3 := _c("hair", col, mono)
		_circ(head + Vector2(-0.9, -1.0), 3.0, mh3)
		_circ(head + Vector2(-3.6, -0.4), 1.8, mh3)
		_line(head + Vector2(-5.8, 0.8), head + Vector2(-1.8, -2.0), _c("gold", col, mono), 0.5)
		var hc4 := _c("helm", col, mono)
		_poly_safe([head + Vector2(-2.8, -2.6), head + Vector2(3.4, -3.4), head + Vector2(3.6, -2.6), head + Vector2(-2.8, -1.8)], hc4)
		_poly_safe([head + Vector2(-1.4, -2.6), head + Vector2(2.0, -3.1), head + Vector2(1.8, -6.8), head + Vector2(-1.4, -6.4)], hc4)
		_line(head + Vector2(-1.4, -3.2), head + Vector2(2.0, -3.7), _c("band", col, mono), 0.7)
		if not mono:
			var vc2 := _c("veil", col, mono)
			vc2.a *= 0.55
			_poly([head + Vector2(1.0, -2.8), head + Vector2(3.8, -3.2), head + Vector2(4.0, -0.2), head + Vector2(1.2, 0.2)], vc2)
			_circ(head + Vector2(3.0, 2.1), 0.45, Color(0.55, 0.08, 0.2, col.a))
	elif gnome:
		# a round red nose over a huge white beard, and a tall pointed hat
		# whose tip flops over backward
		var gb := _c("beard", col, mono)
		_poly_safe([head + Vector2(-1.2, 0.2), head + Vector2(4.4, 0.4), head + Vector2(3.8, 4.6), head + Vector2(1.2, 6.8),
			head + Vector2(-1.6, 3.8)], gb)
		_line(head + Vector2(0.4, -1.2), head + Vector2(3.2, -1.0), gb, 0.8)
		_circ(head + Vector2(3.8, 0.4), 1.4, _c("nose", col, mono))
		var hc9 := _c("helm", col, mono)
		var flop := sin(t * 3.0) * 0.3
		_poly_safe([head + Vector2(-4.0, -1.0), head + Vector2(4.0, -1.6), head + Vector2(1.2, -6.4),
			head + Vector2(-2.6 - hf * 0.5, -10.4 + flop), head + Vector2(-5.2 - hf * 0.6, -9.4 + flop), head + Vector2(-2.4, -5.4)], hc9)
		_line(head + Vector2(-4.0, -1.4), head + Vector2(4.0, -2.0), hc9.darkened(0.25), 0.9)
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(-0.6, -4.6)), Vector2(1, 1)), Color(1, 0.75, 0.7, col.a * 0.5))
	elif zulu:
		# close-cropped hair under a padded headband of spotted fur, and a
		# pair of tall black-and-white feathers at the back
		_circ(head + Vector2(-0.8, -1.2), 2.9, _c("hair", col, mono))
		var hb := _c("fur", col, mono)
		_line(head + Vector2(-3.6, -1.2), head + Vector2(3.4, -2.0), hb, 1.8)
		if not mono:
			for i in 3:
				draw_rect(Rect2(_tp(head + Vector2(-2.4 + i * 2.2, -1.9 - i * 0.2)), Vector2(1, 1)), _c("fur2", col, mono))
		_line(head + Vector2(-2.8, -2.2), head + Vector2(-6.2 - hf * 0.4, -5.6), _c("tail", col, mono), 1.1)
		_line(head + Vector2(-5.0 - hf * 0.3, -4.6), head + Vector2(-6.2 - hf * 0.4, -5.6), _c("hide2", col, mono), 1.1)
	elif birdmount and weapon_type == "bow":
		# a braid down the back, and a headband with three long tail
		# feathers fanned back from it
		var bh := _c("hair", col, mono)
		_circ(head + Vector2(-0.9, -0.8), 3.0, bh)
		_line(head + Vector2(-3.0, 0.6), head + Vector2(-4.4 - hf * 0.5, 5.4), bh, 1.2)
		_line(head + Vector2(-3.4, -1.2), head + Vector2(3.4, -2.2), _c("band", col, mono), 0.9)
		var fc3 := _c("mane", col, mono)
		for i in 3:
			_line(head + Vector2(-3.0, -1.6), head + Vector2(-6.4 - i * 0.8 - hf * 0.5, -6.2 + i * 2.2), fc3 if i != 1 else _c("gold", col, mono), 0.9)
	elif merchant:
		# brown curls, a curled moustache, and a floppy velvet cap with a
		# feather pinned by a gold brooch
		var mh := _c("hair", col, mono)
		_circ(head + Vector2(-1.4, 0.0), 2.7, mh)
		_poly_safe([head + Vector2(1.8, 1.4), head + Vector2(4.2, 1.2), head + Vector2(4.6, 0.4), head + Vector2(3.0, 1.9)], mh)
		_poly_safe([head + Vector2(1.8, 1.4), head + Vector2(0.6, 2.2), head + Vector2(0.2, 1.6), head + Vector2(1.4, 1.2)], mh)
		var vc := _c("helm", col, mono)
		_poly_safe([head + Vector2(-4.4, -1.0), head + Vector2(-3.4, -4.4), head + Vector2(0.4, -5.6), head + Vector2(3.8, -4.0),
			head + Vector2(3.6, -2.4), head + Vector2(-2.0, -2.0), head + Vector2(-5.6, 0.6)], vc)
		_line(head + Vector2(-3.8, -2.2), head + Vector2(3.6, -2.8), _c("fur", col, mono), 1.0)
		_line(head + Vector2(-0.6, -4.8), head + Vector2(-5.2 - hf * 0.5, -6.8), _c("plume", col, mono), 0.9)
		_circ(head + Vector2(-0.6, -4.4), 0.7, _c("gold", col, mono))
	elif miko:
		# straight black hair: blunt bangs, long side locks, tied back with a
		# white paper ribbon; a little red-and-gold ornament
		var kh2 := _c("hair", col, mono)
		_circ(head + Vector2(-0.9, -0.8), 3.1, kh2)
		_poly([head + Vector2(-0.6, -3.8), head + Vector2(3.4, -2.8), head + Vector2(3.4, -1.0), head + Vector2(0.4, -1.4)], kh2)
		_poly([head + Vector2(0.2, -1.0), head + Vector2(1.2, -1.0), head + Vector2(1.0, 4.4), head + Vector2(0.0, 4.2)], kh2)
		var rbn := _c("ribbon", col, mono)
		_poly([head + Vector2(-3.8, 0.6), head + Vector2(-2.6, 0.2), head + Vector2(-2.4, 2.6), head + Vector2(-3.8, 2.8)], rbn)
		_line(head + Vector2(-3.4, 2.8), head + Vector2(-4.6 - hf * 0.4, 6.0), rbn, 0.6)
		_circ(head + Vector2(-1.6, -3.2), 0.8, _c("band", col, mono))
		_circ(head + Vector2(-1.6, -3.2), 0.35, _c("gold", col, mono))
	elif elder:
		# a bald crown with a fringe of white hair, bushy white brows
		_circ(head + Vector2(-2.4, 0.2), 1.8, _c("beard", col, mono))
		_line(head + Vector2(0.6, -1.6), head + Vector2(3.0, -1.4), _c("beard", col, mono), 0.9)
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(-0.4, -2.4)), Vector2(1, 1)), Color(1, 0.95, 0.9, col.a * 0.6))
	elif inquisitor:
		# close-cropped grey hair, a grey goatee, and a tall black capotain hat
		# with a broad brim and a silver buckle on the band
		var ih := _c("hair", col, mono)
		_circ(head + Vector2(-1.2, -0.6), 2.8, ih)
		_poly([head + Vector2(1.6, 1.8), head + Vector2(3.4, 1.6), head + Vector2(2.6, 4.2), head + Vector2(1.8, 3.4)], ih)
		var hc := _c("helm", col, mono)
		_poly_safe([head + Vector2(-5.2, -2.2), head + Vector2(5.0, -2.6), head + Vector2(5.2, -1.8), head + Vector2(-5.0, -1.4)], hc)
		_poly([head + Vector2(-2.8, -2.2), head + Vector2(2.6, -2.5), head + Vector2(2.0, -7.6), head + Vector2(-2.0, -7.4)], hc)
		_line(head + Vector2(-2.8, -2.9), head + Vector2(2.6, -3.2), _c("band", col, mono), 0.9)
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(1.6, -3.4)), Vector2(1, 1)), Color(0.85, 0.88, 0.92, col.a))
	elif wolfmount:
		# a deep grey hood with a fur-trimmed edge, its point trailing behind,
		# and a stripe of blue warpaint across the eyes
		var hdc := _c("hood", col, mono)
		_poly_safe([head + Vector2(-3.4, -2.8), head + Vector2(-7.0 - hf, -0.6), head + Vector2(-3.8, 0.8)], hdc)
		_poly_safe([head + Vector2(2.4, -3.8), head + Vector2(-1.0, -4.7), head + Vector2(-4.2, -2.2), head + Vector2(-4.6, 2.2),
			head + Vector2(-2.6, 4.2), head + Vector2(0.2, 3.6), head + Vector2(0.5, 0.2), head + Vector2(1.2, -2.4)], hdc)
		var frc := _c("fur", col, mono)
		_line(head + Vector2(2.6, -3.7), head + Vector2(0.8, -1.6), frc, 1.1)
		_line(head + Vector2(0.8, -1.6), head + Vector2(0.4, 1.2), frc, 1.1)
		_line(head + Vector2(0.4, 1.2), head + Vector2(0.4, 3.6), frc, 1.1)
		if not mono:
			_line(head + Vector2(1.0, -0.9), head + Vector2(3.8, -0.6), _c("paint", col, mono), 0.7)
	elif bard:
		# an auburn bob, and a wine-red beret worn at a tilt with a long white
		# feather sweeping back from it
		var bh := _c("hair", col, mono)
		_circ(head + Vector2(-0.9, -0.8), 3.0, bh)
		_poly_safe([head + Vector2(-3.6, 0.0), head + Vector2(-3.4, 3.0), head + Vector2(-1.4, 2.6), head + Vector2(-1.2, 0.4)], bh)
		_poly_safe([head + Vector2(-0.8, -3.6), head + Vector2(3.2, -2.6), head + Vector2(3.2, -1.0), head + Vector2(1.4, -1.8)], bh)
		var bt := _c("hat", col, mono)
		_poly_safe([head + Vector2(-4.4, -2.4), head + Vector2(-2.2, -5.4), head + Vector2(1.8, -5.6), head + Vector2(3.8, -4.0),
			head + Vector2(2.8, -3.0), head + Vector2(-1.0, -2.6)], bt)
		_line(head + Vector2(-3.8, -2.6), head + Vector2(2.8, -3.2), _c("gold", col, mono), 0.6)
		var fw := sin(t * 4.0) * 0.6
		var f0 := head + Vector2(-2.6, -4.6)
		var f1 := f0 + Vector2(-3.4 - hf * 0.5, -2.6 + fw * 0.4)
		var f2 := f1 + Vector2(-3.6 - hf * 0.6, 0.2 + fw)
		_line(f0, f1, _c("plume", col, mono), 1.4)
		_line(f1, f2, _c("plume", col, mono), 1.0)
		_line(f0, f2 + Vector2(1.0, 0.2), _c("plume", col, mono).darkened(0.2), 0.3)
	elif magigirl:
		# long twin tails swinging behind, a fringe, and a big ribbon bow on top
		var mh := _c("hair", col, mono)
		var sw3 := sin(t * 5.0) * 0.8
		for j in 2:
			var tb := head + Vector2(-2.2, -2.8 + j * 1.0)
			var tc := mh.darkened(0.18) if j == 0 else mh
			_poly_safe([tb + Vector2(0.8, -1.0), tb + Vector2(-1.8, -0.6), tb + Vector2(-5.0 - hf * 0.6 - j * 0.8, 3.4 + sw3 * 0.5),
				tb + Vector2(-4.4 - hf - j * 1.4, 10.0 + j * 1.6 + sw3), tb + Vector2(-2.2 - hf * 0.4, 3.8)], tc)
		_circ(head + Vector2(-0.8, -1.2), 3.0, mh)
		_poly_safe([head + Vector2(-1.0, -3.9), head + Vector2(3.4, -2.8), head + Vector2(3.6, -0.4), head + Vector2(2.6, -1.4),
			head + Vector2(1.6, -0.6), head + Vector2(0.6, -1.8)], mh)
		var bwc2 := _c("bow", col, mono)
		var bc := head + Vector2(-1.4, -4.0)
		_line(bc, bc + Vector2(-3.8 - hf, 3.6 + sw3), bwc2, 0.6)
		_poly_safe([bc, bc + Vector2(-3.6, -2.2), bc + Vector2(-3.2, 1.2)], bwc2)
		_poly_safe([bc, bc + Vector2(3.0, -2.2), bc + Vector2(2.8, 1.0)], bwc2)
		_circ(bc, 0.9, bwc2.darkened(0.2))
		if not mono:
			draw_rect(Rect2(_tp(head + Vector2(1.6, -1.4)), Vector2(1, 1)), Color(1, 1, 1, col.a))
	elif nightlady:
		# glossy black hair swept to one side, a red rose tucked above the ear
		var hn2 := _c("hair", col, mono)
		_circ(head + Vector2(-0.9, -1.0), 3.0, hn2)
		_poly([head + Vector2(-1.2, -3.6), head + Vector2(3.2, -2.6), head + Vector2(3.4, -0.6), head + Vector2(1.0, -1.6)], hn2)
		var rc5 := head + Vector2(-2.4, -2.4)
		_circ(rc5 + Vector2(-0.8, 1.2), 0.9, _c("leaf", col, mono))
		_circ(rc5, 1.4, _c("rose", col, mono))
		if not mono:
			_circ(rc5 + Vector2(0.3, -0.3), 0.6, _c("rose", col, mono).lightened(0.25))
		# lace domino mask, its ribbon fluttering behind
		var mk := _c("mask", col, mono)
		_poly([head + Vector2(0.6, -1.3), head + Vector2(3.9, -1.6), head + Vector2(3.7, -0.1), head + Vector2(0.8, 0.0)], mk)
		_line(head + Vector2(0.6, -1.4), head + Vector2(3.9, -1.7), _c("lacing", col, mono), 0.4)
		_line(head + Vector2(0.2, -0.8), head + Vector2(-5.5 - hf, 0.2 + sin(t * 6.0) * 0.8), mk, 0.6)
		if not mono:
			_circ(head + Vector2(3.0, 2.1), 0.45, _c("rose", col, mono))  # rouged lips
	elif musketeer and not p.get("doff", false):
		# goatee and mustache, then the wide-brimmed hat with a sweeping plume
		var mh2 := _c("hair", col, mono)
		_line(head + Vector2(1.8, 1.3), head + Vector2(3.9, 2.0), mh2, 0.8)
		_line(head + Vector2(2.4, 2.4), head + Vector2(2.8, 4.0), mh2, 0.9)
		_musk_hat(head + Vector2(-0.2, -2.0), col, mono, hf)
	elif musketeer:
		_line(head + Vector2(1.8, 1.3), head + Vector2(3.9, 2.0), _c("hair", col, mono), 0.8)
		_line(head + Vector2(2.4, 2.4), head + Vector2(2.8, 4.0), _c("hair", col, mono), 0.9)
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_musk_hat(back_hand + Vector2(0, -1.0), col, mono, hf)
	elif janissary:
		# the bork: a tall white felt cap folding back into a long flap down the
		# back, a gold band and a brass plume-holder at the brow; a mustache
		var bk2 := _c("helm", col, mono)
		_poly([head + Vector2(-0.8, -8.8), head + Vector2(-2.8, -9.0), head + Vector2(-6.4 - hf * 0.5, -2.0 + sin(t * 4.0) * 0.5),
			head + Vector2(-5.8 - hf * 0.5, 3.4), head + Vector2(-3.4, 1.0), head + Vector2(-2.6, -4.0)], bk2.darkened(0.1))
		_poly([head + Vector2(-3.2, -1.2), head + Vector2(3.0, -1.8), head + Vector2(2.4, -6.6), head + Vector2(0.4, -9.6),
			head + Vector2(-2.2, -8.8), head + Vector2(-2.8, -4.0)], bk2)
		_line(head + Vector2(-3.2, -1.5), head + Vector2(3.0, -2.1), _c("gold", col, mono), 1.3)
		_poly([head + Vector2(1.2, -2.0), head + Vector2(2.6, -2.2), head + Vector2(2.3, -6.4), head + Vector2(1.6, -6.4)], _c("gold", col, mono))
		var mh := _c("hair", col, mono)
		_line(head + Vector2(1.8, 1.3), head + Vector2(4.4, 2.4), mh, 0.9)
		_line(head + Vector2(1.8, 1.3), head + Vector2(0.0, 2.6), mh, 0.8)
	elif valkyrie:
		# two braids hanging behind, a silver cap with a nasal, and a white
		# wing swept back off the side of the helm
		var hv := _c("hair", col, mono)
		for b in 2:
			for k in 4:
				_circ(head + Vector2(-2.4 - b * 1.1 - k * (0.3 + hf * 0.12), 1.0 + k * 1.5 + b * 0.3), 0.95 - k * 0.08, hv)
		_circ(head + Vector2(-0.9, -0.8), 3.0, hv)
		var hm2 := _c("helm", col, mono)
		_poly([head + Vector2(-3.5, -0.8), head + Vector2(3.4, -1.6), head + Vector2(2.6, -3.9), head + Vector2(-0.4, -4.7),
			head + Vector2(-3.1, -3.3)], hm2)
		_line(head + Vector2(-3.5, -0.9), head + Vector2(3.4, -1.7), _c("gold", col, mono), 0.9)
		_line(head + Vector2(2.4, -1.6), head + Vector2(2.7, 1.0), hm2, 0.9)
		var wc2 := _c("wing", col, mono)
		_poly([head + Vector2(-1.0, -3.2), head + Vector2(-4.0 - hf * 0.3, -9.0), head + Vector2(-4.4, -6.0),
			head + Vector2(-7.0 - hf * 0.3, -6.8), head + Vector2(-5.0, -4.0), head + Vector2(-7.2 - hf * 0.3, -3.6),
			head + Vector2(-2.6, -1.6)], wc2)
		_line(head + Vector2(-1.4, -2.6), head + Vector2(-4.2 - hf * 0.3, -8.0), wc2.darkened(0.15), 0.5)
	elif shamshir:
		# a white turban, its tail streaming, with a red jewel at the front
		var tb := _c("helm", col, mono)
		_line(head + Vector2(-3.0, -1.6), head + Vector2(-7.6 - hf, 0.6 + sin(t * 6.0)), tb, 1.3)
		_circ(head + Vector2(-0.5, -1.8), 3.5, tb)
		_poly([head + Vector2(-3.9, -1.2), head + Vector2(3.5, -2.0), head + Vector2(2.4, -5.6), head + Vector2(-0.8, -6.6),
			head + Vector2(-3.7, -4.6)], tb)
		_line(head + Vector2(-3.6, -2.8), head + Vector2(3.1, -3.6), tb.darkened(0.18), 0.6)
		_line(head + Vector2(-2.8, -4.6), head + Vector2(2.2, -5.0), tb.darkened(0.18), 0.6)
		_circ(head + Vector2(2.9, -2.9), 0.9, _c("gem", col, mono))
	elif dragoon:
		# a dragon-crested helm: swept-back fins, a snouted visor with a slit,
		# a chin guard and a gold ridge
		var hm := _c("helm", col, mono)
		var dg2 := _c("gold", col, mono)
		_poly([head + Vector2(-1.5, -3.2), head + Vector2(-8.4 - hf * 0.4, -5.6), head + Vector2(-3.6, -1.4)], dg2)
		_poly([head + Vector2(-2.2, -1.4), head + Vector2(-8.6 - hf * 0.4, -1.2), head + Vector2(-3.4, 0.4)], dg2.darkened(0.3))
		_circ(head + Vector2(-0.3, -0.6), 3.7, hm)
		_poly([head + Vector2(0.8, -2.9), head + Vector2(5.8, -0.6), head + Vector2(4.8, 1.2), head + Vector2(1.0, 0.8)], hm)
		_poly([head + Vector2(-1.2, 0.8), head + Vector2(3.6, 1.0), head + Vector2(2.6, 3.4), head + Vector2(-0.6, 3.4)], hm)
		_line(head + Vector2(1.6, -0.5), head + Vector2(4.8, -0.1), _c("eye", col, mono), 0.7)
		_line(head + Vector2(-2.8, -3.6), head + Vector2(2.4, -3.2), dg2, 0.9)
	elif pirate:
		# scruffy beard, a polka-dot bandana knotted behind, a gold earring,
		# and a patch over the near eye
		var hc6 := _c("hair", col, mono)
		_poly([head + Vector2(-1.4, 0.6), head + Vector2(3.6, 0.6), head + Vector2(3.4, 3.4), head + Vector2(1.4, 5.2),
			head + Vector2(-0.6, 4.2), head + Vector2(-1.8, 2.6)], hc6)
		var bd := _c("band", col, mono)
		_line(head + Vector2(-3.0, -1.2), head + Vector2(-7.0 - hf, 0.4 + sin(t * 6.0)), bd, 1.1)
		_line(head + Vector2(-3.0, -0.8), head + Vector2(-6.0 - hf, 2.4 + sin(t * 6.0 + 1.0)), bd, 1.0)
		_poly([head + Vector2(-3.5, -0.4), head + Vector2(3.5, -1.4), head + Vector2(2.6, -3.6),
			head + Vector2(-0.4, -4.1), head + Vector2(-3.2, -2.8)], bd)
		_circ(head + Vector2(-1.4, -2.4), 0.5, _c("ruff", col, mono))
		_circ(head + Vector2(1.4, -2.8), 0.5, _c("ruff", col, mono))
		_circ(head + Vector2(-0.8, 1.6), 0.6, _c("gold", col, mono))
		_line(head + Vector2(-3.2, -1.8), head + Vector2(2.0, -0.4), _c("patch", col, mono), 0.5)
		_circ(head + Vector2(2.0, -0.3), 1.0, _c("patch", col, mono))
	elif jester:
		# a two-pointed cap with a bell on each tip, the points flopping as
		# the jester moves; white face paint with a red diamond under the eye
		var sw5 := sin(t * 5.0)
		var cr := _c("tunic", col, mono)
		var cg := _c("tunic2", col, mono)
		var bt1 := head + Vector2(-8.0 - hf * 0.8, -1.0 + sw5 * 0.8)
		var bt2 := head + Vector2(6.4 + hf * 0.15, -4.4 - sw5 * 0.6)
		_poly([head + Vector2(-2.8, -1.8), head + Vector2(-0.2, -3.8), head + Vector2(-5.5 - hf * 0.5, -6.6 + sw5 * 0.4), bt1], cr)
		_poly([head + Vector2(-0.6, -3.8), head + Vector2(2.9, -2.4), bt2, head + Vector2(3.6, -8.2 - sw5 * 0.3)], cg)
		_circ(bt1, 1.1, _c("gold", col, mono))
		_circ(bt2, 1.1, _c("gold", col, mono))
		_line(head + Vector2(-3.4, -1.6), head + Vector2(3.4, -2.2), _c("gold", col, mono), 1.1)
		if not mono:
			_poly([head + Vector2(1.6, 0.3), head + Vector2(2.2, 1.2), head + Vector2(1.6, 2.4), head + Vector2(1.0, 1.2)], Color(0.8, 0.1, 0.2, col.a))
			_line(head + Vector2(2.0, 2.6), head + Vector2(3.4, 2.1), Color(0.75, 0.1, 0.2, col.a), 0.6)
	elif ninja:
		# headband knotted behind with two streaming tails, then the hood wrap
		# with only a slit of face showing
		var bc3 := _c("band", col, mono)
		_line(head + Vector2(-3.0, -1.0), head + Vector2(-8.0 - hf, 0.0 + sin(t * 6.0)), bc3, 1.0)
		_line(head + Vector2(-3.0, -0.6), head + Vector2(-7.0 - hf, 2.0 + sin(t * 6.0 + 1.0)), bc3, 0.9)
		_circ(head + Vector2(-0.3, -0.3), 3.7, _c("helm", col, mono))
		_poly([head + Vector2(0.4, -1.5), head + Vector2(3.8, -1.8), head + Vector2(3.7, -0.1), head + Vector2(0.5, 0.1)], _c("skin", col, mono))
		_line(head + Vector2(-3.4, -2.4), head + Vector2(3.0, -2.8), bc3, 0.9)
	elif psychic:
		# hair lifting off the scalp in the psychic field; a circlet with a gem
		var hc5 := _c("hair", col, mono)
		var fl2 := sin(t * 3.0)
		_poly([head + Vector2(-2.8, -1.5), head + Vector2(-6.5 - hf * 0.3, -5.0 + fl2), head + Vector2(-3.0, -4.0),
			head + Vector2(-2.6, -7.2 - fl2 * 0.5), head + Vector2(-0.6, -4.6), head + Vector2(1.0, -6.6 + fl2),
			head + Vector2(2.6, -2.6)], hc5)
		_circ(head + Vector2(-0.9, -1.0), 3.0, hc5)
		_line(head + Vector2(-3.2, -2.0), head + Vector2(3.1, -2.4), _c("gold", col, mono), 0.9)
		_circ(head + Vector2(2.7, -2.4), 0.9, _c("gem", col, mono))
	elif reaper:
		# a deep cowl drooping into a point; a bare skull looks out of it
		var hd := _c("helm", col, mono)
		var bone := _c("skin", col, mono)
		_poly([head + Vector2(-1.5, -3.8), head + Vector2(-8.5 - hf * 0.6, 2.0 + sin(t * 5.0) * 0.6), head + Vector2(-3.5, 2.8)], hd)
		_circ(head + Vector2(-0.5, -0.4), 4.1, hd)
		_circ(head + Vector2(1.4, 0.4), 2.4, bone)
		_poly([head + Vector2(0.4, 1.8), head + Vector2(3.6, 1.6), head + Vector2(3.2, 3.4), head + Vector2(0.8, 3.5)], bone)
		if not mono:
			_circ(head + Vector2(1.9, -0.2), 1.0, Color(0.04, 0.02, 0.06, col.a))
			_line(head + Vector2(1.0, 2.5), head + Vector2(3.3, 2.3), Color(0.25, 0.2, 0.22, col.a), 0.5)
		_line(head + Vector2(-1.2, -3.9), head + Vector2(3.4, -2.2), hd, 1.4)
	elif hood:
		# pointed hood falling back, face framed in front, a wisp of fringe
		_circ(head + Vector2(-0.5, -0.6), 3.8, _c("helm", col, mono))
		_poly([head + Vector2(-2.0, -3.4), head + Vector2(-7.5 - hf * 0.5, 0.5), head + Vector2(-3.6, 0.8)], _c("helm", col, mono))
		_circ(head + Vector2(1.4, 0.8), 2.0, _c("skin", col, mono))
		_line(head + Vector2(0.2, -1.6), head + Vector2(2.8, -1.0), _c("hair", col, mono), 1.0)
	elif werewolf:
		# shaggy mane, pointed ears, long snout; the jaw drops with "maw"
		var fur := _c("skin", col, mono)
		var mn := _c("hair", col, mono)
		var m := float(p.get("maw", 0.0))
		_poly([head + Vector2(-1.5, -3.4), head + Vector2(-7.0 - hf, 0.5), head + Vector2(-5.0 - hf * 0.5, 4.5),
			head + Vector2(-1.0, 3.5)], mn)
		_poly([head + Vector2(-2.6, -2.0), head + Vector2(-2.0, -7.2), head + Vector2(0.2, -2.8)], mn)
		_poly([head + Vector2(0.2, -2.8), head + Vector2(1.6, -7.0), head + Vector2(2.6, -2.2)], fur)
		_circ(head + Vector2(0.4, -0.2), 3.3, fur)
		if m > 0.2 and not mono:
			_poly([head + Vector2(2.2, 0.8), head + Vector2(7.2, 0.6), head + Vector2(6.4, 1.6 + m * 2.4)], Color(0.45, 0.08, 0.1, col.a))
			for i in 2:
				var tx := head + Vector2(4.2 + i * 1.8, 0.6)
				_poly([tx, tx + Vector2(0.9, 0), tx + Vector2(0.45, 1.6)], Color(1, 0.98, 0.9, col.a))
		_poly([head + Vector2(1.6, -1.8), head + Vector2(7.6, -0.6), head + Vector2(7.6, 0.7), head + Vector2(2.0, 0.9)], fur)
		_circ(head + Vector2(7.4, -0.4), 0.7, _c("mane", col, mono))
		_poly([head + Vector2(2.0, 1.2), head + Vector2(6.6, 1.2 + m * 2.0), head + Vector2(6.0, 2.2 + m * 2.4), head + Vector2(1.6, 2.8)], _c("belly", col, mono))
		_line(head + Vector2(0.6, -1.6), head + Vector2(2.8, -1.3), mn, 0.9)
	elif brigand:
		# shaved scalp with a topknot, heavy brow, a big shaggy beard
		_circ(head + Vector2(-0.4, -0.6), 3.5, _c("skin", col, mono))
		_line(head + Vector2(-1.0, -3.8), head + Vector2(-3.5 - hf * 0.4, -6.0), _c("hair", col, mono), 1.6)
		_circ(head + Vector2(-0.8, -3.8), 1.2, _c("band", col, mono))
		_poly([head + Vector2(-1.6, 1.0), head + Vector2(3.8, 0.6), head + Vector2(3.0, 4.0),
			head + Vector2(0.6, 6.4), head + Vector2(-1.8, 3.4)], _c("hair", col, mono))
		_line(head + Vector2(0.6, -1.4), head + Vector2(3.4, -1.0), _c("hair", col, mono), 0.9)
	elif corsair:
		# hair tied back, gold earring, then a black tricorn with gold trim
		var hc3 := _c("hair", col, mono)
		_circ(head + Vector2(-0.9, -0.6), 3.0, hc3)
		_line(head + Vector2(-2.8, 0.8), head + Vector2(-5.0 - hf * 0.4, 3.0), hc3, 1.4)
		_circ(head + Vector2(-0.6, 1.6), 0.8, _c("gold", col, mono))
		_poly([head + Vector2(-5.8, -1.8), head + Vector2(-2.0, -3.0), head + Vector2(2.0, -3.2),
			head + Vector2(5.6, -2.2), head + Vector2(2.4, -4.0), head + Vector2(0.8, -6.6),
			head + Vector2(-1.8, -6.0), head + Vector2(-3.6, -4.0)], _c("helm", col, mono))
		_line(head + Vector2(-5.8, -1.9), head + Vector2(5.6, -2.3), _c("gold", col, mono), 0.9)
	elif gladiator:
		# a tall red crest sweeping back, bronze bowl and brim, grille visor
		var hm := _c("helm", col, mono)
		_poly([head + Vector2(-0.5, -4.0), head + Vector2(2.6, -6.0), head + Vector2(1.0, -8.6),
			head + Vector2(-3.5, -8.6 - hf * 0.2), head + Vector2(-6.8 - hf * 0.6, -5.4), head + Vector2(-3.0, -3.8)], _c("band", col, mono))
		_circ(head + Vector2(-0.3, -0.6), 3.7, hm)
		_line(head + Vector2(-5.0, -0.4), head + Vector2(4.6, -1.4), hm, 1.3)
		_poly([head + Vector2(0.6, -1.4), head + Vector2(4.0, -1.7), head + Vector2(3.8, 3.0), head + Vector2(0.8, 3.2)], _c("grille", col, mono))
		_line(head + Vector2(1.9, -1.5), head + Vector2(1.9, 3.1), hm, 0.5)
		_line(head + Vector2(3.0, -1.6), head + Vector2(3.0, 3.0), hm, 0.5)
		_line(head + Vector2(0.7, 1.0), head + Vector2(3.9, 0.9), hm, 0.5)
	elif viking:
		# a thick braid down the back, then a conical iron helm with a nasal
		var hc2 := _c("hair", col, mono)
		_line(head + Vector2(-2.6, 0.5), head + Vector2(-3.8 - hf * 0.3, 4.5), hc2, 1.8)
		_line(head + Vector2(-3.8 - hf * 0.3, 4.5), head + Vector2(-4.2 - hf * 0.6, 9.0), hc2, 1.5)
		_circ(head + Vector2(-4.2 - hf * 0.6, 9.4), 0.9, _c("band", col, mono))
		_circ(head + Vector2(-0.9, -0.4), 3.0, hc2)
		_poly([head + Vector2(-3.7, -1.0), head + Vector2(3.6, -1.6), head + Vector2(2.4, -4.2),
			head + Vector2(-0.2, -6.6), head + Vector2(-3.0, -4.0)], _c("helm", col, mono))
		_line(head + Vector2(-3.8, -1.2), head + Vector2(3.8, -1.8), _c("gold", col, mono), 1.1)
		_line(head + Vector2(-0.2, -6.2), head + Vector2(-0.6, -1.6), _c("gold", col, mono), 0.8)
		_line(head + Vector2(2.9, -1.6), head + Vector2(3.1, 1.2), _c("helm", col, mono), 1.1)
	elif helmet:
		# plume, steel cap with brim, open face
		_poly([head + Vector2(-0.5, -4.2), head + Vector2(-6.5 - hf, -3.0), head + Vector2(-1.5, -2.4)], _c("band", col, mono))
		_circ(head + Vector2(-0.4, -0.8), 3.5, _c("helm", col, mono))
		_line(head + Vector2(-3.8, 0.2), head + Vector2(3.6, -0.6), _c("helm", col, mono), 1.4)
		_circ(head + Vector2(1.3, 0.9), 1.9, _c("skin", col, mono))
	else:
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-1, -3.6), head + Vector2(2.8, -2.2), head + Vector2(1.2, -0.8)], _c("hair", col, mono))
		_line(head + Vector2(-3.0, -1.6), head + Vector2(3.0, -1.6), _c("band", col, mono), 1.0)
	if pirate and not parrot_away:
		# the parrot riding the back shoulder, bobbing
		var pp := sh - fwd * 3.8 + up * 1.6 + Vector2(0, sin(t * 4.0) * 0.25)
		_line(pp + Vector2(-0.8, 0.8), pp + Vector2(-2.6, 5.0), _c("parrot2", col, mono), 1.1)
		_poly([pp + Vector2(-1.6, 1.4), pp + Vector2(1.2, 1.0), pp + Vector2(1.2, -1.2), pp + Vector2(-1.0, -1.4)], _c("parrot", col, mono))
		_line(pp + Vector2(-1.2, -0.6), pp + Vector2(0.6, 0.8), _c("parrot", col, mono).darkened(0.3), 0.8)
		_circ(pp + Vector2(0.6, -2.0), 1.25, _c("parrot2", col, mono))
		_poly([pp + Vector2(1.6, -2.5), pp + Vector2(2.8, -1.7), pp + Vector2(1.7, -1.2)], _c("beak", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(pp + Vector2(0.7, -2.5)), Vector2(1, 1)), Color(0.05, 0.05, 0.05, col.a))
	if domino:
		# white domino mask across the eyes, the eye glinting through
		_poly([head + Vector2(-1.0, -1.6), head + Vector2(3.8, -1.9), head + Vector2(3.6, 0.4), head + Vector2(-0.8, 0.6)], _c("mask", col, mono))
	if mask:
		# mask over nose and mouth, knotted behind with two trailing ends
		var mc := _c("mask" if pal.has("mask") else "band", col, mono)
		_poly([head + Vector2(-2.6, 0.4), head + Vector2(3.6, 0.2), head + Vector2(3.2, 3.2), head + Vector2(-2.2, 3.4)], mc)
		_line(head + Vector2(-2.8, 1.2), head + Vector2(-8.0 - hf, 2.5 + sin(t * 6.0)), mc, 1.2)
		_line(head + Vector2(-2.8, 1.8), head + Vector2(-7.0 - hf, 4.5 + sin(t * 6.0 + 1.0)), mc, 1.0)
	if not diver and not trooper and not troll and not fairyknight and not abomination and not orcarcher:
		_eye = _tp(head + (Vector2(2.6, 2.2) if siren else Vector2(1.8, -0.6)))
	if not mono and not (zebrarider or fairyknight or abomination or orcarcher or troll or fairylady or orc or jiangshi or fairy or cyclops or ogre or hobgoblin) and not diver and not armored and not pirate and not dragoon and not lizard and not kobold and not deathknight and not demon and not banshee and not slimegirl and not fury and not necromancer and not lamia and not goblin and not deepcaller and not plaguedoc and not yeti and not sasquatch and not gnomeng and not balrog and not hoplite and not executioner and not headless and not oni and not caveman and not gorgon and not demonlord and not horseknight and not lizfolk and not golem and not skeleton and not lionman and not zombie and not mummy and not faceless and not draugr and not opera and not trooper and not (magitek and p.get("goggles", false)):
		draw_rect(Rect2(_tp(head + Vector2(1.6, -0.4)), Vector2(1, 1)), _c("eye", col, mono))
	if (janissary or musketeer or bayonet or agojie) and p.get("musket", false):
		_musket(hand, sw_d, perp, col, mono, bool(p.get("butt", false)), bool(p.get("match", false)))
	elif p.get("noweapon", false) or ((xiaolin or wuxia) and p.get("stow", false)) or (nun and p.get("pray", false)):
		_tip = _tp(hand)
	elif zebrarider or fairyknight or abomination or orcarcher:
		_batch27_weapon(hip, hand, back_hand, sw_d, perp, p, col, mono)
	elif fairylady or orc or jiangshi:
		_batch25_weapon(hand, sw_d, perp, p, col, mono)
	elif fairy or cyclops or ogre or hobgoblin:
		_batch24_weapon(hand, sw_d, perp, p, col, mono)
	elif woodelf or seaelf or lowelf or darkelf:
		_batch23_weapon(hand, back_hand, sw_d, perp, p, col, mono)
	elif scribe or varangian or tlingit or praetorian:
		_batch22_weapon(hand, sw_d, perp, p, col, mono)
	elif weapon_type == "tome" and necromancer:
		_skull_staff(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "tome" and opera:
		_tip = _tp(hand)  # nothing in her hands: the voice is the weapon
	elif weapon_type == "tome" and (banshee or siren or gorgon or fallen):
		# no book, no lute: her open hand trails a wisp of cold light
		if not mono and p.get("open", false):
			var bgl := _c("glow", col, mono)
			draw_circle(_tp(hand), 2.6, Color(bgl.r, bgl.g, bgl.b, 0.25 * col.a))
			_circ(hand, 0.7, bgl)
		_tip = _tp(hand)
	elif weapon_type == "tome" and magitek:
		# at rest the cannon is carried tipped forward, not hanging straight down
		var mad := arm_d if p.get("open", false) else arm_d.lerp(Vector2(1, 0), 0.45).normalized()
		_magitek_cannon(hand, mad, sh - fwd * (4.4 + bulk) + up * 1.0, p, col, mono)
	elif weapon_type == "tome" and gnomeng:
		# the cannon rides on the end of the front magitek arm, at chest height
		var gr := sh - fwd * (3.4 + bulk) + up * 2.2
		var gw := _mech_claw(gr + Vector2(0, 4.2), p, "claw", deg_to_rad(float(p["arm"]) * 0.6), float(p.get("ext", 10.0)))
		var gad := arm_d if p.get("open", false) else arm_d.lerp(Vector2(1, 0), 0.6).normalized()
		if p.has("aim"):
			gad = Vector2.from_angle(deg_to_rad(float(p["aim"])))
		_mech_arm(gr, gw, -1.0, float(p.get("charge", 0.0)), col, mono, false, 0)
		_magitek_cannon(gw, gad, sh - fwd * (4.4 + bulk) - up * 1.0, p, col, mono)
	elif weapon_type == "tome" and magister:
		_star_grimoire(hand, p, col, mono)
	elif weapon_type == "tome" and telekinetic:
		# no book: both open palms shimmer, and a ring of light turns over
		# the front one while he casts
		var tgl := _c("glow", col, mono)
		var top2 := bool(p.get("open", false))
		if not mono:
			for hp2 in [hand, back_hand]:
				draw_circle(_tp(hp2), 2.8 if top2 else 1.5, Color(tgl.r, tgl.g, tgl.b, (0.3 if top2 else 0.14) * col.a))
			if top2:
				for i in 4:
					var ra2 := t * 7.0 + i * TAU / 4.0
					_circ(hand + Vector2(cos(ra2) * 3.4, sin(ra2) * 1.4), 0.5, tgl)
		_tip = _tp(hand)
	elif weapon_type == "tome" and slimegirl:
		# a ball of goo bobbing over her palm, swelling when she casts
		var gop := bool(p.get("open", false))
		var gbl := hand + Vector2(0, -2.6 - sin(t * 3.0) * 0.5)
		var grr := 2.4 if gop else 1.5
		_circ(gbl, grr, _c("goo", col, mono))
		if not mono:
			_circ(gbl + Vector2(-grr * 0.35, -grr * 0.35), grr * 0.3, Color(1, 1, 1, 0.7 * col.a))
		_tip = _tp(gbl)
	elif weapon_type == "tome" and bard:
		_lute(hand, hip + up * 3.4 + fwd * 3.0, col, mono)
	elif weapon_type == "tome" and kooka:
		_fetish_staff(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "tome" and onmyoji:
		_ofuda_fan(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "tome" and koboldshaman:
		_crystal_staff(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "tome" and abyssal:
		_pearl(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "tome" and skald:
		_lyre(hand, hip + up * 3.4 + fwd * 3.0, col, mono)
	elif weapon_type == "tome" and archmage:
		_archstaff(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "tome" and magigirl:
		_star_wand(hand, p, col, mono)
	elif weapon_type == "tome" and wand:
		_wand(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "tome" and occultist:
		# a black grimoire: a violet eye on the cover; open, its glyphs glow
		var op2 := bool(p.get("open", false))
		_tome(hand, op2, col, mono)
		if not mono:
			if op2:
				draw_circle(_tp(hand + Vector2(0.5, -1)), 4.0, Color(0.7, 0.3, 1.0, 0.2 * col.a))
				for i in 2:
					_line(hand + Vector2(-3.2, -1.0 + i * 1.2), hand + Vector2(-0.6, -0.6 + i * 1.2), Color(0.6, 0.2, 0.85, col.a), 0.5)
					_line(hand + Vector2(1.2, -0.6 + i * 1.2), hand + Vector2(4.2, -1.0 + i * 1.2), Color(0.6, 0.2, 0.85, col.a), 0.5)
			else:
				_circ(hand + Vector2(0.75, -0.6), 0.9, Color(0.75, 0.4, 1.0, col.a))
	elif weapon_type == "tome" and exorcist:
		# a black rituale with a gold cross; open, it shines; a rosary hangs
		# from the hand, its little cross swinging
		var op3 := bool(p.get("open", false))
		_tome(hand, op3, col, mono)
		if not mono and op3:
			draw_circle(_tp(hand + Vector2(0.5, -1)), 4.4, Color(1.0, 0.92, 0.55, 0.2 * col.a))
		if not op3:
			_line(hand + Vector2(0.75, -1.8), hand + Vector2(0.75, 0.8), _c("gold", col, mono), 0.5)
			_line(hand + Vector2(-0.1, -0.8), hand + Vector2(1.6, -0.8), _c("gold", col, mono), 0.5)
		var rsw := sin(t * 2.4) * 0.6
		var rb2 := _c("silver", col, mono)
		for i in 5:
			var ra := float(i) / 4.0 * PI
			draw_rect(Rect2(_tp(hand + Vector2(-0.6 + cos(ra) * 1.6 + rsw * sin(ra), 1.6 + sin(ra) * 2.6)), Vector2(1, 1)), rb2)
		var rcx := hand + Vector2(-0.6 + rsw, 4.8)
		_line(rcx, rcx + Vector2(0, 2.4), rb2, 0.6)
		_line(rcx + Vector2(-0.8, 0.8), rcx + Vector2(0.8, 0.8), rb2, 0.6)
	elif trooper:
		pass  # drawn over the front arm, below
	elif weapon_type == "tome":
		_tome(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "staff":
		_staff(hand, sw_d, col, mono, int(p.get("echo", 0)))
	elif sharktooth or falxman or hwarang or nihang:
		_batch21_weapon(hand, sw_d, perp, p, col, mono)
	elif agojie or shotelai or chasqui or maasai:
		_batch20_weapon(hand, sw_d, perp, p, col, mono)
	elif taseti:
		_nubian_bow(hand, back_hand, sw_d, perp, col, mono, bool(p.get("nock", false)))
	elif weapon_type == "bow" and clown:
		_clown_gun(hand, sw_d, perp, col, mono)
	elif weapon_type == "bow" and (buccaneer or skelpirate):
		_flintlock(hand, sw_d, perp, col, mono, false)
	elif weapon_type == "bow" and gunslinger:
		if p.get("holster", false):
			_tip = _tp(hand)
		else:
			_revolver(hand, sw_d, perp, col, mono, false)
	elif weapon_type == "bow" and slinger:
		_sling(hand, p, col, mono)
	elif weapon_type == "bow" and blowdart:
		_blowgun(hand, back_hand, sw_d, col, mono, bool(p.get("nock", false)))
	elif weapon_type == "bow" and crossbow:
		_crossbow(hand, sw_d, perp, p, col, mono)
	elif weapon_type == "bow":
		_bow(hand, back_hand, sw_d, perp, col, mono, bool(p.get("nock", false)))
	elif weapon_type == "spear" and maori:
		_taiaha(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "spear":
		_spear(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and psychic:
		# held by the mind: the axe hangs in the air ahead of the open palm,
		# tethered to it by faint wavering strands
		var fp := hand + sw_d * 6.0 + perp * sin(t * 4.0) * 0.6
		if not mono:
			var pc: Color = pal["gem"]
			pc.a = col.a * (0.5 + 0.2 * sin(t * 8.0))
			for i in 3:
				var w4 := perp * sin(t * 9.0 + i * 2.0) * 0.9
				_line(hand.lerp(fp, i / 3.0) + w4, hand.lerp(fp, (i + 0.6) / 3.0) - w4, pc, 0.8)
			pc.a = col.a * 0.22
			_circ(fp + sw_d * 11.0 + perp * 3.0, 5.5, pc)
		_axe(fp, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and judge:
		_gavel(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and blacksmith:
		_hammer(hand, sw_d, perp, col, mono, int(p.get("echo", 0)), bool(p.get("hot", false)))
	elif weapon_type == "axe" and (caveman or oni):
		_club(hand, sw_d, perp, col, mono, int(p.get("echo", 0)), oni)
	elif weapon_type == "axe" and sasquatch:
		_tree_club(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and minoknight:
		_warhammer(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and saboteur:
		_hatchet(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and miner:
		_pickaxe(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and gravedigger:
		_spade(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and executioner:
		_headsman_axe(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and dogsoldier:
		_gunstock_club(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and centaur:
		_labrys(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe":
		_axe(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif diver:
		_whale_iron(hand, sw_d, perp, hip, col, mono, int(p.get("echo", 0)))
	elif caveelf:
		_crystal_katar(hand, sw_d, col, mono, int(p.get("echo", 0)))
	elif katar:
		_katar_blade(hand, sw_d, float(p.get("open", 0.0)), col, mono, int(p.get("echo", 0)))
	elif weapon_type == "dagger" and chirurgion:
		_bonesaw(hand, sw_d, perp, col, mono, int(p.get("echo", 0)), String(p.get("tool", "")))
	elif weapon_type == "dagger":
		_dagger(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "holystaff":
		_holystaff(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "rapier":
		_rapier(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "horn" or lizard or lionman:
		pass  # the horns (or the jaws) are the weapon; _tip was set at the head
	elif weapon_type == "fist" and golem:
		if mgolem and p.get("nofist", false):
			_mg_socket(hand, col, mono)
		else:
			_stone_fist(hand, col, mono, false)
		_tip = _tp(hand)
	elif weapon_type == "fist" and faceless:
		_tip = _tp(hand + arm_d * 4.0)  # the claws were drawn with the arm
	elif weapon_type == "fist":
		# the wrapped fist; "echo" leaves a blur of fists behind a flurry
		var wr := _c("wrap", col, mono)
		var echo2 := int(p.get("echo", 0))
		if echo2 > 0 and not mono:
			for e in range(1, echo2 + 1):
				var ec2: Color = wr
				ec2.a = col.a * 0.45 / e
				_circ(hand - arm_d * e * 1.6 + Vector2(0, (1.0 if e % 2 == 0 else -1.0) * e * 1.4), 2.4 if yeti else 1.8, ec2)
		_circ(hand, 2.5 if yeti else (2.3 if muaythai else 1.9), wr)
		_tip = _tp(ff) if float(p.get("kick", 0.0)) > 0.6 else _tp(hand)
	elif meteorhammer:
		_meteor(hand, back_hand, sw_d, p, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "flail":
		_flail(hand, sw_d, p, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "whip":
		_whip(hand, sw_d, p, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "scythe":
		_scythe(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "claw":
		_talons(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "katana":
		_saya(saya_m, saya_d, col, mono)
		if sheathed:
			var g := _c("gold", col, mono)
			if tsuba.distance_to(saya_m) > 0.5:
				_line(saya_m, tsuba, _c("blade", col, mono), 1.6)
			_line(tsuba - saya_d * 0.6, tsuba - saya_d * 5.0, _c("grip", col, mono), 1.9)
			_circ(tsuba, 1.4, g)
			_tip = _tp(saya_m)  # a glint at the scabbard mouth before the draw
		else:
			_katana(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif demonlord:
		_doomblade(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif eaglewarrior:
		_macuahuitl(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif landsknecht:
		_zwei(hand, sw_d, perp, p, col, mono, int(p.get("echo", 0)))
	elif highlander:
		_claymore(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif centurion:
		_gladius(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif jitte:
		_jitte(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif elfmage:
		_energy_blade(hand, sw_d, perp, p, col, mono, int(p.get("echo", 0)))
	elif paladin:
		_sun_sword(hand, sw_d, perp, float(p.get("light", 0.0)), col, mono, int(p.get("echo", 0)))
	elif draugr:
		_barrow_sword(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif wuxia:
		_jian(hand, sw_d, perp, hf, col, mono, int(p.get("echo", 0)))
	elif cossack:
		_shashka(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	else:
		_sword(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	if telekinetic and not mono:
		# pebbles adrift in the field round him, slowly circling and bobbing;
		# the ones passing behind him are dimmer
		var pc3 := _c("stone", col, mono)
		var pg3 := _c("glow", col, mono)
		for i in 4:
			var ang := t * 1.6 + i * TAU / 4.0
			var q := hip.lerp(sh, 0.4) + Vector2(cos(ang) * 10.0, sin(ang) * 3.0 - 2.0 + sin(t * 2.6 + i) * 1.2)
			var fa := 1.0 if sin(ang) > 0.0 else 0.45
			draw_circle(_tp(q), 1.6, Color(pg3.r, pg3.g, pg3.b, 0.22 * fa * col.a))
			_circ(q, 0.6 + (i % 2) * 0.35, Color(pc3.r, pc3.g, pc3.b, pc3.a * fa))
	if psychic and not mono:
		# motes of the psychic field circling the body
		var mc2: Color = pal["gem"]
		mc2.a = col.a * 0.8
		for i in 3:
			var ang := t * 2.5 + i * TAU / 3.0
			_circ(hip.lerp(sh, 0.5) + Vector2(cos(ang) * 9.0, sin(ang) * 3.5 - 2.0), 0.7, mc2)
	# front arm + hand
	if skeleton:
		_bone_arm(sh + fwd * 0.5, hand, _c("skin", col, mono))
		_circ(hand, 1.0, _c("skin", col, mono))
	else:
		_line(sh + fwd * 0.5, hand, _c("arm", col, mono), 2.2 + bw * 0.4)
		_circ(hand, 1.3 + bw * 0.2, _c("skin", col, mono))
	if landsknecht:
		_puffs(sh + fwd * 0.5, hand, _c("arm", col, mono), _c("tunic2", col, mono))
	if pharaoh:
		_line(sh.lerp(hand, 0.35) - Vector2(0, 0.0), sh.lerp(hand, 0.45), _c("gold", col, mono), 2.6)
	if matador or prisoner or mamluk or muaythai or rajput:
		_batch7_arm(sh, hand, col, mono)
	if hashashin or lionman or mummy or urumi:
		_batch8_arm(sh, hand, col, mono)
	if onmyoji or faceless:
		_batch9_arm(sh, hand, col, mono)
	if drider or meteorhammer or nun or plainsrider:
		_batch17_arm(sh, hand, col, mono)
	if skelpirate or chirurgion or wuxia:
		_batch18_arm(sh, hand, col, mono)
	if opera:
		_opera_arm(sh, hand, col, mono)
	if paladin:
		_paladin_arm(sh, hand, col, mono)
	if trooper:
		_trooper_arm(sh, hand, col, mono)
		if not p.get("noweapon", false):
			_magitek_gun(hand, sw_d, p, col, mono)
			_circ(hand + Vector2(0, 1.4), 1.4, _c("arm", col, mono))
	if draugr:
		_draugr_arm(sh, hand, col, mono)
	if zebrarider or fairyknight or abomination or orcarcher:
		_batch27_arm(sh, hand, col, mono)
	if fairylady or orc or jiangshi:
		_batch25_arm(sh, hand, p, col, mono)
	if fairy or cyclops or ogre or hobgoblin:
		_batch24_arm(sh, hand, bw, col, mono)
	if woodelf or seaelf or lowelf or darkelf:
		_batch23_arm(sh, hand, col, mono)
		if lowelf and not p.get("noweapon", false):
			_magitek_gun(hand, sw_d, p, col, mono)
			_circ(hand + Vector2(0, 1.4), 1.4, _c("iron", col, mono))
	if capoeirista or scribe or varangian or tlingit or praetorian:
		_batch22_arm(sh, hand, col, mono)
	if luchador or sharktooth or falxman or hwarang or nihang:
		_batch21_arm(sh, hand, col, mono)
	if agojie or shotelai or chasqui or maasai or taseti:
		_batch20_arm(sh, hand, col, mono)
	if troll or caveelf or holidayelf:
		_batch26_arm(sh, hand, bw, col, mono)
	elif diver or katar:
		_batch19_arm(sh, hand, col, mono)
	if lord:
		_circ(sh + fwd * 0.4 + up * 0.4, 2.2, _c("plate", col, mono))  # pauldron
	if deathknight:
		# a spiked pauldron
		var dpp := sh + fwd * 0.3 + up * 0.6
		_circ(dpp, 2.8, _c("plate", col, mono))
		for i in 3:
			var sa3 := deg_to_rad(-150.0 + i * 40.0)
			var sv := Vector2.from_angle(sa3).rotated(_rot * 0.0)
			_poly([dpp + sv * 2.2 + Vector2(-sv.y, sv.x) * 0.7, dpp + sv * 2.2 - Vector2(-sv.y, sv.x) * 0.7, dpp + sv * 4.6], _c("horn", col, mono))
	if blacksmith:
		_line(hand + (sh - hand).normalized() * 0.8, hand + (sh - hand).normalized() * 2.4, _c("belt", col, mono), 2.8)
	if kiba:
		# o-sode: a broad square shoulder board, laced in rows
		var so := sh + fwd * 0.6 + up * 1.0
		var sd2 := (hand - sh).normalized() if hand.distance_to(sh) > 0.1 else Vector2(0, 1)
		var sx2 := Vector2(-sd2.y, sd2.x) * 2.0
		_poly([so - sx2, so + sx2, so + sx2 + sd2 * 4.2, so - sx2 + sd2 * 4.2], _c("tunic", col, mono))
		for i in 3:
			_line(so - sx2 + sd2 * (1.0 + i * 1.2), so + sx2 + sd2 * (1.0 + i * 1.2), _c("lace", col, mono), 0.5)
	if immortal:
		_line(sh.lerp(hand, 0.85), sh.lerp(hand, 0.95), _c("gold", col, mono), 2.4)
	if centaur:
		_line(sh.lerp(hand, 0.3), sh.lerp(hand, 0.4), _c("gold", col, mono), 2.6 if not centauress else 2.2)  # a bronze armband
	if oni:
		_line(sh.lerp(hand, 0.32), sh.lerp(hand, 0.42), _c("gold", col, mono), 2.8)  # a gold armband
		_line(sh.lerp(hand, 0.82), sh.lerp(hand, 0.92), _c("gold", col, mono), 2.6)
	if executioner:
		_line(sh.lerp(hand, 0.6), sh.lerp(hand, 0.92), _c("belt", col, mono), 2.8)  # a studded leather bracer
		if not mono:
			_circ(sh.lerp(hand, 0.76), 0.5, _c("gold", col, mono))
	if hussar:
		_line(sh.lerp(hand, 0.55), sh.lerp(hand, 0.9), _c("plate", col, mono), 2.6)  # a steel vambrace
	if hoplite:
		_circ(sh + fwd * 0.4 + up * 0.2, 2.0, _c("plate", col, mono))  # the cuirass's shoulder flap
	if balrog:
		# the claws, and the forearm cracked with fire
		var cd := (hand - sh).normalized() if hand.distance_to(sh) > 0.1 else fwd
		for k in [-0.5, 0.0, 0.5]:
			_line(hand, hand + cd.rotated(k) * 2.4, _c("horn", col, mono), 0.6)
		if not mono:
			_line(sh.lerp(hand, 0.35), sh.lerp(hand, 0.7), _c("glow", col, mono), 0.4)


## A ghostly wisp of flame rising from `base` along `up`: layered tongues of
## pale fire that flicker and lean back with `hf` (the wind of movement).
func _wisp(base: Vector2, up: Vector2, hf: float, col: Color, mono: bool, sc: float) -> void:
	var wc: Color = col if mono else _c("wisp", col, mono)
	var side := Vector2(-up.y, up.x)
	if not mono:
		draw_circle(_tp(base + up * 3.0 * sc), 5.0 * sc, Color(wc.r, wc.g, wc.b, 0.14 * col.a))
	for k in 3:
		var w2 := (2.6 - k * 0.7) * sc
		var h := (6.5 - k * 1.4 + sin(t * 9.0 + k * 1.7) * 0.9) * sc
		var lean := -hf * 0.35 - 0.8 + sin(t * 6.0 + k) * 0.6
		var tip := base + up * h + Vector2(lean, 0) * sc
		var c2 := wc if k == 0 else (wc.lightened(0.35 * k) if not mono else col)
		if not mono:
			c2.a = (0.55 + 0.2 * k) * col.a
		_poly([base - side * w2, base + side * w2, base + side * w2 * 0.6 + up * h * 0.5 + Vector2(lean * 0.5, 0), tip,
			base - side * w2 * 0.7 + up * h * 0.45 + Vector2(lean * 0.6, 0)], c2)


## A club: the caveman's is a knobbly length of wood swelling to a gnarled
## head; an oni's kanabo is long, octagonal and iron-banded, studded all over.
func _club(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int, kanabo: bool) -> void:
	var ln := 15.0 if kanabo else 11.0
	if echo > 0 and not mono:
		for e in echo:
			var ed := sw_d.rotated(-(e + 1) * 0.35)
			_line(hand + ed * ln * 0.4, hand + ed * ln, Color(1, 1, 1, 0.22 / (e + 1) * col.a), 3.6 if kanabo else 3.0)
	if kanabo:
		var ir := _c("iron", col, mono)
		_line(hand - sw_d * 3.0, hand + sw_d * 2.0, _c("grip", col, mono), 1.4)
		_poly([hand + sw_d * 2.0 + perp * 0.9, hand + sw_d * ln + perp * 2.0, hand + sw_d * (ln + 1.0), hand + sw_d * ln - perp * 2.0,
			hand + sw_d * 2.0 - perp * 0.9], ir)
		_line(hand + sw_d * 2.0 - perp * 1.0, hand + sw_d * 2.0 + perp * 1.0, _c("gold", col, mono), 0.8)
		if not mono:
			for i in 5:
				var u := 4.0 + i * 2.4
				var wdt := 0.9 + (u - 2.0) / (ln - 2.0) * 1.1
				draw_rect(Rect2(_tp(hand + sw_d * u + perp * wdt), Vector2(1, 1)), ir.lightened(0.45))
				draw_rect(Rect2(_tp(hand + sw_d * (u + 1.2) - perp * wdt), Vector2(1, 1)), ir.lightened(0.45))
		_tip = _tp(hand + sw_d * (ln + 1.0))
	else:
		var wd := _c("grip", col, mono)
		_line(hand - sw_d * 2.0, hand + sw_d * ln * 0.6, wd, 1.4)
		_poly([hand + sw_d * ln * 0.5 + perp * 0.9, hand + sw_d * ln * 0.75 + perp * 2.2, hand + sw_d * ln + perp * 1.6,
			hand + sw_d * (ln + 1.2), hand + sw_d * ln - perp * 1.8, hand + sw_d * ln * 0.75 - perp * 2.0, hand + sw_d * ln * 0.5 - perp * 0.9], wd)
		if not mono:
			_circ(hand + sw_d * ln * 0.78 + perp * 1.9, 0.8, wd.darkened(0.2))
			_circ(hand + sw_d * ln * 0.92 - perp * 1.4, 0.7, wd.darkened(0.2))
			_line(hand + sw_d * ln * 0.55, hand + sw_d * ln * 0.9, wd.lightened(0.2), 0.4)
		_tip = _tp(hand + sw_d * (ln + 1.2))


## The slinger's sling: two cords from the hand to a leather pouch, a stone in
## it when "loaded". "whirl" spins the pouch round the hand (the higher, the
## faster, with a blur of its path); "sling" fixes the pouch's angle in degrees
## (facing-relative); otherwise it hangs and sways.
func _sling(hand: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var cord := _c("cord", col, mono)
	var wl := float(p.get("whirl", 0.0))
	var pouch: Vector2
	if wl > 0.0:
		# a flat ring spun over the head, the cords sweeping round from the fist
		var ang := t * (14.0 + wl * 16.0)
		var oc := hand + Vector2(-1.0, -3.4)
		pouch = oc + Vector2(cos(ang) * 7.4, sin(ang) * 2.2)
		if not mono:
			var prv := oc + Vector2(7.4, 0)
			for i in range(1, 17):
				var a2 := TAU * i / 16.0
				var nx := oc + Vector2(cos(a2) * 7.4, sin(a2) * 2.2)
				_line(prv, nx, Color(cord.r, cord.g, cord.b, minf(0.6, 0.35 * wl) * col.a), 0.5)
				prv = nx
	elif p.has("sling"):
		pouch = hand + Vector2.from_angle(deg_to_rad(float(p["sling"]))) * 6.6
	else:
		pouch = hand + Vector2(sin(t * 2.2) * 0.8, 6.0)
	var side := (pouch - hand).orthogonal().normalized() * 0.7
	_line(hand, pouch + side, cord, 0.5)
	_line(hand, pouch - side, cord, 0.5)
	if holidayelf and not mono:
		for i in 3:
			_line(hand.lerp(pouch, i / 3.0 + 0.05), hand.lerp(pouch, i / 3.0 + 0.2), _c("red", col, mono), 1.0)
	_circ(pouch, 1.1, _c("belt", col, mono))
	if bool(p.get("loaded", false)):
		_circ(pouch + Vector2(0, -0.3), 1.5 if holidayelf else 0.8, _c("stone", col, mono))
	_circ(hand, 1.1, _c("skin", col, mono))
	_tip = _tp(pouch)


## The minotaur knight's warhammer: a long steel-shod haft and a heavy
## square head, a flat face forward and a hooked spike behind.
func _warhammer(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand + ed * 10.0, hand + ed * 15.0, ec, 3.4)
	_line(hand - sw_d * 3.0, hand + sw_d * 14.0, _c("grip", col, mono), 1.6)
	var H := hand + sw_d * 12.6
	var hc := _c("blade", col, mono)
	_poly([H - sw_d * 2.2 + perp * 0.4, H + sw_d * 2.2 + perp * 0.4, H + sw_d * 2.4 + perp * 4.4, H - sw_d * 2.4 + perp * 4.4], hc)
	_poly([H - sw_d * 1.0 - perp * 0.4, H + sw_d * 1.0 - perp * 0.4, H - sw_d * 0.6 - perp * 3.6], hc)
	_line(H + sw_d * 1.6, H + sw_d * 3.6, hc, 1.2)
	if not mono:
		_line(H - sw_d * 2.2 + perp * 4.2, H + sw_d * 2.2 + perp * 4.2, _c("blade_hi", col, mono), 0.6)
		_line(H - sw_d * 2.2 + perp * 0.6, H + sw_d * 2.2 + perp * 0.6, _c("gold", col, mono), 0.6)
	_tip = _tp(H + perp * 4.4)


## The saboteur's hatchet: short, light, a bearded blade for hooking and a
## wrapped grip; it spins when thrown.
func _hatchet(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 24.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand + ed * 5.0, hand + ed * 9.0, ec, 2.4)
	_line(hand - sw_d * 1.6, hand + sw_d * 8.6, _c("grip", col, mono), 1.3)
	_line(hand - sw_d * 1.4, hand + sw_d * 1.6, _c("rope", col, mono), 1.5)
	var T := hand + sw_d * 7.4
	_poly([T - sw_d * 1.2 + perp * 0.6, T + sw_d * 1.4 + perp * 0.6, T + sw_d * 2.2 + perp * 3.6, T - sw_d * 2.6 + perp * 3.4, T - sw_d * 1.6 + perp * 1.8],
		_c("blade", col, mono))
	if not mono:
		_line(T + sw_d * 2.0 + perp * 3.4, T - sw_d * 2.4 + perp * 3.2, _c("blade_hi", col, mono), 0.5)
	_tip = _tp(T + perp * 3.0)


## The demon lord's doom blade: a long, black, two-handed sword with a
## jagged edge that smoulders red, a spiked guard and a skull pommel.
func _doomblade(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 18.0))
				var ec: Color = pal["glow"]
				ec.a = col.a * 0.4 / i
				_line(hand + ed * 4.0, hand + ed * 20.0, ec, 2.6)
	var bl := _c("blade", col, mono)
	var g0 := hand + sw_d * 2.2
	_line(hand - sw_d * 3.4, g0, _c("grip", col, mono), 1.2)
	_circ(hand - sw_d * 3.8, 0.9, _c("bone", col, mono))
	_line(g0 - perp * 2.6, g0 + perp * 2.6, _c("iron", col, mono), 1.2)
	_poly([g0 - perp * 2.6, g0 - perp * 3.4 + sw_d * 1.2, g0 - perp * 2.0 + sw_d * 0.4], _c("iron", col, mono))
	_poly([g0 + perp * 2.6, g0 + perp * 3.4 + sw_d * 1.2, g0 + perp * 2.0 + sw_d * 0.4], _c("iron", col, mono))
	var tipp := hand + sw_d * 21.0
	var edge := [g0 + perp * 1.4]
	for k in 6:
		var u := (k + 1) / 7.0
		edge.append(g0.lerp(tipp, u) + perp * (1.4 + (0.9 if k % 2 == 0 else 0.0)) * (1.0 - u * 0.5))
	edge.append(tipp)
	edge.append(g0.lerp(tipp, 0.8) - perp * 0.8)
	edge.append(g0 - perp * 1.4)
	_poly_safe(edge, bl)
	if not mono:
		var gl := _c("glow", col, mono)
		gl.a = col.a * (0.6 + 0.3 * sin(t * 5.0))
		_line(g0 + perp * 1.0 + sw_d * 1.0, tipp - sw_d * 1.4 + perp * 0.4, gl, 0.6)
	_tip = _tp(tipp)


## The taiaha: a long hardwood staff, the flat striking blade (rau) at the
## butt, and at the head a carved tongue (arero) below a collar of white
## hair and red feathers.
func _taiaha(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 16.0))
				var ec: Color = pal["grip"]
				ec.a = col.a * 0.35 / i
				_line(hand + ed * 6.0, hand + ed * 16.0, ec, 1.6)
	var wd := _c("grip", col, mono)
	var butt := hand - sw_d * 10.0
	var head := hand + sw_d * 15.0
	_line(butt, head, wd, 1.3)
	_poly([butt + perp * 0.6, butt - perp * 0.6, butt - sw_d * 4.2 - perp * 1.2, butt - sw_d * 5.0, butt - sw_d * 4.2 + perp * 1.2], wd)
	var col2 := head - sw_d * 2.6
	for k in 5:
		var a2 := deg_to_rad(-60.0 + k * 30.0)
		_line(col2, col2 - sw_d * 1.6 + perp.rotated(a2) * 2.0, Color(0.96, 0.95, 0.9, col.a) if not mono else col, 0.7)
	_circ(col2, 1.0, _c("plume", col, mono))
	_poly([head - perp * 0.9, head + perp * 0.9, head + sw_d * 3.6], wd.darkened(0.15) if not mono else wd)
	if not mono:
		_circ(head + sw_d * 0.4 + perp * 0.4, 0.35, Color(0.85, 0.9, 0.85, col.a))
	_tip = _tp(head + sw_d * 3.6)


## The miner's pickaxe: a stout ash haft and a curved iron head, a long
## point forward and a short flat adze behind, the point worn bright.
func _pickaxe(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 13.0, ec, 2.0)
	_line(hand - sw_d * 3.0, hand + sw_d * 13.0, _c("grip", col, mono), 1.6)
	var H := hand + sw_d * 12.0
	var ic := _c("blade", col, mono)
	var pts := []
	for i in 6:
		var u := i / 5.0
		pts.append(H + perp * (u * 7.6) - sw_d * (u * u * 3.0))
	for i in 5:
		_line(pts[i], pts[i + 1], ic, 2.0 - i * 0.3)
	var bts := []
	for i in 4:
		var u := i / 3.0
		bts.append(H - perp * (u * 4.0) - sw_d * (u * u * 1.4))
	for i in 3:
		_line(bts[i], bts[i + 1], ic, 2.0 - i * 0.1)
	_line(H - sw_d * 1.2, H + sw_d * 1.2, ic.darkened(0.2) if not mono else ic, 2.2)
	if not mono:
		_line(pts[3], pts[5], _c("blade_hi", col, mono), 0.6)
	_tip = _tp(pts[5])


## The macuahuitl: a broad, flat wooden club, both edges set with a row of
## black obsidian blades that glint; a cord loop at the grip.
func _macuahuitl(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 20.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.35 / i
				_line(hand + ed * 4.0, hand + ed * 15.0, ec, 3.0)
	var wd := _c("grip", col, mono)
	_line(hand - sw_d * 2.6, hand + sw_d * 3.0, wd, 1.4)
	_poly([hand + sw_d * 2.6 - perp * 1.2, hand + sw_d * 2.6 + perp * 1.2, hand + sw_d * 15.0 + perp * 1.6, hand + sw_d * 16.4,
		hand + sw_d * 15.0 - perp * 1.6], wd)
	var ob := _c("blade", col, mono)
	for i in 5:
		var q := hand + sw_d * (4.4 + i * 2.4)
		for sd in [-1.0, 1.0]:
			var e: Vector2 = perp * sd
			_poly([q + e * 1.2, q + e * 1.2 + sw_d * 2.0, q + e * 3.4 + sw_d * 1.0], ob)
	if not mono:
		_line(hand + sw_d * 5.0 + perp * 2.0, hand + sw_d * 13.0 + perp * 2.2, _c("blade_hi", col, mono), 0.4)
		_circ(hand - sw_d * 2.8, 0.6, _c("band", col, mono))
	_tip = _tp(hand + sw_d * 15.0 + perp * 2.0)


## The gravedigger's spade: a long ash shaft with a D-grip at the butt and
## a broad iron blade, worn bright along its edge and caked with earth.
func _spade(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand + ed * 9.0, hand + ed * 16.0, ec, 3.0)
	var gc := _c("grip", col, mono)
	_line(hand - sw_d * 4.0, hand + sw_d * 11.0, gc, 1.4)
	var dg := hand - sw_d * 4.8
	_line(dg - perp * 1.2, dg + perp * 1.2, gc, 0.9)
	_line(dg - perp * 1.2, dg - perp * 0.6 + sw_d * 1.4, gc, 0.6)
	_line(dg + perp * 1.2, dg + perp * 0.6 + sw_d * 1.4, gc, 0.6)
	var B := hand + sw_d * 11.0
	var bl := _c("blade", col, mono)
	_poly([B - perp * 2.0, B + perp * 2.0, B + perp * 2.3 + sw_d * 4.6, B + perp * 1.2 + sw_d * 6.8, B + sw_d * 7.4, B - perp * 1.2 + sw_d * 6.8,
		B - perp * 2.3 + sw_d * 4.6], bl)
	if not mono:
		_line(B + perp * 1.4 + sw_d * 6.4, B - perp * 1.4 + sw_d * 6.4, _c("blade_hi", col, mono), 0.6)
		_circ(B + perp * 0.6 + sw_d * 2.0, 0.8, Color(0.42, 0.3, 0.2, 0.8 * col.a))
		_circ(B - perp * 1.0 + sw_d * 3.4, 0.6, Color(0.42, 0.3, 0.2, 0.8 * col.a))
	_tip = _tp(B + sw_d * 5.0)


## The executioner's axe: a long, plain haft and a great broad blade, a
## straight-edged crescent far wider than any war axe, with a heavy back.
func _headsman_axe(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var top := hand + sw_d * 13.0
	if echo > 0 and not mono:
		for e in echo:
			var ed := sw_d.rotated(-(e + 1) * 0.35)
			var ep := Vector2(-ed.y, ed.x)
			var et := hand + ed * 13.0
			var ec := Color(1, 1, 1, 0.22 / (e + 1) * col.a)
			_poly([et - ed * 1.0, et + ep * 7.4 - ed * 3.0, et + ep * 7.8 + ed * 2.8, et + ed * 1.4], ec)
	_line(hand - sw_d * 4.0, top + sw_d * 1.2, _c("grip", col, mono), 1.5)
	var bl := _c("blade", col, mono)
	_poly([top - sw_d * 1.6, top + perp * 3.2 - sw_d * 2.2, top + perp * 7.4 - sw_d * 3.4, top + perp * 7.8 + sw_d * 2.8,
		top + perp * 3.4 + sw_d * 2.2, top + sw_d * 1.6], bl)
	_poly([top - sw_d * 1.4, top + sw_d * 1.4, top - perp * 1.6 + sw_d * 0.8, top - perp * 1.6 - sw_d * 0.8], bl.darkened(0.25) if not mono else bl)
	if not mono:
		_line(top + perp * 7.2 - sw_d * 3.0, top + perp * 7.6 + sw_d * 2.4, _c("blade_hi", col, mono), 0.6)
		_line(top + perp * 1.0 - sw_d * 1.4, top + perp * 1.0 + sw_d * 1.4, bl.darkened(0.35), 0.5)
	_tip = _tp(top + perp * 7.6)


## The centaur's labrys: a long ash haft and a great double-bitted head, a
## crescent blade on each side, bound to the haft with bronze.
func _labrys(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 14.0, ec, 2.4)
	_line(hand - sw_d * 5.0, hand + sw_d * 15.0, _c("grip", col, mono), 1.8)
	var H := hand + sw_d * 12.5
	var bc := _c("blade", col, mono)
	for s in [-1.0, 1.0]:
		var pp: Vector2 = perp * s
		_poly([H - sw_d * 1.4 + pp * 0.8, H - sw_d * 3.6 + pp * 4.6, H - sw_d * 1.2 + pp * 6.0, H + sw_d * 1.2 + pp * 6.0,
			H + sw_d * 3.6 + pp * 4.6, H + sw_d * 1.4 + pp * 0.8], bc)
		if not mono:
			_line(H - sw_d * 2.6 + pp * 5.2, H + sw_d * 2.6 + pp * 5.2, _c("blade_hi", col, mono), 0.6)
	_line(H - sw_d * 1.8, H + sw_d * 1.8, _c("gold", col, mono), 2.2)
	_tip = _tp(H + perp * 6.0)


## One wing of a winged hussar, rooted at root on the back: a wooden rail
## curving up behind and over the head, a fringe of eagle feathers along it
## streaming back, fluttering harder at the gallop.
func _hussar_wing(root: Vector2, up: Vector2, fwd: Vector2, hf: float, gallop: bool, col: Color, mono: bool, far: bool) -> void:
	var b := root - up * 1.6
	var c := root - fwd * 7.5 + up * 9.0
	var e := root - fwd * 0.6 + up * 16.5
	var rail := _c("wood", col, mono)
	var fc1 := _c("feather", col, mono)
	var fc2 := _c("feather2", col, mono)
	if far and not mono:
		rail = rail.darkened(0.3)
		fc1 = fc1.darkened(0.25)
		fc2 = fc2.darkened(0.25)
	var prev := b
	for i in range(1, 15):
		var u := i / 14.0
		var q := b.lerp(c, u).lerp(c.lerp(e, u), u)
		var tg := (q - prev).normalized()
		if i >= 3:
			var flut := sin(t * (22.0 if gallop else 4.0) + i * 0.9) * (0.35 if gallop else 0.12)
			var fd := (Vector2(-tg.y, tg.x) * -1.0).rotated(flut + 0.25)  # off the back of the rail
			var fl := 4.2 + sin(u * PI) * 1.4 + hf * 0.2
			_poly([q - tg * 0.6, q + fd * fl - tg * 0.2, q + fd * (fl + 0.8) + tg * 0.5, q + tg * 0.7], fc1 if i % 2 == 0 else fc2)
		_line(prev, q, rail, 1.1)
		prev = q
	_circ(e, 0.7, _c("gold", col, mono))


func _axe(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# haft, then a flared head on the cutting side (+perp) and a back spike
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 13.0, ec, 2.0)
	_line(hand - sw_d * 3.0, hand + sw_d * 13.0, _c("grip", col, mono), 1.8)
	var T := hand + sw_d * 11.0
	_poly([T - sw_d * 2.5 + perp * 0.8, T + sw_d * 1.5 + perp * 0.8, T + sw_d * 3.5 + perp * 5.5, T - sw_d * 4.5 + perp * 5.5], _c("blade", col, mono))
	_poly([T - sw_d * 1.2 - perp * 0.8, T + sw_d * 1.2 - perp * 0.8, T - perp * 3.0], _c("blade", col, mono))
	if not mono:
		_line(T + sw_d * 3.2 + perp * 5.2, T - sw_d * 4.2 + perp * 5.2, _c("blade_hi", col, mono), 0.8)
	_tip = _tp(T + perp * 3.0)


## Clockwork wings: a small copper boiler strapped between the shoulders
## (its stack puffing), and two pairs of brass struts fanning out from a
## turning gear, canvas stretched between them. They beat faster in flight
## ("gallop").
func _gearwings(sh: Vector2, up: Vector2, fwd: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var fast: bool = p.get("gallop", false)
	var brass := _c("gold", col, mono)
	var cnv := _c("wing", col, mono)
	var root := sh - fwd * 2.2 - up * 0.6
	for pair in 2:
		var f := sin(t * (18.0 if fast else 5.0) + pair * 0.8)
		var tips := []
		var base := [-145.0, -168.0, 168.0]
		var lens := [14.0, 16.0, 11.0]
		for i in 3:
			var ang: float = base[i] + f * (22.0 - i * 6.0) + (6.0 if pair == 0 else 0.0)
			tips.append(root + Vector2.from_angle(deg_to_rad(ang)) * float(lens[i]) * (0.92 if pair == 0 else 1.0))
		var pc := cnv.darkened(0.3) if pair == 0 else cnv
		var bc := brass.darkened(0.3) if pair == 0 else brass
		for i in 2:
			var t0: Vector2 = tips[i]
			var t1: Vector2 = tips[i + 1]
			_poly_safe([root, t0, t0.lerp(t1, 0.5) + (t0.lerp(t1, 0.5) - root).normalized() * -1.5, t1], pc)
		for i in 3:
			var tt: Vector2 = tips[i]
			_line(root, tt, bc, 0.9)
			_circ(root.lerp(tt, 0.55), 0.5, bc.darkened(0.25))
	# the boiler and its stack
	var cu := _c("copper", col, mono)
	_poly([sh - fwd * 1.6 + up * 1.4, sh - fwd * 4.4 + up * 1.4, sh - fwd * 4.4 - up * 6.4, sh - fwd * 1.6 - up * 6.4], cu)
	_line(sh - fwd * 1.6 - up * 1.4, sh - fwd * 4.4 - up * 1.4, brass, 0.6)
	_line(sh - fwd * 1.6 - up * 4.4, sh - fwd * 4.4 - up * 4.4, brass, 0.6)
	_line(sh - fwd * 3.6 + up * 1.4, sh - fwd * 3.6 + up * 3.6, cu.darkened(0.3), 0.9)
	# the drive gear, turning
	_circ(root, 1.8, brass)
	for i in 6:
		var ga := t * (8.0 if fast else 2.0) + i * TAU / 6.0
		_line(root + Vector2.from_angle(ga) * 1.6, root + Vector2.from_angle(ga) * 2.4, brass, 0.6)
	_circ(root, 0.6, cu.darkened(0.4))


## The bard's lute: a pear-shaped belly of warm wood at the hip, a rosette
## soundhole, and the neck running up to the fretting hand, the pegbox bent
## back at the end. Spells leave from the belly.
func _lute(hand: Vector2, lb: Vector2, col: Color, mono: bool) -> void:
	var dir := (hand - lb).normalized()
	if (hand - lb).length() < 3.0:
		dir = Vector2(1, -0.4).normalized()
	var n := Vector2(-dir.y, dir.x)
	var wood := _c("lute", col, mono)
	_poly_safe([lb + dir * 2.0, lb + n * 2.2 + dir * 0.4, lb + n * 2.8 - dir * 1.6, lb + n * 1.8 - dir * 3.4, lb - dir * 4.0,
		lb - n * 1.8 - dir * 3.4, lb - n * 2.8 - dir * 1.6, lb - n * 2.2 + dir * 0.4], wood)
	_circ(lb - dir * 0.8, 0.8, wood.darkened(0.55))
	var nk := hand + dir * 1.6
	_line(lb + dir * 1.6, nk, wood.darkened(0.3), 1.0)
	_line(nk, nk + dir * 1.4 - n * 1.2, wood.darkened(0.4), 1.1)
	if not mono:
		_line(lb - dir * 2.8, nk, Color(0.95, 0.9, 0.75, col.a * 0.8), 0.3)
	_tip = _tp(lb)


## The magical girl's wand: a white shaft, a heart gem, a fluttering ribbon and
## a gold five-pointed star on top. "twirl" (degrees) spins it.
func _star_wand(hand: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var d := Vector2(1, -0.55).normalized().rotated(deg_to_rad(float(p.get("twirl", 0.0))))
	_line(hand - d * 1.5, hand + d * 8.0, _c("grip", col, mono), 1.1)
	var rb := hand + d * 7.4
	_line(rb, rb + Vector2(-3.0, 2.2 + sin(t * 7.0) * 0.8), _c("bow", col, mono), 0.6)
	_line(rb, rb + Vector2(-2.0, 3.4 + sin(t * 7.0 + 1.0) * 0.8), _c("bow", col, mono), 0.6)
	_circ(hand + d * 6.6, 0.9, _c("gem", col, mono))
	var tip := hand + d * 10.2
	if bool(p.get("open", false)) and not mono:
		draw_circle(_tp(tip), 4.0, Color(1.0, 0.7, 0.9, 0.3 * col.a))
	var pts := []
	for i in 10:
		pts.append(tip + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * (2.8 if i % 2 == 0 else 1.25))
	_poly_safe(pts, _c("gold", col, mono))
	if not mono:
		draw_rect(Rect2(_tp(tip), Vector2(1, 1)), Color(1, 1, 0.9, col.a))
	_tip = _tp(tip)


func _wand(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	var d := Vector2(1, -0.55).normalized()
	_line(hand - d * 1.5, hand + d * 7.5, _c("grip", col, mono), 1.2)
	var tip := hand + d * 8.0
	if open and not mono:
		draw_circle(_tp(tip), 3.5, Color(0.85, 0.5, 1.0, 0.35 * col.a))
	_circ(tip, 1.0, _c("gold", col, mono))
	_tip = _tp(tip)


## A flying broom under the rider: the stick runs beneath the hip, the
## bristles fan out behind and flutter faster in flight.
func _broom(hip: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var fly: bool = p.get("gallop", false)
	var fl := sin(t * (20.0 if fly else 6.0)) * (1.5 if fly else 0.6)
	var a := hip + Vector2(13, -0.5)
	var b := hip + Vector2(-12, 2.0)
	_line(a, b, _c("grip", col, mono), 1.6)
	var sc := _c("straw", col, mono)
	_poly([b + Vector2(1, -1.5), b + Vector2(1, 1.5), b + Vector2(-8, 4.0 + fl), b + Vector2(-10, 1.0 + fl * 0.5),
		b + Vector2(-9, -2.5 + fl * 0.3)], sc)
	_line(b + Vector2(0.5, -1.8), b + Vector2(0.5, 1.8), _c("band", col, mono), 1.2)
	if not mono:
		_line(b + Vector2(-2, 0), b + Vector2(-8, 1.5 + fl * 0.5), sc.darkened(0.25), 0.8)


func _tome(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	if open:
		if not mono:
			draw_circle(_tp(hand + Vector2(0.5, -1)), 6.0, Color(1, 1, 0.8, 0.25 * col.a))
		_poly([hand + Vector2(-4.5, -2.6), hand + Vector2(5.5, -2.6), hand + Vector2(5.5, 2.4), hand + Vector2(-4.5, 2.4)], _c("grip", col, mono))
		_poly([hand + Vector2(-3.8, -2.0), hand + Vector2(0.5, -1.0), hand + Vector2(0.5, 1.8), hand + Vector2(-3.8, 1.4)], _c("blade", col, mono))
		_poly([hand + Vector2(0.5, -1.0), hand + Vector2(4.8, -2.0), hand + Vector2(4.8, 1.4), hand + Vector2(0.5, 1.8)], _c("blade", col, mono))
		_tip = _tp(hand + Vector2(0.5, -4))
	else:
		_poly([hand + Vector2(-1.5, -3.5), hand + Vector2(3.0, -3.5), hand + Vector2(3.0, 2.5), hand + Vector2(-1.5, 2.5)], _c("grip", col, mono))
		_line(hand + Vector2(2.6, -3.0), hand + Vector2(2.6, 2.0), _c("blade", col, mono), 0.8)
		_line(hand + Vector2(-1.5, -0.5), hand + Vector2(3.0, -0.5), _c("gold", col, mono), 0.8)
		_tip = _tp(hand + Vector2(0.5, -3.5))


func _staff(hand: Vector2, sw_d: Vector2, col: Color, mono: bool, echo: int) -> void:
	if yamabushi:
		_shakujo(hand, sw_d, col, mono, echo)
		return
	if pharaoh:
		_was_sceptre(hand, sw_d, col, mono, echo)
		return
	if druid:
		_oak_staff(hand, sw_d, col, mono, echo)
		return
	if poledancer:
		# a chrome dance pole: long, smooth and gleaming, a cap at each end
		if echo > 0 and not mono:
			for i in range(1, echo + 1):
				for s in [-1, 1]:
					var ed := sw_d.rotated(deg_to_rad(s * i * 24.0))
					var ec: Color = pal["blade_hi"]
					ec.a = col.a * 0.35 / i
					_line(hand - ed * 14.0, hand + ed * 16.0, ec, 1.6)
		_line(hand - sw_d * 14.0, hand + sw_d * 16.0, _c("blade", col, mono), 1.7)
		if not mono:
			var gl := 0.5 + 0.5 * sin(t * 3.0)
			_line(hand - sw_d * 12.0 + Vector2(-0.3, -0.3), hand + sw_d * 14.0 + Vector2(-0.3, -0.3), Color(1, 1, 1, col.a * (0.5 + gl * 0.4)), 0.5)
		_line(hand + sw_d * 15.4, hand + sw_d * 16.6, _c("gold", col, mono), 2.3)
		_line(hand - sw_d * 13.4, hand - sw_d * 14.6, _c("gold", col, mono), 2.3)
		_tip = _tp(hand + sw_d * 16.6)
		return
	# quarterstaff gripped at the middle: it reaches out on both sides
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 24.0))
				var ec: Color = pal["grip"]
				ec.a = col.a * 0.4 / i
				_line(hand - ed * 13.0, hand + ed * 15.0, ec, 1.6)
	_line(hand - sw_d * 13.0, hand + sw_d * 15.0, _c("grip", col, mono), 1.8)
	_line(hand + sw_d * 13.0, hand + sw_d * 15.5, _c("gold", col, mono), 2.2)
	_line(hand - sw_d * 11.0, hand - sw_d * 13.5, _c("gold", col, mono), 2.2)
	_tip = _tp(hand + sw_d * 15.5)


func _bow(hand: Vector2, string_hand: Vector2, aim: Vector2, perp: Vector2, col: Color, mono: bool, nock: bool) -> void:
	# limbs curve forward from the grip; the string runs tip -> string hand -> tip
	var pts: Array = []
	for i in 9:
		var k := -1.0 + i * 0.25
		pts.append(hand + perp * 8.5 * k + aim * 3.0 * (1.0 - k * k))
	var bc := _c("grip", col, mono)
	for i in 8:
		_line(pts[i], pts[i + 1], bc, 1.5)
	var sc := col if mono else Color(0.92, 0.9, 0.8, col.a)
	_line(pts[0], string_hand, sc, 0.6)
	_line(pts[8], string_hand, sc, 0.6)
	if nock:
		_line(string_hand, string_hand + aim * 13.0, _c("grip", col, mono), 0.9)
		_poly([string_hand + aim * 13.0 + perp * 1.2, string_hand + aim * 15.5, string_hand + aim * 13.0 - perp * 1.2], _c("blade", col, mono))
		_tip = _tp(string_hand + aim * 15.5)
	else:
		_tip = _tp(pts[0])


## A revolver in the fist, along d: a curved wooden grip down and back from
## the hand, the frame and the round cylinder, and the barrel.
## The abyssal's lower body: a short mantle at the hips and eight... well,
## six visible arms spilling out over the ground, curling at the tips, the
## far ones darker, pale suckers along the near ones. They ripple slowly.
func _octo_skirt(hip: Vector2, col: Color, mono: bool) -> void:
	var tc := _c("tail", col, mono)
	var sc := _c("belly", col, mono)
	var ends := [-11.0, 10.0, -6.5, 6.0, -2.5, 12.5]
	for k in 6:
		var far := k < 2
		var c := tc.darkened(0.3) if far and not mono else tc
		var ph := t * 2.0 + k * 1.3
		var r0 := hip + Vector2(-2.6 + (k % 3) * 2.4, 2.0)
		var ex: float = ends[k]
		var sg := signf(ex)
		var mid := Vector2(lerpf(r0.x, ex, 0.55), -3.6 + sin(ph) * 0.6)
		var e := Vector2(ex, -0.9)
		var curl := e + Vector2(sg * 1.4, -2.0 + sin(ph) * 0.8)
		var pts := [r0, r0.lerp(mid, 0.5) + Vector2(0, 0.6), mid, mid.lerp(e, 0.5) + Vector2(0, 0.3), e, curl]
		var ws := [3.2, 2.8, 2.2, 1.7, 1.2, 0.6]
		for i in 5:
			_line(pts[i], pts[i + 1], c, (ws[i] + ws[i + 1]) * 0.5)
			_circ(pts[i + 1], ws[i + 1] * 0.5, c)
		if not far and not mono:
			for i in range(2, 5):
				var sp2: Vector2 = pts[i]
				draw_rect(Rect2(_tp(sp2 + Vector2(0, ws[i] * 0.3)), Vector2(1, 1)), sc)
	_poly_safe([hip + Vector2(-3.6, -0.8), hip + Vector2(3.8, -0.8), hip + Vector2(4.8, 3.0), hip + Vector2(0.0, 3.8), hip + Vector2(-4.8, 3.0)], tc)
	if not mono:
		_line(hip + Vector2(-3.6, -0.6), hip + Vector2(3.8, -0.6), tc.lightened(0.15), 0.5)


## The abyssal's pearl: a glowing sea-pearl cupped in the hand, brighter
## when she casts. Spells leave from it.
func _pearl(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	var pc := hand + Vector2(1.2, -1.8)
	if not mono:
		var g := _c("glow", col, mono)
		draw_circle(_tp(pc), 4.5 if open else 2.6, Color(g.r, g.g, g.b, (0.45 if open else 0.22) * col.a))
	_circ(pc, 1.6, _c("pearl", col, mono))
	if not mono:
		draw_rect(Rect2(_tp(pc + Vector2(-0.8, -0.8)), Vector2(1, 1)), Color(1, 1, 1, col.a))
	_circ(hand, 1.1, _c("skin", col, mono))
	_tip = _tp(pc)


## One kraken tentacle along a quadratic curve from a to b bent toward ctl,
## tapering from w0 to w1, with a row of pale suckers on the inside.
func _kr_arm(a: Vector2, ctl: Vector2, b: Vector2, w0: float, w1: float, c: Color, sc: Color, mono: bool, suck: bool) -> void:
	var prev := a
	for i in range(1, 11):
		var u := i / 10.0
		var q := a.lerp(ctl, u).lerp(ctl.lerp(b, u), u)
		var w := lerpf(w0, w1, u)
		_line(prev, q, c, w)
		_circ(q, w * 0.5, c)
		if suck and not mono and i % 2 == 0 and i < 10:
			var nrm := (q - prev).normalized().orthogonal()
			if nrm.y < 0.0:
				nrm = -nrm
			draw_rect(Rect2(_tp(q + nrm * w * 0.3), Vector2(1, 1)), sc)
		prev = q


## The kraken: a nest of tentacles spread over the ground, a great bulbous
## mantle rising above them, two huge slit-pupilled eyes, a hooked beak in
## the middle, and one arm that rears up and lashes out. Bear pose keys:
## rise lifts it tall, dip hunches it, lunge leans it in, maw opens the beak,
## paw throws the striking arm forward, gallop heaves it along, down sprawls
## it flat.
func _kraken(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var rise := float(p.get("rise", 0.0))
	var dip := float(p.get("dip", 0.0))
	var maw := float(p.get("maw", 0.0))
	var paw := float(p.get("paw", 0.0))
	var down := float(p.get("down", 0.0))
	var lean := float(p.get("lunge", 0.0)) * 0.8
	var bob := sin(t * 2.0) * 0.6
	if gallop:
		var ph := fmod(t * 1.8, 1.0)
		_base.y -= sin(ph * PI) * 3.0
		bob += sin(ph * TAU) * 1.2
	var bc := _c("skin", col, mono)
	var dk := _c("skin2", col, mono)
	var sc := _c("belly", col, mono)
	var hgt := (1.0 + rise * 0.35 - dip * 0.25) * (1.0 - down * 0.55)
	# far arms, sprawled behind and darker
	for k in 3:
		var ph2 := t * 1.6 + k * 2.1
		var a0 := Vector2(-2.0 + k * 2.0, -4.0)
		var e0 := Vector2(-24.0 + k * 6.0, -1.0)
		_kr_arm(a0, Vector2(-12.0 + k * 3.0, -9.0 + sin(ph2) * 1.5), e0, 4.4, 0.8, dk, sc, mono, false)
		_kr_arm(e0, e0 + Vector2(-2.0, -1.0), e0 + Vector2(-1.4, -4.0 + sin(ph2) * 1.0), 0.9, 0.5, dk, sc, mono, false)
	# the mantle: a tall dome tilted back over the body
	var mc := Vector2(-4.0 + lean * 0.4, (-22.0 + bob) * hgt)
	var mant := []
	for i in 18:
		var ang := TAU * i / 18.0
		mant.append(mc + Vector2(cos(ang) * 9.0, sin(ang) * 13.0 * hgt).rotated(-0.42))
	_poly(mant, bc)
	if not mono:
		for i in 3:
			_circ(mc + Vector2(-3.0 + i * 2.6, -5.0 + i * 3.4).rotated(-0.42), 1.0 + (i % 2) * 0.4, dk)
		_line(mc + Vector2(-5.0, -8.0).rotated(-0.42), mc + Vector2(-2.0, -11.0).rotated(-0.42), bc.lightened(0.25), 0.9)
	# the head between mantle and arms
	var hc := Vector2(3.0 + lean, (-9.0 + bob * 0.6) * hgt)
	_circ(hc, 7.0, bc)
	_circ(hc + Vector2(-5.0, 1.0), 6.0, bc)
	# near arms on the ground, curling forward and back
	var near := [[Vector2(14.0, -1.0), Vector2(8.0, -8.0)], [Vector2(22.0, -1.0), Vector2(16.0, -9.0)], [Vector2(-16.0, -0.8), Vector2(-8.0, -9.0)]]
	for k in 3:
		var nr: Array = near[k]
		var ph3 := t * 1.8 + k * 1.7
		var a1 := Vector2(-1.0 + k * 2.4 + lean * 0.5, -5.0 * hgt)
		var e1: Vector2 = nr[0] + Vector2(lean * 0.6, 0)
		var c1: Vector2 = nr[1] + Vector2(lean * 0.4, sin(ph3) * 1.2)
		_kr_arm(a1, c1, e1, 4.0, 1.0, bc, sc, mono, true)
		var sg := signf(e1.x)
		_kr_arm(e1, e1 + Vector2(sg * 2.4, 0.4), e1 + Vector2(sg * 2.0, -3.6 + sin(ph3) * 1.0), 1.1, 0.5, bc, sc, mono, false)
	# the beak, low under the eyes
	var bk := hc + Vector2(4.4, 4.0)
	var beak := _c("mouth", col, mono)
	if maw > 0.1:
		_poly([bk + Vector2(-1.6, -1.0), bk + Vector2(2.6, -1.4 - maw * 1.0), bk + Vector2(1.0, -0.2)], beak)
		_poly([bk + Vector2(-1.6, 0.6), bk + Vector2(2.2, 1.4 + maw * 1.6), bk + Vector2(0.6, 0.2)], beak)
		if not mono:
			_circ(bk + Vector2(0.2, 0.2), 0.8 * maw, Color(0.15, 0.02, 0.06, col.a))
	else:
		_poly([bk + Vector2(-1.4, -0.8), bk + Vector2(2.2, 0.0), bk + Vector2(-1.4, 0.8)], beak)
	# great eyes, slit pupils
	if not mono:
		var ey := _c("eye", col, mono)
		for ep in [hc + Vector2(2.4, -2.6), hc + Vector2(-2.4, -3.2)]:
			var epv: Vector2 = ep
			_circ(epv, 2.3, Color(0.1, 0.05, 0.08, col.a))
			_circ(epv, 1.8, ey)
			_eye = _tp(epv)
			_line(epv + Vector2(0.2, -1.4), epv + Vector2(0.2, 1.4), Color(0.05, 0.02, 0.04, col.a), 0.6)
		_line(hc + Vector2(0.6, -5.4), hc + Vector2(4.4, -4.6), dk, 0.8)
	# the striking arm: coiled on the ground at rest, rearing up and out on paw
	var s0 := Vector2(6.0 + lean, -6.0 * hgt)
	var tipp := Vector2(12.0 + lean, -1.0).lerp(Vector2(26.0 + lean, (-24.0 - rise * 6.0) * hgt), paw)
	var ctl := Vector2(14.0 + lean, -4.0).lerp(Vector2(12.0 + lean, -30.0 * hgt), paw)
	_kr_arm(s0, ctl, tipp, 4.4, 1.0, bc, sc, mono, true)
	_kr_arm(tipp, tipp + Vector2(2.6, 1.4), tipp + Vector2(2.2, 3.4 - paw * 1.0), 1.1, 0.5, bc, sc, mono, false)
	_tip = _tp(tipp)


## A golem's fist: a rough block of stone with mortar seams.
func _stone_fist(h: Vector2, col: Color, mono: bool, back: bool) -> void:
	if mgolem:
		_piston_fist(h, col, mono, back)
		return
	if treant:
		# a gnarled knot of wood with twig fingers
		var wc := _c("skin", col, mono)
		if back and not mono:
			wc = wc.darkened(0.18)
		_circ(h, 2.5, wc)
		for k in 3:
			var fd := Vector2.from_angle(-0.9 + k * 0.6)
			_line(h + fd * 1.8, h + fd * 3.6, wc, 0.7)
		if not mono:
			_line(h + Vector2(-1.4, -0.8), h + Vector2(1.0, 1.2), _c("stone2", col, mono), 0.4)
		return
	var c := _c("skin", col, mono)
	if back and not mono:
		c = c.darkened(0.18)
	_poly([h + Vector2(-2.6, -2.4), h + Vector2(2.8, -2.6), h + Vector2(3.0, 2.4), h + Vector2(-2.4, 2.8)], c)
	if not mono:
		var d := _c("stone2", col, mono)
		_line(h + Vector2(0.4, -2.4), h + Vector2(0.6, 2.6), d, 0.4)
		_line(h + Vector2(-2.4, 0.2), h + Vector2(2.9, 0.0), d, 0.4)


## The golem's body: a slab chest broader at the shoulders, a boulder for a
## pauldron, mortar lines between the blocks, a rune glowing and pulsing in
## the chest, and moss along the shoulders.
func _golem_body(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, col: Color, mono: bool) -> void:
	if treant:
		_treant_body(hip, sh, fwd, up, bw, col, mono)
		return
	if mgolem:
		_mgolem_body(hip, sh, fwd, up, bw, col, mono)
		return
	var gs := _c("tunic", col, mono)
	var gd := _c("stone2", col, mono)
	_poly_safe([hip - fwd * (3.0 + bw * 0.6), hip + fwd * (3.0 + bw * 0.6), sh + fwd * (4.0 + bw), sh + up * 1.4 + fwd * (2.0 + bw),
		sh + up * 1.4 - fwd * (3.0 + bw), sh - fwd * (4.0 + bw)], gs)
	_circ(sh - fwd * (2.6 + bw * 0.6) + up * 0.6, 3.0 + bw * 0.3, gs.darkened(0.12) if not mono else gs)
	if mono:
		return
	for i in 2:
		var u := 0.35 + i * 0.3
		_line(hip.lerp(sh, u) - fwd * (3.0 + bw * 0.7), hip.lerp(sh, u) + fwd * (3.2 + bw * 0.8), gd, 0.5)
	_line(hip.lerp(sh, 0.35) + fwd * 0.4, hip.lerp(sh, 0.65) + fwd * 0.6, gd, 0.5)
	_line(hip.lerp(sh, 0.65) - fwd * 1.6, sh - fwd * 1.4, gd, 0.5)
	_line(hip - fwd * 1.0, hip.lerp(sh, 0.35) - fwd * 1.2, gd, 0.5)
	var gl := _c("glow", col, mono)
	var rc := hip.lerp(sh, 0.6) + fwd * (1.2 + bw * 0.4)
	var pulse := 0.5 + 0.5 * sin(t * 3.0)
	draw_circle(_tp(rc), 2.2 + pulse * 0.6, Color(gl.r, gl.g, gl.b, (0.2 + 0.12 * pulse) * col.a))
	_circ(rc, 1.4, gd)
	_line(rc - up * 1.0, rc + up * 1.0, gl, 0.6)
	_line(rc - up * 0.2 - fwd * 0.8, rc + fwd * 0.8 + up * 0.4, gl, 0.5)
	var ms := _c("moss", col, mono)
	_line(sh + up * 1.4 - fwd * (3.0 + bw), sh + up * 1.6 + fwd * (0.6 + bw * 0.4), ms, 0.9)
	_circ(sh - fwd * (3.4 + bw * 0.6) + up * 2.4, 1.0, ms)


## Kooka's fetish staff: a crooked stick topped with a little horned skull,
## a feather and a bead on a cord hanging off it; the skull's eye glows
## green when she casts. Spells leave from the skull.
func _fetish_staff(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	var wd := _c("grip", col, mono)
	var top := hand + Vector2(1.6, -14.5)
	_line(hand + Vector2(-0.6, 6.0), hand + Vector2(0.6, -5.0), wd, 1.1)
	_line(hand + Vector2(0.6, -5.0), hand + Vector2(0.2, -9.0), wd, 1.0)
	_line(hand + Vector2(0.2, -9.0), top, wd, 0.9)
	var bn := _c("bone", col, mono)
	var sk := top + Vector2(0.4, -1.6)
	_line(sk + Vector2(-1.0, -1.0), sk + Vector2(-2.8, -3.4), _c("horn", col, mono), 0.7)
	_line(sk + Vector2(0.6, -1.4), sk + Vector2(0.6, -4.0), _c("horn", col, mono), 0.7)
	_circ(sk, 1.8, bn)
	_poly([sk + Vector2(0.2, 0.4), sk + Vector2(2.6, 0.8), sk + Vector2(2.0, 2.0), sk + Vector2(0.0, 1.8)], bn)
	_line(top + Vector2(-0.2, 1.0), top + Vector2(-2.6, 4.8), _c("feather", col, mono), 0.8)
	_line(top + Vector2(0.2, 1.2), top + Vector2(-0.8, 5.4), _c("rope", col, mono), 0.4)
	_circ(top + Vector2(-0.8, 5.6), 0.5, _c("gold", col, mono))
	if not mono:
		var g := _c("glow", col, mono)
		if open:
			draw_circle(_tp(sk), 5.0, Color(g.r, g.g, g.b, 0.3 * col.a))
		draw_rect(Rect2(_tp(sk + Vector2(0.4, -0.4)), Vector2(1, 1)), Color(g.r, g.g, g.b, col.a) if open else Color(0.1, 0.08, 0.06, col.a))
	_circ(hand, 1.1, _c("skin", col, mono))
	_tip = _tp(sk)


## The giant snail under the snail knight: a long glistening foot along the
## ground, a great spiral shell with a saddle cloth on its crown, and a head
## that rises at the front on a soft neck, with two eye stalks and two
## feelers. Keys: "tuck" (0..1) pulls head and stalks in, "stalk" (0..1)
## stretches them, "lunge" pushes the head forward, "gallop" ripples the foot.
func _snail(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var tuck := clampf(float(p.get("tuck", 0.0)), 0.0, 1.0)
	var stalk := clampf(float(p.get("stalk", 0.0)), 0.0, 1.0)
	var lun := float(p.get("lunge", 0.0)) * 0.8
	var bc := _c("horse", col, mono)
	var bc2 := _c("horse2", col, mono)
	var shc := _c("shell", col, mono)
	var shd := _c("shell2", col, mono)
	var rip := sin(t * (10.0 if gallop else 2.0))
	# the foot: a long low slug body tapering to a point behind
	_poly_safe([Vector2(-25.0, 0.0), Vector2(-20.0, -3.2), Vector2(-8.0, -6.0 + rip * 0.3), Vector2(6.0, -6.6),
		Vector2(12.0 + lun * 0.5, -6.0), Vector2(14.5 + lun * 0.5, 0.0)], bc)
	if not mono:
		_line(Vector2(-19.0, -3.6), Vector2(10.0, -6.2), bc.lightened(0.3), 0.6)
		_line(Vector2(-24.0, -0.4), Vector2(14.0 + lun * 0.5, -0.4), bc2, 0.9)
		for i in 5:
			var rx := -18.0 + i * 7.0 + (fmod(t * 12.0, 7.0) if gallop else 0.0)
			draw_rect(Rect2(_tp(Vector2(rx, -1.8)), Vector2(1, 1)), bc2)
	# the neck and head at the front
	var nb := Vector2(9.0 + lun * 0.5, -5.0)
	var hd := Vector2(17.0 + lun - tuck * 4.0, -12.0 + tuck * 5.0 - stalk * 1.0)
	var nm := nb.lerp(hd, 0.5) + Vector2(1.4, 1.0)
	_line(nb, nm, bc, 6.0)
	_line(nm, hd, bc, 5.0)
	_circ(hd, 3.0, bc)
	var sl := (1.0 - tuck * 0.8) * (1.0 + stalk * 0.35)
	var wob := sin(t * 3.0) * 0.6
	for k in 2:
		var sb := hd + Vector2(-0.6 + k * 1.6, -2.0)
		var se := sb + Vector2(1.0 + k * 2.2 + wob * 0.5, -7.5 + k * 1.0) * sl
		var c := bc2 if k == 0 and not mono else bc
		_line(sb, se, c, 0.9)
		_circ(se, 1.1, c)
		if not mono:
			_circ(se + Vector2(0.3, 0.0), 0.5, Color(0.08, 0.06, 0.06, col.a))
	var fb := hd + Vector2(2.4, 1.0)
	_line(fb, fb + Vector2(2.6, 1.2) * (1.0 - tuck * 0.6), bc, 0.7)
	if not mono:
		_line(hd + Vector2(1.6, 2.0), hd + Vector2(2.8, 1.8), bc2.darkened(0.3), 0.5)
	# the shell: a spiral wound in from the rim, a highlight on the crown
	var sc := Vector2(-5.0, -16.0)
	_circ(sc, 11.4, shd)
	_circ(sc, 10.6, shc)
	if not mono:
		var prev := sc + Vector2(10.2, 0.0)
		for i in range(1, 49):
			var u := i / 48.0
			var ang := -u * TAU * 2.25
			var q := sc + Vector2(cos(ang), sin(ang)) * 10.2 * (1.0 - u * 0.88)
			_line(prev, q, shd, 1.0)
			prev = q
		for i in 6:
			var ang2 := -2.0 - i * 0.18
			_circ(sc + Vector2(cos(ang2), sin(ang2)) * 8.6, 0.6, shc.lightened(0.3))
	# a saddle cloth over the crown of the shell
	var cl := _c("caparison", col, mono)
	_poly([sc + Vector2(-6.0, -10.6), sc + Vector2(4.0, -11.0), sc + Vector2(5.6, -4.4), sc + Vector2(-7.6, -3.8)], cl)
	if not mono:
		_line(sc + Vector2(-7.4, -4.0), sc + Vector2(5.4, -4.6), _c("gold", col, mono), 0.7)
	_line(sc + Vector2(-5.6, -11.6), sc + Vector2(3.2, -12.0), _c("belt", col, mono), 1.4)


## The buccaneer's flintlock pistol: a curved wooden grip with a brass cap,
## the lock and hammer, and a long barrel with a brass ring at the muzzle.
func _flintlock(hand: Vector2, d: Vector2, perp: Vector2, col: Color, mono: bool, back: bool) -> void:
	var wood := _c("stock", col, mono)
	var ir := _c("barrel", col, mono)
	if back:
		wood = wood.darkened(0.2)
		ir = ir.darkened(0.2)
	_poly([hand + perp * 0.8 - d * 0.6, hand - perp * 2.4 - d * 2.4, hand - perp * 3.0 - d * 1.0, hand + perp * 0.2 + d * 0.6], wood)
	_circ(hand - perp * 2.8 - d * 1.8, 0.7, _c("gold", col, mono))
	_line(hand + perp * 0.6 - d * 0.4, hand + d * 3.4 + perp * 0.6, wood, 1.5)
	_line(hand + perp * 0.9, hand + d * 7.6 + perp * 0.9, ir, 0.9)
	_circ(hand + d * 0.4 + perp * 1.6, 0.6, ir)
	_line(hand + d * 7.0 + perp * 0.9, hand + d * 7.8 + perp * 0.9, _c("gold", col, mono), 1.1)
	if not back:
		_tip = _tp(hand + d * 7.8 + perp * 0.9)


## The archmage's staff, held upright: a long gnarled shaft forking at the top
## round a pale crystal that blazes when he casts.
func _archstaff(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	var s0 := hand + Vector2(0.8, 8.0)
	var s1 := hand + Vector2(-0.6, -15.0)
	var wd := _c("grip", col, mono)
	_line(s0, s1, wd, 1.2)
	_circ(hand.lerp(s1, 0.5), 0.8, wd)
	_line(s1, s1 + Vector2(-1.6, -2.4), wd, 0.8)
	_line(s1, s1 + Vector2(1.4, -2.6), wd, 0.8)
	var cr := s1 + Vector2(0, -2.4)
	if not mono:
		var gc := _c("gem", col, mono)
		draw_circle(_tp(cr), 4.5 if open else 2.6, Color(gc.r, gc.g, gc.b, (0.45 if open else 0.2) * col.a))
	_poly([cr + Vector2(0, -1.8), cr + Vector2(1.0, 0), cr + Vector2(0, 1.6), cr + Vector2(-1.0, 0)], _c("gem", col, mono))
	if not mono:
		draw_rect(Rect2(_tp(cr + Vector2(-0.2, -0.6)), Vector2(1, 1)), Color(1, 1, 1, col.a))
	_circ(hand, 1.1, _c("skin", col, mono))
	_tip = _tp(cr)


## The skald's lyre: a round-bottomed frame of dark wood with an open yoke
## at the top and strings running down to the bridge. Songs leave from it.
func _lyre(hand: Vector2, lb: Vector2, col: Color, mono: bool) -> void:
	var dir := (hand - lb).normalized()
	if (hand - lb).length() < 3.0:
		dir = Vector2(1, -0.4).normalized()
	var n := Vector2(-dir.y, dir.x)
	var wood := _c("lyre", col, mono)
	var b0 := lb - dir * 3.0
	var b1 := lb + dir * 5.6
	_poly_safe([b0 + n * 1.4, b0 + n * 2.6 + dir * 1.2, b1 + n * 2.6, b1 + n * 1.6 + dir * 0.8, b1 - n * 1.6 + dir * 0.8, b1 - n * 2.6,
		b0 - n * 2.6 + dir * 1.2, b0 - n * 1.4], wood)
	_poly([lb + dir * 1.8 + n * 1.3, lb + dir * 1.8 - n * 1.3, b1 - n * 1.3, b1 + n * 1.3], wood.darkened(0.55) if not mono else wood)
	if not mono:
		for k in 3:
			var sx := -0.9 + k * 0.9
			_line(b0 + dir * 1.0 + n * sx, b1 + n * sx, Color(0.95, 0.9, 0.75, col.a * 0.8), 0.3)
	_tip = _tp(lb)


func _revolver(hand: Vector2, d: Vector2, perp: Vector2, col: Color, mono: bool, back: bool) -> void:
	var ir := _c("barrel", col, mono)
	if back:
		ir = ir.darkened(0.2)
	_poly([hand + perp * 0.6 - d * 0.4, hand - perp * 2.6 - d * 1.6, hand - perp * 2.8 - d * 0.4, hand + perp * 0.2 + d * 0.8], _c("grip", col, mono))
	_line(hand - d * 0.6 + perp * 0.6, hand + d * 2.0 + perp * 0.6, ir, 1.7)
	_circ(hand + d * 1.0 + perp * 0.5, 1.0, ir)
	_line(hand + d * 2.0 + perp * 0.8, hand + d * 5.6 + perp * 0.8, ir, 0.9)
	if not mono:
		_line(hand + d * 2.4 + perp * 1.1, hand + d * 5.2 + perp * 1.1, _c("blade_hi", col, mono), 0.4)
	if not back:
		_tip = _tp(hand + d * 5.6 + perp * 0.8)


## The fusilier's musket held as a spear: the stock behind the hands, a long
## barrel, brass furniture and a flintlock, and the bayonet past the muzzle.
func _bayonet_musket(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	var sc5 := _c("stock", col, mono)
	var bt2 := hand - sw_d * 9.0
	_poly([bt2 + perp * 1.6, bt2 - perp * 0.8, hand - sw_d * 3.0 - perp * 0.3, hand - sw_d * 3.0 + perp * 0.9], sc5)
	_line(hand - sw_d * 3.5, hand + sw_d * 9.0, sc5, 1.4)
	_line(hand - sw_d * 2.5 - perp * 0.5, hand + sw_d * 15.0 - perp * 0.5, _c("barrel", col, mono), 1.1)
	_circ(hand - sw_d * 1.6 - perp * 0.3, 0.8, _c("gold", col, mono))
	var mz := hand + sw_d * 15.0 - perp * 0.5
	_line(mz + perp * 0.9, mz + sw_d * 8.0 + perp * 0.9, _c("blade", col, mono), 1.0)
	if not mono:
		_line(mz + sw_d * 2.0 + perp * 0.6, mz + sw_d * 7.0 + perp * 0.6, _c("blade_hi", col, mono), 0.5)
	_tip = _tp(mz + sw_d * 8.0 + perp * 0.9)


## A crossbow: a wooden tiller along the aim, a steel prod across its nose
## with a stirrup, the string cocked back to the nut when "spanned", a bolt
## on it when "loaded"; "crank" shows the windlass handle turning at the butt.
func _crossbow(hand: Vector2, aim: Vector2, perp: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var spanned: bool = p.get("spanned", true)
	var loaded: bool = p.get("loaded", true) and spanned
	var wc5 := _c("grip", col, mono)
	var F := hand + aim * 7.0
	var B := hand - aim * 6.5
	_poly([B + perp * 1.4, B - perp * 0.6, hand - aim * 2.0 - perp * 0.3, hand - aim * 2.0 + perp * 0.9], wc5)
	_line(hand - aim * 2.5, F, wc5, 1.6)
	_line(hand + aim * 0.6 + perp * 0.6, hand + aim * 0.2 + perp * 2.6, _c("barrel", col, mono), 0.6)  # trigger lever
	var bend := 2.2 if spanned else 0.7
	var t1 := F + perp * 5.6 - aim * bend
	var t2 := F - perp * 5.6 - aim * bend
	var pc5 := _c("barrel", col, mono)
	_line(F, t1, pc5, 1.1)
	_line(F, t2, pc5, 1.1)
	var sc6 := col if mono else Color(0.92, 0.9, 0.8, col.a)
	var nut := hand + aim * 0.8
	if spanned:
		_line(t1, nut, sc6, 0.5)
		_line(t2, nut, sc6, 0.5)
	else:
		_line(t1, t2, sc6, 0.5)
	# the stirrup at the nose
	_line(F + perp * 1.2, F + aim * 2.6 + perp * 1.0, pc5, 0.6)
	_line(F - perp * 1.2, F + aim * 2.6 - perp * 1.0, pc5, 0.6)
	_line(F + aim * 2.6 + perp * 1.0, F + aim * 2.6 - perp * 1.0, pc5, 0.6)
	if p.has("crank"):
		var ca := deg_to_rad(float(p["crank"]))
		var cv := Vector2(cos(ca), sin(ca)) * 3.0
		_line(B, B + cv, pc5, 0.8)
		_circ(B + cv, 0.7, _c("grip", col, mono))
	if loaded:
		_line(nut, F + aim * 2.0, _c("grip", col, mono).lightened(0.2), 0.8)
		_poly([F + aim * 2.0 + perp * 0.9, F + aim * 3.8, F + aim * 2.0 - perp * 0.9], _c("blade", col, mono))
		_tip = _tp(F + aim * 3.8)
	else:
		_tip = _tp(F)


func _spear(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long shaft gripped near its middle, leaf-shaped steel tip
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 14.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 20.0, ec, 1.6)
	if bayonet:
		_bayonet_musket(hand, sw_d, perp, col, mono)
		return
	if jaguar:
		_tepoztopilli(hand, sw_d, perp, col, mono)
		return
	if spiderrider:
		_fang_spear(hand, sw_d, perp, col, mono)
		return
	if plainsrider:
		_feather_lance(hand, sw_d, perp, col, mono)
		return
	if merman:
		# a trident: a long sea-worn shaft, a crossbar and three barbed prongs
		_line(hand - sw_d * 10.0, hand + sw_d * 14.0, _c("grip", col, mono), 1.4)
		var T := hand + sw_d * 14.0
		var tg := _c("gold", col, mono)
		_line(T - perp * 2.8, T + perp * 2.8, tg, 1.1)
		for k in [-2.6, 0.0, 2.6]:
			var pl := 6.0 if k == 0.0 else 4.6
			_line(T + perp * k, T + perp * k + sw_d * pl, tg, 0.9)
			if k != 0.0:
				_line(T + perp * k + sw_d * pl, T + perp * (k + signf(k) * 0.9) + sw_d * (pl - 1.6), tg, 0.6)
		_tip = _tp(T + sw_d * 6.0)
		return
	if sohei:
		# the naginata: a long haft, a round guard, and a long blade curving
		# back toward its point
		_line(hand - sw_d * 12.0, hand + sw_d * 14.0, _c("grip", col, mono), 1.4)
		var N := hand + sw_d * 14.0
		_line(N - perp * 1.4, N + perp * 1.4, _c("gold", col, mono), 1.1)
		_poly_safe([N + perp * 0.9, N + sw_d * 4.5 + perp * 1.4, N + sw_d * 9.0 + perp * 0.9, N + sw_d * 11.5 - perp * 0.6,
			N + sw_d * 6.0 - perp * 0.5, N - perp * 0.7], _c("blade", col, mono))
		if not mono:
			_line(N + sw_d * 1.0 + perp * 0.7, N + sw_d * 8.5 + perp * 0.6, _c("blade_hi", col, mono), 0.5)
		_tip = _tp(N + sw_d * 11.5)
		return
	if lord:
		# a royal spear: a blue shaft bound in gold, a long blade with gold wings
		# at its base, and a small blue-and-gold pennant
		_line(hand - sw_d * 9.0, hand + sw_d * 17.0, _c("grip", col, mono), 1.5)
		for k in [-6.0, 4.0, 12.0]:
			_line(hand + sw_d * k, hand + sw_d * (k + 1.0), _c("gold", col, mono), 1.9)
		var L := hand + sw_d * 17.0
		_poly([L - perp * 1.4, L + sw_d * 7.0, L + perp * 1.4, L - sw_d * 0.6], _c("blade", col, mono))
		if not mono:
			_line(L + sw_d * 0.5, L + sw_d * 6.0, _c("blade_hi", col, mono), 0.6)
		var lg := _c("gold", col, mono)
		_poly([L + perp * 0.8, L + perp * 3.6 - sw_d * 1.6, L + perp * 2.6 + sw_d * 0.6], lg)
		_poly([L - perp * 0.8, L - perp * 3.6 - sw_d * 1.6, L - perp * 2.6 + sw_d * 0.6], lg)
		var pw2 := sin(t * 7.0) * 0.7
		_poly([L - sw_d * 2.0 + perp * 0.6, L - sw_d * 7.0 + perp * 0.6, L - sw_d * (8.5 + pw2) + perp * (4.0 + pw2 * 0.4)], _c("band", col, mono))
		_line(L - sw_d * 2.2 + perp * 0.8, L - sw_d * 6.8 + perp * 0.8, lg, 0.5)
		_tip = _tp(L + sw_d * 7.0)
		return
	if farmer:
		# a pitchfork: a long ash handle, an iron crossbar, three curved tines
		var fi := _c("iron", col, mono)
		if echo > 0 and not mono:
			for i in range(1, echo + 1):
				var ec: Color = pal["iron"]
				ec.a = col.a * 0.35 / i
				_line(hand + sw_d * (14.0 - i * 3.0), hand + sw_d * (20.0 - i * 3.0), ec, 2.6)
		_line(hand - sw_d * 9.0, hand + sw_d * 14.0, _c("grip", col, mono), 1.4)
		var F := hand + sw_d * 14.0
		_line(F - perp * 2.4, F + perp * 2.4, fi, 0.9)
		for k in [-2.2, 0.0, 2.2]:
			_line(F + perp * k, F + perp * k * 1.1 + sw_d * 3.5, fi, 0.7)
			_line(F + perp * k * 1.1 + sw_d * 3.5, F + perp * k * 0.9 + sw_d * 6.5, fi, 0.6)
		_tip = _tp(F + sw_d * 6.5)
		return
	if immortal:
		# an ash shaft, a broad leaf blade, and a silver pomegranate for a butt
		_line(hand - sw_d * 10.0, hand + sw_d * 16.0, _c("grip", col, mono), 1.5)
		var I := hand + sw_d * 16.0
		_poly([I - perp * 0.6, I + sw_d * 2.0 - perp * 1.7, I + sw_d * 7.0, I + sw_d * 2.0 + perp * 1.7, I + perp * 0.6], _c("blade", col, mono))
		if not mono:
			_line(I + sw_d * 0.6, I + sw_d * 6.0, _c("blade_hi", col, mono), 0.5)
		var B := hand - sw_d * 11.2
		_circ(B, 1.6, _c("silver", col, mono))
		_line(B - sw_d * 1.4 - perp * 0.8, B - sw_d * 2.4 - perp * 1.2, _c("silver", col, mono), 0.6)
		_line(B - sw_d * 1.4 + perp * 0.8, B - sw_d * 2.4 + perp * 1.2, _c("silver", col, mono), 0.6)
		if not mono:
			draw_rect(Rect2(_tp(B + perp * 0.6 + sw_d * 0.4), Vector2(1, 1)), Color(1, 1, 1, col.a))
		_tip = _tp(I + sw_d * 7.0)
		return
	if hussar:
		# the kopia: a very long, light lance with a ball grip and painted bands,
		# a small steel head and a long two-tailed pennant; or, once it has
		# shattered on a charge, only a splintered stump
		var kg := _c("grip", col, mono)
		if lance_broken:
			_line(hand - sw_d * 8.0, hand + sw_d * 7.0, kg, 1.4)
			var S := hand + sw_d * 7.0
			_poly([S - perp * 0.8, S + sw_d * 2.4 + perp * 0.3, S + sw_d * 1.0, S + sw_d * 2.0 - perp * 0.6, S + perp * 0.8], kg)
			_circ(hand + sw_d * 1.6, 1.3, _c("gold", col, mono))
			_tip = _tp(S + sw_d * 2.0)
			return
		_line(hand - sw_d * 8.0, hand + sw_d * 25.0, kg, 1.4)
		_circ(hand + sw_d * 1.6, 1.3, _c("gold", col, mono))
		for k in [7.0, 13.0, 19.0]:
			_line(hand + sw_d * k, hand + sw_d * (k + 1.6), _c("band2", col, mono), 1.6)
		var K := hand + sw_d * 25.0
		_poly([K - perp * 1.0, K + sw_d * 4.0, K + perp * 1.0, K - sw_d * 0.6], _c("blade", col, mono))
		var pw3 := sin(t * 9.0) * 0.8
		var k0 := K - sw_d * 1.4
		_poly_safe([k0 + perp * 0.4, k0 + perp * 2.2, k0 - sw_d * (9.0 + pw3) + perp * (2.8 + pw3 * 0.5), k0 - sw_d * 6.0 + perp * 1.6], _c("band", col, mono))
		_poly_safe([k0 + perp * 2.2, k0 + perp * 4.0, k0 - sw_d * (10.5 - pw3) + perp * (5.2 - pw3 * 0.4), k0 - sw_d * 6.4 + perp * 3.0], _c("band2", col, mono))
		_tip = _tp(K + sw_d * 4.0)
		return
	if hoplite:
		# the dory: an ash shaft, a leaf blade, and a bronze sauroter spike on
		# the butt (a hoplite whose head breaks off fights on with that end)
		_line(hand - sw_d * 11.0, hand + sw_d * 16.0, _c("grip", col, mono), 1.5)
		_line(hand - sw_d * 1.2, hand + sw_d * 1.2, _c("belt", col, mono), 1.9)
		var D := hand + sw_d * 16.0
		_poly([D - perp * 0.6, D + sw_d * 2.0 - perp * 1.6, D + sw_d * 7.0, D + sw_d * 2.0 + perp * 1.6, D + perp * 0.6], _c("blade", col, mono))
		if not mono:
			_line(D + sw_d * 0.6, D + sw_d * 6.0, _c("blade_hi", col, mono), 0.5)
		var B2 := hand - sw_d * 11.0
		_poly([B2 + perp * 0.8, B2 - perp * 0.8, B2 - sw_d * 3.4], _c("plate", col, mono))
		_tip = _tp(D + sw_d * 7.0)
		return
	if zulu:
		# the iklwa: a short stout haft and a long, broad leaf blade
		_line(hand - sw_d * 5.0, hand + sw_d * 9.0, _c("grip", col, mono), 1.6)
		var Z := hand + sw_d * 9.0
		_poly([Z - perp * 0.8, Z + sw_d * 3.0 - perp * 1.9, Z + sw_d * 10.0, Z + sw_d * 3.0 + perp * 1.9, Z + perp * 0.8], _c("blade", col, mono))
		_line(Z - sw_d * 1.8, Z + sw_d * 0.2, _c("lace", col, mono), 1.9)
		if not mono:
			_line(Z + sw_d * 1.0, Z + sw_d * 8.0, _c("blade_hi", col, mono), 0.6)
		_tip = _tp(Z + sw_d * 10.0)
		return
	_line(hand - sw_d * 9.0, hand + sw_d * 17.0, _c("grip", col, mono), 1.5)
	var T := hand + sw_d * 17.0
	_poly([T - perp * 1.6, T + sw_d * 5.0, T + perp * 1.6, T - sw_d * 1.0], _c("blade", col, mono))
	_line(T - perp * 2.0, T + perp * 2.0, _c("gold", col, mono), 1.0)
	if not mono:
		_line(T, T + sw_d * 4.0, _c("blade_hi", col, mono), 0.8)
	if dragoon:
		# a pennant streaming back from below the lance head
		var pw := sin(t * 8.0) * 0.8
		_poly([T - sw_d * 1.5, T - sw_d * 6.5, T - sw_d * (9.0 + pw) + perp * (3.2 + pw * 0.5)], _c("band", col, mono))
	if harpoon:
		# swept-back barbs, and a loop of rope hanging off the butt
		var bc := _c("blade", col, mono)
		_line(T - sw_d * 0.5 + perp * 1.4, T - sw_d * 3.2 + perp * 3.2, bc, 0.9)
		_line(T - sw_d * 0.5 - perp * 1.4, T - sw_d * 3.2 - perp * 3.2, bc, 0.9)
		var rc := _c("rope", col, mono)
		var bt := hand - sw_d * 9.0
		var sw3 := sin(t * 4.0) * 0.6
		_line(bt, bt + Vector2(-2.0, 4.0 + sw3), rc, 0.8)
		_line(bt + Vector2(-2.0, 4.0 + sw3), bt + Vector2(1.0, 7.0), rc, 0.8)
	_tip = _tp(T + sw_d * 5.0)


## A leather whip on a short braided handle. Coiled in the hand at rest; "aim" (a figure-space point) stretches it out
## to that point as "lash" goes to 1, however far; with
## "lash" it unfurls toward "wang", curling behind while only half thrown; with
## "wrap" (figure-space point) it runs taut to it and loops round; "crack"
## flashes the popper at the tip.
func _whip(hand: Vector2, sw_d: Vector2, p: Dictionary, col: Color, mono: bool, echo: int) -> void:
	var lash := clampf(float(p.get("lash", 0.0)), 0.0, 1.0)
	var wd := Vector2.from_angle(deg_to_rad(float(p.get("wang", 0.0))))
	if p.has("aim"):
		wd = (Vector2(p["aim"]) - hand).normalized()
	var hd := sw_d.slerp(wd, 0.8) if lash > 0.5 else sw_d
	var top := hand + hd * 4.5
	var wc := _c("whip", col, mono)
	if kunoichi:
		# the sickle: a short haft with the blade hooked forward at its head;
		# the chain runs out from the butt in her fist
		var sk := hand + sw_d * 5.5
		var pp := Vector2(-sw_d.y, sw_d.x)
		_line(hand - sw_d * 1.0, sk, _c("grip", col, mono), 1.4)
		_poly_safe([sk + sw_d * 0.7, sk + pp * 2.6 + sw_d * 0.9, sk + pp * 5.2 - sw_d * 0.8, sk + pp * 2.4 - sw_d * 0.1, sk - sw_d * 0.5], _c("blade", col, mono))
		if not mono:
			_line(sk + pp * 0.8 + sw_d * 0.6, sk + pp * 3.6 + sw_d * 0.4, _c("blade_hi", col, mono), 0.4)
		top = hand
	else:
		_line(hand - hd * 1.5, top, _c("grip", col, mono), 1.7)
		_circ(hand - hd * 1.7, 0.8, _c("gold", col, mono))
		if urumi:
			var hp2 := Vector2(-hd.y, hd.x)
			_line(top - hp2 * 1.6, top + hp2 * 1.6, _c("gold", col, mono), 0.9)
	if p.has("wrap"):
		var T: Vector2 = p["wrap"]
		var pts := []
		for i in 13:
			var f := float(i) / 12.0
			pts.append(top.lerp(T, f) + Vector2(0, sin(f * PI) * 1.6))
		_whip_line(pts, wc, 0.9 if kunoichi else 1.3, 0.8)
		if dryad:
			_vine_dress(pts, col, mono, false)
		for k in 2:
			_ellipse(T + Vector2(0, -1.4 + k * 2.6), 3.4, 1.0, wc, 0.8)
		if kunoichi:
			_circ(T + Vector2(2.4, 1.6), 1.2, _c("iron", col, mono))
		_tip = _tp(T)
		return
	if lash < 0.12:
		# coiled loops hanging from the fist, a short tail below
		var cc := hand + Vector2(0.6, 3.8)
		for k in 3:
			_ellipse(cc + Vector2(k * 0.5 - 0.5, k * 0.5), 2.2, 3.0, wc, 0.7)
		_line(cc + Vector2(0.2, 3.2), cc + Vector2(-1.2, 7.0 + sin(t * 3.0) * 0.4), wc, 0.6)
		if kunoichi:
			_circ(cc + Vector2(-1.2, 7.4 + sin(t * 3.0) * 0.4), 1.1, _c("iron", col, mono))
		if balrog and not mono:
			draw_circle(_tp(cc + Vector2(0, 1.0)), 2.4, Color(1.0, 0.45, 0.1, 0.18 * col.a))
		if dryad:
			_circ(cc + Vector2(-1.2, 7.2 + sin(t * 3.0) * 0.4), 0.9, _c("flower", col, mono))
		_tip = _tp(top)
		return
	var ln := lerpf(10.0, float(p.get("wlen", 34.0)), lash)
	if p.has("aim"):
		ln = lerpf(10.0, (Vector2(p["aim"]) - top).length(), lash)
	var curl := (1.0 - lash) * 3.2
	if echo > 0 and not mono:
		for e in range(1, echo + 1):
			var ec: Color = wc
			ec.a = col.a * 0.4 / e
			_whip_line(_whip_pts(top, hd, wd.rotated(deg_to_rad(-e * 16.0)), ln, lash, curl), ec, 1.1, 0.4)
	var pts2 := _whip_pts(top, hd, wd, ln, lash, curl)
	if urumi:
		# a second steel ribbon a little behind the first, both catching the light
		var pts3 := _whip_pts(top, hd, wd.rotated(deg_to_rad(7.0)), ln * 0.94, lash, curl * 1.2)
		_whip_line(pts3, wc.darkened(0.2) if not mono else wc, 1.0, 0.4)
	_whip_line(pts2, wc, 0.9 if kunoichi else (1.1 if urumi else 1.4), 0.7 if kunoichi else 0.45)
	if urumi and not mono:
		_whip_line(pts2, _c("blade_hi", col, mono), 0.4, 0.3)
	var q: Vector2 = pts2[pts2.size() - 1]
	if kunoichi:
		_circ(q, 1.3, _c("iron", col, mono))  # the iron weight
	if dryad:
		_vine_dress(pts2, col, mono, true)
	if balrog and not mono:
		# the lash is wreathed in fire: a glow along it, flames licking up
		for i in range(2, pts2.size(), 2):
			var fq: Vector2 = pts2[i]
			draw_circle(_tp(fq), 1.8, Color(1.0, 0.45, 0.1, 0.3 * col.a))
			var fh2 := 1.8 + fmod(t * 3.0 + i * 0.37, 1.0) * 1.6
			_poly([fq + Vector2(-0.7, 0), fq + Vector2(0.7, 0), fq + Vector2(sin(t * 13.0 + i) * 0.7, -fh2)], Color(1.0, 0.7, 0.2, col.a))
	if p.get("crack", false) and not mono:
		_star(_tp(q), 4.0, Color(1, 1, 0.85, col.a))
	_tip = _tp(q)


func _whip_pts(top: Vector2, hd: Vector2, wd: Vector2, ln: float, lash: float, curl: float) -> Array:
	var n := 14
	var seg := ln / n
	var q := top
	var pts := [q]
	for i in n:
		var f := float(i + 1) / n
		var d := hd.slerp(wd, minf(1.0, f * 3.0)).rotated(curl * f * f + sin(t * 9.0 - f * 6.0) * 0.08 * (1.2 - lash))
		q += d * seg
		pts.append(q)
	return pts


## A tapering line through pts, w0 thick at the start to w1 at the end.
func _whip_line(pts: Array, c: Color, w0: float, w1: float) -> void:
	for i in pts.size() - 1:
		_line(pts[i], pts[i + 1], c, lerpf(w0, w1, float(i) / (pts.size() - 1)))


func _ellipse(c: Vector2, rx: float, ry: float, col: Color, w: float) -> void:
	var prev := c + Vector2(rx, 0)
	for i in range(1, 11):
		var a := i * TAU / 10.0
		var q := c + Vector2(cos(a) * rx, sin(a) * ry)
		_line(prev, q, col, w)
		prev = q


## A flail: a short haft, a chain of iron links and a spiked ball. The ball
## hangs, or flies out along the haft by "fling"; "chain" fixes its angle.
func _flail(hand: Vector2, sw_d: Vector2, p: Dictionary, col: Color, mono: bool, echo: int) -> void:
	var top := hand + sw_d * (0.8 if prisoner else 7.0)
	var cd: Vector2
	var ln := 13.0 if prisoner else 10.0
	if p.has("aim"):
		# the chain pays out to a far point ("reach" 0..1)
		var av: Vector2 = Vector2(p["aim"]) - top
		cd = av.normalized()
		ln = lerpf(10.0, av.length(), clampf(float(p.get("reach", 1.0)), 0.0, 1.0))
	elif p.has("chain"):
		cd = Vector2.from_angle(deg_to_rad(float(p["chain"])))
	else:
		var hang := Vector2(0.15, 1.0).normalized().rotated(sin(t * 3.0) * 0.12)
		cd = hang.slerp(sw_d, clampf(float(p.get("fling", 0.0)), 0.0, 1.0))
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ec: Color = pal["iron"]
			ec.a = col.a * 0.45 / i
			_circ(top + cd.rotated(deg_to_rad(-i * 26.0)) * ln, 2.6, ec)
	if prisoner:
		# no haft: the chain runs straight from the shackle on the fist to a
		# plain iron ball
		var plinks := maxi(6, int(ln / 2.0))
		for i in range(1, plinks):
			_circ(top + cd * ln * i / plinks, 0.6, _c("iron", col, mono))
		var PB := top + cd * ln
		_circ(PB, 3.1, _c("iron", col, mono))
		if not mono:
			_circ(PB + Vector2(-1.0, -1.0), 0.9, _c("blade_hi", col, mono))
		_tip = _tp(PB)
		return
	_line(hand - sw_d * 2.5, top, _c("grip", col, mono), 1.8)
	_circ(top, 0.9, _c("gold", col, mono))
	var links := maxi(5, int(ln / 2.5))
	for i in range(1, links):
		_circ(top + cd * ln * i / links, 0.55, _c("blade", col, mono))
	var B := top + cd * ln
	var sc := _c("blade", col, mono)
	for k in 6:
		var sd := Vector2.from_angle(k * TAU / 6.0 + 0.3)
		_line(B, B + sd * 3.9, sc, 0.9)
	_circ(B, 2.6, _c("iron", col, mono))
	if not mono:
		_circ(B + Vector2(-0.8, -0.8), 0.8, _c("blade_hi", col, mono))
	_tip = _tp(B)


## The reaper's scythe: a long snath held near its middle, the crescent blade
## at the top hooking forward and down toward the wielder.
func _scythe(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 16.0))
				var ep := Vector2(-ed.y, ed.x)
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				var et := hand + ed * 15.0
				_line(et, et + ep * 8.0, ec, 2.0)
				_line(et + ep * 8.0, et + ep * 13.0 - ed * 4.0, ec, 1.4)
	_line(hand - sw_d * 9.0, hand + sw_d * 15.5, _c("grip", col, mono), 1.5)
	_line(hand + sw_d * 4.0, hand + sw_d * 4.0 + perp * 2.2, _c("grip", col, mono), 1.0)
	var T := hand + sw_d * 15.0
	_poly([T + sw_d * 1.5, T + perp * 5.0 + sw_d * 1.6, T + perp * 10.0 + sw_d * 0.2, T + perp * 14.0 - sw_d * 4.0,
		T + perp * 9.5 - sw_d * 1.6, T + perp * 5.0 - sw_d * 0.6, T - sw_d * 0.8], _c("blade", col, mono))
	if not mono:
		_line(T + perp * 5.0 - sw_d * 0.6, T + perp * 9.5 - sw_d * 1.6, _c("blade_hi", col, mono), 0.7)
		_line(T + perp * 9.5 - sw_d * 1.6, T + perp * 13.5 - sw_d * 3.8, _c("blade_hi", col, mono), 0.6)
	_circ(T, 1.1, _c("gold", col, mono))
	_tip = _tp(T + perp * 14.0 - sw_d * 4.0)


## Werewolf claws: three long hooked talons off the front hand; motion
## blur echoes fan out the way a sword's do.
func _talons(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s2 in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s2 * i * 20.0))
				var ec := Color(0.95, 0.92, 0.85, col.a * 0.4 / i)
				_line(hand, hand + ed * 8.0, ec, 2.0)
	var cc := _c("blade", col, mono)
	for i in 3:
		var o := perp * (i - 1) * 1.3
		var mid := hand + o + sw_d * 4.0
		_line(hand + o, mid, cc, 1.0)
		_line(mid, mid + sw_d * 3.0 + perp * 1.0, cc, 0.8)
	_tip = _tp(hand + sw_d * 7.0)


func _sword(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# sword (with optional motion-blur echoes)
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 16.0, ec, 2.0)
	if janissary:
		# a yatagan: the blade bows forward toward the edge; eared bone grip
		var prev3 := hand
		for i in range(1, 7):
			var k := i / 6.0
			var q := hand + sw_d * 15.0 * k + perp * (2.6 * k * k - 1.4 * k)
			_line(prev3, q, _c("blade", col, mono), 1.8)
			if not mono and i > 1:
				_line(prev3 - perp * 0.5, q - perp * 0.5, _c("blade_hi", col, mono), 0.6)
			prev3 = q
		_line(hand - sw_d * 3.0, hand, _c("grip", col, mono), 1.7)
		_line(hand - sw_d * 3.0, hand - sw_d * 4.0 + perp * 1.4, _c("grip", col, mono), 1.0)
		_line(hand - sw_d * 3.0, hand - sw_d * 4.0 - perp * 1.4, _c("grip", col, mono), 1.0)
		_line(hand + perp * 1.2, hand - perp * 1.2, _c("gold", col, mono), 1.3)
		_tip = _tp(prev3)
		return
	if centauress:
		# a kopis: a forward-curved blade, widest toward the tip, with a hooked
		# bird's-head grip
		var prevk := hand
		for i in range(1, 7):
			var k := i / 6.0
			var q := hand + sw_d * 14.0 * k + perp * (1.6 * k - 2.8 * k * k * k)
			_line(prevk, q, _c("blade", col, mono), 1.5 + k * 0.9 if k < 0.9 else 1.4)
			if not mono and i > 1:
				_line(prevk + perp * 0.6, q + perp * 0.6, _c("blade_hi", col, mono), 0.5)
			prevk = q
		_line(hand - sw_d * 2.6, hand, _c("grip", col, mono), 1.7)
		_line(hand - sw_d * 2.6, hand - sw_d * 3.4 - perp * 1.2, _c("grip", col, mono), 1.3)
		_line(hand + perp * 1.3, hand - perp * 1.3, _c("gold", col, mono), 1.0)
		_tip = _tp(prevk)
		return
	if mamluk:
		# a kilij: a curved blade that flares into a broad yelman near the tip,
		# a cross guard with down-swept langets
		var prevm := hand
		for i in range(1, 8):
			var k := i / 7.0
			var q := hand + sw_d * 16.0 * k - perp * 3.6 * k * k
			var wd := 1.5 + (1.0 if k > 0.6 and k < 0.95 else 0.0)
			_line(prevm, q, _c("blade", col, mono), wd)
			if not mono and i > 1:
				_line(prevm + perp * 0.5, q + perp * 0.5, _c("blade_hi", col, mono), 0.5)
			prevm = q
		_line(hand - sw_d * 3.0, hand, _c("grip", col, mono), 1.7)
		_line(hand + perp * 2.2, hand - perp * 2.2, _c("gold", col, mono), 1.2)
		_tip = _tp(prevm)
		return
	if rajput:
		# a khanda: a straight double-edged blade widening to a blunt tip, a
		# basket hilt, and a long curved spike behind the pommel
		var kb := _c("blade", col, mono)
		_poly([hand + perp * 0.9, hand + sw_d * 14.0 + perp * 1.6, hand + sw_d * 16.0 + perp * 1.0, hand + sw_d * 16.0 - perp * 1.0,
			hand + sw_d * 14.0 - perp * 1.6, hand - perp * 0.9], kb)
		if not mono:
			_line(hand + sw_d * 1.5, hand + sw_d * 14.5, _c("blade_hi", col, mono), 0.5)
		var g := _c("gold", col, mono)
		_line(hand + perp * 1.8, hand - perp * 1.8, g, 1.2)
		_line(hand + perp * 1.8, hand - sw_d * 3.0 + perp * 1.8, g, 0.7)
		_line(hand - sw_d * 3.0, hand, _c("grip", col, mono), 1.6)
		_line(hand - sw_d * 3.0, hand - sw_d * 6.0 - perp * 1.2, g, 0.7)
		_tip = _tp(hand + sw_d * 16.0)
		return
	if shamshir or lamia or skeleton:
		# a deeply curved shamshir: the curve grows toward the tip; down-turned
		# quillons and a pistol grip (a skeleton's is pitted with rust and
		# notched along the edge)
		var prev2 := hand
		for i in range(1, 8):
			var k := i / 7.0
			var q := hand + sw_d * 16.0 * k - perp * 6.0 * k * k * k
			_line(prev2, q, _c("blade", col, mono), 1.9 if k < 0.85 else 1.3)
			if not mono and i > 1:
				_line(prev2 + perp * 0.55, q + perp * 0.55, _c("blade_hi", col, mono), 0.6)
			if skeleton and not mono and i % 2 == 0:
				_circ(q.lerp(prev2, 0.5) - perp * 0.3, 0.6, _c("rust", col, mono))
			prev2 = q
		_line(hand - sw_d * 2.8, hand, _c("grip", col, mono), 1.8)
		_line(hand - sw_d * 2.8, hand - sw_d * 3.6 + perp * 1.0, _c("grip", col, mono), 1.6)
		_line(hand + perp * 2.4 + sw_d * 0.9, hand + perp * 0.4, _c("gold", col, mono), 1.1)
		_line(hand - perp * 2.4 + sw_d * 0.9, hand - perp * 0.4, _c("gold", col, mono), 1.1)
		_tip = _tp(prev2)
		return
	if corsair or pirate or mermaid:
		# curved cutlass: the blade sweeps back toward the spine, a knuckle-bow guard
		# (the pirate's saber is longer and more curved, with a brass cup)
		var bl := 17.5 if pirate else 15.0
		var cv := 4.4 if pirate else 3.2
		if pirate:
			_circ(hand + sw_d * 0.4, 1.9, _c("gold", col, mono))
		var prev := hand
		for i in range(1, 7):
			var k := i / 6.0
			var q := hand + sw_d * bl * k - perp * cv * k * k
			_line(prev, q, _c("blade", col, mono), 2.4 - k * 0.8)
			if not mono and i > 1:
				_line(prev + perp * 0.6, q + perp * 0.6, _c("blade_hi", col, mono), 0.7)
			prev = q
		_line(hand - sw_d * 3.0, hand, _c("grip", col, mono), 1.8)
		_line(hand + perp * 2.0, hand - sw_d * 3.2 + perp * 1.6, _c("gold", col, mono), 0.9)
		_line(hand + perp * 2.2, hand - perp * 2.2, _c("gold", col, mono), 1.5)
		_tip = _tp(prev)
		return
	_line(hand, hand + sw_d * 16.0, _c("blade", col, mono), 2.0)
	if not mono:
		_line(hand + sw_d * 2.0 + perp * 0.5, hand + sw_d * 15.0 + perp * 0.5, _c("blade_hi", col, mono), 0.8)
	_line(hand - sw_d * 3.0, hand, _c("grip", col, mono), 1.8)
	if ninja:
		# a square iron guard on the straight ninjato
		_poly([hand + perp * 1.7 + sw_d * 0.6, hand + perp * 1.7 - sw_d * 0.8, hand - perp * 1.7 - sw_d * 0.8,
			hand - perp * 1.7 + sw_d * 0.6], _c("gold", col, mono))
	else:
		_line(hand + perp * 2.2, hand - perp * 2.2, _c("gold", col, mono), 1.5)
	_tip = _tp(hand + sw_d * 16.0)


func _holystaff(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long shaft held near the butt, a gold ring head with a gem and two
	# small wings; swung like a mace
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 20.0))
				var ec: Color = pal["gold"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 17.0, ec, 1.6)
	_line(hand - sw_d * 4.0, hand + sw_d * 14.0, _c("grip", col, mono), 1.6)
	var h := hand + sw_d * 17.0
	var g := _c("gold", col, mono)
	_line(h - sw_d * 3.0 + perp * 2.6, h - sw_d * 4.5 + perp * 4.5, g, 1.0)
	_line(h - sw_d * 3.0 - perp * 2.6, h - sw_d * 4.5 - perp * 4.5, g, 1.0)
	_circ(h, 3.0, g)
	_circ(h, 1.7, _c("gem", col, mono))
	if not mono:
		draw_rect(Rect2(_tp(h + Vector2(-0.6, -0.8)), Vector2(1, 1)), Color(1, 1, 1, col.a))
	_tip = _tp(h)


func _rapier(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long needle blade, swept guard looping over the hand
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 14.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 19.0, ec, 1.0)
	_line(hand, hand + sw_d * 19.0, _c("blade", col, mono), 1.1)
	if not mono:
		_line(hand + sw_d * 2.0, hand + sw_d * 12.0, _c("blade_hi", col, mono), 0.6)
	_line(hand - sw_d * 2.5, hand, _c("grip", col, mono), 1.6)
	var g := _c("gold", col, mono)
	_line(hand + sw_d * 1.2 + perp * 2.0, hand - sw_d * 1.5 + perp * 2.4, g, 0.9)
	_line(hand - sw_d * 1.5 + perp * 2.4, hand - sw_d * 2.6, g, 0.9)
	_line(hand + perp * 1.8, hand - perp * 1.8, g, 1.1)
	_tip = _tp(hand + sw_d * 19.0)


func _saya(m: Vector2, sd: Vector2, col: Color, mono: bool) -> void:
	# lacquered scabbard: a collar at the mouth, a cap at the tip
	_line(m, m + sd * 16.0, _c("saya", col, mono), 1.8)
	_line(m - sd * 0.2, m + sd * 1.2, _c("gold", col, mono), 2.2)
	_circ(m + sd * 16.0, 0.9, _c("gold", col, mono))


func _katana(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long, gently curved single edge; round guard; long two-hand grip
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 20.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 18.0, ec, 1.8)
	var prev := hand + sw_d * 0.8
	for i in range(1, 7):
		var k := i / 6.0
		var q := hand + sw_d * (0.8 + 17.2 * k) - perp * 1.5 * k * k
		_line(prev, q, _c("blade", col, mono), 1.9 - k * 0.6)
		if not mono and i > 1:
			_line(prev + perp * 0.5, q + perp * 0.5, _c("blade_hi", col, mono), 0.6)
		prev = q
	_line(hand - sw_d * 4.5, hand + sw_d * 0.3, _c("grip", col, mono), 1.9)
	_circ(hand + sw_d * 0.8, 1.5, _c("gold", col, mono))
	_tip = _tp(prev)


func _dagger(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if hashashin:
		_jambiya(hand, sw_d, perp, col, mono, echo)
		return
	# short, slim blade with a small crossguard
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 26.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 9.0, ec, 1.6)
	_line(hand, hand + sw_d * 9.0, _c("blade", col, mono), 1.6)
	if not mono:
		_line(hand + sw_d * 1.5 + perp * 0.4, hand + sw_d * 8.0 + perp * 0.4, _c("blade_hi", col, mono), 0.7)
	_line(hand - sw_d * 2.0, hand, _c("grip", col, mono), 1.6)
	_line(hand + perp * 1.6, hand - perp * 1.6, _c("gold", col, mono), 1.2)
	_tip = _tp(hand + sw_d * 9.0)


func _tp(v: Vector2) -> Vector2:
	return _base + _pivot + (v - _pivot).rotated(_rot)


## The horse: pose keys "gallop" (bool, legs cycle) and "rear" (degrees,
## negative lifts the forehand; front legs tuck while rearing).
func _horse(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.2 if gallop else 0.0
	var rearing := float(p.get("rear", 0.0)) != 0.0
	var hc := _c("horse", col, mono)
	var hc2 := _c("horse2", col, mono)
	var mc := _c("mane", col, mono)
	var flow := (3.0 if gallop else 0.0) + sin(t * 6.0) * 0.8
	# a pegasus in flight tucks its forelegs and trails its hind legs
	var fly := winged and gallop
	var flap := sin(t * (16.0 if gallop else 5.0))
	if thestral:
		_batwing(flap + 0.35, _c("wing2", col, mono), _c("bone", col, mono))
	elif winged:
		_wing(flap + 0.35, _c("wing2", col, mono))
	# tail and far-side legs
	if skelhorse:
		# a tail of little vertebrae trailing a few rotted wisps of hair
		for i in 5:
			var tq := Vector2(-12.5 - i * 1.4 - flow * i * 0.15, -20.5 + i * 1.6 + flow * i * 0.05)
			_circ(tq, 0.9 - i * 0.1, hc2)
			if i >= 2:
				_line(tq, tq + Vector2(-2.6 - flow * 0.6, 2.6 + i * 0.5), mc, 0.6)
	else:
		_poly([Vector2(-12, -21), Vector2(-19 - flow, -13 + flow * 0.3), Vector2(-16 - flow, -10), Vector2(-12.5, -17)], mc)
	if fly:
		_hleg_trail(Vector2(-8, -15), hc2, col, mono)
	else:
		_hleg(Vector2(-8, -15), ph + 0.5, gallop, false, hc2, col, mono)
	_hleg(Vector2(8, -15), ph, gallop and not fly, rearing or fly, hc2, col, mono)
	# body, neck, head, ear, mane, saddle blanket
	if skelhorse:
		_bone_horse(gallop, col, mono)
	else:
		_poly([Vector2(-13, -17), Vector2(-11, -22), Vector2(-4, -24), Vector2(6, -24), Vector2(11, -21),
			Vector2(12, -16), Vector2(6, -13), Vector2(-8, -13)], hc)
	if skelhorse:
		pass
	elif headless:
		# the neck ends in a ragged stump, and a wisp of ghostfire streams off it
		_poly([Vector2(6, -22), Vector2(10, -29), Vector2(13.5, -28.4), Vector2(12, -18)], hc)
		_line(Vector2(7, -23), Vector2(10.4, -29), mc, 1.8)
		_line(Vector2(10, -29.2), Vector2(13.6, -28.6), Color(0.05, 0.04, 0.06, col.a) if not mono else col, 1.0)
		_wisp(Vector2(11.8, -29.6), Vector2(0.35, -1).normalized(), 2.0 + (3.0 if gallop else 0.0), col, mono, 0.9)
	else:
		_poly([Vector2(6, -22), Vector2(11, -32), Vector2(15, -31), Vector2(12, -18)], hc)
		_poly([Vector2(11, -33), Vector2(15, -34), Vector2(20, -28), Vector2(18, -25.5), Vector2(13, -28)], hc)
		_poly([Vector2(12, -33), Vector2(13, -36.5), Vector2(14.5, -33)], hc)
		_line(Vector2(7, -23), Vector2(12, -33), mc, 1.8)
	_poly([Vector2(-6, -24.5), Vector2(4, -24.5), Vector2(4, -19), Vector2(-6, -19)], _c("coat", col, mono))
	if cowboy:
		# a pinto: white patches on the flank and shoulder, a blaze down the
		# face; a saddle horn
		var pz := _c("patch", col, mono)
		_poly([Vector2(-12.5, -18), Vector2(-10.5, -22), Vector2(-7, -21.5), Vector2(-7.5, -15), Vector2(-11.5, -14)], pz)
		_poly([Vector2(5, -19), Vector2(8.5, -22.5), Vector2(11.5, -19.5), Vector2(9.5, -14), Vector2(6, -14.5)], pz)
		_line(Vector2(14.5, -32.5), Vector2(19.2, -27.6), pz, 1.0)
		_line(Vector2(3.6, -24.4), Vector2(4.2, -26.2), _c("saddle", col, mono), 1.2)
	if plainsrider:
		_war_paint(p, col, mono)
	if kiba:
		# red silk tassels hanging from the crupper and the breast strap
		var tsl := _c("tassel", col, mono)
		var sw3 := sin(t * 5.0) * 0.4 + (0.8 if p.get("gallop", false) else 0.0)
		_line(Vector2(-6, -24), Vector2(-12.5, -19), _c("saddle", col, mono), 0.8)
		_line(Vector2(6, -23), Vector2(11, -19), _c("saddle", col, mono), 0.8)
		for q in [Vector2(-8, -22.4), Vector2(-10.2, -20.6), Vector2(-12.4, -19.0), Vector2(8.2, -21.4), Vector2(10.4, -19.6)]:
			_line(q, q + Vector2(-sw3 * 0.6, 3.0), tsl, 0.9)
	if caparison:
		# a long drape over the barrel, scalloped hem, gold trim and an emblem;
		# a little cloth hood over the head
		var dc := _c("drape", col, mono)
		var dg := _c("gold", col, mono)
		var dw := sin(t * 5.0) * 0.4 + (0.8 if p.get("gallop", false) else 0.0)
		_poly([Vector2(-13, -21.5), Vector2(-4, -23.6), Vector2(6, -23.6), Vector2(11.5, -21.0), Vector2(12, -14.5),
			Vector2(9, -12.2 - dw), Vector2(6, -13.8), Vector2(3, -12.0 - dw), Vector2(0, -13.8), Vector2(-3, -12.0 - dw),
			Vector2(-6, -13.8), Vector2(-9, -12.2 - dw), Vector2(-12.5, -14.0), Vector2(-14.5 - dw, -17.0)], dc)
		_line(Vector2(-12.6, -14.0), Vector2(12, -14.0), dg, 0.7)
		_line(Vector2(-13, -21.4), Vector2(-4, -23.5), dg, 0.8)
		_line(Vector2(-4, -23.5), Vector2(6, -23.5), dg, 0.8)
		_circ(Vector2(0.5, -18.5), 1.9, dg)
		_circ(Vector2(0.5, -18.5), 1.0, _c("drape2", col, mono))
		_poly([Vector2(12.5, -33.4), Vector2(15.5, -34.0), Vector2(17.8, -30.6), Vector2(14.0, -29.0)], dc)
		_line(Vector2(12.5, -33.4), Vector2(14.0, -29.0), dg, 0.6)
	if thestral:
		# gaunt: ribs, spine knobs and a bony ridge down the long face
		var rb := _c("rib", col, mono)
		for i in 4:
			_line(Vector2(-5.0 + i * 3.0, -19.0), Vector2(-4.0 + i * 3.0, -14.5), rb, 0.8)
		_circ(Vector2(-9, -22), 0.9, rb)
		_circ(Vector2(-11, -20.5), 0.8, rb)
		_line(Vector2(12.5, -33), Vector2(19, -28), rb, 0.8)
		_line(Vector2(8, -22), Vector2(12.5, -31), rb, 0.7)
		if not mono:
			_circ(Vector2(16, -30.3), 1.2, Color(0.75, 1.0, 1.0, col.a * 0.35))
			_circ(Vector2(16, -30.3), 0.8, Color(1, 1, 1, col.a))
	elif not mono and not headless and not skelhorse:
		draw_rect(Rect2(_tp(Vector2(16, -30.5)), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
	# near-side legs
	if fly:
		_hleg_trail(Vector2(-10, -15), hc, col, mono)
	else:
		_hleg(Vector2(-10, -15), ph, gallop, false, hc, col, mono)
	_hleg(Vector2(6, -15), ph + 0.5, gallop and not fly, rearing or fly, hc, col, mono)
	if thestral:
		_batwing(flap, _c("wing", col, mono), _c("bone", col, mono))
	elif winged:
		_wing(flap, _c("wing", col, mono))


## The skeleton horse's body: a hipbone over the hind legs, a knobbly spine,
## a barrel of bare ribs with the ground showing through, a shoulder blade,
## the neck vertebrae and a long horse's skull with a ghostly light burning in
## the socket.
func _bone_horse(gallop: bool, col: Color, mono: bool) -> void:
	var bn := _c("horse", col, mono)
	var bd := _c("horse2", col, mono)
	_poly([Vector2(-13, -20.5), Vector2(-10, -23.6), Vector2(-6.4, -22.6), Vector2(-7.4, -18.2), Vector2(-10.6, -16.4),
		Vector2(-12.6, -17.6)], bn)
	_line(Vector2(-11, -22.8), Vector2(8, -23.4), bd, 1.2)
	for i in 10:
		_circ(Vector2(-11, -22.9).lerp(Vector2(8, -23.5), i / 9.0), 0.75, bn)
	for k in 6:
		var x := -5.0 + k * 2.2
		var bot := -14.6 + absf(k - 2.5) * 0.5
		_line(Vector2(x, -23.2), Vector2(x + 1.7, -19.2), bn, 0.8)
		_line(Vector2(x + 1.7, -19.2), Vector2(x + 0.9, bot), bn, 0.7)
	_line(Vector2(-3.4, -14.6), Vector2(9.2, -15.6), bd, 0.8)
	_poly([Vector2(5.2, -23.8), Vector2(9.6, -22.8), Vector2(8.6, -15.6), Vector2(6.8, -16.6)], bn)
	_line(Vector2(8, -23), Vector2(12.4, -31.6), bd, 0.9)
	for i in 6:
		_circ(Vector2(8, -23).lerp(Vector2(12.4, -31.6), i / 5.0), 1.25 - i * 0.06, bn)
	_poly([Vector2(10.8, -33.2), Vector2(14.6, -34.6), Vector2(20, -28.4), Vector2(18.6, -25.4), Vector2(16.4, -26.4), Vector2(12.6, -28.2)], bn)
	_poly([Vector2(13, -28), Vector2(18.6, -25.4), Vector2(17.6, -24.0), Vector2(13.6, -26.2)], bd)
	_poly([Vector2(11.6, -33.4), Vector2(12.4, -36), Vector2(13.6, -33.8)], bn)
	if not mono:
		var dk := Color(0.06, 0.04, 0.07, col.a)
		_circ(Vector2(14.8, -31.0), 1.3, dk)
		_line(Vector2(19.0, -28.2), Vector2(19.5, -27.0), dk, 0.6)
		_line(Vector2(15.4, -25.9), Vector2(18.4, -25.4), dk, 0.4)
		var gl := _c("glow", col, mono)
		var fl := 0.25 + 0.1 * sin(t * 9.0) + (0.1 if gallop else 0.0)
		draw_circle(_tp(Vector2(15.0, -31.0)), 2.2, Color(gl.r, gl.g, gl.b, fl * col.a))
		draw_rect(Rect2(_tp(Vector2(14.6, -31.4)), Vector2(1, 1)), gl)


## The centaur's horse half: the horse's tail, legs and barrel with no neck or
## head; the chest swells up at the front to meet the man's waist. Same pose
## keys as the horse ("gallop", "rear").
func _centaur_body(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.2 if gallop else 0.0
	var rearing := float(p.get("rear", 0.0)) != 0.0
	var hc := _c("horse", col, mono)
	var hc2 := _c("horse2", col, mono)
	var flow := (3.0 if gallop else 0.0) + sin(t * 6.0) * 0.8
	_poly([Vector2(-12, -21), Vector2(-19 - flow, -13 + flow * 0.3), Vector2(-16 - flow, -10), Vector2(-12.5, -17)], _c("mane", col, mono))
	_hleg(Vector2(-8, -15), ph + 0.5, gallop, false, hc2, col, mono)
	_hleg(Vector2(8, -15), ph, gallop, rearing, hc2, col, mono)
	_poly([Vector2(-13, -17), Vector2(-11, -22), Vector2(-4, -23.5), Vector2(3, -23.5), Vector2(6, -25.5), Vector2(10, -25),
		Vector2(12.5, -21), Vector2(12, -16), Vector2(6, -13), Vector2(-8, -13)], hc)
	if not mono:
		# a paler belly, and dapples on the rump
		_line(Vector2(-7, -13.6), Vector2(6, -13.6), hc.lightened(0.15), 1.0)
		for q in [Vector2(-10, -19), Vector2(-7.5, -20.5), Vector2(-8.5, -17.2)]:
			_circ(q, 0.8, hc.lightened(0.12))
	_hleg(Vector2(-10, -15), ph, gallop, false, hc, col, mono)
	_hleg(Vector2(6, -15), ph + 0.5, gallop, rearing, hc, col, mono)


## A dromedary: long knobbly legs, a single hump under a fringed saddle
## blanket, and a neck that dips forward before rising to the head.
func _camel(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 2.6 if gallop else 0.0
	var hc := _c("horse", col, mono)
	var hc2 := _c("horse2", col, mono)
	var mc := _c("mane", col, mono)
	var sway := sin(t * 6.0) * 0.8
	# tail and far-side legs (a camel paces: both legs on one side move together)
	_line(Vector2(-12, -28), Vector2(-14.5, -21 + sway), hc2, 1.2)
	_circ(Vector2(-14.5, -20.5 + sway), 1.3, mc)
	_hleg(Vector2(-8, -23), ph + 0.5, gallop, false, hc2, col, mono, 23.0)
	_hleg(Vector2(7, -23), ph + 0.5, gallop, false, hc2, col, mono, 23.0)
	# barrel, hump, neck, head, ear
	_poly([Vector2(-13, -26), Vector2(-11, -30), Vector2(-6, -33), Vector2(-1, -38), Vector2(4, -33),
		Vector2(9, -31), Vector2(11, -27), Vector2(8, -22), Vector2(-9, -22)], hc)
	_poly([Vector2(7, -31), Vector2(12, -25), Vector2(16, -25.5), Vector2(19, -32), Vector2(21, -39),
		Vector2(18, -40), Vector2(16, -33), Vector2(12, -28.5)], hc)
	_poly([Vector2(17, -41), Vector2(22, -42), Vector2(27.5, -38.5), Vector2(27, -36.5), Vector2(21, -37)], hc)
	_poly([Vector2(17.5, -41), Vector2(18, -43.5), Vector2(19.5, -41.5)], hc2)
	# saddle blanket draped over the hump, with a fringe
	_poly([Vector2(-7, -34.5), Vector2(-1, -39.5), Vector2(5, -34.5), Vector2(5, -29), Vector2(-7, -29)], _c("coat", col, mono))
	_line(Vector2(-7, -29), Vector2(5, -29), _c("band", col, mono), 1.2)
	if not mono:
		for i in 5:
			_line(Vector2(-6 + i * 2.6, -28.5), Vector2(-6 + i * 2.6, -26.5 + sway * 0.3), _c("band", col, mono), 0.8)
		draw_rect(Rect2(_tp(Vector2(23, -40)), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
		# bridle rope to the rider's hands
		_line(Vector2(25, -38), Vector2(5, -40), _c("band", col, mono), 0.7)
	# near-side legs
	_hleg(Vector2(-10, -23), ph, gallop, false, hc, col, mono, 23.0)
	_hleg(Vector2(5, -23), ph, gallop, false, hc, col, mono, 23.0)


## A giant flightless running bird: a deep egg of plumage on two long scaly
## legs, a long neck, a hooked beak and a crest of red quills. Pose keys:
## "gallop" (legs cycle), "peck" 0..1 (neck lunges forward and down),
## "rake" 0..1 (the near leg kicks forward, talons first), "flare" 0..1
## (the stubby wings lift), "tuck" (legs drawn up in a leap).
func _runbird(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var tuck: bool = p.get("tuck", false)
	var ph := t * 3.6 if gallop else 0.0
	var pk := clampf(float(p.get("peck", 0.0)), 0.0, 1.0)
	var rk := clampf(float(p.get("rake", 0.0)), 0.0, 1.0)
	var fl := clampf(float(p.get("flare", 0.0)), 0.0, 1.0)
	var bc := _c("horse", col, mono)
	var bc2 := _c("horse2", col, mono)
	var crest := _c("mane", col, mono)
	var belly := _c("belly", col, mono)
	var lc := _c("talon", col, mono)
	var bob := sin(t * (12.0 if gallop else 3.0)) * (1.2 if gallop else 0.4)
	# tail: a fan of long dark plumes, tipped in the crest colour
	var tw := sin(t * 5.0) * 0.8 + (2.0 if gallop else 0.0)
	for i in 3:
		var a0 := Vector2(-11, -28 + i * 1.8)
		var tip := Vector2(-21 - tw - i * 0.8, -36 + i * 5.0 + tw * 0.3)
		_poly_safe([a0 + Vector2(0.5, -1.6), tip, a0 + Vector2(0.5, 1.6)], bc2)
		_line(tip.lerp(a0, 0.3), tip, crest, 1.0)
	# far leg
	_birdleg(Vector2(0, -24), ph + 0.5, gallop, tuck, 0.0, bc2, lc.darkened(0.3), col, mono)
	# body: a deep egg of plumage with a pale breast
	_poly([Vector2(-12, -28), Vector2(-9, -33), Vector2(-2, -35), Vector2(5, -34), Vector2(9, -30),
		Vector2(8, -25), Vector2(2, -22), Vector2(-6, -22.5), Vector2(-11, -25)], bc)
	_poly_safe([Vector2(-4, -22.6), Vector2(2, -22.2), Vector2(8, -25.5), Vector2(8.6, -29), Vector2(5, -24.5), Vector2(-3, -24.2)], belly)
	# the neck: two segments that swing forward and down to peck
	var nb := Vector2(6, -31)
	var hd := Vector2(11, -45 + bob).lerp(Vector2(23, -30), pk)
	var nm := Vector2(9.5, -37).lerp(Vector2(15, -34), pk)
	_line(nb, nm, bc, 4.2)
	_line(nm, hd, bc, 3.0)
	_line(nb + Vector2(1.6, 0.6), nm + Vector2(1.4, 0.2), belly, 1.2)
	# head, hooked beak, eye, crest of quills
	var hdir := Vector2(1, 0).rotated(lerpf(0.05, 0.75, pk))
	var hn := Vector2(-hdir.y, hdir.x)
	_circ(hd, 2.7, bc)
	var bk := _c("beak", col, mono)
	_poly_safe([hd + hdir * 1.4 - hn * 1.5, hd + hdir * 7.0 - hn * 0.6, hd + hdir * 7.6 + hn * 1.0,
		hd + hdir * 6.2 + hn * 0.7, hd + hdir * 1.6 + hn * 1.2], bk)
	_line(hd + hdir * 2.0 + hn * 0.2, hd + hdir * 6.0 + hn * 0.2, bk.darkened(0.3), 0.5)
	for i in 3:
		var cb := hd - hdir * 1.0 - hn * 1.8
		var ct := cb - hdir * (5.0 + i * 1.4 + fl * 1.5) - hn * (3.4 - i * 1.7 + fl * 1.5) + Vector2(-tw * 0.3, 0)
		_poly_safe([cb - hdir * 0.9, ct, cb + hdir * 0.9 + hn * 0.8], crest)
	if not mono:
		draw_rect(Rect2(_tp(hd + hdir * 0.9 - hn * 0.7), Vector2(1, 1)), Color(1.0, 0.85, 0.2, col.a))
	# saddle and girth
	_poly([Vector2(-9, -36.5), Vector2(1, -36.5), Vector2(2.5, -33), Vector2(-9.5, -32.5)], _c("coat", col, mono))
	_line(Vector2(-9, -36.4), Vector2(1, -36.4), _c("band", col, mono), 0.8)
	_line(Vector2(-3, -33), Vector2(-2, -22.5), _c("belt", col, mono), 1.0)
	# near wing: a stubby plume that flares up and back
	var wr := Vector2(-1, -30)
	var flick := sin(t * (16.0 if gallop or fl > 0.0 else 2.0)) * (8.0 if gallop or fl > 0.0 else 1.5)
	var wd := Vector2.from_angle(deg_to_rad(lerpf(168.0, 235.0, fl) + flick))
	var wn := Vector2(-wd.y, wd.x)
	_poly_safe([wr + wn * 2.6, wr + wd * 9.0 + wn * 2.0, wr + wd * 12.5, wr + wd * 9.5 - wn * 1.4,
		wr + wd * 6.5 - wn * 0.4, wr + wd * 6.5 - wn * 2.6, wr - wn * 2.2], bc2.lightened(0.1))
	_line(wr + wd * 8.5 + wn * 0.6, wr + wd * 12.0, crest, 0.8)
	# near leg (kicks forward with "rake")
	_birdleg(Vector2(-3, -24), ph, gallop, tuck, rk, bc, lc, col, mono)


## A bird leg: a feathered drumstick, then a long scaly shank bent backward
## at the ankle, and three toes with pale talons. rake swings it forward,
## talons first.
func _birdleg(top: Vector2, phase: float, gallop: bool, tuck: bool, rake: float, thigh: Color, lc: Color, col: Color, mono: bool) -> void:
	var sw := sin(phase * TAU) * 7.0 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 5.0 if gallop else 0.0
	var knee := top + Vector2(2 + sw * 0.4, 5)
	var hock := top + Vector2(-2 + sw * 0.7, 13 - lift * 0.6)
	var foot := top + Vector2(1 + sw, 24 - lift)
	if tuck:
		knee = top + Vector2(4, 3)
		hock = top + Vector2(-1, 8)
		foot = top + Vector2(5, 12)
	var toe := Vector2(1, 0)
	if rake > 0.0:
		knee = knee.lerp(top + Vector2(6, 2), rake)
		hock = hock.lerp(top + Vector2(11, 7), rake)
		foot = foot.lerp(top + Vector2(19, 4), rake)
		toe = toe.lerp(Vector2(0.6, -0.8), rake).normalized()
	_line(top, knee, thigh, 3.8)
	_line(knee, hock, lc, 1.6)
	_line(hock, foot, lc, 1.3)
	_line(foot, foot + toe * 3.2, lc, 1.0)
	_line(foot, foot + toe.rotated(-0.6) * 2.6, lc, 0.9)
	_line(foot, foot - toe * 1.6, lc, 0.9)
	if not mono:
		var tal := Color(0.95, 0.92, 0.84, col.a)
		draw_rect(Rect2(_tp(foot + toe * 3.6), Vector2(1, 1)), tal)
		draw_rect(Rect2(_tp(foot + toe.rotated(-0.6) * 3.0), Vector2(1, 1)), tal)


## The bear, drawn whole: hind legs stay planted while the forequarters rear up
## around the hips; the lower jaw swings open to bite.
func _bear(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.0 if gallop else 0.0
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var paw := float(p.get("paw", 0.0))
	var down := float(p.get("down", 0.0))
	var fur := _c("horse", col, mono)
	var fur2 := _c("horse2", col, mono)
	var muzzle := _c("belly", col, mono)
	var dark := _c("mane", col, mono)
	var breath := sin(t * 2.5) * 0.5
	_base.x += float(p.get("lunge", 0.0))
	_base.y += down * 4.0
	var r0 := _rot
	var leg := 10.0 - down * 6.0
	# hind legs stay on the ground
	_pivot = Vector2(-12, -8)
	_bleg(Vector2(-10, -10), ph + 0.5, gallop, leg, fur2, col, mono)
	# forequarters rear up around the hips
	_rot = r0 - rise * deg_to_rad(50.0)
	var raised := paw > 0.0 and rise > 0.3
	if raised:
		_line(Vector2(7, -14), Vector2(14, -18), fur2, 4.2)
		_claws(Vector2(14, -18), col, mono)
	else:
		_bleg(Vector2(8, -10), ph, gallop, leg, fur2, col, mono)
	# body with a shoulder hump, short tail
	_circ(Vector2(-17, -18), 2.0, fur)
	_poly([Vector2(-18, -14), Vector2(-15, -23), Vector2(-6, -26 + breath), Vector2(2, -29 + breath),
		Vector2(9, -26), Vector2(12, -19), Vector2(11, -11), Vector2(3, -8), Vector2(-14, -8)], fur)
	_poly([Vector2(-12, -9), Vector2(3, -9), Vector2(8, -12), Vector2(-4, -12.5)], fur2)
	# head: skull, ears, snout, jaw
	var h := Vector2(15, -21 + dip * 5.0)
	_circ(h + Vector2(-1, 0), 5.5, fur)
	_circ(h + Vector2(-4, -5), 1.8, fur)
	_circ(h + Vector2(0, -5.5), 1.8, fur)
	if not mono:
		_circ(h + Vector2(-4, -5), 0.8, dark)
	var hinge := h + Vector2(2, 1.5)
	var jd := Vector2(1, 0).rotated(maw * 0.6)
	var jp := Vector2(-jd.y, jd.x)
	if maw > 0.15 and not mono:
		# mouth interior and fangs show once the jaw drops
		_poly([hinge, hinge + Vector2(8, 0.5), hinge + jd * 7.5 + jp * 1.0], Color(0.45, 0.08, 0.1, col.a))
		for i in 2:
			var tx := hinge + Vector2(4.5 + i * 2.5, 0.5)
			_poly([tx, tx + Vector2(1.0, 0), tx + Vector2(0.5, 1.8)], Color(1, 0.98, 0.9, col.a))
			var bx := hinge + jd * (4.0 + i * 2.5)
			_poly([bx, bx + jd * 1.0, bx + jd * 0.5 - jp * 1.6], Color(1, 0.98, 0.9, col.a))
	_poly([h + Vector2(2, -2.5), h + Vector2(10.5, -0.5), h + Vector2(10.5, 1.5), h + Vector2(2, 2)], muzzle)
	_circ(h + Vector2(10.3, -0.3), 1.2, dark)
	_poly([hinge, hinge + jd * 7.5, hinge + jd * 7.0 + jp * 2.2, hinge + jp * 2.5], muzzle)
	if not mono:
		draw_rect(Rect2(_tp(h + Vector2(2.5, -2.2)), Vector2(1, 1)), Color(0.05, 0.02, 0.02, col.a))
	_tip = _tp(hinge + Vector2(7, 0))
	_eye = _tp(h + Vector2(2.5, -2.2))
	# near forepaw
	if raised:
		_line(Vector2(5, -14), Vector2(13, -14), fur, 4.6)
		_claws(Vector2(13, -14), col, mono)
	else:
		_bleg(Vector2(6, -10), ph + 0.5, gallop, leg, fur, col, mono)
	# near hind leg, planted
	_rot = r0
	_pivot = Vector2(-12, -8)
	_bleg(Vector2(-12, -10), ph, gallop, leg, fur, col, mono)


## The dragon: a heavy scaled body on four clawed legs, bat wings, a long
## neck with a horned head, a spade-tipped tail. Bear pose keys, plus
## wing (0 folded .. 1 spread) and fly (wings beating).
func _dragon(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var fly: bool = p.get("fly", false)
	var ph := t * 2.6 if gallop else 0.0
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var down := float(p.get("down", 0.0))
	var wing := float(p.get("wing", 0.6 if gallop else 0.2))
	if fly:
		wing = 0.55 + sin(t * 14.0) * 0.45
	wing = clampf(wing - down, 0.0, 1.0)
	var sc := _c("horse", col, mono)
	var sc2 := _c("horse2", col, mono)
	var belly := _c("belly", col, mono)
	var dark := _c("mane", col, mono)
	var mem := _c("wing", col, mono)
	var horn := _c("horn", col, mono)
	var breath := sin(t * 2.0) * 0.6
	_base.x += float(p.get("lunge", 0.0))
	_base.y += down * 5.0
	var r0 := _rot
	var leg := 11.0 - down * 7.0
	if fly:
		leg *= 0.75
	_pivot = Vector2(-10, -10)
	if wyvern:
		# up on its hind legs: the whole body tips back, the forequarters high
		_rot -= deg_to_rad(14.0)
		r0 = _rot
	# long tail with a spade tip (a wyvern's curls up into a barbed stinger)
	var tw := sin(t * 2.2) * 2.0
	var tail := [Vector2(-14, -17), Vector2(-22, -15), Vector2(-30, -11 + tw * 0.5), Vector2(-37, -9 + tw)]
	if wyvern:
		var sting := float(p.get("sting", 0.0))
		tail = [Vector2(-14, -17), Vector2(-23, -14), Vector2(-30, -18 + tw * 0.5 - sting * 8.0), Vector2(-28 + sting * 26.0, -27 + tw - sting * 6.0)]
	for i in 3:
		_line(tail[i], tail[i + 1], sc, 4.5 - i * 1.3)
	if wyvern:
		var tdir: Vector2 = (tail[3] - tail[2]).normalized()
		var tpp := Vector2(-tdir.y, tdir.x)
		_poly([tail[3] - tpp * 1.6, tail[3] + tdir * 4.5, tail[3] + tpp * 1.6], horn)
		_poly([tail[3] - tdir * 1.0 + tpp * 1.0, tail[3] - tdir * 2.6 + tpp * 2.8, tail[3] - tdir * 0.2 + tpp * 0.2], horn)
	else:
		_poly([tail[3] + Vector2(1, -1), tail[3] + Vector2(-4, -3.5), tail[3] + Vector2(-6, 0.5), tail[3] + Vector2(-1, 2)], sc2)
	# far legs
	_bleg(Vector2(-9, -11), ph + 0.5, gallop, leg, sc2, col, mono)
	_rot = r0 - rise * deg_to_rad(38.0)
	if not wyvern:
		_bleg(Vector2(8, -11), ph, gallop, leg, sc2, col, mono)
	# far wing, darker, behind the body
	var shp := Vector2(2, -25)
	var wa := lerpf(deg_to_rad(-150.0), deg_to_rad(-105.0), wing)
	var wl := lerpf(14.0, 24.0, wing)
	var elbow := shp + Vector2.from_angle(wa) * wl * 0.55
	var wtip := shp + Vector2.from_angle(wa + 0.35) * wl
	var wback := Vector2(-12, -22)
	_fan([shp, elbow, wtip, wtip.lerp(wback, 0.45) + Vector2(0, 2.5), wback], mem.darkened(0.3))
	_line(shp, elbow, sc2, 1.6)
	_line(elbow, wtip, sc2, 1.1)
	# body: deep chest, belly plates, spikes down the spine
	_poly([Vector2(-15, -14), Vector2(-12, -21), Vector2(-2, -24 + breath), Vector2(7, -26 + breath),
		Vector2(13, -22), Vector2(13, -14), Vector2(7, -10), Vector2(-4, -10), Vector2(-13, -11)], sc)
	_poly([Vector2(-8, -10.5), Vector2(7, -10.5), Vector2(12, -14), Vector2(12, -17), Vector2(5, -13), Vector2(-6, -12.5)], belly)
	for i in 4:
		var bp := Vector2(-10 + i * 5.0, -22.5 - i * 1.0 + breath)
		_poly([bp + Vector2(-1.5, 0.8), bp + Vector2(-0.5, -3.0), bp + Vector2(1.8, 0.8)], dark)
	# neck and horned head
	var lift := -dip * 9.0
	var neck0 := Vector2(9, -23)
	var h := Vector2(20, -36 - lift * 0.0 + dip * 9.0)
	var nmid := neck0.lerp(h, 0.5) + Vector2(-2.5, -1.5)
	_poly([Vector2(6, -26), nmid + Vector2(-2.5, -1.5), h + Vector2(-3, -2), h + Vector2(0, 2.5), nmid + Vector2(2.5, 2.5), Vector2(13, -18)], sc)
	_line(Vector2(11, -18), nmid + Vector2(2.2, 2.4), belly, 1.6)
	_line(nmid + Vector2(2.2, 2.4), h + Vector2(0.5, 2.5), belly, 1.4)
	for i in 2:
		var sp := neck0.lerp(h, 0.3 + i * 0.3) + Vector2(-3.5, -2.5)
		_poly([sp + Vector2(-1, 0.6), sp + Vector2(-1.4, -2.6), sp + Vector2(1.2, 0.2)], dark)
	_line(h + Vector2(-2, -3), h + Vector2(-8, -7), horn, 1.6)
	_line(h + Vector2(-8, -7), h + Vector2(-10, -5.5), horn, 1.0)
	_circ(h, 4.2, sc)
	var hinge := h + Vector2(3, 1.5)
	var jd := Vector2(1, 0.12).normalized().rotated(maw * 0.6)
	var jp := Vector2(-jd.y, jd.x)
	if maw > 0.15 and not mono:
		var ut := h + Vector2(11.5, -0.8)
		_poly([hinge, ut, hinge + jd * 8.0 + jp * 1.0], Color(0.5, 0.1, 0.06, col.a))
		for i in 3:
			var tx := h + Vector2(5.0 + i * 2.2, 0.0)
			_poly([tx, tx + Vector2(1.0, 0), tx + Vector2(0.5, 2.0)], Color(1, 0.98, 0.88, col.a))
			var bx := hinge + jd * (3.5 + i * 2.0)
			_poly([bx, bx + jd * 1.0, bx + jd * 0.5 - jp * 1.8], Color(1, 0.98, 0.88, col.a))
	_poly([h + Vector2(1, -3.2), h + Vector2(11.5, -1.6), h + Vector2(11.8, 0.2), h + Vector2(2, 1.5)], sc)
	_poly([h + Vector2(4, -3.4), h + Vector2(7, -3.0), h + Vector2(5, -2.0)], dark)  # brow ridge
	_circ(h + Vector2(11.2, -1.0), 0.7, dark)
	_poly([hinge, hinge + jd * 8.0, hinge + jd * 7.5 + jp * 2.0, hinge + jp * 2.4], belly)
	_line(h + Vector2(0, -3), h + Vector2(-6, -8.5), horn, 1.9)
	_line(h + Vector2(-6, -8.5), h + Vector2(-7, -11.5), horn, 1.2)
	if not mono:
		draw_rect(Rect2(_tp(h + Vector2(3.5, -2.2)), Vector2(1, 1)), Color(1, 0.85, 0.2, col.a))
	_tip = _tp(h + Vector2(11.5, 0.0))
	_eye = _tp(h + Vector2(3.5, -2.2))
	# near wing over the body
	var wa2 := wa + 0.12
	var elbow2 := shp + Vector2(1, 1) + Vector2.from_angle(wa2) * wl * 0.55
	var wtip2 := shp + Vector2(1, 1) + Vector2.from_angle(wa2 + 0.35) * wl
	var wb2 := Vector2(-9, -19)
	_fan([shp + Vector2(1, 1), elbow2, wtip2, wtip2.lerp(wb2, 0.4) + Vector2(1, 3), wtip2.lerp(wb2, 0.75) + Vector2(0, 1.5), wb2], mem)
	_line(shp + Vector2(1, 1), elbow2, sc2, 1.8)
	_line(elbow2, wtip2, sc2, 1.2)
	_line(elbow2, wtip2.lerp(wb2, 0.4) + Vector2(1, 3), sc2, 0.8)
	_circ(elbow2, 1.0, horn)
	# near legs
	if wyvern:
		# the wing's wrist: a clawed thumb hooked at the shoulder
		_circ(elbow2 + Vector2(0, 2), 1.2, sc2)
		_line(elbow2 + Vector2(0, 2), elbow2 + Vector2(2.2, 3.4), horn, 0.7)
	else:
		_bleg(Vector2(6, -11), ph + 0.5, gallop, leg, sc, col, mono)
	_rot = r0
	_pivot = Vector2(-10, -10)
	_bleg(Vector2(-11, -11), ph, gallop, leg, sc, col, mono)


## The wolf: lean deep-chested body, long legs, pointed ears, a long snout
## and a bushy tail. Same pose keys as the bear, plus howl (head thrown up).
func _wolf(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.6 if gallop else 0.0
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var howl := float(p.get("howl", 0.0))
	var down := float(p.get("down", 0.0))
	var fur := _c("horse", col, mono)
	var fur2 := _c("horse2", col, mono)
	var pale := _c("belly", col, mono)
	var dark := _c("mane", col, mono)
	var breath := sin(t * 3.0) * 0.4
	_base.x += float(p.get("lunge", 0.0))
	_base.y += down * 5.0
	var r0 := _rot
	var leg := 12.0 - down * 8.0
	_pivot = Vector2(-9, -10)
	if kitsune:
		_fox_tails(gallop, fur, fur2, pale)
	else:
		# bushy tail, streaming out in a run
		var tw := sin(t * 5.0) * 1.2 + (3.0 if gallop else 0.0)
		_poly([Vector2(-11, -19), Vector2(-17, -17 + tw * 0.3), Vector2(-24, -14 + tw), Vector2(-22, -11.5 + tw),
			Vector2(-16, -13), Vector2(-11, -15)], fur)
		_circ(Vector2(-23, -13 + tw), 1.3, pale)
	# far legs
	_wleg(Vector2(-8, -13), ph + 0.5, gallop, leg, fur2, col, mono)
	_rot = r0 - rise * deg_to_rad(45.0)
	_wleg(Vector2(7, -13), ph, gallop, leg, fur2, col, mono)
	# deep chest, tucked waist
	_poly([Vector2(-12, -17), Vector2(-10, -21), Vector2(-2, -22 + breath), Vector2(6, -23.5 + breath),
		Vector2(10, -21), Vector2(10, -14), Vector2(5, -12), Vector2(-4, -14.5), Vector2(-11, -13)], fur)
	_poly([Vector2(4, -14), Vector2(9.5, -15), Vector2(9, -12.5), Vector2(4, -12)], pale)
	_poly([Vector2(-1, -22.5), Vector2(6, -24), Vector2(3, -21), Vector2(-2, -21)], fur2)  # darker saddle of fur
	# head: neck, skull, ears, snout, jaw
	var ha := -howl * deg_to_rad(55.0) + dip * deg_to_rad(20.0)
	var neck := Vector2(8, -21)
	var H := func(v: Vector2) -> Vector2: return neck + (v - neck).rotated(ha)
	_poly([Vector2(5, -22), H.call(Vector2(11, -27)), H.call(Vector2(14, -25)), Vector2(10, -17)], fur)
	var h: Vector2 = H.call(Vector2(13, -26))
	_circ(h, 3.4, fur)
	_poly([H.call(Vector2(11, -28.5)), H.call(Vector2(11.5, -33)), H.call(Vector2(13.5, -29))], fur)
	_poly([H.call(Vector2(9, -28)), H.call(Vector2(9, -32)), H.call(Vector2(11, -28.5))], fur2)
	var hinge: Vector2 = H.call(Vector2(15, -24.5))
	var jd: Vector2 = (H.call(Vector2(22, -24.5)) - hinge).normalized().rotated(maw * 0.55)
	var jp := Vector2(-jd.y, jd.x)
	if maw > 0.15 and not mono:
		var up_tip: Vector2 = H.call(Vector2(21.5, -25.5))
		_poly([hinge, up_tip, hinge + jd * 6.0 + jp * 0.8], Color(0.45, 0.08, 0.1, col.a))
		for i in 2:
			var tx: Vector2 = H.call(Vector2(17.5 + i * 2.2, -25))
			_poly([tx, tx + (up_tip - hinge).normalized(), tx + jp * 1.4], Color(1, 0.98, 0.9, col.a))
	_poly([H.call(Vector2(14, -27.5)), H.call(Vector2(21.5, -26)), H.call(Vector2(21.5, -24.8)), H.call(Vector2(14.5, -24.5))], fur)
	_circ(H.call(Vector2(21.6, -25.8)), 0.9, dark)
	_poly([hinge, hinge + jd * 6.0, hinge + jd * 5.5 + jp * 1.6, hinge + jp * 1.8], pale)
	if kitsune:
		# tall black-tipped ears, a white throat and cheeks, red markings over
		# the eyes; two wisps of blue foxfire hang over the back
		_poly([H.call(Vector2(10.4, -24.4)), H.call(Vector2(11.6, -20.6)), Vector2(10, -17), Vector2(7.6, -19.6)], pale)
		_poly([H.call(Vector2(12.6, -25.2)), H.call(Vector2(16.4, -24.6)), H.call(Vector2(15.0, -23.0)), H.call(Vector2(12.4, -23.4))], pale)
		for e in 2:
			var eo := -2.2 * e
			var ec := fur2 if e == 1 else fur
			var e0: Vector2 = H.call(Vector2(10.8 + eo, -28.4))
			var e1: Vector2 = H.call(Vector2(11.6 + eo, -35.0))
			var e2: Vector2 = H.call(Vector2(14.0 + eo, -28.8))
			_poly([e0, e1, e2], ec)
			_poly([e1, e0.lerp(e1, 0.68), e2.lerp(e1, 0.68)], dark)
			if e == 0:
				_poly([e0.lerp(e2, 0.3), e1.lerp(e0, 0.3), e2.lerp(e0, 0.25)], pale)
		if not mono:
			var rk := Color(0.86, 0.12, 0.16, col.a)
			_line(H.call(Vector2(13.6, -28.6)), H.call(Vector2(15.8, -28.0)), rk, 0.5)
			_line(H.call(Vector2(15.4, -26.0)), H.call(Vector2(17.6, -25.6)), rk, 0.4)
		for k in 2:
			_foxfire(Vector2(-8.0 + k * 13.0 + sin(t * 1.7 + k * 2.0) * 2.0, -32.0 - k * 2.0 + cos(t * 2.3 + k) * 1.5), 1.0, col, mono)
	if not mono:
		draw_rect(Rect2(_tp(H.call(Vector2(14.5, -27.6))), Vector2(1, 1)), Color(0.95, 0.75, 0.2, col.a))
	_tip = _tp(hinge + jd * 6.0)
	_eye = _tp(H.call(Vector2(14.5, -27.6)))
	# near legs
	_wleg(Vector2(5, -13), ph + 0.5, gallop, leg, fur, col, mono)
	_rot = r0
	_pivot = Vector2(-9, -10)
	_wleg(Vector2(-10, -13), ph, gallop, leg, fur, col, mono)


## A flying fish's wing: a long fin fanned out back and up from the root,
## stiffened by ribs, with a scalloped trailing edge; "flap" lifts it.
func _finwing(root: Vector2, flap: float, c: Color, col: Color, mono: bool) -> void:
	var edge := []
	for i in 6:
		var a := deg_to_rad(166.0 + i * 10.0) + flap * 0.6
		var r := 18.0 - absf(i - 1.5) * 1.8 + (0.0 if i % 2 == 0 else -1.2)
		edge.append(root + Vector2.from_angle(a) * r)
	_poly_safe([root] + edge, c)
	if not mono:
		var rib := c.darkened(0.3)
		rib.a = col.a
		for e in edge:
			_line(root, root.lerp(e, 0.96), rib, 0.4)


## The kitsune's five tails: fanned up behind the hips, each swelling bushy
## and curling up to a white tip; in a run they stream out behind.
func _fox_tails(gallop: bool, fur: Color, fur2: Color, pale: Color) -> void:
	var root := Vector2(-10.5, -18.5)
	var ws := [1.6, 2.6, 3.2, 3.0, 2.2]
	for k in range(4, -1, -1):
		var ang := deg_to_rad(194.0 + k * 16.0 - (14.0 + k * 6.0 if gallop else 0.0))
		var c := fur if k % 2 == 0 else fur2
		var prev := root
		for j in 5:
			var dj := Vector2.from_angle(ang + j * 0.2 + sin(t * 2.6 + k * 1.3 + j * 0.5) * 0.07)
			var nx := prev + dj * 3.1
			_line(prev, nx, pale if j == 4 else c, ws[j])
			_circ(nx, ws[j] * 0.5, pale if j >= 3 else c)
			prev = nx


## A wisp of foxfire: a blue flame with a white heart, flickering.
func _foxfire(p: Vector2, sc: float, col: Color, mono: bool) -> void:
	var fc := _c("fire", col, mono)
	var fl := sin(t * 11.0 + p.x) * 0.8
	if not mono:
		draw_circle(_tp(p), 4.4 * sc, Color(fc.r, fc.g, fc.b, 0.2 * col.a))
	_poly([p + Vector2(-2.0, 0.6) * sc, p + Vector2(0.4, -0.4) * sc, p + Vector2(-1.4 - fl * 0.6, -3.4) * sc], fc)
	_poly([p + Vector2(-1.8, 0.6) * sc, p + Vector2(1.9, 0.6) * sc, p + Vector2(0.8 + fl, -5.2) * sc], fc)
	_circ(p + Vector2(0, 0.4) * sc, 1.9 * sc, fc)
	if not mono:
		_circ(p + Vector2(0, 0.6) * sc, 0.9 * sc, Color(0.92, 0.97, 1.0, col.a))


func _wleg(top: Vector2, phase: float, gallop: bool, ln: float, c: Color, col: Color, mono: bool) -> void:
	var sw := sin(phase * TAU) * 6.0 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 4.0 if gallop else 0.0
	var knee := top + Vector2(sw * 0.5 - 1.0, ln * 0.5)
	var foot := top + Vector2(sw, ln - lift)
	_line(top, knee, c, 2.6)
	_line(knee, foot, c, 1.8)
	_line(foot, foot + Vector2(2.0, 0), c, 1.6)


func _bleg(top: Vector2, phase: float, gallop: bool, ln: float, c: Color, col: Color, mono: bool) -> void:
	var sw := sin(phase * TAU) * 5.0 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 3.0 if gallop else 0.0
	var foot := top + Vector2(sw, ln - lift)
	_line(top, foot, c, 4.4)
	_poly([foot + Vector2(-2.2, -1.2), foot + Vector2(3.2, -1.2), foot + Vector2(3.6, 1.0), foot + Vector2(-2.2, 1.0)], c)
	_claws(foot + Vector2(3.4, 0.3), col, mono)


func _claws(at: Vector2, col: Color, mono: bool) -> void:
	if mono:
		return
	var cc := Color(0.92, 0.88, 0.78, col.a)
	for i in 3:
		_line(at + Vector2(0, -1.2 + i * 1.1), at + Vector2(1.6, -0.8 + i * 1.1), cc, 0.8)


## A gryphon: white-feathered eagle head, chest and taloned forelegs, a tawny
## lion's body, hind legs and tufted tail, and broad brown wings.
func _gryphon(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.2 if gallop else 0.0
	var fly := gallop  # in the air the legs fold up
	var lion := _c("horse", col, mono)
	var lion2 := _c("horse2", col, mono)
	var fe := _c("feather", col, mono)
	var tal := _c("beak", col, mono)
	var flap := sin(t * (16.0 if gallop else 5.0))
	_wing(flap + 0.35, _c("wing2", col, mono))
	# lion tail with a dark tuft
	var sw := sin(t * 4.0) * 1.5
	_line(Vector2(-12, -20), Vector2(-17, -15 + sw * 0.5), lion, 1.6)
	_line(Vector2(-17, -15 + sw * 0.5), Vector2(-21, -18 + sw), lion, 1.3)
	_circ(Vector2(-21.5, -18.5 + sw), 1.8, _c("mane", col, mono))
	# far legs
	if fly:
		_hleg_trail(Vector2(-8, -15), lion2, col, mono)
	else:
		_hleg(Vector2(-8, -15), ph + 0.5, gallop, false, lion2, col, mono)
	_tleg(Vector2(8, -15), ph, fly, tal.darkened(0.2), col, mono)
	# lion body, feathered chest and neck
	_poly([Vector2(-13, -17), Vector2(-11, -22), Vector2(-4, -24), Vector2(6, -24), Vector2(11, -21),
		Vector2(12, -16), Vector2(6, -13), Vector2(-8, -13)], lion)
	_poly([Vector2(3, -24), Vector2(10, -23), Vector2(12, -16), Vector2(7, -13.5), Vector2(4, -15)], fe)
	_poly([Vector2(6, -22), Vector2(10, -31), Vector2(15, -31), Vector2(13, -19)], fe)
	# eagle head: ear tufts, hooked beak, fierce eye
	_poly([Vector2(10, -33), Vector2(6, -36.5), Vector2(11, -34.5)], fe)
	_circ(Vector2(13.5, -31.5), 3.6, fe)
	_poly([Vector2(15.5, -33.5), Vector2(20.5, -32.5), Vector2(20, -29.5), Vector2(18.5, -30.5), Vector2(15.5, -29.5)], tal)
	if not mono:
		draw_rect(Rect2(_tp(Vector2(14.5, -32.8)), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
		_line(Vector2(13, -33.8), Vector2(16, -33.6), lion2, 0.8)  # brow
	_poly([Vector2(-6, -24.5), Vector2(4, -24.5), Vector2(4, -19), Vector2(-6, -19)], _c("coat", col, mono))
	# near legs
	if fly:
		_hleg_trail(Vector2(-10, -15), lion, col, mono)
	else:
		_hleg(Vector2(-10, -15), ph, gallop, false, lion, col, mono)
	_tleg(Vector2(6, -15), ph + 0.5, fly, tal, col, mono)
	_wing(flap, _c("wing", col, mono))


## An eagle's foreleg: scaly shin and three hooked talons (tucked in flight).
func _tleg(top: Vector2, phase: float, tucked: bool, c: Color, col: Color, mono: bool) -> void:
	var swing := sin(phase * TAU) * 4.0
	var knee := top + Vector2(1.5 + swing * 0.3, 7)
	var foot := top + Vector2(swing, 14.5)
	if tucked:
		knee = top + Vector2(4, 5)
		foot = top + Vector2(2, 9)
	_line(top, knee, _c("feather", col, mono), 2.6)
	_line(knee, foot, c, 1.5)
	for i in 3:
		_line(foot, foot + Vector2(1.0 + i * 1.0, 1.2 - i * 0.2).rotated(-0.3 + i * 0.3) * 1.4, c, 0.9)


## The elephant: pillar legs, a great domed body under a fringed rug, a big
## ear flap, a long curling trunk and ivory tusks. The head group swings
## down to gore and up to toss around the neck.
func _elephant(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 2.4 if gallop else 0.0
	var gore := float(p.get("gore", 0.0))
	var toss := float(p.get("toss", 0.0))
	var trunk := float(p.get("trunk", 0.0))
	var down := float(p.get("down", 0.0))
	var hide := _c("horse", col, mono)
	var hide2 := _c("horse2", col, mono)
	var ivory := Color(0.96, 0.93, 0.82, col.a) if not mono else col
	_base.y += down * 5.0
	var leg := 17.0 - down * 9.0
	# tail
	var sw := sin(t * 3.0) * 1.0
	_line(Vector2(-19, -30), Vector2(-22, -20 + sw), hide2, 1.0)
	_circ(Vector2(-22, -19.5 + sw), 1.0, _c("mane", col, mono))
	# far legs
	_eleg(Vector2(-13, -17), ph + 0.5, gallop, leg, hide2)
	_eleg(Vector2(9, -17), ph, gallop, leg, hide2)
	# body
	_poly([Vector2(-21, -22), Vector2(-19, -33), Vector2(-9, -39), Vector2(5, -39), Vector2(13, -35),
		Vector2(16, -26), Vector2(12, -16), Vector2(-17, -15)], hide)
	# rug with gold fringe
	_poly([Vector2(-12, -39.5), Vector2(4, -39.5), Vector2(6, -28), Vector2(-13, -28)], _c("coat", col, mono))
	_line(Vector2(-13, -28), Vector2(6, -28), _c("gold", col, mono), 1.2)
	if not mono:
		for i in 6:
			_line(Vector2(-12 + i * 3.4, -27.5), Vector2(-12 + i * 3.4, -25.8), _c("gold", col, mono), 0.8)
		_circ(Vector2(-3, -33.5), 1.6, _c("gold", col, mono))
	# head group, swung around the neck
	var neck := Vector2(12, -30)
	var ang := gore * deg_to_rad(28.0) - toss * deg_to_rad(30.0)
	var hc := Vector2(18, -30)
	var R := func(v: Vector2) -> Vector2: return neck + (v - neck).rotated(ang)
	# ear flap behind the head
	_poly([R.call(Vector2(11, -37)), R.call(Vector2(16, -39)), R.call(Vector2(18, -29)), R.call(Vector2(14, -22)), R.call(Vector2(9, -26))], hide2)
	_circ(R.call(hc), 7.0, hide)
	# trunk: hangs and curls forward, or lifts high to trumpet
	var t0: Vector2 = R.call(hc + Vector2(5, 2))
	var t1: Vector2 = R.call(hc + Vector2(9, 8 - trunk * 10.0))
	var t2: Vector2 = R.call(hc + Vector2(9 + trunk * 5.0 + sin(t * 2.0) * 0.6, 19 - trunk * 32.0))
	var prev := t0
	for i in 6:
		var k := float(i + 1) / 6.0
		var q := t0.lerp(t1, k).lerp(t1.lerp(t2, k), k)
		_line(prev, q, hide, 3.4 - k * 1.8)
		prev = q
	# tusks
	var tb: Vector2 = R.call(hc + Vector2(4, 4))
	var tm: Vector2 = R.call(hc + Vector2(10, 7))
	var tt: Vector2 = R.call(hc + Vector2(15, 4))
	_line(tb, tm, ivory, 2.0)
	_line(tm, tt, ivory, 1.5)
	_tip = _tp(tt)
	if not mono:
		draw_rect(Rect2(_tp(R.call(hc + Vector2(2.5, -2.5))), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
	# near ear edge and near legs
	_eleg(Vector2(-16, -17), ph, gallop, leg, hide)
	_eleg(Vector2(6, -17), ph + 0.5, gallop, leg, hide)


## A reindeer: stocky, with a pale ruff under the neck, a white scut, and a
## great rack of branching antlers. The head swings around the neck like the
## elephant's: "gore" drops it to lower the antlers forward, "toss" flings it up.
func _reindeer(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.2 if gallop else 0.0
	var gore := float(p.get("gore", 0.0))
	var toss := float(p.get("toss", 0.0))
	var down := float(p.get("down", 0.0))
	var hc := _c("horse", col, mono)
	var hc2 := _c("horse2", col, mono)
	var ruff := _c("belly", col, mono)
	var ant := _c("antler", col, mono)
	_base.y += down * 4.0
	var rearing := float(p.get("rear", 0.0)) != 0.0
	# white scut and far legs
	_poly([Vector2(-12, -21), Vector2(-15.5, -20), Vector2(-14.5, -17.5), Vector2(-12, -18)], ruff)
	_hleg(Vector2(-8, -15), ph + 0.5, gallop, false, hc2, col, mono)
	_hleg(Vector2(8, -15), ph, gallop, rearing, hc2, col, mono)
	# head group, swung around the neck
	var N := Vector2(11, -26)
	var ang := gore * deg_to_rad(55.0) - toss * deg_to_rad(28.0)
	var R := func(v: Vector2) -> Vector2: return N + (v - N).rotated(ang)
	var A := Vector2(14, -34)
	# far antler, darker, behind everything else
	_antler(R, A + Vector2(-1.8, 0.6), ant.darkened(0.3))
	# body, neck, ruff, blanket
	_poly([Vector2(-13, -17), Vector2(-11, -23), Vector2(-4, -25), Vector2(6, -25), Vector2(11, -22),
		Vector2(12, -16), Vector2(6, -13), Vector2(-8, -13)], hc)
	_poly([R.call(Vector2(5, -23)), R.call(Vector2(10, -31)), R.call(Vector2(15, -30)), Vector2(12, -18)], hc)
	_poly([R.call(Vector2(9.5, -26)), R.call(Vector2(13.5, -25)), Vector2(12.5, -16), Vector2(8.5, -17.5)], ruff)
	_poly([Vector2(-6, -25.5), Vector2(4, -25.5), Vector2(4, -19), Vector2(-6, -19)], _c("coat", col, mono))
	_line(Vector2(-6, -20), Vector2(4, -20), _c("gold", col, mono), 1.0)
	# head: skull, ear, muzzle, nose
	_poly([R.call(Vector2(12, -33.5)), R.call(Vector2(10, -36)), R.call(Vector2(13.5, -34.5))], hc2)
	_circ(R.call(Vector2(15, -31)), 3.2, hc)
	_poly([R.call(Vector2(15, -33.5)), R.call(Vector2(21, -30.5)), R.call(Vector2(21, -28)), R.call(Vector2(15.5, -28))], hc)
	if not mono:
		_circ(R.call(Vector2(21, -29.4)), 0.9, Color(0.1, 0.07, 0.06, col.a))
		draw_rect(Rect2(_tp(R.call(Vector2(16, -32.3))), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
	# near antler
	_tip = _tp(_antler(R, A, ant))
	# near legs
	_hleg(Vector2(-10, -15), ph, gallop, false, hc, col, mono)
	_hleg(Vector2(6, -15), ph + 0.5, gallop, rearing, hc, col, mono)


## One antler: a main beam sweeping back then up and forward, tines off the
## front, and a flat brow tine jutting over the face. Returns the top tip.
func _antler(R: Callable, A: Vector2, c: Color) -> Vector2:
	var b1: Vector2 = R.call(A + Vector2(-4, -6))
	var b2: Vector2 = R.call(A + Vector2(-3.5, -13))
	var b3: Vector2 = R.call(A + Vector2(1, -17))
	var a0: Vector2 = R.call(A)
	_line(a0, b1, c, 1.5)
	_line(b1, b2, c, 1.3)
	_line(b2, b3, c, 1.1)
	_line(b1, R.call(A + Vector2(1, -9)), c, 1.0)
	_line(R.call(A + Vector2(-3.8, -10)), R.call(A + Vector2(-7.5, -12.5)), c, 0.9)
	_line(b2, R.call(A + Vector2(2, -14)), c, 0.9)
	_line(b3, R.call(A + Vector2(-2, -19)), c, 0.8)
	_poly([R.call(A + Vector2(0, -1)), R.call(A + Vector2(4.5, -4.5)), R.call(A + Vector2(5, -3)), R.call(A + Vector2(1, 0))], c)
	return b3


## A giant fish swimming through the air: forked tail and fins that beat
## faster when it surges ("gallop"), a pale belly, scales, a big round eye,
## and a stream of bubbles from the mouth.
func _fish(p: Dictionary, col: Color, mono: bool) -> void:
	var swim: bool = p.get("gallop", false)
	var flap := sin(t * (14.0 if swim else 4.0))
	var bc := _c("horse", col, mono)
	var bc2 := _c("horse2", col, mono)
	var bel := _c("belly", col, mono)
	var fin := _c("fin", col, mono)
	_poly([Vector2(-13, -19), Vector2(-21, -27 + flap * 2.0), Vector2(-18.5, -19), Vector2(-21, -11 + flap * 2.0)], fin)
	_poly([Vector2(5, -16), Vector2(1, -10 + flap), Vector2(3, -15)], fin.darkened(0.25))
	_poly([Vector2(-14, -19), Vector2(-9, -25), Vector2(0, -27), Vector2(9, -25), Vector2(15, -21),
		Vector2(16, -18), Vector2(13, -14), Vector2(4, -11), Vector2(-6, -12), Vector2(-12, -16)], bc)
	_poly([Vector2(-10, -14), Vector2(-4, -12), Vector2(5, -11.5), Vector2(13, -14.5), Vector2(10, -15.5), Vector2(0, -15)], bel)
	_poly([Vector2(-11, -22.5), Vector2(-9, -29 + flap * 0.5), Vector2(-4, -26.5)], fin)
	if not mono:
		for i in 3:
			for j in 2:
				var sp := Vector2(-8.0 + i * 5.0, -22.0 + j * 4.0)
				_line(sp, sp + Vector2(1.4, 1.4), bc2, 0.7)
	_line(Vector2(9, -23.5), Vector2(8, -15.5), bc2, 0.8)
	_line(Vector2(15.5, -18.5), Vector2(13, -18), bc2, 0.8)
	_circ(Vector2(12, -21), 1.7, col if mono else Color(0.97, 0.97, 0.92, col.a))
	if not mono:
		_circ(Vector2(12.6, -21), 0.9, Color(0.05, 0.05, 0.1, col.a))
	_poly([Vector2(-6, -26.8), Vector2(4, -26.8), Vector2(4, -22), Vector2(-6, -22)], _c("coat", col, mono))
	_poly([Vector2(6, -15), Vector2(0, -8 + flap * 1.5), Vector2(3, -14)], fin)
	if deepcaller:
		# the anglerfish: a jagged underbite of needle teeth, a cluster of
		# small pale eyes, and the lure on its stalk, glowing
		if not mono:
			for i in 5:
				var tq := Vector2(16.4 - i * 0.9, -17.8 + i * 0.35)
				_poly([tq, tq + Vector2(0.6, 0), tq + Vector2(0.4, -1.8 + (i % 2) * 0.5)], Color(0.92, 0.94, 0.86, col.a))
			for e in [Vector2(9.6, -23.6), Vector2(10.4, -19.4), Vector2(8.0, -21.4)]:
				var ev: Vector2 = e
				_circ(ev, 0.7, Color(0.85, 0.95, 0.8, col.a))
				draw_rect(Rect2(_tp(ev), Vector2(1, 1)), Color(0.05, 0.05, 0.08, col.a))
		var lure := clampf(float(p.get("lure", 0.0)), 0.0, 1.0)
		var lb := Vector2(21.0 + sin(t * 2.0) * 0.6, -33.0 + sin(t * 3.0) * 0.8)
		var lc := _c("lure", col, mono)
		_line(Vector2(10.5, -25.5), Vector2(15.0, -32.0), _c("horse", col, mono), 0.8)
		_line(Vector2(15.0, -32.0), lb, _c("horse", col, mono), 0.7)
		if not mono:
			var gl := lc
			gl.a = col.a * (0.22 + 0.1 * sin(t * 5.0) + lure * 0.4)
			_circ(lb, 3.2 + lure * 5.0, gl)
		_circ(lb, 1.3 + lure * 0.6, lc)
		if not mono:
			draw_rect(Rect2(_tp(lb + Vector2(-0.4, -0.4)), Vector2(1, 1)), Color(1, 1, 1, col.a))
	if not mono:
		for i in 3:
			var ph := fmod(t * 0.7 + i * 0.33, 1.0)
			_circ(Vector2(17.5 + i * 1.2 + sin(t * 3.0 + i) * 1.0, -19.0 - ph * 14.0), 0.6 + ph * 0.6,
				Color(0.8, 0.95, 1.0, col.a * (1.0 - ph)))


func _eleg(top: Vector2, phase: float, gallop: bool, ln: float, c: Color) -> void:
	var swing := sin(phase * TAU) * 3.5 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 2.0 if gallop else 0.0
	var foot := top + Vector2(swing, ln - lift)
	_line(top, foot, c, 5.6)
	_poly([foot + Vector2(-3.2, -2), foot + Vector2(3.2, -2), foot + Vector2(3.4, 0.6), foot + Vector2(-3.4, 0.6)], c)


## A drake: a small flightless dragon on two strong digitigrade legs, with
## stubby forearms, a horned head, a spiked ridge and a long counterweight tail.
## Pose key "tuck" pulls the legs up mid-leap.
func _drake(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var tuck: bool = p.get("tuck", false)
	var ph := t * 3.4 if gallop else 0.0
	var sc := _c("horse", col, mono)
	var sc2 := _c("horse2", col, mono)
	var bone := _c("mane", col, mono)
	var belly := _c("belly", col, mono)
	var sway := sin(t * 4.0) * 1.2 + (2.0 if gallop else 0.0)
	# tail: thick at the hips, tapering to a tip held off the ground
	_poly([Vector2(-8, -25), Vector2(-17, -21 + sway * 0.4), Vector2(-27, -15 + sway), Vector2(-28, -13.5 + sway),
		Vector2(-17, -16 + sway * 0.4), Vector2(-8, -17)], sc)
	for i in 3:
		var tp := Vector2(-11 - i * 5.5, -23.5 + i * 2.6 + sway * (0.2 + i * 0.25))
		_poly([tp + Vector2(-1.8, 0.6), tp + Vector2(-0.5, -3.0), tp + Vector2(1.6, 0.4)], bone)
	# far leg
	_dleg(Vector2(-2, -20), ph + 0.5, gallop, tuck, sc2, col, mono)
	# far forearm
	_line(Vector2(8, -20), Vector2(10, -16), sc2, 1.4)
	# body, belly, neck, head, jaw, horns, ridge
	_poly([Vector2(-10, -22), Vector2(-7, -27), Vector2(2, -28), Vector2(9, -26), Vector2(11, -21),
		Vector2(6, -16), Vector2(-6, -15.5)], sc)
	_poly([Vector2(-5, -16.5), Vector2(6, -17), Vector2(10, -21), Vector2(7, -19.5), Vector2(-4, -18.5)], belly)
	_poly([Vector2(6, -27), Vector2(11, -34), Vector2(15, -33.5), Vector2(12, -24), Vector2(9, -22)], sc)
	_poly([Vector2(12, -38), Vector2(17, -38.5), Vector2(22.5, -35.5), Vector2(22, -33.5), Vector2(16, -32.5), Vector2(11, -33.5)], sc)
	var open := float(p.get("maw", 0.0))  # jaw drops open to breathe fire
	_poly([Vector2(14, -32.5), Vector2(21, -33 + open * 0.5), Vector2(20, -31 + open), Vector2(14, -31)], belly)
	_poly([Vector2(12.5, -37.5), Vector2(8, -41.5), Vector2(10.5, -36.5)], bone)
	_poly([Vector2(14.5, -38.2), Vector2(11.5, -42.5), Vector2(15.5, -38.0)], bone)
	for i in 4:
		var rp := Vector2(-6 + i * 4.0, -27.5 - (0.5 if i == 1 else 0.0))
		if i == 3:
			rp = Vector2(9.5, -31.0)
		_poly([rp + Vector2(-1.6, 0.4), rp + Vector2(-0.6, -2.8), rp + Vector2(1.4, 0.3)], bone)
	if not mono:
		draw_rect(Rect2(_tp(Vector2(17, -36.5)), Vector2(1, 1)), Color(1.0, 0.8, 0.2, col.a))
	# saddle with a girth strap, then the near leg and forearm
	_poly([Vector2(-8, -28.5), Vector2(1, -28.5), Vector2(2, -25), Vector2(-8, -24.5)], _c("coat", col, mono))
	_line(Vector2(-3, -25), Vector2(-2, -16.5), _c("belt", col, mono), 1.0)
	_dleg(Vector2(-4, -20), ph, gallop, tuck, sc, col, mono)
	_line(Vector2(7, -20), Vector2(10, -15.5), sc, 1.6)
	_line(Vector2(10, -15.5), Vector2(11.5, -15.5), bone, 1.0)


## A drake leg: thigh forward to the knee, shin back to the hock, then a long
## clawed foot to the ground.
func _dleg(top: Vector2, phase: float, gallop: bool, tuck: bool, c: Color, col: Color, mono: bool) -> void:
	var sw := sin(phase * TAU) * 6.0 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 4.0 if gallop else 0.0
	var knee := top + Vector2(5 + sw * 0.5, 7)
	var hock := top + Vector2(-1 + sw * 0.8, 14 - lift * 0.5)
	var toe := top + Vector2(4 + sw, 20 - lift)
	if tuck:
		knee = top + Vector2(7, 3)
		hock = top + Vector2(2, 8)
		toe = top + Vector2(8, 10)
	_line(top, knee, c, 3.4)
	_line(knee, hock, c, 2.2)
	_line(hock, toe, c, 1.6)
	_line(toe, toe + Vector2(1.5, 0.3), col if mono else Color(0.9, 0.85, 0.7, col.a), 1.0)


## A feathered wing rooted at the withers; flap in -1..1 (up..down).
func _wing(flap: float, c: Color) -> void:
	var root := Vector2(-3, -23)
	var a := deg_to_rad(-128.0 + flap * 45.0)  # -128 = swept up and back
	var d := Vector2.from_angle(a)
	var n := Vector2(-d.y, d.x)
	var tip := root + d * 25.0
	_poly([root + Vector2(-5, 0), root + Vector2(5, 0), root + d * 11.0 + n * 4.0,
		tip + n * 1.5, tip - n * 1.5, root + d * 19.0 - n * 6.0, root + d * 14.0 - n * 4.5,
		root + d * 9.0 - n * 6.5, root + d * 5.0 - n * 4.0], c)
	_line(root, tip, c.darkened(0.12), 1.0)


## A leathery bat wing: an arm bone to the wrist, three finger bones fanning
## out, and the membrane scalloped between them.
func _batwing(flap: float, c: Color, bc: Color) -> void:
	var root := Vector2(-3, -23)
	var d := Vector2.from_angle(deg_to_rad(-128.0 + flap * 45.0))
	var wrist := root + d * 12.0
	var f1 := wrist + d.rotated(-0.45) * 14.0
	var f2 := wrist + d.rotated(0.45) * 12.0
	var f3 := wrist + d.rotated(1.25) * 10.0
	var s1 := wrist.lerp((f1 + f2) * 0.5, 0.6)
	var s2 := wrist.lerp((f2 + f3) * 0.5, 0.6)
	var back := root + d.rotated(1.9) * 6.0
	_fan([root, wrist, f1, s1, f2, s2, f3, back], c)
	_line(root, wrist, bc, 1.3)
	_line(wrist, f1, bc, 0.9)
	_line(wrist, f2, bc, 0.8)
	_line(wrist, f3, bc, 0.7)
	_circ(wrist, 0.9, bc)


func _hleg_trail(top: Vector2, c: Color, col: Color, mono: bool) -> void:
	var knee := top + Vector2(-4, 6)
	var foot := top + Vector2(-9, 9)
	_line(top, knee, c, 2.4)
	_line(knee, foot, c, 1.8)
	_line(foot, foot + Vector2(-1.5, 0), col if mono else Color(0.15, 0.1, 0.08, col.a), 1.6)


func _hleg(top: Vector2, phase: float, gallop: bool, tucked: bool, c: Color, col: Color, mono: bool, ln := 15.0) -> void:
	var swing := sin(phase * TAU) * 5.0 if gallop else 0.0
	var foot := top + Vector2(swing, ln)
	if gallop:
		foot.y -= maxf(0.0, cos(phase * TAU)) * 3.0
	var knee := top + Vector2(swing * 0.5 + 1.0, ln * 0.5)
	if tucked:
		knee = top + Vector2(4, 5)
		foot = top + Vector2(2, 9)
	if skelhorse:
		# bare leg bones: a knobbed joint at the top and at the knee
		_circ(top, 1.4, c)
		_line(top, knee, c, 1.2)
		_line(knee, foot, c, 0.9)
		_circ(knee, 0.9, c)
		_line(foot, foot + Vector2(1.5, 0), c, 1.2)
		return
	_line(top, knee, c, 2.4)
	_line(knee, foot, c, 1.8)
	if ln > 15.0:
		_circ(knee, 1.3, c)  # knobbly camel knee
	_line(foot, foot + Vector2(1.5, 0), col if mono else Color(0.15, 0.1, 0.08, col.a), 1.6)


## A triangle fan from pts[0]: safe for shapes that may fold over themselves
## (wing membranes), where one polygon would fail to triangulate.
func _fan(pts: Array, col: Color) -> void:
	for i in range(1, pts.size() - 1):
		var a: Vector2 = pts[0]
		var b: Vector2 = pts[i]
		var c: Vector2 = pts[i + 1]
		if absf((b - a).cross(c - a)) > 0.05:
			_poly([a, b, c], col)


func _poly(pts: Array, col: Color) -> void:
	var pv := PackedVector2Array()
	for v in pts:
		pv.append(_tp(v))
	draw_colored_polygon(pv, col)


## Like _poly, but for shapes that can fold over in extreme poses: if the outline
## crosses itself, its convex hull is drawn instead of failing triangulation.
func _poly_safe(pts: Array, col: Color) -> void:
	var pv := PackedVector2Array()
	for v in pts:
		pv.append(_tp(v))
	if Geometry2D.triangulate_polygon(pv).is_empty():
		pv = Geometry2D.convex_hull(pv)
		if pv.size() < 4:
			return
	draw_colored_polygon(pv, col)


func _line(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	var ta := _tp(a)
	var tb := _tp(b)
	draw_line(ta, tb, col, w)
	if w >= 1.8:
		draw_circle(ta, w * 0.5, col)
		draw_circle(tb, w * 0.5, col)


func _circ(c: Vector2, r: float, col: Color) -> void:
	draw_circle(_tp(c), r, col)


## The musketeer's hat, its brim centred on c: a wide brim tipped up a little
## at the front, a low crown with a gold band, and a long two-colour plume.
func _musk_hat(c: Vector2, col: Color, mono: bool, hf: float) -> void:
	var hc7 := _c("helm", col, mono)
	_poly_safe([c + Vector2(1.0, -3.4), c + Vector2(-3.2, -6.6), c + Vector2(-8.6 - hf, -4.6 + sin(t * 5.0) * 0.6),
		c + Vector2(-6.4 - hf, -2.8), c + Vector2(-1.4, -3.0)], _c("plume2", col, mono))
	_poly_safe([c + Vector2(1.4, -3.0), c + Vector2(-2.0, -5.6), c + Vector2(-7.0 - hf, -3.4 + sin(t * 5.0) * 0.6),
		c + Vector2(-5.0 - hf, -1.6), c + Vector2(-0.6, -2.4)], _c("plume", col, mono))
	_poly_safe([c + Vector2(-2.7, -0.4), c + Vector2(2.5, -0.9), c + Vector2(2.0, -4.0), c + Vector2(-2.2, -3.8)], hc7)
	_line(c + Vector2(-2.6, -1.0), c + Vector2(2.4, -1.5), _c("gold", col, mono), 0.8)
	_poly_safe([c + Vector2(-6.2, 0.4), c + Vector2(5.0, -0.6), c + Vector2(5.8, -2.2), c + Vector2(4.6, -0.2), c + Vector2(-5.8, 1.3)], hc7)


## A matchlock musket held in both hands along sw_d (butt-first if "butt"):
## wooden stock, long iron barrel, brass lock; "match" makes the slow match glow.
func _musket(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, butt: bool, lit: bool) -> void:
	var md := -sw_d if butt else sw_d
	var sc3 := _c("stock", col, mono)
	_poly([hand - md * 5.0 + perp * 1.4, hand - md * 5.0 - perp * 0.6, hand + md * 3.5 - perp * 0.3, hand + md * 3.5 + perp * 0.8], sc3)
	_line(hand + md * 3.0, hand + md * 14.0, sc3, 1.3)
	_line(hand + md * 2.0 - perp * 0.5, hand + md * 22.0 - perp * 0.5, _c("barrel", col, mono), 1.1)
	_circ(hand + md * 2.6 - perp * 0.2, 0.8, _c("gold", col, mono))
	if lit and not mono:
		_circ(hand + md * 2.2 - perp * 1.3, 0.7, Color(1.0, 0.55 + 0.3 * sin(t * 30.0), 0.1, col.a))
	_tip = _tp(hand + md * 22.0 - perp * 0.5)
	if bayonet:
		# the fixed bayonet just under the muzzle
		var mz := hand + md * 22.0 - perp * 0.5
		_line(mz + perp * 0.9, mz + md * 7.5 + perp * 0.9, _c("blade", col, mono), 0.9)
		_tip = _tp(mz + md * 7.5 + perp * 0.9)


## A jester's shoe: the toe curls up into a point with a little bell on it.
func _curl_toe(f: Vector2, col: Color, mono: bool) -> void:
	_line(f + Vector2(2.2, -1.0), f + Vector2(4.2, -2.0), _c("boots", col, mono), 1.1)
	_line(f + Vector2(4.2, -2.0), f + Vector2(4.0, -3.4), _c("boots", col, mono), 0.9)
	_circ(f + Vector2(3.6, -3.8), 0.8, _c("gold", col, mono))


func _boot(f: Vector2, col: Color) -> void:
	if poledancer:
		# a platform heel: a thick sole, a tall spike under the heel, a strap
		_poly([f + Vector2(0.2, -3.2), f + Vector2(3.0, -2.0), f + Vector2(3.2, 0), f + Vector2(0.4, 0)], col)
		_line(f + Vector2(-1.2, -2.6), f + Vector2(-0.9, 0), col, 0.8)
		_line(f + Vector2(-1.4, -2.8), f + Vector2(0.6, -3.4), col, 1.0)
		return
	if skeleton:
		# bare foot bones: a knobbly heel and the toes splayed forward
		_circ(f + Vector2(-0.4, -1.2), 0.9, col)
		_line(f + Vector2(-0.4, -0.8), f + Vector2(2.8, -0.3), col, 0.9)
		return
	_poly([f + Vector2(-1.5, -2.5), f + Vector2(2.5, -2.5), f + Vector2(2.5, 0), f + Vector2(-1.5, 0)], col)


## Clothes and paint over the trunk for the matador, pole dancer, prisoner,
## blowdart hunter, mamluk, muay thai fighter and rajput.
func _batch7_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.0 + bw
	if matador:
		# the white shirt and a thin red tie in the open front of the jacket,
		# gold embroidery down the fronts and round the hem, a red sash
		var gd := _c("gold", col, mono)
		_poly([sh + fwd * 0.4 + up * 0.2, sh + fwd * (2.6 + bw) + up * 0.2, sh.lerp(hip, 0.55) + fwd * (2.2 + bw * 0.7)], _c("shirt", col, mono))
		_line(sh + fwd * 1.8, sh.lerp(hip, 0.45) + fwd * (2.0 + bw * 0.6), _c("sash", col, mono), 0.6)
		_line(sh + fwd * 0.4 + up * 0.2, sh.lerp(hip, 0.6) + fwd * 1.6, gd, 0.7)
		_line(sh - fwd * w1 + up * 0.2, sh.lerp(hip, 0.6) - fwd * w0, gd, 0.7)
		for k in 3:
			_circ(sh.lerp(hip, 0.2 + k * 0.18) - fwd * (1.0 + bw * 0.3), 0.5, gd)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("sash", col, mono), 1.6)
	elif poledancer:
		# a glittering crop top, a bare midriff, little shorts
		var tc := _c("top", col, mono)
		var cb := sh.lerp(hip, 0.42)
		_poly([sh - fwd * w1, sh + fwd * w1, cb + fwd * (w1 - 0.2), cb - fwd * (w1 - 0.4)], tc)
		_poly([hip - fwd * w0 + up * 1.8, hip + fwd * w0 + up * 1.8, hip + fwd * (w0 + 0.6) + Vector2(0, 2.4), hip - fwd * (w0 + 0.4) + Vector2(0, 2.6)],
			_c("shorts", col, mono))
		if not mono:
			for k in 4:
				var sp := sin(t * 6.0 + k * 1.9)
				if sp > 0.4:
					draw_rect(Rect2(_tp(sh.lerp(cb, 0.3 + (k % 2) * 0.4) + fwd * (-1.8 + k * 1.2)), Vector2(1, 1)), Color(1, 1, 1, col.a * sp))
			_circ(sh.lerp(hip, 0.75) + fwd * 0.6, 0.35, Color(0.4, 0.3, 0.3, col.a * 0.6))  # the navel
	elif prisoner:
		# convict stripes across the suit, a number stencilled on the breast
		var sc := _c("stripe", col, mono)
		for k in 4:
			var q := sh.lerp(hip, (k + 0.5) / 4.0)
			_line(q - fwd * (w0 + 0.1), q + fwd * (w0 + 0.3), sc, 0.9)
		_poly([sh.lerp(hip, 0.3) + fwd * 0.4, sh.lerp(hip, 0.3) + fwd * 2.8, sh.lerp(hip, 0.5) + fwd * 2.8, sh.lerp(hip, 0.5) + fwd * 0.4], _c("patch", col, mono))
		if not mono:
			_line(sh.lerp(hip, 0.4) + fwd * 0.9, sh.lerp(hip, 0.4) + fwd * 2.3, sc, 0.4)
		_line(hip - fwd * w0 + up * 0.9, hip + fwd * w0 + up * 0.9, _c("belt", col, mono), 1.0)
	elif blowdart:
		# white and red body paint, a necklace of teeth, a dart tube at the hip
		var pc := _c("paint", col, mono)
		_line(sh - fwd * 1.0 - up * 0.6, sh.lerp(hip, 0.5) + fwd * 2.0, pc, 0.6)
		_line(sh - fwd * 0.2 - up * 1.8, sh.lerp(hip, 0.6) + fwd * 2.4, pc, 0.6)
		for k in 5:
			var u := k / 4.0
			var tq := (sh - fwd * 1.6).lerp(sh + fwd * 2.4, u) - up * (0.6 + sin(u * PI) * 1.8)
			_poly([tq - fwd * 0.35, tq + fwd * 0.35, tq - up * 1.1], _c("bone", col, mono))
		_line(hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, _c("belt", col, mono), 1.0)
		var tb := hip - fwd * 2.4 + up * 1.4
		_line(tb, tb + Vector2(-0.8, 5.6), _c("bamboo", col, mono), 1.5)
		_line(tb + Vector2(-0.3, 1.6), tb + Vector2(0.4, 1.6), _c("belt", col, mono), 1.7)
		for k in 2:
			_line(tb + Vector2(k * 0.7 - 0.3, 0), tb + Vector2(k * 0.9 - 0.6, -1.6), _c("fluff", col, mono), 0.5)
	elif mamluk:
		# a lamellar coat: rows of little steel plates, a silk sash
		var lc := _c("tunic2", col, mono)
		for k in 4:
			var q := sh.lerp(hip, 0.15 + k * 0.22)
			_line(q - fwd * w0, q + fwd * (w0 + 0.2), lc, 0.5)
			for j in 3:
				_line(q + fwd * (-1.8 + j * 1.8), q + fwd * (-1.8 + j * 1.8) + (hip - sh).normalized() * 1.4, lc, 0.4)
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * w0 + up * 1.2, _c("sash", col, mono), 1.4)
		_line(hip - fwd * 2.4 + up * 1.2, hip + Vector2(-4.0 - cf * 0.6, 4.6 + sin(t * 4.0) * 0.4), _c("sash", col, mono), 0.8)
	elif muaythai:
		# satin shorts with a broad waistband and a white stripe down the leg
		var sh2 := _c("shorts", col, mono)
		_poly([hip - fwd * (w0 + 0.4) + up * 1.8, hip + fwd * (w0 + 0.4) + up * 1.8, hip + fwd * (w0 + 1.2) + Vector2(0, 4.2),
			hip - fwd * (w0 + 0.8) + Vector2(0, 4.4)], sh2)
		_line(hip - fwd * (w0 + 0.4) + up * 1.6, hip + fwd * (w0 + 0.4) + up * 1.6, _c("band", col, mono), 1.2)
		_line(hip + fwd * (w0 + 0.2) + up * 0.8, hip + fwd * (w0 + 1.0) + Vector2(0, 4.0), _c("trim", col, mono), 0.5)
	elif rajput:
		# the angarkha's crossed flap tied at the side, a saffron patka sash
		# with its ends hanging, a string of pearls
		var ac := _c("tunic2", col, mono)
		_line(sh + fwd * (2.4 + bw) + up * 0.2, sh.lerp(hip, 0.35) - fwd * 0.6, ac, 0.6)
		_line(sh.lerp(hip, 0.35) - fwd * 0.6, sh.lerp(hip, 0.75) + fwd * 1.8, ac, 0.6)
		var pt := _c("sash", col, mono)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, pt, 1.8)
		var kn := hip + fwd * 1.4 + up * 1.2
		_line(kn, kn + Vector2(0.4 + sin(t * 3.0) * 0.3, 5.4), pt, 1.0)
		_line(kn, kn + Vector2(1.6 + sin(t * 3.0 + 1.0) * 0.3, 4.6), pt.darkened(0.15) if not mono else pt, 0.8)
		for k in 5:
			var u := k / 4.0
			_circ((sh - fwd * 1.4).lerp(sh + fwd * 2.4, u) - up * (0.5 + sin(u * PI) * 1.6), 0.45, _c("pearl", col, mono))


## The dress of one leg (hip, knee, foot) for the batch-seven classes: a
## matador's pink stockings and gold garters, convict stripes, a muay thai
## fighter's ankle wraps, a rajput's gathered churidar at the ankle.
func _leg_dress(hip: Vector2, knee: Vector2, foot: Vector2, back: bool, col: Color, mono: bool) -> void:
	if mummy:
		# bandages wound round and round the leg
		var bd := _c("tunic2", col, mono)
		for u in [0.2, 0.45, 0.7]:
			var q: Vector2 = hip.lerp(knee, u)
			_line(q - Vector2(1.4, 0.5), q + Vector2(1.4, -0.3), bd, 0.5)
		for u in [0.3, 0.6, 0.85]:
			var q: Vector2 = knee.lerp(foot, u)
			_line(q - Vector2(1.3, 0.5), q + Vector2(1.3, -0.3), bd, 0.5)
		return
	if urumi:
		_line(foot + Vector2(-0.6, -1.6), foot + Vector2(1.0, -1.6), _c("gold", col, mono), 1.0)  # an anklet
		return
	if matador:
		var sc := _c("stocking", col, mono)
		if back and not mono:
			sc = sc.darkened(0.12)
		_line(knee.lerp(foot, 0.12), foot + Vector2(0, -1.2), sc, 2.3)
		_line(knee - Vector2(1.4, 0), knee + Vector2(1.4, 0), _c("gold", col, mono), 1.0)
	elif prisoner:
		var st := _c("stripe", col, mono)
		for u in [0.35, 0.75]:
			var q: Vector2 = hip.lerp(knee, u)
			_line(q - Vector2(1.4, 0), q + Vector2(1.4, 0), st, 0.9)
		for u in [0.3, 0.7]:
			var q: Vector2 = knee.lerp(foot, u)
			_line(q - Vector2(1.3, 0), q + Vector2(1.3, 0), st, 0.9)
	elif muaythai:
		_line(foot + Vector2(0, -1.4), foot + Vector2(0, -3.4), _c("trim", col, mono), 2.6)
	elif rajput:
		for k in 3:
			var q := foot + Vector2(0, -1.8 - k * 0.9)
			_line(q - Vector2(1.3, 0), q + Vector2(1.3, 0), _c("pants", col, mono).darkened(0.12) if not mono else col, 0.5)


## Heads and headgear for the batch-seven classes.
func _batch7_head(h: Vector2, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	if matador:
		# slicked black hair with the little coleta at the back, and the black
		# montera with its two rounded lobes
		_circ(h + Vector2(-1.0, -1.0), 3.0, hc)
		_circ(h + Vector2(-3.5, 0.2), 0.9, hc)
		var mc := _c("helm", col, mono)
		_poly([h + Vector2(-3.4, -2.2), h + Vector2(3.2, -2.8), h + Vector2(2.4, -4.4), h + Vector2(-2.6, -4.0)], mc)
		_circ(h + Vector2(-3.4, -3.2), 1.6, mc)
		_circ(h + Vector2(3.0, -3.8), 1.6, mc)
		_circ(h + Vector2(-0.2, -4.2), 1.2, mc)
	elif poledancer:
		# a high ponytail streaming back and swinging, a side-swept fringe
		_circ(h + Vector2(-0.9, -1.1), 3.1, hc)
		_poly([h + Vector2(-0.6, -3.8), h + Vector2(3.2, -2.4), h + Vector2(2.6, -0.8), h + Vector2(0.4, -2.0)], hc)
		var ps := sin(t * 4.0) * 0.8
		var pr := h + Vector2(-1.6, -3.6)
		_poly_safe([pr + Vector2(0.6, -0.6), pr + Vector2(-4.0 - hf * 0.6, -0.4 + ps), pr + Vector2(-7.6 - hf, 4.2 + ps * 1.4),
			pr + Vector2(-6.2 - hf, 6.8 + ps * 1.6), pr + Vector2(-3.6 - hf * 0.5, 2.6 + ps), pr + Vector2(-0.4, 1.2)], hc)
		_circ(pr, 0.9, _c("top", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(h + Vector2(2.6, 1.8)), Vector2(1, 1)), _c("lips", col, mono))
	elif prisoner:
		# a striped pillbox cap over a shaved head, stubble, a scar
		_circ(h + Vector2(-0.9, -0.8), 3.0, hc)
		var cc := _c("tunic", col, mono)
		_poly([h + Vector2(-3.3, -1.6), h + Vector2(3.2, -2.1), h + Vector2(2.7, -4.6), h + Vector2(-2.9, -4.3)], cc)
		_line(h + Vector2(-3.1, -2.4), h + Vector2(3.0, -2.9), _c("stripe", col, mono), 0.7)
		_line(h + Vector2(-2.9, -3.6), h + Vector2(2.8, -4.0), _c("stripe", col, mono), 0.7)
		if not mono:
			var sb := _c("skin", col, mono).darkened(0.3)
			_line(h + Vector2(0.4, 2.4), h + Vector2(3.2, 2.2), sb, 0.7)
			_line(h + Vector2(-0.6, 0.8), h + Vector2(0.2, 2.6), sb, 0.5)
			_line(h + Vector2(2.6, -1.4), h + Vector2(3.2, 0.2), Color(0.6, 0.3, 0.3, col.a), 0.4)
	elif blowdart:
		# a black bowl cut, a red band, a feather, and a stripe of red paint
		# across the eyes
		_circ(h + Vector2(-0.7, -1.0), 3.2, hc)
		_poly([h + Vector2(-1.0, -3.7), h + Vector2(3.5, -2.6), h + Vector2(3.5, -1.0), h + Vector2(0.4, -0.8)], hc)
		_line(h + Vector2(-3.6, -2.0), h + Vector2(3.4, -2.6), _c("band", col, mono), 0.8)
		_line(h + Vector2(-3.0, -2.4), h + Vector2(-5.4 - hf * 0.4, -6.0), _c("feather", col, mono), 1.0)
		_line(h + Vector2(-5.0 - hf * 0.4, -5.4), h + Vector2(-5.4 - hf * 0.4, -6.0), _c("band", col, mono), 1.0)
		_line(h + Vector2(0.6, -0.4), h + Vector2(3.4, -0.6), _c("paint2", col, mono), 0.9)
	elif mamluk:
		# a mail aventail at the back, a short black beard, then the spiked
		# steel helm wound round with a white turban
		_poly([h + Vector2(-3.6, -1.2), h + Vector2(-0.8, -1.2), h + Vector2(-0.2, 3.8), h + Vector2(-3.6, 3.4)], _c("mail", col, mono))
		_poly([h + Vector2(0.6, 1.4), h + Vector2(3.6, 0.8), h + Vector2(3.2, 3.2), h + Vector2(1.2, 4.2), h + Vector2(0.0, 2.8)], hc)
		var hm := _c("helm", col, mono)
		_poly([h + Vector2(-3.4, -1.8), h + Vector2(3.4, -2.2), h + Vector2(1.8, -5.6), h + Vector2(0.0, -7.6), h + Vector2(-1.8, -5.4)], hm)
		_line(h + Vector2(0.0, -7.4), h + Vector2(0.2, -9.4), hm, 0.7)
		var tw := _c("turban", col, mono)
		_line(h + Vector2(-3.6, -1.9), h + Vector2(3.6, -2.4), tw, 1.4)
		_line(h + Vector2(-3.2, -3.2), h + Vector2(3.0, -3.4), tw, 1.1)
		if not mono:
			_line(h + Vector2(-0.6, -6.6), h + Vector2(-1.2, -3.8), Color(1, 1, 1, col.a * 0.45), 0.5)
	elif muaythai:
		# cropped black hair and the mongkhon: a corded ring round the brow,
		# its stiff tail sticking out behind
		_circ(h + Vector2(-1.0, -1.2), 2.9, hc)
		var mk := _c("mongkhon", col, mono)
		_line(h + Vector2(-3.3, -1.9), h + Vector2(3.2, -2.3), mk, 1.2)
		if not mono:
			for k in 4:
				_line(h + Vector2(-2.6 + k * 1.5, -2.5), h + Vector2(-2.0 + k * 1.5, -1.7), _c("band", col, mono), 0.4)
		_line(h + Vector2(-3.2, -2.0), h + Vector2(-6.4 - hf * 0.2, -3.0), mk, 1.0)
		_circ(h + Vector2(-6.6 - hf * 0.2, -3.0), 0.8, _c("band", col, mono))
	elif rajput:
		# a big saffron turban wound in folds, a jewelled plume at the front,
		# and an upturned moustache with sideburns
		var tc := _c("turban", col, mono)
		_poly([h + Vector2(-3.9, -0.4), h + Vector2(3.6, -1.4), h + Vector2(3.9, -3.6), h + Vector2(1.8, -5.8), h + Vector2(-2.2, -5.6),
			h + Vector2(-4.4, -3.0)], tc)
		if not mono:
			var td := tc.darkened(0.2)
			_line(h + Vector2(-4.0, -1.4), h + Vector2(3.6, -3.2), td, 0.5)
			_line(h + Vector2(-3.8, -3.0), h + Vector2(2.8, -4.8), td, 0.5)
		_line(h + Vector2(1.8, -5.0), h + Vector2(3.0 - hf * 0.2, -8.6), _c("plume", col, mono), 1.0)
		_line(h + Vector2(3.0 - hf * 0.2, -8.6), h + Vector2(1.6 - hf * 0.5, -9.4), _c("plume", col, mono), 0.8)
		_circ(h + Vector2(2.2, -4.6), 0.7, _c("gold", col, mono))
		_line(h + Vector2(-1.4, -0.4), h + Vector2(-1.2, 2.2), hc, 0.9)
		_line(h + Vector2(1.6, 1.6), h + Vector2(3.6, 1.4), hc, 0.9)
		_line(h + Vector2(3.6, 1.4), h + Vector2(4.6, 0.2), hc, 0.7)


## The off-hand gear: the matador's red muleta on its stick, the mamluk's
## painted round shield, the rajput's dhal with four gold bosses.
func _batch7_shield(bh: Vector2, sh: Vector2, hip: Vector2, fwd: Vector2, up: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if matador:
		var sw := clampf(float(p.get("sweep", 0.0)), 0.0, 1.0)
		var sd := fwd.rotated(lerpf(0.15, 2.4, sw))
		var ripple := sin(t * 5.0) * 0.6
		var s1 := bh + sd * 6.0
		_line(bh, s1, _c("grip", col, mono), 0.7)
		var mc := _c("cape", col, mono)
		var drop := 9.0 - sw * 2.0
		_poly_safe([bh - sd * 0.4, s1 + sd * 0.8, s1 + sd * (1.6 + sw * 2.0) + Vector2(ripple, drop), bh.lerp(s1, 0.5) + Vector2(-ripple, drop + 1.6),
			bh - sd * 1.4 + Vector2(ripple * 0.5, drop - 0.6)], mc)
		if not mono:
			_line(bh.lerp(s1, 0.2) + Vector2(0, 1.4), bh.lerp(s1, 0.5) + Vector2(-ripple, drop + 1.0), mc.darkened(0.25), 0.6)
		_circ(bh, 1.0, _c("skin", col, mono))
	elif mamluk:
		var c := bh + fwd * 0.4
		_circ(c, 5.2, _c("gold", col, mono))
		_circ(c, 4.5, _c("shield", col, mono))
		_circ(c, 3.0, _c("shield2", col, mono))
		_circ(c, 1.6, _c("shield", col, mono))
		_circ(c, 0.8, _c("gold", col, mono))
	elif rajput:
		var c := bh + fwd * 0.4
		_circ(c, 5.4, _c("rim", col, mono))
		_circ(c, 4.7, _c("shield", col, mono))
		for k in 4:
			var bq := c + Vector2.from_angle(k * TAU / 4.0 + 0.785) * 1.8
			_circ(bq, 0.8, _c("gold", col, mono))
		if not mono:
			_line(c + Vector2(-3.4, -2.4), c + Vector2(-1.4, -3.8), Color(1, 1, 1, 0.35 * col.a), 0.6)


## Armbands and cuffs on the front arm.
func _batch7_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	if matador:
		_circ(sh + Vector2(0.4, -0.4), 1.9, _c("gold", col, mono))  # the epaulette
	elif prisoner:
		_line(hand + (sh - hand).normalized() * 0.6, hand + (sh - hand).normalized() * 2.0, _c("iron", col, mono), 2.6)
	elif mamluk:
		_line(sh.lerp(hand, 0.6), sh.lerp(hand, 0.92), _c("helm", col, mono), 2.6)
	elif muaythai:
		_line(sh.lerp(hand, 0.22), sh.lerp(hand, 0.32), _c("mongkhon", col, mono), 2.8)
		_line(sh.lerp(hand, 0.27), sh.lerp(hand, 0.27) + Vector2(-1.0, 2.4), _c("mongkhon", col, mono), 0.7)
	elif rajput:
		_line(sh.lerp(hand, 0.84), sh.lerp(hand, 0.92), _c("gold", col, mono), 2.4)


## Clothes over the trunk for the hashashin, the vampire hunter and the
## lionman.
func _batch8_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.0 + bw
	if hashashin:
		# a red sash wound round the waist, its end hanging, and a leather
		# bandolier of throwing knives across the chest
		var rs := _c("sash", col, mono)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, rs, 1.8)
		_line(hip - fwd * 1.6 + up * 1.0, hip - fwd * (2.4 + cf * 0.3) - up * 3.4, rs, 1.0)
		var bl0 := sh + fwd * (w1 - 0.6)
		var bl1 := hip - fwd * (w0 - 0.4) + up * 1.8
		_line(bl0, bl1, _c("belt", col, mono), 1.0)
		for k in 3:
			var kq := bl0.lerp(bl1, 0.25 + k * 0.22)
			_line(kq, kq + up * 1.8 + fwd * 0.3, _c("blade", col, mono), 0.6)
	elif vamphunter:
		# a white cravat at the throat, the coat's high collar standing up
		# behind the neck, a silver cross on a chain, and a bandolier of
		# wooden stakes slung across the chest
		_poly([sh + fwd * 0.2 + up * 0.6, sh + fwd * (2.4 + bw * 0.6) + up * 0.6, sh.lerp(hip, 0.35) + fwd * (1.8 + bw * 0.5)], _c("shirt", col, mono))
		var cl := _c("coat", col, mono)
		_poly([sh - fwd * (w1 - 0.6) + up * 0.4, sh - fwd * 0.4 + up * 0.8, sh - fwd * 0.6 + up * 4.2, sh - fwd * (w1 + 0.4) + up * 3.2], cl.darkened(0.15) if not mono else cl)
		var bl0 := sh - fwd * (w1 - 0.8)
		var bl1 := hip + fwd * (w0 - 0.2) + up * 1.6
		_line(bl0, bl1, _c("belt", col, mono), 1.1)
		for k in 3:
			var kq := bl0.lerp(bl1, 0.22 + k * 0.24)
			_line(kq - up * 0.4, kq + up * 2.2 + fwd * 0.2, _c("stake", col, mono), 0.8)
		var cq := sh.lerp(hip, 0.32) + fwd * (2.0 + bw * 0.5)
		var sv := _c("silver", col, mono)
		_line(cq - up * 1.3, cq + up * 1.0, sv, 0.6)
		_line(cq - fwd * 0.7 + up * 0.2, cq + fwd * 0.7 + up * 0.2, sv, 0.6)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 1.2)
		_circ(hip + fwd * 0.6 + up * 1.4, 0.6, sv)
	elif mummy:
		# linen bands wound across the chest and belly, a loose end trailing
		# behind, and a gold scarab amulet on a cord
		var bd := _c("tunic2", col, mono)
		for k in 5:
			var u := 0.08 + k * 0.2
			var a := hip.lerp(sh, u)
			_line(a - fwd * (w0 + 0.2) + up * 0.6, a + fwd * (w0 + 0.2) - up * 0.4, bd, 0.5)
		var ls := sin(t * 2.6) * 1.0
		_line(hip.lerp(sh, 0.4) - fwd * w0, hip.lerp(sh, 0.4) - fwd * (w0 + 5.0 + hf * 0.4) + Vector2(0, 3.0 + ls), _c("tunic", col, mono), 1.0)
		var sc := sh.lerp(hip, 0.3) + fwd * (1.6 + bw * 0.4)
		_line(sh + fwd * 0.4, sc, _c("belt", col, mono), 0.4)
		_circ(sc, 1.0, _c("gold", col, mono))
		if not mono:
			_circ(sc, 0.4, _c("scarab", col, mono))
	elif urumi:
		# a red kacha wrapped and knotted at the hips, its end tucked up, a
		# cross-strap and a sacred thread over the bare chest
		var kc := _c("kacha", col, mono)
		_poly([hip - fwd * (w0 + 0.4) + up * 2.4, hip + fwd * (w0 + 0.4) + up * 2.4, hip + fwd * (w0 + 0.6) - up * 1.6, hip - fwd * (w0 + 0.6) - up * 1.6], kc)
		_poly([hip + fwd * 0.6 + up * 2.0, hip + fwd * 2.0 + up * 2.0, hip + fwd * 1.6 - up * 4.0, hip + fwd * 0.2 - up * 3.6], kc.darkened(0.15) if not mono else kc)
		_line(hip - fwd * w0 + up * 2.6, hip + fwd * w0 + up * 2.6, _c("gold", col, mono), 0.6)
		_line(sh - fwd * (w1 - 0.6), hip + fwd * (w0 - 0.2) + up * 2.8, _c("thread", col, mono), 0.4)
	elif zombie:
		# the shirt torn open down the front over grey ribs, ragged holes, a
		# dark stain, and the trousers hanging in tatters at the belt
		var rb := _c("skin", col, mono)
		var cq := sh.lerp(hip, 0.4) + fwd * (1.6 + bw * 0.4)
		_poly([sh + fwd * 0.6 + up * 0.2, sh + fwd * (w1 - 0.6), cq + fwd * 1.0 + up * -3.0, cq - fwd * 0.6 - up * 2.4], rb)
		if not mono:
			var rd := rb.darkened(0.4)
			for k in 3:
				var rq := sh.lerp(hip, 0.12 + k * 0.12) + fwd * (1.2 + bw * 0.3)
				_line(rq, rq + fwd * 1.4 + up * -0.3, rd, 0.4)
			_circ(sh.lerp(hip, 0.7) - fwd * 1.6, 0.9, Color(0.32, 0.12, 0.12, col.a))
			_circ(sh.lerp(hip, 0.25) - fwd * (2.2 + bw * 0.4), 0.7, rb)
		var tc := _c("tunic", col, mono)
		for k in 3:
			var hq := hip + fwd * (-2.0 + k * 2.0) - up * 0.6
			_poly([hq - fwd * 0.9, hq + fwd * 0.9, hq + fwd * 0.2 - up * (1.6 + k % 2)], tc)
	elif lionman:
		# a pale furred chest, a crossed leather harness with a brass ring
		# and a belt over the loincloth
		var bl := _c("belly", col, mono)
		_poly([sh + fwd * 0.4 + up * 0.4, sh + fwd * (w1 - 0.2) + up * 0.2, sh.lerp(hip, 0.7) + fwd * (w0 - 0.4), sh.lerp(hip, 0.7) + fwd * 0.6], bl)
		var hn := _c("belt", col, mono)
		_line(sh - fwd * (w1 - 0.6), hip + fwd * (w0 - 0.2) + up * 1.6, hn, 1.0)
		_line(sh + fwd * (w1 - 0.6), hip - fwd * (w0 - 0.2) + up * 1.6, hn, 1.0)
		_circ(sh.lerp(hip, 0.45), 0.8, _c("gold", col, mono))
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, hn, 1.4)


## Heads for the hashashin, the vampire hunter and the lionman.
func _batch8_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	if hashashin:
		# a short black beard under a black veil over the mouth, and a deep
		# white hood shading the eyes, its tail falling down the back
		var hd := _c("helm", col, mono)
		_poly([h + Vector2(-3.6, -2.6), h + Vector2(-6.0 - hf * 0.4, 2.4), h + Vector2(-5.0, 5.0), h + Vector2(-2.6, 3.6)], hd)
		_circ(h + Vector2(-0.6, -0.6), 3.8, hd)
		_poly([h + Vector2(-0.6, -4.2), h + Vector2(3.6, -2.8), h + Vector2(4.0, -1.0), h + Vector2(1.2, -1.8)], hd)
		_circ(h + Vector2(1.4, 0.9), 2.0, _c("skin", col, mono))
		if not mono:
			_line(h + Vector2(0.6, -1.4), h + Vector2(3.6, -1.0), hd.darkened(0.35), 0.6)
		_poly([h + Vector2(0.2, 0.9), h + Vector2(3.6, 0.6), h + Vector2(3.4, 2.4), h + Vector2(1.6, 3.6), h + Vector2(0.0, 2.6)], _c("veil", col, mono))
		_line(h + Vector2(0.2, 3.0), h + Vector2(1.6, 4.4), hc, 0.9)
		if not mono:
			_line(h + Vector2(-2.6, 3.0), h + Vector2(2.2, 4.2), _c("helm", col, mono).darkened(0.12), 0.5)
	elif vamphunter:
		# long dark hair to the collar, stubble, a scar over the eye, and a
		# wide black hat with a silver band and a dented crown
		_poly([h + Vector2(-3.4, -1.6), h + Vector2(-4.6 - hf * 0.3, 3.4), h + Vector2(-2.2, 3.8), h + Vector2(-1.2, -0.6)], hc)
		if not mono:
			var sb := _c("skin", col, mono).darkened(0.22)
			_line(h + Vector2(0.6, 2.4), h + Vector2(3.0, 2.2), sb, 0.8)
			_line(h + Vector2(1.2, -1.4), h + Vector2(2.2, 0.6), Color(0.75, 0.4, 0.4, col.a), 0.4)
		var ht := _c("helm", col, mono)
		_poly([h + Vector2(-6.4, -1.4), h + Vector2(6.0, -2.4), h + Vector2(5.4, -3.2), h + Vector2(-6.0, -2.2)], ht)
		_poly([h + Vector2(-3.0, -2.0), h + Vector2(2.8, -2.6), h + Vector2(2.2, -6.0), h + Vector2(0.0, -5.2), h + Vector2(-2.4, -5.8)], ht)
		_line(h + Vector2(-2.9, -2.8), h + Vector2(2.7, -3.3), _c("silver", col, mono), 0.7)
	elif mummy:
		# a head wound in linen, the bands crossing, a dark gap over the face
		# where one eye burns, and a ragged end hanging behind
		var lc := _c("tunic", col, mono)
		var bd := _c("tunic2", col, mono)
		_circ(h + Vector2(-0.2, -0.4), 3.5, lc)
		for k in 4:
			var y := -3.0 + k * 1.6
			_line(h + Vector2(-3.4, y + 0.5), h + Vector2(3.4, y - 0.4), bd, 0.4)
		_line(h + Vector2(-3.0, -2.6), h + Vector2(-6.4 - hf * 0.5, 1.8 + sin(t * 2.6)), lc, 0.9)
		if not mono:
			_line(h + Vector2(0.6, -0.9), h + Vector2(3.4, -1.1), Color(0.06, 0.04, 0.04, col.a), 1.0)
			var eg := _c("eye", col, mono)
			draw_circle(_tp(h + Vector2(2.2, -1.0)), 1.4, Color(eg.r, eg.g, eg.b, 0.3 * col.a))
			draw_rect(Rect2(_tp(h + Vector2(2.0, -1.4)), Vector2(1, 1)), eg)
	elif urumi:
		# black hair tied up in a topknot over the brow, a red tilak, and gold
		# hoops in the ears
		_circ(h + Vector2(-1.0, -1.2), 2.9, hc)
		_circ(h + Vector2(0.6, -4.2), 1.6, hc)
		_line(h + Vector2(-0.6, -3.0), h + Vector2(1.6, -3.4), _c("kacha", col, mono), 0.6)
		if not mono:
			draw_rect(Rect2(_tp(h + Vector2(2.4, -2.0)), Vector2(1, 1)), _c("kacha", col, mono))
		_circ(h + Vector2(-0.6, 1.0), 0.6, _c("gold", col, mono))
	elif lionman:
		# the great mane round the head and down the neck, round ears, the
		# face, a broad muzzle with a dark nose and a hinged lower jaw
		var mn := _c("hair", col, mono)
		var sw2 := sin(t * 2.0) * 0.4
		for k in 7:
			var a := -1.9 + k * 0.62
			_circ(h + Vector2(-1.4, 0.2) + Vector2.from_angle(a + PI) * Vector2(4.2 + hf * 0.1, 4.6) + Vector2(-absf(cos(a)) * hf * 0.2, sw2), 2.6, mn)
		_circ(h + Vector2(-1.6, 0.6), 4.4, mn)
		var fc := _c("skin", col, mono)
		_circ(h + Vector2(-1.6, -4.0), 1.2, fc)
		_circ(h + Vector2(0.4, 0.0), 3.0, fc)
		var jaw := clampf(float(p.get("jaw", 0.0)), 0.0, 1.0)
		var hinge := h + Vector2(1.4, 1.4)
		var jd := Vector2(1, 0).rotated(jaw * 0.8)
		var jp := Vector2(-jd.y, jd.x)
		if jaw > 0.15 and not mono:
			_poly([hinge, h + Vector2(5.8, 1.0), hinge + jd * 4.8], Color(0.5, 0.1, 0.14, col.a))
			_poly([h + Vector2(5.0, 1.0), h + Vector2(5.6, 1.0), h + Vector2(5.2, 2.6)], Color(1, 0.98, 0.9, col.a))
			var lf := hinge + jd * 3.8
			_poly([lf, lf + jd * 0.7, lf + jd * 0.2 - jp * 1.5], Color(1, 0.98, 0.9, col.a))
		var bl := _c("belly", col, mono)
		_poly([h + Vector2(1.0, -1.0), h + Vector2(4.6, -0.6), h + Vector2(6.0, 0.6), h + Vector2(5.8, 1.4), hinge + Vector2(0, -0.2)], bl)
		_poly([hinge, hinge + jd * 4.6, hinge + jd * 4.2 + jp * 1.4, hinge + jp * 1.8], bl)
		_poly([h + Vector2(5.0, -0.4), h + Vector2(6.2, 0.0), h + Vector2(5.6, 0.8)], _c("nose", col, mono))
		_circ(h + Vector2(1.8, -1.2), 0.8, _c("eye", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(h + Vector2(1.8, -1.4)), Vector2(1, 1)), Color(0.08, 0.05, 0.02, col.a))
			_line(h + Vector2(0.8, -2.2), h + Vector2(2.8, -2.0), fc.darkened(0.3), 0.5)
		_tip = _tp(h + Vector2(6.0, 1.2))


## The off hand: the vampire hunter's stake or silver cross held out at the
## foe; the lionman's rear paw, claws bared.
func _batch8_off(bh: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if urumi:
		# a small round kedayam shield of hide, a brass rim and boss
		var c := bh + fwd * 0.6
		_circ(c, 3.6, _c("gold", col, mono))
		_circ(c, 3.0, _c("shield", col, mono))
		_circ(c, 1.0, _c("gold", col, mono))
		return
	if vamphunter:
		if p.get("stake", false):
			_line(bh - fwd * 2.0, bh + fwd * 6.0, _c("stake", col, mono), 1.3)
			_poly([bh + fwd * 5.4 + up * 0.6, bh + fwd * 8.0, bh + fwd * 5.4 - up * 0.6], _c("stake", col, mono).lightened(0.2) if not mono else col)
		elif p.get("cross", false):
			var sv := _c("silver", col, mono)
			_line(bh - up * 1.6, bh + up * 6.0, sv, 1.2)
			_line(bh + up * 3.4 - fwd * 2.0, bh + up * 3.4 + fwd * 2.0, sv, 1.2)
			if not mono:
				draw_circle(_tp(bh + up * 3.4), 5.0, Color(1.0, 0.95, 0.7, 0.25 * col.a))
		_circ(bh, 1.0, _c("skin", col, mono))
	elif lionman:
		_lion_claws(bh, fwd, col, mono)


func _lion_claws(c: Vector2, fwd: Vector2, col: Color, mono: bool) -> void:
	_circ(c, 1.5, _c("skin", col, mono))
	var cw := _c("claw", col, mono)
	for k in 3:
		var a := -0.6 + k * 0.6
		var cd := fwd.rotated(a)
		_line(c + cd * 1.2, c + cd * 2.8 + Vector2(0, 0.6), cw, 0.5)


## Cuffs and paws on the front arm.
func _batch8_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	if mummy:
		var bd := _c("tunic2", col, mono)
		for u in [0.25, 0.5, 0.75]:
			var q := sh.lerp(hand, u)
			_line(q - Vector2(1.1, 0.6), q + Vector2(1.1, -0.2), bd, 0.45)
		return
	if urumi:
		_line(sh.lerp(hand, 0.2), sh.lerp(hand, 0.28), _c("gold", col, mono), 2.4)
		_line(sh.lerp(hand, 0.86), sh.lerp(hand, 0.92), _c("gold", col, mono), 2.0)
		return
	if hashashin:
		_line(sh.lerp(hand, 0.72), sh.lerp(hand, 0.92), _c("belt", col, mono), 2.4)
	elif lionman:
		_line(sh.lerp(hand, 0.22), sh.lerp(hand, 0.3), _c("gold", col, mono), 2.6)
		var ad := (hand - sh).normalized() if sh.distance_to(hand) > 0.1 else Vector2(1, 0)
		_lion_claws(hand, ad, col, mono)


## The hashashin's jambiya: a short, sharply curved blade with a raised
## midrib, a hilt with a flared pommel; "echo" fans afterimages for a flurry.
func _jambiya(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var bc := _c("blade", col, mono)
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 26.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 8.0, ec, 1.6)
	var pts := []
	for i in 6:
		var f := i / 5.0
		pts.append(hand + sw_d * (1.0 + f * 7.6) - perp * (sin(f * PI * 0.5) * f * 2.4))
	for i in 5:
		_line(pts[i], pts[i + 1], bc, 1.8 - i * 0.25)
	if not mono:
		_line(pts[1], pts[4], _c("blade_hi", col, mono), 0.5)
	_line(hand - sw_d * 2.0, hand, _c("grip", col, mono), 1.6)
	_line(hand - sw_d * 2.4 + perp * 1.2, hand - sw_d * 2.4 - perp * 1.2, _c("gold", col, mono), 1.0)
	_line(hand + perp * 1.3, hand - perp * 1.3, _c("gold", col, mono), 1.0)
	_tip = _tp(pts[5])


## The treant's trunk: furrowed bark broad at the shoulders, a knot hole, a
## branch forking up off each shoulder with leaves, moss and a hanging vine.
func _treant_body(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, col: Color, mono: bool) -> void:
	var bk := _c("tunic", col, mono)
	var bd := _c("stone2", col, mono)
	_poly_safe([hip - fwd * (3.2 + bw * 0.6), hip + fwd * (3.0 + bw * 0.6), sh + fwd * (3.6 + bw), sh + up * 1.6 + fwd * (2.0 + bw),
		sh + up * 1.6 - fwd * (3.0 + bw), sh - fwd * (4.0 + bw)], bk)
	# branches off the shoulders, forking, tipped with clumps of leaves
	var lf := _c("leaf", col, mono)
	var sw := sin(t * 1.6) * 0.6
	var b0 := sh - fwd * (2.6 + bw * 0.6) + up * 1.4
	var b1 := b0 + up * 6.0 - fwd * 3.0 + Vector2(sw, 0)
	var b2 := b0 + up * 4.0 + fwd * 2.6 + Vector2(sw * 0.6, 0)
	_line(b0, b1, bk, 1.4)
	_line(b0.lerp(b1, 0.5), b2, bk, 0.9)
	_circ(b1, 3.0, lf)
	_circ(b1 + Vector2(2.4, 1.4), 2.2, lf)
	_circ(b2, 2.2, lf)
	if mono:
		return
	_circ(b1 + Vector2(-0.8, -0.8), 1.4, lf.lightened(0.18))
	# furrows in the bark and a dark knot hole
	for i in 3:
		var u := -1.6 + i * 1.6
		_line(hip + fwd * u, sh + fwd * (u * 1.2) + up * 0.6, bd, 0.5)
	var kh := hip.lerp(sh, 0.55) + fwd * (1.4 + bw * 0.4)
	_circ(kh, 1.1, bd)
	_circ(kh, 0.5, Color(0.05, 0.03, 0.02, col.a))
	var ms := _c("moss", col, mono)
	_line(sh + up * 1.6 - fwd * (2.8 + bw), sh + up * 1.8 + fwd * (0.8 + bw * 0.4), ms, 0.9)
	var vs := sin(t * 2.0) * 0.4
	_line(sh + fwd * (2.6 + bw), sh + fwd * (2.8 + bw) - up * 5.0 + Vector2(vs, 0), ms, 0.5)


## The treant's head: a stump of a head with a bark brow, two glowing
## eyes deep in the wood, a knot for a mouth, and a crown of leaves.
func _treant_head(h: Vector2, hf: float, col: Color, mono: bool) -> void:
	var bk := _c("skin", col, mono)
	_poly([h + Vector2(-3.4, -3.6), h + Vector2(3.6, -3.8), h + Vector2(4.0, 3.2), h + Vector2(-3.0, 3.6)], bk)
	var lf := _c("leaf", col, mono)
	var sw := sin(t * 1.6) * 0.5
	for k in 4:
		_circ(h + Vector2(-3.2 + k * 2.0 + sw, -4.6 - (k % 2) * 1.2), 2.2, lf)
	_circ(h + Vector2(-4.6 - hf * 0.2, -2.6), 1.8, lf)
	if mono:
		return
	_circ(h + Vector2(-1.4 + sw, -5.4), 1.0, lf.lightened(0.2))
	var bd := _c("stone2", col, mono)
	_line(h + Vector2(-0.2, -2.0), h + Vector2(4.2, -2.2), bd, 0.8)
	_line(h + Vector2(-2.6, 0.4), h + Vector2(-2.2, 3.4), bd, 0.4)
	var g := _c("glow", col, mono)
	draw_circle(_tp(h + Vector2(2.2, -0.9)), 1.8, Color(g.r, g.g, g.b, 0.25 * col.a))
	draw_rect(Rect2(_tp(h + Vector2(1.6, -1.2)), Vector2(1, 1)), g)
	draw_rect(Rect2(_tp(h + Vector2(3.2, -1.2)), Vector2(1, 1)), g)
	_circ(h + Vector2(2.8, 1.8), 0.7, Color(0.06, 0.04, 0.02, col.a))


## The zombie's head: grey-green skin, lank hair hanging in strings, one eye
## a dead white stare and the other a dark socket, the jaw hanging slack
## ("jaw" drops it to bite), a stitched gash on the scalp.
func _zombie_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	_circ(h + Vector2(-1.2, -1.6), 2.6, hc)
	for k in 4:
		var hx := -3.2 + k * 1.3
		_line(h + Vector2(hx, -2.2), h + Vector2(hx - 0.6 - hf * 0.1, 2.6 + (k % 2) * 1.2), hc, 0.6)
	var jaw := clampf(float(p.get("jaw", 0.2)), 0.0, 1.0)
	var sk := _c("skin", col, mono)
	_poly([h + Vector2(0.6, 1.6), h + Vector2(3.2, 1.4 + jaw * 1.6), h + Vector2(2.8, 3.0 + jaw * 2.0), h + Vector2(0.4, 3.0)], sk)
	if not mono:
		_line(h + Vector2(1.2, 1.8), h + Vector2(3.0, 1.6 + jaw * 1.4), Color(0.25, 0.05, 0.08, col.a), 0.4 + jaw * 0.9)
		_circ(h + Vector2(1.8, -0.5), 0.9, Color(0.12, 0.1, 0.1, col.a))
		draw_rect(Rect2(_tp(h + Vector2(1.6, -0.8)), Vector2(1, 1)), _c("eye", col, mono))
		var st := Color(0.2, 0.14, 0.14, col.a)
		_line(h + Vector2(-1.4, -3.2), h + Vector2(1.6, -2.4), st, 0.4)
		for k in 3:
			var q := h.lerp(h + Vector2(3.0, 0.8), 0.0) + Vector2(-1.0 + k * 1.0, -3.0 + k * 0.27)
			_line(q + Vector2(0, -0.5), q + Vector2(0, 0.5), st, 0.3)


## The hydra: the basilisk's coils along the ground, but three necks rise
## from them, each with its own head. Reads the beast pose keys (rise, dip,
## lunge, maw, howl, gallop, down); "hk" (0..2) makes one head the striker:
## it takes the lunge and maw, the other two rear back.
func _hydra(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var howl := float(p.get("howl", 0.0))
	var down := float(p.get("down", 0.0))
	var lunge := float(p.get("lunge", 0.0))
	var hk := int(p.get("hk", -1))
	var sc := _c("horse", col, mono)
	var sc2 := _c("horse2", col, mono)
	var bel := _c("belly", col, mono)
	_pivot = Vector2(-4, -6)
	# the coiled body, tail tip to the root of the necks
	var pts := []
	var ws := [1.0, 2.4, 4.0, 5.6, 6.8, 7.6, 7.8]
	var gx := [-30.0, -24.0, -17.0, -10.0, -3.0, 2.0, 4.0]
	var gy := [-1.5, -2.2, -3.0, -3.6, -4.0, -5.0, -8.0]
	for i in gx.size():
		var wv := sin(t * 11.0 - i * 1.3) * 1.6 if gallop else sin(t * 2.0 - i * 0.9) * 0.4
		pts.append(Vector2(gx[i], gy[i] + wv * (1.0 if i < 6 else 0.3) + down * 1.0))
	for i in range(pts.size() - 1):
		_line(pts[i], pts[i + 1], sc, (ws[i] + ws[i + 1]) * 0.5)
		_circ(pts[i + 1], ws[i + 1] * 0.5, sc)
	if not mono:
		for i in range(1, pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			_line(a + Vector2(0, ws[i] * 0.3), b + Vector2(0, ws[i + 1] * 0.3), bel, ws[i + 1] * 0.3)
			var mm: Vector2 = (a + b) * 0.5 - Vector2(0, ws[i] * 0.2)
			_line(mm - Vector2(1.0, 0.8), mm + Vector2(0.4, 0), sc2, 0.6)
			_line(mm - Vector2(1.0, -0.8), mm + Vector2(0.4, 0), sc2, 0.6)
	var root: Vector2 = pts[pts.size() - 1]
	# three necks: drawn back to front, the far ones a shade darker
	for jj in 3:
		var j := 2 - jj
		var ph := t * 2.0 + j * 2.1
		var sway := sin(ph) * 1.2
		var strike := 1.0 if hk == j else (0.0 if hk >= 0 else (1.0 if j == 0 else 0.45))
		var lr := lunge * strike
		var hx: float = [12.0, 5.0, -2.0][j] + lr * 1.3 + dip * 5.0 * strike - rise * 3.0
		var hy: float = [-30.0, -38.0, -33.0][j] - rise * 6.0 + dip * 11.0 * strike + down * 24.0 + sway
		if hk >= 0 and hk != j:
			hx -= 3.0
			hy -= 3.0
		var head := Vector2(hx, hy)
		var nc := sc if j == 0 else (sc.darkened(0.12 * j) if not mono else sc)
		var m1 := root + Vector2(-2.0 + j * -1.0, (hy - root.y) * 0.45)
		var m2 := Vector2(hx - 2.5 + sway * 0.4, hy + 6.0)
		var np := [root + Vector2(j * -1.5, 0), m1, m2, head - Vector2(1.0, -0.5)]
		var nw := [5.0, 4.2, 3.4, 3.0]
		for i in range(np.size() - 1):
			_line(np[i], np[i + 1], nc, (nw[i] + nw[i + 1]) * 0.5)
			_circ(np[i + 1], nw[i + 1] * 0.5, nc)
		if not mono:
			_line(Vector2(np[1]) + Vector2(1.4, 0.4), Vector2(np[3]) + Vector2(1.0, 0.8), bel, 1.0)
		var mw := maw * strike if hk >= 0 else maw * (1.0 if j == 0 else 0.5)
		var hd := (head - m2).normalized().rotated(-howl * 0.7 + dip * 0.35 * strike)
		hd = hd.lerp(Vector2(1, 0), 0.55).normalized() * 1.2
		var hn := Vector2(hd.y, -hd.x)
		var hinge := head - hd * 1.2 - hn * 0.9
		var jd := hd.rotated(mw * 0.8)
		var jn := Vector2(jd.y, -jd.x)
		if mw > 0.15 and not mono:
			_poly([hinge, head + hd * 5.2 - hn * 0.5, hinge + jd * 5.6], Color(0.5, 0.08, 0.1, col.a))
			var fb := head + hd * 3.6 - hn * 0.4
			_poly([fb - hd * 0.4, fb + hd * 0.4, fb - hn * 1.6], Color(1, 0.98, 0.9, col.a))
		_poly([hinge + jn * 0.5, hinge + jd * 6.0 + jn * 0.2, hinge + jd * 5.6 - jn * 0.9, hinge - jn * 1.0], nc)
		_poly([head - hd * 2.4 + hn * 2.2, head + hd * 1.8 + hn * 2.0, head + hd * 5.6 + hn * 0.6, head + hd * 5.6 - hn * 0.5,
			head - hd * 1.4 - hn * 1.2, head - hd * 2.8 + hn * 0.3], nc)
		# two swept-back horns and a burning eye
		var hc := _c("mane", col, mono)
		_poly([head - hd * 0.6 + hn * 1.9, head - hd * 3.6 + hn * 3.6, head - hd * 1.6 + hn * 1.6], hc)
		var eye := head + hd * 2.0 + hn * 1.0
		if not mono:
			var eg := _c("eye", col, mono)
			draw_circle(_tp(eye), 1.2, Color(eg.r, eg.g, eg.b, 0.35 * col.a))
			draw_rect(Rect2(_tp(eye), Vector2(1, 1)), eg)
		if j == (hk if hk >= 0 else 0):
			_eye = _tp(eye)
			_tip = _tp(head + hd * 5.6)


## The goblin at the bottom of the goblin tower: it runs (legs cycling on
## "gallop"), hunched under the weight, both hands gripping the ankles of
## the one on its shoulders, its big-eared head poking out in front; "maw"
## opens its mouth (it bites too), "lunge" throws it forward.
func _gob_base(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 14.0 if gallop else 0.0
	var lun := float(p.get("lunge", 0.0)) * 0.5
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	var gs := _c("skin", col, mono)
	var gd := gs.darkened(0.15) if not mono else gs
	var rag := _c("tunic2", col, mono)
	var hip := Vector2(-1 + lun * 0.3, -10.0 + absf(sin(ph)) * 0.8)
	var sh := Vector2(1 + lun, -18.5)
	# legs: far one darker, bandy and bare-footed
	for k in 2:
		var s := sin(ph + k * PI) if gallop else (0.35 if k == 0 else -0.35)
		var ft := Vector2(hip.x + s * 5.0, 0.0 - maxf(0.0, -cos(ph + k * PI)) * (2.0 if gallop else 0.0))
		var kn := hip.lerp(ft, 0.5) + Vector2(2.0, 0)
		var lc := gd if k == 0 else gs
		_line(hip, kn, lc, 2.2)
		_line(kn, ft, lc, 2.0)
		_line(ft, ft + Vector2(2.4, 0), lc, 1.2)
	# the hunched body in rags, a rope belt
	_poly([hip + Vector2(-3.2, 1.0), hip + Vector2(3.2, 1.0), sh + Vector2(3.4, 0), sh + Vector2(-3.0, -0.6)], rag)
	_poly([hip + Vector2(-3.2, 1.0), hip + Vector2(3.2, 1.0), hip + Vector2(2.4, 3.6), hip + Vector2(0.0, 2.6), hip + Vector2(-2.6, 3.8)], rag)
	_line(hip + Vector2(-3.0, 0.2), hip + Vector2(3.0, 0.2), _c("rope", col, mono), 0.8)
	# the head, out in front under the rider's knees: ears, hooked nose, tusks
	var h := sh + Vector2(3.6 + lun * 0.4, -0.8)
	_poly([h + Vector2(-1.4, -1.2), h + Vector2(-7.6, -4.0), h + Vector2(-6.4, -1.8), h + Vector2(-1.6, 1.0)], gs)
	_circ(h, 2.9, gs)
	_poly([h + Vector2(2.0, -1.0), h + Vector2(5.6, 1.0), h + Vector2(5.0, 1.8), h + Vector2(2.4, 1.2)], gs)
	if not mono:
		_line(h + Vector2(-2.4, -0.6), h + Vector2(-6.4, -3.2), _c("ear", col, mono), 0.5)
		draw_rect(Rect2(_tp(h + Vector2(1.4, -1.4)), Vector2(1, 1)), _c("eye", col, mono))
		if maw > 0.2:
			_poly([h + Vector2(1.0, 1.8), h + Vector2(4.2, 1.8 + maw), h + Vector2(1.6, 2.4 + maw * 1.6)], Color(0.4, 0.08, 0.1, col.a))
		_poly([h + Vector2(2.0, 2.6 + maw), h + Vector2(2.6, 2.6 + maw), h + Vector2(2.3, 1.6)], Color(1, 0.96, 0.82, col.a))
	# both arms up, hands round the rider's shins
	_line(sh + Vector2(1.0, 0.6), sh + Vector2(3.4, -2.6), gs, 1.4)
	_circ(sh + Vector2(3.6, -2.8), 1.0, gs)
	_tip = _tp(h + Vector2(5.0, 1.4))


## Clothes over the trunk for the onmyoji, the kobold shaman and the
## faceless stalker.
func _batch9_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.0 + bw
	if onmyoji:
		# the kariginu's round collar closed with a cord, a dark tie at the
		# waist, and the five-pointed seal inked on the breast
		var cd := _c("band", col, mono)
		_line(sh - fwd * (w1 - 1.0) + up * 0.6, sh + fwd * (w1 - 0.6) + up * 0.2, cd, 0.8)
		_line(hip - fwd * w0 + up * 2.0, hip + fwd * w0 + up * 2.0, cd, 1.0)
		_line(hip + fwd * 1.2 + up * 2.0, hip + fwd * 1.6 - up * 2.4, cd, 0.6)
		var sc := sh.lerp(hip, 0.38) + fwd * (0.6 + bw * 0.3)
		_circ(sc, 1.2, _c("coat", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(sc + Vector2(-0.4, -0.4)), Vector2(1, 1)), _c("paper", col, mono))
	elif koboldshaman:
		# a shaggy hide cloak thrown over the shoulders, ragged at the hem,
		# a necklace of teeth, and a little bag of bones at the belt
		var hd := _c("hide", col, mono)
		var sw := sin(t * 2.6) * 0.6
		_poly_safe([sh + up * 1.0 + fwd * 1.0, sh - fwd * (w1 + 0.6) + up * 0.6, hip - fwd * (w0 + 2.0 + cf * 0.3) + Vector2(sw, 2.0),
			hip - fwd * (w0 + 0.6) + Vector2(sw * 0.5, 3.4), hip - fwd * 0.4 + up * 2.0], hd)
		if not mono:
			for k in 3:
				var q := sh.lerp(hip, 0.3 + k * 0.25) - fwd * (w1 + 0.2)
				_line(q, q - fwd * 0.8 + Vector2(0, 1.2), hd.darkened(0.25), 0.5)
		var bn := _c("bone", col, mono)
		for k in 5:
			var u := float(k) / 4.0
			var q2 := (sh - fwd * (1.4 + bw * 0.5)).lerp(sh + fwd * (2.2 + bw * 0.6), u) - up * (0.6 + sin(u * PI) * 2.0)
			_poly([q2 - fwd * 0.4, q2 + fwd * 0.4, q2 - up * 1.2], bn)
		var pc := hip + fwd * (2.4 + bw * 0.5) + up * 0.4
		_circ(pc, 1.2, _c("pouch", col, mono))
		_line(pc - up * 1.0, pc - up * 2.2 + fwd * 0.6, bn, 0.5)
	elif faceless:
		# the black coat hangs open over a dark shirt, its long tails torn to
		# ribbons and stirring though there is no wind
		var cc := _c("coat", col, mono)
		var sw2 := sin(t * 1.4) * 1.0
		for k in 3:
			var q := hip - fwd * (w0 - 0.4 - k * 1.6) + up * 0.4
			var ln := 7.0 + (k % 2) * 2.0
			_poly([q - fwd * 0.8, q + fwd * 0.8, q + Vector2(-cf * 0.3 - 2.0 - k * 0.4 + sw2 * (0.4 + k * 0.2), ln)], cc)
		var lp := cc.lightened(0.12) if not mono else cc
		_line(sh + fwd * (w1 - 1.2) + up * 0.6, sh.lerp(hip, 0.6) + fwd * (w0 - 0.2), lp, 0.7)
		_line(sh - fwd * 0.4 + up * 0.8, sh.lerp(hip, 0.5) + fwd * 0.6, lp, 0.6)
		# the collar turned up high behind the neck
		_poly([sh - fwd * (w1 - 0.6) + up * 0.4, sh - fwd * 1.6 + up * 0.8, sh - fwd * 2.4 + up * 2.6, sh - fwd * (w1 + 0.4) + up * 2.2], cc)


## Heads for the onmyoji and the faceless stalker, and the kobold shaman's
## headband (drawn over the kobold head).
func _batch9_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	if onmyoji:
		# black hair drawn up under a tall lacquered eboshi cap that leans
		# back, its cord tied under the chin; a calm, narrow-eyed face
		var hc := _c("hair", col, mono)
		_circ(h + Vector2(-2.0, -1.2), 2.3, hc)
		_poly([h + Vector2(-3.4, 1.4), h + Vector2(-3.8, -1.0), h + Vector2(-2.0, 0.2)], hc)
		var eb := _c("helm", col, mono)
		_poly([h + Vector2(-3.2, -2.2), h + Vector2(2.6, -3.0), h + Vector2(1.4, -7.6), h + Vector2(-1.6 - hf * 0.1, -10.6),
			h + Vector2(-3.8 - hf * 0.2, -9.6), h + Vector2(-3.6, -5.0)], eb)
		if not mono:
			_line(h + Vector2(-2.4, -4.0), h + Vector2(-0.6, -9.4), eb.lightened(0.18), 0.5)
		var cd := _c("band", col, mono)
		_line(h + Vector2(-2.6, -2.6), h + Vector2(0.6, 3.0), cd, 0.4)
		if not mono:
			_line(h + Vector2(1.0, -1.6), h + Vector2(2.8, -1.4), hc, 0.4)
	elif faceless:
		# a long smooth head, pale grey and blank: no eyes, no mouth, only
		# the faintest hollows where a face ought to be
		var sk := _c("skin", col, mono)
		_circ(h + Vector2(0.2, 1.0), 2.7, sk)
		if not mono:
			var hl := sk.darkened(0.12)
			draw_circle(_tp(h + Vector2(2.2, -0.8)), 0.9, Color(hl.r, hl.g, hl.b, 0.6 * col.a))
			_line(h + Vector2(-2.6, -2.8), h + Vector2(-3.0, 1.8), sk.darkened(0.22), 0.6)
			_circ(h + Vector2(1.0, -2.4), 0.9, sk.lightened(0.15))
	elif koboldshaman:
		# a band of red cloth round the skull, feathers tucked in behind, a
		# white streak of paint along the snout
		var bd := _c("band", col, mono)
		_line(h + Vector2(-3.0, -2.2), h + Vector2(2.8, -2.6), bd, 0.9)
		var fsw := sin(t * 3.0) * 0.5
		_line(h + Vector2(-2.6, -2.6), h + Vector2(-6.4 - hf * 0.4, -6.0 + fsw), _c("feather", col, mono), 0.9)
		_line(h + Vector2(-2.4, -2.4), h + Vector2(-7.0 - hf * 0.4, -3.8 + fsw), _c("feather2", col, mono), 0.8)
		if not mono:
			_line(h + Vector2(3.0, -1.8), h + Vector2(6.8, -0.4), _c("paint", col, mono), 0.5)


## The onmyoji's raised hand in the sword seal; the stalker's rear claws.
func _batch9_off(bh: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if onmyoji:
		var sk := _c("skin", col, mono)
		_circ(bh, 1.0, sk)
		_line(bh, bh + up * 2.6 + fwd * 0.3, sk, 0.6)
		_line(bh + fwd * 0.5, bh + up * 2.5 + fwd * 0.9, sk, 0.6)
	elif faceless:
		_stalker_claws(bh, (bh - sh).normalized() if bh.distance_to(sh) > 0.1 else fwd, col, mono)


## Long crooked fingers, the nails grown out into hooked claws.
func _stalker_claws(c: Vector2, d: Vector2, col: Color, mono: bool) -> void:
	var sk := _c("skin", col, mono)
	var cw := _c("claw", col, mono)
	var pd := Vector2(-d.y, d.x)
	_circ(c, 1.1, sk)
	for k in 4:
		var a := -0.55 + k * 0.37
		var fd := d.rotated(a)
		var k1 := c + fd * 2.4
		var k2 := k1 + fd.rotated(0.35) * 2.0
		_line(c, k1, sk, 0.6)
		_line(k1, k2, cw, 0.5)
		_line(k2, k2 + fd.rotated(0.9) * 1.3 + pd * 0.0, cw, 0.4)


## The onmyoji's wide sleeve; the stalker's front claws.
func _batch9_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	var ad := (hand - sh).normalized() if sh.distance_to(hand) > 0.1 else Vector2(1, 0)
	if onmyoji:
		# the kariginu sleeve hangs open and wide beneath the arm
		var tc := _c("tunic", col, mono)
		var sw := sin(t * 2.0) * 0.4
		_poly([sh.lerp(hand, 0.2), hand - ad * 0.8, hand - ad * 1.6 + Vector2(sw, 4.4), sh.lerp(hand, 0.3) + Vector2(sw * 0.5, 3.0)], tc)
		if not mono:
			_line(hand - ad * 0.8, hand - ad * 1.6 + Vector2(sw, 4.4), _c("band", col, mono), 0.4)
	elif faceless:
		_stalker_claws(hand, ad, col, mono)


## Clothes over the trunk for the Vandal and the telekinetic.
func _batch10_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.0 + bw
	if vandal:
		# a wolf pelt slung over the shoulders, its forepaws knotted on the
		# chest; a wide belt, and a sack of plunder on the hip with a gold
		# goblet poking out of its mouth
		var pl := _c("fur", col, mono)
		var sw := sin(t * 2.4) * 0.6
		_poly_safe([sh + fwd * 1.0 + up * 1.6, sh - fwd * (w1 + 0.8) + up * 1.0, sh.lerp(hip, 0.5) - fwd * (w1 + 1.6) + Vector2(sw - cf * 0.2, 0.0),
			hip - fwd * (w0 + 1.0) + Vector2(sw * 1.4 - cf * 0.3, 2.2), sh.lerp(hip, 0.45) - fwd * 0.4], pl)
		if not mono:
			var pd := pl.darkened(0.22)
			for k in 3:
				var q := sh.lerp(hip, 0.25 + k * 0.25) - fwd * (w1 + 0.6 + k * 0.3)
				_line(q, q - fwd * 0.9 + Vector2(sw * 0.3, 1.3), pd, 0.5)
			_circ(sh - fwd * 1.0 + up * 1.8, 1.4, pl)  # the wolf's head on the shoulder
			_poly([sh - fwd * 0.2 + up * 2.6, sh + fwd * 1.0 + up * 1.8, sh - fwd * 0.4 + up * 1.4], pl)
			_poly([sh - fwd * 1.6 + up * 2.8, sh - fwd * 0.8 + up * 4.0, sh - fwd * 0.6 + up * 2.6], pd)
		var kn := sh.lerp(hip, 0.28) + fwd * (w1 - 0.8)
		_line(sh + fwd * 0.6 + up * 1.0, kn, pl, 1.0)
		_line(sh - fwd * 1.4 + up * 0.6, kn, pl, 0.9)
		_circ(kn, 0.8, pl.darkened(0.15) if not mono else pl)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 1.2)
		_circ(hip + fwd * 1.0 + up * 1.4, 0.7, _c("gold", col, mono))
		var sk := hip - fwd * (w0 + 0.4) + Vector2(-cf * 0.1, 3.0)
		var sc := _c("sack", col, mono)
		_line(hip - fwd * (w0 - 0.6) + up * 1.4, sk + up * 1.8, _c("cord", col, mono), 0.5)
		_circ(sk + Vector2(0, 0.4), 2.4, sc)
		_poly([sk + up * 1.4 - fwd * 1.2, sk + up * 1.4 + fwd * 1.2, sk + up * 3.0 + fwd * 0.6, sk + up * 3.0 - fwd * 0.6], sc)
		var gc := _c("gold", col, mono)
		_poly([sk + up * 3.0 - fwd * 0.2, sk + up * 3.0 + fwd * 1.8, sk + up * 4.6 + fwd * 2.4, sk + up * 4.6 + fwd * 0.0], gc)
		if not mono:
			_line(sk + up * 4.4 + fwd * 0.4, sk + up * 4.4 + fwd * 2.0, gc.lightened(0.4), 0.4)
			_line(sk - fwd * 1.6, sk + fwd * 0.8 + up * 0.6, sc.darkened(0.2), 0.4)
	elif telekinetic:
		# the long coat buttoned to the throat, its collar standing stiff
		# behind the neck; a sash at the waist
		var cc := _c("coat", col, mono)
		_poly([sh - fwd * (w1 - 0.6) + up * 0.4, sh - fwd * 1.0 + up * 0.8, sh - fwd * 1.4 + up * 3.4, sh - fwd * (w1 + 0.8) + up * 2.8], cc)
		var tr := _c("trim", col, mono)
		_line(sh + fwd * (w1 - 1.2) + up * 0.6, hip + fwd * (w0 - 0.4) + up * 1.0, tr, 0.6)
		for k in 3:
			_circ(sh.lerp(hip, 0.18 + k * 0.24) + fwd * (w0 - 0.9), 0.45, tr)
		_line(hip - fwd * w0 + up * 1.6, hip + fwd * w0 + up * 1.6, _c("sash", col, mono), 1.0)
		var sw3 := sin(t * 2.0) * 0.5
		_line(hip - fwd * (w0 - 0.6) + up * 1.6, hip - fwd * (w0 + 1.4) + Vector2(sw3 - cf * 0.2, 3.2), _c("sash", col, mono), 0.7)


## Heads for the Vandal and the telekinetic.
func _batch10_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	if vandal:
		# long fair hair combed back and twisted up into a knot over the
		# temple, the rest hanging down the neck; a long drooping moustache
		var hc := _c("hair", col, mono)
		_circ(h + Vector2(-1.0, -1.3), 3.0, hc)
		_poly([h + Vector2(-3.0, -1.0), h + Vector2(-4.4 - hf * 0.3, 4.8), h + Vector2(-2.2, 4.2), h + Vector2(-0.8, 0.4)], hc)
		_poly([h + Vector2(-0.6, -3.6), h + Vector2(3.0, -2.4), h + Vector2(1.6, -1.4)], hc)
		_circ(h + Vector2(-2.2, -3.8), 1.5, hc)
		if not mono:
			_line(h + Vector2(-3.2, -3.4), h + Vector2(-1.2, -4.4), hc.darkened(0.25), 0.5)
			_line(h + Vector2(-2.6, -1.6), h + Vector2(0.8, -3.0), hc.lightened(0.2), 0.4)
		_line(h + Vector2(1.8, 1.7), h + Vector2(3.6, 1.5), hc, 0.7)
		_line(h + Vector2(3.4, 1.6), h + Vector2(3.2, 3.8), hc, 0.5)
	elif telekinetic:
		# a shaven head; a glowing mark on the brow, and the eyes burning
		# with a light that trails off behind him
		var gl := _c("glow", col, mono)
		if not mono:
			var ss := _c("skin", col, mono).darkened(0.14)
			_line(h + Vector2(-3.0, -0.6), h + Vector2(-1.4, -3.0), ss, 0.5)
			var pul := 0.7 + 0.3 * sin(t * 4.0)
			draw_circle(_tp(h + Vector2(1.8, -0.6)), 1.8, Color(gl.r, gl.g, gl.b, 0.3 * pul * col.a))
			_line(h + Vector2(1.4, -0.6), h + Vector2(-2.2 - hf * 0.4, -1.4 + sin(t * 5.0) * 0.5), Color(gl.r, gl.g, gl.b, 0.4 * col.a), 0.5)
		_poly([h + Vector2(1.3, -3.6), h + Vector2(2.0, -2.8), h + Vector2(1.3, -2.0), h + Vector2(0.6, -2.8)], gl)


## Clothes over the trunk for the outlaw, the spy, the goblin slinger, the
## highlander and the berserker.
func _batch11_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.0 + bw
	if outlaw:
		# a quiver slung on the back, arrows poking out; its strap across the
		# chest, and a belt with a knife
		var qv := _c("quiver", col, mono)
		var q0 := sh - fwd * (w1 + 0.4) + up * 2.6
		var q1 := hip - fwd * (w0 + 0.8) + up * 2.0
		_line(q0, q1, qv, 2.4)
		var fl := _c("fletch", col, mono)
		for k in 3:
			var ft := q0 + up * (1.6 + k * 0.4) - fwd * (k - 1) * 0.8
			_line(q0 - fwd * (k - 1) * 0.6, ft, _c("grip", col, mono), 0.5)
			_line(ft, ft + up * 0.9 - fwd * 0.3, fl, 0.8)
		_line(sh + fwd * (w1 - 0.6) + up * 0.6, hip - fwd * (w0 - 0.6) + up * 1.6, _c("belt", col, mono), 0.8)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 1.0)
		_line(hip + fwd * (w0 - 0.4) + up * 1.4, hip + fwd * (w0 + 0.6) - up * 1.4, _c("grip", col, mono), 0.8)
	elif spy:
		# a long dark cloak hanging from the shoulders behind him, a sash, and
		# a letter sealed in red wax tucked into it
		var ck := _c("cloak", col, mono)
		var sw := sin(t * 1.8) * 0.8
		if spy_cloak:
			_poly_safe([sh + up * 1.4 + fwd * 0.4, sh - fwd * (w1 + 0.6) + up * 1.0, hip - fwd * (w0 + 2.6 + cf * 0.3) + Vector2(sw, 6.0),
			hip - fwd * (w0 - 0.6) + Vector2(sw * 0.6, 7.4), hip - fwd * 0.6 + up * 3.0], ck)
		_line(hip - fwd * w0 + up * 1.6, hip + fwd * w0 + up * 1.6, _c("sash", col, mono), 1.0)
		var lt := hip + fwd * (w0 - 1.2) + up * 2.4
		_poly([lt - fwd * 1.0 - up * 0.6, lt + fwd * 1.0 - up * 0.6, lt + fwd * 1.0 + up * 1.2, lt - fwd * 1.0 + up * 1.2], _c("paper", col, mono))
		_circ(lt + up * 0.3, 0.45, _c("wax", col, mono))
	elif gobslinger:
		# a string of sling stones over the shoulder, like a bandolier
		var stc := _c("stone", col, mono)
		for k in 5:
			var u := float(k) / 4.0
			_circ((sh - fwd * (w1 - 0.6) + up * 0.6).lerp(hip + fwd * (w0 - 0.4) + up * 1.6, u), 0.6, stc)
	elif highlander:
		# the kilt: a pleated tartan skirt to the knee, a sporran in front, and
		# the plaid thrown over the shoulder and pinned with a brooch
		var kt := _c("tartan", col, mono)
		var kt2 := _c("tartan2", col, mono)
		var sw2 := sin(t * 2.2) * 0.5
		var k0 := hip - fwd * (w0 + 0.4) + up * 1.4
		var k1 := hip + fwd * (w0 + 0.4) + up * 1.4
		var k2 := hip + fwd * (w0 + 1.2) + Vector2(sw2, 5.8)
		var k3 := hip - fwd * (w0 + 1.4) + Vector2(sw2 - cf * 0.2, 5.6)
		_poly_safe([k0, k1, k2, k3], kt)
		if not mono:
			for k in 4:
				var u := (k + 0.5) / 4.0
				_line(k0.lerp(k1, u), k3.lerp(k2, u), kt2, 0.5)
			_line(k0.lerp(k3, 0.5), k1.lerp(k2, 0.5), kt2.lightened(0.3), 0.4)
		_line(k0, k1, _c("belt", col, mono), 1.0)
		var sp := hip + fwd * 0.8 + Vector2(0, 1.6)
		_poly([sp - fwd * 1.1, sp + fwd * 1.1, sp + fwd * 0.8 + up * -2.4, sp - fwd * 0.8 + up * -2.4], _c("fur", col, mono))
		if not mono:
			_line(sp - up * -0.6 - fwd * 0.4, sp + up * -2.0 - fwd * 0.4, _c("gold", col, mono), 0.4)
		_poly_safe([sh + fwd * (w1 - 0.8) + up * 0.6, sh - fwd * (w1 + 0.4) + up * 0.8, hip - fwd * (w0 + 0.6) + up * 2.6,
			sh.lerp(hip, 0.6) - fwd * 0.6], kt)
		if not mono:
			_line(sh + fwd * (w1 - 0.8) + up * 0.6, hip - fwd * (w0 + 0.2) + up * 2.8, kt2, 0.5)
		_circ(sh + fwd * (w1 - 1.0) + up * 0.4, 0.8, _c("gold", col, mono))
	elif berserker:
		# the bear's pelt hangs from the head down the back; blue war paint
		# daubed across the bare chest; a broad belt
		var pl := _c("pelt", col, mono)
		var sw3 := sin(t * 2.0) * 0.6
		_poly_safe([sh + up * 3.4 - fwd * 0.4, sh - fwd * (w1 + 1.2) + up * 1.6, hip - fwd * (w0 + 1.8) + Vector2(sw3 - cf * 0.3, 2.6),
			hip - fwd * (w0 - 0.2) + Vector2(sw3, 3.6), sh.lerp(hip, 0.4) - fwd * 1.0], pl)
		if not mono:
			for k in 3:
				var q := sh.lerp(hip, 0.3 + k * 0.25) - fwd * (w1 + 0.8 + k * 0.3)
				_line(q, q - fwd * 0.8 + Vector2(sw3 * 0.4, 1.4), pl.darkened(0.25), 0.5)
			var wp := _c("paint", col, mono)
			for k in 3:
				var pc := sh.lerp(hip, 0.25 + k * 0.18) + fwd * (0.2 + bw * 0.2)
				_line(pc - fwd * 1.2, pc + fwd * (1.6 + bw * 0.4) + up * 0.6, wp, 0.6)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 1.4)
		_circ(hip + fwd * 1.0 + up * 1.4, 0.8, _c("gold", col, mono))


## Heads for the outlaw, the spy, the highlander and the berserker.
func _batch11_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	if outlaw:
		# a green hood with a long trailing tail and a red feather tucked in;
		# a dark kerchief over the nose and mouth
		var hd := _c("hood", col, mono)
		_poly([h + Vector2(-2.0, -3.4), h + Vector2(-9.0 - hf * 0.6, 1.0 + sin(t * 4.0) * 0.6), h + Vector2(-7.6 - hf * 0.4, 2.4), h + Vector2(-3.4, 0.6)], hd)
		_circ(h + Vector2(-0.6, -0.8), 3.8, hd)
		_poly([h + Vector2(0.6, -3.8), h + Vector2(3.8, -2.2), h + Vector2(3.6, -0.6), h + Vector2(1.2, -1.4)], hd)
		_circ(h + Vector2(1.6, -0.2), 1.8, _c("skin", col, mono))
		_poly([h + Vector2(-0.6, 0.4), h + Vector2(3.8, 0.2), h + Vector2(3.4, 3.0), h + Vector2(-0.2, 3.4)], _c("mask", col, mono))
		var fe := _c("feather", col, mono)
		_line(h + Vector2(-2.4, -3.2), h + Vector2(-6.6 - hf * 0.3, -7.0 + sin(t * 3.0) * 0.4), fe, 1.0)
		if not mono:
			_line(h + Vector2(-3.4, -4.2), h + Vector2(-6.0 - hf * 0.3, -6.6 + sin(t * 3.0) * 0.4), fe.lightened(0.3), 0.4)
	elif spy:
		# a wide-brimmed hat pulled down low over the eyes, the cloak's collar
		# turned up over the mouth: only a glint of an eye in between
		var ht := _c("hat", col, mono)
		_circ(h + Vector2(-0.6, -0.6), 3.4, _c("hair", col, mono))
		_poly([h + Vector2(-3.2, 1.4), h + Vector2(3.8, 1.0), h + Vector2(3.6, 4.0), h + Vector2(-3.6, 4.4), h + Vector2(-4.4, 2.0)], _c("cloak", col, mono))
		_poly([h + Vector2(-6.6 - hf * 0.2, -1.4), h + Vector2(6.0, -1.8), h + Vector2(5.6, -0.6), h + Vector2(-6.2 - hf * 0.2, -0.2)], ht)
		_poly([h + Vector2(-3.0, -1.6), h + Vector2(2.6, -1.8), h + Vector2(2.0, -4.8), h + Vector2(-2.6, -4.6)], ht)
		_line(h + Vector2(-2.8, -2.2), h + Vector2(2.4, -2.4), _c("band", col, mono), 0.7)
	elif highlander:
		# wild red hair and a full beard under a blue bonnet, a feather in it
		var hc := _c("hair", col, mono)
		_circ(h + Vector2(-1.2, -0.8), 3.0, hc)
		_poly([h + Vector2(-3.0, -0.4), h + Vector2(-5.2 - hf * 0.3, 2.8), h + Vector2(-2.4, 2.6)], hc)
		_poly([h + Vector2(0.0, 0.8), h + Vector2(3.8, 0.8), h + Vector2(3.4, 4.0), h + Vector2(1.4, 5.4), h + Vector2(-0.4, 3.4)], hc)
		var bn := _c("bonnet", col, mono)
		_poly([h + Vector2(-3.6, -1.8), h + Vector2(3.2, -2.4), h + Vector2(2.6, -4.2), h + Vector2(-1.0, -5.0), h + Vector2(-4.0, -3.6)], bn)
		_line(h + Vector2(-3.6, -1.9), h + Vector2(3.2, -2.5), _c("tartan", col, mono), 0.7)
		_circ(h + Vector2(-0.4, -5.0), 0.7, _c("tartan", col, mono))
		_line(h + Vector2(-3.4, -3.0), h + Vector2(-6.4 - hf * 0.3, -6.4), _c("feather", col, mono), 0.7)
	elif berserker:
		# the bear's head worn over his own like a hood: ears, a snout over
		# the brow, its teeth over his forehead; his wild beard below
		var pl := _c("pelt", col, mono)
		var bd := _c("hair", col, mono)
		_poly([h + Vector2(0.0, 1.0), h + Vector2(3.6, 1.2), h + Vector2(3.0, 4.4), h + Vector2(1.0, 5.8), h + Vector2(-0.6, 3.6)], bd)
		_circ(h + Vector2(-0.8, -1.6), 3.6, pl)
		_poly([h + Vector2(0.4, -4.6), h + Vector2(4.4, -3.2), h + Vector2(5.2, -1.8), h + Vector2(1.6, -1.6)], pl)
		_circ(h + Vector2(5.0, -2.2), 0.7, Color(0.1, 0.07, 0.06, col.a) if not mono else col)
		_circ(h + Vector2(-2.6, -4.6), 1.1, pl)
		if not mono:
			for k in 3:
				_poly([h + Vector2(1.6 + k * 1.1, -1.7), h + Vector2(2.2 + k * 1.1, -1.7), h + Vector2(1.9 + k * 1.1, -0.9)], Color(0.96, 0.92, 0.82, col.a))
			_line(h + Vector2(0.8, -0.2), h + Vector2(3.0, 0.0), _c("paint", col, mono), 0.6)


## The highlander's claymore: a long straight blade, a cross guard whose
## arms slope forward to quatrefoil tips, and a long two-hand grip.
func _claymore(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 20.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 20.0, ec, 2.2)
	_line(hand - sw_d * 5.0, hand + sw_d * 0.6, _c("grip", col, mono), 1.7)
	_circ(hand - sw_d * 5.4, 0.9, _c("gold", col, mono))
	_line(hand + sw_d * 1.0, hand + sw_d * 19.0, _c("blade", col, mono), 2.0)
	_poly([hand + sw_d * 19.0 + perp * 1.0, hand + sw_d * 21.0, hand + sw_d * 19.0 - perp * 1.0], _c("blade", col, mono))
	if not mono:
		_line(hand + sw_d * 1.6 + perp * 0.4, hand + sw_d * 18.0 + perp * 0.4, _c("blade_hi", col, mono), 0.5)
	var g := _c("gold", col, mono)
	var gc := hand + sw_d * 1.0
	_line(gc + perp * 3.6 + sw_d * 1.4, gc - perp * 3.6 + sw_d * 1.4, g, 1.0)
	_line(gc, gc + sw_d * 1.4, g, 1.0)
	for s in [-1.0, 1.0]:
		_circ(gc + perp * 3.8 * s + sw_d * 1.6, 0.7, g)
	_tip = _tp(hand + sw_d * 20.0)


## The magitek engineer's clothes: a scorched leather work apron on a neck
## strap, a tool belt with a wrench hanging from it, and the brass core
## pack on the back: riveted, a crystal glowing in its window (brighter with
## pose key "charge", 0..1), two stacks on top breathing out steam.
func _magitek_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, p: Dictionary, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.0 + bw
	var ch := clampf(float(p.get("charge", 0.0)), 0.0, 1.0)
	# the pack, its straps over the shoulders
	var pc := sh.lerp(hip, 0.35) - fwd * (w1 + 2.0)
	var br := _c("brass", col, mono)
	_line(sh + fwd * (w1 - 1.0) + up * 0.4, pc + up * 2.4 + fwd * 1.6, _c("belt", col, mono), 0.8)
	_poly([pc - fwd * 1.9 + up * 3.8, pc + fwd * 1.9 + up * 3.8, pc + fwd * 1.9 - up * 3.6, pc - fwd * 1.9 - up * 3.6], br)
	var ir := _c("iron", col, mono)
	for s in [-1.0, 1.0]:
		_line(pc + up * 3.8 + fwd * 1.0 * s, pc + up * 6.2 + fwd * 1.0 * s, ir, 0.9)
	var cr := pc + up * 0.4
	var cc := _c("crystal", col, mono)
	if not mono:
		_line(pc - fwd * 1.9 + up * 3.8, pc + fwd * 1.9 + up * 3.8, br.lightened(0.3), 0.5)
		_line(pc - fwd * 1.9 - up * 3.6, pc + fwd * 1.9 - up * 3.6, br.darkened(0.3), 0.6)
		for v in [up * 3.0 - fwd * 1.3, up * 3.0 + fwd * 1.3, -up * 2.8 - fwd * 1.3, -up * 2.8 + fwd * 1.3]:
			_circ(pc + v, 0.3, br.darkened(0.4))
		var g := _c("glow", col, mono)
		var pul := 0.6 + 0.4 * sin(t * 3.0)
		draw_circle(_tp(cr), 2.0 + ch * 1.8, Color(g.r, g.g, g.b, (0.2 * pul + 0.25 * ch) * col.a))
		# steam drifting off the stacks; thicker when the core is charged
		for k in 2:
			var ph := fmod(t * (0.7 + ch * 1.5) + k * 0.5, 1.0)
			var sp := pc + up * (6.6 + ph * 5.0) + fwd * ((k * 2.0 - 1.0) * 1.0 - ph * 2.0)
			draw_circle(_tp(sp), 0.6 + ph * (1.4 + ch), Color(0.9, 0.9, 0.92, (1.0 - ph) * (0.35 + ch * 0.3) * col.a))
	_poly([cr + up * 1.8, cr + fwd * 1.0, cr - up * 1.8, cr - fwd * 1.0], cc)
	if not mono:
		_line(cr + up * 1.0 - fwd * 0.3, cr - fwd * 0.5, cc.lightened(0.5), 0.4)
	# the apron, from the chest to the thigh, on a strap round the neck
	var ap := _c("apron", col, mono)
	var a0 := sh.lerp(hip, 0.2) - fwd * (w0 - 1.0)
	var a1 := sh.lerp(hip, 0.2) + fwd * (w1 - 0.2)
	var a2 := hip + fwd * (w0 + 0.9) - up * 5.2
	var a3 := hip - fwd * (w0 - 1.2) - up * 5.6
	_line(a1, sh + up * 1.4 + fwd * 0.2, ap.darkened(0.2) if not mono else ap, 0.5)
	_poly_safe([a0, a1, a2, a3], ap)
	if not mono:
		_line(a1.lerp(a2, 0.15), a1.lerp(a2, 0.85), ap.lightened(0.15), 0.4)
		# a scorch mark and a patch pocket
		_circ(a1.lerp(a3, 0.62), 0.9, ap.darkened(0.35))
		var pk := hip + fwd * (w0 - 0.6) - up * 2.4
		_line(pk - fwd * 1.0, pk + fwd * 0.6, ap.darkened(0.25), 0.4)
	# the tool belt, a brass buckle and a wrench hanging
	var bl := hip + up * 1.4
	_line(bl - fwd * w0, bl + fwd * w0, _c("belt", col, mono), 1.1)
	_circ(bl + fwd * 0.6, 0.6, br)
	var wr := bl - fwd * (w0 - 0.4)
	_line(wr, wr - up * 3.4 - fwd * 0.4, ir, 0.7)
	_poly([wr - up * 3.4 - fwd * 1.2, wr - up * 3.4 + fwd * 0.4, wr - up * 4.6 + fwd * 0.2, wr - up * 4.2 - fwd * 0.4, wr - up * 4.6 - fwd * 1.0], ir)


## The magitek engineer's head: short scruffy hair under a leather flying
## cap with flaps, a smudge of soot on the cheek; brass goggles up on the
## brow, or down over the eyes with pose key "goggles".
func _magitek_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	_circ(h + Vector2(-1.2, -0.8), 2.9, hc)
	_poly([h + Vector2(-3.0, -0.6), h + Vector2(-4.4 - hf * 0.2, 1.6), h + Vector2(-2.2, 1.2)], hc)
	_poly([h + Vector2(1.2, -2.8), h + Vector2(3.4, -1.6), h + Vector2(1.6, -1.6)], hc)
	var cp := _c("cap", col, mono)
	_poly([h + Vector2(-3.6, -1.6), h + Vector2(2.6, -2.6), h + Vector2(2.0, -4.6), h + Vector2(-1.2, -5.2), h + Vector2(-3.8, -3.6)], cp)
	_poly([h + Vector2(-1.6, -2.0), h + Vector2(0.2, -2.0), h + Vector2(0.0, 1.8), h + Vector2(-1.4, 2.2)], cp)
	if not mono:
		_line(h + Vector2(-3.4, -3.8), h + Vector2(1.6, -4.6), cp.lightened(0.2), 0.4)
		_line(h + Vector2(2.0, 1.2), h + Vector2(3.0, 1.0), _c("skin", col, mono).darkened(0.35), 0.5)
	var br := _c("brass", col, mono)
	var ln := _c("lens", col, mono)
	if p.get("goggles", false):
		# pulled down: the strap round the head, two round lenses over the eyes
		_line(h + Vector2(-3.6, -1.2), h + Vector2(1.0, -0.8), _c("belt", col, mono), 0.9)
		for e in [Vector2(2.2, -0.6), Vector2(0.2, -0.7)]:
			_circ(h + e, 1.3, br)
			_circ(h + e, 0.85, ln)
		if not mono:
			_circ(h + Vector2(2.5, -0.9), 0.3, Color(1, 1, 1, 0.9 * col.a))
	else:
		# pushed up on the cap's brow
		_line(h + Vector2(-3.6, -2.4), h + Vector2(0.6, -3.2), _c("belt", col, mono), 0.8)
		for e in [Vector2(1.6, -3.4), Vector2(-0.4, -3.6)]:
			_circ(h + e, 1.1, br)
			_circ(h + e, 0.7, ln)
		if not mono:
			_circ(h + Vector2(1.8, -3.6), 0.25, Color(1, 1, 1, 0.8 * col.a))


## The magitek hand cannon, held out along the arm (`ad`): a riveted brass
## breech with a crystal set on top, a barrel wound with two coils and a
## flared muzzle; a hose loops back to the core pack at `pack`. Open (casting)
## or with pose key "charge" the crystal and coils light up.
func _magitek_cannon(hand: Vector2, ad: Vector2, pack: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var pp := Vector2(-ad.y, ad.x)
	if pp.y < 0.0:
		pp = -pp  # `pp` always points down, so the crystal sits on top and the grip hangs below
	var ch := clampf(float(p.get("charge", 0.0)) + (0.35 if p.get("open", false) else 0.0), 0.0, 1.0)
	var br := _c("brass", col, mono)
	var ir := _c("iron", col, mono)
	var g := _c("glow", col, mono)
	# the hose from the pack, sagging
	var h0 := pack
	var h1 := hand - ad * 2.6
	var hs := _c("hose", col, mono)
	var prev := h0
	for k in range(1, 7):
		var f := k / 6.0
		var q := h0.lerp(h1, f) + Vector2(0, sin(f * PI) * 3.2)
		_line(prev, q, hs, 0.8)
		prev = q
	# grip, breech and barrel
	_line(hand, hand + pp * 2.2 - ad * 0.6, _c("grip", col, mono), 1.0)
	_line(hand - ad * 2.6, hand + ad * 3.0, br, 2.6)
	_line(hand + ad * 3.0, hand + ad * 10.4, ir, 1.5)
	if not mono:
		_line(hand - ad * 2.4 - pp * 0.8, hand + ad * 2.8 - pp * 0.8, br.lightened(0.35), 0.5)
		_circ(hand - ad * 1.6 + pp * 0.6, 0.3, br.darkened(0.4))
		_circ(hand + ad * 2.0 + pp * 0.6, 0.3, br.darkened(0.4))
	for k in 2:
		var cq := hand + ad * (5.0 + k * 2.4)
		var cl := br.lerp(g, ch) if not mono else br
		_line(cq - pp * 1.4, cq + pp * 1.4, cl, 1.1)
	_line(hand + ad * 10.0 - pp * 1.3, hand + ad * 10.0 + pp * 1.3, br, 1.2)
	var mz := hand + ad * 10.8
	# the crystal in its housing on top of the breech
	var cr := hand + ad * 0.4 - pp * 2.0
	if not mono and ch > 0.0:
		draw_circle(_tp(cr), 2.0 + ch * 3.0, Color(g.r, g.g, g.b, 0.35 * ch * col.a))
		draw_circle(_tp(mz), 1.0 + ch * 2.4, Color(g.r, g.g, g.b, 0.45 * ch * col.a))
	_poly([cr - pp * 1.4, cr + ad * 1.0, cr + pp * 0.6, cr - ad * 1.0], _c("crystal", col, mono))
	if not mono:
		_line(cr - pp * 0.8 - ad * 0.3, cr - ad * 0.6, Color(1, 1, 1, 0.7 * col.a), 0.4)
	_circ(hand, 1.0, _c("glove", col, mono))
	_tip = _tp(mz)


## The magitek golem's body: an iron trunk broad at the shoulders, bolted
## together in riveted bands, a brass pauldron, a crystal core glowing in a
## porthole in the chest with a pipe running back from it, and a smokestack
## on the back breathing out smoke.
func _mgolem_body(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, col: Color, mono: bool) -> void:
	var ic := _c("tunic", col, mono)
	var id := _c("stone2", col, mono)
	var br := _c("brass", col, mono)
	# the smokestack, behind the shoulders
	var sk0 := sh - fwd * (2.6 + bw * 0.6) + up * 0.6
	var sk1 := sk0 + up * 6.4 - fwd * 0.8
	_line(sk0, sk1, id, 2.0)
	_line(sk1 - fwd * 1.4, sk1 + fwd * 1.4, br, 1.2)
	if not mono:
		for k in 3:
			var ph := fmod(t * 0.6 + k / 3.0, 1.0)
			var sp := sk1 + up * (1.4 + ph * 7.0) - fwd * (ph * 4.0) + Vector2(sin(t * 2.0 + k) * 0.6, 0)
			draw_circle(_tp(sp), 0.8 + ph * 1.8, Color(0.32, 0.32, 0.34, (1.0 - ph) * 0.55 * col.a))
	_poly_safe([hip - fwd * (3.0 + bw * 0.6), hip + fwd * (3.0 + bw * 0.6), sh + fwd * (4.0 + bw), sh + up * 1.4 + fwd * (2.0 + bw),
		sh + up * 1.4 - fwd * (3.0 + bw), sh - fwd * (4.0 + bw)], ic)
	# the brass pauldron
	_circ(sh - fwd * (2.6 + bw * 0.6) + up * 0.6, 3.0 + bw * 0.3, br)
	if not mono:
		_circ(sh - fwd * (2.6 + bw * 0.6) + up * 1.2, 1.8 + bw * 0.2, br.lightened(0.25))
	if mono:
		return
	# riveted plate seams
	for i in 2:
		var u := 0.3 + i * 0.36
		var a := hip.lerp(sh, u) - fwd * (3.0 + bw * 0.7)
		var b := hip.lerp(sh, u) + fwd * (3.2 + bw * 0.8)
		_line(a, b, id, 0.6)
		for k in 4:
			_circ(a.lerp(b, (k + 0.5) / 4.0) + up * 0.6, 0.35, ic.lightened(0.3))
	_line(sh + up * 1.4 - fwd * (3.0 + bw), sh + up * 1.4 + fwd * (2.0 + bw), ic.lightened(0.2), 0.6)
	# the core in its porthole, piped back to the stack
	var gl := _c("glow", col, mono)
	var rc := hip.lerp(sh, 0.55) + fwd * (1.2 + bw * 0.4)
	var pulse := 0.5 + 0.5 * sin(t * 3.4)
	_line(rc - fwd * 1.6, sk0 + up * 0.4, br.darkened(0.15), 0.8)
	draw_circle(_tp(rc), 2.6 + pulse * 0.8, Color(gl.r, gl.g, gl.b, (0.22 + 0.14 * pulse) * col.a))
	_circ(rc, 1.9, br)
	_circ(rc, 1.3, id.darkened(0.3))
	var cc := _c("crystal", col, mono)
	_poly([rc + up * 1.1, rc + fwd * 0.7, rc - up * 1.1, rc - fwd * 0.7], cc)
	_line(rc + up * 0.6 - fwd * 0.2, rc - fwd * 0.4, cc.lightened(0.5), 0.3)


## The magitek golem's head: a riveted iron dome sunk between the shoulders,
## a brass brow band, one round eye glowing in a visor, and a grille for a
## mouth; a stub of antenna on top.
func _mgolem_head(h: Vector2, col: Color, mono: bool) -> void:
	var ic := _c("skin", col, mono)
	var id := _c("stone2", col, mono)
	var br := _c("brass", col, mono)
	_line(h + Vector2(-0.6, -4.2), h + Vector2(-1.2, -6.6), id, 0.6)
	_circ(h + Vector2(-1.2, -6.8), 0.6, _c("glow", col, mono))
	_poly([h + Vector2(-3.6, 3.2), h + Vector2(-3.8, -1.6), h + Vector2(-2.0, -4.0), h + Vector2(1.6, -4.4), h + Vector2(3.8, -2.4),
		h + Vector2(4.2, 3.0)], ic)
	_line(h + Vector2(-3.8, -1.6), h + Vector2(4.0, -1.8), br, 1.0)
	_poly([h + Vector2(0.4, -1.2), h + Vector2(4.4, -1.2), h + Vector2(4.4, 1.0), h + Vector2(0.6, 1.0)], id)
	if not mono:
		var gl := _c("glow", col, mono)
		var pul := 0.7 + 0.3 * sin(t * 4.0)
		draw_circle(_tp(h + Vector2(2.6, -0.1)), 2.2, Color(gl.r, gl.g, gl.b, 0.3 * pul * col.a))
		_circ(h + Vector2(2.6, -0.1), 0.9, gl)
		_circ(h + Vector2(2.4, -0.4), 0.3, Color(1, 1, 1, 0.8 * col.a))
		for k in 3:
			_line(h + Vector2(1.4 + k * 1.0, 1.8), h + Vector2(1.4 + k * 1.0, 2.8), id, 0.4)
		_circ(h + Vector2(-2.6, 0.6), 0.35, ic.lightened(0.3))
		_circ(h + Vector2(-2.6, 2.2), 0.35, ic.lightened(0.3))
		_line(h + Vector2(-2.0, -3.6), h + Vector2(1.4, -4.0), ic.lightened(0.25), 0.5)


## A magitek golem's fist: an iron block with a brass knuckle band and
## three rivets for knuckles.
func _piston_fist(h: Vector2, col: Color, mono: bool, back: bool) -> void:
	var c := _c("skin", col, mono)
	if back and not mono:
		c = c.darkened(0.18)
	_poly([h + Vector2(-2.6, -2.4), h + Vector2(2.8, -2.6), h + Vector2(3.0, 2.4), h + Vector2(-2.4, 2.8)], c)
	var br := _c("brass", col, mono)
	if back and not mono:
		br = br.darkened(0.18)
	_line(h + Vector2(-2.5, -0.9), h + Vector2(-2.3, 1.3), br, 1.2)
	if not mono:
		for k in 3:
			_circ(h + Vector2(2.2, -1.6 + k * 1.6), 0.4, c.lightened(0.3))


## The wrist socket left when the golem fires its fist off: a brass collar
## with the core's light inside.
func _mg_socket(h: Vector2, col: Color, mono: bool) -> void:
	_circ(h, 1.6, _c("brass", col, mono))
	_circ(h, 0.9, _c("glow", col, mono))
	if not mono:
		var gl := _c("glow", col, mono)
		draw_circle(_tp(h), 2.6, Color(gl.r, gl.g, gl.b, 0.3 * col.a))


## Clothes over the trunk for the khan, the centurion and the jitte officer.
func _batch13_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.0 + bw
	if khan:
		# a brocade robe lapped over to the side, its edge trimmed in gold,
		# its skirts over the thighs; a broad sash, and a quiver at the hip
		var rb := _c("coat", col, mono)
		var tr := _c("trim", col, mono)
		var sw := sin(t * 2.2) * 0.4
		_poly_safe([hip - fwd * (w0 + 0.4) + up * 1.4, hip + fwd * (w0 + 0.6) + up * 1.4, hip + fwd * (w0 + 2.6) + Vector2(sw, 4.6),
			hip - fwd * (w0 + 1.6) + Vector2(sw - cf * 0.2, 4.0)], rb)
		_line(sh + fwd * 0.2 + up * 0.6, hip + fwd * (w0 - 0.2) + up * 1.6, tr, 0.9)
		_line(hip + fwd * (w0 - 0.2) + up * 1.4, hip + fwd * (w0 + 2.4) + Vector2(sw, 4.4), tr, 0.7)
		if not mono:
			_line(hip - fwd * (w0 + 1.4) + Vector2(sw - cf * 0.2, 3.8), hip + fwd * (w0 + 2.4) + Vector2(sw, 4.4), tr, 0.5)
			for k in 2:
				_circ(sh.lerp(hip, 0.3 + k * 0.3) - fwd * (0.8 + k * 0.4), 0.45, tr)
		_line(hip - fwd * w0 + up * 1.6, hip + fwd * w0 + up * 1.6, _c("sash", col, mono), 1.8)
		_line(hip - fwd * 1.2 + up * 1.2, hip - fwd * (2.2 + cf * 0.3) - up * 3.2, _c("sash", col, mono), 0.9)
		var qv := _c("quiver", col, mono)
		var q0 := hip - fwd * (w0 + 0.6) + up * 2.4
		var q1 := q0 - up * 5.4 + fwd * 1.6
		_line(q0, q1, qv, 2.0)
		if not mono:
			_line(q0 + fwd * 0.4, q1 + fwd * 0.4, tr, 0.4)
			for k in 3:
				var ft := q0 + up * (1.0 + k * 0.3) - fwd * (k - 1) * 0.7
				_line(q0 - fwd * (k - 1) * 0.5, ft, _c("grip", col, mono), 0.4)
				_line(ft, ft + up * 0.8 - fwd * 0.3, _c("fletch", col, mono), 0.7)
	elif centurion:
		# mail over the tunic, a harness of phalerae (decorations for valour)
		# across the chest, a belt with a studded apron of straps hanging
		var ml := _c("mail", col, mono)
		_poly([hip - fwd * (w0 - 0.2) + up * 0.8, hip + fwd * (w0 + 0.2) + up * 0.8, sh + fwd * (w1 + 0.1), sh + up * 0.6 + fwd * 0.4,
			sh - fwd * (w1 - 0.1)], ml)
		if not mono:
			for k in 4:
				var u := 0.2 + k * 0.2
				_line(hip.lerp(sh, u) - fwd * (w0 - 0.4), hip.lerp(sh, u) + fwd * (w0 + 0.2), ml.darkened(0.2), 0.4)
			_line(sh - fwd * (w1 - 0.4) + up * 0.2, sh + fwd * (w1 - 0.2) + up * 0.2, ml.lightened(0.25), 0.6)
		var hn := _c("belt", col, mono)
		var g := _c("gold", col, mono)
		var c0 := hip.lerp(sh, 0.72) + fwd * 0.6
		_line(c0 - fwd * (w1 - 0.6), c0 + fwd * (w1 - 0.4), hn, 0.6)
		_line(c0 - fwd * 0.4, c0 - fwd * 0.4 - up * 3.2, hn, 0.6)
		for v in [Vector2(-1.4, 0.0), Vector2(1.4, 0.0), Vector2(0.0, 1.6), Vector2(-1.4, 3.0), Vector2(1.4, 3.0)]:
			var pq: Vector2 = c0 + fwd * v.x - up * v.y
			_circ(pq, 0.75, g)
			if not mono:
				_circ(pq - fwd * 0.2 + up * 0.2, 0.3, g.lightened(0.5))
		var bl := hip + up * 1.2
		_line(bl - fwd * w0, bl + fwd * (w0 + 0.2), hn, 1.2)
		for k in 4:
			var aq := bl + fwd * (0.4 + k * 0.7) - up * 0.4
			_line(aq, aq - up * 4.4 + Vector2(-cf * 0.15, 0), hn, 0.6)
			if not mono:
				_circ(aq - up * 1.6, 0.3, g)
				_circ(aq - up * 3.2, 0.3, g)
	elif jitte:
		# a black haori jacket over the kimono, its front open; white tasuki
		# cords crossed over the chest to tie back the sleeves; a coil of
		# binding rope hung at the hip
		var hr := _c("haori", col, mono)
		var sw := sin(t * 2.0) * 0.4
		_poly_safe([sh - fwd * (w1 + 0.2) + up * 0.6, sh - fwd * 0.2 + up * 1.0, hip - fwd * 0.4 + up * 0.8,
			hip - fwd * (w0 + 0.8) + Vector2(sw - cf * 0.3, 4.4), hip - fwd * (w0 + 1.4) + Vector2(sw - cf * 0.2, 1.0)], hr)
		_line(sh + fwd * (w1 - 0.6) + up * 0.6, hip + fwd * (w0 + 0.2) + Vector2(sw, 3.8), hr, 0.9)
		var ts := _c("tasuki", col, mono)
		_line(sh + fwd * (w1 - 0.8) + up * 0.4, hip - fwd * (w0 - 0.8) + up * 2.2, ts, 0.6)
		_line(sh - fwd * (w1 - 0.6) + up * 0.4, hip + fwd * (w0 - 0.8) + up * 2.2, ts, 0.6)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 1.4)
		var rp := _c("rope", col, mono)
		var rc := hip - fwd * (w0 - 0.4) - up * 0.6
		_circ(rc, 1.4, rp)
		if not mono:
			_circ(rc, 0.7, rp.darkened(0.3))
			_line(rc + up * 1.2, rc - up * 2.6 + Vector2(sw, 0), rp, 0.5)


## Heads for the khan, the centurion and the jitte officer.
func _batch13_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	if khan:
		# a long drooping moustache and a tuft of beard; a silk hat with a fur
		# brim turned up all round, a gold knob and a red tassel on the crown
		var hc := _c("hair", col, mono)
		_circ(h + Vector2(-1.4, -0.4), 2.6, hc)
		_line(h + Vector2(-2.4, 0.6), h + Vector2(-3.4 - hf * 0.2, 4.2), hc, 0.9)  # a braid behind the ear
		_line(h + Vector2(1.8, 1.6), h + Vector2(3.6, 1.4), hc, 0.6)
		_line(h + Vector2(3.4, 1.5), h + Vector2(3.6, 3.8), hc, 0.5)
		_line(h + Vector2(1.6, 1.6), h + Vector2(1.4, 3.6), hc, 0.5)
		_poly([h + Vector2(1.8, 2.6), h + Vector2(2.8, 2.6), h + Vector2(2.4, 4.0)], hc)
		var ht := _c("hat", col, mono)
		_poly([h + Vector2(-3.0, -2.0), h + Vector2(2.6, -2.4), h + Vector2(1.8, -5.6), h + Vector2(-0.4, -6.6), h + Vector2(-2.6, -5.4)], ht)
		_circ(h + Vector2(-0.4, -6.8), 0.7, _c("gold", col, mono))
		var ts := _c("tassel", col, mono)
		var tw := sin(t * 3.0) * 0.6
		_line(h + Vector2(-0.4, -6.4), h + Vector2(-3.2 - hf * 0.3 + tw, -5.0), ts, 1.0)
		_line(h + Vector2(-0.4, -6.4), h + Vector2(-2.6 - hf * 0.3 + tw, -3.8), ts, 0.8)
		var fr := _c("fur", col, mono)
		_poly([h + Vector2(-4.2, -0.8), h + Vector2(3.6, -1.6), h + Vector2(3.8, -3.4), h + Vector2(-3.8, -3.2)], fr)
		if not mono:
			for k in 4:
				_line(h + Vector2(-3.2 + k * 2.0, -1.0), h + Vector2(-3.0 + k * 2.0, -3.1), fr.darkened(0.2), 0.4)
	elif centurion:
		# the galea: a bowl helm with a brow ridge, a neck guard behind and a
		# hinged cheek guard; the crest runs ear to ear, so side-on it shows
		# as a tall, narrow fan of red bristles
		var hm := _c("helm", col, mono)
		var cr := _c("crest", col, mono)
		var cw := sin(t * 4.0) * 0.3
		_poly([h + Vector2(-1.6, -3.6), h + Vector2(-2.4, -9.6 + cw), h + Vector2(0.6, -10.2 + cw), h + Vector2(1.6, -3.8)], cr)
		if not mono:
			for k in 3:
				_line(h + Vector2(-1.2 + k * 1.0, -4.0), h + Vector2(-1.8 + k * 1.1, -9.4 + cw), cr.darkened(0.25), 0.4)
		_poly([h + Vector2(-3.6, -0.6), h + Vector2(-3.4, -3.0), h + Vector2(-1.0, -4.6), h + Vector2(2.0, -4.0), h + Vector2(3.6, -1.6),
			h + Vector2(-0.6, -1.4)], hm)
		_poly([h + Vector2(-3.6, -1.2), h + Vector2(-6.2 - hf * 0.2, 0.6), h + Vector2(-5.6 - hf * 0.2, 1.4), h + Vector2(-3.0, 0.6)], hm)
		_poly([h + Vector2(-0.2, -1.4), h + Vector2(1.6, -1.2), h + Vector2(1.4, 2.6), h + Vector2(0.0, 3.0)], hm)
		_line(h + Vector2(0.6, -2.0), h + Vector2(4.0, -2.2), _c("gold", col, mono), 0.8)
		if not mono:
			_line(h + Vector2(-2.6, -3.0), h + Vector2(0.8, -4.0), hm.lightened(0.35), 0.5)
			_circ(h + Vector2(0.7, 0.4), 0.3, _c("gold", col, mono))
	elif jitte:
		# the crown shaven, the topknot folded forward over it; a white
		# headband knotted at the back, its ends fluttering; stubble
		var hc := _c("hair", col, mono)
		_circ(h + Vector2(-1.4, -0.4), 2.6, hc)
		if not mono:
			_circ(h + Vector2(0.2, -2.0), 1.8, _c("skin", col, mono).darkened(0.08))
		_line(h + Vector2(-1.8, -3.0), h + Vector2(1.2, -4.4), hc, 1.3)
		_circ(h + Vector2(-1.6, -3.2), 0.7, hc)
		var bd := _c("band", col, mono)
		_line(h + Vector2(-3.4, -1.8), h + Vector2(3.0, -2.6), bd, 0.9)
		_line(h + Vector2(-3.2, -1.6), h + Vector2(-6.4 - hf, -0.6 + sin(t * 6.0) * 0.8), bd, 0.8)
		_line(h + Vector2(-3.2, -1.4), h + Vector2(-5.6 - hf, 1.2 + sin(t * 6.0 + 1.0) * 0.8), bd, 0.7)
		if not mono:
			_line(h + Vector2(1.0, 2.4), h + Vector2(3.0, 2.0), _c("skin", col, mono).darkened(0.25), 0.6)


## The scutum: a tall curved shield, red, with a gold border, gold wings and
## thunderbolts round a bronze boss; it covers him from chin to knee.
func _scutum(bh: Vector2, fwd: Vector2, up: Vector2, col: Color, mono: bool) -> void:
	var c := bh + fwd * 1.0 + Vector2(0, 1.0)
	var hw := 4.4
	var hh := 8.0
	var g := _c("gold", col, mono)
	_poly([c + Vector2(-hw - 0.6, -hh - 0.4), c + Vector2(hw + 0.6, -hh - 0.6), c + Vector2(hw + 0.8, hh + 0.4), c + Vector2(-hw - 0.4, hh + 0.6)], g)
	var sc := _c("shield", col, mono)
	_poly([c + Vector2(-hw, -hh), c + Vector2(hw, -hh - 0.2), c + Vector2(hw + 0.2, hh), c + Vector2(-hw + 0.2, hh + 0.2)], sc)
	if not mono:
		# the curve: the far edge in shade, a highlight down the near one
		_line(c + Vector2(-hw + 0.6, -hh + 0.4), c + Vector2(-hw + 0.8, hh - 0.2), sc.darkened(0.3), 0.9)
		_line(c + Vector2(hw - 0.8, -hh + 0.4), c + Vector2(hw - 0.6, hh - 0.2), sc.lightened(0.2), 0.6)
		for s in [-1.0, 1.0]:
			_line(c + Vector2(s * 0.8, -1.0 * s), c + Vector2(s * 3.4, -5.6 * s), g, 0.6)  # wings
			_line(c + Vector2(s * 0.8, 1.0 * s), c + Vector2(s * 3.2, 6.0 * s), g, 0.6)
			_line(c + Vector2(0, s * 1.6), c + Vector2(s * 0.8, s * 3.4), g, 0.5)  # thunderbolts
	_circ(c, 1.7, _c("boss", col, mono))
	if not mono:
		_circ(c + Vector2(-0.5, -0.5), 0.6, Color(1, 1, 0.9, 0.6 * col.a))


## The gladius: a short, broad, straight blade with a long tapering point,
## a little guard, a ribbed grip and a round pommel.
func _gladius(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 13.0, ec, 2.0)
	_line(hand - sw_d * 2.4, hand + sw_d * 0.4, _c("grip", col, mono), 1.4)
	_circ(hand - sw_d * 3.0, 1.0, _c("gold", col, mono))
	var bl := _c("blade", col, mono)
	_poly([hand + sw_d * 0.8 + perp * 1.2, hand + sw_d * 9.0 + perp * 1.0, hand + sw_d * 12.6, hand + sw_d * 9.0 - perp * 1.0,
		hand + sw_d * 0.8 - perp * 1.2], bl)
	if not mono:
		_line(hand + sw_d * 1.4, hand + sw_d * 10.6, _c("blade_hi", col, mono), 0.4)
	_line(hand + sw_d * 0.6 + perp * 1.8, hand + sw_d * 0.6 - perp * 1.8, _c("gold", col, mono), 1.0)
	_tip = _tp(hand + sw_d * 12.6)


## The jitte: an iron truncheon with one hook (the kagi) jutting from the
## guard alongside the shaft to trap a blade, a cord-wrapped grip, and a
## tasselled cord hanging from the pommel ring.
func _jitte(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 12.0, ec, 1.6)
	var ir := _c("blade", col, mono)
	_line(hand - sw_d * 2.6, hand + sw_d * 0.4, _c("grip", col, mono), 1.4)
	_circ(hand - sw_d * 3.2, 0.7, ir)
	var ts := _c("tassel", col, mono)
	var tq := hand - sw_d * 3.4
	var tw := sin(t * 3.0) * 0.5
	_line(tq, tq + Vector2(tw, 3.2), ts, 0.5)
	_poly([tq + Vector2(tw - 0.7, 3.0), tq + Vector2(tw + 0.7, 3.0), tq + Vector2(tw + 0.9, 5.2), tq + Vector2(tw - 0.9, 5.2)], ts)
	_line(hand + sw_d * 0.4, hand + sw_d * 11.0, ir, 1.1)
	_circ(hand + sw_d * 11.0, 0.6, ir)
	# the hook: out from the guard, then up alongside the shaft
	var hk := hand + sw_d * 1.2
	_line(hk, hk + perp * 1.8, ir, 0.8)
	_line(hk + perp * 1.8, hk + perp * 1.6 + sw_d * 3.2, ir, 0.8)
	if not mono:
		_line(hand + sw_d * 1.6 - perp * 0.3, hand + sw_d * 10.4 - perp * 0.3, _c("blade_hi", col, mono), 0.3)
	_tip = _tp(hand + sw_d * 11.0)


## Clothes over the trunk for the high elf magitek swordsman, the
## yamabushi, the jaguar warrior and the dog soldier.
func _batch14_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.0 + bw
	if elfmage:
		# a fitted white coat: tails flaring out behind, azure piping down the
		# front and round the hem, a sleek pauldron, and a crystal power cell
		# glowing at the belt
		var ct := _c("coat", col, mono)
		var tr := _c("trim", col, mono)
		var sw := sin(t * 2.2) * 0.6
		_poly_safe([hip - fwd * (w0 - 0.4) + up * 1.6, hip + fwd * 0.4 + up * 1.2, hip - fwd * (w0 + 1.0) + Vector2(sw - cf * 0.3, 7.0),
			hip - fwd * (w0 + 3.6) + Vector2(sw - cf * 0.5, 6.0)], ct)
		if not mono:
			_line(hip - fwd * (w0 + 1.0) + Vector2(sw - cf * 0.3, 7.0), hip - fwd * (w0 + 3.6) + Vector2(sw - cf * 0.5, 6.0), tr, 0.6)
		_line(sh + fwd * (w1 - 0.6) + up * 0.6, hip + fwd * (w0 - 0.2) + up * 1.2, tr, 0.6)
		_line(sh + fwd * 0.2 + up * 1.4, sh + fwd * (w1 - 0.4) + up * 0.6, tr, 0.8)
		_circ(sh + fwd * 0.2 + up * 0.4, 2.2, ct)
		if not mono:
			_line(sh - fwd * 1.6 + up * 0.6, sh + fwd * 1.8 + up * 0.8, tr, 0.5)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 1.0)
		var cc := hip + fwd * (w0 - 1.0) + up * 1.4
		if not mono:
			var g := _c("glow", col, mono)
			draw_circle(_tp(cc), 2.0 + sin(t * 3.0) * 0.3, Color(g.r, g.g, g.b, 0.3 * col.a))
		_poly([cc + up * 1.2, cc + fwd * 0.7, cc - up * 1.2, cc - fwd * 0.7], _c("glow", col, mono))
		_circ(cc - up * 1.3, 0.4, _c("gold", col, mono))
	elif yamabushi:
		# the checked suzukake robe, the yuigesa stole over it with its rows
		# of fluffy pom-poms, and a conch horn in a cord net at the hip
		var rb := _c("tunic", col, mono)
		if not mono:
			for k in 3:
				var u := 0.25 + k * 0.25
				_line(hip.lerp(sh, u) - fwd * (w0 - 0.4), hip.lerp(sh, u) + fwd * (w0 - 0.2), rb.darkened(0.18), 0.4)
			_line(hip.lerp(sh, 0.1) + fwd * 0.4, sh + fwd * 0.4, rb.darkened(0.18), 0.4)
		var st := _c("stole", col, mono)
		_line(sh + fwd * (w1 - 0.6) + up * 0.6, hip + fwd * (w0 - 0.6) + up * 2.0, st, 1.0)
		var pm := _c("pom", col, mono)
		for k in 3:
			var pq := sh.lerp(hip, 0.15 + k * 0.26) + fwd * (w1 - 0.2 - k * 0.3)
			_circ(pq, 1.2, pm)
			if not mono:
				_circ(pq - fwd * 0.3 + up * 0.4, 0.5, pm.lightened(0.35))
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 1.2)
		# the conch, unless it is up at his lips
		var cn := hip - fwd * (w0 + 0.6) - up * 0.6
		_poly([cn + up * 1.6 - fwd * 0.4, cn + fwd * 1.4 + up * 0.4, cn - up * 2.6 + fwd * 0.6, cn - up * 1.6 - fwd * 1.4], _c("shell", col, mono))
		if not mono:
			_line(cn + up * 1.0, cn - up * 1.8 + fwd * 0.2, _c("rope", col, mono), 0.4)
			_line(cn - fwd * 1.0, cn + fwd * 1.0 - up * 0.4, _c("rope", col, mono), 0.4)
			_circ(cn + up * 1.4 - fwd * 0.2, 0.5, _c("shell2", col, mono))
	elif jaguar:
		# the jaguar suit: rosettes all over the trunk, and the tail hanging
		# behind and curling up at the tip
		var pl := _c("pelt", col, mono)
		var sp := _c("spot", col, mono)
		var sw := sin(t * 2.6) * 1.0
		var t0 := hip - fwd * (w0 - 0.4) + up * 0.6
		var prev := t0
		for k in range(1, 7):
			var f := k / 6.0
			var q := t0 - fwd * (f * 5.0 + cf * 0.3 * f) + Vector2(sw * f, f * 9.0 - f * f * 5.0 * (1.0 if k > 4 else 0.0))
			_line(prev, q, pl, 1.4 - f * 0.4)
			if not mono and k % 2 == 0:
				_circ(q, 0.4, sp)
			prev = q
		if not mono:
			for r in 4:
				for k in 3:
					var q := sh.lerp(hip, 0.12 + r * 0.24) + fwd * lerpf(-1.8 - bw * 0.4, 1.8 + bw * 0.5, (k + (r % 2) * 0.5) / 2.5)
					draw_arc(_tp(q), 0.8, 0.4, TAU - 0.4, 6, sp, 0.6)
					draw_rect(Rect2(_tp(q), Vector2(1, 1)), sp.lightened(0.15))
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 1.1)
	elif dogsoldier:
		# a breastplate of long white hairpipe bones in two columns, brass
		# beads between; a breechcloth; and the dog rope: a sash of red cloth
		# over the shoulder, hung with feathers, trailing down to a stake
		# driven into the ground behind him
		var dr := _c("rope", col, mono)
		var sw := sin(t * 2.0) * 0.4
		var r0 := sh - fwd * 0.6 + up * 1.0
		var r1 := hip - fwd * (w0 + 1.6) + up * 1.0
		var r2 := Vector2(hip.x - 11.0 - cf * 0.3, 0.0)
		_line(sh + fwd * (w1 - 0.6) + up * 0.4, r1, dr, 1.4)
		_line(r1, r1.lerp(r2, 0.5) + Vector2(sw, 0.6), dr, 1.3)
		_line(r1.lerp(r2, 0.5) + Vector2(sw, 0.6), r2, dr, 1.2)
		if not mono:
			for k in 3:
				var fq := r1.lerp(r2, 0.2 + k * 0.28) + Vector2(sw * 0.6, 0)
				_line(fq, fq + Vector2(-0.6, 2.2), _c("feather", col, mono), 0.8)
				_circ(fq + Vector2(-0.6, 2.4), 0.3, Color(0.1, 0.1, 0.1, col.a))
		_line(r2 + Vector2(0, -2.4), r2 + Vector2(0.4, 0.8), _c("grip", col, mono), 0.8)  # the stake
		var hp := _c("bone", col, mono)
		for c in 2:
			for k in 4:
				var q := sh.lerp(hip, 0.12 + k * 0.17) + fwd * (0.2 + c * 1.9)
				_line(q - fwd * 0.8, q + fwd * 0.8, hp, 0.8)
				if not mono:
					_circ(q + fwd * 0.9, 0.3, _c("gold", col, mono))
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 0.9)
		_poly([hip + fwd * 0.4 + up * 1.4, hip + fwd * 2.6 + up * 1.4, hip + fwd * 2.4 + Vector2(sw, 5.0), hip + fwd * 0.8 + Vector2(sw, 5.2)], _c("cloth", col, mono))


## Heads for the high elf, the yamabushi, the jaguar warrior and the dog
## soldier.
func _batch14_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	if elfmage:
		# long pale hair streaming back past the shoulders, a long pointed
		# ear, and a fine gold circlet with an azure stone on the brow
		var hc := _c("hair", col, mono)
		var sw := sin(t * 2.4) * 0.8
		_circ(h + Vector2(-1.0, -1.0), 3.0, hc)
		_poly_safe([h + Vector2(-2.6, -2.8), h + Vector2(-0.6, 0.0), h + Vector2(-2.2 - hf * 0.3 + sw * 0.5, 5.0), h + Vector2(-4.4 - hf * 0.6 + sw, 8.4),
			h + Vector2(-6.4 - hf * 0.6 + sw, 6.0), h + Vector2(-4.8, 0.2)], hc)
		_poly([h + Vector2(-0.2, -3.6), h + Vector2(3.2, -2.6), h + Vector2(2.6, -1.4), h + Vector2(0.2, -2.0)], hc)
		_poly([h + Vector2(-1.4, -0.2), h + Vector2(-0.2, 0.4), h + Vector2(-4.2, -3.6)], _c("skin", col, mono))
		if not mono:
			_line(h + Vector2(-1.0, 0.0), h + Vector2(-3.4, -2.8), _c("skin", col, mono).darkened(0.2), 0.3)
			_line(h + Vector2(-2.6, -2.2), h + Vector2(-0.6, -1.2), hc.lightened(0.25), 0.4)
		_line(h + Vector2(-3.0, -2.2), h + Vector2(3.0, -2.6), _c("gold", col, mono), 0.5)
		_circ(h + Vector2(2.4, -2.6), 0.55, _c("glow", col, mono))
	elif yamabushi:
		# long hair tied back, a full beard; the tokin, a little black
		# twelve-pleated cap, tied on over the brow by a cord under the chin
		var hc := _c("hair", col, mono)
		_circ(h + Vector2(-1.2, -0.8), 2.9, hc)
		_line(h + Vector2(-3.0, -0.6), h + Vector2(-4.6 - hf * 0.3, 3.4), hc, 1.2)
		_poly([h + Vector2(-0.4, 1.0), h + Vector2(3.6, 1.0), h + Vector2(3.0, 4.2), h + Vector2(1.2, 5.6), h + Vector2(-0.6, 3.4)], hc)
		if not mono:
			_line(h + Vector2(0.8, 3.0), h + Vector2(1.4, 5.0), hc.lightened(0.2), 0.4)
		var tk := _c("tokin", col, mono)
		_poly([h + Vector2(0.0, -3.0), h + Vector2(2.6, -3.4), h + Vector2(2.8, -5.0), h + Vector2(1.4, -6.2), h + Vector2(-0.2, -4.8)], tk)
		_line(h + Vector2(0.4, -3.0), h + Vector2(-1.2, 1.4), _c("cord", col, mono), 0.4)
		if not mono:
			_line(h + Vector2(1.4, -6.0), h + Vector2(1.4, -3.4), tk.lightened(0.25), 0.3)
		if p.get("conch", false):
			# the conch at his lips, its mouth flared toward the foe
			var sc := _c("shell", col, mono)
			var m := h + Vector2(3.0, 1.4)
			_poly([m + Vector2(0, -1.0), m + Vector2(4.4, -2.4), m + Vector2(6.4, -0.4), m + Vector2(5.0, 2.4), m + Vector2(0.4, 1.0)], sc)
			if not mono:
				_poly([m + Vector2(4.6, -1.6), m + Vector2(6.0, -0.4), m + Vector2(5.0, 1.6)], _c("shell2", col, mono))
				_line(m + Vector2(1.6, -1.2), m + Vector2(2.4, 1.2), sc.darkened(0.2), 0.4)
				_line(m + Vector2(3.0, -1.8), m + Vector2(3.6, 1.6), sc.darkened(0.2), 0.4)
	elif jaguar:
		# the jaguar helmet: the warrior's face looks out of the open jaws:
		# the spotted crown and round ears, the upper jaw and fangs over the
		# brow, the lower jaw under the chin
		var pl := _c("pelt", col, mono)
		var sp := _c("spot", col, mono)
		_circ(h + Vector2(-1.0, -1.4), 3.3, pl)
		_circ(h + Vector2(-2.6, -4.2), 1.1, pl)
		_poly([h + Vector2(-0.6, -4.2), h + Vector2(3.6, -3.8), h + Vector2(5.8, -2.6), h + Vector2(5.4, -1.2), h + Vector2(1.0, -1.6)], pl)
		_circ(h + Vector2(5.6, -2.4), 0.6, Color(0.15, 0.08, 0.06, col.a) if not mono else col)
		_poly([h + Vector2(-0.8, 3.2), h + Vector2(3.4, 3.0), h + Vector2(4.6, 3.6), h + Vector2(-0.4, 4.6)], pl.darkened(0.12) if not mono else pl)
		if not mono:
			var fg := Color(0.96, 0.94, 0.86, col.a)
			_poly([h + Vector2(2.0, -1.6), h + Vector2(2.8, -1.6), h + Vector2(2.4, -0.2)], fg)
			_poly([h + Vector2(4.0, -1.4), h + Vector2(4.8, -1.4), h + Vector2(4.4, -0.2)], fg)
			_poly([h + Vector2(2.6, 3.0), h + Vector2(3.2, 3.0), h + Vector2(2.9, 2.0)], fg)
			for v in [Vector2(-2.4, -2.2), Vector2(-0.4, -3.0), Vector2(-1.8, 0.4), Vector2(2.6, -3.0), Vector2(-3.2, -0.6)]:
				_circ(h + v, 0.45, sp)
			draw_rect(Rect2(_tp(h + Vector2(1.6, -3.4)), Vector2(1, 1)), Color(0.95, 0.75, 0.15, col.a))
	elif dogsoldier:
		# long braids hanging in front of the shoulder, a red stripe of
		# paint across the eyes, a roach of red deer hair along the crown
		# and an eagle feather standing at the back of it
		var hc := _c("hair", col, mono)
		_circ(h + Vector2(-1.2, -0.8), 2.9, hc)
		_line(h + Vector2(-0.6, 0.6), h + Vector2(-0.2, 7.0), hc, 1.0)
		_line(h + Vector2(-0.4, 4.0), h + Vector2(-0.2, 5.2), _c("fur", col, mono), 1.3)
		_line(h + Vector2(-2.8, 0.2), h + Vector2(-3.2 - hf * 0.2, 6.0), hc, 0.9)
		if not mono:
			_line(h + Vector2(0.6, -0.6), h + Vector2(3.4, -0.8), _c("paint", col, mono), 0.9)
		var rc := _c("roach", col, mono)
		for k in 5:
			var b := h + Vector2(2.0 - k * 1.3, -3.6 + absf(k - 1.5) * 0.3)
			_line(b, b + Vector2(-0.4 - k * 0.1, -2.0 + sin(t * 3.0 + k) * 0.2), rc, 0.9)
		var fe := _c("feather", col, mono)
		var fb := h + Vector2(-3.4, -3.6)
		var ft := fb + Vector2(-1.6 - hf * 0.2, -6.0)
		_line(fb, ft, fe, 1.1)
		if not mono:
			_line(ft, ft + (ft - fb).normalized() * 1.2, Color(0.1, 0.1, 0.1, col.a), 1.1)


## The energy blade: a white and gold hilt with a crystal emitter at the
## guard, and a blade of pure light: a soft halo, an azure edge and a white
## core. "blen" stretches it, "off" switches it off.
func _energy_blade(hand: Vector2, sw_d: Vector2, perp: Vector2, p: Dictionary, col: Color, mono: bool, echo: int) -> void:
	var g := _c("glow", col, mono)
	var L := 16.0 * float(p.get("blen", 1.0))
	var on: bool = not p.get("off", false)
	if on and echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				_line(hand + ed * 1.6, hand + ed * L, Color(g.r, g.g, g.b, col.a * 0.4 / i), 2.0)
	_line(hand - sw_d * 3.0, hand + sw_d * 0.6, _c("grip", col, mono), 1.5)
	_circ(hand - sw_d * 3.4, 0.8, _c("gold", col, mono))
	_line(hand + sw_d * 0.8 + perp * 1.8, hand + sw_d * 0.8 - perp * 1.8, _c("gold", col, mono), 1.0)
	var em := hand + sw_d * 1.2
	if on:
		if not mono:
			_line(em, hand + sw_d * L, Color(g.r, g.g, g.b, col.a * (0.28 + 0.06 * sin(t * 30.0))), 3.6)
		_line(em, hand + sw_d * L, g, 1.7)
		if not mono:
			_line(em, hand + sw_d * (L - 0.4), Color(1, 1, 1, col.a * 0.9), 0.6)
		_circ(hand + sw_d * L, 0.85, g)
	_circ(em, 0.7, g if on else _c("gold", col, mono).darkened(0.3))
	_tip = _tp(hand + sw_d * L)


## The shakujo: a long staff topped with a loop of iron, six rings hanging
## from it to jangle as he walks.
func _shakujo(hand: Vector2, sw_d: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 20.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.35 / i
				_line(hand - ed * 10.0, hand + ed * 16.0, ec, 1.4)
	var wd := _c("grip", col, mono)
	var ir := _c("blade", col, mono)
	_line(hand - sw_d * 11.0, hand + sw_d * 13.0, wd, 1.2)
	_line(hand - sw_d * 11.0, hand - sw_d * 12.0, ir, 1.5)
	var top := hand + sw_d * 16.0
	var perp := Vector2(-sw_d.y, sw_d.x)
	_line(hand + sw_d * 13.0, top + sw_d * 0.6, ir, 0.8)
	for k in 12:
		var a0 := k * TAU / 12.0
		var a1 := (k + 1) * TAU / 12.0
		var c := top
		_line(c + (sw_d * cos(a0) + perp * sin(a0) * 0.8) * 2.4, c + (sw_d * cos(a1) + perp * sin(a1) * 0.8) * 2.4, ir, 0.6)
	if not mono:
		var jg := sin(t * 7.0) * 0.4
		for s in [-1.0, 1.0]:
			for k in 3:
				var rq: Vector2 = top + perp * s * (2.4 + 0.2) - sw_d * (1.4 - k * 1.2) + Vector2(0, jg * (k + 1) * 0.3)
				draw_arc(_tp(rq), 0.7, 0.0, TAU, 6, _c("gold", col, mono), 0.4)
	_tip = _tp(top + sw_d * 2.4)


## The tepoztopilli: a long wooden spear with a broad paddle of a head, its
## two edges set with a row of black obsidian blades.
func _tepoztopilli(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	var wd := _c("grip", col, mono)
	_line(hand - sw_d * 10.0, hand + sw_d * 12.0, wd, 1.3)
	var h0 := hand + sw_d * 12.0
	var h1 := hand + sw_d * 20.0
	_poly([h0 + perp * 1.0, h0.lerp(h1, 0.4) + perp * 1.6, h1, h0.lerp(h1, 0.4) - perp * 1.6, h0 - perp * 1.0], wd.lightened(0.1) if not mono else wd)
	var ob := _c("blade", col, mono)
	for k in 4:
		var f := 0.15 + k * 0.22
		var w := 1.6 - absf(f - 0.4) * 1.4
		for s in [-1.0, 1.0]:
			var q: Vector2 = h0.lerp(h1, f) + perp * s * w
			_poly([q - sw_d * 0.8, q + perp * s * 1.2, q + sw_d * 0.8], ob)
	if not mono:
		_line(h0.lerp(h1, 0.2) + perp * 0.6, h0.lerp(h1, 0.8) + perp * 0.3, _c("blade_hi", col, mono), 0.3)
	_line(h0 - sw_d * 0.4 - perp * 1.0, h0 - sw_d * 0.4 + perp * 1.0, _c("band", col, mono), 0.9)
	_tip = _tp(h1)


## The gunstock war club: a flat wooden club cut in the shape of a rifle
## stock, a steel spike set in the angle of its front edge, brass tacks
## along it.
func _gunstock_club(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 20.0))
				var ec: Color = pal["grip"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 14.0, ec, 2.4)
	var wd := _c("grip", col, mono)
	# the grip, a wrapped handle with a little feather at the end
	_line(hand - sw_d * 2.6, hand + sw_d * 4.0, wd, 1.4)
	# the "stock", one outline: the back edge (-perp) runs straight, the
	# front, striking edge (+perp, like an axe's) bends out at the elbow
	# where the spike is set, then sweeps out to the broad butt
	var elbow := hand + sw_d * 8.0 + perp * 2.4
	_poly_safe([hand + sw_d * 3.4 - perp * 0.7, hand + sw_d * 3.4 + perp * 0.7, elbow, hand + sw_d * 10.4 + perp * 1.6,
		hand + sw_d * 14.8 + perp * 2.8, hand + sw_d * 14.4 - perp * 1.2], wd)
	var bl := _c("blade", col, mono)
	_poly([elbow - sw_d * 0.9 - perp * 0.4, elbow + perp * 3.2 + sw_d * 0.4, elbow + sw_d * 1.0 - perp * 0.2], bl)
	if not mono:
		_line(elbow + perp * 0.4 + sw_d * 0.1, elbow + perp * 2.6 + sw_d * 0.4, _c("blade_hi", col, mono), 0.3)
		for k in 4:
			_circ(hand + sw_d * (5.0 + k * 2.4) - perp * 0.1, 0.3, _c("gold", col, mono))
		_line(hand + sw_d * 14.0 - perp * 1.0, hand + sw_d * 14.4 + perp * 2.4, wd.lightened(0.2), 0.5)
		_line(hand + sw_d * 3.6 - perp * 0.6, hand + sw_d * 14.2 - perp * 1.0, wd.darkened(0.25), 0.4)
		_poly([hand - sw_d * 2.8, hand - sw_d * 4.4 + perp * 1.0, hand - sw_d * 4.0 - perp * 0.6], _c("feather", col, mono))
	_tip = _tp(hand + sw_d * 14.0)


## Clothes over the trunk for the dryad, the cossack and the high elf
## magister.
func _batch15_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.0 + bw
	if dryad:
		# a gown of leaves: a bodice of overlapping leaves, a hem of leaf
		# points, a flowering vine wound round the waist
		var lf := _c("leaf", col, mono)
		var lf2 := _c("leaf2", col, mono)
		for k in 3:
			var q := sh.lerp(hip, 0.12 + k * 0.28) + fwd * (w1 - 1.4)
			_poly([q - fwd * 1.6 + up * 0.8, q + fwd * 1.2 + up * 0.6, q + fwd * 0.4 - up * 2.4], lf if k % 2 == 0 else lf2)
		var hb := hip + Vector2(-7.0 - cf, 11.0)
		var hfr := hip + Vector2(5.5, 10.0)
		for k in 6:
			var u := (k + 0.5) / 6.0
			var q := hfr.lerp(hb, u)
			var sw := sin(t * 3.0 + k * 1.3) * 0.4
			_poly([q - Vector2(1.3, 0.6), q + Vector2(1.3, -0.6), q + Vector2(sw - cf * 0.1, 2.2)], lf if k % 2 == 0 else lf2)
		var vn := _c("whip", col, mono)
		_line(hip - fwd * w0 + up * 0.6, hip + fwd * w0 + up * 2.2, vn, 0.8)
		_line(hip - fwd * w0 + up * 2.4, hip + fwd * w0 + up * 0.8, vn, 0.6)
		_circ(hip + fwd * (w0 - 0.6) + up * 1.4, 1.1, _c("flower", col, mono))
		if not mono:
			_circ(hip + fwd * (w0 - 0.6) + up * 1.4, 0.45, _c("flower2", col, mono))
			# bark creeping up the forearm-side of the trunk
			_line(sh - fwd * (w1 - 0.8) - up * 1.0, sh - fwd * (w1 - 1.2) - up * 4.0, _c("bark", col, mono), 0.7)
	elif cossack:
		# the cherkeska: the red beshmet showing at the throat, a row of
		# silver-capped gazyri cartridges across the chest, a narrow belt
		# with silver studs, a kinzhal hanging at the front and the empty
		# shashka scabbard slung edge-up behind the hip
		var ct := _c("coat", col, mono)
		_poly([sh + fwd * (w1 - 2.4) + up * 1.0, sh + fwd * (w1 - 0.2) + up * 0.8, sh + fwd * (w1 - 0.8) - up * 3.0], _c("beshmet", col, mono))
		var sv := _c("silver", col, mono)
		var gp := sh + fwd * (w1 - 1.6) - up * 1.8
		_poly([gp - fwd * 1.4 + up * 0.6, gp + fwd * 1.6 + up * 0.6, gp + fwd * 1.6 - up * 2.4, gp - fwd * 1.4 - up * 2.4], ct.darkened(0.25) if not mono else ct)
		for k in 4:
			var q := gp + fwd * (-1.0 + k * 0.85) + up * 0.6
			_line(q, q + up * 1.2, sv, 0.55)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 0.9)
		if not mono:
			for k in 3:
				draw_rect(Rect2(_tp(hip + fwd * (-w0 + 1.0 + k * w0 * 0.7) + up * 1.4), Vector2(1, 1)), sv)
		var kz := hip + fwd * 1.2 + up * 1.0
		_line(kz, kz - up * 4.2 + fwd * 0.3, sv, 0.9)
		_line(kz + up * 0.3 - fwd * 0.6, kz + up * 0.3 + fwd * 0.8, _c("grip", col, mono), 0.7)
		var sc0 := hip - fwd * (w0 - 0.4) + up * 1.0
		var sc1 := sc0 - fwd * 6.4 + Vector2(0, 7.0)
		_line(sc0, sc1, _c("boots", col, mono), 1.3)
		_line(sc0.lerp(sc1, 0.1), sc0.lerp(sc1, 0.16), sv, 1.5)
		_line(sc1.lerp(sc0, 0.08), sc1, sv, 1.4)
	elif magister:
		# robes of state: a tall stiff collar standing up behind the head,
		# gold piping down the front, a gold-trimmed stole hanging to the
		# hem and a belt clasped with a green stone
		var ct := _c("coat", col, mono)
		var tr := _c("trim", col, mono)
		var c0 := sh - fwd * 1.2 + up * 0.4
		_poly([c0, c0 - fwd * 2.8 + up * 5.4, c0 - fwd * 0.8 + up * 6.2, c0 + fwd * 1.0 + up * 2.0], ct)
		if not mono:
			_line(c0 - fwd * 2.8 + up * 5.4, c0 - fwd * 0.8 + up * 6.2, tr, 0.5)
			_line(c0 - fwd * 0.8 + up * 6.2, c0 + fwd * 1.0 + up * 2.0, tr, 0.4)
		_line(sh + fwd * (w1 - 0.6) + up * 0.6, hip + fwd * (w0 - 0.2) + up * 1.2, tr, 0.6)
		var stt := sh + fwd * (w1 - 1.6) + up * 0.6
		var stb := hip + Vector2(4.4, 9.4)
		var sw := sin(t * 2.0) * 0.3
		_line(stt, stb + Vector2(sw, 0), _c("tunic", col, mono), 1.4)
		if not mono:
			_line(stt + fwd * 0.5, stb + Vector2(sw + 0.5, 0), tr, 0.35)
			_line(stb + Vector2(sw - 0.8, 0.2), stb + Vector2(sw + 0.8, 0.2), tr, 0.6)
		_line(hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, _c("belt", col, mono), 1.0)
		_circ(hip + fwd * (w0 - 1.2) + up * 1.4, 0.75, _c("gem", col, mono))


## Heads for the dryad, the cossack and the high elf magister.
func _batch15_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	if dryad:
		# hair of leaves tumbling down the back, two little leafing twigs
		# growing up out of it like antlers, and a pink blossom at the temple
		var hc := _c("hair", col, mono)
		var lf2 := _c("leaf2", col, mono)
		var bk := _c("bark", col, mono)
		var sw := sin(t * 2.2) * 0.6
		for tw in [[Vector2(-0.6, -3.4), Vector2(0.6, -7.4), Vector2(1.8, -6.4)], [Vector2(-2.6, -3.0), Vector2(-4.0, -6.8), Vector2(-5.2, -5.4)]]:
			var b0: Vector2 = h + Vector2(tw[0])
			var b1: Vector2 = h + Vector2(tw[1])
			_line(b0, b1, bk, 0.7)
			_line(b0.lerp(b1, 0.55), h + Vector2(tw[2]), bk, 0.5)
			_circ(b1, 0.8, lf2)
		_circ(h + Vector2(-1.0, -1.0), 3.1, hc)
		_poly_safe([h + Vector2(-2.4, -3.0), h + Vector2(-0.4, -0.4), h + Vector2(-1.8 - hf * 0.3 + sw * 0.5, 4.6), h + Vector2(-3.8 - hf * 0.6 + sw, 7.6),
			h + Vector2(-6.2 - hf * 0.6 + sw, 5.2), h + Vector2(-4.8, -0.2)], hc)
		if not mono:
			for v in [Vector2(-3.2, 1.6), Vector2(-4.6, 4.4), Vector2(-2.6, -2.2), Vector2(0.4, -3.2)]:
				_circ(h + v + Vector2(sw * 0.3, 0), 0.9, lf2)
		_poly([h + Vector2(-0.2, -3.6), h + Vector2(3.2, -2.6), h + Vector2(2.8, -1.2), h + Vector2(0.4, -2.0)], hc)
		var fl := _c("flower", col, mono)
		for k in 4:
			_circ(h + Vector2(0.8, -3.2) + Vector2.from_angle(k * TAU / 4.0 + 0.4) * 0.9, 0.7, fl)
		_circ(h + Vector2(0.8, -3.2), 0.45, _c("flower2", col, mono))
	elif cossack:
		# a tall black papakha with a red cloth crown, his forelock curling out
		# from under it, and long drooping moustaches
		var hc := _c("hair", col, mono)
		_circ(h + Vector2(-2.0, -0.2), 1.9, hc)
		var hk := _c("hat", col, mono)
		_poly([h + Vector2(-3.8, -2.0), h + Vector2(3.2, -2.8), h + Vector2(3.0, -7.4), h + Vector2(-3.6, -6.8)], hk)
		_poly([h + Vector2(-3.4, -6.8), h + Vector2(2.8, -7.4), h + Vector2(2.4, -8.0), h + Vector2(-3.0, -7.6)], _c("top", col, mono))
		if not mono:
			var h2 := _c("hat2", col, mono)
			for k in 5:
				var q := h + Vector2(-3.0 + k * 1.4, -3.0 - (k % 2) * 1.8)
				_line(q, q + Vector2(0.3, -1.4), h2, 0.4)
			_line(h + Vector2(-0.6, -7.8), h + Vector2(0.0, -7.2), _c("silver", col, mono), 0.4)
		_line(h + Vector2(2.2, -2.6), h + Vector2(3.4, -1.4), hc, 0.8)
		_line(h + Vector2(3.4, -1.4), h + Vector2(3.0, -0.6), hc, 0.6)
		_line(h + Vector2(1.8, 1.6), h + Vector2(3.6, 1.4), hc, 0.9)
		_line(h + Vector2(3.6, 1.4), h + Vector2(3.4 - hf * 0.1, 4.0), hc, 0.7)
	elif magister:
		# long golden hair down the back, a long pointed ear, and a tall gold
		# diadem with a green stone rising over the brow, little gold leaves
		# swept back at the temple
		var hc := _c("hair", col, mono)
		var sw := sin(t * 2.0) * 0.7
		_circ(h + Vector2(-1.0, -1.0), 3.0, hc)
		_poly_safe([h + Vector2(-2.6, -2.8), h + Vector2(-0.6, 0.0), h + Vector2(-2.0 - hf * 0.3 + sw * 0.5, 6.0), h + Vector2(-3.8 - hf * 0.6 + sw, 10.0),
			h + Vector2(-6.0 - hf * 0.6 + sw, 7.6), h + Vector2(-4.8, 0.2)], hc)
		_poly([h + Vector2(-0.2, -3.6), h + Vector2(3.2, -2.6), h + Vector2(2.6, -1.2), h + Vector2(0.2, -2.0)], hc)
		_poly([h + Vector2(-1.4, -0.2), h + Vector2(-0.2, 0.4), h + Vector2(-4.4, -3.8)], _c("skin", col, mono))
		if not mono:
			_line(h + Vector2(-1.0, 0.0), h + Vector2(-3.6, -3.0), _c("skin", col, mono).darkened(0.2), 0.3)
			_line(h + Vector2(-2.4, 1.0), h + Vector2(-3.4 + sw * 0.5, 6.4), hc.lightened(0.25), 0.4)
		var g := _c("gold", col, mono)
		_line(h + Vector2(-3.0, -2.4), h + Vector2(3.0, -2.8), g, 0.6)
		_poly([h + Vector2(1.8, -2.8), h + Vector2(2.4, -5.2), h + Vector2(3.0, -2.9)], g)
		_poly([h + Vector2(-2.4, -2.5), h + Vector2(-5.4, -3.0), h + Vector2(-3.6, -1.9)], g)
		_circ(h + Vector2(2.4, -3.6), 0.6, _c("gem", col, mono))


## Thorns and the odd leaf along the dryad's vine whip, and a bud at the tip.
func _vine_dress(pts: Array, col: Color, mono: bool, bud: bool) -> void:
	if not mono:
		var th := _c("thorn", col, mono)
		var lf := _c("leaf", col, mono)
		for i in range(1, pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			if a.distance_to(b) < 0.05:
				continue
			var d := (b - a).normalized()
			var n := Vector2(-d.y, d.x) * (1.0 if i % 2 == 0 else -1.0)
			if i % 2 == 1:
				_poly([a - d * 0.45, a + d * 0.45, a + n * 1.3 - d * 0.6], th)
			if i % 5 == 3:
				_poly([a, a + n * 1.6 + d * 1.0, a + d * 2.6, a - n * 0.3 + d * 1.0], lf)
	if bud:
		var q: Vector2 = pts[pts.size() - 1]
		_circ(q, 1.0, _c("flower", col, mono))
		if not mono:
			_circ(q, 0.4, _c("flower2", col, mono))


## The shashka: a long, gently curved sabre with no guard at all, only a
## silver collar, and a hilt ending in a split, forward-bent pommel.
func _shashka(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var L := 15.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * L, ec, 2.0)
	var sv := _c("silver", col, mono)
	_line(hand - sw_d * 2.4, hand + sw_d * 0.6, _c("grip", col, mono), 1.4)
	_line(hand - sw_d * 2.4, hand - sw_d * 3.4 + perp * 1.0, sv, 1.1)
	_line(hand - sw_d * 2.4, hand - sw_d * 3.2 - perp * 0.5, sv, 0.8)
	_line(hand + sw_d * 0.7 + perp * 0.9, hand + sw_d * 0.7 - perp * 0.9, sv, 0.9)
	var edge := []
	var spine := []
	for i in 7:
		var u := float(i) / 6.0
		var s := lerpf(1.0, L, u)
		var c := hand + sw_d * s - perp * 1.8 * u * u
		var w := lerpf(0.85, 0.15, u * u)
		edge.append(c + perp * w)
		spine.append(c - perp * w * 0.7)
	spine.reverse()
	var tip: Vector2 = hand + sw_d * (L + 0.6) - perp * 2.1
	_poly_safe(edge + [tip] + spine, _c("blade", col, mono))
	if not mono:
		for i in 5:
			var u0 := float(i) / 6.0
			var u1 := float(i + 1) / 6.0
			_line(hand + sw_d * lerpf(1.0, L, u0) - perp * (1.8 * u0 * u0 + 0.3), hand + sw_d * lerpf(1.0, L, u1) - perp * (1.8 * u1 * u1 + 0.3), _c("blade_hi", col, mono), 0.35)
	_tip = _tp(tip)


## The magister's star grimoire floats over her palm: green covers bound in
## gold with a gold star; open, its pages shine and three motes of light
## circle it.
func _star_grimoire(hand: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var open := bool(p.get("open", false))
	var g := _c("glow", col, mono)
	var cv := _c("cover", col, mono)
	var gd := _c("gold", col, mono)
	var b := hand + Vector2(0.6, (-5.0 if open else -3.6) + sin(t * 2.4) * 0.5)
	if not mono:
		draw_circle(_tp(b + Vector2(0, 2.4)), 1.4, Color(g.r, g.g, g.b, 0.35 * col.a))
	if open:
		if not mono:
			draw_circle(_tp(b), 6.4 + sin(t * 5.0) * 0.4, Color(g.r, g.g, g.b, 0.2 * col.a))
		_poly([b + Vector2(-4.6, -1.8), b + Vector2(4.6, -1.8), b + Vector2(4.6, 1.8), b + Vector2(-4.6, 1.8)], cv)
		var pg := _c("page", col, mono)
		var fl := sin(t * 9.0) * 0.6
		_poly([b + Vector2(-4.0, -1.4 - fl * 0.5), b + Vector2(0, -0.6), b + Vector2(0, 1.4), b + Vector2(-4.0, 1.2)], pg)
		_poly([b + Vector2(0, -0.6), b + Vector2(4.0, -1.4 + fl * 0.5), b + Vector2(4.0, 1.2), b + Vector2(0, 1.4)], pg)
		if not mono:
			for i in 2:
				_line(b + Vector2(-3.2, -0.4 + i * 0.9), b + Vector2(-0.8, -0.1 + i * 0.9), gd, 0.4)
				_line(b + Vector2(0.8, -0.1 + i * 0.9), b + Vector2(3.2, -0.4 + i * 0.9), gd, 0.4)
			for i in 3:
				var ang := t * 3.2 + i * TAU / 3.0
				_circ(b + Vector2(cos(ang) * 6.0, sin(ang) * 2.2 - 1.0), 0.55, g)
		_tip = _tp(b + Vector2(0, -2.4))
	else:
		_poly([b + Vector2(-1.8, -3.0), b + Vector2(2.6, -3.0), b + Vector2(2.6, 2.6), b + Vector2(-1.8, 2.6)], cv)
		_line(b + Vector2(2.3, -2.6), b + Vector2(2.3, 2.2), _c("page", col, mono), 0.7)
		_line(b + Vector2(-1.8, -3.0), b + Vector2(-1.8, 2.6), gd, 0.6)
		_circ(b + Vector2(0.4, -0.2), 0.8, gd)
		if not mono:
			for k in 4:
				var sd := Vector2.from_angle(k * TAU / 4.0)
				_line(b + Vector2(0.4, -0.2), b + Vector2(0.4, -0.2) + sd * 1.5, gd, 0.3)
		_tip = _tp(b + Vector2(0.4, -3.0))


## The onmyoji's talismans: a fan of paper ofuda, each inked with a red
## sigil; open, they spread wide and glow, ready to fly.
func _ofuda_fan(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	var pc := _c("paper", col, mono)
	var ink := _c("ink", col, mono)
	var spread := 0.42 if open else 0.2
	if open and not mono:
		var g := _c("glow", col, mono)
		draw_circle(_tp(hand + Vector2(0.6, -4.0)), 5.0, Color(g.r, g.g, g.b, 0.25 * col.a))
	for k in 3:
		var d := Vector2(0, -1).rotated((k - 1) * spread + 0.15)
		var pr := Vector2(-d.y, d.x)
		var b := hand + d * 0.6
		_poly([b - pr * 0.8, b + pr * 0.8, b + d * 6.0 + pr * 0.8, b + d * 6.0 - pr * 0.8], pc)
		_line(b + d * 1.4, b + d * 5.0, ink, 0.4)
		_line(b + d * 2.4 - pr * 0.5, b + d * 2.4 + pr * 0.5, ink, 0.4)
	_circ(hand, 1.1, _c("skin", col, mono))
	_tip = _tp(hand + Vector2(0.8, -6.6))


## The kobold shaman's staff: a crooked stick forked at the top round a
## glowing crystal, teeth and a feather on a thong; open, the crystal blazes.
func _crystal_staff(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	var wd := _c("grip", col, mono)
	var top := hand + Vector2(1.0, -11.0)
	_line(hand + Vector2(-0.4, 5.0), hand + Vector2(0.6, -4.0), wd, 1.0)
	_line(hand + Vector2(0.6, -4.0), hand + Vector2(0.2, -7.4), wd, 0.9)
	_line(hand + Vector2(0.2, -7.4), top, wd, 0.9)
	_line(top, top + Vector2(-1.6, -2.4), wd, 0.6)
	_line(top, top + Vector2(1.8, -2.2), wd, 0.6)
	var cr := top + Vector2(0.1, -2.6)
	var cc := _c("crystal", col, mono)
	if open and not mono:
		var g := _c("glow", col, mono)
		draw_circle(_tp(cr), 5.2, Color(g.r, g.g, g.b, 0.3 * col.a))
	_poly([cr + Vector2(0, -2.2), cr + Vector2(1.2, 0), cr + Vector2(0, 1.6), cr + Vector2(-1.2, 0)], cc)
	if not mono:
		_line(cr + Vector2(-0.3, -1.4), cr + Vector2(-0.6, 0.0), cc.lightened(0.45), 0.4)
	_line(top + Vector2(0.2, 0.6), top + Vector2(-1.2, 4.0), _c("rope", col, mono), 0.4)
	_poly([top + Vector2(-1.6, 3.8), top + Vector2(-0.8, 3.8), top + Vector2(-1.2, 5.2)], _c("bone", col, mono))
	_line(top + Vector2(0.4, 0.8), top + Vector2(-2.6, 3.0), _c("feather", col, mono), 0.7)
	_circ(hand, 1.0, _c("skin", col, mono))
	_tip = _tp(cr)


## The blowgun: a long cane tube with a mouthpiece and a binding; raised to
## the lips when nocked (a dart in it), else held at the trail.
func _blowgun(hand: Vector2, bh: Vector2, sw_d: Vector2, col: Color, mono: bool, nock: bool) -> void:
	var bc := _c("bamboo", col, mono)
	var a := bh - sw_d * 1.6 if nock else hand - sw_d * 8.0
	var b := hand + sw_d * 12.0
	_line(a, b, bc, 1.2)
	_line(a, a + sw_d * 1.2, _c("belt", col, mono), 1.6)
	_line(a.lerp(b, 0.45), a.lerp(b, 0.5), _c("band", col, mono), 1.6)
	_circ(hand, 1.0, _c("skin", col, mono))
	_circ(bh, 1.0, _c("skin", col, mono))
	_tip = _tp(b)


## A skeleton's arm from shoulder a to hand b: two thin bones meeting at a
## knobbly elbow, the forearm a pair of bones side by side.
func _bone_arm(a: Vector2, b: Vector2, c: Color) -> void:
	var el := a.lerp(b, 0.5)
	var ad := (b - a).normalized() if a.distance_to(b) > 0.1 else Vector2(0, 1)
	var ap := Vector2(-ad.y, ad.x) * 0.35
	_line(a, el, c, 1.0)
	_line(el + ap, b + ap, c, 0.6)
	_line(el - ap, b - ap, c, 0.6)
	_circ(el, 0.85, c)
	_circ(a, 1.1, c)


## A skeleton's trunk: the spine from the pelvis up to the skull, a ribcage
## of curved ribs hung off it in front, the breastbone, a collarbone, and the
## pelvis; the ground shows through between the bones.
func _skel_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, col: Color, mono: bool) -> void:
	var bn := _c("skin", col, mono)
	var bd := _c("bone2", col, mono)
	var sp0 := hip - fwd * 0.9 + up * 0.6
	var sp1 := sh - fwd * 1.1
	_line(sp0, sh + up * 2.6 - fwd * 0.3, bd, 1.0)
	for i in 7:
		_circ(sp0.lerp(sh + up * 2.0 - fwd * 0.4, (i + 0.5) / 7.0), 0.55, bd)
	# the pelvis: a broad hipbone with a dark socket
	_poly([hip - fwd * 2.6 + up * 1.8, hip + fwd * 2.0 + up * 1.4, hip + fwd * 2.4 - up * 0.2, hip + fwd * 0.6 - up * 1.0,
		hip - fwd * 1.2 - up * 0.4, hip - fwd * 2.4 + up * 0.2], bn)
	if not mono:
		_circ(hip + fwd * 0.4 + up * 0.4, 0.6, Color(0.08, 0.06, 0.08, col.a))
	# ribs: four pairs curving forward and down to the breastbone
	for k in 4:
		var o := sp1.lerp(sp0, 0.08 + k * 0.17)
		var ln := 3.6 - k * 0.25
		var m := o + fwd * (ln * 0.55) + up * 0.7
		var e := o + fwd * ln - up * (0.6 + k * 0.15)
		_line(o, m, bn, 0.8)
		_line(m, e, bn, 0.7)
	_line(sh + fwd * 2.3 - up * 0.6, sp1.lerp(sp0, 0.55) + fwd * 2.9, bn, 0.9)
	_line(sh - fwd * 0.8 + up * 0.3, sh + fwd * 2.6 + up * 0.1, bn, 0.8)


## A skeleton's skull at h: a round cranium, a dark socket with a pinpoint of
## cold light, a nose hole, cheekbone and a grinning row of teeth; "jaw" (0..1)
## drops the jawbone. The archer wears a ragged hood over it, the rider a
## rusted iron cap with a nasal.
func _skull(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	var bn := _c("skin", col, mono)
	var bd := _c("bone2", col, mono)
	var jaw := clampf(float(p.get("jaw", 0.0)), 0.0, 1.0)
	if skelarcher:
		# the hood's back, falling in a ragged point behind the skull
		var hd := _c("helm", col, mono)
		var hs := sin(t * 5.0) * 0.6
		_poly([h + Vector2(-1.2, -3.9), h + Vector2(-7.2 - hf * 0.6, 1.4 + hs), h + Vector2(-5.6 - hf * 0.4, 3.4 + hs),
			h + Vector2(-4.6 - hf * 0.3, 2.2 + hs), h + Vector2(-3.4, 3.4)], hd)
		_circ(h + Vector2(-0.6, -0.5), 4.0, hd)
	_circ(h + Vector2(-0.3, -0.6), 3.2, bn)
	# the face: cheekbone and upper teeth, then the dropping jawbone
	_poly([h + Vector2(0.4, 0.6), h + Vector2(3.6, 0.2), h + Vector2(3.4, 2.2), h + Vector2(0.8, 2.4)], bn)
	var jd := Vector2(-0.3, 1.8) * jaw
	_poly([h + Vector2(-0.6, 1.8) + jd * 0.4, h + Vector2(3.2, 2.6) + jd, h + Vector2(2.8, 4.0) + jd, h + Vector2(0.4, 3.8) + jd * 0.6], bd)
	if not mono:
		var dk := Color(0.06, 0.04, 0.07, col.a)
		_circ(h + Vector2(1.8, -0.4), 1.15, dk)
		_line(h + Vector2(3.2, 0.8), h + Vector2(3.5, 1.6), dk, 0.6)
		_line(h + Vector2(0.9, 2.3), h + Vector2(3.3, 2.1), dk, 0.4)
		if jaw > 0.2:
			_poly([h + Vector2(0.9, 2.4), h + Vector2(3.3, 2.2), h + Vector2(3.2, 2.6) + jd, h + Vector2(0.6, 2.4) + jd * 0.6], dk)
		for k in 3:
			_line(h + Vector2(1.5 + k * 0.7, 2.0), h + Vector2(1.5 + k * 0.7, 2.6), bd, 0.3)
		var gl := _c("eye", col, mono)
		draw_circle(_tp(h + Vector2(2.0, -0.4)), 1.6, Color(gl.r, gl.g, gl.b, 0.3 * col.a))
		draw_rect(Rect2(_tp(h + Vector2(1.6, -0.7)), Vector2(1, 1)), gl)
		_line(h + Vector2(-2.2, -2.6), h + Vector2(-1.0, -1.2), bd, 0.4)  # a hairline crack
	if skelarcher:
		# the hood's front edge shading the brow
		_line(h + Vector2(-1.0, -3.9), h + Vector2(3.6, -2.4), _c("helm", col, mono), 1.4)
	elif skelpirate:
		_captain_hat(h, jd, hf, col, mono)
	elif mounted:
		# a rusted iron cap riveted at the brim, a nasal bar down over the nose hole
		var ic := _c("helm", col, mono)
		_poly([h + Vector2(-3.8, -1.0), h + Vector2(3.6, -1.8), h + Vector2(2.6, -3.8), h + Vector2(0.0, -4.8), h + Vector2(-2.8, -3.8)], ic)
		_line(h + Vector2(-3.8, -1.1), h + Vector2(3.7, -1.9), _c("rust", col, mono), 0.9)
		_line(h + Vector2(3.0, -1.8), h + Vector2(3.3, 0.8), ic, 0.9)
		if not mono:
			_circ(h + Vector2(-1.6, -1.4), 0.35, _c("rust", col, mono).lightened(0.3))
			_circ(h + Vector2(1.2, -1.7), 0.35, _c("rust", col, mono).lightened(0.3))


func _star(c: Vector2, s: float, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s * 0.22, 0), c + Vector2(0, s), c + Vector2(-s * 0.22, 0)]), col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-s, 0), c + Vector2(0, -s * 0.22), c + Vector2(s, 0), c + Vector2(0, s * 0.22)]), col)


## Figure space from a point already in node space (what _tp gives): for
## targets the battle passes in, so they stay put while the body tilts.
func _untp(v: Vector2) -> Vector2:
	return _pivot + (v - _base - _pivot).rotated(-_rot)


## Two slashed puffs along a sleeve from a to b.
func _puffs(a: Vector2, b: Vector2, c1: Color, c2: Color) -> void:
	var dd := (b - a).normalized()
	var pp := Vector2(-dd.y, dd.x)
	for f in [0.3, 0.66]:
		var q := a.lerp(b, f)
		_circ(q, 1.8, c1)
		_line(q - pp * 1.5 - dd * 0.4, q + pp * 1.5 + dd * 0.4, c2, 0.7)


## The Landsknecht's zweihander: a long wavy flamberge blade, a leather-bound
## ricasso with parrying lugs, a wide cross with curled ends and a long grip.
## "mord" turns it round: the hands on the blade, the cross out front to
## strike with like a hammer.
func _zwei(hand: Vector2, sw_d: Vector2, perp: Vector2, p: Dictionary, col: Color, mono: bool, echo: int) -> void:
	var mord := bool(p.get("mord", false))
	var d := -sw_d if mord else sw_d
	var g := hand + sw_d * 8.0 if mord else hand  # the cross
	var pr := Vector2(-d.y, d.x)
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s2 in [-1, 1]:
				var ed := d.rotated(deg_to_rad(s2 * i * 20.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(g, g + ed * 22.0, ec, 2.2)
	var bc := _c("blade", col, mono)
	var prev := g + d * 4.0
	for i in range(1, 13):
		var k := i / 12.0
		var q := g + d * (4.0 + 18.0 * k) + pr * sin(k * PI * 5.0) * 0.45 * (1.0 - k * 0.5)
		_line(prev, q, bc, 2.0 - k * 0.7)
		if not mono and i > 1 and i < 12:
			_line(prev + pr * 0.55, q + pr * 0.55, _c("blade_hi", col, mono), 0.5)
		prev = q
	_line(g, g + d * 4.0, _c("grip", col, mono), 1.7)  # the leather-bound ricasso
	_line(g + d * 4.0 + pr * 1.4, g + d * 4.0 - pr * 1.4, _c("gold", col, mono), 0.9)  # parrying lugs
	_line(g - d * 0.0, g - d * 5.5, _c("grip", col, mono), 1.8)
	_circ(g - d * 5.8, 1.0, _c("gold", col, mono))
	var gc := _c("gold", col, mono)
	_line(g + pr * 3.4, g - pr * 3.4, gc, 1.2)
	_line(g + pr * 3.4, g + pr * 3.8 + d * 1.0, gc, 0.9)
	_line(g - pr * 3.4, g - pr * 3.8 - d * 1.0, gc, 0.9)
	_tip = _tp(g) if mord else _tp(prev)


## The gazer: a floating ball of flesh with one huge eye, a crown of spines
## and a fringe of tentacles writhing below. It reads the shared pose keys as
## body language: "open" (casting) widens the eye and lights the iris; hurt
## and dodge squeeze it half shut, fallen closes it and drops it to the
## ground; "grab" (a node-space point) sends the two front tentacles out to
## coil round it; "stare" (0..1) floods the iris with light.
func _gazer(p: Dictionary, col: Color, mono: bool) -> void:
	var lean := float(p.get("lean", 0.0))
	var down := lean <= -35.0
	var open := bool(p.get("open", false))
	var stare := float(p.get("stare", 1.0 if open else 0.0))
	if down:
		_base.y += hover + 1.5
	_rot += deg_to_rad(lean * 0.3)
	var C := Vector2(0, -16.5)
	var R := 8.0
	var tc := _c("tent", col, mono)
	var sk := _c("skin", col, mono)
	var sk2 := _c("skin2", col, mono)
	# tentacles from the underside: the far ones first, darker
	var grab_at: Variant = p.get("grab", null)
	var order := [5, 3, 1, 4, 2, 0]
	for i in order:
		var ra := deg_to_rad(40.0 + i * 20.0)
		var root := C + Vector2.from_angle(ra) * R * 0.8
		var c2 := tc.darkened(0.25) if i % 2 == 1 else tc
		if grab_at is Vector2 and i < 2:
			_tentacle_to(root, _untp(grab_at) + Vector2(0, -1.5 + i * 3.0), c2, col, mono)
			continue
		var ang := deg_to_rad(90.0 + (i - 2.5) * (26.0 if down else 9.0))
		_tentacle(root, ang, 7.0 if down else 11.0 - absf(i - 2.5) * 0.8, i * 1.7, c2, col, mono)
	# spines along the crown
	var spc := _c("spine", col, mono)
	for i in 4:
		var sa := deg_to_rad(-160.0 + i * 28.0)
		var sb := C + Vector2.from_angle(sa) * (R - 0.6)
		_poly([sb + Vector2.from_angle(sa + 1.4) * 1.0, sb + Vector2.from_angle(sa) * (3.4 - i * 0.3), sb + Vector2.from_angle(sa - 1.4) * 1.0], spc)
	# the body: darker underneath, warts on the back, a sheen on top
	_circ(C + Vector2(0, 0.6), R, sk2)
	_circ(C + Vector2(0, -0.5), R - 0.7, sk)
	for w in [Vector2(-5.0, -2.0), Vector2(-3.6, 2.6), Vector2(-6.0, 1.4)]:
		_circ(C + w, 0.9, sk2)
	if not mono:
		_circ(C + Vector2(-2.2, -5.2), 1.4, sk.lightened(0.25))
	# the eye
	var E := C + Vector2(2.6, -0.6)
	_eye = _tp(E)
	var er := 5.6 if open else 5.0
	_circ(E, er + 0.7, sk2)
	_circ(E, er, _c("sclera", col, mono))
	if not mono:
		var vc := _c("vein", col, mono)
		for va in [-2.3, 2.5, 3.3]:
			var v0 := E + Vector2.from_angle(va) * er
			_line(v0, v0 - Vector2.from_angle(va + 0.3) * 1.8, vc, 0.4)
	var I := E + Vector2(1.2, 0.0)
	var ic := _c("iris", col, mono)
	if not mono and stare > 0.0:
		draw_circle(_tp(I), 9.0 * stare, Color(ic.r, ic.g, ic.b, 0.22 * stare * col.a))
	_circ(I, 3.0, ic)
	if not mono:
		_circ(I + Vector2(0.4, 0.4), 2.2, ic.darkened(0.2))
		var pw := 0.6 if stare > 0.5 else 0.9
		_poly([I + Vector2(-pw, 0), I + Vector2(0, -2.4), I + Vector2(pw, 0), I + Vector2(0, 2.4)], _c("pupil", col, mono))
		draw_rect(Rect2(_tp(I + Vector2(-1.4, -1.6)), Vector2(1, 1)), Color(1, 1, 1, col.a))
	# the lid: squeezed by pain, closed when down, and a blink now and then
	var lid := 1.0 if down else (0.55 if lean < -15.0 else 0.0)
	var bl := fmod(t + 1.3, 3.7)
	if bl < 0.14:
		lid = maxf(lid, 1.0 - absf(bl - 0.07) / 0.07)
	if open:
		lid = 0.0
	if lid > 0.02:
		var r2 := er + 0.4
		var dy := clampf(-1.0 + 2.0 * lid, -1.0, 1.0)
		var a0 := PI - asin(dy)
		var a1 := TAU + asin(dy)
		var lp := []
		for k in 11:
			lp.append(E + Vector2.from_angle(lerpf(a0, a1, k / 10.0)) * r2)
		if lp.size() >= 3:
			_poly_safe(lp, sk)
		_line(lp[0], lp[lp.size() - 1], sk2.darkened(0.3), 0.7)
	_tip = _tp(I + Vector2(3.0, 0))


## One writhing tentacle hanging from root: tapered segments with a few
## pale suckers along the inside.
func _tentacle(root: Vector2, ang: float, ln: float, ph: float, c: Color, col: Color, mono: bool) -> void:
	var n := 7
	var q := root
	var seg := ln / n
	for k in n:
		var f := float(k + 1) / n
		var a := ang + sin(t * 3.0 + ph + f * 3.0) * 0.45 * f
		var nq := q + Vector2.from_angle(a) * seg
		_line(q, nq, c, lerpf(2.0, 0.6, f))
		if not mono and k % 2 == 1 and k < n - 1:
			_circ(nq + Vector2.from_angle(a + PI / 2.0) * 0.6, 0.35, _c("sucker", col, mono))
		q = nq


## A tentacle stretched from root out to T, coiled twice around it.
func _tentacle_to(root: Vector2, T: Vector2, c: Color, col: Color, mono: bool) -> void:
	var prev := root
	for k in range(1, 11):
		var f := k / 10.0
		var q := root.lerp(T, f) + Vector2(0, sin(f * PI) * 3.0 + sin(t * 8.0 + f * 5.0) * 0.5)
		_line(prev, q, c, lerpf(2.0, 0.9, f))
		prev = q
	for k in 2:
		_ellipse(T + Vector2(0, -1.0 + k * 2.2), 3.2, 1.0, c, 0.9)


## The pharaoh's sceptre: a long gold-banded lapis staff with a forked foot,
## crowned with a golden ankh.
func _was_sceptre(hand: Vector2, sw_d: Vector2, col: Color, mono: bool, echo: int) -> void:
	var pr := Vector2(-sw_d.y, sw_d.x)
	var gc := _c("gold", col, mono)
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s2 in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s2 * i * 22.0))
				var ec: Color = pal["gold"]
				ec.a = col.a * 0.4 / i
				_line(hand - ed * 11.0, hand + ed * 14.0, ec, 1.6)
	var lo := hand - sw_d * 11.0
	var top := hand + sw_d * 13.0
	_line(lo, top, _c("grip", col, mono), 1.5)
	for k in [-8.0, -2.0, 4.0, 10.0]:
		_line(hand + sw_d * k, hand + sw_d * (k + 1.2), gc, 1.9)
	_line(lo, lo - sw_d * 1.6 + pr * 1.2, gc, 0.8)
	_line(lo, lo - sw_d * 1.6 - pr * 1.2, gc, 0.8)
	# the ankh: a crossbar and a loop above it
	_line(top + pr * 2.4, top - pr * 2.4, gc, 1.3)
	_ellipse(top + sw_d * 2.6, 1.5, 1.5, gc, 1.0)
	if not mono and echo == 0:
		draw_circle(_tp(top + sw_d * 2.0), 3.6, Color(1.0, 0.85, 0.4, 0.14 * col.a))
	_tip = _tp(top + sw_d * 4.2)


## The druid's staff: a gnarled oak branch, its head curling round a
## glowing green stone, young leaves sprouting along it.
func _oak_staff(hand: Vector2, sw_d: Vector2, col: Color, mono: bool, echo: int) -> void:
	var pr := Vector2(-sw_d.y, sw_d.x)
	var wc := _c("grip", col, mono)
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s2 in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s2 * i * 22.0))
				var ec: Color = pal["leaf"]
				ec.a = col.a * 0.4 / i
				_line(hand - ed * 11.0, hand + ed * 14.0, ec, 1.6)
	var lo := hand - sw_d * 11.0
	var mid := hand + sw_d * 5.0 + pr * 0.5
	var top := hand + sw_d * 13.0
	_line(lo, hand + pr * 0.2, wc, 1.6)
	_line(hand + pr * 0.2, mid, wc, 1.6)
	_line(mid, top, wc, 1.5)
	# the crook curling round the stone
	_line(top, top + sw_d * 2.0 - pr * 1.6, wc, 1.2)
	_line(top + sw_d * 2.0 - pr * 1.6, top + sw_d * 3.8, wc, 1.0)
	_line(top + sw_d * 3.8, top + sw_d * 3.2 + pr * 1.6, wc, 0.9)
	var gem := top + sw_d * 2.0
	if not mono:
		draw_circle(_tp(gem), 3.8 + sin(t * 4.0) * 0.4, Color(0.5, 1.0, 0.45, 0.16 * col.a))
	_circ(gem, 1.0, _c("orb", col, mono))
	if not mono:
		draw_rect(Rect2(_tp(gem + Vector2(-0.4, -0.4)), Vector2(1, 1)), Color(0.9, 1, 0.85, col.a))
	var lf := _c("leaf", col, mono)
	for k in [[-3.0, 1.0], [6.0, -1.0], [10.0, 1.0]]:
		var b := hand + sw_d * float(k[0])
		var sd := float(k[1])
		_poly([b, b + pr * sd * 1.8 + sw_d * 0.6, b + pr * sd * 2.6 + sw_d * 2.0, b + pr * sd * 0.6 + sw_d * 1.6], lf)
	_tip = _tp(top + sw_d * 3.8)


## The blacksmith's forge hammer: a stout wooden handle and a heavy square
## steel head; "hot" sets it glowing from the forge.
func _hammer(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int, hot: bool) -> void:
	var Hh := hand + sw_d * 11.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s2 in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s2 * i * 16.0))
				var ec: Color = pal["iron"]
				ec.a = col.a * 0.35 / i
				_line(hand + ed * 10.0, hand + ed * 12.0, ec, 4.0)
	_line(hand - sw_d * 5.0, Hh, _c("grip", col, mono), 1.6)
	var hc := _c("iron", col, mono)
	if hot and not mono:
		draw_circle(_tp(Hh + perp * 0.8), 5.0, Color(1.0, 0.5, 0.15, 0.22 * col.a))
		hc = Color(1.0, 0.45, 0.15, col.a).lerp(hc, 0.25)
	_poly([Hh - perp * 2.2 - sw_d * 1.6, Hh + perp * 3.6 - sw_d * 1.6, Hh + perp * 3.6 + sw_d * 1.8, Hh - perp * 2.2 + sw_d * 1.8], hc)
	_line(Hh + perp * 3.4 - sw_d * 1.6, Hh + perp * 3.4 + sw_d * 1.8, hc.lightened(0.3), 0.8)
	_line(Hh - perp * 2.0 - sw_d * 1.6, Hh - perp * 2.0 + sw_d * 1.8, hc.darkened(0.3), 0.6)
	_tip = _tp(Hh + perp * 3.8)


## The tiger: a long heavy striped body, thick legs, a round head with small
## round ears and a white ruff, a long ringed tail. Bear pose keys (rise,
## maw, dip, lunge, paw, down, gallop) and howl (a roar, head up).
func _tiger(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.2 if gallop else 0.0
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var howl := float(p.get("howl", 0.0))
	var down := float(p.get("down", 0.0))
	var paw := float(p.get("paw", 0.0))
	var fur := _c("horse", col, mono)
	var fur2 := _c("horse2", col, mono)
	var pale := _c("belly", col, mono)
	var dark := _c("mane", col, mono)
	var breath := sin(t * 2.6) * 0.4
	_base.x += float(p.get("lunge", 0.0))
	_base.y += down * 5.0
	var r0 := _rot
	var leg := 11.0 - down * 7.0
	_pivot = Vector2(-9, -10)
	# the long tail, low and curling up at the end, ringed in black
	var tw := sin(t * 2.2) * 1.5 + (2.5 if gallop else 0.0)
	var tp := [Vector2(-13, -19), Vector2(-18, -17.5), Vector2(-22, -15 + tw * 0.4), Vector2(-26, -15 + tw),
		Vector2(-28, -18 + tw), Vector2(-28.5, -21 + tw * 0.6)]
	for i in tp.size() - 1:
		_line(tp[i], tp[i + 1], dark if (i % 2 == 1 or i == tp.size() - 2) else fur, 1.9 - i * 0.12)
	# far legs
	_tleg2(Vector2(-8, -14), ph + 0.5, gallop, leg, fur2, dark)
	_rot = r0 - rise * deg_to_rad(45.0)
	_tleg2(Vector2(7, -14), ph, gallop, leg, fur2, dark)
	# body, pale belly, stripes down the flank
	_poly([Vector2(-14, -17), Vector2(-12, -22), Vector2(-3, -23.5 + breath), Vector2(6, -24 + breath),
		Vector2(11, -21), Vector2(11, -14), Vector2(5, -12), Vector2(-5, -13), Vector2(-13, -12.5)], fur)
	_poly([Vector2(-9, -13.4), Vector2(5, -12.4), Vector2(10.5, -14.5), Vector2(10.5, -12.8), Vector2(5, -11.6), Vector2(-9, -12.4)], pale)
	for k in 6:
		var sx := -11.0 + k * 3.6
		var top := Vector2(sx, -22.8 + (0.0 if k < 4 else -0.6) + breath)
		_line(top, top + Vector2(1.2 + (k % 2) * 0.6, 4.0 + (k % 3) * 1.4), dark, 0.9)
	# head: neck, ruff, skull, ears, brow stripes, muzzle, jaw
	var ha := -howl * deg_to_rad(40.0) + dip * deg_to_rad(20.0)
	var neck := Vector2(8, -21)
	var H := func(v: Vector2) -> Vector2: return neck + (v - neck).rotated(ha)
	_poly([Vector2(4, -23), H.call(Vector2(11, -27)), H.call(Vector2(14, -24)), Vector2(10, -16)], fur)
	_poly([H.call(Vector2(10.4, -25)), H.call(Vector2(11.2, -20.6)), H.call(Vector2(15, -22.4)), H.call(Vector2(13, -25))], pale)
	var h: Vector2 = H.call(Vector2(13.5, -25.5))
	_circ(h, 3.8, fur)
	_circ(H.call(Vector2(11.4, -29.0)), 1.3, dark)
	_circ(H.call(Vector2(14.4, -29.4)), 1.3, fur)
	_circ(H.call(Vector2(14.4, -29.2)), 0.6, pale)
	_line(H.call(Vector2(12.0, -28.6)), H.call(Vector2(12.8, -27.2)), dark, 0.6)
	_line(H.call(Vector2(13.8, -28.8)), H.call(Vector2(14.0, -27.4)), dark, 0.6)
	_line(H.call(Vector2(10.2, -26.2)), H.call(Vector2(12.0, -25.4)), dark, 0.6)
	_line(H.call(Vector2(10.6, -24.0)), H.call(Vector2(12.2, -23.8)), dark, 0.5)
	var hinge: Vector2 = H.call(Vector2(15, -23.6))
	var jd: Vector2 = (H.call(Vector2(20, -23.6)) - hinge).normalized().rotated(maw * 0.6)
	var jp := Vector2(-jd.y, jd.x)
	var up_tip: Vector2 = H.call(Vector2(19.6, -24.4))
	if maw > 0.15 and not mono:
		_poly([hinge, up_tip, hinge + jd * 5.0 + jp * 0.8], Color(0.45, 0.08, 0.1, col.a))
		for i in 2:
			var tx: Vector2 = H.call(Vector2(16.6 + i * 2.4, -24.2))
			_poly([tx, tx + (up_tip - hinge).normalized() * 0.8, tx + jp * 2.0], Color(1, 0.98, 0.9, col.a))
	_poly([H.call(Vector2(14, -26.8)), H.call(Vector2(19.8, -25.8)), H.call(Vector2(19.8, -24.0)), H.call(Vector2(14.5, -23.8))], fur)
	_poly([H.call(Vector2(16, -25.4)), H.call(Vector2(19.8, -25.2)), H.call(Vector2(19.8, -24.0)), H.call(Vector2(16, -23.9))], pale)
	_circ(H.call(Vector2(19.8, -25.6)), 0.8, dark)
	_poly([hinge, hinge + jd * 5.0, hinge + jd * 4.6 + jp * 1.5, hinge + jp * 1.6], pale)
	if not mono:
		draw_rect(Rect2(_tp(H.call(Vector2(15.0, -26.8))), Vector2(1, 1)), _c("eye", col, mono))
	_tip = _tp(hinge + jd * 5.0)
	_eye = _tp(H.call(Vector2(15.0, -26.8)))
	# near legs: the near forepaw can be raised to strike
	if paw > 0.05:
		var top2 := Vector2(5, -14)
		var foot := top2 + Vector2(lerpf(0.0, 7.0, paw), lerpf(leg, 2.0, paw))
		_line(top2, foot, fur, 3.0)
		_circ(foot, 1.7, fur)
		_claws(foot + Vector2(1.6, 0), col, mono)
	else:
		_tleg2(Vector2(5, -14), ph + 0.5, gallop, leg, fur, dark)
	_rot = r0
	_pivot = Vector2(-9, -10)
	_tleg2(Vector2(-10, -14), ph, gallop, leg, fur, dark)


## The basilisk: a giant serpent, its coils along the ground behind and its
## forebody reared up in an S to a wedge head crowned with crimson spines.
## Reads the beast pose keys: rise (head drawn back to strike), dip (head
## low and forward), lunge (the neck shoots forward), maw (jaw open),
## howl (head tilted up), gallop (the body ripples), down (collapsed).
func _basilisk(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var howl := float(p.get("howl", 0.0))
	var down := float(p.get("down", 0.0))
	var lunge := float(p.get("lunge", 0.0))
	var sc := _c("horse", col, mono)
	var sc2 := _c("horse2", col, mono)
	var bel := _c("belly", col, mono)
	var crest := _c("mane", col, mono)
	_pivot = Vector2(-4, -6)
	var sway := sin(t * 2.0) * 1.0
	var hx := 13.0 + lunge * 1.4 + dip * 5.0 - rise * 4.0
	var hy := -31.0 - rise * 6.0 + dip * 12.0 + down * 26.0 + sway
	var head := Vector2(hx, hy)
	# the spine, tail tip to the base of the neck, then the neck in an S
	var pts := []
	var ws := [1.0, 2.2, 3.6, 5.0, 6.0, 6.6, 6.6]
	var gx := [-30.0, -24.0, -17.0, -10.0, -3.0, 3.0, 6.0]
	var gy := [-1.5, -2.2, -3.0, -3.4, -3.6, -4.4, -9.0]
	for i in gx.size():
		var wv := sin(t * 11.0 - i * 1.3) * 1.6 if gallop else sin(t * 2.0 - i * 0.9) * 0.4
		pts.append(Vector2(gx[i], gy[i] + wv * (1.0 if i < 6 else 0.3)))
	var n0: Vector2 = pts[pts.size() - 1]
	var m1 := Vector2(n0.x - 5.0 + (hx - n0.x) * 0.05, n0.y + (hy - n0.y) * 0.5)
	var m2 := Vector2(hx - 2.0 + sway * 0.5, hy + 7.0)
	pts.append(m1)
	pts.append(m2)
	pts.append(head - Vector2(1.0, -0.6))
	ws.append_array([6.0, 5.0, 4.0])
	for i in range(pts.size() - 1):
		_line(pts[i], pts[i + 1], sc, (ws[i] + ws[i + 1]) * 0.5)
		_circ(pts[i + 1], ws[i + 1] * 0.5, sc)
	if not mono:
		# a pale belly along the underside and up the throat, dark chevrons on the back
		for i in range(1, pts.size() - 2):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var nrm := (b - a).normalized().orthogonal()
			if i < 5:
				if nrm.y < 0.0:
					nrm = -nrm
			elif nrm.x < 0.0:
				nrm = -nrm
			_line(a + nrm * ws[i] * 0.3, b + nrm * ws[i + 1] * 0.3, bel, ws[i + 1] * 0.32)
			var mm: Vector2 = (a + b) * 0.5 - nrm * ws[i] * 0.18
			var dd := (b - a).normalized()
			_line(mm - dd * 1.0 - nrm * 0.8, mm + dd * 0.4, sc2, 0.6)
			_line(mm - dd * 1.0 + nrm * 0.8, mm + dd * 0.4, sc2, 0.6)
	# the head: a wedge skull, the jaw dropping open, fangs, a crown of spines
	var hd := (head - m2).normalized().rotated(-howl * 0.7 + dip * 0.35)
	hd = hd.lerp(Vector2(1, 0), 0.55).normalized()
	var hn := Vector2(hd.y, -hd.x)
	var hz := 1.3
	hd *= hz
	hn *= hz
	var hinge := head - hd * 1.4 - hn * 1.0
	var jd := hd.rotated(maw * 0.75)
	var jn := Vector2(jd.y, -jd.x)
	if maw > 0.15 and not mono:
		_poly([hinge, head + hd * 6.0 - hn * 0.6, hinge + jd * 6.6], Color(0.5, 0.08, 0.1, col.a))
		for k in 2:
			var fb := head + hd * (3.6 + k * 1.6) - hn * 0.5
			_poly([fb - hd * 0.4, fb + hd * 0.4, fb - hn * (1.9 - k * 0.5)], Color(1, 0.98, 0.9, col.a))
	_poly([hinge + jn * 0.6, hinge + jd * 7.0 + jn * 0.2, hinge + jd * 6.6 - jn * 1.0, hinge - jn * 1.2], sc)
	_poly([head - hd * 2.8 + hn * 2.6, head + hd * 2.0 + hn * 2.4, head + hd * 6.4 + hn * 0.7, head + hd * 6.4 - hn * 0.6,
		head - hd * 1.6 - hn * 1.4, head - hd * 3.2 + hn * 0.4], sc)
	if not mono:
		_line(head + hd * 1.0 + hn * 2.2, head + hd * 5.6 + hn * 0.8, sc2, 0.6)
	for k in 3:
		var cb := head - hd * (0.4 + k * 1.3) + hn * 2.3
		_poly([cb - hd * 0.7, cb + hd * 0.5, cb + hn * (3.8 - k * 0.6) - hd * (1.4 + k * 0.7)], crest)
	var eye := head + hd * 2.4 + hn * 1.1
	_eye = _tp(eye)
	if not mono:
		var eg := _c("eye", col, mono)
		draw_circle(_tp(eye), 2.0 if p.get("open", false) else 1.2, Color(eg.r, eg.g, eg.b, 0.35 * col.a))
		draw_rect(Rect2(_tp(eye), Vector2(1, 1)), eg)
		draw_rect(Rect2(_tp(eye + hn * 0.25), Vector2(1, 1)), eg)
	_tip = _tp(head + hd * 6.4)


## The cockatrice: a cock's body of russet plumage on two scaly legs, a
## red comb and wattles, a sharp beak, leathery green wings and a serpent's
## tail ending in a barb. Beast pose keys: dip / lunge (the neck pecks
## forward), maw (beak open), rise (rears, wings up), paw (a talon raked
## forward), gallop (running, wings beating), down (collapsed).
func _cockatrice(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var howl := float(p.get("howl", 0.0))
	var down := float(p.get("down", 0.0))
	var lunge := float(p.get("lunge", 0.0))
	var paw := float(p.get("paw", 0.0))
	var ph := t * 3.8 if gallop else 0.0
	var pk := clampf(dip * 0.8 + maxf(0.0, lunge) / 8.0 * 0.7 - howl * 0.5, 0.0, 1.0)
	var bc := _c("horse", col, mono)
	var bc2 := _c("horse2", col, mono)
	var belly := _c("belly", col, mono)
	var lc := _c("talon", col, mono)
	var red := _c("mane", col, mono)
	var tl := _c("tail", col, mono)
	_base.x += lunge * 0.6
	_base.y += down * 6.0 + 10.0  # a cock's short legs: the body sits low
	_pivot = Vector2(-2, -24)
	_rot -= rise * deg_to_rad(18.0)
	var bob := sin(t * (12.0 if gallop else 3.0)) * (1.2 if gallop else 0.4)
	var flap := sin(t * (15.0 if gallop or rise > 0.3 else 2.6)) * (0.8 if gallop or rise > 0.3 else 0.25)
	# the serpent tail: out behind, down, and curling up to a barbed tip
	var tw := sin(t * 3.0) * 1.0
	var tp := [Vector2(-10, -27), Vector2(-15, -25 + tw * 0.3), Vector2(-20, -20 + tw * 0.6), Vector2(-22, -14 + tw),
		Vector2(-19.5, -9 + tw), Vector2(-16, -10 + tw * 0.8)]
	for i in tp.size() - 1:
		_line(tp[i], tp[i + 1], tl, 3.2 - i * 0.5)
		_circ(tp[i + 1], (3.2 - i * 0.5) * 0.5, tl)
	var tt: Vector2 = tp[tp.size() - 1]
	_poly([tt + Vector2(-1.4, 1.4), tt + Vector2(2.8, -1.6), tt + Vector2(0.6, 2.2)], red)
	# far wing and far leg
	_backwing(Vector2(-1, -31), flap + 0.35 + rise * 0.5, 0.62, _c("wing2", col, mono), _c("bone", col, mono))
	_cockleg(Vector2(0, -24), ph + 0.5, gallop, 0.0, bc2, lc.darkened(0.3) if not mono else lc, col, mono)
	# the body, a fat round cock's breast
	_poly([Vector2(-11, -28), Vector2(-8, -33), Vector2(-1, -34.5), Vector2(5, -33), Vector2(9, -29),
		Vector2(8, -25), Vector2(2, -22.4), Vector2(-6, -23), Vector2(-10.5, -25)], bc)
	_poly_safe([Vector2(-4, -22.8), Vector2(2, -22.4), Vector2(8, -25.5), Vector2(8.8, -29.5), Vector2(5, -25), Vector2(-3, -24.4)], belly)
	# hackle feathers down the neck
	var nb := Vector2(5.5, -31)
	var hd := Vector2(10, -42 + bob).lerp(Vector2(20, -31), pk)
	hd += Vector2(-1.0, -2.0) * howl
	var nm := nb.lerp(hd, 0.5) + Vector2(-1.2, 0)
	_line(nb, nm, bc, 4.6)
	_line(nm, hd, bc, 3.6)
	if not mono:
		for k in 3:
			var hq := nb.lerp(hd, 0.25 + k * 0.22)
			_line(hq + Vector2(-1.2, -0.4), hq + Vector2(-3.2 - k * 0.3, 2.6), _c("horse2", col, mono), 0.9)
	# head: a red comb, a short sharp beak that opens, wattles, a glaring eye
	var hdir := Vector2(1, 0).rotated(lerpf(0.0, 0.7, pk) - howl * 0.6)
	var hn := Vector2(-hdir.y, hdir.x)
	_circ(hd, 2.6, bc)
	for k in 3:
		_circ(hd - hn * (2.4 + (1 - absf(k - 1)) * 0.6) + hdir * (1.2 - k * 1.3), 1.2, red)
	var bk := _c("beak", col, mono)
	var bjd := hdir.rotated(maw * 0.5)
	_poly([hd + hdir * 1.6 - hn * 1.3, hd + hdir * 5.4 - hn * 0.1, hd + hdir * 1.8 + hn * 0.1], bk)
	_poly([hd + hdir * 1.6 + hn * 0.3, hd + bjd * 4.6 + hn * 0.4, hd + hdir * 1.4 + hn * 1.2], bk.darkened(0.15) if not mono else bk)
	_poly([hd + hdir * 0.8 + hn * 1.6, hd + hdir * 2.0 + hn * 1.6, hd + hdir * 1.2 + hn * 3.8, hd + hdir * 0.2 + hn * 3.2], red)
	var eye := hd + hdir * 0.6 - hn * 0.8
	_eye = _tp(eye)
	if not mono:
		var eg := _c("eye", col, mono)
		draw_circle(_tp(eye), 1.4 if p.get("open", false) else 0.9, Color(eg.r, eg.g, eg.b, 0.35 * col.a))
		draw_rect(Rect2(_tp(eye), Vector2(1, 1)), eg)
	_tip = _tp(hd + hdir * 5.4)
	# near wing and near leg (which rakes with "paw")
	_backwing(Vector2(-2, -31), flap + rise * 0.5, 0.62, _c("wing", col, mono), _c("bone", col, mono))
	_cockleg(Vector2(-3, -24), ph, gallop, paw, bc, lc, col, mono)


## A cock's leg: a feathered thigh, a short scaly shank with a spur, three
## toes; rake kicks it forward, spur and talons first.
func _cockleg(top: Vector2, phase: float, gallop: bool, rake: float, thigh: Color, lc: Color, col: Color, mono: bool) -> void:
	var sw := sin(phase * TAU) * 5.0 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 3.0 if gallop else 0.0
	var knee := top + Vector2(1.5 + sw * 0.4, 4.0)
	var foot := top + Vector2(sw, 14.0 - lift)
	var toe := Vector2(1, 0)
	if rake > 0.0:
		knee = knee.lerp(top + Vector2(5, 2), rake)
		foot = foot.lerp(top + Vector2(12, 4), rake)
		toe = toe.lerp(Vector2(0.6, -0.8), rake).normalized()
	_line(top, knee, thigh, 3.6)
	_line(knee, foot, lc, 1.4)
	_line(knee.lerp(foot, 0.6), knee.lerp(foot, 0.6) - toe * 1.6 + Vector2(0, 0.4), lc, 0.7)
	_line(foot, foot + toe * 3.0, lc, 1.0)
	_line(foot, foot + toe.rotated(-0.6) * 2.4, lc, 0.9)
	_line(foot, foot - toe * 1.5, lc, 0.9)


func _tleg2(top: Vector2, phase: float, gallop: bool, ln: float, c: Color, dark: Color) -> void:
	var sw := sin(phase * TAU) * 6.0 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 4.0 if gallop else 0.0
	var knee := top + Vector2(sw * 0.5 - 0.8, ln * 0.5)
	var foot := top + Vector2(sw, ln - lift)
	_line(top, knee, c, 3.4)
	_line(knee, foot, c, 2.6)
	var sq := knee.lerp(foot, 0.3)
	_line(sq - Vector2(1.2, 0), sq + Vector2(1.2, 0), dark, 0.6)
	_poly([foot + Vector2(-1.4, -1.0), foot + Vector2(2.6, -1.0), foot + Vector2(2.8, 0.8), foot + Vector2(-1.4, 0.8)], c)


## The judge's gavel, swollen to a war maul: a turned handle and a
## barrel-shaped head bound in brass, a striking face at each end.
func _gavel(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var G := hand + sw_d * 12.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s2 in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s2 * i * 16.0))
				var ec: Color = pal["wood"]
				ec.a = col.a * 0.35 / i
				_line(hand + ed * 11.0, hand + ed * 13.0, ec, 5.0)
	_line(hand - sw_d * 4.0, G, _c("grip", col, mono), 1.3)
	_circ(hand - sw_d * 4.4, 0.8, _c("grip", col, mono))
	var wd := _c("wood", col, mono)
	_poly([G - perp * 4.2 - sw_d * 2.2, G + perp * 4.2 - sw_d * 2.2, G + perp * 4.2 + sw_d * 2.2, G - perp * 4.2 + sw_d * 2.2], wd)
	_poly([G + perp * 4.2 - sw_d * 2.6, G + perp * 5.0 - sw_d * 2.6, G + perp * 5.0 + sw_d * 2.6, G + perp * 4.2 + sw_d * 2.6],
		wd if mono else wd.lightened(0.15))
	_poly([G - perp * 4.2 - sw_d * 2.6, G - perp * 5.0 - sw_d * 2.6, G - perp * 5.0 + sw_d * 2.6, G - perp * 4.2 + sw_d * 2.6],
		wd if mono else wd.darkened(0.15))
	var gb := _c("gold", col, mono)
	for k in [-2.4, 2.4]:
		_line(G + perp * k - sw_d * 2.3, G + perp * k + sw_d * 2.3, gb, 0.7)
	_tip = _tp(G + perp * 5.0)


## A leathery bat wing on a humanoid's back: an arm bone to the wrist, three
## long fingers, the membrane scalloped between them.
func _backwing(root: Vector2, flap: float, sc: float, c: Color, bc: Color) -> void:
	var d := Vector2.from_angle(deg_to_rad(-142.0 + flap * 40.0))
	var wrist := root + d * 12.0 * sc
	var f1 := wrist + d.rotated(-0.45) * 14.0 * sc
	var f2 := wrist + d.rotated(0.45) * 12.0 * sc
	var f3 := wrist + d.rotated(1.25) * 10.0 * sc
	var s1 := wrist.lerp((f1 + f2) * 0.5, 0.6)
	var s2 := wrist.lerp((f2 + f3) * 0.5, 0.6)
	var back := root + d.rotated(1.9) * 6.0 * sc
	_fan([root, wrist, f1, s1, f2, s2, f3, back], c)
	_line(root, wrist, bc, 1.1)
	_line(wrist, f1, bc, 0.7)
	_line(wrist, f2, bc, 0.6)
	_line(wrist, f3, bc, 0.5)
	_circ(wrist, 0.7, bc)


## The slime: a quivering dome of translucent green goo with a darker core,
## bubbles and a lost bone drifting inside, two beady eyes and a wide mouth.
## Bear pose keys: rise stretches it tall, dip squashes it, lunge leans it
## forward, maw opens the mouth, paw throws out a pseudopod, gallop bounces
## it along, down melts it into a puddle.
func _slime(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var rise := float(p.get("rise", 0.0))
	var dip := float(p.get("dip", 0.0))
	var maw := float(p.get("maw", 0.0))
	var paw := float(p.get("paw", 0.0))
	var down := float(p.get("down", 0.0))
	var lean := float(p.get("lunge", 0.0)) * 0.9
	var wob := sin(t * 5.0) * 0.5
	var sq := 0.0
	if gallop:
		var ph := fmod(t * 2.2, 1.0)
		_base.y -= sin(ph * PI) * 6.0
		sq = 1.0 - sin(ph * PI)
	var hh := (15.0 + rise * 7.0 - dip * 4.0 - sq * 3.0 + wob) * (1.0 - down * 0.8)
	var ww := (10.0 - rise * 1.6 + dip * 2.4 + sq * 2.0 - wob * 0.6) * (1.0 + down * 0.7)
	var goo := _c("goo", col, mono)
	var core := _c("goo2", col, mono)
	if not mono:
		goo.a *= 0.9
		core.a *= 0.6
	var body := []
	for i in 15:
		var a := PI * i / 14.0
		var sn := sin(a)
		body.append(Vector2(cos(a) * ww * (1.0 - 0.12 * sn) + lean * sn * sn, -pow(sn, 0.8) * hh))
	body.append(Vector2(-ww * 0.9, 0.6))
	body.append(Vector2(ww * 0.9, 0.6))
	_poly(body, goo)
	if slimey:
		# the little droplet curl on top, swaying
		var cs := sin(t * 3.0) * 0.8
		_poly([Vector2(-2.2 + lean * 0.6, -hh + 1.2), Vector2(2.4 + lean * 0.6, -hh + 1.0), Vector2(0.6 + lean * 0.7 + cs, -hh - 2.6),
			Vector2(-1.4 + lean * 0.7 + cs * 1.4, -hh - 3.6)], goo)
	var cc := Vector2(lean * 0.4, -hh * 0.3)
	var inner := []
	for q in body:
		inner.append(cc + (Vector2(q) - cc) * 0.6)
	_poly(inner, core)
	var pod_end := Vector2(ww + lean, -hh * 0.45)
	if paw > 0.05:
		var ps := Vector2(ww * 0.6 + lean * 0.6, -hh * 0.45)
		pod_end = ps + Vector2(9.0 * paw, -7.0 * paw)
		_line(ps, pod_end, goo, 3.4)
		_circ(pod_end, 2.0, goo)
	if not mono and slimey:
		_slimey_face(hh, ww, lean, maw, col, mono)
		_line(Vector2(-ww * 0.55 + lean * 0.5, -hh * 0.7), Vector2(-ww * 0.2 + lean * 0.7, -hh * 0.88), Color(1, 1, 1, 0.6 * col.a), 1.0)
	elif not mono:
		var bn := _c("bone", col, mono)
		bn.a *= 0.55
		var bd2 := Vector2.from_angle(t * 0.7) * 2.2
		var bcn := Vector2(-2.0 + lean * 0.3, -hh * 0.28)
		_line(bcn - bd2, bcn + bd2, bn, 0.7)
		_circ(bcn - bd2, 0.6, bn)
		_circ(bcn + bd2, 0.6, bn)
		for i in 3:
			var bph := fmod(t * 0.5 + i * 0.33, 1.0)
			_circ(Vector2(-4.0 + i * 3.5 + lean * 0.5, -1.0 - bph * hh * 0.8), 0.5 + (i % 2) * 0.3,
				Color(0.8, 1.0, 0.8, col.a * 0.5 * (1.0 - bph)))
		_line(Vector2(-ww * 0.55 + lean * 0.5, -hh * 0.7), Vector2(-ww * 0.2 + lean * 0.7, -hh * 0.88), Color(1, 1, 1, 0.55 * col.a), 1.2)
		_circ(Vector2(-ww * 0.62 + lean * 0.45, -hh * 0.55), 0.5, Color(1, 1, 1, 0.5 * col.a))
		var ey := _c("eye", col, mono)
		var e1 := Vector2(ww * 0.22 + lean * 0.8, -hh * 0.62)
		for e in [e1, e1 + Vector2(3.4, 0.3)]:
			_circ(e, 1.1, ey)
			draw_rect(Rect2(_tp(Vector2(e) + Vector2(-0.4, -1.0)), Vector2(1, 1)), Color(1, 1, 1, col.a))
		var m := Vector2(ww * 0.35 + lean * 0.8, -hh * 0.34)
		if maw > 0.1:
			_poly([m + Vector2(-2.4, 0), m + Vector2(2.6, -0.4), m + Vector2(2.0, 1.2 + maw * 2.6), m + Vector2(-1.6, 1.0 + maw * 2.2)], _c("mouth", col, mono))
		else:
			_line(m + Vector2(-1.6, 0.2), m + Vector2(2.2, 0.0), _c("mouth", col, mono), 0.5)
		if down < 0.5:
			_circ(Vector2(ww * 0.7, 0.4), 0.7, goo)
			_circ(Vector2(-ww * 0.5, 0.5), 0.6, goo)
	_tip = _tp(pod_end)
	_eye = _tp(Vector2(ww * 0.22 + lean * 0.8, -hh * 0.62))


## Slimey's face: two big round shiny eyes and a little smile (an open "o"
## when it bites).
func _slimey_face(hh: float, ww: float, lean: float, maw: float, col: Color, mono: bool) -> void:
	var ey := _c("eye", col, mono)
	var e1 := Vector2(ww * 0.12 + lean * 0.8, -hh * 0.55)
	for e in [e1, e1 + Vector2(4.4, 0.2)]:
		_circ(e, 1.7, ey)
		_circ(Vector2(e) + Vector2(-0.5, -0.6), 0.6, Color(1, 1, 1, col.a))
		draw_rect(Rect2(_tp(Vector2(e) + Vector2(0.5, 0.4)), Vector2(1, 1)), Color(1, 1, 1, 0.8 * col.a))
	var m := e1 + Vector2(2.2, 2.6)
	var mc := _c("mouth", col, mono)
	if maw > 0.1:
		_circ(m + Vector2(0, 0.4 + maw * 0.6), 0.8 + maw * 0.9, mc)
	else:
		_line(m + Vector2(-1.2, 0.0), m + Vector2(0.0, 0.7), mc, 0.5)
		_line(m + Vector2(0.0, 0.7), m + Vector2(1.2, 0.0), mc, 0.5)
	var bl := _c("blush", col, mono)
	bl.a *= 0.6
	_circ(e1 + Vector2(-1.6, 2.2), 0.8, bl)
	_circ(e1 + Vector2(6.2, 2.4), 0.8, bl)


## The mimic: an iron-bound wooden treasure chest whose lid is its jaw.
## Open, it shows a dark red maw ringed with fangs, an eye glinting in the
## dark and a long tongue. Bear pose keys: maw opens the lid, paw lashes
## the tongue out, rise lifts it on stubby clawed legs, dip squats it,
## lunge tips it forward, gallop hops it along, down topples it onto its
## back with the tongue lolling. Even shut, a few fangs peek out of the
## crack under the lid, and it breathes.
func _mimic(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var rise := float(p.get("rise", 0.0))
	var dip := float(p.get("dip", 0.0))
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	var paw := float(p.get("paw", 0.0))
	var down := float(p.get("down", 0.0))
	var lunge := float(p.get("lunge", 0.0))
	var breath := 0.5 + 0.5 * sin(t * 2.2)
	var hop := 0.0
	if gallop:
		var ph := fmod(t * 2.6, 1.0)
		hop = sin(ph * PI)
		_base.y -= hop * 5.0
		lunge += 2.0 * hop
	var tilt := lunge * 1.6 - down * 75.0
	_pivot = Vector2(9.0 if tilt >= 0.0 else -9.0, 0.0)
	_rot += deg_to_rad(tilt)
	var lift := rise * 4.0 + hop * 2.0
	var hb := 9.0 - dip * 1.6
	var by := -lift
	var ty := by - hb
	var hinge := Vector2(-9.0, ty)
	var op := deg_to_rad(maw * 72.0 + breath * 3.0 + paw * 10.0)
	var wood := _c("wood", col, mono)
	var wood2 := _c("wood2", col, mono)
	var iron := _c("iron", col, mono)
	var gold := _c("gold", col, mono)
	var fang := _c("fang", col, mono)
	# stubby clawed legs, when it rises up on them
	if lift > 0.4:
		var lc := _c("leg", col, mono)
		for x in [-6.0, 5.0]:
			_line(Vector2(x, by), Vector2(x + 1.0, -0.6), lc, 1.8)
			_line(Vector2(x + 1.0, -0.6), Vector2(x + 2.6, 0.0), lc, 0.8)
	# the open maw: the dark between the box rim and the lifted lid
	var lf := hinge + Vector2(18.0, 0.0).rotated(-op)
	_eye = _tp(hinge.lerp(Vector2(9.0, ty), 0.45).lerp(lf, 0.4))
	if op > 0.03:
		_poly([hinge, Vector2(9.0, ty), lf], _c("mouth", col, mono))
	if not mono and maw > 0.15:
		# the eye in the dark, and the gullet
		var ep := hinge.lerp(Vector2(9.0, ty), 0.45).lerp(lf, 0.4)
		var blink := 0.25 if fmod(t, 3.7) < 0.12 else 1.0
		var ec := _c("eye", col, mono)
		draw_circle(_tp(ep), 2.2, Color(ec.r, ec.g, ec.b, 0.25 * col.a))
		_circ(ep, 1.3 * blink, ec)
		_line(ep + Vector2(0, -0.9 * blink), ep + Vector2(0, 0.9 * blink), Color(0.05, 0.02, 0.02, col.a), 0.5)
	# the tongue: curled up inside at rest, lashing out with paw, lolling when down
	var tl := maxf(paw, down * 0.6) + maw * 0.25
	var tc := _c("tongue", col, mono)
	var tp0 := Vector2(-2.0, ty - 0.6)
	var tpts: Array = [tp0]
	for i in range(1, 9):
		var u := i / 8.0
		var x := lerpf(-2.0, 10.0 + tl * 16.0, u)
		var y := ty - 0.6 - sin(u * PI) * (1.5 + paw * 3.0) + u * u * (tl * 6.0 + down * 4.0) + sin(t * 6.0 + u * 4.0) * 0.4 * u
		tpts.append(Vector2(x, y))
	var tip: Vector2 = tpts[tpts.size() - 1]
	if tl > 0.12:
		for i in tpts.size() - 1:
			_line(tpts[i], tpts[i + 1], tc, lerpf(2.2, 1.2, float(i) / (tpts.size() - 1)))
		_circ(tip, 0.9, tc)
		_circ(tip + Vector2(0.4, 0.6), 0.7, tc)  # forked
		if not mono:
			_line(tpts[1], tpts[5], tc.darkened(0.25), 0.4)
	# the box: dark oak planks, two iron bands, gold corner caps and a lock plate
	_poly([Vector2(-9.0, by), Vector2(9.0, by), Vector2(9.0, ty), Vector2(-9.0, ty)], wood)
	if not mono:
		for k in 2:
			var yy := lerpf(ty, by, (k + 1) / 3.0)
			_line(Vector2(-9.0, yy), Vector2(9.0, yy), wood2, 0.5)
	for x in [-5.6, 5.6]:
		_line(Vector2(x, by), Vector2(x, ty), iron, 1.6)
	for c in [Vector2(-9.0, by), Vector2(9.0, by)]:
		_circ(Vector2(c) + Vector2(signf(c.x) * -0.6, -0.8), 1.1, gold)
	_poly([Vector2(-1.4, ty), Vector2(1.4, ty), Vector2(1.4, ty + 3.2), Vector2(0.0, ty + 4.0), Vector2(-1.4, ty + 3.2)], gold)
	if not mono:
		_circ(Vector2(0.0, ty + 1.4), 0.5, Color(0.06, 0.04, 0.02, col.a))
		_line(Vector2(0.0, ty + 1.6), Vector2(0.0, ty + 2.8), Color(0.06, 0.04, 0.02, col.a), 0.5)
	# fangs along the box rim, pointing up into the maw
	var fl := 0.55 + clampf(maw * 2.0, 0.0, 1.0) * 1.5
	for i in 6:
		var x := -6.6 + i * 2.8
		_poly([Vector2(x - 0.8, ty + 0.2), Vector2(x + 0.8, ty + 0.2), Vector2(x + 0.1, ty - fl)], fang)
	# the lid, swung open about its hinge, its own row of fangs along the edge
	var L := func(v: Vector2) -> Vector2: return hinge + v.rotated(-op)
	for i in 5:
		var x := 3.2 + i * 3.2
		var lp: Vector2 = L.call(Vector2(x, 0.0))
		var lq: Vector2 = L.call(Vector2(x + 1.6, 0.0))
		var ld: Vector2 = L.call(Vector2(x + 0.9, fl + 0.3))
		_poly([lp, lq, ld], fang)
	var lid: Array = []
	for v in [Vector2(0.0, 0.0), Vector2(18.0, 0.0), Vector2(18.0, -2.8), Vector2(16.6, -4.6), Vector2(13.0, -5.6), Vector2(9.0, -6.0),
			Vector2(5.0, -5.6), Vector2(1.4, -4.6), Vector2(0.0, -2.8)]:
		lid.append(L.call(v))
	_poly(lid, wood)
	if not mono:
		_line(L.call(Vector2(1.0, -3.6)), L.call(Vector2(17.0, -3.6)), wood2, 0.5)
		_line(L.call(Vector2(4.0, -5.2)), L.call(Vector2(10.0, -5.6)), wood.lightened(0.2), 0.5)
	for x in [3.4, 14.6]:
		_line(L.call(Vector2(x, 0.0)), L.call(Vector2(x, -5.4 + absf(x - 9.0) * 0.06)), iron, 1.6)
	_line(L.call(Vector2(0.0, 0.0)), L.call(Vector2(18.0, 0.0)), gold, 0.8)
	if not mono:
		var gh := _c("gold", col, mono).lightened(0.4)
		_circ(L.call(Vector2(16.2, -2.0)), 0.5, gh)
	_tip = _tp(tip if tl > 0.12 else lf)


## A ram's horn for the succubus: up from the brow, back over the crown and
## round in a tightening curl, tapering as it goes.
func _ram_horn(h: Vector2, c: Color) -> void:
	var cen := h + Vector2(-1.4, -4.4)
	var prev := cen + Vector2.from_angle(deg_to_rad(50.0)) * 3.0
	for i in range(1, 11):
		var nxt := cen + Vector2.from_angle(deg_to_rad(50.0 - i * 34.0)) * (3.0 - i * 0.2)
		_line(prev, nxt, c, 1.5 - i * 0.1)
		prev = nxt


## A clown's shoe: an enormous rounded red toe out in front of the foot.
func _clown_shoe(f: Vector2, col: Color, mono: bool, back: bool) -> void:
	var sc := _c("shoe", col, mono)
	if back and not mono:
		sc = sc.darkened(0.2)
	_poly([f + Vector2(-2.2, -1.4), f + Vector2(2.0, -1.8), f + Vector2(6.0, -1.6), f + Vector2(7.2, -0.2), f + Vector2(6.4, 0.9),
		f + Vector2(-2.0, 0.9)], sc)
	if not mono:
		_line(f + Vector2(3.4, -1.4), f + Vector2(6.0, -1.2), Color(1, 1, 1, 0.45 * col.a), 0.5)


## The clown's blunderbuss: a striped red barrel flaring to a bell mouth,
## a yellow stock.
func _clown_gun(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	var M := hand + sw_d * 13.0
	_poly([hand + perp * 0.8, hand - sw_d * 1.0 - perp * 1.4, hand - sw_d * 5.8 - perp * 2.6, hand - sw_d * 5.4 + perp * 0.6], _c("wood", col, mono))
	var gnc := _c("gun", col, mono)
	_line(hand - sw_d * 0.5, M - sw_d * 2.0, gnc, 2.2)
	for k in [3.0, 6.5]:
		_line(hand + sw_d * k - perp * 1.2, hand + sw_d * k + perp * 1.2, _c("gold", col, mono), 0.8)
	_poly([M - sw_d * 2.4 - perp * 1.1, M - sw_d * 2.4 + perp * 1.1, M + perp * 2.6, M - perp * 2.6], gnc)
	if not mono:
		_line(M - perp * 2.0, M + perp * 2.0, Color(0.1, 0.05, 0.05, col.a), 0.6)
		_circ(hand - sw_d * 0.6 + perp * 1.6, 0.6, _c("gold", col, mono))
	_tip = _tp(M)


## A great feathered wing on a harpy's back: the leading edge from the
## shoulder to the tip, the long flight feathers hanging scalloped below it.
func _featherwing(root: Vector2, flap: float, c: Color, sc: float = 1.0) -> void:
	var d := Vector2.from_angle(deg_to_rad(-142.0 + flap * 45.0)) * sc
	var n := Vector2(-d.y, d.x)
	var tip := root + d * 20.0
	_poly([root - n * 2.0, root + n * 2.0, root + d * 9.0 + n * 3.2, tip + n * 1.2, tip - n * 1.2, root + d * 16.0 - n * 5.6,
		root + d * 12.5 - n * 4.0, root + d * 8.5 - n * 6.2, root + d * 5.0 - n * 4.2, root + d * 1.5 - n * 4.8], c)
	_line(root, tip, c.darkened(0.15), 0.9)
	for k in 3:
		var fq := root + d * (5.0 + k * 4.0)
		_line(fq, fq - n * 4.2, c.darkened(0.12), 0.4)


## A harpy's leg below the knee: a fluff of feathers at the knee, a scaly
## shin, and a foot of hooked talons.
func _talonfoot(knee: Vector2, foot: Vector2, col: Color, mono: bool) -> void:
	var sc := _c("scale", col, mono)
	_line(knee.lerp(foot, 0.3), foot, sc, 1.3)
	_circ(knee + Vector2(0, 0.6), 1.7, _c("wing", col, mono))
	_line(foot, foot + Vector2(3.2, 0.4), sc, 0.9)
	_line(foot, foot + Vector2(2.4, -0.6), sc, 0.8)
	_line(foot, foot + Vector2(-1.8, 0.4), sc, 0.8)
	if not mono:
		var tl := Color(0.15, 0.12, 0.1, col.a)
		draw_rect(Rect2(_tp(foot + Vector2(3.4, 0.6)), Vector2(1, 1)), tl)
		draw_rect(Rect2(_tp(foot + Vector2(2.6, -0.4)), Vector2(1, 1)), tl)


## A fish or snake tail in place of legs: down from the hips to the ground,
## along it behind, and up again to the tip; a pale belly, rows of scales.
## The merman's ends in a forked fluke; the lamia's is longer and curls.
func _serpent_tail(hip: Vector2, col: Color, mono: bool) -> void:
	var tc := _c("tail", col, mono)
	var bc := _c("belly", col, mono)
	var wv := sin(t * 2.4)
	var ln := 1.35 if lamia or gorgon else 1.0
	var pts := [hip + Vector2(0, -1.0), hip + Vector2(1.6, 4.0), Vector2(2.4, -2.4), Vector2(-3.0, -1.8), Vector2(-9.0 * ln, -1.4 + wv * 0.5),
		Vector2(-14.0 * ln, -2.6 + wv), Vector2(-16.6 * ln, -6.0 + wv * 1.4)]
	var ws := [6.0, 5.6, 4.8, 4.2, 3.2, 2.2, 1.2]
	if lamia or gorgon:
		pts.append(Vector2(-15.0 * ln, -8.6 + wv * 1.2))
		ws.append(0.7)
	for i in range(pts.size() - 1):
		_line(pts[i], pts[i + 1], tc, (ws[i] + ws[i + 1]) * 0.5)
		_circ(pts[i + 1], ws[i + 1] * 0.5, tc)
	_circ(pts[0], ws[0] * 0.5, tc)
	if not mono:
		for i in range(1, 5):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var nrm := (b - a).normalized().orthogonal()
			if nrm.y < 0.0:
				nrm = -nrm
			_line(a + nrm * ws[i] * 0.32, b + nrm * ws[i + 1] * 0.32, bc, ws[i + 1] * 0.35)
		var sk := tc.darkened(0.22)
		for i in range(0, 5):
			var m: Vector2 = (Vector2(pts[i]) + Vector2(pts[i + 1])) * 0.5
			_line(m + Vector2(-0.6, -0.6), m + Vector2(0.6, -0.2), sk, 0.4)
	if merman:
		var e: Vector2 = pts[pts.size() - 1]
		var fc2 := _c("fin", col, mono)
		_poly_safe([e + Vector2(0.6, 0.6), e + Vector2(-2.6, -4.2 + wv), e + Vector2(-0.6, -1.4), e + Vector2(2.4, -4.6 - wv * 0.6), e + Vector2(1.4, 0.4)], fc2)


## The necromancer's staff: a black crooked shaft topped by a skull whose
## sockets burn green, a green flame licking up from it when he casts.
func _skull_staff(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	var top := hand + Vector2(0.4, -13.0)
	var st := _c("grip", col, mono)
	_line(hand + Vector2(-0.4, 7.0), hand, st, 1.1)
	_line(hand, hand + Vector2(-0.6, -7.0), st, 1.1)
	_line(hand + Vector2(-0.6, -7.0), top + Vector2(0, 1.8), st, 1.0)
	var bn := _c("bone", col, mono)
	_circ(top, 2.2, bn)
	_poly([top + Vector2(-0.8, 1.4), top + Vector2(1.8, 1.0), top + Vector2(1.4, 2.8), top + Vector2(-0.4, 2.8)], bn)
	if not mono:
		var g := _c("glow", col, mono)
		if open:
			draw_circle(_tp(top), 4.4, Color(g.r, g.g, g.b, 0.22 * col.a))
			for k in 3:
				var fy := fmod(t * 3.0 + k * 0.33, 1.0)
				_circ(top + Vector2(sin(t * 7.0 + k) * 0.8, -2.0 - fy * 4.0), 1.0 - fy * 0.7, Color(g.r, g.g, g.b, col.a * (1.0 - fy)))
		draw_rect(Rect2(_tp(top + Vector2(0.4, -0.4)), Vector2(1, 1)), g)
		draw_rect(Rect2(_tp(top + Vector2(1.6, -0.4)), Vector2(1, 1)), g)
	_tip = _tp(top)


## A filled ellipse, `ang` radians turned.
func _blob(c: Vector2, rx: float, ry: float, ang: float, col: Color) -> void:
	var pts := []
	for i in 16:
		var a := i * TAU / 16.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(ang))
	_poly(pts, col)


## The giant spider: a fat marked abdomen, a low head with a cluster of red
## eyes and two fangs, eight banded legs arching up over the body. Bear pose
## keys: rise rears it up on its back legs, paw lifts the front pair, maw
## spreads the fangs, dip crouches, gallop skitters, down rolls it over on
## its back with its legs curled; and "spin" (0..1) lifts the abdomen to
## shoot silk.
func _spider(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var rise := float(p.get("rise", 0.0))
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	var dip := float(p.get("dip", 0.0))
	var down := float(p.get("down", 0.0))
	var paw := maxf(float(p.get("paw", 0.0)), rise * 0.8)
	var spin := float(p.get("spin", 0.0))
	_base.x += float(p.get("lunge", 0.0))
	_pivot = Vector2(0, -8)
	_rot += PI * down
	var bc := _c("body", col, mono)
	var bc2 := _c("body2", col, mono)
	var lc := _c("leg", col, mono)
	var lc2 := _c("leg2", col, mono)
	var bd := _c("mark", col, mono)
	var tilt := -rise * 0.6 + dip * 0.16
	var bp := Vector2(-5, -8)
	var bob := sin(t * 2.4) * 0.4 + dip * 2.4 + (sin(t * 30.0) * 0.5 if gallop else 0.0)
	var B := func(v: Vector2) -> Vector2: return bp + (v - bp).rotated(tilt) + Vector2(0, bob)
	var hips := [Vector2(5.5, -11), Vector2(3.5, -11.5), Vector2(1.0, -11.5), Vector2(-1.0, -11)]
	var feet := [16.0, 8.5, -6.5, -17.0]
	var knees := [Vector2(11.5, -20), Vector2(7.5, -22), Vector2(-4.0, -22.5), Vector2(-10.5, -21)]
	var leg := func(i: int, far: bool) -> void:
		var ph: float = t * 26.0 + i * PI * 0.9 + (PI if far else 0.0)
		var h: Vector2 = B.call(hips[i])
		var f := Vector2(float(feet[i]) + (2.6 if far else 0.0), 0.0)
		var k: Vector2 = Vector2(knees[i]) + Vector2(2.0 if far else 0.0, (-1.6 if far else 0.0) + bob)
		if gallop:
			f += Vector2(cos(ph) * 3.0, -maxf(0.0, sin(ph)) * 3.4)
			k += Vector2(cos(ph) * 1.4, -maxf(0.0, sin(ph)) * 1.4)
		if i < 2:
			# the front pairs lift, feet reaching up and out at the foe
			var r := paw if i == 0 else rise * 0.55
			var wv := sin(t * 11.0 + i + (1.0 if far else 0.0)) * 0.7
			f = f.lerp(Vector2(19.0 - i * 2.0, -25.0 + (3.0 if far else 0.0) + wv), r)
			k = k.lerp(Vector2(10.5 - i, -24.5 + wv * 0.4), r)
		if down > 0.0:
			f = f.lerp(Vector2(h.x + signf(f.x) * 2.4, -2.4), down)
			k = k.lerp(Vector2(h.x + signf(f.x) * 6.0, -5.5), down)
		var c := lc2 if far else lc
		_line(h, k, c, 1.9)
		_line(k, f, c, 1.3)
		if not mono:
			var b2 := bd.darkened(0.35) if far else bd
			_line(h.lerp(k, 0.72), h.lerp(k, 0.9), b2, 1.9)
			_line(k.lerp(f, 0.3), k.lerp(f, 0.42), b2, 1.3)
			# bristles
			for u in [0.35, 0.6]:
				var q: Vector2 = h.lerp(k, u)
				_line(q, q + Vector2(-0.9, -1.4), c, 0.4)
	for i in 4:
		leg.call(3 - i, true)
	# the abdomen on its narrow waist, spinnerets at the tip
	var ac: Vector2 = B.call(Vector2(-11.5, -14.5)).lerp(B.call(Vector2(-8.5, -21.0)), spin)
	var aa := tilt - 0.18 + spin * 1.0
	var A := func(v: Vector2) -> Vector2: return ac + v.rotated(aa)
	_line(B.call(Vector2(-1.5, -12)), A.call(Vector2(6.0, 1.0)), bc2, 2.6)
	_poly([A.call(Vector2(-7.6, 1.8)), A.call(Vector2(-10.8, 2.6)), A.call(Vector2(-7.0, 4.4))], bc2)
	_blob(ac, 9.0, 7.0, aa, bc)
	if not mono:
		_blob(A.call(Vector2(0.6, 2.8)), 7.0, 3.4, aa, bc2)
		for i in 7:
			var ha := deg_to_rad(-165.0 + i * 24.0)
			var q := Vector2(cos(ha) * 8.6, sin(ha) * 6.7)
			_line(A.call(q), A.call(q * 1.17), bc.lightened(0.15), 0.4)
		# a row of burning chevrons down the back
		for i in 4:
			var cx := 5.0 - i * 3.3
			var w := 2.2 - absf(i - 1.2) * 0.35
			_poly([A.call(Vector2(cx + 1.3, -4.4)), A.call(Vector2(cx - 0.9, -4.4 - w)), A.call(Vector2(cx - 0.1, -4.4)), A.call(Vector2(cx - 0.9, -4.4 + w))], bd)
	# the thorax and the head
	_blob(B.call(Vector2(2.6, -11.6)), 5.6, 4.1, tilt, bc)
	_blob(B.call(Vector2(8.2, -11.0)), 3.9, 3.4, tilt, bc)
	if not mono:
		_line(B.call(Vector2(-1.0, -13.8)), B.call(Vector2(4.6, -14.4)), bc.lightened(0.18), 0.6)
	# the jaws: two stout chelicerae tipped with fangs, spreading with maw
	var J0: Vector2 = B.call(Vector2(11.0, -9.6))
	var fg := _c("fang", col, mono)
	for s in [1.0, -1.0]:
		var jd := Vector2(0.35, 1.0).normalized().rotated(tilt - maw * 0.75 + s * maw * 0.45)
		var j1 := J0 + jd * 3.0
		_line(J0, j1, bc2 if s > 0.0 else bc, 2.2)
		var fd := jd.rotated(0.55 * (1.0 - maw) + s * 0.12)
		var fp := Vector2(-fd.y, fd.x)
		_poly([j1 - fp * 0.8, j1 + fp * 0.8, j1 + fd * 3.6], fg)
		_tip = _tp(j1 + fd * 3.4)
	if not mono:
		var ec := _c("eyes" if pal.has("eyes") else "eye", col, mono)  # (a rider's own eyes are "eye")
		for e in [[Vector2(10.6, -12.0), 1.0], [Vector2(8.4, -13.0), 0.85], [Vector2(11.4, -10.2), 0.5], [Vector2(9.2, -10.8), 0.55],
				[Vector2(6.6, -13.0), 0.5], [Vector2(9.8, -14.0), 0.45]]:
			var eq: Vector2 = B.call(e[0])
			draw_circle(_tp(eq), float(e[1]) * 1.9, Color(ec.r, ec.g, ec.b, 0.22 * col.a))
			_circ(eq, e[1], ec)
		_circ(B.call(Vector2(10.9, -12.4)), 0.35, Color(1, 0.9, 0.85, col.a))
	for i in 4:
		leg.call(3 - i, false)


## One leg of the ox, from the shoulder or haunch down to a cloven hoof.
func _oxleg(top: Vector2, foot: Vector2, bend: float, c: Color, hoof: Color) -> void:
	var k := top.lerp(foot, 0.52) + Vector2(bend, 0)
	_line(top, k, c, 3.6)
	_line(k, foot - (foot - k).normalized() * 1.6, c, 2.2)
	_line(foot - (foot - k).normalized() * 2.0, foot - (foot - k).normalized() * 0.4, hoof, 2.6)


## The ox: a great barrel of a body, a humped shoulder, a low broad head with
## wide horns, a brass nose ring, and the snapped wooden yoke still round its
## neck with a bell on it. The elephant's pose keys: ox (lunge), gore (head
## down, horns forward), toss (head flung up), rear (degrees), gallop, down;
## plus scrape (0..1, a forehoof raised to paw the ground) and buck (0..1,
## up on the forelegs with both hind hooves lashing out behind).
func _oxen(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var gore := float(p.get("gore", 0.0))
	var toss := float(p.get("toss", 0.0))
	var rear := float(p.get("rear", 0.0))
	var down := float(p.get("down", 0.0))
	var scrape := float(p.get("scrape", 0.0))
	var buck := float(p.get("buck", 0.0))
	var hide := _c("horse", col, mono)
	var hide2 := _c("horse2", col, mono)
	var dark := _c("mane", col, mono)
	var hoof := _c("hoof", col, mono)
	var pale := _c("belly", col, mono)
	var horn := _c("horn", col, mono)
	var r0 := _rot
	var ph := t * 20.0
	var bob := sin(t * 2.0) * 0.35 + (absf(sin(ph * 0.5)) * -1.6 if gallop else 0.0)
	_base.y += down * 7.0
	_pivot = Vector2(8, -1) if buck > 0.0 else Vector2(-9, -1)
	_rot = r0 + deg_to_rad(rear) + buck * deg_to_rad(26.0)
	var tuck := clampf(-rear / 24.0, 0.0, 1.0)
	var ln := 13.5 - down * 7.0
	var place := func(x: float, off: float, fore: bool) -> Vector2:
		var f := Vector2(x, -13.5 + ln)
		if gallop:
			f += Vector2(cos(ph + off) * 5.0, -maxf(0.0, sin(ph + off)) * 4.0)
		if fore:
			f = f.lerp(Vector2(x + 5.0, -8.0), tuck)
		else:
			f = f.lerp(Vector2(-23.0, -14.0 + (off - 0.5) * 1.2), buck)
		return f
	# the tail, a thin rope of it ending in a dark tuft
	var tw := sin(t * 2.6) * 1.6 + (-4.0 if gallop or buck > 0.0 else 0.0)
	var t1 := Vector2(-17.5, -17.0 + minf(tw, 0.0) * 0.6)
	var t2 := Vector2(-18.5 + tw * 0.6, -9.5 + minf(tw, 0.0) * 1.6)
	_line(Vector2(-14, -22), t1, hide2, 1.1)
	_line(t1, t2, hide2, 0.9)
	_blob(t2 + Vector2(0, 1.2), 1.2, 2.2, 0.0, dark)
	# far legs
	_oxleg(Vector2(-9, -14), place.call(-7.0, 2.2, false), -1.0, hide2, hoof)
	_oxleg(Vector2(9.5, -14), place.call(11.0, 0.4, true), 0.8, hide2, hoof)
	# the far horn, behind the head
	var ha := deg_to_rad(gore * 50.0 - toss * 38.0)
	var N := Vector2(11, -21 + bob)
	var hs := Vector2(gore * 1.5, gore * 2.0 - toss * 1.0)
	var H := func(v: Vector2) -> Vector2: return N + hs + (v - Vector2(11, -21)).rotated(ha)
	var fh := [Vector2(17.6, -25.0), Vector2(21.0, -26.6), Vector2(24.4, -28.2), Vector2(26.4, -32.0)]
	for i in 3:
		_line(H.call(fh[i]), H.call(fh[i + 1]), horn.darkened(0.3) if not mono else horn, 1.9 - i * 0.5)
	# the body: rump, long back, the hump, a deep chest, the paler belly
	_poly_safe([Vector2(-15, -16), Vector2(-14.6, -21.5 + bob), Vector2(-10, -24.4 + bob), Vector2(-1, -23.6 + bob), Vector2(5, -27.0 + bob),
		Vector2(10, -27.2 + bob), Vector2(13.6, -23), Vector2(14.4, -16), Vector2(10, -11.4), Vector2(1, -10.6), Vector2(-8, -11.4), Vector2(-13, -12.4)], hide)
	_poly_safe([Vector2(-9, -12.4), Vector2(0, -12.2), Vector2(9, -12.6), Vector2(10, -11.4), Vector2(1, -10.2), Vector2(-8, -11.0)], pale)
	if not mono:
		_line(Vector2(-12, -23.2 + bob), Vector2(-1, -22.8 + bob), hide.lightened(0.16), 0.8)
		_line(Vector2(3.6, -22), Vector2(4.6, -14.5), hide2, 0.7)
		_line(Vector2(-7.6, -20.5), Vector2(-9.6, -14.0), hide2, 0.7)
		for i in 3:
			_line(Vector2(-4.0 + i * 2.4, -18.0), Vector2(-3.6 + i * 2.4, -14.5), hide2, 0.4)  # ribs
		for i in 4:
			var q := Vector2(4.8 + i * 1.7, -27.0 + bob)
			_line(q, q + Vector2(-1.2, -1.4), dark, 0.7)  # a coarse crest on the hump
	# the neck and its hanging dewlap
	_poly_safe([Vector2(6, -27 + bob), H.call(Vector2(15.4, -25.6)), H.call(Vector2(17.4, -18.6)), Vector2(14.4, -14.6), Vector2(8, -15)], hide)
	_poly_safe([H.call(Vector2(16.0, -18.8)), Vector2(15.8 + sin(t * 3.0) * 0.4, -12.4), Vector2(11.4, -12.4), Vector2(11.0, -17.0)], hide2)
	# the yoke: a bent wooden bow round the neck and half the beam on top
	var wd := _c("wood", col, mono)
	_line(Vector2(8.4, -28.6 + bob), Vector2(11.6, -20.5), wd, 1.6)
	_line(Vector2(11.6, -20.5), Vector2(11.4, -13.4), wd, 1.6)
	_line(Vector2(3.8, -28.4 + bob), Vector2(11.4, -29.4 + bob), wd, 2.8)
	if not mono:
		_line(Vector2(4.0, -29.2 + bob), Vector2(11.2, -30.1 + bob), wd.lightened(0.25), 0.6)
		for k in 3:
			_line(Vector2(3.4, -29.2 + bob + k * 0.9), Vector2(1.6 + k * 0.5, -29.5 + bob + k * 1.0), wd.lightened(0.4), 0.5)  # splinters
		_line(Vector2(8.6, -30.4 + bob), Vector2(8.6, -27.2 + bob), _c("iron", col, mono), 0.9)
	var bsw := sin(t * 4.0) * 0.6 + (sin(ph) * 1.6 if gallop else 0.0)
	var bl := Vector2(11.6 + bsw, -11.2)
	_poly([bl + Vector2(-0.9, -1.8), bl + Vector2(0.9, -1.8), bl + Vector2(1.7, 1.2), bl + Vector2(-1.7, 1.2)], _c("gold", col, mono))
	_circ(bl + Vector2(bsw * 0.4, 1.6), 0.6, _c("iron", col, mono))
	# the head: ear, broad skull, long muzzle, forelock, the near horn
	_poly([H.call(Vector2(14.6, -24.2)), H.call(Vector2(10.6, -23.6)), H.call(Vector2(11.6, -21.6)), H.call(Vector2(15.0, -22.2))], hide2)
	_poly_safe([H.call(Vector2(14.2, -25.8)), H.call(Vector2(18.6, -26.2)), H.call(Vector2(21.4, -22.2)), H.call(Vector2(23.8, -18.0)),
		H.call(Vector2(22.6, -15.2)), H.call(Vector2(18.4, -16.2)), H.call(Vector2(14.6, -20.0))], hide)
	_poly_safe([H.call(Vector2(21.4, -20.0)), H.call(Vector2(24.2, -18.2)), H.call(Vector2(23.8, -15.2)), H.call(Vector2(20.6, -14.8)), H.call(Vector2(19.4, -17.0))], _c("muzzle", col, mono))
	_poly_safe([H.call(Vector2(14.4, -26.6)), H.call(Vector2(18.8, -27.0)), H.call(Vector2(19.8, -23.6)), H.call(Vector2(18.0, -24.4)), H.call(Vector2(16.6, -22.8)), H.call(Vector2(15.4, -24.6))], dark)
	var nh := [Vector2(15.8, -25.4), Vector2(17.6, -29.0), Vector2(21.4, -30.4), Vector2(24.4, -33.6)]
	for i in 3:
		_line(H.call(nh[i]), H.call(nh[i + 1]), horn, 2.4 - i * 0.6)
	_line(H.call(Vector2(nh[2]).lerp(nh[3], 0.55)), H.call(nh[3]), dark, 1.1)
	_circ(H.call(Vector2(23.6, -15.0)), 1.1, _c("gold", col, mono))
	if not mono:
		_circ(H.call(Vector2(23.6, -15.3)), 0.5, _c("muzzle", col, mono))
		_circ(H.call(Vector2(23.0, -17.4)), 0.45, dark)
		_line(H.call(Vector2(19.4, -22.8)), H.call(Vector2(20.8, -21.8)), dark, 0.5)
		draw_rect(Rect2(_tp(H.call(Vector2(19.6, -22.0))), Vector2(1, 1)), _c("eye", col, mono))
		_line(H.call(Vector2(19.8, -15.8)), H.call(Vector2(22.0, -15.6)), dark, 0.4)
	_tip = _tp(H.call(nh[3]))
	# near legs; the near forehoof can paw the ground
	var nf: Vector2 = place.call(8.0, 3.6, true)
	nf = nf.lerp(Vector2(4.0, -4.5), scrape)
	_oxleg(Vector2(7.4, -14), nf, 0.8 + scrape * 4.0, hide, hoof)
	_oxleg(Vector2(-11, -14.5), place.call(-11.0, 0.0, false), -1.4, hide, hoof)
	_rot = r0


## One of the gnome engineer's magitek arms: from the pack, over the
## shoulder, two riveted struts and a brass elbow, ending in a three-pronged
## claw with a crystal in its palm. `grip` 0 is clenched, 1 wide open.
func _mech_arm(root: Vector2, claw: Vector2, grip: float, charge: float, col: Color, mono: bool, far: bool, echo: int) -> void:
	var br := _c("brass", col, mono)
	var ir := _c("iron", col, mono)
	if far and not mono:
		br = br.darkened(0.25)
		ir = ir.darkened(0.25)
	var d := (claw - root)
	var n := d.normalized() if d.length() > 0.1 else Vector2(1, 0)
	var up_n := Vector2(n.y, -n.x)
	if up_n.y > 0.0:
		up_n = -up_n
	# the elbow rises as the arm folds up, and flattens out at full stretch
	var elbow := root.lerp(claw, 0.48) + up_n * clampf(13.0 - d.length() * 0.5, 1.0, 9.0)
	if grip < 0.0:
		elbow = root.lerp(claw, 0.45) + Vector2(0, clampf(6.0 - d.length() * 0.3, 0.0, 4.0))  # the cannon's arm hangs under, clear of the face
	var wd := (claw - elbow).normalized() if claw.distance_to(elbow) > 0.1 else n
	var wp := Vector2(-wd.y, wd.x)
	if echo > 0 and not mono:
		for e in range(1, echo + 1):
			_circ(claw - wd * e * 4.0, 2.8, Color(br.r, br.g, br.b, 0.4 / e * col.a))
	_line(root, elbow, ir, 2.2)
	_line(elbow, claw, ir, 1.9)
	if not mono:
		_line(root.lerp(elbow, 0.15) + up_n * 0.5, root.lerp(elbow, 0.85) + up_n * 0.5, ir.lightened(0.35), 0.5)
		# a cable slung along the forearm, carrying the glow
		var g0 := _c("glow", col, mono)
		_line(elbow, elbow.lerp(claw, 0.5) + Vector2(0, 1.6), g0.darkened(0.25), 0.5)
		_line(elbow.lerp(claw, 0.5) + Vector2(0, 1.6), claw, g0.darkened(0.25), 0.5)
	_circ(root, 1.5, br)
	_circ(elbow, 1.7, br)
	if not mono:
		_circ(elbow, 0.7, ir)
	if grip < 0.0:
		return  # no claw on this one: the cannon is drawn on the end
	for s in [-1.0, 0.0, 1.0]:
		var pd := wd.rotated(s * (0.35 + grip * 0.75))
		var k := claw + pd * 3.4
		_line(claw, k, br, 1.5)
		_line(k, k + wd.rotated(-s * (0.75 - grip * 0.5)) * 2.8, ir, 1.1)
	_line(claw - wd * 1.4 - wp * 1.9, claw - wd * 1.4 + wp * 1.9, br, 1.3)
	_circ(claw, 2.1, br)
	var g := _c("glow", col, mono)
	if not mono:
		draw_circle(_tp(claw), 2.4 + charge * 3.2 + sin(t * 5.0) * 0.2, Color(g.r, g.g, g.b, (0.2 + charge * 0.3) * col.a))
	_circ(claw, 1.1, g)
	if not far:
		_tip = _tp(claw + wd * 4.0)


## Where the gnome engineer's arms are mounted on the pack, and where a claw
## is: at a figure-space point if the pose gives one, else out along `ang`.
func _mech_claw(root: Vector2, p: Dictionary, key: String, ang: float, ext: float) -> Vector2:
	if p.get(key, null) is Vector2:
		return _untp(p[key])
	return root + Vector2.from_angle(ang) * ext


## Clothes over the trunk for the gnome engineer, the sasquatch and the
## xiaolin.
func _batch16_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, ff: Vector2, bf: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.0 + bw
	if gnomeng:
		# leather dungarees over the shirt, a belt of pouches, and on his back
		# the reactor: a brass drum with a crystal behind its grille
		var ch := clampf(float(p.get("charge", 0.0)), 0.0, 1.0)
		var br := _c("brass", col, mono)
		var ir := _c("iron", col, mono)
		var g := _c("glow", col, mono)
		var pc := sh.lerp(hip, 0.3) - fwd * (w1 + 2.4)
		_line(pc + up * 4.6, pc + up * 7.6, ir, 1.2)
		_line(pc + up * 7.4 - fwd * 1.0, pc + up * 7.4 + fwd * 1.0, br, 0.9)
		_poly([pc - fwd * 2.4 + up * 3.4, pc - fwd * 1.2 + up * 4.8, pc + fwd * 1.8 + up * 4.8, pc + fwd * 2.8 + up * 3.4,
			pc + fwd * 2.8 - up * 4.0, pc - fwd * 2.4 - up * 4.0], br)
		if not mono:
			_line(pc - fwd * 2.4 + up * 3.2, pc + fwd * 2.8 + up * 3.2, br.lightened(0.35), 0.6)
			_line(pc - fwd * 2.4 - up * 3.2, pc + fwd * 2.8 - up * 3.2, br.darkened(0.35), 0.7)
			draw_circle(_tp(pc), 2.4 + ch * 2.4 + sin(t * 4.0) * 0.3, Color(g.r, g.g, g.b, (0.28 + ch * 0.3) * col.a))
			for k in 2:
				var u := fmod(t * (0.8 + ch) + k * 0.5, 1.0)
				draw_circle(_tp(pc + up * (8.0 + u * 6.0) - fwd * u * 2.4), 0.7 + u * 1.6, Color(0.9, 0.92, 0.94, (1.0 - u) * 0.4 * col.a))
		_circ(pc, 1.9, ir)
		_circ(pc, 1.4, g)
		if not mono:
			_line(pc - fwd * 1.8, pc + fwd * 1.8, ir, 0.5)
			_line(pc - up * 1.8, pc + up * 1.8, ir, 0.5)
		var ap := _c("apron", col, mono)
		_poly([sh.lerp(hip, 0.3) - fwd * (w0 - 1.6), sh.lerp(hip, 0.3) + fwd * (w1 - 0.1), hip + fwd * w0 + up * 0.4, hip - fwd * (w0 - 0.8) + up * 0.4], ap)
		_line(sh - fwd * 1.0 + up * 0.8, sh.lerp(hip, 0.35) + fwd * 0.4, ap, 1.0)
		var bt := hip + up * 1.0
		_line(bt - fwd * w0, bt + fwd * w0, _c("belt", col, mono), 1.3)
		_circ(bt + fwd * 0.8, 0.75, br)
		_poly([bt - fwd * (w0 - 0.2), bt - fwd * (w0 - 2.0), bt - fwd * (w0 - 2.0) - up * 2.2, bt - fwd * (w0 - 0.2) - up * 2.2], _c("belt", col, mono))
		# the control box on its strap, two little levers under his hands
		var cb := sh + fwd * (4.6 + bw * 0.6) - up * 3.4
		_line(sh + fwd * 1.0 + up * 0.6, cb - fwd * 1.6, _c("belt", col, mono), 0.6)
		_poly([cb - fwd * 2.0 + up * 0.8, cb + fwd * 2.0 + up * 0.8, cb + fwd * 1.8 - up * 1.4, cb - fwd * 1.8 - up * 1.4], ir)
		if not mono:
			_circ(cb + fwd * 1.0 - up * 0.3, 0.45, Color(1.0, 0.3, 0.2, col.a) if fmod(t, 0.8) < 0.4 else g)
	elif sasquatch:
		# big feet (naturally), moss and a few leaves caught in the fur
		var ft := _c("boots", col, mono)
		for f in [bf, ff]:
			var q: Vector2 = f
			_poly([q + Vector2(-2.4, 0.6), q + Vector2(-2.2, -2.0), q + Vector2(1.4, -2.2), q + Vector2(5.4, -0.8), q + Vector2(5.6, 0.6)], ft)
			if not mono:
				for k in 3:
					_circ(q + Vector2(3.4 + k * 0.9, 0.1), 0.45, ft.lightened(0.25))
		if not mono:
			var ms := _c("moss", col, mono)
			_circ(sh - fwd * (w1 - 1.2) + up * 1.8, 1.5, ms)
			_circ(sh - fwd * (w1 - 3.0) + up * 2.4, 1.1, ms.lightened(0.12))
			_line(sh - fwd * (w1 - 1.0) + up * 1.0, sh - fwd * (w1 - 0.6) - up * 1.8, ms, 0.7)
			for v in [Vector2(0.4, 0.45), Vector2(-1.8, 0.75)]:
				var q: Vector2 = sh.lerp(hip, v.y) + fwd * v.x
				_poly([q - fwd * 1.1, q + up * 0.7, q + fwd * 1.1, q - up * 0.7], _c("leaf", col, mono))
	elif xiaolin:
		# a saffron robe crossed over the chest, a rust-red sash from the left
		# shoulder to the hip and round the waist, a string of big wooden
		# beads, and white wraps criss-crossed up the shins
		var sc := _c("sash", col, mono)
		var sw := sin(t * 3.0) * 0.5
		_poly([hip - fwd * (w0 + 0.4) + up * 1.0, hip + fwd * (w0 + 0.4) + up * 1.0, hip + fwd * (w0 + 0.8) + Vector2(sw * 0.4, 4.4),
			hip - fwd * (w0 + 0.8) + Vector2(sw - cf * 0.5, 4.8)], _c("coat", col, mono))
		if not mono:
			_line(hip + fwd * 0.6 + up * 0.6, hip + fwd * 1.0 + Vector2(sw * 0.4, 4.2), _c("tunic2", col, mono), 0.6)
			_line(sh - fwd * 1.0 + up * 0.6, sh.lerp(hip, 0.5) + fwd * 1.6, _c("tunic2", col, mono), 0.7)
		_poly_safe([sh - fwd * (w1 - 0.6) + up * 1.0, sh - fwd * 0.2 + up * 1.2, hip + fwd * (w0 + 0.2) + up * 2.0, hip + fwd * (w0 - 2.4) + up * 1.0], sc)
		_line(hip - fwd * (w0 + 0.2) + up * 1.3, hip + fwd * (w0 + 0.2) + up * 1.3, sc, 1.9)
		var kn := hip - fwd * (w0 - 0.2) + up * 1.0
		_line(kn, kn + Vector2(-2.2 - hf * 0.6, 5.0 + sw), sc, 1.1)
		_line(kn, kn + Vector2(-3.6 - hf * 0.8, 3.6 - sw), sc, 0.9)
		var bd := _c("bead", col, mono)
		for i in 7:
			var u := i / 6.0
			var q := (sh - fwd * (w1 - 1.4) + up * 1.4).lerp(sh + fwd * (w1 - 0.6) + up * 1.0, u) - up * sin(u * PI) * 4.4
			_circ(q, 0.95, bd)
			if not mono:
				_circ(q + Vector2(-0.3, -0.3), 0.35, bd.lightened(0.4))


## The shin wraps of the xiaolin, over the legs.
func _xiaolin_wraps(knee: Vector2, foot: Vector2, col: Color, mono: bool) -> void:
	var wr := _c("wrap", col, mono)
	_line(knee.lerp(foot, 0.25), knee.lerp(foot, 0.85), wr, 2.8)
	if mono:
		return
	var d := (foot - knee).normalized() if foot.distance_to(knee) > 0.1 else Vector2(0, 1)
	var n := Vector2(-d.y, d.x) * 1.3
	for k in 2:
		var q := knee.lerp(foot, 0.35 + k * 0.26)
		_line(q - n, q + n + d * 1.2, _c("bead", col, mono), 0.45)
		_line(q + n, q - n + d * 1.2, _c("bead", col, mono), 0.45)


## Heads for the gnome engineer, the sasquatch and the xiaolin.
func _batch16_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	if gnomeng:
		# a crooked pointed hat with a brass band, round goggles over the
		# eyes, a red nose, and a huge forked ginger moustache over a beard
		var bd := _c("beard", col, mono)
		var br := _c("brass", col, mono)
		_poly([h + Vector2(-1.8, -0.6), h + Vector2(-3.6, -2.0), h + Vector2(-2.6, 1.2)], _c("skin", col, mono))
		_poly_safe([h + Vector2(-1.8, 0.6), h + Vector2(3.8, 0.8), h + Vector2(3.6, 3.8), h + Vector2(1.6, 6.0), h + Vector2(-1.2, 4.0)], bd)
		_line(h + Vector2(2.6, 1.6), h + Vector2(5.8, 1.6), bd.lightened(0.15) if not mono else bd, 1.5)
		_line(h + Vector2(5.8, 1.6), h + Vector2(7.2, -0.2 + sin(t * 3.0) * 0.3), bd.lightened(0.15) if not mono else bd, 0.9)
		_circ(h + Vector2(3.9, 0.5), 1.4, _c("nose", col, mono))
		var hc := _c("hat", col, mono)
		var flop := sin(t * 3.0) * 0.4
		_poly_safe([h + Vector2(-3.9, -1.6), h + Vector2(3.6, -2.4), h + Vector2(1.8, -6.4), h + Vector2(0.2, -10.0),
			h + Vector2(-2.6 - hf * 0.5, -12.4 + flop), h + Vector2(-2.4, -8.4), h + Vector2(-3.4, -5.0)], hc)
		_line(h + Vector2(-3.9, -2.2), h + Vector2(3.6, -3.0), br, 1.4)
		_circ(h + Vector2(-2.8 - hf * 0.5, -12.4 + flop), 1.0, _c("glow", col, mono))
		if not mono:
			_line(h + Vector2(-2.2, -4.6), h + Vector2(-1.2, -7.0), hc.lightened(0.2), 0.6)
			for k in 8:
				var ga := k * TAU / 8.0 + t * 0.8
				_circ(h + Vector2(-0.4, -5.2) + Vector2.from_angle(ga) * 1.4, 0.35, br)
			_circ(h + Vector2(-0.4, -5.2), 1.2, br)
			_circ(h + Vector2(-0.4, -5.2), 0.5, hc.darkened(0.4))
		for e in [Vector2(0.4, -0.9), Vector2(2.8, -1.0)]:
			_circ(h + e, 1.45, br)
			_circ(h + e, 1.0, _c("lens", col, mono))
			if not mono:
				_circ(h + e + Vector2(0.3, -0.35), 0.35, Color(1, 1, 1, 0.9 * col.a))
	elif sasquatch:
		# a high crested skull, shaggy all round, and a dark leathery face
		# with a heavy brow; "look" turns the face square to the camera
		var fr := _c("hair", col, mono)
		var fc := _c("muzzle", col, mono)
		var c := h + Vector2(-0.8, -0.8)
		_poly_safe([c + Vector2(-3.8, 1.0), c + Vector2(-3.4, -3.2), c + Vector2(-0.8, -6.4), c + Vector2(1.4, -5.6), c + Vector2(3.8, -2.0), c + Vector2(3.4, 2.0)], fr)
		_circ(c, 4.1, fr)
		for i in 5:
			var ta := deg_to_rad(100.0 + i * 30.0)
			var tq := c + Vector2.from_angle(ta) * 3.5
			_poly([tq + Vector2.from_angle(ta - 1.2) * 1.2, tq + Vector2.from_angle(ta) * 2.4 + Vector2(0, 0.8), tq + Vector2.from_angle(ta + 1.2) * 1.2], fr)
		var lk := -2.0 if p.get("look", false) else 0.0
		_poly([h + Vector2(0.4 + lk, -1.8), h + Vector2(3.8 + lk, -1.6), h + Vector2(4.4 + lk, 1.2), h + Vector2(3.4 + lk, 3.4), h + Vector2(0.8 + lk, 3.2)], fc)
		_line(h + Vector2(0.0 + lk, -2.0), h + Vector2(4.2 + lk, -1.8), fr, 1.3)
		if not mono:
			var ec := _c("eye", col, mono)
			draw_rect(Rect2(_tp(h + Vector2(2.4 + lk, -0.8)), Vector2(1, 1)), ec)
			if lk != 0.0:
				draw_rect(Rect2(_tp(h + Vector2(0.9 + lk, -0.8)), Vector2(1, 1)), ec)
			_circ(h + Vector2(3.4 + lk, 0.7), 0.6, fc.darkened(0.45))
			_line(h + Vector2(1.4 + lk, 2.2), h + Vector2(3.7 + lk, 2.0), fc.darkened(0.5), 0.6)
			_line(c + Vector2(-2.2, -3.6), c + Vector2(-1.6, -0.8), fr.lightened(0.18), 0.6)
			_line(c + Vector2(-0.4, -5.2), c + Vector2(-0.2, -3.0), fr.lightened(0.18), 0.6)
	elif xiaolin:
		# a shaven head, six burn marks in two rows on the crown, thick brows
		# and a small ear
		var sk := _c("skin", col, mono)
		_circ(h + Vector2(-0.6, -0.9), 3.3, sk)
		if not mono:
			_circ(h + Vector2(-1.4, -2.4), 1.4, sk.lightened(0.14))
			for i in 3:
				_circ(h + Vector2(0.9 + i * 0.5, -3.7 + i * 0.75), 0.36, _c("dot", col, mono))
				_circ(h + Vector2(-0.4 + i * 0.5, -3.6 + i * 0.75), 0.36, _c("dot", col, mono))
			_circ(h + Vector2(-1.0, 0.2), 0.8, sk.darkened(0.15))
			_line(h + Vector2(1.2, -1.1), h + Vector2(3.0, -1.3), _c("hair", col, mono), 0.6)
			_line(h + Vector2(1.8, 1.8), h + Vector2(3.0, 1.7), sk.darkened(0.35), 0.4)


## The sasquatch's club: a young tree torn out by the roots, held by the thin
## end, a tangle of roots for a head and a twig of leaves still on it.
func _tree_club(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var ln := 16.0
	if echo > 0 and not mono:
		for e in echo:
			var ed := sw_d.rotated(-(e + 1) * 0.35)
			_line(hand + ed * ln * 0.4, hand + ed * ln, Color(1, 1, 1, 0.22 / (e + 1) * col.a), 4.4)
	var wd := _c("grip", col, mono)
	# a young trunk: thin at the grip, swelling to a blunt, gnarled butt
	_poly([hand - sw_d * 3.4 + perp * 0.9, hand + sw_d * 5.0 + perp * 1.5, hand + sw_d * 10.0 + perp * 2.7, hand + sw_d * ln + perp * 3.5,
		hand + sw_d * (ln + 2.4) + perp * 2.2, hand + sw_d * (ln + 2.4) - perp * 2.2, hand + sw_d * ln - perp * 3.5,
		hand + sw_d * 10.0 - perp * 2.7, hand + sw_d * 5.0 - perp * 1.5, hand - sw_d * 3.4 - perp * 0.9], wd)
	# broken-off branch stubs, and one still in leaf out by the butt
	_line(hand + sw_d * 9.0 + perp * 2.0, hand + sw_d * 10.8 + perp * 4.6, wd, 1.5)
	_line(hand + sw_d * 14.5 - perp * 2.6, hand + sw_d * 16.2 - perp * 5.2, wd, 1.4)
	var tw := hand + sw_d * 12.0 - perp * 2.4
	_line(tw, tw - perp * 2.6 - sw_d * 1.0, wd, 0.7)
	var lf := _c("leaf", col, mono)
	for v in [Vector2(-1.0, 2.6), Vector2(-2.4, 3.2), Vector2(-0.6, 4.0)]:
		_circ(tw + sw_d * v.x - perp * v.y, 1.1, lf)
	if not mono:
		var dk := wd.darkened(0.35)
		_line(hand + sw_d * (ln + 2.0) + perp * 2.0, hand + sw_d * (ln + 2.0) - perp * 2.0, wd.lightened(0.35), 0.9)
		_circ(hand + sw_d * 13.2 + perp * 0.5, 1.1, dk)
		_circ(hand + sw_d * 13.2 + perp * 0.5, 0.5, wd)
		for k in 3:
			var q := hand + sw_d * (4.0 + k * 4.2)
			_line(q + perp * (0.9 + k * 0.5), q + sw_d * 2.6 + perp * (0.9 + k * 0.6), dk, 0.5)
		_line(hand + sw_d * 2.0 - perp * 0.8, hand + sw_d * ln * 0.95 - perp * 2.4, wd.lightened(0.2), 0.6)
	_tip = _tp(hand + sw_d * (ln + 4.0))


# ---- the drider, the meteor hammer, the nun, the plains rider ----


## The drider's lower half: a fat marked abdomen behind, a thorax under her
## waist, and eight banded legs; the front pair lifts with "rise", and "stab"
## and "stab2" (0..1) drive them one at a time into the foe.
func _drider_body(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var rise := clampf(float(p.get("rise", 0.0)), 0.0, 1.0)
	var down := maxf(float(p.get("down", 0.0)), clampf((absf(float(p.get("rot", 0.0))) - 30.0) / 50.0, 0.0, 1.0))
	var bc := _c("body", col, mono)
	var bc2 := _c("body2", col, mono)
	var lc := _c("leg", col, mono)
	var lc2 := _c("leg2", col, mono)
	var mk := _c("mark", col, mono)
	var bob := sin(t * 2.4) * 0.4 + float(p["crouch"]) * 0.35 + (sin(t * 30.0) * 0.5 if gallop else 0.0)
	var hips := [Vector2(7.5, -11), Vector2(5.0, -11.5), Vector2(1.5, -11.5), Vector2(-1.0, -11)]
	var feet := [22.0, 13.5, -9.0, -22.0]
	var knees := [Vector2(16.0, -18.5), Vector2(11.0, -20.5), Vector2(-7.0, -23.5), Vector2(-15.0, -22.0)]
	var leg := func(i: int, far: bool) -> void:
		var ph: float = t * 26.0 + i * PI * 0.9 + (PI if far else 0.0)
		var h: Vector2 = Vector2(hips[i]) + Vector2(0, bob)
		var f := Vector2(float(feet[i]) + (2.6 if far else 0.0), 0.0)
		var k: Vector2 = Vector2(knees[i]) + Vector2(2.0 if far else 0.0, (-1.4 if far else 0.0) + bob)
		if gallop:
			f += Vector2(cos(ph) * 3.0, -maxf(0.0, sin(ph)) * 3.4)
			k += Vector2(cos(ph) * 1.4, -maxf(0.0, sin(ph)) * 1.4)
		if i == 0 and rise > 0.0:
			# reaching up and out at the foe
			var st := float(p.get("stab2" if far else "stab", 0.0))
			var wv := sin(t * 11.0 + (1.0 if far else 0.0)) * 0.7
			f = f.lerp(Vector2(20.0, -20.0 + (4.0 if far else 0.0) + wv).lerp(Vector2(33.0, -15.0 + (3.0 if far else 0.0)), st), rise)
			k = k.lerp(Vector2(13.0, -25.0 + wv * 0.4).lerp(Vector2(19.0, -21.0), st), rise)
		if down > 0.0:
			f = f.lerp(Vector2(h.x + signf(f.x) * 2.4, -2.4), down)
			k = k.lerp(Vector2(h.x + signf(f.x) * 6.0, -5.5), down)
		var c := lc2 if far else lc
		_line(h, k, c, 1.7)
		_line(k, k.lerp(f, 0.55), c, 1.2)
		_line(k.lerp(f, 0.5), f, c, 0.7)
		if not mono:
			# one red band below each knee
			_line(k.lerp(f, 0.16), k.lerp(f, 0.26), mk.darkened(0.45) if far else mk, 1.2)
			_line(h.lerp(k, 0.5), h.lerp(k, 0.5) + Vector2(-0.9, -1.4), c, 0.4)
	for i in 4:
		leg.call(3 - i, true)
	var ac := Vector2(-11.0, -14.0 + bob)
	var aa := -0.2 + sin(t * 1.7) * 0.03
	var A := func(v: Vector2) -> Vector2: return ac + v.rotated(aa)
	_line(Vector2(-1.0, -11.8 + bob), A.call(Vector2(6.0, 1.0)), bc2, 2.6)
	_poly([A.call(Vector2(-7.2, 1.6)), A.call(Vector2(-10.6, 2.4)), A.call(Vector2(-6.8, 4.2))], bc2)
	_blob(ac, 8.8, 6.8, aa, bc)
	if not mono:
		_blob(A.call(Vector2(0.6, 2.8)), 6.8, 3.3, aa, bc2)
		_blob(A.call(Vector2(0.4, -4.2)), 4.6, 1.2, aa, bc.lightened(0.16))
		# the red hourglass
		var hg: Vector2 = A.call(Vector2(-3.0, -0.6))
		var X := Vector2(2.3, 0).rotated(aa)
		var Y := Vector2(0, 3.1).rotated(aa)
		_poly([hg - X - Y, hg + X - Y, hg], mk)
		_poly([hg - X + Y, hg + X + Y, hg], mk)
		_circ(hg, 0.6, mk)
	_blob(Vector2(3.4, -11.6 + bob), 6.4, 4.2, 0.0, bc)
	if not mono:
		_line(Vector2(-0.6, -14.0 + bob), Vector2(3.0, -15.0 + bob), bc.lightened(0.18), 0.6)
	# chitin rising to meet her waist
	_poly([Vector2(0.4, -13.4 + bob), Vector2(2.6, -17.6 + bob), Vector2(7.6, -17.6 + bob), Vector2(9.4, -12.6 + bob)], bc)
	for i in 4:
		leg.call(3 - i, false)


## The plains rider down the far side of the horse at full gallop: only a heel
## hooked over its back and a hand wound in the mane show from here, and a
## painted face and a lance point under its neck.
func _flank_ride(p: Dictionary, col: Color, mono: bool) -> void:
	var l0 := Vector2(-2, -17)
	var l1 := Vector2(27, -19)
	var ld := (l1 - l0).normalized()
	_feather_lance(l0.lerp(l1, 0.42), ld, Vector2(-ld.y, ld.x), col, mono)
	var h := Vector2(15.2, -20.6)
	_circ(h + Vector2(-1.6, -0.4), 3.2, _c("hair", col, mono))
	_circ(h, 2.9, _c("skin", col, mono))
	if not mono:
		_line(h + Vector2(0.8, 1.2), h + Vector2(2.2, 1.1), _c("bone", col, mono), 0.5)
		draw_rect(Rect2(_tp(h + Vector2(1.0, -0.8)), Vector2(1, 1)), _c("eye", col, mono))
	_horse(p, col, mono)
	_line(Vector2(-7.4, -24.6), Vector2(-2.6, -25.6), _c("pants", col, mono), 2.4)
	_line(Vector2(-9.2, -23.0), Vector2(-6.8, -24.6), _c("boots", col, mono), 2.4)
	_line(Vector2(4.6, -25.0), Vector2(8.4, -28.4), _c("arm", col, mono), 2.0)
	_circ(Vector2(8.6, -28.6), 1.1, _c("skin", col, mono))
	_eye = _tp(h)


## The pinto's coat and paint, over the horse: white patches, a ring round the
## eye, a red handprint on the haunch, blue hail spots on the shoulder, a
## bordered blanket, feathers tied in the mane and the tail.
func _war_paint(p: Dictionary, col: Color, mono: bool) -> void:
	var pz := _c("patch", col, mono)
	_poly([Vector2(-12.4, -18), Vector2(-10.6, -21.8), Vector2(-6.6, -21.0), Vector2(-7.2, -15), Vector2(-11, -14.2)], pz)
	_poly([Vector2(4.6, -18.6), Vector2(7.4, -23.0), Vector2(10.2, -27.6), Vector2(12.4, -23.0), Vector2(11.6, -17.4), Vector2(7, -14.0)], pz)
	_line(Vector2(14.8, -32.2), Vector2(19.0, -27.6), pz, 1.0)
	var fl := (1.6 if p.get("gallop", false) else 0.0) + sin(t * 5.0) * 0.4
	var fe := _c("feather", col, mono)
	var ties := [Vector2(9.2, -27.6), Vector2(11.0, -31.4), Vector2(-14.6, -18.4)]
	for q in ties:
		_line(q, q + Vector2(-2.0 - fl, 2.8), fe, 1.0)
	if mono:
		return
	var rd := _c("paint", col, mono)
	var bl := _c("paint2", col, mono)
	draw_arc(_tp(Vector2(16.3, -30.2)), 1.8, 0, TAU, 10, rd, 0.8)
	# a palm and four fingers
	_circ(Vector2(-9.4, -17.2), 1.2, rd)
	for i in 4:
		var fa := deg_to_rad(-140.0 + i * 32.0)
		_line(Vector2(-9.4, -17.2), Vector2(-9.4, -17.2) + Vector2(cos(fa), sin(fa)) * 2.7, rd, 0.6)
	for q in [Vector2(7.4, -19.4), Vector2(9.6, -18.0), Vector2(8.0, -16.6), Vector2(9.8, -21.0)]:
		_circ(q, 0.6, bl)
	# the blanket's border
	_line(Vector2(-6, -20.0), Vector2(4, -20.0), _c("gold", col, mono), 0.8)
	for i in 3:
		_poly([Vector2(-5.2 + i * 3.4, -21.0), Vector2(-3.6 + i * 3.4, -23.4), Vector2(-2.0 + i * 3.4, -21.0)], bl)
	# a rope bridle round the jaw
	_line(Vector2(17.6, -30.4), Vector2(15.6, -27.0), _c("hide", col, mono), 0.6)
	_line(Vector2(16.0, -27.4), Vector2(5.0, -25.0), _c("hide", col, mono), 0.5)
	for q in ties:
		_circ(q + Vector2(-2.0 - fl, 2.8), 0.5, Color(0.12, 0.1, 0.1, col.a))


## The rider's shield: painted rawhide on a hoop, feathers hung from the rim.
func _hide_shield(c: Vector2, col: Color, mono: bool) -> void:
	var fe := _c("feather", col, mono)
	var sw := sin(t * 4.0) * 0.5
	for i in 3:
		var q := c + Vector2(-2.6 + i * 2.6, 3.8 - absf(i - 1.0) * 0.8)
		_line(q, q + Vector2(-0.6 + sw, 3.6), fe, 1.0)
		if not mono:
			_circ(q + Vector2(-0.6 + sw, 3.7), 0.5, Color(0.12, 0.1, 0.1, col.a))
	_circ(c, 5.0, _c("grip", col, mono))
	_circ(c, 4.3, _c("hide", col, mono))
	if mono:
		return
	var bl := _c("paint2", col, mono)
	_poly([c + Vector2(-4.0, -1.4), c + Vector2(4.0, -1.4), c + Vector2(2.8, -3.2), c + Vector2(-2.8, -3.2)], bl)
	_circ(c + Vector2(0, 0.9), 1.5, _c("paint", col, mono))
	for i in 3:
		_circ(c + Vector2(-2.0 + i * 2.0, -2.3), 0.4, _c("hide", col, mono))


## A long ash lance wrapped in red cloth, eagle feathers hanging in bunches
## along it and a leaf-shaped steel head.
func _feather_lance(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	var T := hand + sw_d * 19.0
	_line(hand - sw_d * 12.0, T, _c("grip", col, mono), 1.4)
	var rd := _c("band", col, mono)
	for u in [-9.0, 6.0, 15.5]:
		_line(hand + sw_d * u, hand + sw_d * (u + 2.2), rd, 1.9)
	var fe := _c("feather", col, mono)
	for u in [-8.0, 7.0, 16.4]:
		var q: Vector2 = hand + sw_d * u
		for k in 2:
			var e := q + Vector2(-1.2 - k * 1.4 + sin(t * 5.0 + u + k) * 0.6, 4.4 - k * 0.5)
			_line(q, e, fe, 1.1)
			if not mono:
				_line(q.lerp(e, 0.78), e, Color(0.12, 0.1, 0.1, col.a), 1.1)
	_poly_safe([T - sw_d * 0.4 + perp * 0.6, T + sw_d * 2.4 + perp * 1.8, T + sw_d * 7.4, T + sw_d * 2.4 - perp * 1.8, T - sw_d * 0.4 - perp * 0.6],
		_c("blade", col, mono))
	if not mono:
		_line(T + sw_d * 0.6, T + sw_d * 6.4, _c("blade_hi", col, mono), 0.5)
	_tip = _tp(T + sw_d * 7.4)


## The meteor hammer: a long cord with an iron ball at each end. One ball
## whirls, flies out along "fling" or pays out to "aim"; the spare cord and the
## other ball hang from the rear hand.
func _meteor(hand: Vector2, rear: Vector2, sw_d: Vector2, p: Dictionary, col: Color, mono: bool, echo: int) -> void:
	var rc := _c("rope", col, mono)
	var whirl := clampf(float(p.get("whirl", 0.0)), 0.0, 1.0)
	var fire := clampf(float(p.get("fire", 0.0)), 0.0, 1.0)
	_line(hand, rear, rc, 0.8)
	for k in 2:
		_ellipse(rear + Vector2(-0.8 + k * 1.4, 2.8), 2.0, 2.8, rc, 0.5)
	if p.get("twin", false):
		# the other ball whirls too, across the first
		var a2 := t * 24.0 + PI
		var q2 := hand + Vector2(cos(a2) * 15.0, sin(a2) * 7.0)
		_line(hand, q2, rc, 0.8)
		_ball(q2, 2.6, fire, col, mono)
	else:
		var q3 := rear + Vector2(-1.2 + sin(t * 3.0) * 0.6, 6.6)
		_line(rear, q3, rc, 0.8)
		_ball(q3, 2.2, 0.0, col, mono)
	var from := hand
	if p.has("bend"):
		# the cord caught round an elbow, a knee or a heel on its way
		from = p["bend"]
		_line(hand, from, rc, 0.9)
	var B: Vector2
	if p.has("aim"):
		B = from + (Vector2(p["aim"]) - from) * clampf(float(p.get("reach", 1.0)), 0.0, 1.0)
	elif whirl > 0.0:
		var wa := deg_to_rad(float(p["wha"])) if p.has("wha") else t * 24.0
		var rr := 13.0 * whirl
		var E := func(a: float) -> Vector2: return hand + Vector2(cos(a) * rr * 0.8, sin(a) * rr)
		B = E.call(wa)
		if not mono:
			for i in range(1, 9):
				var tc := rc.lerp(Color(1.0, 0.5, 0.1), fire)
				tc.a = col.a * 0.5 * (1.0 - i / 9.0)
				_line(E.call(wa - i * 0.28), E.call(wa - (i - 1) * 0.28), tc, 2.6 - i * 0.22)
	else:
		var fling := clampf(float(p.get("fling", 0.0)), 0.0, 1.0)
		var cd: Vector2
		if p.has("chain"):
			cd = Vector2.from_angle(deg_to_rad(float(p["chain"])))
		else:
			cd = Vector2(0.15, 1.0).normalized().rotated(sin(t * 3.0) * 0.12).slerp(sw_d, fling)
		B = from + cd * float(p.get("wlen", lerpf(6.0, 24.0, fling)))
		if echo > 0 and not mono:
			for i in range(1, echo + 1):
				var ec: Color = pal["iron"]
				ec.a = col.a * 0.45 / i
				_circ(from + (B - from).rotated(deg_to_rad(-i * 20.0)), 2.8, ec)
	_line(from, B, rc, 1.0)
	_ball(B, 3.3, fire, col, mono)
	_tip = _tp(B)


## One iron head of the meteor hammer, a red tassel where the cord is tied on.
func _ball(c: Vector2, r: float, fire: float, col: Color, mono: bool) -> void:
	if fire > 0.0 and not mono:
		draw_circle(_tp(c), r * 2.3, Color(1.0, 0.45, 0.1, 0.35 * fire * col.a))
		for i in 6:
			var d := Vector2.from_angle(t * 14.0 + i * TAU / 6.0)
			_poly([c + d.rotated(1.2) * r, c + d.rotated(-1.2) * r, c + d * r * (1.9 + 0.5 * sin(t * 31.0 + i))], Color(1.0, 0.6, 0.15, fire * col.a))
	for k in 2:
		_line(c + Vector2(-0.5, -r), c + Vector2(-2.2 - k * 1.2, -r + 1.2 + k * 1.6), _c("tassel", col, mono), 0.8)
	_circ(c, r, _c("iron", col, mono))
	if not mono:
		_circ(c + Vector2(-r * 0.32, -r * 0.36), r * 0.32, _c("blade_hi", col, mono))
		draw_arc(_tp(c), r * 0.75, 0.3, 1.7, 6, _c("iron", col, mono).darkened(0.35), 0.8)


func _batch17_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 3.0) * 0.5
	if drider:
		# bare shoulders over a laced bodice of black chitin, a silver clasp
		# at the waist
		_poly([sh - fwd * w1 + up * 0.3, sh + fwd * w1 + up * 0.3, sh + fwd * (w1 - 0.3) - up * 1.6, sh - fwd * (w1 - 0.6) - up * 1.2], _c("skin", col, mono))
		if not mono:
			_line(sh + fwd * 1.2 - up * 2.2, hip + fwd * 1.0 + up * 1.6, _c("tunic2", col, mono), 1.2)
			for i in 3:
				var q := sh.lerp(hip, 0.38 + i * 0.18) + fwd * 1.1
				_line(q - fwd * 0.9, q + fwd * 0.9 - up * 0.5, _c("gold", col, mono), 0.4)
			_circ(sh + fwd * 1.6 - up * 0.6, 0.6, _c("mark", col, mono))
		for s in [-1.0, 1.0]:
			_line(hip + fwd * (s * 0.6) + up * 0.8, hip + fwd * (s * 3.4) - up * 1.6, _c("gold", col, mono), 0.7)
	elif meteorhammer:
		# a red tunic crossed over with a gold edge, split tails before and
		# behind, a broad gold sash
		_poly([hip - fwd * (w0 + 0.2) + up * 0.8, hip + fwd * 0.2 + up * 0.8, hip + Vector2(-2.4 - cf, 7.0 + sw), hip + Vector2(-5.4 - cf, 6.2 - sw)], _c("tunic2", col, mono))
		_poly([hip - fwd * 0.2 + up * 0.8, hip + fwd * (w0 + 0.2) + up * 0.8, hip + Vector2(4.6 + sw * 0.3, 6.4), hip + Vector2(1.4 + sw * 0.3, 6.8)], _c("coat", col, mono))
		_line(hip - fwd * (w0 + 0.1) + up * 1.4, hip + fwd * (w0 + 0.1) + up * 1.4, _c("belt", col, mono), 1.9)
		if not mono:
			_line(hip + Vector2(1.4 + sw * 0.3, 6.6), hip + Vector2(4.6 + sw * 0.3, 6.2), _c("gold", col, mono), 0.7)
			_line(sh - fwd * 0.6 + up * 0.8, sh.lerp(hip, 0.6) + fwd * 2.2, _c("gold", col, mono), 0.8)
			_line(sh + fwd * 1.8 + up * 0.7, sh + fwd * 0.2 - up * 0.2, _c("gold", col, mono), 0.8)
	elif nun:
		# a broad white guimpe over the habit, a silver cross on it, and a
		# rosary looped from the belt
		_poly_safe([sh - fwd * (w1 - 0.2) + up * 0.8, sh + fwd * (w1 - 0.2) + up * 0.8, sh + fwd * (w1 - 0.3) - up * 0.4, sh + fwd * 0.8 - up * 1.8,
			sh - fwd * 2.0 - up * 1.0], _c("linen", col, mono))
		var cx := sh + fwd * 1.4 - up * 3.4
		_line(cx + up * 1.6, cx - up * 1.6, _c("gold", col, mono), 0.8)
		_line(cx - fwd * 1.0 + up * 0.5, cx + fwd * 1.0 + up * 0.5, _c("gold", col, mono), 0.8)
		var r0 := hip + fwd * 2.2 + up * 0.8
		var r1 := hip - fwd * 0.2 + up * 0.8
		for i in 7:
			var u := i / 6.0
			_circ(r0.lerp(r1, u) + Vector2(sw * 0.4, sin(u * PI) * 4.6), 0.5, _c("bead", col, mono))
		var rx := r0.lerp(r1, 0.5) + Vector2(sw * 0.6, 6.6)
		_line(rx + Vector2(0, -1.2), rx + Vector2(0, 1.4), _c("gold", col, mono), 0.7)
		_line(rx + Vector2(-0.9, -0.3), rx + Vector2(0.9, -0.3), _c("gold", col, mono), 0.7)
	elif plainsrider:
		# a buckskin shirt: a beaded strip over the shoulder, a fringed hem, a
		# bone choker, a quilled rosette on the breast
		for i in 4:
			var q := (hip - fwd * w0).lerp(hip + fwd * w0, (i + 0.5) / 4.0)
			_line(q, q + Vector2(-0.5 + sw * 0.4, 3.0), _c("tunic2", col, mono), 0.8)
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * w0 + up * 1.2, _c("belt", col, mono), 1.1)
		_line(sh - fwd * 1.4 + up * 1.2, sh + fwd * 1.8 + up * 1.2, _c("bone", col, mono), 1.3)
		if not mono:
			var b0 := sh - fwd * 0.6 + up * 0.2
			var b1 := hip - fwd * 0.4 + up * 2.0
			_line(b0, b1, _c("bead", col, mono), 1.3)
			for i in 3:
				_circ(b0.lerp(b1, 0.2 + i * 0.3), 0.5, _c("paint", col, mono))
			var rs := sh.lerp(hip, 0.42) + fwd * 1.9
			_circ(rs, 1.2, _c("paint", col, mono))
			_circ(rs, 0.7, _c("bone", col, mono))


func _batch17_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	if meteorhammer:
		_line(sh.lerp(hand, 0.55), sh.lerp(hand, 0.92), _c("wrap", col, mono), 2.6)
		_line(sh.lerp(hand, 0.5), sh.lerp(hand, 0.56), _c("gold", col, mono), 2.7)
	elif drider:
		# long chitin gloves, a silver band above the elbow
		_line(sh.lerp(hand, 0.5), sh.lerp(hand, 0.95), _c("tunic", col, mono), 2.3)
		_line(sh.lerp(hand, 0.3), sh.lerp(hand, 0.38), _c("gold", col, mono), 2.5)
	elif nun:
		_line(sh.lerp(hand, 0.82), sh.lerp(hand, 0.94), _c("linen", col, mono), 2.6)
	elif plainsrider:
		# the sleeve's fringe
		for i in 4:
			var q := sh.lerp(hand, 0.2 + i * 0.2)
			_line(q, q + Vector2(-0.8 + sin(t * 4.0 + i) * 0.3, 3.0), _c("tunic2", col, mono), 0.7)


## Heads for the drider, the meteor hammer, the nun and the plains rider.
func _batch17_head(h: Vector2, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	if drider:
		# white hair swept back under a thin silver circlet, a pointed ear, and
		# the other eyes, small and red, above the brow
		_poly([h + Vector2(1.8, -3.4), h + Vector2(-1.4, -4.6), h + Vector2(-4.2, -2.6), h + Vector2(-4.6 - hf * 0.3, 3.0), h + Vector2(-1.4, 2.0), h + Vector2(-0.6, -1.4)], hc)
		_poly([h + Vector2(-1.0, 0.8), h + Vector2(-4.8, -2.0), h + Vector2(-0.6, -0.8)], _c("skin", col, mono))
		_line(h + Vector2(-1.0, -3.0), h + Vector2(2.9, -2.4), _c("gold", col, mono), 0.7)
		if not mono:
			for q in [Vector2(0.6, -1.9), Vector2(2.6, -1.9)]:
				draw_rect(Rect2(_tp(h + q), Vector2(0.8, 0.8)), _c("eye", col, mono).darkened(0.25))
			_line(h + Vector2(2.0, 1.9), h + Vector2(3.0, 1.8), _c("tunic2", col, mono), 0.5)
	elif meteorhammer:
		# black hair drawn tight to a topknot, a long braid whipping behind,
		# a red headband
		_circ(h + Vector2(-0.9, -1.2), 3.2, hc)
		_circ(h + Vector2(-2.4, -4.4), 1.6, hc)
		_line(h + Vector2(-2.9, -3.6), h + Vector2(-1.6, -4.0), _c("gold", col, mono), 0.9)
		var prev := h + Vector2(-3.4, -0.6)
		for i in 5:
			var q := h + Vector2(-4.4 - i * (0.5 + hf * 0.28), 1.4 + i * 2.2 + sin(t * 5.0 + i) * 0.4)
			_line(prev, q, hc, 1.7 - i * 0.14)
			prev = q
		_circ(prev, 1.0, _c("tassel", col, mono))
		_circ(h + Vector2(1.2, 0.5), 2.2, _c("skin", col, mono))
		_line(h + Vector2(-3.4, -1.2), h + Vector2(3.2, -1.6), _c("band", col, mono), 1.1)
		for k in 2:
			_line(h + Vector2(-3.4, -1.2), h + Vector2(-7.0 - hf, -0.4 + k * 1.8 + sin(t * 6.0 + k) * 0.8), _c("band", col, mono), 0.8)
	elif nun:
		# the face in a white wimple, a black veil over it falling behind
		var ln := _c("linen", col, mono)
		_circ(h + Vector2(-0.5, -0.5), 3.8, ln)
		_poly([h + Vector2(-3.0, 1.0), h + Vector2(2.2, 2.4), h + Vector2(1.0, 3.6), h + Vector2(-2.6, 4.0)], ln)
		_circ(h + Vector2(1.2, 0.1), 2.4, _c("skin", col, mono))
		_poly_safe([h + Vector2(2.4, -3.3), h + Vector2(0.2, -4.9), h + Vector2(-3.4, -3.9), h + Vector2(-5.2, -0.4), h + Vector2(-7.0 - hf, 6.8 + sin(t * 4.0) * 0.5),
			h + Vector2(-2.8 - hf * 0.4, 7.6), h + Vector2(-2.6, 1.4), h + Vector2(-1.6, -2.0)], _c("veil", col, mono))
		_line(h + Vector2(-0.9, -2.5), h + Vector2(3.1, -1.9), ln, 1.4)
		if not mono:
			_line(h + Vector2(-4.4, 0.4), h + Vector2(-5.4 - hf * 0.8, 6.2), _c("veil", col, mono).lightened(0.14), 0.6)
			_line(h + Vector2(1.9, 1.7), h + Vector2(2.8, 1.6), Color(0.69, 0.42, 0.35, col.a), 0.5)
	elif plainsrider:
		# long loose hair with a beaded tie, two eagle feathers standing at
		# the crown, a band of red paint over the cheek
		_poly([h + Vector2(2.4, -3.2), h + Vector2(-0.8, -4.4), h + Vector2(-3.8, -2.6), h + Vector2(-4.2, 2.6), h + Vector2(-1.6, 2.4), h + Vector2(-0.4, -1.6)], hc)
		_line(h + Vector2(-0.8, 0.4), h + Vector2(-0.4 - hf * 0.2, 6.4), hc, 1.4)
		_line(h + Vector2(-0.6, 3.6), h + Vector2(-0.5, 4.6), _c("bead", col, mono), 1.7)
		_line(h + Vector2(-3.4, -2.2), h + Vector2(2.6, -2.5), _c("bead", col, mono), 0.9)
		var fe := _c("feather", col, mono)
		for k in 2:
			var b := h + Vector2(-2.4 - k * 0.8, -3.2)
			var d := Vector2(-0.35 - k * 0.5 - hf * 0.06, -1.0).normalized()
			_line(b, b + d * 6.4, fe, 1.4)
			if not mono:
				_line(b + d * 5.0, b + d * 6.6, Color(0.12, 0.1, 0.1, col.a), 1.4)
		if not mono:
			_line(h + Vector2(1.4, 1.3), h + Vector2(2.8, 1.2), _c("bone", col, mono), 0.5)


# ---- the goblin spider rider, the skeleton pirate, the chirurgion, the wuxia ----


const SPIDER_SC := 1.3  # how much bigger than a wild one the goblin's spider is drawn


## The goblin's mount: the giant spider's own drawing, scaled up under the
## rider, with a ragged saddle blanket where the goblin sits (seat).
func _spider_mount(p: Dictionary, seat: Vector2, off: Vector2, fc: int, col: Color, mono: bool) -> void:
	var b := _base
	var r := _rot
	var pv := _pivot
	draw_set_transform(off, 0.0, Vector2(fc, 1) * SPIDER_SC * _fig_scale)
	_base = b / SPIDER_SC
	_spider({"gallop": p.get("gallop", false), "maw": float(p.get("maw", 0.0)), "lunge": float(p.get("lunge", 0.0)),
		"dip": float(p.get("dip", 0.0)), "rise": _spider_rise(p), "paw": float(p.get("paw", 0.0)),
		"spin": float(p.get("spin", 0.0)), "down": float(p.get("down", 0.0))}, col, mono)
	draw_set_transform(off, 0.0, Vector2(fc, 1) * _fig_scale)
	_base = b
	_rot = r
	_pivot = pv
	if float(p.get("down", 0.0)) > 0.0:
		return
	var tilt := -_spider_rise(p) * 0.6
	var q := func(x: float, y: float) -> Vector2: return seat + Vector2(x, y).rotated(tilt)
	var bl := _c("blanket", col, mono)
	_poly_safe([q.call(-5.0, 0.6), q.call(4.6, 0.6), q.call(5.2, 5.4), q.call(3.2, 4.4), q.call(1.4, 6.8), q.call(-0.6, 4.8), q.call(-2.6, 7.0), q.call(-5.4, 4.6)], bl)
	if not mono:
		_line(q.call(-5.0, 2.6), q.call(4.8, 2.6), _c("rope", col, mono), 0.7)
	_line(q.call(-4.6, 0.6), q.call(-5.4, -1.8), _c("belt", col, mono), 1.4)


## How far the rider's spider is reared up: its own "rise", or a horse's
## "rear" (degrees) asked of it by a shared animation.
func _spider_rise(p: Dictionary) -> float:
	return maxf(float(p.get("rise", 0.0)), clampf(-float(p.get("rear", 0.0)) / 38.0, 0.0, 1.0))


## The spider rider's spear: a crooked shaft bound with silk, a spider's fang
## as long as a dagger for a head, a bead of venom at the point.
func _fang_spear(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	var b := hand - sw_d * 11.0 - perp * 0.6
	var m := hand + sw_d * 4.0 + perp * 0.5
	var h := hand + sw_d * 13.0
	_line(b, m, _c("grip", col, mono), 1.2)
	_line(m, h, _c("grip", col, mono), 1.2)
	var w := sin(t * 5.0) * 0.8
	for k in 2:
		_line(h - sw_d * 1.6, h - sw_d * (4.2 + k) + Vector2(-0.6 + w, 3.0 + k * 1.2), _c("silk", col, mono), 0.7)
	_poly([h + perp * 1.5, h - perp * 1.3, h + sw_d * 4.0 - perp * 1.3, h + sw_d * 7.6 + perp * 0.4, h + sw_d * 4.0 + perp * 1.1], _c("fang", col, mono))
	_line(h - sw_d * 1.8, h + sw_d * 0.6, _c("silk", col, mono), 2.2)
	if not mono:
		_circ(h + sw_d * 7.0 + perp * 0.3, 0.8, Color(0.5, 1.0, 0.3, col.a))
	_tip = _tp(h + sw_d * 7.6)


## What hangs behind the body: the dead captain's coat, the wuxia's scabbard
## (with the sword in it, for "stow").
func _batch18_back(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, hf: float, cf: float, p: Dictionary, col: Color, mono: bool) -> void:
	if skelpirate:
		# the coat, all rags below the knee
		var cc := _c("coat", col, mono).darkened(0.25) if not mono else col
		var w := sin(t * 3.4) * 0.6
		_poly_safe([sh - fwd * 3.2 + up * 0.8, sh + fwd * 1.4 + up * 0.8, hip + fwd * 1.8, hip + Vector2(2.2 + w, 7.0), hip + Vector2(0.4, 5.4), hip + Vector2(-1.6 - cf * 0.4 + w, 9.6),
			hip + Vector2(-3.6 - cf * 0.6, 7.0), hip + Vector2(-6.4 - cf + w, 10.0), hip + Vector2(-6.2 - cf * 0.8, 5.0), hip - fwd * 3.4], cc)
	elif wuxia:
		var s0 := hip - fwd * 5.2 - up * 1.4
		var s1 := sh + up * 4.2 + fwd * 0.2 - fwd * 2.8
		_line(s0, s1, _c("saya", col, mono), 1.7)
		_line(s0, s0.lerp(s1, 0.1), _c("gold", col, mono), 2.0)
		_line(s1, s1.lerp(s0, 0.08), _c("gold", col, mono), 2.0)
		if p.get("stow", false):
			var d := (s1 - s0).normalized()
			_line(s1 + d * 0.6, s1 + d * 4.0, _c("grip", col, mono), 1.5)
			_line(s1 + d * 0.5 - Vector2(-d.y, d.x) * 1.8, s1 + d * 0.5 + Vector2(-d.y, d.x) * 1.8, _c("gold", col, mono), 1.2)
			_tassel(s1 + d * 4.2, hf, col, mono)


## The red tassel on a jian's pommel.
func _tassel(q: Vector2, hf: float, col: Color, mono: bool) -> void:
	var w := sin(t * 4.0) * 0.8
	var m := q + Vector2(-0.8 - hf * 0.2 + w * 0.4, 2.4)
	_line(q, m, _c("tassel", col, mono), 0.7)
	_line(m, m + Vector2(-0.6 - hf * 0.3 + w, 3.0), _c("tassel", col, mono), 1.5)


func _batch18_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 3.0) * 0.5
	if spiderrider:
		# a shaggy collar of spider hair and a fang on a thong
		for i in 5:
			var q := (sh - fwd * (w1 - 0.2)).lerp(sh + fwd * (w1 - 0.4), i / 4.0) + up * 0.6
			_line(q, q - up * 2.0 + fwd * (i - 2) * 0.4, _c("leg2", col, mono), 1.5)
		_poly([sh + fwd * 1.2 - up * 1.8, sh + fwd * 2.4 - up * 1.8, sh + fwd * 1.5 - up * 4.2], _c("fang", col, mono))
	elif skelpirate:
		# the coat hangs open on the bare ribs: gold braid down its edge, a red
		# sash, a crossbelt, a tarnished epaulette
		var cc := _c("coat", col, mono)
		_poly([sh - fwd * 3.2 + up * 0.8, sh + fwd * 0.4 + up * 0.9, hip - fwd * 0.2 + up * 0.6, hip - fwd * 3.4 + up * 0.2], cc)
		_poly_safe([hip - fwd * 3.4 + up * 0.8, hip - fwd * 0.2 + up * 0.8, hip + Vector2(0.2 + sw, 5.6), hip + Vector2(-1.8 - cf * 0.4, 4.4), hip + Vector2(-3.0 - cf * 0.5 + sw, 7.4),
			hip + Vector2(-5.2 - cf * 0.8, 5.2)], cc)
		_line(hip - fwd * 3.2 + up * 1.0, hip + fwd * 2.6 + up * 1.0, _c("sash", col, mono), 1.7)
		_line(hip - fwd * 1.8 + up * 0.8, hip + Vector2(-2.6 - cf * 0.3 + sw, 5.0), _c("sash", col, mono), 1.1)
		if not mono:
			_line(sh + fwd * 0.4 + up * 0.6, hip - fwd * 0.1 + up * 1.8, _c("gold", col, mono), 0.7)
			for i in 3:
				_circ(sh.lerp(hip, 0.2 + i * 0.24) - fwd * 0.7, 0.45, _c("gold", col, mono))
		_line(sh - fwd * 1.8 + up * 0.2, hip + fwd * 2.4 + up * 1.8, _c("belt", col, mono), 0.9)
		var ep := sh - fwd * 0.4 + up * 0.9
		_line(ep - fwd * 1.8, ep + fwd * 1.6, _c("gold", col, mono), 1.3)
		for i in 3:
			_line(ep + fwd * (i - 1.4) * 1.1, ep + fwd * (i - 1.4) * 1.2 - up * 1.7, _c("gold", col, mono), 0.6)
	elif chirurgion:
		# a long linen apron, well used, over a black doublet; a belt with a
		# row of little steel tools in it; a starched ruff
		var ap := _c("apron", col, mono)
		_poly([sh - fwd * 0.6 - up * 1.2, sh + fwd * (w1 - 0.4) - up * 1.2, hip + fwd * (w0 + 0.2) + up * 1.0, hip - fwd * 1.2 + up * 1.0], ap)
		_poly([hip - fwd * 1.6 + up * 1.0, hip + fwd * (w0 + 0.3) + up * 1.0, hip + Vector2(5.0 + sw * 0.3, 7.6), hip + Vector2(-0.8 + sw * 0.3, 8.2)], ap)
		_line(sh + fwd * 0.2 + up * 0.6, sh + fwd * 0.4 - up * 1.4, ap, 0.9)
		if not mono:
			var st := _c("stain", col, mono)
			_circ(sh.lerp(hip, 0.62) + fwd * 1.6, 1.0, st)
			_circ(hip + Vector2(2.4, 3.6), 1.3, st)
			_circ(hip + Vector2(3.6, 5.2), 0.7, st)
			_circ(hip + Vector2(0.9, 5.6), 0.6, st)
		_line(hip - fwd * (w0 + 0.1) + up * 1.2, hip + fwd * (w0 + 0.2) + up * 1.2, _c("belt", col, mono), 1.3)
		for i in 3:
			var q := hip + fwd * (-2.2 + i * 1.3) + up * 1.0
			_line(q + up * 1.3, q - up * (1.6 + (i % 2) * 0.7), _c("blade", col, mono), 0.6)
		var rf := _c("linen", col, mono)
		for i in 5:
			_circ(sh + fwd * (-2.4 + i * 1.3) + up * (1.2 + (i % 2) * 0.5), 1.1, rf)
	elif wuxia:
		# white robes crossed over with a blue edge, a broad sash with a jade
		# pendant, and long tails that float behind
		var rb := _c("coat", col, mono)
		var f := sin(t * 2.6) * 0.8
		_poly_safe([hip - fwd * (w0 + 0.2) + up * 0.8, hip + fwd * 0.4 + up * 0.8, hip + Vector2(-2.4 - cf * 0.6, 8.6 + f * 0.3), hip + Vector2(-7.6 - cf * 1.5, 7.4 + f), hip + Vector2(-5.2 - cf * 0.8, 3.6)], rb)
		_poly([hip - fwd * 0.2 + up * 0.8, hip + fwd * (w0 + 0.2) + up * 0.8, hip + Vector2(4.6 + sw * 0.4, 8.0), hip + Vector2(0.8 + sw * 0.4, 8.4)], _c("tunic2", col, mono))
		var bl := _c("sash", col, mono)
		_line(hip - fwd * (w0 + 0.1) + up * 1.6, hip + fwd * (w0 + 0.1) + up * 1.6, bl, 2.2)
		_line(hip - fwd * 1.6 + up * 1.0, hip + Vector2(-5.0 - cf * 1.2, 6.0 + f), bl, 1.1)
		_line(sh - fwd * 0.8 + up * 0.9, sh.lerp(hip, 0.62) + fwd * 2.1, bl, 0.9)
		_line(sh + fwd * 2.0 + up * 0.6, sh + fwd * 0.4 - up * 0.6, bl, 0.9)
		if not mono:
			_line(hip + Vector2(-2.2 - cf * 0.6, 8.4 + f * 0.3), hip + Vector2(-7.4 - cf * 1.5, 7.2 + f), bl, 0.7)
			_line(hip + Vector2(0.8 + sw * 0.4, 8.2), hip + Vector2(4.6 + sw * 0.4, 7.8), bl, 0.7)
			var jd := hip + fwd * 1.8 + up * 0.6
			_line(jd, jd + Vector2(sw * 0.4, 2.4), _c("tassel", col, mono), 0.5)
			_circ(jd + Vector2(sw * 0.5, 3.2), 0.9, _c("jade", col, mono))


## The rear arm's sleeve and what that hand holds.
func _batch18_off(sh: Vector2, bh: Vector2, fwd: Vector2, up: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var a := sh - fwd * 1.5
	if skelpirate:
		# no hand there: an iron cup and a hook
		_line(a, a.lerp(bh, 0.66), _c("coat", col, mono).darkened(0.25) if not mono else col, 2.6)
		var ir := _c("barrel", col, mono)
		_line(a.lerp(bh, 0.84), bh, ir, 2.2)
		var d := (bh - a).normalized() if a.distance_to(bh) > 0.1 else fwd
		var n := Vector2(d.y, -d.x)
		var prev := bh
		for i in range(1, 7):
			var an := PI * 1.25 * i / 6.0
			var q := bh + d * (1.2 + sin(an) * 2.2) + n * (1.0 - cos(an)) * 1.5
			_line(prev, q, _c("blade", col, mono), 1.0)
			prev = q
	elif chirurgion:
		_line(a.lerp(bh, 0.5), bh, _c("skin", col, mono), 1.9)
		# a pair of forceps
		var fd := (fwd * 1.0 + up * 0.5).normalized()
		var fn := Vector2(-fd.y, fd.x)
		for s in [-1.0, 1.0]:
			_line(bh, bh + fd * 2.6 + fn * s * 1.1, _c("blade", col, mono), 0.7)
			_line(bh + fd * 2.6 + fn * s * 1.1, bh + fd * 5.2 + fn * s * 0.3, _c("blade", col, mono), 0.7)
		_circ(bh, 1.1, _c("skin", col, mono))
	elif wuxia:
		_wide_sleeve(a, bh, _c("arm2", col, mono), _c("sash", col, mono), mono)
		# two fingers out straight: the sword seal
		var sd := up if p.get("seal", false) else (bh - a).normalized()
		_circ(bh, 1.1, _c("skin", col, mono))
		_line(bh, bh + sd * 2.6, _c("skin", col, mono), 0.9)


## A sleeve that opens wide at the wrist and hangs from the arm.
func _wide_sleeve(a: Vector2, h: Vector2, c: Color, edge: Color, mono: bool) -> void:
	var w := sin(t * 3.2 + a.x) * 0.6
	var e := a.lerp(h, 0.92)
	_poly_safe([a.lerp(h, 0.2) + Vector2(0, -1.0), e + Vector2(0, -1.3), e + Vector2(0.2, 1.0), e + Vector2(-1.6 + w, 5.2), a.lerp(h, 0.4) + Vector2(-0.6, 2.2)], c)
	if not mono:
		_line(e + Vector2(0.2, 0.6), e + Vector2(-1.6 + w, 5.0), edge, 0.7)


func _batch18_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	if skelpirate:
		_line(sh, sh.lerp(hand, 0.62), _c("coat", col, mono), 2.8)
		_line(sh.lerp(hand, 0.54), sh.lerp(hand, 0.66), _c("gold", col, mono), 3.0)
	elif chirurgion:
		# sleeves rolled to the elbow
		_line(sh.lerp(hand, 0.5), hand, _c("skin", col, mono), 2.0)
		_line(sh.lerp(hand, 0.44), sh.lerp(hand, 0.54), _c("linen", col, mono), 3.0)
	elif wuxia:
		_wide_sleeve(sh, hand, _c("arm", col, mono), _c("sash", col, mono), mono)
		_circ(hand, 1.2, _c("skin", col, mono))


func _batch18_head(h: Vector2, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	if chirurgion:
		# grey at the sides under a black physician's cap, a pointed beard, a
		# brass loupe strapped over the eye
		_circ(h + Vector2(-1.2, -0.4), 2.9, hc)
		_circ(h + Vector2(1.0, 0.4), 2.5, _c("skin", col, mono))
		_poly([h + Vector2(0.8, 1.6), h + Vector2(3.4, 1.4), h + Vector2(3.0, 5.4), h + Vector2(1.2, 3.6)], hc)
		_line(h + Vector2(1.8, 1.3), h + Vector2(3.8, 1.3), hc, 0.8)
		var cp := _c("cap", col, mono)
		_poly([h + Vector2(-3.9, 0.2), h + Vector2(-3.6, -3.0), h + Vector2(-1.4, -5.4), h + Vector2(1.8, -5.2), h + Vector2(3.2, -2.6), h + Vector2(-1.2, -1.8), h + Vector2(-1.8, 0.6)], cp)
		if not mono:
			_line(h + Vector2(-3.4, -2.4), h + Vector2(3.2, -2.9), cp.lightened(0.16), 0.7)
			_line(h + Vector2(-2.6, -1.4), h + Vector2(2.0, -0.6), _c("belt", col, mono), 0.6)
		_circ(h + Vector2(2.4, -0.5), 1.6, _c("gold", col, mono))
		if not mono:
			_circ(h + Vector2(2.5, -0.5), 1.05, _c("lens", col, mono))
	elif wuxia:
		# black hair drawn up through a silver crown, the rest loose down the
		# back; a lock at the temple; two long ribbons
		_circ(h + Vector2(-1.0, -1.1), 3.0, hc)
		_circ(h + Vector2(1.1, 0.5), 2.3, _c("skin", col, mono))
		_poly([h + Vector2(2.9, -1.8), h + Vector2(1.0, -3.9), h + Vector2(-2.0, -3.6), h + Vector2(-1.0, -0.8), h + Vector2(0.6, -1.9)], hc)
		_line(h + Vector2(0.2, -1.2), h + Vector2(-0.2 - hf * 0.2, 4.2), hc, 0.9)
		_circ(h + Vector2(-1.6, -5.2), 1.6, hc)
		_line(h + Vector2(-2.9, -4.0), h + Vector2(-0.4, -4.3), _c("gold", col, mono), 1.3)
		_line(h + Vector2(-4.0, -4.6), h + Vector2(0.9, -5.4), _c("gold", col, mono), 0.6)
		for k in 2:
			var w := sin(t * 4.4 + k * 1.3) * 0.9
			var m := h + Vector2(-5.4 - hf * 0.8, -2.0 + k * 1.8 + w)
			_line(h + Vector2(-2.4, -4.2), m, _c("sash", col, mono), 0.9)
			_line(m, m + Vector2(-3.6 - hf * 0.8, 2.2 - w), _c("sash", col, mono), 0.8)


## The skeleton pirate's hat and beard, over the skull at h: a great cocked hat
## edged in gold with a death's head on it, a red plume, barnacles on the brim,
## and seaweed hanging off the jawbone (which drops by jd).
func _captain_hat(h: Vector2, jd: Vector2, hf: float, col: Color, mono: bool) -> void:
	var wd := _c("weed", col, mono)
	for i in 4:
		var q := h + Vector2(0.4 + i * 0.8, 3.4) + jd
		_line(q, q + Vector2(-0.5 - hf * 0.15 + sin(t * 3.0 + i) * 0.5, 3.2 + (i % 2) * 1.4), wd if i % 2 == 0 or mono else wd.darkened(0.25), 1.0)
	var pl := _c("plume", col, mono)
	var prev := h + Vector2(-2.6, -4.2)
	for i in 4:
		var q := h + Vector2(-4.4 - i * (1.5 + hf * 0.12), -7.4 + i * i * 0.5 + sin(t * 4.0 + i) * 0.3)
		_line(prev, q, pl, 2.2 - i * 0.35)
		prev = q
	var ht := _c("hat", col, mono)
	_poly_safe([h + Vector2(-6.4, -1.4), h + Vector2(-4.6, -6.0), h + Vector2(-1.2, -5.4), h + Vector2(0.8, -7.0), h + Vector2(3.4, -5.6), h + Vector2(6.2, -3.2), h + Vector2(3.0, -2.2)], ht)
	_line(h + Vector2(-6.2, -1.5), h + Vector2(3.0, -2.3), _c("gold", col, mono), 0.8)
	_line(h + Vector2(3.0, -2.3), h + Vector2(6.0, -3.2), _c("gold", col, mono), 0.8)
	if not mono:
		_circ(h + Vector2(1.0, -4.6), 1.0, _c("skin", col, mono))
		_line(h + Vector2(-0.6, -3.1), h + Vector2(2.6, -3.5), _c("skin", col, mono), 0.5)
		for v in [Vector2(-4.4, -3.4), Vector2(-3.4, -2.6), Vector2(-4.8, -2.3)]:
			_circ(h + v, 0.55, _c("bone2", col, mono))


## The chirurgion's bone saw: a pistol grip, a bright toothed blade, a thin bow
## of steel arched over its back. "tool" swaps it for a mallet or a needle.
func _bonesaw(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int, tool: String) -> void:
	if tool == "needle":
		_line(hand, hand + sw_d * 6.5, _c("blade_hi", col, mono), 0.8)
		_tip = _tp(hand + sw_d * 6.5)
		return
	if tool == "mallet":
		var mh := hand + sw_d * 10.0
		_line(hand - sw_d * 2.0, mh, _c("grip", col, mono), 1.5)
		_poly([mh + perp * 4.4 - sw_d * 2.4, mh + perp * 4.4 + sw_d * 2.4, mh - perp * 4.4 + sw_d * 2.4, mh - perp * 4.4 - sw_d * 2.4], _c("wood", col, mono))
		for s in [-1.0, 1.0]:
			_line(mh + perp * s * 3.4 - sw_d * 2.4, mh + perp * s * 3.4 + sw_d * 2.4, _c("gold", col, mono), 0.8)
		_tip = _tp(mh + sw_d * 2.4)
		return
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + sw_d.rotated(deg_to_rad(s * i * 20.0)) * 13.0, ec, 1.8)
	var st := _c("blade", col, mono)
	var b0 := hand + sw_d * 1.6
	var b1 := hand + sw_d * 13.4
	_poly([b0 - perp * 0.5, b1 - perp * 0.5, b1 + perp * 0.9, b0 + perp * 1.1], st)
	for i in 7:
		var q := b0.lerp(b1, (i + 0.3) / 7.0) + perp * 0.9
		_poly([q, q + sw_d * 1.5, q + sw_d * 0.5 + perp * 1.2], st)
	var br := _c("gold", col, mono)
	_line(b0 - perp * 0.4, b0 - perp * 3.0 + sw_d * 0.6, br, 0.9)
	_line(b0 - perp * 3.0 + sw_d * 0.6, b1 - perp * 2.6 - sw_d * 0.6, br, 0.9)
	_line(b1 - perp * 2.6 - sw_d * 0.6, b1 - perp * 0.2, br, 0.9)
	if not mono:
		_line(b0, b1, _c("blade_hi", col, mono), 0.5)
	_line(hand + sw_d * 1.4, hand - sw_d * 1.6 + perp * 1.0, _c("grip", col, mono), 2.0)
	_line(hand - sw_d * 1.6 + perp * 1.0, hand - sw_d * 2.2 + perp * 2.6, _c("grip", col, mono), 1.5)
	_tip = _tp(b1)


## The wuxia's jian: long, straight, narrow, double-edged, with a small winged
## guard and a red tassel.
func _jian(hand: Vector2, sw_d: Vector2, perp: Vector2, hf: float, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ec: Color = pal["sash"].lightened(0.4)
				ec.a = col.a * 0.45 / i
				_line(hand, hand + sw_d.rotated(deg_to_rad(s * i * 20.0)) * 18.0, ec, 1.6)
	_tassel(hand - sw_d * 3.4, hf, col, mono)
	_poly([hand + perp * 0.9, hand + sw_d * 16.0 + perp * 0.7, hand + sw_d * 18.4, hand + sw_d * 16.0 - perp * 0.7, hand - perp * 0.9], _c("blade", col, mono))
	if not mono:
		_line(hand + sw_d * 1.0, hand + sw_d * 17.0, _c("blade_hi", col, mono), 0.5)
	_line(hand - sw_d * 3.2, hand, _c("grip", col, mono), 1.5)
	_line(hand + perp * 1.9 + sw_d * 0.8, hand, _c("gold", col, mono), 1.2)
	_line(hand - perp * 1.9 + sw_d * 0.8, hand, _c("gold", col, mono), 1.2)
	_tip = _tp(hand + sw_d * 18.4)


## The sphinx: a lioness's body, a pair of great banded wings, and a woman's
## head under a striped nemes. Bear pose keys (rise, maw, dip, lunge, down,
## gallop) and howl (chin up), plus: sit (0..1, upright on her haunches), wing
## (0 folded .. 1 spread), fly (wings beating), and claw / claw2 (degrees: the
## near / far foreleg swings out that way, talons bared; 0 is straight at the foe).
func _sphinx(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.2 if gallop else 0.0
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var down := float(p.get("down", 0.0))
	var sit := float(p.get("sit", 0.0))
	var wing := float(p.get("wing", 0.15))
	if p.get("fly", false):
		wing = 0.6 + sin(t * 15.0) * 0.4
	elif gallop:
		wing += sin(t * 9.0) * 0.12
	var fur := _c("horse", col, mono)
	var fur2 := _c("horse2", col, mono)
	var pale := _c("belly", col, mono)
	var breath := sin(t * 2.4) * 0.4
	var sink := sit * 5.0 + down * 8.0  # how far the body has settled
	_base += Vector2(float(p.get("lunge", 0.0)), sink)
	_pivot = Vector2(-9, -11)
	var floor_y := -1.0 - sink
	# the body tips up about the hips; the head, legs and tail follow, level
	var tilt := -deg_to_rad(rise * 45.0 + sit * 30.0)
	var piv := _pivot
	var B := func(x: float, y: float) -> Vector2: return piv + (Vector2(x, y) - piv).rotated(tilt)
	# far wing
	_sphinx_wing(B.call(4.0, -22.5), wing + 0.06, 0.94, 0.28, col, mono)
	# the tail: a long curl up to a dark tuft
	var tw := sin(t * 2.0) * 1.4 + (2.0 if gallop else 0.0)
	var tl := [B.call(-13.0, -18.5), Vector2(-18.5, -14.5), Vector2(-23.0, -15.0 + tw * 0.6), Vector2(-25.5, -19.0 + tw), Vector2(-24.0, -23.0 + tw)]
	for i in 4:
		_line(tl[i], tl[i + 1], fur, 2.0 - i * 0.2)
	_circ(tl[4], 1.7, _c("mane", col, mono))
	_line(tl[4], tl[4] + Vector2(1.2, -2.8), _c("mane", col, mono), 1.4)
	# far legs
	_sphinx_leg(Vector2(-7.5, -13.5), floor_y, ph + 0.5, gallop, 13.0, true, fur2, col, mono)
	if p.has("claw2"):
		_sphinx_swipe(B.call(9.5, -16.0), float(p["claw2"]), fur2, col, mono)
	else:
		_sphinx_leg(B.call(9.0, -14.0), floor_y, ph, gallop, 14.5, false, fur2, col, mono)
	# body: deep chest, tucked waist, a round haunch
	_poly([B.call(-14.0, -16.0), B.call(-12.0, -21.0), B.call(-4.0, -21.8 + breath), B.call(4.0, -23.4 + breath), B.call(10.0, -23.6),
		B.call(12.6, -18.0), B.call(9.0, -12.4), B.call(2.0, -12.4), B.call(-5.0, -14.0), B.call(-12.0, -12.0)], fur)
	_poly([B.call(9.0, -12.6), B.call(12.4, -18.0), B.call(10.6, -21.0), B.call(8.4, -16.0)], pale)
	_circ(Vector2(-9.6, -15.6), 4.7, fur)
	if not mono:
		_line(B.call(-4.0, -14.6), B.call(2.0, -13.0), fur2, 0.7)
	# near hind leg
	_sphinx_leg(Vector2(-10.5, -13.0), floor_y, ph, gallop, 13.0, true, fur, col, mono)
	# near wing, over the back
	_sphinx_wing(B.call(2.0, -21.0), wing, 1.0, 0.0, col, mono)
	# neck and head
	var nb: Vector2 = B.call(9.0, -21.5)
	var hd := nb + Vector2(2.4 + dip * 3.5 + down * 4.0, -10.0 + dip * 4.0 + down * 8.0)
	_sphinx_head(nb, hd, -float(p.get("howl", 0.0)) * 0.5 + dip * 0.25 + down * 0.5, maw, down > 0.8, col, mono)
	# the near foreleg, striking or planted
	if p.has("claw"):
		_sphinx_swipe(B.call(6.5, -16.0), float(p["claw"]), fur, col, mono)
	else:
		_tip = _tp(_sphinx_leg(B.call(6.0, -14.0), floor_y, ph + 0.5, gallop, 14.5, false, fur, col, mono))


## One of the sphinx's legs from its top down to the ground; a paw that cannot
## reach (she is rearing) hangs, tucked. Returns where the paw is.
func _sphinx_leg(top: Vector2, floor_y: float, phase: float, gallop: bool, ln: float, hind: bool, c: Color, col: Color, mono: bool) -> Vector2:
	var sw := sin(phase * TAU) * 7.0 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 4.0 if gallop else 0.0
	var foot := Vector2(top.x + sw, minf(floor_y, top.y + ln) - lift)
	if foot.y < floor_y - 1.0 and not gallop:
		foot += Vector2(3.0, -3.0)
	var knee := top.lerp(foot, 0.5) + Vector2(-1.4 if hind else 0.5, 0)
	_line(top, knee, c, 3.6)
	_line(knee, foot, c, 2.6)
	_line(foot, foot + Vector2(2.2, 0.2), c, 2.4)
	if not mono:
		for i in 2:
			_line(foot + Vector2(3.0, -0.3 + i * 0.9), foot + Vector2(4.3, 0.3 + i * 0.8), _c("blade", col, mono), 0.7)
	return foot + Vector2(4.0, 0.4)


## A foreleg flung out at "deg" with the talons bared.
func _sphinx_swipe(top: Vector2, deg: float, c: Color, col: Color, mono: bool) -> void:
	var d := Vector2.from_angle(deg_to_rad(deg))
	var n := Vector2(-d.y, d.x)
	var elbow := top + Vector2.from_angle(deg_to_rad(deg + 24.0)) * 6.5
	var paw := top + d * 13.0
	_line(top, elbow, c, 3.8)
	_line(elbow, paw, c, 3.0)
	_circ(paw, 2.3, c)
	var cl := _c("blade", col, mono)
	for i in 3:
		var root := paw + d * 1.4 + n * (i - 1) * 1.6
		var bend := root + d * 2.4 + n * 0.1
		_line(root, bend, cl, 1.1)
		_line(bend, bend + d * 1.6 + n * 1.1, cl, 0.8)
	_tip = _tp(paw + d * 5.0)


## One of the sphinx's wings: feathers fanned from a short arm, banded gold,
## turquoise and lapis like a tomb painting. w: 0 folded along the back, 1
## spread high; shade darkens the far one.
func _sphinx_wing(root: Vector2, w: float, sc: float, shade: float, col: Color, mono: bool) -> void:
	w = clampf(w, 0.0, 1.1)
	var cs := [_c("wing", col, mono), _c("wing2", col, mono), _c("wing3", col, mono)]
	if not mono:
		for i in 3:
			cs[i] = cs[i].darkened(shade)
	var wrist := root + Vector2.from_angle(deg_to_rad(lerpf(-166.0, -112.0, w))) * lerpf(6.0, 11.0, w) * sc
	var ends := [1.0, 0.66, 0.34]
	for band in 3:
		for k in range(6, -1, -1):
			var f := k / 6.0
			var from := wrist.lerp(root, f * 0.8)
			var ang := lerpf(lerpf(-172.0, -197.0, f), lerpf(-98.0, -186.0, f), w)
			var ln := lerpf(lerpf(15.0, 10.0, f), lerpf(20.0, 10.0, f), w) * sc
			_line(from, from + Vector2.from_angle(deg_to_rad(ang)) * ln * ends[band], cs[band], 2.5)
	_line(root, wrist, cs[2], 2.2)


## The sphinx's head on its neck: a calm face with kohl round the eye, under a
## gold and lapis nemes with a cobra at the brow; a broad collar at the breast.
func _sphinx_head(nb: Vector2, hd: Vector2, ang: float, maw: float, shut: bool, col: Color, mono: bool) -> void:
	var H := func(x: float, y: float) -> Vector2: return hd + Vector2(x, y).rotated(ang)
	var skin := _c("skin", col, mono)
	var gold := _c("gold", col, mono)
	var blue := _c("helm", col, mono)
	# the cloth gathered behind the neck
	_poly([H.call(-1.0, -3.6), H.call(-4.4, -1.6), H.call(-6.8, 4.4), H.call(-5.2, 6.6), H.call(-1.2, 5.0)], blue)
	_line(nb, H.call(-0.2, 2.2), skin, 3.6)
	# broad collar: gold, turquoise, gold
	_poly([nb + Vector2(-3.4, -2.6), nb + Vector2(3.0, -3.4), nb + Vector2(4.6, 0.6), nb + Vector2(2.6, 4.0), nb + Vector2(-2.6, 2.6)], gold)
	if not mono:
		_line(nb + Vector2(-2.6, 0.6), nb + Vector2(2.2, 2.2), _c("wing2", col, mono), 0.9)
		_line(nb + Vector2(2.2, 2.2), nb + Vector2(3.8, -0.6), _c("wing2", col, mono), 0.9)
	# face
	_circ(H.call(0.5, 0.0), 3.4, skin)
	_poly([H.call(0.6, 1.6), H.call(3.7, 0.8), H.call(3.2, 3.2), H.call(1.4, 3.8)], skin)
	_poly([H.call(3.4, -1.0), H.call(4.7, 0.7), H.call(3.4, 1.0)], skin)
	# nemes: crown and the front lappet, striped
	_poly([H.call(-3.9, 0.2), H.call(-3.5, -3.0), H.call(-1.0, -4.6), H.call(2.4, -4.2), H.call(3.9, -2.0), H.call(1.4, -1.8),
		H.call(0.2, 0.2), H.call(-0.4, 3.4), H.call(0.4, 8.0), H.call(-2.8, 8.2), H.call(-3.6, 4.0)], gold)
	if not mono:
		for i in 3:
			_line(H.call(-3.5 + i * 1.7, -2.6 - i * 0.6), H.call(-1.8 + i * 1.5, -0.2 - i * 0.8), blue, 0.8)
		for i in 4:
			_line(H.call(-3.4 + i * 0.1, 1.4 + i * 1.9), H.call(-0.4 + i * 0.2, 1.2 + i * 1.9), blue, 0.8)
	_line(H.call(1.2, -2.2), H.call(3.8, -2.4), blue, 0.8)
	_line(H.call(3.4, -2.8), H.call(4.4, -4.8), gold, 0.9)
	_circ(H.call(4.5, -5.0), 0.7, gold)
	_eye = _tp(H.call(2.3, -0.4))
	if mono:
		return
	var kohl := Color(0.08, 0.05, 0.12, col.a)
	_line(H.call(0.5, 0.2), H.call(3.4, -0.6), kohl, 0.7)
	if not shut:
		var eg := _c("eye", col, mono)
		draw_circle(_eye, 1.5, Color(eg.r, eg.g, eg.b, 0.3 * col.a))
		draw_rect(Rect2(_eye - Vector2(0.4, 0.4), Vector2(1, 1)), eg)
	if maw > 0.3:
		_circ(H.call(2.8, 2.0), 0.6 + maw * 0.6, Color(0.45, 0.06, 0.1, col.a))
		_line(H.call(2.4, 1.3), H.call(2.5, 2.1), Color(1, 0.98, 0.9, col.a), 0.5)
	else:
		_line(H.call(2.2, 2.1), H.call(3.5, 1.9), _c("lips", col, mono), 0.7)


## The tyrannosaur: a huge head and a long heavy tail, balanced like a seesaw
## over two great legs, and two very small arms. Bear pose keys (rise tips the
## chest up and the tail down, dip the other way; maw, lunge, down, gallop),
## plus: howl (head thrown up), stomp (0..1, the near foot lifted), toss
## (degrees the head swings by) and arms (0..1, the little claws reaching out).
func _trex(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 2.6 if gallop else 0.0
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var howl := float(p.get("howl", 0.0))
	var down := float(p.get("down", 0.0))
	var stomp := float(p.get("stomp", 0.0))
	var hide := _c("horse", col, mono)
	var hide2 := _c("horse2", col, mono)
	var pale := _c("belly", col, mono)
	var dark := _c("mane", col, mono)
	var breath := sin(t * 2.2) * 0.5
	var bob := absf(sin(ph * TAU)) * 1.5 if gallop else 0.0
	var sink := down * 14.0 - bob - stomp * 1.0
	_base += Vector2(float(p.get("lunge", 0.0)), sink)
	_pivot = Vector2(-5, -25)
	var floor_y := -1.0 - sink
	# everything but the legs tips about the hips
	var tilt := deg_to_rad(dip * 30.0 - rise * 26.0 + down * 4.0)
	var piv := _pivot
	var B := func(x: float, y: float) -> Vector2: return piv + (Vector2(x, y) - piv).rotated(tilt)
	# far leg and far arm
	_trex_leg(Vector2(-2.5, -23.0), Vector2(5.0, floor_y), ph + 0.5, gallop, 0.0, down, hide2, col, mono)
	_trex_arm(B.call(12.5, -22.0), float(p.get("arms", 0.0)), 0.5, hide2, col, mono)
	# the tail: thick at the root, swaying at the tip
	var tl := []
	for i in 8:
		var f := i / 7.0
		var sway := sin(t * (9.0 if gallop else 2.0) - f * 3.0) * 2.6 * f * (1.0 - down)
		var q: Vector2 = B.call(-8.0 - f * 29.0, -26.0 - sin(f * PI) * 1.5 + f * 3.0 + sway)
		q.y = minf(q.y, floor_y - 1.0)
		tl.append(q)
	for i in 7:
		_line(tl[i], tl[i + 1], hide, 11.0 - i * 1.5)
	for i in range(1, 7):
		var half := (11.0 - i * 1.5) * 0.5
		_line(tl[i] + Vector2(0, -half), tl[i] + Vector2(-1.0, half * 0.1), dark, 1.2)
	# body: rump, barrel, chest, then the pale belly and the stripes
	_poly([B.call(-13.0, -26.0), B.call(-9.0, -33.0), B.call(0.0, -35.0 + breath * 0.4), B.call(9.0, -35.0 + breath), B.call(15.0, -31.0),
		B.call(16.0, -24.0), B.call(11.0, -18.5), B.call(2.0, -16.5), B.call(-7.0, -17.5), B.call(-12.0, -21.0)], hide)
	_poly([B.call(16.0, -27.0), B.call(16.0, -23.5), B.call(11.0, -18.0), B.call(2.0, -16.0), B.call(-5.0, -17.0), B.call(3.0, -19.6), B.call(11.0, -22.0)], pale)
	for i in 5:
		var sx := -8.0 + i * 4.6
		_line(B.call(sx, -33.4 - (0.8 if i in [2, 3] else 0.0)), B.call(sx + 1.4, -28.0 + (i % 2) * 1.6), dark, 1.4)
	# neck and head; the head stays nearly level whatever the body does
	var nb: Vector2 = B.call(11.0, -29.5)
	var hd: Vector2 = B.call(17.0, -38.0) + Vector2(dip * 1.5 + down * 3.0, down * 14.0)
	if down > 0.0:
		hd.y = minf(hd.y, floor_y - 5.0)
	var ha := tilt * 0.5 - howl * deg_to_rad(38.0) + deg_to_rad(float(p.get("toss", 0.0)))
	_line(nb, hd, hide, 12.0)
	_line(nb + Vector2(2.4, 3.0), hd + Vector2(1.0, 3.4), pale, 5.0)
	_trex_head(hd, ha, maw, down > 0.8, col, mono)
	# near leg, then the near arm over the chest
	_trex_leg(Vector2(-6.0, -23.5), Vector2(-3.0, floor_y), ph, gallop, stomp, down, hide, col, mono)
	_trex_arm(B.call(13.0, -23.0), float(p.get("arms", 0.0)), 0.0, hide, col, mono)


## One of the tyrannosaur's legs: a drumstick of a thigh, a shin slanting back
## to a raised heel, and three clawed toes. Folds up as the body sinks (down).
func _trex_leg(top: Vector2, foot: Vector2, phase: float, gallop: bool, stomp: float, down: float, c: Color, col: Color, mono: bool) -> void:
	if gallop:
		foot += Vector2(sin(phase * TAU) * 9.0, -maxf(0.0, cos(phase * TAU)) * 6.0)
	foot += Vector2(4.0, -8.0) * stomp + Vector2(5.0, 0.0) * down
	var heel := foot + Vector2(-4.5, -7.0 + down * 5.0)
	var knee := top.lerp(heel, 0.5) + Vector2(6.5, -0.5)
	_circ(top, 6.4, c)
	_line(top, knee, c, 8.4)
	_line(knee, heel, c, 4.8)
	_line(heel, foot, c, 3.6)
	_line(foot + Vector2(-1.0, 0.0), foot + Vector2(4.6, 0.2), c, 2.8)
	if mono:
		return
	_line(top + Vector2(-2.0, -4.0), top + Vector2(1.0, 0.5), _c("mane", col, mono), 1.3)
	_line(top + Vector2(2.0, -4.0), top + Vector2(4.0, 0.0), _c("mane", col, mono), 1.3)
	for i in 3:
		var at := foot + Vector2(1.6 + i * 2.0, 0.6)
		_line(at, at + Vector2(1.6, 0.6), _c("blade", col, mono), 1.0)


## One of the tyrannosaur's arms: two joints, two claws, no reach at all.
func _trex_arm(top: Vector2, out: float, off: float, c: Color, col: Color, mono: bool) -> void:
	var wig := sin(t * lerpf(3.0, 26.0, out) + off * TAU) * lerpf(0.4, 2.0, out)
	var elbow := top + Vector2(0.5 + out * 2.0, 3.4 - out * 1.4)
	var paw := elbow + Vector2(3.4 + out * 1.4, 0.6 - out * 1.6 + wig)
	_line(top, elbow, c, 2.8)
	_line(elbow, paw, c, 2.2)
	for i in 2:
		_line(paw + Vector2(0.4, -0.6 + i * 1.4), paw + Vector2(2.2, 0.2 + i * 1.6), _c("blade", col, mono), 0.9)


## The tyrannosaur's head: a deep skull with a red brow, a small mean eye, and
## jaws full of teeth that open very wide indeed (maw). hd is where it meets
## the neck, ang how far it is tipped.
func _trex_head(hd: Vector2, ang: float, maw: float, shut: bool, col: Color, mono: bool) -> void:
	var a_up := ang - maw * 0.28  # the skull lifts a little as the jaw drops
	var a_lo := ang + maw * 0.55
	var U := func(x: float, y: float) -> Vector2: return hd + Vector2(x, y).rotated(a_up)
	var J := func(x: float, y: float) -> Vector2: return hd + Vector2(1.0, 2.0).rotated(a_up) + Vector2(x - 1.0, y - 2.0).rotated(a_lo)
	var hide := _c("horse", col, mono)
	var pale := _c("belly", col, mono)
	var tooth := _c("blade", col, mono)
	# the inside of the mouth, and the tongue
	if maw > 0.1 and not mono:
		_poly_safe([U.call(1.0, 1.0), U.call(17.0, 1.4), J.call(16.0, 3.0), J.call(1.0, 4.0)], Color(0.42, 0.07, 0.1, col.a))
		_line(J.call(4.0, 3.2), J.call(12.0, 2.4), Color(0.85, 0.36, 0.4, col.a), 1.9)
	# lower jaw and its teeth
	_poly([J.call(-1.0, 1.0), J.call(6.0, 3.0), J.call(16.4, 2.8), J.call(16.0, 5.2), J.call(7.0, 7.0), J.call(0.0, 6.4)], hide)
	_line(J.call(3.0, 6.2), J.call(15.4, 4.8), pale, 1.4)
	if maw > 0.1:
		for i in 5:
			_poly([J.call(6.0 + i * 2.2, 3.2), J.call(7.4 + i * 2.2, 3.2), J.call(6.8 + i * 2.2, 1.0)], tooth)
	# skull
	_circ(U.call(1.0, -1.4), 6.2, hide)
	_poly([U.call(-2.0, -7.0), U.call(4.0, -8.4), U.call(9.0, -6.6), U.call(17.0, -5.0), U.call(19.4, -2.4), U.call(19.0, 2.0),
		U.call(8.0, 3.0), U.call(-1.0, 4.0)], hide)
	for i in 6:
		var tx := 6.4 + i * 2.2
		_poly([U.call(tx, 2.0), U.call(tx + 1.6, 2.0), U.call(tx + 0.8, 4.6 + (i % 2) * 0.8)], tooth)
	_tip = _tp(U.call(17.0, 3.0))
	_eye = _tp(U.call(5.4, -4.4))
	# brow ridge
	_poly([U.call(2.0, -7.4), U.call(5.0, -9.6), U.call(8.6, -7.6), U.call(8.0, -5.6)], _c("band", col, mono))
	if mono:
		return
	_line(U.call(8.0, 2.0), U.call(18.6, 1.4), hide.darkened(0.35), 0.8)
	_line(U.call(-2.6, -5.0), U.call(-0.6, -1.0), _c("mane", col, mono), 1.3)
	_circ(U.call(17.4, -3.0), 0.8, _c("mane", col, mono))
	if shut:
		_line(U.call(4.4, -4.2), U.call(7.0, -4.0), _c("mane", col, mono), 0.9)
	else:
		draw_circle(_eye, 1.5, _c("eye", col, mono))
		draw_rect(Rect2(_eye + Vector2(0.1, -0.6), Vector2(0.8, 1.4)), Color(0.08, 0.04, 0.04, col.a))


# ---- the diver, the katar fighter ----


## The katar fighter's stances: the blades follow the fists, so only the arms
## matter ("arm" the front one, "arm2" the rear one, degrees). "windup" chambers
## a punch, "slash" and "thrust" drive it home, "slash_up" is a rising one.
const KATAR_POSES := {
	"idle":        {"lean": 4,   "crouch": 2, "stance": 6,  "arm": 48,  "sword": 0, "arm2": 72},
	"ready":       {"lean": 14,  "crouch": 4, "stance": 9,  "arm": 8,   "sword": 0, "arm2": -42},
	"run":         {"lean": 36,  "crouch": 4, "stance": 9,  "arm": 148, "sword": 0, "arm2": 166, "hair": 5},
	"run2":        {"lean": 34,  "crouch": 2, "stance": 2,  "arm": 152, "sword": 0, "arm2": 160, "hair": 6},
	"windup":      {"lean": -6,  "crouch": 4, "stance": 9,  "arm": 172, "sword": 0, "arm2": -18, "hair": 2},
	"slash":       {"lean": 26,  "crouch": 5, "stance": 13, "arm": 4,   "sword": 0, "arm2": 152, "hair": 5},
	"lowwind":     {"lean": 26,  "crouch": 7, "stance": 10, "arm": 118, "sword": 0, "arm2": -20, "hair": 3},
	"slash_up":    {"lean": -8,  "crouch": 1, "stance": 8,  "arm": -62, "sword": 0, "arm2": 124, "hair": 4},
	"hurt":        {"lean": -22, "crouch": 3, "stance": 6,  "arm": 70,  "sword": 0, "arm2": 110, "hair": -2},
	"dodge":       {"lean": -32, "crouch": 4, "stance": 9,  "arm": 20,  "sword": 0, "arm2": -50, "hair": 6},
	"crit_ready":  {"lean": 0,   "crouch": 3, "stance": 8,  "arm": -62, "sword": 0, "arm2": -118, "hair": 2},
	"crit_dash":   {"lean": 48,  "crouch": 6, "stance": 13, "arm": 158, "sword": 0, "arm2": 172, "hair": 8},
	"jump":        {"lean": -10, "crouch": 0, "stance": 2,  "arm": -58, "sword": 0, "arm2": -104, "hair": 3},
	"plunge":      {"lean": 34,  "crouch": 0, "stance": 4,  "arm": 48,  "sword": 0, "arm2": 20, "hair": -4},
	"through":     {"lean": 42,  "crouch": 6, "stance": 13, "arm": 8,   "sword": 0, "arm2": 168, "hair": 8},
	"flick":       {"lean": 4,   "crouch": 2, "stance": 7,  "arm": 70,  "sword": 0, "arm2": 90, "hair": 2},
	"thrust_wind": {"lean": -8,  "crouch": 4, "stance": 9,  "arm": 170, "sword": 0, "arm2": 162, "hair": 1},
	"thrust":      {"lean": 28,  "crouch": 5, "stance": 14, "arm": 2,   "sword": 0, "arm2": -8, "hair": 5},
	"charge":      {"lean": 40,  "crouch": 5, "stance": 12, "arm": 12,  "sword": 0, "arm2": -10, "hair": 7},
	"crouch_low":  {"lean": 30,  "crouch": 8, "stance": 10, "arm": 140, "sword": 0, "arm2": 160, "hair": 1},
	"fallen":      {"lean": -38, "crouch": 7, "stance": 8,  "arm": 96,  "sword": 0, "arm2": 130, "hair": -3},
}


## What hangs behind the body: the diver's air tank and the hose that loops up
## from it into the back of the helmet; the katar fighter's braid.
func _batch19_back(hip: Vector2, sh: Vector2, head: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	if diver:
		var t0 := hip - fwd * (4.8 + bw) + up * 1.0
		var t1 := sh - fwd * (4.8 + bw) + up * 0.4
		_line(t0, t1, _c("tank", col, mono), 4.4)
		_line(t0.lerp(t1, 0.25) - fwd * 2.2, t0.lerp(t1, 0.25) + fwd * 2.2, _c("gold", col, mono), 0.9)
		_line(t0.lerp(t1, 0.8) - fwd * 2.2, t0.lerp(t1, 0.8) + fwd * 2.2, _c("gold", col, mono), 0.9)
		if not mono:
			_line(t0 - fwd * 1.1, t1 - fwd * 1.1, _c("tank", col, mono).lightened(0.3), 0.7)
		# the hose, ribbed, swaying a little
		var h0 := t1 + up * 2.2
		var h2 := head - fwd * 3.6 + up * 1.2
		var h1 := (h0 + h2) * 0.5 - fwd * (5.4 + hf * 0.2) + up * (3.4 + sin(t * 2.4) * 0.5)
		var prev := h0
		for i in range(1, 9):
			var f := i / 8.0
			var q := h0.lerp(h1, f).lerp(h1.lerp(h2, f), f)
			_line(prev, q, _c("hose", col, mono), 1.9)
			if not mono and i % 2 == 0:
				_circ(q, 0.6, _c("hose", col, mono).lightened(0.35))
			prev = q
	elif katar:
		# a long black braid bound in gold, its end swinging
		var prev := head + Vector2(-2.6, 0.4)
		var w := sin(t * 2.8) * 0.8
		for i in range(1, 7):
			var f := i / 6.0
			var q := head + Vector2(-3.0 - f * (2.2 + hf * 1.3) + w * f * f, 0.4 + f * (12.0 - minf(absf(hf), 8.0) * 0.9))
			_line(prev, q, _c("hair", col, mono), 2.4 - f * 0.9)
			if i in [2, 4, 6]:
				_circ(q, 0.8, _c("gold", col, mono))
			prev = q


func _batch19_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 3.0) * 0.5
	if diver:
		# lead-soled boots, brass-toed, with a strap
		for b in [[bk, bf], [fk, ff]]:
			var f: Vector2 = b[1]
			_line((b[0] as Vector2).lerp(f, 0.55), f + Vector2(0, -2.2), _c("boots", col, mono), 4.2)
			_poly([f + Vector2(-2.6, -2.6), f + Vector2(2.4, -2.8), f + Vector2(4.6, -1.4), f + Vector2(4.8, 0.6), f + Vector2(-2.8, 0.6)], _c("boots", col, mono))
			_line(f + Vector2(-2.8, 0.4), f + Vector2(4.8, 0.4), _c("lead", col, mono), 1.5)
			_circ(f + Vector2(3.6, -0.9), 1.2, _c("gold", col, mono))
		# the canvas suit, baggy, with creases; a belt of lead weights
		if not mono:
			var fold := _c("tunic2", col, mono)
			for i in 3:
				var q := sh.lerp(hip, 0.5 + i * 0.17)
				_line(q - fwd * (w1 - 0.6), q - fwd * (w1 - 2.4) - up * 0.7, fold, 0.6)
			_line(hip.lerp(fk, 0.55) - Vector2(1.6, 0), hip.lerp(fk, 0.55) + Vector2(1.2, 0.6), fold, 0.6)
		_line(hip - fwd * (w0 + 0.4) + up * 0.9, hip + fwd * (w0 + 0.4) + up * 0.9, _c("belt", col, mono), 1.8)
		for i in 3:
			var q := hip + fwd * (-w0 + 0.8 + i * (w0 * 0.85)) + up * 0.8
			_poly([q - fwd * 1.0 + up * 1.3, q + fwd * 1.0 + up * 1.3, q + fwd * 1.0 - up * 1.5, q - fwd * 1.0 - up * 1.5], _c("lead", col, mono))
		# the brass corselet, bolted down round the collar, and the lead
		# weight hung on the chest
		var br := _c("gold", col, mono)
		_poly([sh - fwd * (w1 + 0.5) - up * 1.6, sh - fwd * (w1 - 0.8) + up * 1.6, sh + fwd * (w1 - 0.6) + up * 1.6, sh + fwd * (w1 + 0.7) - up * 1.6,
			sh + fwd * (w1 - 1.4) - up * 3.2, sh - fwd * (w1 - 1.4) - up * 3.0], br)
		if not mono:
			for i in 5:
				var f := i / 4.0
				_circ((sh - fwd * w1).lerp(sh + fwd * w1, f) - up * (1.2 + sin(f * PI) * 1.2), 0.5, _c("brass2", col, mono))
		var lw := sh.lerp(hip, 0.62) + fwd * 1.2
		_line(sh + fwd * 1.2 - up * 2.0, lw, _c("belt", col, mono), 0.8)
		_poly([lw - fwd * 1.8 + up * 1.3, lw + fwd * 1.8 + up * 1.3, lw + fwd * 1.5 - up * 1.2, lw - up * 2.0, lw - fwd * 1.5 - up * 1.2], _c("lead", col, mono))
	elif katar:
		# loose trousers gathered above gold anklets, bare feet
		for b in [[bk, bf, "pants2"], [fk, ff, "pants"]]:
			var pc := _c(b[2], col, mono)
			var f: Vector2 = b[1]
			var k: Vector2 = b[0]
			_line(hip, k, pc, 3.8)
			_line(k, k.lerp(f, 0.5), pc, 3.8)
			_line(k.lerp(f, 0.5), f + Vector2(0, -2.6), pc, 2.8)
			_line(f + Vector2(-1.2, -2.0), f + Vector2(1.2, -2.0), _c("gold", col, mono), 1.1)
		# a bare waist between the short blouse and the sash
		var m0 := hip.lerp(sh, 0.28)
		var m1 := hip.lerp(sh, 0.52)
		_poly([m0 - fwd * (w0 - 0.2), m0 + fwd * (w0 - 0.2), m1 + fwd * w0, m1 - fwd * w0], _c("skin", col, mono))
		_line(m1 - fwd * w0, m1 + fwd * w0, _c("gold", col, mono), 0.8)
		# the sash, its ends flying, and a fall of cloth in front
		var sc := _c("sash", col, mono)
		_line(hip - fwd * (w0 + 0.2) + up * 1.2, hip + fwd * (w0 + 0.2) + up * 1.2, sc, 2.3)
		_poly([hip + fwd * 0.4 + up * 0.6, hip + fwd * (w0 + 0.2) + up * 0.6, hip + Vector2(3.6 + sw, 6.4), hip + Vector2(1.6 + sw, 7.4)], sc)
		_line(hip - fwd * 2.2 + up * 0.8, hip + Vector2(-5.6 - cf * 1.2, 4.4 + sw), sc, 1.3)
		if not mono:
			_line(hip + Vector2(1.6 + sw, 7.0), hip + Vector2(3.6 + sw, 6.0), _c("gold", col, mono), 0.8)
		# the tiger she is known for: its pelt over the rear shoulder, the
		# ringed tail swinging behind
		var pl := _c("pelt", col, mono)
		var p0 := sh - fwd * (w1 + 0.4) + up * 0.8
		_poly_safe([sh + fwd * 1.4 + up * 1.2, p0, hip + Vector2(-4.8 - cf * 0.7, -1.0 + sw), hip + Vector2(-2.6 - cf * 0.4, 1.4 + sw), sh.lerp(hip, 0.5) - fwd * 1.2], pl)
		_line(sh + fwd * 0.8 + up * 0.6, sh.lerp(hip, 0.62) + fwd * (w0 - 0.4), pl, 1.5)
		var tl := hip + Vector2(-4.2 - cf * 0.6, 0.2 + sw)
		for i in 5:
			var q := tl + Vector2(-0.9 - cf * 0.25 + sin(t * 2.6 - i * 0.6) * 0.5, 1.7)
			_line(tl, q, pl if i % 2 == 0 or mono else _c("stripe", col, mono), 1.5)
			tl = q
		if not mono:
			var sp := _c("stripe", col, mono)
			for i in 3:
				var q := p0.lerp(hip + Vector2(-4.4 - cf * 0.6, -1.0), 0.18 + i * 0.28)
				_line(q, q + fwd * (2.6 - i * 0.4) - up * 0.8, sp, 0.8)


## What the rear hand holds, drawn behind the front arm.
func _batch19_off(sh: Vector2, bh: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var a := sh
	if diver:
		_line(a, bh, _c("arm2", col, mono), 3.0)
		_circ(bh, 1.7, _c("skin", col, mono))
	elif katar:
		_line(a.lerp(bh, 0.3), a.lerp(bh, 0.42), _c("gold", col, mono), 2.4)
		_circ(bh, 1.2, _c("skin", col, mono))
		if not p.get("noweapon", false):
			_katar_blade(bh, Vector2.from_angle(deg_to_rad(float(p.get("arm2", 70.0)))), float(p.get("open", 0.0)), col, mono, 0)


func _batch19_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	if diver:
		# a thick canvas sleeve, a rubber cuff, a leather glove
		_line(sh, hand, _c("arm", col, mono), 3.2)
		_line(sh.lerp(hand, 0.68), sh.lerp(hand, 0.8), _c("belt", col, mono), 3.4)
		_circ(hand, 1.8, _c("skin", col, mono))
	elif katar:
		_line(sh, sh.lerp(hand, 0.28), _c("tunic", col, mono), 2.8)
		_line(sh.lerp(hand, 0.36), sh.lerp(hand, 0.46), _c("gold", col, mono), 2.6)


## The diver's helmet: a great brass globe, a round window in front and one at
## the side with bars over it, a wing nut on top. "flood" (0..1) fills it with
## sea water behind the glass; "port" (0..1) swings the front window open.
func _diver_helmet(h: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var br := _c("gold", col, mono)
	var dk := _c("brass2", col, mono)
	var c := h + Vector2(-0.3, -1.4)
	_line(h + Vector2(-3.4, 3.2), h + Vector2(3.2, 3.2), dk, 2.0)
	_circ(c, 5.6, br)
	_line(c + Vector2(-1.2, -5.8), c + Vector2(1.2, -5.8), dk, 1.4)
	if not mono:
		draw_arc(_tp(c), 5.0, deg_to_rad(60) + _rot, deg_to_rad(165) + _rot, 10, dk, 1.1)
		_line(c + Vector2(-2.8, -3.6), c + Vector2(-0.8, -4.6), _c("blade_hi", col, mono), 0.9)
	var flood := clampf(float(p.get("flood", 0.0)), 0.0, 1.0)
	var port := clampf(float(p.get("port", 0.0)), 0.0, 1.0)
	var gl := _c("glass", col, mono)
	if not mono and flood > 0.0:
		gl = gl.lerp(Color(0.25, 0.75, 0.95, col.a), flood)
	# the side window
	var s := c + Vector2(-1.4, 0.2)
	_circ(s, 2.3, dk)
	_circ(s, 1.6, gl)
	if not mono:
		_line(s + Vector2(-1.6, 0), s + Vector2(1.6, 0), dk, 0.5)
		_line(s + Vector2(0, -1.6), s + Vector2(0, 1.6), dk, 0.5)
	# the front one, seen at a slant and standing proud of the globe
	var f := c + Vector2(4.2, 0.4)
	_poly([f + Vector2(-1.6, -3.0), f + Vector2(0.9, -2.6), f + Vector2(1.5, 0.0), f + Vector2(0.9, 2.8), f + Vector2(-1.6, 3.2)], dk)
	_poly([f + Vector2(-0.9, -2.1), f + Vector2(0.5, -1.8), f + Vector2(0.9, 0.0), f + Vector2(0.5, 2.0), f + Vector2(-0.9, 2.3)], gl if port < 0.5 else _c("eye", col, mono))
	if port > 0.0:
		# the window frame on its hinge
		var hd := Vector2(1.0, 0.0).rotated(-port * 1.9)
		_line(f + Vector2(0.4, -2.8), f + Vector2(0.4, -2.8) + hd * 5.2, dk, 1.6)
		_line(f + Vector2(0.4, -2.8) + hd * 1.2, f + Vector2(0.4, -2.8) + hd * 4.2, _c("glass", col, mono), 0.8)
	elif not mono:
		_line(f + Vector2(-0.4, -1.3), f + Vector2(0.2, -0.2), Color(1, 1, 1, 0.8 * col.a), 0.6)
	_eye = _tp(f + Vector2(1.2, 0.0))


func _batch19_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	if diver:
		_diver_helmet(h, p, col, mono)
		return
	# black hair drawn back from the face into the braid, a gold chain along
	# the parting with a red stone on the brow, a hoop in the ear
	var hc := _c("hair", col, mono)
	_circ(h + Vector2(-1.0, -0.9), 3.3, hc)
	_circ(h + Vector2(1.2, 0.5), 2.5, _c("skin", col, mono))
	_poly([h + Vector2(3.2, -1.5), h + Vector2(1.4, -4.0), h + Vector2(-1.8, -4.0), h + Vector2(-1.8, 0.8), h + Vector2(-0.4, -0.6), h + Vector2(1.0, -2.0)], hc)
	_line(h + Vector2(-0.6, -0.8), h + Vector2(-0.9 - hf * 0.15, 2.8), hc, 1.0)
	if not mono:
		_line(h + Vector2(-1.2, -3.7), h + Vector2(2.7, -1.9), _c("gold", col, mono), 0.7)
		_circ(h + Vector2(2.9, -1.5), 0.6, _c("band", col, mono))
		_circ(h + Vector2(-0.5, 1.9), 0.9, _c("gold", col, mono))
		_line(h + Vector2(1.8, 2.0), h + Vector2(3.0, 1.9), _c("band", col, mono), 0.6)


## The diver's harpoon: a stout ash shaft, a long thin iron with two great
## swept barbs, and the line whipped round it and looped back to the belt.
func _whale_iron(hand: Vector2, sw_d: Vector2, perp: Vector2, hip: Vector2, col: Color, mono: bool, echo: int) -> void:
	var b := hand - sw_d * 10.0
	var m := hand + sw_d * 9.0
	var h := hand + sw_d * 18.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand + perp * s * i * 2.2, h + perp * s * i * 2.2, ec, 1.0)
	var rc := _c("rope", col, mono)
	var sag := hand.lerp(hip, 0.5) + Vector2(-1.0, 5.0 + sin(t * 3.0) * 0.6)
	_line(m, hand + Vector2(0, 2.0), rc, 0.7)
	_line(hand + Vector2(0, 2.0), sag, rc, 0.8)
	_line(sag, hip, rc, 0.8)
	_line(b, m, _c("grip", col, mono), 2.0)
	_line(m - sw_d * 2.6, m, rc, 2.6)
	var st := _c("blade", col, mono)
	_line(m, h, st, 1.2)
	_poly([h - perp * 1.2, h + sw_d * 6.0, h + perp * 1.2], st)
	for s in [-1.0, 1.0]:
		_poly([h + sw_d * 2.4 + perp * s * 0.4, h - sw_d * 3.2 + perp * s * 3.6, h - sw_d * 1.0 + perp * s * 0.4], st)
	if not mono:
		_line(h - sw_d * 1.0, h + sw_d * 5.0, _c("blade_hi", col, mono), 0.6)
	_tip = _tp(h + sw_d * 6.0)


## A katar: a broad triangular blade standing straight out from the fist, held
## by a crossbar between two arms that run back along the wrist. "open" (0..1)
## springs two more blades out of the first.
func _katar_blade(hand: Vector2, d: Vector2, open: float, col: Color, mono: bool, echo: int) -> void:
	var n := Vector2(-d.y, d.x)
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				var o: Vector2 = n * s * i * 3.2 - d * i * 2.0
				_poly([hand + o + n * 1.4, hand + o - n * 1.4, hand + o + d * 11.0], ec)
	var st := _c("blade", col, mono)
	var b := hand + d * 2.0
	if open > 0.01:
		for s in [-1.0, 1.0]:
			var od: Vector2 = d.rotated(s * open * 0.62)
			var on := Vector2(-od.y, od.x)
			_poly([b + on * 1.2, b - on * 1.2, b + od * 10.0], st.darkened(0.18) if not mono else st)
	_poly([b + n * 2.3, b - n * 2.3, b + d * 6.0 - n * 1.3, b + d * 11.5, b + d * 6.0 + n * 1.3], st)
	if not mono:
		_line(b + d * 0.8, b + d * 9.0, _c("blade_hi", col, mono), 0.7)
	var gc := _c("gold", col, mono)
	_line(b - n * 2.5, b + n * 2.5, gc, 1.3)
	for s in [-1.0, 1.0]:
		_line(b + n * s * 2.0, b + n * s * 2.0 - d * 5.2, gc, 0.8)
	_line(hand - n * 1.8, hand + n * 1.8, _c("grip", col, mono), 1.1)
	_tip = _tp(b + d * 11.5)


# ---- the draugr ----


## The draugr's mantle behind him: rotten fur hanging in tatters to the calf.
func _draugr_back(hip: Vector2, sh: Vector2, fwd: Vector2, bw: float, cf: float, col: Color, mono: bool) -> void:
	var w := 3.4 + bw
	var sw := sin(t * 1.8) * 0.5
	var b := hip + Vector2(-4.6 - cf * 1.1 + sw, 0)
	_poly_safe([sh + fwd * 1.0, sh - fwd * (w + 0.6), hip - fwd * (w + 1.6) + Vector2(-cf * 0.5, -1.0),
		b + Vector2(-4.2, 5.4), b + Vector2(-2.8, 4.4), b + Vector2(-2.2, 7.6), b + Vector2(-0.6, 5.0),
		b + Vector2(0.4, 7.0), b + Vector2(1.8, 4.2), hip + fwd * 0.5], _c("fur2", col, mono))


## The draugr's body: bandaged shins, a belly swollen against the rusted mail,
## a rent in it with the ribs showing, a torn hem, a fur collar, a gold torc.
func _draugr_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.7
	var w1 := 3.0 + bw
	# rags wound round the shins
	if not mono:
		for b in [[bk, bf], [fk, ff]]:
			for i in 3:
				var q: Vector2 = (b[0] as Vector2).lerp(b[1], 0.2 + i * 0.22)
				_line(q + Vector2(-1.7, 0.5), q + Vector2(1.7, -0.5), _c("wrap", col, mono), 0.8)
	# the mail: belly, shoulders, and a hem rusted through in places
	var ml := _c("tunic", col, mono)
	var belly := hip.lerp(sh, 0.38) + fwd * 1.1
	_circ(belly, 3.5 + bw * 0.7, ml)
	_poly([sh - fwd * w1, sh + fwd * w1, hip + fwd * w0, hip - fwd * w0], ml)
	var h0 := hip - fwd * (w0 + 0.3) + up * 0.8
	var h1 := hip + fwd * (w0 + 0.6) + up * 0.8
	_poly_safe([h0, h1, hip + Vector2(w0 + 1.4, 4.4), hip + Vector2(w0 - 0.6, 3.2), hip + Vector2(1.2, 5.4), hip + Vector2(-0.6, 3.6),
		hip + Vector2(-2.4 - cf * 0.2, 5.6), hip + Vector2(-w0 - 1.4 - cf * 0.4, 4.2)], ml)
	if not mono:
		# rings, and the rust bleeding through them
		for i in 4:
			for k in 4:
				var q := hip.lerp(sh, 0.12 + i * 0.22) + fwd * (-w0 + 0.9 + k * 1.9 + (i % 2) * 0.8)
				_line(q - fwd * 0.45, q + fwd * 0.45, _c("tunic2", col, mono), 0.5)
		for q: Vector2 in [belly + fwd * 2.4 + up * 1.2, hip + Vector2(-2.0, 2.6), hip + Vector2(2.6, 2.2)]:
			_circ(q, 0.8, _c("rust", col, mono))
		# the old wound
		var g := hip.lerp(sh, 0.55) - fwd * 0.6
		_poly([g - fwd * 1.8 + up * 1.8, g + fwd * 1.6 + up * 1.2, g + fwd * 1.2 - up * 1.6, g - fwd * 1.2 - up * 1.9], _c("skin2", col, mono).darkened(0.45))
		for i in 3:
			var q := g + up * (1.0 - i * 1.05)
			_line(q - fwd * 1.2, q + fwd * 1.0 - up * 0.2, _c("bone", col, mono), 0.6)
	_line(hip - fwd * (w0 + 0.3) + up * 0.6, hip + fwd * (w0 + 0.9) + up * 0.6, _c("belt", col, mono), 1.5)
	_circ(hip + fwd * 1.8 + up * 0.6, 1.0, _c("gold", col, mono))
	# the fur collar in ragged tufts, and the torc he was buried in
	var fr := _c("fur", col, mono)
	for i in 5:
		var q := sh + fwd * (-w1 - 0.2 + i * (w1 * 0.5)) + up * (0.7 - absf(i - 2.0) * 0.25)
		_circ(q, 1.7, fr)
		_poly([q - fwd * 1.1, q + fwd * 1.1, q - fwd * 0.3 - up * 3.0], fr)
	_line(sh + fwd * 0.2 + up * 1.7, sh + fwd * 2.6 + up * 1.0, _c("gold", col, mono), 1.0)


## The draugr's rear arm and what is left of his shield: the top rotted away,
## the boss rusty, an arrow from some old fight still in it.
func _draugr_off(sh: Vector2, bh: Vector2, col: Color, mono: bool) -> void:
	_line(sh - Vector2(1.5, 0), bh, _c("skin2", col, mono), 2.6)
	var c := bh + Vector2(0.4, 0.4)
	var pts := []
	for i in 13:
		pts.append(c + Vector2.from_angle(deg_to_rad(-42.0 + i * 23.0)) * 5.6)
	pts.append(c + Vector2.from_angle(deg_to_rad(252.0)) * 2.4)
	pts.append(c + Vector2.from_angle(deg_to_rad(270.0)) * 4.0)
	pts.append(c + Vector2.from_angle(deg_to_rad(290.0)) * 1.8)
	_poly(pts, _c("shield", col, mono))
	if not mono:
		for i in 3:
			var x := -2.6 + i * 2.6
			_line(c + Vector2(x, -1.2 if i == 1 else -0.4), c + Vector2(x, sqrt(30.0 - x * x)), _c("wood", col, mono).darkened(0.3), 0.6)
		for i in 9:
			var a0 := deg_to_rad(-42.0 + i * 30.67)
			_line(c + Vector2.from_angle(a0) * 5.3, c + Vector2.from_angle(a0 + 0.5) * 5.3, _c("iron" if i % 3 else "rust", col, mono), 0.8)
	_circ(c, 1.7, _c("iron", col, mono))
	if not mono:
		_circ(c + Vector2(-0.4, -0.5), 0.6, _c("blade_hi", col, mono))
	_line(c + Vector2(2.4, 2.0), c + Vector2(6.0, -1.4), _c("wood", col, mono), 0.6)
	_line(c + Vector2(5.0, -1.4), c + Vector2(6.6, -1.2), _c("bone", col, mono), 0.8)


## The draugr's sword arm: a short sleeve of mail, swollen blue flesh, a gold
## arm ring, long black nails.
func _draugr_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	var d := (hand - sh).normalized() if hand.distance_to(sh) > 0.1 else Vector2(0, 1)
	_line(sh, hand, _c("skin", col, mono), 2.9)
	_line(sh, sh.lerp(hand, 0.36), _c("tunic", col, mono), 3.6)
	_line(sh.lerp(hand, 0.48), sh.lerp(hand, 0.58), _c("gold", col, mono), 3.0)
	_circ(hand, 1.6, _c("skin", col, mono))
	if not mono:
		for k: float in [-0.7, 0.0, 0.7]:
			_line(hand + d.rotated(k) * 1.2, hand + d.rotated(k) * 2.5, _c("belt", col, mono), 0.5)
	_circ(sh + Vector2(-0.2, -0.4), 2.2, _c("fur", col, mono))


## The draugr's head: lank pale hair, a long beard stiff with frost, a rusted
## helm whose spectacles hide everything but the light in his eyes. "stare"
## (0..1) sets them blazing.
func _draugr_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	for k in 3:
		var hx := -3.4 + k * 1.0
		_line(h + Vector2(hx, -0.6), h + Vector2(hx - 0.8 - hf * 0.25, 5.4 - k * 0.7), hc, 1.0)
	_circ(h + Vector2(0.2, 0.0), 3.1, _c("skin", col, mono))
	# the beard, forked, blown back a little as he moves
	var bd := _c("beard", col, mono)
	var bx := -hf * 0.18
	_poly_safe([h + Vector2(-1.4, 1.0), h + Vector2(3.4, 1.2), h + Vector2(3.7, 3.4), h + Vector2(2.8 + bx, 7.6), h + Vector2(1.6 + bx * 0.5, 5.6),
		h + Vector2(0.4 + bx, 8.4), h + Vector2(-0.8, 4.4)], bd)
	if not mono:
		_line(h + Vector2(0.4, 2.8), h + Vector2(0.6 + bx, 6.8), hc, 0.5)
		_line(h + Vector2(2.4, 2.8), h + Vector2(2.5 + bx, 6.2), hc, 0.5)
		_line(h + Vector2(1.8, 1.9), h + Vector2(3.2, 1.8), _c("skin2", col, mono).darkened(0.5), 0.7)
	# the helm: a rusted bowl with a crest, a brow band, a cheek guard
	var hm := _c("helm", col, mono)
	_poly([h + Vector2(-3.9, 0.2), h + Vector2(-3.7, -2.4), h + Vector2(-2.0, -4.6), h + Vector2(0.4, -5.3), h + Vector2(2.6, -4.2), h + Vector2(3.9, -1.5), h + Vector2(3.8, -0.6)], hm)
	_line(h + Vector2(-3.2, -3.8), h + Vector2(0.2, -5.7), _c("iron", col, mono), 1.1)
	_line(h + Vector2(0.2, -5.7), h + Vector2(3.2, -3.8), _c("iron", col, mono), 1.1)
	_line(h + Vector2(-4.0, -0.6), h + Vector2(4.0, -1.6), _c("iron", col, mono), 1.1)
	_line(h + Vector2(3.5, -1.2), h + Vector2(3.9, 1.6), hm, 1.1)
	var e := h + Vector2(1.7, -0.1)
	_circ(e, 1.9, _c("iron", col, mono))
	if mono:
		return
	_circ(e, 1.25, Color(0.02, 0.04, 0.08, col.a))
	_line(h + Vector2(-2.6, -2.2), h + Vector2(-1.2, -3.4), _c("rust", col, mono), 0.8)
	var stare := clampf(float(p.get("stare", 0.0)), 0.0, 1.0)
	var fl := 0.8 + 0.2 * sin(t * 5.0)
	draw_circle(_tp(e), 2.4 + stare * 5.0, Color(0.35, 0.8, 1.0, (0.28 + stare * 0.12) * fl * col.a))
	_circ(e, 0.75 + stare * 0.6, _c("eye", col, mono))
	# the light streams back from the eye like smoke
	for i in 3:
		var f := (i + 1) / 3.0
		_circ(e + Vector2(-f * (2.2 + stare * 5.0 + hf * 0.3), -f * (1.2 + stare * 1.6) + sin(t * 6.0 - i) * 0.4), 0.6 * (1.2 - f), Color(0.45, 0.88, 1.0, 0.55 * (1.2 - f) * col.a))
	# his breath smokes with cold
	var ph := fmod(t * 0.45, 1.0)
	draw_circle(_tp(h + Vector2(4.2 + ph * 4.0, 1.8 - ph * 1.6)), 0.6 + ph * 1.5, Color(0.8, 0.94, 1.0, 0.3 * (1.0 - ph) * col.a))


## The draugr's sword: a broad old blade, its edge bitten and rusty, a lobed
## gold pommel, and runes down the fuller that still glow.
func _barrow_sword(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ec: Color = pal["rune"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + sw_d.rotated(deg_to_rad(s * i * 20.0)) * 17.0, ec, 2.2)
	var st := _c("blade", col, mono)
	var b := hand + sw_d * 1.8
	_poly([b + perp * 1.6, b + sw_d * 5.0 + perp * 1.6, b + sw_d * 5.8 + perp * 0.8, b + sw_d * 6.8 + perp * 1.5, b + sw_d * 12.6 + perp * 1.3,
		b + sw_d * 16.8, b + sw_d * 13.6 - perp * 1.2, b + sw_d * 10.6 - perp * 1.4, b + sw_d * 9.8 - perp * 0.7, b + sw_d * 9.0 - perp * 1.5, b - perp * 1.6], st)
	if not mono:
		_line(b + perp * 1.2 + sw_d * 0.6, b + perp * 1.2 + sw_d * 4.6, _c("blade_hi", col, mono), 0.5)
		_line(b - perp * 1.1 + sw_d * 3.0, b - perp * 1.1 + sw_d * 5.4, _c("rust", col, mono), 0.8)
		_line(b + perp * 0.9 + sw_d * 10.4, b + perp * 0.7 + sw_d * 12.8, _c("rust", col, mono), 0.8)
		var rc := _c("rune", col, mono)
		rc.a *= 0.65 + 0.35 * sin(t * 3.0)
		for i in 4:
			var q := b + sw_d * (2.0 + i * 2.7)
			_line(q - perp * 0.6, q + perp * 0.6 + sw_d * (0.8 if i % 2 == 0 else -0.8), rc, 0.6)
			_line(q, q + sw_d * 1.3, rc, 0.5)
	_line(hand - sw_d * 2.4, b, _c("grip", col, mono), 1.5)
	_line(b - perp * 2.9, b + perp * 2.9, _c("iron", col, mono), 1.5)
	for s: float in [-1.0, 0.0, 1.0]:
		_circ(hand - sw_d * (3.0 if s != 0.0 else 3.5) + perp * s * 1.1, 0.9, _c("gold", col, mono))
	_tip = _tp(b + sw_d * 16.8)


# ---- the viking opera singer ----


## What hangs behind the singer: a round painted shield slung on her back, its
## rim showing past the shoulder.
func _opera_back(hip: Vector2, sh: Vector2, fwd: Vector2, bw: float, col: Color, mono: bool) -> void:
	var c := sh.lerp(hip, 0.45) - fwd * (3.6 + bw)
	_circ(c, 6.2, _c("gold", col, mono))
	_circ(c, 5.3, _c("shield", col, mono))
	if not mono:
		for i in 4:
			var v := Vector2.from_angle(i * PI / 4.0 + 0.3) * 5.0
			_line(c - v, c + v, _c("shield2", col, mono), 0.8)
	_circ(c, 1.5, _c("gold", col, mono))


## The singer's body: a floor-length gown, a steel breastplate with two great
## coiled cups, a girdle and a chain of gold discs. Pose key "breath" (0..1)
## fills her lungs.
func _opera_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, p: Dictionary, col: Color, mono: bool) -> void:
	var br := clampf(float(p.get("breath", 0.0)), 0.0, 1.0)
	var w0 := 2.9 + bw * 0.7
	var w1 := 3.0 + bw * 0.9 + br * 1.2
	var sw := sin(t * 2.2) * 0.5
	# the gown falls to the floor whatever the legs are doing
	var gn := _c("tunic", col, mono)
	var st := float(p["stance"]) * 0.75
	var hem_f := 5.8 + st
	var hem_b := -6.4 - st * 0.7 - cf * 0.7
	_poly_safe([hip - fwd * w0 + up * 1.4, hip + fwd * w0 + up * 1.4, hip + fwd * (w0 + 0.9) - up * 2.0, Vector2(hem_f + sw, 0.4),
		Vector2(hem_b + sw, 0.4), hip - fwd * (w0 + 1.1) - up * 2.0], gn)
	if not mono:
		var fold := _c("tunic2", col, mono)
		for i in 4:
			var f := (i + 0.6) / 4.2
			_line((hip - fwd * w0).lerp(hip + fwd * w0, f) - up * 1.4, Vector2(lerpf(hem_b, hem_f, f) + sw, -0.6), fold, 0.8)
		_line(Vector2(hem_b + sw + 0.4, -0.5), Vector2(hem_f + sw - 0.4, -0.5), _c("gold", col, mono), 1.1)
	# the breastplate
	var pl := _c("plate", col, mono)
	_poly([sh - fwd * (w1 - 0.4) + up * 0.6, sh + fwd * (w1 - 0.6) + up * 0.6, sh.lerp(hip, 0.5) + fwd * (w1 + 0.4), hip + fwd * w0 + up * 1.0,
		hip - fwd * w0 + up * 1.0, sh.lerp(hip, 0.5) - fwd * w1], pl)
	var c1 := sh.lerp(hip, 0.4) + fwd * (w1 - 1.2)
	var c0 := sh.lerp(hip, 0.38) + fwd * (w1 - 4.6)
	for c: Vector2 in [c0, c1]:
		_circ(c, 2.2 + br * 0.5, pl)
		if not mono:
			_circ(c, 1.7 + br * 0.4, _c("plate2", col, mono))
			_circ(c + up * 0.2, 1.15, pl)
			_circ(c + fwd * 0.2, 0.55, _c("gold", col, mono))
	if not mono:
		_line(sh - fwd * (w1 - 1.2) + up * 0.2, sh.lerp(hip, 0.7) - fwd * (w0 - 0.6), _c("plate2", col, mono), 0.9)
	# the girdle, pointed in front, its end hanging
	var gd := _c("gold", col, mono)
	_line(hip - fwd * (w0 + 0.1) + up * 1.2, hip + fwd * (w0 + 0.1) + up * 1.2, gd, 1.5)
	_line(hip + fwd * 1.6 + up * 1.0, hip + fwd * 2.0 + Vector2(sw * 0.4, 5.0), gd, 0.9)
	_circ(hip + fwd * 1.6 + up * 1.2, 1.2, gd)
	if not mono:
		_circ(hip + fwd * 1.6 + up * 1.2, 0.6, _c("band", col, mono))


## The singer's head: a steel cap with a pair of great horns, two long gold
## braids tied with ribbon, a rosy cheek. "sing" (0..1) opens her mouth, and
## shuts her eyes with feeling.
func _opera_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	var sing := clampf(float(p.get("sing", 0.0)), 0.0, 1.0)
	var hc := _c("hair", col, mono)
	_circ(h + Vector2(-1.2, 0.2), 3.2, hc)
	# the far horn, and the braids
	var hn := _c("horn", col, mono)
	_line(h + Vector2(-2.2, -3.4), h + Vector2(-5.2, -5.6), hn.darkened(0.2) if not mono else hn, 1.9)
	_line(h + Vector2(-5.2, -5.6), h + Vector2(-5.8, -9.2), hn.darkened(0.2) if not mono else hn, 1.1)
	for b in 2:
		var prev := h + (Vector2(-2.6, 1.4) if b == 0 else Vector2(0.4, 2.2))
		var reach := 10.0 if b == 0 else 8.6
		for i in range(1, 7):
			var f := i / 6.0
			var q := prev + Vector2((-0.5 if b == 0 else 0.16) - hf * 0.14 * f + sin(t * 2.4 + b) * 0.12, reach / 6.0)
			_line(prev, q, hc, 2.1 - f * 0.4)
			if not mono and i < 6:
				_line(q + Vector2(-0.7, -0.5), q + Vector2(0.6, 0.1), _c("hair2", col, mono), 0.5)
			prev = q
		_circ(prev, 1.0, _c("band", col, mono))
		_poly([prev + Vector2(-0.5, 0.3), prev + Vector2(0.6, 0.3), prev + Vector2(0.2, 2.6)], hc)
	_circ(h + Vector2(0.5, 0.1), 3.0, _c("skin", col, mono))
	if sing > 0.0:
		_circ(h + Vector2(1.4, 2.0 + sing * 0.6), 1.5 + sing * 0.6, _c("skin", col, mono))  # the jaw drops
	# the cap, a gold band and nose guard, and the near horn
	var hm := _c("plate", col, mono)
	_poly([h + Vector2(-3.8, -0.8), h + Vector2(-3.4, -3.2), h + Vector2(-1.4, -4.9), h + Vector2(1.2, -4.9), h + Vector2(3.2, -3.4), h + Vector2(3.8, -1.6)], hm)
	_line(h + Vector2(-3.8, -1.0), h + Vector2(3.8, -1.8), _c("gold", col, mono), 1.2)
	_circ(h + Vector2(0.4, -3.2), 1.5, _c("gold", col, mono))
	_line(h + Vector2(0.4, -3.4), h + Vector2(3.6, -5.8), hn, 2.1)
	_line(h + Vector2(3.6, -5.8), h + Vector2(4.4, -9.6), hn, 1.2)
	if mono:
		return
	_line(h + Vector2(-2.4, -3.2), h + Vector2(-0.8, -4.4), _c("blade_hi", col, mono), 0.6)
	_circ(h + Vector2(1.1, 1.0), 0.8, _c("blush", col, mono))
	if sing > 0.05:
		_line(h + Vector2(1.2, -0.2), h + Vector2(2.6, 0.1), _c("eye", col, mono), 0.6)
		_circ(h + Vector2(2.3, 1.7 + sing * 0.5), 0.5 + sing * 0.8, Color(0.42, 0.06, 0.12, col.a))
	else:
		_line(h + Vector2(1.5, -0.9), h + Vector2(2.9, -0.8), _c("hair2", col, mono), 0.5)
		draw_rect(Rect2(_tp(h + Vector2(1.7, -0.5)), Vector2(1, 1.2)), _c("eye", col, mono))
		_line(h + Vector2(1.8, 1.7), h + Vector2(2.9, 1.6), _c("band", col, mono), 0.7)


## The singer's front arm: bare, plump, a gold band above the elbow and one at
## the wrist.
func _opera_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	_line(sh, hand, _c("skin", col, mono), 2.9)
	_circ(sh, 2.0, _c("plate", col, mono))
	_line(sh.lerp(hand, 0.4), sh.lerp(hand, 0.5), _c("gold", col, mono), 3.1)
	_line(sh.lerp(hand, 0.8), sh.lerp(hand, 0.88), _c("gold", col, mono), 2.8)


# ---- the flower monster ----


## The flower monster: a great snapping blossom on a thick bent stalk that
## walks on its roots, two thorned vines for arms. Bear pose keys (rise, maw,
## dip, lunge, paw whips the near vine out, gallop, down wilts it), plus:
## "petals" (how many are left, of 8), "bud" (0..1, the petals shut round the
## mouth), "sink" (0..1, down into the earth), "vine1" / "vine2" (points in
## figure space the near and far vines reach for).
func _flower(p: Dictionary, col: Color, mono: bool) -> void:
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var paw := float(p.get("paw", 0.0))
	var down := float(p.get("down", 0.0))
	var bud := clampf(float(p.get("bud", 0.0)), 0.0, 1.0)
	var sz := 1.0 - clampf(float(p.get("sink", 0.0)), 0.0, 1.0)
	if sz < 0.03:
		_tip = _tp(Vector2.ZERO)
		_eye = _tip
		return
	var gallop: bool = p.get("gallop", false)
	_base.x += float(p.get("lunge", 0.0))
	var sway := sin(t * 1.9) * 0.9 * (1.0 - down)
	var G := func(x: float, y: float) -> Vector2: return Vector2(x * (0.45 + 0.55 * sz), y * sz)
	var stem := _c("stem", col, mono)
	var stem2 := _c("stem2", col, mono)
	var leaf := _c("leaf", col, mono)
	# the stalk bends from the roots up to the blossom
	var root: Vector2 = G.call(-4.0, -4.0)
	var head: Vector2 = G.call(6.0 + dip * 9.0 - rise * 7.0 + down * 9.0 + sway, -32.0 + dip * 8.0 - rise * 7.0 + down * 17.0 + sin(t * 2.6) * 0.5)
	var mid: Vector2 = G.call(-9.0 - rise * 2.0 + dip * 2.0 + sway * 0.4, -20.0 + down * 9.0)
	var ang := dip * 0.45 - rise * 0.5 + down * 0.7
	# roots for feet, shuffling when it walks
	for i in 5:
		var x := -13.0 + i * 5.4
		var step := sin(t * 16.0 + i * 2.1) if gallop else sin(t * 1.4 + i) * 0.15
		var tip: Vector2 = G.call(x + step * 2.6, -maxf(0.0, step) * 2.6)
		var knee: Vector2 = G.call(lerpf(-4.0, x, 0.6), -4.6 - maxf(0.0, step) * 2.0)
		_line(root, knee, stem2, 3.0 * sz)
		_line(knee, tip, stem2, 1.9 * sz)
	# the far vine, behind everything
	var v0: Vector2 = mid.lerp(root, 0.25)
	var far: Vector2 = G.call(-17.0 + sin(t * 2.2) * 2.0, -15.0 - rise * 9.0 + down * 12.0)
	if p.has("vine2"):
		far = p["vine2"]
	_flower_vine(v0, far, -8.0, sz, stem2, col, mono)
	# stalk
	var prev := root
	for i in range(1, 11):
		var f := i / 10.0
		var q := root.lerp(mid, f).lerp(mid.lerp(head, f), f)
		_line(prev, q, stem, (6.2 - f * 2.2) * sz)
		if not mono:
			_line(prev + Vector2(-1.3, 0) * sz, q + Vector2(-1.3, 0) * sz, stem2, 0.9)
			if i in [3, 5, 7]:
				_poly([q + Vector2(-2.0, -1.0) * sz, q + Vector2(-2.0, 1.0) * sz, q + Vector2(-4.4, -0.8) * sz], _c("thorn", col, mono))
		prev = q
	# a skirt of broad leaves round the foot
	for s in [[-1.0, 13.0, -7.0], [1.0, 12.0, -6.0], [-1.0, 8.0, -12.0]]:
		var d: float = s[0]
		var ltip: Vector2 = G.call(-4.0 + d * float(s[1]), float(s[2]) + sin(t * 1.7 + float(s[1])) * 0.7 + down * 4.0)
		var lm := root.lerp(ltip, 0.5)
		_poly_safe([root, lm + Vector2(-d * 0.6, -3.8) * sz, ltip, lm + Vector2(d * 0.8, 2.2) * sz], leaf)
		if not mono:
			_line(root, root.lerp(ltip, 0.85), _c("leaf2", col, mono), 0.7)
	# the blossom
	if bud < 0.5:
		_flower_petals(head, ang, bud, sz, p, col, mono)
	var R := func(x: float, y: float) -> Vector2: return head + (Vector2(x, y) * sz).rotated(ang)
	var up_a := -maw * 0.5
	var lo_a := maw * 0.62
	var U := func(x: float, y: float) -> Vector2: return R.call(-3.0 + Vector2(x, y).rotated(up_a).x, Vector2(x, y).rotated(up_a).y)
	var J := func(x: float, y: float) -> Vector2: return R.call(-3.0 + Vector2(x, y).rotated(lo_a).x, Vector2(x, y).rotated(lo_a).y)
	var face := _c("face", col, mono)
	_circ(R.call(-1.0, 0.0), 7.0 * sz, face)
	if maw > 0.1:
		_poly_safe([R.call(-3.0, 0.0), U.call(13.0, -1.0), R.call(8.0 - maw * 2.0, 0.0), J.call(13.0, 1.0)], Color(0.35, 0.03, 0.12, col.a) if not mono else col)
		if not mono:
			var curl := sin(t * 9.0) * 0.8
			_line(R.call(0.0, 1.0), J.call(8.0, -1.6), _c("tongue", col, mono), 2.4 * sz)
			_line(J.call(8.0, -1.6), J.call(12.0, -2.6 + curl), _c("tongue", col, mono), 1.5 * sz)
	# two lips like a flytrap's, fringed with teeth
	_poly_safe([U.call(-3.0, 0.4), U.call(-2.0, -6.4), U.call(4.0, -8.0), U.call(10.0, -5.8), U.call(13.6, -0.4)], face)
	_poly_safe([J.call(-3.0, -0.4), J.call(13.2, 0.4), J.call(10.0, 4.8), J.call(4.0, 6.8), J.call(-2.0, 6.0)], face)
	var lip := _c("lip", col, mono)
	_line(U.call(0.0, -0.2), U.call(13.2, -0.4), lip, 1.5 * sz)
	_line(J.call(0.0, 0.4), J.call(12.8, 0.5), lip, 1.5 * sz)
	var tooth := _c("blade", col, mono)
	for i in 5:
		var tx := 3.4 + i * 2.2
		_poly_safe([U.call(tx - 0.8, 0.0), U.call(tx + 0.8, 0.0), U.call(tx + 0.2, 2.9)], tooth)
		_poly_safe([J.call(tx + 0.2, 0.2), J.call(tx + 1.7, 0.2), J.call(tx + 1.0, -2.5)], tooth)
	_tip = _tp(U.call(13.0, 1.0))
	_eye = _tp(U.call(4.6, -4.6))
	if not mono:
		for q: Vector2 in [Vector2(0.4, -3.4), Vector2(8.0, -3.8), Vector2(1.2, -5.8)]:
			_circ(U.call(q.x, q.y), 0.8 * sz, _c("spot", col, mono))
		for q: Vector2 in [Vector2(2.0, 4.0), Vector2(6.6, 3.2)]:
			_circ(J.call(q.x, q.y), 0.8 * sz, _c("spot", col, mono))
		if down > 0.7:
			_line(U.call(3.6, -4.6), U.call(6.2, -4.4), _c("stem2", col, mono), 0.9)
		else:
			draw_circle(_eye, 1.7 * sz, _c("eye", col, mono))
			draw_circle(_eye + Vector2(0.4, 0.1), 0.7 * sz, Color(0.1, 0.02, 0.06, col.a))
			_line(U.call(2.6, -6.6), U.call(6.6, -5.0), _c("petal2", col, mono), 1.0)
	if bud >= 0.5:
		_flower_petals(head, ang, bud, sz, p, col, mono)
	# the near vine
	var near: Vector2 = G.call(15.0 + sin(t * 2.5) * 2.0, -10.0 + cos(t * 2.0) * 1.4 + down * 8.0)
	near = near.lerp(G.call(14.0, -40.0) if rise > 0.3 else G.call(27.0, -20.0), clampf(paw, 0.0, 1.0))
	if p.has("vine1"):
		near = p["vine1"]
	_flower_vine(v0, near, 7.0, sz, stem, col, mono)


## The petals round the flower monster's mouth: a full ring when open, shut
## forward over the face as it closes to a bud.
func _flower_petals(c: Vector2, ang: float, bud: float, sz: float, p: Dictionary, col: Color, mono: bool) -> void:
	var n := int(p.get("petals", 8))
	for k in 8:
		var i := (k * 3) % 8  # so the ones left are spread about
		if k >= n:
			continue
		var pa := i * TAU / 8.0 + 0.2 + sin(t * 1.8 + i) * 0.05
		pa = lerp_angle(pa, 0.0, bud * 0.72)
		var d := Vector2(cos(pa) * lerpf(0.82, 1.15, bud), sin(pa))
		var s := d.orthogonal().normalized()
		var ln := lerpf(16.5, 19.0, bud)
		var V := func(along: float, side: float) -> Vector2: return c + ((d * along + s * side - Vector2(bud * 4.0, 0)) * sz).rotated(ang)
		var pc := _c("petal" if k % 2 == 0 else "petal2", col, mono)
		_poly_safe([V.call(3.0, -2.0), V.call(8.5, -4.8), V.call(13.6, -3.8), V.call(ln, 0.0), V.call(13.6, 3.8), V.call(8.5, 4.8), V.call(3.0, 2.0)], pc)
		if not mono:
			_line(V.call(6.0, 0.0), V.call(13.0, 0.0), pc.darkened(0.25), 0.8)
			_line(V.call(11.6, -2.6), V.call(14.4, -0.8), pc.lightened(0.35), 0.7)


## One of the flower monster's vines from a to b, bowed by `bow`, thinning to
## a hooked tip and set with thorns.
func _flower_vine(a: Vector2, b: Vector2, bow: float, sz: float, c: Color, col: Color, mono: bool) -> void:
	var m := (a + b) * 0.5 + Vector2(0, bow)
	var prev := a
	for i in range(1, 13):
		var f := i / 12.0
		var q := a.lerp(m, f).lerp(m.lerp(b, f), f) + Vector2(0, sin(t * 4.0 + f * 7.0) * 0.7 * f)
		_line(prev, q, c, (2.6 - f * 1.5) * sz)
		if not mono and i % 3 == 0:
			var n := (q - prev).normalized().orthogonal() * (1.0 if i % 2 == 0 else -1.0)
			_line(q, q + n * 2.0 * sz, _c("thorn", col, mono), 0.7)
		prev = q
	_poly_safe([prev + Vector2(0, -1.4) * sz, prev + Vector2(2.6, 0.2) * sz, prev + Vector2(0, 1.2) * sz], _c("leaf", col, mono))


# ---- the paladin ----


## The paladin's armour: steel greaves, a skirt of plates, a cuirass under a
## long white tabard with a gold sun on the breast.
func _paladin_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.7
	var w1 := 3.1 + bw
	var pl := _c("plate", col, mono)
	var pl2 := _c("plate2", col, mono)
	var gd := _c("gold", col, mono)
	for b in [[bk, bf, pl2], [fk, ff, pl]]:
		var k: Vector2 = b[0]
		var f: Vector2 = b[1]
		_line(k, f + Vector2(0, -1.6), b[2], 3.5)
		_poly([f + Vector2(-2.2, -2.2), f + Vector2(2.0, -2.4), f + Vector2(4.6, -0.6), f + Vector2(4.6, 0.6), f + Vector2(-2.2, 0.6)], b[2])
		_circ(k, 1.9, gd)
	_poly([sh - fwd * w1 + up * 0.8, sh + fwd * w1 + up * 0.8, sh.lerp(hip, 0.5) + fwd * (w1 + 0.5), hip + fwd * w0, hip - fwd * w0, sh.lerp(hip, 0.5) - fwd * w1], pl)
	_poly_safe([hip - fwd * (w0 + 0.2) + up * 1.0, hip + fwd * (w0 + 0.2) + up * 1.0, hip + fwd * (w0 + 1.6) - up * 3.0, hip - fwd * (w0 + 1.6) - up * 3.0], pl2)
	# the tabard, blowing back a little
	var tb := _c("tunic", col, mono)
	var sw := sin(t * 2.6) * 0.5 - cf * 0.35
	_poly_safe([sh - fwd * (w1 - 2.0) + up * 0.8, sh + fwd * (w1 - 0.8) + up * 0.8, hip + fwd * (w0 - 0.2) + up * 1.0, hip + fwd * 2.8 + Vector2(sw, 6.4),
		hip + fwd * 0.6 + Vector2(sw, 7.4), hip - fwd * 1.6 + Vector2(sw, 6.2), hip - fwd * 1.6 + up * 1.0], tb)
	if not mono:
		_line(hip - fwd * 1.4 + Vector2(sw, 5.6), hip + fwd * 2.6 + Vector2(sw, 5.8), gd, 0.9)
		var s := sh.lerp(hip, 0.42) + fwd * 1.1
		for i in 8:
			var v := Vector2.from_angle(i * TAU / 8.0)
			_line(s + v * 1.2, s + v * 2.4, gd, 0.6)
		_circ(s, 1.3, gd)
	_line(hip - fwd * (w0 + 0.1) + up * 1.0, hip + fwd * (w0 + 0.1) + up * 1.0, _c("belt", col, mono), 1.5)
	_circ(hip + fwd * 1.0 + up * 1.0, 0.9, gd)


## The paladin's kite shield on the rear arm: blue, rimmed with steel, a gold
## sun on it.
func _paladin_off(bh: Vector2, col: Color, mono: bool) -> void:
	var c := bh + Vector2(0.8, 0.6)
	var K := func(s: float) -> Array: return [c + Vector2(-4.2, -5.4) * s, c + Vector2(0.0, -6.8) * s, c + Vector2(4.2, -5.4) * s,
		c + Vector2(3.9, 1.2) * s, c + Vector2(0.0, 8.6) * s, c + Vector2(-3.9, 1.2) * s]
	_poly(K.call(1.0), _c("plate", col, mono))
	if mono:
		return
	_poly(K.call(0.83), _c("shield", col, mono))
	var gd := _c("gold", col, mono)
	for i in 8:
		var v := Vector2.from_angle(i * TAU / 8.0 + 0.2)
		_line(c + Vector2(0, -0.8) + v * 1.4, c + Vector2(0, -0.8) + v * (3.2 if i % 2 == 0 else 2.5), gd, 0.8)
	_circ(c + Vector2(0, -0.8), 1.6, gd)
	_line(c + Vector2(-3.2, -4.4), c + Vector2(-3.0, 0.6), _c("blade_hi", col, mono), 0.6)


## The paladin's head: a broad honest face, cropped copper hair and beard, a
## gold circlet; a steel gorget at the throat.
func _paladin_head(h: Vector2, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	_line(h + Vector2(-2.6, 3.4), h + Vector2(2.6, 3.4), _c("plate", col, mono), 2.0)
	_circ(h + Vector2(-0.8, -0.8), 3.3, hc)
	_poly([h + Vector2(-3.8, -1.0), h + Vector2(-4.4 - hf * 0.2, 1.8), h + Vector2(-2.0, 2.2)], hc)
	_circ(h + Vector2(0.5, 0.2), 2.8, _c("skin", col, mono))
	_poly_safe([h + Vector2(-1.2, 0.8), h + Vector2(0.8, 1.6), h + Vector2(3.3, 1.2), h + Vector2(3.4, 3.0), h + Vector2(2.0, 4.6), h + Vector2(0.2, 4.2), h + Vector2(-1.4, 2.6)], hc)
	_poly([h + Vector2(-3.0, -2.2), h + Vector2(-1.0, -4.4), h + Vector2(2.4, -4.0), h + Vector2(3.5, -2.0), h + Vector2(1.6, -2.2)], hc)
	_line(h + Vector2(-3.7, -1.4), h + Vector2(3.3, -2.0), _c("gold", col, mono), 0.9)
	if not mono:
		_circ(h + Vector2(2.4, -2.0), 0.6, _c("band", col, mono))
		_line(h + Vector2(1.5, 2.2), h + Vector2(2.9, 2.1), _c("skin", col, mono).darkened(0.35), 0.6)
		_line(h + Vector2(1.2, -1.0), h + Vector2(2.8, -0.9), hc.darkened(0.25), 0.6)


func _paladin_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	_line(sh, hand, _c("plate", col, mono), 3.0)
	_line(sh.lerp(hand, 0.62), sh.lerp(hand, 0.72), _c("gold", col, mono), 3.3)
	_circ(hand, 1.7, _c("plate2", col, mono))
	_circ(sh + Vector2(-0.1, -0.2), 2.8, _c("plate", col, mono))
	if not mono:
		draw_arc(_tp(sh + Vector2(-0.1, -0.2)), 2.5, deg_to_rad(-20) + _rot, deg_to_rad(150) + _rot, 8, _c("gold", col, mono), 0.8)


## The paladin's longsword, its guard a pair of gold wings. Pose key "light"
## is how far, in figure units, a blade of daylight stands out beyond the steel.
func _sun_sword(hand: Vector2, sw_d: Vector2, perp: Vector2, light: float, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s: float in [-1.0, 1.0]:
				_line(hand, hand + sw_d.rotated(deg_to_rad(s * i * 20.0)) * 18.0, Color(1.0, 0.9, 0.55, col.a * 0.4 / i), 2.2)
	var b := hand + sw_d * 1.8
	if light > 0.0 and not mono:
		var ln := 17.0 + light
		var w := minf(1.6 + light * 0.09, 6.0) * (1.0 + sin(t * 30.0) * 0.06)
		for k in 3:
			var kw: float = w * [1.9, 1.2, 0.6][k]
			var kc: Color = [Color(1.0, 0.75, 0.25, 0.3), Color(1.0, 0.9, 0.5, 0.75), Color(1.0, 1.0, 0.92, 1.0)][k]
			kc.a *= col.a
			_poly([b - perp * kw * 0.6, b + sw_d * 6.0 - perp * kw, b + sw_d * (ln - 5.0) - perp * kw, b + sw_d * ln,
				b + sw_d * (ln - 5.0) + perp * kw, b + sw_d * 6.0 + perp * kw, b + perp * kw * 0.6], kc)
	_poly([b + perp * 1.4, b + sw_d * 13.6 + perp * 1.1, b + sw_d * 17.0, b + sw_d * 13.6 - perp * 1.1, b - perp * 1.4], _c("blade", col, mono))
	if not mono:
		_line(b + sw_d * 0.6, b + sw_d * 13.0, _c("gold", col, mono), 0.5)
		_line(b + perp * 1.0 + sw_d, b + perp * 0.8 + sw_d * 13.4, _c("blade_hi", col, mono), 0.5)
	_line(hand - sw_d * 2.6, b, _c("grip", col, mono), 1.5)
	for s: float in [-1.0, 1.0]:
		_poly([b - sw_d * 0.7, b + perp * s * 2.4 - sw_d * 0.2, b + perp * s * 3.4 + sw_d * 1.4, b + sw_d * 0.7], _c("gold", col, mono))
	_circ(hand - sw_d * 3.1, 1.2, _c("gold", col, mono))
	_tip = _tp(b + sw_d * (17.0 + maxf(light, 0.0)))


# ---- the magitek trooper ----


## The trooper's power pack: a riveted box with two jets at the bottom. Pose
## key "jet" (0..1) lights them.
func _trooper_back(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, p: Dictionary, col: Color, mono: bool) -> void:
	var c := sh.lerp(hip, 0.4) - fwd * (4.4 + bw)
	var ir := _c("iron", col, mono)
	var jet := clampf(float(p.get("jet", 0.0)), 0.0, 1.0)
	for s: float in [-1.3, 1.3]:
		var n := c + fwd * s - up * 4.4
		_line(n + up * 1.6, n, ir, 1.8)
		if jet > 0.0 and not mono:
			var ln := (5.0 + 8.0 * jet) * (0.85 + 0.15 * sin(t * 50.0 + s))
			_poly([n - fwd * 1.3, n + fwd * 1.3, n - up * ln], Color(1.0, 0.5, 0.2, 0.85 * col.a))
			_poly([n - fwd * 0.6, n + fwd * 0.6, n - up * ln * 0.6], Color(1.0, 0.95, 0.75, col.a))
	_poly([c - fwd * 2.5 + up * 4.2, c + fwd * 2.5 + up * 4.6, c + fwd * 2.5 - up * 3.6, c - fwd * 2.5 - up * 3.2], ir)
	_line(c + fwd * 0.8 + up * 4.4, c - fwd * 0.4 + up * 10.4, ir, 0.7)  # the aerial
	if not mono:
		_line(c - fwd * 2.3 + up * 2.2, c + fwd * 2.3 + up * 2.4, _c("brass", col, mono), 0.8)
		var g := _c("glow", col, mono)
		for i in 3:
			_line(c - fwd * 1.5 + up * (0.8 - i * 1.4), c + fwd * 0.6 + up * (0.8 - i * 1.4), Color(g.r, g.g, g.b, (0.55 + 0.45 * sin(t * 5.0 - i)) * col.a), 0.7)
		if fmod(t, 1.2) < 0.6:
			_circ(c - fwd * 0.4 + up * 10.4, 0.8, g)


## The trooper's plate: boxy olive armour over a black undersuit, brass rivets,
## a glowing core set in the chest.
func _trooper_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.8 + bw * 0.6
	var w1 := 3.4 + bw
	var pl := _c("tunic", col, mono)
	var pl2 := _c("tunic2", col, mono)
	for b in [[bk, bf, pl2], [fk, ff, pl]]:
		var k: Vector2 = b[0]
		var f: Vector2 = b[1]
		_line(hip.lerp(k, 0.35), k - Vector2(0, 0.8), b[2], 3.6)
		_line(k.lerp(f, 0.3), f + Vector2(0, -2.4), b[2], 4.0)
		_poly([f + Vector2(-2.8, -2.8), f + Vector2(2.4, -2.8), f + Vector2(5.0, -1.4), f + Vector2(5.0, 0.6), f + Vector2(-2.8, 0.6)], _c("iron", col, mono))
		_circ(k, 1.4, _c("brass", col, mono))
	_poly([sh - fwd * w1 + up * 1.2, sh + fwd * (w1 - 0.4) + up * 1.4, sh.lerp(hip, 0.4) + fwd * (w1 + 1.2), sh.lerp(hip, 0.66) + fwd * w0,
		sh.lerp(hip, 0.66) - fwd * w0, sh.lerp(hip, 0.4) - fwd * w1], pl)
	_line(hip.lerp(sh, 0.24) - fwd * (w0 - 0.6), hip.lerp(sh, 0.24) + fwd * (w0 - 0.6), _c("iron", col, mono), 2.0)
	_poly([hip - fwd * (w0 + 0.4) + up * 1.0, hip + fwd * (w0 + 0.4) + up * 1.0, hip + fwd * (w0 + 1.2) - up * 2.6, hip + fwd * 0.8 - up * 1.6,
		hip - fwd * (w0 + 1.0) - up * 2.6], pl2)
	var c := sh.lerp(hip, 0.36) + fwd * 1.9
	_circ(c, 2.0, _c("brass", col, mono))
	if mono:
		return
	var g := _c("glow", col, mono)
	draw_circle(_tp(c), 3.0, Color(g.r, g.g, g.b, (0.16 + 0.08 * sin(t * 3.0)) * col.a))
	_circ(c, 1.3, g)
	_circ(c - fwd * 0.3 + up * 0.3, 0.5, _c("blade_hi", col, mono))
	_line(sh - fwd * (w1 - 0.8) + up * 0.4, sh.lerp(hip, 0.5) - fwd * (w1 - 1.0), pl.lightened(0.2), 0.7)
	for q: Vector2 in [sh - fwd * 0.6 + up * 0.2, sh.lerp(hip, 0.56) - fwd * 1.6, hip + fwd * 2.0 - up * 0.4]:
		_circ(q, 0.5, _c("brass", col, mono))


## The trooper's helmet: sealed, flat-topped, a breathing hose to the pack, and
## a black visor with three lenses. Pose key "scan" (0..1) makes them burn.
func _trooper_head(h: Vector2, sh: Vector2, fwd: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var pl := _c("tunic", col, mono)
	_line(h + Vector2(1.6, 2.8), sh - fwd * 2.4, _c("iron", col, mono), 1.6)
	_poly([h + Vector2(-4.0, 3.0), h + Vector2(-4.3, -2.2), h + Vector2(-2.6, -4.8), h + Vector2(1.8, -5.0), h + Vector2(4.2, -2.8), h + Vector2(4.4, 1.2), h + Vector2(2.8, 3.6)], pl)
	_line(h + Vector2(-3.4, -4.0), h + Vector2(2.6, -4.4), _c("tunic2", col, mono), 1.4)
	_poly([h + Vector2(2.0, 1.2), h + Vector2(5.2, 1.6), h + Vector2(4.8, 3.6), h + Vector2(1.6, 3.8)], _c("iron", col, mono))
	_circ(h + Vector2(-2.2, 0.2), 1.5, _c("brass", col, mono))
	_poly([h + Vector2(0.0, -2.4), h + Vector2(4.6, -2.6), h + Vector2(4.8, 0.8), h + Vector2(0.4, 0.8)], _c("visor", col, mono))
	_eye = _tp(h + Vector2(3.4, -0.4))
	if mono:
		return
	var g := _c("glow", col, mono)
	var scan := clampf(float(p.get("scan", 0.0)), 0.0, 1.0)
	draw_circle(_eye, 2.6 + scan * 3.0, Color(g.r, g.g, g.b, (0.2 + scan * 0.25) * col.a))
	_circ(h + Vector2(3.4, -0.4), 1.0 + scan * 0.3, g)
	_circ(h + Vector2(1.6, -1.4), 0.6, g)
	_circ(h + Vector2(1.5, 0.1), 0.5, g)
	_circ(h + Vector2(3.6, -0.6), 0.4, _c("blade_hi", col, mono))
	_line(h + Vector2(-3.6, -1.6), h + Vector2(-2.6, -3.6), pl.lightened(0.25), 0.7)
	for i in 2:
		_line(h + Vector2(3.0 + i * 0.9, 2.0), h + Vector2(2.9 + i * 0.9, 3.2), _c("visor", col, mono), 0.4)


func _trooper_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	_line(sh, hand, _c("iron", col, mono), 2.4)
	_line(sh.lerp(hand, 0.5), sh.lerp(hand, 0.85), _c("tunic", col, mono), 3.3)
	_circ(hand, 1.6, _c("iron", col, mono))
	_poly([sh + Vector2(-3.0, 1.6), sh + Vector2(-2.8, -1.8), sh + Vector2(0.0, -3.2), sh + Vector2(2.9, -1.6), sh + Vector2(2.9, 1.8)], _c("tunic", col, mono))
	if not mono:
		_line(sh + Vector2(-2.8, 1.3), sh + Vector2(2.7, 1.5), _c("brass", col, mono), 0.8)


## The magitek gun, held along d: a long iron receiver, a glass cell of aether
## glowing in it, a finned barrel. Pose key "charge" (0..1) heats it up.
func _magitek_gun(hand: Vector2, d: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var dn := d.orthogonal()
	if dn.y < 0.0 or (absf(dn.y) < 0.01 and dn.x > 0.0):
		dn = -dn  # always the underside, whichever way it points
	var ch := clampf(float(p.get("charge", 0.0)), 0.0, 1.0)
	var ir := _c("iron", col, mono)
	var br := _c("brass", col, mono)
	var g := _c("glow", col, mono)
	_poly([hand - d * 10.6 - dn * 1.0, hand - d * 7.0 - dn * 1.2, hand - d * 7.0 + dn * 1.2, hand - d * 11.0 + dn * 2.6], br)
	_line(hand - d * 7.4, hand + d * 4.0, ir, 4.0)
	_line(hand - d * 5.6 + dn, hand - d * 6.2 + dn * 3.6, ir, 1.5)
	_line(hand + d * 4.0, hand + d * 12.0, ir, 1.8)
	for i in 3:
		_line(hand + d * (5.4 + i * 1.8) - dn * 1.7, hand + d * (5.4 + i * 1.8) + dn * 1.7, br, 0.9)
	_line(hand + d * 11.4 - dn * 1.3, hand + d * 11.4 + dn * 1.3, br, 1.5)
	var m := hand + d * 12.6
	_line(hand - d * 4.8 - dn * 2.2, hand + d * 1.0 - dn * 2.2, br, 2.8)
	if not mono:
		_line(hand - d * 4.2 - dn * 2.3, hand + d * 0.4 - dn * 2.3, g, 1.6)
		_line(hand - d * 4.0 - dn * 2.7, hand - d * 1.0 - dn * 2.7, _c("blade_hi", col, mono), 0.5)
		if ch > 0.0:
			draw_circle(_tp(m), 1.2 + ch * 3.6, Color(g.r, g.g, g.b, 0.5 * ch * col.a))
			_circ(m, 0.6 + ch * 1.2, Color(1, 1, 0.92, col.a))
	_tip = _tp(m)

# ---- the Agojie, the Shotelai, the Chasqui, the Maasai warrior and the Ta-Seti ----


## What each of the five carries on their back.
func _batch20_back(hip: Vector2, sh: Vector2, head: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, p: Dictionary, col: Color, mono: bool) -> void:
	var sw := sin(t * 2.8) * 0.6
	if agojie and not p.get("musket", false):
		# the long flintlock slung across her back, muzzle up
		var b0 := hip - fwd * 1.2 - up * 1.6
		var b1 := sh - fwd * 6.4 + up * 8.6
		_line(b0, b0.lerp(b1, 0.3), _c("stock", col, mono), 2.2)
		_line(b0.lerp(b1, 0.25), b0.lerp(b1, 0.8), _c("stock", col, mono), 1.3)
		_line(b0.lerp(b1, 0.5), b1, _c("barrel", col, mono), 1.0)
		_circ(b0.lerp(b1, 0.34), 0.8, _c("gold", col, mono))
	elif shotelai:
		# the empty scabbard at his hip, curved like the blade
		var q := hip - fwd * 1.6 + up * 1.0
		var a := 2.3
		for i in 7:
			var n := q + Vector2.from_angle(a) * 2.1
			_line(q, n, _c("belt", col, mono), 1.9 - i * 0.12)
			q = n
			a += 0.24
		_circ(q, 0.9, _c("gold", col, mono))
	elif chasqui:
		# the bundle he carries, in a striped cloth knotted over the chest
		var c := sh.lerp(hip, 0.4) - fwd * (4.4 + bw) + Vector2(0, sw * 0.3)
		_poly([c - fwd * 2.6 + up * 2.6, c + fwd * 1.6 + up * 3.4, c + fwd * 2.4 - up * 2.6, c - fwd * 1.6 - up * 3.2, c - fwd * 3.4 - up * 0.6], _c("cloth", col, mono))
		if not mono:
			_line(c - fwd * 2.8 + up * 1.4, c + fwd * 1.8 + up * 2.0, _c("cloth2", col, mono), 0.9)
			_line(c - fwd * 3.0 - up * 0.4, c + fwd * 2.0 + up * 0.1, _c("gold", col, mono), 0.7)
			_line(c - fwd * 2.2 - up * 2.0, c + fwd * 2.2 - up * 1.6, _c("cloth2", col, mono), 0.9)
	elif maasai:
		# long thin braids, red with ochre, hanging down his back
		for i in 4:
			var r := head + Vector2(-2.0 - i * 0.5, 0.2 + i * 0.3)
			var e := r + Vector2(-1.2 - i * 0.5 - hf * 1.1 + sw * 0.6, 9.4 - i * 0.8 - minf(absf(hf), 8.0) * 0.5)
			_line(r, e, _c("hair" if i % 2 == 0 else "hair2", col, mono), 1.0)
			if not mono:
				_circ(e, 0.6, _c("bead", col, mono))
	elif taseti:
		# a leather quiver full of reed arrows
		var q0 := hip - fwd * 3.0 + up * 0.6
		var q1 := sh - fwd * 4.2 + up * 2.6
		for i in 4:
			var f := q1 + fwd * (i * 1.0 - 1.6)
			_line(f, f + up * (3.4 - (i % 2) * 0.8) - fwd * 0.7, _c("grip", col, mono), 0.6)
			_line(f + up * (2.0 - (i % 2) * 0.8) - fwd * 0.4, f + up * (3.6 - (i % 2) * 0.8) - fwd * 0.7, _c("fletch", col, mono), 1.1)
		_line(q0, q1, _c("bow", col, mono), 3.2)
		_line(q1 - up * 1.4 - fwd * 1.5, q1 - up * 1.4 + fwd * 1.5, _c("gold", col, mono), 0.9)


## The clothes of the five, over the plain trunk and legs.
func _batch20_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 3.0) * 0.5
	var gd := _c("gold", col, mono)
	if agojie:
		# striped shorts under a sleeveless blue tunic, a cartridge belt, a
		# string of cowries; bare feet, cowries at the ankle
		for b in [[bk, "pants2"], [fk, "pants"]]:
			_line(hip, (b[0] as Vector2) + Vector2(0, 0.6), _c(b[1], col, mono), 3.6)
		if not mono:
			_line(hip.lerp(fk, 0.55) - Vector2(1.6, 0), hip.lerp(fk, 0.55) + Vector2(1.6, 0), _c("stripe", col, mono), 0.7)
			_line(fk + Vector2(-1.7, 0.6), fk + Vector2(1.7, 0.6), _c("stripe", col, mono), 0.8)
		for f: Vector2 in [bf, ff]:
			_line(f + Vector2(-1.4, -3.4), f + Vector2(1.2, -3.4), _c("shell", col, mono), 0.9)
		_poly_safe([sh - fwd * (w1 - 1.0) + up * 0.6, sh + fwd * (w1 - 0.6) + up * 0.6, hip + fwd * w0, hip + fwd * 3.6 + Vector2(sw - cf * 0.2, 3.8),
			hip - fwd * 3.8 + Vector2(sw - cf * 0.6, 4.2), hip - fwd * w0], _c("tunic", col, mono))
		if not mono:
			_line(hip - fwd * 3.6 + Vector2(sw - cf * 0.6, 3.4), hip + fwd * 3.4 + Vector2(sw - cf * 0.2, 3.0), _c("stripe", col, mono), 0.8)
			_line(sh + fwd * 0.6 + up * 0.4, hip + fwd * 0.4 + up * 1.8, _c("stripe", col, mono), 0.8)
			for i in 5:
				var f := i / 4.0
				_circ((sh - fwd * 1.4).lerp(sh + fwd * 2.6, f) - up * (0.2 + sin(f * PI) * 1.4), 0.55, _c("shell", col, mono))
		_line(hip - fwd * (w0 + 0.3) + up * 1.2, hip + fwd * (w0 + 0.3) + up * 1.2, _c("belt", col, mono), 1.8)
		for i in 3:
			var q := hip + fwd * (-1.8 + i * 1.9) + up * 0.9
			_poly([q - fwd * 0.8 + up * 1.2, q + fwd * 0.8 + up * 1.2, q + fwd * 0.8 - up * 1.3, q - fwd * 0.8 - up * 1.3], _c("pouch", col, mono))
	elif shotelai:
		# white cotton to the knee, a long white shirt, a red sash, and the
		# cotton shamma thrown over the far shoulder, red at its edge
		for b in [[bk, "pants2"], [fk, "pants"]]:
			_line(hip, (b[0] as Vector2) + Vector2(0, 1.6), _c(b[1], col, mono), 3.6)
		_poly_safe([hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, hip + fwd * 3.6 + Vector2(sw - cf * 0.2, 4.6), hip - fwd * 4.0 + Vector2(sw - cf * 0.7, 5.2)], _c("tunic", col, mono))
		if not mono:
			_line(hip - fwd * 3.9 + Vector2(sw - cf * 0.7, 4.8), hip + fwd * 3.5 + Vector2(sw - cf * 0.2, 4.2), _c("sash", col, mono), 0.7)
			_line(sh.lerp(hip, 0.4) + fwd * 1.2, hip + fwd * 0.8 + up * 1.4, _c("tunic2", col, mono), 0.7)
		var sc := _c("sash", col, mono)
		_line(hip - fwd * (w0 + 0.2) + up * 1.2, hip + fwd * (w0 + 0.2) + up * 1.2, sc, 2.2)
		_line(hip - fwd * 1.8 + up * 0.8, hip + Vector2(-3.4 - cf * 0.8 + sw, 5.6), sc, 1.2)
		# the lion's mane over his shoulders: a warrior who has earned it
		var m := _c("mane", col, mono)
		var m2 := _c("mane2", col, mono)
		for i in 7:
			var f := i / 6.0
			var q := (sh - fwd * (w1 + 0.6)).lerp(sh + fwd * (w1 + 0.4), f) + up * 0.6
			_poly([q + up * 1.8 - fwd * 1.1, q + up * 1.8 + fwd * 1.1, q + fwd * (f - 0.5) * 2.2 - up * (3.4 + (i % 2) * 1.2) + Vector2(sw * 0.4 - cf * 0.3, 0)], m if i % 2 == 0 else m2)
	elif chasqui:
		# fringed knees and sandals, and the runner's tunic: a black and white
		# checkerboard under a stepped red yoke
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(k + Vector2(-1.4, 0.8), k + Vector2(1.4, 0.8), _c("band", col, mono), 1.3)
			if not mono:
				_line(k + Vector2(-1.0, 1.4), k + Vector2(-1.2, 2.6), _c("band", col, mono), 0.6)
				_line(k + Vector2(0.8, 1.4), k + Vector2(0.8, 2.6), _c("band", col, mono), 0.6)
				_line(f + Vector2(-1.6, 0.2), f + Vector2(3.0, 0.2), _c("grip", col, mono), 0.9)
				_line(f + Vector2(-1.2, -2.4), f + Vector2(1.6, -1.2), _c("grip", col, mono), 0.6)
		var lo := Vector2(sw * 0.6 - cf * 0.4, 5.0)
		var A := sh - fwd * w1 + up * 0.8
		var B := sh + fwd * w1 + up * 0.8
		var C := hip + fwd * 3.6 + lo
		var D := hip - fwd * 3.8 + lo
		_poly_safe([A, B, C, D], _c("tunic", col, mono))
		if not mono:
			var ck := _c("check", col, mono)
			for r in range(1, 6):
				for k in 4:
					if (r + k) % 2 == 0:
						continue
					var v0 := r / 6.0
					var v1 := (r + 1) / 6.0
					_poly_safe([A.lerp(D, v0).lerp(B.lerp(C, v0), k / 4.0), A.lerp(D, v0).lerp(B.lerp(C, v0), (k + 1) / 4.0),
						A.lerp(D, v1).lerp(B.lerp(C, v1), (k + 1) / 4.0), A.lerp(D, v1).lerp(B.lerp(C, v1), k / 4.0)], ck)
		var yk := _c("band", col, mono)
		_poly_safe([A, B, B.lerp(C, 0.2), A.lerp(B, 0.72).lerp(D.lerp(C, 0.72), 0.2), A.lerp(B, 0.55).lerp(D.lerp(C, 0.55), 0.36), A.lerp(B, 0.3).lerp(D.lerp(C, 0.3), 0.2), A.lerp(D, 0.2)], yk)
		_line(D, C, yk, 0.9)
		_line(hip - fwd * (w0 + 0.3) + up * 0.9, hip + fwd * (w0 + 0.3) + up * 0.9, gd, 1.0)
		# the conch on its cord, and the knot of the bundle's cloth
		_line(sh - fwd * 1.8 + up * 0.8, sh.lerp(hip, 0.35) + fwd * 1.8, _c("cloth", col, mono), 1.2)
		_circ(sh.lerp(hip, 0.35) + fwd * 1.8, 1.0, _c("cloth2", col, mono))
	elif maasai:
		# the shuka: red, checked in black, knotted on one shoulder and
		# falling to the thigh; a beaded belt, sandals, beads at the knee
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(k + Vector2(-1.3, 1.4), k + Vector2(1.2, 1.4), _c("bead", col, mono), 1.0)
			_line(f + Vector2(-1.8, 0.2), f + Vector2(3.0, 0.2), _c("belt", col, mono), 1.0)
		var lo := Vector2(sw - cf * 0.7, 6.4)
		_poly_safe([sh - fwd * w1 + up * 1.0, sh + fwd * 0.4 + up * 1.4, sh.lerp(hip, 0.45) + fwd * (w1 - 0.2), hip + fwd * w0, hip + fwd * 3.8 + lo * Vector2(0.5, 0.86),
			hip - fwd * 4.4 + lo, hip - fwd * w0], _c("tunic", col, mono))
		if not mono:
			var pl := _c("tunic2", col, mono)
			for i in 3:
				var x := -2.4 + i * 2.2
				_line(sh.lerp(hip, 0.3 + i * 0.12) + fwd * x, hip + fwd * (x * 1.25) + lo * 0.9, pl, 0.7)
			for i in 4:
				var y := 0.5 + i * 0.36
				var q := sh.lerp(hip, y) + (Vector2(sw - cf * 0.5, 0) if y > 1.0 else Vector2.ZERO)
				_line(q - fwd * (2.8 + i * 0.2), q + fwd * (2.6 + i * 0.2), pl, 0.6)
		_line(hip - fwd * (w0 + 0.3) + up * 1.0, hip + fwd * (w0 + 0.3) + up * 1.0, _c("bead", col, mono), 1.3)
		if not mono:
			for i in 3:
				_circ(hip + fwd * (-1.8 + i * 1.8) + up * 1.0, 0.5, _c("bead2" if i % 2 == 0 else "bead3", col, mono))
	elif taseti:
		# a short linen kilt with a red leather apron, a linen band at the
		# breast, a bowman's baldric, and bare feet with gold anklets
		for f: Vector2 in [bf, ff]:
			_line(f + Vector2(-1.4, -3.2), f + Vector2(1.2, -3.2), gd, 1.1)
		var lo := Vector2(sw - cf * 0.5, 5.4)
		_poly_safe([hip - fwd * (w0 + 0.1) + up * 1.2, hip + fwd * (w0 + 0.1) + up * 1.2, hip + fwd * 3.8 + lo * Vector2(0.4, 0.9), hip - fwd * 4.2 + lo], _c("linen", col, mono))
		if not mono:
			for i in 3:
				_line(hip + fwd * (-2.0 + i * 0.9) + up * 0.6, hip + fwd * (-3.2 + i * 1.4) + lo * 0.95, _c("linen2", col, mono), 0.6)
		_poly_safe([hip + fwd * 0.4 + up * 1.0, hip + fwd * (w0 + 0.2) + up * 1.0, hip + fwd * 3.4 + lo * Vector2(0.5, 1.1), hip + fwd * 1.0 + lo * Vector2(0.5, 1.25)], _c("sash", col, mono))
		_line(hip - fwd * (w0 + 0.3) + up * 1.2, hip + fwd * (w0 + 0.3) + up * 1.2, gd, 1.4)
		var m0 := sh.lerp(hip, 0.2)
		var m1 := sh.lerp(hip, 0.5)
		_poly_safe([m0 - fwd * (w1 - 0.3), m0 + fwd * (w1 - 0.1), m1 + fwd * (w1 - 0.4), m1 - fwd * (w1 - 0.5)], _c("linen", col, mono))
		_line(sh - fwd * (w1 - 0.8) + up * 0.4, hip + fwd * (w0 - 0.4) + up * 1.8, _c("sash", col, mono), 1.1)
	# collars sit on top of everything
	if maasai or taseti:
		var wide := 0.9 if maasai else 0.8
		var rows := ["bead", "bead2", "bead3"] if maasai else ["gold", "blue", "skin"]
		for i in 3:
			var r := (3.6 - i * 0.8) * wide
			var c := sh + up * 1.5 + fwd * 0.4
			_line(c - fwd * r - up * (1.1 - i * 0.6), c + fwd * r - up * (1.5 - i * 0.7), _c(rows[i], col, mono), 1.0)


## The rear hand and what it holds: the Shotelai's round shield, the Maasai's
## tall one, the Chasqui's conch or a knotted message.
func _batch20_off(sh: Vector2, bh: Vector2, fwd: Vector2, up: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var gd := _c("gold", col, mono)
	if shotelai:
		# black hide, domed, with a boss and silver-gilt bands
		var c := bh + Vector2(0.6, 0.0)
		_circ(c, 5.8, gd)
		_circ(c, 5.3, _c("shield", col, mono))
		if not mono:
			for i in 4:
				var v := Vector2.from_angle(i * TAU / 4.0 + 0.4)
				_circ(c + v * 3.5, 0.6, gd)
			_line(c + Vector2(-3.0, -3.0), c + Vector2(-1.4, -4.0), _c("shield2", col, mono), 0.8)
		_circ(c, 1.8, gd)
		if not mono:
			_circ(c + Vector2(-0.5, -0.5), 0.6, _c("blade_hi", col, mono))
		return
	if maasai:
		# buffalo hide, long and pointed, painted in red, white and black
		var c := bh + Vector2(0.4, -0.4)
		var K := func(s: float) -> Array:
			var r := []
			for i in 16:
				var a := i * TAU / 16.0
				r.append(c + up * cos(a) * 9.4 * s + fwd * sin(a) * 4.6 * s)
			return r
		_poly(K.call(1.0), _c("hide2", col, mono))
		if mono:
			return
		_poly(K.call(0.88), _c("hide", col, mono))
		for s: float in [-1.0, 1.0]:
			var h := [c + up * 6.4]
			for i in 5:
				var a := (i + 1) * PI / 6.0
				h.append(c + up * cos(a) * 6.4 + fwd * s * sin(a) * 2.9)
			h.append(c - up * 6.4)
			_poly(h, _c("tunic" if s > 0.0 else "hide2", col, mono))
		for i in 4:
			_circ(c + up * (-3.9 + i * 2.6), 0.75, _c("hide", col, mono))
		_line(c + up * 7.8, c - up * 7.8, _c("hide", col, mono), 0.7)
		return
	_circ(bh, 1.3, _c("skin", col, mono))
	if chasqui and p.get("conch", false):
		var m := bh + Vector2(1.0, -0.6)
		_poly([m + Vector2(-2.6, 0.4), m + Vector2(0.6, -2.4), m + Vector2(4.0, -3.4), m + Vector2(5.0, -0.2), m + Vector2(3.0, 2.0), m + Vector2(0.2, 1.4)], _c("shell", col, mono))
		if not mono:
			_line(m + Vector2(3.0, -2.2), m + Vector2(3.8, 0.4), _c("band", col, mono), 1.3)
			_line(m + Vector2(0.0, -1.2), m + Vector2(0.8, 0.8), _c("shell2", col, mono), 0.6)
	elif chasqui and p.get("quipu", false):
		# the cord held level in the fist, its strings hanging, knots on them
		_line(bh - fwd * 0.6, bh + fwd * 6.4, _c("shell", col, mono), 1.0)
		for i in 5:
			var q := bh + fwd * (0.6 + i * 1.4)
			var e := q + Vector2(sin(t * 3.0 + i) * 0.5, 5.6 + (i * 7 % 3) * 1.1)
			_line(q, e, _c(["band", "gold", "cloth2", "cloth", "shell"][i], col, mono), 0.8)
			if not mono:
				_circ(q.lerp(e, 0.45), 0.6, _c("shell2", col, mono))
				_circ(q.lerp(e, 0.8), 0.6, _c("shell2", col, mono))


func _batch20_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	var gd := _c("gold", col, mono)
	if agojie:
		_line(sh.lerp(hand, 0.74), sh.lerp(hand, 0.86), _c("shell", col, mono), 2.4)
	elif shotelai:
		_line(sh, sh.lerp(hand, 0.5), _c("tunic", col, mono), 3.0)
		_line(sh.lerp(hand, 0.78), sh.lerp(hand, 0.88), gd, 2.6)
		_poly([sh + Vector2(-2.4, -1.6), sh + Vector2(1.8, -1.8), sh + Vector2(2.2, 1.8), sh + Vector2(0.6, 1.0), sh + Vector2(-0.4, 2.8), sh + Vector2(-1.4, 1.2), sh + Vector2(-2.6, 2.0)], _c("mane", col, mono))
	elif chasqui:
		_line(sh + Vector2(0, -0.2), sh.lerp(hand, 0.34), _c("band", col, mono), 3.0)
		_line(sh.lerp(hand, 0.78), sh.lerp(hand, 0.88), gd, 2.4)
	elif maasai:
		_line(sh.lerp(hand, 0.3), sh.lerp(hand, 0.38), _c("bead2", col, mono), 2.4)
		_line(sh.lerp(hand, 0.72), sh.lerp(hand, 0.9), _c("bead", col, mono), 2.4)
	elif taseti:
		_line(sh.lerp(hand, 0.28), sh.lerp(hand, 0.4), gd, 2.6)
		_line(sh.lerp(hand, 0.7), sh.lerp(hand, 0.92), _c("sash", col, mono), 2.4)


func _batch20_head(h: Vector2, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	var sk := _c("skin", col, mono)
	var gd := _c("gold", col, mono)
	var sw := sin(t * 2.6) * 0.3
	_circ(h + Vector2(-0.8, -0.8), 3.1, hc)
	_circ(h + Vector2(0.6, 0.2), 2.8, sk)
	if agojie:
		# the white cap of her regiment, a blue crocodile sewn on it
		var cp := _c("cap", col, mono)
		_poly([h + Vector2(-4.0, -0.8), h + Vector2(-3.8, -3.2), h + Vector2(-1.8, -5.2), h + Vector2(1.4, -5.0), h + Vector2(3.4, -2.8), h + Vector2(3.4, -1.7)], cp)
		_line(h + Vector2(-4.0, -0.9), h + Vector2(3.5, -1.8), _c("stripe", col, mono), 1.0)
		if not mono:
			var cr := _c("tunic", col, mono)
			_line(h + Vector2(-2.4, -2.6), h + Vector2(1.6, -3.2), cr, 1.0)
			_line(h + Vector2(-1.2, -2.8), h + Vector2(-1.4, -1.9), cr, 0.6)
			_line(h + Vector2(0.4, -3.0), h + Vector2(0.5, -2.1), cr, 0.6)
			_line(h + Vector2(1.6, 2.1), h + Vector2(2.9, 2.0), sk.darkened(0.4), 0.6)
			_circ(h + Vector2(-0.8, 1.6), 0.7, gd)
	elif shotelai:
		# a great round head of hair, a short beard, a gold band with a tuft
		# of the mane standing up behind it
		_circ(h + Vector2(-1.4, -2.2), 4.2, hc)
		_circ(h + Vector2(-3.4, 0.4), 2.6, hc)
		_circ(h + Vector2(1.0, 0.3), 2.6, sk)
		_poly_safe([h + Vector2(-1.2, 1.2), h + Vector2(1.6, 1.9), h + Vector2(3.4, 1.4), h + Vector2(2.8, 3.8), h + Vector2(0.8, 4.0)], hc)
		_line(h + Vector2(-4.6, -2.0), h + Vector2(3.4, -1.9), gd, 1.1)
		for i in 4:
			var q := h + Vector2(-3.4 + i * 1.7, -5.4 - sin(i / 3.0 * PI) * 0.9)
			_line(q + Vector2(0, 1.2), q + Vector2(-0.8 + i * 0.3 - hf * 0.2, -2.0 + sw), _c("mane" if i % 2 == 0 else "mane2", col, mono), 1.3)
		if not mono:
			_line(h + Vector2(1.9, 2.2), h + Vector2(3.0, 2.1), sk.darkened(0.35), 0.6)
	elif chasqui:
		# black hair cut straight at the jaw, a red fringe on the brow, gold
		# ear plugs, and the runner's crown of white feathers
		_poly([h + Vector2(-3.8, -1.6), h + Vector2(-0.6, -1.6), h + Vector2(-0.8, 2.6), h + Vector2(-4.2 - hf * 0.3, 2.8)], hc)
		for i in 5:
			var d := Vector2(0, -1).rotated(-0.85 + i * 0.34 + sw * 0.15 - clampf(hf, -4.0, 8.0) * 0.035)
			var q := h + Vector2(-2.6 + i * 1.2, -2.4)
			_poly([q - Vector2(0.7, 0), q + d * 3.0 - Vector2(1.1, 0), q + d * (6.6 - absf(i - 2) * 0.6), q + d * 3.0 + Vector2(1.1, 0), q + Vector2(0.7, 0)], _c("feather", col, mono))
			if not mono:
				_line(q, q + d * 4.8, _c("shell2", col, mono), 0.5)
		_line(h + Vector2(-3.8, -1.8), h + Vector2(3.3, -2.2), _c("band", col, mono), 1.7)
		if not mono:
			_line(h + Vector2(1.6, -1.6), h + Vector2(1.7, -0.9), _c("band", col, mono), 0.6)
			_line(h + Vector2(2.6, -1.6), h + Vector2(2.8, -0.9), _c("band", col, mono), 0.6)
			_circ(h + Vector2(1.9, -2.2), 0.6, gd)
			_line(h + Vector2(1.6, 2.1), h + Vector2(2.9, 2.0), sk.darkened(0.35), 0.6)
		_circ(h + Vector2(-0.9, 1.2), 1.1, gd)
	elif maasai:
		# hair plaited tight and red with ochre, a band of beads with a disc
		# on the brow, long beaded ears
		_circ(h + Vector2(-1.3, -1.5), 3.0, hc)
		_poly([h + Vector2(-2.6, -4.0), h + Vector2(1.4, -4.2), h + Vector2(3.1, -2.4), h + Vector2(-0.6, -1.9)], hc)
		_circ(h + Vector2(1.0, 0.3), 2.4, sk)
		if not mono:
			for i in 3:
				_line(h + Vector2(-3.4 + i * 0.5, -0.6 - i * 1.1), h + Vector2(1.8 + i * 0.1, -2.2 - i * 0.7), _c("hair2", col, mono), 0.5)
		_line(h + Vector2(-3.9, -1.7), h + Vector2(3.3, -2.5), _c("bead", col, mono), 0.9)
		_circ(h + Vector2(2.8, -2.9), 0.8, _c("blade_hi", col, mono))
		_line(h + Vector2(-0.8, 0.6), h + Vector2(-1.0 - hf * 0.1, 3.8), sk.darkened(0.15) if not mono else sk, 0.9)
		_circ(h + Vector2(-1.0 - hf * 0.1, 4.0), 0.9, _c("bead2", col, mono))
		if not mono:
			_line(h + Vector2(1.6, 2.0), h + Vector2(3.0, 1.9), sk.darkened(0.4), 0.6)
	elif taseti:
		# close curls, a gold band, and one tall ostrich feather
		var q := h + Vector2(-1.8, -3.0)
		var lean := -0.35 - clampf(hf, -4.0, 8.0) * 0.06 + sw * 0.12
		var d := Vector2(0, -1).rotated(lean)
		var n := Vector2(-d.y, d.x)
		_poly_safe([q - n * 0.5, q + d * 3.0 - n * 1.7, q + d * 7.4 - n * 1.6, q + d * 9.0 - n * 3.0, q + d * 8.8 + n * 0.4, q + d * 4.0 + n * 1.3, q + n * 0.5], _c("feather", col, mono))
		if not mono:
			_line(q, q + d * 7.8, _c("linen2", col, mono), 0.5)
		_circ(h + Vector2(-1.3, -1.7), 3.0, hc)
		_poly([h + Vector2(-2.4, -4.2), h + Vector2(1.4, -4.3), h + Vector2(3.1, -2.4), h + Vector2(-0.4, -2.0)], hc)
		_circ(h + Vector2(1.1, 0.3), 2.3, sk)
		_line(h + Vector2(-3.9, -1.8), h + Vector2(3.3, -2.6), gd, 1.0)
		if not mono:
			_line(h + Vector2(1.2, -0.1), h + Vector2(-0.6, 0.3), hc, 0.5)
			_line(h + Vector2(1.7, 2.1), h + Vector2(2.9, 2.0), _c("sash", col, mono), 0.7)
		_circ(h + Vector2(-0.9, 1.8), 0.7, gd)


## What the front hand holds. The Agojie's "razor" (0..1) is the great razor,
## swung open that far; the Maasai's "club" is true for the throwing club.
func _batch20_weapon(hand: Vector2, sw_d: Vector2, perp: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var echo := int(p.get("echo", 0))
	if agojie and p.has("razor"):
		_great_razor(hand, sw_d, perp, clampf(float(p["razor"]), 0.0, 1.0), col, mono)
	elif agojie:
		_machete(hand, sw_d, perp, col, mono, echo)
	elif shotelai:
		_shotel(hand, sw_d, col, mono, echo)
	elif chasqui:
		_star_mace(hand, sw_d, perp, col, mono, echo)
	elif maasai and p.get("club", false):
		var k := hand + sw_d * 8.0
		_line(hand - sw_d * 2.0, k, _c("grip", col, mono), 1.4)
		_circ(k, 2.1, _c("grip", col, mono))
		_tip = _tp(k + sw_d * 2.0)
	elif maasai:
		_lion_spear(hand, sw_d, perp, col, mono)


## The Agojie's short heavy chopping sword, widest near the point.
func _machete(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s: float in [-1.0, 1.0]:
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + sw_d.rotated(deg_to_rad(s * i * 20.0)) * 15.0, ec, 2.4)
	var b := hand + sw_d * 1.6
	_poly([b - perp * 0.9, b + sw_d * 13.6 - perp * 1.2, b + sw_d * 15.0 + perp * 0.4, b + sw_d * 12.4 + perp * 2.6, b + sw_d * 8.0 + perp * 2.0, b + perp * 0.9], _c("blade", col, mono))
	if not mono:
		_line(b + sw_d * 2.0 + perp * 0.9, b + sw_d * 12.0 + perp * 2.2, _c("blade_hi", col, mono), 0.6)
	_line(hand - sw_d * 2.4, b, _c("grip", col, mono), 1.7)
	_circ(hand - sw_d * 2.8, 1.1, _c("gold", col, mono))
	_tip = _tp(b + sw_d * 15.0)


## The great razor: a wooden handle as long as her arm, and a square-ended
## blade that folds out of it. "open" is 0 shut, 1 straight out.
func _great_razor(hand: Vector2, sw_d: Vector2, perp: Vector2, open: float, col: Color, mono: bool) -> void:
	var piv := hand + sw_d * 6.0
	var d := (-sw_d).rotated(open * PI)
	var n := Vector2(-d.y, d.x)
	_poly([piv - n * 0.4, piv + d * 19.0 - n * 0.4, piv + d * 20.0 + n * 4.2, piv + d * 3.0 + n * 4.0, piv + d * 1.0 + n * 1.2], _c("blade", col, mono))
	if not mono:
		_line(piv + d * 3.4 + n * 3.5, piv + d * 19.4 + n * 3.7, _c("blade_hi", col, mono), 0.8)
		_line(piv + d * 2.0 + n * 0.6, piv + d * 18.6 + n * 0.6, _c("barrel", col, mono), 0.6)
	_line(hand - sw_d * 9.0, piv, _c("stock", col, mono), 2.4)
	_circ(piv, 1.4, _c("gold", col, mono))
	_circ(hand - sw_d * 9.0, 1.2, _c("gold", col, mono))
	_tip = _tp(piv + d * 20.0 + n * 3.0)


## The points of a shotel's blade, from the hilt: nearly a half circle.
func _shotel_pts(hand: Vector2, sw_d: Vector2) -> Array:
	var pts := [hand + sw_d * 1.2]
	for i in 10:
		pts.append((pts[-1] as Vector2) + sw_d.rotated(deg_to_rad(-42.0 + i * 15.0)) * 2.5)
	return pts


## The shotel: a sickle of a sword, sharp on both edges, made to reach round a
## shield.
func _shotel(hand: Vector2, sw_d: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ec: Color = pal["blade"]
			ec.a = col.a * 0.4 / i
			var g := _shotel_pts(hand, sw_d.rotated(deg_to_rad(-i * 20.0)))
			for k in 10:
				_line(g[k], g[k + 1], ec, 1.6)
	var q := _shotel_pts(hand, sw_d)
	for k in 10:
		_line(q[k], q[k + 1], _c("blade", col, mono), 2.3 - k * 0.15)
	if not mono:
		for k in range(1, 9):
			_line(q[k], q[k + 1], _c("blade_hi", col, mono), 0.6)
	_line(hand - sw_d * 2.6, hand + sw_d * 1.2, _c("grip", col, mono), 1.8)
	_circ(hand - sw_d * 2.8, 1.1, _c("gold", col, mono))
	_tip = _tp(q[10])


## The Chasqui's mace: a short haft, and a six-pointed star of bronze on it.
func _star_mace(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var c := hand + sw_d * 12.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s: float in [-1.0, 1.0]:
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_circ(hand + sw_d.rotated(deg_to_rad(s * i * 20.0)) * 12.0, 3.0, ec)
	_line(hand - sw_d * 4.0, c + sw_d * 1.6, _c("grip", col, mono), 1.6)
	_line(hand - sw_d * 1.6, hand + sw_d * 1.4, _c("band", col, mono), 1.9)
	for i in 6:
		var v := sw_d.rotated(i * TAU / 6.0)
		var n := Vector2(-v.y, v.x)
		_poly([c + n * 1.5, c + v * 5.0, c - n * 1.5], _c("blade", col, mono))
	_circ(c, 2.3, _c("blade", col, mono))
	if not mono:
		_circ(c, 1.2, _c("grip", col, mono))
		for i in 6:
			var v := sw_d.rotated(i * TAU / 6.0)
			_line(c + v * 2.0, c + v * 4.2, _c("blade_hi", col, mono), 0.5)
	_tip = _tp(c + sw_d * 5.0)


## The Maasai lion spear: as much blade as shaft, a short wooden grip between
## the long narrow point and the iron butt.
func _lion_spear(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	var b := hand - sw_d * 12.0
	var s := hand + sw_d * 5.0
	_line(b, hand, _c("iron", col, mono), 1.1)
	_line(hand - sw_d * 3.0, s, _c("grip", col, mono), 1.8)
	_line(s, s + sw_d * 3.0, _c("iron", col, mono), 1.2)
	var e := s + sw_d * 2.6
	_poly([e - perp * 0.6, e + sw_d * 3.0 - perp * 1.6, e + sw_d * 12.0 - perp * 1.1, e + sw_d * 15.6, e + sw_d * 12.0 + perp * 1.1, e + sw_d * 3.0 + perp * 1.6, e + perp * 0.6], _c("blade", col, mono))
	if not mono:
		_line(e + sw_d, e + sw_d * 14.0, _c("blade_hi", col, mono), 0.6)
	_tip = _tp(e + sw_d * 15.6)


## The longbow of Ta-Seti: nearly as tall as she is, its tips turned forward,
## bound in gold.
func _nubian_bow(hand: Vector2, string_hand: Vector2, aim: Vector2, perp: Vector2, col: Color, mono: bool, nock: bool) -> void:
	var pts: Array = []
	for i in 13:
		var k := -1.0 + i / 6.0
		pts.append(hand + perp * 13.0 * k + aim * (3.6 * (1.0 - k * k) + 2.2 * pow(absf(k), 6.0)))
	for i in 12:
		_line(pts[i], pts[i + 1], _c("bow", col, mono), 1.8 if i > 2 and i < 9 else 1.3)
	for i: int in [1, 4, 8, 11]:
		_circ(pts[i], 1.0, _c("gold", col, mono))
	_line(pts[5], pts[7], _c("sash", col, mono), 2.1)
	var sc := col if mono else Color(0.95, 0.92, 0.82, col.a)
	_line(pts[0], string_hand, sc, 0.6)
	_line(pts[12], string_hand, sc, 0.6)
	if nock:
		var e := string_hand + aim * 15.0
		_line(string_hand, e, _c("grip", col, mono), 0.9)
		_line(string_hand + aim * 0.8, string_hand + aim * 3.4, _c("fletch", col, mono), 1.5)
		_poly([e + perp * 1.3, e + aim * 3.4, e - perp * 1.3], _c("blade", col, mono))
		_tip = _tp(e + aim * 3.4)
	else:
		_tip = _tp(pts[0])

# ---- the Luchador, the shark-tooth warrior, the Falxman, the Hwarang and the Nihang ----


## What each of the five wears behind them.
func _batch21_back(hip: Vector2, sh: Vector2, head: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var sw := sin(t * 3.0) * 0.7
	if luchador:
		# a ring cape cut like a comet's tail
		var a0 := sh - fwd * 1.6 + up * 1.4
		var e0 := hip + Vector2(-7.0 - cf * 1.6, 5.4 + sw)
		_poly_safe([a0 + fwd * 2.6, a0 - fwd * 2.0, hip + Vector2(-5.6 - cf, -1.0), e0, e0 + Vector2(2.4, -2.2), e0 + Vector2(3.6, 1.2), e0 + Vector2(5.2, -1.4), hip + Vector2(-0.6, 2.0)], _c("cloak", col, mono))
		if not mono:
			_line(a0 - fwd * 1.6, e0 + Vector2(0.4, -0.6), _c("gold", col, mono), 0.9)
			_line(a0 - fwd * 0.6, e0 + Vector2(3.4, 0.2), _c("flame", col, mono), 0.8)
	elif sharktooth:
		# the tall back-board of his armour, plaited coconut fibre, that
		# keeps stones off the back of his head
		var b0 := sh - fwd * (3.4 + bw * 0.6) - up * 3.0
		var b1 := head - fwd * 4.6 + up * 6.2
		var n := fwd * 2.0
		_poly_safe([b0 - n * 0.6, b0 + n, b1 + n * 1.2, b1 + up * 0.8, b1 - n * 0.9], _c("fibre", col, mono))
		if not mono:
			for i in 3:
				var q := b0.lerp(b1, 0.3 + i * 0.26)
				_poly([q - fwd * 1.2, q + up * 1.3, q + fwd * 1.2, q - up * 1.3], _c("weave", col, mono))
	elif falxman:
		# a short fringed cloak of green wool
		var a0 := sh + up * 1.2
		var e0 := hip + Vector2(-5.8 - cf * 1.4, 4.0 + sw)
		var e1 := hip + Vector2(0.4, 3.4)
		_poly_safe([a0 + fwd * 1.6, a0 - fwd * 3.0, hip + Vector2(-4.8 - cf, -1.4), e0, e1], _c("cloak", col, mono))
		for i in 5:
			var q := e0.lerp(e1, i / 4.0)
			_line(q, q + Vector2(-0.3, 1.5), _c("cloak2", col, mono), 0.8)
	elif hwarang:
		# two long sash ends on the air, and the scabbard at his hip
		for i in 2:
			var q := hip - fwd * 2.0 + up * 1.0
			var m := q + Vector2(-5.0 - hf, 2.0 + i * 2.2 + sw)
			_line(q, m, _c("sash" if i == 0 else "sash2", col, mono), 1.4)
			_line(m, m + Vector2(-5.0 - hf * 1.2, 0.6 + i * 1.6 - sw * 1.6), _c("sash" if i == 0 else "sash2", col, mono), 1.1)
		var s0 := hip + fwd * 1.8 + up * 0.8
		var s1 := hip + Vector2(-10.0, 4.6)
		_line(s0, s1, _c("saya", col, mono), 1.9)
		_line(s1, s1.lerp(s0, 0.14), _c("gold", col, mono), 2.1)
	elif nihang:
		# the curved scabbard, and the loose end of his waist cloth
		var q := hip + fwd * 1.4 + up * 0.8
		var an := 2.72
		for i in 6:
			var n := q + Vector2.from_angle(an) * 2.2
			_line(q, n, _c("saya", col, mono), 1.8)
			q = n
			an += 0.1
		_circ(q, 0.9, _c("steel", col, mono))
		_line(hip - fwd * 2.2 + up * 0.8, hip + Vector2(-5.0 - cf, 5.6 + sw), _c("sash", col, mono), 1.5)


## The clothes of the five, over the plain trunk and legs.
func _batch21_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 3.0) * 0.5
	var gd := _c("gold", col, mono)
	if luchador:
		# bare chest, shining tights with a comet down the leg, boots laced
		# to the knee, and a champion's belt
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(k.lerp(f, 0.3), f + Vector2(0, -1.4), _c("boots", col, mono), 3.2)
			_line(k.lerp(f, 0.22) - Vector2(1.5, 0), k.lerp(f, 0.22) + Vector2(1.5, 0), gd, 1.0)
			_circ(k, 1.7, _c("flame", col, mono))
		if not mono:
			_line(ff + Vector2(1.2, -1.6), fk.lerp(ff, 0.4) + Vector2(1.2, 0), _c("trim", col, mono), 0.6)
			_line(hip + Vector2(0.4, 1.0), fk + Vector2(0.4, -1.4), gd, 0.9)
			# the chest and the six hard rounds under it
			var dk := _c("skin2", col, mono)
			var c := sh.lerp(hip, 0.36)
			_line(c - fwd * 1.8, c + fwd * 2.6, dk, 0.7)
			_line(sh.lerp(hip, 0.1) + fwd * 1.0, hip + fwd * 0.9 + up * 2.0, dk, 0.5)
			_line(sh.lerp(hip, 0.56) - fwd * 0.8, sh.lerp(hip, 0.56) + fwd * 2.2, dk, 0.5)
		_line(hip - fwd * (w0 + 0.3) + up * 1.0, hip + fwd * (w0 + 0.3) + up * 1.0, _c("belt", col, mono), 2.4)
		_circ(hip + fwd * 1.6 + up * 1.1, 2.1, gd)
		if not mono:
			_circ(hip + fwd * 1.6 + up * 1.1, 0.9, _c("flame", col, mono))
	elif sharktooth:
		# a whole suit of plaited coconut fibre, black hair worked into it in
		# diamonds, and a belt of dried ray skin; bare feet
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(hip, k, _c("fibre2", col, mono), 3.6)
			_line(k, f + Vector2(0, -3.0), _c("fibre2", col, mono), 3.2)
			if not mono:
				_line(k.lerp(f, 0.3) - Vector2(1.4, 0), k.lerp(f, 0.3) + Vector2(1.4, 0), _c("weave", col, mono), 0.7)
		_poly_safe([sh - fwd * w1 + up * 1.2, sh + fwd * w1 + up * 1.0, sh.lerp(hip, 0.5) + fwd * (w1 + 0.2), hip + fwd * (w0 + 0.6) - up * 1.6, hip - fwd * (w0 + 0.8) - up * 1.8], _c("fibre", col, mono))
		if not mono:
			for i in 2:
				for j in 2:
					var q := sh.lerp(hip, 0.26 + i * 0.4) + fwd * (-1.4 + j * 2.9)
					_poly([q - fwd * 1.1, q + up * 1.3, q + fwd * 1.1, q - up * 1.3], _c("weave", col, mono))
		_line(hip - fwd * (w0 + 0.5) + up * 1.0, hip + fwd * (w0 + 0.5) + up * 1.0, _c("ray", col, mono), 2.2)
		if not mono:
			for i in 3:
				_circ(hip + fwd * (-1.8 + i * 1.8) + up * 1.0, 0.4, _c("tooth", col, mono))
	elif falxman:
		# loose trousers tied at the ankle, a belted linen tunic open on the
		# chest, soft leather shoes
		for b in [[bk, bf, "pants2"], [fk, ff, "pants"]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(hip, k, _c(b[2], col, mono), 3.8)
			_line(k, f + Vector2(0, -3.4), _c(b[2], col, mono), 3.4)
			_line(f + Vector2(-1.4, -2.7), f + Vector2(1.4, -2.7), _c("belt", col, mono), 0.9)
		_poly_safe([hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, hip + fwd * 3.6 + Vector2(sw - cf * 0.2, 4.4), hip - fwd * 4.0 + Vector2(sw - cf * 0.6, 4.8)], _c("tunic", col, mono))
		_poly_safe([sh + fwd * 0.2 + up * 0.8, sh + fwd * (w1 - 0.6) + up * 0.6, sh.lerp(hip, 0.5) + fwd * 1.4], _c("skin", col, mono))
		if not mono:
			_line(hip - fwd * 3.9 + Vector2(sw - cf * 0.6, 4.2), hip + fwd * 3.5 + Vector2(sw - cf * 0.2, 3.8), _c("band", col, mono), 0.9)
			_line(sh.lerp(hip, 0.5) + fwd * 1.4, hip + fwd * 1.0 + up * 2.0, _c("tunic2", col, mono), 0.6)
		_line(hip - fwd * (w0 + 0.3) + up * 1.2, hip + fwd * (w0 + 0.3) + up * 1.2, _c("belt", col, mono), 2.0)
		_circ(hip + fwd * 1.4 + up * 1.2, 1.0, gd)
		# the cloak's pin, on the near shoulder
		_line(sh - fwd * (w1 - 0.4) + up * 1.2, sh + fwd * 1.6 + up * 1.4, _c("cloak", col, mono), 2.0)
		_circ(sh + fwd * 1.8 + up * 1.2, 1.0, gd)
	elif hwarang:
		# a long silk robe crossed at the neck, the skirts split for riding,
		# a darker sleeveless coat over it and a belt of gold plaques
		var lo := Vector2(sw - cf * 0.7, 8.0)
		_poly_safe([hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, hip + fwd * 4.0 + lo * Vector2(0.4, 0.84), hip + fwd * 0.6 + lo * Vector2(0.5, 0.9), hip - fwd * 4.8 + lo], _c("tunic", col, mono))
		_poly_safe([sh - fwd * w1 + up * 0.8, sh + fwd * 0.2 + up * 0.8, hip + fwd * 0.4 + up * 0.6, hip + fwd * 0.4 + lo * Vector2(0.4, 0.62), hip - fwd * 4.4 + lo * Vector2(0.9, 0.74), hip - fwd * w0], _c("vest", col, mono))
		if not mono:
			_line(hip + fwd * 0.4 + up * 0.6, hip + fwd * 0.4 + lo * Vector2(0.4, 0.62), _c("sash", col, mono), 0.7)
			_line(hip - fwd * 4.3 + lo * Vector2(0.9, 0.7), hip + fwd * 0.3 + lo * Vector2(0.4, 0.6), _c("sash", col, mono), 0.7)
			_line(hip - fwd * 4.7 + lo * 0.95, hip + fwd * 0.6 + lo * Vector2(0.5, 0.86), _c("tunic2", col, mono), 0.7)
			_line(sh - fwd * 1.0 + up * 1.2, sh.lerp(hip, 0.5) + fwd * 1.6, _c("sash2", col, mono), 0.9)
			_line(sh + fwd * 2.0 + up * 1.0, sh.lerp(hip, 0.36) + fwd * 0.4, _c("sash2", col, mono), 0.9)
		_line(hip - fwd * (w0 + 0.3) + up * 1.2, hip + fwd * (w0 + 0.3) + up * 1.2, _c("belt", col, mono), 1.9)
		for i in 3:
			_circ(hip + fwd * (-1.8 + i * 1.8) + up * 1.2, 0.7, gd)
	elif nihang:
		# the blue robe to the knee, a saffron waist cloth, a cross belt, and
		# bare shins over leather shoes with turned-up toes
		for b in [[bk, bf], [fk, ff]]:
			var f: Vector2 = b[1]
			_line(f + Vector2(2.2, -1.2), f + Vector2(3.4, -2.8), _c("boots", col, mono), 0.9)
			_line(f + Vector2(-1.2, -3.4), f + Vector2(1.2, -3.4), _c("steel", col, mono), 0.9)
		var lo := Vector2(sw - cf * 0.6, 6.8)
		_poly_safe([hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, hip + fwd * 4.2 + lo * Vector2(0.4, 0.88), hip - fwd * 4.8 + lo], _c("tunic", col, mono))
		if not mono:
			for i in 3:
				_line(hip + fwd * (-1.6 + i * 1.5), hip + fwd * (-2.8 + i * 2.2) + lo * 0.86, _c("tunic2", col, mono), 0.6)
			_line(hip - fwd * 4.7 + lo * 0.95, hip + fwd * 4.1 + lo * Vector2(0.4, 0.82), _c("sash", col, mono), 0.8)
		_line(sh - fwd * (w1 - 0.6) + up * 0.6, hip + fwd * (w0 - 0.2) + up * 1.8, _c("belt", col, mono), 1.3)
		if not mono:
			_circ(sh.lerp(hip, 0.45) + fwd * 0.2, 0.8, _c("steel", col, mono))
		_line(hip - fwd * (w0 + 0.3) + up * 1.2, hip + fwd * (w0 + 0.3) + up * 1.2, _c("sash", col, mono), 2.6)
		# the small kirpan tucked through it
		_line(hip + fwd * 0.2 + up * 2.8, hip + fwd * 2.6 - up * 0.8, _c("steel", col, mono), 1.1)


## The rear hand of each of the five, and what it holds.
func _batch21_off(sh: Vector2, bh: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if luchador:
		_circ(bh, 1.8, _c("wrap", col, mono))
	elif hwarang:
		_line(sh.lerp(bh, 0.35), bh, _c("tunic", col, mono), 3.2)
		_circ(bh, 1.2, _c("skin", col, mono))
	elif nihang and p.get("ring", false):
		# a quoit turning on one raised finger
		_line(bh, bh + Vector2(0, -2.4), _c("skin", col, mono), 1.0)
		var c := bh + Vector2(0, -3.0)
		var w := 5.4
		_ellipse(c + Vector2(sin(t * 22.0) * 1.0, 0), w, 1.9, _c("steel", col, mono), 1.1)
	elif nihang:
		# the dhal: black hide, four steel bosses and a crescent
		var c := bh + Vector2(0.6, 0)
		_circ(c, 5.2, _c("steel", col, mono))
		_circ(c, 4.5, _c("shield", col, mono))
		if not mono:
			for i in 4:
				_circ(c + Vector2.from_angle(i * TAU / 4.0 + 0.785) * 2.4, 0.8, _c("steel", col, mono))
			_line(c + Vector2(-2.4, -2.6), c + Vector2(-1.0, -3.4), _c("shield2", col, mono), 0.7)
	else:
		_circ(bh, 1.3, _c("skin", col, mono))


func _batch21_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	if luchador:
		_line(sh.lerp(hand, 0.62), sh.lerp(hand, 0.9), _c("wrap", col, mono), 2.9)
		if not mono:
			_line(sh.lerp(hand, 0.64), sh.lerp(hand, 0.7), _c("gold", col, mono), 2.9)
	elif sharktooth:
		if not mono:
			for i in 2:
				_line(sh.lerp(hand, 0.3 + i * 0.3), sh.lerp(hand, 0.38 + i * 0.3), _c("weave", col, mono), 2.4)
	elif falxman:
		# the short sleeve, and a twisted bracelet with a snake's head
		_line(sh, sh.lerp(hand, 0.42), _c("tunic", col, mono), 3.2)
		_line(sh.lerp(hand, 0.74), sh.lerp(hand, 0.86), _c("gold", col, mono), 2.5)
	elif hwarang:
		_line(sh, sh.lerp(hand, 0.7), _c("tunic", col, mono), 3.3)
		_line(sh.lerp(hand, 0.7), sh.lerp(hand, 0.8), _c("sash", col, mono), 3.3)
	elif nihang:
		_line(sh, sh.lerp(hand, 0.6), _c("tunic", col, mono), 3.0)
		_line(sh.lerp(hand, 0.72), sh.lerp(hand, 0.92), _c("steel", col, mono), 2.5)


## The five heads. The shark-tooth warrior's "puff" (0..1) blows up his
## porcupinefish helmet; the Hwarang's "mask" puts the dancer's mask on him.
func _batch21_head(h: Vector2, p: Dictionary, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	var sk := _c("skin", col, mono)
	var gd := _c("gold", col, mono)
	var sw := sin(t * 2.6) * 0.3
	if luchador:
		# the mask: blue, gold fire swept back from the eyes, a star on the
		# brow, open at the mouth
		var m := _c("mask", col, mono)
		_circ(h + Vector2(-0.2, -0.6), 3.7, m)
		_poly([h + Vector2(-2.4, 1.4), h + Vector2(3.0, 1.0), h + Vector2(2.6, 3.4), h + Vector2(-0.6, 3.6)], m)
		# the laces at the back, and their loose ends
		_line(h + Vector2(-3.8, 0.6), h + Vector2(-6.4 - hf * 0.6, 2.4 + sw), gd, 0.8)
		_line(h + Vector2(-3.8, 0.6), h + Vector2(-5.6 - hf * 0.6, 4.2 - sw), gd, 0.8)
		if not mono:
			_poly([h + Vector2(3.4, -0.2), h + Vector2(1.2, -1.8), h + Vector2(-3.2, -2.4), h + Vector2(-0.8, -0.8), h + Vector2(-3.0, 0.2), h + Vector2(0.8, 0.8)], gd)
			_poly([h + Vector2(3.3, -0.3), h + Vector2(1.6, -1.1), h + Vector2(0.4, -0.2), h + Vector2(1.6, 0.5)], _c("trim", col, mono))
			_poly([h + Vector2(1.2, 1.5), h + Vector2(3.2, 1.3), h + Vector2(2.9, 2.8), h + Vector2(1.2, 2.8)], sk)
			_line(h + Vector2(1.8, 2.1), h + Vector2(3.0, 2.0), _c("skin2", col, mono), 0.6)
			for i in 4:
				var v := Vector2.from_angle(i * TAU / 4.0)
				_line(h + Vector2(1.4, -3.0), h + Vector2(1.4, -3.0) + v * 1.3, _c("trim", col, mono), 0.6)
	elif sharktooth:
		var pf := clampf(float(p.get("puff", 0.0)), 0.0, 1.0)
		_circ(h + Vector2(0.6, 0.4), 2.9, sk)
		if not mono:
			_line(h + Vector2(1.8, 2.2), h + Vector2(3.0, 2.1), sk.darkened(0.4), 0.6)
			# tattooed lines on the cheek
			_line(h + Vector2(0.2, 0.8), h + Vector2(1.2, 1.8), _c("weave", col, mono), 0.5)
		# the skin of a porcupinefish, dried round, spines and all
		var r := 4.1 + pf * 6.4
		var c := h + Vector2(-0.6 - pf * 1.4, -1.9 - pf * 4.6)
		for i in 15:
			var an := deg_to_rad(-212.0 + i * (244.0 + pf * 60.0) / 14.0)
			var v := Vector2.from_angle(an)
			var n := Vector2(-v.y, v.x)
			_poly([c + v * (r - 0.8) + n * (0.8 + pf * 0.5), c + v * (r - 0.8) - n * (0.8 + pf * 0.5), c + v * (r + 1.9 + pf * 3.0)], _c("spine", col, mono))
		if pf > 0.02:
			_circ(c, r, _c("fish", col, mono))
			_circ(c + Vector2(r * 0.1, r * 0.4), r * 0.62, _c("fish2", col, mono))
		else:
			_poly([c + Vector2(-4.0, 1.6), c + Vector2(-3.9, -1.2), c + Vector2(-2.3, -3.4), c + Vector2(0.4, -4.1), c + Vector2(2.9, -3.0), c + Vector2(4.2, -0.6), c + Vector2(3.6, 0.5), c + Vector2(0.4, 0.3), c + Vector2(-0.6, 3.2), c + Vector2(-2.8, 3.4)], _c("fish", col, mono))
		if not mono:
			# the fish's own round eye, quite put out about it when it swells
			var e := c + Vector2(r * 0.46, -r * 0.42)
			var er := 0.9 + pf * 1.5
			_circ(e, er, _c("tooth", col, mono))
			_circ(e + Vector2(0.3 + pf * 0.3, 0), er * 0.5, _c("eye2", col, mono))
			for i in 4:
				_circ(c + Vector2.from_angle(2.4 + i * 0.6) * r * 0.62, 0.45 + pf * 0.4, _c("fibre2", col, mono))
			if pf > 0.3:
				_circ(c + Vector2(r * 0.84, r * 0.12), 0.7 + pf * 0.9, _c("eye2", col, mono))
				# his own face looks out under it
				_circ(h + Vector2(1.2, 1.2), 2.2, sk)
				_line(h + Vector2(1.6, 2.4), h + Vector2(2.9, 2.3), sk.darkened(0.4), 0.6)
	elif falxman:
		# long hair and a long beard, and a felt cap with its peak flopped
		# forward: among the Dacians, a nobleman's
		_circ(h + Vector2(-0.9, -0.6), 3.2, hc)
		_poly_safe([h + Vector2(-3.6, -1.0), h + Vector2(-0.4, -1.0), h + Vector2(-1.4, 4.0), h + Vector2(-4.4 - hf * 0.3, 4.4)], hc)
		_circ(h + Vector2(0.9, 0.1), 2.7, sk)
		_poly_safe([h + Vector2(-0.8, 0.8), h + Vector2(1.4, 1.5), h + Vector2(3.6, 1.1), h + Vector2(3.6, 3.4), h + Vector2(2.0 - hf * 0.1, 6.6), h + Vector2(0.2, 4.2)], hc)
		if not mono:
			_line(h + Vector2(2.2, 2.3), h + Vector2(3.2, 2.2), sk.darkened(0.4), 0.6)
			_line(h + Vector2(1.7, 3.0), h + Vector2(1.9, 5.2), _c("hair2", col, mono), 0.6)
			_line(h + Vector2(1.0, -1.1), h + Vector2(2.8, -0.9), hc, 0.7)
		var cp := _c("cap", col, mono)
		_poly_safe([h + Vector2(-4.0, -0.6), h + Vector2(-3.9, -3.4), h + Vector2(-2.0, -6.0), h + Vector2(0.8, -7.0), h + Vector2(3.4, -6.4), h + Vector2(4.2, -4.8), h + Vector2(2.6, -4.8), h + Vector2(3.4, -2.6), h + Vector2(3.5, -1.6)], cp)
		_line(h + Vector2(-4.0, -0.9), h + Vector2(3.5, -1.8), _c("band", col, mono), 1.1)
		if not mono:
			_line(h + Vector2(-1.6, -5.2), h + Vector2(2.4, -5.0), cp.darkened(0.25), 0.6)
	elif hwarang:
		_circ(h + Vector2(-0.9, -0.8), 3.2, hc)
		_circ(h + Vector2(0.7, 0.3), 2.8, sk)
		_poly([h + Vector2(-2.2, -3.6), h + Vector2(2.4, -3.2), h + Vector2(2.9, -1.4), h + Vector2(-0.4, -1.6), h + Vector2(-1.0, 1.6), h + Vector2(-2.6, 1.6)], hc)
		if not mono:
			_line(h + Vector2(2.0, 1.9), h + Vector2(2.9, 1.8), _c("lip", col, mono), 0.8)
			_circ(h + Vector2(1.4, 1.1), 0.6, _c("blush", col, mono))
		# the two tall pheasant plumes of his cap
		for i in 2:
			var q := h + Vector2(-1.6 + i * 1.6, -3.6)
			var m := q + Vector2(-1.6 - hf * 0.3 + i * 1.0, -5.2)
			var e := m + Vector2(-3.6 - hf * 0.7 + i * 1.2 + sw * 2.0, -3.0 + absf(hf) * 0.1)
			_line(q, m, _c("plume", col, mono), 1.1)
			_line(m, e, _c("plume", col, mono), 0.9)
			if not mono:
				_line(q.lerp(m, 0.4), q.lerp(m, 0.6), _c("plume2", col, mono), 1.1)
				_line(m.lerp(e, 0.3), m.lerp(e, 0.6), _c("plume2", col, mono), 0.9)
		_poly([h + Vector2(-3.6, -2.2), h + Vector2(-2.8, -4.8), h + Vector2(0.4, -5.6), h + Vector2(2.2, -4.2), h + Vector2(2.9, -2.4)], _c("cap", col, mono))
		_line(h + Vector2(-3.7, -2.2), h + Vector2(3.0, -2.5), gd, 1.0)
		_circ(h + Vector2(2.1, -3.2), 0.8, _c("jade", col, mono))
		_circ(h + Vector2(-0.9, 2.0), 0.8, _c("jade", col, mono))
		if p.get("mask", false):
			# a carved dancer's mask: white, red-cheeked, forever smiling
			_poly([h + Vector2(0.2, -3.0), h + Vector2(3.4, -2.8), h + Vector2(4.4, -0.2), h + Vector2(3.6, 3.0), h + Vector2(1.6, 4.0), h + Vector2(0.0, 2.4)], _c("feather", col, mono))
			if not mono:
				_line(h + Vector2(1.5, -0.9), h + Vector2(3.2, -0.9), _c("eye", col, mono), 0.8)
				_circ(h + Vector2(1.5, 0.9), 0.8, _c("lip", col, mono))
				_line(h + Vector2(1.9, 2.1), h + Vector2(3.7, 1.5), _c("lip", col, mono), 0.8)
	elif nihang:
		# a full black beard, and the tall dark blue turban of his order,
		# steel quoits round it and a steel crest at the front
		_circ(h + Vector2(-0.8, -0.4), 3.0, hc)
		_circ(h + Vector2(0.9, 0.1), 2.7, sk)
		_poly_safe([h + Vector2(-1.6, 0.2), h + Vector2(0.2, 1.4), h + Vector2(3.4, 1.1), h + Vector2(3.7, 3.2), h + Vector2(1.8 - hf * 0.1, 5.8), h + Vector2(-0.6, 4.0)], hc)
		if not mono:
			_line(h + Vector2(2.2, 2.2), h + Vector2(3.2, 2.1), sk.darkened(0.35), 0.6)
			_line(h + Vector2(1.0, -1.0), h + Vector2(2.8, -0.9), hc, 0.7)
		var tb := _c("turban", col, mono)
		_poly_safe([h + Vector2(-4.4, -0.4), h + Vector2(-4.8, -3.4), h + Vector2(-3.2, -7.6), h + Vector2(-1.2, -11.6), h + Vector2(0.6, -11.6), h + Vector2(2.6, -7.4), h + Vector2(4.0, -3.4), h + Vector2(3.5, -1.5)], tb)
		if not mono:
			var t2 := _c("turban2", col, mono)
			_line(h + Vector2(-4.4, -1.6), h + Vector2(2.8, -4.2), t2, 0.7)
			_line(h + Vector2(-3.4, -5.6), h + Vector2(1.8, -8.6), t2, 0.6)
		var st := _c("steel", col, mono)
		_line(h + Vector2(-4.5, -4.2), h + Vector2(3.6, -4.8), st, 0.9)
		_line(h + Vector2(-3.4, -7.2), h + Vector2(2.6, -7.6), st, 0.9)
		if not mono:
			_line(h + Vector2(0.2, -4.6), h + Vector2(3.0, -4.8), _c("blade_hi", col, mono), 0.6)
		_line(h + Vector2(2.4, -2.6), h + Vector2(2.0, -6.6), st, 0.8)
		_line(h + Vector2(0.8, -5.6), h + Vector2(2.0, -6.6), st, 0.7)
		_line(h + Vector2(3.6, -5.9), h + Vector2(2.0, -6.6), st, 0.7)


## What the front hand holds (the Luchador needs nothing in his).
func _batch21_weapon(hand: Vector2, sw_d: Vector2, perp: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var echo := int(p.get("echo", 0))
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s: float in [-1.0, 1.0]:
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + sw_d.rotated(deg_to_rad(s * i * 20.0)) * (20.0 if falxman else 16.0), ec, 2.0)
	if sharktooth:
		_tooth_sword(hand, sw_d, perp, col, mono)
	elif falxman:
		_falx(hand, sw_d, perp, col, mono)
	elif hwarang:
		_ring_sword(hand, sw_d, perp, bool(p.get("star", false)), col, mono)
	elif nihang:
		_tulwar(hand, sw_d, perp, col, mono)


## The shark-tooth sword: a long paddle of dark wood, a row of teeth lashed
## down each edge.
func _tooth_sword(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	var b := hand + sw_d * 1.6
	for i in 7:
		var q := b + sw_d * (1.6 + i * 1.95)
		for s: float in [-1.0, 1.0]:
			_poly([q + perp * s * 0.8 - sw_d * 1.0, q + perp * s * 0.8 + sw_d * 1.0, q + perp * s * 2.9 + sw_d * 0.5], _c("tooth", col, mono))
	_line(b, b + sw_d * 15.4, _c("wood", col, mono), 2.1)
	if not mono:
		_line(b + sw_d, b + sw_d * 14.6, _c("wood2", col, mono), 0.6)
	_poly([b + sw_d * 14.8 - perp * 1.1, b + sw_d * 14.8 + perp * 1.1, b + sw_d * 18.0], _c("tooth", col, mono))
	_line(hand - sw_d * 3.4, b, _c("grip", col, mono), 1.8)
	_line(b - perp * 1.6, b + perp * 1.6, _c("fibre", col, mono), 1.2)
	_tip = _tp(b + sw_d * 18.0)


## The falx: a haft for two hands, and a blade as long again that bends
## forward like a beak, sharp on the inside.
func _falx(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	_line(hand - sw_d * 6.4, hand + sw_d * 4.0, _c("grip", col, mono), 1.8)
	if not mono:
		_line(hand + sw_d * 2.8, hand + sw_d * 4.0, _c("gold", col, mono), 2.2)
	var q := hand + sw_d * 4.0
	var an := -0.1
	var pts := [q]
	for i in 8:
		q += sw_d.rotated(an) * 2.5
		pts.append(q)
		an += 0.06 + i * 0.055
	for i in 8:
		_line(pts[i], pts[i + 1], _c("blade", col, mono), 2.5 - i * 0.2)
	if not mono:
		for i in range(0, 7):
			_line((pts[i] as Vector2) + perp * 0.7, (pts[i + 1] as Vector2) + perp * 0.6, _c("blade_hi", col, mono), 0.6)
	_circ(hand - sw_d * 6.6, 1.0, _c("gold", col, mono))
	_tip = _tp(q)


## The Hwarang's straight sword, a gold ring for a pommel. With "star" on the
## light of a star is in the blade.
func _ring_sword(hand: Vector2, sw_d: Vector2, perp: Vector2, star: bool, col: Color, mono: bool) -> void:
	var b := hand + sw_d * 1.8
	var e := b + sw_d * 16.0
	if star and not mono:
		_line(b, e + sw_d * 3.0, Color(0.7, 0.9, 1.0, 0.3 * col.a), 6.0)
		_line(b, e + sw_d * 2.0, Color(0.8, 0.95, 1.0, 0.5 * col.a), 3.6)
	_poly([b - perp * 0.9, e - perp * 0.8, e + sw_d * 2.4, e + perp * 0.8, b + perp * 0.9], _c("blade", col, mono))
	if not mono:
		_line(b + sw_d, e + sw_d, _c("blade_hi", col, mono), 0.9 if star else 0.6)
	_line(hand - sw_d * 2.2, b, _c("grip", col, mono), 1.7)
	_line(b - perp * 1.5, b + perp * 1.5, _c("gold", col, mono), 1.1)
	var r := hand - sw_d * 3.9
	for i in 8:
		_line(r + Vector2.from_angle(i * TAU / 8.0) * 1.6, r + Vector2.from_angle((i + 1) * TAU / 8.0) * 1.6, _c("gold", col, mono), 0.8)
	_tip = _tp(e + sw_d * 2.4)


## The tulwar: a deep curve of a blade, swept back, under a disc pommel.
func _tulwar(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	var q := hand + sw_d * 1.6
	var an := 0.16
	var pts := [q]
	for i in 8:
		q += sw_d.rotated(an) * 2.1
		pts.append(q)
		an -= 0.04 + i * 0.022
	for i in 8:
		_line(pts[i], pts[i + 1], _c("blade", col, mono), 1.9 if i < 5 else (2.2 if i < 7 else 1.3))
	if not mono:
		for i in 7:
			_line((pts[i] as Vector2) + perp * 0.5, (pts[i + 1] as Vector2) + perp * 0.5, _c("blade_hi", col, mono), 0.5)
	_line(hand - sw_d * 2.2, hand + sw_d * 1.6, _c("gold", col, mono), 1.5)
	_line(hand + sw_d * 1.5 - perp * 1.8, hand + sw_d * 1.5 + perp * 1.8, _c("gold", col, mono), 1.0)
	_line(hand - sw_d * 2.6 - perp * 1.6, hand - sw_d * 2.6 + perp * 1.6, _c("gold", col, mono), 1.1)
	_tip = _tp(q)


# ---- the Capoeirista, the Scribe, the Varangian Guard, the Tlingit warrior and the Praetorian Guard ----


## The Capoeirista's own stances, laid over the fist poses. "ginga" keeps her
## swaying; "arm2" is the angle of the other arm.
const CAPOEIRA_POSES := {
	"idle":        {"ginga": true},
	"ready":       {"ginga": true},
	"run":         {"arm": 40, "arm2": 150},
	"run2":        {"arm": 140, "arm2": 30},
	"windup":      {"lean": 26, "crouch": 6, "stance": 11, "arm": 150, "arm2": 20},
	"slash":       {"lean": -26, "crouch": 1, "stance": 3, "kick": 1.0, "kang": -24.0, "arm": 150, "arm2": -20, "hair": 4},
	"lowwind":     {"lean": 50, "crouch": 8, "stance": 11, "arm": 80, "arm2": 100, "kick": 0.0},
	"slash_up":    {"lean": -44, "crouch": 2, "stance": 3, "kick": 1.0, "kang": -46.0, "arm": 120, "arm2": 160, "hair": 5},
	"thrust_wind": {"lean": -8, "crouch": 3, "stance": 5, "arm": -20, "arm2": 160, "kick": 0.5, "kang": 30.0},
	"thrust":      {"lean": -30, "crouch": 1, "stance": 4, "kick": 1.0, "kang": -6.0, "arm": 160, "arm2": 10, "hair": 4},
	"dodge":       {"lean": -40, "crouch": 8, "stance": 13, "arm": 130, "arm2": -40, "hair": 6},
	"crit_ready":  {"lean": 0, "crouch": 0, "stance": 5, "arm": -70, "arm2": -110},
	"jump":        {"lean": -6, "stance": 6, "arm": -60, "arm2": -120, "kick": 0.0},
	"crouch_low":  {"lean": 34, "crouch": 9, "stance": 13, "arm": 70, "arm2": -30},
}


## The ginga, capoeira's rocking step, worked into pose p: one foot back and
## then the other, the arms crossing the face in turn.
func _ginga(p: Dictionary) -> Dictionary:
	var q := p.duplicate()
	var s := sin(t * 3.4)
	q["lean"] = float(p["lean"]) + 4.0 + s * 7.0
	q["crouch"] = float(p["crouch"]) + 2.0 - absf(s) * 2.0
	q["stance"] = 7.0 + s * 4.0
	q["ox"] = float(p.get("ox", 0.0)) + s * 2.4
	q["arm"] = lerpf(-40.0, 120.0, s * 0.5 + 0.5)
	q["arm2"] = lerpf(120.0, -40.0, s * 0.5 + 0.5)
	return q


## Where four of the five keep the rear hand (the Praetorian's is on his shield).
func _batch22_hand(hip: Vector2, sh: Vector2, hand: Vector2, sw_d: Vector2, arm_d: Vector2, fwd: Vector2, up: Vector2, p: Dictionary) -> Vector2:
	if capoeirista:
		return sh + fwd * 0.6 + Vector2.from_angle(deg_to_rad(float(p.get("arm2", 60.0)))) * 6.0
	if scribe and p.has("carry"):
		return hand - fwd * 2.4 + up * 0.4  # both hands under a load of tablets
	if scribe and p.get("write", false):
		return hand + Vector2(-0.6 + sin(t * 17.0) * 1.6, -1.6 + sin(t * 7.0) * 1.4)
	if scribe:
		return sh + fwd * 4.0 + up * 3.0 if p.get("open", false) else hip + fwd * 3.6 + up * 4.2
	if varangian and not p.get("noweapon", false):
		return hand - sw_d * 5.4  # both hands on the long haft
	if varangian:
		return sh + fwd * 3.0 - up * 2.6
	if p.get("box", false):
		return sh + fwd * 5.4 - up * 2.2  # the box held out before him
	return sh + fwd * 3.6 - up * 1.0 + arm_d * 0.8  # the Tlingit warrior's free hand, ready to grab


## What each of the five wears behind them.
func _batch22_back(hip: Vector2, sh: Vector2, head: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var sw := sin(t * 2.8) * 0.6
	if capoeirista:
		# the loose ends of her cord, and the back of a great cloud of curls
		for i in 2:
			var q := hip - fwd * 1.6 + up * 0.8
			var m := q + Vector2(-2.6 - cf * 0.8 - i * 1.2, 4.0 + i * 1.2 + sw)
			_line(q, m, _c("cord" if i == 0 else "cord2", col, mono), 1.2)
		var hc := _c("hair", col, mono)
		var c := head + Vector2(-2.6 - clampf(hf, -4.0, 8.0) * 0.25, -1.6)
		for i in 7:
			_circ(c + Vector2.from_angle(i * TAU / 7.0 + 0.3) * 2.8, 2.3, hc)
		_circ(c, 3.4, hc)
	elif scribe:
		# a satchel of reeds and spare clay, and her hair in a heavy chignon
		_circ(head + Vector2(-4.2 - hf * 0.1, 1.0), 2.9, _c("hair", col, mono))
		_line(head + Vector2(-5.4 - hf * 0.1, -0.8), head + Vector2(-3.4, 3.2), _c("gold", col, mono), 0.9)
		var b := hip - fwd * 3.4 + up * 1.6
		for i in 3:
			_line(b + fwd * (i * 0.8 - 0.8), b + fwd * (i * 0.8 - 1.4) + up * (4.4 - i % 2), _c("reed", col, mono), 0.7)
		_poly([b + fwd * 1.8 + up * 1.2, b - fwd * 1.8 + up * 1.2, b - fwd * 2.2 - up * 2.8, b + fwd * 1.6 - up * 2.8], _c("bag", col, mono))
	elif varangian:
		# a crimson cloak down to the knee, and the round shield slung on it
		var a0 := sh + up * 1.4
		var e0 := hip + Vector2(-7.4 - cf * 1.5, 6.4 + sw)
		_poly_safe([a0 + fwd * 1.8, a0 - fwd * 3.2, hip + Vector2(-5.6 - cf, -1.0), e0, hip + Vector2(0.2, 6.0)], _c("cloak", col, mono))
		if not mono:
			_line(e0, hip + Vector2(0.2, 6.0), _c("gold", col, mono), 0.9)
		var c := sh.lerp(hip, 0.46) - fwd * (4.2 + bw)
		_circ(c, 5.6, _c("iron", col, mono))
		if not mono:
			_circ(c, 4.8, _c("shield", col, mono))
			for i in 4:
				var a := i * TAU / 4.0 + 0.5
				_poly([c, c + Vector2.from_angle(a) * 4.8, c + Vector2.from_angle(a + 0.4) * 4.8, c + Vector2.from_angle(a + 0.78) * 4.8], _c("shield2", col, mono))
			_circ(c, 1.5, _c("iron", col, mono))
	elif tlingit:
		# long black hair under the helmet, loose on the air
		for i in 3:
			var q := head + Vector2(-2.4 - i * 0.5, 0.6)
			_line(q, q + Vector2(-1.6 - i * 0.7 - hf * 0.8 + sw * 0.5, 6.4 - i * 0.8), _c("hair", col, mono), 1.4)
	elif praetorian:
		# the purple cloak, pinned at the shoulder, gold at the hem
		var a0 := sh + up * 1.4
		var e0 := hip + Vector2(-8.0 - cf * 1.6, 7.4 + sw)
		_poly_safe([a0 + fwd * 2.0, a0 - fwd * 3.4, hip + Vector2(-5.6 - cf, -1.0), e0, hip + Vector2(0.0, 6.6)], _c("cloak", col, mono))
		if not mono:
			_line(e0 + Vector2(0.4, -0.6), hip + Vector2(0.0, 6.0), _c("gold", col, mono), 0.9)
			_line(a0 - fwd * 2.2, hip + Vector2(-5.4 - cf, 5.6), _c("cloak2", col, mono), 0.8)


## The clothes of the five, over the plain trunk and legs.
func _batch22_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 3.0) * 0.5
	var gd := _c("gold", col, mono)
	if capoeirista:
		# wide white trousers gathered at the ankle, a short white top with a
		# bare middle, and the plaited cord of her grade; bare feet
		for b in [[bk, bf, "pants2"], [fk, ff, "pants"]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			var ank := k.lerp(f, 0.72)
			_line(hip.lerp(k, 0.1), k, _c(b[2], col, mono), 4.2)
			_line(k, ank, _c(b[2], col, mono), 3.8)
			_line(ank, f, _c("skin" if b[2] == "pants" else "arm2", col, mono), 1.8)
		if not mono:
			_line(hip + Vector2(0.8, 1.4), fk + Vector2(0.9, -0.6), _c("pants2", col, mono), 0.6)
			# a green stripe down the leg
			_line(fk + Vector2(-0.8, 0.2), fk.lerp(ff, 0.66) + Vector2(-0.6, 0), _c("cord2", col, mono), 0.7)
		var m0 := sh.lerp(hip, 0.56)
		_poly_safe([m0 - fwd * (w1 - 0.5), m0 + fwd * (w1 - 0.5), hip + fwd * w0 + up * 1.4, hip - fwd * w0 + up * 1.4], _c("skin", col, mono))
		if not mono:
			_line(m0 - fwd * (w1 - 0.6), m0 + fwd * (w1 - 0.6), _c("cord2", col, mono), 0.7)
			_poly([sh + fwd * 0.4 + up * 0.4, sh + fwd * 2.4 + up * 0.4, sh + fwd * 1.6 - up * 1.6], _c("skin", col, mono))
		var c0 := hip - fwd * (w0 + 0.2) + up * 1.0
		var c1 := hip + fwd * (w0 + 0.2) + up * 1.0
		for i in 5:
			_line(c0.lerp(c1, i / 5.0), c0.lerp(c1, (i + 1) / 5.0), _c("cord" if i % 2 == 0 else "cord2", col, mono), 1.9)
		_line(hip + fwd * 1.2 + up * 0.8, hip + fwd * 1.8 + Vector2(sw - cf * 0.3, 4.4), _c("cord", col, mono), 1.1)
	elif scribe:
		# the fleece robe of Sumer: tier on tier of woollen tongues from the
		# breast to the ankle, one shoulder bare
		var bot := Vector2(sw * 0.5 - cf * 0.5, 8.0)
		for i in range(5, -1, -1):
			var top := sh.lerp(hip, i * 0.5) if i < 2 else hip + bot * ((i - 2) / 3.0)
			var wd: float = [w1 - 0.1, w0 + 0.3, w0 + 0.7, 3.9, 4.6, 5.2][i]
			for k in 6:
				var q := top + fwd * lerpf(-wd, wd, (k + 0.5) / 6.0)
				var h := wd * 0.21
				_poly([q - fwd * h, q + fwd * h, q + fwd * h * 0.9 + Vector2(0, 3.0), q + Vector2(0, 4.2), q - fwd * h * 0.9 + Vector2(0, 3.0)], _c("tunic" if i % 2 == 0 else "tunic2", col, mono))
		# bare shoulder and the robe's edge slanting over the breast
		_poly_safe([sh + fwd * 0.2 + up * 1.0, sh + fwd * (w1 - 0.2) + up * 0.8, sh + fwd * (w1 - 0.2) - up * 1.8], _c("skin", col, mono))
		_line(sh - fwd * 0.6 + up * 1.0, sh + fwd * (w1 - 0.1) - up * 2.2, _c("trim", col, mono), 1.1)
		_line(hip - fwd * (w0 + 0.2) + up * 1.2, hip + fwd * (w0 + 0.2) + up * 1.2, _c("sash", col, mono), 1.6)
		# strings of lapis and carnelian
		for i in 5:
			var f := i / 4.0
			_circ((sh - fwd * 1.6).lerp(sh + fwd * 2.8, f) + up * (0.8 - sin(f * PI) * 1.3), 0.75, _c("lapis" if i % 2 == 0 else "bead", col, mono))
			if not mono:
				_circ((sh - fwd * 1.4).lerp(sh + fwd * 2.6, f) - up * (0.6 + sin(f * PI) * 1.7), 0.5, gd)
	elif varangian:
		# a red tunic to the knee, and over it a long coat of gilded lamellae,
		# row on row; baggy blue trousers in high boots
		for b in [[bk, bf, "pants2"], [fk, ff, "pants"]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(hip, k, _c(b[2], col, mono), 4.0)
			_line(k.lerp(f, 0.3), f + Vector2(0, -1.2), _c("boots", col, mono), 3.2)
			_line(k.lerp(f, 0.26) - Vector2(1.6, 0), k.lerp(f, 0.26) + Vector2(1.6, 0), gd, 0.9)
		_poly_safe([hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, hip + fwd * 4.2 + Vector2(sw - cf * 0.2, 5.6), hip - fwd * 4.8 + Vector2(sw - cf * 0.6, 6.0)], _c("tunic", col, mono))
		_line(hip - fwd * 4.7 + Vector2(sw - cf * 0.6, 5.6), hip + fwd * 4.1 + Vector2(sw - cf * 0.2, 5.2), gd, 0.9)
		_poly_safe([sh - fwd * w1 + up * 1.0, sh + fwd * w1 + up * 0.8, hip + fwd * (w0 + 0.3), hip + fwd * (w0 + 0.9) + Vector2(0, 3.2), hip - fwd * (w0 + 1.0) + Vector2(-cf * 0.3, 3.4), hip - fwd * (w0 + 0.3)], _c("lamel", col, mono))
		if not mono:
			var dk := _c("lamel2", col, mono)
			for r in 5:
				var q := sh.lerp(hip, r * 0.3) - up * 0.4
				_line(q - fwd * (w1 - 0.2), q + fwd * (w1 - 0.2), dk, 0.7)
				for k in 4:
					var v := q + fwd * (-2.6 + k * 1.7 + (r % 2) * 0.8)
					_line(v, v - up * 1.6, dk, 0.5)
				_circ(q + fwd * (1.6 - (r % 2)) - up * 0.9, 0.4, _c("blade_hi", col, mono))
		_line(hip - fwd * (w0 + 0.5) + up * 1.2, hip + fwd * (w0 + 0.5) + up * 1.2, _c("belt", col, mono), 1.8)
		_circ(hip + fwd * 1.4 + up * 1.2, 1.1, gd)
		# the cloak's edge across the chest, and its ring pin
		_line(sh - fwd * (w1 - 0.4) + up * 1.2, sh + fwd * 1.8 + up * 1.2, _c("cloak", col, mono), 2.0)
		_circ(sh + fwd * 2.0 + up * 0.8, 1.2, gd)
	elif tlingit:
		# hide leggings and wooden greaves; a long fringed hide shirt; and over
		# it a cuirass of upright wooden slats bound with sinew, a painted band
		# across it
		for b in [[bk, bf, "pants2"], [fk, ff, "pants"]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(hip, k, _c(b[2], col, mono), 3.6)
			_line(k, f + Vector2(0, -1.6), _c(b[2], col, mono), 3.2)
			_line(k.lerp(f, 0.2) + Vector2(0.8, 0), k.lerp(f, 0.78) + Vector2(0.6, 0), _c("slat", col, mono), 2.2)
			if not mono:
				_line(k.lerp(f, 0.36) - Vector2(1.6, 0), k.lerp(f, 0.36) + Vector2(1.8, 0), _c("sinew", col, mono), 0.6)
		_poly_safe([hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, hip + fwd * 3.9 + Vector2(sw - cf * 0.2, 4.8), hip - fwd * 4.3 + Vector2(sw - cf * 0.6, 5.2)], _c("hide", col, mono))
		for i in 6:
			var q := (hip - fwd * 4.0 + Vector2(sw - cf * 0.6, 4.8)).lerp(hip + fwd * 3.7 + Vector2(sw - cf * 0.2, 4.4), i / 5.0)
			_line(q, q + Vector2(-0.2, 1.9), _c("hide2", col, mono), 0.7)
		var A := sh - fwd * (w1 + 0.5) + up * 1.0
		var B := sh + fwd * (w1 + 0.5) + up * 1.0
		var C := hip + fwd * (w0 + 1.1) - up * 1.4
		var D := hip - fwd * (w0 + 1.1) - up * 1.4
		_poly([A, B, C, D], _c("slat", col, mono))
		if not mono:
			for i in range(1, 6):
				_line(A.lerp(B, i / 6.0), D.lerp(C, i / 6.0), _c("slat2", col, mono), 0.6)
			_poly([A.lerp(D, 0.3), B.lerp(C, 0.3), B.lerp(C, 0.62), A.lerp(D, 0.62)], _c("black", col, mono))
			# an ovoid eye on the band, between two red strokes
			var e := A.lerp(D, 0.46).lerp(B.lerp(C, 0.46), 0.56)
			_line(e - fwd * 1.0, e + fwd * 1.0, _c("copper", col, mono), 1.9)
			_circ(e, 0.6, _c("black", col, mono))
			for s: float in [-1.0, 1.0]:
				_line(e + fwd * s * 2.7 + up * 0.9, e + fwd * s * 2.7 - up * 0.9, _c("red", col, mono), 0.9)
			for u: float in [0.16, 0.82]:
				_line(A.lerp(D, u), B.lerp(C, u), _c("sinew", col, mono), 0.8)
	elif praetorian:
		# a cuirass of bronze beaten to the shape of a better chest than his,
		# an officer's knotted sash, white leather strips edged in gold
		for b in [[bk, bf, "plate2"], [fk, ff, "plate"]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(k.lerp(f, 0.1), f + Vector2(0, -2.0), _c(b[2], col, mono), 2.8)
			_circ(k + Vector2(0.4, 0.2), 1.4, gd)
			_line(f + Vector2(-1.4, -1.0), f + Vector2(1.8, -1.0), _c("strap", col, mono), 0.9)
		_poly_safe([hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, hip + fwd * 3.9 + Vector2(sw - cf * 0.2, 4.8), hip - fwd * 4.3 + Vector2(sw - cf * 0.6, 5.2)], _c("tunic", col, mono))
		for i in 6:
			var q := hip + fwd * lerpf(-w0 - 0.2, w0 + 0.2, i / 5.0) + up * 0.4
			var e := q + Vector2((i - 2.5) * 0.35 - cf * 0.2, 3.9)
			_line(q, e, _c("strip", col, mono), 1.3)
			if not mono:
				_line(e, e + Vector2(0, 0.7), gd, 1.3)
		_poly_safe([sh - fwd * (w1 + 0.1) + up * 1.0, sh + fwd * (w1 + 0.1) + up * 1.0, sh.lerp(hip, 0.4) + fwd * (w1 + 0.4), hip + fwd * (w0 + 0.2) + up * 0.4, hip + fwd * 0.6 - up * 0.8, hip - fwd * (w0 + 0.2) + up * 0.4, sh.lerp(hip, 0.4) - fwd * (w1 + 0.1)], _c("plate", col, mono))
		if not mono:
			var dk := _c("plate2", col, mono)
			var c := sh.lerp(hip, 0.4)
			_line(c - fwd * 1.8, c + fwd * 0.5 - up * 0.3, dk, 0.7)
			_line(c + fwd * 0.9 - up * 0.3, c + fwd * 2.8, dk, 0.7)
			_line(sh.lerp(hip, 0.12) + fwd * 0.7, hip + fwd * 0.7 + up * 1.6, dk, 0.5)
			_line(sh.lerp(hip, 0.2) + fwd * 1.6, sh.lerp(hip, 0.28) + fwd * 2.6, _c("blade_hi", col, mono), 0.7)
			_line(sh.lerp(hip, 0.62) + fwd * 1.2, sh.lerp(hip, 0.62) + fwd * 2.4, dk, 0.5)
		_line(hip - fwd * (w0 + 0.1) + up * 2.2, hip + fwd * (w0 + 0.1) + up * 2.2, _c("sash", col, mono), 1.4)
		_line(hip + fwd * 1.2 + up * 2.0, hip + fwd * 1.6 - up * 0.8, _c("sash", col, mono), 0.9)
		_line(sh - fwd * (w1 - 0.6) + up * 1.2, sh + fwd * 1.6 + up * 1.3, _c("cloak", col, mono), 1.8)
		_circ(sh + fwd * 1.8 + up * 1.0, 1.1, gd)


## The rear hand of each of the five, and what it holds.
func _batch22_off(bh: Vector2, fwd: Vector2, up: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if capoeirista:
		_circ(bh, 1.5, _c("arm2", col, mono))
		return
	if praetorian:
		# a long oval shield: purple, a gold rim, and the scorpion of the Guard
		var c := bh + Vector2(0.6, 0.6)
		var rim := []
		var face := []
		for i in 18:
			var v := Vector2.from_angle(i * TAU / 18.0)
			rim.append(c + fwd * v.x * 4.7 + up * v.y * 8.4)
			face.append(c + fwd * v.x * 4.0 + up * v.y * 7.6)
		var g := _c("gold", col, mono)
		_poly(rim, g)
		if mono:
			return
		_poly(face, _c("shield", col, mono))
		# claws up, body down the middle, the tail curling over
		_line(c + up * 2.4, c - up * 2.0, g, 1.6)
		for s: float in [-1.0, 1.0]:
			_line(c + up * 2.4, c + up * 4.0 + fwd * s * 1.8, g, 0.8)
			_line(c + up * 4.0 + fwd * s * 1.8, c + up * 5.4 + fwd * s * 0.9, g, 0.9)
			_line(c + up * 0.8, c + up * 0.2 + fwd * s * 2.4, g, 0.6)
			_line(c - up * 0.8, c - up * 1.6 + fwd * s * 2.3, g, 0.6)
		_line(c - up * 2.0, c - up * 4.2 + fwd * 1.0, g, 1.0)
		_line(c - up * 4.2 + fwd * 1.0, c - up * 5.4 - fwd * 0.6, g, 0.9)
		_line(c - up * 5.4 - fwd * 0.6, c - up * 4.2 - fwd * 1.6, g, 0.8)
		return
	_circ(bh, 1.3 + bulk * 0.2, _c("skin", col, mono))
	if scribe and not p.has("carry"):
		# the reed stylus
		_line(bh - Vector2(1.6, 2.0), bh + Vector2(2.0, 2.4), _c("reed", col, mono), 0.9)
	elif tlingit and p.get("box", false):
		# a bentwood box with a painted face on its side
		var c := bh + Vector2(2.2, -1.0)
		_poly([c + Vector2(-3.4, -2.8), c + Vector2(3.4, -2.8), c + Vector2(3.0, 3.0), c + Vector2(-3.0, 3.0)], _c("slat", col, mono))
		_line(c + Vector2(-3.8, -3.0), c + Vector2(3.8, -3.0), _c("slat2", col, mono), 1.1)
		if not mono:
			for s: float in [-1.0, 1.0]:
				_circ(c + Vector2(s * 1.5, -0.4), 1.0, _c("black", col, mono))
				_circ(c + Vector2(s * 1.5, -0.4), 0.4, _c("tooth", col, mono))
			_line(c + Vector2(-1.8, 1.6), c + Vector2(1.8, 1.6), _c("red", col, mono), 0.9)


func _batch22_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	var gd := _c("gold", col, mono)
	if capoeirista:
		_line(sh.lerp(hand, 0.78), sh.lerp(hand, 0.9), _c("cord", col, mono), 2.5)
		_circ(hand, 1.5, _c("skin", col, mono))
	elif scribe:
		_line(sh.lerp(hand, 0.3), sh.lerp(hand, 0.4), gd, 2.4)
		_line(sh.lerp(hand, 0.74), sh.lerp(hand, 0.88), _c("lapis", col, mono), 2.4)
	elif varangian:
		_line(sh, sh.lerp(hand, 0.44), _c("lamel", col, mono), 3.6)
		if not mono:
			_line(sh.lerp(hand, 0.22) - Vector2(1.4, 0), sh.lerp(hand, 0.22) + Vector2(1.4, 0), _c("lamel2", col, mono), 0.6)
		_line(sh.lerp(hand, 0.66), sh.lerp(hand, 0.9), gd, 2.7)
	elif tlingit:
		_line(sh, sh.lerp(hand, 0.6), _c("hide", col, mono), 3.2)
		_line(sh.lerp(hand, 0.62), sh.lerp(hand, 0.9), _c("slat", col, mono), 2.8)
		if not mono:
			_line(sh.lerp(hand, 0.72), sh.lerp(hand, 0.78), _c("sinew", col, mono), 2.8)
	elif praetorian:
		_line(sh, sh.lerp(hand, 0.34), _c("strip", col, mono), 3.2)
		_circ(sh + Vector2(0.2, -0.4), 1.9, _c("plate", col, mono))
		_line(sh.lerp(hand, 0.7), sh.lerp(hand, 0.9), _c("plate", col, mono), 2.5)


## The five heads.
func _batch22_head(h: Vector2, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	var sk := _c("skin", col, mono)
	var gd := _c("gold", col, mono)
	var sw := sin(t * 2.6) * 0.3
	if capoeirista:
		# a yellow and green headband holding back as much of it as it can
		_circ(h + Vector2(-0.6, -0.8), 3.4, hc)
		_circ(h + Vector2(0.8, 0.3), 2.7, sk)
		for i in 4:
			_circ(h + Vector2(-2.4 + i * 1.5, -3.6 + absf(i - 1.6) * 0.4), 1.7, hc)
		_line(h + Vector2(-3.4, -1.2), h + Vector2(3.0, -2.2), _c("band", col, mono), 1.4)
		if not mono:
			_line(h + Vector2(-3.4, -0.7), h + Vector2(3.0, -1.7), _c("cord2", col, mono), 0.6)
			_line(h + Vector2(1.5, 1.8), h + Vector2(2.9, 1.5), _c("tooth", col, mono), 0.8)  # grinning already
			_circ(h + Vector2(-0.8, 2.0), 0.9, gd)
	elif scribe:
		# black hair parted at the brow, a wreath of gold leaves and, above
		# it, a comb of gold flowers
		_circ(h + Vector2(-0.9, -0.8), 3.4, hc)
		_circ(h + Vector2(0.8, 0.3), 2.7, sk)
		_poly([h + Vector2(-3.6, -2.4), h + Vector2(1.6, -4.0), h + Vector2(3.2, -2.0), h + Vector2(-0.4, -1.4), h + Vector2(-0.9, 2.8), h + Vector2(-3.2, 2.6)], hc)
		for i in 3:
			var q := h + Vector2(-2.4 + i * 0.8, -3.8)
			var e := q + Vector2(-2.6 + i * 1.5 + sw * 0.5, -3.8 - (i % 2) * 0.8)
			_line(q, e, gd, 0.7)
			_circ(e, 1.2, gd)
			if not mono:
				_circ(e, 0.5, _c("lapis", col, mono))
		_line(h + Vector2(-3.8, -1.8), h + Vector2(3.2, -2.8), _c("lapis", col, mono), 1.0)
		for i in 5:
			var q := h + Vector2(-3.0 + i * 1.45, -1.9 - i * 0.2)
			_poly([q + Vector2(-0.7, 0), q + Vector2(0.7, 0), q + Vector2(0.1, 1.8 + sw)], gd)
		_circ(h + Vector2(-0.8, 2.6), 1.1, gd)
		if not mono:
			_line(h + Vector2(0.9, -0.5), h + Vector2(3.0, -0.6), _c("eye", col, mono), 0.7)
			_line(h + Vector2(1.8, 2.0), h + Vector2(2.9, 1.9), _c("bead", col, mono), 0.7)
	elif varangian:
		# a tall pointed helm with a nose guard and a curtain of mail, and a
		# yellow beard in two plaits
		_circ(h + Vector2(0.6, 0.3), 2.9, sk)
		_poly_safe([h + Vector2(-3.8, -0.8), h + Vector2(-0.8, -0.8), h + Vector2(-0.6, 3.2), h + Vector2(-1.6, 4.6), h + Vector2(-4.8 - hf * 0.1, 4.4)], _c("mail", col, mono))
		if not mono:
			for i in 3:
				_line(h + Vector2(-3.9, 0.6 + i * 1.3), h + Vector2(-0.9, 0.6 + i * 1.3), _c("iron2", col, mono), 0.5)
		_poly_safe([h + Vector2(-0.6, 1.2), h + Vector2(1.6, 1.4), h + Vector2(3.6, 1.0), h + Vector2(3.6, 3.2), h + Vector2(2.4, 4.4), h + Vector2(0.2, 4.2)], hc)
		for i in 2:
			var q := h + Vector2(1.1 + i * 1.5, 3.8)
			_line(q, q + Vector2(-0.4 - hf * 0.15 + sw, 3.4 - i * 0.6), hc, 1.5)
			_circ(q + Vector2(-0.4 - hf * 0.15 + sw, 3.2 - i * 0.6), 0.8, gd)
		_poly([h + Vector2(-4.0, -0.9), h + Vector2(-3.5, -3.6), h + Vector2(-1.2, -6.2), h + Vector2(0.1, -8.6), h + Vector2(1.4, -6.0), h + Vector2(3.2, -3.6), h + Vector2(3.6, -1.5)], _c("helm", col, mono))
		_line(h + Vector2(-4.0, -1.0), h + Vector2(3.7, -1.6), gd, 1.3)
		_line(h + Vector2(3.2, -1.6), h + Vector2(3.5, 1.1), _c("helm", col, mono), 1.1)
		_line(h + Vector2(-0.2, -1.6), h + Vector2(0.1, -8.2), gd, 0.9)
		_circ(h + Vector2(0.1, -8.8), 0.8, gd)
		if not mono:
			_line(h + Vector2(1.2, -2.6), h + Vector2(0.9, -5.4), _c("blade_hi", col, mono), 0.6)
	elif tlingit:
		# a thick wooden collar bent round him up to the eyes, and over it the
		# war helmet: a raven, black and red, copper-browed, its beak over his
		# own face; his eyes look out of the gap between the two
		_circ(h + Vector2(0.2, 0.0), 3.0, sk)
		_poly([h + Vector2(-4.0, 0.9), h + Vector2(3.9, 0.7), h + Vector2(3.7, 4.2), h + Vector2(-3.8, 4.4)], _c("slat", col, mono))
		_line(h + Vector2(-4.0, 1.0), h + Vector2(3.9, 0.8), _c("slat2", col, mono), 0.9)
		if not mono:
			_line(h + Vector2(-3.6, 2.8), h + Vector2(3.6, 2.6), _c("red", col, mono), 1.0)
			for i in 3:
				_circ(h + Vector2(-2.2 + i * 2.2, 2.7), 0.5, _c("black", col, mono))
		var bk := _c("black", col, mono)
		for i in 3:
			# ermine and hair set along the crown
			var q := h + Vector2(-3.4 + i * 1.0, -5.2 - i * 0.8)
			_line(q, q + Vector2(-2.8 - hf * 0.4 + sw, -0.8 + i * 0.2), _c("tooth" if i == 1 else "hair", col, mono), 1.1)
		_poly_safe([h + Vector2(-4.2, -0.6), h + Vector2(-4.4, -3.6), h + Vector2(-2.6, -6.4), h + Vector2(0.6, -7.2), h + Vector2(3.2, -6.0), h + Vector2(3.8, -3.8), h + Vector2(3.6, -1.4)], bk)
		# the beak: long, straight, hooked a little at the end
		_poly_safe([h + Vector2(2.4, -6.0), h + Vector2(6.0, -5.4), h + Vector2(9.4, -3.6), h + Vector2(9.8, -2.2), h + Vector2(8.6, -2.8), h + Vector2(3.2, -2.6)], bk)
		_poly([h + Vector2(3.2, -2.6), h + Vector2(8.0, -2.6), h + Vector2(3.4, -1.4)], _c("red", col, mono))
		if not mono:
			_line(h + Vector2(3.6, -5.2), h + Vector2(8.6, -3.8), _c("copper", col, mono), 0.6)
			_line(h + Vector2(-0.4, -5.6), h + Vector2(2.8, -5.5), _c("copper", col, mono), 1.1)
			_circ(h + Vector2(1.4, -4.0), 1.5, _c("tooth", col, mono))
			_circ(h + Vector2(1.7, -4.0), 0.8, bk)
			_line(h + Vector2(-3.4, -2.6), h + Vector2(-1.2, -2.4), _c("red", col, mono), 1.1)
			_line(h + Vector2(-3.0, -4.4), h + Vector2(-1.4, -4.6), _c("red", col, mono), 0.8)
	elif praetorian:
		# an open-faced Attic helmet, its brow plate embossed, and a tall
		# crest from front to back
		_circ(h + Vector2(0.6, 0.2), 2.9, sk)
		var top := h + Vector2(-0.6, -2.6)
		var cr := [h + Vector2(-4.0, -1.0), h + Vector2(-7.0 - hf * 0.4, 3.6 + sw), h + Vector2(-7.4 - hf * 0.3, 0.4)]
		for i in 8:
			var a := deg_to_rad(-172.0 + i * 18.0)
			cr.append(top + Vector2(cos(a) * 5.4, sin(a) * 6.4))
		cr.append(h + Vector2(2.4, -4.0))
		_poly_safe(cr, _c("crest", col, mono))
		if not mono:
			for i in 6:
				var a := deg_to_rad(-168.0 + i * 20.0)
				_line(top + Vector2(cos(a) * 3.6, sin(a) * 4.2), top + Vector2(cos(a) * 5.0, sin(a) * 6.0), _c("crest2", col, mono), 0.7)
		var hm := _c("plate", col, mono)
		_poly([h + Vector2(-3.8, 0.2), h + Vector2(-3.7, -3.0), h + Vector2(-1.6, -5.0), h + Vector2(1.6, -4.8), h + Vector2(3.5, -2.8), h + Vector2(3.6, -1.4), h + Vector2(-0.6, -1.2)], hm)
		_poly([h + Vector2(-3.8, -0.4), h + Vector2(-5.4, 2.4), h + Vector2(-2.6, 2.2), h + Vector2(-2.2, -0.6)], hm)
		_poly([h + Vector2(-1.4, -1.2), h + Vector2(0.8, -1.2), h + Vector2(0.6, 1.2), h + Vector2(1.4, 2.8), h + Vector2(-0.4, 3.4)], hm)
		_line(h + Vector2(-0.6, -1.6), h + Vector2(4.0, -2.2), gd, 1.2)
		if not mono:
			_line(h + Vector2(-2.6, -3.4), h + Vector2(0.4, -4.4), _c("blade_hi", col, mono), 0.6)
			_circ(h + Vector2(0.0, -0.4), 0.5, gd)
			_line(h + Vector2(1.9, 2.0), h + Vector2(3.0, 1.9), sk.darkened(0.35), 0.6)


## What the front hand holds (the Capoeirista needs nothing in hers).
func _batch22_weapon(hand: Vector2, sw_d: Vector2, perp: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var echo := int(p.get("echo", 0))
	if scribe:
		_clay_tablet(hand, p, col, mono)
	elif varangian:
		_dane_axe(hand, sw_d, perp, col, mono, echo)
	elif tlingit:
		_twin_dagger(hand, -sw_d if p.get("flip", false) else sw_d, perp, col, mono, echo)
	elif praetorian:
		_lancea(hand, sw_d, perp, col, mono)


## The scribe's clay tablet, ruled and covered in wedges; they light up when
## it is "open". With "carry" (a number) she has that many stacked up instead.
func _clay_tablet(hand: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var cl := _c("clay", col, mono)
	var dk := _c("clay2", col, mono)
	if p.has("carry"):
		var n := int(p["carry"])
		for i in n:
			var q := hand + Vector2(0.4 + sin(i * 2.3) * 0.8 + sin(t * 5.0 + i * 0.5) * i * 0.1, -0.6 - i * 2.5)
			_poly([q + Vector2(-4.0, -1.1), q + Vector2(4.0, -1.1), q + Vector2(4.2, 1.1), q + Vector2(-4.2, 1.1)], cl if i % 2 == 0 else dk)
			if not mono:
				_line(q + Vector2(-3.8, 1.0), q + Vector2(3.8, 1.0), _c("mark", col, mono), 0.5)
		_tip = _tp(hand + Vector2(0, -n * 2.5))
		return
	var open := bool(p.get("open", false))
	var c := hand + Vector2(2.4, 0.6)
	if open and not mono:
		var g0 := _c("glow", col, mono)
		draw_circle(_tp(c), 7.6, Color(g0.r, g0.g, g0.b, (0.24 + sin(t * 9.0) * 0.05) * col.a))
	_poly([c + Vector2(-3.6, -3.4), c + Vector2(-2.6, -4.4), c + Vector2(2.8, -4.4), c + Vector2(3.6, -3.4), c + Vector2(3.6, 3.6), c + Vector2(2.6, 4.4), c + Vector2(-2.8, 4.4), c + Vector2(-3.6, 3.4)], cl)
	if not mono:
		_line(c + Vector2(-3.2, 3.9), c + Vector2(3.0, 3.9), dk, 0.9)
		var mk := _c("glow" if open else "mark", col, mono)
		for r in 4:
			for k in 3:
				var q := c + Vector2(-2.4 + k * 1.9 + (r % 2) * 0.4, -3.0 + r * 1.8)
				if (r * 3 + k) % 4 == 0:
					_line(q + Vector2(0, -0.2), q + Vector2(0, 1.0), mk, 0.7)
				else:
					_line(q, q + Vector2(1.2, 0.3), mk, 0.7)
	_tip = _tp(c + Vector2(1.0, -4.4))


## The Varangian's axe: a haft as long as he is to the shoulder, and a thin
## broad blade on it like a crescent moon.
func _dane_axe(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s: float in [-1.0, 1.0]:
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + sw_d.rotated(deg_to_rad(s * i * 18.0)) * 17.0, ec, 2.2)
	var b := hand - sw_d * 9.0
	_line(b, hand + sw_d * 16.0, _c("grip", col, mono), 1.5)
	_line(b, b + sw_d * 1.6, _c("iron", col, mono), 1.9)
	if not mono:
		_line(hand + sw_d * 3.0, hand + sw_d * 4.4, _c("gold", col, mono), 1.7)
	var c := hand + sw_d * 13.6
	_poly_safe([c - sw_d * 1.4, c - sw_d * 1.2 + perp * 2.6, c - sw_d * 5.2 + perp * 6.6, c - sw_d * 2.2 + perp * 7.8, c + sw_d * 1.6 + perp * 7.8, c + sw_d * 5.0 + perp * 6.2, c + sw_d * 1.4 + perp * 2.4, c + sw_d * 1.4], _c("blade", col, mono))
	if not mono:
		_line(c - sw_d * 4.4 + perp * 6.8, c - sw_d * 1.0 + perp * 7.7, _c("blade_hi", col, mono), 0.8)
		_line(c - sw_d * 1.0 + perp * 7.7, c + sw_d * 4.2 + perp * 6.4, _c("blade_hi", col, mono), 0.8)
		_line(c + perp * 2.4, c + perp * 5.0, _c("gold", col, mono), 0.7)
	_poly([c - sw_d * 1.4, c + sw_d * 1.4, c + sw_d * 1.0 - perp * 1.8, c - sw_d * 1.0 - perp * 1.8], _c("iron", col, mono))
	_tip = _tp(c + perp * 7.6)


## The Tlingit fighting dagger, a blade at both ends: the long one along d,
## the short one out of the other side of the fist.
func _twin_dagger(hand: Vector2, d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ec: Color = pal["blade"]
			ec.a = col.a * 0.4 / i
			_line(hand, hand + d.rotated(deg_to_rad(-i * 20.0)) * 12.0, ec, 2.0)
	var b := hand + d * 1.8
	_poly([b - perp * 1.0, b + d * 3.0 - perp * 1.7, b + d * 12.0, b + d * 3.0 + perp * 1.7, b + perp * 1.0], _c("blade", col, mono))
	var s := hand - d * 1.8
	_poly([s - perp * 0.9, s - d * 2.4 - perp * 1.5, s - d * 6.4, s - d * 2.4 + perp * 1.5, s + perp * 0.9], _c("blade", col, mono))
	if not mono:
		_line(b + d, b + d * 10.0, _c("blade_hi", col, mono), 0.6)
		_line(s - d, s - d * 5.0, _c("blade_hi", col, mono), 0.5)
	_line(hand - d * 1.9, hand + d * 1.9, _c("grip", col, mono), 1.8)
	_line(b - perp * 1.3, b + perp * 1.3, _c("copper", col, mono), 0.9)
	_tip = _tp(b + d * 12.0)


## The Praetorian's lancea: a light spear with a leaf-shaped head and a purple
## ribbon under it.
func _lancea(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool) -> void:
	var h := hand + sw_d * 15.0
	_line(hand - sw_d * 12.0, h, _c("grip", col, mono), 1.3)
	_line(hand - sw_d * 12.0, hand - sw_d * 10.0, _c("plate", col, mono), 1.7)
	var q := h - sw_d * 1.6
	_line(q, q - sw_d * 3.0 + Vector2(-0.8, 1.8 + sin(t * 5.0) * 0.5), _c("crest", col, mono), 1.1)
	_line(h - sw_d * 1.4, h, _c("gold", col, mono), 2.0)
	_poly([h - perp * 0.7, h + sw_d * 2.6 - perp * 1.9, h + sw_d * 8.0, h + sw_d * 2.6 + perp * 1.9, h + perp * 0.7], _c("blade", col, mono))
	if not mono:
		_line(h + sw_d * 0.6, h + sw_d * 6.6, _c("blade_hi", col, mono), 0.6)
	_tip = _tp(h + sw_d * 8.0)

# ---- the Wood Elf, the Sea Elf corsair, the Low-Elf and the Dark Elf ----


## Behind the body: the Wood Elf's quiver and cape, the corsair's coat tails
## and long hair, the Low-Elf's cell pack, the Dark Elf's ragged cape and hair.
func _batch23_back(hip: Vector2, sh: Vector2, head: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var sw := sin(t * 2.6) * 0.6
	var hc := _c("hair", col, mono)
	if woodelf:
		var q0 := hip - fwd * 2.6 + up * 1.2
		var q1 := sh - fwd * 4.4 + up * 1.8
		for i in 3:
			var f := q1 + fwd * (i * 1.1 - 1.2)
			_line(f, f + up * (3.2 - (i % 2) * 0.8) - fwd * 0.8, _c("fletch", col, mono), 1.1)
		_line(q0, q1, _c("belt", col, mono), 2.8)
		_line(q1 - fwd * 1.4 - up * 0.8, q1 + fwd * 1.4 - up * 0.8, _c("gold", col, mono), 0.8)
		# a short leaf-green cape, cut to a point
		_poly_safe([sh + fwd * 1.0 + up * 1.4, sh - fwd * 3.2 + up * 0.8, hip + Vector2(-6.0 - cf, 0.4 + sw), hip + Vector2(-3.0 - cf * 0.6, 3.8 + sw), hip - fwd * 1.0 + up * 1.0], _c("cloak", col, mono))
	elif seaelf:
		# long aquamarine hair, loose on the sea wind
		var h0 := head + Vector2(-1.0, -1.8)
		_poly_safe([h0 + Vector2(-0.4, -1.4), head + Vector2(-4.4 - hf * 0.4, 2.4), head + Vector2(-8.4 - hf * 0.9, 7.6 + sw), head + Vector2(-5.6 - hf * 0.8, 11.0 - sw),
			head + Vector2(-2.2 - hf * 0.3, 7.6), head + Vector2(0.4, 2.0)], hc)
		if not mono:
			_line(head + Vector2(-3.0, 0.6), head + Vector2(-6.2 - hf * 0.8, 8.2 + sw), _c("hair2", col, mono), 0.8)
		# the tails of a captain's coat, lined in coral
		var e0 := hip + Vector2(-7.8 - cf * 1.4, 7.4 + sw)
		_poly_safe([hip + fwd * 0.6 + up * 2.0, hip - fwd * 3.2 + up * 2.0, e0, hip + Vector2(-2.0 - cf * 0.6, 8.0)], _c("coat2", col, mono))
		_poly_safe([hip - fwd * 1.8 + up * 2.0, hip - fwd * 3.4 + up * 2.0, e0, e0 + Vector2(2.6, 0.4)], _c("coat", col, mono))
		if not mono:
			_line(e0, hip + Vector2(-2.0 - cf * 0.6, 8.0), _c("gold", col, mono), 0.7)
	elif lowelf:
		# a pale ponytail tied high, and a pack of spare cells
		var k0 := head + Vector2(-2.6, -2.8)
		_line(k0, k0 + Vector2(-3.6 - hf * 0.5, 1.4 + sw), hc, 2.4)
		_line(k0 + Vector2(-3.6 - hf * 0.5, 1.4 + sw), k0 + Vector2(-5.2 - hf * 0.8, 5.6 + sw), hc, 1.8)
		var c := sh.lerp(hip, 0.45) - fwd * (3.8 + bw)
		_poly([c - fwd * 1.9 + up * 3.2, c + fwd * 1.9 + up * 3.4, c + fwd * 1.9 - up * 3.2, c - fwd * 1.9 - up * 2.8], _c("iron", col, mono))
		for i in 2:
			var q := c - fwd * 0.5 + up * (1.6 - i * 3.0)
			_line(q - fwd * 1.5, q + fwd * 1.3, _c("brass", col, mono), 2.2)
			if not mono:
				var g := _c("glow", col, mono)
				_line(q - fwd * 0.9, q + fwd * 0.7, Color(g.r, g.g, g.b, (0.7 + 0.3 * sin(t * 4.0 + i * 2.0)) * col.a), 1.1)
	elif darkelf:
		# a cape torn into long points, wine red inside
		var a0 := sh + up * 1.6
		var b := hip + Vector2(-7.0 - cf * 1.5, 0.0)
		_poly_safe([a0 + fwd * 1.0, a0 - fwd * 3.4, hip + Vector2(-5.4 - cf, -2.0), b + Vector2(-1.6, 9.0 + sw), b + Vector2(1.0, 5.4), b + Vector2(2.4, 10.0 - sw),
			b + Vector2(4.2, 5.6), b + Vector2(5.8, 9.0 + sw), hip + fwd * 0.4], _c("cloak", col, mono))
		if not mono:
			_line(a0 - fwd * 1.8, b + Vector2(2.0, 7.6 - sw), _c("cloak2", col, mono), 1.2)
			_line(a0 - fwd * 0.4, b + Vector2(5.4, 6.6 + sw), _c("cloak2", col, mono), 1.0)
		# white hair, dead straight, down past the waist
		_poly_safe([head + Vector2(-0.6, -3.0), head + Vector2(-3.8, -0.4), head + Vector2(-5.6 - hf * 0.6, 8.0 + sw), head + Vector2(-6.6 - hf * 0.9, 13.6 + sw),
			head + Vector2(-3.0 - hf * 0.5, 10.4), head + Vector2(-0.4, 2.4)], hc)
		if not mono:
			_line(head + Vector2(-2.6, 0.4), head + Vector2(-5.0 - hf * 0.7, 10.8 + sw), _c("hair2", col, mono), 0.7)


## The clothes of the four elves, over the plain trunk and legs.
func _batch23_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 3.0) * 0.4
	var gd := _c("gold", col, mono)
	var bt := _c("boots", col, mono)
	# boots: up to the knee, the Wood Elf's only to the calf
	for b in [[bk, bf], [fk, ff]]:
		var k: Vector2 = b[0]
		var f: Vector2 = b[1]
		_line(k.lerp(f, 0.5 if woodelf else 0.25), f + Vector2(0, -1.6), bt, 3.2)
		if seaelf or woodelf:
			var cu := k.lerp(f, 0.4 if woodelf else 0.15)
			_line(cu + Vector2(-1.6, 0), cu + Vector2(1.8, 0), _c("cuff", col, mono), 1.3)
		elif darkelf:
			_poly([k + Vector2(-1.5, 0.8), k + Vector2(1.7, 0.8), k + Vector2(1.0, -2.6)], _c("plate", col, mono))
		elif lowelf:
			_circ(k + Vector2(0.4, 0), 1.5, _c("brass", col, mono))
	if woodelf:
		# a jerkin laced in gold, its hem a row of leaves
		for i in 4:
			var q := (hip - fwd * (w0 + 0.2)).lerp(hip + fwd * (w0 + 0.3), (i + 0.5) / 4.0) + up * 0.8
			_poly([q - fwd * 1.1, q + fwd * 1.1, q + Vector2((i - 1.7) * 0.7 - cf * 0.15, 5.2 + (i % 2) * 0.8 + sw * 0.5)], _c("leaf" if i % 2 == 0 else "leaf2", col, mono))
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * w0 + up * 1.2, _c("belt", col, mono), 1.3)
		_circ(hip + fwd * (w0 - 1.0) + up * 1.2, 0.7, gd)
		_poly([sh - fwd * (w1 - 0.2) + up * 1.0, sh + fwd * (w1 - 0.2) + up * 0.8, sh.lerp(hip, 0.36) + fwd * 1.2, sh.lerp(hip, 0.2) - fwd * 1.6], _c("leaf2", col, mono))
		if not mono:
			for i in 3:
				var q := sh.lerp(hip, 0.4 + i * 0.16) + fwd * 1.5
				_line(q - fwd * 0.9, q + fwd * 0.9 + up * 0.4, gd, 0.5)
		_line(sh - fwd * (w1 - 1.0) + up * 0.4, hip + fwd * (w0 - 0.8) + up * 1.8, _c("belt", col, mono), 0.8)
	elif seaelf:
		# the coat open over a white shirt, gold buttons, a coral sash
		_poly_safe([sh + fwd * 0.2 + up * 1.2, sh + fwd * (w1 - 0.2) + up * 0.8, hip + fwd * (w0 - 0.1) + up * 1.6, hip + fwd * 0.8 + up * 1.6], _c("shirt", col, mono))
		if not mono:
			_poly([sh + fwd * 1.0 + up * 1.1, sh + fwd * (w1 - 0.5) + up * 0.8, sh.lerp(hip, 0.42) + fwd * 2.0], _c("skin", col, mono))
			_line(sh + fwd * 0.1 + up * 1.0, hip + fwd * 0.6 + up * 1.8, gd, 0.7)
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * w0 + up * 1.2, _c("sash", col, mono), 2.0)
		var kn := hip + fwd * 0.2 + up * 1.0
		_line(kn, kn + Vector2(-1.2 - cf * 0.3, 5.0 + sw), _c("sash", col, mono), 1.3)
		_line(kn, kn + Vector2(0.4 - cf * 0.2, 4.2 - sw), _c("sash2", col, mono), 1.1)
		# the stand collar
		_poly([sh - fwd * (w1 - 0.4) + up * 0.8, sh + fwd * 0.6 + up * 1.2, sh - fwd * 0.4 + up * 2.8, sh - fwd * (w1 - 0.2) + up * 3.2], _c("coat", col, mono))
	elif lowelf:
		# a leather work vest with a brass gorget, straps and a tool belt
		_line(sh - fwd * (w1 - 0.8) + up * 0.6, sh + fwd * (w1 - 0.6) + up * 0.6, _c("brass", col, mono), 1.6)
		_line(sh + fwd * 0.4, hip + fwd * 0.9 + up * 1.6, _c("strap", col, mono), 1.0)
		_line(sh + fwd * (w1 - 1.0), hip - fwd * (w0 - 0.6) + up * 1.6, _c("strap", col, mono), 0.9)
		_line(hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, _c("belt", col, mono), 1.6)
		for i in 2:
			var q := hip + fwd * (1.8 - i * 3.4) - up * 0.6
			_poly([q - fwd * 1.2 + up * 1.0, q + fwd * 1.2 + up * 1.0, q + fwd * 1.1 - up * 2.2, q - fwd * 1.1 - up * 2.2], _c("strap", col, mono))
		if not mono:
			var c := sh.lerp(hip, 0.38) + fwd * 0.8
			_circ(c, 1.3, _c("brass", col, mono))
			_circ(c, 0.8, _c("glow", col, mono))
	elif darkelf:
		# black lacquer over the trunk, silver-edged, faulds cut like petals
		for i in 3:
			var q := (hip - fwd * w0).lerp(hip + fwd * w0, (i + 0.5) / 3.0) + up * 0.8
			_poly([q - fwd * 1.4, q + fwd * 1.4, q + Vector2((i - 1.0) * 1.2 - cf * 0.15, 5.8)], _c("plate" if i != 1 else "cloak2", col, mono))
		_poly([sh - fwd * w1 + up * 0.8, sh + fwd * (w1 - 0.2) + up * 0.8, sh.lerp(hip, 0.4) + fwd * (w1 + 0.4), sh.lerp(hip, 0.7) + fwd * 1.2, sh.lerp(hip, 0.56) - fwd * (w1 - 0.6)], _c("plate", col, mono))
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * w0 + up * 1.2, gd, 1.0)
		if not mono:
			_line(sh + fwd * (w1 - 0.4) + up * 0.6, sh.lerp(hip, 0.4) + fwd * (w1 + 0.2), gd, 0.6)
			_line(sh.lerp(hip, 0.4) + fwd * (w1 + 0.2), sh.lerp(hip, 0.7) + fwd * 1.2, gd, 0.6)
			var m := sh.lerp(hip, 0.3) + fwd * 1.0
			_circ(m, 1.1, _c("glow", col, mono))
			_circ(m + fwd * 0.6 + up * 0.3, 0.8, _c("plate", col, mono))
		# the collar, standing up behind the head in three points
		for i in 3:
			var q := sh + fwd * (-2.6 + i * 0.9) + up * 1.0
			_poly([q - fwd * 0.9, q + fwd * 0.9, q - fwd * (1.6 - i * 0.5) + up * (5.0 - i * 1.0)], _c("plate", col, mono))


## The rear hand: the corsair's cuff, the Low-Elf's glove under the gun, the
## Dark Elf's gauntlet.
func _batch23_off(sh: Vector2, bh: Vector2, col: Color, mono: bool) -> void:
	if seaelf:
		_line(sh.lerp(bh, 0.66), sh.lerp(bh, 0.84), _c("gold", col, mono), 2.6)
		_circ(bh, 1.3, _c("skin", col, mono))
	elif lowelf:
		_line(sh, bh, _c("arm2", col, mono), 2.0)
		_circ(bh, 1.3, _c("strap", col, mono))
	elif darkelf:
		_circ(bh, 1.3, _c("plate", col, mono))


func _batch23_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	if woodelf:
		_line(sh.lerp(hand, 0.5), sh.lerp(hand, 0.88), _c("belt", col, mono), 2.6)  # an archer's bracer
		_poly([sh + Vector2(-2.0, 0.6), sh + Vector2(0.2, -1.8), sh + Vector2(2.2, 0.4), sh + Vector2(0.6, 2.6)], _c("leaf", col, mono))
	elif seaelf:
		_line(sh.lerp(hand, 0.62), sh.lerp(hand, 0.84), _c("coat2", col, mono), 3.2)
		_line(sh.lerp(hand, 0.6), sh.lerp(hand, 0.64), _c("gold", col, mono), 1.7)
		_line(sh + Vector2(-1.4, -0.4), sh + Vector2(1.4, -0.4), _c("gold", col, mono), 1.3)  # an epaulette
	elif lowelf:
		# one gauntlet, and a brass shoulder
		_line(sh.lerp(hand, 0.5), hand, _c("iron", col, mono), 2.8)
		_line(sh.lerp(hand, 0.5), sh.lerp(hand, 0.58), _c("brass", col, mono), 3.0)
		_circ(sh + Vector2(0.1, -0.2), 2.1, _c("brass", col, mono))
		_circ(hand, 1.4, _c("iron", col, mono))
	elif darkelf:
		_line(sh.lerp(hand, 0.45), sh.lerp(hand, 0.9), _c("plate", col, mono), 2.7)
		_poly([sh + Vector2(-2.6, 1.4), sh + Vector2(-2.8, -1.2), sh + Vector2(-3.8, -3.8), sh + Vector2(0.4, -2.2), sh + Vector2(2.6, 0.2), sh + Vector2(2.0, 1.8)], _c("plate", col, mono))
		if not mono:
			_line(sh + Vector2(-2.4, 1.4), sh + Vector2(2.0, 1.6), _c("gold", col, mono), 0.7)
		_circ(hand, 1.3, _c("plate", col, mono))


## The four heads, all with the long ears.
func _batch23_head(h: Vector2, hf: float, col: Color, mono: bool) -> void:
	var hc := _c("hair", col, mono)
	var sk := _c("skin", col, mono)
	var gd := _c("gold", col, mono)
	var sw := sin(t * 2.6) * 0.4
	_circ(h + Vector2(-0.9, -0.9), 3.3, hc)
	_circ(h + Vector2(0.8, 0.4), 2.7, sk)
	if woodelf:
		# honey hair swept off the brow and one thick braid over the shoulder
		_poly_safe([h + Vector2(-3.8, -1.4), h + Vector2(-1.8, -4.2), h + Vector2(1.6, -4.2), h + Vector2(3.8, -1.8), h + Vector2(1.4, -2.0), h + Vector2(-0.8, -0.6), h + Vector2(-1.2, 2.8), h + Vector2(-3.4, 2.4)], hc)
		var prev := h + Vector2(-2.4, 2.2)
		for i in 4:
			var q := h + Vector2(-2.9 - i * 0.4 - hf * 0.18 * (i + 1) + sw * i * 0.3, 4.0 + i * 1.9)
			_line(prev, q, hc, 2.1 - i * 0.1)
			if not mono:
				_line(q + Vector2(-0.8, -0.8), q + Vector2(0.6, 0.0), _c("hair2", col, mono), 0.5)
			prev = q
		_circ(prev, 0.9, _c("leaf", col, mono))
		if not mono:
			_line(h + Vector2(-2.0, -3.2), h + Vector2(1.0, -3.4), _c("hair2", col, mono), 0.7)
		# a sprig of leaves behind the ear
		for i in 2:
			var l := h + Vector2(-1.6 - i * 1.2, -2.8 + i * 0.5)
			_poly([l + Vector2(0.7, 0.6), l + Vector2(-1.0, 0.4), l + Vector2(-1.8 - i * 0.4, -2.6)], _c("leaf", col, mono))
	elif seaelf:
		# aquamarine hair under a coral band, a pearl at the ear
		_poly_safe([h + Vector2(-4.0, -1.0), h + Vector2(-2.4, -4.2), h + Vector2(1.4, -4.6), h + Vector2(4.0, -2.2), h + Vector2(4.2, 0.0), h + Vector2(2.8, -1.8), h + Vector2(-0.6, -1.2), h + Vector2(-1.2, 3.4), h + Vector2(-3.6, 3.2)], hc)
		if not mono:
			_line(h + Vector2(-2.0, -3.6), h + Vector2(1.6, -3.8), _c("hair2", col, mono), 0.7)
		_line(h + Vector2(-3.7, -1.6), h + Vector2(3.5, -2.6), _c("sash", col, mono), 1.3)
		for i in 2:
			_line(h + Vector2(-3.6, -1.4), h + Vector2(-7.0 - hf * 0.5 + i * 0.6, 0.0 + i * 2.2 + sw), _c("sash" if i == 0 else "sash2", col, mono), 1.1)
	elif lowelf:
		# pale hair cropped ragged over the face, goggles pushed up on the brow
		_poly_safe([h + Vector2(-3.8, 0.8), h + Vector2(-3.4, -3.2), h + Vector2(-0.6, -5.0), h + Vector2(2.6, -4.2), h + Vector2(4.4, -1.0), h + Vector2(2.6, -2.0), h + Vector2(1.4, -0.8), h + Vector2(0.4, -2.0), h + Vector2(-0.6, 2.4), h + Vector2(-2.6, 2.2)], hc)
		_line(h + Vector2(-3.6, -2.4), h + Vector2(2.0, -3.6), _c("belt", col, mono), 0.7)
		_circ(h + Vector2(2.6, -3.6), 1.7, _c("brass", col, mono))
		_circ(h + Vector2(2.8, -3.6), 1.0, _c("glow", col, mono))
	elif darkelf:
		# white hair parted at the brow, a thin black crown of three points
		_poly_safe([h + Vector2(-3.8, -0.6), h + Vector2(-2.6, -3.8), h + Vector2(0.6, -4.4), h + Vector2(3.4, -2.6), h + Vector2(1.6, -2.0), h + Vector2(-0.6, -0.8), h + Vector2(-0.8, 4.0), h + Vector2(-3.4, 4.2)], hc)
		gd = _c("plate", col, mono)
		_line(h + Vector2(-3.4, -2.0), h + Vector2(3.4, -2.8), gd, 1.1)
		for i in 3:
			var q := h + Vector2(0.2 + i * 1.3, -2.8)
			_poly([q + Vector2(-0.6, 0.3), q + Vector2(0.6, 0.2), q + Vector2(0.2, -2.6 - (1.0 if i == 1 else 0.0))], gd)
	# the ear: back and up, the Sea Elf's webbed like a fin
	var e0 := h + Vector2(-0.6, 0.3)
	var e1 := h + (Vector2(-8.0, -4.6) if darkelf else Vector2(-7.4, -3.2))
	if not mono:
		# the hair behind it darkened, so that the ear stands out
		_poly([e0 + Vector2(1.0, -1.9), e0.lerp(e1, 0.85), e0 + Vector2(0.2, 2.1)], hc.darkened(0.45))
	_poly([e0 + Vector2(0.8, -1.4), e1, e0 + Vector2(0.2, 1.5)], sk)
	if seaelf:
		_poly([e0 + Vector2(-0.2, 0.9), e0 + Vector2(-5.2, -0.6), e0 + Vector2(-3.4, 1.2), e0 + Vector2(-1.0, 2.4)], _c("fin", col, mono))
		_circ(h + Vector2(-0.6, 2.4), 0.8, _c("shirt", col, mono))
	if not mono:
		if lowelf or darkelf:
			_circ(e0.lerp(e1, 0.45) + Vector2(0, 0.8), 0.6, gd)


## What the front hand holds. (The Low-Elf's gun is drawn over the front arm.)
func _batch23_weapon(hand: Vector2, back_hand: Vector2, sw_d: Vector2, perp: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if woodelf:
		_thorn_bow(hand, back_hand, sw_d, perp, col, mono, bool(p.get("nock", false)))
	elif seaelf:
		_tide_saber(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif darkelf:
		_moon_glaive(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))


## The Wood Elf's bow: a living branch, recurved, leaves still growing on it.
func _thorn_bow(hand: Vector2, string_hand: Vector2, aim: Vector2, perp: Vector2, col: Color, mono: bool, nock: bool) -> void:
	var pts: Array = []
	for i in 11:
		var k := -1.0 + i * 0.2
		pts.append(hand + perp * 10.0 * k + aim * (3.4 * (1.0 - k * k) + 2.6 * pow(absf(k), 5.0)))
	for i in 10:
		_line(pts[i], pts[i + 1], _c("bow", col, mono), 1.9 if i > 2 and i < 7 else 1.3)
	for i: int in [2, 8]:
		var s := 1.0 if i == 8 else -1.0
		_poly([pts[i] - perp * 0.8, pts[i] + perp * 0.8, pts[i] + aim * 3.0 + perp * s * 1.4], _c("leaf", col, mono))
	_line(pts[4], pts[6], _c("gold", col, mono), 2.1)
	var sc := col if mono else Color(1.0, 0.95, 0.75, col.a)
	_line(pts[0], string_hand, sc, 0.6)
	_line(pts[10], string_hand, sc, 0.6)
	if nock:
		var e := string_hand + aim * 14.0
		_line(string_hand, e, _c("grip", col, mono), 0.9)
		_line(string_hand + aim * 0.8, string_hand + aim * 3.2, _c("fletch", col, mono), 1.4)
		_poly([e + perp * 1.3, e + aim * 3.0, e - perp * 1.3], _c("blade", col, mono))
		_tip = _tp(e + aim * 3.0)
	else:
		_tip = _tp(pts[5])


## The corsair's saber: a long curved blade with a wave of blue along the edge
## and a scallop shell for a guard.
func _tide_saber(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ec := _c("glow", col, mono)
			ec.a = col.a * 0.4 / i
			_line(hand, hand + sw_d.rotated(deg_to_rad(-i * 20.0)) * 16.0, ec, 2.2)
	var prev := hand + sw_d * 1.4
	for i in 6:
		var k := (i + 1) / 6.0
		var c := hand + sw_d * (1.4 + 16.0 * k) - perp * (3.2 * k * k)
		_line(prev, c, _c("blade", col, mono), 2.9 - i * 0.28)
		if not mono:
			_line(prev + perp * 1.2 * (1.1 - k), c + perp * 1.2 * (1.0 - k), _c("glow", col, mono), 0.7)
		prev = c
	_line(hand - sw_d * 2.6, hand + sw_d * 1.0, _c("grip", col, mono), 1.5)
	var g := hand + sw_d * 1.4
	for i in 3:
		_line(g, g + perp * 2.4 - sw_d * (1.0 + i * 1.0), _c("gold", col, mono), 1.1)
	_circ(hand - sw_d * 2.9, 0.8, _c("shirt", col, mono))
	_tip = _tp(prev)


## The Dark Elf's glaive: a black haft, and for a head a crescent moon, its
## horns pointing forward round a short spike.
func _moon_glaive(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var h := hand + sw_d * 14.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ec := _c("glow", col, mono)
			ec.a = col.a * 0.4 / i
			var ed := sw_d.rotated(deg_to_rad(-i * 16.0))
			_line(hand + ed * 10.0, hand + ed * 22.0, ec, 2.6)
	_line(hand - sw_d * 12.0, h, _c("grip", col, mono), 1.4)
	_poly([hand - sw_d * 12.0 - perp * 0.9, hand - sw_d * 12.0 + perp * 0.9, hand - sw_d * 15.0], _c("gold", col, mono))
	_line(h - sw_d * 1.6, h + sw_d * 0.4, _c("gold", col, mono), 2.0)
	var c := h + sw_d * 5.0
	var prev_o := Vector2.ZERO
	var prev_i := Vector2.ZERO
	for i in 11:
		var an := deg_to_rad(52.0 + i * 25.6)
		var v := sw_d * cos(an) + perp * sin(an)
		var o := c + v * 5.6
		var q := c + sw_d * 1.6 + v * lerpf(4.8, 2.9, sin(i / 10.0 * PI))
		if i > 0:
			_poly_safe([prev_o, o, q, prev_i], _c("blade", col, mono))
			if not mono:
				_line(prev_o, o, _c("blade_hi", col, mono), 0.7)
		prev_o = o
		prev_i = q
	_poly([h + sw_d * 1.0 - perp * 0.9, h + sw_d * 9.4, h + sw_d * 1.0 + perp * 0.9], _c("glow", col, mono))
	_tip = _tp(h + sw_d * 10.0)

# ---- the Fairy, the Cyclops, the Ogre and the Hobgoblin ----


## Behind the body: the Fairy's wings, the Ogre's hide, the Hobgoblin's torn
## cloak and scabbard.
func _batch24_back(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var sw := sin(t * 2.6) * 0.6
	if fairy:
		_fairy_wings(sh - fwd * 1.4 - up * 0.6, hf, col, mono)
	elif ogre:
		# a whole shaggy hide slung from the shoulder, its edge in clumps
		var hd := _c("hide", col, mono)
		var a0 := sh - fwd * (3.4 + bw) + up * 1.4
		var b := hip + Vector2(-7.4 - cf, 5.0 + sw)
		_poly_safe([sh + fwd * 1.0 + up * 2.0, a0, hip + Vector2(-7.6 - cf * 0.6, -2.0), b, hip - fwd * 1.0 - up * 3.0], hd)
		for i in 4:
			var q := a0.lerp(b, 0.25 + i * 0.25)
			_poly([q + Vector2(0.8, -1.8), q + Vector2(-2.0 - hf * 0.2, 1.4), q + Vector2(1.4, 1.4)], hd)
	elif hobgoblin:
		# a soldier's short cloak, its hem in rags
		var a1 := sh + up * 1.4
		var m := hip + Vector2(-6.4 - cf * 1.4, 0.0)
		_poly_safe([a1 + fwd * 0.8, a1 - fwd * 3.8, m + Vector2(-1.8, 5.6 + sw), m + Vector2(0.4, 3.4), m + Vector2(2.0, 7.2 - sw), m + Vector2(3.4, 4.0), hip + Vector2(-1.0, 5.0)], _c("cloak", col, mono))
		_line(hip - fwd * 1.0 + up * 0.8, hip + Vector2(-8.6, 4.8), _c("belt", col, mono), 1.8)


## The Fairy's four wings, a dragonfly's, beating too fast to see. They are
## light, so they have no outline: nothing is drawn of them in a flat colour.
func _fairy_wings(r: Vector2, hf: float, col: Color, mono: bool) -> void:
	if mono:
		return
	var g := _c("glow", col, mono)
	var e := _c("wing", col, mono)
	draw_circle(_tp(r + Vector2(-4.0, -3.0)), 13.0, Color(g.r, g.g, g.b, 0.09 * col.a))
	draw_circle(_tp(r + Vector2(-4.0, -3.0)), 8.0, Color(g.r, g.g, g.b, 0.12 * col.a))
	var beat := sin(t * 30.0)
	# far pair first: {angle, length, width}
	for w: Array in [[-84.0, 17.0, 3.6, 0.0], [-166.0, 11.0, 3.0, 0.0], [-118.0, 20.0, 4.6, 1.0], [164.0, 13.5, 3.8, 1.0]]:
		var near: float = w[3]
		var v := Vector2.from_angle(deg_to_rad(float(w[0]) + beat * 9.0 * (1.0 if near > 0.0 else -1.0) - hf * 2.0))
		var n := v.orthogonal()
		var ln: float = w[1]
		var wd: float = w[2] * (0.85 + 0.15 * beat)
		var rim := [r, r + v * ln * 0.35 + n * wd * 0.6, r + v * ln * 0.75 + n * wd, r + v * ln, r + v * ln * 0.8 - n * wd * 0.7, r + v * ln * 0.35 - n * wd * 0.35]
		_poly_safe(rim, Color(g.r, g.g, g.b, (0.5 + 0.22 * near) * col.a))
		for i in rim.size():
			_line(rim[i], rim[(i + 1) % rim.size()], Color(e.r, e.g, e.b, (0.55 + 0.35 * near) * col.a), 0.7)
		if near > 0.0:
			_line(r, r + v * ln * 0.9, Color(1, 1, 1, 0.8 * col.a), 0.5)
			_line(r + v * ln * 0.4, r + v * ln * 0.75 + n * wd * 0.9, Color(1, 1, 1, 0.6 * col.a), 0.4)
			_circ(r + v * ln * 0.82 + n * wd * 0.3, 0.9, Color(1, 1, 1, 0.9 * col.a))


## Clothes over the plain trunk and legs.
func _batch24_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 3.0) * 0.4
	var gd := _c("gold", col, mono)
	var sk := _c("skin", col, mono)
	var sk2 := _c("skin2", col, mono)
	if fairy:
		# a bellflower worn upside down for a skirt, and a bodice of two leaves
		var w := hip + up * 2.0
		_poly_safe([w - fwd * 2.0, w + fwd * 2.2, hip + Vector2(4.2, 3.6), hip + Vector2(5.6, 6.4 + sw), hip + Vector2(3.0, 5.2), hip + Vector2(1.4, 7.6 - sw), hip + Vector2(-0.8, 5.4),
			hip + Vector2(-3.4 - cf * 0.5, 7.4 + sw), hip + Vector2(-3.8 - cf * 0.4, 4.8), hip + Vector2(-6.6 - cf, 5.6), hip + Vector2(-4.4 - cf * 0.4, 2.0)], _c("coat", col, mono))
		if not mono:
			for q: Vector2 in [Vector2(3.6, 4.6), Vector2(1.0, 5.8), Vector2(-3.0 - cf * 0.4, 5.6)]:
				_line(w + Vector2(q.x * 0.2, 0.4), hip + q, _c("petal", col, mono), 0.7)
		_poly([sh - fwd * 2.8 + up * 0.2, sh + fwd * 2.8 + up * 0.2, w + fwd * 2.0, w - fwd * 1.9], _c("leaf", col, mono))
		_line(sh + fwd * 2.4, w - fwd * 0.6, _c("leaf2", col, mono), 0.7)
		_line(w - fwd * 2.1, w + fwd * 2.2, gd, 1.0)
	elif cyclops:
		# a bare chest, a smith's leather apron, a kilt under it, bronze greaves
		_poly([hip - fwd * w0, hip + fwd * w0, sh + fwd * w1 + up * 0.4, sh - fwd * w1 + up * 0.4], sk)
		_circ(sh - fwd * 1.0 + up * 0.2, 3.4 + bw * 0.3, sk)
		_poly_safe([hip - fwd * (w0 + 0.2) + up * 1.4, hip + fwd * (w0 + 0.2) + up * 1.4, hip + Vector2(w0 + 1.4, 5.6), hip + Vector2(-w0 - 1.2 - cf * 0.4, 5.4)], _c("coat", col, mono))
		if not mono:
			for i in 4:
				var q := hip + Vector2(-w0 + 0.4 + i * 2.0, 1.0)
				_line(q, q + Vector2(-0.3, 4.0), _c("coat", col, mono).darkened(0.3), 0.6)
		var ap := _c("apron", col, mono)
		_poly_safe([sh.lerp(hip, 0.16) + fwd * 0.2, sh.lerp(hip, 0.16) + fwd * (w1 - 0.3), hip + fwd * (w0 + 0.7) + up * 1.4, hip + Vector2(w0 + 1.2, 7.0), hip + Vector2(-0.6 - cf * 0.2, 7.4), hip - fwd * 0.8 + up * 1.4], ap)
		_line(sh.lerp(hip, 0.16) + fwd * 0.4, sh - fwd * 1.8 + up * 1.6, ap, 1.0)
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * (w0 + 0.6) + up * 1.2, _c("belt", col, mono), 1.7)
		_circ(hip + fwd * (w0 - 1.2) + up * 1.2, 1.1, gd)
		if not mono:
			for q: Vector2 in [Vector2(0.6, 3.2), Vector2(2.6, 5.2), Vector2(1.2, 5.8)]:
				_circ(hip + q, 0.5, ap.darkened(0.4))  # scorch marks
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(k.lerp(f, 0.35), f + Vector2(0, -2.2), gd, 3.0)
	elif ogre:
		# one great gut over a rope belt; a hide kilt, and a necklace of bones
		_poly([hip - fwd * w0, hip + fwd * w0, sh + fwd * w1 + up * 0.4, sh - fwd * w1 + up * 0.4], sk)
		_circ(sh - fwd * 1.4 + up * 0.4, 3.8 + bw * 0.3, sk)
		_poly_safe([hip - fwd * (w0 + 0.6) + up * 1.6, hip + fwd * (w0 + 1.2) + up * 1.6, hip + Vector2(w0 + 2.0, 4.8), hip + Vector2(2.0, 4.0), hip + Vector2(0.6 - cf * 0.2, 6.4 + sw), hip + Vector2(-1.8, 4.4),
			hip + Vector2(-w0 - 1.6 - cf * 0.4, 5.8)], _c("coat", col, mono))
		var g := hip + fwd * 1.5 + up * 3.4
		_circ(g, 5.5, sk)
		if not mono:
			_circ(g + Vector2(1.4, -1.0), 3.4, _c("belly", col, mono))
			_circ(g + Vector2(3.2, 1.0), 0.6, sk2)  # the navel
			_line(g + Vector2(-2.6, 4.2), g + Vector2(3.2, 4.0), sk2, 0.7)
			_line(sh + fwd * 0.6 - up * 2.2, sh + fwd * (w1 - 0.2) - up * 1.8, sk2, 0.7)
		_line(hip - fwd * w0 + up * 0.2, hip + fwd * (w0 + 1.4) + up * 0.0, _c("rope", col, mono), 1.4)
		_poly([sh - fwd * (w1 + 0.2) + up * 1.8, sh + fwd * 1.2 + up * 2.4, sh - fwd * 0.2 - up * 2.6, sh - fwd * (w1 + 0.8) - up * 1.8], _c("hide", col, mono))
		for i in 4:
			var q := (sh + up * 1.0).lerp(sh + fwd * (w1 - 0.2) + up * 0.6, i / 3.0) - up * sin((i + 0.5) / 4.0 * PI) * 2.0
			_line(q, q - up * 1.8, _c("bone", col, mono), 1.1)
	elif hobgoblin:
		# rows of iron scales under a tattered company tabard; a belt, boots
		var ir := _c("iron", col, mono)
		_poly([hip - fwd * (w0 + 0.2) + up * 0.8, hip + fwd * (w0 + 0.3) + up * 0.8, sh + fwd * w1 + up * 0.8, sh - fwd * w1 + up * 0.8], ir)
		for i in 4:
			var q := (hip - fwd * (w0 + 0.2)).lerp(hip + fwd * (w0 + 0.4), (i + 0.5) / 4.0) + up * 1.0
			_poly([q - fwd * 1.1, q + fwd * 1.1, q + Vector2(0.9 - cf * 0.15 + (i - 1.5) * 0.5, 4.8), q + Vector2(-0.9 - cf * 0.15 + (i - 1.5) * 0.5, 4.8)], ir)
		if not mono:
			for i in 3:
				var q := sh.lerp(hip, 0.28 + i * 0.22)
				_line(q - fwd * (w1 - 0.8), q + fwd * (w1 - 0.8), ir.darkened(0.35), 0.5)
		_poly_safe([sh + fwd * 0.2 + up * 0.8, sh + fwd * (w1 - 0.4) + up * 0.6, hip + fwd * (w0 - 0.1) + up * 1.0, hip + Vector2(w0 + 0.8, 4.4), hip + Vector2(2.0, 6.6 + sw), hip + Vector2(1.2 - cf * 0.2, 4.8), hip + Vector2(0.2 - cf * 0.2, 6.0), hip + fwd * 0.2 + up * 1.0],
			_c("coat", col, mono))
		if not mono:
			# the company's mark: a white fang
			var m := sh.lerp(hip, 0.42) + fwd * 1.7
			_poly([m + Vector2(-0.9, -1.4), m + Vector2(1.1, -1.4), m + Vector2(0.4, 1.8)], _c("bone", col, mono))
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * (w0 + 0.2) + up * 1.2, _c("belt", col, mono), 1.6)
		_circ(hip + fwd * 1.2 + up * 1.2, 0.8, gd)
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(k.lerp(f, 0.3), f + Vector2(0, -1.6), _c("boots", col, mono), 3.1)
			_line(k.lerp(f, 0.22) + Vector2(-1.7, 0), k.lerp(f, 0.22) + Vector2(1.8, 0), _c("hide", col, mono), 1.5)
			_circ(k + Vector2(0.3, 0), 1.4, ir)


## The rear arm, over the trunk: the two big ones have both fists on the haft.
func _batch24_off(sh: Vector2, bh: Vector2, fwd: Vector2, bw: float, col: Color, mono: bool) -> void:
	var sk := _c("skin", col, mono)
	if fairy:
		_line(sh - fwd * 1.4, bh, _c("skin2", col, mono), 1.8)
		_circ(bh, 1.1, sk)
	elif cyclops or ogre:
		_line(sh - fwd * 1.4, bh, _c("skin2", col, mono), 2.8 + bw * 0.3)
		_circ(bh, 1.9, _c("skin2", col, mono))
	elif hobgoblin:
		_line(sh.lerp(bh, 0.5), sh.lerp(bh, 0.9), _c("belt", col, mono), 2.6)
		_circ(bh, 1.4, sk)


func _batch24_arm(sh: Vector2, hand: Vector2, bw: float, col: Color, mono: bool) -> void:
	var sk := _c("skin", col, mono)
	if fairy:
		_line(sh + Vector2(0.4, 0), hand, sk, 1.9)
		_circ(hand, 1.1, sk)
		_circ(sh + Vector2(0.3, 0.2), 1.6, _c("coat", col, mono))  # a puff of petal at the shoulder
	elif cyclops:
		_line(sh + Vector2(0.4, 0), hand, sk, 3.2 + bw * 0.3)
		_circ(sh + Vector2(0.2, 0.2), 3.0, sk)
		_line(sh.lerp(hand, 0.55), sh.lerp(hand, 0.85), _c("gold", col, mono), 3.8)
		_circ(hand, 2.1, sk)
	elif ogre:
		_line(sh + Vector2(0.4, 0), hand, sk, 3.4 + bw * 0.3)
		_circ(sh + Vector2(0.2, 0.4), 3.2, sk)
		if not mono:
			_line(sh + Vector2(-1.0, 2.2), sh + Vector2(1.6, 2.4), _c("skin2", col, mono), 0.7)
		_line(sh.lerp(hand, 0.66), sh.lerp(hand, 0.8), _c("rope", col, mono), 3.8)
		_circ(hand, 2.2, sk)
	elif hobgoblin:
		_line(sh.lerp(hand, 0.5), sh.lerp(hand, 0.88), _c("iron", col, mono), 2.8)
		_poly([sh + Vector2(-2.4, 1.6), sh + Vector2(-2.4, -1.2), sh + Vector2(0.0, -2.6), sh + Vector2(2.6, -0.6), sh + Vector2(2.2, 2.2)], _c("iron", col, mono))
		if not mono:
			_line(sh + Vector2(-2.2, 1.4), sh + Vector2(2.0, 1.9), _c("blade_hi", col, mono), 0.6)
		_circ(hand, 1.4, _c("skin", col, mono))


func _batch24_head(h0: Vector2, hf: float, col: Color, mono: bool) -> void:
	var sk := _c("skin", col, mono)
	var sk2 := _c("skin2", col, mono)
	var hc := _c("hair", col, mono)
	var sw := sin(t * 2.6) * 0.4
	if fairy:
		# a big head for her size: a leaf-green crop in tufts, a daisy in it,
		# feelers with a light at each end, long ears, wide eyes
		var h := h0 + Vector2(0.2, -0.8)
		for i in 2:
			var b := h + Vector2(0.2 + i * 1.6, -3.6)
			var e := b + Vector2(1.2 + i * 1.8 - hf * 0.3, -5.0 + i * 0.8 + sw)
			_line(b, b.lerp(e, 0.5) + Vector2(-0.8, -0.4), hc, 0.6)
			_line(b.lerp(e, 0.5) + Vector2(-0.8, -0.4), e, hc, 0.6)
			_circ(e, 0.9, _c("wing", col, mono))
		_circ(h + Vector2(-0.8, -0.6), 4.0, hc)
		for k in 3:
			_poly([h + Vector2(-3.6, -2.4 + k * 1.8), h + Vector2(-2.6, 0.2 + k * 1.4), h + Vector2(-6.0 - hf * 0.4, -1.4 + k * 2.4 + sw)], hc)
		_circ(h + Vector2(0.9, 0.5), 3.1, sk)
		_poly_safe([h + Vector2(-2.6, 0.6), h + Vector2(-2.4, -3.6), h + Vector2(1.6, -4.4), h + Vector2(4.2, -1.8), h + Vector2(2.6, -2.0), h + Vector2(1.8, -0.8), h + Vector2(0.4, -2.0), h + Vector2(-0.8, 0.2)], hc)
		_poly([h + Vector2(-1.0, -0.4), h + Vector2(-6.8, -2.4), h + Vector2(-1.2, 1.6)], sk)
		for i in 5:
			_circ(h + Vector2(-2.0, -3.0) + Vector2.from_angle(i * TAU / 5.0) * 1.2, 0.8, _c("bloom", col, mono))
		_circ(h + Vector2(-2.0, -3.0), 0.7, _c("gold", col, mono))
		if not mono:
			_line(h + Vector2(2.2, -0.2), h + Vector2(2.2, 1.3), _c("eye", col, mono), 1.1)
			_circ(h + Vector2(1.0, 1.8), 0.6, _c("blush", col, mono))
	elif cyclops:
		# one eye the size of a fist under one brow, a stub of a horn, a
		# smith's beard singed short
		var h := h0 + Vector2(0.6, 0.0)
		_poly([h + Vector2(-2.0, -0.8), h + Vector2(-5.8, -2.2), h + Vector2(-2.2, 1.6)], sk2)
		_circ(h + Vector2(-0.4, -0.8), 4.1, sk)
		_poly([h + Vector2(-2.2, 0.8), h + Vector2(4.2, 0.8), h + Vector2(4.2, 3.6), h + Vector2(3.0, 8.2), h + Vector2(1.6, 6.4), h + Vector2(0.4, 8.0), h + Vector2(-0.6, 5.2), h + Vector2(-2.2, 4.4)], hc)
		_poly([h + Vector2(-0.4, -4.2), h + Vector2(1.8, -4.4), h + Vector2(1.6, -7.6)], _c("bone", col, mono))
		_poly([h + Vector2(2.8, 0.0), h + Vector2(5.0, 1.0), h + Vector2(3.0, 1.6)], sk)
		_circ(h + Vector2(1.5, -1.3), 2.2, _c("sclera", col, mono))
		if not mono:
			_circ(h + Vector2(2.0, -1.2), 1.3, _c("eye", col, mono))
			_circ(h + Vector2(2.3, -1.2), 0.7, Color(0.08, 0.04, 0.04, col.a))
			_line(h + Vector2(1.6, 2.4), h + Vector2(3.8, 2.2), Color(0.2, 0.06, 0.05, col.a), 0.7)
		_line(h + Vector2(-0.8, -3.3), h + Vector2(3.8, -3.0), hc, 1.2)
	elif ogre:
		# a small head sunk in the shoulders, all jaw: two tusks up from it, a
		# flat nose, cauliflower ears, one lock of hair tied up with a bone
		var h := h0 + Vector2(1.6, 0.8)
		if not mono:
			# the jaw's shadow, so that the face stands out from the chest
			_poly([h + Vector2(-4.4, 1.8), h + Vector2(5.0, 2.6), h + Vector2(3.8, 6.3), h + Vector2(-2.6, 6.2)], sk2.darkened(0.3))
		_line(h + Vector2(-1.0, -3.4), h + Vector2(-1.8, -6.0), hc, 1.8)
		_poly([h + Vector2(-1.0, -6.4), h + Vector2(-3.0, -8.8 + sw), h + Vector2(-7.0 - hf * 0.5, -5.4 + sw), h + Vector2(-2.6, -5.4)], hc)
		_line(h + Vector2(-3.4, -5.0), h + Vector2(0.4, -5.6), _c("bone", col, mono), 1.0)
		_circ(h + Vector2(-0.4, -0.8), 3.5, sk)
		_poly([h + Vector2(-3.4, -0.4), h + Vector2(3.6, -0.2), h + Vector2(5.0, 2.4), h + Vector2(3.6, 4.8), h + Vector2(-1.6, 4.6), h + Vector2(-3.6, 2.4)], sk)
		_circ(h + Vector2(-2.6, -0.4), 1.5, sk)
		if not mono:
			_circ(h + Vector2(-2.5, -0.4), 0.7, sk2)
		_circ(h + Vector2(3.4, -0.2), 1.3, sk)
		if not mono:
			_line(h + Vector2(0.2, -2.0), h + Vector2(3.8, -1.6), sk2.darkened(0.35), 1.3)
			draw_rect(Rect2(_tp(h + Vector2(1.2, -1.3)), Vector2(1.5, 1.2)), _c("eye", col, mono))
			_line(h + Vector2(0.2, 2.2), h + Vector2(4.4, 2.2), Color(0.22, 0.07, 0.05, col.a), 1.0)
		_poly([h + Vector2(0.2, 3.0), h + Vector2(2.0, 3.0), h + Vector2(0.9, -0.4)], _c("bone", col, mono))
		_poly([h + Vector2(3.2, 3.0), h + Vector2(4.8, 3.0), h + Vector2(4.6, -0.2)], _c("bone", col, mono))
	elif hobgoblin:
		# the goblin's face on a man's scale and in a man's colours: the huge
		# ears, the hooked nose, the tusks; a steel cap with a black horsetail
		var h := h0
		_poly_safe([h + Vector2(-1.6, -4.4), h + Vector2(-5.4 - hf * 0.5, -5.6 + sw), h + Vector2(-8.0 - hf * 0.9, -1.0 + sw), h + Vector2(-5.2 - hf * 0.5, -2.6)], hc)
		_circ(h + Vector2(-0.4, -0.4), 3.4, sk)
		_poly([h + Vector2(-1.6, 1.4), h + Vector2(3.4, 1.2), h + Vector2(3.0, 3.8), h + Vector2(0.4, 4.0)], sk)
		_poly([h + Vector2(2.6, -1.4), h + Vector2(6.0, 0.9), h + Vector2(5.2, 1.9), h + Vector2(2.6, 0.9)], sk)
		var ir := _c("iron", col, mono)
		_poly_safe([h + Vector2(-3.9, -0.6), h + Vector2(-3.4, -3.6), h + Vector2(-0.8, -5.2), h + Vector2(2.0, -4.6), h + Vector2(3.8, -1.8), h + Vector2(0.0, -1.7)], ir)
		_line(h + Vector2(-3.8, -0.9), h + Vector2(3.8, -1.9), _c("gold", col, mono), 0.9)
		_circ(h + Vector2(-0.9, -5.0), 0.9, _c("gold", col, mono))
		_poly([h + Vector2(-1.0, -1.0), h + Vector2(-8.6 - hf * 0.3, -4.4), h + Vector2(-6.6, -0.8), h + Vector2(-1.2, 1.6)], sk)
		if not mono:
			_line(h + Vector2(-2.0, -0.1), h + Vector2(-7.0 - hf * 0.3, -3.2), _c("ear", col, mono), 0.8)
			_line(h + Vector2(-0.8, -4.4), h + Vector2(1.8, -3.8), _c("blade_hi", col, mono), 0.6)
			draw_rect(Rect2(_tp(h + Vector2(1.2, -1.2)), Vector2(2, 1)), _c("eye", col, mono))
			draw_rect(Rect2(_tp(h + Vector2(2.2, -1.2)), Vector2(1, 1)), Color(0.08, 0.04, 0.02, col.a))
			_line(h + Vector2(1.0, 2.2), h + Vector2(3.4, 2.1), Color(0.3, 0.1, 0.08, col.a), 0.7)
			_poly([h + Vector2(1.2, 2.6), h + Vector2(2.1, 2.6), h + Vector2(1.6, 0.9)], _c("bone", col, mono))
			_poly([h + Vector2(2.8, 2.5), h + Vector2(3.6, 2.5), h + Vector2(3.3, 1.2)], _c("bone", col, mono))


func _batch24_weapon(hand: Vector2, sw_d: Vector2, perp: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var echo := int(p.get("echo", 0))
	if fairy:
		_dandelion(hand, p, col, mono)
	elif cyclops:
		_forge_hammer(hand, sw_d, perp, col, mono, echo)
	elif ogre:
		_tree_axe(hand, sw_d, perp, col, mono, echo, bool(p.get("flat", false)))
	elif hobgoblin:
		_falchion(hand, sw_d, perp, col, mono, echo)


## The Fairy's wand: a dandelion clock on its stalk. "bare" when the seeds
## have all been blown off it.
func _dandelion(hand: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var d := Vector2.from_angle(deg_to_rad(float(p.get("wand", -62.0 if p.get("open", false) else -40.0))))
	var c := hand + d * 8.4
	_line(hand - d * 2.4, c, _c("leaf", col, mono), 1.0)
	if p.get("bare", false):
		_circ(c, 0.9, _c("leaf2", col, mono))
	else:
		var fz := _c("bloom", col, mono)
		_circ(c, 2.7, fz)
		if not mono:
			var g := _c("glow", col, mono)
			draw_circle(_tp(c), 5.2 if p.get("open", false) else 3.8, Color(g.r, g.g, g.b, 0.28 * col.a))
			for i in 8:
				var v := Vector2.from_angle(i * TAU / 8.0 + t * 0.4)
				_line(c, c + v * 2.9, g.darkened(0.1), 0.4)
			_circ(c, 0.8, _c("gold", col, mono))
	_tip = _tp(c)


## The Cyclops's hammer: a haft like a young tree and a block of iron banded
## in bronze, its striking face worn bright.
func _forge_hammer(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var c := hand + sw_d * 14.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ed := sw_d.rotated(deg_to_rad(-i * 18.0))
			_line(hand + ed * 11.0, hand + ed * 17.0, Color(1.0, 0.75, 0.45, 0.34 / i * col.a), 7.0)
	_line(hand - sw_d * 5.0, c, _c("grip", col, mono), 1.9)
	_line(hand - sw_d * 5.4, hand - sw_d * 4.2, _c("gold", col, mono), 2.5)
	var ir := _c("iron", col, mono)
	_poly([c - sw_d * 3.4 - perp * 5.2, c + sw_d * 3.4 - perp * 5.2, c + sw_d * 3.4 + perp * 5.6, c - sw_d * 3.4 + perp * 5.6], ir)
	for s: float in [-1.0, 1.0]:
		var f := c + perp * 5.6 * s
		_poly([f - sw_d * 4.1 - perp * 1.2, f + sw_d * 4.1 - perp * 1.2, f + sw_d * 4.1 + perp * 1.2, f - sw_d * 4.1 + perp * 1.2], _c("blade", col, mono))
	_line(c - sw_d * 3.4, c + sw_d * 3.6, _c("gold", col, mono), 2.6)
	if not mono:
		_line(c + sw_d * 2.6 - perp * 4.0, c + sw_d * 2.6 + perp * 4.2, ir.lightened(0.25), 0.8)
		_line(c + perp * 6.6 - sw_d * 3.6, c + perp * 6.6 + sw_d * 3.6, _c("blade_hi", col, mono), 0.7)
	_tip = _tp(c + perp * 5.0)


## The Ogre's axe: a felled branch with a slab of notched iron lashed to it.
## "flat" turns the blade side on, as broad as a door.
func _tree_axe(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int, flat: bool) -> void:
	var c := hand + sw_d * 14.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ed := sw_d.rotated(deg_to_rad(-i * 18.0))
			var en := Vector2(-ed.y, ed.x)
			var ec := hand + ed * 14.0
			_poly([ec - ed * 2.0, ec - ed * 5.0 + en * 10.0, ec + ed * 5.0 + en * 10.0, ec + ed * 2.0], Color(1, 1, 0.92, 0.3 / i * col.a))
	var wd := _c("grip", col, mono)
	_line(hand - sw_d * 6.0, hand + sw_d * 5.0, wd, 2.0)
	_line(hand + sw_d * 5.0, c + sw_d * 4.0, wd, 2.5)
	_line(hand + sw_d * 8.0, hand + sw_d * 9.6 - perp * 2.6, wd, 1.2)  # the stub of a twig
	var bl := _c("blade", col, mono)
	var k := 1.25 if flat else 1.0
	var edge := [c - sw_d * 5.8 * k + perp * 8.6, c - sw_d * 3.2 + perp * 10.4, c - sw_d * 1.6 + perp * 9.4, c - sw_d * 0.4 + perp * 11.2, c + sw_d * 2.6 + perp * 11.0, c + sw_d * 3.6 + perp * 9.6, c + sw_d * 5.8 * k + perp * 8.8]
	_poly_safe([c + sw_d * 2.4 - perp * 1.6, c - sw_d * 2.4 - perp * 1.6, c - sw_d * 2.6 + perp * 3.2] + edge + [c + sw_d * 2.6 + perp * 3.2], bl)
	if not mono:
		for i in edge.size() - 1:
			_line(edge[i], edge[i + 1], _c("blade_hi", col, mono), 0.8)
		_circ(c + perp * 5.4 - sw_d * 0.8, 1.0, bl.darkened(0.4))
		_line(c - sw_d * 1.6 + perp * 4.2, c - sw_d * 3.4 + perp * 7.0, _c("rust", col, mono), 0.9)
	for s: float in [-1.6, 0.0, 1.6]:
		_line(c + sw_d * s - perp * 1.6, c + sw_d * (s + 0.5) + perp * 2.0, _c("rope", col, mono), 0.9)
	_tip = _tp(c + perp * 9.0)


## The Hobgoblin's falchion: a heavy chopping blade, widest near the point,
## two teeth filed into its back.
func _falchion(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			_line(hand + sw_d.rotated(deg_to_rad(-i * 18.0)) * 5.0, hand + sw_d.rotated(deg_to_rad(-i * 18.0)) * 17.0, Color(1, 0.95, 0.85, 0.35 / i * col.a), 3.0)
	var bl := _c("blade", col, mono)
	_poly_safe([hand + sw_d * 1.8 + perp * 1.2, hand + sw_d * 8.0 + perp * 1.7, hand + sw_d * 13.5 + perp * 2.9, hand + sw_d * 17.0 + perp * 1.6, hand + sw_d * 19.4 - perp * 1.5,
		hand + sw_d * 14.4 - perp * 1.6, hand + sw_d * 13.4 - perp * 3.2, hand + sw_d * 12.0 - perp * 1.4, hand + sw_d * 10.0 - perp * 1.4, hand + sw_d * 9.0 - perp * 2.8, hand + sw_d * 7.6 - perp * 1.2, hand + sw_d * 1.8 - perp * 1.0], bl)
	if not mono:
		_line(hand + sw_d * 2.4 + perp * 1.0, hand + sw_d * 13.5 + perp * 2.5, _c("blade_hi", col, mono), 0.7)
		_line(hand + sw_d * 13.5 + perp * 2.5, hand + sw_d * 19.0 - perp * 1.2, _c("blade_hi", col, mono), 0.7)
		_line(hand + sw_d * 3.0, hand + sw_d * 12.0 + perp * 0.4, bl.darkened(0.3), 0.6)
	_line(hand - sw_d * 2.8, hand + sw_d * 1.4, _c("grip", col, mono), 1.5)
	_line(hand + sw_d * 1.6 - perp * 2.2, hand + sw_d * 1.6 + perp * 2.6, _c("gold", col, mono), 1.3)
	_circ(hand - sw_d * 3.2, 1.1, _c("gold", col, mono))
	_tip = _tp(hand + sw_d * 19.0)

# ---- the Fairy Lady, the Orc, the Jiangshi and the Gnome Mechanist ----


## Behind the body: the Fairy Lady's wings and hair, the Orc's braid, the
## Jiangshi's queue.
func _batch25_back(sh: Vector2, head: Vector2, fwd: Vector2, up: Vector2, hf: float, p: Dictionary, col: Color, mono: bool) -> void:
	var sw := sin(t * 2.6) * 0.6
	var hc := _c("hair", col, mono)
	if fairylady:
		_swallowtail_wings(sh - fwd * 1.4 - up * 0.8, p, col, mono)
		# golden hair to the waist, lifting at the ends
		_poly_safe([head + Vector2(0.2, -3.6), head + Vector2(-3.8, -1.6), head + Vector2(-5.2 - hf * 0.4, 4.0), head + Vector2(-7.6 - hf * 0.8, 10.0 + sw), head + Vector2(-9.6 - hf, 11.0 + sw),
			head + Vector2(-5.6 - hf * 0.6, 13.4 + sw), head + Vector2(-2.4 - hf * 0.3, 9.0), head + Vector2(-0.4, 2.0)], hc)
		if not mono:
			_line(head + Vector2(-3.0, 1.0), head + Vector2(-6.0 - hf * 0.6, 10.6 + sw), _c("hair2", col, mono), 0.8)
	elif orc:
		# a black braid bound in bone rings
		var prev := head + Vector2(-2.4, -2.6)
		for i in 4:
			var q := head + Vector2(-4.6 - i * 0.7 - hf * 0.25 * (i + 1), -0.6 + i * 3.0 + sw * i * 0.3)
			_line(prev, q, hc, 2.5 - i * 0.3)
			if i % 2 == 1:
				_line(q + Vector2(-1.0, -0.4), q + Vector2(1.0, 0.2), _c("bone", col, mono), 1.1)
			prev = q
	elif jiangshi:
		# the thin queue of a court official, stiff as the rest of him
		_line(head + Vector2(-2.8, 1.0), head + Vector2(-4.4 - hf * 0.5, 13.0 + sw), hc, 1.5)
		_line(head + Vector2(-4.4 - hf * 0.5, 12.6 + sw), head + Vector2(-4.6 - hf * 0.6, 15.4 + sw), _c("tassel", col, mono), 1.3)


## The Fairy Lady's wings: a swallowtail's, folded back behind her, or thrown
## open to both sides by pose key "spread" (0..1). "span" makes them bigger,
## and "eyes" (0..4) lights the eye-spots one after another; where those were
## drawn is kept in _wing_eyes.
func _swallowtail_wings(r: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var spread := clampf(float(p.get("spread", 0.0)), 0.0, 1.0)
	var span := float(p.get("span", 1.0))
	var eyes := float(p.get("eyes", 0.0))
	var beat := float(p.get("beat", 0.5 + 0.5 * sin(t * 3.4)))  # 0 shut, 1 flat open
	var near_w := lerpf(lerpf(0.62, 1.0, beat), 1.0, spread) * span
	var far_w := 0.0
	if spread < 0.5:
		far_w = near_w * 0.72 * (1.0 - spread * 2.0)
	else:
		far_w = -near_w * (spread * 2.0 - 1.0)
	var fore := [Vector2(0, 0), Vector2(3.0, 8.0), Vector2(9.0, 15.5), Vector2(16.0, 19.0), Vector2(18.4, 17.0), Vector2(17.0, 11.0), Vector2(14.6, 5.0), Vector2(8.0, 0.6)]
	var hind := [Vector2(0, 0), Vector2(8.0, 0.8), Vector2(13.4, -1.6), Vector2(14.2, -6.4), Vector2(11.6, -9.6), Vector2(13.4, -17.6), Vector2(11.4, -18.0), Vector2(8.6, -11.4), Vector2(4.4, -10.0)]
	if not mono:
		_wing_eyes = []
	for w: Array in [[far_w, false], [near_w, true]]:
		var wx: float = w[0]
		var near: bool = w[1]
		if absf(wx) < 0.14:
			continue
		var at := func(v: Vector2) -> Vector2:
			return r + Vector2(-v.x * wx, -v.y * span)
		for part in 2:
			var is_fore := part == 1
			var shape: Array = fore if is_fore else hind
			var mid := Vector2(9.6, 10.0) if is_fore else Vector2(6.8, -4.4)
			var rim: Array = []
			var inner: Array = []
			for v: Vector2 in shape:
				rim.append(at.call(v))
				inner.append(at.call(mid + (v - mid) * 0.74))
			_poly_safe(rim, _c("wingrim", col, mono))
			if mono:
				continue
			var base := _c("wing" if is_fore else "wing2", col, mono)
			_poly_safe(inner, base if near or spread > 0.5 else base.darkened(0.25))
			# veins running out from the root, and pale pips along the rim
			for i in range(2, shape.size() - 1):
				var sv: Vector2 = shape[i]
				_line(at.call(mid * 0.35), at.call(mid + (sv - mid) * 0.74), _c("wingrim", col, mono), 0.5 * sqrt(span))
				_circ(at.call(mid + (sv - mid) * 0.87), 0.6 * span, _c("wingpip", col, mono))
			var spot: Vector2 = at.call(Vector2(12.4, 12.2) if is_fore else Vector2(9.8, -5.0))
			var rr := (2.5 if is_fore else 2.0) * span
			_circ(spot, rr, _c("gold", col, mono))
			_circ(spot, rr * 0.7, _c("wingrim", col, mono))
			_circ(spot + Vector2(0.2, -0.2) * span, rr * 0.3, _c("wingpip", col, mono))
			var k := clampf(eyes - _wing_eyes.size(), 0.0, 1.0)
			_wing_eyes.append(_tp(spot))
			if k > 0.0:
				# the eye opens: a gold iris alight round a slit
				_circ(spot, rr * (1.0 + 0.5 * k), Color(1.0, 0.85, 0.3, 0.4 * k * col.a))
				_circ(spot, rr * 0.95 * k, Color(1.0, 0.95, 0.6, col.a))
				_line(spot + Vector2(0, -rr * 0.6 * k), spot + Vector2(0, rr * 0.6 * k), Color(0.1, 0.03, 0.2, col.a), maxf(0.8, rr * 0.3))


## Clothes over the plain trunk and legs.
func _batch25_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 2.4) * 0.5
	var gd := _c("gold", col, mono)
	var sk := _c("skin", col, mono)
	if fairylady:
		# a ball gown: a fitted bodice, then skirts all the way down past her
		# feet, an overskirt open at the front
		var w := hip + up * 2.6
		var hy := hip.y + 12.4
		_poly_safe([w - fwd * 2.1, w + fwd * 2.3, hip + Vector2(4.6, 4.0), Vector2(ff.x * 0.4 + 6.6, hy + sw * 0.6), Vector2(1.0, hy + 1.6), Vector2(-5.0 - cf, hy + 1.0),
			Vector2(-11.0 - cf * 1.8, hy + 0.6 + sw), hip + Vector2(-5.6 - cf * 0.8, 4.6)], _c("gown", col, mono))
		_poly_safe([w - fwd * 2.2, w + fwd * 1.2, hip + Vector2(1.6, 4.8), Vector2(-1.6 - cf * 0.4, hy - 2.0), Vector2(-5.4 - cf, hy - 1.0 + sw), Vector2(-10.0 - cf * 1.8, hy - 1.8 + sw),
			hip + Vector2(-5.8 - cf * 0.8, 4.0)], _c("coat", col, mono))
		if not mono:
			_line(w + fwd * 1.0, hip + Vector2(1.6, 4.8), gd, 0.7)
			_line(hip + Vector2(1.6, 4.8), Vector2(-1.6 - cf * 0.4, hy - 2.0), gd, 0.7)
			_line(Vector2(-1.6 - cf * 0.4, hy - 2.0), Vector2(-5.4 - cf, hy - 1.0 + sw), gd, 0.7)
			_line(Vector2(-5.4 - cf, hy - 1.0 + sw), Vector2(-10.0 - cf * 1.8, hy - 1.8 + sw), gd, 0.7)
			for i in 2:
				_line(hip + Vector2(2.4 + i * 1.2, 4.6), Vector2(1.6 + i * 2.6, hy - 0.4), _c("gown2", col, mono), 0.7)
			_line(hip + Vector2(-2.6, 2.4), Vector2(-7.4 - cf * 1.4, hy - 2.6 + sw), _c("gown2", col, mono), 0.7)
		_poly([sh - fwd * 2.7 - up * 0.2, sh + fwd * 2.9 - up * 0.2, w + fwd * 2.3, w - fwd * 2.1], _c("coat", col, mono))
		_poly([sh - fwd * 2.2 + up * 1.2, sh + fwd * 2.2 + up * 1.2, sh + fwd * 2.8 - up * 0.6, sh - fwd * 2.6 - up * 0.4], sk)  # bare shoulders
		_line(sh - fwd * 2.7 - up * 0.9, sh + fwd * 2.9 - up * 0.9, _c("gown", col, mono), 1.3)
		_line(w - fwd * 2.1, w + fwd * 2.4, gd, 0.9)
		if not mono:
			_circ(sh + fwd * 1.5 - up * 1.0, 0.9, gd)
			_circ(sh + fwd * 1.5 - up * 1.0, 0.5, _c("glow", col, mono))
	elif orc:
		# a bare scarred chest, a fur mantle, a wide belt with an iron plate
		# over a hide kilt, fur boots
		_poly([hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, sh + fwd * (w1 + 0.4) + up * 0.6, sh - fwd * (w1 + 0.2) + up * 0.6], sk)
		if not mono:
			var sk2 := _c("skin2", col, mono)
			_line(sh + fwd * 0.2 - up * 2.6, sh + fwd * (w1 - 0.2) - up * 2.2, sk2, 0.9)
			for i in 2:
				_line(hip + fwd * 0.4 + up * (2.8 + i * 1.5), hip + fwd * (w0 - 0.4) + up * (2.9 + i * 1.5), sk2, 0.6)
			_line(sh + fwd * 1.0 - up * 0.2, sh + fwd * 2.6 - up * 3.8, _c("paint", col, mono), 0.9)  # war paint, two strokes
			_line(sh + fwd * 2.4 - up * 0.2, sh + fwd * 3.6 - up * 3.0, _c("paint", col, mono), 0.8)
		_poly_safe([hip - fwd * (w0 + 0.3) + up * 1.4, hip + fwd * (w0 + 0.4) + up * 1.4, hip + Vector2(w0 + 1.8, 5.4), hip + Vector2(2.2, 4.4), hip + Vector2(0.8 - cf * 0.2, 7.2 + sw), hip + Vector2(-1.4, 4.8),
			hip + Vector2(-w0 - 1.8 - cf * 0.5, 6.6)], _c("coat", col, mono))
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * (w0 + 0.2) + up * 1.2, _c("belt", col, mono), 2.4)
		_circ(hip + fwd * 1.0 + up * 1.0, 1.7, _c("iron", col, mono))
		if not mono:
			_circ(hip + fwd * 1.0 + up * 1.0, 0.7, _c("bone", col, mono))
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(k.lerp(f, 0.35), f + Vector2(0, -1.6), _c("boots", col, mono), 3.4)
			_line(k.lerp(f, 0.22) + Vector2(-2.0, 0), k.lerp(f, 0.22) + Vector2(2.1, 0.2), _c("fur", col, mono), 1.9)
		# the mantle: a wolf's pelt in ragged points over the shoulders
		var fr := _c("fur", col, mono)
		_poly_safe([sh - fwd * (w1 + 1.4) - up * 0.8, sh - fwd * (w1 - 0.2) + up * 2.6, sh - fwd * 0.6 + up * 2.2, sh + fwd * 0.6 + up * 0.2, sh - fwd * 1.0 - up * 1.0], fr)
		for i in 3:
			var q := sh + fwd * (-w1 - 0.4 + i * 1.7)
			_poly([q - fwd * 1.0 - up * 0.2, q + fwd * 1.2 - up * 0.2, q - fwd * 0.4 - up * (2.8 - i * 0.4)], fr)
	elif jiangshi:
		# an official's surcoat over a longer robe with waves along its hem,
		# the rank badge on the chest, court beads
		var hy := hip.y + 7.2
		var x0 := bf.x * 0.5 - 3.4 - cf * 0.5
		var x1 := ff.x * 0.5 + 3.6
		_poly_safe([hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, Vector2(x1, hy + 1.8), Vector2(x0, hy + 2.2)], _c("robe2", col, mono))
		if not mono:
			var waves := [_c("tassel", col, mono), gd, _c("wave", col, mono)]
			for i in 3:
				_line(Vector2(x0 + 0.4, hy + 1.6 - i * 0.9), Vector2(x1 - 0.3, hy + 1.2 - i * 0.9), waves[i], 0.8)
		_poly_safe([sh - fwd * (w1 + 0.1) + up * 0.9, sh + fwd * (w1 + 0.1) + up * 0.9, hip + fwd * (w0 + 0.5), hip + Vector2(w0 + 1.2, 4.6), hip + Vector2(-w0 - 1.4 - cf * 0.5, 4.8), hip - fwd * (w0 + 0.4)], _c("coat", col, mono))
		var m := sh.lerp(hip, 0.5) + fwd * 0.9
		_poly([m - fwd * 2.0 + up * 2.0, m + fwd * 2.0 + up * 2.0, m + fwd * 2.0 - up * 2.0, m - fwd * 2.0 - up * 2.0], gd)
		if not mono:
			_poly([m - fwd * 1.4 + up * 1.4, m + fwd * 1.4 + up * 1.4, m + fwd * 1.4 - up * 1.4, m - fwd * 1.4 - up * 1.4], _c("badge", col, mono))
			_line(m - fwd * 1.0 - up * 0.6, m + fwd * 0.4 + up * 0.9, _c("shirt", col, mono), 0.8)  # a crane on it
			_line(m + fwd * 0.4 + up * 0.9, m + fwd * 1.2 + up * 0.2, _c("shirt", col, mono), 0.6)
			_line(m - up * 2.2, hip + Vector2(0.9, 4.2), _c("coat", col, mono).darkened(0.4), 0.6)
			for i in 6:
				var u := i / 5.0
				_circ((sh - fwd * 2.2 + up * 0.8).lerp(sh + fwd * 2.8 + up * 0.8, u) - up * sin(u * PI) * 2.2, 0.6, _c("tassel", col, mono))
		_line(sh - fwd * 2.0 + up * 1.2, sh + fwd * 2.2 + up * 1.2, _c("shirt", col, mono), 1.3)


## The rear arm, over the trunk.
func _batch25_off(sh: Vector2, bh: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if fairylady:
		_line(sh + Vector2(-1.4, 0), bh, _c("skin2", col, mono), 1.8)
		_circ(bh, 1.1, _c("skin2", col, mono))
	elif orc:
		_line(sh + Vector2(-1.0, 0), bh, _c("skin2", col, mono), 3.0)
		_line(sh.lerp(bh, 0.5), sh.lerp(bh, 0.82), _c("belt", col, mono), 3.2)
		_circ(bh, 1.8, _c("skin2", col, mono))
	elif jiangshi:
		_stiff_arm(sh + Vector2(-1.2, 0.2), bh, p, true, col, mono)


## The front arm, and the front shoulder.
func _batch25_arm(sh: Vector2, hand: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if fairylady:
		# a veil of sleeve hanging off the upper arm
		var e := sh.lerp(hand, 0.45)
		_poly_safe([sh + Vector2(-0.8, 1.0), e + Vector2(0, 0.8), e + Vector2(-2.0, 6.0 + sin(t * 2.8) * 0.6), sh + Vector2(-2.6, 3.4)], _c("gown", col, mono))
		_line(sh + Vector2(0.4, 0), hand, _c("skin", col, mono), 1.9)
		_line(sh.lerp(hand, 0.72), sh.lerp(hand, 0.86), _c("gold", col, mono), 2.0)
		_circ(hand, 1.1, _c("skin", col, mono))
	elif orc:
		var sk := _c("skin", col, mono)
		_line(sh + Vector2(0.4, 0), hand, sk, 3.3)
		_line(sh.lerp(hand, 0.52), sh.lerp(hand, 0.84), _c("iron", col, mono), 3.5)
		_circ(hand, 1.9, sk)
		# an iron pauldron with three spikes
		var c := sh + Vector2(-1.2, 1.0)
		var ir := _c("iron", col, mono)
		for i in 3:
			var v := Vector2.from_angle(deg_to_rad(-178.0 + i * 36.0))
			var n := v.orthogonal()
			_poly([c + v * 2.2 + n, c + v * 2.2 - n, c + v * 5.2], _c("bone", col, mono))
		_poly_safe([c + Vector2(-2.9, 1.6), c + Vector2(-2.5, -1.4), c + Vector2(0.0, -2.6), c + Vector2(2.4, -1.2), c + Vector2(2.6, 1.8)], ir)
		if not mono:
			_line(c + Vector2(-2.5, 1.2), c + Vector2(2.2, 1.4), _c("blade_hi", col, mono), 0.6)
	elif jiangshi:
		_stiff_arm(sh + Vector2(0.4, 0), hand, p, false, col, mono)


## One of the Jiangshi's arms: a wide sleeve, a horseshoe cuff, and a dead
## hand with nails as long as its fingers ("nails" makes them longer).
func _stiff_arm(s: Vector2, h: Vector2, p: Dictionary, back: bool, col: Color, mono: bool) -> void:
	var d := (h - s).normalized() if h.distance_to(s) > 0.1 else Vector2(1, 0)
	var n := d.orthogonal()
	if n.y < 0.0:
		n = -n
	var cl := _c("coat", col, mono)
	if not mono:
		cl = cl.darkened(0.25) if back else cl.lightened(0.08)
	_line(s, h - d * 1.4, cl, 2.9)
	_poly([h - d * 5.0 - n * 1.3, h - d * 0.8 - n * 1.6, h - d * 0.4 + n * 4.2, h - d * 4.4 + n * 2.6], cl)
	_line(h - d * 0.8 - n * 1.6, h - d * 0.4 + n * 3.8, _c("cuff", col, mono), 1.3)
	_circ(h + d * 0.8, 1.4, _c("skin", col, mono))
	var ln := 3.4 + float(p.get("nails", 0.0)) * 3.4
	if not (back and mono):
		for i in 2:
			var o := n * (i * 2.4 - 1.3)
			_line(h + d * 1.2 + o * 0.6, h + d * 2.4 + o, _c("skin", col, mono), 1.1)
			_line(h + d * 2.4 + o, h + d * (2.6 + ln) + o + n * 0.9, _c("nail", col, mono), 0.8)
	if not back:
		_tip = _tp(h + d * (2.0 + ln))


## The three heads.
func _batch25_head(h0: Vector2, hf: float, p: Dictionary, col: Color, mono: bool) -> void:
	var sk := _c("skin", col, mono)
	var hc := _c("hair", col, mono)
	var sw := sin(t * 2.6) * 0.4
	if fairylady:
		var h := h0
		# a moth's antennae, feathered, curling over her brow
		for i in 2:
			var root := h + Vector2(0.4 + i * 1.6, -3.4)
			var prev := root
			for k in 5:
				var u := (k + 1) / 5.0
				var q := root + Vector2((2.6 + i * 3.4) * u * u - hf * 0.3 * u, -11.0 * u + 3.0 * u * u + sw * u)
				_line(prev, q, _c("wingrim", col, mono), 0.8)
				if k < 4:
					if not mono:
						_line(q + Vector2(-0.8, 0.4), q + Vector2(0.9, -0.1), _c("gold", col, mono), 0.6)
				prev = q
			_circ(prev, 0.9, _c("glow", col, mono))
		_circ(h + Vector2(-0.8, -0.8), 3.5, hc)
		_circ(h + Vector2(0.9, 0.4), 2.7, sk)
		_poly_safe([h + Vector2(-3.9, -0.6), h + Vector2(-2.6, -3.8), h + Vector2(0.8, -4.6), h + Vector2(3.6, -2.8), h + Vector2(3.4, -1.2), h + Vector2(1.8, -2.4), h + Vector2(-0.4, -0.8), h + Vector2(-0.8, 3.6), h + Vector2(-3.4, 4.2)], hc)
		_poly([h + Vector2(-0.4, -0.8), h + Vector2(-5.6, -2.4), h + Vector2(-0.6, 1.4)], sk)  # the ear
		_line(h + Vector2(-3.2, -2.0), h + Vector2(3.4, -2.8), _c("gold", col, mono), 0.9)
		_circ(h + Vector2(2.6, -2.9), 0.8, _c("glow", col, mono))
		if not mono:
			_line(h + Vector2(-2.0, -3.4), h + Vector2(1.4, -3.9), _c("hair2", col, mono), 0.7)
			_line(h + Vector2(1.9, -0.9), h + Vector2(1.9, 0.5), _c("eye", col, mono), 1.0)
			_line(h + Vector2(1.2, -1.1), h + Vector2(2.9, -1.2), _c("wingrim", col, mono), 0.5)
			_line(h + Vector2(2.0, 2.0), h + Vector2(3.0, 1.9), _c("blush", col, mono), 0.7)
	elif orc:
		# a heavy jaw thrust out with two tusks, a flat nose, an ear with a
		# ring in it, the skull shaved but for the braid
		var h := h0 + Vector2(1.8, -1.5)
		_poly([h0 + Vector2(-3.4, 4.4), h + Vector2(-2.6, 2.0), h + Vector2(1.6, 3.4), h0 + Vector2(2.4, 4.4)], _c("skin2", col, mono))  # a bull's neck
		_poly([h + Vector2(-1.2, -1.4), h + Vector2(-6.2, -3.4), h + Vector2(-5.0, -1.6), h + Vector2(-1.4, 1.2)], _c("skin2", col, mono))
		_circ(h + Vector2(-0.6, -1.0), 3.6, sk)
		_poly([h + Vector2(-2.8, 0.2), h + Vector2(3.2, -0.4), h + Vector2(4.6, 2.2), h + Vector2(3.6, 4.4), h + Vector2(-0.6, 4.2), h + Vector2(-2.8, 2.4)], sk)
		_poly_safe([h + Vector2(-3.8, -1.8), h + Vector2(-2.8, -4.6), h + Vector2(0.4, -5.4), h + Vector2(2.0, -4.4), h + Vector2(-0.4, -3.8), h + Vector2(-2.4, -1.4)], hc)
		_circ(h + Vector2(3.2, 0.2), 1.1, sk)
		_circ(h + Vector2(-4.6, -1.2), 0.7, _c("gold", col, mono))
		if not mono:
			var sd := _c("skin2", col, mono).darkened(0.25)
			_line(h + Vector2(0.4, -2.0), h + Vector2(3.4, -1.3), sd, 1.2)
			draw_rect(Rect2(_tp(h + Vector2(1.5, -1.2)), Vector2(1.6, 1.0)), _c("eye", col, mono))
			_line(h + Vector2(0.6, 2.1), h + Vector2(4.2, 2.0), sd.darkened(0.3), 0.9)
			_line(h + Vector2(0.0, -0.4), h + Vector2(0.8, 1.4), _c("paint", col, mono), 0.9)
		_poly([h + Vector2(0.9, 2.8), h + Vector2(2.2, 2.8), h + Vector2(1.2, 0.0)], _c("bone", col, mono))
		_poly([h + Vector2(3.1, 2.6), h + Vector2(4.4, 2.6), h + Vector2(4.2, 0.2)], _c("bone", col, mono))
	elif jiangshi:
		# a corpse's face under a mandarin's winter hat, and the paper seal
		# hung over it ("tag": 1 stuck down, 0 gone; "wild" 0..1 lights the eyes)
		var h := h0
		var tag := clampf(float(p.get("tag", 1.0)), 0.0, 1.0)
		var wild := clampf(float(p.get("wild", 0.0)), 0.0, 1.0)
		_circ(h + Vector2(-0.2, -0.2), 3.3, sk)
		_poly([h + Vector2(-1.8, 0.6), h + Vector2(3.2, 0.4), h + Vector2(2.6, 3.6), h + Vector2(0.4, 4.0)], sk)
		if not mono:
			_line(h + Vector2(0.6, 1.2), h + Vector2(1.2, 2.8), _c("skin2", col, mono), 0.9)  # a sunken cheek
			_circ(h + Vector2(1.9, -0.4), 1.2, Color(0.12, 0.08, 0.16, col.a))
			_circ(h + Vector2(2.0, -0.4), 0.7 + 0.2 * wild, _c("eye", col, mono).lerp(Color(1.0, 0.15, 0.1, col.a), wild))
			if wild > 0.0:
				_circ(h + Vector2(2.0, -0.4), 2.4 * wild, Color(1.0, 0.2, 0.1, 0.35 * col.a))
			_line(h + Vector2(1.6, 2.3), h + Vector2(3.0, 2.2), Color(0.2, 0.05, 0.1, col.a), 0.8 + wild * 0.7)
		for x: float in [1.7, 2.7]:
			_poly([h + Vector2(x - 0.4, 2.2), h + Vector2(x + 0.4, 2.2), h + Vector2(x, 4.2)], _c("bone", col, mono))
		# the hat: an upturned black brim, a red crown, a finial, a plume behind
		_line(h + Vector2(-1.0, -5.6), h + Vector2(-8.6 - hf * 0.6, -3.2 + sw), _c("plume", col, mono), 1.5)
		_poly_safe([h + Vector2(-3.2, -2.6), h + Vector2(-1.6, -6.0), h + Vector2(0.4, -7.0), h + Vector2(2.4, -5.8), h + Vector2(3.8, -2.8)], _c("tassel", col, mono))
		_poly_safe([h + Vector2(-4.8, -4.4), h + Vector2(-3.4, -1.6), h + Vector2(3.6, -1.8), h + Vector2(5.2, -4.6), h + Vector2(3.0, -3.4), h + Vector2(-2.8, -3.2)], _c("hatbrim", col, mono))
		_line(h + Vector2(0.4, -7.0), h + Vector2(0.4, -8.4), _c("gold", col, mono), 1.0)
		_circ(h + Vector2(0.4, -8.8), 1.0, _c("finial", col, mono))
		if tag > 0.02:
			var a := h + Vector2(3.0, -2.6)
			var flap := Vector2(1.0 + absf(sw) * 1.4 + hf * 0.35, 7.6 * tag)
			_poly_safe([a + Vector2(-1.5, 0.0), a + Vector2(1.3, -0.1), a + Vector2(1.5, 0) + flap, a + Vector2(-1.5, 0.3) + flap], _c("paper", col, mono))
			if not mono:
				var ink := _c("ink", col, mono)
				_line(a + Vector2(0, 0.8), a + flap * 0.85, ink, 0.6)
				for k in 3:
					var q := a + flap * (0.25 + k * 0.25)
					_line(q + Vector2(-0.9, 0), q + Vector2(0.9, -0.2), ink, 0.6)


## What the front hand holds. (The Jiangshi has only his nails.)
func _batch25_weapon(hand: Vector2, sw_d: Vector2, perp: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if orc:
		_orc_axe(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif fairylady:
		# nothing but a light, held over her open palm
		var c := hand + Vector2(1.4, -2.6 + sin(t * 4.0) * 0.5)
		if not mono:
			var g := _c("glow", col, mono)
			var r := 3.6 if p.get("open", false) else 2.2
			_circ(c, r * 1.9, Color(g.r, g.g, g.b, 0.22 * col.a))
			_circ(c, r, Color(g.r, g.g, g.b, 0.6 * col.a))
			_circ(c, r * 0.5, Color(1, 1, 1, col.a))
		_tip = _tp(c)


## The Orc's axe: black iron, one huge horned blade with a bright edge, a
## spike behind it, a haft wound in hide.
func _orc_axe(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var c := hand + sw_d * 13.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ed := sw_d.rotated(deg_to_rad(-i * 18.0))
			var en := Vector2(-ed.y, ed.x)
			var ec := hand + ed * 13.0
			_poly([ec - ed * 2.0, ec - ed * 6.0 + en * 8.0, ec + ed * 7.0 + en * 8.0, ec + ed * 2.0], Color(1, 0.9, 0.85, 0.32 / i * col.a))
	_line(hand - sw_d * 5.0, c + sw_d * 2.6, _c("grip", col, mono), 1.8)
	_circ(hand - sw_d * 5.4, 1.2, _c("iron", col, mono))
	_poly([c - sw_d * 1.4 - perp * 0.8, c + sw_d * 1.4 - perp * 0.8, c + sw_d * 0.2 - perp * 5.6], _c("blade", col, mono))
	var edge := [c - sw_d * 8.0 + perp * 6.2, c - sw_d * 5.0 + perp * 8.6, c - sw_d * 1.0 + perp * 9.8, c + sw_d * 3.4 + perp * 9.2, c + sw_d * 8.4 + perp * 5.6]
	_poly_safe([c + sw_d * 2.6 - perp * 1.2, c - sw_d * 2.4 - perp * 1.2, c - sw_d * 2.6 + perp * 3.0] + edge + [c + sw_d * 2.8 + perp * 3.2], _c("blade", col, mono))
	if not mono:
		for i in edge.size() - 1:
			_line(edge[i], edge[i + 1], _c("blade_hi", col, mono), 1.0)
		_line(c - sw_d * 1.2 + perp * 3.4, c - sw_d * 2.2 + perp * 6.6, _c("paint", col, mono), 0.8)
		_line(c + sw_d * 1.0 + perp * 3.4, c + sw_d * 1.8 + perp * 6.8, _c("paint", col, mono), 0.8)
		for s: float in [1.0, 3.0]:
			_line(hand + sw_d * (s + 1.6) - perp * 0.9, hand + sw_d * (s + 2.4) + perp * 0.9, _c("coat", col, mono), 0.8)
	_tip = _tp(c + perp * 8.0)


## The Gnome Mechanist in her machine: the whole body is drawn here. A round
## hull on two backward-kneed legs, the gnome in an open cockpit on top, a
## clamp on the far arm and a drill on the near one. Pose keys of its own:
## "arm" / "ext" aim and push out the drill, "claw" / "cext" / "grip" the clamp,
## "spin" 0..1 turns the drill, "legs" runs the legs out (figure px), "charge"
## 0..1 lights the core, "jet" 0..1 fires the thrusters, "cheer" throws her
## fist up, "dead" puts it all out. Where the core is gets kept in _core.
func _gnome_mech(p: Dictionary, col: Color, mono: bool) -> void:
	var lean := deg_to_rad(float(p["lean"]) * 0.5)
	var cr := clampf(float(p["crouch"]), 0.0, 11.0) * 0.75
	var ex := float(p.get("legs", 0.0))
	var st := clampf(float(p["stance"]), 2.0, 13.0) * 0.75
	var dead: bool = p.get("dead", false)
	var ch := clampf(float(p.get("charge", 0.0)), 0.0, 1.0)
	var hf := float(p.get("hair", 0.0))
	var hum := 0.0 if dead else sin(t * 9.0) * 0.25
	var hip := Vector2(0, -13.0 + cr - ex)
	var b := hip + Vector2(0, -8.6 + hum)
	# a point on the hull; it is a good deal broader than it is high
	var H := func(v: Vector2) -> Vector2:
		return b + Vector2(v.x * 1.32, v.y).rotated(lean)
	var hull := _c("hull", col, mono)
	var hull2 := _c("hull2", col, mono)
	var br := _c("brass", col, mono)
	var ir := _c("iron", col, mono)
	var g := _c("glow", col, mono)
	# the clamp, behind everything
	var cv := Vector2.from_angle(deg_to_rad(float(p.get("claw", -10.0))))
	var cs: Vector2 = H.call(Vector2(-1.0, -3.0))
	var cw := cs + cv * (15.0 + float(p.get("cext", 0.0)))
	var el := cs.lerp(cw, 0.5) + Vector2(-cv.y, cv.x) * 2.4
	_line(cs, el, ir, 3.0)
	_line(el, cw, ir, 2.4)
	_circ(el, 1.9, br)
	_circ(cw, 2.3, hull2)
	var gp := deg_to_rad(lerpf(48.0, 12.0, clampf(float(p.get("grip", 0.0)), 0.0, 1.0)))
	for s: float in [-1.0, 1.0]:
		var k1 := cw + cv.rotated(gp * s) * 5.0
		_line(cw + cv * 1.2, k1, br, 2.2)
		_line(k1, k1 + cv.rotated(-0.5 * s) * 3.8, br, 1.7)
	# legs, far then near
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var top := hip + Vector2(s * 5.0 - 0.8, -1.0)
		var foot := Vector2(s * (st + 2.0) - 0.8, 0.0)
		var c1 := ir if mono or i == 1 else ir.darkened(0.25)
		var c2 := hull if mono or i == 1 else hull.darkened(0.3)
		if ex > 2.0:
			# run out like a telescope: three tubes, a collar at each joint
			for k in 3:
				_line(top.lerp(foot, k / 3.0), top.lerp(foot, (k + 1) / 3.0 - 0.02), c1 if mono or k != 1 else c1.lightened(0.2), 4.0 - k * 0.8)
			for k in 2:
				var q := top.lerp(foot, (k + 1) / 3.0)
				_line(q + Vector2(-2.4, 0), q + Vector2(2.4, 0), br, 1.8)
		else:
			var knee := top.lerp(foot, 0.42) + Vector2(-4.8 - cr * 0.35, 0.2)
			_line(top, knee, c1, 3.4)
			_line(knee, foot + Vector2(-0.6, -2.4), c2, 4.6)
			_circ(knee, 2.5, br)
		_poly([foot + Vector2(-4.6, 0.9), foot + Vector2(-3.6, -2.6), foot + Vector2(2.6, -3.2), foot + Vector2(6.8, -1.1), foot + Vector2(6.8, 0.9)], c2)
		if not mono:
			_line(foot + Vector2(-4.0, 0.5), foot + Vector2(6.2, 0.5), br.darkened(0.2), 0.8)
			var jet := float(p.get("jet", 0.0))
			if jet > 0.0:
				var fl := (6.0 + absf(sin(t * 40.0 + i)) * 4.0) * jet
				_poly([foot + Vector2(-2.2, 1.2), foot + Vector2(3.2, 1.2), foot + Vector2(0.5, 1.2 + fl)], Color(1.0, 0.6, 0.2, 0.9 * col.a))
				_poly([foot + Vector2(-1.0, 1.2), foot + Vector2(2.0, 1.2), foot + Vector2(0.5, 1.2 + fl * 0.6)], Color(1.0, 0.95, 0.7, col.a))
	# two exhaust stacks on the back
	for i in 2:
		var e0: Vector2 = H.call(Vector2(-6.6 + i * 2.6, -6.0))
		var e1: Vector2 = H.call(Vector2(-8.4 + i * 2.4, -13.0 - i * 1.4))
		_line(e0, e1, ir, 2.2)
		_line(e1 + Vector2(-1.3, 0), e1 + Vector2(1.3, 0), br, 1.5)
		if not mono:
			for k in 2:
				var u := fmod(t * (0.7 + ch) + k * 0.5 + i * 0.25, 1.0)
				var smoke := Color(0.25, 0.22, 0.25, (1.0 - u) * 0.8 * col.a) if dead else Color(0.85, 0.85, 0.9, (1.0 - u) * 0.4 * col.a)
				_circ(e1 + Vector2(-u * 4.0 - hf * u, -1.0 - u * 7.0), 0.8 + u * 1.8, smoke)
	# the gnome, down to the waist in the cockpit
	var cheer: bool = p.get("cheer", false)
	var gh: Vector2 = H.call(Vector2(0.8, -12.4))
	var gs: Vector2 = H.call(Vector2(0.4, -9.2))
	if dead:
		gh += Vector2(2.4, 1.8)  # slumped over the controls
	_line(gs + Vector2(-3.6, 1.4), gs + Vector2(-4.2, -6.0), _c("belt", col, mono), 2.2)  # the back of her seat
	_poly([gs + Vector2(-2.2, 2.6), gs + Vector2(-1.7, -1.2), gs + Vector2(1.6, -1.2), gs + Vector2(2.2, 2.6)], _c("tunic", col, mono))
	_gnome_pilot(gh, hf, cheer, col, mono)
	var lv: Vector2 = H.call(Vector2(5.0, -9.4))
	if cheer:
		_line(gs + Vector2(1.6, -0.4), gs + Vector2(4.6, -4.2), _c("tunic", col, mono), 1.4)
		_circ(gs + Vector2(4.8, -4.8), 1.0, _c("skin", col, mono))
	else:
		_line(lv + Vector2(0, 1.6), lv + Vector2(0.6, -1.6), ir, 0.9)
		_circ(lv + Vector2(0.7, -1.8), 0.9, _c("tassel", col, mono))
		_line(gs + Vector2(1.0, -0.2), lv + Vector2(0.2, -0.6), _c("tunic", col, mono), 1.4)
		_circ(lv + Vector2(0.2, -0.8), 1.0, _c("skin", col, mono))
	# the hull
	var body: Array = []
	for v: Vector2 in [Vector2(-8.6, -4.6), Vector2(-5.4, -8.2), Vector2(5.6, -8.2), Vector2(9.2, -4.8), Vector2(9.8, 1.2), Vector2(7.0, 6.6), Vector2(-5.6, 6.6), Vector2(-9.2, 2.2)]:
		body.append(H.call(v))
	_poly(body, hull)
	if not mono:
		_poly([H.call(Vector2(-9.0, 1.6)), H.call(Vector2(9.6, 1.6)), H.call(Vector2(7.0, 6.6)), H.call(Vector2(-5.6, 6.6))], hull2)
		_line(H.call(Vector2(-5.0, -7.0)), H.call(Vector2(4.8, -7.0)), hull.lightened(0.3), 0.9)
		# a warning stripe round the middle
		for i in 7:
			var x := -8.2 + i * 2.4
			_poly([H.call(Vector2(x, 3.4)), H.call(Vector2(x + 1.2, 3.8)), H.call(Vector2(x + 2.2, 1.2)), H.call(Vector2(x + 1.0, 1.2))], _c("stripe", col, mono))
		for v: Vector2 in [Vector2(-7.0, -3.6), Vector2(-7.2, 0.0), Vector2(-3.4, -5.6), Vector2(7.8, -5.0)]:
			_circ(H.call(v), 0.5, br)
	_line(H.call(Vector2(-5.8, -8.2)), H.call(Vector2(6.0, -8.2)), br, 1.7)  # the cockpit's rim
	# a glass bubble over her, cracked and dark once the machine is out of it
	var dome: Array = []
	for i in 11:
		var v := Vector2.from_angle(PI + i * PI / 10.0)
		dome.append(H.call(Vector2(v.x * 6.0 + 0.2, v.y * 11.4 - 8.4)))
	if not mono:
		_poly(dome, Color(0.3, 0.25, 0.35, 0.5 * col.a) if dead else Color(0.75, 0.95, 1.0, 0.2 * col.a))
		for i in range(6, 9):
			_line((dome[i] as Vector2).lerp(gs, 0.16), (dome[i + 1] as Vector2).lerp(gs, 0.16), Color(1, 1, 1, 0.8 * col.a), 0.9)
	for i in 10:
		_line(dome[i], dome[i + 1], _c("glass", col, mono), 0.8)
	# the core, behind its porthole
	var cq: Vector2 = H.call(Vector2(6.2, -2.6))
	_circ(cq, 3.2, br)
	if not mono:
		_circ(cq, 2.3, g.darkened(0.75) if dead else g)
		if not dead:
			_circ(cq, 1.1 + ch * 0.8, Color(1, 1, 1, col.a))
			_circ(cq, 3.6 + ch * 4.0 + hum, Color(g.r, g.g, g.b, (0.22 + 0.25 * ch) * col.a))
		_core = _tp(cq)
	# the drill, over everything
	var av := Vector2.from_angle(deg_to_rad(float(p["arm"])))
	var an := Vector2(-av.y, av.x)
	var ds: Vector2 = H.call(Vector2(-1.4, -1.0))
	var dw := ds + av * (11.0 + float(p.get("ext", 0.0)))
	_line(ds, dw, ir, 3.0)
	if not mono:
		_line(ds + an * 0.6, dw + an * 0.6, ir.lightened(0.3), 0.8)
	_circ(ds, 4.1, hull2)
	_circ(ds, 2.0, br)
	_poly([dw - av * 1.6 - an * 3.2, dw + av * 1.8 - an * 4.2, dw + av * 1.8 + an * 4.2, dw - av * 1.6 + an * 3.2], br)
	var tip := dw + av * 14.0
	_poly([dw + av * 1.8 - an * 3.7, tip, dw + av * 1.8 + an * 3.7], _c("blade", col, mono))
	if not mono:
		var tw := fmod(t * 5.0 * float(p.get("spin", 0.0)), 1.0)
		for k in 4:
			var u := (k + tw) / 4.0
			var r := 3.7 * (1.0 - u)
			var q := dw + av * (1.8 + 12.2 * u)
			_line(q - an * r, q + av * 1.8 * (1.0 - u) + an * r, _c("grip", col, mono), 0.8)
		_line(dw + av * 2.2 - an * 3.0, tip - an * 0.2, _c("blade_hi", col, mono), 0.7)
	_tip = _tp(tip)


const PILOT := 0.74  # she is small even for her machine


## The gnome at the controls: pink plaits, round goggles, a mustard hat as
## tall as the rest of her.
func _gnome_pilot(h: Vector2, hf: float, cheer: bool, col: Color, mono: bool) -> void:
	var sk := _c("skin", col, mono)
	var hc := _c("hair", col, mono)
	var sw := sin(t * 3.0) * 0.5
	_circ(h + PILOT * Vector2(-0.8, 0.0), PILOT * (3.0), hc)
	for i in 2:
		_circ(h + PILOT * Vector2(-3.2 - i * 0.9 - hf * 0.3, 1.8 + i * 1.8 + sw * 0.3 * i), PILOT * (1.3 - i * 0.2), hc)
	_circ(h + PILOT * Vector2(-5.0 - hf * 0.4, 5.0 + sw * 0.5), PILOT * (0.8), _c("tassel", col, mono))
	_circ(h + PILOT * Vector2(0.5, 0.3), PILOT * (2.7), sk)
	_poly([h + PILOT * Vector2(-0.8, -0.2), h + PILOT * Vector2(-4.2, -1.4), h + PILOT * Vector2(-0.8, 1.3)], sk)
	_circ(h + PILOT * Vector2(3.2, 0.7), PILOT * (1.1), _c("nose", col, mono))
	var ht := _c("hat", col, mono)
	_poly_safe([h + PILOT * Vector2(-3.8, -1.2), h + PILOT * Vector2(3.8, -1.8), h + PILOT * Vector2(2.0, -5.2), h + PILOT * Vector2(0.2, -8.6), h + PILOT * Vector2(-3.2 - hf * 0.5, -10.6 + sw), h + PILOT * Vector2(-2.6, -7.0), h + PILOT * Vector2(-3.2, -4.0)], ht)
	_line(h + PILOT * Vector2(-3.7, -1.7), h + PILOT * Vector2(3.6, -2.3), _c("belt", col, mono), 1.3)
	if not mono:
		_line(h + PILOT * Vector2(-2.0, -3.6), h + PILOT * Vector2(-1.2, -6.4), ht.lightened(0.3), 0.7)
		_line(h + PILOT * Vector2(1.4, 2.0), h + PILOT * Vector2(2.6, 1.8 if cheer else 2.0), Color(0.5, 0.1, 0.12, col.a), 1.2 if cheer else 0.6)
	_circ(h + PILOT * Vector2(1.7, -0.3), PILOT * (1.6), _c("brass", col, mono))
	_circ(h + PILOT * Vector2(1.8, -0.3), PILOT * (1.0), _c("lens", col, mono))
	_eye = _tp(h + PILOT * Vector2(1.8, -0.3))


# ---- the Wyrm, the Troll, the Cave Elf and the Holiday Elf ----


const WYRM_JOINTS := 24  # points along its spine, head to tail tip
const WYRM_STEP := 3.5  # how far apart they are


## The Wyrm's spine at rest in pose p, head first, evenly spaced, in figure
## space: the neck reared in an S, the body hung in the air in waves behind.
func wyrm_rest(p: Dictionary) -> Array:
	var rise := float(p.get("rise", 0.0))
	var dip := float(p.get("dip", 0.0))
	var down := float(p.get("down", 0.0))
	var lunge := float(p.get("lunge", 0.0))
	var wv := 2.6 if p.get("gallop", false) else 1.2
	var sp := 9.0 if p.get("gallop", false) else 2.4
	var hd := Vector2(19.0 + lunge * 1.3 + dip * 3.0 - rise * 5.0, -35.0 - rise * 6.0 + dip * 11.0)
	var ctrl := [hd, hd + Vector2(-5.5, -1.0), Vector2(9.0 + lunge * 0.6, -28.0 + dip * 4.0 - rise * 3.0), Vector2(11.0 + lunge * 0.4, -18.5), Vector2(4.0, -12.5), Vector2(-5.0, -14.5),
		Vector2(-12.0, -22.0), Vector2(-20.0, -24.0), Vector2(-26.0, -17.0), Vector2(-33.0, -13.0), Vector2(-39.0, -18.0), Vector2(-42.0, -25.0)]
	var flat := [Vector2(27, -4), Vector2(21, -3.4), Vector2(14, -4), Vector2(7, -4.4), Vector2(0, -4), Vector2(-7, -4.6), Vector2(-14, -4), Vector2(-21, -4.2), Vector2(-28, -3.4), Vector2(-35, -3), Vector2(-42, -2.4), Vector2(-48, -2)]
	for i in ctrl.size():
		ctrl[i] = (ctrl[i] as Vector2) + Vector2(0, sin(t * sp - i * 0.8) * wv * (0.4 if i < 2 else 1.0))
		ctrl[i] = (ctrl[i] as Vector2).lerp(flat[i], down)
	return wyrm_space(wyrm_curve(ctrl), WYRM_JOINTS, WYRM_STEP)


## A smooth curve through the points.
static func wyrm_curve(ctrl: Array) -> Array:
	var out := []
	for i in ctrl.size() - 1:
		var p0: Vector2 = ctrl[maxi(0, i - 1)]
		var p1: Vector2 = ctrl[i]
		var p2: Vector2 = ctrl[i + 1]
		var p3: Vector2 = ctrl[mini(ctrl.size() - 1, i + 2)]
		for k in 8:
			out.append(p1.cubic_interpolate(p2, p0, p3, k / 8.0))
	out.append(ctrl[ctrl.size() - 1])
	return out


## n points evenly "step" apart along a line of points, from its first on. If
## the line is too short it runs on straight.
static func wyrm_space(line: Array, n: int, step: float) -> Array:
	var out := [line[0]]
	var at: Vector2 = line[0]
	var want := step
	var i := 1
	while out.size() < n:
		if i >= line.size():
			var d: Vector2 = ((line[line.size() - 1] as Vector2) - (line[line.size() - 2] as Vector2)).normalized()
			out.append((out[out.size() - 1] as Vector2) + d * step)
			continue
		var b: Vector2 = line[i]
		var gap := at.distance_to(b)
		if gap >= want:
			at = at.lerp(b, want / gap)
			out.append(at)
			want = step
		else:
			want -= gap
			at = b
			i += 1
	return out


## The Wyrm: a long golden serpent dragon with four short legs, antlers, a red
## mane and crest, whiskers, and a pearl in its claw. Beast pose keys, plus
## "spine" (WYRM_JOINTS points, head first, to fly or coil along), "gaps" (one
## bool a joint: that stretch of it is hidden) and "nopearl".
func _wyrm(p: Dictionary, col: Color, mono: bool) -> void:
	var sc := _c("horse", col, mono)
	var sc2 := _c("horse2", col, mono)
	var bel := _c("belly", col, mono)
	var red := _c("mane", col, mono)
	var flying := p.has("spine")
	var pts: Array = p["spine"] if flying else wyrm_rest(p)
	var gaps: Array = p.get("gaps", [])
	var n := pts.size()
	var ds := []
	var vs := []  # which way the belly faces
	var ws := []
	for i in n:
		var d: Vector2 = ((pts[mini(n - 1, i + 1)] as Vector2) - (pts[maxi(0, i - 1)] as Vector2)).normalized()
		if d == Vector2.ZERO:
			d = Vector2(-1, 0)
		var v := Vector2(d.y, -d.x)
		if v.y < -0.35:
			v = -v  # never belly up
		ds.append(d)
		vs.append(v)
		var u := i / float(n - 1)
		ws.append(lerpf(5.0, 7.0, smoothstep(0.0, 0.3, u)) if u < 0.45 else lerpf(7.0, 1.4, smoothstep(0.45, 1.0, u)))
	var hid := func(i: int) -> bool: return i < gaps.size() and bool(gaps[i])
	# the far legs
	var fore := int(n * 0.3)
	var hind := int(n * 0.6)
	for i: int in [fore - 1, hind - 1]:
		if not hid.call(i):
			_wyrm_leg(pts[i], ds[i], vs[i], p, i * 1.0, sc2, col, mono)
	# a flame for a tail
	if not hid.call(n - 1):
		var e: Vector2 = pts[n - 1]
		var ed: Vector2 = ds[n - 1]
		for k in 3:
			var f := ed.rotated((k - 1) * 0.6 + sin(t * 4.0 + k) * 0.12)
			_poly([e - f.orthogonal() * 1.5, e + f * (9.0 if k == 1 else 6.5), e + f.orthogonal() * 1.5], red)
	# the crest along the back
	for i in range(2, n - 1):
		if hid.call(i):
			continue
		var d: Vector2 = ds[i]
		var v: Vector2 = vs[i]
		var q: Vector2 = (pts[i] as Vector2) - v * float(ws[i]) * 0.36
		_poly([q - d * 1.7, q + d * 1.7, q + d * 2.4 - v * (3.0 if i % 2 == 0 else 2.2)], red)
	for i in n - 1:
		if hid.call(i) or hid.call(i + 1):
			continue
		_line(pts[i], pts[i + 1], sc, (float(ws[i]) + float(ws[i + 1])) * 0.5)
	if not mono:
		for i in range(1, n - 1):
			if hid.call(i) or hid.call(i + 1):
				continue
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var d: Vector2 = ds[i]
			var v: Vector2 = vs[i]
			var w: float = ws[i]
			_line(a + v * w * 0.3, b + (vs[i + 1] as Vector2) * float(ws[i + 1]) * 0.3, bel, w * 0.34)
			# a scale, and a ring across the belly
			var c := a.lerp(b, 0.5) - v * w * 0.14
			_line(c - d * 0.9 - v * w * 0.16, c + d * 0.6, sc2, 0.7)
			_line(c - d * 0.9 + v * w * 0.16, c + d * 0.6, sc2, 0.7)
			_line(a + v * w * 0.18, a + v * w * 0.46, sc2, 0.4)
	for i: int in [hind, fore]:
		if hid.call(i):
			continue
		var foot := _wyrm_leg(pts[i], ds[i], vs[i], p, i + 2.0, sc, col, mono)
		if i == fore and not p.get("nopearl", false):
			var c := foot + Vector2(0.6, 1.0)
			if not mono:
				var g := _c("glow", col, mono)
				draw_circle(_tp(c), 4.2 + sin(t * 4.0) * 0.5, Color(g.r, g.g, g.b, 0.3 * col.a))
			_circ(c, 2.1, _c("pearl", col, mono))
			if not mono:
				_circ(c + Vector2(-0.6, -0.7), 0.7, Color(1, 1, 1, col.a))
	if not hid.call(0):
		_wyrm_head(pts[0], ds[0], flying, p, col, mono)


## One of the Wyrm's legs, hung off its belly at "a": a haunch, a shin and
## three claws. "paw" (0..1) reaches it forward. Returns where the foot is.
func _wyrm_leg(a: Vector2, d: Vector2, v: Vector2, p: Dictionary, ph: float, c: Color, col: Color, mono: bool) -> Vector2:
	var paw := float(p.get("paw", 0.0))
	var quick: bool = p.get("gallop", false) or p.has("spine")
	var sw := sin(t * (10.0 if quick else 2.2) + ph) * (0.22 if quick else 0.08)
	var knee := a + (v * 5.4 + d * (1.8 - paw * 5.0)).rotated(sw)
	var foot := knee + (v * 2.6 - d * (3.2 + paw * 3.0)).rotated(sw)
	_poly([knee - d * 0.6, knee + d * 1.4, knee + d * 4.4 - v * 1.2], _c("mane", col, mono))  # a tuft at the elbow
	_line(a, knee, c, 3.6)
	_line(knee, foot, c, 2.5)
	for k in 3:
		_line(foot, foot + (-d * 2.2 + v * (k * 1.5 - 0.4)), _c("claw", col, mono), 0.9)
	return foot


## The Wyrm's head: antlers, bushy brows, a long snout with a bulb of a nose,
## fangs, a beard and two whiskers that never hang still.
func _wyrm_head(h: Vector2, back: Vector2, flying: bool, p: Dictionary, col: Color, mono: bool) -> void:
	var maw := float(p.get("maw", 0.0))
	var hd := -back if flying else Vector2.from_angle(float(p.get("dip", 0.0)) * 0.5 - float(p.get("rise", 0.0)) * 0.15 - float(p.get("howl", 0.0)) * 0.7 + float(p.get("down", 0.0)) * 0.1)
	var up := Vector2(hd.y, -hd.x)
	if up.y > 0.35:
		up = -up
	var z := 1.12
	var H := func(x: float, y: float) -> Vector2: return h + (hd * x + up * y) * z
	var sc := _c("horse", col, mono)
	var red := _c("mane", col, mono)
	var horn := _c("horn", col, mono)
	var sw := sin(t * 3.4)
	# the mane, in locks of flame
	for k in 5:
		var y0 := 3.6 - k * 1.9
		_poly([H.call(0.6, y0 + 1.4), H.call(-0.4, y0 - 1.4), H.call(-9.5 + absf(k - 2) * 1.4, y0 * 1.9 + 1.0 + sin(t * 3.4 - k * 0.8) * 1.1)], red)
	# antlers, the far one first
	for k in 2:
		var o := 2.2 if k == 0 else 0.0
		var hc := horn.darkened(0.3) if k == 0 and not mono else horn
		_line(H.call(0.2 + o, 3.0), H.call(-2.8 + o, 7.0), hc, 1.5)
		_line(H.call(-2.8 + o, 7.0), H.call(-6.6 + o, 9.4), hc, 1.2)
		_line(H.call(-2.8 + o, 7.0), H.call(-2.0 + o, 10.4), hc, 1.1)
		_line(H.call(-4.6 + o, 8.2), H.call(-5.0 + o, 11.0), hc, 0.9)
	var jd: Vector2 = (hd * cos(maw * 0.75) - up * sin(maw * 0.75)) * z
	var jn: Vector2 = (up * cos(maw * 0.75) + hd * sin(maw * 0.75)) * z
	var hinge: Vector2 = H.call(1.4, -0.8)
	if maw > 0.15 and not mono:
		_poly([hinge, H.call(10.2, 0.2), hinge + jd * 7.6], Color(0.5, 0.08, 0.1, col.a))
		for k in 2:
			var b := hinge + jd * (6.4 - k * 2.2)
			_poly([b - jd * 0.5, b + jd * 0.5, b + jn * 2.2], Color(1, 0.98, 0.9, col.a))
	# a beard under the jaw
	for k in 3:
		var b := hinge + jd * (2.0 + k * 1.8) - jn * 1.4
		_poly([b - jd * 1.0, b + jd * 1.0, b - jn * (3.4 + k * 0.8) - hd * (1.8 + sw * 0.5)], red)
	_poly([hinge + jn * 0.6, hinge + jd * 8.0 + jn * 0.2, hinge + jd * 7.4 - jn * 1.5, hinge - jn * 2.0], _c("belly", col, mono))
	_circ(h, 4.3 * z, sc)
	_poly_safe([H.call(0.4, 4.0), H.call(5.4, 2.8), H.call(9.0, 3.2), H.call(11.0, 1.8), H.call(10.8, -0.2), H.call(1.4, -1.2)], sc)
	_circ(H.call(9.6, 2.0), 1.7 * z, sc)
	if not mono:
		_circ(H.call(10.4, 1.7), 0.55, _c("horse2", col, mono))
		_line(H.call(2.6, -0.5), H.call(10.4, 0.1), _c("horse2", col, mono), 0.6)
		for k in 2:
			var f: Vector2 = H.call(8.8 - k * 3.0, -0.1)
			_poly([f - hd * 0.8, f + hd * 0.8, f - up * (2.8 - k * 0.9)], Color(1, 0.98, 0.9, col.a))
	var eye: Vector2 = H.call(3.5, 2.0)
	_eye = _tp(eye)
	if not mono:
		_circ(eye, 1.4, Color(1, 1, 0.94, col.a))
		draw_rect(Rect2(_tp(eye) - Vector2(0.2, 0.5), Vector2(1, 1)), _c("eye", col, mono))
	_poly([H.call(5.6, 3.1), H.call(2.4, 2.8), H.call(0.0, 6.0 + sw * 0.4)], red)
	# whiskers
	for k in 2:
		var prev: Vector2 = H.call(9.4, 0.8)
		for i in 7:
			var u := (i + 1) / 7.0
			var q: Vector2 = H.call(9.4 + sin(u * PI) * (4.6 - k * 2.6) - u * u * (9.0 + k * 3.0), 0.8 - u * (7.0 + k * 1.6) + sin(t * 3.6 - u * 4.0 + k * 1.7) * 1.5 * u)
			_line(prev, q, _c("whisker", col, mono), 0.9 - u * 0.3)
			prev = q
	_tip = _tp(H.call(10.6, -0.4))


## How the Troll stands where the horn stances don't suit him: his knuckles
## hang by the ground, and his head is low already.
const TROLL_POSES := {
	"idle": {"lean": 12, "crouch": 3, "stance": 7, "arm": 58}, "ready": {"lean": 22, "crouch": 4, "stance": 10, "arm": 44},
	"run": {"lean": 34, "arm": 100}, "run2": {"lean": 30, "arm": 60}, "windup": {"lean": -8, "arm": 120}, "slash": {"lean": 50, "arm": 104},
	"slash_up": {"lean": -14, "arm": 30}, "crit_ready": {"lean": -8, "crouch": 2, "stance": 9, "arm": -70}, "fallen": {"lean": -30, "crouch": 8},
}


## Behind the bodies: the Troll's tail and the little wood growing on his back,
## the Cave Elf's hair and bat-leather mantle, the Holiday Elf's braids.
func _batch26_back(hip: Vector2, sh: Vector2, head: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, cf: float, col: Color, mono: bool) -> void:
	var sw := sin(t * 2.4) * 0.6
	var hc := _c("hair", col, mono)
	if troll:
		# a cow's tail with a tuft
		var prev := hip - fwd * 2.0
		for i in 6:
			var u := (i + 1) / 6.0
			var q := hip + Vector2(-2.0 - u * (9.0 + hf * 0.4), sin(u * PI) * 5.0 - u * 3.0 + sin(t * 2.6 - u * 3.0) * 1.6 * u)
			_line(prev, q, _c("skin2", col, mono), 1.8 - u * 0.6)
			prev = q
		_circ(prev + Vector2(-0.6, -0.4), 1.7, hc)
		_poly([prev + Vector2(1.0, -1.4), prev + Vector2(0.0, 1.4), prev + Vector2(-4.4, -2.6 + sw)], hc)
		# the hump, and a fir sapling and toadstools on it
		var c := sh - fwd * (2.4 + bw * 0.5) + up * 1.2
		var b := c - fwd * 1.4 + up * 4.0
		_line(b, b + up * 4.0 - fwd * 0.8, _c("belt", col, mono), 1.2)
		for k in 3:
			var q := b + up * (2.4 + k * 2.6) - fwd * (0.5 + k * 0.3)
			_poly([q - fwd * (3.8 - k * 0.9), q + fwd * (3.8 - k * 0.9), q + up * 4.2 - fwd * (0.4 + sw * 0.5)], _c("fir", col, mono))
		for k in 2:
			var q := c - fwd * (4.2 + k * 1.2) + up * (1.6 - k * 2.6)
			_line(q, q - fwd * 1.8 + up * 1.6, _c("bone", col, mono), 1.2)
			_poly_safe([q - fwd * 3.6 + up * 0.2, q - fwd * 3.4 + up * 2.6, q - fwd * 1.2 + up * 3.8, q + fwd * 0.2 + up * 2.6], _c("cap", col, mono))
		_circ(c, 4.2 + bw * 0.4, _c("skin2", col, mono))
		_poly_safe([c + fwd * 3.4 + up * 2.6, c + up * (4.6 + bw * 0.4), c - fwd * (4.0 + bw * 0.4) + up * 2.2, c - fwd * (4.6 + bw * 0.4) - up * 2.4, c - fwd * 2.4 + up * 0.4], hc)
	elif caveelf:
		# dark hair tied high, falling loose to the waist, ringed in bone
		var k0 := head + Vector2(-2.4, -3.4)
		var prev := k0
		for i in 6:
			var u := (i + 1) / 6.0
			var q := k0 + Vector2(-3.2 * sin(u * PI * 0.6) - u * (2.6 + hf * 0.9), u * 13.0 - sin(u * PI) * 2.0 + sw * u)
			_line(prev, q, hc, 3.2 - absf(u - 0.4) * 2.0)
			prev = q
		_poly([prev + Vector2(1.2, -1.0), prev + Vector2(-1.4, -0.8), prev + Vector2(-0.8 - hf * 0.2, 3.0)], hc)
		_line(k0 + Vector2(-1.8, -0.8), k0 + Vector2(-1.4, 1.4), _c("bone", col, mono), 1.2)
		# a short mantle of bat's leather, scalloped between the ribs
		var a := sh + up * 1.2
		var tips := [hip + Vector2(-8.0 - cf * 1.2, -1.0 + sw), hip + Vector2(-5.6 - cf, 3.4 - sw), hip + Vector2(-2.2 - cf * 0.5, 4.2 + sw)]
		_poly_safe([a + fwd * 1.0, a - fwd * 3.0, tips[0], hip + Vector2(-5.8 - cf, 0.2), tips[1], hip + Vector2(-3.2 - cf * 0.6, 1.4), tips[2], hip + Vector2(0, -1.0)], _c("mantle", col, mono))
		if not mono:
			for q: Vector2 in tips:
				_line(a - fwd * 1.4, q, _c("rib", col, mono), 0.6)
	elif holidayelf:
		# two short ginger braids that swing, tied with red ribbon
		for k in 2:
			var prev := head + Vector2(-2.4 + k * 1.4, 1.2)
			for i in 3:
				var q := head + Vector2(-3.8 - i * 1.0 + k * 2.0 - hf * 0.25 * (i + 1), 3.0 + i * 2.0 + sw * i * 0.4)
				_line(prev, q, hc if k == 1 or mono else hc.darkened(0.2), 2.3 - i * 0.2)
				prev = q
			_line(prev + Vector2(-1.2, 0.6), prev + Vector2(1.2, 0.2), _c("red", col, mono), 1.2)
			_poly([prev + Vector2(-0.8, 0.8), prev + Vector2(0.8, 0.6), prev + Vector2(-0.6, 3.0)], hc)
		# a sack of baubles on her back
		var c := sh.lerp(hip, 0.5) - fwd * 4.4
		_circ(c + up * 2.2 - fwd * 0.6, 1.5, _c("gold", col, mono))
		_circ(c + up * 2.8 + fwd * 1.2, 1.4, _c("red", col, mono))
		_circ(c, 3.4, _c("sack", col, mono))
		_line(c - fwd * 2.0 + up * 2.0, c + fwd * 2.2 + up * 2.2, _c("belt", col, mono), 0.9)


## Their bodies and clothes, over the plain trunk and legs.
func _batch26_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 2.8) * 0.4
	var sk := _c("skin", col, mono)
	if troll:
		# bare feet like boulders, a hide kilt, a slab of a chest and a pale belly
		for f: Vector2 in [bf, ff]:
			_poly([f + Vector2(-2.6, 0.4), f + Vector2(-2.0, -2.8), f + Vector2(2.0, -2.8), f + Vector2(5.0, -1.0), f + Vector2(5.2, 0.4)], sk if f == ff else _c("skin2", col, mono))
			for i in 3:
				_circ(f + Vector2(2.6 + i * 1.2, -0.3), 0.8, _c("bone", col, mono))
		_poly([hip - fwd * w0, hip + fwd * (w0 + 0.4), sh + fwd * w1, sh - fwd * w1], sk)
		_circ(hip + fwd * 1.0 + up * 2.6, 4.6 + bw * 0.4, sk)
		if not mono:
			_circ(hip + fwd * 2.2 + up * 2.4, 3.0 + bw * 0.3, _c("gut", col, mono))
			_line(sh + fwd * 0.4 - up * 1.6, sh + fwd * (w1 - 0.4) - up * 2.0, _c("skin2", col, mono), 0.9)
			for q: Vector2 in [Vector2(-2.6, 4.6), Vector2(-3.4, 2.4), Vector2(-1.4, 6.4)]:
				_circ(hip + fwd * q.x + up * q.y, 0.8, _c("hair", col, mono))  # lichen
		_poly_safe([hip - fwd * (w0 + 0.6) + up * 1.0, hip + fwd * (w0 + 1.2) + up * 0.6, hip + Vector2(w0 + 1.8, 5.0), hip + Vector2(2.6, 3.8), hip + Vector2(1.0, 6.8 + sw), hip + Vector2(-1.2, 4.2), hip + Vector2(-w0 - 1.4 - cf * 0.3, 6.0)], _c("coat", col, mono))
		_line(hip - fwd * (w0 + 0.4) + up * 0.9, hip + fwd * (w0 + 1.2) + up * 0.5, _c("belt", col, mono), 1.6)
		_circ(hip + fwd * 1.6 + up * 0.6, 1.5, _c("bone", col, mono))  # somebody's skull
		if not mono:
			_circ(hip + fwd * 2.1 + up * 0.7, 0.5, Color(0.1, 0.08, 0.08, col.a))
	elif caveelf:
		# bare legs bound to the knee, hide top and kilt, a stripe of ochre on
		# the thigh
		var hide := _c("coat", col, mono)
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(k.lerp(f, 0.3), f + Vector2(0, -1.4), _c("wrap", col, mono), 2.9)
			if not mono:
				for i in 3:
					var q := k.lerp(f, 0.4 + i * 0.2)
					_line(q + Vector2(-1.4, 0.4), q + Vector2(1.4, -0.4), _c("belt", col, mono), 0.5)
		if not mono:
			_line(hip.lerp(fk, 0.6) + Vector2(-1.3, 0), hip.lerp(fk, 0.6) + Vector2(1.3, 0), _c("ochre", col, mono), 1.1)
		var m0 := hip.lerp(sh, 0.2)
		var m1 := hip.lerp(sh, 0.5)
		_poly([m0 - fwd * (w0 - 0.2), m0 + fwd * (w0 - 0.1), m1 + fwd * w0, m1 - fwd * w0], sk)
		_line(m1 - fwd * w0, m1 + fwd * (w0 + 0.1), _c("ochre", col, mono), 0.9)
		_poly_safe([hip - fwd * (w0 + 0.3) + up * 1.4, hip + fwd * (w0 + 0.4) + up * 1.4, hip + Vector2(w0 + 1.0, 4.0), hip + Vector2(1.2, 5.6 + sw), hip + Vector2(-0.8, 3.6), hip + Vector2(-w0 - 1.2 - cf * 0.4, 5.0)], hide)
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * (w0 + 0.2) + up * 1.2, _c("belt", col, mono), 1.3)
		for i in 3:
			_poly([hip + fwd * (i * 1.4 - 0.6) + up * 0.8, hip + fwd * (i * 1.4 + 0.4) + up * 0.8, hip + fwd * (i * 1.4) - up * 1.6], _c("bone", col, mono))  # fangs on the belt
		# a crystal on a thong
		var c := sh + fwd * 1.4 - up * 1.6
		if not mono:
			_line(sh - fwd * 0.6 + up * 1.2, c, _c("belt", col, mono), 0.5)
			_line(sh + fwd * 2.4 + up * 1.0, c, _c("belt", col, mono), 0.5)
			var g := _c("glow", col, mono)
			draw_circle(_tp(c), 2.4, Color(g.r, g.g, g.b, 0.3 * col.a))
		_poly([c + up * 1.2, c + fwd * 0.9, c - up * 1.6, c - fwd * 0.9], _c("blade", col, mono))
	elif holidayelf:
		# candy-striped stockings, curled boots, a green coat edged in white fur
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(hip.lerp(k, 0.4), k, _c("fur", col, mono), 2.6)
			_line(k, f + Vector2(0, -1.6), _c("fur", col, mono), 2.4)
			if not mono:
				for i in 4:
					var q := hip.lerp(k, 0.75) if i == 0 else k.lerp(f, i * 0.22 - 0.12)
					_line(q + Vector2(-1.2, 0.5), q + Vector2(1.2, -0.3), _c("red", col, mono), 0.9)
			_line(f + Vector2(0, -2.6), f + Vector2(0, -1.6), _c("boots", col, mono), 2.8)
			_curl_toe(f, col, mono)
		var ct := _c("coat", col, mono)
		_poly([hip - fwd * w0 + up * 1.0, hip + fwd * w0 + up * 1.0, sh + fwd * w1 + up * 0.6, sh - fwd * w1 + up * 0.6], ct)
		var h0 := hip + Vector2(-w0 - 2.8 - cf * 0.6, 5.0 + sw)
		var h1 := hip + Vector2(w0 + 2.0, 4.6)
		_poly_safe([hip - fwd * (w0 + 0.1) + up * 1.4, hip + fwd * (w0 + 0.2) + up * 1.4, h1, h0], ct)
		for i in 5:
			_circ(h0.lerp(h1, i / 4.0), 1.3, _c("fur", col, mono))
		for i in 4:
			_circ((sh + fwd * 1.5 + up * 0.4).lerp(hip + fwd * 1.7, i / 3.0), 0.9, _c("fur", col, mono))
		_line(hip - fwd * (w0 + 0.1) + up * 1.4, hip + fwd * (w0 + 0.3) + up * 1.4, _c("belt", col, mono), 1.8)
		_poly([hip + fwd * 0.6 + up * 2.5, hip + fwd * 2.6 + up * 2.5, hip + fwd * 2.6 + up * 0.3, hip + fwd * 0.6 + up * 0.3], _c("gold", col, mono))
		for i in 3:
			_circ(sh + fwd * (-2.0 + i * 2.0) + up * 1.2, 1.3, _c("fur", col, mono))


## The rear arms, over the trunk.
func _batch26_off(sh: Vector2, bh: Vector2, fwd: Vector2, bw: float, p: Dictionary, col: Color, mono: bool) -> void:
	if troll:
		_line(sh - fwd * 1.6, bh, _c("skin2", col, mono), 2.8 + bw * 0.3)
		_troll_hand(sh, bh, _c("skin2", col, mono), col, mono)
	elif caveelf:
		_line(sh.lerp(bh, 0.5), sh.lerp(bh, 0.9), _c("wrap", col, mono), 2.3)
		_circ(bh, 1.2, _c("skin", col, mono))
		if not p.get("noweapon", false):
			_crystal_katar(bh, Vector2.from_angle(deg_to_rad(float(p.get("arm2", 70.0)))), col, mono, 0)
	elif holidayelf:
		_line(sh, bh, _c("arm2", col, mono), 2.4)
		_circ(bh, 1.3, _c("red", col, mono))  # mittens


## The front arms and shoulders.
func _batch26_arm(sh: Vector2, hand: Vector2, bw: float, col: Color, mono: bool) -> void:
	if troll:
		var sk := _c("skin", col, mono)
		if not mono:
			# its own shadow, so that it stands out from the chest
			_line(sh + Vector2(-0.8, 1.4), hand + Vector2(-0.9, 0.9), _c("skin2", col, mono).darkened(0.25), 3.8 + bw * 0.3)
		_line(sh + Vector2(0.4, 0), hand, sk, 3.2 + bw * 0.3)
		_circ(sh + Vector2(0, 0.2), 3.4, sk)
		_troll_hand(sh, hand, sk, col, mono)
		_poly_safe([sh + Vector2(-3.4, 1.4), sh + Vector2(-2.4, -2.6), sh + Vector2(1.0, -3.4), sh + Vector2(3.2, -0.6), sh + Vector2(1.6, -0.4), sh + Vector2(0.4, 1.8), sh + Vector2(-1.2, 0.2)], _c("hair", col, mono))
		if not mono:
			_line(sh.lerp(hand, 0.5) + Vector2(-1.2, 0), sh.lerp(hand, 0.5) + Vector2(1.4, 0.4), _c("skin2", col, mono), 0.8)
	elif caveelf:
		_line(sh.lerp(hand, 0.16), sh.lerp(hand, 0.26), _c("ochre", col, mono), 2.2)
		_line(sh.lerp(hand, 0.5), sh.lerp(hand, 0.9), _c("wrap", col, mono), 2.4)
		_circ(hand, 1.2, _c("skin", col, mono))
	elif holidayelf:
		_line(sh, hand, _c("arm", col, mono), 2.6)
		_circ(sh.lerp(hand, 0.78), 1.6, _c("fur", col, mono))
		_circ(hand, 1.3, _c("red", col, mono))


## A fist the size of a bucket, its fingers curled.
func _troll_hand(sh: Vector2, h: Vector2, sk: Color, col: Color, mono: bool) -> void:
	var d := (h - sh).normalized()
	var n := d.orthogonal()
	_circ(h + d * 0.6, 2.5, sk)
	for i in 3:
		_line(h + d * 1.4 + n * (i * 1.5 - 1.5), h + d * 3.2 + n * (i * 1.4 - 1.0), sk, 1.5)
	if not mono:
		for i in 3:
			_circ(h + d * 3.6 + n * (i * 1.4 - 1.0), 0.5, _c("bone", col, mono))


## Their heads.
func _batch26_head(h0: Vector2, lean: float, hf: float, p: Dictionary, col: Color, mono: bool) -> void:
	var sk := _c("skin", col, mono)
	var hc := _c("hair", col, mono)
	var sw := sin(t * 2.4) * 0.4
	if troll:
		# hung low in front of the chest: a nose like a root, leaf ears, a mop
		# of moss, and the tusks. It tips with him as he gores.
		var lr := lean * 0.6
		var o := h0 + Vector2(2.6, 0.2).rotated(lr)
		var H := func(x: float, y: float) -> Vector2: return o + Vector2(x, y).rotated(lr)
		var sk2 := _c("skin2", col, mono)
		var iv := _c("tusk", col, mono)
		# the far tusk
		var far := [Vector2(3.4, 3.4), Vector2(9.0, 5.0), Vector2(13.8, 2.0), Vector2(15.0, -3.2)]
		for i in 3:
			_line(H.call(far[i].x, far[i].y), H.call(far[i + 1].x, far[i + 1].y), iv.darkened(0.28) if not mono else iv, 2.6 - i * 0.7)
		if not mono:
			_circ(H.call(-0.4, 1.4), 5.6, sk2.darkened(0.25))  # the shadow it throws on the chest
		_circ(H.call(0, -0.6), 4.5, sk)
		_poly([H.call(-3.8, 0.4), H.call(4.0, -0.6), H.call(5.6, 3.0), H.call(4.2, 5.8), H.call(-1.4, 5.6), H.call(-3.8, 3.2)], sk)
		# moss for hair, hanging in the eyes
		_poly_safe([H.call(-4.8, 0.4), H.call(-4.6, -4.0), H.call(-1.4, -6.6 + sw), H.call(2.4, -5.8), H.call(4.4, -3.0), H.call(2.2, -3.4), H.call(1.2, -1.8), H.call(-0.4, -3.2), H.call(-2.0, -1.0), H.call(-3.0, -2.0)], hc)
		_eye = _tp(H.call(2.0, -0.4))
		if not mono:
			_line(H.call(0.6, 3.4), H.call(5.0, 3.0), Color(0.2, 0.08, 0.08, col.a), 0.9 + float(p.get("maw", 0.0)) * 1.6)
			_line(H.call(0.6, -1.8), H.call(3.6, -1.2), sk2.darkened(0.35), 1.2)
			draw_rect(Rect2(_eye, Vector2(1.5, 1.2)), _c("eye", col, mono))
		_poly([H.call(-1.8, -1.6), H.call(-6.4, -8.4 + sw), H.call(-6.8, -2.6), H.call(-3.0, 1.8)], sk)
		if not mono:
			_poly([H.call(-2.8, -1.6), H.call(-5.8, -6.4 + sw), H.call(-5.8, -2.4), H.call(-3.4, 0.4)], _c("nose", col, mono).darkened(0.15))
		_poly_safe([H.call(2.6, -2.2), H.call(5.6, -2.4), H.call(8.0, 0.2), H.call(5.0, 2.0)], _c("nose", col, mono))
		_circ(H.call(8.2, 1.8), 2.4, _c("nose", col, mono))
		if not mono:
			_circ(H.call(5.4, -1.4), 0.6, sk2)  # a wart
			_circ(H.call(8.2, 3.2), 0.7, _c("nose", col, mono).darkened(0.5))
			_line(H.call(4.0, -1.8), H.call(8.2, 0.6), _c("nose", col, mono).lightened(0.25), 0.7)
		# the near tusk
		var near := [Vector2(1.8, 4.6), Vector2(7.0, 7.2), Vector2(12.2, 5.0), Vector2(14.0, -0.6)]
		for i in 3:
			_line(H.call(near[i].x, near[i].y), H.call(near[i + 1].x, near[i + 1].y), iv, 3.0 - i * 0.8)
		if not mono:
			_line(H.call(2.6, 4.4), H.call(7.0, 6.6), _c("blade_hi", col, mono), 0.7)
			_line(H.call(3.4, 3.4), H.call(3.0, 5.6), _c("belt", col, mono), 0.9)  # a ring of iron
		_tip = _tp(H.call(14.0, -1.0))
		return
	var h := h0
	_circ(h + Vector2(-0.9, -0.9), 3.3, hc)
	_circ(h + Vector2(0.8, 0.4), 2.7, sk)
	if caveelf:
		# hair scraped back, a lock over the brow, ochre across the cheek
		_poly_safe([h + Vector2(-3.8, 0.6), h + Vector2(-3.6, -2.6), h + Vector2(-1.4, -4.4), h + Vector2(1.8, -4.0), h + Vector2(3.6, -1.6), h + Vector2(1.4, -2.4), h + Vector2(-0.8, -1.0), h + Vector2(-1.8, 1.4)], hc)
		_line(h + Vector2(1.6, -3.6), h + Vector2(3.8 - hf * 0.1, -0.8), hc, 0.9)
		if not mono:
			_line(h + Vector2(0.4, 0.9), h + Vector2(3.0, 0.7), _c("ochre", col, mono), 0.8)
			_line(h + Vector2(-2.2, -3.4), h + Vector2(1.0, -3.4), _c("hair2", col, mono), 0.6)
	elif holidayelf:
		# a ginger fringe under a long green hat with a bobble on the end
		_poly_safe([h + Vector2(-3.8, 2.4), h + Vector2(-3.8, -2.0), h + Vector2(3.8, -2.6), h + Vector2(4.1, 0.0), h + Vector2(2.8, -1.2), h + Vector2(1.2, -0.4), h + Vector2(-0.4, -0.8), h + Vector2(-1.0, 2.4)], hc)
		_circ(h + Vector2(-2.6, 1.2), 1.9, hc)
		for k in 3:
			_circ(h + Vector2(-2.0 + k * 0.3 - hf * 0.12 * k, 3.4 + k * 1.7), 1.5 - k * 0.1, hc)  # the near braid, over her shoulder
			if not mono:
				_line(h + Vector2(-2.8 + k * 0.3 - hf * 0.12 * k, 4.2 + k * 1.7), h + Vector2(-1.2 + k * 0.3 - hf * 0.12 * k, 4.0 + k * 1.7), hc.darkened(0.3), 0.5)
		_line(h + Vector2(-2.4 - hf * 0.3, 8.4), h + Vector2(-0.4 - hf * 0.3, 8.2), _c("red", col, mono), 1.3)
		var hat := _c("coat", col, mono)
		var b := h + Vector2(-8.4 - hf * 0.7, -5.0 + sw * 2.0)
		_poly([h + Vector2(-0.4, -8.6), h + Vector2(-5.2 - hf * 0.4, -9.2 + sw), h + Vector2(-3.4, -5.4)], hat)
		_poly([h + Vector2(-5.2 - hf * 0.4, -9.2 + sw), b, h + Vector2(-3.4, -5.4)], hat)
		_poly([h + Vector2(-3.6, -3.2), h + Vector2(-3.4, -5.6), h + Vector2(-0.4, -9.0), h + Vector2(2.0, -6.4), h + Vector2(3.8, -3.2)], hat)
		_line(h + Vector2(-3.8, -3.2), h + Vector2(3.8, -4.0), _c("fur", col, mono), 2.1)
		_circ(b + Vector2(0.2, 0.8), 1.8, _c("fur", col, mono))
		if not mono:
			_circ(h + Vector2(1.0, 1.3), 0.7, _c("blush", col, mono))
			for q: Vector2 in [Vector2(0.4, 0.6), Vector2(2.4, 1.0)]:
				_circ(h + q, 0.3, hc)
			_line(h + Vector2(1.8, 2.1), h + Vector2(2.9, 1.8), Color(0.7, 0.2, 0.2, col.a), 0.6)
	# the long ear
	var e0 := h + Vector2(-0.6, 0.3)
	var e1 := h + Vector2(-7.4, -3.2 if caveelf else -1.6)
	if not mono:
		_poly([e0 + Vector2(1.0, -1.9), e0.lerp(e1, 0.85), e0 + Vector2(0.2, 2.1)], hc.darkened(0.45))
	_poly([e0 + Vector2(0.8, -1.4), e1, e0 + Vector2(0.2, 1.5)], sk)
	if caveelf:
		_circ(e0.lerp(e1, 0.5) + Vector2(0, 1.0), 0.8, _c("bone", col, mono))
	elif not mono:
		_circ(e0 + Vector2(-0.4, 2.2), 0.8, _c("gold", col, mono))  # a bell


## The Cave Elf's katar: a crystal knapped to an edge, lashed to a bone grip.
## It has a light of its own.
func _crystal_katar(hand: Vector2, d: Vector2, col: Color, mono: bool, echo: int) -> void:
	var n := d.orthogonal()
	var bl := _c("blade", col, mono)
	if not mono:
		var g := _c("glow", col, mono)
		for i in range(1, echo + 1):
			for s: float in [-2.0, 2.0]:
				_line(hand - d * i * 3.0 + n * i * s, hand + d * 11.0 + n * i * s, Color(g.r, g.g, g.b, 0.45 / i * col.a), 1.6)
		draw_circle(_tp(hand + d * 6.5), 4.6, Color(g.r, g.g, g.b, 0.2 * col.a))
	var b := hand + d * 1.8
	_poly([b + n * 2.0, b - n * 2.0, b + d * 5.0 - n * 2.4, b + d * 12.0, b + d * 6.6 + n * 1.7], bl)
	if not mono:
		_poly([b + n * 0.4, b - n * 2.0, b + d * 5.0 - n * 2.4, b + d * 12.0], _c("blade2", col, mono))
		_line(b + n * 0.3, b + d * 11.4, _c("blade_hi", col, mono), 0.7)
	_line(b - n * 2.6, b + n * 2.6, _c("bone", col, mono), 1.4)
	for s: float in [-1.0, 1.0]:
		_line(b + n * s * 2.1, b + n * s * 2.0 - d * 4.6, _c("bone", col, mono), 0.8)
	_tip = _tp(b + d * 12.0)


# ---- the Zebra Rider, the Fairy Knight, the Abomination and the Orc Archer ----


## How these stand where the shared poses don't suit them.
const BATCH27_POSES := {
	"zebrarider": {"idle": {"arm": -30, "sword": -105}, "ready": {"arm": -30, "sword": -105}},
	"fairyknight": {
		"idle": {"open": 0.12}, "ready": {"open": 0.3}, "run": {"open": 1.0}, "run2": {"open": 1.0}, "windup": {"open": 0.5}, "slash": {"open": 0.8},
		"thrust_wind": {"open": 0.4}, "thrust": {"open": 1.0}, "lowwind": {"open": 0.4}, "slash_up": {"open": 0.8}, "charge": {"open": 1.0}, "jump": {"open": 1.0},
		"plunge": {"open": 1.0}, "dodge": {"open": 0.8}, "hurt": {"open": 0.2}, "crit_ready": {"open": 1.0, "arm": -30, "sword": -78},
	},
	"abomination": {
		"idle": {"lean": 10, "crouch": 2, "stance": 7, "arm": 66, "arm3": -70}, "ready": {"lean": 16, "crouch": 3, "stance": 9, "arm": 34, "arm3": -50},
		"run": {"lean": 26, "arm": 80, "arm3": -30}, "run2": {"lean": 22, "arm": 40, "arm3": -50}, "windup": {"lean": -12, "arm3": -110}, "slash": {"lean": 34, "arm": 34, "arm3": 0},
		"thrust": {"lean": 34, "arm": 6, "arm3": 10}, "thrust_wind": {"lean": -8, "arm": 140, "arm3": -100}, "flick": {"lean": -4, "arm": -62, "arm3": -90},
		"lowwind": {"lean": 22, "arm": 110, "kick": 0.0}, "slash_up": {"lean": -10, "arm": -50, "kick": 0.0, "arm3": -90}, "crit_ready": {"lean": -6, "crouch": 2, "stance": 9, "arm": -24, "arm3": -100},
		"hurt": {"lean": -18, "arm": 80, "arm3": -130}, "fallen": {"lean": -34, "crouch": 9, "arm3": -160}, "jump": {"kick": 0.0}, "plunge": {"kick": 0.0, "arm": 20},
	},
	"orcarcher": {"crit_ready": {"sword": -52, "lean": -6}, "idle": {"sword": 58}},
}


## The off hands, where they aren't simply on the weapon.
func _batch27_hand(sh: Vector2, back: Vector2, arm_d: Vector2, fwd: Vector2, up: Vector2, p: Dictionary) -> Vector2:
	if zebrarider:
		return sh + fwd * 4.8 - up * 2.6  # the reins
	if fairyknight:
		return sh - fwd * 4.6 + up * (2.6 if float(p.get("open", 0.0)) > 0.6 else -1.0)  # held out behind for balance
	if abomination:
		if p.get("noarm", false):
			return sh + Vector2(-0.8, 3.4)
		return sh + fwd * 2.2 + Vector2(0, 7.6) + arm_d * 1.2  # the thin arm dangles
	if orcarcher and p.has("stab"):
		return sh + fwd * lerpf(-3.4, 7.4, float(p["stab"])) - up * 0.4  # an arrow in the fist
	return back


## Behind the body: the rider's wrap blowing out, the knight's wings and wing
## cases, the Abomination's spare arm and spare head, the archer's quiver.
func _batch27_back(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, hf: float, p: Dictionary, col: Color, mono: bool) -> void:
	var sw := sin(t * 2.8) * 0.7
	if zebrarider:
		var a := sh + up * 0.8
		_poly_safe([a + fwd * 0.6, a - fwd * 2.4, hip + Vector2(-8.0 - hf * 0.9, 0.0 + sw), hip + Vector2(-9.0 - hf, 4.4 + sw), hip + Vector2(-5.4 - hf * 0.6, 3.0 - sw), hip + Vector2(-3.4 - hf * 0.3, 5.6), hip + Vector2(-0.6, 0.6)], _c("cloak", col, mono))
		if not mono:
			_line(hip + Vector2(-8.4 - hf, 2.6 + sw), hip + Vector2(-3.0 - hf * 0.3, 3.8), _c("gold", col, mono), 0.9)
	elif fairyknight:
		_beetle_wings(sh - fwd * 1.6 + up * 0.4, p, col, mono)
	elif abomination:
		# a head that came with the shoulders, asleep
		var q := sh - fwd * (3.6 + bw * 0.4) + up * 3.4
		var s4 := _c("skin4", col, mono)
		_circ(q, 2.7, s4)
		_poly([q + Vector2(-1.0, 0.6), q + Vector2(2.4, 0.4), q + Vector2(2.2, 3.2), q + Vector2(-0.4, 3.4)], s4)
		_poly_safe([q + Vector2(-2.8, 0.8), q + Vector2(-2.6, -2.2), q + Vector2(0.4, -3.2), q + Vector2(2.2, -1.6), q + Vector2(-0.6, -1.2), q + Vector2(-1.6, 1.6)], _c("hair", col, mono))
		if not mono:
			_line(q + Vector2(0.6, 0.1), q + Vector2(2.0, 0.2), _c("stitch", col, mono), 0.8)
			_line(q + Vector2(0.8, 2.0), q + Vector2(2.2, 1.9), _c("stitch", col, mono), 0.7)
		# the third arm, growing out of the back, up and over
		var r := sh - fwd * (3.0 + bw * 0.6) - up * 1.4
		var v := Vector2.from_angle(deg_to_rad(float(p.get("arm3", -70.0)) + sin(t * 1.9) * 7.0))
		var el := r + Vector2(-5.2, -7.0)
		var h := el + v * 8.4
		var s3 := _c("skin3", col, mono)
		_line(r, el, s3, 2.6)
		_line(el, h, s3, 2.2)
		if not mono:
			_stitches(el + Vector2(-1.4, 0.6), el + Vector2(1.4, -0.6), col)
		_claw_hand(h, v, s3, 1.0)
	elif orcarcher:
		# a quiver like a barrel, black-feathered shafts sticking out of it
		var b := hip - fwd * 2.8 + up * 1.0
		var m := sh - fwd * 4.6 + up * 2.0
		var d := (m - b).normalized()
		var n := d.orthogonal()
		for i in 4:
			var o := n * (i * 1.3 - 2.0)
			var e := m + o + d * (4.4 + (i % 2) * 1.4)
			_line(m + o, e, _c("grip", col, mono), 0.9)
			_poly([e - d * 2.8, e - d * 2.2 + n * 1.5, e + d * 0.8 + n * 1.3, e + d * 0.4, e + d * 0.8 - n * 1.3, e - d * 2.2 - n * 1.5], _c("fletch", col, mono))
		_poly([b + n * 1.8, b - n * 1.8, m - n * 2.7, m + n * 2.7], _c("quiver", col, mono))
		_line(m - n * 2.7, m + n * 2.7, _c("fur", col, mono), 1.8)
		if not mono:
			_line(b.lerp(m, 0.35) - n * 2.0, b.lerp(m, 0.35) + n * 2.0, _c("bone", col, mono), 0.8)


## The Fairy Knight's wings: two gauzy ones under two hard, shining cases.
## "open" (0..1) swings the cases up and lets the gauze out to buzz.
func _beetle_wings(r: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var o := clampf(float(p.get("open", 0.0)), 0.0, 1.0)
	_wing_case(r, lerpf(104.0, 238.0, o), _c("shell2", col, mono), false, col, mono)
	if o > 0.2 and not mono:
		var buzz := sin(t * 60.0) * 13.0 * o
		for k in 2:
			var ang := deg_to_rad(lerpf(120.0, 196.0 + k * 22.0, o) + buzz * (1.0 if k == 0 else -0.8))
			var d := Vector2.from_angle(ang)
			var n := d.orthogonal()
			var ln := 12.0 + 7.0 * o - k * 2.0
			var wc := _c("wing", col, mono)
			_poly_safe([r, r + d * ln * 0.4 - n * 3.2, r + d * ln * 0.85 - n * 3.4, r + d * ln, r + d * ln * 0.8 + n * 1.6, r + d * ln * 0.3 + n * 1.2], Color(wc.r, wc.g, wc.b, 0.55 * col.a))
			_line(r, r + d * ln * 0.94 - n * 0.6, Color(1, 1, 1, 0.8 * col.a), 0.5)
			_line(r + d * ln * 0.4, r + d * ln * 0.8 - n * 2.8, Color(1, 1, 1, 0.6 * col.a), 0.5)
	_wing_case(r, lerpf(116.0, 254.0, o), _c("shell", col, mono), true, col, mono)


## One of the hard cases over the Fairy Knight's wings, hung from r along ang
## (degrees); the near one is "lit".
func _wing_case(r: Vector2, ang: float, c: Color, lit: bool, col: Color, mono: bool) -> void:
	var d := Vector2.from_angle(deg_to_rad(ang))
	var n := -d.orthogonal()
	_poly_safe([r + n * 1.2, r + d * 3.0 + n * 3.0, r + d * 8.0 + n * 3.4, r + d * 12.4 + n * 1.8, r + d * 14.0 - n * 0.2, r + d * 9.0 - n * 1.2, r + d * 2.0 - n * 1.4], c)
	if lit and not mono:
		_line(r + d * 2.4 + n * 1.4, r + d * 10.4 + n * 1.8, _c("shell_hi", col, mono), 1.0)
		_line(r + d * 1.0 - n * 1.2, r + d * 13.4 - n * 0.2, _c("gold", col, mono), 0.7)


## A line of sutures from a to b (never in the flat-colour pass).
func _stitches(a: Vector2, b: Vector2, col: Color) -> void:
	var c := _c("stitch", col, false)
	_line(a, b, c, 0.6)
	var n := maxi(2, int(a.distance_to(b) / 1.7))
	var v := (b - a).normalized().orthogonal() * 1.1
	for i in n:
		var q := a.lerp(b, (i + 0.5) / n)
		_line(q - v, q + v, c, 0.6)


## A dead hand with its fingers spread, pointing along d.
func _claw_hand(h: Vector2, d: Vector2, c: Color, s: float) -> void:
	_circ(h, 1.5 * s, c)
	for i in 3:
		var v := d.rotated((i - 1) * 0.55)
		_line(h + v * 0.8 * s, h + v * 3.6 * s, c, 0.9 * s)


## Their clothes and bodies, over the plain trunk and legs.
func _batch27_torso(hip: Vector2, sh: Vector2, fwd: Vector2, up: Vector2, bw: float, cf: float, fk: Vector2, bk: Vector2, ff: Vector2, bf: Vector2, col: Color, mono: bool) -> void:
	var w0 := 2.6 + bw * 0.6
	var w1 := 3.0 + bw
	var sw := sin(t * 2.6) * 0.4
	var gd := _c("gold", col, mono)
	var sk := _c("skin", col, mono)
	if zebrarider:
		# a red wrap over one shoulder, a broad collar of beads, a belt
		var cl := _c("tunic", col, mono)
		_poly([hip - fwd * w0, hip + fwd * w0, sh + fwd * w1 - up * 1.0, sh - fwd * w1 + up * 0.6], cl)
		_poly([sh + fwd * 0.2 + up * 0.4, sh + fwd * (w1 - 0.2) + up * 0.4, sh + fwd * w1 - up * 2.4], sk)
		_poly([hip - fwd * w0 + up * 1.0, hip + fwd * (w0 + 0.4) + up * 1.0, hip + Vector2(5.0, 3.6), hip + Vector2(-2.6, 4.4)], cl)
		if not mono:
			_line(hip + Vector2(4.6, 3.0), hip + Vector2(-2.4, 3.8), gd, 0.9)
			_line(sh - fwd * 2.0 - up * 1.6, hip + fwd * 2.2 + up * 2.4, _c("tunic2", col, mono), 0.8)
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * (w0 + 0.1) + up * 1.2, _c("bead", col, mono), 1.5)
		for i in 3:
			var c: Color = [_c("bead", col, mono), _c("bone", col, mono), gd][i]
			_line(sh + fwd * (-2.6 + i * 0.3) + up * (0.0 + i * 0.8), sh + fwd * (3.0 - i * 0.4) + up * (-0.4 + i * 0.8), c, 1.1)
	elif fairyknight:
		# jointed greaves, hard and dark, a spur at each knee
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			var c := _c("shell2", col, mono) if b[1] == bf else _c("shell", col, mono)
			_line(hip.lerp(k, 0.5), k, c, 2.9)
			_line(k, f + Vector2(0, -1.6), c, 2.6)
			_poly([k + Vector2(0.6, -1.4), k + Vector2(3.8, -2.4), k + Vector2(1.0, 0.9)], gd)
			_poly([f + Vector2(-1.8, 0.4), f + Vector2(-1.2, -1.9), f + Vector2(1.4, -1.9), f + Vector2(4.6, 0.4)], _c("horn", col, mono))
		# a breastplate in bands like a beetle's belly, skirts of petal
		_poly_safe([hip - fwd * (w0 + 0.2) + up * 1.4, hip + fwd * (w0 + 0.2) + up * 1.4, hip + Vector2(4.6, 3.6), hip + Vector2(1.6, 5.0 + sw), hip + Vector2(-1.4, 4.0), hip + Vector2(-4.6 - cf * 0.3, 5.0)], _c("leaf", col, mono))
		_poly([hip - fwd * (w0 - 0.2) + up * 1.0, hip + fwd * (w0 - 0.2) + up * 1.0, sh + fwd * (w1 + 0.4) + up * 0.4, sh - fwd * w1 + up * 0.6], _c("shell", col, mono))
		if not mono:
			for i in 3:
				var q := hip + up * (2.2 + i * 1.5)
				_line(q - fwd * (w0 - 0.3), q + fwd * (w0 + 0.2), _c("shell2", col, mono), 0.7)
			_line(sh + fwd * 1.6 - up * 0.6, sh + fwd * 2.2 - up * 2.4, _c("shell_hi", col, mono), 1.1)
			_circ(sh + fwd * 0.4 - up * 1.4, 1.0, _c("glow", col, mono))
		_line(sh - fwd * 2.2 + up * 0.7, sh + fwd * 3.0 + up * 0.5, gd, 1.0)
		_line(hip - fwd * w0 + up * 1.2, hip + fwd * w0 + up * 1.2, gd, 1.1)
	elif abomination:
		# no two parts alike: one leg in somebody's trousers, the other bare
		var s2 := _c("skin2", col, mono)
		var s3 := _c("skin3", col, mono)
		_line(hip - fwd * 1.0, bk, _c("pants2", col, mono), 4.6)
		_line(bk, bf + Vector2(0, -2.0), _c("pants2", col, mono), 4.0)
		_poly([bf + Vector2(-2.4, 0.4), bf + Vector2(-2.0, -2.8), bf + Vector2(1.6, -2.8), bf + Vector2(4.6, -0.8), bf + Vector2(4.6, 0.4)], _c("boots", col, mono))
		_line(hip + fwd * 0.8, fk, s3, 5.0)
		_line(fk, ff + Vector2(0, -1.8), s2, 4.2)
		_poly([ff + Vector2(-2.6, 0.4), ff + Vector2(-2.0, -2.6), ff + Vector2(1.8, -2.6), ff + Vector2(5.0, -0.8), ff + Vector2(5.0, 0.4)], s2)
		if not mono:
			_stitches(fk + Vector2(-2.4, 0.6), fk + Vector2(2.6, -0.2), col)
			for i in 2:
				_line(ff + Vector2(3.0 + i * 1.0, -0.8), ff + Vector2(3.4 + i * 1.0, 0.2), _c("stitch", col, mono), 0.5)
		# the trunk: three people's worth
		_poly([hip - fwd * w0, hip + fwd * (w0 + 1.0), sh + fwd * (w1 + 0.6) + up * 1.2, sh - fwd * (w1 + 0.4) + up * 1.8], sk)
		_circ(hip + fwd * 1.4 + up * 2.4, 4.4, sk)
		var m := hip.lerp(sh, 0.52)
		_poly([m - fwd * (w1 - 0.2), m + fwd * 0.4 + up * 0.6, sh + fwd * 0.6 + up * 1.5, sh - fwd * (w1 + 0.3) + up * 1.7], s2)
		_poly([hip + fwd * 0.2 + up * 0.6, hip + fwd * (w0 + 2.2) + up * 1.0, m + fwd * (w0 + 2.2), m + fwd * 0.6 + up * 0.4], s3)
		if not mono:
			_stitches(m - fwd * (w1 - 0.4), m + fwd * 0.4 + up * 0.6, col)
			_stitches(m + fwd * 0.4 + up * 0.6, sh + fwd * 0.6 + up * 1.2, col)
			_stitches(hip + fwd * 0.2 + up * 0.8, m + fwd * 0.6 + up * 0.4, col)
			_stitches(m + fwd * 0.6 + up * 0.4, m + fwd * (w0 + 2.0), col)
			# a hole nobody closed, with ribs in it and a light behind them
			var h := sh + fwd * 2.4 - up * 1.6
			var g := _c("glow", col, mono)
			_circ(h, 1.9, _c("stitch", col, mono))
			_circ(h, 1.2, Color(g.r, g.g, g.b, (0.55 + 0.35 * sin(t * 3.2)) * col.a))
			for i in 2:
				_line(h + up * (0.8 - i * 1.4) - fwd * 1.8, h + up * (0.6 - i * 1.4) + fwd * 1.8, _c("bone", col, mono), 0.7)
		# a rag and a rope
		_poly_safe([hip - fwd * (w0 + 0.4) + up * 1.0, hip + fwd * (w0 + 1.4) + up * 0.8, hip + Vector2(w0 + 1.6, 3.8), hip + Vector2(2.4, 2.6), hip + Vector2(0.6, 5.2 + sw), hip + Vector2(-1.6, 3.0), hip + Vector2(-w0 - 1.2 - cf * 0.3, 4.6)], _c("pants", col, mono))
		_line(hip - fwd * (w0 + 0.3) + up * 1.0, hip + fwd * (w0 + 1.3) + up * 0.8, _c("rope", col, mono), 1.2)
	elif orcarcher:
		# a hide vest laced over a bare belly, a split cloth skirt, fur boots
		_poly([hip - fwd * (w0 - 0.2), hip + fwd * (w0 - 0.1), sh + fwd * w1, sh - fwd * w1], sk)
		var m0 := hip.lerp(sh, 0.48)
		_poly([m0 - fwd * (w0 + 0.1), m0 + fwd * (w0 + 0.5), sh + fwd * (w1 + 0.3) + up * 0.5, sh - fwd * (w1 + 0.1) + up * 0.6], _c("coat", col, mono))
		_line(m0 - fwd * w0, m0 + fwd * (w0 + 0.5), _c("fur", col, mono), 1.2)
		if not mono:
			_line(hip + fwd * 1.0 + up * 1.8, hip + fwd * 1.0 + up * 3.2, _c("skin2", col, mono), 0.7)
			for i in 3:
				_line(sh + fwd * 0.8 - up * (0.6 + i * 1.1), sh + fwd * 2.4 - up * (0.9 + i * 1.1), _c("bone", col, mono), 0.6)
		_line(sh - fwd * w1 + up * 0.4, m0 + fwd * (w0 + 0.3), _c("belt", col, mono), 1.1)  # the quiver's strap
		_poly_safe([hip - fwd * (w0 + 0.4) + up * 1.2, hip + fwd * (w0 + 0.4) + up * 1.2, hip + Vector2(w0 + 2.2, 5.6), hip + Vector2(1.0, 3.0), hip + Vector2(-0.6, 6.6 + sw), hip + Vector2(-w0 - 2.0 - cf * 0.5, 5.8)], _c("cloth", col, mono))
		_line(hip - fwd * w0 + up * 1.1, hip + fwd * (w0 + 0.2) + up * 1.1, _c("belt", col, mono), 1.8)
		_circ(hip + fwd * 1.4 + up * 1.0, 1.4, _c("bone", col, mono))
		for b in [[bk, bf], [fk, ff]]:
			var k: Vector2 = b[0]
			var f: Vector2 = b[1]
			_line(k.lerp(f, 0.4), f + (f - k).normalized() * -1.4, _c("boots", col, mono), 3.1)
			_line(k.lerp(f, 0.28) + Vector2(-1.8, 0), k.lerp(f, 0.28) + Vector2(1.9, 0.2), _c("fur", col, mono), 1.7)


## The rear arms, over the trunk.
func _batch27_off(sh: Vector2, bh: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if zebrarider:
		_circ(bh, 1.2, _c("skin", col, mono))
		_line(sh.lerp(bh, 0.7), sh.lerp(bh, 0.88), _c("gold", col, mono), 2.0)
	elif fairyknight:
		_line(sh + Vector2(-1.4, 0), bh, _c("shell2", col, mono), 2.4)
		_circ(bh, 1.2, _c("horn", col, mono))
	elif abomination:
		var s4 := _c("skin4", col, mono)
		var s := sh + Vector2(-1.6, 0.4)
		if p.get("noarm", false):
			# the stump, and the bone in it
			_line(s, s + Vector2(0.8, 3.4), s4, 3.2)
			_circ(s + Vector2(0.9, 4.2), 1.7, _c("meat", col, mono))
			_line(s + Vector2(0.9, 4.0), s + Vector2(1.2, 6.2), _c("bone", col, mono), 1.1)
			return
		_line(s, bh, s4, 3.0)
		_claw_hand(bh, (bh - s).normalized(), s4, 1.1)
		if not mono:
			_stitches(s + Vector2(-1.4, 1.6), s + Vector2(1.8, 1.2), col)
	elif orcarcher:
		_line(sh + Vector2(-1.0, 0), bh, _c("skin2", col, mono), 2.6)
		_circ(bh, 1.5, _c("skin2", col, mono))
		if p.has("stab"):
			var v := Vector2(1, 0).rotated(0.06)
			var tip := bh + v * 12.0
			_line(bh - v * 4.0, tip, _c("grip", col, mono), 1.2)
			_poly([tip + v.orthogonal() * 1.7, tip + v * 4.0, tip - v.orthogonal() * 1.7], _c("blade", col, mono))


## The front arms and shoulders.
func _batch27_arm(sh: Vector2, hand: Vector2, col: Color, mono: bool) -> void:
	if zebrarider:
		for u: float in [0.24, 0.78]:
			_line(sh.lerp(hand, u), sh.lerp(hand, u + 0.12), _c("gold", col, mono), 2.6)
	elif fairyknight:
		_line(sh.lerp(hand, 0.3), hand, _c("shell", col, mono), 2.6)
		_circ(hand, 1.3, _c("horn", col, mono))
		# a pauldron like half a ladybird
		var c := sh + Vector2(-0.4, 0.4)
		_poly_safe([c + Vector2(-3.2, 1.8), c + Vector2(-2.8, -1.4), c + Vector2(-0.2, -3.0), c + Vector2(2.6, -1.6), c + Vector2(3.2, 1.6)], _c("shell", col, mono))
		_line(c + Vector2(-3.2, 1.8), c + Vector2(3.2, 1.6), _c("gold", col, mono), 1.0)
		if not mono:
			_line(c + Vector2(-1.8, -0.8), c + Vector2(0.4, -1.8), _c("shell_hi", col, mono), 1.0)
	elif abomination:
		# a strongman's arm, and a fist too big even for that
		var s2 := _c("skin2", col, mono)
		var sk := _c("skin", col, mono)
		var d := (hand - sh).normalized() if hand.distance_to(sh) > 0.1 else Vector2(1, 0)
		var n := d.orthogonal()
		var e := sh.lerp(hand, 0.5)
		if not mono:
			_line(sh + Vector2(-0.8, 1.2), hand + Vector2(-0.8, 1.0), s2.darkened(0.45), 5.4)
		_circ(sh + Vector2(0.2, 0.2), 3.6, s2)
		_line(sh, e, s2, 5.0)
		_line(e, hand, sk, 5.4)
		_circ(hand + d * 1.0, 3.3, sk)
		if not mono:
			_stitches(e - n * 2.8, e + n * 2.8, col)
			for i in 3:
				_line(hand + d * 2.4 + n * (i * 1.7 - 1.7), hand + d * 4.0 + n * (i * 1.6 - 1.6), sk.darkened(0.4), 0.6)
			_line(sh + Vector2(-1.8, -2.2), sh + Vector2(1.6, -2.6), s2.lightened(0.25), 0.8)
	elif orcarcher:
		_line(sh, hand, _c("skin", col, mono), 2.9)
		_line(sh.lerp(hand, 0.5), sh.lerp(hand, 0.84), _c("iron", col, mono), 3.1)
		_circ(hand, 1.6, _c("skin", col, mono))
		# some beast's skull for a pauldron, looking where she looks
		var c := sh + Vector2(-1.0, 0.2)
		var bn := _c("bone", col, mono)
		_circ(c + Vector2(-0.4, -0.8), 2.6, bn)
		_poly([c + Vector2(0.4, -3.0), c + Vector2(4.8, -0.6), c + Vector2(4.4, 1.2), c + Vector2(-0.4, 1.6)], bn)
		_poly([c + Vector2(-1.6, -2.6), c + Vector2(-5.4, -5.0), c + Vector2(-2.8, -0.8)], bn)
		if not mono:
			_circ(c + Vector2(0.8, -1.0), 0.8, _c("eye", col, mono).darkened(0.8))
			for i in 2:
				_line(c + Vector2(2.4 + i * 1.2, 1.0), c + Vector2(2.4 + i * 1.2, 2.2), bn, 0.7)


## Their heads.
func _batch27_head(h0: Vector2, lean: float, hf: float, p: Dictionary, col: Color, mono: bool) -> void:
	var sk := _c("skin", col, mono)
	var hc := _c("hair", col, mono)
	var sw := sin(t * 2.6) * 0.4
	if zebrarider:
		# the sides shaved, and a crest combed up like the zebra's mane
		var h := h0
		_circ(h + Vector2(-0.4, -0.6), 3.4, sk)
		_circ(h + Vector2(0.9, 0.5), 2.7, sk)
		for i in 7:
			var v := Vector2.from_angle(deg_to_rad(-30.0 - i * 24.0))
			var r := h + Vector2(-0.6, -0.6) + v * 2.8
			_line(r, r + v * (3.8 - absf(i - 2.5) * 0.25) + Vector2(-0.6 - hf * 0.22, 0), hc if i % 2 == 0 else _c("bone", col, mono), 2.0)
		_line(h + Vector2(-3.6, -0.6), h + Vector2(3.2, -2.2), _c("bead", col, mono), 1.1)
		_circ(h + Vector2(-1.4, 2.6 + sw * 0.3), 1.2, _c("gold", col, mono))
		if not mono:
			_circ(h + Vector2(-1.4, 2.5 + sw * 0.3), 0.5, sk.darkened(0.3))
			for i in 2:
				_line(h + Vector2(0.4 + i * 1.2, 0.9), h + Vector2(0.1 + i * 1.2, 2.0), _c("bone", col, mono), 0.7)  # stripes of clay on the cheek
			draw_rect(Rect2(_tp(h + Vector2(1.6, -0.6)), Vector2(1.2, 1.2)), _c("eye", col, mono))
	elif fairyknight:
		# a stag beetle's helm, the jaws of it for a crest; it tips as he gores
		var lr := lean * 0.6
		var H := func(x: float, y: float) -> Vector2: return h0 + Vector2(x, y).rotated(lr)
		var hn := _c("horn", col, mono)
		var shut := clampf(float(p.get("clench", 0.0)), 0.0, 1.0)
		for k in 2:
			# the far jaw, then the near one
			var o := Vector2(2.4, 1.0 - shut * 2.0) if k == 0 else Vector2.ZERO
			var c := hn if mono or k == 1 else hn.lightened(0.12)
			var pts := [Vector2(1.4, -3.2), Vector2(5.0, -6.2), Vector2(7.6 - shut, -10.4), Vector2(6.8 - shut * 2.0, -15.0)]
			for i in 3:
				var a: Vector2 = pts[i] + o * (i / 2.0)
				var b: Vector2 = pts[i + 1] + o * ((i + 1) / 2.0)
				_line(H.call(a.x, a.y), H.call(b.x, b.y), c, 2.6 - i * 0.5)
			var tn: Vector2 = pts[2] + o
			_poly([H.call(tn.x - 0.2, tn.y - 1.4), H.call(tn.x - 4.0, tn.y - 0.8), H.call(tn.x - 0.2, tn.y + 1.2)], c)
			if not mono and k == 1:
				_line(H.call(5.2, -6.8), H.call(7.2 - shut, -10.4), _c("horn_hi", col, mono), 0.7)
		_circ(H.call(0.9, 0.6), 2.8, sk)
		_poly_safe([H.call(-3.6, 3.4), H.call(-4.2, -1.4), H.call(-2.0, -4.6), H.call(1.2, -5.0), H.call(3.8, -2.8), H.call(4.2, -1.0), H.call(1.6, -1.2), H.call(0.2, -0.2), H.call(-0.2, 3.0)], _c("shell", col, mono))
		_poly([H.call(-3.0, 2.6), H.call(-0.8, 3.0), H.call(-4.8 - hf * 0.4, 6.4 + sw)], hc)
		_poly_safe([H.call(-1.4, 0.0), H.call(-8.0, -1.8 + sw * 0.5), H.call(-1.2, 1.9)], sk)  # an ear, out through the helm
		_line(H.call(0.0, -0.4), H.call(4.2, -1.2), _c("gold", col, mono), 1.0)
		_line(H.call(0.0, -0.2), H.call(-0.2, 3.0), _c("gold", col, mono), 0.8)
		_eye = _tp(H.call(2.2, 0.3))
		if not mono:
			_line(H.call(-2.6, -2.2), H.call(-0.2, -3.8), _c("shell_hi", col, mono), 1.0)
			draw_rect(Rect2(_eye - Vector2(0.4, 0.6), Vector2(1.1, 1.4)), _c("eye", col, mono))
	elif abomination:
		# two halves of two faces, sewn down the middle; the jaw is a third man's
		var h := h0 + Vector2(2.4, 0.6)
		var jaw := float(p.get("jaw", 0.0)) * 2.0
		_poly([h0 + Vector2(-2.6, 4.2), h + Vector2(-3.0, 0.0), h + Vector2(2.0, 2.6), h0 + Vector2(3.4, 4.4)], _c("skin2", col, mono))
		_circ(h + Vector2(-0.6, -1.2), 3.9, sk)
		_poly([h + Vector2(0.2, -5.0), h + Vector2(2.4, -4.2), h + Vector2(3.8, -1.2), h + Vector2(3.6, 1.2), h + Vector2(0.4, 1.4)], _c("skin3", col, mono))
		_poly([h + Vector2(-2.0, 1.0 + jaw * 0.3), h + Vector2(4.4, 1.0 + jaw), h + Vector2(4.8, 3.2 + jaw), h + Vector2(3.0, 4.6 + jaw), h + Vector2(-1.2, 3.8 + jaw * 0.5)], _c("skin4", col, mono))
		_poly_safe([h + Vector2(-4.4, 0.4), h + Vector2(-4.2, -3.6), h + Vector2(-1.4, -5.6), h + Vector2(-0.2, -5.0), h + Vector2(-2.2, -3.0), h + Vector2(-2.8, 0.6)], hc)
		for i in 2:
			_poly([h + Vector2(1.6 + i * 1.5, 1.8 + jaw), h + Vector2(2.6 + i * 1.5, 1.8 + jaw), h + Vector2(2.1 + i * 1.5, 0.0 + jaw)], _c("bone", col, mono))
		_eye = _tp(h + Vector2(1.2, -1.4))
		if not mono:
			_stitches(h + Vector2(0.3, -5.0), h + Vector2(0.4, 1.0), col)
			_stitches(h + Vector2(-2.0, 1.2), h + Vector2(1.4, 1.4), col)
			_circ(h + Vector2(2.4, -1.4), 1.8, Color(1, 1, 0.9, col.a))
			_circ(h + Vector2(2.8, -1.3), 0.8, Color(0.1, 0.05, 0.08, col.a))
			_circ(h + Vector2(-1.2, -0.8), 1.3, _c("stitch", col, mono))
			_circ(h + Vector2(-1.1, -0.8), 0.7, _c("eye", col, mono))
	elif orcarcher:
		# a heavy jaw, small tusks, a red topknot, white clay across the eyes
		var h := h0 + Vector2(1.4, -1.0)
		var prev := h + Vector2(-2.0, -4.4)
		for i in 5:
			var u := (i + 1) / 5.0
			var q := h + Vector2(-2.0 - u * (7.0 + hf * 0.9), -4.4 - sin(u * PI * 0.8) * 4.6 + u * u * 8.0 + sw * u)
			_line(prev, q, hc, 3.2 - absf(u - 0.5) * 2.4)
			prev = q
		_poly([h0 + Vector2(-2.8, 4.2), h + Vector2(-2.4, 1.4), h + Vector2(1.4, 3.0), h0 + Vector2(2.2, 4.2)], _c("skin2", col, mono))
		_circ(h + Vector2(-0.5, -0.8), 3.5, sk)
		_poly([h + Vector2(-2.2, 0.2), h + Vector2(3.2, -0.2), h + Vector2(4.0, 1.8), h + Vector2(3.0, 3.7), h + Vector2(-0.4, 3.5)], sk)
		_poly_safe([h + Vector2(-3.9, -0.6), h + Vector2(-3.2, -3.4), h + Vector2(-0.8, -4.9), h + Vector2(1.8, -4.1), h + Vector2(-0.4, -3.2), h + Vector2(-2.4, -0.8)], hc)
		_line(h + Vector2(-2.6, -3.6), h + Vector2(-1.2, -5.2), _c("bone", col, mono), 1.4)
		_poly([h + Vector2(-0.8, -1.0), h + Vector2(-6.0, -2.8), h + Vector2(-1.2, 1.2)], _c("skin2", col, mono))
		_line(h + Vector2(-4.0, -1.4), h + Vector2(-4.2, 1.0 + sw * 0.3), _c("bone", col, mono), 0.8)
		_eye = _tp(h + Vector2(2.0, -0.9))
		if not mono:
			_line(h + Vector2(-0.2, -0.9), h + Vector2(3.0, -0.9), _c("paint", col, mono), 2.0)
			draw_rect(Rect2(_eye - Vector2(0.5, 0.6), Vector2(1.5, 1.3)), _c("eye", col, mono))
			_line(h + Vector2(0.4, -2.3), h + Vector2(3.4, -1.7), _c("skin2", col, mono).darkened(0.3), 0.9)
			_line(h + Vector2(0.8, 2.0), h + Vector2(3.6, 1.9), _c("skin2", col, mono).darkened(0.5), 0.8)
		_poly([h + Vector2(1.0, 2.6), h + Vector2(2.1, 2.6), h + Vector2(1.5, 0.5)], _c("bone", col, mono))
		_poly([h + Vector2(2.8, 2.4), h + Vector2(3.9, 2.4), h + Vector2(3.6, 0.5)], _c("bone", col, mono))


## What they fight with.
func _batch27_weapon(hip: Vector2, hand: Vector2, back_hand: Vector2, sw_d: Vector2, perp: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	if zebrarider:
		_kpinga(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif fairyknight:
		_sting(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif abomination:
		_tip = _tp(hand)
		if p.get("club", false):
			_loose_arm(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif orcarcher:
		if p.has("feet"):
			# lying back, both feet against the grip, both hands on the string
			var v := Vector2.from_angle(deg_to_rad(float(p["feet"])))
			_tusk_bow(hip + v * 13.0, hand, v, Vector2(-v.y, v.x), col, mono, bool(p.get("nock", true)), 1.35)
		else:
			_tusk_bow(hand, hand - sw_d * 2.5 if p.has("stab") else back_hand, sw_d, perp, col, mono, bool(p.get("nock", false)), 1.0)


## The Zebra Rider's throwing knife: one haft, three blades, none of them
## pointing the same way.
func _kpinga(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ed := sw_d.rotated(deg_to_rad(-i * 20.0))
			_line(hand + ed * 7.0, hand + ed * 18.0, Color(1.0, 0.95, 0.8, 0.4 / i * col.a), 3.0)
	var bl := _c("blade", col, mono)
	_line(hand - sw_d * 3.0, hand + sw_d * 7.0, _c("grip", col, mono), 1.7)
	var a := hand + sw_d * 7.0
	_poly_safe([a - perp * 1.3, a + perp * 1.3, a + sw_d * 5.0 + perp * 2.6, a + sw_d * 10.4 + perp * 5.0, a + sw_d * 12.6 + perp * 4.2, a + sw_d * 9.0 - perp * 0.4, a + sw_d * 4.0 - perp * 1.6], bl)
	_poly_safe([a - sw_d * 1.4 + perp * 0.6, a + sw_d * 1.4 + perp * 0.8, a + sw_d * 1.6 + perp * 5.6, a + sw_d * 4.2 + perp * 9.4, a - sw_d * 0.8 + perp * 7.4], bl)
	_poly_safe([a + sw_d * 2.4 - perp * 0.8, a + sw_d * 5.0 - perp * 1.2, a + sw_d * 7.6 - perp * 7.0, a + sw_d * 3.6 - perp * 5.0], bl)
	if not mono:
		var hi := _c("blade_hi", col, mono)
		_line(a + sw_d * 9.0 - perp * 0.2, a + sw_d * 12.4 + perp * 4.0, hi, 0.8)
		_line(a - sw_d * 0.6 + perp * 6.8, a + sw_d * 4.0 + perp * 9.2, hi, 0.8)
		_line(a + sw_d * 3.8 - perp * 4.8, a + sw_d * 7.4 - perp * 6.8, hi, 0.8)
	_tip = _tp(a + sw_d * 12.6 + perp * 4.2)


## The Fairy Knight's rapier: a hornet's sting, banded at the root, set in a
## golden cup like a buttercup.
func _sting(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var tip := hand + sw_d * 22.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s: float in [-1.0, 1.0]:
				_line(hand + perp * s * i * 2.2, tip - sw_d * i * 2.0 + perp * s * i * 2.2, Color(0.8, 1.0, 0.85, 0.4 / i * col.a), 1.0)
	_line(hand - sw_d * 2.0, hand + sw_d * 2.0, _c("horn", col, mono), 1.4)
	_poly([hand + sw_d * 2.0 + perp * 1.3, hand + sw_d * 2.0 - perp * 1.3, tip], _c("blade", col, mono))
	if not mono:
		for i in 2:
			_line(hand + sw_d * (4.0 + i * 3.0) + perp, hand + sw_d * (4.0 + i * 3.0) - perp, _c("horn", col, mono), 1.1)
		_line(hand + sw_d * 10.0, tip, _c("blade_hi", col, mono), 0.7)
	_poly([hand + sw_d * 0.6 + perp * 1.0, hand + sw_d * 3.4 + perp * 3.2, hand + sw_d * 2.2, hand + sw_d * 3.4 - perp * 3.2, hand + sw_d * 0.6 - perp * 1.0], _c("gold", col, mono))
	_tip = _tp(tip)


## The Abomination's own arm, held by the wrong end, the fist out in front.
func _loose_arm(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	var s4 := _c("skin4", col, mono)
	var el := hand + sw_d * 8.0 - perp * 1.6
	var h := hand + sw_d * 17.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ed := sw_d.rotated(deg_to_rad(-i * 18.0))
			_line(hand + ed * 8.0, hand + ed * 18.0, Color(1, 1, 0.9, 0.35 / i * col.a), 4.0)
	_line(hand - sw_d * 4.4, hand - sw_d * 2.6, _c("bone", col, mono), 1.4)
	_circ(hand - sw_d * 2.4, 1.9, _c("meat", col, mono))
	_line(hand - sw_d * 1.6, el, s4, 3.4)
	_line(el, h, s4, 3.2)
	_circ(h + sw_d * 1.0, 2.8, s4)
	_line(h + perp * 1.4, h + sw_d * 2.6 + perp * 3.0, s4, 1.4)
	if not mono:
		for i in 3:
			_line(h + sw_d * 2.0 - perp * (i * 1.4 - 1.2), h + sw_d * 3.6 - perp * (i * 1.3 - 1.1), s4.darkened(0.4), 0.6)
		_stitches(el - perp * 1.8, el + perp * 1.8, col)
	_tip = _tp(h + sw_d * 3.0)


## The Orc Archer's bow: two tusks butt to butt, bound with hide; nobody else
## can string it.
func _tusk_bow(grip: Vector2, string_hand: Vector2, aim: Vector2, perp: Vector2, col: Color, mono: bool, nock: bool, s: float) -> void:
	var iv := _c("tusk", col, mono)
	var pull := clampf(grip.distance_to(string_hand) / 10.0 - 0.25, 0.0, 1.3)
	var ends: Array = []
	for side: float in [-1.0, 1.0]:
		var prev := grip + aim * 0.6
		for i in 6:
			var u := (i + 1) / 6.0
			# out, forward, then the tips hooking away from the string
			var q := grip + perp * side * s * (11.6 - pull * 1.8) * sin(u * 1.45) + aim * s * (3.4 * sin(u * PI) - u * u * (2.6 + pull * 3.4) + maxf(0.0, u - 0.72) * 9.0)
			_line(prev, q, iv, (3.1 - u * 2.0) * s)
			if (i == 2 or i == 3) and not mono:
				_line(q - aim * 1.3, q + aim * 1.3, _c("rust", col, mono), 0.9)
			prev = q
			if i == 4:
				ends.append(q)
	var st := col if mono else Color(0.95, 0.92, 0.84, col.a)
	for e: Vector2 in ends:
		_line(e, string_hand, st, 0.7)
	_line(grip - perp * 2.2 + aim * 0.8, grip + perp * 2.2 + aim * 0.8, _c("grip", col, mono), 2.8 * s)
	if nock:
		var tip := string_hand + aim * 17.0 * s
		_line(string_hand, tip, _c("grip", col, mono), 1.3)
		_poly([tip + perp * 1.9, tip + aim * 4.6, tip - perp * 1.9], _c("blade", col, mono))
		_poly([string_hand + aim * 1.4 + perp * 1.8, string_hand + aim * 4.6 + perp * 0.4, string_hand + aim * 4.6 - perp * 0.4, string_hand + aim * 1.4 - perp * 1.8], _c("fletch", col, mono))
		_tip = _tp(tip + aim * 4.6)
	else:
		_tip = _tp(ends[0])


## The Zebra Rider's mount. Pose keys "gallop" and "rear" as the horse's, and
## "buck" (0..1): the hind legs lash out behind. "ph" puts one zebra of a herd
## out of step with the next.
func _zebra(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := (t * 3.4 if gallop else 0.0) + float(p.get("ph", 0.0))
	var rearing := float(p.get("rear", 0.0)) < -1.0
	var buck := clampf(float(p.get("buck", 0.0)), 0.0, 1.0)
	var wh := _c("horse", col, mono)
	var wh2 := _c("horse2", col, mono)
	var bk := _c("mane", col, mono)
	var flow := (3.0 if gallop else 0.0) + sin(t * 6.0) * 0.8
	# a thin tail with a brush at the end of it
	var t0 := Vector2(-12.4, -20.6)
	var t1 := t0 + Vector2(-4.0 - flow * 0.8, 5.4 - flow * 0.9 - buck * 8.0)
	_line(t0, t1, wh, 1.3)
	_poly([t1 + Vector2(0.8, -0.8), t1 + Vector2(-0.8, -0.6), t1 + Vector2(-3.2 - flow * 0.6, 5.0 - flow * 0.5), t1 + Vector2(0.2, 3.4)], bk)
	_zebra_leg(Vector2(-7.6, -15), ph + 0.5, gallop, false, buck, wh2, bk, mono)
	_zebra_leg(Vector2(8.2, -15), ph, gallop, rearing, 0.0, wh2, bk, mono)
	# a stout barrel, a short thick neck, a blunt black nose
	_poly([Vector2(-13.2, -17.4), Vector2(-11.6, -22.6), Vector2(-4, -23.8), Vector2(5, -23.8), Vector2(10.6, -22), Vector2(12.2, -16.4), Vector2(6, -12.2), Vector2(-7.6, -12.2)], wh)
	_poly([Vector2(5.2, -22), Vector2(10.2, -32.6), Vector2(15, -31), Vector2(12.4, -17.4)], wh)
	_poly([Vector2(10.4, -33.2), Vector2(14.8, -34), Vector2(19.8, -28.6), Vector2(18.4, -25), Vector2(15.4, -25.6), Vector2(12.4, -28)], wh)
	_poly([Vector2(17.4, -31.2), Vector2(20.0, -28.6), Vector2(18.6, -24.8), Vector2(15.8, -25.8)], bk)
	_poly([Vector2(11.0, -33.2), Vector2(10.6, -36.6), Vector2(12.2, -38), Vector2(13.6, -36.2), Vector2(13.8, -33.6)], wh)
	# the mane stands up by itself, in bars
	for i in 6:
		var q := Vector2(5.0, -23.6).lerp(Vector2(10.8, -34.0), (i + 0.5) / 6.0)
		_line(q, q + Vector2(-2.7, -1.8), bk if mono or i % 2 == 0 else wh, 2.2)
	if not mono:
		_poly([Vector2(11.6, -34), Vector2(11.5, -36.4), Vector2(12.3, -37.2), Vector2(13.0, -35.8), Vector2(13.0, -34)], bk)
		# bars down the barrel, swinging round to lie along the haunch
		for s: Array in [[3.6, -23.4, 4.6, -12.8], [6.6, -23.2, 7.8, -13.4], [9.2, -22.2, 10.8, -15.2], [-4.6, -19.4, -3.6, -12.6], [-1.6, -19.4, -0.8, -12.6], [1.2, -19.4, 2.0, -12.6]]:
			var a := Vector2(s[0], s[1])
			var b := Vector2(s[2], s[3])
			var m := a.lerp(b, 0.5) + Vector2(0.9, 0)
			_line(a, m, bk, 1.5)
			_line(m, b, bk, 1.0)
		for i in 3:
			_line(Vector2(-12.6 + i * 0.5, -20.6 + i * 2.6), Vector2(-9.0, -20.4 + i * 2.3), bk, 1.3)
			_line(Vector2(-9.0, -20.4 + i * 2.3), Vector2(-6.2 - i * 0.2, -22.6 + i * 3.4), bk, 1.3)
		# collars round the neck, and lines down the face
		for i in 4:
			var u := 0.12 + i * 0.24
			_line(Vector2(5.4, -22.4).lerp(Vector2(10.2, -32.2), u), Vector2(12.2, -18.4).lerp(Vector2(14.6, -29.6), u), bk, 1.4)
		_line(Vector2(13.4, -33.2), Vector2(16.4, -30.8), bk, 0.8)
		_line(Vector2(12.6, -30.4), Vector2(15.0, -28.0), bk, 0.8)
		draw_rect(Rect2(_tp(Vector2(15.4, -31.2)), Vector2(1.4, 1.4)), Color(0.05, 0.03, 0.03, col.a))
	if not p.get("herd", false):
		# a folded blanket, beads on the bridle and tassels on the breast
		_poly([Vector2(-6.4, -24.6), Vector2(4, -24.6), Vector2(4.2, -18.8), Vector2(-6.4, -18.8)], _c("coat", col, mono))
		_line(Vector2(-6.4, -19.2), Vector2(4.2, -19.2), _c("gold", col, mono), 1.1)
		_line(Vector2(16.4, -32.6), Vector2(14.8, -26.4), _c("bead", col, mono), 1.0)
		_line(Vector2(15.4, -28.0), Vector2(4.6, -25.4), _c("bead", col, mono), 0.7)
		for i in 3:
			var q := Vector2(6.4, -19.6).lerp(Vector2(12.2, -18.6), i / 2.0)
			_line(q, q + Vector2(-0.4 - flow * 0.3, 3.2), _c("cloak", col, mono), 1.1)
	_zebra_leg(Vector2(-10, -15), ph, gallop, false, buck, wh, bk, mono)
	_zebra_leg(Vector2(6, -15), ph + 0.5, gallop, rearing, 0.0, wh, bk, mono)


## One of the zebra's legs, barred all the way down.
func _zebra_leg(top: Vector2, ph: float, gallop: bool, tucked: bool, buck: float, c: Color, bk: Color, mono: bool) -> void:
	var swing := sin(ph * TAU) * 5.6 if gallop else 0.0
	var foot := top + Vector2(swing, 15.0)
	if gallop:
		foot.y -= maxf(0.0, cos(ph * TAU)) * 3.4
	var knee := top + Vector2(swing * 0.5 + 1.0, 7.5)
	if tucked:
		knee = top + Vector2(4.4, 4.6)
		foot = top + Vector2(2.4, 9.4)
	if buck > 0.0:
		knee = knee.lerp(top + Vector2(-7.4, -0.4), buck)
		foot = foot.lerp(top + Vector2(-15.4, -2.4), buck)
	_line(top, knee, c, 2.9)
	_line(knee, foot, c, 2.0)
	if not mono:
		for s: Array in [[top, knee, 0.45, 1.4], [top, knee, 0.85, 1.2], [knee, foot, 0.35, 1.0], [knee, foot, 0.68, 1.0]]:
			var a: Vector2 = s[0]
			var b: Vector2 = s[1]
			var q := a.lerp(b, float(s[2]))
			var n := (b - a).normalized().orthogonal() * float(s[3])
			_line(q - n, q + n, bk, 1.1)
	_line(foot, foot - (foot - knee).normalized().orthogonal() * -1.2, bk, 1.9)
