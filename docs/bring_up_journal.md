# Bring-Up Journal

Chronological. Symptom, hypothesis, how it was cornered, root cause, fix.


---

## 2026-12-30  Write handshake collapses under Verilator, passes under iverilog

### Symptom

The slave had been passing 12/12 round-trip under iverilog since November. Brought
Verilator up for the first time in order to actually run the SVA, because iverilog
does not support `assert property` at all - every one of the 17 properties had been
silently skipped up to this point. First Verilator run:

    [45000] Assertion failed ... awvalid_held

`awvalid_held` is `AWVALID && !AWREADY |=> AWVALID`, bound onto `axi4_lite_slave_core`.
No RTL had changed between the last passing iverilog run and this one.

### First hypothesis, wrong

Blamed the dependency-rule flags (`aw_done` / `w_done`) because they were the newest
code in the file. Wrong: `awvalid_held` does not reference them, so they could not
be the cause. Dropped that line.

Second mistake, more expensive: spent time reading the slave FSM before noticing
that `awvalid_held` is declared `assume`, not `assert`. Verilator prints
"Assertion failed" for both, because in simulation there is no formal engine to
constrain an environment - it just evaluates assumes like assertions. An `assume`
failing means the *testbench* broke a rule it promised to obey. The slave was never
a suspect and I should have known that from the label alone.

### How it was cornered

Dumped VCD from both simulators and compared the same timestamp.

| time  | iverilog                        | Verilator                         |
|-------|---------------------------------|-----------------------------------|
| 20000 | AWVALID=0 AWREADY=1 state=IDLE  | AWVALID=0 AWREADY=1 state=IDLE    |
| 30000 | AWVALID=1 AWREADY=1 state=IDLE  | AWVALID=1 AWREADY=0 state=WRITE   |

Under iverilog, 30 ns is a clean handshake: both high, state still IDLE, transition
happens after. Under Verilator the same edge already shows `state=WRITE` and AWREADY
gone. The state machine had advanced on the very edge where the handshake was
supposed to be sampled.

### Root cause

A Verilator warning I had scrolled past:

    %Warning-INITIALDLY: Delayed assignment (<=) in initial/final block

Verilator does not implement the nonblocking assignment region for tasks called from
an `initial` block. Every `a4l_AWVALID <= 1'b1` inside `axi_write` was executing as a
blocking assignment.

The bench did this:

    @(posedge clk);
    a4l_AWVALID <= 1'b1;

Under IEEE 1800 scheduling that is correct and unremarkable. The RHS evaluates in the
active region, the write is deferred to the NBA region, and the slave's flops have
already sampled the old value by then. Under Verilator the write lands immediately,
in the same timestep as the edge. The combinational next-state logic sees AWVALID=1
and the state flop captures WRITE on that same edge.

AWREADY is combinational from `state`, high only in IDLE. So AWREADY fell on the same
edge AWVALID rose. **No cycle ever had both high, so no handshake occurred.** The bench
then dropped AWVALID on the following edge, which is precisely what `awvalid_held`
forbids, and the assume fired.

In hardware terms this is a setup-time violation: the testbench changed a DUT input
at the instant of the clock edge instead of before it.

### Why this is not a design bug

Three separate things were all correct and it still failed:

- the slave FSM - one outstanding transaction, AWREADY high in IDLE, correct
- the bench - legal IEEE 1800, and iverilog ran it correctly for six weeks
- the assertion - it described the AXI rule accurately and caught a real violation

The failure lived entirely in Verilator's scheduling of nonblocking assignments inside
tasks. The assertion was right to complain: in the waveform Verilator produced, the
bench really did abandon an un-accepted transfer.

Worth being precise about what the assume caught. It did not catch a protocol bug in
the design. It caught the bench driving a DUT input at the clock edge - a latent
fragility that iverilog's correct NBA handling had been hiding. The bench was relying
on NBA semantics it had no reason to rely on.

### Fix

Make the drive explicitly off-edge instead of depending on the simulator's NBA region:

    @(posedge clk);
    #1;
    a4l_AWVALID = 1'b1;

All 18 nonblocking assignments in `axi_read` and `axi_write` converted to blocking,
with a `#1` inserted after each clock wait - seven drive points in total. This is
simulator-independent: the input now changes 1 ns after the edge under any tool, so
the DUT samples a stable value and every handshake gets a full cycle of overlap.

New timing:

    30 ns  edge   slave samples AWVALID=0, stays IDLE, AWREADY=1
    31 ns         AWVALID = 1              -> cycle 30-40 has both high
    40 ns  edge   HANDSHAKE, state -> WRITE, AWREADY falls
    41 ns         AWVALID = 0              legal, READY was high
    50 ns  edge   W handshake, state -> WRITE_RESP, BVALID up
    60 ns  edge   B handshake, state -> IDLE

### Second failure, same cause, opposite symptom

First attempt at the fix missed one drive point - `a4l_RREADY = 1'b0` at the end of
`axi_read`. Result was not an assertion failure but a hang: six writes passed, the
first read passed, then the sim ran to the 1 ms watchdog.

RREADY dropped in the same instant as the R handshake edge, so the slave sampled
RREADY=0 and never left READ. Stuck in READ, ARREADY stays low forever, and the next
read's `while (!a4l_ARREADY)` waits on something that can never arrive.

Same root cause as the first bug. One produced a loud assertion failure, the other a
silent deadlock. Which one you get depends on whether the collapsed handshake is on a
channel the bench later waits on. That is the argument for `#1` on *every* drive point
rather than most of them.

### Result

12/12 round-trip pass, zero assertion failures, clean `$finish`. First run in which
the SVA actually executed.

### Open after this

The 15 per-channel properties all share the antecedent `valid && !ready`. The slave
holds READY high in whichever state accepts, and the bench only raises VALID once
READY is already high, so that antecedent was never true in the entire run. **15 of
17 properties passed vacuously.** Only `bvalid_after_aw_w` and `rvalid_after_ar`
evaluated anything.

Nothing in Verilator's output says so - it reports failures, never passes or
coverage. Needs `cover property` on the antecedents to measure it, and a stalling
slave or randomized ready generator to make them reachable.

### Carried forward

- An `assume` failure means the bench is wrong. Check the label's declaration before
  opening any RTL file.
- A `|=>` failure is reported at the consequent. The antecedent matched one clock
  earlier; put the waveform cursor there.
- Read the warnings. `INITIALDLY` named the exact cause on the very first run and
  cost a day because it was scrolled past.
- iverilog passing says nothing about assertions. It does not run them.
