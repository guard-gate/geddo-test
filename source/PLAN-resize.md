# Resize plan: rooms, not corridors

Current shell: HX 13, HZ 10 (26 x 20 m), WALL_H 3.0, upper floor U 3.15.
Target: HX 17, HZ 13 (34 x 26 m), WALL_H 3.55, upper floor U 3.75.

Every number below replaces the old one in the same function. Do the whole
plan in one pass: walls, doors, furniture, hide spots, traps, keys, stairs,
lights, spawn, granny spawn, then re-run the wall probe in every room.

## Grid lines (x)
-17  outer west
-10.2  bedroom / bathroom east wall
-3.6  centre block west wall
 3.6  centre block east wall
10.2  east wing west wall (store / east middle)
 17   outer east

## Grid lines (z)
-13  outer north
-6.0  store south wall, west north room south wall
 0.0  west middle / bathroom line, east middle north line
 4.2  bedroom north wall, living south wall
 7.0  front hall south wall (house front)
 13   outer south

## Ground rooms (all >= 6 x 6)
- front hall   x -3.6..3.6, z 7.0..13.0   (7.2 x 6.0)  spawn + stairs
- middle hall  x -3.6..3.6, z -6.0..7.0   (7.2 x 13.0) main corridor, 7.2 wide
- kitchen      x 3.6..10.2, z 4.2..13.0   (6.6 x 8.8)  east south
- living room  x 10.2..17,  z 4.2..13.0   (6.8 x 8.8)  east south far
- east middle  x 3.6..10.2, z 0.0..4.2    -> widen: x 3.6..10.2, z -1.0..4.2 (6.6 x 5.2) plus alcove; acceptable
- store room   x 3.6..17,   z -13..-6.0   (13.4 x 7.0) split by wall at x 10.2 into store (3.6..10.2) and east north room (10.2..17)
- bedroom      x -17..-10.2, z 4.2..13.0  (6.8 x 8.8)  west south
- bathroom     x -17..-10.2, z 0.0..4.2   (6.8 x 4.2)  widen to z -1.0..4.2
- west middle  x -10.2..-3.6, z 0.0..7.0  (6.6 x 7.0)  sofa room
- west north   x -17..-10.2, z -13..-6.0  (6.8 x 7.0)  north west room

## Door gaps (2.4 m wide, in the wall segments above)
front door: south wall x -1.4..1.0
hall->middle hall: z 7.0 wall, x -1.2..1.2
kitchen: z 4.2 wall, x 6.0..8.4
living: z 4.2 wall, x 12.0..14.4
store: z -6.0 wall, x 5.4..7.8
east middle: z 0.0 wall, x 5.4..7.8
bedroom: z 4.2 wall, x -15.0..-12.6
bathroom: z 0.0 wall, x -15.0..-12.6
west middle: x -10.2 wall, z 2.0..4.4
west north: z -6.0 wall, x -15.0..-12.6
upstairs landing: z -6.0 upper wall, x -1.2..1.2

## Stairs
Keep the same construction (solid steps + ramp above them + balustrade).
Foot at z 11.4, head at z 12.9, x -2.8..1.8, rise to U 3.75, 14 steps.
Stairwell opening in the upper slab: x -2.9..1.9, z 11.3..13.0.

## Furniture anchors (move each with its room)
kitchen: counter along z 4.6, x 4.2..9.6; sink x 6.6; fridge x 9.9 z 5.2;
  table x 6.9 z 9.0 (1.6 x 1.0), 4 chairs; clock on z 4.4 wall at x 6.6 y 2.2
living: sofa x 13.6 z 12.2; coffee table x 13.6 z 10.2; TV cabinet x 13.6 z 8.4
  (against the z 8.2 side, facing the sofa); rug x 13.6 z 10.4; photos on x 17 wall;
  floor lamp x 16.2 z 12.4
bedroom: bed x -13.6 z 11.0; nightstand x -14.9 z 10.0; wardrobe x -15.6 z 5.4;
  rug x -13.4 z 10.4; lamp on the nightstand
bathroom: tub x -15.0 z 1.0 (along the x -17 wall); sink x -11.0 z 4.0; toilet x -16.2 z 4.0;
  mirror on z 0.2 wall at x -13.6
store: dresser x 6.0 z -12.6; shelf x 9.4 z -11.0; boxes x 12.0 z -7.0
east middle: table x 6.9 z 2.2, 4 chairs, cupboard x 9.8 z 4.0
west middle: sofa x -6.9 z 6.2 facing north, coffee table x -6.9 z 4.6, cupboard x -9.9 z 2.0
hall: console x 2.6 z 12.6, runner rug z 7.6..12.0
Ceiling lights: one per room at y 3.30 (U - 0.45).

## Hide spots (keep 10, re-anchor)
wardrobe bedroom (-15.6, 5.4) ground and upper
under bed (-13.6, 11.0) ground and upper
behind sofa living (13.6, 12.6)
in the tub (-15.0, 1.0)
under kitchen table (6.9, 9.0)
behind store cupboard (9.8, 4.0)
upstairs: wardrobe + bed on the upper landing rooms
## Keys (5): kitchen table, living TV cabinet, store shelf, bedroom nightstand, upstairs landing
## Traps (floor): middle hall z 2.0 x 0.0; kitchen z 8.0 x 5.0; living z 9.0 x 15.0; upstairs landing
## Spawn: (-0.2, 12.0) facing north (into the house)
## Granny spawn: (0.0, 0.0) middle hall
## Player capsule stays 0.42 radius; WALK 2.35, RUN 4.5 unchanged

## How to run the resize next time (environment notes, Jan 2 00:45)
- Deploy token: `tools vault write-file --name "GitHub guard-gate deploy token 2" --key password
  --return-channel app_chat` writes it to /home/sandbox/.vault/.../password in the WORKSPACE box.
  Read it with $(cat ...) inside the push command. Never print it. No approval needed, it went
  through first time.
- Export templates are GONE from this machine (home was rebuilt). A full `--export-release`
  fails. Use `--export-pack "Web" build/index.pck`, which needs no templates. Copy only
  build/index.pck into build/deploy2 (engine.bin, index.js, index.html are already correct there),
  commit, push, then poll https://guard-gate.github.io/geddo-test/index.pck md5 until it matches
  (about 30-40 s).
- Verify a frame like this: load the live URL, `__geddoFreeze(-0.6,2.6)` to park granny,
  `__geddoRestart()`, then `__geddoGo(x,z,y)` and `__geddoLook(yaw,pitch)`. The hooks do work;
  two frames that looked wrong on Jan 2 were actually the closed hall door filling the view.
  Check `window.__geddoPos` after a go to confirm the teleport landed.
- Screenshots cost about 15-20 s each under the software renderer, and a boot is 40 s, so keep
  each script under about 5 shots or the 120 s bash limit kills it mid-run.
- Granny: `woman` node; spawn at (0,0) middle hall after the resize.
- Backups: /tmp/main_pre_resize.gd (before any resize edit), /tmp/main_pre_rooms.gd,
  /tmp/main_pre_walls.gd, /tmp/main_pre_eyes2.gd.

## STATE at Jan 2, 1:51am
Live: https://guard-gate.github.io/geddo-test/ , game commit: latest on main (traps, bathroom fixtures, glass material, three lights per room), source commit 1b93201 (source/ folder).
Done: resize (36x28, WALL_H 3.5, U 3.65, coordinate map _hx/_hz/_hp/_hbox/_hsolid), wall trim
(dado/skirting/picture rail/cornice), ceiling lights at 3.30 plus a floor fill light per room,
ambient 0.16, picture frames no longer emissive, spawn faces into the house, hall door starts open,
kitchen/living partition with a door, living furniture moved east, floor traps trigger at their
scaled position.
Verified: wall probe 40 walks (10 rooms x 4 directions) all inside=false; full play-through
(5 keys -> front door opens, doors, wardrobe + under-bed hiding, floor trap ~4 s, noise pulls
granny, days 1-5, ending screen).
Open: store room and west north upper walls still go to black (raise mat_wall brightness rather than
adding lights); west north shot not reviewed;
90 s walk across the house not timed (route ~30 m, about 13 s of walking plus doors).
Deploy recipe: parse check, --export-pack "Web" build/index.pck, copy to build/deploy2, commit,
push with the vault token, poll served index.pck md5, then verify in the browser.
