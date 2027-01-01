Below is the integrated version with the floor theme, concept, props, obstacle, and four detailed challenges together. Each challenge has its own complete snippet, expected result, and player steps.

Every challenge follows Read, Act, Run, Check. Guide adds a hint about where to start, without giving the answer. Explain is a question after checking. Debug starts with an incorrect result, then asks the player to locate and fix the faulty value. Floors 1-25 use the current game subset. Floors 26-30 introduce concepts in campaign scope that require interpreter support before they can run.

## Lore: ByteWorks badges

Every person inside ByteWorks wears a badge: a flat ID card on a clip. It says who they are and which floors they may enter. Staff keep theirs; visitors are handed one at registration on Floor 1 when they sign in, and hand it back on the way out.

A badge is how the building knows who is where. Badge readers at gates and checkpoints read it and decide whether the door opens: a valid badge passes, a missing or wrong one does not. Some doors also let a visitor through without a valid badge when a staff member escorts them. That is why opening day starts with putting badges out: until the guest area has badges ready, no visitor can go anywhere past the lobby.

In the challenges a badge is a number. `badges` on Floor 1 is how many badges are ready at the counter. `badge` at a reader is the badge being shown: `1` is a valid badge and `0` is no badge; other values are badges the reader does not accept as `1`, such as a visitor badge that needs another lane.

## Interactable item purpose key

- **input_needed:** Opens the numeric input UI so the player can enter and confirm a predicted value.
- **tap_count:** A counter that adds one on each E (a blank one opens at 0 on its first E), steps back on Z, and takes its value only when Enter confirms it.
- **check_only:** Inspect or count only; records a check prediction without holding removable items.
- **check_and_contain:** Holds placed removable items and can also be checked directly (including when empty, e.g., 0 items).
- **removable:** Picked up and carried by the player to place into containers or stations.
- **stackable:** Combines with `removable` so matching items stack in hand (e.g. `Badge Token (x2)`) and drop into a container as one Action Order.
- **toggle_gate:** Toggles an access or boolean gate/reader state.
- **group_count:** Press `[E]` on each item in the group to tally a count in a thinking bubble, then press `Enter` to confirm as one Action Order.
- **run_trigger:** Global `RunConsole` present on every floor; resets room objects to their initial state and runs Pip's shortest-path retrace.
- **endless_supply:** One supply piece that never runs out; each piece placed is a copy, so a container can hold as many as the code needs.
- **spare_chairs:** Chairs stay hidden until the player sets one out (from the chair on show or the chair dolly); each set-out or put-away changes `chairs` at once.
- **spare_props:** The same set-out and put-away as spare_chairs for other props, such as boxes from a flat-pack stock or trays from a tray stack; the stock confirms the count to its own variable.
- **copy_group:** Copies the sample's current count into the player's hand as one bundle of that many endless supply pieces. The sample is unchanged, and a bundle keeps its size if the sample changes later (the copy rule from Floor 3).

## Chapter 1: Lobby and Administration

### Floor 1: Guest Area

| Detail    | Description                                                                             |
| --------- | --------------------------------------------------------------------------------------- |
| Objective | Open the visitor register and welcome the first guests.                                 |
| Concept   | Variables and assignment.                                                               |
| Props     | Registration screen with a counter, badges, visitor stickers, guest chairs.             |
| Items and purpose | GuestCounter, the registration screen (tap_count: the first E opens the blank register at 0, each E after adds a guest, Z undoes, Enter confirms the count); NumericCounter (check_only); BadgeTray, VisitorTray (check_and_contain); BadgeToken, VisitorToken (removable, endless_supply); VisitorChair1-8 (check_and_contain: E sets a chair out, Enter confirms the count); RunConsole (run_trigger). |
| Obstacle  | A delivery trolley blocks the left lift door. The player enters through the right door. |

**Story: Opening Day.** It's opening morning at ByteWorks, and your first day as Operations Manager. A delivery trolley is stuck across the left lift door, so you step out through the right one. Pip is waiting inside to host the guest area and check your work each time you press RUN. A model of the ByteWorks tower stands in the corner, showing the floors you'll climb. The visitor register is blank and the doors open in a few minutes. Get the guest area ready, then welcome the first visitor.

#### C1: Guided

**Story:** The register is blank, and a blank isn't a count.

**Pip:** "Morning, boss! Nobody's signed in yet, but the register can't just be blank. Open it on the registration screen and start our guest count at zero."

```python
guests = 0
```

**Expected:** guests is 0.

**Pip, on RUN:** Right: "guests is 0, and the register finally shows a number instead of a blank. That's a match!" Wrong: "The code says guests = 0, but the register doesn't match yet. Did you open it on the screen?"

**Steps:** Read the request. The guide points to the registration screen. No guests have arrived, so press Enter at it to confirm `guests = 0` (a tap of E adds a guest, Z undoes it). The register changes from blank to 0. Run the code and check the counter.

#### C2: Act

**Story:** Two badges are needed before the doors open. Without a badge, a visitor can't get past the lobby.

**Pip:** "Two people are expected first thing. Every visitor needs a badge, or the readers upstairs won't let them through. Could you put two badges by the counter?"

```python
badges = 2
```

**Expected:** badges is 2.

**Pip, on RUN:** Right: "Two badges on the stand, and badges is 2. Spot on!" Wrong: "The code asks for badges = 2. Look at the stand: how many badges are really on it?"

**Steps:** Read the badge request. Place two badge tokens by the counter. Run and check.

#### C3: Act

**Story:** The Director has left a note on the registration screen about the seating.

**Pip:** "Note from the Director: 'Guests shouldn't have to stand. Four chairs, please.' Let's set them out and make sure our records agree."

```python
chairs = 4
```

**Expected:** chairs is 4.

**Pip, on RUN:** Right: "Four chairs, and the record says 4. The Director will be pleased." Wrong: "The code says chairs = 4, but that's not what's set out. Count the chairs again."

**Steps:** Press E at the chair on the rug four times to set four chairs out, then press Enter to confirm `chairs = 4`. Run and compare the displayed count.

#### C4: Explain

**Story:** The doors open and the first visitor arrives.

**Pip:** "Here they come, our very first visitor! Put one visitor sticker down so the office knows."

```python
visitors = 1
```

**Expected:** visitors is 1.

**Pip, on RUN:** Right: "One visitor, and the counter says 1. The office knows they're here!" Wrong: "The code says visitors = 1, but the counter shows a different number. Let's check the sign-in sheet again."

**Steps:** Place one visitor token. Run and check. Explain what the assignment stores and where.

**Explain question, Pip:** "Before we go up, tell me: when you ran that last line, what did the office store, and where?"

**Ending, Pip:** "Register's open, badges are out, chairs are set out, and our first visitor is in. Reception's next: Ana runs the desk up there, and it gets busy!"

### Floor 2: Reception Desk

| Detail    | Description                                                      |
| --------- | ---------------------------------------------------------------- |
| Objective | Keep visitor counts current as guests arrive.                    |
| Concept   | Reassignment practice.                                           |
| Props     | Visitor counter, badge reader, reception board.                  |
| Items and purpose | GuestCounter (tap_count: E adds a guest, Z undoes, Enter confirms the count); BadgeTray, FormTray (check_and_contain); BadgeToken, FormToken (removable, endless_supply); BadgeReader (toggle_gate); ChairDolly and VisitorChair1-6 (spare_chairs); RunConsole (run_trigger). |
| Obstacle  | A lobby sign flickers. Follow the floor markings to the counter. |

**Story: The Morning Rush.** The doors downstairs are open, and every guest signed in on the guest floor comes up here next. Reception is ByteWorks' front desk: Ana, the receptionist, sits at the centre of the counter typing at her laptop and runs the floor. The company sign above the desk keeps flickering (maintenance says "after lunch"), so new arrivals follow the blue floor arrows from the lift, past the check-in board and the badge reader, to the counter. Every number on this desk shows what is true right now. When something changes, the old number is wiped and the new one goes up. Nothing is added on top.

**Ana's rule:** "A counter isn't a diary. It doesn't remember what it said this morning; it says what's true now."

#### C1: Act

**Story:** Two guests came up first, then a tour group of three walked in behind them. The guest counter still says two.

**Ana:** "Morning, boss! Set the guest counter to the two who came up first. Then the tour group arrived, so we've got five in the lobby now. Update the counter to five."

```python
guests = 2
guests = 5
```

**Expected:** guests is 5.

**Pip, on RUN:** Right: "guests was 2, then it became 5. The 2 is gone, and the counter shows 5. That's reassignment!" Wrong: "The last line says guests = 5. What does the counter show? Only the newest value stays."

**Steps:** Tap E at the guest monitor twice and press Enter to confirm `guests = 2`, then tap three more times and press Enter to confirm `guests = 5`. Run and check which value remains.

#### C2: Act

**Story:** One visitor needs a badge, until Ana checks the list: the tour group needs badges too. Without one, the readers upstairs won't let them past the lobby.

**Ana:** "Put one badge in the tray for our visitor. Oh, wait. The tour group needs badges too. Make it four in the tray, not one plus four."

```python
badges = 1
badges = 4
```

**Expected:** badges is 4.

**Pip, on RUN:** Right: "Four badges in the tray, and badges is 4. The one from before was replaced, not kept." Wrong: "The code ends with badges = 4. Count the tray: one stays, or four?"

**Steps:** Set one badge on the counter, replace it with four, then Run and Check.

#### C3: Act

**Story:** Facilities has left its dolly of folded chairs by the waiting rug. The tour group needs six seats, but Facilities is coming back for three of them, for a meeting upstairs.

**Ana:** "Can you set six chairs out from the Facilities dolly for the tour group? Oh, and Facilities just called: they need three back for the meeting upstairs. Fold three onto the dolly. Guests check the count on the dolly to see if there's a seat, so it has to be true."

```python
chairs = 6
chairs = 3
```

**Expected:** chairs is 3.

**Pip, on RUN:** Right: "The dolly's plate says 3, and so does chairs. Guests won't go looking for seats that left." Wrong: "chairs was set to 6, then to 3. The display should show the last one. What does it say?"

**Steps:** Use the Facilities dolly six times to set six chairs out on the rug, then put three chairs back on the dolly. The plate on the dolly follows the count. Run and Check.

#### C4: Explain

**Story:** Each guest fills in a visitor form at the counter. The form counter starts the day empty, then climbs as the rush goes on.

**Ana:** "Forms! None at opening, two by the time the coffee was ready, and five now. Follow the form counter through each update."

```python
forms = 0
forms = 2
forms = 5
```

**Expected:** forms is 5.

**Pip, on RUN:** Right: "forms went 0, then 2, then 5, and it holds 5 now. Same box, newest value." Wrong: "Three lines, one variable. Only one value can be in forms at the end. Which one?"

**Steps:** Follow each update on the form counter. Run and check. Explain why the earlier values are no longer stored in forms.

**Explain question, Ana:** "The counter said 0, then 2, and now 5. Where did the 0 and the 2 go, and why doesn't forms still hold them?"

**Ending, Ana:** "Five guests, four badges, three chairs, five forms, and every number is the true one. Nice work! Up next is the visitor log nook. They need a copy of today's count that doesn't change when the live one does."

### Floor 3: Visitor Log Nook

| Detail    | Description                                                                                                                                      |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| Objective | Copy each count while the live numbers keep changing.                                                                                            |
| Concept   | Assigning a value from another variable.                                                                                                         |
| Props     | Staff sign-in kiosk with guest passes, a visitor corner by the lift with a VISITORS kiosk and visitor stickers, card tray with fresh pack, waiting hooks with badges, a photocopier with three sorter bins (QUEUE, LOG, CARDS). |
| Items and purpose | SignInTray (the staff kiosk, `signed` in C1), VisitorTray (the VISITORS kiosk, `visitors` in C4), CardTray, GuestTray (check_and_contain; Enter confirms the count); SignInToken, VisitorToken, CardToken, GuestToken (removable, endless_supply); GuestCounter, CardCounter (check_only: each copies its tray's count when pressed); VisitorCounter, the LOG sheet (check_only: copies the staff kiosk in C1 and the VISITORS kiosk in C4); RunConsole (run_trigger). |
| Obstacle  | A coffee spill and its wet-floor sign block the direct path to the sign-in desk. Walk round them.                                                |

**Story: The Copy Point.** Upstairs from reception, in a quiet nook, ByteWorks keeps its visitor log. Down on floor 2 the counters change all day, and each new number wipes out the last. That's fine at the front desk, but the office also needs a record of how things stood at a moment in time. The nook does this with its photocopier. Both sign-in kiosks are wired to it: the staff kiosk at the clerk's desk, where booked guests sign in, and the VISITORS kiosk in the visitor corner by the lift, where walk-in visitors sign themselves in. Its sorter has a bin for each count: the queue, the log and the card stock. Press a bin and the copier prints that count on a sheet, once. The sheet keeps the number while the live count moves on. Someone knocked a coffee over on the way in this morning, so the direct path to the desk is wet; walk round the spill and its sign. Pip has come up to help you set the log up.

**Pip's rule:** "A photocopy, not a live feed. The copy keeps the number the count had when you pressed Copy."

#### C1: Act

**Story:** Four guests have signed in so far. The intake log needs the count as it stood when the nook opened, before the next arrivals.

**Pip:** "Four booked guests have signed in. Put four passes on the sign-in kiosk, then press the LOG bin on the copier to print a copy. Then add two more. The copy should stay at four."

```python
signed = 4
copy = signed
signed = 6
```

**Expected:** copy is 4 and signed is 6.

**Pip, on RUN:** Right: "copy got 4 when you copied it, and it kept 4. signed moved on to 6. Two numbers, one copy." Wrong: "copy = signed happened while signed was still 4. Did the sheet change when the kiosk did? It can't."

**Steps:** At the sign-in desk, place four guest passes on the kiosk, then press Enter to confirm `signed = 4`. Press the LOG bin. Place two more passes and press Enter to confirm `signed = 6`. Run and compare.

#### C2: Act

```python
stock = 3
saved = stock
stock = 5
```

**Story:** The nook keeps a small stock of sign-in cards. The log has to show how many there were at the start of the day, even after a fresh pack arrives.

**Pip:** "Three cards in the stock tray. Press the CARDS bin to copy that number, then two cards from the fresh pack bring it to five. The copy keeps the morning's three."

**Expected:** saved is 3 and stock is 5.

**Pip, on RUN:** Right: "saved is 3 and stock is 5, so the log still knows how many cards we started with." Wrong: "saved = stock ran before the new pack arrived. What was stock then?"

**Steps:** Put three cards from the fresh pack in the stock tray, then press Enter to confirm `stock = 3`. Press the CARDS bin. Add two more and press Enter to confirm `stock = 5`. Run and check both.

#### C3: Act

```python
queue = 2
snapshot = queue
queue = 1
```

**Story:** Two visitors are waiting to be logged. The log copies the queue, then one of them is called in.

**Pip:** "Two badges on the waiting hooks. Press the QUEUE bin for the log, then call one in. The queue drops to one, and the copy still says two."

**Expected:** snapshot is 2 and queue is 1.

**Pip, on RUN:** Right: "The copy remembers the two who were waiting, and the queue shows the one still here." Wrong: "If the copy followed the queue down to 1, it isn't a copy. Check when you pressed the bin."

**Steps:** Hang two badges on the waiting hooks, then press Enter to confirm `queue = 2`. Press the QUEUE bin. Take one badge off and press Enter to confirm `queue = 1`. Run and check.

#### C4: Explain

```python
visitors = 7
intake = visitors
visitors = 9
```

**Story:** Walk-in visitors sign themselves in at the VISITORS kiosk by the lift. Seven have signed in. The intake log copies that number, then two more walk in.

**Pip:** "Last one before we head up. Walk-in visitors sign themselves in at the VISITORS kiosk by the lift. Seven so far: copy that to the intake log, then two more walk in. Act out all three lines."

**Expected:** intake is 7 and visitors is 9.

**Pip, on RUN:** Right: "intake kept 7 and visitors moved on to 9. The sheet is a photocopy, not a live feed." Wrong: "intake says the same as the kiosk. Was the VISITORS kiosk showing 7 when you pressed the LOG bin? The copy is taken at that moment."

**Steps:** In the visitor corner, place seven visitor stickers on the VISITORS kiosk and press Enter to confirm `visitors = 7`. Press the LOG bin. Place two more stickers and press Enter to confirm `visitors = 9`. Run and compare the VISITORS kiosk with the copy. Explain why the intake value stayed at seven.

**Explain question, Pip:** "Before we go up, tell me: visitors changed to 9, so why does intake still say 7?"

**Ending, Pip:** "The log has its copies, and the live counts kept moving without them. Next is the supply counter, where the morning rush left the shelves nearly bare."

### Floor 4: Supply Counter

| Detail    | Description                                                                               |
| --------- | ----------------------------------------------------------------------------------------- |
| Objective | Add deliveries to existing stock.                                                         |
| Concept   | Addition.                                                                                 |
| Props     | Paper cart, pen tray, staple bins, folder rack, forms desk, delivery trolley, received tray. |
| Items and purpose | ReamTray (paper cart), PenBoxTray (pen tray), StapleBoxTray (staple bins), FolderTray (folder rack), FormTray, BoxTray (check_and_contain); ReamToken1-5, FormToken1-7, PenBoxToken1-2, StapleBoxToken1-3, FolderToken1-6 (removable, stackable); BoxToken (removable, endless_supply); RunConsole (run_trigger). |
| Obstacle  | Boxes block the short aisle. Take the alternate aisle.                                    |

**Story: Running Low.** The supply counter keeps the whole lobby stocked, and after the morning rush the shelves are nearly bare. Everything but the paper was taken down for the morning count, so you put back what's left and add what came up in the lift on the delivery trolley. The trick of this floor is that a delivery doesn't replace what's on the shelf; it goes on top of it. Nothing on this floor adds for you: you stack every item yourself, and the pile is the number. Boxes from the last drop are stacked across the short aisle, so take the long way round.

**Pip's rule:** "New stock goes on top of old stock. Don't clear the shelf; stack what came in on what's there."

#### C1: Guided

**Story:** Only three reams of bond paper are left on the paper cart after the rush, and the two that came up on the delivery trolley were set down on the stand beside it.

**Pip:** "The three reams we have left are already on the cart. Confirm them, then grab the two from the stand and stack them on top, so we have the real stock."

```python
paper_reams = 3
paper_reams = paper_reams + 2
```

**Expected:** paper_reams is 5.

**Pip, on RUN:** Right: "3 reams, plus 2 on top, and paper_reams is 5!" Wrong: "paper_reams = paper_reams + 2 starts from what's on the cart. Did the three reams stay there when the delivery arrived?"

**Steps:** The guide highlights the paper cart. It already holds the three leftover reams: press Enter at it to confirm `paper_reams = 3`. Then take the two delivered reams from the stand beside it, stack them on top without clearing the cart, and press Enter to confirm `paper_reams = 5`. Run and Check.

#### C2: Act

**Story:** Four visitor forms are left in the forms tray after the rush, and a pad of three more turns up.

**Pip:** "The four forms we have left are already in the tray. Confirm them, then stack the three from the pad on top. Same tray, new total."

```python
visitor_forms = 4
visitor_forms = visitor_forms + 3
```

**Expected:** visitor_forms is 7.

**Pip, on RUN:** Right: "visitor_forms is 7. The new forms joined the old ones." Wrong: "visitor_forms = visitor_forms + 3 starts from what's in the tray. Did the four forms stay there when the pad turned up?"

**Steps:** At the forms clerk's desk, the form tray already holds the four leftover forms: press Enter at it to confirm `visitor_forms = 4`. Then stack the three from the pad on top without clearing the tray, and press Enter to confirm `visitor_forms = 7`. Run and Check.

#### C3: Act

**Story:** The afternoon drop came in two lots: two boxes of pens and three boxes of staples. Each lot goes in its own holder: the pens in the pen tray, the staples in the staple bins. The delivery note then needs the number of boxes delivered, but the pens and staples stay in their holders.

**Pip:** "Pens go in the pen tray, staples in the staple bins. Then count both and stack the count in the received tray from the empty boxes beside it. Don't move the pens or staples: they keep their own counts."

```python
pen_boxes = 2
staple_boxes = 3
boxes_delivered = pen_boxes + staple_boxes
```

**Expected:** pen_boxes is 2, staple_boxes is 3 and boxes_delivered is 5.

**Pip, on RUN:** Right: "pen_boxes 2, staple_boxes 3, boxes_delivered 5. Two lots read, one new pile built." Wrong: "boxes_delivered is pen_boxes plus staple_boxes. Did you count both lots, and are they both still there?"

**Steps:** Put two boxes of pens in the pen tray and press Enter to confirm `pen_boxes = 2`. Put three boxes of staples in the staple bins and press Enter to confirm `staple_boxes = 3`. Count both, then stack five empty boxes in the received tray on the counter and press Enter to confirm `boxes_delivered = 5`. Leave the pens and staples where they are. Run and Check.

#### C4: Explain

**Story:** Every guest who signs in gets a visitor file: a manila folder that holds their visitor form from reception and their sheet from the visitor log nook, so the records floors upstairs can file it later. The morning rush used most of them. Two manila folders are left in the folder rack, a box of three was just delivered, and one more was found behind the trolley.

**Pip:** "Last one. The two folders we have left are already in the rack. Confirm them, then add the delivered folders, then the one you found. Then tell me where every folder came from."

```python
manila_folders = 2
manila_folders = manila_folders + 3
manila_folders = manila_folders + 1
```

**Expected:** manila_folders is 6.

**Pip, on RUN:** Right: "2 in the rack, 3 delivered, 1 found: manila_folders is 6. Every folder counted once." Wrong: "manila_folders starts from the 2 already in the rack, then gets 3, then 1. Which one didn't make it into the rack?"

**Steps:** The folder rack already holds the two leftover folders: press Enter at it to confirm `manila_folders = 2`. Stack the three folders from the delivery box on top and press Enter to confirm `manila_folders = 5`. Then add the one found behind the trolley and press Enter to confirm `manila_folders = 6`. Run and Check. Explain where each folder came from.

**Explain question, Pip:** "There are 6 folders in the rack. Where did each of them come from, and what did each line add?"

**Ending, Pip:** "Shelves full again! Next up is copy prep. They're packing forms into boxes, and adding one at a time would take all day."

### Floor 5: Copy Prep

| Detail    | Description                                                                                        |
| --------- | -------------------------------------------------------------------------------------------------- |
| Objective | Calculate forms packed across boxes.                                                               |
| Concept   | Multiplication.                                                                                    |
| Props     | Flat-pack box stock, open boxes, a sample tray on a stand beside the photocopier, a stack of outgoing trays, form pads, parcels. |
| Items and purpose | BoxStock, the flat-pack stock (spare_props: each E sets one open box out on the box line, each put-away folds one back; Enter at the stock confirms `boxes`); BoxA-C (check_and_contain: each takes the bundles packed into it, and only copier bundles: a loose pad is refused with "Print a bundle at the copier"; Enter at any box confirms `forms_packed`, the forms across every box); SampleTray (check_and_contain: the sample group, `forms_per_box`, `forms_per_department` or `parcels_per_tray`); Pad1-5 (removable, stackable: loose pads for the sample); Photocopier (copy_group); PrintedPad (endless_supply: what the copier prints); TrayStack (spare_props: sets out Tray1-5; Enter confirms `departments` in C3 and `trays` in C4); Tray1-5 (check_and_contain: in C3 they take only copier bundles, in C4 parcels; Enter at any tray confirms `forms_sent` in C3 and `parcels_loaded` in C4); Parcel1-12 (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A stuck trolley narrows the route. Go around by the open walkway.                                  |

**Story: Box It Up.** Copy prep prints the forms and packs them for every floor of ByteWorks. Every box in an order holds the same number of pads, so nobody counts pad by pad. You set out the boxes, stack one sample group on the sample tray by hand, and then make the same group again for every box. The photocopier copies the sample, the way the copier in the visitor log nook copied a count: each press prints one bundle the size of the sample as it is now, and the sample itself never moves. How many copies you make, and where each one goes, is up to you. Nothing on this floor multiplies for you: the packed boxes are the total. A stuck trolley narrows the main route, so go round by the open walkway.

**Pip's rule:** "Same size groups? Don't add them one by one. Make the group once, then once more for every box."

On RUN, Pip also checks that every group matches the sample: the right total in uneven groups is still wrong, because multiplying means equal groups.

#### C1: Guided

**Story:** An order of three boxes, four pads of forms in each.

**Pip:** "Three boxes, four pads in each. Make one sample of four, then one copy per box. Count the boxes, not the pads."

```python
boxes = 3
forms_per_box = 4
forms_packed = boxes * forms_per_box
```

**Expected:** boxes is 3, forms_per_box is 4 and forms_packed is 12.

**Pip, on RUN:** Right: "3 boxes of 4 is 12. You made the group once and copied it once per box." Wrong (the sample was packed into a box): "The sample went into a box, so forms_per_box is 0. Reading the sample never moves it." Wrong (four copies): "Four copies, three boxes. One copy per box." Wrong (a box left empty): "Box C is empty. Every box gets a copy of the sample." Wrong (uneven boxes): "Twelve pads, but not three boxes of four. Every box matches the sample."

**Steps:** The guide points to the flat-pack stock. Press E at it three times to set three boxes out, then press Enter at the stock to confirm `boxes = 3`. Stack four loose pads on the sample tray and press Enter to confirm `forms_per_box = 4`. Press the photocopier: it prints a bundle of four into your hand. Drop it in box A. Do the same for box B and box C, then press Enter at a box to confirm `forms_packed = 12`. Leave the sample on its tray. Run and Check.

#### C2: Act

**Story:** A smaller order: two boxes, five pads in each.

**Pip:** "Two boxes of five. The third box isn't part of this order."

```python
boxes = 2
forms_per_box = 5
forms_packed = boxes * forms_per_box
```

**Expected:** boxes is 2, forms_per_box is 5 and forms_packed is 10.

**Pip, on RUN:** Right: "2 boxes of 5 is 10. Spot on." Wrong (three boxes packed): "boxes is 2. Box C wasn't set out for this order." Wrong (seven pads): "Two boxes of five isn't two plus five. One copy of the five for each box." Wrong (the sample changed between copies): "Box B has more than box A. The sample changed after you copied it, and the first copy kept the old size."

**Steps:** Set out two boxes and press Enter at the stock to confirm `boxes = 2`. Stack five pads on the sample tray and press Enter to confirm `forms_per_box = 5`. Press the copier once for each box and pack each bundle, then press Enter at a box to confirm `forms_packed = 10`. Run and Check.

#### C3: Act

**Story:** Four departments upstairs have each asked for three pads of forms. Each department gets its own outgoing tray.

**Pip:** "Four departments, three pads each. Same idea as the boxes, grouped the other way."

```python
departments = 4
forms_per_department = 3
forms_sent = departments * forms_per_department
```

**Expected:** departments is 4, forms_per_department is 3 and forms_sent is 12.

**Pip, on RUN:** Right: "4 departments of 3 is 12: the same 12 as the three boxes of four, grouped the other way." Wrong (seven pads): "departments is 4 and forms_per_department is 3. Did you add them, or make the group once per department?" Wrong (a tray left empty or uneven): "Every department's tray matches the sample."

**Steps:** Set out four trays from the tray stack and press Enter at the stack to confirm `departments = 4`. Stack three pads on the sample tray and press Enter to confirm `forms_per_department = 3`. Press the copier once for each tray and put one bundle in each, then press Enter at a tray to confirm `forms_sent = 12`. Run and compare with C1.

#### C4: Explain

**Story:** Five trays of parcels for the mail room, two parcels in each. The copier can't copy parcels, so this time you carry every group yourself.

**Pip:** "No copier for parcels. Two per trip, one trip per tray. Then tell me why we multiply here instead of adding."

```python
trays = 5
parcels_per_tray = 2
parcels_loaded = trays * parcels_per_tray
```

**Expected:** trays is 5, parcels_per_tray is 2 and parcels_loaded is 10.

**Pip, on RUN:** Right: "5 trays of 2 is 10, every tray the same size. And look: the trolley's free." Wrong (uneven trays): "Ten parcels, but not five trays of two. Every tray matches the sample." Wrong (seven parcels): "Five trays of two isn't five plus two. Which tray didn't get its trip?"

**Steps:** Set out five trays from the tray stack and press Enter at the stack to confirm `trays = 5`. Put two parcels on the sample tray and press Enter to confirm `parcels_per_tray = 2`. Pick up two parcels, the size of the sample, and put them in a tray; make the same trip for every tray, then press Enter at a tray to confirm `parcels_loaded = 10`. Run and check. On success the trays load onto the stuck trolley and it rolls into the lift. Explain why multiplication fits this grouping.

**Explain question, Pip:** "You made the same trip five times, two parcels each. Why is that five times two, and not five plus two?"

**Ending, Pip:** "All boxed and labelled. Next stop: the invoice corner. Their numbers have fees on top, and the order you work them out matters."

### Floor 6: Invoice Corner

| Detail    | Description                                                 |
| --------- | ----------------------------------------------------------- |
| Objective | Check invoices with base amounts and repeated fees.         |
| Concept   | Order of operations.                                        |
| Props     | Invoice board, fee tokens, base-value tiles, total display. |
| Items and purpose | Board (check_only); TotalCounter (input_needed); BaseTile (check_and_contain); FeeToken1-3 (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | Lights flicker by the board. Use the emergency-lit route.   |

**Story: Fees First.** In the invoice corner, every bill has a base amount plus repeated fees. Hana, a composed senior coworker who checks the invoices before they go out, has one rule: work out the repeated part first. The lights by the invoice board keep flickering, so follow the emergency-lit route.

**Hana's rule:** "Multiply before you add or take away. Otherwise every invoice is wrong."

#### C1: Guided

**Story:** An invoice of 10, with a fee of 2 charged three times.

**Hana:** "Work out the three fees first, then add the base. Show me the total."

```python
base = 10
fee = 2
total = base + fee * 3
```

**Expected:** total is 16.

**Pip, on RUN:** Right: "fee × 3 is 6, plus 10 is 16. Hana will sign that." Wrong: "If you added first you'd get 36. Do the fee times 3 before adding the base."

**Steps:** The guide points to the fee operation. Calculate the repeated fee first, add the base amount, Run, and Check.

#### C2: Act

**Story:** Twenty sheets were in stock, and two jobs each used three.

**Hana:** "Take away what was used, but work out the used amount first."

```python
starting = 20
used = 3
total = starting - used * 2
```

**Expected:** total is 14.

**Pip, on RUN:** Right: "3 × 2 is 6, and 20 − 6 is 14." Wrong: "used * 2 happens before the subtraction. What's 3 times 2?"

**Steps:** Calculate the multiplied amount before subtracting it from the starting value.

#### C3: Act

**Story:** A plain test invoice: a + b × c.

**Hana:** "Same rule, no story. Multiply, then add."

```python
a = 4
b = 2
c = 3
total = a + b * c
```

**Expected:** total is 10.

**Pip, on RUN:** Right: "2 × 3 = 6, plus 4 is 10." Wrong: "b times c comes first. Then add a."

**Steps:** Work out the multiplication first, then add the remaining value. Run and Check.

#### C4: Explain

**Story:** A rate invoice: a base of 6 at rate 2, with 4 extra.

**Hana:** "Act it out, then explain to me why the multiplication goes first."

```python
base = 6
rate = 2
extra = 4
total = base * rate + extra
```

**Expected:** total is 16.

**Pip, on RUN:** Right: "6 × 2 is 12, plus 4 is 16." Wrong: "base * rate first, then + extra."

**Steps:** Act out multiplication, then addition. Run and Check. Explain why the multiplication happens first.

**Explain question, Hana:** "Why did base × rate happen before adding the extra?"

**Ending, Hana:** "Every invoice checks out. Stock reconciliation is next. Their totals don't match, and they need someone who can use all four of these."

### Floor 7: Stock Reconciliation

| Detail    | Description                                                                   |
| --------- | ----------------------------------------------------------------------------- |
| Objective | Resolve mismatched office totals.                                             |
| Concept   | Arithmetic integration. No new concept.                                       |
| Props     | Running-total board, delivery trays, stock cards.                             |
| Items and purpose | Running-total board (check_only); Total counter (input_needed); Delivery trays (check_and_contain); Stock cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A maintenance cart narrows one aisle. Use the route around the records table. |

**Story: Seven of Everything.** Stock reconciliation is where the office's numbers get checked against each other. Today every record should come to 7, but each one was worked out a different way. A maintenance cart narrows one aisle, so take the route round the records table.

**Pip's rule:** "Same answer, different paths. Follow each calculation step by step and you'll land on 7."

#### C1: Act

**Story:** A running total starts the day at zero, then two deliveries come in.

**Pip:** "Start at zero. Add four, then add three, and keep the running total."

```python
total = 0
total = total + 4
total = total + 3
```

**Expected:** total is 7.

**Pip, on RUN:** Right: "0, then 4, then 7. The running total kept up." Wrong: "Each line adds to the total from the line before. Where did it go off?"

**Steps:** Start at zero, add four, then add three. Run and compare the running total.

#### C2: Act

**Story:** Ten items were in stock, and three were used this morning.

**Pip:** "Take the used ones away from stock. What's left?"

```python
stock = 10
used = 3
left = stock - used
```

**Expected:** left is 7.

**Pip, on RUN:** Right: "10 − 3 = 7. left matches." Wrong: "left is stock minus used. Count the tokens you removed."

**Steps:** Set ten stock tokens, remove three, Run, and Check.

#### C3: Act

**Story:** Two boxes of three, plus one extra found under the desk.

**Pip:** "Group first, then add the extra."

```python
boxes = 2
items_per_box = 3
extra = 1
total = boxes * items_per_box + extra
```

**Expected:** total is 7.

**Pip, on RUN:** Right: "2 × 3 is 6, plus 1 is 7." Wrong: "Multiply the boxes first, then add the extra item."

**Steps:** Count the grouped items, add the extra item, then Run and Check.

#### C4: Explain

**Story:** The last record: a base of 5, copied twice, minus 3 used.

**Pip:** "Work it out, then tell me which operation goes first."

```python
base = 5
copies = 2
used = 3
total = base * copies - used
```

**Expected:** total is 7.

**Pip, on RUN:** Right: "5 × 2 is 10, minus 3 is 7. All four records agree!" Wrong: "base times copies first, then take away used."

**Steps:** Multiply the base by the copy count, subtract the used amount, Run, and Check. Explain which operation happens first.

**Explain question, Pip:** "In base * copies - used, which operation happens first, and why?"

**Ending, Pip:** "Seven, seven, seven, seven. Reconciled! The accounts checkpoint upstairs has a bigger problem: an invoice that's simply wrong."

### Floor 8: Accounts Checkpoint

| Detail    | Description                                                                        |
| --------- | ---------------------------------------------------------------------------------- |
| Objective | Find why an invoice requests too many pages. The work order requests three copies. |
| Concept   | Debugging a faulty numeric value.                                                  |
| Props     | Work order, copy dial, page stack, invoice display.                                |
| Items and purpose | Work order, Invoice display (check_only); Copy dial (input_needed); Page stack (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A cart blocks the direct route. Use the side entrance.                             |

**Story: Too Many Pages.** The accounts checkpoint signs off every job before it's billed. This morning one invoice asks to be paid for 8 pages, but the work order clearly says three copies of a two-page form. Hana wants you to warm up on a few known-good jobs, then find the bug. A cart blocks the direct route, so use the side entrance.

**Hana's rule:** "When the result is wrong, don't guess. Read the order, find the value that doesn't match it, and fix that one value."

#### C1: Act

**Story:** A correct job to start with: three copies of a two-page form.

**Hana:** "Set it up the way the work order says, and check the pages."

```python
copies = 3
pages_per_copy = 2
pages = copies * pages_per_copy
```

**Expected:** pages is 6.

**Pip, on RUN:** Right: "3 × 2 = 6 pages. That's a good job." Wrong: "pages is copies times pages_per_copy. Check both values against the order."

**Steps:** Set three copies and two pages per copy. Run and check the expected total.

#### C2: Act

**Story:** A familiar invoice: a base of 10 and three fees of 2.

**Hana:** "You've seen this one. Fees first."

```python
base = 10
fee = 2
total = base + fee * 3
```

**Expected:** total is 16.

**Pip, on RUN:** Right: "16, same as the invoice corner." Wrong: "fee * 3, then add the base."

**Steps:** Act out the fee calculation and addition. Run and check.

#### C3: Act

**Story:** Three boxes of four items for the stockroom.

**Hana:** "Count what the boxes hold."

```python
boxes = 3
items_per_box = 4
total = boxes * items_per_box
```

**Expected:** total is 12.

**Pip, on RUN:** Right: "3 × 4 = 12." Wrong: "boxes times items_per_box. How many in each box?"

**Steps:** Count the items represented by the boxes. Run and compare.

#### C4: Debug

**Story:** The bad invoice. It says 8 pages, and the work order says three copies of two pages.

**Hana:** "Run it as it is. Then compare every value with the work order. One of them is wrong."

```python
copies = 4
pages_per_copy = 2
pages = copies * pages_per_copy
```

**Expected before fix:** pages is 8.

**Expected after fix:** Change copies to 3; pages becomes 6.

**Pip, on RUN:** Before the fix: "pages is 8, and the work order expects 6. Which value doesn't match the order?" After the fix: "copies is 3 now, and pages is 6. The invoice matches the work order!"

**Steps:** Read the work order. Run or observe the faulty result. Find the incorrect copy count. Fix it to three. Act out the corrected job, Run again, Check, and explain the mismatch.

**Explain question, Hana:** "Which value caused the wrong total, and how did you know it was that one?"

**Ending, Hana:** "Invoice fixed and signed. That's the lobby and admin floors done. Security is upstairs, and from here on your badge decides where you can go."

## Chapter 2: Security and Access

### Floor 9: Badge Gate

| Detail    | Description                                                  |
| --------- | ------------------------------------------------------------ |
| Objective | Open the gate for a valid badge.                             |
| Concept   | Conditional tests. Comparisons are introduced as part of if. |
| Props     | Badge reader, badge tokens, gate indicator.                  |
| Items and purpose | Badge reader (toggle_gate); Gate indicator (check_only); Badge tokens (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A corridor light is out. Follow lit floor markers.           |

**Story: The First Gate.** Chapter 2 begins where the badges from Floor 1 finally matter. The badge gate checks every badge: a valid badge (1) opens it, and no badge (0) keeps it shut. A corridor light is out, so follow the lit floor markers.

**Pip's rule:** "The gate asks one question. If the answer is yes, the indented line runs. If it's no, it's skipped."

#### C1: Guided

**Story:** A staff member taps a valid badge.

**Pip:** "Check the badge against what the gate needs. If it matches, open the gate."

```python
badge = 1
gate = 0

if badge == 1:
    gate = 1
```

**Expected:** gate is 1.

**Pip, on RUN:** Right: "badge == 1 is true, so gate became 1. Open!" Wrong: "The condition is badge == 1. Is it true? Then the gate line should run."

**Steps:** The guide points to the badge reader. Compare the badge value with the required value. Set the gate when the condition passes. Run and Check.

#### C2: Act

**Story:** A visitor arrives with no badge at all.

**Pip:** "Same gate, no badge. What happens?"

```python
badge = 0
gate = 0

if badge == 1:
    gate = 1
```

**Expected:** gate is 0.

**Pip, on RUN:** Right: "badge == 1 is false, the body is skipped, and the gate stays 0." Wrong: "The gate line only runs when the condition is true. Is badge 1?"

**Steps:** Use the invalid badge. Follow the condition, Run, and Check that the gate stays closed.

#### C3: Act

**Story:** A visitor badge (2) reaches a gate that accepts any badge.

**Pip:** "This gate only asks whether there's a badge at all: is it more than zero?"

```python
badge = 2
gate = 0

if badge > 0:
    gate = 1
```

**Expected:** gate is 1.

**Pip, on RUN:** Right: "2 > 0 is true. Gate open." Wrong: "Compare badge with 0. Is 2 bigger?"

**Steps:** Compare the badge with zero. Act out the passing condition, Run, and Check.

#### C4: Explain

**Story:** Someone tries the any-badge gate with nothing.

**Pip:** "Trace it, then tell me why the gate line never ran."

```python
badge = 0
gate = 0

if badge > 0:
    gate = 1
```

**Expected:** gate is 0.

**Pip, on RUN:** Right: "0 > 0 is false, so gate stays 0." Wrong: "Is 0 greater than 0? Follow the condition exactly."

**Steps:** Trace the comparison, Run, and Check. Explain why the conditional body does not run.

**Explain question, Pip:** "badge was 0. Why didn't gate = 1 run?"

**Ending, Pip:** "The gate works. Next floor has two lanes, and every visitor goes down one or the other."

### Floor 10: Two-Lane Entry

| Detail    | Description                                        |
| --------- | -------------------------------------------------- |
| Objective | Route visitors through one of two lanes.           |
| Concept   | else.                                              |
| Props     | Two-lane gate, badge reader, lane indicators.      |
| Items and purpose | Two-lane gate, Badge reader (toggle_gate); Lane indicators (check_only); RunConsole (run_trigger). |
| Obstacle  | A spill blocks one approach. Use the open walkway. |

**Story: Two Lanes.** The entry floor splits everyone into two lanes. Staff badges (1) go through lane one, and everyone else (no badge, or a visitor badge) is sent to lane two to be checked. Nobody is left standing at the reader. A spill blocks one approach, so use the open walkway.

**Pip's rule:** "if picks lane one. else catches everyone else. One of them always runs."

#### C1: Guided

**Story:** A staff badge at the reader.

**Pip:** "Valid badge, so where does it go?"

```python
badge = 1
gate = 0

if badge == 1:
    gate = 1
else:
    gate = 2
```

**Expected:** gate is 1.

**Pip, on RUN:** Right: "badge == 1, so lane 1. The else was skipped." Wrong: "The if passed. Which lane does that branch set?"

**Steps:** The guide identifies the badge reader. Follow the passing condition to lane one, Run, and Check.

#### C2: Act

**Story:** No badge this time.

**Pip:** "The if fails, so who catches them?"

```python
badge = 0
gate = 0

if badge == 1:
    gate = 1
else:
    gate = 2
```

**Expected:** gate is 2.

**Pip, on RUN:** Right: "else sends them to lane 2." Wrong: "When the if is false, the else runs. What does it set gate to?"

**Steps:** Follow the failing condition into the alternative lane. Run and Check.

#### C3: Act

**Story:** A visitor badge (2) arrives at a reader that only lets staff badges through lane one.

**Pip:** "It's a badge, but is it a 1?"

```python
badge = 2
gate = 0

if badge == 1:
    gate = 1
else:
    gate = 2
```

**Expected:** gate is 2.

**Pip, on RUN:** Right: "2 isn't 1, so else: lane 2, the visitor lane." Wrong: "badge == 1 asks for exactly 1. Is 2 equal to 1?"

**Steps:** Compare the badge, select the alternative route, Run, and Check.

#### C4: Explain

**Story:** A staff badge again, to finish.

**Pip:** "Run it, then tell me why only one branch ran."

```python
badge = 3
badge = badge - 2
gate = 0

if badge > 1:
    gate = 1
else:
    gate = 2
```

**Expected:** gate is 2.

**Pip, on RUN:** Right: "lane 1, and the else never ran." Wrong: "Only one branch runs. Which one passed?"

**Steps:** Work out the badge value before you reach the reader. Compare it with one, pick the lane, Run, and Check. Explain why a badge that started at three still goes to lane two.

**Explain question, Pip:** "The badge was 1. Why didn't the else run too?"

**Ending, Pip:** "Two lanes, no queue. The next floor sorts service tickets, and two lanes won't be enough."

### Floor 11: Priority Routing

| Detail    | Description                                              |
| --------- | -------------------------------------------------------- |
| Objective | Send service tickets to the correct lane.                |
| Concept   | Chained conditions.                                      |
| Props     | Numbered tickets, three lane signs, routing board.       |
| Items and purpose | Three lane signs, Routing board (check_only); Numbered tickets (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | Boxes narrow the route. Take the marked alternate aisle. |

**Story: Three Lanes.** Service tickets for every floor come through priority routing. Priority 1 goes to the fast lane, priority 2 to the standard lane, and anything else to the general queue. The checks run in order, and the first match wins. Boxes narrow the route, so take the marked alternate aisle.

**Pip's rule:** "Check top to bottom. The first condition that's true picks the lane, and the rest are skipped."

#### C1: Guided

**Story:** An urgent ticket, priority 1.

**Pip:** "Read the checks from the top. Where does priority 1 land?"

```python
priority = 1
lane = 0

if priority == 1:
    lane = 1
elif priority == 2:
    lane = 2
else:
    lane = 3
```

**Expected:** lane is 1.

**Pip, on RUN:** Right: "First check matches, lane 1." Wrong: "priority == 1 is the very first check. Is it true?"

**Steps:** The guide points to the priority ticket. Follow the first matching branch, Run, and Check.

#### C2: Act

**Story:** A standard ticket, priority 2.

**Pip:** "The first check fails. What about the next one?"

```python
priority = 2
lane = 0

if priority == 1:
    lane = 1
elif priority == 2:
    lane = 2
else:
    lane = 3
```

**Expected:** lane is 2.

**Pip, on RUN:** Right: "elif priority == 2 matches, lane 2." Wrong: "Skip past the failed if and test the elif."

**Steps:** Check the first condition, then the elif condition. Run and Check the selected lane.

#### C3: Act

**Story:** An odd ticket marked priority 4.

**Pip:** "It matches nothing above. Where does it go?"

```python
priority = 4
lane = 0

if priority == 1:
    lane = 1
elif priority == 2:
    lane = 2
else:
    lane = 3
```

**Expected:** lane is 3.

**Pip, on RUN:** Right: "else catches it, lane 3." Wrong: "4 isn't 1 or 2, so the else runs."

**Steps:** Test each condition in order. When neither matches, use the fallback lane.

#### C4: Explain

**Story:** Another priority 2 ticket.

**Pip:** "Route it, then tell me why the else didn't run."

```python
priority = 1
priority = priority + 2
lane = 0

if priority > 2:
    lane = 3
elif priority > 0:
    lane = 1
else:
    lane = 2
```

**Expected:** lane is 3.

**Pip, on RUN:** Right: "lane 2, and the else was skipped." Wrong: "Once the elif matches, nothing below it runs."

**Steps:** Work out the ticket's priority first. Test each condition from the top and stop at the first one that passes. Run and Check. Explain why lane 1 is not chosen even though `priority > 0` is also true.

**Explain question, Pip:** "priority was 2. Why was the else skipped?"

**Ending, Pip:** "Every ticket is in its lane. The escort checkpoint is next, and there, one check isn't enough."

### Floor 12: Escort Checkpoint

| Detail    | Description                                                                         |
| --------- | ----------------------------------------------------------------------------------- |
| Objective | Admit a visitor only when both checks pass.                                         |
| Concept   | Logical and.                                                                        |
| Props     | Paired readers, indicator lights, entry gate.                                       |
| Items and purpose | Paired readers, Entry gate (toggle_gate); Indicator lights (check_only); RunConsole (run_trigger). |
| Obstacle  | Alarm noise is distracting but leaves indicators visible. Follow the safety stripe. |

**Story: Both Checks.** The escort checkpoint guards the restricted floors above. A visitor gets through only with a valid badge and a staff escort standing beside them. Hana runs the checkpoint today. The alarm keeps sounding, but the indicators still work, so follow the safety stripe.

**Hana's rule:** "and means both. If either check fails, the door stays shut."

#### C1: Guided

**Story:** A visitor with a valid badge and an escort.

**Hana:** "Badge and escort, both present. Admit them?"

```python
badge = 1
escort = 1
admitted = 0

if badge == 1 and escort == 1:
    admitted = 1
```

**Expected:** admitted is 1.

**Pip, on RUN:** Right: "Both true, so admitted is 1." Wrong: "The and needs both checks true. Check each reader."

**Steps:** The guide points to both readers. Pass both checks, Run, and Check.

#### C2: Act

**Story:** A valid badge, but the escort has stepped away.

**Hana:** "Badge yes, escort no. Your call."

```python
badge = 1
escort = 0
admitted = 0

if badge == 1 and escort == 1:
    admitted = 1
```

**Expected:** admitted is 0.

**Pip, on RUN:** Right: "One check failed, so admitted stays 0." Wrong: "and needs both. Is escort 1?"

**Steps:** Pass the badge check but fail the escort check. Run and Check.

#### C3: Act

**Story:** An escort is waiting, but the visitor's badge isn't valid.

**Hana:** "The other way round now."

```python
badge = 0
escort = 1
admitted = 0

if badge == 1 and escort == 1:
    admitted = 1
```

**Expected:** admitted is 0.

**Pip, on RUN:** Right: "badge fails, so they're not admitted." Wrong: "Even with an escort, a bad badge fails the and."

**Steps:** Fail the badge check but pass the escort check. Run and Check.

#### C4: Explain

**Story:** No badge, no escort.

**Hana:** "Easy one. Then explain it to me."

```python
badge = 0
escort = 0
admitted = 0

if badge == 1 and escort == 1:
    admitted = 1
```

**Expected:** admitted is 0.

**Pip, on RUN:** Right: "Both false, admitted 0." Wrong: "Neither check passed. Should the body run?"

**Steps:** Fail both checks, Run, and Check. Explain what must be true for admission.

**Explain question, Hana:** "In the last case, which part of badge == 1 and escort == 1 failed first, and does it matter?"

**Ending, Hana:** "Checkpoint secure. Night access is next, after hours. The rule there is kinder: one check is enough."

### Floor 13: Night Access

| Detail    | Description                                      |
| --------- | ------------------------------------------------ |
| Objective | Permit access when a badge or escort is present. |
| Concept   | Logical or.                                      |
| Props     | Badge reader, escort panel, access indicator.    |
| Items and purpose | Badge reader, Escort panel (toggle_gate); Access indicator (check_only); RunConsole (run_trigger). |
| Obstacle  | Main lights are out. Use emergency lighting.     |

**Story: After Hours.** At night the main lights are out and the building runs on emergency lighting. Night access is relaxed on purpose: either a valid badge or a staff escort gets you in, so the cleaners and late visitors aren't stranded. Use the emergency lighting to find your way.

**Hana's rule:** "or means at least one. Only when both checks fail does the door stay shut."

#### C1: Guided

**Story:** A late worker with a valid badge and no escort.

**Hana:** "Badge is enough at night. Let them in?"

```python
badge = 1
escort = 0
admitted = 0

if badge == 1 or escort == 1:
    admitted = 1
```

**Expected:** admitted is 1.

**Pip, on RUN:** Right: "badge passes, so admitted is 1." Wrong: "or only needs one check true. Is the badge 1?"

**Steps:** The guide points to the two possible access checks. Pass the badge check, Run, and Check.

#### C2: Act

**Story:** A visitor without a badge, but with an escort.

**Hana:** "No badge, but someone's with them."

```python
badge = 0
escort = 1
admitted = 0

if badge == 1 or escort == 1:
    admitted = 1
```

**Expected:** admitted is 1.

**Pip, on RUN:** Right: "escort passes, admitted 1." Wrong: "The escort check alone is enough for or."

**Steps:** Fail the badge check, pass the escort check, Run, and Check.

#### C3: Act

**Story:** Both a badge and an escort.

**Hana:** "Both checks pass. Any problem?"

```python
badge = 1
escort = 1
admitted = 0

if badge == 1 or escort == 1:
    admitted = 1
```

**Expected:** admitted is 1.

**Pip, on RUN:** Right: "Admitted. or is happy with both." Wrong: "or allows both being true too."

**Steps:** Pass both checks, Run, and Check.

#### C4: Explain

**Story:** Someone at the door with no badge and no escort.

**Hana:** "Trace it, then tell me why they stay outside."

```python
badge = 0
escort = 0
admitted = 0

if badge == 1 or escort == 1:
    admitted = 1
```

**Expected:** admitted is 0.

**Pip, on RUN:** Right: "Both fail, admitted 0." Wrong: "or needs at least one true. Are any?"

**Steps:** Fail both checks, Run, and Check. Explain why neither access route passes.

**Explain question, Hana:** "Why did the last visitor stay outside when the night rule is so relaxed?"

**Ending, Hana:** "That's security done. Copy and mail operations are next, and they repeat the same job again and again."

## Chapter 3: Copy and Mail Operations

### Floor 14: Copy Room

| Detail    | Description                                                             |
| --------- | ----------------------------------------------------------------------- |
| Objective | Process print jobs with a known number of repetitions.                  |
| Concept   | Counted for loop.                                                       |
| Props     | Copier, job cards, output counter.                                      |
| Items and purpose | Copier (check_only); Output counter (input_needed); Job cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A service cart blocks the copier approach. Use the marked service path. |

**Story: Again and Again.** Chapter 3 starts in the copy room, where the same job runs over and over. Instead of writing the same line five times, the job card says how many times to repeat it, and the copier does the rest. A service cart blocks the copier approach, so use the marked service path.

**Pip's rule:** "range(3) means three runs. The indented line repeats once per run."

#### C1: Guided

**Story:** A job card asks for three copies.

**Pip:** "Start at zero. The loop adds one copy each time round."

```python
copies = 0
jobs = 3

for i in range(jobs):
    copies = copies + 1
```

**Expected:** copies is 3.

**Pip, on RUN:** Right: "Three times round, copies is 3." Wrong: "range(3) repeats three times. Count the copies you made."

**Steps:** The guide points to the job card, which sets how many passes the copier makes. Act out one increment on the output counter per pass, Run, and Check.

#### C2: Act

**Story:** Four copies for a meeting.

**Pip:** "Same loop, a different count."

```python
copies = 0
sheets = 0

for i in range(4):
    copies = copies + 1
    sheets = sheets + 2
```

**Expected:** copies is 4 and sheets is 8.

**Pip, on RUN:** Right: "range(4), so 4 copies." Wrong: "How many times does range(4) repeat?"

**Steps:** Keep copies on the output counter and sheets on a job card. On every pass, update both before starting the next pass. Run and Check.

#### C3: Act

**Story:** A quick job: two copies.

**Pip:** "Short one."

```python
copies = 0
jobs = 2
jobs = jobs + 3

for i in range(jobs):
    copies = copies + 1

if copies > 4:
    copies = copies - 1
```

**Expected:** jobs is 5 and copies is 4.

**Pip, on RUN:** Right: "2 copies, done." Wrong: "range(2) runs twice."

**Steps:** Work out the job count before the copier starts. Act out every pass, then check whether more than four copies came out; if so, pull one for a jam check. Run and Check.

#### C4: Explain

**Story:** Five copies of the floor plan.

**Pip:** "Run it, then tell me how the loop knew to stop."

```python
copies = 0

for i in range(3):
    copies = copies + 2

for i in range(2):
    copies = copies + 1
```

**Expected:** copies is 8.

**Pip, on RUN:** Right: "Five runs, copies is 5." Wrong: "range(5) gives five turns, one copy each."

**Steps:** Run the first job to the end before starting the second. Track the output counter through every pass, Run, and Check. Explain how many passes happened in total and how much each loop added.

**Explain question, Pip:** "How did the loop know to stop after five copies?"

**Ending, Pip:** "The copier's all caught up. Mail sorting is next. They loop too, but they keep a running total as they go."

### Floor 15: Mail Sorting

| Detail    | Description                                         |
| --------- | --------------------------------------------------- |
| Objective | Track a running total across repeated batches.      |
| Concept   | Accumulator pattern. Reuses loops and addition.     |
| Props     | Sorting trays, batch cards, running-total board.    |
| Items and purpose | Running-total board (check_only); Sorting trays (check_and_contain); Batch cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A cart blocks the direct route. Use the open aisle. |

**Story: Batches.** Mail arrives in batches, and every batch holds the same number of letters. The sorting room keeps a running total on the board: start at zero, then add each batch as it's sorted. It's a loop and addition working together. A cart blocks the direct route, so use the open aisle.

**Pip's rule:** "Start the total at zero, and add inside the loop. Each run adds one batch to the pile."

#### C1: Guided

**Story:** Three batches of two letters each.

**Pip:** "Total starts at zero. Each batch adds two."

```python
total = 0
batch = 2

for i in range(3):
    total = total + batch
```

**Expected:** total is 6.

**Pip, on RUN:** Right: "2, 4, 6. The total kept growing." Wrong: "total = total + 2 runs three times. Did it add every time?"

**Steps:** The guide points to the batch card and the total board. Add the batch to the running total on each of three passes, Run, and Check.

#### C2: Act

**Story:** Four batches of one parcel each.

**Pip:** "Small batches, more of them."

```python
total = 0
batch = 1

for i in range(3):
    total = total + batch
    batch = batch + 1
```

**Expected:** total is 6 and batch is 4.

**Pip, on RUN:** Right: "4 parcels in total." Wrong: "Add one per run, four runs."

**Steps:** On each pass, add the current batch to the total board, then raise the batch card by one. Run and Check.

#### C3: Act

**Story:** Three batches of three letters.

**Pip:** "Keep adding to the same total."

```python
total = 0
batch = 3

for i in range(2):
    batch = batch - 1
    total = total + batch
```

**Expected:** total is 3 and batch is 1.

**Pip, on RUN:** Right: "3, 6, 9." Wrong: "Check the total after each batch."

**Steps:** On each pass, lower the batch card first, then add the new batch to the total board. Run and Check.

#### C4: Explain

**Story:** Two big batches of five.

**Pip:** "Sort them, then tell me why the total starts at zero."

```python
total = 0
batch = 4

for i in range(3):
    if batch > 2:
        total = total + batch
    batch = batch - 1
```

**Expected:** total is 7 and batch is 1.

**Pip, on RUN:** Right: "5, then 10. Sorted!" Wrong: "Two runs, five each. Where does the total start?"

**Steps:** On each pass, add the batch to the total board only if it is above two, then lower the batch card. Run and Check. Explain why the last batch was not added, and why the batch card still changed on that pass.

**Explain question, Pip:** "Why does total have to start at 0 before the loop?"

**Ending, Pip:** "All the mail's sorted and counted. Down at the loading dock, the deliveries don't come in neat batches."

### Floor 16: Loading Dock

| Detail    | Description                                           |
| --------- | ----------------------------------------------------- |
| Objective | Process parcels until none remain.                    |
| Concept   | while loop.                                           |
| Props     | Parcel tokens, remaining-count display, dock markers. |
| Items and purpose | Dock markers (check_only); Remaining-count display (input_needed); Parcel tokens (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | Dock lights flicker. Follow the emergency-lit strip.  |

#### C1: Guided

```python
remaining = 2
passes = 0

while remaining > 0:
    remaining = remaining - 1
    passes = passes + 1
```

**Expected:** passes is 2 and remaining is 0.

**Steps:** The guide points to the remaining counter. Reduce it one parcel per pass until the condition fails. Run and Check.

#### C2: Act

```python
remaining = 5
passes = 0

while remaining > 1:
    remaining = remaining - 2
    passes = passes + 1
```

**Expected:** passes is 2 and remaining is 1.

**Steps:** Remove two parcels per pass, but check the remaining-count display against one before every pass. Run and Check why one parcel is left on the dock.

#### C3: Act

```python
remaining = 4
passes = 0

while remaining > 0:
    if remaining > 2:
        remaining = remaining - 2
    else:
        remaining = remaining - 1
    passes = passes + 1
```

**Expected:** passes is 3 and remaining is 0.

**Steps:** On each pass, decide whether to move two parcels or one from the remaining count, then mark the pass. Run and Check.

#### C4: Explain

```python
remaining = 0
passes = 0

while remaining > 0:
    remaining = remaining - 1
    passes = passes + 1

if passes == 0:
    remaining = 3
```

**Expected:** passes is 0 and remaining is 3.

**Steps:** Check the condition before the first pass. If no pass happens, a new delivery of three parcels arrives. Run and Check. Explain why the loop body never ran.

### Floor 17: Printer Station

| Detail    | Description                                             |
| --------- | ------------------------------------------------------- |
| Objective | Fix a print run that repeats once too many.             |
| Concept   | Debug a faulty loop value.                              |
| Props     | Print request, copy-count display, output counter.      |
| Items and purpose | Print request, Copy-count display (check_only); Output counter (input_needed); RunConsole (run_trigger). |
| Obstacle  | A spill blocks the printer approach. Use the dry route. |

#### C1: Act

```python
copies = 2
printed = 0

for i in range(copies):
    printed = printed + 1
```

**Expected:** printed is 2.

**Steps:** Read the copy count from the print request and set the copy-count display. Act out one print on the output counter per pass, Run, and Check.

#### C2: Act

```python
copies = 3
printed = 0

while printed < copies:
    printed = printed + 1
```

**Expected:** printed is 3.

**Steps:** Compare the output counter with the copy-count display before every pass. Keep printing while it is lower, Run, and Check.

#### C3: Act

```python
requests = 2
copies = requests * 2
printed = 0

for i in range(copies):
    printed = printed + 1
```

**Expected:** copies is 4 and printed is 4.

**Steps:** Each print request needs two copies. Work out the copy-count display from the requests, then act out every pass. Run and Check.

#### C4: Debug

```python
requests = 3
copies = requests + 1
printed = 0

for i in range(copies):
    printed = printed + 1
```

**Expected before fix:** printed is 4.

**Expected after fix:** Change `copies = requests + 1` to `copies = requests`; printed is 3.

**Steps:** Read the print request for three copies. Observe the four-copy result. Trace where the copy count comes from, fix the calculation, Act out the corrected run, Run again, Check, and explain why the extra pass happened.

## Chapter 4: Records and Dispatch

### Floor 18: Filing Nook

| Detail    | Description                                           |
| --------- | ----------------------------------------------------- |
| Objective | Organize stock records as an ordered collection.      |
| Concept   | Lists.                                                |
| Props     | Labeled bins, stock card, filing shelf.               |
| Items and purpose | Labeled bins, Filing shelf (check_and_contain); Stock card (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | Boxes block one aisle. Use the alternate shelf aisle. |

#### C1: Guided

```python
stock = [2, 4, 1]
```

**Expected:** The list contains 2, 4, and 1 in that order.

**Steps:** The guide points to the first bin. Place each value in list order, Run, and Check.

#### C2: Act

```python
boxes = 3
spare = 1
folders = [boxes, spare]
```

**Expected:** The list contains 3 and 1 in that order.

**Steps:** Read the two values off the stock card first. Place them in the bins in the order the list names them, Run, and Check.

#### C3: Act

```python
first = 2
second = first + 3
deliveries = [first, second, 2]
```

**Expected:** The list contains 2, 5, and 2 in that order.

**Steps:** Work out second before you fill any bin. Arrange the three delivery values in order, Run, and Check.

#### C4: Explain

```python
tickets = [1, 4, 3]
urgent = 4

if urgent > 3:
    tickets = [urgent, 1, 3]
```

**Expected:** The list contains 4, 1, and 3 in that order.

**Steps:** Arrange the first list, decide whether the check passes, and rearrange the bins if it does. Run and Check. Explain what information the new order preserves that the old one did not.

### Floor 19: Cabinet Index

| Detail    | Description                                                          |
| --------- | -------------------------------------------------------------------- |
| Objective | Retrieve a record from a specified position.                         |
| Concept   | List indexing.                                                       |
| Props     | Indexed drawer slots, stock card, retrieval tray.                    |
| Items and purpose | Indexed drawer slots, Retrieval tray (check_and_contain); Stock card (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | Light is out by the cabinets. Use the emergency lamp and open aisle. |

#### C1: Guided

```python
stock = [2, 4, 1]
picked = stock[0]
```

**Expected:** picked is 2.

**Steps:** The guide highlights the first slot. Retrieve index zero, Run, and Check.

#### C2: Act

```python
stock = [2, 4, 1]
slot = 0
slot = slot + 2
picked = stock[slot]
```

**Expected:** picked is 1.

**Steps:** Work out which drawer slot to open before you touch the cabinet. Retrieve that drawer into the retrieval tray, Run, and Check.

#### C3: Act

```python
stock = [2, 4, 1]
slot = 0

if stock[0] < 3:
    slot = 1

picked = stock[slot]
```

**Expected:** picked is 4.

**Steps:** Read the first drawer on the stock card and decide which slot to open. Retrieve that drawer into the retrieval tray, Run, and Check.

#### C4: Explain

```python
folders = [3, 5, 7]
picked = folders[0]

for i in range(3):
    if folders[i] > picked:
        picked = folders[i]
```

**Expected:** picked is 7.

**Steps:** Start with the first drawer in the retrieval tray. On each pass, open the drawer whose index matches i and swap it in if it holds more. Run and Check. Explain why the passes use indexes 0, 1, and 2, and why the first position is index zero.

### Floor 20: Records Update

| Detail    | Description                                                |
| --------- | ---------------------------------------------------------- |
| Objective | Correct one stock entry without changing the others.       |
| Concept   | Updating a list item.                                      |
| Props     | Record slots, correction cards, update counter.            |
| Items and purpose | Record slots (check_and_contain); Update counter (input_needed); Correction cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A spill blocks one cabinet front. Use the adjacent drawer. |

#### C1: Guided

```python
stock = [2, 4, 1]
stock[1] = 5
```

**Expected:** stock is [2, 5, 1].

**Steps:** The guide highlights index one. Replace that entry with five, Run, and Check.

#### C2: Act

```python
stock = [2, 4, 1]
stock[0] = stock[0] + 3
```

**Expected:** stock is [5, 4, 1].

**Steps:** Read the first entry, add three to it, and put the result back in the same slot. Run and check that the other two remain unchanged.

#### C3: Act

```python
stock = [2, 4, 1]

if stock[2] < 2:
    stock[2] = 6

stock[1] = stock[1] * 2
```

**Expected:** stock is [2, 8, 6].

**Steps:** Check whether the last entry is low and replace it if so. Then double the middle entry. Run and Check.

#### C4: Explain

```python
stock = [2, 4, 1]

for i in range(3):
    stock[i] = stock[i] + 1

picked = stock[1]
```

**Expected:** stock is [3, 5, 2] and picked is 5.

**Steps:** On each pass, add one to the slot whose index matches i, then retrieve the middle entry. Run and Check. Explain which entry each pass changed and why none was changed twice.

### Floor 21: Incoming Records

| Detail    | Description                                      |
| --------- | ------------------------------------------------ |
| Objective | Add new stock records as deliveries arrive.      |
| Concept   | Adding an item to the end of a list.             |
| Props     | Incoming-record tray, stock slots, item tokens.  |
| Items and purpose | Incoming-record tray, Stock slots (check_and_contain); Item tokens (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A cart narrows the passage. Take the side aisle. |

#### C1: Guided

```python
stock = [2, 4]
stock.append(1)
```

**Expected:** stock is [2, 4, 1].

**Steps:** The guide points to the end of the collection. Add the new item there, Run, and Check.

#### C2: Act

```python
stock = [3]

for i in range(2):
    stock.append(2)
```

**Expected:** stock is [3, 2, 2].

**Steps:** Add one item token to the end of the stock slots on every pass. Run and check how many items arrived.

#### C3: Act

```python
stock = [3, 1]
new_box = 5

if new_box > 4:
    stock.append(new_box)
else:
    stock[0] = new_box
```

**Expected:** stock is [3, 1, 5].

**Steps:** Decide which branch the incoming box takes before you touch the slots. Add it to the end or replace the first slot, Run, and Check.

#### C4: Explain

```python
stock = [4]
amount = 1

for i in range(2):
    amount = amount + 1
    stock.append(amount)
```

**Expected:** stock is [4, 2, 3].

**Steps:** Track amount on each pass and add its new value to the end. Run and Check. Explain where append places each item and why the 4 stays first.

### Floor 22: Inventory Count

| Detail    | Description                                                             |
| --------- | ----------------------------------------------------------------------- |
| Objective | Find the number of records in each collection.                          |
| Concept   | List length.                                                            |
| Props     | Inventory rack, entry markers, count display.                           |
| Items and purpose | Inventory rack (check_and_contain); Count display (input_needed); Entry markers (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | An alarm is noisy but leaves labels visible. Take the quiet side route. |

#### C1: Guided

```python
stock = [2, 4]
count = len(stock)
```

**Expected:** count is 2.

**Steps:** The guide points to the two entries. Count them, Run, and Check.

#### C2: Act

```python
stock = [2, 4, 1]
stock.append(5)
count = len(stock)
```

**Expected:** count is 4.

**Steps:** Add the new entry marker to the rack first, then count the entries, not their values. Run and Check.

#### C3: Act

```python
stock = [5, 1, 3]

if len(stock) < 4:
    stock.append(2)

count = len(stock)
```

**Expected:** count is 4.

**Steps:** Count the entries on the rack and decide whether a fourth entry marker is needed. Add it if so, count again, Run, and Check.

#### C4: Explain

```python
stock = [7]
count = 0

while count < len(stock):
    count = count + 1
```

**Expected:** count is 1.

**Steps:** Count up one entry on each pass until every entry is counted. Run and Check. Explain why the result is not seven.

### Floor 23: Records Sweep

| Detail    | Description                                                         |
| --------- | ------------------------------------------------------------------- |
| Objective | Visit every record and calculate the total quantity.                |
| Concept   | Looping over a list and accumulating a total.                       |
| Props     | Stock cards, labeled bins, running-total board.                     |
| Items and purpose | Running-total board (check_only); Labeled bins (check_and_contain); Stock cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | Lights flicker on the main aisle. Use the emergency-lit side route. |

#### C1: Guided

```python
stock = [2, 4, 1]
total = 0

for amount in stock:
    total = total + amount
```

**Expected:** total is 7.

**Steps:** The guide points to the first stock card. Visit every card in order and add its value to the running total. Run and Check.

#### C2: Act

```python
stock = [3, 3, 2]
total = 0
count = 0

for amount in stock:
    total = total + amount
    count = count + 1
```

**Expected:** total is 8 and count is 3.

**Steps:** At each stock card, add its value to the total and one to the count on the running-total board. Run and Check.

#### C3: Act

```python
stock = [5, 1, 2, 4]
total = 0

for amount in stock:
    if amount > 1:
        total = total + amount
```

**Expected:** total is 11.

**Steps:** Visit every stock card in order, but add it to the running total only if it holds more than one. Run and Check.

#### C4: Explain

```python
stock = [2, 6, 3, 5]
biggest = 0

for amount in stock:
    if amount > biggest:
        biggest = amount
```

**Expected:** biggest is 6.

**Steps:** Keep the biggest value seen so far on the running-total board. At each card, replace it only if the card holds more. Run and Check. Explain why biggest stays at 6 after the 3 and the 5.

### Floor 24: Dispatch Control

| Detail    | Description                                                          |
| --------- | -------------------------------------------------------------------- |
| Objective | Count queued jobs with positive quantities and prepare the report.   |
| Concept   | Integration. No new concept.                                         |
| Props     | Dispatch board, queue trays, ready-count display.                    |
| Items and purpose | Dispatch board (check_only); Queue trays (check_and_contain); Ready-count display (input_needed); RunConsole (run_trigger). |
| Obstacle  | Boxes block the direct aisle. Take the marked route around dispatch. |

#### C1: Act

```python
queue = [2, 0, 3]
ready = 0

for item in queue:
    if item > 0:
        ready = ready + 1
```

**Expected:** ready is 2.

**Steps:** Inspect each queue entry. Add one to the ready counter only when the entry is positive. Run and Check.

#### C2: Act

```python
queue = [0, 4, 0, 2]
ready = 0
load = 0

for item in queue:
    if item > 0:
        ready = ready + 1
        load = load + item
```

**Expected:** ready is 2 and load is 6.

**Steps:** For each positive queue tray, add one to the ready-count display and its quantity to the load on the dispatch board. Run and Check.

#### C3: Act

```python
queue = [1, 3, 0, 5]
limit = 2
ready = 0
waiting = 0

for item in queue:
    if item > limit:
        ready = ready + 1
    else:
        waiting = waiting + 1
```

**Expected:** ready is 2 and waiting is 2.

**Steps:** Compare each queue tray with the limit. Count it as ready if it is above the limit, otherwise as waiting on the dispatch board. Run and Check.

#### C4: Main request and Explain

```python
queue = [2, 0, 3, 1]
ready = 0

for item in queue:
    if item > 0:
        ready = ready + 1

waiting = len(queue) - ready
```

**Expected:** ready is 3 and waiting is 1.

**Steps:** Read the full dispatch request. Trace the queue one item at a time and act out the ready count, then work out the waiting count for the dispatch board. Run and Check. Explain why the zero entry is skipped and how waiting is found without a second loop.

## Chapter 5: B1 Core Systems

### Floor 25: B1 Core Systems

| Detail    | Description                                                                            |
| --------- | -------------------------------------------------------------------------------------- |
| Objective | Restore the clearance system after finding its threshold misconfigured.                |
| Concept   | Debug and integration. No new concept.                                                 |
| Props     | Load panel, system racks, threshold dial, clearance counter.                           |
| Items and purpose | Load panel (check_only); System racks (check_and_contain); Threshold dial, Clearance counter (input_needed); RunConsole (run_trigger). |
| Obstacle  | A power outage darkens the lower corridor. Follow emergency floor lights to the panel. |

#### C1: Act

```python
loads = [2, 4, 1]
rack_count = len(loads)
```

**Expected:** rack_count is 3.

**Steps:** Inspect the load panel and count its entries. Run and Check.

#### C2: Act

```python
loads = [2, 4, 1]
total = 0

for load in loads:
    total = total + load
```

**Expected:** total is 7.

**Steps:** Visit each rack and add its load to the total. Run and Check.

#### C3: Act

```python
loads = [2, 4, 1]
limit = 3
cleared = 0

for load in loads:
    if load < limit:
        cleared = cleared + 1
```

**Expected:** cleared is 2.

**Steps:** Compare each load with the threshold. Count each load below three. Run and Check.

#### C4: Debug, Main request, and Explain

```python
loads = [2, 4, 1]
limit = 1
cleared = 0

for load in loads:
    if load < limit:
        cleared = cleared + 1
```

**Expected before fix:** cleared is 0.

**Expected after fix:** Change limit to 3; cleared is 2.

**Steps:** Read the full system-repair request. Observe that no racks clear. Find the threshold value. Fix it to three. Act through each load, Run again, and Check. Explain why loads two and one pass while load four does not.

## Concept coverage from the chart

The campaign continues after B1 so every concept in the chart has a dedicated place in the progression. B1 remains the capstone for the first block of floors.

| Concept                  | Chart responses | Chart percentage | Floor coverage         |
| ------------------------ | --------------: | ---------------: | ---------------------- |
| Variables and assignment |               4 |             2.7% | Floors 1-3             |
| Conditional statements   |               6 |             4.1% | Floors 9-13            |
| Loops                    |              20 |            13.5% | Floors 14-17 and 23-24 |
| Arrays and lists         |              20 |            13.5% | Floors 18-24           |
| Functions and parameters |              42 |            28.4% | Floors 26-27           |
| Dictionaries             |              48 |            32.4% | Floor 28               |
| Objects and classes      |              54 |            36.5% | Floor 29               |
| Recursion                |              80 |            54.1% | Floor 30               |

## Chapter 6: Reusable Procedures

Floors 26-30 are part of the campaign scope. They introduce syntax not supported by the current interpreter, so the snippets below define the intended learning content and require interpreter work before they can run in-game.

### Floor 26: Workflow Templates

| Detail    | Description                                                |
| --------- | ---------------------------------------------------------- |
| Objective | Package a repeated office routine as a reusable procedure. |
| Concept   | Defining and calling a function without parameters.        |
| Props     | Procedure cards, task board, form bundles, result display. |
| Items and purpose | Task board (check_only); Result display (input_needed); Procedure cards, Form bundles (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A service cart narrows the route. Use the marked walkway.  |

#### C1: Guided

```python
def total_forms():
    return 3 + 2

total = total_forms()
```

**Expected:** `total` is 5.

**Steps:** The guide points to the procedure card. Read the function body, call the function, Run, and Check the returned total.

#### C2: Act

```python
def prepare_batch():
    return 4

first = prepare_batch()
second = prepare_batch()
total = first + second
```

**Expected:** `total` is 8.

**Steps:** Follow the same routine twice. Record each returned value, add them, Run, and Check.

#### C3: Act

```python
def count_pages():
    return 6

pages = count_pages()

if pages > 5:
    pages = pages + count_pages()

pages = pages - 2
```

**Expected:** `pages` is 10.

**Steps:** Call the procedure and place its result on the result display. Decide whether the check passes; if it does, call the procedure again and add the result. Remove two form bundles, Run, and Check.

#### C4: Explain

```python
def next_batch():
    return 2

total = 0

for i in range(3):
    total = total + next_batch()

if total > 5:
    total = total - next_batch()
```

**Expected:** `total` is 4.

**Steps:** Call the procedure on every pass and add each returned batch to the result display. Then check the total and, if it is too high, call the procedure once more and remove that batch. Run and Check. Explain how many times the procedure was called, and the difference between defining a function and calling it.

### Floor 27: Parameter Desk

| Detail    | Description                                                 |
| --------- | ----------------------------------------------------------- |
| Objective | Reuse one procedure with different job details.             |
| Concept   | Function parameters, arguments, and returned values.        |
| Props     | Job tickets, parameter cards, desk counter, result display. |
| Items and purpose | Result display (check_only); Desk counter (input_needed); Job tickets, Parameter cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | Delivery boxes narrow the direct path. Use the side aisle.  |

#### C1: Guided

```python
def forms_for(boxes, forms_per_box):
    return boxes * forms_per_box

total = forms_for(3, 4)
```

**Expected:** `total` is 12.

**Steps:** The guide identifies the two parameter slots. Match each argument to its parameter, Run, and Check the result.

#### C2: Act

```python
def pages_for(copies, pages_per_copy):
    return copies * pages_per_copy

first = pages_for(3, 2)
second = pages_for(2, 4)
pages = first + second
```

**Expected:** `first` is 6, `second` is 8, and `pages` is 14.

**Steps:** Fill the parameter cards for the first job ticket and record its result, then refill them for the second ticket. Add both results on the result display. Run and Check.

#### C3: Act

```python
def total_stock(forms, badges):
    if badges < 2:
        badges = 2
    return forms + badges

stock = 4
total = total_stock(stock, 1)
```

**Expected:** `total` is 6.

**Steps:** Copy the value of `stock` onto the first parameter card and 1 onto the second. Inside the function, check the badge card and raise it if it is too low, then return the total. Run and Check.

#### C4: Explain

```python
def invoice_total(base, fee, count):
    return base + fee * count

first = invoice_total(10, 2, 3)
swapped = invoice_total(3, 2, 10)
difference = swapped - first
```

**Expected:** `first` is 16, `swapped` is 23, and `difference` is 7.

**Steps:** Trace each argument into its parameter card for both calls, calculate each returned value, then the difference. Run and Check. Explain why the same three numbers give different totals, and why the arguments must be in the correct order.

## Chapter 7: Structured Records and Repeated Patterns

### Floor 28: Directory Archive

| Detail    | Description                                                     |
| --------- | --------------------------------------------------------------- |
| Objective | Find and update records by their named keys.                    |
| Concept   | Dictionaries and key-value pairs.                               |
| Props     | Labeled folders, directory board, record cards, retrieval tray. |
| Items and purpose | Directory board (check_only); Labeled folders, Retrieval tray (check_and_contain); Record cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A spill blocks one cabinet front. Use the dry aisle.            |

#### C1: Guided

```python
stock = {"forms": 4, "badges": 2}
forms = stock["forms"]
```

**Expected:** `forms` is 4.

**Steps:** The guide points to the `"forms"` key. Find its paired value, Run, and Check.

#### C2: Act

```python
stock = {"forms": 4, "badges": 2}
stock["forms"] = stock["forms"] + 2

if stock["badges"] < 3:
    stock["badges"] = 5

forms = stock["forms"]
```

**Expected:** `forms` is 6 and `stock["badges"]` is 5.

**Steps:** Find the `"forms"` record and add two to it. Then check the badge record and restock it if it is low. Run and Check.

#### C3: Act

```python
stock = {"forms": 4, "folders": 3}
stock["badges"] = 2
total = 0

for name in ["forms", "folders", "badges"]:
    total = total + stock[name]
```

**Expected:** `stock` has three records and `total` is 9.

**Steps:** Add the `"badges"` key-value pair, then visit each named folder in the list order and add its value to the running total. Run and Check.

#### C4: Explain

```python
stock = {"forms": 4, "folders": 3}
key = "folders"
found = stock[key]

stock["badges"] = 5
found = stock[key]
```

**Expected:** `found` is 3 both times, and `stock` has three records.

**Steps:** Retrieve the `"folders"` record into the retrieval tray. Add the new `"badges"` folder, then retrieve by the same key again. Run and Check. Explain how a dictionary key differs from a list index, and why adding a record did not change what the key finds.

### Floor 29: Prototype Workshop

| Detail    | Description                                                               |
| --------- | ------------------------------------------------------------------------- |
| Objective | Create reusable supply-bin objects that keep their own values.            |
| Concept   | Classes, objects, attributes, and methods.                                |
| Props     | Class blueprint board, storage bins, item cards, worktable.               |
| Items and purpose | Class blueprint board (check_only); Storage bins, Worktable (check_and_contain); Item cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | A cart blocks the shortest route. Use the marked path between worktables. |

#### C1: Guided

```python
class SupplyBin:
    def __init__(self, items):
        self.items = items

forms = SupplyBin(4)
count = forms.items
```

**Expected:** `count` is 4.

**Steps:** The guide identifies the class blueprint and the new object. Follow the value into its attribute, Run, and Check.

#### C2: Act

```python
class SupplyBin:
    def __init__(self, items):
        self.items = items

forms = SupplyBin(4)
badges = SupplyBin(2)
total = forms.items + badges.items
```

**Expected:** `total` is 6.

**Steps:** Create two separate objects. Read each object’s own `items` attribute, Run, and Check.

#### C3: Act

```python
class SupplyBin:
    def __init__(self, items):
        self.items = items

    def add_items(self, amount):
        self.items = self.items + amount

forms = SupplyBin(3)
forms.add_items(2)
count = forms.items
```

**Expected:** `count` is 5.

**Steps:** Create the bin, call its method with two additional items, then inspect the updated attribute. Run and Check.

#### C4: Explain

```python
class SupplyBin:
    def __init__(self, items):
        self.items = items

    def add_items(self, amount):
        self.items = self.items + amount

forms = SupplyBin(3)
badges = SupplyBin(1)
forms.add_items(2)
total = forms.items + badges.items
```

**Expected:** `total` is 6.

**Steps:** Update the forms object without changing the badge object, Run, and Check. Explain the difference between a class and an object.

### Floor 30: Recursive Records Vault

| Detail    | Description                                                                           |
| --------- | ------------------------------------------------------------------------------------- |
| Objective | Trace a routine that repeats by calling itself until it reaches a stopping condition. |
| Concept   | Recursion, base cases, recursive calls, and call-stack tracing.                       |
| Props     | Record cards, call-stack board, archive shelves, result counter.                      |
| Items and purpose | Call-stack board (check_only); Archive shelves (check_and_contain); Result counter (input_needed); Record cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle  | An alarm interrupts the main aisle. Follow the emergency-lit route.                   |

#### C1: Guided

```python
def count_items(remaining):
    if remaining == 0:
        return 0
    return 1 + count_items(remaining - 1)

count = count_items(2)
```

**Expected:** `count` is 2.

**Steps:** The guide points to the base case and the recursive call. Trace each call until `remaining` reaches zero, then follow the returned values back. Run and Check.

#### C2: Act

```python
def count_items(remaining):
    if remaining == 0:
        return 0
    return 1 + count_items(remaining - 1)

count = count_items(4)
```

**Expected:** `count` is 4.

**Steps:** Add one call-stack card per recursive call. Stop at the base case, trace the returns, Run, and Check.

#### C3: Act

```python
def sum_stock(stock, index):
    if index == len(stock):
        return 0
    return stock[index] + sum_stock(stock, index + 1)

loads = [2, 4, 1]
total = sum_stock(loads, 0)
```

**Expected:** `total` is 7.

**Steps:** Follow the index through each load. Stop when the index reaches the list length, then add the returned values while unwinding the calls.

#### C4: Debug, Main request, and Explain

```python
def count_items(remaining):
    if remaining == 1:
        return 0
    return 1 + count_items(remaining - 1)

count = count_items(3)
```

**Expected before fix:** `count` is 2.

**Expected after fix:** Change the base-case return value to 1; `count` becomes 3.

**Steps:** Read the full archive request. Trace the calls and notice that the final item is not counted. Fix the base-case result, trace the returns again, Run, and Check. Explain why every recursive path needs a correct base case.

## Interpreter support required for Floors 26-30

These concepts are included in the campaign scope, but they are not currently supported by the game interpreter. Before these floors are playable, the interpreter must support function definitions, calls, parameters, and return values; dictionaries with string keys and value updates; classes, object construction, attributes, and methods; and recursive calls with a bounded call depth.
