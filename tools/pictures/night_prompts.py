#!/usr/bin/env python3
"""The descriptions for the pictures of the crew on a night on the town (docs/plan-g67-ways-and-people.md).

night_prompts.py          list the pictures still to be drawn, each with its seed and prompt
night_prompts.py NAME     one of them, e.g. teller-match

Draw at 1536x864, 8 steps, shift 3 (docs/skill-images.md), then file with record.py as images/night/NAME.webp and run to_game.py.
"""
import os, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
W={
"rauth":"a Germanic man about 55 years old with swept-back grey hair and a trimmed grey moustache, a dark navy-blue buttoned uniform jacket with one thin gold bar on the chest",
"teller":"a woman about 35 years old with dark brown hair tied back, a small grease smudge on one cheek, a mustard-ochre canvas work jacket over dark overalls, no goggles",
"kovac":"a man about 30 years old with tousled black hair and dark stubble, a worn dark green jacket with a small round gold pin on the chest",
"okoye":"a broad-shouldered Black man about 40 years old with very short hair and a full trimmed black beard, a plain charcoal-grey long-sleeved tunic",
"haro":"a young woman about 28 years old with neat black hair in a tight bun, a plain dark teal work coverall with a high collar",
"krol":"a heavyset man about 62 years old with cropped white hair, white stubble and a ruddy weathered face, a faded olive canvas coat over a knitted sweater",
"bakker":"a thin young man about 24 years old with sandy messy hair, a too-large blue-grey boiler suit with rolled sleeves",
"castell":"a proud woman about 45 years old with sharp features, short silver-streaked dark hair and thin rectangular glasses, a long well-cut rust-brown coat over black clothes",
"anand":"a South Asian woman about 35 years old with a long dark braid, a worn tan leather flight jacket with a soft grey scarf",
"varga":"a tall thin man about 58 years old, bald with a short grey beard and round spectacles, a buttoned slate-blue cardigan",
"brun":"a strong woman about 48 years old with cropped iron-red hair and a pale scar through one eyebrow, a long dark brown duster coat over plain dark clothes",
"rennick":"a very large muscular man about 33 years old with a shaved head, a broken nose and light stubble, a dark quilted vest over a black long-sleeved shirt",
"ferro":"a stocky grey-haired man about 50 years old with a short beard, completely plain olive deck overalls",
"oyelaran":"a tall young Black man about 22 years old with close-cropped hair, a completely plain navy work jacket",
"quist":"a sturdy red-cheeked woman in her forties with a long blonde braid, a completely plain rust-brown coverall with rolled sleeves",
"sato":"a slight East Asian person in their thirties with shoulder-length black hair tied back, a completely plain charcoal flight jacket",
}
ROUL="leaning over a wooden roulette wheel whose pockets are plain blank red and black, watching the little ball, {} , warm crowded casino on a space station"
A={
("rauth","roulette"):ROUL.format("trying and failing to hide a delighted smile"),
("rauth","hat"):"trying on a soft brown felt hat at a hat stall in a lantern-lit night market, looking into a small round mirror with a pleased smile",
("teller","match"):"on their feet in the crowd at a boxing match, both arms up, shouting with joy, the bright boxing ring with two gloved boxers far off and blurred in the background",
("teller","parts"):"at a market stall heaped with old brass gears and machine parts, holding up a small brass cogwheel with a grin like a child with a sweet, lantern light",
("kovac","cards"):"sitting at a round green card table in a smoky warm back room, holding a fan of playing cards seen only from their plain blue backs, a wry smile, plain wooden chips on the table, two other players from behind",
("kovac","noodles"):"on a stool at a steaming noodle stall in a night market, laughing with chopsticks in hand over a big bowl of noodles, paper lanterns",
("okoye","drink"):"at the bar of a cosy tavern, head back in a big warm laugh, holding a mug of dark beer, friends blurred beside, amber lamps",
("okoye","dominoes"):"at a small pavement table in a night market playing dominoes with an old man, placing a plain ivory tile and smiling, lanterns behind",
("haro","dice"):"throwing two plain wooden dice across a green felt table in a lively gaming hall, mouth open in astonished laughter, people around cheering, blurred",
("haro","sweets"):"at a sweet stall in a night market with a paper bag full of coloured sweets, smiling shyly with one cheek full, lanterns",
("krol","sing"):"singing at the top of the voice beside an old upright piano in a crowded tavern, a mug of beer raised, cheeks red, friends around blurred",
("krol","dumplings"):"at a street food stall eating a hot dumpling from a paper tray, eyes closed in bliss, steam and lanterns",
("bakker","pinball"):"playing an old pinball machine with plain coloured lights in a noisy arcade, leaning into it with the whole body, thrilled",
("bakker","lantern"):"carrying a huge round orange paper lantern through a night market with both arms, grinning",
("castell","roulette"):ROUL.format("one eyebrow raised in triumph, plain wooden chips stacked in front"),
("castell","clocks"):"examining a small brass wind-up toy bird at an antiques stall in a night market, smiling despite herself",
("anand","dance"):"dancing in a crowded dance hall with coloured lamps, braid flying, laughing",
("anand","scarves"):"at a cloth stall in a night market, wrapping a bright yellow scarf round the neck and laughing with the stallholder, lanterns",
("varga","cards"):"at a small card table in a warm tavern, holding a fan of playing cards seen only from their plain red backs, peering over the round spectacles with a sly smile, other players from behind",
("varga","plant"):"at a plant stall in a night market, holding a small potted lemon tree in both hands with quiet delight, lanterns",
("brun","wrestle"):"arm-wrestling a big bearded stranger at a tavern table, both laughing, a crowd cheering around them",
("brun","skewers"):"at a smoky grill stall in a night market, a grilled skewer in each hand, laughing, lanterns",
("rennick","match"):"sitting in the front row at a boxing match with a paper cone of popcorn, on the edge of the seat, wide-eyed like a child, the ring with two gloved boxers blurred behind",
("rennick","kitten"):"in a narrow lantern-lit market lane, holding a tiny tabby kitten very carefully in two enormous hands, smiling",
("ferro","dominoes"):"playing dominoes at a tavern table, slapping down a plain ivory tile with a big laugh, a mug of beer beside",
("ferro","soup"):"at a street food stall blowing on a bowl of hot soup, contented smile, steam and lanterns",
("oyelaran","dance"):"dancing in a crowded dance hall with coloured lamps, arms wide, laughing",
("oyelaran","shirt"):"at a clothes stall in a night market, holding a very bright flowered shirt up against the chest and grinning, lanterns",
("quist","drink"):"clinking mugs of beer with friends in a crowded tavern, roaring with laughter, amber lamps",
("quist","cheese"):"at a cheese stall in a night market tasting a slice of cheese, nodding with great approval, lanterns",
("sato","pinball"):"playing an old pinball machine with plain coloured lights in a noisy arcade, a small secret smile, very focused",
("sato","tea"):"at a tiny tea stall in a night market, holding a steaming cup in both hands, smiling softly, lanterns",
}
TAIL="Realistic cinematic photograph, seen from the waist up, one clear main person, face in focus, off duty and having fun, background softly blurred. No weapons, no text, no lettering, no numbers, no signs, no logos."

for i, ((who, what), scene) in enumerate(A.items()):
    name = f"{who}-{what}"
    if (sys.argv[1:] and name not in sys.argv[1:]) or (not sys.argv[1:] and os.path.exists(os.path.join(ROOT, "images/night", name + ".webp"))):
        continue
    print(f"{name}  seed {9100 + i}\n  {W[who][0].upper() + W[who][1:]}, {scene}. {TAIL}\n")
