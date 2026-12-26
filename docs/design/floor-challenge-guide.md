Below is the integrated version with the floor theme, concept, props, obstacle, and four detailed challenges together. Each challenge has its own complete snippet, expected result, and player steps.

Every challenge follows Read, Act, Run, Check. Guide adds a hint about where to start, without giving the answer. Explain is a question after checking. Debug starts with an incorrect result, then asks the player to locate and fix the faulty value. Floors 1-25 use the current game subset. Floors 26-30 introduce concepts in campaign scope that require interpreter support before they can run.

## Chapter 1: Lobby and Administration

### Floor 1: Guest Area

| Detail    | Description                                                                                  |
| --------- | -------------------------------------------------------------------------------------------- |
| Objective | Open the visitor register and welcome the first guests.                                      |
| Concept   | Variables and assignment.                                                                    |
| Props     | Registration screen with a counter, badges, visitor stickers, guest chairs.                  |
| Obstacle  | A delivery trolley blocks the left lift door. The player enters through the right door.      |

**Story: Opening Day.** It's opening morning at ByteWorks, and your first day as Operations Manager. A delivery trolley is stuck across the left lift door, so you step out through the right one. Pip is waiting inside, and the Director is watching from the corner cubicle. The visitor register is blank and the doors open in a few minutes. Get the guest area ready, then welcome the first visitor.

#### C1: Guided

**Story:** The register is blank, and a blank isn't a count.

**Pip:** "Morning, boss! Nobody's signed in yet, but the register can't just be blank. Open it on the registration screen and start our guest count at zero."

```python
guests = 0
```

**Expected:** guests is 0.

**Steps:** Read the request. The guide points to the registration screen. Use it to open the register. The count changes from blank to 0. Run the code and check the counter.

#### C2: Act

**Story:** Two badges are needed before the doors open.

**Pip:** "Two people are expected first thing. Can you put two badges by the counter?"

```python
badges = 2
```

**Expected:** badges is 2.

**Steps:** Read the badge request. Place two badge tokens by the counter. Run and check.

#### C3: Act

**Story:** The Director checks the seating.

**Director:** "Guests shouldn't have to stand. I asked for four chairs. Count them, and make sure our records agree."

```python
chairs = 4
```

**Expected:** chairs is 4.

**Steps:** Set out four visitor chairs. Use the chair on the rug once for each one; use a placed chair to put it away. Run and compare the displayed count.

#### C4: Explain

**Story:** The doors open and the first visitor arrives.

**Pip:** "Someone's here! Our very first visitor! Put one visitor sticker down so the office knows."

```python
visitors = 1
```

**Expected:** visitors is 1.

**Steps:** Place one visitor token. Run and check. Explain what the assignment stores and where.

**Explain question, Director:** "Before you go up, tell me: when you ran that last line, what did the office store, and where?"

**Ending, Pip:** "Register's open, badges are out, chairs are counted, and our first visitor is in. Reception's next, and it gets busy up there!"

### Floor 2: Reception Desk

| Detail    | Description                                                      |
| --------- | ---------------------------------------------------------------- |
| Objective | Keep visitor counts current as guests arrive.                    |
| Concept   | Reassignment practice.                                           |
| Props     | Visitor counter, badge reader, reception board.                  |
| Obstacle  | A lobby sign flickers. Follow the floor markings to the counter. |

#### C1: Act

```python
guests = 2
guests = 5
```

**Expected:** guests is 5.

**Steps:** Set the counter to two, then update it to five. Run and check which value remains.

#### C2: Act

```python
badges = 1
badges = 4
```

**Expected:** badges is 4.

**Steps:** Set one badge on the counter, replace it with four, then Run and Check.

#### C3: Act

```python
chairs = 6
chairs = 3
```

**Expected:** chairs is 3.

**Steps:** Set six chairs on the display, update the display to three, then Run and Check.

#### C4: Explain

```python
forms = 0
forms = 2
forms = 5
```

**Expected:** forms is 5.

**Steps:** Follow each update on the form counter. Run and check. Explain why the earlier values are no longer stored in forms.

### Floor 3: Visitor Log Nook

| Detail    | Description                                                        |
| --------- | ------------------------------------------------------------------ |
| Objective | Save an intake snapshot while the live visitor count changes.      |
| Concept   | Assigning a value from another variable.                           |
| Props     | Sign-in cards, live counter, intake counter.                       |
| Obstacle  | A spill blocks the direct path. Use the dry strip around the desk. |

#### C1: Act

```python
signed = 4
copy = signed
signed = 6
```

**Expected:** copy is 4 and signed is 6.

**Steps:** Set the live count to four. Copy it to the intake counter. Update the live count to six. Run and compare both counters.

#### C2: Act

```python
stock = 3
saved = stock
stock = 5
```

**Expected:** saved is 3 and stock is 5.

**Steps:** Record the original stock, copy it to the saved counter, then update stock. Run and check both.

#### C3: Act

```python
queue = 2
snapshot = queue
queue = 1
```

**Expected:** snapshot is 2 and queue is 1.

**Steps:** Set the queue, take its snapshot, then change the queue. Run and check.

#### C4: Explain

```python
visitors = 7
intake = visitors
visitors = 9
```

**Expected:** intake is 7 and visitors is 9.

**Steps:** Act out all three lines. Run and compare the counters. Explain why the intake value stayed at seven.

### Floor 4: Supply Counter

| Detail    | Description                                            |
| --------- | ------------------------------------------------------ |
| Objective | Add deliveries to existing stock.                      |
| Concept   | Addition.                                              |
| Props     | Stock board, supply bins, delivery tokens.             |
| Obstacle  | Boxes block the short aisle. Take the alternate aisle. |

#### C1: Guided

```python
stock = 3
stock = stock + 2
```

**Expected:** stock is 5.

**Steps:** The guide highlights the stock board. Place three tokens, add two delivery tokens, Run, and Check.

#### C2: Act

```python
forms = 4
forms = forms + 3
```

**Expected:** forms is 7.

**Steps:** Set four forms, add three, then Run and check the total.

#### C3: Act

```python
visitors = 2
arrivals = 3
total = visitors + arrivals
```

**Expected:** total is 5.

**Steps:** Set two visitor tokens and three arrival tokens. Combine the two counts, Run, and Check.

#### C4: Explain

```python
trays = 2
per_tray = 3
extra = 1
total = trays + per_tray + extra
```

**Expected:** total is 6.

**Steps:** Place each value at its station, combine them in order, Run, and Check. Explain which values contributed to the result.

### Floor 5: Copy Prep

| Detail    | Description                                                       |
| --------- | ----------------------------------------------------------------- |
| Objective | Calculate forms packed across boxes.                              |
| Concept   | Multiplication.                                                   |
| Props     | Form bundles, labeled boxes, total display.                       |
| Obstacle  | A stuck trolley narrows the route. Go around by the open walkway. |

#### C1: Guided

```python
boxes = 3
forms_per_box = 4
total = boxes * forms_per_box
```

**Expected:** total is 12.

**Steps:** The guide points to the boxes and bundles. Make three groups of four forms, Run, and Check.

#### C2: Act

```python
boxes = 2
forms_per_box = 5
total = boxes * forms_per_box
```

**Expected:** total is 10.

**Steps:** Make two groups of five forms. Run and check the total.

#### C3: Act

```python
stacks = 4
forms_per_stack = 3
total = stacks * forms_per_stack
```

**Expected:** total is 12.

**Steps:** Arrange four stacks with three forms in each stack. Run and compare.

#### C4: Explain

```python
trays = 5
items_per_tray = 2
total = trays * items_per_tray
```

**Expected:** total is 10.

**Steps:** Arrange the five trays and two items per tray. Run and check. Explain why multiplication fits this grouping.

### Floor 6: Invoice Corner

| Detail    | Description                                                 |
| --------- | ----------------------------------------------------------- |
| Objective | Check invoices with base amounts and repeated fees.         |
| Concept   | Order of operations.                                        |
| Props     | Invoice board, fee tokens, base-value tiles, total display. |
| Obstacle  | Lights flicker by the board. Use the emergency-lit route.   |

#### C1: Guided

```python
base = 10
fee = 2
total = base + fee * 3
```

**Expected:** total is 16.

**Steps:** The guide points to the fee operation. Calculate the repeated fee first, add the base amount, Run, and Check.

#### C2: Act

```python
starting = 20
used = 3
total = starting - used * 2
```

**Expected:** total is 14.

**Steps:** Calculate the multiplied amount before subtracting it from the starting value.

#### C3: Act

```python
a = 4
b = 2
c = 3
total = a + b * c
```

**Expected:** total is 10.

**Steps:** Work out the multiplication first, then add the remaining value. Run and Check.

#### C4: Explain

```python
base = 6
rate = 2
extra = 4
total = base * rate + extra
```

**Expected:** total is 16.

**Steps:** Act out multiplication, then addition. Run and Check. Explain why the multiplication happens first.

### Floor 7: Stock Reconciliation

| Detail    | Description                                                                   |
| --------- | ----------------------------------------------------------------------------- |
| Objective | Resolve mismatched office totals.                                             |
| Concept   | Arithmetic integration. No new concept.                                       |
| Props     | Running-total board, delivery trays, stock cards.                             |
| Obstacle  | A maintenance cart narrows one aisle. Use the route around the records table. |

#### C1: Act

```python
total = 0
total = total + 4
total = total + 3
```

**Expected:** total is 7.

**Steps:** Start at zero, add four, then add three. Run and compare the running total.

#### C2: Act

```python
stock = 10
used = 3
left = stock - used
```

**Expected:** left is 7.

**Steps:** Set ten stock tokens, remove three, Run, and Check.

#### C3: Act

```python
boxes = 2
items_per_box = 3
extra = 1
total = boxes * items_per_box + extra
```

**Expected:** total is 7.

**Steps:** Count the grouped items, add the extra item, then Run and Check.

#### C4: Explain

```python
base = 5
copies = 2
used = 3
total = base * copies - used
```

**Expected:** total is 7.

**Steps:** Multiply the base by the copy count, subtract the used amount, Run, and Check. Explain which operation happens first.

### Floor 8: Accounts Checkpoint

| Detail    | Description                                                                        |
| --------- | ---------------------------------------------------------------------------------- |
| Objective | Find why an invoice requests too many pages. The work order requests three copies. |
| Concept   | Debugging a faulty numeric value.                                                  |
| Props     | Work order, copy dial, page stack, invoice display.                                |
| Obstacle  | A cart blocks the direct route. Use the side entrance.                             |

#### C1: Act

```python
copies = 3
pages_per_copy = 2
pages = copies * pages_per_copy
```

**Expected:** pages is 6.

**Steps:** Set three copies and two pages per copy. Run and check the expected total.

#### C2: Act

```python
base = 10
fee = 2
total = base + fee * 3
```

**Expected:** total is 16.

**Steps:** Act out the fee calculation and addition. Run and check.

#### C3: Act

```python
boxes = 3
items_per_box = 4
total = boxes * items_per_box
```

**Expected:** total is 12.

**Steps:** Count the items represented by the boxes. Run and compare.

#### C4: Debug

```python
copies = 4
pages_per_copy = 2
pages = copies * pages_per_copy
```

**Expected before fix:** pages is 8.

**Expected after fix:** Change copies to 3; pages becomes 6.

**Steps:** Read the work order. Run or observe the faulty result. Find the incorrect copy count. Fix it to three. Act out the corrected job, Run again, Check, and explain the mismatch.

## Chapter 2: Security and Access

### Floor 9: Badge Gate

| Detail    | Description                                                  |
| --------- | ------------------------------------------------------------ |
| Objective | Open the gate for a valid badge.                             |
| Concept   | Conditional tests. Comparisons are introduced as part of if. |
| Props     | Badge reader, badge tokens, gate indicator.                  |
| Obstacle  | A corridor light is out. Follow lit floor markers.           |

#### C1: Guided

```python
badge = 1
gate = 0

if badge == 1:
    gate = 1
```

**Expected:** gate is 1.

**Steps:** The guide points to the badge reader. Compare the badge value with the required value. Set the gate when the condition passes. Run and Check.

#### C2: Act

```python
badge = 0
gate = 0

if badge == 1:
    gate = 1
```

**Expected:** gate is 0.

**Steps:** Use the invalid badge. Follow the condition, Run, and Check that the gate stays closed.

#### C3: Act

```python
badge = 2
gate = 0

if badge > 0:
    gate = 1
```

**Expected:** gate is 1.

**Steps:** Compare the badge with zero. Act out the passing condition, Run, and Check.

#### C4: Explain

```python
badge = 0
gate = 0

if badge > 0:
    gate = 1
```

**Expected:** gate is 0.

**Steps:** Trace the comparison, Run, and Check. Explain why the conditional body does not run.

### Floor 10: Two-Lane Entry

| Detail    | Description                                        |
| --------- | -------------------------------------------------- |
| Objective | Route visitors through one of two lanes.           |
| Concept   | else.                                              |
| Props     | Two-lane gate, badge reader, lane indicators.      |
| Obstacle  | A spill blocks one approach. Use the open walkway. |

#### C1: Guided

```python
badge = 1
gate = 0

if badge == 1:
    gate = 1
else:
    gate = 2
```

**Expected:** gate is 1.

**Steps:** The guide identifies the badge reader. Follow the passing condition to lane one, Run, and Check.

#### C2: Act

```python
badge = 0
gate = 0

if badge == 1:
    gate = 1
else:
    gate = 2
```

**Expected:** gate is 2.

**Steps:** Follow the failing condition into the alternative lane. Run and Check.

#### C3: Act

```python
badge = 2
gate = 0

if badge == 1:
    gate = 1
else:
    gate = 2
```

**Expected:** gate is 2.

**Steps:** Compare the badge, select the alternative route, Run, and Check.

#### C4: Explain

```python
badge = 1
gate = 0

if badge == 1:
    gate = 1
else:
    gate = 2
```

**Expected:** gate is 1.

**Steps:** Act out the true branch, Run, and Check. Explain when the else block would run.

### Floor 11: Priority Routing

| Detail    | Description                                              |
| --------- | -------------------------------------------------------- |
| Objective | Send service tickets to the correct lane.                |
| Concept   | elif.                                                    |
| Props     | Numbered tickets, three lane signs, routing board.       |
| Obstacle  | Boxes narrow the route. Take the marked alternate aisle. |

#### C1: Guided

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

**Steps:** The guide points to the priority ticket. Follow the first matching branch, Run, and Check.

#### C2: Act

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

**Steps:** Check the first condition, then the elif condition. Run and Check the selected lane.

#### C3: Act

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

**Steps:** Test each condition in order. When neither matches, use the fallback lane.

#### C4: Explain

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

**Steps:** Follow the matching elif, Run, and Check. Explain why the fallback branch does not run.

### Floor 12: Escort Checkpoint

| Detail    | Description                                                                         |
| --------- | ----------------------------------------------------------------------------------- |
| Objective | Admit a visitor only when both checks pass.                                         |
| Concept   | Logical and.                                                                        |
| Props     | Paired readers, indicator lights, entry gate.                                       |
| Obstacle  | Alarm noise is distracting but leaves indicators visible. Follow the safety stripe. |

#### C1: Guided

```python
badge = 1
escort = 1
admitted = 0

if badge == 1 and escort == 1:
    admitted = 1
```

**Expected:** admitted is 1.

**Steps:** The guide points to both readers. Pass both checks, Run, and Check.

#### C2: Act

```python
badge = 1
escort = 0
admitted = 0

if badge == 1 and escort == 1:
    admitted = 1
```

**Expected:** admitted is 0.

**Steps:** Pass the badge check but fail the escort check. Run and Check.

#### C3: Act

```python
badge = 0
escort = 1
admitted = 0

if badge == 1 and escort == 1:
    admitted = 1
```

**Expected:** admitted is 0.

**Steps:** Fail the badge check but pass the escort check. Run and Check.

#### C4: Explain

```python
badge = 0
escort = 0
admitted = 0

if badge == 1 and escort == 1:
    admitted = 1
```

**Expected:** admitted is 0.

**Steps:** Fail both checks, Run, and Check. Explain what must be true for admission.

### Floor 13: Night Access

| Detail    | Description                                      |
| --------- | ------------------------------------------------ |
| Objective | Permit access when a badge or escort is present. |
| Concept   | Logical or.                                      |
| Props     | Badge reader, escort panel, access indicator.    |
| Obstacle  | Main lights are out. Use emergency lighting.     |

#### C1: Guided

```python
badge = 1
escort = 0
admitted = 0

if badge == 1 or escort == 1:
    admitted = 1
```

**Expected:** admitted is 1.

**Steps:** The guide points to the two possible access checks. Pass the badge check, Run, and Check.

#### C2: Act

```python
badge = 0
escort = 1
admitted = 0

if badge == 1 or escort == 1:
    admitted = 1
```

**Expected:** admitted is 1.

**Steps:** Fail the badge check, pass the escort check, Run, and Check.

#### C3: Act

```python
badge = 1
escort = 1
admitted = 0

if badge == 1 or escort == 1:
    admitted = 1
```

**Expected:** admitted is 1.

**Steps:** Pass both checks, Run, and Check.

#### C4: Explain

```python
badge = 0
escort = 0
admitted = 0

if badge == 1 or escort == 1:
    admitted = 1
```

**Expected:** admitted is 0.

**Steps:** Fail both checks, Run, and Check. Explain why neither access route passes.

## Chapter 3: Copy and Mail Operations

### Floor 14: Copy Room

| Detail    | Description                                                             |
| --------- | ----------------------------------------------------------------------- |
| Objective | Process print jobs with a known number of repetitions.                  |
| Concept   | Counted for loop using range.                                           |
| Props     | Copier, job cards, output counter.                                      |
| Obstacle  | A service cart blocks the copier approach. Use the marked service path. |

#### C1: Guided

```python
copies = 0

for i in range(3):
    copies = copies + 1
```

**Expected:** copies is 3.

**Steps:** The guide points to the copier counter. Act out one increment per pass, Run, and Check.

#### C2: Act

```python
copies = 0

for i in range(4):
    copies = copies + 1
```

**Expected:** copies is 4.

**Steps:** Act through all four passes. Run and compare the final counter.

#### C3: Act

```python
copies = 0

for i in range(2):
    copies = copies + 1
```

**Expected:** copies is 2.

**Steps:** Act through both passes. Run and Check.

#### C4: Explain

```python
copies = 0

for i in range(5):
    copies = copies + 1
```

**Expected:** copies is 5.

**Steps:** Track each pass, Run, and Check. Explain what determines the number of passes.

### Floor 15: Mail Sorting

| Detail    | Description                                         |
| --------- | --------------------------------------------------- |
| Objective | Track a running total across repeated batches.      |
| Concept   | Accumulator pattern. Reuses loops and addition.     |
| Props     | Sorting trays, batch cards, running-total board.    |
| Obstacle  | A cart blocks the direct route. Use the open aisle. |

#### C1: Guided

```python
total = 0

for i in range(3):
    total = total + 2
```

**Expected:** total is 6.

**Steps:** The guide points to the total board. Add two on each of three passes, Run, and Check.

#### C2: Act

```python
total = 0

for i in range(4):
    total = total + 1
```

**Expected:** total is 4.

**Steps:** Add one per pass across four passes. Run and Check.

#### C3: Act

```python
total = 0

for i in range(3):
    total = total + 3
```

**Expected:** total is 9.

**Steps:** Add three per pass across three passes. Run and Check.

#### C4: Explain

```python
total = 0

for i in range(2):
    total = total + 5
```

**Expected:** total is 10.

**Steps:** Add five on each pass, Run, and Check. Explain how each pass changes the running total.

### Floor 16: Loading Dock

| Detail    | Description                                           |
| --------- | ----------------------------------------------------- |
| Objective | Process parcels until none remain.                    |
| Concept   | while loop.                                           |
| Props     | Parcel tokens, remaining-count display, dock markers. |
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
remaining = 3
passes = 0

while remaining > 0:
    remaining = remaining - 1
    passes = passes + 1
```

**Expected:** passes is 3 and remaining is 0.

**Steps:** Act out three countdown passes. Run and Check.

#### C3: Act

```python
remaining = 4
passes = 0

while remaining > 0:
    remaining = remaining - 1
    passes = passes + 1
```

**Expected:** passes is 4 and remaining is 0.

**Steps:** Act out each countdown pass. Run and Check.

#### C4: Explain

```python
remaining = 6
passes = 0

while remaining > 0:
    remaining = remaining - 2
    passes = passes + 1
```

**Expected:** passes is 3 and remaining is 0.

**Steps:** Remove two parcels per pass. Run and Check. Explain what makes the condition become false.

### Floor 17: Printer Station

| Detail    | Description                                             |
| --------- | ------------------------------------------------------- |
| Objective | Fix a print run that repeats once too many.             |
| Concept   | Debug a faulty loop value.                              |
| Props     | Print request, copy-count display, output counter.      |
| Obstacle  | A spill blocks the printer approach. Use the dry route. |

#### C1: Act

```python
copies = 0

for i in range(2):
    copies = copies + 1
```

**Expected:** copies is 2.

**Steps:** Practise a known loop count. Act each pass, Run, and Check.

#### C2: Act

```python
copies = 0

for i in range(3):
    copies = copies + 1
```

**Expected:** copies is 3.

**Steps:** Act out three passes, Run, and Check.

#### C3: Act

```python
copies = 0

for i in range(5):
    copies = copies + 1
```

**Expected:** copies is 5.

**Steps:** Act out five passes, Run, and Check.

#### C4: Debug

```python
copies = 4
printed = 0

for i in range(copies):
    printed = printed + 1
```

**Expected before fix:** printed is 4.

**Expected after fix:** Change copies to 3; printed is 3.

**Steps:** Read the print request for three copies. Observe the four-copy result. Find the faulty value, fix it, Act out the corrected count, Run again, Check, and explain why the extra pass happened.

## Chapter 4: Records and Dispatch

### Floor 18: Filing Nook

| Detail    | Description                                           |
| --------- | ----------------------------------------------------- |
| Objective | Organize stock records as an ordered collection.      |
| Concept   | Lists.                                                |
| Props     | Labeled bins, stock card, filing shelf.               |
| Obstacle  | Boxes block one aisle. Use the alternate shelf aisle. |

#### C1: Guided

```python
stock = [2, 4, 1]
```

**Expected:** The list contains 2, 4, and 1 in that order.

**Steps:** The guide points to the first bin. Place each value in list order, Run, and Check.

#### C2: Act

```python
folders = [3, 1]
```

**Expected:** The list contains 3 and 1 in that order.

**Steps:** Place the two folder values in order. Run and Check.

#### C3: Act

```python
deliveries = [5, 2, 2]
```

**Expected:** The list contains 5, 2, and 2 in that order.

**Steps:** Arrange the delivery values in order, Run, and Check.

#### C4: Explain

```python
tickets = [1, 4, 3]
```

**Expected:** The list contains 1, 4, and 3 in that order.

**Steps:** Arrange and verify the ticket values. Explain what information their order preserves.

### Floor 19: Cabinet Index

| Detail    | Description                                                          |
| --------- | -------------------------------------------------------------------- |
| Objective | Retrieve a record from a specified position.                         |
| Concept   | List indexing.                                                       |
| Props     | Indexed drawer slots, stock card, retrieval tray.                    |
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
picked = stock[1]
```

**Expected:** picked is 4.

**Steps:** Retrieve the value at index one. Run and Check.

#### C3: Act

```python
stock = [2, 4, 1]
picked = stock[2]
```

**Expected:** picked is 1.

**Steps:** Retrieve the value at index two. Run and Check.

#### C4: Explain

```python
folders = [3, 5, 7]
picked = folders[0]
```

**Expected:** picked is 3.

**Steps:** Retrieve the first folder value, Run, and Check. Explain why the first position is index zero.

### Floor 20: Records Update

| Detail    | Description                                                |
| --------- | ---------------------------------------------------------- |
| Objective | Correct one stock entry without changing the others.       |
| Concept   | Updating a list item.                                      |
| Props     | Record slots, correction cards, update counter.            |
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
stock[0] = 3
```

**Expected:** stock is [3, 4, 1].

**Steps:** Replace the first entry. Run and check that the other two remain unchanged.

#### C3: Act

```python
stock = [2, 4, 1]
stock[2] = 6
```

**Expected:** stock is [2, 4, 6].

**Steps:** Replace the last entry. Run and Check.

#### C4: Explain

```python
stock = [2, 4, 1]
stock[1] = 5
picked = stock[1]
```

**Expected:** picked is 5 and stock is [2, 5, 1].

**Steps:** Update the middle entry, retrieve it, Run, and Check. Explain which entry changed.

### Floor 21: Incoming Records

| Detail    | Description                                      |
| --------- | ------------------------------------------------ |
| Objective | Add new stock records as deliveries arrive.      |
| Concept   | append.                                          |
| Props     | Incoming-record tray, stock slots, item tokens.  |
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
stock.append(5)
```

**Expected:** stock is [3, 5].

**Steps:** Add the incoming item after the existing item. Run and Check.

#### C3: Act

```python
stock = [1, 2]
stock.append(3)
```

**Expected:** stock is [1, 2, 3].

**Steps:** Place the new item at the end. Run and Check.

#### C4: Explain

```python
stock = [4, 1]
stock.append(2)
```

**Expected:** stock is [4, 1, 2].

**Steps:** Add the final item, Run, and Check. Explain where append places it.

### Floor 22: Inventory Count

| Detail    | Description                                                             |
| --------- | ----------------------------------------------------------------------- |
| Objective | Find the number of records in each collection.                          |
| Concept   | len.                                                                    |
| Props     | Inventory rack, entry markers, count display.                           |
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
count = len(stock)
```

**Expected:** count is 3.

**Steps:** Count the entries, not their values. Run and Check.

#### C3: Act

```python
stock = [5, 1, 3, 2]
count = len(stock)
```

**Expected:** count is 4.

**Steps:** Count the four positions, Run, and Check.

#### C4: Explain

```python
stock = [7]
count = len(stock)
```

**Expected:** count is 1.

**Steps:** Count the entries, Run, and Check. Explain why the result is not seven.

### Floor 23: Records Sweep

| Detail    | Description                                                         |
| --------- | ------------------------------------------------------------------- |
| Objective | Visit every record and calculate the total quantity.                |
| Concept   | for item in list. Reuses loops and accumulation.                    |
| Props     | Stock cards, labeled bins, running-total board.                     |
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
stock = [3, 3]
total = 0

for amount in stock:
    total = total + amount
```

**Expected:** total is 6.

**Steps:** Process both entries once. Run and Check.

#### C3: Act

```python
stock = [5, 1, 2]
total = 0

for amount in stock:
    total = total + amount
```

**Expected:** total is 8.

**Steps:** Follow the list order and update the total at each entry. Run and Check.

#### C4: Explain

```python
stock = [1, 1, 1, 1]
total = 0

for amount in stock:
    total = total + amount
```

**Expected:** total is 4.

**Steps:** Visit all four entries, Run, and Check. Explain how many times the loop body runs and why.

### Floor 24: Dispatch Control

| Detail    | Description                                                          |
| --------- | -------------------------------------------------------------------- |
| Objective | Count queued jobs with positive quantities and prepare the report.   |
| Concept   | Integration. No new concept.                                         |
| Props     | Dispatch board, queue trays, ready-count display.                    |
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
queue = [0, 0, 4]
ready = 0

for item in queue:
    if item > 0:
        ready = ready + 1
```

**Expected:** ready is 1.

**Steps:** Check each entry. Only the final entry qualifies. Run and Check.

#### C3: Act

```python
queue = [1, 2, 3]
ready = 0

for item in queue:
    if item > 0:
        ready = ready + 1
```

**Expected:** ready is 3.

**Steps:** Check each entry and count each positive value. Run and Check.

#### C4: Main request and Explain

```python
queue = [2, 0, 3, 1]
ready = 0

for item in queue:
    if item > 0:
        ready = ready + 1
```

**Expected:** ready is 3.

**Steps:** Read the full dispatch request. Trace the queue one item at a time. Act out the ready count. Run and Check. Explain why the zero entry is skipped.

## Chapter 5: B1 Core Systems

### Floor 25: B1 Core Systems

| Detail    | Description                                                                            |
| --------- | -------------------------------------------------------------------------------------- |
| Objective | Restore the clearance system after finding its threshold misconfigured.                |
| Concept   | Debug and integration. No new concept.                                                 |
| Props     | Load panel, system racks, threshold dial, clearance counter.                           |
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
```

**Expected:** `pages` is 6.

**Steps:** Find the function definition, call it, and place the returned value on the page counter. Run and Check.

#### C4: Explain

```python
def next_batch():
    return 2

total = next_batch() + next_batch()
```

**Expected:** `total` is 4.

**Steps:** Act out both calls, Run, and Check. Explain the difference between defining a function and calling it.

### Floor 27: Parameter Desk

| Detail    | Description                                                 |
| --------- | ----------------------------------------------------------- |
| Objective | Reuse one procedure with different job details.             |
| Concept   | Function parameters, arguments, and returned values.        |
| Props     | Job tickets, parameter cards, desk counter, result display. |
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

pages = pages_for(3, 2)
```

**Expected:** `pages` is 6.

**Steps:** Place the copy count and pages-per-copy value in the correct argument positions. Run and Check.

#### C3: Act

```python
def total_stock(forms, badges):
    return forms + badges

total = total_stock(4, 3)
```

**Expected:** `total` is 7.

**Steps:** Match each value to its named parameter, follow the return calculation, Run, and Check.

#### C4: Explain

```python
def invoice_total(base, fee, count):
    return base + fee * count

total = invoice_total(10, 2, 3)
```

**Expected:** `total` is 16.

**Steps:** Trace each argument into its parameter, calculate the returned value, Run, and Check. Explain why the arguments must be in the correct order.

## Chapter 7: Structured Records and Repeated Patterns

### Floor 28: Directory Archive

| Detail    | Description                                                     |
| --------- | --------------------------------------------------------------- |
| Objective | Find and update records by their named keys.                    |
| Concept   | Dictionaries and key-value pairs.                               |
| Props     | Labeled folders, directory board, record cards, retrieval tray. |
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
stock["forms"] = 6
forms = stock["forms"]
```

**Expected:** `forms` is 6 and `stock["badges"]` remains 2.

**Steps:** Find the `"forms"` record, update its value, and verify that the unrelated badge record stays the same.

#### C3: Act

```python
stock = {"forms": 4}
stock["folders"] = 3
total = stock["forms"] + stock["folders"]
```

**Expected:** `total` is 7.

**Steps:** Add the `"folders"` key-value pair, retrieve both values, Run, and Check.

#### C4: Explain

```python
stock = {"forms": 4, "folders": 3}
folders = stock["folders"]
```

**Expected:** `folders` is 3.

**Steps:** Retrieve the record by its key, Run, and Check. Explain how a dictionary key differs from a list index.

### Floor 29: Prototype Workshop

| Detail    | Description                                                               |
| --------- | ------------------------------------------------------------------------- |
| Objective | Create reusable supply-bin objects that keep their own values.            |
| Concept   | Classes, objects, attributes, and methods.                                |
| Props     | Class blueprint board, storage bins, item cards, worktable.               |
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
