# Gretchens Salon

A private 2D game for one 7-year-old girl: she grooms and dresses Gretchen, a wire-haired dachshund (Rauhaardackel).
Sister of "Meine kleine Küche" (`kuenstl/cooking-app`): same look, same rules, same tablet.
Godot 4.8, GDScript only (no C#). One target device: Samsung Galaxy Tab A11+ (11", 1920x1200, landscape, no S Pen).
The developer works on Ubuntu.

## Hard rules
- No ads, in-app purchases, analytics, accounts, external links or third-party SDKs.
- Fully offline. The Android export preset must not request INTERNET or any other permission.
- No timers, no failing, no daily rewards or streaks. No scores or stars to compare either.
- Gretchen is never sad, hurt or afraid. Mud, foam and too long hair are funny.
- Original art only. No existing characters or brands.

## Design for age 7
- Gretchen is a real dog and looks like her: slate back, silver sides, dark tail and nose bridge, reddish beard and paws, light shaggy
  hair on her head. The colours are in `tools/draw_lib.py`. Photos of her or the family never go into the repository.
- All player-facing text is simple **Austrian** German (Gatsch, Haube, Kasten, Mascherl, Leiberl, Patschen, Packerl, beuteln).
- The look is **Austrian, not Bavarian**: red-white-red, green and wood. No blue-and-white checks.
- Everything she can tap has a thick lower edge or is yellow. Plain boxes have a thin border. Yellow also means "chosen" or "useful now".
- Every sentence is read aloud: a file from `audio/voice/` if present, otherwise German text-to-speech, otherwise silence. Never crash.
  The files are made by `tools/make_voices.py` (Azure, Austrian voice Ingrid) from the table in `README.md`. It costs a little money, so ask first.
- Touch targets at least 160 px. Generous gesture tolerance: at 82 % the game does the rest. Instant picture and sound feedback.
- If she makes no progress for 5 seconds, an animated hand shows the gesture.
- Hair dryer and scissors show the "Mit Erwachsenen" symbol.

## Technical rules
- Compatibility renderer, 1920x1200 viewport, stretch `canvas_items`, aspect `expand`.
- Statically typed GDScript, tabs, no script warnings. Check the 4.8 docs when unsure.
- Gestures read only `InputEventScreenTouch` / `InputEventScreenDrag`. `emulate_touch_from_mouse` makes the mouse a finger.
- Progress is saved in `user://` only.

## How it fits together
- `scenes/main.gd` switches screens. Screens inherit `screen.tscn`, build themselves in `_open()` and emit `navigate(screen)`:
  `zimmer` (start), `bad`, `packerl`, `kasten` (wardrobe), `album`.
- `Gretchen` is the dog. She is 1440x1100 and gets scaled as a whole, her head is an extra picture of 720x760 at (700, 0).
  Clothes are drawn in the same picture sizes, so there are no positions in the code.
- `Fur` holds the state: every cell of the fur is wet, foamy, dirty and tangled from 0 to 1. `FurView` draws it, `fur.gdshader` makes wet fur dark.
- `bad.gd`: every tool works at any time. `_wanted_step()` works out from the fur alone what helps next, so it can never get stuck.
  Keep it that way: no step may depend on the order in which she did things.
- `data/clothes/*.tres` are `Garment`s, `Wardrobe` finds them on its own. `present` is 0 (there from the start) or the number of the bath that brings it.
- A photo is only the saved outfit, `Photo` draws it anew. `Wardrobe.clean_outfit` makes old or damaged files harmless.
- Pictures are named without folder or extension and loaded through `Art`.

## Adding clothes
1. Draw it in `tools/draw_clothes.py`, run `python3 tools/draw_art.py && node tools/render_art.mjs <name>`.
2. Copy a file in `data/clothes/`. Give it a new `id` (= name of the picture), the next `order`, and `present` 0 or the next free number.
3. Add the name to both tables in `README.md`, then run the tests.
4. New pictures and sounds block publishing until the developer has looked at them: `tests/check_private.sh --allow`.
   Never run this for scanned drawings or recordings without asking, because the repository is public.

## Commands
```bash
godot --headless --import                                 # import, shows script errors
tests/run_all.sh /path/to/godot                           # all checks and a full play-through
godot --headless --fixed-fps 60 res://tests/run_tests.tscn -- --part=bath              # units, bath, order, clothes, album or layout
godot --fixed-fps 60 res://tests/run_tests.tscn -- --part=clothes --shots=/some/folder  # with pictures
```
`.github/workflows/build.yml` tests every push to `main` and every pull request, builds website and APK, and publishes from `main` only.
Never weaken a test to make it pass.

## Traps
- Godot adds INTERNET by itself for one-click deploy. Install the exported APK with `adb install -r` instead.
- `addons/android_manifest` adds the text-to-speech `<queries>` entry. It needs the Gradle build, so keep `use_gradle_build` on.
- **Never write `@export var x: PackedStringArray = []`.** Godot 4.8 then silently drops the values during export.
- Every text-to-speech call runs in the worker thread of `voice.gd`, because a speech service that does not answer blocks its caller.
- `clip_contents` only cuts off at straight boxes, so a `Photo` must not be turned.

## Working style
- Commit in small steps. Stop after the agreed milestone.
- Say plainly what could not be tested.
