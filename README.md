# Squad Test

Godot 4 third-person squad shooter prototype, playable in the browser (PC).
You command a squad of six soldiers as one unit. Each soldier picks its own target and fires on its own.

**Play:** https://kmad666.github.io/Squad-test/ (browser)

**Desktop:** https://github.com/Kmad666/Squad-test/releases/tag/desktop-latest (Windows .exe / Linux, rebuilt on
every push). Unzip and run `SquadTest.exe` (it's unsigned: Windows SmartScreen > More info > Run anyway). On a weak
or integrated GPU use `SquadTest-LowEnd.bat` / `.sh`, which runs the browser's lighter renderer.

### Browser vs desktop
The browser build is WebGL 2 (Godot's Compatibility renderer, single-threaded). The desktop build uses Forward+
on Vulkan (forced on Windows too, in `project.godot`: AMD's Vulkan driver is the more mature path on cards like the
RX 5600 XT the desktop build is tuned for). What the desktop adds, all switched on in
code when the renderer allows it (`Atmosphere.rich`):
- volumetric mist at night: street lamps and weapon lights throw visible beams (replacing the fake light cones)
- shadow-casting weapon lights on HIGH (soldier bodies are on render layer 2 so a man's own rifle doesn't block
  his light), ambient occlusion
- clustered lighting: every man's weapon light stays on even on LOW (the browser draws each light in its own pass)
- `scripts/desktop.gd` (autoload, exported desktop builds only): borderless fullscreen at the monitor's resolution,
  vsync, F11 / Alt+Enter for a window (remembered); on HIGH 4x MSAA, medium soft shadows, a 4096 shadow atlas and
  high-quality SSAO
The look is kept the same: hand-picked colours in the custom shaders are display (sRGB) colours, which the
Compatibility renderer uses as-is; on Forward+ they're converted to linear (`to_lin()` in each spatial shader), and
sky reflections are off. CI builds both desktop versions after the tests and the web deploy, into the
`desktop-latest` release.
**Modeller:** https://kmad666.github.io/Squad-test/modeller/ (build characters, weapons and buildings for the game)

**Berlin street study:** https://kmad666.github.io/Squad-test/berlin/ (Kettenkiez, a Prenzlauer Berg crossroads in three.js; source in `design/berlin/`, with a Save as .glb for bringing it into Godot)

## Controls
| Key | Action |
|---|---|
| WASD / arrows | Move the squad (loose cluster) |
| Mouse | Aim the raised camera (click or Tab to grab the mouse, Esc to release) |
| Hold left mouse | **Focus fire**: only targets inside the reticle; with none there, the squad saturates the area under it |
| Right click | **Special**: one click = the nearest man carrying the selected special throws / fires one at the reticle |
| 1 / 2 / 3 / 4 | Select special: frag, flashbang, grenade launcher, rocket |
| X | Next special that still has ammo |
| F1 | Show / hide the controls panel |
| Esc | Field manual: pauses; BRIEFING for the mission you're on, GUIDES (step-by-step walkthroughs), then a tab per mechanic (Esc again to resume) |
| F | Auto fire toggle: fire at will (each soldier picks any target he can see) |
| E | Move the squad to the spot under the reticle (WASD cancels); in cover, they go cover to cover |
| Y | Formation: WEDGE / FILE / LINE (turns with the squad's heading; closes into a file by itself where it's narrow) |
| J | Walk on / off: half speed, steady fire, spotted late |
| Shift (hold) | Rush: a third faster and hard to hit, but nobody shoots |
| C / Space | Take cover against the direction the camera faces / leave cover. Cover stays on while you move: WASD / E go cover to cover |
| T | Split into fire teams A + B (helmet patches: A green, B amber) / join back up |
| Q | Switch which fire team you command (the other gives covering fire at will) |
| B | Bounding advance to the point under the reticle: teams leapfrog, one moves while one covers |
| H | Hold position: nobody moves, WASD scouts ahead with the camera (H again to release) |
| G | Reticle on a door: stack up beside it. G again: breach and clear the room (OPERATION GORDIAN) |
| Z | LAV with us (it leads, the infantry stack behind it) / LAV on overwatch (OPERATION SLEIPNIR) |
| M | Next map (remembered) |
| Backspace | Back to the level select |
| Tab | Aim / command mode (real time). Command mode: camera over the field, WASD moves it, right-drag turns it; left-click selects men (Shift adds, drag for a box); right-click the ground moves the team, or sends the selected men to hold that spot on their own (detached); right-click an enemy marks him |
| U | Command mode: detached men rejoin the team |
| O | Reticle settings (sizes are saved in your browser) and the move preview orbs on / off. Rest the reticle on the ground and orbs show where E would send each man: green behind cover, amber prone in the open, blue standing in formation |
| F2 | Graphics LOW / HIGH (LOW: no shadows or bloom, 70% 3D resolution; remembered) |
| F3 | Difficulty EASY / NORMAL (also on the level select; restarts the operation; remembered). NORMAL punishes walking at a position in the open |
| F4 | Developer mode: live tuning sliders (speeds, pace, formation spacing, accuracy, damage, misses, enemy numbers, LAV, game speed; in the armored fleet: its speeds, turret, reload, damage). The game keeps running; changes are saved; R / RESET ALL put values back; COPY VALUES copies the changed ones as text |
| V | RETRO graphics on / off (chunky low-poly soldiers, vertex wobble, pixelated dithered screen; remembered) |
| L | Weapon lights on / off (on by default at night; on LOW graphics only every third man's) |
| N | Night vision: green phosphor, amplified darks, grain, flicker, scan lines, round eyepiece edge |
| I | Thermal sight, inside the reticle only: bodies white-hot, everything else cold grey |
| R | Restart |
| Wheel | Zoom |

## Houses and room clearing (OPERATION GORDIAN)
Four houses have a real ground floor (maps declare `HOUSES`, `ROOMS`, `DOORS`; the generator lays out the plans):
walls, open doorways, a front and a back row of rooms, and windows.
- A **window** is a 1 m sill (ordinary low cover: crouch behind it, pop up to shoot through the opening) under a
  piece of wall off the ground. A **door** is a gap with wall above it. Boxes off the ground never make cover.
- **Inside**, the storeys above that house are hidden and the camera swings up to look down into the rooms
  (`camera_rig.indoors`); the camera arm ignores those houses' walls.
- **G** with the reticle on a door (or standing by one): the team **stacks** single file against the wall beside
  it, on whichever side has more wall, clear of the opening. **G again**: if the room is occupied and someone
  carries a **flashbang**, it goes in first; then **four men enter** one behind the other, weapons free: first
  man across to the far corner, second hooking to the near corner, third and fourth along the two side walls.
  The rest hold the door. "ROOM CLEAR" when all four are in and nothing in the room is alive. Any move order
  calls it off. Works from outside or on an inside door.
- **Garrisons** (an area with a `rect`) keep to their house: they don't flank, assault, fall back out of it or
  get sent to reinforce the street, but give ground room by room. Other positions can fall back into a house.
- **Close quarters** (inside 10 m): an enemy's hit chance rises to x2.4, his hits to x2 damage, and he gets
  onto a new target in 40% of the time. Clearing a defended room without a flashbang costs wounded men.
- Cover fix that came with this: a wall end that runs into another wall or building is no longer treated as a
  corner to lean round (it put the lean-out spot on the far side of that wall).

## Combined arms: the LAV-25 (OPERATION SLEIPNIR)
The unit gets an eight-wheeled LAV-25 (woodland camo, orange air-recognition panel on the deck) with a 25mm
chain gun firing HE: bursts of 3-5 rounds out to 120 m, a small burst on impact, enough to kill the enemy APC.
It follows your fire orders like the men do. Bullets bounce off it; only cannon shells hurt it.
- **With us (Z):** the LAV leads. It drives to the unit's point and the infantry stack up behind it in two
  tight files against the hull, on the side away from the nearest spotted enemy (or away from the direction of
  travel), never in front of it while it moves. The hull is tall cover: a man with a shot leans out past its
  side, fires and ducks back. The LAV drives at a walking pace, waits for stragglers, reverses for short moves
  back, and paths round buildings on its own navigation mesh (sized for a vehicle).
- **Overwatch (Z again):** it stops and fires at will once a fight is on; the men act as normal infantry. Z
  calls it back. Split into teams, it works with team A. Destroyed, it's a dark wreck and the men carry on on foot.

## In-game help
- **Field manual** (Esc, pauses the game; `scripts/field_manual.gd`):
  - **BRIEFING**: the mission you're on: situation, objective, the enemy positions, your unit, where the
    anti-armor team waits, a suggested plan and what to watch out for. From each map's `BRIEFING` constant.
    It **opens by itself the first time you play each map** (remembered in `settings.cfg`; not in tests).
  - **GUIDES**: step-by-step walkthroughs: your first fight, moving cover to cover, bounding with fire
    teams, dealing with flankers, clearing a house, fighting with the LAV, night, the anti-armor team, the
    mouse and camera.
  - Then a reference tab per mechanic: keys, movement & cover, fire control, specials, fire teams, combined
    arms, houses & room clearing, health, weapons, enemies, missions, settings.
- **Controls panel** (top right, F1), the **objective** line at the top, and the **unit status** panel.

## Unit status (bottom right)
Above the health list: a compass dial that turns with the camera (notch = where you look, letters = north,
amber arrow = which way the unit you command is moving, a dot when halted), the heading and speed, the cover
state (NO COVER / TAKING COVER / IN COVER / COVER MOVE, men in position, men prone) and the last three fire
orders (focus fire, fire at will, hold fire, frags / 40mm / rockets with range) with how long ago.

## How cover works
On the cover order, each soldier runs to the closest free spot behind a box, on the far side from where
the camera is facing (the arrow at the squad marker shows that direction). The squad's center pulls the choice so the
group stays together. In cover, soldiers crouch and pop up to fire over low crates. Behind tall crates they lean out past the edge to shoot, then duck back.
A man with no spot within reach goes prone where he is.

Cover is a persistent state of the unit: it stays in cover until you press C again. Moving while in cover (WASD or
E) goes **cover to cover**: the unit's point moves (never more than 6 m ahead of the men), each man heads for the
point plus his place in the spread the unit had when it took cover, and every 0.4 s takes the nearest free cover
spot within 4.5 m of there that shields him from where the camera faces, running low (x0.85 speed) between spots.
He keeps the spot he holds unless a new one is at least 1.5 m better. With no cover within reach he goes **prone and
crawls** (1.3 m/s) to where he's headed, and gets up again as soon as cover is in reach. Prone men fire from where
they lie once stopped, are hit x0.45 as often, take 40% less from blasts, and show only a low, small target.
Bounding advances still leave cover and run.

Every push to `main` builds the web version and publishes it to GitHub Pages (gh-pages branch).

Font: Share Tech Mono (SIL Open Font License, see `fonts/OFL.txt`).

Soldiers: blocky (scripts/soldier_model.gd): box legs, torso, arms and head, a black stick for a rifle. No walk
animation; the arms aim and give hand signals, crouching hunches the upper body forward.

## Armored fleet (prototype)

A separate game mode (`fleet.tscn`, `scripts/fleet/`), key 7 on the level select. You command five armored
vehicles over an 840 m hilly countryside; a big box stands in the middle to shoot at.

| Key | Action |
|-----|--------|
| WASD | Move the fleet (it keeps a wedge, turned the way it's going); Shift: faster |
| Mouse / wheel | Aim (every turret tracks the reticle) / zoom |
| Left mouse (hold) | Coaxial machine guns |
| Right mouse | 125mm cannons: each vehicle fires when loaded (4 s) and on target |
| F / middle mouse | Mortar barrage: every ready tube (8 s reload) lobs a round in a high arc over the hills onto the reticle (40-650 m), landing within a few metres; red rings mark where they'll come down |
| R / Backspace | Reset / level select |
| Esc | Pause, with the level list (go straight to any level) |
| F4 | Developer mode (the fleet's tuning sliders) |

Each vehicle carries a coaxial machine gun, a 125mm cannon and a rear-deck mortar. Prototype limits: 125mm shells fly straight (no drop), the box doesn't shoot back, vehicles drive through each other's
gaps rather than physically colliding, and the ground is a height function (shots are traced against it and the box).

## Units
- **Starting squad:** 5 riflemen + 1 grenadier (rifle with under-barrel grenade launcher).
- **Anti-armor team (coyote packs and kit):** 3 men with burst rifles and shoulder rocket launchers, waiting west of the start.
  Walk the squad up to them and they join.
- **Enemy APC** (behind the dummies): heavy armor, 360 HP. Bullets ricochet, grenades do 15, rockets do 120. Rebuilds 20 s after it's destroyed.

## Hit chance
Every shot rolls to hit. Chance = weapon accuracy x range falloff x target size x modifiers, clamped 3%-95%.

| Weapon | Accuracy | Effective / max range | Damage (infantry / armor) | Notes |
|---|---|---|---|---|
| Rifle | 55% | 30 / 70 m | 1 / 0 | 2-4 round bursts |
| Burst rifle | 65% | 40 / 75 m | 1.2 / 0 | 3-round bursts |
| Grenade launcher | 45% | 25 / 55 m | 10 / 15, 4 m blast | lobbed over cover, 2.5 s reload |
| Rocket launcher | 70% | 45 / 90 m | 20 / 120, 3 m blast | x0.55 vs infantry, 5 s reload |

Modifiers: beyond effective range accuracy falls to 30% at max range; vehicle targets x1.7 (big); shooter moving x0.6;
aimed fire (focus fire, launchers) x1.15; follow-up rounds in a burst x0.85. Missed launcher shots land a few metres off,
so the blast can still catch the target.

## Enemy fire, health and suppression
- Enemy riflemen (olive-brown camo, red armband, red mask lenses) and the APC shoot back (red tracers). The APC's turret tracks you with a machine gun and fires explosive cannon shells. Enemies need line of sight: a soldier crouched behind a low crate is hidden.
- A shot draws one tracer round (yours amber, theirs red) and nothing else. All tracers are instances of one
  MultiMesh (`scripts/tracers.gd`): one draw call, nothing created per shot. Rockets, shells and grenades in flight
  are tracer streaks too; explosions and flashbangs do their damage, suppression and blinding with no visuals.
- **Enemy tactics** (`scripts/enemy_tactics.gd`, one brain over every defended area, thinking twice a second;
  the men still do their own cover, peeking and shooting, it decides where they fight):
  - **Flank:** a few seconds into contact one man (two from a group of five or more) goes to fight from cover
    off to the squad's side while the rest give covering fire. A flanker pinned in the open goes to ground until
    the fire lifts; flankers are recalled when the squad moves on. The sergeant calls the side when one is seen.
  - **Fall back:** a position worn down to a third of its men gives it up; the survivors run to the next
    position further from the squad (not while pinned; if there's nowhere to go they make a last stand).
  - **Reinforce:** a position in a fight for 12 s gets half the riflemen of a quiet position within 95 m.
  - **Assault:** outnumbering the squad two to one (the LAV counts as four men), they close in cover to cover.
  - Individually: men **stay down when nothing of yours is within their weapon's range** (a quick look every
    few seconds), so positions can't be sniped from far off; and men warned of a **frag** dive clear of it
    (70% of the time, if not pinned), which flushes them out of cover.
- **Cover you can't reach doesn't exist:** once the navigation map is live, cover spots that are off the mesh
  or can't be walked to from the start (behind a wall, in a sealed block, past the map edge) are dropped, as
  are lean-out spots off the mesh (`main.cover_pruned` says how many). Enemy posts are pushed out of any box
  they were placed in.
- Soldiers have 100 HP. Below 50 they're **wounded** (slower, less accurate); at 0 they're **down** and leave the squad.
- **Suppression** (both sides): rounds snapping past within ~2 m build it up; it fades ~1.5 s after the fire stops.
  Suppressed soldiers peek less and shoot worse; **pinned** soldiers stay down. Suppressed enemies fire slower and
  worse; pinned enemies stop firing. Focus fire is how you pin a target, then flank or blow it up.
- Squares over enemies inside the reticle show what the squad will engage (thicker = currently being shot at),
  with an amber suppression bar underneath.

| Enemy weapon | Accuracy | Effective / max range | Damage |
|---|---|---|---|
| Enemy rifle | 32% | 30 / 58 m | 16 |
| APC machine gun | 30% | 40 / 65 m | 14 |
| APC cannon | 50% | 45 / 70 m | 55, 3.5 m blast (x0.3 behind cover), 7 s reload |

Enemy hit chance: weapon accuracy x range falloff x0.75 vs moving soldiers x0.6 vs soldiers fighting from cover
(prone instead: x0.45, crawling or not) x(1 - 0.75 x the shooter's suppression).

## Test field (daytime)
Three defended areas, each with a floating label showing hostiles left:
- **ALPHA** (west): 2 riflemen behind a sandbag line.
- **BRAVO** (centre checkpoint): 3 riflemen.
- **CHARLIE** (east motor pool): 2 riflemen + the APC, which patrols the lane behind it.

The anti-armor team waits north-west of the start. Enemies stand at their posts until they spot you (within 45 m)
or take fire; then the whole area alerts. Alerted riflemen run to cover that shields them from your squad, peek
to shoot (leaning around tall crates), stay down when pinned, move when you flank them, and fall back when wounded.
The APC stops patrolling to fight. Night lighting is still in the code (`NIGHT` in `scripts/atmosphere.gd`).

## Tests
Headless tests live in `tests/` (not included in the web build). Every push runs them on GitHub before deploying;
if they fail, the live game stays on the last good version.

```
GODOT=/path/to/godot tests/run_all.sh          # MINUTES=10 for longer soak runs
```
- `battle_test.gd`: scripted advance through all three areas, prints squad health and enemy states every 10 s.
- `lean_spot_test.gd`: checks no two soldiers share a lean-out spot at tall crates.
- `manual_test.gd`: Esc opens / pages / closes the field manual and pauses / unpauses.
- `mission_test.gd`: scripted run of the street mission using split, bound and flank orders.
- `bridge_test.gd`: scripted run of OPERATION BIFROST (link up, bound up the bridge, take the north bank); fails if
  anyone ends up in the river, a cover spot lies in the water, or the squad never gets across.
- `menu_test.gd`: the level select builds every card and keys 1-5 deploy onto the right maps.
- `tactics_test.gd`: enemy tactics on the TEST FIELD: a flanker reaches cover on the squad's side while the
  others give covering fire, a man pinned on a long move goes to ground, a man warned of a frag gets clear, a quiet
  area reinforces one in a fight, a worn-down area falls back away from the squad, and a strong one assaults.
- `berlin_test.gd`: OPERATION GORDIAN: every enemy post and the rocket team can be walked to, each gateway and
  the vacant lot really is a way through, the closed block can't be entered, nobody spawns inside a box, and the
  squad marches through a gateway into the courtyard and links up with the rocket team without losing anyone.
- `breach_test.gd`: houses and room clearing: every door can be walked and shot through, windows pass a
  chest-high shot only, the garrison stays in its house, the stack forms beside the door with nobody in the
  doorway, a flashbang goes in and blinds the defender, four men enter and the rest hold, ROOM CLEAR, the roof
  lifts and the camera looks down, the same again through an inside door, a move order calls a stack off.
- `lav_test.gd`: combined arms on OPERATION SLEIPNIR: the infantry stack behind the LAV at the start, keep behind
  it while it drives (nobody in front of it, nobody left behind), both the 25mm and the leaning-out men fire at the
  outpost, Z sends the LAV to overwatch and calls it back, and losing the LAV turns the men back into normal infantry.
- `hud_test.gd`: the unit status panel (direction, cover, fire order log) and the Tab free-mouse mode.
- `dev_test.gd`: developer mode sliders change the game live (squad speed measured at 12 m/s, fleet at 22), amber
  marking, reset, enemy numbers; the Esc menu's LEVELS tab and the fleet's pause screen go to other levels.
- `fleet_test.gd`: the armored fleet prototype: hilly ground, vehicles on it, WASD drives the fleet in its wedge,
  machine guns and main guns hit the box, reloads, nobody drives into the box, and the box can be destroyed.
- `model_test.gd`: the blocky soldier, every role and side: standing on the ground, hands on the rifle in every
  pose, legs never moving, crouch hunching forward, the muzzle on target when aiming, hand signals, prone bodies on
  the ground (nothing sunk) with the rifle ahead, getting back up, and corpses on the ground with the rifle beside them.
- `cover_move_test.gd`: persistent cover on the test field: the unit stays in cover while you move it, men go cover
  to cover, go prone and crawl in the open, prone men are harder to hit, and leaving cover stands everyone up.
- `death_test.gd`: in-game edge cases on both maps: men killed mid-run, mid-signal and crouched, the sergeant killed
  (one heir promoted), crouch toggled every frame, enemies killed while peeking.
- `soak_test.gd`: random orders (including split / switch / bound / hold, LAV toggles, door stacks and breaches),
  WASD bursts in and out of cover, cover toggles, fire modes, specials, graphics toggles and restarts; fails on
  any script error. A **watchdog** looks at every man twice a second and fails the run if anyone is outside the
  map, deep inside a box for 2 s, or trying to move and going nowhere for 12 s.
- `tests/tools/audit_map.gd` (not in the suite; `MAP=n`): a map's static data: cover and lean-out spots that are
  off the navigation mesh or can't be walked to, enemies spawned inside a box, doors whose rooms don't match.

## Maps
The game opens on a level select (`menu.tscn` / `scripts/menu.gd`): four operations (three by day, one by night)
and two training grounds. 1-6 or a click deploys; Backspace in game comes back; the last map played is marked.
- **OPERATION BIFROST** (day): a river crosses the map; one 56 m road bridge, choked with abandoned cars, a bus
  and two box trucks (tall cover), leads to the enemy-held north bank: a sandbag BRIDGEHEAD (3) at the far end of
  the bridge, a CHECKPOINT (3) at its foot, and a DEPOT (4 + APC) behind. The anti-armor team waits on the south
  bank. The water is a gap in the ground (river ground discarded in the shader, water 4 m below, embankments,
  deck slab and piers as scenery); invisible "water" boxes and the parapets keep everyone on the bridge.
- **OPERATION LAMPLIGHTER** (night): a street between two rows of buildings, a back alley joined to the road
  by two side passages, and a walled compound at the end of the road (gate on the road, breach at the alley mouth).
  Cars, crates, dumpsters and barriers for cover; sodium street lamps, lit windows and a floodlight over the gate.
  Enemies: a ROADBLOCK mid-street (2), an ALLEY ambush (2), the COMPOUND (4 + APC). The anti-armor team waits in the
  first side passage. At night enemies only spot you within 35 m. Objective: secure the compound.
- **OPERATION SLEIPNIR** (day, `scripts/maps/armor_mission.gd`): combined arms with the LAV-25 on open farmland,
  220 m across (maps can set `HALF`; the others are 100 m). Patchwork fields, an asphalt road winding north to a
  crossroads village, dirt tracks, hedgerows with gaps wide enough for the LAV, trees, hay bales and rocks.
  Enemies: an OUTPOST checkpoint on the road (3), a hedgerow TREELINE to the west (3), a FARM to the east (4) and
  the CROSSROADS village (5 + APC patrolling the crossroad). The anti-armor team waits at a ruined barn by the start.
- **OPERATION GORDIAN** (day, `scripts/maps/berlin_mission.gd`): a Berlin crossroads, built from the Kettenkiez
  study in `design/berlin` (a three.js Prenzlauer Berg district from the Chain State project). The map file is
  **generated**: `tests/tools/berlin/dump_layout.cjs` runs the study's own layout code headless and records where
  it puts everything (`layout.json`: 36 lots, 82 parked cars, the tram, lanterns, trees, street furniture), and
  `tests/tools/berlin/make_map.py` turns that into the game's boxes and adds the mission. Every house is at its
  real position and width with its style's colour, the corners at the crossing are cut, two in three of the
  parked cars stay, the 30 m tram stands on its track, and one lot is a vacant lot behind a hoarding.
  Five houses the study gives a wide gate have their **carriage gateway open through to the courtyard** (a box
  off the ground is a lintel: you walk under it, and it makes no cover), so three blocks are ways round the
  crossing; the fourth is closed. Four houses can be entered (see Houses and room clearing). Enemies: GORDIAN
  SOUTH barricade (3), CROSSING (3), VACANT LOT (3), KETTEN EAST (3 + APC on the tram street), GORDIAN NORTH
  strongpoint (3), and garrisons in the EAST HOUSE (3), KETTEN HOUSE (4) and NORTH HOUSE (4); the WEST HOUSE is
  empty. The anti-armor team waits in the south-east yard.
- **TEST FIELD** (day): open ground with three small enemy positions, for tuning mechanics.
- **MODEL VIEWER** (day, no enemies): every variant of the universal soldier (`scripts/soldier_model.gd`) on a
  turntable in its idle pose: rifleman, sergeant, grenadier, rocketman, enemy, crouched, and a hand-signal loop;
  then the gaits, firing poses, and prone (lying still, crawling, firing prone).

## Soldier model
**Detailed soldier** (default; `soldier_skin.gd`, `assets/soldier/soldier.glb`): a skinned Character Creator rig
(16k triangles, 9 materials at 512 px, Godot's automatic mesh LODs) worn over the procedural rig described below.
The rig still animates everything; each frame its pose is mapped onto the skeleton: hips, a spine blended from hips
to chest, neck and head copy its rotations; arms and legs are re-solved with this model's own limb lengths so the
feet land where the rig's feet are and the hands on the rifle (the rifle is shifted with the right hand to suit his
shorter reach). Every bone's axis offset is measured once from the rest pose. Your men wear grey variants of the
fatigues and kit with green lenses, the enemy olive with red lenses; tints (dead) are material variants and
the thermal sight is a second material pass that draws heat only inside the reticle. The team patch and the
sergeant's antenna ride on his bones. RETRO (V) swaps back to the chunky soldiers. `model_test.gd` checks his hands
on the rifle and his feet above ground in every pose. Asset pipeline (Blender): stray parts removed, meshes joined
and decimated, the file's idle pose baked in as the rest pose, facing -Z, textures to 512 px, colour variants.

The procedural rig and its own HD look:
One universal soldier (`soldier_model.gd`) is built for everyone, friend and foe: a jointed body (hips, torso, head,
two-bone IK arms and legs). The look (`soldier_parts.gd`): urban-camo fatigues, full gas mask (lenses, rims, side
filter, exhale valve, harness straps) over a balaclava, headset, high-cut helmet with cover, NVG mount, side rails and
counterweight pouch, plate carrier with MOLLE, mag / frag / radio / admin pouches, battle belt with holster, IFAK and
dump pouch, assault pack with hydration tube, elbow and knee pads, gloves, boots; M4-pattern carbines (holo sight,
rail, M-LOK) for your men, AK-pattern rifles for the enemy.
Shapes come from a small procedural kit (`model_kit.gd`: superellipsoids, lofted limbs, a cut helmet shell, tubes)
baked into one vertex-coloured mesh per bone; the vertex alpha is a material ID read by `shaders/soldier.gdshader`
(camo fabric with procedural blotches and weave bump, webbing, rubber, metal, glass; mask lenses glow at night).
Each bone carries a close-up mesh (~13k triangles per soldier) and a far one (~4k) that swap at 14 m (4 m on LOW
graphics, which also drops the camo/bump noise); meshes are cached per kit variant.
RETRO graphics (V) swap in `soldier_parts_retro.gd`: an original late-90s console-style version of the same soldier
on the same bones (~950 faceted triangles, chunky proportions, baked vertex lighting, bold lens colours), drawn with
`shaders/soldier_retro.gdshader` (per-vertex lighting, vertices snapped to a 3-pixel screen grid); the post effect
adds 3x3 screen pixels and 5-bit-per-channel ordered dithering.
Variants: friendlies in dark grey with charcoal / black / wolf-grey kit mixed per man and green lenses; the rocket
team with coyote pack, pouches and tube; enemies in olive-brown camo, black kit, red lenses and a red armband.
Grenade launcher and magnified optic for the grenadier, recoilless rifle slung on the rocketman's back, amber
chevrons and a whip antenna for the sergeant.
Gait from motion capture (`gait_mocap.gd`, extracted with a Blender script from Rokoko's free walk / run mocap pack): one
averaged, looping cycle each of a walk, a jog and an injured jog, 32 samples from a left-foot plant, as foot paths
relative to the hips (forward, lateral, height, foot pitch) plus hip bob, in leg lengths. Standing gaits play these:
walk blended into jog by speed, feet stretched forward to the rig's stride so the planted foot doesn't slide (up to
~1.45x the captured stride; quicker steps beyond that), hips bob as captured. Men under half health limp (the injured
jog, blended in). Crouch-walking stays procedural (no crouch capture). The upper body keeps the rifle.

Movement: a procedural gait driven by each body's real velocity (`animate()`, called every physics frame):
feet alternate planted / swinging steps along the direction of travel, stride and cadence scale with speed,
running adds a forward lean, lower hips and a heel kick, crouching gives short low steps, and when strafing or
backing up the hips turn toward travel while the torso keeps facing the enemy. Crouch transitions ease in.
Aiming: `set_aim_point(world point | Vector3.INF)` while engaging raises the rifle to the shoulder (bladed stance,
torso turns with the aim, cheek on the stock, works through crouch / gait / lean). Friendlies shoulder when they have a shot and may fire; enemies when their gunner has a target and is up.
Poses: idle (rifle at low ready), crouch (hips drop, torso leans forward from the waist, rifle stays level),
prone (`set_prone()`: the whole body pivots forward about the hips onto the ground over ~0.5 s, angled off the line
of fire with the chest up on the elbows, rifle shouldered and pointed ahead, legs apart with toes pointed; crawling,
each knee in turn is drawn up and out along the ground while the shoulders roll and the elbows take turns forward),
left-hand signals, and dead (your men sprawl face down; enemies fall back onto their side; the rifle drops beside
the body and the body is fitted to the ground so nothing sinks or floats).

Vision: weapon lights are shadowless SpotLight3Ds on each friendly rifle (`soldier.gd`). Night vision is a post
effect (`postfx.gd`). Thermal: inside the reticle (its screen rect is passed to both soldier shaders and the post
effect) the soldier shaders drop their lighting and emit a yellow, no-blue "heat" colour kept under the bloom
threshold; the post effect turns that (and other hot, warm-saturated light such as lamps) white and
everything else cold grey, so only the reticle shows thermal.

`tests/tools/capture_vision.gd` screenshots lights / night vision / thermal / both (MAP=0 night, MAP=1 day, RETRO=1).
`tests/tools/render_gait.gd` renders each gait at six points of its stride; `tests/tools/render_prone.gd` the drop
to prone, the prone pose from five sides and the crawl cycle; `tests/tools/capture_game.gd`
screenshots the real game mid-move. `tests/tools/render_models.gd` renders close-ups of every pose from several angles for visual review (needs a real
renderer, e.g. under `xvfb-run`; usage is in the file). Not part of the test suite.

Maps live in `scripts/maps/`. Each lists its boxes (`building`, `cwall`, `car`, `crate`, `dumpster`, `barrier`,
`sandbag`, `wall`, `tall`), enemy areas, start point, anti-armor team spot, and adds its own lights.

## Specials (limited ammo)
Every rifleman carries one hand grenade (frags and flashbangs, mixed), the grenadier 6 launcher rounds, each
rocket man 2 rockets. One right click = one man uses one special of the selected kind on the reticle (an enemy
inside it that the special can reach, or the ground under it); aimed past his range, he throws as far as he can
that way. Rockets go to a man with a clear line of fire when possible. If the selected
kind is empty, the click switches to the next kind with ammo and uses it. When the whole unit is out, right click
only flashes NO EXPLOSIVES LEFT. Flashbangs do no damage but blind (no shooting) and pin enemies in a 7 m radius
for 3.5 s. The bar at the bottom shows what's left; the panel bottom-right shows every man's health and special.

## Sergeant, hand signals and reaction time
One soldier is the sergeant (amber chevrons, radio antenna, SGT in the squad panel). Orders go through his left-hand
signals: move out (forward chop), halt (raised fist), take cover (palm-down pump), open fire (points at the reticle).
Each man reacts after 0.22 s + 0.065 s per metre from his team leader (+ a little random); the leader reacts in ~0.1 s.
Men accelerate and slow with weight, run for cover at a heavier pace, and when leaving cover move low and slow for
~2 s while firing at enemies inside the reticle. A newer order cancels any reaction still pending from an older one.
If the sergeant falls, a rifleman takes over; a split team without him is signalled by its first man.

## Squad Modeller (`modeller/`)
A browser tool for building PSX-style models from parts, Spore-style: drag body parts, gear, armour, weapon
pieces or building pieces onto the model, recolour them (main / pattern ink / trim / detail, 16 pixel
patterns), and reshape them with size, taper, bulge, bend, lean, twist and sides sliders. Symmetry gives
every part a mirrored twin. **Edit points** (V) moves individual corners. **Import** (or drag a .glb onto the
page) adds any .glb as a part in its own colours (material x texture colour per triangle, exported as vertex
colours), stood on its base, rescaled if huge or tiny, capped at 4000 triangles, with a Simplify slider (vertex
clustering); the mesh is stored inside the design. Three modes:
- **Character**: built directly on this game's soldier skeleton (bones and spaces ported from
  `scripts/soldier_model.gd`), so parts follow the game's gait, crouch, aim and death poses with no rigging
  step. The pose menu previews *Rifle ready* and *Walk* with the same maths.
- **Weapon**: grip at the origin, barrel toward -Z (rifle space); ghost hands show where the soldier holds it;
  a *Muzzle point* marks where shots leave.
- **Building**: pieces on a 0.25 m grid, 1 m squares, origin at ground level.

**Export .glb** writes one mesh per bone (`hips`, `torso`, `head`, `upper_arm_L/R`, `forearm_L/R`,
`thigh_L/R`, `shin_L/R`, `foot_L/R`) in that bone's own space, under a `Character` root; weapons as `rifle`
with a `muzzle` child; buildings as `building`. Textures are embedded with nearest filtering, and the
editable design is stored in the scene extras so a .glb reopens in the modeller. Designs also save as
`.squadmodel.json` and autosave in the browser.

Plain HTML + JavaScript (three.js r170 vendored in `modeller/vendor/`, MIT), no build step. `modeller/.gdignore`
keeps Godot from importing it; the deploy workflow copies it to `/modeller/` on GitHub Pages.
Local run: `python3 -m http.server` inside `modeller/`, then open http://localhost:8000.
