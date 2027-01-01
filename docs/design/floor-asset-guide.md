## Variant key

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

## Interactable item purpose key

- **input_needed:** Opens the numeric input UI so the player can enter and confirm a predicted value.
- **check_only:** Inspect or count only; records a check prediction without holding removable items.
- **check_and_contain:** Holds placed removable items and can also be checked directly (including when empty, e.g., 0 items).
- **removable:** Picked up and carried by the player to place into containers or stations.
- **stackable:** Combines with emovable so matching items stack in hand (e.g. `Badge Token (x2)`) and drop into a container as one Action Order.
- **toggle_gate:** Toggles an access or boolean gate/reader state.
- **group_count:** Press `[E]` on each item in the group to tally a count in a thinking bubble, then press `Enter` to confirm as one Action Order.
- **run_trigger:** Global `RunConsole` present on every floor; resets room objects to their initial state and runs Pip's shortest-path retrace.

## 1. Shared assets to create first

| Asset ID | Blender base asset | Reused on | Why it is reused and how it varies |
| --- | --- | --- | --- |
| ENV-01 | Wall, floor, ceiling, and corner modules | Floors 1-30 | Shared structure keeps the building consistent. Godot assembles different room layouts and applies floor-specific materials. |
| ENV-02 | Standard office door and frame | Floors 3-8, 14-24, 26-30 (not floors 1 and 2: their only entrance is the lift) | Reused for ordinary office rooms. Make a separate Blender shape variant for reinforced security doors and the B1 service door. |
| ENV-03 | Window modules | Floors 1-8, 14-24, 26-30 | Same shapes, different placement and materials. The security areas and B1 can have fewer or no windows. |
| ENV-04 | Standard light fixture | Floors 1-30 | Reuse the model. Godot controls whether it is on, dim, or flickering. |
| FUR-01 | Desk and counter base | Floors 1-4, 6, 8, 24, 27 | Same work surface supports reception, supplies, accounts, dispatch, and parameterized job requests. Use Godot materials for room-specific finishes. |
| FUR-02 | Visitor chair and office chair | Floors 1-3, 5, 6 | Reuse seating where it appears. Change material or arrangement. |
| FUR-03 | Work table | Floors 4-5, 7, 14-15, 23-24, 26, 29 | Reuse for copy, mail, records, dispatch, procedure, and object-workshop activities. Change table contents and layout. |
| STO-01 | Shelf and filing cabinet base | Floors 3, 4, 7, 18-23, 28, 30 | Reuse for supplies, records, dictionaries, and recursive record tracing. Create a Blender geometry variant only if a low shelf or different cabinet shape is needed. |
| STO-02 | Storage bins and open rack | Floors 4, 7, 16, 18, 22-23, 25, 28-30 | Reuse recognizable storage shapes. Godot changes contents, labels, and materials. |
| UI-01 | Board, sign, and display frame | Floors 1-2, 4, 6-8, 11, 13, 15-16, 23-30 | Same frame can be a register board, route sign, dispatch board, procedure guide, dictionary index, or call-stack board. Put changeable text in Godot. |
| UI-02 | Numeric counter or display housing | Floors 1-4, 6-10, 12-14, 16-17, 20, 22-30 | Reuse the housing. Godot displays the changing puzzle value and procedure, object, or call-stack state. |
| PRP-01 | Cards, tokens, folders, job cards, parcel tokens | Floors 1-11, 14-23, 26-30 | Reuse simple small-prop shapes for records, parameters, dictionary entries, object cards, and recursion frames. Change their numbers and labels in Godot. |
| PRP-02 | Trays and paper stacks | Floors 5, 7-8, 14-15, 17, 19, 21, 24, 26, 28, 30 | Reuse for forms, printing, mail, records retrieval, procedure cards, dictionary records, and recursion frames. Change the contents in Godot. |
| SEC-01 | Badge reader | Floors 2, 9-10, 12-13 | Same reader wherever the player checks a badge. Floor 12 uses two instances. |
| SEC-02 | Modular gate section | Floors 9-10, 12 | Repeat the same sections for single or two-lane gates. |
| OBS-01 | Boxes and crates | Floors 4-5, 7, 11, 18, 24, 27 | Reusable boxes for puzzle grouping and route obstacles. Godot changes their contents and position. |
| OBS-02 | Cart and trolley | Floors 1, 4-5, 7-8, 14-16, 21, 26, 29 | Reusable route obstacles. Godot changes their position. |
| OBS-03 | Spill decal or simple spill mesh | Floors 3, 10, 17, 20, 28 | Reuse the same simple asset in different locations. |
| OBS-04 | Emergency-light fixture | Floors 6, 9, 13, 16, 19, 23, 25, 30 | Reuse the fixture. Godot controls its brightness and emergency behavior. Make a portable-lamp geometry variant for Floor 19. |
| OBS-05 | Alarm beacon | Floors 12, 22, 30 | Reuse the beacon. Godot controls flashing and sound. |
| OBS-06 | Pallet | Floor 16 | Reuse in the loading dock and future storage areas. |

## 2. Floor-by-floor themes and asset variants

| Floor | Theme | Reused Blender assets | Variant on this floor | Challenges using the props | Obstacle | Interactable items and purpose |
| --- | --- | --- | --- | --- | --- | --- |
| 1. Guest Area | warm wood, cream, and soft green | ENV-01, FUR-01, FUR-02, PRP-01, UI-01, UI-02 (no ENV-02: the room has no doorway, guests arrive by lift) | **Material variant:** warm wood and terracotta finishes. One registration station (`registration_desk`, `registration_monitor`, `registration_counter`) holds the register screen with the count built in, and a second `registration_desk` hands out badges and stickers with a `badge_stand` and a `visitor_sheet`. The C3 chairs are cushioned `guest_armchair`s (FUR-02 variant, floor 1 only). Guest-area decor: a "WELCOME" `welcome_mat`, a cloakroom (`coat_stand`, `brochure_stand`), a `refreshment_station`, a lounge with rug, tables and lamps, and a showcase (`storage_shelf` bookcase and `tower_model`). No Director or other staff on the floor: Pip hosts. | C1 registration screen; C2 badges; C3 chairs; C4 visitor count. | OBS-02 trolley across the left lift door. | GuestCounter, the registration screen (input_needed); NumericCounter (check_only); BadgeTray, VisitorTray (check_and_contain); BadgeToken, VisitorToken (removable, endless_supply); VisitorChair1-8 (input_needed: the typed count sets that many chairs out); RunConsole (run_trigger). |
| 2. Reception Desk | brighter white and blue | ENV-01, FUR-01, FUR-02, SEC-01, PRP-01, UI-01, UI-02 | **Material variant:** cleaner, brighter counter finish. Reuse the badge reader model. The guest count is a sign-in monitor (`guest_monitor`). Revision 3 ("The Morning Rush", playable desk): one continuous white `reception_counter` with blue panels, Ana centred behind it; C2 a four-hook `badge_stand_4` with an endless badge supply, C4 a five-slot `form_tray` with an endless `form_token` pad, C3 a Facilities `chair_dolly` that sets out and takes back six `visitor_chair`s; lore decor is a coffee station (`refreshment_station`), a coat stand, a white forms cabinet (`filing_cabinet`) and a sign-repair kit (`step_ladder`, `toolbox`); revision 4 removes the tour sign. | C1 guest count; C2 badge count; C3 chair count; C4 form count. | Flickering sign uses UI-01. Godot animates the flicker. | GuestCounter (input_needed); BadgeTray, FormTray (check_and_contain); BadgeToken, FormToken (removable, endless_supply); BadgeReader (toggle_gate); ChairDolly and VisitorChair1-6 (spare_chairs); RunConsole (run_trigger). |
| 3. Visitor Log Nook | muted green and cream | ENV-01, FUR-01, PRP-01, UI-02 | **Godot label variant:** one `copier_sorter` (UI-02 / copier variant) with three `copy_sheet`s, one per bin (QUEUE, LOG, CARDS); each sheet shows the number it copied. Revision 5 ("The Copy Point"): three identical `registration_desk` stations, each a holder and an endless supply: the sign-in kiosk (`sign_in_kiosk`, `guest_pass`) wired to the copier, the card stock (`form_tray`, `form_token`) by the records, and the waiting hooks (`badge_stand_4`, `badge_token`) by the lift. Revision 6 ("The Visitor Corner"): a fourth, smaller unstaffed `registration_desk` on a fourth `rug` by the lift holds a second `sign_in_kiosk` titled VISITORS and an endless `visitor_token` sticker stack, also cabled to the copier. Decor adds a coat stand, an archive `storage_shelf` and a third planter. Fix round: each station has its own rug and a seated, typing `random_coworker` clerk at an `office_chair` and `laptop`; muted `paint_sage_dark` desk tops, a stock-desk lamp, a sign-in planter, and the waiting chairs moved by the lift. Floor 14's copier stays a separate unique model. Pip stands by RUN. | C1 signed and copied values; C2 stock and saved values; C3 queue and snapshot; C4 visitor and intake values. | OBS-03 spill beside the desk. | SignInTray, VisitorTray, GuestTray, CardTray (check_and_contain); SignInToken, VisitorToken, GuestToken, CardToken (removable, endless_supply); GuestCounter, VisitorCounter, CardCounter (check_only: each copies a count when pressed; LOG copies the sign-in kiosk in C1 and the visitor kiosk in C4); RunConsole (run_trigger). |
| 4. Supply Counter | practical storage with clear bin colors: pale sage plaster walls, terracotta quarry tiles, sage trim, dawn light | ENV-01, FUR-01, FUR-03, STO-01, STO-02, PRP-01, OBS-01, OBS-02 (the trolley, as decor) | **Stack variant** (revision 6, "Running Low", no captions, one starting pile): every container starts empty except the paper shelf, which opens with the three leftover reams, and the player stacks every other item; each pile is its number, with no count plates, no hover number and no floating captions (objects name themselves by their packaging; the hover name is the fallback). Revision 9: one row of four holders along the back wall, one per variable, each with its own shape and colour: a wood `folder_rack` (C4, manila folders), mustard `staple_bin_rack` bins and a cobalt `pen_display_tray` (C3), and a plum `paper_cart` (C1) for the rebuilt `paper_ream`s, grouped as the three rows of the plain `supply_shelf`; a `side_table` stand for the two delivered reams; the closed `cardboard_box` the folders came in on the floor in front of the rack, with the 3 delivered folders stacked on its lid; the leftovers start in their holders (3 reams on the cart, 4 forms in the forms tray and 2 folders in the rack, through `start_tray`; fix round 2); one steel `stock_shelving` unit kept as back-wall stock decor with closed `cardboard_box`es and two kraft `storage_bin`s; and the `office_trolley` parked in front of the pen tray with its handle east, carrying the `staple_box` and `pen_box` lots; the wood `open_rack` reserve rack back right behind the forms clerk (fix round 4); one `reception_counter` refinished in wood and sage on a cream rug, with the counter clerk behind it, and a `paper_tray` received tray on its centre line between a blank `job_card` delivery note and an endless empty `parcel_token` (C3); the forms clerk at a `registration_desk` in line with it, with a `form_tray` between leftover and new `form_token`s and her `laptop` (C2), a `filing_cabinet` on the back wall under the clock and a sage `floor_lamp` on the right wall's pier beside the forms clerk (fix round 5); both desks and clerks sit 0.85 m forward of revision 7 (z -1.15); no piers, but a front row of two `side_table`s with `table_plant`s on RUN's line (fix round 1); the intake table is a steel-framed packing `workbench` (pegboard rail with tools, cutting mat, lower shelf of flattened cartons) on the west wall with one closed carton and the pallet parked in front of it (fix round 4), and an unstaffed receiving desk (`office_desk`, ledge to the lift, with an empty `office_chair`) by the lift logs each delivery on its `laptop` with a blank `job_card` docket (revision 7, fix round 2). | C1 paper_reams; C2 visitor_forms; C3 pen_boxes, staple_boxes and boxes_delivered; C4 manila_folders. | OBS-01 boxes block the short aisle; take the alternate aisle. | ReamTray, PenBoxTray, StapleBoxTray (shelf rows), FormTray, BoxTray, FolderTray (check_and_contain); ReamToken1-5, FormToken1-7, PenBoxToken1-2, StapleBoxToken1-3, FolderToken1-6 (removable, stackable); BoxToken (removable, endless_supply); RunConsole (run_trigger). |
| 5. Copy Prep | bright work area with paper and cardboard tones: paper-white walls, honey and kraft checker tiles, ochre trim, noon light | ENV-01, FUR-02, FUR-03, OBS-01, PRP-01, PRP-02 | **Instance variant:** equal groups copied from one sample: OBS-01 open boxes set out from a flat-pack stock, PRP-02 pads on a sample tray beside the photocopier, PRP-02 department trays set out from a tray stack, PRP-01 parcels. No total display. FUR-02 is the orders clerk's office chair. | C1 and C2 boxes and pads; C3 department trays and pads; C4 trays and parcels. | OBS-02 trolley beside the walkway. | BoxStock (spare_props); BoxA, BoxB, BoxC (check_and_contain); SampleTray (check_and_contain); Pad1-5 (removable, stackable); Photocopier (copy_group); PrintedPad (endless_supply); TrayStack (spare_props); Tray1-5 (check_and_contain); Parcel1-12 (removable, stackable); RunConsole (run_trigger). |
| 6. Invoice Corner | formal dark blue and grey | ENV-01, ENV-04, FUR-01, FUR-02, PRP-01, UI-01, UI-02, OBS-04 | **Material variant:** darker desk finish. Invoice values use Godot text on the shared display. | C1 base and fee; C2 starting and used values; C3 expression values; C4 base, rate, and extra. | ENV-04 light flickers; OBS-04 provides emergency-route lighting. | Board (check_only); TotalCounter (input_needed); BaseTile (check_and_contain); FeeToken1-3 (removable, stackable); RunConsole (run_trigger). |
| 7. Stock Reconciliation | grey work area with green accents | ENV-01, FUR-03, STO-01, STO-02, PRP-01, PRP-02, UI-01, UI-02 | **Material and label variant:** reuse Floor 4 bins with a green total display. | C1 running total; C2 stock used; C3 boxes and extras; C4 base, copies, and used. | Reuse OBS-01 boxes and OBS-02 cart. | Running-total board (check_only); Total counter (input_needed); Delivery trays (check_and_contain); Stock cards (removable, stackable); RunConsole (run_trigger). |
| 8. Accounts Checkpoint | orderly office with a red discrepancy accent | ENV-01, FUR-01, PRP-01, PRP-02, UI-01, UI-02 | **Puzzle-state variant:** Godot highlights the incorrect copy count. Do not model a separate error prop. | C1 page calculation; C2 invoice calculation; C3 box calculation; C4 debug copy count. | OBS-02 delivery cart blocks the short route. | Work order, Invoice display (check_only); Copy dial (input_needed); Page stack (removable, stackable); RunConsole (run_trigger). |
| 9. Badge Gate | secure navy and steel | ENV-01, SEC-01, SEC-02, PRP-01, UI-02, security-door variant | **Geometry variant:** security gate and reinforced door. Reuse the reader from Floor 2. | C1 valid badge; C2 invalid badge; C3 positive comparison; C4 failed comparison. | OBS-04 emergency light. | Badge reader (toggle_gate); Gate indicator (check_only); Badge tokens (removable, stackable); RunConsole (run_trigger). |
| 10. Two-Lane Entry | symmetrical, high-contrast lane colors | ENV-01, SEC-01, SEC-02, PRP-01, UI-02 | **Instance and layout variant:** duplicate gate modules and add a divider. Set lane colors and labels in Godot. | C1 valid-badge lane; C2 and C3 alternative lane; C4 branch explanation. | OBS-03 spill beside one approach. | Two-lane gate, Badge reader (toggle_gate); Lane indicators (check_only); RunConsole (run_trigger). |
| 11. Priority Routing | directional and color-coded | ENV-01, PRP-01, UI-01 | **Godot label variant:** use one sign frame with editable lane numbers and colors. | C1 priority one; C2 priority two; C3 fallback lane; C4 branch explanation. | OBS-01 boxes near the route. | Three lane signs, Routing board (check_only); Numbered tickets (removable, stackable); RunConsole (run_trigger). |
| 12. Escort Checkpoint | controlled grey with green indicators | ENV-01, SEC-01, SEC-02, UI-02 | **Instance variant:** place two copies of the shared badge reader. Godot controls indicator lights as reader or gate states. Add a Blender stand only if the existing stand shape does not fit. | C1 both checks pass; C2 badge only; C3 escort only; C4 both fail. | OBS-05 alarm beacon. | Paired readers, Entry gate (toggle_gate); Indicator lights (check_only); RunConsole (run_trigger). |
| 13. Night Access | dim blue with warm emergency accents | ENV-01, SEC-01, UI-01, UI-02, OBS-04 | **Material and lighting variant:** reuse the access panel and reader. Godot creates the night lighting. | C1 badge only; C2 escort only; C3 both; C4 neither. | Reuse OBS-04; Godot turns on emergency lighting. | Badge reader, Escort panel (toggle_gate); Access indicator (check_only); RunConsole (run_trigger). |
| 14. Copy Room | white, grey, and yellow workroom | ENV-01, FUR-03, PRP-01, PRP-02, UI-02 | **Unique model:** copier. Paper and job cards remain shared assets. Use UI-02 for the output counter. | C1 copies from a job count; C2 copies and sheets in one pass; C3 calculated job count, then a jam check; C4 two loops in a row. | OBS-02 service cart. | Copier (check_only); Output counter (input_needed); Job cards (removable, stackable); RunConsole (run_trigger). |
| 15. Mail Sorting | organized orange and blue workflow | ENV-01, FUR-03, PRP-01, PRP-02, UI-01 | **Material and label variant:** reuse trays with mail colors and Godot labels. | C1 three batches of two; C2 a batch that grows each pass; C3 lower the batch before adding; C4 add only batches above two. | OBS-02 cart. | Running-total board (check_only); Sorting trays (check_and_contain); Batch cards (removable, stackable); RunConsole (run_trigger). |
| 16. Loading Dock | concrete, steel, and hazard yellow | ENV-01, STO-02, PRP-01, UI-01, UI-02, OBS-04, OBS-06, OBS-02 | **Geometry variant:** dock platform or ramp. Reuse the pallet, cart, and parcel tokens. Use UI-02 for the remaining-count display. | C1 countdown by one; C2 countdown by two that stops early; C3 step size chosen by a check; C4 loop that never runs. | Godot controls flickering and emergency lights. | Dock markers (check_only); Remaining-count display (input_needed); Parcel tokens (removable, stackable); RunConsole (run_trigger). |
| 17. Printer Station | technical and cooler-toned with a red status accent | ENV-01, PRP-01, PRP-02, UI-02 | **Unique model:** printer, visibly distinct from the copier. Reuse paper and output-tray models. | C1 copies from the request; C2 while loop that counts up; C3 copies calculated from requests; C4 debug the copy calculation. | OBS-03 spill. | Print request, Copy-count display (check_only); Output counter (input_needed); RunConsole (run_trigger). |
| 18. Filing Nook | quiet records space with muted wood and green | ENV-01, STO-01, STO-02, PRP-01 | **Geometry variant only if needed:** use a low shelf only if the room layout requires a different height. Otherwise reuse the standard shelf. | C1 stock list; C2 folder list from two values; C3 deliveries from a calculated value; C4 tickets reordered by a check. | OBS-01 boxes. | Labeled bins, Filing shelf (check_and_contain); Stock card (removable, stackable); RunConsole (run_trigger). |
| 19. Cabinet Index | orderly blue-grey archive | ENV-01, STO-01, PRP-01, PRP-02, OBS-04 | **Godot label and geometry variants:** put drawer numbers on shared cabinet fronts. Use PRP-02 as the retrieval tray and the portable-lamp geometry variant of OBS-04. | C1 index zero; C2 calculated slot; C3 slot chosen by a check; C4 loop over indexes 0-2 keeping the largest folder in the tray. | OBS-04 portable emergency lamp by the cabinets. | Indexed drawer slots, Retrieval tray (check_and_contain); Stock card (removable, stackable); RunConsole (run_trigger). |
| 20. Records Update | neutral workbench with amber highlights | ENV-01, STO-01, PRP-01, UI-02 | **Layout and material variant:** reuse the cabinet and cards. Godot highlights the selected record. | C1 update middle; C2 add to the first entry; C3 replace a low last entry and double the middle; C4 loop that adds one to every entry, then read back. | OBS-03 spill. | Record slots (check_and_contain); Update counter (input_needed); Correction cards (removable, stackable); RunConsole (run_trigger). |
| 21. Incoming Records | brighter green and blue intake area | ENV-01, STO-01, PRP-01, PRP-02, OBS-02 | **Material and label variant:** reuse a tray and add an editable incoming label in Godot. | C1 append one item; C2 append inside a loop; C3 append or replace by a check; C4 append a running value. At most three items. | OBS-02 cart. | Incoming-record tray, Stock slots (check_and_contain); Item tokens (removable, stackable); RunConsole (run_trigger). |
| 22. Inventory Count | industrial green and grey storage | ENV-01, STO-01, STO-02, PRP-01, UI-02, OBS-05 | **Layout variant:** arrange the same shelves and bins as an inventory rack. | C1 list of two; C2 append, then count four; C3 add a fourth entry only if fewer than four; C4 while loop that counts one entry. | OBS-05 alarm beacon. | Inventory rack (check_and_contain); Count display (input_needed); Entry markers (removable, stackable); RunConsole (run_trigger). |
| 23. Records Sweep | subdued archive with warm amber lighting | ENV-01, FUR-03, STO-01, STO-02, PRP-01, UI-01, UI-02, OBS-04 | **Material variant:** reuse the table and bins with a darker archive finish. Keep list values in Godot. | C1 sum a list; C2 total and count together; C3 sum only entries above one; C4 keep the biggest entry. | OBS-04 emergency lighting. | Running-total board (check_only); Labeled bins (check_and_contain); Stock cards (removable, stackable); RunConsole (run_trigger). |
| 24. Dispatch Control | efficient charcoal and teal operations room | ENV-01, FUR-01, FUR-03, PRP-02, UI-01, UI-02 | **Material and label variant:** reuse the board and trays. Use teal materials and Godot text for dispatch. | C1 count positive jobs; C2 count and total ready jobs; C3 split ready and waiting by a limit; C4 full dispatch request with a waiting count. | OBS-01 boxes. | Dispatch board (check_only); Queue trays (check_and_contain); Ready-count display (input_needed); RunConsole (run_trigger). |
| 25. B1 Core Systems | dark industrial room with cyan controls and amber warnings | ENV-01, STO-02, UI-01, UI-02, OBS-04 | **Unique hero model:** core control panel with a Godot-controlled threshold dial. Reuse rack shapes, panels, lights, and warning signs where they fit. | C1 count racks; C2 total loads; C3 test the correct threshold; C4 debug the faulty threshold. | OBS-04 emergency lights. Godot creates the outage effect. | Load panel (check_only); System racks (check_and_contain); Threshold dial, Clearance counter (input_needed); RunConsole (run_trigger). |
| 26. Workflow Templates | calm process room with cream, green, and paper tones | ENV-01, ENV-02, ENV-04, FUR-03, PRP-01, PRP-02, UI-01, UI-02, OBS-02 | **Godot content variant:** use shared procedure cards and board to show function definitions, calls, and returned results. No unique Blender model is needed. | C1-C4 define and call reusable functions. | OBS-02 service cart. | Task board (check_only); Result display (input_needed); Procedure cards, Form bundles (removable, stackable); RunConsole (run_trigger). |
| 27. Parameter Desk | job-processing station with warm wood and clear labels | ENV-01, ENV-02, ENV-04, FUR-01, PRP-01, UI-01, UI-02, OBS-01 | **Godot label variant:** reuse the desk and job cards. Show parameter names and argument values as editable labels. | C1 one call; C2 one function with two sets of arguments; C3 a parameter adjusted inside the function; C4 the same numbers in a different order. | OBS-01 boxes near the aisle. | Result display (check_only); Desk counter (input_needed); Job tickets, Parameter cards (removable, stackable); RunConsole (run_trigger). |
| 28. Directory Archive | organized records room with color-coded folders | ENV-01, ENV-02, ENV-04, STO-01, STO-02, PRP-01, PRP-02, UI-01, UI-02, OBS-03 | **Godot label and state variant:** folder labels represent dictionary keys and their contents represent values. Reuse shelves and trays. | C1 look up a key; C2 update a key and restock a low one; C3 add a key and total three keys; C4 look up by the same key before and after adding a record. | OBS-03 spill near the records table. | Directory board (check_only); Labeled folders, Retrieval tray (check_and_contain); Record cards (removable, stackable); RunConsole (run_trigger). |
| 29. Prototype Workshop | practical lab with worktables and reusable storage bins | ENV-01, ENV-02, ENV-04, FUR-03, STO-02, PRP-01, UI-01, UI-02, OBS-02 | **Instance and state variant:** the shared bins represent separate objects. The board shows the class blueprint; Godot displays each object's attributes and method results. No new mesh is required. | C1-C4 define a class, create objects, and use attributes and methods. | OBS-02 cart between worktables. | Class blueprint board (check_only); Storage bins, Worktable (check_and_contain); Item cards (removable, stackable); RunConsole (run_trigger). |
| 30. Recursive Records Vault | quiet archive with a focused call-stack display and emergency accents | ENV-01, ENV-02, ENV-04, STO-01, STO-02, PRP-01, PRP-02, UI-01, UI-02, OBS-04, OBS-05 | **Godot state variant:** reuse cards and the board to visualize recursive calls and returns. Godot updates the call-stack display; no unique Blender model is needed. | C1-C4 trace base cases, recursive calls, returned values, and a faulty base case. | OBS-04 emergency light and OBS-05 alarm beacon. | Call-stack board (check_only); Archive shelves (check_and_contain); Result counter (input_needed); Record cards (removable, stackable); RunConsole (run_trigger). |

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
| `CopierGlow` | only on floor 5: a static scan-glass glow on the photocopier (`Glass`, a `PlaneMesh` with `features/world/resources/office/copier_glow.gdshader`) and a small `Spill` omni light. It sits over `Props/CopyPoint/Photocopier` at (0, 0, -4.65), so move it with the copier |
| `Director` | no longer placed on any floor: floor 1 removed it in revision 14 (the user's choice), and Pip now hosts that floor. `features/world/scenes/npcs/director.tscn` stays in the character kit. Coworkers keep `seated` and `using_computer` (`PaperDollWalker`); `seated` swings the legs forward and hides the contact shadow, and the rig has no knees, so seat a coworker only behind a desk |
| `Ana` | only on floor 2, as its receptionist: `features/world/scenes/npcs/ana.tscn` at the floor root, scale 1.34, centred at (0, 0.12, -2.8) behind the guest monitor (revision 3), with `seated` and `using_computer` on; her `ReceptionChair` and `ReceptionLaptop` are in `Props/Reception`. Floor 2 has no manager and no cubicle (revision 2) |
| `Props` | the floor's placed object scenes (see "Object scenes"), grouped by role: so far floors 1 to 10 |

| Editable Children is on for | Floors | Why |
| --- | --- | --- |
| `RoomShell<Variant>` | all 30 | each floor sets its own text |
| `Lighting<Weather>` | the 13 that change lamp colors, plus floors 9 and 24 | they change the lamps inside it; floor 9 switches off `Lamp03` and floor 24 only sets its storm |
| a placed `DisplayBoard` | 2, 7, 8 (`InvoiceBoard`) | the floor sets the board's `Text` |
| `NumericCounter` (`registration_counter`) | 1 | the count starts at "--" |
| a placed object scene and its `Model` | 1 (`Props/Seating/Rug`, `Props/Cloakroom/CloakMat`: the kraft rug border), 2 (`Rug`, `LampLeft`, `LampRight`, `RefreshmentStation`, `FormsCabinet`), 4 (the two corner lamps (the `BayLamp` keeps its native shade), the `Counter`, `Rug`, `CounterChair`, `FormsChair` and the receiving `Chair`, the forms `Desk`, the back `OpenRack`, the `Trolley` with its load hidden, the six `FolderToken`s (manila), the `FolderTray` cradle (`folder_rack_mesh` surfaces 0 and 2), the ream stand, the two front `SideTable`s and the forms desk's `SideTable`; plus the `form_tray` for its hidden `CountPlate`, the `FolderBox`, the six back-rack cartons, the `ShelfCarton`, `ShelfCarton2`, `TopCarton1` and the intake `Carton` for their bodies), 5 (`Rug`, the ochre `SampleTray`, the tops of the four `side_table` stands (`SampleStand`, `PadStand`, `ParcelStand`, `TrayStack/Stand`), `Tray1`-`5`, `TrayStack/Load1`-`5`, the orders `Chair`, the `BackLeftLamp` shade, `Folder1`-`3`, `Trolley`, `Arrow1`-`5`; plus `BoxA`-`C` for their stowed bodies; decor round and its fix round 1: `OutgoingPallet/SealedBox1`-`27` (tape and label panel), `PaperStore/Ream1`-`24` (kraft band), `PaperStore/Bin1`-`2` (`bin_stone`), the `PaperStore/StockStand` top, `OrderBoard/Board` (cork face, blank `Text`), `OrderBoard/JobCard1`-`8` (tab) and the `OrderBoard/BoardLamp` shade), 7 (the five bins, three lamps and `Cart`) and 8 (`Cart`, `Arrival/FloorLamp`, `ChairLeft`, `ChairRight`, `Waiting/FloorLamp`) and 10 (every prop its spec's Finishes table lists) | the floor sets surface material overrides on the GLB's own meshes, or hides one of them (floor 5's trolley load, the cart load on floors 7 and 8); see floors 2, 4, 5, 7, 8 and 10 below |
| a placed object scene and its `Model` | 3 (`Waiting/ChairLeft`, `Waiting/ChairRight`, `Arrival/CoatStand`, the three `ClerkChair`s, `LogDesk/Rug`, `Stock/Rug`, `Visitors/Rug`, `SignInDesk`, `QueueDesk`, `StockDesk`, `VisitorDesk`) | the floor sets cream linen on the chair seats, the coat and three rugs, and `paint_sage_dark` on the four desk tops (see floor 3 below) |
| a placed object scene | 3 (`CopyPoint/GuestCounter`, `VisitorCounter`, `CardCounter`; `Queue/GuestTray`, `Stock/CardTray`; `Visitors/VisitorTray`) | the floor sets each copy sheet's `Caption` (QUEUE, LOG, CARDS), enlarges the two holders' `CountPlate`s and titles the visitor kiosk VISITORS |

Turning Editable Children off reverts that node's children to the shared scene, so leave it on where it is.

### Object scenes

Each `.glb` in `features/world/assets/objects/` that a floor places gets one reusable scene in `features/world/scenes/objects/`, named after the GLB. Floors place these scenes, never the GLB directly.

| Child | What it is |
| --- | --- |
| `Model` | the GLB instance |
| `Body/Collision` | a `StaticBody3D` with one `BoxShape3D` around the mesh; small props that sit on furniture (`numeric_counter`, `guest_monitor`, `registration_counter`, `badge_stand`, `badge_stand_4`, `visitor_sheet`, `form_tray`, `form_token`, `number_token`, `guest_token`, `badge_token`, `visitor_token`, `paper_stack`, `paper_tray`, `storage_bin`, `parcel_token`, `file_folder`, `record_card`, `toolbox`, `table_plant`, `snapshot_camera`, `copy_sheet`, `sign_in_kiosk`, `guest_pass`, `paper_ream`, `pen_box`, `staple_box`) and flat decor (`rug`, `welcome_mat`) have none; `floor_spill` is flat but keeps a low blocking box, because it is an obstacle |
| `Text` | a `Label3D` on the board face, counter screen or token label anchor, in Fredoka with no outline. The shared scene shows a placeholder ("BOARD", "0", or empty); the floor sets the value |

| Scene | Asset ID | Faces |
| --- | --- | --- |
| `office_desk.tscn` | FUR-01 | the raised counter is on +Z (the visitor side); the drawers are on -Z (the staff side). `office_desk_counter_anchor` (0, 0.8825, 0.25) holds a counter display |
| `visitor_chair.tscn`, `office_chair.tscn` | FUR-02 | +Z (backrest on -Z) |
| `guest_armchair.tscn` | FUR-02 variant | floor 1 only: a cushioned tub armchair, +Z (backrest on -Z), inside the `visitor_chair` box; collision 0.48 × 0.79 × 0.50 at (0, 0.39, -0.02), the same as `visitor_chair.tscn`, so the C3 chairs keep their spots. C3 counts it by node name (`VisitorChairN`) |
| `display_board.tscn` | UI-01 | +Z |
| `numeric_counter.tscn` | UI-02 | +Z |
| `guest_monitor.tscn` | UI-02 variant | floor 2's sign-in monitor with a keyboard, 0.56 × 0.43 × 0.30, screen on +Z tilted back 30°, origin at the base centre; no collision. Two bold Fredoka `Label3D`s, `outline_size` 0, 3 mm in front of the screen and turned -30° about X: `Text`, the live number (amber, `font_size` 128, `pixel_size` 0.0021, two digits fit), and `Title` "GUESTS" (cream #f4ecd8, `font_size` 64, `pixel_size` 0.0011) |
| `copier_sorter.tscn` | UI-02 / copier variant | floor 3's copy machine (r5): an office copier with a three-bin sorter, 1.115 × 0.879 × 0.613 with its outline (z -0.259 to 0.354), origin at the base centre, front +Z. `copier_sorter_bin_1`-`3_anchor` at (-0.36 / 0 / 0.36, 0.62, 0.11) are the bin floor centres (tilted back 30°). Under the bins, a sage caption ledge sloped 30° toward the camera carries three cream plates (0.33 × 0.11 along the slope), centred on `copier_sorter_caption_1`-`3_anchor` at (-0.36 / 0 / 0.36, 0.569, 0.2925), turned -60° about X; `copier_sorter_cable_port_anchor` (0, 0.03, 0.23), `copier_sorter_lid_anchor` (-0.35, 0.86, -0.12). Collision 1.10 × 0.86 × 0.46 at (0, 0.43, 0); the outline reaches 0.05 deeper behind. No `Text`: the bins hold `copy_sheet`s. Not the same model as floor 14's copier |
| `copy_sheet.tscn` | UI-02 variant | one printed copy lying in a sorter bin, origin at the bin anchor; no collision (the floor adds a front panel). Two bold Fredoka `Label3D`s, `outline_size` 0, `double_sided` off: `Text`, the copied number, `screen_dark` #2a2b26, `font_size` 128, `pixel_size` 0.0024, "0", on `copy_sheet_text_anchor` (0, 0.0061, 0.0035) turned -60° about X (the sheet's face); `Caption` "COPY" (placeholder; the floor sets it), ink #5a3217, condensed bold Fredoka (`wght` 700, `wdth` 75), `font_size` 64, `pixel_size` 0.0018, at (0, -0.0484, 0.184) turned -60° about X like `Text`: when the sheet sits on a bin anchor, that is 3 mm out from the copier's matching caption plate. A floor names each sheet `<Kind>Counter` for a `<Kind>Tray`, so using it copies that tray's `<kind>s` once |
| `sign_in_kiosk.tscn` | UI-02 variant, drop spot | floor 3's sign-in tablet on a stem, 0.468 × 0.325 × 0.446 (z -0.322 to 0.124), tablet tilted back 60° to face the camera, origin at the base centre; no collision. `DropSpot1`-`3` face up at the GLB's drop anchors (-0.08 / 0 / 0.08, 0.02, 0.07) in the brass pass slot. `CountPlate` (a `Node3D` on `sign_in_kiosk_screen_anchor` (0, 0.190, -0.101), -60° about X) holds `Text`, 5 mm in front: cream #f4ecd8 bold Fredoka, `font_size` 128, `pixel_size` 0.00234, "0". `Title` "SIGN IN", cream, condensed bold Fredoka (`wght` 700, `wdth` 75), `font_size` 64, `pixel_size` 0.0021, -60° about X, 5 mm out from `sign_in_kiosk_title_anchor` (0, 0.2775, -0.253) on the header band. `sign_in_kiosk_cable_anchor` (0, 0.02, -0.12). A floor names it `<Kind>Tray` so it counts the passes tapped on it |
| `guest_pass.tscn` | PRP-01 | a square cream guest pass 0.105 × 0.011 × 0.105 with a dark QR square, lying face up, origin at the base centre; `Model` only, no collision |
| `snapshot_camera.tscn` | UI-02 variant | no floor places it since floor 3's revision 5 (kept until the user decides). Was floor 3's copy home: an instant camera 0.27 × 0.41 × 0.22, origin at the base centre, lens on -X (toward the holder on its left), a print standing up out of its top slot facing +Z; no collision (the floor adds a front panel). Two bold Fredoka `Label3D`s, `outline_size` 0, `double_sided` off, 5.5 mm in front of the print: `Text`, the copied number, cream #f4ecd8, `font_size` 128, `pixel_size` 0.0011, "0", centred on the picture window (0, 0.305); `Caption` "COPY", ink #5a3217, `font_size` 64, `pixel_size` 0.001, on the chin (0, 0.198). A floor names each camera `<Kind>Counter` beside a `<Kind>Tray`, so using it copies that tray's `<kind>s` once |
| `registration_desk.tscn` | FUR-01 variant | +Z; sage end on -X, flat top at y 0.60, finished on all four sides so two can form an L; collision 1.60 × 0.60 × 0.56 at y 0.30 |
| `registration_monitor.tscn` | UI-01 variant | floor 1's registration screen, 1.16 wide, on +Z tilted back 30°, origin at the foot's base centre; its front panel hangs 0.53 below the origin, over the desk front. `Body` is a thin panel in front of the desk, 1.45 × 0.50 × 0.02 at (-0.275, -0.33, 0.285), so the player can select the screen. Two bold Fredoka `Label3D`s in cream, `font_size` 128, turned -30° about X: `Title` "REGISTRATION" (`pixel_size` 0.00108) and `Caption` "COUNT" (0.00095) |
| `registration_counter.tscn` | UI-02 variant | the count window set into `registration_monitor`, same tilt, origin at the centre of its back face; no collision. `Text` is the live number (bold Fredoka, amber, `font_size` 128, `pixel_size` 0.0025) |
| `badge_stand.tscn` | drop spot | a 0.48 × 0.205 × 0.29 board tilted 45° with three hooks, front +Z, origin at the base centre. `DropSpot1`-`3` give placed badges their position and tilt; past three they stack, up to three deep. `CountPlate` (a half-size `registration_counter`) shows how many are on the stand; no collision |
| `visitor_sheet.tscn` | drop spot | a 0.48 × 0.122 × 0.29 clipboard tilted 17° with three sticker circles, front +Z, origin at the base centre. `DropSpot1`-`3` and `CountPlate` as on the stand; no collision |
| `number_token.tscn` | PRP-01 | +Z |
| `office_trolley.tscn` | OBS-02 | handle on -Z; flat slatted deck x ±0.24, z ±0.44 at y 0.205 native (0.3075 at floor 4's scale 1.5) |
| `badge_reader.tscn` | SEC-01 | a floor-standing pedestal reader, panel on +Z; collision 0.30 × 0.95 × 0.30 at y 0.475. No `Text`: the reader's light states belong to later floors' logic |
| `floor_arrow.tscn` | decor (a floor marking) | a flat painted chevron 0.50 × 0.004 × 0.36, tip on -Z, pivot at the bottom centre; no collision and no `Text` |
| `cardboard_box.tscn` | OBS-01 shape, used as decor | label on +Z |
| `rug.tscn`, `low_table.tscn`, `side_table.tscn`, `floor_lamp.tscn` | decor | long side along X; the low table's `low_table_top_anchor` is at y 0.30, the side table's `side_table_top_anchor` at y 0.40 |
| `paper_stack.tscn`, `paper_tray.tscn` | decor | +Z; the tray's `paper_tray_contents_anchor` is at y 0.02 |
| `refreshment_station.tscn` | decor | a closed sideboard with an urn, cups and a tea box, 1.20 × 0.95 × 0.40, front +Z, origin at the base centre; `refreshment_station_top_anchor` (0, 0.60, 0.05), top x 0.30 to 0.60 left clear for a napkin stack; collision 1.20 × 0.95 × 0.40 at y 0.475. Not interactive |
| `welcome_mat.tscn` | decor | a flat entrance mat 1.21 × 0.019 × 0.56, kraft field in a dark rubber border, origin at the base centre; no collision. `Title` is a bold Fredoka "WELCOME" in ink #5a3217 lying flat (-90° about X, top of the word toward -Z), 6 mm above `welcome_mat_title_anchor` (0, 0.016, 0), `font_size` 128, `pixel_size` 0.001728 (1.08 wide in the 1.13 field). Floor 4 used three as C3 drop spots up to its revision 4; revision 5 replaced them with the supply shelf rows and a `paper_tray` |
| `tower_model.tscn` | decor | a scale model of the ByteWorks tower on a plinth, 0.60 × 1.29 × 0.60, plaque on +Z (`tower_model_plaque_anchor` (0, 0.14, 0.294), no label yet); collision 0.60 × 1.30 × 0.60 at y 0.65 |
| `reception_counter.tscn` | FUR-01 variant | floor 2's one-piece reception counter, 3.20 × 0.605 × 0.56, front +Z, origin at the base centre, top at y 0.60 (`reception_counter_top_anchor`); white top with six blue front panels and grey ends baked in, so it needs no overrides; collision 3.20 × 0.60 × 0.56 at y 0.30 |
| `badge_stand_4.tscn` | drop spot | floor 1's badge stand widened to four hooks, 0.63 × 0.205 × 0.292, board tilted 45°, front +Z; `DropSpot1`-`4` at x ∓0.225 and ∓0.075, y 0.1085, z 0.0505; `CountPlate` (a half-size `registration_counter` at (0, 0.27, -0.12)) shows the count; no collision (floor 2 adds a front panel) |
| `form_tray.tscn` | drop spot | a visitor-form in-tray with five slots, 0.607 × 0.2415 × 0.287, front +Z; `DropSpot1`-`5` copied from the GLB's `form_tray_drop_N_anchor`s (sheet centres at y 0.1379, z -0.0321, the artist's lean), so a placed `form_token` stands in its slot; `CountPlate` at (0, 0.26, -0.12); no collision |
| `form_token.tscn` | PRP-01 | one visitor form, 0.143 × 0.0085 × 0.203, lying flat, header at +Z; `Model` only, no collision |
| `chair_dolly.tscn` | FUR-02 spare store | Facilities' platform dolly, 0.60 × 0.95 × 0.80, stack and tag on +Z, handle on -Z; the GLB's `Load1`-`Load6` (folded chairs) stay as named nodes, because the C3 code shows one per chair still on the dolly, and its `CaptionTab` is a cream tab on the handle's top bar. `CountPlate` (`registration_counter`, `Text` "0") clipped to the handle at (0, 0.79, -0.29), scale 0.75, shows `chairs`; `Caption` (Fredoka, ink #5a3217, `font_size` 64, `pixel_size` 0.0012, `outline_size` 0) reads "SET OUT" at (0, 0.995, -0.364), 6 mm in front of the tab. Collision 0.60 × 0.95 × 0.80 at y 0.475 |
| `step_ladder.tscn` | decor | an open A-frame step ladder 0.35 × 0.99 × 0.46 with a yellow repair tag, treads on +Z, origin at the floor centre between the feet; collision 0.36 × 1.00 × 0.50 at y 0.50 |
| `table_plant.tscn` | decor | a small potted plant 0.29 × 0.40 × 0.29, origin at the pot's base; it sits on `side_table_top_anchor`. `Model` only, no collision |
| `welcome_sign.tscn` | decor | a chalkboard A-frame 0.50 × 0.85 × 0.40, face on +Z leaning back 12°, arrow pointing +X; collision 0.50 × 0.85 × 0.40 at y 0.425. `Title` is a bold Fredoka "WELCOME" in cream #f4ecd8 (`font_size` 128, `pixel_size` 0.00064, 0.40 wide), turned -12° about X, 6 mm in front of `welcome_sign_title_anchor` (0, 0.675, 0.0424). No caption |
| `coat_stand.tscn` | decor | a pole on a round foot with six hooks, a sage coat and a terracotta scarf, 0.40 × 1.25 × 0.40, origin at the foot's centre; collision 0.24 × 1.25 × 0.24 at y 0.625 around the pole and coat (the foot's rim and the coat's front overhang it slightly) |
| `brochure_stand.tscn` | decor | a slim leaflet stand, 0.376 × 0.98 × 0.286, pockets on +Z, origin at the plinth's base centre; collision 0.40 × 1.00 × 0.30 at y 0.50 |
| `guest_token.tscn`, `badge_token.tscn`, `visitor_token.tscn` | PRP-01 | guest: an unsigned sign-in card with a signature line and a pen, standing and leaning back 30° toward +Z and up; badge: a flat ID card with a photo and a lanyard clip on -Z, face up; visitor: a flat round peel-off sticker with a tick, face up. No collision. `guest_token.tscn` and `badge_token.tscn` have an empty `Text` on the card; `visitor_token.tscn` has only `Model` |
| `storage_bin.tscn` | STO-02 | label panel on +Z; `storage_bin_contents_anchor` at y 0.018. No collision (it sits on furniture). `Text` is an ink Fredoka letter 6 mm in front of `storage_bin_label_anchor` (0, 0.10, 0.161), empty in the shared scene. Bin colours are the shared `bin_*.tres` materials in `features/world/resources/office/materials/`, set per instance on `storage_bin_body` surface 0 |
| `parcel_token.tscn` | PRP-01 | label on +Z; no collision; empty `Text` 6 mm in front of `parcel_token_label_anchor` |
| `work_table.tscn` | FUR-03 | long side along X; collision 1.62 × 0.64 × 0.82 at y 0.32 |
| `workbench.tscn` | FUR-03 variant | floor 4's packing bench (revision 8), built in `work_table`'s native frame: 1.62 × 0.82, butcher-block top at y 0.62, steel tube frame (`paint_steel_warm` #7b7d74 since fix round 1, matching `stock_shelving`), lower steel shelf (`workbench_shelf_anchor` y 0.205) with baked flattened cartons and bubble wrap, and a pegboard rail with tools on -Z (top y 0.93); a cutting mat on the top's +X half (x 0.25 to 0.75), the -X half empty (`workbench_clear_zone_anchor` (-0.40, 0.62, 0)); `workbench_top_anchor` (0, 0.62, 0). Collision 1.62 × 0.64 × 0.82 at (0, 0.32, 0), the same box as `work_table`'s; the rail and tools have none. Floors 5 and 7 keep `work_table` |
| `pallet.tscn` | OBS-01 base | long side along X; collision 1.01 × 0.14 × 0.81 at y 0.07 |
| `job_card.tscn` | PRP-01 | face +Z; no collision; two empty Fredoka `Label3D`s in ink #5a3217, `outline_size` 0: `Title` 6 mm in front of `job_card_title_anchor` (`font_size` 26) and `Text` 6 mm in front of `job_card_label_anchor` (`font_size` 44), both `pixel_size` 0.0011 |
| `office_cart.tscn` | OBS-02 | handle on -Z; collision 0.51 × 0.90 × 0.79 at (0, 0.445, -0.037); `office_cart_load` visible in the shared scene (floors hide it on their own instance) |
| `open_rack.tscn` | STO-02 | shelves open to +Z; collision 1.23 × 1.43 × 0.47 at y 0.715. Floor 4 uses one at scale 1.5 as the reserve rack (`BackStock/OpenRack`) with a wood override on `open_rack_body` surfaces 0 and 3; since revision 8 its folder shelf is a `stock_shelving` |
| `stock_shelving.tscn` | STO-02 variant | floor 4's metal stockroom shelving (revision 8, darker steel in fix round 1): boltless steel in `paint_steel_warm` #7b7d74, 1.65 × 1.90 × 0.55, front +Z, origin at the base centre; four L-angle posts with `rubber_dark` feet and an open X-braced back; five decks with tops at y 0.12, 0.58, 1.04, 1.50, 1.86 (`stock_shelving_deck_N_anchor`), each a separate mesh `stock_shelving_deck_N` whose surface 2 is a blank `paper_warm` label strip (0.80 × 0.06) on the lip for floors to recolour, the lip hanging 0.08 below the deck top; `stock_shelving_frame` holds the posts and braces. The decks' steel is 0.52 deep, front-flush. Collision 1.65 × 1.90 × 0.55 at (0, 0.95, 0). No `Text`. Since floor 4's revision 9 it is back-wall stock decor only: one unit, `DeliveryBay/StockShelving`, with its native blank strips and a few closed cartons and bins |
| `supply_shelf.tscn` | STO-02 variant | floor 4's three supply rows, rebuilt in revision 9 as a plain group (same UID and root `SupplyShelf`; no `Model`, no collider) that keeps the three row nodes and their `object_label`, `variable_key` and `hide_value_readout` (only floor 4 uses it, and a floor re-save once dropped them as instance overrides). Each row's `Row` is its own holder scene at the row origin, with its drop spots beside it: `StapleBoxTray` (-0.40, 0, -0.16), "Staple Bins", with `staple_bin_rack` and `DropSpot1`-`3` at (-0.26 / 0 / 0.26, 0.78, 0), one box per bin; `PenBoxTray` (0.40, 0, -0.20), "Pen Tray", with `pen_display_tray` and `DropSpot1` (0, 0.88, 0.08), `DropSpot2` (0, 0.93, -0.06), both tilted +20° about X like the tray's slot anchors; `ReamTray` (1.15, 0, -0.25), "Paper Cart", with `paper_cart` and `DropSpot1`-`5` at (∓0.015 alternating, 0.85 + 0.09 (n - 1), 0.07). All spots land items at scale 1.0 |
| `paper_cart.tscn` | STO-02 variant, C1 holder | floor 4's paper cart (revision 9): a small steel stock trolley, 0.577 × 0.89 × 0.50 (x -0.309 to 0.268, push handle on -X), origin at the base centre, front +Z; a cradle on top for the reams (`paper_cart_stack_anchor` (0, 0.85, 0.07), ream pitch 0.09) and a plum (`bin_plum`) front panel. Collision 0.62 × 0.89 × 0.50 at (-0.02, 0.445, 0). No `Text` |
| `pen_display_tray.tscn` | STO-02 variant, C3 holder | floor 4's pen tray (revision 9): a slim steel pedestal with a cobalt-rimmed display tray tilted 20° front-down, 0.46 × 1.00 × 0.37 (z -0.175 to 0.193); two slots, `pen_display_tray_slot_1_anchor` (0, 0.88, 0.08) and `_slot_2_anchor` (0, 0.93, -0.06), both rotated +20° about X. Collision 0.46 × 1.00 × 0.37 at (0, 0.50, 0.01). No `Text` |
| `staple_bin_rack.tscn` | STO-02 variant, C3 holder | floor 4's staple bins (revision 9): a low steel drawer cabinet with brass pulls and three open mustard bins on top, 0.78 × 0.95 × 0.32; `staple_bin_rack_bin_1_anchor` … `_bin_3_anchor` at (-0.26 / 0 / 0.26, 0.78, 0). Collision 0.78 × 0.95 × 0.32 at (0, 0.475, 0). No `Text` |
| `folder_rack.tscn` | STO-02 variant, C4 holder | floor 4's folder rack (revision 9): a wood cascade cradle (`wood_warm`, `wood_ink_trim` edges) tilted 20° front-down on a steel pedestal, 0.75 × 0.934 × 0.36, sitting behind its origin (z -0.231 to 0.128); two columns, `folder_rack_column_1_anchor` (-0.17, 0.85, 0) and `_column_2_anchor` (0.17, 0.85, 0), rotated +20° about X; layer pitch 0.0357 up and 0.013 forward. Collision 0.75 × 0.934 × 0.36 at (0, 0.467, -0.052). No `Text`. Floor 4's `FolderTray` places it with floor-owned `DropSpot1`-`7` |
| `paper_ream.tscn` | PRP-01 | a wrapped ream of bond paper 0.42 × 0.09 × 0.31 (rebuilt in floor 4's revision 9, size baked in), white `paper_warm` wrap with folded ends and a 0.08 plum band round the middle (surface 1, `bin_plum`), flat top for stacking (`paper_ream_top_anchor` y 0.09); `Model` only, no collision, no label. Floor 5 also places it |
| `pen_box.tscn` | PRP-01 | a box of pens 0.36 × 0.07 × 0.14 (rebuilt in floor 4's revision 9), long side along X, cobalt with a `glass_pale` lid window over six pen caps (`pen_box_top_anchor` y 0.07); `Model` only, no collision, no label |
| `staple_box.tscn` | PRP-01 | a box of staples 0.20 × 0.17 × 0.17 (rebuilt in floor 4's revision 9), mustard with a raised ink staple graphic on +Z and top (`staple_box_top_anchor` y 0.17); `Model` only, no collision, no label |
| `filing_cabinet.tscn`, `file_folder.tscn` | STO-01, decor | drawers and folder face on +Z; the cabinet has collision, the folder none |
| `floor_planter.tscn` | decor | square pot, the planter for the arched-shell floors, which have no shell planters; collision 0.50 × 1.00 × 0.50 at y 0.50 |
| `office_pier.tscn` | decor | a free-standing capped pier; collision 0.56 × 4.29 × 0.56 at y 2.145. Its mesh names the shell's `Office_Pilaster` (surface 0), `Office_Trim` (1) and `Office_ArchStone` (2); a floor sets those three `.tres` from `features/world/resources/office/materials/` as surface overrides on `office_pier_body`, so the piers match the wall pilasters and follow later edits to those files |
| `cardboard_box_open.tscn` | OBS-01, open | flaps folded out, label panel on +Z; `cardboard_box_open_contents_anchor` at y 0.016; collision 0.71 × 0.34 × 0.63 at y 0.16. `Text` is an empty ink Fredoka letter 6 mm in front of `cardboard_box_open_label_anchor` (0.10, 0.12, 0.186). From the preview camera the front flap hides that panel; floor 5 (revision 2) leaves every box's `Text` blank and names the boxes by hover label |
| `storage_shelf.tscn` | decor | shelves open to +Z; collision 1.06 × 1.52 × 0.41 at y 0.75; top tier `storage_shelf_shelf_4_anchor` at y 1.107 |
| `photocopier.tscn` | decor | cabinet copier, drawer and control panel on +Z; collision 1.20 × 1.25 × 0.60 at y 0.625. Its panel is never lit. Floor 5 lists it as an interactive (the copy station, "Photocopier"); the shared scene has no metadata |
| `flat_pack_stock.tscn` | OBS-01 stock | floor 5's flat-pack box stock, 1.00 × 0.95 × 0.45, front +Z, origin at the base centre: a `wood_warm` rack with three kraft box blanks on edge, the GLB's own `Load1` (back, tallest), `Load2`, `Load3` (front) meshes, so spare-store code that hides `Load*` above the count hides the front blank first. `Body/Collision` 1.00 × 0.95 × 0.45 at y 0.475. No `Text`, no accent |
| `emergency_light.tscn` | OBS-04 | a wall fixture, lamps on +Z, back at z 0 (0.37 × 0.31 × 0.13); no collision (above head height) and no `Text`. The floor adds its own `Glow` light |
| `gate_section.tscn` | SEC-02 | arm along +X, label anchors ±Z, `next_section_anchor` at +1.20. `Body` has two boxes rather than one, so an open gate leaves the lane free: `PostCollision` 0.23 × 0.89 × 0.38 at (-0.595, 0.445, 0), always on, and `ArmCollision` 1.00 × 0.36 × 0.06 at (-0.01, 0.51, 0), which puzzle code disables while the gate is open. The arm is the GLB's own `gate_section_arm` node with its origin on the hinge (local x -0.51): turn it +90° about Y to open it toward -Z. No `Text` yet |
| `gate_end_post.tscn` | SEC-02 | the arm's catch post, placed at the next section's post spot (+0.60 native); collision 0.22 × 0.89 × 0.38 at y 0.445; no `Text` |
| `scanner_gate.tscn` | SEC-02 variant | floor 10's walk-through scanner, 2.13 × 2.48 × 0.85 at scale 1, a rounded arch, origin on the floor at the centre, front +Z. `Body` has `LeftCollision` and `RightCollision`, each 0.34 × 2.26 × 0.56 at (±0.895, 1.13, 0), and `ArmCollision` 1.45 × 1.08 × 0.08 at (0, 0.54, 0), floor to arm top so the player cannot pass under it; the header has none. To open it: turn `Model/scanner_gate_arm` +90° about Y (toward -Z), disable `ArmCollision` and clear the lights' override so they show the baked `yes_green`. `Model/scanner_gate_body` surface 2 is `lane_trim`, `Model/scanner_gate_lights` surface 0 is the light. `Text` is the count digit on the lower row of the sign, tilted 45° up to the camera, at (0, 2.1173, 0.4291) (`font_size` 128, `pixel_size` 0.0033, `outline_size` 22, scaled 0.65). `LaneWord` is the lettering above the count, same tilt, at (-0.003, 2.3382, 0.1996) (`font_size` 128, `pixel_size` 0.0033, `outline_size` 20, letter spacing 6, scaled 0.83); the floor sets its text and colour |
| `cubicle_partition.tscn` | decor | a 1.40 × 0.80 × 0.04 cream screen in a dark frame with a brass cap rail, origin at the base centre, two feet on +Z (turn +Z toward the desk); collision 1.40 × 0.80 × 0.04 at y 0.40 |
| `cubicle_workstation.tscn` | FUR-01, FUR-02, decor | a composite, not a GLB scene: `Desk` (`office_desk`) at the origin facing +Z, `Chair` (`office_chair`) at (0, 0, -0.55), `PartitionBack` (`cubicle_partition`) at (-0.04, 0, -0.92), `PartitionSide` turned 90° at (-0.76, 0, -0.27), `DeskPlant` (`table_plant`) at (0.40, 0.63, -0.05) and a `SeatPoint` `Marker3D` at (0, 0.08, -0.5333) where a seated coworker goes. The children keep their own bodies; the chair tucks under the desk. |
| `laptop.tscn` | decor | an open cream laptop 0.37 × 0.24 × 0.29, screen and keys on -Z, origin at the base centre; on `office_desk` at local (0, 0.62, -0.14) its lid stays below the ledge. No collision |
| `barrier_panel.tscn` | decor | a 1.90 × 1.10 × 0.12 waist-high panel, origin at the base centre, chainable through `barrier_panel_next_panel_anchor` (+1.90, 0, 0); collision 1.90 × 1.10 × 0.12 at y 0.55. Its `Office_ThemeTrim` stripe is baked into the GLB in floor 9's blue: any other floor overrides surface 3 with its own `theme_trim` |
| `security_door.tscn` | decor | a reinforced door, not interactive; 1.20 × 2.20 × 0.15, origin at the bottom centre of the back face, front +Z; collision 1.20 × 2.20 × 0.15 at (0, 1.10, 0.075). Its `Office_ThemeTrim` band is baked into the GLB in floor 9's blue: any other floor overrides surface 3 with its own `theme_trim` |
| `record_card.tscn` | PRP-01 | a stock card, face +Z, origin at the bottom edge (turn it -90° about X to lay it face up); no collision; an empty ink Fredoka `Text` 6 mm in front of `record_card_label_anchor` (0, 0.125, 0.007), `font_size` 56, `pixel_size` 0.0011 |
| `floor_spill.tscn` | OBS-03 | a flat puddle 1.09 × 0.01 × 0.61, long side along X; a low blocking collision 1.0 × 0.2 × 0.55 at (0.02, 0.1, 0) over the puddle's core so the player walks round it. No `Text` |
| `wet_floor_sign.tscn` | OBS-03, decor | a yellow A-frame caution sign 0.30 × 0.55 × 0.30, pictogram panel on +Z, pivot at the bottom centre; collision 0.30 × 0.55 × 0.30 at (0, 0.275, 0). No `Text` |
| `toolbox.tscn` | decor | an open tool tote, 0.40 × 0.295 × 0.21, long side along X, the rag on +Z, origin at the bottom centre; `Model` only, no collision (it sits on the cart) |

The props already use the warm wood, kraft and brass materials, so floor 1 overrides only its two rug borders (see its `Props` table). A floor that needs a different finish sets a material override on its own instance, not in the shared scene: floor 2 turns on Editable Children for the instance and for its `Model`, and sets `surface_material_override/<n>` on the GLB's `MeshInstance3D` nodes, with the floor's own `StandardMaterial3D` sub-resources.

Each floor's full layout, with its measurements, routes and open questions, is a spec in `docs/design/rooms/floor_NN_<slug>.md`. Run `/team-room <floor>` to design and build one: the `interior-designer` writes the spec following `docs/design/interior-style-guide.md`, the `set-dresser` builds it after approval, and the `room-critic` scores it. Both use the tools in `tools/world/` (`measure_room.gd`, `measure_objects.gd`, `render_floor.gd`).

Floor 1 (`Props` in `floor_01_guest_area.tscn`, spec `docs/design/rooms/floor_01_guest_area.md`):

Every group is scaled 1.5; positions are the group origins in world space.

| Group | Contents | Position |
| --- | --- | --- |
| `Register` | the registration station: `RegistrationDesk`; `GuestTray` (`registration_monitor`, prompt "Registration"), which does the C1 check when used with empty hands; `NumericCounter` (`registration_counter`, its `Text` "--" until the first count, Editable Children). With `Reception` it forms one straight run, x -5.7 to -0.9, facing the camera | by the lift, (-4.5, 0, -0.95) |
| `Reception` | `OfficeDesk`, a second `registration_desk` at 0°, meeting the station's right end flush at x -3.3 (sage end on its left); on its top, side by side from the left after `TokenSupply/BadgeToken`: the empty holder `BadgeTray` (C2, `badge_stand`, prompt "Badge Stand") at local (-0.265, 0.602, 0) and `VisitorTray` (C4, `visitor_sheet`, prompt "Sign-in Sheet") at (0.265, 0.60, 0). Each holder has a floor-owned `Body` with one `FrontCollision` panel (0.52 × 0.5 × 0.02 at (0, -0.32, 0.29)) across its own stretch of the counter front, so it is picked face-on | (-2.1, 0, -0.95) |
| `TokenSupply` | `BadgeToken` left of the stand, at the counter's left end on the sage inlay, at local (-0.665, 0.602, 0), and `VisitorToken` right of the sheet at (0.665, 0.60, 0), at the run's right end. Both have the metadata `endless_supply = true`: taking one leaves it in place, so the player can take as many as they like. Each has a floor-owned `Body` with a `FrontCollision` panel (0.26 × 0.5 × 0.02 at (0, -0.32, 0.29)); `VisitorToken` also has an `EndCollision` (0.02 × 0.5 × 0.56 at (0.145, -0.32, 0)) on the run's right end. Every holder starts empty | (-2.1, 0, -0.95) |
| `RegisterLamps` | `LampLeft` and `LampRight` (`floor_lamp`) behind the station, framing it at local x ∓0.9 (world x -5.85 and -3.15) | (-4.5, 0, -1.7) |
| `Welcome` | `WelcomeMat` (`welcome_mat`, "WELCOME" lying flat) at the lift landing, right of the player's start so the word stays clear of the player; mat x -5.65 to -3.85, z 0.13 to 0.97 | (-4.75, 0, 0.55) |
| `Cloakroom` | in the open back-left floor between the back planters and the registration lamps: `CloakMat` (`rug` scaled 0.55 × 0.5, kraft border, x -5.72 to -3.48, z -3.78 to -2.42), `CoatStand` at local (-0.5, 0, 0) (world (-5.35, 0, -3.1)) and `BrochureStand` at (0.43, 0, 0) (world (-3.955, 0, -3.1)), clear of `LampRight`'s shade, on one axis | (-4.6, 0, -3.1) |
| `Seating` | sage `Rug` at y 0 (its top, 0.037, is above the lounge shell's floor tiles at y 0.008); `VisitorChair1`-`8` for C3, all `guest_armchair` (revision 13): only `VisitorChair1` shows at the start. Using it counts it, then sets out `2`-`8` one at a time with a short drop (none with `reduce_motion`); using one of those puts it away. `2`-`8` are hidden and have the metadata `spare_prop = true`; `SideTable` with `LeafletStack1` at the back end; `FloorLamp` and `FloorLamp2` in the back corners; `LowTable` in the middle with `MagazineStack1` and `MagazineStack2` (turned 90°) | (2.6, 0, 0.4) |
| `Refreshments` | `RefreshmentStation` centred under the lesson board, `NapkinStack` (`paper_stack`) on its right end at (0.42, 0.6, 0.05), `RecyclingBin` (`storage_bin`, empty `Text`, no collision) at (0.85, 0, 0) | (0, 0, -4.6) |
| `Showcase` | `Bookcase` (`storage_shelf`) against the back wall with `ReportBinder1`-`2` (`file_folder`, turned 90°) on the third shelf and `ShelfLeaflets` on the second; `TowerModel` (`tower_model`) at local (0, 0, 1.3), world (4.05, 0, -2.65). | (4.05, 0, -4.6) |
| `FrontPlants` | `SideTableLeft` and `SideTableRight` (`side_table`) either side of RUN at local x ∓2 (world x -3.5 and 2.5, centred on RUN at x -0.5), each with a `table_plant` (`PlantLeft`, `PlantRight`) on its top | (-0.5, 0, 2.9) |
| `Obstacle` | `OfficeTrolley` turned 90° (handle toward the lift) across the left lift door, leaving 0.82 m clear at the right door; `DeliveryBox` with `DeliveryNote` beside it, world (-5.3, 0, 2.15) | (-5.9, 0, 1.4) |

The lounge `Rug` and the `CloakMat` override the rug's `paper_warm` border (`rug_body` surface 1) with a floor-owned `kraft_body` #b98a52 material, through Editable Children on each instance and its `Model`.

The floor also moves the shell's `RunConsole` to (-0.5, 0, 2.9) by overriding its transform. A node's prompt name comes from its name unless the floor sets the metadata value `object_label`, as floor 1 does for the screen, the stand and the sheet.

`features/world/tests/unit/objects/test_floor_01_props.gd` checks the counts of chairs, tokens, holders, station pieces and the decor (no cubicle pieces), that the chairs face each other, the positions, texts and prompt names, the lift gap (at least 0.80 m) and that the trolley covers the left door, and that no collision box leaves the usable area or overlaps another. It is a headless `SceneTree` script, not a GUT test, so CI does not run it: run it by hand after changing floor 1's `Props` or the object scenes it uses:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_01_props.gd
```

It prints `PASS` and exits 0, or lists each failure and exits 1.

Floor 2 (`Props` in `floor_02_reception_desk.tscn`, spec `docs/design/rooms/floor_02_reception_desk.md`, revision 4):

Every group is scaled 1.5 except `Refreshments` (1.25) and `FloorMarkings` (1); positions are the group origins in world space. `OperationsManager` sits at the floor root (the r2 scene had it under a duplicate `RoomShellLounge/WallCollision2`, now deleted).

| Group | Contents | Position |
| --- | --- | --- |
| `Reception` | `Counter`, one continuous `reception_counter` (3.20 native, x -2.4 to 2.4 placed) at local (0, 0, 0), which replaced the two pushed-together desks; Ana's `ReceptionChair` (`office_chair`, local (0, 0, -0.5667)) and `ReceptionLaptop` (`laptop`, on the back strip); `LampLeft` and `LampRight` (`floor_lamp`, cream shades) at local (∓1.7, 0, -0.6), world (∓2.55, 0, -2.9), a matched pair framing the counter behind its back corners (r3 fix round). At the counter's front edge, evenly spaced at 0.6 native along the top, each with a floor-owned `Body/FrontCollision` panel across its own stretch of the front (0.685 for the holders, 0.59 for the others): `BadgeTray` (C2, `badge_stand_4`, prompt "Badge Stand", local (-1.2, 0.6, 0.125)); `BadgeToken` (endless badge supply, "Badges", at the front lip, (-0.6, 0.6, 0.17)); `GuestCounter` (C1, `guest_monitor`, (0, 0.6, 0.12)); `FormToken` (endless form pad, "Visitor Forms Pad", at the front lip, (0.6, 0.6, 0.17)); `FormTray` (C4, `form_tray`, "Visitor Forms", (1.2, 0.6, 0.125)). The two holders' count plates show `badges` and `forms` | centre, (0, 0, -2.0) |
| `CheckIn` | `DisplayBoard` reading "VISITOR CHECK-IN" (Editable Children) and `BadgeReader` (SEC-01, a gate toggle) at its right foot, local (0.8, 0, 0.1) | left, (-4.65, 0, -2.0) |
| `Waiting` | blue `Rug` turned 90°; `VisitorChair1`-`6` in two columns facing -X (1-3 at local x 0.5, 4-6 at -0.3; z -0.4, 0.2, 0.8), all hidden spares (`spare_prop`) at the start; `WaitingTable` with `TablePlant` (`table_plant`, decor) on its top at local (0, 0.3, -1.1), world (4.25, 0.45, -2.65) (r4: replaced `ChairCounter`); `ChairDolly` (`chair_dolly`, "Facilities Dolly", local (0, 0, 2.0667), world (4.25, 0, 2.1), on RUN's z): using it sets out the next chair, its `Load1`-`Load6` show the chairs still folded on it, and its `CountPlate` under the "SET OUT" tab is C3's `chairs` home | right, (4.25, 0, -1.0) |
| `Arrivals` | `CoatStand` (`coat_stand`) at the lift landing's front, on RUN's z | (-4.75, 0, 2.1) |
| `Refreshments` | `RefreshmentStation` in the back-right niche between the snake and bush planters, scale 1.25 | (4.15, 0, -4.7) |
| `BackOffice` | `FormsCabinet` (`filing_cabinet`, white), straight behind the form in-tray | (1.8, 0, -4.545) |
| `SignRepair` | `StepLadder` (`step_ladder`, at local z 0.02) and `Toolbox` (local (0.5, 0, -0.1)) under the flickering company sign | (-2.0, 0, -4.6) |
| `FloorMarkings` | the obstacle's path, ten flat `floor_arrow`s in the floor blue, 0.8 m apart with a 1.0 m step at the corner (`Arrow7` at x -1.0 to `Arrow8` at x 0), always on (the flicker stays on the company sign): `Arrow1`-`7` along z 0.9 from x -5.8 (1.0 m inside the lift) to -1.0, turned -90° so the tips point +X; `Arrow8`-`10` up the centre line at z 0.9, 0.1 and -0.7, unturned so the tips point -Z at the counter. They lie at y 0.0085, 0.5 mm above the lounge shell's tiles (top y 0.008), not the spec's 0.01, so they do not float | (0, 0, 0), scale 1 |

`interactive_objects` holds 13 paths: the five counter pieces, the reader, the dolly and the six chairs (revision 4 removed `ChairCounter`). The floor-owned finishes are `StandardMaterial3D` sub-resources in the floor scene (roughness 0.9, except the floor blue), set as surface material overrides on the GLB meshes:

| Instance | Mesh and surface | Material |
| --- | --- | --- |
| `Counter` | none: `reception_counter.glb` carries the floor's finishes itself (`counter_white`, `paint_lobby_blue_light` #8cbcef front panels, `paint_cool_grey` ends) | - |
| `Rug` | `rug_body` 0 (`cloth_sage`) | `paint_lobby_blue_floor` #3a5672: a darker floor-only blue, because #668db0 washed out to pale blue on the floor in the afternoon sun |
| `LampLeft`, `LampRight` | `floor_lamp_body` 2 (`cloth_sage`) | `paper_warm` #f4ecd8 |
| `Arrow1`-`10` | `floor_arrow_body` 0 (`paint_lobby_blue`, the fill); surface 1 (`ink_outline`) keeps its own material | `paint_lobby_blue_floor` #3a5672 |
| `RefreshmentStation` | `refreshment_station_body` 4 (`paint_sage_accent`) | `paper_warm` #f4ecd8 |
| `FormsCabinet` | `filing_cabinet_body` 2 and `filing_cabinet_drawer_1`-`3` 0 (`paint_sage`) | `counter_white` #eef1f5 |
| | `filing_cabinet_body` 3 and `filing_cabinet_drawer_1`-`3` 2 (`paint_sage_dark`) | `paint_cool_grey` #aab4bf |

The nested drawer overrides are written by path only (no `parent_id_path`), because the GLB's inner node ids are not known outside the editor.

`features/world/tests/unit/objects/test_floor_02_props.gd` checks the counts by scene (one reception counter, no registration desks, two counter lamps, six visitor chairs, Ana's one office chair, one endless badge and form supply, the four-hook stand and the in-tray, the dolly, the decor, no office desks, paper trays or cubicle pieces); that Hana, the cubicle, the r2 counters, label, badge table and notice, and `WallCollision2` are gone; Ana's spot, scale, pose and facing; every position, the ten arrows and the chairs facing -X; that the five counter pieces stand side by side in order, each with `Body/FrontCollision`; the holders' drop spots and count plates, the endless supplies, the hidden spare chairs and the dolly's six loads; that the counter lamps mirror each other about x 0 and the dolly keeps 0.45 m from the rug; the texts, and that only the four homes show a number; `interactive_objects` and the `Flicker` track; and that every collision box stays inside the usable area, overlaps no other box (except the counter with its front panels), the shell planters, pilaster feet, living wall and lift landing, stays off the arrow path, and leaves each chair 0.45 m of leg room. Like floor 1's, it is a headless `SceneTree` script that CI does not run:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_02_props.gd
```

Floor 3 (`Props` in `floor_03_visitor_log_nook.tscn`, spec `docs/design/rooms/floor_03_visitor_log_nook.md`, revision 6, "The Visitor Corner": the revision 5 fix round's "Copy Point" with three seated clerks, plus a self-service visitor kiosk by the lift):

Every group is scaled 1.5 except `CopyPoint` (1.875), `Archive` (1.25) and `Cable`, `Arrival`, `Waiting`, `RightWall`, `FrontRight`, `Planters` and `Staff` (scale 1); positions are the group origins in world space. `Pip` (`pip.tscn`, scale 1.34, facing +Z) stands at the floor root at (0.75, 0, 2.6), right of the shell's `RunConsole` at (0, 0, 2.1).

Three identical `registration_desk` stations each sit on a rug (`rug`, child scale (0.75, 1, 0.8), local (0, 0, -0.175)) and hold a holder at local (-0.48, 0.6, 0.05) and an endless supply at (0.48, 0.6, 0.1), each with a floor-owned `Body/FrontCollision` (0.46 × 0.5 × 0.02 at piece-local (0, -0.32, 0.24), supplies (0, -0.32, 0.19)). Each station is staffed, as floor 2's Ana is: `ClerkLaptop` (`laptop`, unturned, its lid back to the camera) at local (0.12, 0.602, -0.10) between holder and supply, `ClerkChair` (`office_chair`, unturned) at (0.12, 0, -0.5667), 0.07 m behind the desk, and a `random_coworker` under `Staff` at the chair's world position + (0, 0.12, 0.05). One `copier_sorter` copies all three counts: each of its bins holds a `copy_sheet` with its own `Body/FrontCollision` (0.34 × 0.5 × 0.02 at sheet-local (0, -0.25, 0.25), 0.6375 m wide placed, just in front of the caption ledge). The kiosk screen, the two count plates and the three sheets all start at "0".

| Group | Contents | Position |
| --- | --- | --- |
| `CopyPoint` | the focal point under the floor board, scale 1.875: `Copier` (`copier_sorter`); on its bin anchors, left to right, `GuestCounter` ("Queue Copy", `Caption` QUEUE), `VisitorCounter` ("Log Copy", LOG) and `CardCounter` ("Cards Copy", CARDS), all `copy_sheet`, at local (-0.36 / 0 / 0.36, 0.62, 0.11), each caption on the copier's caption plate; `CopyPaper` (`paper_stack`) on the lid at (-0.35, 0.86, -0.12) | centre back, (0, 0, -4.30) |
| `Cable` | both kiosk-to-copier links, floor-owned `MeshInstance3D` `BoxMesh` strips in `wood_ink_trim` #5a3a22. Sign-in kiosk: `KioskRun` (0.04 × 0.015 × 0.31 at (-0.72, 0.918, -1.11)), `DeskRun` (0.76 × 0.015 × 0.04 at (-0.36, 0.918, -1.245)), `Drop` down the desk back (0.04 × 0.91 × 0.015 at (0, 0.455, -1.28)) and `FloorRun` on the centre line (0.04 × 0.015 × 2.58 at (0, 0.018, -2.58)) under the rug and chair into the copier base. Visitor kiosk (r6): `VisitorKioskRun` (0.04 × 0.015 × 0.28 at (-4.73, 0.735, 2.43)), `VisitorDeskRun` (1.37 × 0.015 × 0.04 at (-4.065, 0.735, 2.29)), `VisitorDrop` (0.04 × 0.72 × 0.02 at (-3.40, 0.36, 2.25)), `VisitorFloorRun` (0.04 × 0.015 × 6.0 at (-3.40, 0.018, -0.75), under the visitor rug and the queue rug and desk) and `VisitorBackRun` (3.42 × 0.015 × 0.04 at (-1.71, 0.018, -3.75)) meeting `FloorRun` in front of the copier port. No collision | (0, 0, 0) |
| `LogDesk` | cream `Rug`; `SignInDesk` (`registration_desk`); `SignInTray` (C1, `sign_in_kiosk`, "Sign-in Kiosk", `code_variable` {1: "signed"}), `SignInToken` (endless `guest_pass`, "Guest Passes"); `ClerkChair`, `ClerkLaptop` | centre, (0, 0, -0.85) |
| `Visitors` | the self-service visitor corner (r6), no clerk: cream `Rug` at local (0, 0, 0.2133), scale (0.70, 1, 0.75); `VisitorDesk` (`registration_desk`, child scale 0.8, 1.2 placed); `VisitorTray` (C4, `sign_in_kiosk`, "Visitor Kiosk", `code_variable` {4: "visitors"}, `Title` "VISITORS" at `pixel_size` 0.00168) at local (-0.32, 0.485, 0.10) and `VisitorToken` (endless `visitor_token`, "Visitor Stickers") at (0.38, 0.485, 0.0667), each with a `Body/FrontCollision` (`BoxShape3D_front_station` at piece-local (0, -0.20, 0.13) and (0, -0.20, 0.1633), both front faces at world z 2.96) | front left, (-4.25, 0, 2.60) |
| `Spill` | the obstacle: `FloorSpill` (`floor_spill`) turned 90°, long side along z, covering x -2.40 to -1.49, z -0.85 to 0.79 beside the sign-in desk's left end, its edge under the sign-in rug; `WetFloorSign` standing in its front edge at world (-1.95, 0, 0.6). Together they cross every straight line from the lift landing to the kiosk's front, and leave 0.34 m (less than the player) at the desk's end. Always there | (-1.95, 0, 0) |
| `Queue` | sage `Rug`; `QueueDesk` (`registration_desk`); `GuestTray` (C3, `badge_stand_4`, "Waiting Hooks"), `GuestToken` (endless `badge_token`, "Waiting Badges"); `ClerkChair`, `ClerkLaptop`; `FloorLamp` at local (-0.8, 0, -0.5) | left, (-4.5, 0, -1.25) |
| `Stock` | cream `Rug` running back to the cabinets; `StockDesk` (`registration_desk`) centred on the cabinets; `CardTray` (C2, `form_tray`, "Card Stock"), `CardToken` (endless `form_token`, "Fresh Pack"); `ClerkChair`, `ClerkLaptop`; `FloorLamp` at local (0.8, 0, -0.6667) | back right, (4.9, 0, -2.70) |
| `Archive` | `Shelf` (`storage_shelf`) in the back-left corner, `Folder` (`file_folder`) on shelf 3 at (-0.2, 0.777, 0), `Papers` (`paper_stack`) on shelf 2 at (0.2, 0.447, 0) | back left, (-4.9, 0, -4.70) |
| `Arrival` | `CoatStand` (`coat_stand`, scale 1.5) beside the lift at (-6.35, 0, -0.25) | (0, 0, 0) |
| `Waiting` | `ChairLeft` and `ChairRight` (`visitor_chair`, scale 1.5, turned 90° to face +X) along the front-left wall at (-6.15, 0, 2.25) and (-6.15, 0, 3.05) | (0, 0, 0) |
| `RightWall` | `Planter` (`floor_planter`) at (6.2, 0, -1.0) | (0, 0, 0) |
| `Records` | `CabinetLeft` and `CabinetRight` (`filing_cabinet`, local x ±0.26) against the back wall, `CabinetFolder` and `CabinetPapers` on top, `Box` (`cardboard_box`) turned 90° beside them at local (-0.8, 0, -0.05) | back right, (4.9, 0, -4.55) |
| `FrontRight` | `FloorLamp` (`floor_lamp`, scale 1.5) at (6.1, 0, 0.75) and `CornerFrontRight` (`floor_planter`) at (6.2, 0, 3.85) | (0, 0, 0) |
| `Planters` | `CornerBushLeft` (-6.2, 0, -4.55), `CornerFrontLeft` (-6.2, 0, 3.85) and `SignInRight` (1.95, 0, -0.85) at the sign-in desk's right end (`floor_planter`) | (0, 0, 0) |
| `Staff` | three `random_coworker`s (`features/world/scenes/npcs/random_coworker.tscn`), scale 1.34, `seated` and `using_computer` true, in this order (seeded looks are cast in tree order): `SignInClerk` (Woman, `look_seed` 6465, `accessory_1` None) at (0.18, 0.12, -1.65), `QueueClerk` (Man, 6466) at (-4.32, 0.12, -2.05), `StockClerk` (Woman, 6467) at (5.08, 0.12, -3.50). No collision | (0, 0, 0) |

The visitor kiosk is named `VisitorTray`, so the concept code treats it as a tray that owns `visitors`; the staff kiosk is `SignInTray` and owns `signed` in C1 through its `code_variable`. Each sheet's name mirrors a holder's (`GuestCounter` for `GuestTray`, `VisitorCounter` for `VisitorTray`, `CardCounter` for `CardTray`), so using it copies `guests`, `visitors` or `cards` once; the LOG sheet's C1 copy of the sign-in kiosk needs the gameplay-engineer's per-challenge copy source (spec r6, option A). `interactive_objects` holds twelve pieces: the sign-in pair, the visitor pair, the stock and queue pairs, the three bins and `CopyPaper`. The visitor pair must come before the bins: a sheet copies the first object registered under its key, and `VisitorCounter`'s own key is also `visitors`. Revision 5 removed the three `snapshot_camera`s, the `office_desk`, the r4 clerk chair, the visitor sheet, the sticker pad and the desk's paper stack; the fix round moved the two waiting chairs from behind the queue desk to `Waiting`.

Floor-only overrides, through Editable Children:

| Instance | Override | Value |
| --- | --- | --- |
| `Waiting/ChairLeft`, `ChairRight` | `visitor_chair_body` surface 3 (`cloth_terracotta`) | `cloth_cream_linen` #e6dbc0 (roughness 0.9), a floor-owned sub-resource |
| `Arrival/CoatStand` | `coat_stand_body` surface 4 (`cloth_terracotta`, the coat) | `cloth_cream_linen` |
| `LogDesk/Rug`, `Stock/Rug`, `Visitors/Rug` | `rug_body` surfaces 0 and 1 | `cloth_cream_linen` and `wood_ink_trim` #5a3a22; `Queue/Rug` stays sage |
| `LogDesk/SignInDesk`, `Queue/QueueDesk`, `Stock/StockDesk`, `Visitors/VisitorDesk` | `registration_desk_body` surface 2 (`wood_warm`, top and carcass) | `paint_sage_dark` #66755a (roughness 0.9), a floor-owned sub-resource |
| `Visitors/VisitorTray` | `Title` text and `pixel_size` | "VISITORS", 0.00168 |
| `LogDesk/ClerkChair`, `Queue/ClerkChair`, `Stock/ClerkChair` | `office_chair_seat` surface 2 (`cloth_teal`) | `cloth_cream_linen` |
| `CopyPoint/GuestCounter`, `VisitorCounter`, `CardCounter` | `Caption` text | QUEUE, LOG, CARDS |
| `Queue/GuestTray`, `Stock/CardTray` | `CountPlate` transform | scale 1.0 at (0, 0.38, -0.16), floor 3 only, so the plate clears the hooks and the digits read about 18 px cap at the overview camera |

`features/world/tests/unit/objects/test_floor_03_props.gd` checks:
- the counts by scene: one `copier_sorter`, three `copy_sheet`s, two `sign_in_kiosk`s, one `guest_pass` and one `visitor_token`, four `registration_desk`s and `rug`s, three `office_chair`s and `laptop`s, three lamps, five planters, the decor, and no `snapshot_camera`, `office_desk`, `visitor_sheet` or `numeric_counter`; that the r4 desk, paper stack and cameras, the old `Queue/ChairLeft` and `ChairRight` and the old `LogDesk/VisitorTray` and `VisitorToken` names are gone;
- every position, including the clerks, chairs, laptops, rugs, lamps and the `Visitors` group; the copier's scale 1.875; the waiting chairs facing +X; Pip's scene, scale and facing; and the nine cream linen overrides;
- the visitor corner: group scale 1.5, desk 1.2 placed, no clerk or chair, the kiosk's scene, `code_variable` {4: "visitors"} and "VISITORS" title, the endless `visitor_token`, labels, kiosk and stickers on the desk top left to right, both front panels facing z 2.96, the `paint_sage_dark` top, the rug clear of the landing (z > 1.85) and the waiting chairs, and the kiosk digit and the LOG sheet inside the 1600 × 900 camera frame;
- each station: identical desk scale, holder at local x -0.48 and supply at 0.48 without overlapping or overhanging, each with `Body/FrontCollision` and its prompt name; holder and supply share one kind; the drop spots (3, 5, 4) and count plates, the endless supplies, the kiosk scene, and both count plates at scale 1.0;
- each workstation: the rug at scale (0.75, 1, 0.8), the `paint_sage_dark` desk top, the unturned chair and laptop at their local positions, the laptop with no `Label3D` and between holder and supply;
- the staff: exactly three `random_coworker`s under `Staff`, SignIn, Queue, Stock, with genders, seeds 6465-6467, `seated` and `using_computer`, scale 1.34, each at its chair + (0, 0.12, 0.05), and the sign-in clerk's `accessory_1` None;
- the bins: each a `copy_sheet` on its bin anchor, QUEUE, LOG, CARDS left to right, its caption on the copier's caption anchor, with its label, front panel and matching holder;
- the seven number labels read "0" and no other label shows a digit; the nine `Cable` strips are `wood_ink_trim`, the floor run on x 0, the five visitor runs at their spec centres and sizes;
- that `interactive_objects` lists exactly the twelve pieces, in order;
- that every straight line from the lift landing (x -6.6 to -5.45, z 0.1 to 1.7) to the kiosk front (x -0.945 to -0.495, z -0.43) crosses the spill's or the sign's collision, and that the spill leaves less than 0.44 m at the sign-in desk's end;
- that every collision box stays inside the usable area (x -6.6 to 6.6, z -5.0 to 4.45), keeps the lift landing clear and overlaps no other box, except the sign in the spill and the front panels on their desks or the copier; each clerk chair at least 0.05 m behind its desk; no other chair between the sign-in desk and the copier panels; the whole copier in front of the board ledge (z -4.87) and its back at least 0.05 m off the wall;
- on a second instance bound through `WorldFloorInteractableBinder` and `RoomConceptActions`: the kiosk and holders classify as `TRAY`, the supplies as `TOKEN`, each bin as `COUNTER_DISPLAY` whose mirror key (`guests`, `visitors`, `cards`) a holder owns, and one tapped sticker then a press on LOG shows 1 on the visitor kiosk and the LOG sheet; then C1-C4 acted out through `RoomCodeValues` (C1 on the sign-in pair, C4 on the visitor pair). C1 fails until the LOG sheet gets its per-challenge copy source.

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_03_props.gd
```

It prints `PASS` and exits 0, or lists each failure and exits 1.

Floor 4 (`Props` in `floor_04_supply_counter.tscn`, spec `docs/design/rooms/floor_04_supply_counter.md`):

| Group | Contents | Where |
| --- | --- | --- |
| `IntakeTable` | the packing bench: `WorkTable` (revision 8: a `workbench`, node name kept for the obstacle check) turned 90° so its pegboard rail is against the wall and its worktop and tool face point east into the room, covering the pallet's length, with one closed `Carton` (`cardboard_box`, unturned, collision off) on the bench's south half at world (-5.95, 0.93, -0.85), clear of the mat on the north half. Revision 8 fix round 4 put it on the west wall (back at x -6.565, clear of the heater covers and pilaster foot; south end z 0.065, before the lift landing) with the pallet parked in front of it | west wall, (-5.95, 0, -1.15) |
| `Receiving` | fix round 2, the unstaffed receiving desk where each delivery is logged: `Desk` (`office_desk` 1.0, native finishes, turned 180° so its raised ledge faces the lift and its work top faces the camera, own collision), `ReceivingLaptop` (`laptop` 1.0, turned 180°, screen toward the camera) and `Docket` (`job_card`, blank, leaning back 40°) on the work top; `Chair` (`office_chair` 1.5, turned 180° to face the desk, cream seat, own collision) on the work-top side at (-4.70, 0, 2.95) (revision 8 fix round 4); fix round 3 moved it nearer the pallet, and revision 8 fix round 2 onto x -4.70 | front left, (-4.70, 0, 2.1) |
| `Obstacle` | a `Pallet` turned 90° with `Box1`-`3` on it, parked in front of the wall bench (revision 8 fix round 4) on the receiving desk's axis: 0.285 m from the wall to the bench and 0.0275 m from the bench to the pallet, so the short way north from the lift is shut (OBS-01); the way round is the 1.69 m alternate aisle east of the pallet | (-4.70, 0, -0.75) |
| `DeliveryBay` | unscaled; each child carries its scale. Revision 9: one row of four holders along the back wall, each with its own shape and colour, every front on z -4.35, with the strip behind the counter clerk kept free of anything low and framed by the folder rack and staple bins (inner edges x -0.625 and 0.61, revision 9 fix round 1), each group spaced about 0.2 m apart. West to east: `StockShelving` (`stock_shelving`, decor only, native blank strips) at (-3.60, 0, -4.625) beside the cabinet, with `ShelfCarton` (-3.95, 0.12), `ShelfCarton2` (-3.25, 0.58) and `TopCarton1` (-3.95, 1.86) (closed `cardboard_box`es, bodies off, the two deck ones inside the unit's box) and `StockBin1`, `StockBin2` (`storage_bin`, native kraft, no collider) on deck 4; C4 `FolderTray` (`folder_rack`, "Folder Rack", its cradle overridden to `wood_ink_trim` (surface 0) with a `paper_warm` lip (surface 2), `variable_key` "manila_folders", `DropSpot1`-`7` in two tilted columns copying the rack's column anchors, y 0.85 to 0.957, no caption) at (-1.00, 0, -4.61), where `FolderToken` and `FolderToken2` ("Leftover Folder", `start_tray` "folder_tray") start on `DropSpot1` and `DropSpot2` (revision 9 fix round 2, which also removed the folder stand), and `FolderBox` (`cardboard_box`, closed, 0.9, unturned, body off) on the floor in front of it at (-1.05, 0, -4.05) with `FolderToken3`-`5` ("Delivered Folder") stacked on its lid; `SupplyShelf` (`supply_shelf`, a plain group at (1.40, 0, -4.35) whose rows carry their own metadata) with C3 `StapleBoxTray` ("Staple Bins", `staple_bin_rack`, (1.00, 0, -4.51)), C3 `PenBoxTray` ("Pen Tray", `pen_display_tray`, (1.80, 0, -4.55)) and C1 `ReamTray` ("Paper Cart", `paper_cart`, (2.55, 0, -4.60)), where `ReamToken`-`3` (`paper_ream`, "Leftover Ream", `start_tray` "ream_tray") start; `ReamStand` (`side_table`) at (3.25, 0, -4.66) with `ReamToken4` on `ReamToken5` ("Delivered Ream"). `Trolley` (`office_trolley` 1.5, turned -90° so the handle is at the east end, at (1.20, 0, -3.30), `office_trolley_load` hidden, deck at y 0.3075) carries `StapleBoxToken`-`3` ("Staple Box", x 1.20, west) and `PenBoxToken`-`2` ("Pen Box", x 1.60, east) on its north edge, in the holders' order, so that from the bay stand (1.40, -3.95) the top of each lot is picked in every state of unloading; `FolderToken6` ("Found Folder") lies on the floor behind the trolley's west end at (0.50, 0.03, -3.75). Every `FolderToken` gets a floor-owned `manila` #efcf7c (lightened in revision 9 fix round 1) override on `file_folder_body` surface 3 (`kraft_body`); the shared `file_folder` is unchanged. `BayLamp` (`floor_lamp` 1.5) stays in this group to keep its path but stands on the right wall's pier beside the forms clerk at (6.30, 0, -2.20) (fix round 5); its shade keeps its native `cloth_sage` (accent 1). A colliding `OperationsManager` sits at the floor root at the lift, (-6.2, 0, 0.5), as on floors 1 and 2 | back wall, (0, 0, -4.66) |
| `SupplyCounter` | revision 7: one `Counter` (`reception_counter`, floor 2's one-piece counter, 4.80 m at the group's 1.5) refinished on `reception_counter_body`: surface 0 `wood_warm`, 1 `Office_ThemeTrim.tres` (sage panels, accent 2), 2 `wood_ink_trim`; a cream-linen `Rug` (local scale 1.3333 × 1, `wood_ink_trim` border) under the counter and its clerk; along the counter front, C3 `BoxTray` (`paper_tray` 1.1, world 1.65, on the centre line at (0, 0.90, -0.96), "Received Tray", `variable_key` "boxes_delivered", floor-owned `DropSpot1`-`7` in two columns at world scale 1.1, filled W, E, W, E..., and a thin `Body/FrontCollision` 0.70 × 0.50 × 0.02 5 mm in front of the counter face), the blank `DeliveryNote` (`job_card`, leaning back 40°) 0.60 m west and the endless `BoxToken` ("Empty Box", plain kraft, world 1.1) 0.60 m east; `DeskPlantLeft` and `DeskPlantRight` on the back corners; the counter clerk's `CounterChair` (`office_chair`, cream seat) and `CounterLaptop` (`laptop`, world 1.2). Revision 8 moved the group 0.85 m toward the camera so the trolley fits behind the clerk (chair back to trolley 0.46 m) | centre, (0, 0, -1.15) |
| `BackStock` | the reserve rack: `OpenRack` refinished `wood_warm` / `wood_ink_trim` (surfaces 0 and 3) with `StockBox1`-`6` (two closed cartons on each of the lower three shelves, collision off inside the rack's box), behind the forms clerk on the forms axis; the native-sage `FilingCabinet` (accent 3) facing +Z on the back wall under the clock and banner, (-5.0, 0, -4.5) (local (-6.4333, 0, 0.0333), kept under `BackStock` so its path does not change; its back on the stock wall's back line; its plant was removed in revision 9 fix round 1 because it touched the banner from the player cameras). Revision 8 fix round 4 moved the group from the back left to the back right to balance the room | back right, (4.65, 0, -4.55), scale 1.5 (rack x 3.73 to 5.57, z -4.90 to -4.20, 0.29 m from the back-right planter; revision 9 fix round 2) |
| `Planters` | three `floor_planter`s: front left, front right, back right | room corners, scale 1 |
| `ArrivalCorner`, `RightCorner` | a `FloorLamp` each, mirrored | (∓6.25, 0, 2.95) |
| `FrontPlants` | fix round 1, floor 1's front row: `SideTableLeft` and `SideTableRight` (`side_table`, `side_table_body` surface 0 `wood_warm` so sage stays at three, own collision) with `PlantLeft` and `PlantRight` (`table_plant`) on top, level with RUN | (0, 0, 2.1), scale 1.5; tables at (∓3.0, 0, 2.1) |
| `FormsDesk` | unscaled, in line with the counter: `Desk` (`registration_desk` 1.5, surface 3 `wood_ink_trim`); along its front, C2 `FormTray` (`form_tray` 1.35, centred at (4.5, 0.903, -0.965), 3 cm back from the desk's front rim (fix round 3), "Forms Tray", `variable_key` "visitor_forms", `CountPlate` hidden, floor-owned `DropSpot6`-`7`) with a thin `Body/FrontCollision` 0.82 × 0.50 × 0.02 5 mm in front of the desk face; `FormToken`-`4` (four "Leftover Form"s, `start_tray` "form_tray", authored with each `DropSpot1`-`4` transform, standing in the slots as bind seats them, revision 9 fix rounds 2-3) and `FormToken5`-`7` (the "New Form" pad 0.75 m east); `FormsLaptop` (`laptop` 1.2) on the back strip and the clerk's `FormsChair` (`office_chair`, cream seat); at its east end (fix round 1) `SideTable` (`side_table` 1.5, `side_table_body` surface 0 `wood_warm`, own collision) at (6.10, 0, 1.70), on the right wall's front pier (fix round 4), with `SidePlant` (`table_plant` 1.5) on top; moved 0.85 m forward with the counter in revision 8 | (4.5, 0, -1.15) |

Outside `Props`, `Coworkers` holds `RearClerk` and `FrontClerk` (`random_coworker`, scale 1.34, `seated`, `stroll_distance` 0, `using_computer` on, `look_seed` 11 and 23). `RearClerk` is the counter clerk at (0, 0.12, -1.95), `FrontClerk` the forms clerk at (4.5, 0.12, -1.95) (revision 8). Revision 7 removed the two `cubicle_workstation`s, the `office_desk` pair and (user decision, 2026-12-31) the piers: floor 4 has no `office_pier`.

Revision 5: no captions anywhere (the hover `object_label` is the fallback). Every container starts empty except the paper cart, the forms tray and the folder rack, which open with the 3 leftover reams (revision 6), the 4 leftover forms and the 2 leftover folders (revision 9 fix round 2), and every supply is finite and exact (3 + 2 reams, 4 + 3 forms, 2 pen boxes, 3 staple boxes, 2 + 3 + 1 folders) except the one endless empty box. Stacked supplies have no colliders and are listed top item first in `interactive_objects`, so the nearest-prop tie takes the top one. Every container sets `metadata/hide_value_readout`. `FloorObjectConfig` binds the rows inside the instanced shelf by their nested paths (`Props/DeliveryBay/SupplyShelf/ReamTray`); the props test binds the floor through `FloorSessionRuntime` and places a pen box to confirm it. The corner lamp shades are `paper_warm`; the reserve rack and stands use floor-owned `wood_warm` and `wood_ink_trim`, the folders wear a floor-owned `manila`, the rug and chair seats are cream linen, and the holders, steel shelving and workbench have no sage, so sage stays at three (bay lamp, counter panels, cabinet; revision 7). `features/world/tests/unit/objects/test_floor_04_props.gd` checks the counts, every piece's spot and the turned pieces' facing, each container's `variable_key`, label, hidden hover number, own tray kind, drop-spot count, pile height and landing scale, that no visible `Label3D` under `Props` has text, that the supply shelf is a plain group with no model or collider and each row's `Row` is its holder scene with exactly one collider, that every supply is finite (bar the empty box), collider-free, exact per container and uses its row's model, that no ream, form, folder or small box is decor, the exact 30 `interactive_objects` with every stack top first, the lamp, counter, rug, forms desk, chair seat, rack, manila folder and stand finishes, blank strips on the decor steel unit and no sage on the rug, back rack, the supply shelf, the four holders, the workbench or the new boxes, the trolley load and folder-box body off, that the back-rack cartons have their collision off inside the rack and the three stock-wall cartons off, the two deck ones inside the decor steel unit, that the pallet leaves no gap a 0.44 m player fits through, the clerks, the walkthrough's stand spots (free for the body and in reach), that every enabled collision box stays inside the wainscot, clears the pilaster feet and the lift landing and overlaps no other box, and the nested binding, and that from the bay stand (1.40, -3.95) every lot still on the trolley is picked in at least one of the eight keyboard facings in all 72 unloading states, and that from the C4 box stand (-0.50, -4.05) and found stand (0.10, -3.95) the top of the box stack and the found folder each are in all 16 C4 states, and that after a reset the forms tray holds 4 and the folder rack 2, with a taken-back leftover returning. Like the others, CI does not run it:

```powershell
& $godot --headless --path . -s res://features/world/tests/unit/objects/test_floor_04_props.gd
```

Floor 5 (`Props` in `floor_05_copy_prep.tscn`, spec `docs/design/rooms/floor_05_copy_prep.md`):

| Group | Contents | Where |
| --- | --- | --- |
| `CopyPoint` | revision 2, the focal copy line on the centre line under the floor board: the `Photocopier` ("Photocopier", the copy station) with the endless `PrintedPad` (`paper_stack` 1.5, "Printed Pad") sticking out of its output slot at (-0.15, 0.69, -4.35); `SampleStand` and `PadStand` (`side_table` at 1.8, dark `wood_ink_trim` tops) at (∓1.10, 0, -4.60), 0.126 m either side of the copier; the ochre `SampleTray` (`paper_tray` 1.5, "Sample Tray") at (-1.10, 0.72, -4.50), 0.10 m forward on the sample stand; `Pad1`-`5` (`paper_stack` 1.5, "Form Pad") in one pile on the pad stand at z -4.50, `Pad1` on top | back centre, (0, 0, -4.65) |
| `BoxLine` | the ochre `Rug` (local scale 1.5, 1.5, 1.45; `cloth_ochre_rug` field, `kraft_body` border); `BoxA`, `BoxB`, `BoxC` (`cardboard_box_open` 1.5, "Box A"-"Box C", `Text` blank) at x -1.20, 0, 1.20, hidden with their collision off at the start; `BoxStock` (`flat_pack_stock`, "Flat-Pack Boxes") against the back wall at (2.30, 0, -4.75) | centre, (0, 0, -2.85) |
| `Dispatch` | the `DispatchTable` (`work_table` 1.5) under the banner and clock; `Tray1`-`5` (`paper_tray` 1.5, turned 90°, lip -X, `paper_warm`, "Tray 1"-"Tray 5") along its front at z -4.035, hidden at the start; `DispatchPlant` at the back centre; `BackLeftLamp` (`floor_lamp` 1.3, `paper_warm` shade) at (-6.50, 0, -3.95) beside the table's west end; `ParcelStand` (`side_table` 1.5, `wood_warm` top) at (-3.35, 0, -4.05) with `Parcel1`-`12` (`parcel_token`, "Parcel", blank `Text`) in a 2 × 2 grid three high, top layer first; `TrayStack` ("Tray Stack", a `Node3D` at (-6.45, 0, -2.40)) holding `Stand` (`side_table` 1.5, `wood_warm` top) and five `paper_warm` spare trays `Load1`-`Load5` | back left, (-5.0, 0, -4.35) |
| `OrdersDesk` | background: a plain `Desk` (`work_table` 1.5), `Laptop` (1.2), `DeskPlant` (`table_plant` 1.5), the clerk's `Chair` (`office_chair` 1.5, `paper_warm` seat) at (5.25, 0, -3.80), and the kept `StorageShelf` with cream `Folder1`-`3` at (5.00, 0, -4.645) | back right, (5.25, 0, -2.80) |
| `Planters` | `PlanterFrontLeft`, `PlanterFrontRight`, `PlanterBackRight` (6.2, 0, -4.55) and `PlanterPallet` (decor fix round 1: the old `PlanterMidRight`, renamed and moved from the right wall to (-4.3, 0, 2.7), beside the pallet) | front corners, back right and the pallet's east side |
| `OutgoingPallet` | decor round, shrink-wrapped in fix round 2: a `Pallet` (`pallet` 1.5) with 27 sealed `cardboard_box`es (scale 1.0, tape surface 2 floor-owned `kraft_dark`, label panel surface 3 `kraft_body`, no label, no hover, not interactive) in a 3 × 3 × 3 block: tiers at y 0.22 / 0.58 / 0.94, rows z 2.31 / 2.70 / 3.09, x -6.19 / -5.70 / -5.21, numbered tier by tier, back row first, west to east. Around them, plain floor-owned `MeshInstance3D`s with no collider: `Wrap` (`BoxMesh` 1.48 × 1.10 × 1.18 at (-5.70, 0.75, 2.70), `wrap_film`: #f4ecd8 at alpha 0.7, roughness 0.15, specular 0.9), `WrapOutline` (`BoxMesh` 1.51 × 1.13 × 1.21, `wrap_outline`: unshaded ink #5a3217, front faces culled) and `Strap1`-`2` (`BoxMesh` 0.05 × 1.11 × 1.19, `wood_ink_trim`) at x -5.95 / -5.45 | front left, south of the lift landing, (-5.70, 0, 2.70) |
| `PaperStore` | decor round: a `Shelving` (`stock_shelving` 1, turned -90°, front -X) with `Ream1`-`24` (`paper_ream` 1, turned -90°, band surface 1 `kraft_body` since fix round 1) in stacks at x 6.16, z 1.25 / 1.75 / 2.25 on decks 2, 3 (three high) and 5 (two high), 0.09 m pitch, and `Bin1`-`2` (`storage_bin`, shared `bin_stone.tres`, blank `Text`) on deck 4 at (6.17, 1.50, 1.35 / 2.15); no collider on the reams or bins, no label. Fix round 1 reuses `side_table` and `table_plant`: the `StockStand` (`side_table` 1.5, `wood_warm` top) at (6.20, 0, 3.00) with `StandPlant` (`table_plant` 1.5) on it, closing the shelving's south end | right wall, centred on the `Right04` pilaster, (6.25, 0, 1.75) |
| `OrderBoard` | decor round, enlarged on approval, centred in fix round 1: a free-standing `Board` (`display_board` 1.3, facing the camera, `Text` "", `display_board_face` surface 0 `kraft_body` cork) with `JobCard1`-`8` (`job_card` 0.8, blank `Title` and `Text`, tab surface 5 `paper_warm`) in a 2 × 4 grid at x 3.035 / 3.345 / 3.655 / 3.965, y 1.42 and 1.04, z -3.869; fix round 1 reuses `floor_lamp` for the `BoardLamp` (scale 1.0, `paper_warm` shade) at (4.56, 0, -4.00), between the board and the clerk | between the box stock and the storage shelf, (3.50, 0, -3.90) |
| `Obstacle` | the `Trolley`, turned 98°, its `office_trolley_load` hidden, leaving a 0.49 m lane to the wall pilaster | north of the lift, (-5.4, 0, -0.55) |
| `FloorMarkings` | `Arrow1`-`5`, ochre, round the trolley's east end and north to the dispatch strip (`Arrow5` unturned at (-4.2, 0.0085, -1.8)) | left half |

Revision 2 ("The Copy Line") with fix round 1 (the stands, sample tray and pads 0.05 m forward, the box line to z -2.85, the orders desk group 0.05 m forward, the back-left lamp, dark stand tops) and fix round 2 (the user removed the two piers; floor 5 places no `office_pier`), then the decor round (2027-01-01: `OutgoingPallet`, `PaperStore` and `OrderBoard`, reusing `pallet`, `cardboard_box`, `stock_shelving`, `paper_ream`, `storage_bin`, `display_board` and `job_card`; `PlanterMidRight` and `WindowCoworker` moved; new sub-resource `kraft_dark` #8e6438 and the shared `bin_stone.tres`) and its fix round 1 (sixteen cartons in a stepped load, kraft ream bands, the `StockStand` and `StandPlant`, the board centred at x 3.50 with its `BoardLamp`, `PlanterMidRight` renamed `PlanterPallet` and moved beside the pallet) and fix round 2 (the user's shrink-wrapped pallet: 27 cartons in a block under a translucent `wrap_film` box with a `wrap_outline` ink hull and two straps, new sub-resources `wrap_film` and `wrap_outline`). Outside `Props`: `CopierGlow` moved with the copier to (0, 0, -4.65); `Pip` (scale 1.34) at (0.75, 0, 2.6) beside RUN; `Coworkers` holds `OrdersClerk` (`random_coworker` 1.34, `gender` 2, `look_seed` 5507, seated at the laptop at (5.25, 0.12, -3.75): short blond hair, cream shirt) and `WindowCoworker` (`gender` 1, `look_seed` 5512, standing at (5.30, 0, 0.30) facing the camera: dark curly hair, striped sage sweater, badge), both with `stroll_distance` 0; a colliding `OperationsManager` at the lift, (-6.2, 0, 0.5). Every group is at scale 1 and each prop carries its own scale. Ochre appears three times: the arrows and the sample tray (`paint_ochre`, #d5b75f) and the rug (`cloth_ochre_rug`); the sample and pad stand tops are dark `wood_ink_trim` (so the ochre tray and white pads stand out), the parcel and tray stand tops `wood_warm`, and the chair seat and lamp shade `paper_warm`, so no sage or teal is left. All floor materials are sub-resources; floor 5 needs no new `.tres`. No captions: the boxes and parcels have blank `Text`, and the hover `object_label` names every interactive. `FloorObjectConfig.interactive_objects` lists the spec's 30 paths. The boxes and trays carry `metadata/spare_prop` and start hidden; `room_prop_stock.gd` sets them out from `BoxStock` and `TrayStack` (spare_props), confirms the stock variable, sums the spares' contents for the total confirm and drives Pip's equal-groups check against the sample; `room_copy_group.gd` is the copier's copy station, and `room_stock_departure.gd` loads the C4 trays onto the trolley and rolls it to the lift. `test_run_check_floors.gd` passes floor 5 C1-C4. Two departures from the spec, both for reach: the parcel grid sits at x -3.54 / -3.32, z -4.035 / -3.86 (not -3.475 / -3.225, -4.16 / -3.94), so every parcel is within 0.5 m of the C4 stand spot (-3.50, -3.50), and the pads and parcels are numbered top first, so the nearest-prop tie picks the top of each pile. `features/world/tests/unit/objects/test_floor_05_props.gd` checks the counts (six paper stacks, eleven trays, three boxes, twelve parcels, the new stock, no counter, five side tables, three table plants, two lamps; the decor round's pallet, 27 sealed boxes, shelving, 24 reams, two bins, board and eight cards), every piece's spot, the trays', the window coworker's, the shelving's and the board's facing, the board, card and carton scales, the sealed-box tape and label panel, the wrap, outline and straps (box sizes, materials, the film's 0.7 alpha and the outline's front culling), board face, card tab, kraft ream band, stock-stand top, board-lamp shade and bin finishes, no `bin_plum` anywhere, that every sealed box is under `OutgoingPallet` and every ream under `PaperStore`, that no decor-round piece has a hover label or is interactive, that the sealed boxes stay 5 m or more from the box line, the 30 `interactive_objects` in order with top items first, the hover labels and the one endless supply, that the boxes start hidden with their collision off and the trays hidden with no hit shape, the lamp's spot, scale and shade, the dark stand tops, blank box and parcel text and no visible caption, that both stocks show their spares, the finishes, ochre only on the sample tray, rug and arrows and no sage or teal, that no pier is placed, the trolley's hidden load, its 0.3-0.7 m wall lane and the walkway to the rug, the coworkers, Pip and the player, every walkthrough stand spot (free for the body with the boxes set out, and in reach, by the 0.85 m forward ray for box B and the copier where the spec says so), spare clearance over 0.8 m from each stock's stand spots, and that every collision box (the set-out boxes included) stays inside the floor, clears the pilaster feet and the lift landing and overlaps no other. Like the others, CI does not run it:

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
| Materials | the cardboard parts use `Office_Lift*` (`Door`, `Car`, `Frame` with `office_corrugated`; `Brass` with `office_paper_grain`), UV-mapped at 1.1 per metre like the room walls. On import they are replaced by the `.tres` files of the same name in `resources/office/materials/`, so change colours there and keep the Blender ones in step. The rest stay inside the `.glb`: `Office_Elevator*` (`Indicator`, `Amber`, `Glass`, `Shaft`, `Number`, `NumberDark`), plus `Office_LiftCard` and `Office_FloorTileLight`, `Office_Walls`, `Office_Trim` and `Office_UpperWalls` for the landing corridor, which uses the Blender colours, not the room `.tres` files. `lift_ride.tscn` sets the same `Office_Lift*.tres` files, plus `CarCeiling`, `CarFloor`, `Carpet` and `CarpetInner`, on its `elevator.glb` parts |
| Edges | every piece keeps the "Soft structural edges" bevel (width 0.03 or 0.3 × its thinnest side, 3 segments; 2 on the thin trims) |
| No text | the indicator number and the landing number are `Label3D`s added in Godot |

`lift_car_interior.glb` (Godot axes, sizes x × y × z in metres):

| Node | Size | Godot role |
| --- | --- | --- |
| `Header` | 0.13 × 0.35 × 1.52 at (-7.126, 2.196, 0.90) | static; the inside face over the doors, flush with the door frame, covering the top of the leaves |
| `Header_IndicatorWindow` | 0.005 × 0.20 × 0.36 at (-7.1925, 2.22, 0.90) | static; the floor number `Label3D` sits 7 mm in front of it (x -7.202) |
| `Header_ArrowPlate` | 0.005 × 0.20 × 0.14 at (-7.1925, 2.22, 0.59) | static dark backing (`Office_ElevatorIndicator`), so the lit amber arrows stand out |
| `Header_ArrowUp`, `Header_ArrowDown` | 0.08 wide × 0.06 tall triangles at y 2.265 and 2.175 | material swaps on and off (`Office_ElevatorArrowOff.tres`, or `Office_ElevatorLit.tres` when lit) |
| `ButtonPanel` | 0.24 × 1.10 × 0.014 at (-7.32, 1.21, 1.662) | static; one slim brass plate, 5 mm proud of the right-hand side wall next to the doors, holding every button |
| `ButtonPanel_Button01`-`30` (no `25`), `ButtonPanel_ButtonG`, `ButtonPanel_ButtonB1` | radius 0.018, 3 columns × 11 rows, 0.07 × 0.05 apart, bottom-up and left to right as seen from inside: B1, G, 1-24, 26-30 (Floor 25 is B1) | floors `Office_ElevatorIndicator`, G and B1 `Office_ElevatorAmber`. Named by their text. Their numbers are the `ButtonPanel_Number*` meshes below; `lift_ride.gd` lights the target floor's button with `Office_ElevatorLit.tres` from the cut-in until arrival |
| `ButtonPanel_SpeakerSlot00`-`03`, `ButtonPanel_ButtonAlarm`, `ButtonPanel_KeySwitch`, `ButtonPanel_KeySlot` | above the floor buttons, y 1.56-1.72 | static speaker grille, amber alarm button and key switch |
| `ButtonPanel_ButtonDoorOpen`, `ButtonPanel_ButtonDoorClose` | below the floor buttons, y 0.80 | static, with amber `ButtonPanel_Glyph*` triangles (◀▶, ▶◀) |
| `Handrail_Left`, `Handrail_Right` | radius 0.012 brass bars at y 0.95, 5 cm off each side wall, on `Handrail_*Bracket00`-`01` | static; same height as the elevator's back `Elevator_CarRail`; the right one stops before the button panel |
| `Wall_PanelLeftLower`, `Wall_PanelRight*` | panels 2 mm proud of the wall (`Office_LiftDoor`), upper y 1.10-2.22 (right wall only) and lower y 0.26-0.82 | static |
| `Window_WallBelow`, `Window_WallAbove`, `Window_WallBack`, `Window_WallFront` | the left car wall rebuilt around a 0.82 × 1.02 opening (x -8.10 to -7.28, y 1.08-2.10), `Office_LiftCar` | static; replace `elevator.glb`'s `Elevator_CarSide01`, which `lift_ride.tscn` hides |
| `Window_Frame`, `Window_Mullion`, `Window_Glass` | one 3 cm mitred frame, flush with the wall, that also lines the inside of the opening; a centre mullion; an `Office_WindowGlass` pane like the floors' | static; the frame, mullion and lamp frame use the plain paper `Office_LiftRim` |
| `Wall_KickPlateLeft`, `Wall_KickPlateRight` | 1.11 × 0.15 brass plates at the foot of each side wall | static |
| `Wall_CapacityPlate`, `Wall_CapacityPlateInset` | 0.16 × 0.10 brass plate on the right wall at (-7.625, 1.62) | static; its "8 PERSONS / 630 KG" text is the `CapacityText` `Label3D` in `lift_ride.tscn` |
| `Ceiling_CameraBase`, `Ceiling_CameraDome` | radius 0.05 base and 0.04 dome in the front-left ceiling corner | static |
| `Elevator_ElevatorDoorInnerLeft`, `Elevator_ElevatorDoorInnerRight` | the inside of each door leaf: the same glass panel and two brass strips as the floor side of `elevator.glb`; the left one also closes the gap between the leaves | slide with the leaves: `lift_ride.gd` moves every node whose name starts with `Elevator_ElevatorDoor`, so keep that start |
| `Wall_PanelLeftLowerTrim`, `Wall_PanelRightTrim` | 8 mm brass lines on the side wall panels, like the floors' wall panels | static |
| `Wall_PanelsBack` | two panels with the same brass lines on the back wall, behind the ride camera | static |
| `Ceiling_LampFrame` | a flat 3 cm frame around `elevator.glb`'s `Elevator_CarLamp` | static |
| `Wall_InspectionCard` | 0.15 × 0.21 framed card at (-7.625, 1.86) on the right wall; lines instead of words (`Office_LiftCard`) | static |
| `LiftBackdrop_Sky`, `_Clouds`, `_Hills`, `_FarBlocks`, `_NearBlocks`, `_Street` | `lift_window_backdrop.glb` (`Shared_LiftWindowBackdrop`): six layers of cardboard cut-outs outside the window, from 55 cm to 2 cm behind the wall, with outline cards and cut edges like the floors' window backdrop. `LiftView_*` paints are darker copies of the `Backdrop_*` ones | each layer's origin is at height 0; `lift_ride.gd` slides it down as the car climbs, by the layer's `view_slides` value in `lift_ride.tscn`. Drawn on render layer 2, lit and shadowed only by `WindowSun` |

Keep the car's walls flat: edges that step into the car make it look cramped. Only the handrails, buttons and ceiling camera stand out.

The button numbers are `ButtonPanel_Number01`-`30` (no `25`), `ButtonPanel_NumberG` and `ButtonPanel_NumberB1`: flat Fredoka meshes 1.5 mm in front of the buttons, 11 mm tall, unlit, cream (`Office_ElevatorNumber`) or dark on the amber G and B1 (`Office_ElevatorNumberDark`, also used while a button is lit). If you move a button in Blender, move its number too.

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

The car door leaves are solid boxes with the glass on their outside face, so the band cannot be seen through closed doors from inside the car.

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
| Which models | `floor`, `walls_*` and `windows_*` extract their materials here (`materials/extract=1` in each `.glb.import`). The elevator and every decor model keep their materials inside the `.glb` (the lift ride's car uses the `Office_Lift*.tres` files), so change those in Blender. Any material that ends up in a room model is extracted here too, even a decor-style one such as an LED; keep glowing details in decor models |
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
