# 01 - AXI4-Lite Slave

WIP. Properties and reset are written, slave is built and passing. Sections
marked PENDING are not done yet.

| Section | State |
|---------|-------|
| 1 Purpose and scope | written |
| 2 Parameters | PENDING |
| 3 Interfaces | PENDING |
| 4 Register map | PENDING |
| 5 Block diagram | PENDING |
| 6 State machines | PENDING |
| 7 Timing | PENDING |
| 8 Reset behavior | written |
| 9 Error and corner cases | PENDING |
| 10 Properties to verify | written, 13 of 29 implemented |
| 11 Design decisions | PENDING |
| 12 Open questions | written |

## 1. Purpose and scope

This module is an AXI4L slave interface on top of which the FULL interface will
be built. Purpose is to interface it with a RISCV custom processor along with
encrypt/decrypt.

On master and slave interfaces, there must be no combinatorial paths between
input and output signals.

## 8. Reset behavior

Asynchronous assertion, ARSTn. Active low.

## 10. Properties to verify

Written as assertions before the RTL exists. Checker column is the label in
verif/assertions/axi4_lite_slave_assertions.sv, or "not yet" where the rule is
written but not implemented.

13 of 29 safety rules implemented, as 17 property instances. Liveness and
coverage not written yet.

### Safety - this must never happen

| #  | Rule,            | assert / assume | Checker |
|----|------------------|-----------------|---|
| 1 | Once AWVALID is asserted it stays asserted until a cycle where AWREADY is also asserted | assume - master drives AWVALID | awvalid_held |
| 2 | AWADDR and AWPROT do not change while AWVALID is high and AWREADY is low | assume - master drives them | payload_awaddr, payload_awprot |
| 3 | Once WVALID is asserted it stays asserted until a cycle where WREADY is also asserted | assume - master drives WVALID | wvalid_held |
| 4 | WDATA and WSTRB do not change while WVALID is high and WREADY is low | assume - master drives them | payload_wdata, payload_wstrb |
| 5  | Once ARVALID is asserted it stays asserted until a cycle where ARREADY is also asserted | assume - master drives ARVALID | arvalid_held |
| 6  | ARADDR and ARPROT do not change while ARVALID is high and ARREADY is low | assume - master drives them | payload_araddr, payload_arprot |
| 7  | Once RVALID is asserted it stays asserted until a cycle where RREADY is also asserted | **assert** - slave drives RVALID | rvalid_held |
| 8  | RDATA and RRESP do not change while RVALID is high and RREADY is low | **assert** - slave drives them | payload_rdata, payload_rresp |
| 9  | Once BVALID is asserted it stays asserted until a cycle where BREADY is also asserted |  **assert** - slave drives BVALID | bvalid_held |
| 10 | BRESP does not change while BVALID is high and BREADY is low | **assert** - slave drives it | payload_bresp |
| **Dependency (A3.3.1)** | | |
| 11 | RVALID is never asserted unless an AR handshake has completed and its read is still outstanding | **assert** - slave drives RVALID | rvalid_after_ar |
| 12 | BVALID is never asserted unless AWVALID, AWREADY, WVALID and WREADY have all been asserted for this transaction (Fig A3-7) | **assert** - slave drives BVALID | bvalid_after_aw_w |
| **Reset** | | |
| 13 | While arstn is low, RVALID and BVALID are low | **assert** - both slave-driven | arstn_valid_low |
| 14 | On the first cycle after reset release, state is IDLE | **assert** - slave internal | not yet |
| **Response code legality** | | |
| 15 | When RVALID, RRESP is OKAY or SLVERR only - never EXOKAY or DECERR | **assert** - slave drives RRESP | not yet |
| 16 | When BVALID, BRESP is OKAY or SLVERR only | **assert** - slave drives BRESP | not yet |
| **FSM legality** | | |
| 17 | state is always one of IDLE, READ, WRITE, WRITE_RESP | **assert** - slave internal | not yet |
| 18 | Every state transition taken matches the section 6 transition table | **assert** - slave internal | not yet |
| 19 | IDLE is left only on an AR or AW handshake | **assert** - slave internal | not yet |
| **Address capture** | | |
| 20 | One cycle after an AR handshake, r_addr_q equals the index bits ARADDR carried at that handshake | **assert** - slave internal | not yet |
| 21 | One cycle after an AW handshake, w_addr_q equals the index bits AWADDR carried at that handshake | **assert** - slave internal | not yet |
| **X-freedom** | | |
| 22 | WDATA has no X/Z bits on a W handshake | assume - master drives WDATA | not yet |
| 23 | WSTRB has no X/Z bits while WVALID is high | assume - master drives WSTRB | not yet |
| 24 | RDATA has no X/Z bits on an R handshake | **assert** - slave drives RDATA | not yet |
| 25 | AWADDR / ARADDR have no X/Z bits while their VALID is high | assume - master drives them | not yet |
| **Single outstanding** | | |
| 26 | ARREADY is low whenever a read is already in flight | **assert** - slave drives ARREADY | not yet |
| 27 | AWREADY is low whenever a write is already in flight | **assert** - slave drives AWREADY | not yet |
| 28 | At most one read and one write are outstanding at any time | **assert** - slave enforces it via READY | not yet |
| 29 | A byte lane whose strobe bit was 0 on a W handshake is unchanged in the register file afterwards | **assert** - slave owns the register file | not yet |

### Liveness - must eventually happen

Not implemented. Each assert here needs its assume partner or a master that
just stops responding breaks it.

| #  | Rule | assert / assume | partner it needs |
|----|------|-----------------|------------------|
| M1 | If RVALID is asserted, RREADY is eventually asserted | assume - master drives RREADY | - |
| M2 | If BVALID is asserted, BREADY is eventually asserted | assume - master drives BREADY | - |
| L1 | If ARVALID is asserted, ARREADY is eventually asserted | **assert** - slave drives ARREADY | M1 |
| L2 | If AWVALID is asserted, AWREADY is eventually asserted | **assert** - slave drives AWREADY | M2 |
| L3 | If WVALID is asserted, WREADY is eventually asserted | **assert** - slave drives WREADY | M2 |
| L4 | After an AR handshake, RVALID is eventually asserted | **assert** - slave drives RVALID | none |
| L5 | After AW and W handshakes, BVALID is eventually asserted | **assert** - slave drives BVALID | none |
| L6 | Once RVALID is asserted it eventually falls | **assert** - slave drives RVALID | M1 |
| L7 | Once BVALID is asserted it eventually falls | **assert** - slave drives BVALID | M2 |
| L8 | The FSM never remains outside IDLE forever | **assert** - slave internal | M1, M2 |

### Coverage - the test must be reached at least once

Not implemented, and C1 to C5 are the ones that matter right now.

Every per-channel rule above has the antecedent valid && !ready. The slave keeps
READY high in whatever state accepts, and the directed TB only raises VALID once
READY is already high, so that antecedent never goes true. 15 of the 17
implemented properties pass vacuously - only bvalid_after_aw_w and
rvalid_after_ar evaluate anything. C1 to C5 are the stalled and backpressured
cases that would make the rest reachable. Needs backpressure in the slave or a
random ready generator in the TB.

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

## 12. Open questions

- No out of range address decode, so SLVERR never happens and C20 cannot be hit
  as written.
- Rules 14 to 29, all liveness and all coverage still to do.
