# Module Spec Template

What a real microarchitecture spec contains. Fill every section before writing
RTL; a section you cannot fill is a part of the design you have not made a
decision about yet. That is the point of writing this first.

## 1. Purpose and scope
One paragraph: what this block does, what it explicitly does not do.

## 2. Parameters
| Parameter | Legal range | Default | Effect on area/timing |

## 3. Interfaces
One table per port group. Every signal, every direction, every width.

| Signal | Dir | Width | Description |

For each handshake interface, state explicitly:
- Which side may deassert `valid` before seeing `ready`? (AXI: it may not.)
- Are there ordering guarantees between channels?
- What is the maximum number of outstanding transactions?

## 4. Register map (if applicable)
| Offset | Name | Access | Reset | Field layout | Side effects on read/write |

## 5. Structural block diagram
Datapath and control, separately. Name every register stage.

## 6. State machines
For each FSM: a complete transition table, not a picture.

| Current state | input wire condition | Next state | output wires / actions |

Every (state, input wire) pair enumerated. If a combination is impossible, say
*why* it is impossible and assert it. A `default:` that silently absorbs
unexpected input wires is where bring-up bugs hide.

## 7. Timing
Cycle-by-cycle waveform for: the common case, the stall case, the
back-to-back case, and the reset-during-transaction case.

| Cycle | 0 | 1 | 2 | 3 |
|-------|---|---|---|---|

State the latency and throughput numbers this block promises.

## 8. Reset behavior
What is reset, what is not, and why. Asynchronous or synchronous assertion?
How many cycles must reset be held?

## 9. Error and corner cases
Unaligned access, out-of-range address, write strobe of zero, simultaneous
read and write to the same location, request during eviction, reset mid-burst.

## 10. Properties to verify
Written as assertions before the RTL exists. Split into:
- **Safety** (this must never happen)
- **Liveness** (this must eventually happen)
- **Coverage** (this must be exercised at least once)

## 11. Design decisions
Chosen approach, alternatives considered, why they were rejected, what would
change the answer. This section is the one that gets discussed in interviews.

## 12. Open questions
Anything still unresolved. Better here than implicit in the RTL.
