Below is the integrated version with the floor theme, concept, props, obstacle, and four detailed challenges together. Each challenge has its own complete snippet, expected result, and player steps.

Every challenge follows Read, Act, Run, Check. Guide adds a hint about where to start, without giving the answer. Explain is a question after checking. Debug starts with an incorrect result, then asks the player to locate and fix the faulty value. Floors 1-25 use the current game subset. Floors 26-30 introduce concepts in campaign scope that require interpreter support before they can run.

## Interactable item purpose key

- **input_needed:** Opens the numeric input UI so the player can enter and confirm a predicted value.
- **check_only:** Inspect or count only; records a check prediction without holding removable items.
- **check_and_contain:** Holds placed removable items and can also be checked directly (including when empty, e.g., 0 items).
- **removable:** Picked up and carried by the player to place into containers or stations.
- **stackable:** Combines with emovable so matching items stack in hand (e.g. `Badge Token (x2)`) and drop into a container as one Action Order.
- **toggle_gate:** Toggles an access or boolean gate/reader state.
- **group_count:** Press `[E]` on each item in the group to tally a count in a thinking bubble, then press `Enter` to confirm as one Action Order.
- **run_trigger:** Global `RunConsole` present on every floor; resets room objects to their initial state and runs Pip's shortest-path retrace.

## Chapter 1: Lobby and Administration

### Floor 1: Guest Area

| Detail | Description |
|---|---|
| Objective | Open the visitor register and welcome the first guests. |
| Concept | Variables and assignment. |
| Props | Guest tokens, register board, reception counter. |
| Items and purpose | DisplayBoard (check_only); NumericCounter (check_only); VisitorChair1-4 (group_count); GuestTray, BadgeTray, VisitorTray (check_and_contain); GuestToken1-3, BadgeToken1-3, VisitorToken1-3 (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A delivery trolley blocks the main entrance. The player enters through the marked side door. |

#### C1: Guided

```python
guests = 0
```

**Expected:** guests is 0.

**Steps:** Read the request. The guide points to the register board. Place zero guest tokens there. Run the code and check the counter.

#### C2: Act

```python
badges = 2
```

**Expected:** badges is 2.

**Steps:** Read the badge request. Place two badge tokens by the counter. Run and check.

#### C3: Act

```python
chairs = 4
```

**Expected:** chairs is 4.

**Steps:** Count four visitor chairs. Run and compare the displayed count.

#### C4: Explain

```python
visitors = 1
```

**Expected:** visitors is 1.

**Steps:** Place one visitor token. Run and check. Explain what the assignment stores and where.

### Floor 2: Reception Desk

| Detail | Description |
|---|---|
| Objective | Keep visitor counts current as guests arrive. |
| Concept | Reassignment practice. |
| Props | Visitor counter, badge reader, reception board. |
| Items and purpose | GuestCounter, FormCounter, ChairCounter (input_needed); BadgeReader (toggle_gate); BadgeTray (check_and_contain); BadgeToken1-5 (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A lobby sign flickers. Follow the floor markings to the counter. |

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

| Detail | Description |
|---|---|
| Objective | Save an intake snapshot while the live visitor count changes. |
| Concept | Assigning a value from another variable. |
| Props | Sign-in cards, live counter, intake counter. |
| Items and purpose | LiveCounter, IntakeCounter (input_needed); SignInCard1-3 (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A spill blocks the direct path. Use the dry strip around the desk. |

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

| Detail | Description |
|---|---|
| Objective | Add deliveries to existing stock. |
| Concept | Addition. |
| Props | Stock board, supply bins, delivery tokens. |
| Items and purpose | DisplayBoard (check_only); TotalCounter (input_needed); StockBin, FormsBin, VisitorsBin, ArrivalsBin, TraysBin, PerTrayBin, ExtraBin (check_and_contain); ParcelToken1-7, VisitorToken1-2, NumberToken1-3 (removable, stackable); RunConsole (run_trigger). |
| Obstacle | Boxes block the short aisle. Take the alternate aisle. |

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

| Detail | Description |
|---|---|
| Objective | Calculate forms packed across boxes. |
| Concept | Multiplication. |
| Props | Form bundles, labeled boxes, total display. |
| Items and purpose | TotalCounter (input_needed); BoxA, BoxB, BoxC, Tray1-5 (check_and_contain); Form1-12, Item1-10 (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A stuck trolley narrows the route. Go around by the open walkway. |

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

| Detail | Description |
|---|---|
| Objective | Check invoices with base amounts and repeated fees. |
| Concept | Order of operations. |
| Props | Invoice board, fee tokens, base-value tiles, total display. |
| Items and purpose | Board (check_only); TotalCounter (input_needed); BaseTile (check_and_contain); FeeToken1-3 (removable, stackable); RunConsole (run_trigger). |
| Obstacle | Lights flicker by the board. Use the emergency-lit route. |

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

| Detail | Description |
|---|---|
| Objective | Resolve mismatched office totals. |
| Concept | Arithmetic integration. No new concept. |
| Props | Running-total board, delivery trays, stock cards. |
| Items and purpose | Running-total board (check_only); Total counter (input_needed); Delivery trays (check_and_contain); Stock cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A maintenance cart narrows one aisle. Use the route around the records table. |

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

| Detail | Description |
|---|---|
| Objective | Find why an invoice requests too many pages. The work order requests three copies. |
| Concept | Debugging a faulty numeric value. |
| Props | Work order, copy dial, page stack, invoice display. |
| Items and purpose | Work order, Invoice display (check_only); Copy dial (input_needed); Page stack (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A cart blocks the direct route. Use the side entrance. |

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

| Detail | Description |
|---|---|
| Objective | Open the gate for a valid badge. |
| Concept | Conditional tests. Comparisons are introduced as part of if. |
| Props | Badge reader, badge tokens, gate indicator. |
| Items and purpose | Badge reader (toggle_gate); Gate indicator (check_only); Badge tokens (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A corridor light is out. Follow lit floor markers. |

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

| Detail | Description |
|---|---|
| Objective | Route visitors through one of two lanes. |
| Concept | else. |
| Props | Two-lane gate, badge reader, lane indicators. |
| Items and purpose | Two-lane gate, Badge reader (toggle_gate); Lane indicators (check_only); RunConsole (run_trigger). |
| Obstacle | A spill blocks one approach. Use the open walkway. |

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
badge = 3
badge = badge - 2
gate = 0

if badge > 1:
    gate = 1
else:
    gate = 2
```

**Expected:** gate is 2.

**Steps:** Work out the badge value before you reach the reader. Compare it with one, pick the lane, Run, and Check. Explain why a badge that started at three still goes to lane two.

### Floor 11: Priority Routing

| Detail | Description |
|---|---|
| Objective | Send service tickets to the correct lane. |
| Concept | Chained conditions. |
| Props | Numbered tickets, three lane signs, routing board. |
| Items and purpose | Three lane signs, Routing board (check_only); Numbered tickets (removable, stackable); RunConsole (run_trigger). |
| Obstacle | Boxes narrow the route. Take the marked alternate aisle. |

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

**Steps:** Work out the ticket's priority first. Test each condition from the top and stop at the first one that passes. Run and Check. Explain why lane 1 is not chosen even though `priority > 0` is also true.

### Floor 12: Escort Checkpoint

| Detail | Description |
|---|---|
| Objective | Admit a visitor only when both checks pass. |
| Concept | Logical and. |
| Props | Paired readers, indicator lights, entry gate. |
| Items and purpose | Paired readers, Entry gate (toggle_gate); Indicator lights (check_only); RunConsole (run_trigger). |
| Obstacle | Alarm noise is distracting but leaves indicators visible. Follow the safety stripe. |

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

| Detail | Description |
|---|---|
| Objective | Permit access when a badge or escort is present. |
| Concept | Logical or. |
| Props | Badge reader, escort panel, access indicator. |
| Items and purpose | Badge reader, Escort panel (toggle_gate); Access indicator (check_only); RunConsole (run_trigger). |
| Obstacle | Main lights are out. Use emergency lighting. |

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

| Detail | Description |
|---|---|
| Objective | Process print jobs with a known number of repetitions. |
| Concept | Counted for loop. |
| Props | Copier, job cards, output counter. |
| Items and purpose | Copier (check_only); Output counter (input_needed); Job cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A service cart blocks the copier approach. Use the marked service path. |

#### C1: Guided

```python
copies = 0
jobs = 3

for i in range(jobs):
    copies = copies + 1
```

**Expected:** copies is 3.

**Steps:** The guide points to the job card, which sets how many passes the copier makes. Act out one increment on the output counter per pass, Run, and Check.

#### C2: Act

```python
copies = 0
sheets = 0

for i in range(4):
    copies = copies + 1
    sheets = sheets + 2
```

**Expected:** copies is 4 and sheets is 8.

**Steps:** Keep copies on the output counter and sheets on a job card. On every pass, update both before starting the next pass. Run and Check.

#### C3: Act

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

**Steps:** Work out the job count before the copier starts. Act out every pass, then check whether more than four copies came out; if so, pull one for a jam check. Run and Check.

#### C4: Explain

```python
copies = 0

for i in range(3):
    copies = copies + 2

for i in range(2):
    copies = copies + 1
```

**Expected:** copies is 8.

**Steps:** Run the first job to the end before starting the second. Track the output counter through every pass, Run, and Check. Explain how many passes happened in total and how much each loop added.

### Floor 15: Mail Sorting

| Detail | Description |
|---|---|
| Objective | Track a running total across repeated batches. |
| Concept | Accumulator pattern. Reuses loops and addition. |
| Props | Sorting trays, batch cards, running-total board. |
| Items and purpose | Running-total board (check_only); Sorting trays (check_and_contain); Batch cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A cart blocks the direct route. Use the open aisle. |

#### C1: Guided

```python
total = 0
batch = 2

for i in range(3):
    total = total + batch
```

**Expected:** total is 6.

**Steps:** The guide points to the batch card and the total board. Add the batch to the running total on each of three passes, Run, and Check.

#### C2: Act

```python
total = 0
batch = 1

for i in range(3):
    total = total + batch
    batch = batch + 1
```

**Expected:** total is 6 and batch is 4.

**Steps:** On each pass, add the current batch to the total board, then raise the batch card by one. Run and Check.

#### C3: Act

```python
total = 0
batch = 3

for i in range(2):
    batch = batch - 1
    total = total + batch
```

**Expected:** total is 3 and batch is 1.

**Steps:** On each pass, lower the batch card first, then add the new batch to the total board. Run and Check.

#### C4: Explain

```python
total = 0
batch = 4

for i in range(3):
    if batch > 2:
        total = total + batch
    batch = batch - 1
```

**Expected:** total is 7 and batch is 1.

**Steps:** On each pass, add the batch to the total board only if it is above two, then lower the batch card. Run and Check. Explain why the last batch was not added, and why the batch card still changed on that pass.

### Floor 16: Loading Dock

| Detail | Description |
|---|---|
| Objective | Process parcels until none remain. |
| Concept | while loop. |
| Props | Parcel tokens, remaining-count display, dock markers. |
| Items and purpose | Dock markers (check_only); Remaining-count display (input_needed); Parcel tokens (removable, stackable); RunConsole (run_trigger). |
| Obstacle | Dock lights flicker. Follow the emergency-lit strip. |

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

| Detail | Description |
|---|---|
| Objective | Fix a print run that repeats once too many. |
| Concept | Debug a faulty loop value. |
| Props | Print request, copy-count display, output counter. |
| Items and purpose | Print request, Copy-count display (check_only); Output counter (input_needed); RunConsole (run_trigger). |
| Obstacle | A spill blocks the printer approach. Use the dry route. |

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

| Detail | Description |
|---|---|
| Objective | Organize stock records as an ordered collection. |
| Concept | Lists. |
| Props | Labeled bins, stock card, filing shelf. |
| Items and purpose | Labeled bins, Filing shelf (check_and_contain); Stock card (removable, stackable); RunConsole (run_trigger). |
| Obstacle | Boxes block one aisle. Use the alternate shelf aisle. |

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

| Detail | Description |
|---|---|
| Objective | Retrieve a record from a specified position. |
| Concept | List indexing. |
| Props | Indexed drawer slots, stock card, retrieval tray. |
| Items and purpose | Indexed drawer slots, Retrieval tray (check_and_contain); Stock card (removable, stackable); RunConsole (run_trigger). |
| Obstacle | Light is out by the cabinets. Use the emergency lamp and open aisle. |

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

| Detail | Description |
|---|---|
| Objective | Correct one stock entry without changing the others. |
| Concept | Updating a list item. |
| Props | Record slots, correction cards, update counter. |
| Items and purpose | Record slots (check_and_contain); Update counter (input_needed); Correction cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A spill blocks one cabinet front. Use the adjacent drawer. |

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

| Detail | Description |
|---|---|
| Objective | Add new stock records as deliveries arrive. |
| Concept | Adding an item to the end of a list. |
| Props | Incoming-record tray, stock slots, item tokens. |
| Items and purpose | Incoming-record tray, Stock slots (check_and_contain); Item tokens (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A cart narrows the passage. Take the side aisle. |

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

| Detail | Description |
|---|---|
| Objective | Find the number of records in each collection. |
| Concept | List length. |
| Props | Inventory rack, entry markers, count display. |
| Items and purpose | Inventory rack (check_and_contain); Count display (input_needed); Entry markers (removable, stackable); RunConsole (run_trigger). |
| Obstacle | An alarm is noisy but leaves labels visible. Take the quiet side route. |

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

| Detail | Description |
|---|---|
| Objective | Visit every record and calculate the total quantity. |
| Concept | Looping over a list and accumulating a total. |
| Props | Stock cards, labeled bins, running-total board. |
| Items and purpose | Running-total board (check_only); Labeled bins (check_and_contain); Stock cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle | Lights flicker on the main aisle. Use the emergency-lit side route. |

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

| Detail | Description |
|---|---|
| Objective | Count queued jobs with positive quantities and prepare the report. |
| Concept | Integration. No new concept. |
| Props | Dispatch board, queue trays, ready-count display. |
| Items and purpose | Dispatch board (check_only); Queue trays (check_and_contain); Ready-count display (input_needed); RunConsole (run_trigger). |
| Obstacle | Boxes block the direct aisle. Take the marked route around dispatch. |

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

| Detail | Description |
|---|---|
| Objective | Restore the clearance system after finding its threshold misconfigured. |
| Concept | Debug and integration. No new concept. |
| Props | Load panel, system racks, threshold dial, clearance counter. |
| Items and purpose | Load panel (check_only); System racks (check_and_contain); Threshold dial, Clearance counter (input_needed); RunConsole (run_trigger). |
| Obstacle | A power outage darkens the lower corridor. Follow emergency floor lights to the panel. |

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

| Concept | Chart responses | Chart percentage | Floor coverage |
|---|---:|---:|---|
| Variables and assignment | 4 | 2.7% | Floors 1-3 |
| Conditional statements | 6 | 4.1% | Floors 9-13 |
| Loops | 20 | 13.5% | Floors 14-17 and 23-24 |
| Arrays and lists | 20 | 13.5% | Floors 18-24 |
| Functions and parameters | 42 | 28.4% | Floors 26-27 |
| Dictionaries | 48 | 32.4% | Floor 28 |
| Objects and classes | 54 | 36.5% | Floor 29 |
| Recursion | 80 | 54.1% | Floor 30 |

## Chapter 6: Reusable Procedures

Floors 26-30 are part of the campaign scope. They introduce syntax not supported by the current interpreter, so the snippets below define the intended learning content and require interpreter work before they can run in-game.

### Floor 26: Workflow Templates

| Detail | Description |
|---|---|
| Objective | Package a repeated office routine as a reusable procedure. |
| Concept | Defining and calling a function without parameters. |
| Props | Procedure cards, task board, form bundles, result display. |
| Items and purpose | Task board (check_only); Result display (input_needed); Procedure cards, Form bundles (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A service cart narrows the route. Use the marked walkway. |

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

| Detail | Description |
|---|---|
| Objective | Reuse one procedure with different job details. |
| Concept | Function parameters, arguments, and returned values. |
| Props | Job tickets, parameter cards, desk counter, result display. |
| Items and purpose | Result display (check_only); Desk counter (input_needed); Job tickets, Parameter cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle | Delivery boxes narrow the direct path. Use the side aisle. |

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

| Detail | Description |
|---|---|
| Objective | Find and update records by their named keys. |
| Concept | Dictionaries and key-value pairs. |
| Props | Labeled folders, directory board, record cards, retrieval tray. |
| Items and purpose | Directory board (check_only); Labeled folders, Retrieval tray (check_and_contain); Record cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A spill blocks one cabinet front. Use the dry aisle. |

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

| Detail | Description |
|---|---|
| Objective | Create reusable supply-bin objects that keep their own values. |
| Concept | Classes, objects, attributes, and methods. |
| Props | Class blueprint board, storage bins, item cards, worktable. |
| Items and purpose | Class blueprint board (check_only); Storage bins, Worktable (check_and_contain); Item cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle | A cart blocks the shortest route. Use the marked path between worktables. |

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

| Detail | Description |
|---|---|
| Objective | Trace a routine that repeats by calling itself until it reaches a stopping condition. |
| Concept | Recursion, base cases, recursive calls, and call-stack tracing. |
| Props | Record cards, call-stack board, archive shelves, result counter. |
| Items and purpose | Call-stack board (check_only); Archive shelves (check_and_contain); Result counter (input_needed); Record cards (removable, stackable); RunConsole (run_trigger). |
| Obstacle | An alarm interrupts the main aisle. Follow the emergency-lit route. |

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
