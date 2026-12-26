# G44: the ship's console as an old-time terminal (built 2026-12-26)

Written 2026-12-25 from the operator's idea: the Console tab should look like a glowing green phosphor screen (like a cool-retro-term window, an old Apple or DOS machine), not game text on the usual page. The operator's reference pictures are screenshots of a Linux terminal program with a CRT look.

## Is it possible? Yes.
The Godot 4.8 engine can draw this with its own tools; no new engine is needed.

1. **The screen.** Put the console's text and the "Speak to the ship" line inside a `SubViewport` (or a plain `Control` with a `ColorRect` over it), using a `RichTextLabel` for the lines and a line edit for typed orders. The game code that makes the console text and reads orders is unchanged; only where it is drawn changes.
2. **The look.** A full-rectangle shader on top does: slightly curved glass, scanlines, a faint flicker and noise, a soft green glow round bright letters (bloom), a vignette in the corners, and a dark bezel. Free sources to start from (read each licence on the page before copying; I have not tested them in Godot 4.8): [CRTLottes for Godot 4.x](https://godotshaders.com/shader/crtlottes-for-godot-4-x/) (public domain header), [SimpleGodotCRTShader](https://github.com/henriquelalves/SimpleGodotCRTShader) (MIT, scanline and warp settings), [Godot CRT Shader Effect](https://github.com/Pedro8b/projectpx) (MIT), [CRT Display Shader with pixel mask, scanlines and glow](https://godotshaders.com/shader/crt-display-shader-pixel-mask-scanlines-glow-godot-4-4-1/). Writing our own is also small (about 60 lines).
3. **The font.** [VT323](https://fonts.google.com/specimen/VT323/about) is drawn from a DEC VT320 terminal and is under the SIL Open Font License ([licence](https://www.fontsquirrel.com/license/vt323)): free to ship, but the licence text and copyright must go with it and the font must be listed in `game/data/credits.json`. It looks like a DEC terminal, not an Apple II; an Apple II style would need a different font (its licence is not settled, so check before using one).
4. **The behaviour.** Text appears a few letters at a time (the typing effect of the terminal clip); a blinking block cursor; the ship's replies in green, the Captain's own lines in a brighter green; a short start-up sequence the first time each visit ("EAR: idle", the ship's name and the day). Optional amber and white colours as a setting.
5. **Keep it safe.** A setting "Plain console" (default off) shows the old plain text page, for readers who find the glow or curve hard to read, and so the tests can keep reading the text. Contrast and size must stay readable (large letters, strong green on near-black). Nothing in it mentions the making of the game.

## Order of work (when asked)
1. A throwaway page with a `SubViewport`, VT323 and a shader, to tune the look on this computer (curve, glow, flicker).
2. Move the console page's text and entry line into it; keep the node names the tests use.
3. Typing effect, cursor, colours; the Plain console setting; credits entries (font, shader); a test that the console text is still in the page and the setting works.
4. The terminal clip (`story_terminal`, "I am here") can play first on the first ever visit to the console, matching the new look.

## Risks
- Curved glass and blur reduce legibility for long ship replies; keep the curve slight.
- The text-entry line inside a shader-warped viewport can feel off when clicking; keep the real input a normal control, and warp only the picture.
- Cost: small. Under a day for the look, a day for the page and tests.

## Built 2026-12-26
`game/ui/crt_console.gd` (bezel, glass shader with scanlines, vignette and flicker over the page's own controls, VT323 letters at size 26 with a faint glow, green and bright green as in the ship-waking film, a typed-out newest reply, a blinking caret). No curved warp: the glass is drawn over the real controls, so clicking stays exact. Setting "Console screen: old green screen / plain text" on the Settings page (`ConsolePlain`, kept in `user://settings.cfg`; default is the green screen). The console tab shows no film (operator, 2026-12-26): the ship's waking has its own large card instead (`events/awakening`: the lights-on film then the console film, one after the other, with the `sting_waking` sound). Font and licence in `game/art/fonts/`, credits section "The ship's console screen". Tests: the green screen holds the entry line, and Plain console shows the usual page with the same text. Not yet seen on a real screen by Claude (no display of its own): the operator should check size, glow and the scanline strength.
