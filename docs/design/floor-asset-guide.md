## Variant key

- **Material variant:** Same Blender mesh, different color, finish, or label. Usually set in Godot.
- **Geometry variant:** A changed shape. Make this in Blender only when the shape needs to look or work differently.
- **Instance variant:** Same model placed more than once, or given a different puzzle value in Godot.
- **Unique model:** A new Blender model for a distinctive prop.
The reason to reuse a model is that a desk, reader, shelf, or tray should remain recognizable across rooms. This saves modelling time and lets players focus on each floor’s puzzle. C1 through C4 on one floor reuse the same room and props; Godot resets or changes their puzzle values.

## 1. Shared assets to create first

Asset ID | Blender base asset | Reused on | Why it is reused and how it varies

ENV-01 | Wall, floor, ceiling, and corner modules | Floors 1-30 | Shared structure keeps the building consistent. Godot assembles different room layouts and applies floor-specific materials.

ENV-02 | Standard office door and frame | Floors 1-8, 14-24, 26-30 | Reused for ordinary office rooms. Make a separate Blender shape variant for reinforced security doors and the B1 service door.

ENV-03 | Window modules | Floors 1-8, 14-24, 26-30 | Same shapes, different placement and materials. The security areas and B1 can have fewer or no windows.

ENV-04 | Standard light fixture | Floors 1-30 | Reuse the model. Godot controls whether it is on, dim, or flickering.

FUR-01 | Desk and counter base | Floors 1-4, 6-8, 24, 27 | Same work surface supports reception, supplies, accounts, dispatch, and parameterized job requests. Use Godot materials for room-specific finishes.

FUR-02 | Visitor chair and office chair | Floors 1-3, 6, 24 | Reuse seating where it appears. Change material or arrangement.

FUR-03 | Work table | Floors 5-7, 14-16, 23-24, 26, 29 | Reuse for copy, mail, records, dispatch, procedure, and object-workshop activities. Change table contents and layout.

STO-01 | Shelf and filing cabinet base | Floors 4, 7, 18-23, 28, 30 | Reuse for supplies, records, dictionaries, and recursive record tracing. Create a Blender geometry variant only if a low shelf or different cabinet shape is needed.

STO-02 | Storage bins and open rack | Floors 4, 7, 16, 18, 20, 22-23, 25, 28-30 | Reuse recognizable storage shapes. Godot changes contents, labels, and materials.

UI-01 | Board, sign, and display frame | Floors 1-13, 15-17, 22-30 | Same frame can be a register board, route sign, dispatch board, procedure guide, dictionary index, or call-stack board. Put changeable text in Godot.

UI-02 | Numeric counter or display housing | Floors 1-9, 14-17, 22-30 | Reuse the housing. Godot displays the changing puzzle value and procedure, object, or call-stack state.

PRP-01 | Cards, tokens, folders, job cards, parcel tokens | Floors 1-30 | Reuse simple small-prop shapes for records, parameters, dictionary entries, object cards, and recursion frames. Change their numbers and labels in Godot.

PRP-02 | Trays and paper stacks | Floors 4-8, 14-15, 17, 19, 21, 24, 26, 28-30 | Reuse for forms, printing, mail, records retrieval, procedure cards, dictionary records, and recursion frames. Change the contents in Godot.

SEC-01 | Badge reader | Floors 2, 9-10, 12-13 | Same reader wherever the player checks a badge. Floor 12 uses two instances.

SEC-02 | Modular gate section | Floors 9-10, 12-13 | Repeat the same sections for single or two-lane gates.

OBS-01 | Boxes and crates | Floors 1, 4-5, 7-8, 11, 18, 24, 27 | Reusable boxes for puzzle grouping and route obstacles. Godot changes their contents and position.

OBS-02 | Cart and trolley | Floors 1, 5, 7-8, 14-16, 21, 26, 29 | Reusable route obstacles. Godot changes their position.

OBS-03 | Spill decal or simple spill mesh | Floors 3, 10, 17, 20, 28 | Reuse the same simple asset in different locations.

OBS-04 | Emergency-light fixture | Floors 6, 9, 13, 16, 19, 23, 25, 30 | Reuse the fixture. Godot controls its brightness and emergency behavior. Make a portable-lamp geometry variant for Floor 19.

OBS-05 | Alarm beacon | Floors 12, 22, 30 | Reuse the beacon. Godot controls flashing and sound.

OBS-06 | Pallet | Floor 16 | Reuse in the loading dock and future storage areas.

## 2. Floor-by-floor themes and asset variants

Floor and theme | Reused Blender assets | Variant on this floor | Challenges using the props | Obstacle

**1. Guest Area:** warm wood, cream, and soft green | ENV-01, ENV-02, FUR-01, FUR-02, PRP-01, UI-01, UI-02 | **Material variant:** warm desk and chair finishes. Register is a shared board with a Godot label. | C1 register and guest count; C2 badges; C3 chairs; C4 visitor count. | OBS-02 trolley by the entrance.

**2. Reception Desk:** brighter white and blue | ENV-01, FUR-01, FUR-02, SEC-01, PRP-01, UI-01, UI-02 | **Material variant:** cleaner, brighter counter finish. Reuse the badge reader model. | C1 guest count; C2 badge count; C3 chair count; C4 form count. | Flickering sign uses UI-01. Godot animates the flicker.

**3. Visitor Log Nook:** muted green and cream | ENV-01, FUR-01, PRP-01, UI-02 | **Godot label variant:** live and snapshot counters use the same display style. Use the shared PRP-01 sign-in cards. | C1 signed and copied values; C2 stock and saved values; C3 queue and snapshot; C4 visitor and intake values. | OBS-03 spill beside the desk.

**4. Supply Counter:** practical storage with clear bin colors | ENV-01, FUR-01, STO-01, STO-02, PRP-01, UI-01, UI-02 | **Material and label variant:** bins use distinct Godot colors and labels. Keep the bin mesh the same. | C1 stock; C2 forms; C3 visitors and arrivals; C4 tray values. | OBS-01 boxes narrow an aisle.

**5. Copy Prep:** bright work area with paper and cardboard tones | ENV-01, FUR-03, OBS-01, PRP-01, PRP-02, UI-02 | **Instance variant:** reuse OBS-01 boxes and PRP-02 form bundles in groups. Use UI-02 for the total display. No chair model is needed. | C1 and C2 boxes and forms; C3 stacks and forms; C4 trays and items. | OBS-02 trolley beside the walkway.

**6. Invoice Corner:** formal dark blue and grey | ENV-01, ENV-04, FUR-01, FUR-02, PRP-01, UI-01, UI-02, OBS-04 | **Material variant:** darker desk finish. Invoice values use Godot text on the shared display. | C1 base and fee; C2 starting and used values; C3 expression values; C4 base, rate, and extra. | ENV-04 light flickers; OBS-04 provides emergency-route lighting.

**7. Stock Reconciliation:** grey work area with green accents | ENV-01, FUR-03, STO-01, STO-02, PRP-02, UI-01, UI-02 | **Material and label variant:** reuse Floor 4 bins with a green total display. | C1 running total; C2 stock used; C3 boxes and extras; C4 base, copies, and used. | Reuse OBS-01 boxes and OBS-02 cart.

**8. Accounts Checkpoint:** orderly office with a red discrepancy accent | ENV-01, FUR-01, PRP-01, PRP-02, UI-01, UI-02 | **Puzzle-state variant:** Godot highlights the incorrect copy count. Do not model a separate error prop. | C1 page calculation; C2 invoice calculation; C3 box calculation; C4 debug copy count. | OBS-02 delivery cart blocks the short route.

**9. Badge Gate:** secure navy and steel | ENV-01, SEC-01, SEC-02, PRP-01, UI-02, security-door variant | **Geometry variant:** security gate and reinforced door. Reuse the reader from Floor 2. | C1 valid badge; C2 invalid badge; C3 positive comparison; C4 failed comparison. | OBS-04 emergency light.

**10. Two-Lane Entry:** symmetrical, high-contrast lane colors | ENV-01, SEC-01, SEC-02, PRP-01, UI-01, UI-02 | **Instance and layout variant:** duplicate gate modules and add a divider. Set lane colors and labels in Godot. | C1 valid-badge lane; C2 and C3 alternative lane; C4 branch explanation. | OBS-03 spill beside one approach.

**11. Priority Routing:** directional and color-coded | ENV-01, PRP-01, UI-01 | **Godot label variant:** use one sign frame with editable lane numbers and colors. | C1 priority one; C2 priority two; C3 fallback lane; C4 branch explanation. | OBS-01 boxes near the route.

**12. Escort Checkpoint:** controlled grey with green indicators | ENV-01, SEC-01, SEC-02, UI-02 | **Instance variant:** place two copies of the shared badge reader. Godot controls indicator lights as reader or gate states. Add a Blender stand only if the existing stand shape does not fit. | C1 both checks pass; C2 badge only; C3 escort only; C4 both fail. | OBS-05 alarm beacon.

**13. Night Access:** dim blue with warm emergency accents | ENV-01, SEC-01, UI-01, UI-02, OBS-04 | **Material and lighting variant:** reuse the access panel and reader. Godot creates the night lighting. | C1 badge only; C2 escort only; C3 both; C4 neither. | Reuse OBS-04; Godot turns on emergency lighting.

**14. Copy Room:** white, grey, and yellow workroom | ENV-01, FUR-03, PRP-01, PRP-02, UI-02 | **Unique model:** copier. Paper and job cards remain shared assets. Use UI-02 for the output counter. | C1 three copies; C2 four; C3 two; C4 five and explain. | OBS-02 service cart.

**15. Mail Sorting:** organized orange and blue workflow | ENV-01, FUR-03, PRP-01, PRP-02, UI-01 | **Material and label variant:** reuse trays with mail colors and Godot labels. | C1 three batches of two; C2 four of one; C3 three of three; C4 two of five. | OBS-02 cart.

**16. Loading Dock:** concrete, steel, and hazard yellow | ENV-01, STO-02, PRP-01, UI-01, UI-02, OBS-04, OBS-06, OBS-02 | **Geometry variant:** dock platform or ramp. Reuse the pallet, cart, and parcel tokens. Use UI-02 for the remaining-count display. | C1-C3 countdown from different values; C4 countdown by two. | Godot controls flickering and emergency lights.

**17. Printer Station:** technical and cooler-toned with a red status accent | ENV-01, PRP-01, PRP-02, UI-02 | **Unique model:** printer, visibly distinct from the copier. Reuse paper and output-tray models. | C1 two copies; C2 three; C3 five; C4 debug count. | OBS-03 spill.

**18. Filing Nook:** quiet records space with muted wood and green | ENV-01, STO-01, STO-02, PRP-01 | **Geometry variant only if needed:** use a low shelf only if the room layout requires a different height. Otherwise reuse the standard shelf. | C1 stock list; C2 folder list; C3 deliveries; C4 tickets. | OBS-01 boxes.

**19. Cabinet Index:** orderly blue-grey archive | ENV-01, STO-01, PRP-01, PRP-02, OBS-04 | **Godot label and geometry variants:** put drawer numbers on shared cabinet fronts. Use PRP-02 as the retrieval tray and the portable-lamp geometry variant of OBS-04. | C1 index zero; C2 index one; C3 index two; C4 first-folder explanation. | OBS-04 portable emergency lamp by the cabinets.

**20. Records Update:** neutral workbench with amber highlights | ENV-01, STO-01, PRP-01, UI-02 | **Layout and material variant:** reuse the cabinet and cards. Godot highlights the selected record. | C1 update middle; C2 update first; C3 update last; C4 update and read back. | OBS-03 spill.

**21. Incoming Records:** brighter green and blue intake area | ENV-01, STO-01, PRP-01, PRP-02, OBS-02 | **Material and label variant:** reuse a tray and add an editable incoming label in Godot. | C1-C4 append values to different lists. | OBS-02 cart.

**22. Inventory Count:** industrial green and grey storage | ENV-01, STO-01, STO-02, UI-02, OBS-05 | **Layout variant:** arrange the same shelves and bins as an inventory rack. | C1 list of two; C2 list of three; C3 list of four; C4 list of one. | OBS-05 alarm beacon.

**23. Records Sweep:** subdued archive with warm amber lighting | ENV-01, FUR-03, STO-01, PRP-01, UI-02, OBS-04 | **Material variant:** reuse the table and bins with a darker archive finish. Keep list values in Godot. | C1-C4 sum different lists. | OBS-04 emergency lighting.

**24. Dispatch Control:** efficient charcoal and teal operations room | ENV-01, FUR-01, FUR-03, PRP-02, UI-01, UI-02 | **Material and label variant:** reuse the board and trays. Use teal materials and Godot text for dispatch. | C1-C3 count positive queue values; C4 full dispatch request. | OBS-01 boxes.

**25. B1 Core Systems:** dark industrial room with cyan controls and amber warnings | ENV-01, STO-02, UI-01, UI-02, OBS-04, OBS-05 | **Unique hero model:** core control panel with a Godot-controlled threshold dial. Reuse rack shapes, panels, lights, and warning signs where they fit. | C1 count racks; C2 total loads; C3 test the correct threshold; C4 debug the faulty threshold. | OBS-04 emergency lights. Godot creates the outage effect.

**26. Workflow Templates:** calm process room with cream, green, and paper tones | ENV-01, ENV-02, ENV-04, FUR-03, PRP-01, PRP-02, UI-01, UI-02, OBS-02 | **Godot content variant:** use shared procedure cards and board to show function definitions, calls, and returned results. No unique Blender model is needed. | C1-C4 define and call reusable functions. | OBS-02 service cart.

**27. Parameter Desk:** job-processing station with warm wood and clear labels | ENV-01, ENV-02, ENV-04, FUR-01, PRP-01, UI-01, UI-02, OBS-01 | **Godot label variant:** reuse the desk and job cards. Show parameter names and argument values as editable labels. | C1-C4 pass different arguments to functions and inspect returned values. | OBS-01 boxes near the aisle.

**28. Directory Archive:** organized records room with color-coded folders | ENV-01, ENV-02, ENV-04, STO-01, STO-02, PRP-01, PRP-02, UI-01, UI-02, OBS-03 | **Godot label and state variant:** folder labels represent dictionary keys and their contents represent values. Reuse shelves and trays. | C1-C4 create, look up, update, and add dictionary entries. | OBS-03 spill near the records table.

**29. Prototype Workshop:** practical lab with worktables and reusable storage bins | ENV-01, ENV-02, ENV-04, FUR-03, STO-02, PRP-01, UI-01, UI-02, OBS-02 | **Instance and state variant:** the shared bins represent separate objects. The board shows the class blueprint; Godot displays each object’s attributes and method results. No new mesh is required. | C1-C4 define a class, create objects, and use attributes and methods. | OBS-02 cart between worktables.

**30. Recursive Records Vault:** quiet archive with a focused call-stack display and emergency accents | ENV-01, ENV-02, ENV-04, STO-01, STO-02, PRP-01, PRP-02, UI-01, UI-02, OBS-04, OBS-05 | **Godot state variant:** reuse cards and the board to visualize recursive calls and returns. Godot updates the call-stack display; no unique Blender model is needed. | C1-C4 trace base cases, recursive calls, returned values, and a faulty base case. | OBS-04 emergency light and OBS-05 alarm beacon.

## 3. Blender-to-Godot workflow

Step | Blender | Godot

**1. Graybox** | Do not model detailed assets yet. | Block out one room to check camera, scale, and walking paths.

**2. Build the shared kit** | Model ENV, FUR, STO, UI, PRP, SEC, and OBS base assets. | Import a few assets and check scale and readability.

**3. Make visual variants** | Create a new mesh only when the shape changes, such as a reinforced door. | Create color, finish, label, and lighting variants using materials and editable text.

**4. Export** | Export reusable models as .glb. Keep changing text and puzzle numbers out of the mesh. | Import the .glb files and save reusable scenes.

**5. Assemble each floor** | Model only the floor-specific geometry variants and unique hero props. | Assemble rooms from reusable scenes. Add collisions and interactions.

**6. Connect challenges** | Do not model a separate room or prop for every challenge. | Reuse the floor scene. Change puzzle data and reset prop states between C1 and C4.

**7. Place obstacles** | Reuse the box, cart, spill, light, and beacon models. | Position obstacles by floor. Add flicker, alarm, and emergency-light behavior.

**8. Test** | Adjust models if they are hard to recognize. | Test room scale, visibility, collisions, and challenge resets in-game.

### Modular Blender-to-Godot floor scenes

The floor scenes share the same exported geometry wherever its shape is identical. The shared kit consists of a floor, elevator, standard/security/B1 wall variants, and standard/security window variants. Each gameplay scene selects the required geometry and assigns its own Godot theme resource; it does not own a duplicate set of room meshes.

The shared library lives in `features/world/assets/environments/office/source/office_modular_library.blend`. The original 30-floor `office_floor_shells.blend` was removed from the project because it duplicated the same room 30 times.

Edit and save the shared module collections in `office_modular_library.blend`, then export the modules. Each `Shared_<Name>` collection exports to `modules/<name>.glb`, and each `Decor_<Name>` collection exports to `modules/decor/decor_<name>.glb`. The one exception is `Shared_WindowBackdrop`, which is background art: it exports to `features/world/assets/environments/backgrounds/window_backdrop.glb`.

The elevator module contains the elevator, its lit car (red carpet behind glass doors), and the shaft. The wall above its doorway belongs to each wall variant (`LeftElevatorBay` pieces). Each floor scene adds an amber `ElevatorFloorNumber` `Label3D` above the doors.

Wall decor modules follow the Between Lines demo's back-wall layout. Sign text is a `Label3D` in each floor scene, not part of the mesh:

- `decor_company_sign`: navy "BYTEWORKS INC." board high on the back wall.
- `decor_floor_board`: green board showing "FLOOR n · NAME" and the floor's concept.
- `decor_dept_banner`: chapter banner under the clock.
- `decor_wall_clock`: dark-rim, cream-face clock.
- `decor_emblem_<chapter>`: a flush painted roundel in the floor's accent color with a cream chapter icon, placed on the back wall right of the board.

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

Wall depth matches the demo: pilasters, rails, crowns, top beams, window frames and the elevator frame keep their full depth.

Edge rules that keep the walls free of bright seam lines:

- Plain wall panels (`WallLower`, `WallUpper`, `WindowBase*`, `WindowTopUpper`, `UpperWall`, `WallAboveDoor`), wainscots, rails and crowns have sharp edges and flat shading, because they meet edge to edge. Rounded edges there show up as thin bright lines.
- Freestanding pieces (pilasters, window and elevator frames, signs) keep their bevel modifier ("Soft structural edges" or "Soften").
- `WindowBaseRail` pieces carry the rail under windows that start above rail height (back and left walls). The right-wall windows start below it, so their sill takes the rail's place.
- `WindowBaseCrown` pieces carry the crown over the back-wall window sections, and `LeftElevatorBay_WallCrown` carries it over the elevator, so it runs continuously at the top of the lower wall. It only stops where a tall window passes through.
- The elevator has no indicator light. The floor number `Label3D` (`ElevatorFloorNumber`) sits 1 cm in front of the indicator panel.

Every module in the library is used by the floors. Alternative floor patterns, floor markings, picture frames and wall sconces were tried and removed.

The demo look is baked into the library rather than scripted:

- Card-stock textures live in `features/world/assets/environments/office/textures/` (corrugated walls, paper grain, beveled floor-tile atlas).
- The modules have no outline shells. Inverted-hull outlines (a `Solidify` "Ink" modifier) were removed because they covered the walls, signs and text in the Godot editor. Edges are defined by bevels, trim colors and lighting instead.
- Window glass is clear (`Office_WindowGlass`, 12% opacity). Behind it is a cardboard diorama, not a picture.
- Each floor scene sets the lamps, key/fill lights and environment to match its weather preset.

### Room materials and texture filtering

The floor, wall and window modules (`floor`, `walls_standard`, `walls_security`, `walls_b1`, `windows_standard`, `windows_security`) use their materials from `features/world/resources/office/materials/`, not from inside the `.glb`. Their import setting is **Extract Materials: Extract Once**, so all six modules share one file per material name.

- These files are the source of truth now. A re-export from Blender does not overwrite them, so change a material's texture, roughness or base color in its `.tres`. Floor themes still recolor them at runtime.
- `Office_FloorTileLight`, `Office_FloorTileDark`, `Office_Walls`, `Office_Wainscot` and `Office_Pilaster` use **Linear Mipmap Anisotropic** filtering. It keeps the floor checker and paper grain sharp at the camera's steep angle. Everything else keeps the default **Linear Mipmaps**.
- Anisotropy uses the project default level (4×). The 2D/UI default texture filter stays **Linear**.
- A new material added in Blender is extracted automatically the next time the module is imported.
- The textured `.tres` files use the three originals in `features/world/assets/environments/office/textures/` (`office_paper_grain.png`, `office_corrugated.png`, `office_floor_tile.png`). Edit a texture there and every floor updates. When a new material is extracted, point its texture at `textures/` too.
- Godot also writes a copy of each texture into `modules/` on every import, named `<module>_office_*.png`. Leave those alone: Godot recreates them, and the elevator still uses its own copies. The window backdrop's copies sit next to it in `backgrounds/`.

### Window backdrop (cardboard diorama)

The backdrop's files:

| What | Where |
| --- | --- |
| Diorama art and animation | `features/world/assets/environments/backgrounds/window_backdrop.glb` |
| Scripts | `features/world/scripts/office/` (`window_backdrop.gd`, `backdrop_weather.gd`) |
| Weathers | `features/world/resources/office/weather/` |
| Blender source | the `Shared_WindowBackdrop` collection in `office_modular_library.blend` |

`window_backdrop.glb` (`Shared_WindowBackdrop`) is three shallow cardboard boxes behind the back, left and right walls. Every piece is a cut-out with real thickness, a bevelled edge and a corrugated cut edge (`Backdrop_CardEdge`). From the window outward:

| Layer | Pieces | Movement |
| --- | --- | --- |
| Front | bushes | none |
| Weather | rain strips, snow flakes | fall and loop |
| Near clouds | clouds hanging on strings from the top | swing |
| Near hill | hill with trees | trees sway |
| Far hill | rolling hill | none |
| Far sky | drifting clouds, sun, moon, stars | clouds drift, sun turns, moon bobs |
| Back | three overlapping painted sky sheets, end caps, ground | none |

Every cloud, hill, tree, bush, sun, moon and the two front sky sheets have a dark backing card (`<piece>_Outline`, material `Backdrop_Outline`). It sits just behind the piece and shows as a 3 cm border (2.5 cm on sky sheets), so pieces stay readable against layers of a similar color. Outlines are children of their piece, so they move with it. The weather does not recolor them.

There are no buildings. All movement is keyframed in Blender as one 10-second loop: frames 1-601 at 60 fps. 60 fps keeps the rain and snow's jump back to the top down to 1/60 s.

- Every movement must end exactly where it started, so the loop has no visible seam.
- Rain falls one pattern repeat (0.9 m) eight times per loop; snow falls 0.8 m twice, then each jumps back to the top. The jump only looks seamless because each rain and snow sheet is one band of drops stacked at exactly that repeat. If you redraw them, keep the repeat exact. Even a few drops off the grid pop at every jump.
- Rain and snow are keyed once per frame. Don't key them as two close keys: Blender merges keys less than 0.01 frames apart, which once left the rain frozen for most of the loop.
- `window_backdrop.gd` shortens each jump to 1 ms when the game starts. Otherwise Godot slides the sheet back up over a whole frame, which shows as a flicker.
- The exporter writes one animation for animated collections only, moved to start at 0 seconds (`export_anim_slide_to_zero`). Starting one frame late makes Godot pause for a frame each time the loop restarts.

`window_backdrop.gd` (on each floor's `WindowBackdrop` node):

- paints every `Backdrop_<Role>` material from a `BackdropWeather` file (`features/world/resources/office/weather/backdrop_<weather>.tres`),
- shows only the weather's pieces (`show_sun`, `show_moon`, `show_stars`, `show_rain`, `show_snow`),
- plays the Blender animation on a loop in the game (not in the editor).

Lighting: the diorama renders on layer 2 only. Its own lights (three shadowless `Fill*` directional lights and six `Spot*` spotlights placed just outside the window walls) light only layer 2. The spotlights cast the cut-outs' shadows onto the layers behind. The room's lamps and key/fill lights use cull mask `4294967293` (every layer except 2), so the two never mix. The backdrop lights have specular off, because cardboard is matte. Hanging clouds and their strings, rain, snow and outline cards cast no shadow (`NO_SHADOW_PIECES` in `window_backdrop.gd`). The hanging clouds swing right next to the lights, so their shadows would be blown up and swim across the sky.

The side boxes start at the first window. Room walls are drawn from the inside only, so anything placed past the room's front edge shows beside the room.

Export command:

```powershell
blender --background "features/world/assets/environments/office/source/office_modular_library.blend" --python "tools/export_office_modular_library.py"
```

By default this re-exports all modules. To export selected modules, pass their names after Blender's `--` separator:

```powershell
blender --background "features/world/assets/environments/office/source/office_modular_library.blend" --python "tools/export_office_modular_library.py" -- --modules floor walls_standard
```

Edit a floor's `floor_XX_<slug>.tres` resource in Godot to change its floor, wall, and trim colors. Colors are display (sRGB) values, as picked in the color picker. Keep tile colors muted, like the demo's card stock (`#7d6549`/`#6c563d`). The shared-shell script applies those color values to cloned surface materials, so a theme never edits the imported GLB material or another floor's appearance. Geometry changes belong in the shared Blender collections; only the security and B1 shapes remain separate geometry variants.

This version aligns the shared-asset list with the floor challenges. The key distinction is that **the same Blender model is reused on the listed floors**, while Godot changes its material, label, placement, or puzzle state. Only shape changes require a Blender geometry variant.