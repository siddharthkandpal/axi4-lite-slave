# AXI4-Lite Slave

An AXI4-Lite slave (32-word register file) written from the AMBA spec, with a
SystemVerilog assertion checker bound onto it. Written against IHI0022H rather
than adapted from a reference design, because the point was to learn the
protocol properly.

First module of a larger SoC - cache controller, MESI coherence and an
interconnect fabric are planned. Only the slave is done so far.

## What is here

- One outstanding transaction. `IDLE -> READ -> IDLE` for reads,
  `IDLE -> WRITE -> WRITE_RESP -> IDLE` for writes.
- 32-bit address and data, 32 words deep, WSTRB byte lanes, async active-low
  reset.
- No combinational path from any input to any output, per the AXI requirement.
- 17 SVA properties attached with `bind`, so there is no assertion code inside
  the RTL and the checker can be dropped for synthesis without touching it.
- Directed testbench, 12/12 write-then-read-back.

Address accepted before data, which is why the write path needs the extra
`WRITE_RESP` state. Reads take 3 cycles per transaction, writes 4.

## Running it

Verilator, with assertions:

```
verilator --binary --assert --timing \
  --top-module TB_axi4_lite_slave \
  rtl/axi4_lite/axi4_lite_slave_core.sv \
  verif/assertions/axi4_lite_slave_assertions.sv \
  verif/assertions/axi4_lite_slave_bind.sv \
  verif/tb/TB_axi4_lite_slave.sv

./obj_dir/VTB_axi4_lite_slave
```

iverilog runs the functional test only. It does not support `assert property`,
so leave the assertion files out or it will not parse:

```
iverilog -g2012 -o build/tb_slave.vvp \
  rtl/axi4_lite/axi4_lite_slave_core.sv \
  verif/tb/TB_axi4_lite_slave.sv

vvp build/tb_slave.vvp
```

## The checker

`verif/assertions/axi4_lite_slave_assertions.sv` holds the properties,
`axi4_lite_slave_bind.sv` attaches them to `axi4_lite_slave_core` by module
name. Ports are written out one by one instead of `.*`, so a renamed signal
fails loudly at elaboration instead of quietly going unconnected.

Signals the slave drives are `assert`. Signals the master drives are `assume`.
That split matters in practice - when an assume fires, the testbench broke a
rule it promised to obey, and there is no point looking at the RTL.

Two of the properties are channel dependency rules from IHI0022H A3.3.1:
BVALID is illegal until both the AW and W handshakes have happened (Fig A3-7),
RVALID until the AR handshake has (Fig A3-5). The other 15 each check a single
channel, and all 15 would pass on a slave that asserted BVALID at power-up,
which is what those two are for.

## Known gap

**15 of the 17 properties currently pass vacuously.** They share the antecedent
`valid && !ready`. The slave holds READY high in whichever state accepts, and
the directed testbench only raises VALID once READY is already high, so that
antecedent is never true in a run. Only the two dependency rules evaluate
anything today.

Verilator reports assertion failures and nothing else, so a clean run does not
distinguish "checked and passed" from "never evaluated". Fixing this needs
`cover property` on the antecedents to measure it, and either backpressure in
the slave or a randomised ready generator in the testbench to reach it.
Coverage points C1 to C5 in the spec are exactly those cases.

## Layout

```
rtl/axi4_lite/      slave RTL
verif/tb/           testbench
verif/assertions/   SVA properties + the bind
docs/spec/          module spec, written before the RTL
docs/               bring-up journal
```

`docs/bring_up_journal.md` has the write-up of a scheduling difference between
Verilator and iverilog that made a correct design look broken. Worth a read if
you drive DUT inputs from tasks.

## Still to do

- Make the 15 vacuous properties reachable (backpressure, cover properties)
- Liveness properties, and the X-freedom and single-outstanding rules in the
  spec that are specified but not implemented
- AXI4-Lite master
- Spec sections 2 to 7 (interfaces, register map, FSM table, timing)
- Wrap an existing AES-128 core as a peripheral, then the cache
