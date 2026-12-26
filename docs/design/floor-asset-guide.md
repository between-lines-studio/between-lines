not part of the model; the quad sits just behind the glass so the open left leaf, which slides past the car wall, never shows through it |## Variant key

| Variant | Meaning |
| --- | --- |
| **Material variant** | Same Blender mesh, different color, finish, or label. Usually set in Godot. |
| **Geometry variant** | A changed shape. Make this in Blender only when the shape needs to look or work differently. |
| **Instance variant** | Same model placed more than once, or given a different puzzle value in Godot. |
| **Unique model** | A new Blender model for a distinctive prop. |

| Why reuse models | |
| --- | --- |
| Recognition | A desk, reader, shelf, or tray should remain recognizable across rooms. |
| Effort | Reuse saves modelling time and lets players focus on each floor's puzzle. |
| Challenges | C1 through C4 on one floor reuse the same room and props; Godot resets or changes their puzzle values. |

## 1. Shared assets to create first

| Asset ID | Blender base asset | Reused on | Why it is reused and how it varies |
| --- | --- | --- | --- |
| ENV-01 | Wall, floor, ceiling, and corner modules | Floors 1-30 | Shared structure keeps the building consistent. Godot assembles different room layouts and applies floor-specific materials. |
| ENV-02 | Standard office door and frame | Floors 1-8, 14-24, 26-30 | Reused for ordinary office rooms. Make a separate Blender shape variant for reinforced security doors and the B1 service door. |
| ENV-03 | Window modules | Floors 1-8, 14-24, 26-30 | Same shapes, different placement and materials. The security areas and B1 can have fewer or no windows. |
| ENV-04 | Standard light fixture | Floors 1-30 | Reuse the model. Godot controls whether it is on, dim, or flickering. |
| FUR-01 | Desk and counter base | Floors 1-4, 6, 8, 24, 27 | Same work surface supports reception, supplies, accounts, dispatch, and parameterized job requests. Use Godot materials for room-specific finishes. |
| FUR-02 | Visitor chair and office chair | Floors 1-3, 6 | Reuse seating where it appears. Change material or arrangement. |
| FUR-03 | Work table | Floors 5, 7, 14-15, 23-24, 26, 29 | Reuse for copy, mail, records, dispatch, procedure, and object-workshop activities. Change table contents and layout. |
| STO-01 | Shelf and filing cabinet base | Floors 3, 4, 7, 18-23, 28, 30 | Reuse for supplies, records, dictionaries, and recursive record tracing. Create a Blender geometry variant only if a low shelf or different cabinet shape is needed. |
| STO-02 | Storage bins and open rack | Floors 4, 7, 16, 18, 22-23, 25, 28-30 | Reuse recognizable storage shapes. Godot changes contents, labels, and materials. |
| UI-01 | Board, sign, and display frame | Floors 1-2, 4, 6-8, 11, 13, 15-16, 23-30 | Same frame can be a register board, route sign, dispatch board, procedure guide, dictionary index, or call-stack board. Put changeable text in Godot. |
| UI-02 | Numeric counter or display housing | Floors 1-10, 12-14, 16-17, 20, 22-30 | Reuse the housing. Godot displays the changing puzzle value and procedure, object, or call-stack state. |
| PRP-01 | Cards, tokens, folders, job cards, parcel tokens | Floors 1-11, 14-23, 26-30 | Reuse simple small-prop shapes for records, parameters, dictionary entries, object cards, and recursion frames. Change their numbers and labels in Godot. |
| PRP-02 | Trays and paper stacks | Floors 5, 7-8, 14-15, 17, 19, 21, 24, 26, 28, 30 | Reuse for forms, printing, mail, records retrieval, procedure cards, dictionary records, and recursion frames. Change the contents in Godot. |
| SEC-01 | Badge reader | Floors 2, 9-10, 12-13 | Same reader wherever the player checks a badge. Floor 12 uses two instances. |
| SEC-02 | Modular gate section | Floors 9-10, 12 | Repeat the same sections for single or two-lane gates. |
| OBS-01 | Boxes and crates | Floors 4-5, 7, 11, 18, 24, 27 | Reusable boxes for puzzle grouping and route obstacles. Godot changes their contents and position. |
| OBS-02 | Cart and trolley | Floors 1, 5, 7-8, 14-16, 21, 26, 29 | Reusable route obstacles. Godot changes their position. |
| OBS-03 | Spill decal or simple spill mesh | Floors 3, 10, 17, 20, 28 | Reuse the same simple asset in different locations. |
| OBS-04 | Emergency-light fixture | Floors 6, 9, 13, 16, 19, 23, 25, 30 | Reuse the fixture. Godot controls its brightness and emergency behavior. Make a portable-lamp geometry variant for Floor 19. |
| OBS-05 | Alarm beacon | Floors 12, 22, 30 | Reuse the beacon. Godot controls flashing and sound. |
| OBS-06 | Pallet | Floor 16 | Reuse in the loading dock and future storage areas. |

## 2. Floor-by-floor themes and asset variants

| Floor | Theme | Reused Blender assets | Variant on this floor | Challenges using the props | Obstacle |
| --- | --- | --- | --- | --- | --- |
| 1. Guest Area | warm wood, cream, and soft green | ENV-01, ENV-02, FUR-01, FUR-02, PRP-01, UI-01, UI-02 | **Material variant:** warm desk and chair finishes. One registration station (`registration_desk`, `registration_monitor`, `registration_counter`) holds the register screen with the count built in, and a second `registration_desk` hands out badges and stickers with a `badge_stand` and a `visitor_sheet`. | C1 registration screen; C2 badges; C3 chairs; C4 visitor count. | OBS-02 trolley across the left lift door. |
| 2. Reception Desk | brighter white and blue | ENV-01, FUR-01, FUR-02, SEC-01, PRP-01, UI-01, UI-02 | **Material variant:** cleaner, brighter counter finish. Reuse the badge reader model. The guest count is a sign-in monitor (`guest_monitor`). | C1 guest count; C2 badge count; C3 chair count; C4 form count. | Flickering sign uses UI-01. Godot animates the flicker. |
| 3. Visitor Log Nook | muted green and cream | ENV-01, FUR-01, PRP-01, UI-02 | **Godot label variant:** live and snapshot counters use the same display style. Use the shared PRP-01 sign-in cards. | C1 signed and copied values; C2 stock and saved values; C3 queue and snapshot; C4 visitor and intake values. | OBS-03 spill beside the desk. |
| 4. Supply Counter | practical storage with clear bin colors: pale sage plaster walls, terracotta quarry tiles, sage trim, dawn light | ENV-01, FUR-01, STO-01, STO-02, PRP-01, UI-01, UI-02 | **Material and label variant:** bins use distinct Godot colors and labels. Keep the bin mesh the same. | C1 stock; C2 forms; C3 visitors and arrivals; C4 tray values. | OBS-01 boxes block the short aisle; take the alternate aisle. |
| 5. Copy Prep | bright work area with paper and cardboard tones: paper-white walls, honey and kraft checker tiles, ochre trim, noon light | ENV-01, FUR-03, OBS-01, PRP-01, PRP-02, UI-02 | **Instance variant:** reuse OBS-01 boxes and PRP-02 form bundles in groups. Use UI-02 for the total display. No chair model is needed. | C1 and C2 boxes and forms; C3 stacks and forms; C4 trays and items. | OBS-02 trolley beside the walkway. |
| 6. Invoice Corner | formal dark blue and grey | ENV-01, ENV-04, FUR-01, FUR-02, PRP-01, UI-01, UI-02, OBS-04 | **Material variant:** darker desk finish. Invoice values use Godot text on the shared display. | C1 base and fee; C2 starting and used values; C3 expression values; C4 base, rate, and extra. | ENV-04 light flickers; OBS-04 provides emergency-route lighting. |
| 7. Stock Reconciliation | grey work area with green accents | ENV-01, FUR-03, STO-01, STO-02, PRP-01, PRP-02, UI-01, UI-02 | **Material and label variant:** reuse Floor 4 bins with a green total display. | C1 running total; C2 stock used; C3 boxes and extras; C4 base, copies, and used. | Reuse OBS-01 boxes and OBS-02 cart. |
| 8. Accounts Checkpoint | orderly office with a red discrepancy accent | ENV-01, FUR-01, PRP-01, PRP-02, UI-01, UI-02 | **Puzzle-state variant:** Godot highlights the incorrect copy count. Do not model a separate error prop. | C1 page calculation; C2 invoice calculation; C3 box calculation; C4 debug copy count. | OBS-02 delivery cart blocks the short route. |
| 9. Badge Gate | secure navy and steel | ENV-01, SEC-01, SEC-02, PRP-01, UI-02, security-door variant | **Geometry variant:** security gate and reinforced door. Reuse the reader from Floor 2. | C1 valid badge; C2 invalid badge; C3 positive comparison; C4 failed comparison. | OBS-04 emergency light. |
| 10. Two-Lane Entry | symmetrical, high-contrast lane colors | ENV-01, SEC-01, SEC-02, PRP-01, UI-02 | **Instance and layout variant:** duplicate gate modules and add a divider. Set lane colors and labels in Godot. | C1 valid-badge lane; C2 and C3 alternative lane; C4 branch explanation. | OBS-03 spill beside one approach. |
| 11. Priority Routing | directional and color-coded | ENV-01, PRP-01, UI-01 | **Godot label variant:** use one sign frame with editable lane numbers and colors. | C1 priority one; C2 priority two; C3 fallback lane; C4 branch explanation. | OBS-01 boxes near the route. |
| 12. Escort Checkpoint | controlled grey with green indicators | ENV-01, SEC-01, SEC-02, UI-02 | **Instance variant:** place two copies of the shared badge reader. Godot controls indicator lights as reader or gate states. Add a Blender stand only if the existing stand shape does not fit. | C1 both checks pass; C2 badge only; C3 escort only; C4 both fail. | OBS-05 alarm beacon. |
| 13. Night Access | dim blue with warm emergency accents | ENV-01, SEC-01, UI-01, UI-02, OBS-04 | **Material and lighting variant:** reuse the access panel and reader. Godot creates the night lighting. | C1 badge only; C2 escort only; C3 both; C4 neither. | Reuse OBS-04; Godot turns on emergency lighting. |
| 14. Copy Room | white, grey, and yellow workroom | ENV-01, FUR-03, PRP-01, PRP-02, UI-02 | **Unique model:** copier. Paper and job cards remain shared assets. Use UI-02 for the output counter. | C1 three copies; C2 four; C3 two; C4 five and explain. | OBS-02 service cart. |
| 15. Mail Sorting | organized orange and blue workflow | ENV-01, FUR-03, PRP-01, PRP-02, UI-01 | **Material and label variant:** reuse trays with mail colors and Godot labels. | C1 three batches of two; C2 four of one; C3 three of three; C4 two of five. | OBS-02 cart. |
| 16. Loading Dock | concrete, steel, and hazard yellow | ENV-01, STO-02, PRP-01, UI-01, UI-02, OBS-04, OBS-06, OBS-02 | **Geometry variant:** dock platform or ramp. Reuse the pallet, cart, and parcel tokens. Use UI-02 for the remaining-count display. | C1-C3 countdown from different values; C4 countdown by two. | Godot controls flickering and emergency lights. |
| 17. Printer Station | technical and cooler-toned with a red status accent | ENV-01, PRP-01, PRP-02, UI-02 | **Unique model:** printer, visibly distinct from the copier. Reuse paper and output-tray models. | C1 two copies; C2 three; C3 five; C4 debug count. | OBS-03 spill. |
| 18. Filing Nook | quiet records space with muted wood and green | ENV-01, STO-01, STO-02, PRP-01 | **Geometry variant only if needed:** use a low shelf only if the room layout requires a different height. Otherwise reuse the standard shelf. | C1 stock list; C2 folder list; C3 deliveries; C4 tickets. | OBS-01 boxes. |
| 19. Cabinet Index | orderly blue-grey archive | ENV-01, STO-01, PRP-01, PRP-02, OBS-04 | **Godot label and geometry variants:** put drawer numbers on shared cabinet fronts. Use PRP-02 as the retrieval tray and the portable-lamp geometry variant of OBS-04. | C1 index zero; C2 index one; C3 index two; C4 first-folder explanation. | OBS-04 portable emergency lamp by the cabinets. |
| 20. Records Update | neutral workbench with amber highlights | ENV-01, STO-01, PRP-01, UI-02 | **Layout and material variant:** reuse the cabinet and cards. Godot highlights the selected record. | C1 update middle; C2 update first; C3 update last; C4 update and read back. | OBS-03 spill. |
| 21. Incoming Records | brighter green and blue intake area | ENV-01, STO-01, PRP-01, PRP-02, OBS-02 | **Material and label variant:** reuse a tray and add an editable incoming label in Godot. | C1-C4 append values to different lists. | OBS-02 cart. |
| 22. Inventory Count | industrial green and grey storage | ENV-01, STO-01, STO-02, PRP-01, UI-02, OBS-05 | **Layout variant:** arrange the same shelves and bins as an inventory rack. | C1 list of two; C2 list of three; C3 list of four; C4 list of one. | OBS-05 alarm beacon. |
| 23. Records Sweep | subdued archive with warm amber lighting | ENV-01, FUR-03, STO-01, STO-02, PRP-01, UI-01, UI-02, OBS-04 | **Material variant:** reuse the table and bins with a darker archive finish. Keep list values in Godot. | C1-C4 sum different lists. | OBS-04 emergency lighting. |
| 24. Dispatch Control | efficient charcoal and teal operations room | ENV-01, FUR-01, FUR-03, PRP-02, UI-01, UI-02 | **Material and label variant:** reuse the board and trays. Use teal materials and Godot text for dispatch. | C1-C3 count positive queue values; C4 full dispatch request. | OBS-01 boxes. |
| 25. B1 Core Systems | dark industrial room with cyan controls and amber warnings | ENV-01, STO-02, UI-01, UI-02, OBS-04 | **Unique hero model:** core control panel with a Godot-controlled threshold dial. Reuse rack shapes, panels, lights, and warning signs where they fit. | C1 count racks; C2 total loads; C3 test the correct threshold; C4 debug the faulty threshold. | OBS-04 emergency lights. Godot creates the outage effect. |
| 26. Workflow Templates | calm process room with cream, green, and paper tones | ENV-01, ENV-02, ENV-04, FUR-03, PRP-01, PRP-02, UI-01, UI-02, OBS-02 | **Godot content variant:** use shared procedure cards and board to show function definitions, calls, and returned results. No unique Blender model is needed. | C1-C4 define and call reusable functions. | OBS-02 service cart. |
| 27. Parameter Desk | job-processing station with warm wood and clear labels | ENV-01, ENV-02, ENV-04, FUR-01, PRP-01, UI-01, UI-02, OBS-01 | **Godot label variant:** reuse the desk and job cards. Show parameter names and argument values as editable labels. | C1-C4 pass different arguments to functions and inspect returned values. | OBS-01 boxes near the aisle. |
| 28. Directory Archive | organized records room with color-coded folders | ENV-01, ENV-02, ENV-04, STO-01, STO-02, PRP-01, PRP-02, UI-01, UI-02, OBS-03 | **Godot label and state variant:** folder labels represent dictionary keys and their contents represent values. Reuse shelves and trays. | C1-C4 create, look up, update, and add dictionary entries. | OBS-03 spill near the records table. |
| 29. Prototype Workshop | practical lab with worktables and reusable storage bins | ENV-01, ENV-02, ENV-04, FUR-03, STO-02, PRP-01, UI-01, UI-02, OBS-02 | **Instance and state variant:** the shared bins represent separate objects. The board shows the class blueprint; Godot displays each object's attributes and method results. No new mesh is required. | C1-C4 define a class, create objects, and use attributes and methods. | OBS-02 cart between worktables. |
| 30. Recursive Records Vault | quiet archive with a focused call-stack display and emergency accents | ENV-01, ENV-02, ENV-04, STO-01, STO-02, PRP-01, PRP-02, UI-01, UI-02, OBS-04, OBS-05 | **Godot state variant:** reuse cards and the board to visualize recursive calls and returns. Godot updates the call-stack display; no unique Blender model is needed. | C1-C4 trace base cases, recursive calls, returned values, and a faulty base case. | OBS-04 emergency light and OBS-05 alarm beacon. |

## 3. Blender-to-Godot workflow

| Step | Blender | Godot |
| --- | --- | --- |
| **1. Graybox** | Do not model detailed assets yet. | Block out one room to check camera, scale, and walking paths. |
| **2. Build the shared kit** | Model ENV, FUR, STO, UI, PRP, SEC, and OBS base assets. | Import a few assets and check scale and readability. |
| **3. Make visual variants** | Create a new mesh only when the shape changes, such as a reinforced door. | Create color, finish, label, and lighting variants using materials and editable text. |
| **4. Export** | Export reusable models as .glb. Keep changing text and puzzle numbers out of the mesh. | Import the .glb files and save reusable scenes. |
| **5. Assemble each floor** | Model only the floor-specific geometry variants and unique hero props. | Assemble rooms from reusable scenes. Add collisions and interactions. |
| **6. Connect challenges** | Do not model a separate room or prop for every challenge. | Reuse the floor scene. Change puzzle data and reset prop states between C1 and C4. |
| **7. Place obstacles** | Reuse the box, cart, spill, light, and beacon models. | Position obstacles by floor. Add flicker, alarm, and emergency-light behavior. |
| **8. Test** | Adjust models if they are hard to recognize. | Test room scale, visibility, collisions, and challenge resets in-game. |

### Modular Blender-to-Godot floor scenes

The floor scenes share the same exported geometry wherever its shape is identical; no floor owns a duplicate set of room meshes.

| Shared kit piece | Variants |
| --- | --- |
| Floor | one, used by every floor |
| Elevator | one |
| Walls | arched, loft, lounge, security, B1 |
| Windows | arched, loft, lounge, security (B1 has none) |

### Shared office scenes

The parts every floor repeats are saved once in `features/world/scenes/office/`, and each floor places two of them:

| Scene | Contains | Used by |
| --- | --- | --- |
| `room_shell_arched.tscn` | floor, arched-window walls and windows, elevator, and the back-wall decor (its own board and company sign, department banner, clock, floor number), plus brass sconces and a picture light (`Arched` node) | Floors 3-8, 26-27 |
| `room_shell_loft.tscn` | the same with concrete-loft walls and steel factory windows, its own board and company sign, plus pendant lights, pipes and a duct (`Loft` node) | Floors 14-24, 28, 30 |
| `room_shell_lounge.tscn` | the same with classic lounge walls and a framed glass wall, plus the lounge decor (`Lounge` node) | Floors 1, 2, 29 |
| `room_shell_security.tscn` | the same with control-room security walls and windows, plus the control-room decor (`ControlRoom` node) and a rearranged back wall | Floors 9-13 |
| `room_shell_b1.tscn` | the same with B1 walls and no windows, plus the data-center decor (`DataCenter` node) | Floor 25 |
| `lighting.tscn` | the layout of the room lights: the 5 lamps, the key and fill lights (positions, angles, ranges, shadows) and the environment settings shared by every weather | the weather scenes below |
| `window_backdrop.tscn` | the backdrop model (`WindowBackdropModel`) and the layout of its 9 lights | the windowed weather scenes |
| `lighting_<weather>.tscn` | inherits `lighting.tscn` and adds `window_backdrop.tscn`; keeps only that weather's light colors and energies, ambient light and backdrop weather file | the floors with that weather |
| `lighting_b1_basement.tscn` | inherits `lighting.tscn` with no window backdrop. Lamps, key, fill and ambient are a dark, low-saturation grey-blue (about half the saturation of a plain blue) so the room still reads as cardboard and the cyan status lights and amber beacons stay the accents; avoid strong blue light here | Floor 25 |

The weather scenes are Godot inherited scenes.

| To change | Edit | Who follows |
| --- | --- | --- |
| A light's position, range or shadow | `lighting.tscn` or `window_backdrop.tscn` | every weather and floor |
| A weather's light colors, or the sun angle on sunny weathers | its `lighting_<weather>.tscn` | the floors with that weather |
| A decor position | every `room_shell_*.tscn` (the decor is copied in each; the security and loft shells have their own back-wall layout) | every floor |
| A floor's own text or lamp tint | the floor scene | that floor only |

| To add | Steps |
| --- | --- |
| A new weather | In the FileSystem, right-click `lighting.tscn` → **New Inherited Scene**. Add `window_backdrop.tscn` as a child, then set the colors and weather file. |

In a floor scene, each placed scene's node is named after its file, so the Scene tree shows which variant and weather the floor uses:

| Scene file | Node name in the floor |
| --- | --- |
| `room_shell_arched.tscn` | `RoomShellArched` |
| `lighting_dusk_rain.tscn` | `LightingDuskRain` |
| `lighting_dawn.tscn` | `LightingDawn` |

If you swap a floor to another variant or weather, rename the node to match.

A floor scene keeps only what is its own:

| Node | What the floor sets |
| --- | --- |
| `RoomShell<Variant>` | its `room_theme`, the board `Header` and `Concept` text, the department banner text, the floor number, and font sizes that differ from the shared scene. The shared scenes show placeholders such as "CONCEPT" until a floor sets them. |
| `ChapterEmblem` | added under `RoomShell<Variant>/Decor`, because each chapter uses a different emblem model; its position depends on the shell (see the back-wall layout table) |
| `Lighting<Weather>` | lamp colors, only where the floor differs from its weather's usual tint; on rainy floors 12, 16 and 24, the storm its `Lightning` player autoplays (`storm_b`, `storm_c`, `storm_d`; floor 6 keeps the default `storm_a`) |
| `PreviewCamera` | the floor's camera |
| `Flicker` | only on floors 2, 6, 16 and 23: an `AnimationPlayer` that flickers a sign or light (see "Flickering lights"); floors 16 and 23 also add their `FlickerLight_<Pendant>` spot lights |
| `CopierGlow` | only on floor 5: a static scan-glass glow on the photocopier (`Glass`, a `PlaneMesh` with `features/world/resources/office/copier_glow.gdshader`) and a small `Spill` omni light. It sits over `Props/FormsTable/Photocopier`, so move it with the copier |
| `Director` | only on floor 1, as its floor manager: `features/world/scenes/npcs/director.tscn` at the floor root (not under `Props`), scale 1.34 like Pip and the player, at (4.1, 0.12, -3.45) in the cubicle `Props/DirectorCubicle`. `using_computer` is on: the character types on the laptop. Both switches are on every character (`PaperDollWalker`). `seated` is on: the legs swing forward under the desk and the contact shadow is hidden. The rig has no knees, so seat a coworker only behind a desk |
| `Hana` | only on floor 2, as its floor manager: `features/world/scenes/npcs/hana.tscn` at the floor root, scale 1.34, at (4.1, 0.12, -3.6) in the cubicle `Props/ManagerCubicle`, typing like the Director |
| `Props` | the floor's placed object scenes (see "Object scenes"), grouped by role: so far floors 1 to 10 |

| Editable Children is on for | Floors | Why |
| --- | --- | --- |
| `RoomShell<Variant>` | all 30 | each floor sets its own text |
| `Lighting<Weather>` | the 13 that change lamp colors, plus floors 9 and 24 | they change the lamps inside it; floor 9 switches off `Lamp03` and floor 24 only sets its storm |
| a placed `DisplayBoard` | 2, 4, 7, 8 (`InvoiceBoard`) | the floor sets the board's `Text` |
| `NumericCounter` (`registration_counter`) | 1 | the count starts at "--" |
| a placed object scene and its `Model` | 2 (`DeskLeft`, `DeskRight`, `Rug`, `FloorLamp`), 4 (the seven bins, three lamps and two piers), 5 (`Rug`, `FormsLamp`, the two piers, `Tray1`-`5`, `Folder1`-`3`, `Trolley`, `Arrow1`-`5`), 7 (the five bins, three lamps and `Cart`) and 8 (`Cart`, `Arrival/FloorLamp`, `ChairLeft`, `ChairRight`, `Waiting/FloorLamp`) and 10 (every prop its spec's Finishes table lists) | the floor sets surface material overrides on the GLB's own meshes, or hides one of them (floor 5's trolley load, the cart load on floors 7 and 8); see floors 2, 4, 5, 7, 8 and 10 below |
| a placed object scene and its `Model` | 3 (`LogDesk/ClerkChair`, `SignIn/ChairLeft`, `SignIn/ChairRight`, `Waiting/ChairBack`, `Waiting/ChairFront`) | the floor sets its cream seat override on the chair meshes (see floor 3 below) |

Turning Editable Children off reverts that node's children to the shared scene, so leave it on where it is.

### Object scenes

Each `.glb` in `features/world/assets/objects/` that a floor places gets one reusable scene in `features/world/scenes/objects/`, named after the GLB. Floors place these scenes, never the GLB directly.

| Child | What it is |
| --- | --- |
| `Model` | the GLB instance |
| `Body/Collision` | a `StaticBody3D` with one `BoxShape3D` around the mesh; small props that sit on furniture (`numeric_counter`, `guest_monitor`, `registration_counter`, `badge_stand`, `visitor_sheet`, `number_token`, `guest_token`, `badge_token`, `visitor_token`, `paper_stack`, `paper_tray`, `storage_bin`, `parcel_token`, `file_folder`, `record_card`, `toolbox`) and flat decor (`rug`) have none; `floor_spill` is flat but keeps a low blocking box, because it is an obstacle |
| `Text` | a `Label3D` on the board face, counter screen or token label anchor, in Fredoka with no outline. The shared scene shows a placeholder ("BOARD", "0", or empty); the floor sets the value |

| Scene | Asset ID | Faces |
| --- | --- | --- |
| `office_desk.tscn` | FUR-01 | the raised counter is on +Z (the visitor side); the drawers are on -Z (the staff side). `office_desk_counter_anchor` (0, 0.8825, 0.25) holds a counter display |
| `visitor_chair.tscn`, `office_chair.tscn` | FUR-02 | +Z (backrest on -Z) |
| `display_board.tscn` | UI-01 | +Z |
| `numeric_counter.tscn` | UI-02 | +Z |
| `guest_monitor.tscn` | UI-02 variant | floor 2's sign-in monitor with a keyboard, 0.56 × 0.43 × 0.30, screen on +Z tilted back 30°, origin at the base centre; no collision. Two bold Fredoka `Label3D`s, `outline_size` 0, 3 mm in front of the screen and turned -30° about X: `Text`, the live number (amber, `font_size` 128, `pixel_size` 0.0021, two digits fit), and `Title` "GUESTS" (cream #f4ecd8, `font_size` 64, `pixel_size` 0.0011) |
| `registration_desk.tscn` | FUR-01 variant | +Z; sage end on -X, flat top at y 0.60, finished on all four sides so two can form an L; collision 1.60 × 0.60 × 0.56 at y 0.30 |
| `registration_monitor.tscn` | UI-01 variant | floor 1's registration screen, 1.16 wide, on +Z tilted back 30°, origin at the foot's base centre; its front panel hangs 0.53 below the origin, over the desk front. `Body` is a thin panel in front of the desk, 1.45 × 0.50 × 0.02 at (-0.275, -0.33, 0.285), so the player can select the screen. Two bold Fredoka `Label3D`s in cream, `font_size` 128, turned -30° about X: `Title` "REGISTRATION" (`pixel_size` 0.00108) and `Caption` "COUNT" (0.00095) |
| `registration_counter.tscn` | UI-02 variant | the count window set into `registration_monitor`, same tilt, origin at the centre of its back face; no collision. `Text` is the live number (bold Fredoka, amber, `font_size` 128, `pixel_size` 0.0025) |
| `badge_stand.tscn` | drop spot | a 0.48 × 0.205 × 0.29 board tilted 45° with three hooks, front +Z, origin at the base centre. `DropSpot1`-`3` give placed badges their position and tilt; past three they stack, up to three deep. `CountPlate` (a half-size `registration_counter`) shows how many are on the stand; no collision |
| `visitor_sheet.tscn` | drop spot | a 0.48 × 0.122 × 0.29 clipboard tilted 17° with three sticker circles, front +Z, origin at the base centre. `DropSpot1`-`3` and `CountPlate` as on the stand; no collision |
| `number_token.tscn` | PRP-01 | +Z |
| `office_trolley.tscn` | OBS-02 | handle on -Z |
| `badge_reader.tscn` | SEC-01 | a floor-standing pedestal reader, panel on +Z; collision 0.30 × 0.95 × 0.30 at y 0.475. No `Text`: the reader's light states belong to later floors' logic |
| `floor_arrow.tscn` | decor (a floor marking) | a flat painted chevron 0.50 × 0.004 × 0.36, tip on -Z, pivot at the bottom centre; no collision and no `Text` |
| `cardboard_box.tscn` | OBS-01 shape, used as decor | label on +Z |
| `rug.tscn`, `low_table.tscn`, `side_table.tscn`, `floor_lamp.tscn` | decor | long side along X; the low table's `low_table_top_anchor` is at y 0.30, the side table's `side_table_top_anchor` at y 0.40 |
| `paper_stack.tscn`, `paper_tray.tscn` | decor | +Z; the tray's `paper_tray_contents_anchor` is at y 0.02 |
| `guest_token.tscn`, `badge_token.tscn`, `visitor_token.tscn` | PRP-01 | guest: an unsigned sign-in card with a signature line and a pen, standing and leaning back 30° toward +Z and up; badge: a flat ID card with a photo and a lanyard clip on -Z, face up; visitor: a flat round peel-off sticker with a tick, face up. No collision. `guest_token.tscn` and `badge_token.tscn` have an empty `Text` on the card; `visitor_token.tscn` has only `Model` |
| `storage_bin.tscn` | STO-02 | label panel on +Z; `storage_bin_contents_anchor` at y 0.018. No collision (it sits on furniture). `Text` is an ink Fredoka letter 6 mm in front of `storage_bin_label_anchor` (0, 0.10, 0.161), empty in the shared scene. Bin colours are the shared `bin_*.tres` materials in `features/world/resources/office/materials/`, set per instance on `storage_bin_body` surface 0 |
| `parcel_token.tscn` | PRP-01 | label on +Z; no collision; empty `Text` 6 mm in front of `parcel_token_label_anchor` |
| `work_table.tscn` | FUR-03 | long side along X; collision 1.62 × 0.64 × 0.82 at y 0.32 |
| `pallet.tscn` | OBS-01 base | long side along X; collision 1.01 × 0.14 × 0.81 at y 0.07 |
| `job_card.tscn` | PRP-01 | face +Z; no collision; two empty Fredoka `Label3D`s in ink #5a3217, `outline_size` 0: `Title` 6 mm in front of `job_card_title_anchor` (`font_size` 26) and `Text` 6 mm in front of `job_card_label_anchor` (`font_size` 44), both `pixel_size` 0.0011 |
| `office_cart.tscn` | OBS-02 | handle on -Z; collision 0.51 × 0.90 × 0.79 at (0, 0.445, -0.037); `office_cart_load` visible in the shared scene (floors hide it on their own instance) |
| `open_rack.tscn` | STO-02 | shelves open to +Z; collision 1.23 × 1.43 × 0.47 at y 0.715 |
| `filing_cabinet.tscn`, `file_folder.tscn` | STO-01, decor | drawers and folder face on +Z; the cabinet has collision, the folder none |
| `floor_planter.tscn` | decor | square pot, the planter for the arched-shell floors, which have no shell planters; collision 0.50 × 1.00 × 0.50 at y 0.50 |
| `office_pier.tscn` | decor | a free-standing capped pier; collision 0.56 × 4.29 × 0.56 at y 2.145. Its mesh names the shell's `Office_Pilaster` (surface 0), `Office_Trim` (1) and `Office_ArchStone` (2); a floor sets those three `.tres` from `features/world/resources/office/materials/` as surface overrides on `office_pier_body`, so the piers match the wall pilasters and follow later edits to those files |
| `cardboard_box_open.tscn` | OBS-01, open | flaps folded out, label panel on +Z; `cardboard_box_open_contents_anchor` at y 0.016; collision 0.71 × 0.34 × 0.63 at y 0.16. `Text` is an empty ink Fredoka letter 6 mm in front of `cardboard_box_open_label_anchor` (0.10, 0.12, 0.186). From the preview camera the front flap hides that panel, so floor 5 moves each box's `Text` onto the flap's outer face |
| `storage_shelf.tscn` | decor | shelves open to +Z; collision 1.06 × 1.52 × 0.41 at y 0.75 |
| `photocopier.tscn` | decor | cabinet copier, drawer and control panel on +Z; collision 1.20 × 1.25 × 0.60 at y 0.625. Not interactive, and its panel is never lit |
| `emergency_light.tscn` | OBS-04 | a wall fixture, lamps on +Z, back at z 0 (0.37 × 0.31 × 0.13); no collision (above head height) and no `Text`. The floor adds its own `Glow` light |
| `gate_section.tscn` | SEC-02 | arm along +X, label anchors ±Z, `next_section_anchor` at +1.20. `Body` has two boxes rather than one, so an open gate leaves the lane free: `PostCollision` 0.23 × 0.89 × 0.38 at (-0.595, 0.445, 0), always on, and `ArmCollision` 1.00 × 0.36 × 0.06 at (-0.01, 0.51, 0), which puzzle code disables while the gate is open. The arm is the GLB's own `gate_section_arm` node with its origin on the hinge (local x -0.51): turn it +90° about Y to open it toward -Z. No `Text` yet |
| `gate_end_post.tscn` | SEC-02 | the arm's catch post, placed at the next section's post spot (+0.60 native); collision 0.22 × 0.89 × 0.38 at y 0.445; no `Text` |
| `scanner_gate.tscn` | SEC-02 variant | floor 10's walk-through scanner, 2.13 × 2.48 × 0.85 at scale 1, a rounded arch, origin on the floor at the centre, front +Z. `Body` has `LeftCollision` and `RightCollision`, each 0.34 × 2.26 × 0.56 at (±0.895, 1.13, 0), and `ArmCollision` 1.45 × 1.08 × 0.08 at (0, 0.54, 0), floor to arm top so the player cannot pass under it; the header has none. To open it: turn `Model/scanner_gate_arm` +90° about Y (toward -Z), disable `ArmCollision` and clear the lights' override so they show the baked `yes_green`. `Model/scanner_gate_body` surface 2 is `lane_trim`, `Model/scanner_gate_lights` surface 0 is the light. `Text` is the count digit on the lower row of the sign, tilted 45° up to the camera, at (0, 2.1173, 0.4291) (`font_size` 128, `pixel_size` 0.0033, `outline_size` 22, scaled 0.65). `LaneWord` is the lettering above the count, same tilt, at (-0.003, 2.3382, 0.1996) (`font_size` 128, `pixel_size` 0.0033, `outline_size` 20, letter spacing 6, scaled 0.83); the floor sets its text and colour |
| `cubicle_partition.tscn` | decor | a 1.40 × 0.80 × 0.04 cream screen in a dark frame with a brass cap rail, origin at the base centre, two feet on +Z (turn +Z toward the desk); collision 1.40 × 0.80 × 0.04 at y 0.40 |
| `laptop.tscn` | decor | an open cream laptop 0.37 × 0.24 × 0.29, screen and keys on -Z, origin at the base centre; on `office_desk` at local (0, 0.62, -0.14) its lid stays below the ledge. No collision |
| `barrier_panel.tscn` | decor | a 1.90 × 1.10 × 0.12 waist-high panel, origin at the base centre, chainable through `barrier_panel_next_panel_anchor` (+1.90, 0, 0); collision 1.90 × 1.10 × 0.12 at y 0.55. Its `Office_ThemeTrim` stripe is baked into the GLB in floor 9's blue: any other floor overrides surface 3 with its own `theme_trim` |
| `security_door.tscn` | decor | a reinforced door, not interactive; 1.20 × 2.20 × 0.15, origin at the bottom centre of the back face, front +Z; collision 1.20 × 2.20 × 0.15 at (0, 1.10, 0.075). Its `Office_ThemeTrim` band is baked into the GLB in floor 9's blue: any other floor overrides surface 3 with its own `theme_trim` |
| `record_card.tscn` | PRP-01 | a stock card, face +Z, origin at the bottom edge (turn it -90° about X to lay it face up); no collision; an empty ink Fredoka `Text` 6 mm in front of `record_card_label_anchor` (0, 0.125, 0.007), `font_size` 56, `pixel_size` 0.0011 |
| `floor_spill.tscn` | OBS-03 | a flat puddle 1.09 × 0.01 × 0.61, long side along X; a low blocking collision 1.0 × 0.2 × 0.55 at (0.02, 0.1, 0) over the puddle's core so the player walks round it. No `Text` |
| `wet_floor_sign.tscn` | OBS-03, decor | a yellow A-frame caution sign 0.30 × 0.55 × 0.30, pictogram panel on +Z, pivot at the bottom centre; collision 0.30 × 0.55 × 0.30 at (0, 0.275, 0). No `Text` |
| `toolbox.tscn` | decor | an open tool tote, 0.40 × 0.295 × 0.21, long side along X, the rag on +Z, origin at the bottom centre; `Model` only, no collision (it sits on the cart) |

The props already use the warm wood, kraft and brass materials, so floor 1 needs no material override. A floor that needs a different finish sets a material override on its own instance, not in the shared scene: floor 2 turns on Editable Children for the instance and for its `Model`, and sets `surface_material_override/<n>` on the GLB's `MeshInstance3D` nodes, with the floor's own `StandardMaterial3D` sub-resources.

Each floor's full layout, with its measurements, routes and open questions, is a spec in `docs/design/rooms/floor_NN_<slug>.md`. Run `/team-room <floor>` to design and build one: the `interior-designer` writes the spec following `docs/design/interior-style-guide.md`, the `set-dresser` builds it after approval, and the `room-critic` scores it. Both use the tools in `tools/world/` (`measure_room.gd`, `measure_objects.gd`, `render_floor.gd`).

Floor 1 (`Props` in `floor_01_guest_area.tscn`, spec `docs/design/rooms/floor_01_guest_area.md`):

Every group is scaled 1.5; positions are the group origins in world space.

| Group | Contents | Position |
| --- | --- | --- |
| `Register` | the registration station: `RegistrationDesk`; `GuestTray` (`registration_monitor`, prompt "Registration"), which does the C1 check when used with empty hands; `NumericCounter` (`registration_counter`, its `Text` "--" until the first count, Editable Children) | by the lift, (-3.15, 0, -0.95) |
| `Reception` | `OfficeDesk`, a second `registration_desk` turned -90° so the two form an L; the empty holders `BadgeTray` (C2, `badge_stand`, prompt "Badge Stand") and `VisitorTray` (C4, `visitor_sheet`, prompt "Sign-in Sheet"), each with a floor-owned `Body` of thin panels beside the desk that makes it selectable | (-1.53, 0, -0.17) |
| `TokenSupply` | one `BadgeToken` in front of the stand and one `VisitorToken` in front of the sheet. Both have the metadata `endless_supply = true`: taking one leaves it in place, so the player can take as many as they like. Each has a floor-owned `Body` of thin panels that makes it selectable. Every holder starts empty | (-1.53, 0, -0.17) |
| `Seating` | sage `Rug` at y 0 (its top, 0.037, is above the lounge shell's floor tiles at y 0.008); `VisitorChair1`-`8` for C3: only `VisitorChair1` shows at the start. Using it counts it, then sets out `2`-`8` one at a time with a short drop (none with `reduce_motion`); using one of those puts it away. `2`-`8` are hidden and have the metadata `spare_prop = true`; `SideTable` with `LeafletStack1` at the back end; `FloorLamp` in the back right corner | (2.6, 0, 0.4) |
| `Obstacle` | `OfficeTrolley` turned 90° (handle toward the lift) across the left lift door, leaving 0.82 m clear at the right door; `DeliveryBox` with `DeliveryNote` beside it, world (-5.3, 0, 2.15) | (-5.9, 0, 1.4) |
| `DirectorCubicle` | the Director's `Desk`, `Chair`, two partitions, `FileFolder` and `Laptop` | (4.1, 0, -2.75) |

The floor also moves the shell's `RunConsole` to (-0.5, 0, 2.9) by overriding its transform. A node's prompt name comes from its name unless the floor sets the metadata value `object_label`, as floor 1 does for the screen, the stand and the sheet.

`features/world/tests/unit/objects/test_floor_01_props.gd` checks the counts of chairs, tokens, holders and station pieces, that the chairs face each other, the positions, texts and prompt names, the lift gap (at least 0.80 m) and that the trolley covers the left door, and that no collision box leaves the usable area or overlaps another. It is a headless `SceneTree` script, not a GUT test, so CI does not run it: run it by hand after changing floor 1's `Props` or the object scenes it uses:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_01_props.gd
```

It prints `PASS` and exits 0, or lists each failure and exits 1.

Floor 2 (`Props` in `floor_02_reception_desk.tscn`, spec `docs/design/rooms/floor_02_reception_desk.md`):

Every group is scaled 1.5; positions are the group origins in world space.

| Group | Contents | Position |
| --- | --- | --- |
| `Reception` | one long reception counter of two `office_desk`s, `DeskLeft` and `DeskRight` (local x ±0.74, a 0.02 m gap between their collision boxes), with no staff chair; `GuestCounter` (C1, a `guest_monitor` titled "GUESTS") on the centre line and `FormCounter` (C4, a `numeric_counter` with a floor-owned `Caption` (`Label3D`) "F" lying flat on its housing) on the right half, both on the counter ledge; the empty drop tray `BadgeTray` (C2, a `paper_tray` stretched to scale (2, 1, 1)) on the left half, with the floor-owned `BadgeTrayLabel` "B" as its sibling so the stretch does not widen the letter; `BadgeReader` (SEC-01, no logic) standing at the counter's left end | centre, (0, 0, -2.0) |
| `CheckIn` | `DisplayBoard` reading "VISITOR CHECK-IN" (Editable Children); `BadgeTable` (a `low_table`) at its base with `BadgeToken1`-`5`, the whole badge supply, in one row | left, (-4.2, 0, -2.0) |
| `Waiting` | blue `Rug` turned 90°; `VisitorChair1`-`3`, the room's only chairs, in one row 0.9 m apart facing -X; `WaitingTable` (a `low_table`) at the head of the row holding `ChairCounter` (C3, `numeric_counter`) with its `Caption` "C"; `FloorLamp` at the front end | right, (4.25, 0, 0) |
| `FloorMarkings` | the obstacle's path, ten flat `floor_arrow`s in the floor blue, 0.8 m apart with a 1.0 m step at the corner (`Arrow7` at x -1.0 to `Arrow8` at x 0), always on (the flicker stays on the company sign): `Arrow1`-`7` along z 0.9 from x -5.8 (1.0 m inside the lift) to -1.0, turned -90° so the tips point +X; `Arrow8`-`10` up the centre line at z 0.9, 0.1 and -0.7, unturned so the tips point -Z at the counter. The last tip stops 0.5 m in front of the counter. They lie at y 0.0085, 0.5 mm above the lounge shell's tiles (top y 0.008), not the spec's 0.01, so they do not float | (0, 0, 0), scale 1 |

The captions and the tray letter are Fredoka, ink #5a3217, `font_size` 64, `pixel_size` 0.003, an ink outline (`outline_size` 14, `outline_modulate` #5a3217), -90° about X. Each `Caption` sits at counter-local (0, 0.39, 0), 0.022 m above the housing's top, so the screen frame does not clip the letter; `BadgeTrayLabel` lies on the tray floor at (-0.9, 0.9135, 0.25). The floor-owned finishes are `StandardMaterial3D` sub-resources in the floor scene (roughness 0.9, except the floor blue at 1.0), set as surface material overrides on the GLB meshes:

| Instance | Mesh and surface | Material |
| --- | --- | --- |
| `DeskLeft`, `DeskRight` | `office_desk_body` 0 and `office_desk_counter` 0 (`wood_warm`) | `counter_white` #eef1f5 |
| | `office_desk_body` 3, `office_desk_counter` 2, `office_desk_drawer_1`-`3` 0 (`kraft_body`) | `paint_lobby_blue` #668db0 |
| | `office_desk_body` 4 (`kraft_dark`) | `paint_lobby_blue_dark` #4d6f8f |
| `Rug` | `rug_body` 0 (`cloth_sage`) | `paint_lobby_blue_floor` #3a5672 (roughness 1.0): a darker floor-only blue, because #668db0 washed out to pale blue on the floor in the afternoon sun |
| `FloorLamp` | `floor_lamp_body` 2 (`cloth_sage`) | `paper_warm` #f4ecd8 |
| `Arrow1`-`10` | `floor_arrow_body` 0 (`paint_lobby_blue`, the fill); surface 1 (`ink_outline`) keeps its own material | `paint_lobby_blue_floor` #3a5672 |

`features/world/tests/unit/objects/test_floor_02_props.gd` is not in the repository yet (checked 2026-12-26). It should check that there are exactly three visitor chairs, all facing -X, and no office chair; one `guest_monitor`, two `numeric_counter`s, one paper tray, one badge reader and none of floor 1's guest or visitor tokens, number tokens or paper stacks; the five badges flat on their supply spots and none in the badge tray, which starts empty; the F, C and B letters, their outline and the captions' height; that the three counters start at "0"; the desks, counters, tray, reader, board, badge table, rug, chairs, waiting table and lamp at their spots and turns; the board text; the finishes above, including the floor blue on the rug and on every arrow's fill; and that each of the ten collision boxes stays inside the usable area (x -6.7 to 6.7, z -4.95 to 4.45), overlaps no other box and keeps the elevator front (x -6.7 to -5.45, z 0.1 to 1.7) clear. It also checks the ten arrows: each a `floor_arrow` at its spot, flat, its tip pointing the right way, inside the room and clear of the elevator opening, not under any collision box or the rug, and the last one stopping 0.5 m (±0.02) in front of the counter. Like floor 1's, it is a headless `SceneTree` script that CI does not run:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_02_props.gd
```

Floor 3 (`Props` in `floor_03_visitor_log_nook.tscn`, spec `docs/design/rooms/floor_03_visitor_log_nook.md`, revision 3):

Every group is scaled 1.5 except `Planters`; positions are the group origins in world space.

| Group | Contents | Position |
| --- | --- | --- |
| `LogDesk` | `Desk` (`office_desk`) on the centre line under the floor board, `ClerkChair` (`office_chair`) behind it; `LiveCounter` and `IntakeCounter`, two `numeric_counter`s on the counter ledge at local x ∓0.4 (world (∓0.6, 1.323, -0.875)), each with a floor-owned `Caption` lying flat on its housing reading "LIVE" and "COPY"; `PaperStack` and `FileFolder` on the top | centre, (0, 0, -1.25) |
| `Spill` | the obstacle: `FloorSpill` (`floor_spill`) turned 90°, long side along z, covering x -2.20 to -1.29, z -1.25 to 0.39 beside the desk's left end; `WetFloorSign` standing in its front edge at world (-1.75, 0, 0.2). Together they cross every straight line from the lift landing to the LIVE counter's front. Always there | (-1.75, 0, -0.4) |
| `SignIn` | sage `Rug` at child scale (0.9, 0.9, 1.0), local (0, 0, -0.35); `SignInTable` (`low_table`) with `SignInCard1`-`3` (`record_card`, blank, face up, teal band toward -Z) in one row; `ChairLeft` and `ChairRight` (`visitor_chair`) side by side behind the table at local (±0.3, 0, -0.8), facing +Z, 0.47 m behind it so they never hide the cards; `FloorLamp` at local (-0.9, 0, -1.0) | left, (-4.5, 0, -1.25) |
| `Records` | `CabinetLeft` and `CabinetRight` (`filing_cabinet`, local x ±0.26, a 0.03 m gap between their collision boxes) against the back wall, `CabinetFolder` and `CabinetPapers` on top, `Box` (`cardboard_box`) turned 90° beside them at local (-0.8, 0, -0.05), its back in line with the cabinets | back right, (4.9, 0, -4.55) |
| `Waiting` | a sage `Rug` turned 90° at child scale 0.6 under the group; `ChairBack` and `ChairFront` (`visitor_chair`) facing -X into the room under the right window, `SideTable` between them with `Magazines` (`paper_stack`), `FloorLamp` at the back end, local (0, 0, -1.1) | right, (5.6, 0, 2.4) |
| `Planters` | `CornerBushLeft` (-6.2, 0, -4.55) and `CornerFrontLeft` (-6.2, 0, 3.85) (`floor_planter`), scale 1 | left corners, (0, 0, 0) |

The captions use the same style as floor 2's (Fredoka, ink #5a3217, `font_size` 64, `pixel_size` 0.003, ink outline 14, -90° about X), at counter-local (0, 0.40, -0.02), clear of the housing's front frame, with `double_sided` off. "LIVE" and "COPY" stay fixed for all four challenges; the code panel shows each challenge's variable names. No floor arrows: the sign and the spill's collision mark the detour.

| Instance | Mesh and surface | Material |
| --- | --- | --- |
| `SignIn/ChairLeft`, `ChairRight`, `Waiting/ChairBack`, `ChairFront` | `visitor_chair_body` 3 (`cloth_terracotta`) | `cloth_cream_linen` #e6dbc0 (roughness 0.9), a floor-owned sub-resource |
| `LogDesk/ClerkChair` | `office_chair_seat` 2 (`cloth_teal`) | `cloth_cream_linen` |

`features/world/tests/unit/objects/test_floor_03_props.gd` checks:
- exactly two `numeric_counter`s at their spots, captioned "LIVE" and "COPY" at the caption spot, both starting at "0";
- exactly three blank `record_card`s face up, each centred over `SignIn/SignInTable` and resting on its top anchor (y 0.45), and no guest, badge, visitor or number tokens or paper trays;
- each placed set at its spots with no extra copies: the desk, clerk chair, spill, wet-floor sign, sign-in table and side table; both filing cabinets; both floor lamps; both rugs; both planters; the four visitor chairs;
- that every straight line from the lift landing (x -6.6 to -5.45, z 0.1 to 1.7) to the LIVE counter's front (x -1.0 to -0.2, z -0.25) crosses the spill's or the sign's collision, sampled on a 9 × 9 grid of landing points and 9 points along the front;
- the sign-in chairs 0.45 m or more behind the table, and the five cream seat overrides;
- that `interactive_objects` lists exactly the two counters and three sign-in cards, and each exists;
- that every collision box stays inside the usable area (x -6.6 to 6.6, z -5.0 to 4.45), keeps the lift landing clear and overlaps no other box, except the wet-floor sign, which stands in the spill's front edge by design.

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_03_props.gd
```

It prints `PASS` and exits 0, or lists each failure and exits 1. Loading goes through `_load_floor()`, so a throwaway subclass can remove pieces in memory to prove a check fails.

Floor 4 (`Props` in `floor_04_supply_counter.tscn`, spec `docs/design/rooms/floor_04_supply_counter.md`):

| Group | Contents | Where |
| --- | --- | --- |
| `StockBoard` | `DisplayBoard` "STOCK", a `SideTable` holding the brass `StockBin` "S", a `FloorLamp`, and a `FileFolder` centred under the board between its feet (x -4.75) | back left, (-4.75, 0, -3.9) |
| `IntakeTable` | a `WorkTable` turned 90°, with `ParcelToken1`-`7`, `VisitorToken1`-`2` and `NumberToken1`-`3` ("2", "3", "1") | left of centre, (-4.7, 0, -1.35) |
| `Obstacle` | a `Pallet` turned 90° with `Box1`-`3` on it, blocking the wall aisle north of the lift (OBS-01) | (-6.05, 0, -0.75) |
| `SupplyCounter` | `DeskLeft` and `DeskRight` as one counter, the `TotalCounter` with a flat "TOTAL" `Caption`, six bins on the ledge (F, V, A, T, P, E), a `FileFolder` on the left desk's work top and the sage `Rug` | centre, (0, 0, -2.0) |
| `Piers` | `PierLeft` and `PierRight` at the rug's front corners, wearing the shell's pilaster materials | (±3.0, 0, 1.4), scale 1 |
| `BackStock` | `OpenRack` with `StockBox1`-`2` on shelf 2 and `StockBox3` on the bottom shelf (their collision turned off, inside the rack's box), a `FilingCabinet` facing -X and a `FileFolder` on it | back right, (4.9, 0, -4.65) |
| `Planters` | three `floor_planter`s: front left, front right, back right | room corners, scale 1 |
| `ArrivalCorner` | a `FloorLamp` by the lift landing | (-6.25, 0, 2.95) |
| `RightCorner` | a `FloorLamp` mirroring `ArrivalCorner` | (6.25, 0, 2.95) |
| `RightMiddle` | a `SideTable` with a `FileFolder` on it | (6.2, 0, 0) |

Every group except `Piers` and `Planters` is at scale 1.5. Every bin also has a flat `Caption` with its letter at (0, 0.26, 0), -90° about X, in floor 2's caption style: ink, except `TraysBin` and `PerTrayBin`, whose dark bins get a cream fill (#f3ead6) with the ink outline. All three lamp shades use a floor-owned `paper_warm` override. Each bin's `storage_bin_body` surface 0 uses one of the shared `bin_brass`, `bin_sky`, `bin_terracotta`, `bin_plum`, `bin_charcoal`, `bin_navy` and `bin_stone` materials, so floor 7 can reuse them. `features/world/tests/unit/objects/test_floor_04_props.gd` checks the counts (seven bins, seven parcels, two visitor and three number tokens, one counter, six boxes, one pallet, two piers, three planters, three lamps, two side tables, four file folders), every piece's spot and the turned pieces' facing, the board, counter, caption, number and bin labels, the bin captions' letters, spot, flat facing and fill colours, that the three rack boxes have their collision off and sit inside the rack's box, and the empty parcel labels, the bin and pier materials and lamp shades, the 21 `interactive_objects`, that the pallet leaves no gap wider than 0.2 m on either side, and that every enabled collision box stays inside the wainscot, clears the wall pilaster feet and the lift landing, and overlaps no other box (the obstacle stack excepted). Like the others, CI does not run it:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_04_props.gd
```

Floor 5 (`Props` in `floor_05_copy_prep.tscn`, spec `docs/design/rooms/floor_05_copy_prep.md`):

| Group | Contents | Where |
| --- | --- | --- |
| `PackingStation` | `TableLeft` and `TableRight` (two `WorkTable`s end to end), the `TotalCounter` "0", `Tray1`-`5` (cream) along the front edge, the open boxes `BoxA`, `BoxB`, `BoxC` on the floor, and a `Rug` with an ochre field and kraft border | centre, (0, 0, -2.1) |
| `Piers` | `PierLeft` and `PierRight`, with floor 4's pilaster, trim and arch-stone overrides | either end of the packing table, (0, 0, -2.1) |
| `FormsTable` | a `WorkTable` turned 90°, `Form1`-`12` (paper stacks) in two rows, the ochre `FormsLamp` and the `Photocopier` under the banner | left wall, (-5.9, 0, -2.7) |
| `ItemsTable` | a `WorkTable` turned 90°, `Item1`-`10` (parcel tokens, empty labels) in two rows, a `StorageShelf` at x 5.00 (mirroring the copier) with cream `Folder1`-`3`, and `PlanterBackRight` | right wall, (5.9, 0, -2.7) |
| `Planters` | `PlanterFrontLeft`, `PlanterFrontRight`, and `PlanterMidRight` on the right wall at (6.2, 0, 1.75) | front corners and the right wall |
| `Obstacle` | the `Trolley`, turned 98°, its `office_trolley_load` hidden, leaving a 0.49 m lane to the wall pilaster | north of the lift, (-5.4, 0, -0.55) |
| `FloorMarkings` | `Arrow1`-`5`, ochre, round the trolley's east end to the forms table | left half |

Every group is at scale 1; the prop models carry their own 1.5 (planters, piers, the parcel tokens and the photocopier stay at 1). `paint_ochre` (arrows) and `cloth_ochre` (lamp shade) are floor-owned sub-resources at #d5b75f. The rug field uses a darker floor-owned `cloth_ochre_rug` (0.52, 0.47, 0.23), tuned so the sunlit rug renders the same gold as the arrows and shade; its border, the trays (surface 0) and the folder covers (surfaces 0 and 3, back and front) use floor-owned `kraft_body` and `paper_warm` sub-resources that copy the GLBs' own values, because no shared `.tres` exists for them. Floor 5 needs no new `.tres`. The box letters sit on each box's front flap, tilted to its slope, because the flap hides the label panel from the preview camera. The photocopier replaces the left storage shelf, so the spec's left `Folder1`-`3` are not placed. `features/world/tests/unit/objects/test_floor_05_props.gd` checks the counts (twelve form stacks, five trays, three open boxes, ten items, one counter, no closed boxes, and the decor), every piece's spot and the turned pieces' facing, the counter "0", the box letters and the empty item labels, the pier materials, the ochre, rug, tray and folder overrides, the 31 `interactive_objects` in the spec's exact order, that the trolley's load is hidden, that the trolley leaves a 0.3-0.6 m lane to the wall pilaster and a wide walkway to box A, and that every collision box stays inside the usable floor, clears the lift landing and overlaps no other. Like the others, CI does not run it:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_05_props.gd
```

Floor 6 (`Props` in `floor_06_invoice_corner.tscn`, spec `docs/design/rooms/floor_06_invoice_corner.md`):

| Group | Contents | Where |
| --- | --- | --- |
| `InvoiceBoard` | the navy-faced `Board` "INVOICE" (Editable Children), walnut `SideTableLeft` and `SideTableRight` with `InvoicesIn` and `InvoicesOut` | centre back, (0, 0, -3.85) |
| `CheckingDesk` | walnut `DeskLeft` and `DeskRight` as one desk, the `TotalCounter` "0" on the ledge (its `Text` enlarged to font_size 76, brightened and given a light outline so the digit reads from the camera), `FeeToken1`-`3` (blank) on the left work top, the navy `BaseTile` (a `number_token` at scale 2.0, blank) on the right, a cream `DeskFolder`, and the slate `ClerkChair` behind `DeskRight` | centre, (0, 0, -1.3) |
| `InvoiceFiles` | navy `CabinetLeft` and `CabinetRight` with `CabinetPapers` and a cream `CabinetFolder` | back left, (-5.0, 0, -4.55) |
| `ClientCorner` | slate `Rug` turned 90°, charcoal `ChairBack` and `ChairFront` facing -X, a walnut `SideTable` with `SidePapers`, the slate `FloorLamp`, and a `Shelf` (world x 4.60, centred on the rug) with cream `ShelfFolder1`-`2` and `ShelfPapers` | right, (4.4, 0, -2.1) |
| `Planters` | `PlanterLift` (z -0.55, clear of arrow 1), `PlanterFrontLeft`, `PlanterFrontRight`, and the slate `FrontLamp` (a `floor_lamp` at (5.20, 0, 3.90), set apart from the planter) | lift's north side and front corners, scale 1 (the lamp 1.5) |
| `ClientQueue` | a charcoal `QueueRug` (scale 1, unturned), charcoal `QueueChairLeft` and `QueueChairRight` turned 180° to face TOTAL at x ±0.76 (the spec's ±0.55 put their boxes 0.12 m into the table), a walnut `QueueTable` with `QueuePapers`; not interactive. Clears the direct lift-to-desk route (z 0 to 1) by 0.39 m | front centre, (0, 0, 2.2) |
| `Obstacle` | `EmergencyLight1`-`3` (OBS-04), each with a steady floor-owned `Glow` (`OmniLight3D` colour #f5a53c, energy 3.0 so the amber pool shows on the arrows at dusk, range 4.0, not in `Flicker`), and amber `RouteArrow1`-`6` north from the lift then east into the clerk's aisle | left wall and back left, scale 1 |

Every group is at scale 1; the models carry their own 1.5 (the base tile 2.0; planters, lights and arrows 1). The existing `Flicker` (Lamp00 and the shell's picture light) and `decor_arched_lights` serve as ENV-04. All finishes are floor-owned `StandardMaterial3D` sub-resources: `wood_walnut` #6b4630 (`office_desk_body` 0, `office_desk_counter` 0, side-table surface 0), `kraft_walnut` #7a5638 (`office_desk_body` 3, `office_desk_counter` 2, `office_desk_drawer_1`-`3` 0), `board_navy` #2c3a4e (`display_board_face` 0, base tile surface 0), `paint_navy` #3f4f66 and `paint_navy_dark` #2f3b4d (cabinet body 2 and 3, each drawer 0 and 2), `cloth_slate` (0.31, 0.46, 0.61), tuned by render to hue 213-216° and saturation 0.34-0.39 on the client rug (#647c95 rendered grey, (0.25, 0.45, 0.64) royal, (0.37, 0.47, 0.60) grey-lavender) (chair seat 2, rug 0, both lamp shades 2), `cloth_charcoal` #4c535c (visitor chair 3, queue rug 0), `arrow_amber` #e0b04a (arrow 0) and `paper_warm` (folder covers 0 and 3). `features/world/tests/unit/objects/test_floor_06_props.gd` checks the counts, every piece's spot and the turned pieces' facing, the board, counter and token labels, the TOTAL digit's size (about 70% of the screen) and light outline, the finishes (and that no overridden instance still shows a replaced stock material on any sub-mesh), the three glows and that `Flicker` animates nothing under `Props`, the six `interactive_objects` (the queue chairs are not interactive), the glows' amber colour, and that every collision box stays inside the usable floor, clears the lift landing and the direct lift-to-desk route (x -5.2 to 2.19, z 0 to 1) and overlaps no other. Like the others, CI does not run it:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_06_props.gd
```

Floor 7 (`Props` in `floor_07_stock_reconciliation.tscn`, spec `docs/design/rooms/floor_07_stock_reconciliation.md`):

| Group | Contents | Where |
| --- | --- | --- |
| `RunningTotal` | the `DisplayBoard` "RUNNING" over "TOTAL" (Editable Children), a `FloorLamp` and a kraft `FileFolder` at the board's foot | back left, (-5.00, 0, -4.50) |
| `RecordsTable` | a `WorkTable` turned 90° with `StockCard1`-`10` (scale 1, laid flat, two columns of five, empty `Text`) and `NumberToken1`-`3` ("5", "2", "3") | beside the lift, (-4.70, 0, -0.80) |
| `Obstacle` | the `Cart` (an `office_cart`, `office_cart_load` hidden) with a `Toolbox` (scale 1) on its upper deck; the group is turned 8° and narrows the wall aisle to about 0.52 m | (-5.85, 0, -1.30) |
| `ReconTable` | `TableLeft` and `TableRight` end to end; the `TotalCounter` "0" with green digits (`modulate` #8fd175) and a flat `Caption` "TOTAL"; `DeliveryTray1` and `DeliveryTray2` with flat `Tray1Label` "D1" and `Tray2Label` "D2" (`pixel_size` 0.0026, `outline_size` 14); `BaseBin` "B" (`bin_sky`), `CopiesBin` "C" (`bin_plum`), `UsedBin` "U" (`bin_terracotta`), `StockBin` "S" (`bin_brass`) and `ExtraBin` "E" (`bin_stone`), each with a flat ink `Caption`; a sage `Rug` in front | centre, (0, 0, -2.10) |
| `Planters` | `PlanterBackLeft` and `PlanterBackRight` at the back pilasters, `PlanterFrontLeft` and `PlanterFrontRight` in the front corners, scale 1 | (±3.10, 0, -4.55), (±6.20, 0, 3.85) |
| `StockStore` | an `OpenRack` with `RackFolder1` and `RackFolder2` on shelf 2 | back right, (4.90, 0, -4.65) |
| `RecordCabinet` | a sage `FilingCabinet` (-90°) and a `FloorLamp` | right wall, (6.25, 0, -2.10) |
| `ArrivalCorner` | a `FloorLamp` | front left, (-6.25, 0, 2.95) |

Every group is at scale 1; the models carry their own 1.5 (stock cards, planters and the toolbox 1). All three lamp shades use a floor-owned `paper_warm` override. C3 counts boxes, so the floor has no box decor. The root's `FloorObjectConfig.interactive_objects` lists the 22 puzzle props.

Floor 8 (`Props` in `floor_08_accounts_checkpoint.tscn`, spec `docs/design/rooms/floor_08_accounts_checkpoint.md`):

| Group | Contents | Where |
| --- | --- | --- |
| `Checkpoint` | the counter, `Desk1`-`Desk4` wall to wall with the ledges toward the public side; the `WorkOrder` (a `job_card` at scale 2.0 leaning back 40° at y 1.348, `Title` "WORK ORDER" at 28 and `Text` "COPIES" over "3" at 56, both with an 8 ink outline) on the ledge on the centre line; `GateCabinetWest` (90°) and `GateCabinetEast` (-90°) close the counter line, leaving the west gap (blocked) and the east side entrance (1.31 m) | across the room, (0, 0, -0.70) |
| `Obstacle` | the `Cart` (an `office_cart` turned 12°, `office_cart_load` hidden) in the west gap beside the lift, leaving lanes of about 0.2 m | (-5.10, 0, -0.65) |
| `Station` | `StationDeskLeft` and `StationDeskRight` turned 180°, the `CopyDial` "0" on the back ledge (`Text` `pixel_size` 0.0035, with a flat floor-owned `Caption` "COPIES"), `Tray1`-`Tray4` with flat `Tray1Label`-`Tray4Label` "1"-"4", and `Page1`-`Page12` (scale 1), six at each end | centre, (0, 0, -2.65) |
| `InvoiceDisplay` | the `InvoiceBoard` "INVOICE" (Editable Children) | centre back, (0, 0, -3.85) |
| `Planters` | `PlanterBackLeft` and `PlanterBackRight` at the back pilasters, `PlanterFrontLeft` and `PlanterFrontRight` in the front corners, scale 1 | (±3.10, 0, -4.55), (±6.15, 0, 3.90) |
| `RecordsWest`, `RecordsEast` | a `Shelf`, a `Cabinet` and a kraft `Folder` each (west on shelf 2, east on shelf 3) | back corners, (±4.85, 0, -4.65) |
| `Arrival` | a `FloorLamp` with a `cloth_red` shade | lift corner, (-6.20, 0, 3.00) |
| `Waiting` | a sage `Rug`, `ChairLeft` and `ChairRight` (`cloth_red` seats) turned 180° to face the counter, a `SideTable` with a `Folder`, and a `paper_warm` `FloorLamp`; not interactive | centre front, (0, 0, 1.60) |

Every group is at scale 1; the models carry their own 1.5 (the work order 2.0; page stacks and planters 1). The root's `FloorObjectConfig.interactive_objects` lists the 19 puzzle props. `features/world/tests/unit/objects/test_floor_08_props.gd` checks the counts (no cardboard boxes, the cart load hidden), every spot and facing, the labels and the dial's digit size, the finishes, the cart in the west gap with both lanes under 0.4 m, that nothing blocks the side entrance, and that no collision box leaves the room, overlaps another or meets a pilaster foot or heater cover. Run it by hand after changing floor 8's `Props`:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_08_props.gd
```

Floor 9 (`Props` in `floor_09_badge_gate.tscn`, spec `docs/design/rooms/floor_09_badge_gate.md`):

| Group | Contents | Where |
| --- | --- | --- |
| `GateLine` | the `Gate` (a `gate_section`) on the centre line with its `GateEnd` post, leaving a 1.46 m lane; `BarrierL1`-`L3` and `BarrierR1`-`R3` (`barrier_panel`, scale 1) close the line to both walls, so the gate is the only way through | across the room, (0, 0, -1.50) |
| `BadgeCheck` | a walnut `BadgeTable` with `BadgeToken0`-`2` ("0", "1", "2", each with a flat cream floor-owned `Caption`), the `BadgeReader` at the lane mouth, and a `Planter` | in front of the left barrier, (-2.45, 0, -0.75) |
| `GuardDesk` | the guard's `Desk`, the `GateIndicator` (a `numeric_counter` "0" with a flat `Caption` "GATE", `pixel_size` 0.0026) on the ledge beside the lane, `Papers` and a `Chair` | behind the right barrier, (2.05, 0, -2.50) |
| `SecureSide` | the `SecurityDoor` in the back wall under the banner, a `DoorPlanter`, `LampLeft` and `LampRight` framing the video wall, and steel `Cabinet1`-`2` (-90°) | back wall |
| `Waiting` | a slate `Rug` (scale 1.0, 1.5, 1.5, sized to the group), `Chair1` and `Chair2` (-90°, accent seats), a `SideTable`, a `LowTable` (90°) with `Papers`, and a `Lamp`; not interactive | front right, (5.40, 0, 2.60) |
| `Arrival` | a `Planter` (scale 1.25) in front of the left front window | (-6.35, 0, 3.25) |
| `Obstacle` | `RouteArrow1`-`6` (emissive `arrow_amber_lit`) from the lift east along z 0.90, then north into the lane; `EmergencyLight1` on the `Left00` pilaster with its steady amber `Glow` | arrival hall |

The floor also switches off `LightingNight/Lamps/Lamp03` (`visible = false`, on its own instance only): that is the "corridor light is out". Every group is at scale 1. Most props are placed at the kit scale 1.5 (the `Rug` at 1.0, 1.5, 1.5); the planters, route arrows, emergency light, barrier panels and security door are placed at scale 1, except `Arrival/Planter` at 1.25. The root's `FloorObjectConfig.interactive_objects` lists the gate, the three badges, the reader and the GATE indicator. `features/world/tests/unit/objects/test_floor_09_props.gd` checks the counts (three badges, one reader, one indicator, six barrier panels, six arrows), the labels, the puzzle and obstacle positions, Lamp03 off, the arrows' direction and lit fill, the glow, that the barrier and door keep their baked theme trim, that the gate line has no gap when shut and only the lane when open, and that no collision box leaves the room, stands on the lift landing, clips a pilaster foot or overlaps another. Run it by hand after changing floor 9's `Props`:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_09_props.gd
```

Floor 10 (`Props` in `floor_10_two_lane_entry.tscn`, spec `docs/design/rooms/floor_10_two_lane_entry.md`):

| Group | Contents | Where |
| --- | --- | --- |
| `Checkpoint` | two matching walk-through scanners on the line z -2.00, `ScannerGate1` (cream trim) and `ScannerGate2` (navy trim), each a 1.45 m lane, shut, with `no_red` lights (#d0564b) and the lane count "0" on the tilted sign; `LaneWord` is above it, "IF" on `ScannerGate1` and "ELSE" on `ScannerGate2`; `BarrierL1`-`L2` and `BarrierR1`-`R2` out to the walls and `BarrierCentre` (scale 0.75) between the gates, eight barrier panels with the rails and the `Divider`; `RailLeft` and `RailRight` (90°); `Runner1` and `Runner2` with reversed colours; the `BadgeTable` with `BadgeToken0`-`2`, and the `BadgeReader`. The flat labels `LaneNumber1`-`2` and `BadgeCaption0`-`2` are floor-owned `Label3D` nodes in the group | centre, x -6.75 to 6.75, z -2.6 to 0.7 |
| `Obstacle` | the `FloorSpill` (90°) across the direct path from the lift to lane 1, and the `WetFloorSign` in front of it; lane 1 stays reachable beside the badge table | (-2.40, 0, 0.30) and (-2.40, 0, 1.40) |
| `SecureSide` | the `Divider` (90°, scale 1.2 along its length, z -3.55) between the two halves; the `SecurityDoor`, steel `Cabinet1`-`2` (90°) and `PlanterLeft` behind lane 1; `PlanterRight` and the guard's `Desk`, `DeskPapers` and `DeskChair` behind lane 2 | back of the room |
| `Waiting` | a slate `Rug` (scale 1.2, 1.5, 1.5), `Chair1`-`3` (-90°, amber seats), a `LowTable` (90°) with `Papers`, a `Lamp` and a `Planter`; not interactive | front right, around (5.35, 0, 1.60) |
| `Arrival` | a `Lamp`, a `SideTable` with `Papers` and a `Planter`; not interactive | left wall, both sides of the lift |

Every group is at the origin with scale 1, so child positions are world positions. Most props are placed at the kit scale 1.5; the scanner gates, barrier panels, door and planters are at 1, and the runners and `BarrierCentre` at 0.75. The root's `FloorObjectConfig.interactive_objects` lists both gates (each carries its own lane count), the three badges and the reader. `features/world/tests/unit/objects/test_floor_10_props.gd` checks the counts, the transforms of the checkpoint, obstacle and divider, the labels, the lane finishes, the gate line, that both lanes can be reached from the lift, and that no collision box leaves the room, stands on the lift landing, clips a pilaster foot or overlaps another. It also checks that both ends of the `Divider` leave less than the player's width, and that the floor's `OperationsManager` (at the floor root, set up as on floor 1) has `collide_with_world` on. It checks that a shut arm's box reaches the floor, so the player cannot pass under it. Run it by hand after changing floor 10's `Props`:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_10_props.gd
```

### Blender source and export

| What | Where |
| --- | --- |
| Shared library | `features/world/assets/environments/office/source/office_modular_library.blend` |
| `Shared_<Name>` collection | exports to `modules/<name>.glb` |
| `Decor_<Name>` collection | exports to `modules/decor/decor_<name>.glb` |
| `Shared_WindowBackdrop` collection | background art: exports to `features/world/assets/environments/backgrounds/window_backdrop_model.glb` |
| Removed | the original 30-floor `office_floor_shells.blend`, because it duplicated the same room 30 times |

Edit and save the shared module collections in `office_modular_library.blend`, then export the modules (commands at the end of this guide).

The library's images (`office_paper_grain`, `office_corrugated`, `office_floor_tile`, `office_security_screens`) use relative paths to `features/world/assets/environments/office/textures/`.

### Elevator and wall decor

| Piece | What it is |
| --- | --- |
| Elevator module | the elevator, its lit car (red carpet behind glass doors), and the shaft |
| Wall above the elevator doorway | part of each wall variant (`LeftElevatorBay` pieces) |
| `ElevatorFloorNumber` | an amber `Label3D` above the doors, added by the room shell scenes; each floor sets its number |

### Lift ride modules

The level map's lift ride (`docs/ux/level_map.md`, "Lift ride") instances `elevator.glb` unchanged plus these two modules. They are not placed in floor shells.

| Module | Source collection | GLB |
| --- | --- | --- |
| Lift car interior | `Shared_LiftCarInterior` | `modules/lift_car_interior.glb` |
| Lift shaft landing | `Shared_LiftShaftLanding` | `modules/lift_shaft_landing.glb` |

| Rule | |
| --- | --- |
| Placement | both are modelled in `elevator.glb`'s coordinates (car centred at x -7.695, z 0.9; doors at x -7.0), so they drop in at the origin with no offset |
| Materials | reused existing materials only, kept inside the `.glb` like the elevator's: `Office_Elevator*` (`Frame`, `Brass`, `Indicator`, `Amber`, `Door`, `Shaft`), plus `Office_FloorTileLight`, `Office_Walls`, `Office_Trim` and `Office_UpperWalls` for the landing corridor. Their textures are embedded, so the corridor uses the Blender colours, not the room `.tres` files |
| Edges | every piece keeps the "Soft structural edges" bevel (width 0.03 or 0.3 × its thinnest side, 3 segments) |
| No text | the indicator number and the landing number are `Label3D`s added in Godot |

`lift_car_interior.glb` (Godot axes, sizes x × y × z in metres):

| Node | Size | Godot role |
| --- | --- | --- |
| `Header` | 0.06 × 0.30 × 1.60 at (-7.22, 2.22, 0.90) | static; the inside face over the doors, in front of the lintel, covering the top 8 cm of the leaves |
| `Header_IndicatorWindow` | 0.012 × 0.20 × 0.36 at (-7.256, 2.22, 0.90) | static; the floor number `Label3D` goes 1 cm in front of it (x about -7.272) |
| `Header_ArrowPlate` | 0.012 × 0.20 × 0.14 at (-7.256, 2.22, 0.59) | static dark backing (`Office_ElevatorIndicator`), so the lit amber arrows stand out |
| `Header_ArrowUp`, `Header_ArrowDown` | 0.08 wide × 0.06 tall triangles at y 2.265 and 2.175 | material swaps on and off (`Office_ElevatorAmber` when lit) |
| `ButtonPanel` | 0.24 × 0.60 × 0.04 at (-7.32, 1.20, 1.64) | static; on the right-hand side wall next to the doors |
| `ButtonPanel_Button01`-`30` (no `25`), `ButtonPanel_ButtonG`, `ButtonPanel_ButtonB1` | radius 0.018, 3 columns × 11 rows, 0.07 × 0.05 apart, bottom-up and left to right as seen from inside: B1, G, 1-24, 26-30 (Floor 25 is B1) | floors `Office_ElevatorIndicator`, G and B1 `Office_ElevatorAmber`. Named by their text: `lift_ride.gd` adds each number as a `Label3D` (`ButtonText<text>`, cream on dark, ink on amber) and lights the target floor's button with the lit-arrow material from the cut-in until arrival |
| `ButtonPanel_Upper` | 0.24 × 0.22 × 0.03 at (-7.32, 1.64, 1.645), above the floor buttons | static brass plate with `ButtonPanel_SpeakerSlot00`-`03` (grille), `ButtonPanel_ButtonAlarm` (amber) and `ButtonPanel_KeySwitch` with `ButtonPanel_KeySlot` |
| `ButtonPanel_Lower` | 0.24 × 0.20 × 0.03 at (-7.32, 0.77, 1.645), below the floor buttons | static brass plate with `ButtonPanel_ButtonDoorOpen` / `ButtonPanel_ButtonDoorClose` and their amber `ButtonPanel_Glyph*` triangles (◀▶, ▶◀) |
| `Handrail_Left`, `Handrail_Right` | radius 0.019 brass bars at y 0.95, 5.5 cm off each side wall, on `Handrail_*Bracket00`-`01` | static; same height as the elevator's back `Elevator_CarRail`; the right one stops before the button panel |
| `Wall_PanelLeftLower`, `Wall_PanelRight*` | 1 cm raised panels (`Office_ElevatorDoor`), upper y 1.10-2.22 (right wall only) and lower y 0.26-0.82 | static |
| `Window_WallBelow`, `Window_WallAbove`, `Window_WallBack`, `Window_WallFront` | the left car wall rebuilt around a 0.85 × 1.02 opening (x -8.10 to -7.25, y 1.08-2.10), `Office_ElevatorCar` | static; replace `elevator.glb`'s `Elevator_CarSide01`, which `lift_ride.gd` hides |
| `Window_FrameTop`, `Window_FrameBack`, `Window_FrameFront`, `Window_Mullion`, `Window_Sill`, `Window_Glass` | 4 cm dark frame, centre mullion, brass sill, `Office_ElevatorGlass` pane | static; the city behind is the `OutsideView` quad and `lift_outside_view.gdshader`, not part of the model |
| `Wall_KickPlateLeft`, `Wall_KickPlateRight` | 1.11 × 0.15 brass plates at the foot of each side wall | static |
| `Wall_CapacityPlate`, `Wall_CapacityPlateInset` | 0.16 × 0.10 brass plate on the right wall at (-7.58, 1.62) | static; its "8 PERSONS / 630 KG" text is the `CapacityText` `Label3D` in `lift_ride.tscn` |
| `Ceiling_CameraBase`, `Ceiling_CameraDome` | radius 0.05 base and 0.04 dome in the front-left ceiling corner | static |

There are no `PocketCover` meshes: from the ride camera, fully open leaves end up entirely behind the jambs and car walls.

`lift_shaft_landing.glb` is one storey: 2.10 wide (z -0.15 to 1.95) and 3.0 tall (y 0 to 3.0). The shaft wall is 0.10 deep (x -6.70 to -6.60); a shallow corridor stub runs 1.0 m behind it (x -6.60 to -5.60, z -0.44 to 2.24) so the open doors show a floor. Its landing floor is at y 0, so a band at y 0 lines up with an arrived car; two instances 3.0 m apart leapfrog during travel.

| Node | Size | Godot role |
| --- | --- | --- |
| `Landing_Wall` | 0.04 × 2.75 × 2.10, with a doorway 1.59 wide × 2.15 tall (z 0.105 to 1.695, y 0 to 2.15) | slides with the band |
| `Landing_SlabEdge` | 0.10 × 0.25 × 2.10, at the top of the storey | slides with the band |
| `Landing_Sill` | 0.08 × 0.03 × 1.60 | slides with the band |
| `Landing_DoorBackLeft`, `Landing_DoorBackRight` | 0.04 × 2.15 × 0.79 each, at z 0.50 and 1.30 | slide open with the car leaves on arrival (or hide), or the landing still looks shut |
| `Landing_DoorTrack` | 0.06 × 0.07 × 1.80 | slides with the band |
| `Landing_NumberPlate` | 0.04 × 0.30 × 0.44 at y 2.50 | blank; the floor number `Label3D` goes in front of it |
| `Landing_CorridorFloor` | 1.00 × 0.04 × 2.60, top at y 0 (`Office_FloorTileLight`) | slides with the band |
| `Landing_CorridorBackWall` | 0.04 × 2.75 × 2.60 at x -5.62 (`Office_Walls`) | slides with the band |
| `Landing_CorridorSideLeft`, `Landing_CorridorSideRight` | 1.00 × 2.75 × 0.04 each, at z -0.42 and 2.22 (`Office_Walls`) | slide with the band |
| `Landing_CorridorBaseboard` | 0.02 × 0.10 × 2.60 on the back wall (`Office_Trim`) | slides with the band |
| `Landing_CorridorCeiling` | 1.00 × 0.04 × 2.68 at y 2.77 (`Office_UpperWalls`) | slides with the band |

The `elevator.glb` door leaves are solid boxes with the glass on their outside face, so the band cannot be seen through closed doors from inside the car.

Wall decor follows the Between Lines demo's back-wall layout. Sign text is a `Label3D` in the room shell scenes, not part of the mesh; each floor sets its own text.

| Decor module | Looks like |
| --- | --- |
| `decor_company_sign` | navy "BYTEWORKS INC." board high on the back wall |
| `decor_floor_board` | green board showing "FLOOR n · NAME" and the floor's concept |
| `decor_dept_banner` | chapter banner under the clock |
| `decor_wall_clock` | dark-rim, cream-face clock |
| `decor_emblem_<chapter>` | a flush painted roundel in the floor's accent color with a cream chapter icon, right of the board (under the back-left windows on security floors) |

Every floor uses the demo checker floor (`floor`), colored by its theme. Each chapter is told apart by its emblem:

| Chapter | Emblem |
| --- | --- |
| Lobby & Admin (1-8) | clipboard (`decor_emblem_lobby`) |
| Security & Access (9-13) | keyhole (`decor_emblem_security`) |
| Copy & Mail (14-17) | envelope (`decor_emblem_mailroom`) |
| Records & Dispatch (18-24) | folder (`decor_emblem_records`) |
| B1 Core Systems (25) | chip (`decor_emblem_core_systems`) |
| Reusable Procedures (26-27) | gear (`decor_emblem_procedures`) |
| Structured Records (28-30) | table (`decor_emblem_structured_records`) |

### Room styles and their decor

Each group of floors has its own room style, built from the reference photos: arched windows (office and process floors), a concrete loft (workroom, mail, records, dispatch and archive floors), a glass lounge (lobby floors and Floor 29), a control room (security) and a data center (B1). The arched, loft and lounge rooms share one classic structure (wood wainscot, chair rail, crown, pilasters, dark upper wall; the source collections `Shared_WallsStandard` and `Shared_WindowsStandard` stay in the .blend as the base, but are no longer exported) and add their own windows and details. Decor sits on the walls and along the wall tops only: nothing stands on the walkable floor, and nothing crosses the room overhead, so the high camera always sees the floor.

| Decor module | Room shell node | Looks like |
| --- | --- | --- |
| `decor_security_video_wall` | `ControlRoom/VideoWall` | 5.5 × 3 m gently curved 4 × 3 screen wall between the two centre back pilasters, under the crown, with a soft cyan LED strip under it (`Decor_SecurityLed`) |
| `decor_security_wall_panels` | `ControlRoom/WallPanels` | navy padded acoustic panels on the solid side-wall stretches (1.12-3.92 m), clear of windows, pilasters and the elevator; no LED edges, so the walls stay calm |
| `decor_security_wainscot` | `ControlRoom/Wainscot` | a grey card band (`Decor_SecurityWainscot`, 0.10-0.86 m) under a 12 cm wayfinding stripe in `Office_ThemeTrim` (0.86-0.98 m), round the back and side walls; broken at the elevator and the tall right-hand windows. The stripe takes each floor's theme trim color, so floors 9-13 each show their own color |
| `decor_security_cameras` | `ControlRoom/Cameras` | 6 cardboard CCTV cameras at about 5 m (back corners, the two back pilasters beside the video wall, and the two front side-wall corners). Each is a fixed `SecurityCameras_<Name>_Mount` (wall plate and arm) and a `SecurityCameras_<Name>_Pan` head (off-white body `Decor_CameraBody`, sun hood, theme-trim band, dark lens) that pivots on a vertical axis at the arm's end and faces the room centre at rest, with a red `SecurityCameras_<Name>_Led` (`Decor_CameraLed`, glow strength 1.2 so it stays red) on top. The room shell's `CameraSweep` `AnimationPlayer` (`sweep`, 8 s loop, autoplay) turns every head ±25° with a 1 s pause at each end, each camera at a different point in the sweep, and blinks each light on for 0.4 s every second, out of step with the others. Change the timing there; re-exporting the cameras keeps the node names the tracks use |
| `decor_security_site_plan` | `ControlRoom/SitePlan` | a cork pinboard (`Decor_Cork`) right of the video wall, where the back acoustic panel used to be, in a rounded aluminum frame (`Decor_TrayMetal`) with theme-trim corner caps. On it: a slightly tilted paper floor plan (`Decor_PlanPaper`) with a curled corner, dark wall lines and a red hatched restricted zone; green and red push pins; red string from the incident pins to a taped suspect photo and a yellow sticky note; and a clipboard checklist with three ticks. Above it, a rounded navy plaque with corner bolts whose `PlaqueText` Label3D reads AUTHORIZED PERSONNEL ONLY. The bevels stay live modifiers in Blender |
| `decor_security_downlights`, `decor_security_cable_trays`, `decor_security_task_lights` | `ControlRoom/Downlights`, `ControlRoom/CableTrays`, `ControlRoom/TaskLights` | 20 downlights on the bulkhead face along the wall tops; cable trays with dark navy (`Decor_CableNavy`) and black cables at about 7.7 m; 5 flush wall lights at about 6.2 m (a 0.6 m dark housing on the side wall with a glow strip on its front-bottom edge and underside), kept about 0.3 m clear of corners, columns and windows |
| `decor_security_board`, `decor_security_company_sign` | `Decor/FloorBoard`, `Decor/CompanySign` | a board frame with steel corner brackets, wall rails and soft cyan LED edges; a name sign with end mounts and a soft cyan LED underline. Glowing accents in the security room stay on these two and the video wall only, all in `Decor_SecurityLed`. B1 keeps its own `Decor_StatusLight`; both are now the same soft cyan, so change them separately |
| `decor_security_slot_diffuser` | `ControlRoom/SlotDiffusers` | four slim slot diffusers in the bulkhead face (two on the back wall, one on each side) with pale two-segment ribbons |
| `decor_b1_server_racks` | `DataCenter/ServerRacks` | 13 shallow server-rack fronts against the side walls (2.4 m tall, 0.4 m deep) with soft cyan status lights, 3 amber beacons, cable drops and 2 blank sign plates |
| `decor_b1_cable_trays` | `DataCenter/CableTrays` | open cable trays with muted steel-blue cables (`Decor_CableBlue`, kept dark so they read as card, not neon) along the left, right and back wall tops (about 4.4 m) |
| `decor_b1_duct`, `decor_b1_conduits`, `decor_b1_cable_ladders`, `decor_b1_bulkhead_lights` | `DataCenter/Duct`, `DataCenter/Conduits`, `DataCenter/CableLadders`, `DataCenter/BulkheadLights` | a galvanised supply duct with grilles along the back and right wall tops (8.3-8.8 m); three conduits (one in the theme trim color) with junction boxes and cyan lights; a cable ladder on the left wall; 7 caged bulkhead lamps on the columns and left wall |
| `decor_b1_board`, `decor_b1_company_sign` | `Decor/FloorBoard`, `Decor/CompanySign` | a rack-style board bezel with vents, bolts, a cyan status strip and amber hazard corners; a name sign bezel with metal ears and status dots |
| `decor_b1_duct_streamers` | `DataCenter/DuctStreamers` | pale ribbons on the duct's back and right supply grilles, each in three jointed segments |
| `walls_arched`, `windows_arched` | `Walls`, `Windows` | classic walls with round-top arched windows: stone surrounds, a keystone in the theme trim color, fan muntins and stone sills. The side walls go narrow, wide, narrow; the back windows sit in the outer bays above the crown. A stone-banded cornice runs round at 7.45-7.75 m. |
| `decor_arched_lights` | `Arched/Lights` | brass wall sconces with glowing shades on the pilasters (double ones either side of the board) and a brass picture light over the board |
| `decor_arched_board`, `decor_arched_company_sign` | `Decor/FloorBoard`, `Decor/CompanySign` | a moulded wood board frame with brass trim and stone corner rosettes; a brass name plaque with round end caps |
| `decor_arched_wainscot_panels`, `decor_arched_heater_covers`, `decor_arched_corbels`, `decor_arched_brass_bands` | `Arched/WainscotPanels`, `Arched/HeaterCovers`, `Arched/Corbels`, `Arched/BrassBands` | raised moulding panels on the wainscot; 5 wall-hung wood heater cabinets with brass grilles under the side windows (up to 0.9 m, 0.28 m deep); stone corbels under the cornice; brass bands on the pilasters |
| `decor_arched_wall_vent`, `decor_arched_curtains` | `Arched/WallVent`, `Arched/Curtains` | two round-top brass wall vents high on the back wall (x ±2 m) with ribbons in the theme trim color; sheer curtains (three strips on a brass rod, `Decor_CurtainSheer`, cream at 45% opacity) beside the front side windows that open |
| `walls_loft`, `windows_loft` | `Walls`, `Windows` | board-formed concrete walls made from geometry (board strips in the floor's wall color with dark edges in `Office_LoftTie`, a dark `*_BoardJoints` backing behind the joints, tie-hole dots), a concrete plinth, a steel I-beam ledger at 4.1-4.42 m, steel H-columns, concrete lifts above and a steel top band. Heavy steel factory windows with concrete sills and bolted lintels (a single row of large flat bolts); the glazing bars are 40 x 60 mm and the panes about 0.65 m, the same proportions as the arched windows, so they read as card rather than fine steel; top-pivot hopper panes that blow open in the wind (closed at rest). |
| `decor_loft_lights` | `Loft/Lights` | six enamel dome pendants (shades in the theme trim color) hanging on 30 mm rods from chunky steel arms (36 mm flanges, matching the security task-light arms) that reach about 1.4 m out from the walls and columns, so from the game camera they sit against the walls. Each pendant's rod, shade and glow hang under a `LoftLights_<Pendant>_Swing` pivot at the arm tip (7.67 m) so they can swing |
| `decor_loft_pipes`, `decor_loft_duct` | `Loft/Pipes`, `Loft/Duct` | a supply pipe in the theme trim color and a galvanised return along the back and right wall tops, with a drop pipe and valve wheel; a big round duct along the left wall top |
| `decor_loft_duct_streamers` | `Loft/DuctStreamers` | short ribbons in the theme trim color on two diffusers of the left-wall duct, each in three jointed segments |
| `decor_loft_board`, `decor_loft_company_sign` | `Decor/FloorBoard`, `Decor/CompanySign` | a steel board frame with corner gussets and bolts; a bolted name sign |
| `walls_lounge`, `windows_lounge` | `Walls`, `Windows` | classic walls (wood wainscot, rail, crown, pilasters) and framed back and left windows (the left rear window moved forward to clear the living wall), and a big framed glass wall on the right: wood sill on the wainscot line, four large panes, a band of 12 small panes over a transom, a thick wood head beam and end pilasters |
| `decor_lounge_planters` | `Lounge/Planters` | 18 loose plant groups in white, terracotta and dark pots of different sizes, in uneven clusters along the walls: a 3.3 m fiddle-leaf fig and a 2.6 m palm in corners, a bird-of-paradise, snake plants, bushes and trailing plants |
| `decor_lounge_living_wall` | `Lounge/LivingWall` | one plant wall on the left wall's back corner with an uneven top edge, plants spilling over it and trailing below |
| `decor_lounge_ring_lights` | `Lounge/RingLights` | brass sconces on the pilasters and a warm cove light under the glass wall's head beam (the module keeps its first name so the Godot link stays) |
| `decor_lounge_wainscot_panels`, `decor_lounge_picture_rail`, `decor_lounge_beam_ends` | `Lounge/WainscotPanels`, `Lounge/PictureRail`, `Lounge/BeamEnds` | wainscot panels with a brass bead (not behind the living wall or glass wall); a wood-and-brass picture rail at about 3.75 m on the back and left walls; 10 timber beam ends with brass straps along the wall tops |
| `decor_lounge_wall_vent`, `decor_lounge_curtains` | `Lounge/WallVent`, `Lounge/Curtains` | two louvred brass wall vents high on the back wall (x ±2 m) with ribbons in the theme trim color; a sheer curtain beside the left rear window, and a tall sheer drape on a brass ceiling track along the whole glass wall, stacked 0.7 m wide at the end with the opening top pane so the glass stays clear. The drape stops at the sill (2.25 m for the strip above the tall plant) so it clears the plants when it billows |

| Detail | Rule |
| --- | --- |
| Video wall picture | `features/world/assets/environments/office/textures/office_security_screens.png`, a cardboard cut-out night city map. Its source is the `Source_SecurityScreenArt` collection in `office_modular_library.blend` (outside `OfficeModularLibrary`, so it is never exported; excluded from the view layer). To change it, edit that collection and re-render with an orthographic camera at (60, 0, 20) looking straight down, ortho scale 16, 1600 × 866, Standard view transform. |
| B1 sign text | `DataCenter/SignLeft` ("COLD AISLE") and `DataCenter/SignRight` ("SERVERS") are `Label3D` nodes 1 cm in front of the blank sign plates |
| Glow | emissive colors come from the Blender materials (`Decor_StatusLight` (B1 only, soft cyan at strength 1.6), `Decor_SecurityLed` (security), `Decor_CameraLed` (the blinking red camera lights, strength 1.2), `Decor_SecurityLightBar` (also the B1 bulkhead lamps), `Decor_SecurityScreen`, `Decor_LoungeRingGlow`, `Decor_ArchedSconceGlow`, `Decor_LoftBulbGlow`) |
| Opening windows | `windows_arched` (side sashes on the right and left-front windows, a pair of leaves in the back-right window), `windows_loft` (top-pivot hoppers on the right and left-rear windows and one back pane, closed at rest) and `windows_lounge` (left rear window, one top pane of the glass wall) have `<Module>_<Window>_Hinge` pivots. The fixed frame stays behind, so an open sash shows the backdrop |
| Distance Fade | not used: nothing crosses the room, so nothing blocks the view |
| Moving decor | two looping `AnimationPlayer` nodes at each room shell's root (the security shell also has `CameraSweep`, see `decor_security_cameras`), with no scripts, that autoplay when the floor loads. `Wind` (24 s) has a calm stretch, then a gust from about 8 s that peaks near 9.5 s and settles by 17 s: windows swing inward on their `_Hinge` pivots (24-32° for the arched and lounge casements, 28-30° for the loft hoppers), curtain strips billow about 4° on their `_Billow` pivots (about 1.5° for the long glass-wall drape, so its hem moves under 0.2 m), vent streamers lift from about 20° to about 50-58° on their root `_Flutter` pivots, the loft pendants swing about 2° on their `_Swing` pivots and lean about 4° in the gust, and the lounge plants sway about their pot base (0.6° for snake plants, 1° for the tall fig, palm and bush, 1.6° for bushes, 2.2° for trailing plants) and lean further in the gust. `VentFlutter` (1.2 s) ripples the streamers' nested `Seg2_Flutter` and `Seg3_Flutter` pivots. Every period divides its loop, so the loops have no jump, and each piece has its own phase. The security windows stay closed, and B1 has none. If a pivot is renamed in Blender, update its track path |
| Flickering lights | a floor's own `Flicker` `AnimationPlayer` (no scripts, autoplays `flicker`), so the shared room shells stay steady on every other floor. The keys switch instantly (discrete update), and each light's glow mesh goes dark together with the nearest lamp in the floor's lighting scene, so the room dims around it. Floor 2 (UI-01, "a lobby sign flickers"): the company sign's `Decor/CompanySign/Text` drops from amber to dull amber, 8 s loop. Floor 6 (ENV-04, "lights flicker by the board"): the arched picture light above the board (`Arched/Lights/ArchedLights_PictureLight_Glow`) and `Lamp00` (1.5 to 0.15), 7 s loop. Floors 16 and 23 light the failing loft pendants directly: each has two `FlickerLight_<Pendant>` `SpotLight3D` nodes hung just under the pendant shades (energy 3, the floor's lamp color, pointing down), so the light pool on the floor below goes out with the shade while the room lamps stay steady. The pattern is irregular, with partial dips (10-90%) and short dropouts, and the two pendants fail at different times. Floor 16 ("dock lights flicker"): the two dock-side pendants `RightPendant03` and `RightPendant02`, 9 s loop. Floor 23 ("lights flicker on the main aisle"): the two back pendants `BackPendant00` (the bad one) and `BackPendant01`, 7.5 s loop. Lamp energy keys match the floor's weather; if a floor changes weather, update its `Flicker` lamp values |
| Collision | none needed for the security decor; the B1 racks take about 0.4 m off each side wall up to 2.4 m, and the B1 steel columns take 0.3 m (0.2 m at the back corners) between them; the arched heater cabinets take 0.28 m under the side windows |
| B1 walls | `walls_b1` is concrete block in running bond (theme wall color, dark joints) on a concrete plinth, a steel mid band with a theme-trim stripe at 4.3-4.6 m, ribbed grey upper concrete with a girt, and 8 steel H-columns with amber and black hazard guards |
| Security bulkhead | `walls_security` adds a bulkhead along the wall tops (8.75-9.72 m) with a theme-trim reveal, and bases and caps on the columns |
| Lounge plants | plants stand along the walls and corners, so the props on floors 1, 2 and 29 should leave about 1 m free along the walls. Floors 28 and 30 use the loft instead, so their shelves and racks can stand against the walls |
| Arched storage floors | floors 4 and 7 hide the heater cabinets (`Arched/HeaterCovers`, `visible = false` in the floor scene) so STO-01 and STO-02 can stand against the side walls. Keep anything under a side window below its sill, because the sashes swing up to about 0.4 m into the room in the gust, or put tall shelves on the back wall or between the windows |
| Security walls | `walls_security`, `windows_security` are control-room walls: no wainscot, rail, crown or wood pilasters; smooth panels with a shallow panel-joint grid, a recessed baseboard, a reveal at 4.30-4.36 m in the theme trim color, slim dark full-height columns and slim dark window frames. Floors 9-13 use dark `walls` colors in their themes, which color the lower walls; the upper walls use the shared, unthemed dark `Office_UpperWalls`. Together the room reads as a control room. |
| Loft back wall | the board-formed concrete stands about 2 cm proud of the wall line, so the loft shell's `Decor` node sits 2.5 cm forward (z +0.025) and its board hangs at height 2.8 m, under the steel ledger |
| B1 rack puzzle | the wall racks are decor, not the STO-02 puzzle racks Floor 25's C1 asks players to count. Make the puzzle racks clearly different when they are built. |

The video wall takes the back wall's centre below the crown, so the security shell moves the back-wall decor above it. The loft shell hangs its board a little lower. Positions are inside each shell's `Decor` node:

| Piece | Standard, B1, arched and lounge shells | Loft shell | Security shell |
| --- | --- | --- | --- |
| `FloorBoard` | (0, 3, -5.07) | (0, 2.8, -5.07) | (0, 5.4, -5.07), scale 0.8 |
| `CompanySign` | (0, 5, -5.07) | (0, 5, -5.07) | (4.92, 5, -5.07), scale 0.85, above the back-right panels |
| `ChapterEmblem` (set by each floor) | (4.92, 3, -5.07) | (4.92, 3, -5.07) | (-4.8, 5.1, -5.07), scale 0.75, under the back-left windows |
| `WallClock`, `DeptBanner` | x = -5, back-left bay | unchanged | unchanged |

### Wall edges and depth

Wall depth matches the demo on the arched, loft, lounge and B1 walls: pilasters, rails, crowns, top beams, window frames and the elevator frame keep their full depth. The security walls are a modern variant without that trim (see "Room styles and their decor"). These edge rules keep the walls free of bright seam lines:

| Pieces | Edges | Why |
| --- | --- | --- |
| Plain wall panels (`WallLower`, `WallUpper`, `WindowBase*`, `WindowTopUpper`, `UpperWall`, `WallAboveDoor`), wainscots, rails, crowns | sharp edges, flat shading | they meet edge to edge; rounded edges there show up as thin bright lines |
| Freestanding pieces (pilasters, window and elevator frames, signs) | keep their bevel modifier ("Soft structural edges" or "Soften") | — |
| Front ledge (`Walls<Style>_FrontBase`, `Walls<Style>_FrontTrim`) | keep their "Soft structural edges" bevel | the base the room stands on, like a display model's, along the open front edge facing the camera: a 0.3 m deep block in `Office_Wainscot` from 0.29 m below the floor to 0.05 m above it, capped by a thin `Office_Trim` strip. Every wall style has one pair |
| `WindowBaseRail` | carries the rail under windows that start above rail height (back and left walls) | the right-wall windows start below it, so their sill takes the rail's place |
| `WindowBaseCrown`, `LeftElevatorBay_WallCrown` | carry the crown over the back-wall window sections and the elevator | the crown runs continuously along the top of the lower wall, stopping only where a tall window passes through |
| Elevator indicator | no light; the `ElevatorFloorNumber` label sits 1 cm in front of the indicator panel | — |

Every module in the library is used by the floors. Alternative floor patterns, floor markings, picture frames and wall sconces were tried and removed.

### The demo look

The demo look is baked into the library rather than scripted:

| Part | How |
| --- | --- |
| Card-stock textures | `features/world/assets/environments/office/textures/` (corrugated walls, paper grain, beveled floor-tile atlas). Every large room surface carries one: corrugated on `Office_Walls`, `Office_Wainscot` and `Office_Pilaster`; paper grain on the trims, frames, loft concrete and `Office_UpperWalls` (the walls above the trim line, added in its `.tres` only). Only glass, glows, the elevator, the chalkboard and sign paint stay plain. Keep glows soft and cables dark so no floor reads as neon. |
| Outlines | none. Inverted-hull outlines (a `Solidify` "Ink" modifier) were removed because they covered the walls, signs and text in the Godot editor. Edges come from bevels, trim colors and lighting. |
| Window glass | clear (`Office_WindowGlass`, 12% opacity), with the cardboard window backdrop behind it, not a picture |
| Lighting per weather | each `lighting_<weather>.tscn` sets the colors of the lamps, key/fill lights and environment; the light layout comes from `lighting.tscn` |
| Window sunlight | on sunny floors the key light shines through the windows and draws the window bars on the floor. `lighting_afternoon.tscn` (floors 2, 3, 11, 14, 21, 26), `lighting_golden.tscn` (floors 1, 8, 15, 20, 23, 27), `lighting_dawn.tscn` (floor 4) and `lighting_midday.tscn` (floor 5) turn the `KeyLight` to shine through the windows: afternoon and golden from the right (afternoon higher, golden lower for longer streaks), dawn is a rainy dawn: backdrop rain on, no sun, a lilac-to-rose rain sky, a weak lilac key (energy 0.35) at about 18° from the right-rear that leaves only faint window patches, lavender shadows, brighter warm lamps (1.35) and two faint cool static `Sunbeams` shafts (`sunbeam.gdshader`, children of `lighting_dawn.tscn` so they follow its key angle), midday is a rainy noon: backdrop rain on, no sun, a silver-blue overcast sky, a very weak cool key (energy 0.15) high from the left so the room is lit mostly by soft ambient (0.55) and warm lamps (1.2), exposure 0.78; keep the key low or hard window patches return and the rain look is lost and set its `shadow_caster_mask` to skip render layer 2, so the window backdrop no longer blocks it. The backdrop keeps its own shadows from its spot lights. The other weathers keep the default angle and let the backdrop block the sun, so overcast, rain, snow and night floors get no window patches. The `KeyLight` uses 4 split shadow maps over 28 m (`directional_shadow_max_distance = 28` in `lighting.tscn`), with the splits pushed out to 0.7, 0.8 and 0.9 (19.6, 22.4 and 25.2 m) so they all fall on the room, which is 19 to 28 m from the preview camera. The project setting Rendering > Lights and Shadows > Directional Shadow > Soft Shadow Filter Quality is Ultra (5) to smooth the edges. Together they stop the low sun from drawing stepped teeth along the diagonal window-bar and wall shadows; one orthogonal map, or Godot's default splits, spreads the map over empty space near the camera. The light's `shadow_blur` has no effect in the Compatibility renderer. Keep the distance above about 27 m or the back of the room loses its shadows, and move the splits with it. The window glass never casts shadows: `mesh_instance/cast_shadow = Off` on every `*Glass` node in the four `windows_*.glb.import` files (keep this if you add a window, and add the new glass node there) |

### Room materials and texture filtering

The floor, wall and window modules (`floor` and every `walls_*` and `windows_*` module) use their materials from `features/world/resources/office/materials/`, not from inside the `.glb`. Their import setting is **Extract Materials: Extract Once**, so all these modules share one file per material name.

| Topic | Rule |
| --- | --- |
| Which models | `floor`, `walls_*` and `windows_*` extract their materials here (`materials/extract=1` in each `.glb.import`). The elevator and every decor model keep their materials inside the `.glb`, so change those in Blender. Any material that ends up in a room model is extracted here too, even a decor-style one such as an LED; keep glowing details in decor models |
| Source of truth | the `.tres` files. A re-export from Blender does not overwrite them, so change a material's texture, roughness or base color in its `.tres`. Floor themes still recolor them at runtime. |
| What they add to the `.glb` | the Godot-only settings below; their colors, textures and roughness match the `.glb` |
| Anisotropic filtering | `Office_FloorTileLight`, `Office_FloorTileDark`, `Office_Walls`, `Office_Wainscot` and `Office_Pilaster` use **Linear Mipmap Anisotropic**. It keeps the floor checker and paper grain sharp at the camera's steep angle. Everything else keeps the default **Linear Mipmaps**. |
| Anisotropy level | the project default (4×). The 2D/UI default texture filter stays **Linear**. |
| Glass | `Office_WindowGlass` uses **Transparency: Depth Pre-Pass** |
| New materials | a new material added in Blender is extracted automatically the next time the module is imported. Point its texture at `textures/`. |
| Textures | the textured `.tres` files use the three originals in `features/world/assets/environments/office/textures/` (`office_paper_grain.png`, `office_corrugated.png`, `office_floor_tile.png`). Edit a texture there and every floor updates. |
| Texture copies | Godot also writes a copy of each texture into `modules/` on every import, named `<module>_office_*.png`. Leave those alone: Godot recreates them, and the elevator still uses its own copies. The window backdrop's copies sit next to it in `backgrounds/`. |

### Floor themes

| Topic | Rule |
| --- | --- |
| Where | each floor's `floor_XX_<slug>.tres` in `features/world/resources/office/themes/`; edit it in Godot to change the floor, wall, and trim colors |
| Color values | display (sRGB) values, as picked in the color picker |
| Tile colors | keep them muted, like the demo's card stock (`#7d6549`/`#6c563d`) |
| How they apply | the room shell script applies the colors to cloned surface materials, so a theme never edits the imported GLB material or another floor's appearance |
| Geometry | changes belong in the shared Blender collections; only the security and B1 shapes remain separate geometry variants |

### Window backdrop

| What | Where |
| --- | --- |
| Backdrop model and animation | `features/world/assets/environments/backgrounds/window_backdrop_model.glb` |
| Scene | `features/world/scenes/office/window_backdrop.tscn` |
| Scripts | `features/world/scripts/office/` (`window_backdrop.gd`, `backdrop_weather.gd`) |
| Weathers | `features/world/resources/office/weather/` |
| Blender source | the `Shared_WindowBackdrop` collection in `office_modular_library.blend` |

`window_backdrop_model.glb` is three shallow cardboard boxes behind the back, left and right walls. Every piece is a cut-out with real thickness, a bevelled edge and a corrugated cut edge (`Backdrop_CardEdge`). From the window outward:

| Layer | Pieces | Movement |
| --- | --- | --- |
| Front | bushes | none |
| Weather | rain strips, snow flakes, lightning bolts | rain and snow fall and loop; bolts flash (see the lightning table below) |
| Near clouds | clouds hanging on strings from the top | swing |
| Near hill | hill with trees | trees sway |
| Far hill | rolling hill | none |
| Far sky | drifting clouds, sun, moon, stars | clouds drift, sun turns, moon bobs |
| Back | three overlapping painted sky sheets, end caps, ground | none |

| Detail | Rule |
| --- | --- |
| Outline cards | every cloud, hill, tree, bush, sun, moon and the two front sky sheets have a dark backing card (`<piece>_Outline`, material `Backdrop_Outline`) just behind the piece. It shows as a 3 cm border (2.5 cm on sky sheets), so pieces stay readable against layers of a similar color. |
| Outline movement | outlines are children of their piece, so they move with it. The weather does not recolor them. |
| Buildings | none |
| Side boxes | start at the first window. Room walls are drawn from the inside only, so anything placed past the room's front edge shows beside the room. Toward the back they run past the last window, because the game camera looks down into the side windows and sees further back than the window itself: left rear to z -6.7, left front to z 1.2, right to z -5.8 (in Godot). That covers every side window in all four room styles from the preview camera. If a side window or the camera moves, check that the view through each window still ends on sky, hill or ground, not on an end cap |

All movement is keyframed in Blender as one 10-second loop (frames 1-601 at 60 fps). 60 fps keeps the rain and snow's jump back to the top down to 1/60 s.

| Animation rule | Why |
| --- | --- |
| Every movement ends exactly where it started | the loop has no visible seam |
| Rain falls one pattern repeat (0.9 m) eight times per loop; snow falls 0.8 m twice, then each jumps back to the top | the jump only looks seamless because each rain and snow sheet is one band of drops stacked at exactly that repeat. If you redraw them, keep the repeat exact; even a few drops off the grid pop at every jump. |
| Rain and snow are keyed once per frame, never as two close keys | Blender merges keys less than 0.01 frames apart, which once left the rain frozen for most of the loop |
| `window_backdrop.gd` shortens each jump to 1 ms when the game starts | otherwise Godot slides the sheet back up over a whole frame, which shows as a flicker |
| The exporter writes one animation for animated collections only, moved to start at 0 seconds (`export_anim_slide_to_zero`) | starting one frame late makes Godot pause for a frame each time the loop restarts |

Lightning shows only on the rainy floors (6, 12, 16 and 24, the `dusk_rain` weather, `show_lightning = true`):

| Lightning | Rule |
| --- | --- |
| Bolts | 8 flat cardboard zig-zags (`Backdrop_<Box>_Bolt<NN>_Lightning`, yellow `Backdrop_Lightning` with a soft 0.7 glow, card edge and a thick dark outline card) standing in front of the hills, behind the rain: 4 small ones on the back box (x -5.95, -4.55, 4.8, 5.75, 1 m tall, about 4.1-5.35 m up), 2 on the left (rear z -4.5, front z 2.42) and 2 on the right (z -1.0 and 0.12), 2.5-3 m tall from about 2.1 m up. These spots are where the game camera (`PreviewCamera`) looks through a window in the arched, security and loft rooms: it looks down steeply, so it sees only a low strip of the backdrop (about 4.4-5.3 m on the back wall, up to about 5 m on the sides). The security room has no back-right window, so `Back_Bolt01` and `Back_Bolt03` never show there. Check new bolts from the game camera, not a standing-height view |
| Flash | the `Lightning` `AnimationPlayer` in `lighting_dusk_rain.tscn` holds 4 storms. Each strike shows one bolt and lifts the 9 backdrop lights (fills 0.342 → about 0.75, spots 0.76 → about 1.25, a little stronger or weaker per strike; brighter washes the yellow bolt out to white). It never touches the room lights, so the puzzle stays evenly lit. Every storm hides all 8 bolts between strikes, so a new storm must key every bolt |
| Storms | `storm_a` 29 s (the default, floor 6), `storm_b` 31 s (floor 12, never the two back-right bolts), `storm_c` 37 s (floor 16), `storm_d` 41 s (floor 24). A floor picks its storm by overriding `autoplay` on `LightingDuskRain/Lightning`; a new rainy floor gets `storm_a` unless it sets one |
| Timing | 6-9 strikes per loop at uneven gaps (mostly 3-9 s, sometimes a quick follow-up 1.3-2.2 s after). About a third are a double flicker (0.08 s, gap, 0.12 s), the rest a single 0.10-0.15 s flash. Never more than 2 flashes in a strike, under the 3-flashes-per-second photosensitivity limit |
| No obvious repeat | in each storm: every wall gets struck, no bolt strikes twice in a row, no pair of bolts follows each other twice (counting across the loop), and no two gaps in a row are within 0.5 s of each other. The loop lengths are prime numbers of seconds, so they never line up with the 10 s backdrop loop or with each other |
| Without the player | a weather with `show_lightning` and no `Lightning` player shows its bolts lit all the time, so add both together |

`window_backdrop.gd` sits on the `WindowBackdrop` node, the root of `window_backdrop.tscn`; each `lighting_<weather>.tscn` sets its weather. It:

| Does | How |
| --- | --- |
| Paints the backdrop | every `Backdrop_<Role>` material gets its color from a `BackdropWeather` file (`features/world/resources/office/weather/backdrop_<weather>.tres`) |
| Shows only the weather's pieces | a mesh whose name contains `_Sun`, `_Moon`, `_Stars`, `_Rain`, `_Snow` or `_Lightning` follows `show_sun`, `show_moon`, `show_stars`, `show_rain`, `show_snow` or `show_lightning` (`WEATHER_PIECES`); everything else always shows |
| Plays the animation | the Blender animation loops in the game (not in the editor) |

| Backdrop lighting | Setting |
| --- | --- |
| Render layer | the backdrop model renders on layer 2 only |
| Backdrop lights | three shadowless `Fill*` directional lights and six `Spot*` spotlights just outside the window walls, lighting only layer 2. The spotlights cast the cut-outs' shadows onto the layers behind. |
| Room lights | the lamps and key/fill lights use cull mask `4294967293` (every layer except 2), so the two never mix |
| Specular | off on the backdrop lights, because cardboard is matte |
| No shadows | hanging clouds and their strings, rain, snow, lightning bolts and outline cards (`NO_SHADOW_PIECES` in `window_backdrop.gd`). The hanging clouds swing right next to the lights, so their shadows would be blown up and swim across the sky. |

### Export commands

`tools/export_office_modular_library.gd` is a headless Godot tool that runs Blender in the background on `office_modular_library.blend` and exports each module collection with the same glTF settings (the Blender code is a constant inside the `.gd`; the repository has no Python files). It finds Blender from `--blender`, then the `BLENDER` environment variable, then `PATH`.

| Setting | Value |
| --- | --- |
| Format | GLB, images embedded (`AUTO`, PNG) |
| Axes | +Y up |
| Placement | the collection's own coordinates (`WORLD_ORIGIN`, no re-centring) |
| Modifiers | applied (the bevels are baked in) |
| Contents | every object in the collection and its child collections; no cameras or lights |
| Animation | exported only when an object in the collection has an action (the window backdrop) |
| Data | materials, UVs and normals |

| Module name | Collection | Written to |
| --- | --- | --- |
| `<name>` | `Shared_<Name>` | `modules/<name>.glb` |
| `decor_<name>` | `Decor_<Name>` | `modules/decor/decor_<name>.glb` |
| `window_backdrop` | `Shared_WindowBackdrop` | `features/world/assets/environments/backgrounds/window_backdrop_model.glb` |

Re-export all modules:

```powershell
& $godot --headless --path . --script res://tools/export_office_modular_library.gd
```

Export selected modules by passing their names after Godot's `--` separator:

```powershell
& $godot --headless --path . --script res://tools/export_office_modular_library.gd -- --modules floor walls_arched
```

Write to another folder (for example to compare against the committed GLBs) with `--out <dir>`; the window backdrop then goes to the same folder. The tool exits with 1 when Blender or the library is missing, 2 for an unknown module name (it lists the known ones) or a failed export, and Blender's own code for any other Blender failure. Export only the modules you changed, and save the `.blend` first: the tool reads the saved file.

### Summary

| Rule | |
| --- | --- |
| Same shape | the same Blender model is reused on the listed floors |
| Different look or state | Godot changes its material, label, placement, or puzzle state |
| Different shape | only then make a Blender geometry variant |
