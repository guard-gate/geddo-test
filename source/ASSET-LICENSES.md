# Geddo — third-party assets and licences

Checked: 1 January 2027. Every external asset in this project is listed here with its
author, licence, and the page the licence was read on. Anything not listed is built in
code (see "Made in this project" at the bottom).

If you re-download or replace an asset, update this file in the same commit.

---

## 1. `woman.glb` + its textures — the woman and the player's arm

| Field | Value |
| --- | --- |
| File | `woman.glb` (1.5 MB), plus `woman_T_*.webp` (body base colour / normal / roughness, hair, eyes) |
| What it is in the game | Her whole body, and the player's right forearm + hand (the arm is cut out of the same mesh with a shader) |
| Author | **Quaternius** — https://quaternius.com |
| Model | "Realistic people" set, the **Woman** model (a rigged humanoid with swappable hair and shared animation clips) |
| Licence | **CC0 1.0 Universal (public domain)** — commercial use allowed, no attribution required |
| Downloaded from | Morpheo library, https://www.morpheoai.com/library/characters/realistic-humans (GLB download) |

**Why the licence rests on Quaternius and not on Morpheo.** Morpheo's Terms of Service say
that assets in their library may come from third parties under those parties' own licences:

> "Models, textures, sounds and code that we provide in the asset library may be used and
> changed in what you make with Morpheo. Some come from third parties under their own
> licences, which we list where they apply."
> — https://www.morpheoai.com/terms

So the claim has to come from the author. Morpheo's own library page for this set states
the licence and the author in one line:

> "Licence: CC0 1.0 (public domain). Made by Quaternius. Use them in anything, commercial
> games and apps included, with no credit needed."
> — https://www.morpheoai.com/library/characters/realistic-humans

Quaternius is the author, and his own site states the licence for his character kits:

> "Free to use in personal, educational and commercial projects. (CC0 License)"
> — https://quaternius.com/packs/universalbasecharacters.html

Quaternius' FAQ also says each kit uses either CC0 or his own QAL licence (QAL forbids
reselling the assets themselves), and that the licence for a given kit is stated on that
kit's page: https://quaternius.com/faq.html. The character kit used here is marked CC0 on
its own page, and this game does not resell the asset.

**What is inside the file, for traceability** (read from the GLB's own JSON):
generator `glTF-Transform v4.5.1`; one skinned mesh `Superhero_Female`; separate meshes
`Eyes`, `Eyebrows`, `Hair_Long`, `Hair_Buns`, `Hair_BuzzedFemale`, `Eyebrows_Female`;
one skeleton, 65 bones, humanoid rig (`root, pelvis, spine_01..03, neck_01, Head,
clavicle/upperarm/lowerarm/hand + fingers _l/_r, thigh/calf/foot/ball _l/_r`);
materials `MI_Superhero_Female`, `MI_Eyes`, `MI_Hair_1`, `MI_Hair_2`. The scene carries
Morpheo's packaging extras (`clips: animations.glb`, the hair list, `height: 2.02`), which
is how this file ties back to the Morpheo "Realistic people" download above.

## 2. `animations.glb` — her walk / jog / idle

| Field | Value |
| --- | --- |
| File | `animations.glb` (1.2 MB) |
| Author | **Quaternius** — https://quaternius.com |
| Model | Universal Animation Library (120+ clips on a universal humanoid rig) |
| Licence | **CC0 1.0 Universal** — the pack page states "Free to use in personal, educational and commercial projects. (CC0 License)" |
| Source | https://quaternius.com/packs/universalanimationlibrary.html |
| Clips used | 42 clips in the file (`Idle_Loop`, `Walk_Loop`, `Jog_Fwd_Loop`, `Sprint_Loop`, `Death01`, `Dance_Loop`, `Hit_Chest`, `Hit_Head`, `Pistol_*`, `Sitting_*`, `Swim_*`, `Sword_*`, …). The game plays only `Idle_Loop`, `Walk_Loop` and `Jog_Fwd_Loop`. |

## 3. `fonts/GeddoArabic.ttf` — the Arabic UI font

| Field | Value |
| --- | --- |
| File | `fonts/GeddoArabic.ttf` (62 KB, a subset) |
| Original | **Noto Sans Arabic Bold** v2.005 |
| Author | Google LLC (Noto project) |
| Licence | **SIL Open Font License 1.1** |
| Where it came from | The system font package on the build machine (`/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf`, package `fonts-noto-core`), subsetted with `fontTools.subset` to the Arabic + Latin ranges the game actually uses |
| Licence evidence | `/usr/share/doc/fonts-noto-core/copyright`: "Copyright 2010,2012-2020, Google Inc. / 2015-2020, Google LLC. This Font Software is licensed under the SIL Open Font License, Version 1.1." Upstream: https://github.com/googlei18n/noto-fonts |
| OFL notes | Subsetting is a permitted modification. Noto declares no Reserved Font Name, so the name is kept. OFL requires the copyright and licence notice to travel with the font; this file is that notice. The font is not sold on its own. |

## 4. Sounds — all six generated here, none downloaded

| File | How it was made |
| --- | --- |
| `sounds/ambience.wav` (4.0 s), `caught.wav` (1.4 s), `door.wav` (0.9 s), `pickup.wav` (0.45 s), `step.wav` (0.14 s), `sting.wav` (0.9 s) | Synthesised in this project with a Python script using the standard `wave` module (sine tones, filtered noise, envelopes). No samples, loops or recordings from anywhere else. 16 kHz mono, made on 1 Jan 2027 at 02:32. |

## 5. Engine

| Field | Value |
| --- | --- |
| What | Godot Engine 4.8 stable, exported to Web (Compatibility renderer) — the `index.wasm`, `index.js` and `engine.bin` files in the build |
| Licence | **MIT** — https://godotengine.org/license |
| Note | The engine files are unmodified export output. |

Godot's licence asks that the copyright notice and licence statement ship with anything that
redistributes the engine, and says a link to godotengine.org/license in the game's
documentation or credits satisfies it. The notice, quoted from that page:

```
  Copyright (c) 2014-present Godot Engine contributors.
  Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.

  Permission is hereby granted, free of charge, to any person obtaining a copy
  of this software and associated documentation files (the "Software"), to deal
  in the Software without restriction, including without limitation the rights
  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
  copies of the Software, and to permit persons to whom the Software is
  furnished to do so, subject to the following conditions:

  The above copyright notice and this permission notice shall be included in all
  copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
  SOFTWARE.

  -- Godot Engine <https://godotengine.org>
```

**Open item:** this file is not yet reachable from inside the game. Godot's licence is
satisfied by a credits link in the game, so the build should get a small credits line
pointing here (and to godotengine.org/license) before it is published anywhere.

---

## Made in this project (no third-party licence)

Everything else is generated in code at load time, or written for this game:

- The house: walls, floor, ceiling, furniture — box meshes built in `main.gd`.
- Wallpaper, floorboard, ceiling, skin, hair, key-glint and wrinkle textures — procedurally
  painted into `Image` objects in `main.gd` (`_wall_tex`, `_floor_tex`, `_skin_tex`,
  `_hair_tex`, `_glint_tex`, `_wrinkle_tex`). No image files are loaded from disk.
- Her dress, the door, the key, the torch, the UI and the post-process shader — code.
- The game name, the character and the level design — original to this project, not taken
  from Granny or any other game. No Granny assets are used.

## Redistribution

The CC0 assets may be redistributed, including inside this published game. The font must
keep its copyright and licence notice (this file). The Godot engine keeps its MIT notice,
which is included in the export.
