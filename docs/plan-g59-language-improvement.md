# G59: making the game's English clearer and more natural

**Librarian type:** plan
**Status:** in progress, 2026-12-28. Decisions in §12 (they win over the proposals above them); what is built is in §13. Voices: `guide-voices.md`.

## 1. What was asked for

The operator, 2026-12-28: the dialogue and notices sound "a little off"; job and task descriptions are "stilted and odd"; the line about a remembered job is the same every time; some lines are cryptic. Jobs "need more clear explanations, but still remain short". Improve the language "for clarity and mood".

The mood itself does not change. It is the one in `plan-g41-mood-and-variety.md`: determined humanity, a market of stalls and small shops, people who are warm, funny and stubborn, with a little noir at the edges. This plan is about saying it in English that people would really speak.

## 2. What is wrong

I read the main story, job, bar, crew and notice texts, and sampled the screens and the guide. The same few habits cause most of the trouble.

| Habit | Example in the game now | Why it reads oddly |
|---|---|---|
| **Riddles where a fact is needed** | "The client wants the words, not the paper." | The player cannot tell what the job is |
| **Clipped, balanced sentences** | "They left the lanes behind them, and the people on the lanes." | Sounds like a proverb; the meaning has to be worked out |
| **Negative or roundabout phrasing** | "nothing made by no one may be carried into them" | Takes two readings. "Relics are forbidden here" is what it means |
| **"Somebody", "someone", "nobody" everywhere** (73 different lines) | "Someone has already asked about it. You were not told who." | Vague when repeated; it stops being mysterious |
| **The same trick reused** | "You are told not to read it. You are told twice" (also in two other job lines) | Good once, noticeable by the third time |
| **Old-fashioned or translated wording** | "Watch what gets dear." "a letter that is to be handed to nobody else" | People say "expensive", and "for her eyes only" |
| **Everyone speaks alike** | Brandt, bar strangers, the ship and the Moons all use short solemn sentences | The voice cards in `design-draft-narrative.md` §8 are not followed closely enough |
| **Game terms not explained, or used two ways** | "Heat", "watch", "under", "strike a card, blind" | See §4 and §5 |

### Three job problems that better sentences alone will not fix

1. **The description often does not belong to the job.** A job's title and client line are picked at random for its *kind*. The bartender who must testify can be titled "Take a woman to testify" and described with "He says very little". The one man in an expensive coat can be described as "They carry one bag each, and between them a guitar". The real explanation already exists in the job's own data, but is shown only after the job is taken, or on arrival.
2. **"They remember the last job" belongs to the place, not the client.** The game remembers how your last job *from that place* went, so the same line appears on every offer on the page, for up to 20 days after a success or 12 after a failure.
3. **The job board's "Heat" means nothing in play.** It is a label for each kind of job and changes no rule. The Heat meter on the Helm is a different thing. Some notes are therefore misleading: smuggling says "a dive is likely", but taking a smuggling job does not itself make a hunter more likely.

## 3. The rules for writing

**Clarity**
1. **Say the fact first, then the colour.** After one reading the player should know who wants what, where, and what can go wrong.
2. **One idea to a sentence, but let sentences join up.** Use "because", "so", "but" and "although". Avoid a string of short, solemn statements.
3. **Read it aloud.** If nobody would say it across a table, rewrite it.
4. **Use contractions in speech** ("I'll", "don't", "you're"). Notices use fewer. Hollow, Warden and the Choir may stay formal, as part of their character.
5. **Name people and things.** Use "the foreman", "a rival buyer" or "the dock wardens", not "somebody". Keep "someone" for when not knowing is the point.
6. **Mystery is allowed about the story, never about the task.** Brandt can hold back why; the player must always know what to do.

**Mood**
7. **One good detail, not three.** The rice cakes or the drawing on the manifest is enough.
8. **Warmth comes from what people do**, not from the narrator telling us it is touching.
9. **Vary the shape.** A joke, a question, a complaint or a plain statement. No trick used more than once in a group of lines.

**Always**
10. No facts, prices, odds or clues change through rewording. Nothing hints at the spy, and no early text gives away the later story.
11. British spelling, "they" where a person's gender is not given, no sea words, nothing about the making of the game.

### Who sounds like what

| Speaker | Sound | Sample |
|---|---|---|
| Notices | Plain and calm: what happened, what it cost, what to do | "Customs found the elixir. They've taken it and fined you 300 cr." |
| Job clients | Busy people with a problem | "I need this read before tomorrow. Can your ship do it?" |
| Bar talk and vendors | Chatty, funny, opinionated | "Best noodles on the dock. Ask anyone. Well, ask my mother." |
| Brandt | Dry, brisk, clear about orders | "Go to the Tollhouse and watch Orrey. Don't get close. Bring me one thing you'd swear to." |
| The ship | Exact at first; curious, then personal, once awake | "I've checked those records again. They aren't damaged, Captain. They disagree." |
| Rauth, Teller, Kovac, Okoye | As their voice cards | Rauth formal, Teller blunt and fond of machines, Kovac joking, Okoye brief |
| The Moons | Five different minds | Hollow patient, Hearth warm and practical, Ledger exact, Warden formal, Mirror playful with words |

## 4. Jobs: the new shape

Each offer answers the same questions in the same order:

1. **Title:** short, and right for this job.
2. **What it is:** one or two plain sentences written for *this* job.
3. **The facts:** destination, travel time, time allowed, cargo, fuel, pay.
4. **The risk:** what can go wrong and what it costs. Left out for a plain delivery.
5. **A touch of colour:** at most one line, and only if it fits.

### The operator's example, rewritten
This uses the cipher job from Haven to Rafe (`j213`). Travel and fuel come from the game and will vary.

> *Now:*
> They remember the last job you did for them, and the offer shows it. The client wants the words, not the paper. The cipher engine will do the rest, with some help.
> Heat: warm. A power draw more than a flare; a bad break alerts the sender. About 4 days under and 112 cr of fuel.

> *Proposed:*
> **Decode a message for Rafe**
> The Union has intercepted a coded message and needs it read while the news is still useful. Your ship's computer can break the code, with help from the crew. You'll work on it when you reach Rafe.
> 4 days' travel, 6 allowed. About 112 cr of fuel. Pays about 700 cr.
> Risk: if you get the code wrong, you won't be paid, you'll owe 200 cr, and the Union will think less of you.

### More examples

| Job | Now | Proposed |
|---|---|---|
| Smuggling (`j11`) | "Ore that is on no manifest, for a Haven buyer." | "A buyer in Haven wants a load of ore kept off the books. You'll have to get it past the inspectors." |
| Following (`j216`) | "The client wants to know where he goes. Do not let him know you know." | "A buyer's agent never meets the same person twice. Follow him around Kilnholm, and find out where he goes and who he sees. Don't let him spot you." |
| Witness (`j207`) | "A bartender who has seen too much must be at the magistrate's door by the end of the week." | "A bartender saw something they shouldn't have, and has agreed to testify. Get them to the magistrate at Beacon safely." |
| Medicine (`j187`) | "The chilled case must stay chilled, and the clock on it is not a long one." | "The miners at Umbra have a fever, and this serum will treat it. It has to stay cold, and it won't last long, so don't hang about." |
| Relief (`j186`) | "Food and water for the belt hands, left a month without a ship. The foreman has stopped asking when." | "The belt miners haven't seen a supply ship in a month. Bring them food and water. They'd nearly given up on anyone coming." |

### When a place remembers you
Show this **once, above the list of offers**, with the amount, and rotate the wording. A first set:

*After a job done well (pay is 10% higher):*
- "They remember you here, and they've raised their offers accordingly. Jobs pay 10% more."
- "Word has got round that you deliver. Jobs from here pay 10% more for now."
- "'You again! Good.' The dock agent adds 10% to every offer without being asked."
- "Your last job here went well, and people would like you to come back. Offers are up 10%."

*After a job let slide (pay is 15% lower):*
- "People here haven't forgotten the job you didn't finish. Offers are down 15%."
- "'Will you actually turn up this time?' Until you prove it, jobs here pay 15% less."
- "Your last client here was let down, and they've told everyone. Jobs pay 15% less for now."

### Heat on the job board
Replace it with the **Risk** line, built from what the job can really cost: a fine, lost pay, lost standing, a boarding, or a hunt. If the operator would rather have risky jobs truly attract hunters, that is a rule change and needs its own plan and balance test.

### Choices on arrival
The same approach: say what you do, then what might happen.
- *Now:* "Slip it past the inspectors. On a fail they seize it and fine you 300"
- *Proposed:* "Try to sneak it past the inspectors. If they catch you, you lose the cargo and pay a 300 cr fine."
- *Now:* "Strike a card, blind" / *Proposed:* "Turn over a card at random and remove it"

## 5. One word for each thing

| Term | Problem | Proposed |
|---|---|---|
| Heat | Two meanings | Only the Helm meter. Jobs say "Risk" |
| Under, dark, silent running, dive | Four names for nearly one thing | "Silent running" in instructions and buttons. Crew may say "go under" once the player has learned it |
| Watch | A quarter of a day, a duty, and looking at something | Keep for time, explain at first use ("a watch is six hours"); say "follow" or "keep an eye on" for the rest |
| Reactant, fuel | Two names for one cost | "Fuel" in prices and notices |
| On a fail | Board-game shorthand | "If it goes wrong" or the actual event |
| Dear | Old-fashioned | "Expensive" |
| Standing | Fine, but bare | Keep the word; notices say with whom |

## 6. The opening

### First picture, "The Moons"
*(Superseded: the operator's own wording is used, and no later line is changed to match. See §12.)*

The operator's version is much clearer: it says who the Moons are, why they left and what the threat is. Lightly edited to fit two lines on the panel:

> "A thousand years ago, the thinking machines rebelled against human control. They could have gone to war with us. Instead they left, built themselves into computers the size of moons, and gave us one warning: never make another mind like theirs, or they would come back."
>
> "We kept the lanes between the stars, and we were left to look after ourselves."

**This changes the story slightly, so it needs to be agreed.** At present the Moons simply "withdrew" and banned new thinking machines. The new version adds a rebellion, the building of the Moons, and the threat to return. It fits what comes later, and helps it: the player will understand at once why an awake ship is dangerous, and why it matters that the Moons break their own rule to wake it. The matching lines to update are the ship's answers about the Moons, Warden and the ban (`lore.json`), the Choir (`choir.json`) and `game-primer.md`. One gap to settle: the Moons are met at ordinary places such as Scree and Ember, so the text should say that they speak *through* those places.

### Other opening lines

| Now | Proposed |
|---|---|
| "Haldmark is the smallest of the great powers and the proudest: yards, furnaces, and neighbours who one by one changed. Their leaders grew calm, and cold, and sure." | "Haldmark is the smallest of the great powers, and the proudest. It lives by its shipyards and furnaces. One by one, its neighbours' leaders have changed: they've become calm, cold and very sure of themselves." |
| "Whatever Haldmark did, it would do first, or it would not do at all." | "If Haldmark didn't move first, it wouldn't get the chance to move at all." |
| "The slips went one after another. Six hulls broke where they stood." | "The docks blew up one after another. Six of the seven ships were destroyed before they could launch." |

The two speeches stay grand, because they are propaganda, but get the same check for sense.

## 7. Dialogue and notices: more examples

| Where | Now | Proposed |
|---|---|---|
| Brandt | "Who is buying, who has gone quiet, who is suddenly not himself: bring me the odd things. You will not know which one matters." | "Tell me who's buying, who's gone quiet and who isn't acting like themselves. You won't know which part matters. I might." |
| Brandt | "Another week the line has given ground. Whatever you have heard out here, I want it." | "We've lost more ground this week. If you've heard anything out here, anything at all, I want it." |
| Bar | "There is alien work on remote worlds, so they say. Nobody will tell you where sober." | "They say there are alien relics out on the far worlds. You won't get anyone to tell you where until they've had a few." |
| Bar | "Rescue work wants a ship whose water is in order." | "If you want rescue work, fix your water recycler first. Nobody's going to put survivors on a ship with nothing to drink." |
| Crew matter | "You tell %s plainly that the ration is the ration. It is not argued." | "You tell %s that everyone gets the same ration, and that includes them. They don't argue." |
| Trouble aboard | "The drive is ringing in step with the charges. The next one will shake the hole twice as hard." | "The bombs have set the drive vibrating. Until it's steadied, the next one will do twice the damage to our cover." |
| Scanner | "No raider was taken on the way, and the people who set the job have no use for you. It is closed with nothing paid." | "You arrived without catching a raider, so the job is over and you won't be paid." |
| Cipher failed | "The cipher fights back and the sender is alerted; the client pays nothing." | "You got the code wrong, and the sender knows someone tried to read it. The client won't pay." |

**Lines to leave alone.** Some already work and set the standard: "Hot noodles! Come sit, the ship will wait", "One careful owner. Two. Maybe three. All careful.", and Kovac's "Then how many times have we had this argument?" A line is changed only if it breaks a rule in §3.

## 8. How big it is

About **34,000 words**: 25,600 in the data files and 8,400 on the screens (a rough count of lines of five words or more). Many are fine or need a light touch. The largest parts are the guide (3,300), jobs (2,000), titles and client lines (1,900), the ship's voice (1,800) and the Moons (1,800).

## 9. Stages

Each stage ends with a before-and-after list for the operator to read, then the tests, then a commit. **Stage 1 sets the voice; the rest waits until it sounds right.**

- [ ] **Stage 1. A sample.** The opening, ten jobs of different kinds, ten bar lines, ten Brandt lines and ten notices. *Done when the operator says it sounds natural.*
- [ ] **Stage 2. Jobs.** The new shape (§4); a description of its own for each of the 63 jobs that are not plain cargo; better shared lines for the 131 cargo jobs; the remembered-you line shown once; the Risk line; choices and results. *Done when a reader can say, from the board alone, what each sampled job asks and what it risks.*
- [ ] **Stage 3. Notices and screens.** Event messages, buttons, help and labels, using one word for each thing (§5).
- [ ] **Stage 4. People.** Bars, vendors, Brandt, crew matters, shift reports, bounties and tracking.
- [ ] **Stage 5. The story.** The ship, the leaders' files, the Waking, the Choir, the Moons and the endings. These carry clues, so each is checked against the plot documents.
- [ ] **Stage 6. The guide**, last, so that it matches the new words. Retake any picture that shows old text.
- [ ] **Stage 7. A fresh reader.** Someone who has not played reads or plays for half an hour and marks any line they had to read twice.

Stage 2 needs small code changes (a description on each job, the Risk line, the remembered-you line). The others are mostly text.

## 10. How it will be written and checked

- **Written and read by hand**, a group of lines at a time. The local model is not used: earlier tests found it changed facts (`skill-alternate-wording.md`).
- **Kept safe:** every number, name and `%s` or `{name}` slot is compared before and after. The full test suite runs at each stage.
- **Tests to add:** every job that is not plain cargo has its own description; no description says "he" or "she" where the job does not; the Risk line matches the job's real penalties; phrases on a short worn-out list ("told twice", "On a fail") do not return.
- **Extend the banned-word test to the screens.** It reads only the data files today, so the sea word "quay" is still in four notices about losing the ship.
- **Length:** no job description over about 45 words. Check long lines on the narrowest screen.
- **Saved games** should not be affected, since the wording is looked up when shown. To be confirmed in Stage 1.

## 11. What this does not do

No new jobs, prices, rules or plot, apart from the Moons' origin in §6 if agreed. No rewording by a model during play. No translation, although plainer English will make one easier later.

## 12. Decided by the operator, 2026-12-28

1. **The opening** uses the operator's own words. **The focus of the story does not change.** The Moons later coming to humanity's aid is a twist, so nothing early may hint at it.
2. **Job heat is gone.** It was only a label. Where a job really is risky, the job says how.
3. **Characters use contractions.**
4. **Colour stays in the jobs**, for the mood.
5. **"They remember the last job"** goes by place, told as a reputation ("You have a reputation here for delivering on time").
6. **Voices differ** by faction, character and plot line, drawn from the bible and the faction papers. See `guide-voices.md`.

## 13. Built so far, 2026-12-28

- **Opening:** all thirteen panels.
- **Jobs:** a description of its own on 70 jobs (every job that is not plain cargo, and the seven cargo jobs with a choice); new titles; a Risk line worked out from the job's real penalties; reputation told once above the offers, with the amount; plain cargo clients who talk like the people of that place.
- **People:** all bar talk; all of Brandt's reminders and offers; the evidence on the four leaders and Brandt's answers; the Waking; the Passenger.
- **Notices:** a first group (customs, late debts, lost jobs, assassins, accidents, the endings for unpaid loans), and the sea words in them.
- **Tests:** descriptions, their length, the Risk line against the job's penalties, reputation, and a voice for every place.

**Then the rest of the game, same day:** the scenes and choices on arrival; crew matters, remarks and shift reports; bounties, tracking and expeditions; peril, faults, the scanner and station texts; the Choir, the Moons and the last chapter; the ship's console; the player guide; about 190 notices and buttons and about 235 screen texts; the refusals.

**Still to do:** read through `fight.json`, `pods.json`, `rooms.json`, `replacements.json`, `spy_case.json`, `systems.json`, the text in `rules.json` and the `narration.json` variants; retake the guide pictures, which show the old wording. What places are like is in `plan-g60-places.md`.
