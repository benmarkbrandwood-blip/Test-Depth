#!/usr/bin/env python3
"""The descriptions for the pictures of the crew on a night on the town (docs/plan-g67-ways-and-people.md).

night_prompts.py          list the pictures still to be drawn, each with its seed and prompt
night_prompts.py NAME     one of them, e.g. teller-match

Draw at 1536x864, 8 steps, shift 3 (docs/skill-images.md), then file with record.py as images/night/NAME.webp and run to_game.py.
"""
import os, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
W={
"rauth":"a Germanic man about 55 years old with swept-back grey hair, a trimmed grey moustache and a clean-shaven chin, a dark navy-blue buttoned uniform jacket with one thin gold bar on the chest",
"teller":"a pale European woman about 35 years old with dark brown hair tied back and a clean unmarked face, a mustard-ochre canvas work jacket over dark overalls",
"kovac":"a handsome Croatian man about 30 years old with a tanned face, a strong jaw, shaggy black hair and heavy dark stubble, a worn dark green jacket with a small round gold pin on the chest",
"okoye":"a broad-shouldered Black man about 40 years old with very short hair and a full trimmed black beard, a plain charcoal-grey long-sleeved tunic",
"haro":"a young Spanish woman about 28 years old with olive skin, dark brows and neat black hair in a tight bun, a plain dark teal work coverall with a high collar",
"krol":"a heavyset man about 62 years old with cropped white hair, white stubble and a ruddy weathered face, a faded olive canvas coat over a knitted sweater",
"bakker":"a thin young man about 24 years old with sandy messy hair, a too-large blue-grey boiler suit with rolled sleeves",
"castell":"a proud European woman about 45 years old with sharp features, short silver-streaked dark hair and thin rectangular glasses, a long well-cut rust-brown coat over black clothes",
"anand":"a South Asian woman about 35 years old with a long dark braid, a worn tan leather flight jacket with a soft grey scarf",
"varga":"a tall thin man about 58 years old, bald with a short grey beard and round spectacles, a buttoned slate-blue cardigan",
"brun":"a strong woman about 48 years old with very short boyish iron-red hair and a clean unmarked face, a long dark brown duster coat over plain dark clothes",
"rennick":"a very large muscular man about 33 years old with a shaved head, a wide flat nose and light stubble, a dark quilted vest over a black long-sleeved shirt",
"ferro":"a stocky grey-haired European man about 50 years old with a short beard, completely plain olive deck overalls",
"oyelaran":"a tall young Black man about 22 years old with close-cropped hair, a completely plain navy work jacket",
"quist":"a sturdy Scandinavian woman in her forties with rosy cheeks and a long blonde braid, a completely plain rust-brown coverall with rolled sleeves",
"sato":"a slight East Asian person in their thirties with shoulder-length black hair tied back, a completely plain charcoal flight jacket",
}
ROUL="leaning over a wooden roulette wheel whose pockets are plain blank red and black, watching the little ball, {} , warm crowded casino on a space station"
SPIN="leaning over a wooden roulette table, the wheel spinning so fast that it is a smooth blur of plain red and black rings, watching it, {}, warm crowded casino on a space station"
A={
("rauth","roulette"):ROUL.format("trying and failing to hide a delighted smile"),
("rauth","hat"):"trying on a soft brown felt hat at a hat stall in a evening street market with strings of bare light bulbs, looking into a small round mirror with a pleased smile",
("teller","match"):"standing among cheering spectators in a dark crowded arena, bare fists in the air, shouting with joy, far behind out of focus two boxers fighting in a small spotlit ring",
("teller","parts"):"at a market stall heaped with old brass gears and machine parts, holding up one small brass cogwheel between finger and thumb and grinning at it, warm light",
("kovac","cards"):"sitting at a round green card table in a smoky warm back room, both hands folded over a few cards lying face down on the table, plain solid dark blue cards, a wry smile, plain wooden chips, two other players from behind",
("kovac","noodles"):"on a stool at a steaming noodle stall in an evening street market, laughing with chopsticks in hand over a big bowl of noodles, strings of bare light bulbs",
("okoye","drink"):"at the bar of a cosy tavern, head back in a big warm laugh, holding a mug of dark beer, friends blurred beside, amber lamps",
("okoye","dominoes"):"at a small pavement table in an evening street market playing dominoes with an old man, placing a plain ivory tile and smiling, strings of bare light bulbs behind",
("haro","dice"):"throwing two plain wooden dice across a green felt table in a lively gaming hall, mouth open in astonished laughter, people around cheering, blurred",
("haro","sweets"):"at a sweet stall in an evening street market with a paper bag full of coloured sweets, smiling shyly with one cheek full, strings of bare light bulbs",
("krol","sing"):"singing at the top of the voice beside an old upright piano in a crowded tavern, a mug of beer raised, cheeks red, friends around blurred",
("krol","dumplings"):"at a street food stall eating a hot dumpling from a paper tray, eyes closed in bliss, steam and strings of bare light bulbs",
("bakker","pinball"):"playing an old pinball machine with plain coloured lights in a noisy arcade, leaning into it with the whole body, thrilled",
("bakker","lantern"):"hugging an enormous round glowing paper ball lamp, plain blank orange paper, with both arms, grinning, an evening street market behind with strings of bare light bulbs",
("castell","roulette"):SPIN.format("one eyebrow raised in triumph, plain wooden chips stacked in front"),
("castell","clocks"):"examining a small brass wind-up toy bird at an antiques stall in an evening street market, smiling despite herself",
("anand","dance"):"dancing in a crowded dance hall with coloured lamps, braid flying, laughing",
("anand","scarves"):"at a cloth stall in an evening street market, wrapping a bright yellow scarf round the neck and laughing with the stallholder, strings of bare light bulbs",
("varga","cards"):"at a small card table in a warm tavern, both hands folded over a few cards lying face down on the table, plain solid dark red cards, peering over the round spectacles with a sly smile, other players from behind",
("varga","plant"):"at a plant stall in an evening street market, holding up a small potted lemon tree with five bright yellow lemons in both hands with quiet delight, rows of green potted plants around, strings of bare light bulbs",
("brun","wrestle"):"arm-wrestling a big bearded stranger at a tavern table, both laughing, a crowd cheering around them",
("brun","skewers"):"at a smoky grill stall in an evening street market, a grilled skewer in each hand, laughing, strings of bare light bulbs",
("rennick","match"):"sitting in the front row at a boxing match with a big plain white paper bag of popcorn, on the edge of the seat, wide-eyed like a child, the ring with two gloved boxers blurred behind",
("rennick","kitten"):"in a narrow market lane at night with strings of bare light bulbs, holding a tiny tabby kitten very carefully in two enormous hands, smiling",
("ferro","dominoes"):"playing dominoes at a tavern table, slapping down a plain ivory tile with a big laugh, a mug of beer beside",
("ferro","soup"):"at a street food stall blowing on a bowl of hot soup, contented smile, steam and strings of bare light bulbs",
("oyelaran","dance"):"dancing in a crowded dance hall with coloured lamps, arms wide, laughing",
("oyelaran","shirt"):"at a clothes stall in an evening street market, holding a very bright flowered shirt up against the chest and grinning, strings of bare light bulbs",
("quist","drink"):"clinking mugs of beer with friends in a crowded tavern, roaring with laughter, amber lamps",
("quist","cheese"):"at a cheese stall in an evening street market tasting a slice of cheese, nodding with great approval, strings of bare light bulbs",
("sato","pinball"):"playing an old pinball machine with plain coloured lights in a noisy arcade, a small secret smile, very focused",
("sato","tea"):"at a tiny tea stall in an evening street market, holding a steaming cup in both hands, smiling softly, strings of bare light bulbs",
}
# Added 2026-12-30, at the end so that the seeds above stay the same.
BOOTH="inside a round holographic game booth in a lively arcade, the face bare and clearly seen, no headset, {}, soft blue and gold light"
VIEW="in a dim quiet observation room on a space station, turned three-quarters to us beside a huge window, {}"
GARDEN="in a lush indoor garden under the high glass dome of a space station, {}"
A.update({
("teller","coffee"):"behind the counter of a small cosy coffee bar, delightedly taking apart a big brass coffee machine, brass parts laid out on the counter, steam",
("castell","coffee"):"at a small cafe table, tasting a tiny cup of coffee with eyes half closed in approval, warm lamps",
("ferro","coffee"):"sitting alone and content at a cafe window table with a cup of black coffee, people passing outside blurred",
("rennick","coffee"):"at a small cafe table, carefully holding a tiny coffee cup topped with whipped cream between two enormous fingers, a shy happy smile",
("rauth","vr"):BOOTH.format("both hands holding a pair of invisible reins in front of the chest, leaning forward in the saddle of a glowing horse of light, other translucent horses galloping beside, grinning with delight"),
("haro","vr"):BOOTH.format("arms spread wide and mouth open with joy, a translucent glowing dragon of light curling overhead"),
("krol","vr"):BOOTH.format("diving sideways with both arms out to stop a glowing football made of light, laughing"),
("oyelaran","vr"):BOOTH.format("ducking and laughing with both empty hands up, translucent glowing cartoon robots of light all round"),
("kovac","view"):VIEW.format("pointing up at the stars with a dreamy smile, bright stars and a violet and gold nebula filling the window"),
("varga","view"):VIEW.format("hands behind the back, face lit by an enormous red and gold nebula filling the window, quietly amazed"),
("okoye","view"):VIEW.format("sitting on a bench with a cup of tea, smiling peacefully, two large pale grey moons in the black sky outside"),
("sato","view"):VIEW.format("one hand resting on the glass, calm and happy, three small moons in the black sky outside"),
("anand","garden"):GARDEN.format("walking barefoot on the grass with boots in one hand, laughing, leaves and warm light"),
("brun","garden"):GARDEN.format("bending to smell a big pink rose on a rose bush, eyes closed, a gentle smile"),
("quist","garden"):GARDEN.format("fast asleep sitting against the trunk of an apple tree with red apples, smiling, a blanket over the knees"),
("bakker","garden"):GARDEN.format("kneeling beside a small round fish pond with orange fish, pointing at one of them, delighted"),
})
TAIL="Realistic cinematic photograph, seen from the waist up, one clear main person, face in focus, off duty and having fun, background softly blurred. No weapons, no text, no lettering, no numbers, no signs, no logos: every wall, lamp and awning is blank."

def prompts():
    """name -> (seed, prompt), in order."""
    return {f"{who}-{what}": (9100 + i, f"{W[who][0].upper() + W[who][1:]}, {scene}. {TAIL}") for i, ((who, what), scene) in enumerate(A.items())}


for name, (seed, prompt) in prompts().items() if __name__ == "__main__" else []:
    if (sys.argv[1:] and name not in sys.argv[1:]) or (not sys.argv[1:] and os.path.exists(os.path.join(ROOT, "images/night", name + ".webp"))):
        continue
    print(f"{name}  seed {seed}\n  {prompt}\n")
