# itch.io page and upload plan (Windows and Linux only)

Drafted 2026-12-27. The operator does the login, the page edits and every button press on itch.io; nothing here has been posted.
No Mac build is offered (cost of signing); see `docs/plan-g52-packaging.md`. Name and bundle id are still the working ones.

**Facts checked in itch's own pages on 2026-12-27** (search results; confirm on your edit page, itch changes its screens):
- Page visibility has three kinds: **Draft** (reached by editors and people with the secret link), **Restricted** (not on browse, search or profile
  pages and not indexed by search engines; you can add a **password** and/or require a **download key**; people can also be added by name), and **Public**.
  The access-control page is `itch.io/docs/creators/access-control`. A forum answer from an itch admin says Draft mode did not work for downloadable games
  at that time, so **use Restricted with a password**, not Draft. A password can be given in the link as `?password=...`.
- Generative AI: itch asks you to say whether a project contains generative-AI output and which kinds (graphics, sound, text and dialogue, code). Pages
  with undisclosed AI output may be hidden from browse. Our credits already say all four apply. Rules: `itch.io/docs/creators/quality-guidelines#ai-disclosure`.
- **Not confirmed by a search; check on the page when you create it:** cover image size (commonly 630 x 500, at least 315 x 250), whether trailers
  must be a YouTube or Vimeo link (the page has a "gameplay video or trailer" box that takes those links), and the size limit per uploaded file
  (use butler, below, which handles large files).

## Stage 1: private beta (now)
- Create the project: kind **Downloadable**, classification **Game**, genre **Strategy / Simulation** (tags: space, text-based, strategy, sci-fi, singleplayer, procedural, ai-assisted).
- Visibility **Restricted**, a password you choose. Give the password and link to each tester in a private message.
- Uploads: `dist/TestDepth-0.1.0-beta1-windows.zip` and `dist/TestDepth-0.1.0-beta1-linux.tar.gz`. Mark them Windows and Linux. Do not upload the Mac zip.
- Faster for later builds: itch's command-line uploader **butler** (`itch.io/docs/butler`), one channel per system, so testers get updates:
  `butler login` (the operator, once, opens a browser), then
  `butler push dist/TestDepth-0.1.0-beta1-windows.zip YOURNAME/test-depth:windows --userversion 0.1.0-beta1` and the same for `linux`.
  I will not run butler or log in for you.
- Before the first upload, check the files do not carry your own name beyond what the credits say (the credits name is the one you approved).

## Stage 2: public page (after feedback)
- Flip to **Public**, remove the password. Price: free or pay-what-you-want to begin. Keep the AI disclosure ticked.

## The page (paste-ready draft)

**Title:** Test Depth (working title)
**Short description (the line under the title):** Command a ship that hides in subspace, hunted by warships, with a spy aboard.

**Body:**

> You command the last experimental ship in a war that has taken the nations. It hides in subspace; to vent its heat it must surface, and
> the hunters are watching for it. Someone aboard is a spy. You have a crew you do not yet trust and a remit that frightens you: go undercover,
> take a career (trader, bounty hunter, botanist, tracker, kidnapper, assassin, relic hunter, and more), listen in the bars and markets, follow the
> targets, and find out what the war is really for.
>
> **What you do**
> - Travel a map of 13 star systems. Take jobs, trade goods, pay or dodge the lenders, mend the ship, keep the crew in heart.
> - Run silent while a hunter sweeps overhead. Jump in front of ships in a turn-based duel. Board prizes. Fight in the bars.
> - Question the crew, search the ship, and decide whom to accuse. The spy is different every time.
> - Play your own career, or follow the story as it goes deeper.
>
> **Neglect the ship and it will kill you.** Skip repairs, run a tired crew into a fight, borrow past your means, and the game can end in a lost warp, a doomed brawl or a boarding.
> You can save at any time, and the game saves by itself.
>
> **How it plays:** a text-and-map game with buttons, pictures and short film clips. Optional: if you run **Ollama** on your computer with the
> `qwen3:4b-instruct` model (about 8 GB of graphics memory is comfortable), you can also type orders and talk to the ship. Without it, the buttons do everything.
> Nothing is sent over the internet; the game collects nothing.
>
> **Early test build.** Expect rough edges. A short list of questions comes in the download; I would love to hear where you got stuck, bored or annoyed.
>
> **Windows note:** the build is not code-signed yet, so Windows shows "Windows protected your PC". Click **More info**, then **Run anyway**.
>
> **Content notes:** fights and killing (including hired killing and boardings where crews die), kidnapping, debt and threats from loan sharks, war, and
> death of the player's character. Text is in English.
>
> **Made with AI:** this game was designed, written, drawn and scored with the help of AI, directed and checked by a person. Code and writing: Claude (Anthropic).
> Pictures: Z-Image Turbo, Qwen-Image-Edit. Film clips: LTX-Video. Music: Stable Audio Open. **Powered by Stability AI.** Full credits and licences are in the game and in the download.

**Information box:** Platforms Windows, Linux. Status "In development". Author: your itch name. Genre Strategy; Tags as above. Average session: 1 to 3 hours. Inputs: mouse, keyboard.
**System requirements (put in the body or the page's details):** Windows 10 or later, or a recent Linux; a graphics card with OpenGL 3.3 (almost anything from the last 10 years);
about 400 MB free disk space. For typed orders: Ollama and an 8 GB graphics card.
**AI disclosure on the page form:** Yes; kinds ticked: graphics, sound, text and dialogue, code.
**Community:** turn on comments or a discussion board so testers can write on the page; pin a topic "Bug reports" and one "What I thought".

## Assets to prepare
- Cover image (the size itch asks for): a still from the title picture or the harmonic-wave picture, no lettering over it except the title, if added by hand.
- Screenshots: made, 12 full-size 1280 x 720 PNGs in `dist/promo/screenshots/` (title, crew, map, jobs on offer, market, bar, scanner contact and hunt, silent running, jump duel, two blade fights). Remake with `tools/promo/capture.sh SHOT` then `tools/promo/screenshots.sh`. Pick 5 to 8; an ending screen is not among them yet.
- Trailer: link a YouTube or Vimeo video (the promo cuts, `docs/plan-promo-videos.md`).
- "Powered by Stability AI" appears on the page and in the Credits screen (done in game).

## Invites
See the call for testers in `docs/plan-g52-packaging.md`. Posting it in public places is yours to do.

## Before going public (checks)
- [ ] Credits complete (`game/data/credits.json`): add any new model, font or tool.
- [ ] The first-start path works on a fresh Windows machine (ask one tester).
- [ ] Decide the final name; if you change it, change `config/name`, the credits title, `PLAYING-*.txt` and the export presets (`export_presets.cfg` product name).
- [ ] FT13 to FT15 in `docs/final_todo.md`.
