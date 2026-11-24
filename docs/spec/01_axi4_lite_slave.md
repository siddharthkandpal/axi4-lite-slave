# 01_axi4_lite_slave

## 1. Purpose and scope

This moodule is an AXI4L slave interface on top of which the FULL interface will be built.
Purpose is to interface it with a RISCV custom processor along with encrypt/decrypt.
On master and slave interfaces, there must be no combinatorial paths between input and output signals.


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

0x00
0x04
0x08
0x12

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


-Asynchronous assertion, ARSTn. Active low. 

## 9. Error and corner cases
Unaligned access, out-of-range address, write strobe of zero, simultaneous
read and write to the same location, request during eviction, reset mid-burst.

## 10. Properties to verify
Written as assertions before the RTL exists. Split into:
- **Safety** (this must never happen)

| #  | Rule,            | assert / assume |
|----|------------------|-----------------|
| 1  |  When AWREADY is asserted, AWVALID can be high anytime after exactly 1 clock cycle till whenever the posedge clock registes together as high.          |        Master asserts the AWVALID         |
| 2  |  When ARREADY is asserted, ARVALID can be high anytime after exactly 1 clock cycle till whenever the posedge clock registes together as high.              |        Master asserts the ARVALID          |
| 3  | WREADY driven by the slave, ready to accept data. Same has to wait until WVALID is high, and thats when the slave wirtes data and then we can drive it back to 0.            |      Master asserts WVALID with data it sends    |
| 4  | WREADY driven by the slave, ready to accept data. Same has to wait until WVALID is high, and thats when the slave wirtes data and then we can drive it back to 0.            |      Master asserts WVALID with data it sends    |




- **Liveness** (this must eventually happen)
- **Coverage** (this must be exercised at least once)

## 11. Design decisions
Chosen approach, alternatives considered, why they were rejected, what would
change the answer. This section is the one that gets discussed in interviews.

## 12. Open questions
Anything still unresolved. Better here than implicit in the RTL.


