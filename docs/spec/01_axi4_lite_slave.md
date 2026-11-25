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
| 4  | RREADY driven by the master, ready to accept read data. Slave shouldnt wait for this signal.       |      Slave asserts RVALID with data it sends    |
| 5  | Once ARVALID is asserted it stays asserted until a cycle where ARREADY is also asserted | assume — master drives ARVALID |
| 6  | ARADDR and ARPROT do not change while ARVALID is high and ARREADY is low | assume — master drives them |
| 7  | Once RVALID is asserted it stays asserted until a cycle where RREADY is also asserted | **assert** — slave drives RVALID |
| 8  | RDATA and RRESP do not change while RVALID is high and RREADY is low | **assert** — slave drives them |
| 9  | Once BVALID is asserted it stays asserted until a cycle where BREADY is also asserted | **assert** — slave drives BVALID |
| 10 | BRESP does not change while BVALID is high and BREADY is low | **assert** — slave drives it |
| **Dependency (A3.3.1)** | | |
| 11 | RVALID is never asserted unless an AR handshake has completed and its read is still outstanding | **assert** — slave drives RVALID |
| 12 | BVALID is never asserted unless AWVALID, AWREADY, WVALID and WREADY have all been asserted for this transaction (Fig A3-7) | **assert** — slave drives BVALID |
| **Reset** | | |
| 13 | While arstn is low, RVALID and BVALID are low | **assert** — both slave-driven |
| 14 | On the first cycle after reset release, state is IDLE | **assert** — slave internal |
| **Response code legality** | | |
| 15 | When RVALID, RRESP is OKAY or SLVERR only — never EXOKAY or DECERR | **assert** — slave drives RRESP |
| 16 | When BVALID, BRESP is OKAY or SLVERR only | **assert** — slave drives BRESP |
| **FSM legality** | | |
| 17 | state is always one of IDLE, READ, WRITE, WRITE_RESP | **assert** — slave internal |
| 18 | Every state transition taken matches the §6 transition table | **assert** — slave internal |
| 19 | IDLE is left only on an AR or AW handshake | **assert** — slave internal |
| **Address capture** | | |
| 20 | One cycle after an AR handshake, r_addr_q equals the index bits ARADDR carried at that handshake | **assert** — slave internal |
| 21 | One cycle after an AW handshake, w_addr_q equals the index bits AWADDR carried at that handshake | **assert** — slave internal |
| **X-freedom** | | |
| 22 | WDATA has no X/Z bits on a W handshake | assume — master drives WDATA |
| 23 | WSTRB has no X/Z bits while WVALID is high | assume — master drives WSTRB |
| 24 | RDATA has no X/Z bits on an R handshake | **assert** — slave drives RDATA |
| 25 | AWADDR / ARADDR have no X/Z bits while their VALID is high | assume — master drives them |
| **Single outstanding** | | |
| 26 | ARREADY is low whenever a read is already in flight | **assert** — slave drives ARREADY |
| 27 | AWREADY is low whenever a write is already in flight | **assert** — slave drives AWREADY |
| 28 | At most one read and one write are outstanding at any time | **assert** — slave enforces it via READY |
| 29 | A byte lane whose strobe bit was 0 on a W handshake is unchanged in the register file afterwards | **assert** — slave owns the register file |

### Liveness — must eventually happen

| #  | Rule | assert / assume | partner it needs |
|----|------|-----------------|------------------|
| M1 | If RVALID is asserted, RREADY is eventually asserted | assume — master drives RREADY | — |
| M2 | If BVALID is asserted, BREADY is eventually asserted | assume — master drives BREADY | — |
| L1 | If ARVALID is asserted, ARREADY is eventually asserted | **assert** — slave drives ARREADY | M1 |
| L2 | If AWVALID is asserted, AWREADY is eventually asserted | **assert** — slave drives AWREADY | M2 |
| L3 | If WVALID is asserted, WREADY is eventually asserted | **assert** — slave drives WREADY | M2 |
| L4 | After an AR handshake, RVALID is eventually asserted | **assert** — slave drives RVALID | none |
| L5 | After AW and W handshakes, BVALID is eventually asserted | **assert** — slave drives BVALID | none |
| L6 | Once RVALID is asserted it eventually falls | **assert** — slave drives RVALID | M1 |
| L7 | Once BVALID is asserted it eventually falls | **assert** — slave drives BVALID | M2 |
| L8 | The FSM never remains outside IDLE forever | **assert** — slave internal | M1, M2 |
### Coverage — the test must reach this at least once

| #   | Situation |
|-----|-----------|
| C1  | AWVALID high while AWREADY low (write address stalled) |
| C2  | WVALID high while WREADY low (write data stalled) |
| C3  | ARVALID high while ARREADY low (read address stalled) |
| C4  | RVALID high while RREADY low (read data backpressure) |
| C5  | BVALID high while BREADY low (write response backpressure) |
| C6  | ARREADY asserted before ARVALID |
| C7  | ARVALID asserted before ARREADY |
| C8  | AWREADY asserted before AWVALID |
| C9  | AWVALID asserted before AWREADY |
| C10 | Write with WSTRB = 4'hF (all lanes) |
| C11 | Write with WSTRB partial (some lanes) |
| C12 | Write with WSTRB = 4'h0 (no lanes) |
| C13 | A write transaction starting the cycle after the previous B handshake (no idle gap) |
| C14 | A read transaction starting the cycle after the previous R handshake (no idle gap) |
| C15 | A read from a slot that was never written |
| C16 | Reset asserted in the middle of a transaction |
| C17 | All four FSM states visited |
| C18 | Every legal FSM transition taken at least once |
| C19 | Write then read back the same address |
| C20 | RRESP or BRESP = SLVERR (if out-of-range decode is implemented) |





- **Liveness** (this must eventually happen)
- **Coverage** (this must be exercised at least once)

## 11. Design decisions
Chosen approach, alternatives considered, why they were rejected, what would
change the answer. This section is the one that gets discussed in interviews.

## 12. Open questions
Anything still unresolved. Better here than implicit in the RTL.


