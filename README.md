# 8-bit CPU in Verilog

A small 8-bit CPU designed from scratch in Verilog and verified in simulation with Icarus Verilog and GTKWave. It fetches instructions from a ROM, decodes them, executes them through an ALU and accumulator, and supports jumps, conditional jumps and halt.

Built as a self-learning project in my 3rd semester of ECE, working toward a career in VLSI / semiconductor design.

## Features

- 8-bit data path with an accumulator architecture
- 6-instruction set: `LDA`, `ADD`, `SUB`, `JMP`, `JZ`, `HALT`
- 8-bit ALU with ADD, SUB, AND, OR, XOR, NOT, plus carry and zero flags
- Program counter with reset, enable and parallel load (for jumps)
- ROM-based program memory (hardcoded program)
- Hardwired control unit (combinational, opcode lookup)
- Fully simulated and verified with testbenches at every level (module, datapath, full CPU)

## Architecture

```
          +-----------------------------------------------+
          |                                               |
          v                                               |
   +-------------+   addr   +-----+  instr   +--------+   |
   |   Program   |--------->| ROM |--------->|   IR   |   |
   |   Counter   |          +-----+          +--------+   |
   +-------------+                           opcode| |operand
          ^  ^                                     | |    |
 pc_load  |  | pc_enable                           v |    |
          |  |                              +--------------+
          |  +------------------------------| Control Unit |
          +---------------------------------+--------------+
                                                   |  sel, alu_op, acc_enable
                                                   v
                                            +--------------+
                                  operand ->|   Datapath   |--> acc_out
                                            | MUX + ALU +  |
                                            | Accumulator  |
                                            +--------------+
```

![Block diagram](docs/block_diagram.jpg)


**Datapath detail:** the accumulator feeds ALU input `a`; the IR's operand (padded to 8 bits) feeds ALU input `b`. A mux selects what the accumulator stores next: the operand (for `LDA`) or the ALU result (for `ADD` / `SUB`).

## Instruction set

Each instruction is one byte: the top 4 bits are the opcode, the bottom 4 bits are the operand.

```
 7 6 5 4 | 3 2 1 0
 opcode  | operand
```

| Instruction | Opcode | Operation | Example | Encoding |
|---|---|---|---|---|
| `LDA n` | `0001` | A = n | `LDA 9` | `19` |
| `ADD n` | `0010` | A = A + n | `ADD 5` | `25` |
| `SUB n` | `0011` | A = A - n | `SUB 4` | `34` |
| `JMP n` | `0100` | PC = n | `JMP 1` | `41` |
| `JZ n`  | `0101` | if A == 0 then PC = n | `JZ 4` | `54` |
| `HALT`  | `1111` | stop the CPU | `HALT` | `F0` |

Any other opcode (including `0000`) does nothing, and acts as a NOP.

## Modules

| Module | File | Purpose |
|---|---|---|
| `register_8bit` | `register_8bit.v` | 8-bit register with clock, async reset and enable; used as the accumulator |
| `alu_8bit` | `alu_8bit.v` | 8-bit ALU with a 9-bit internal result for carry; outputs `result`, `carry_out`, `zero_flag` |
| `datapath` | `datapath.v` | Accumulator + ALU + input mux |
| `program_counter` | `program_counter.v` | Counter with reset / load / enable, priority in that order |
| `rom` | `rom.v` | Program memory, combinational read |
| `instruction_register` | `instruction_register.v` | Instruction register; splits the byte into opcode and operand |
| `control_unit` | `control_unit.v` | Decodes the opcode into control signals |
| `cpu_top` | `cpu_top.v` | Top level, wires all modules together |

## Example program

A countdown loop that stops when the accumulator reaches zero:

| Address | Instruction | Hex |
|---|---|---|
| 0 | `LDA 3` | `13` |
| 1 | `SUB 1` | `31` |
| 2 | `JZ 4`  | `54` |
| 3 | `JMP 1` | `41` |
| 4 | `HALT`  | `F0` |

Simulation output (accumulator `A` after each clock edge):

```
t=16   pc=1  A=0
t=26   pc=2  A=3
t=36   pc=3  A=2
t=46   pc=4  A=2
t=56   pc=1  A=2
t=66   pc=2  A=2
t=76   pc=3  A=1
t=86   pc=4  A=1
t=96   pc=1  A=1
t=106  pc=2  A=1
t=116  pc=3  A=0
t=126  pc=4  A=0
t=136  pc=5  A=0
t=146  pc=5  A=0
```

`A` counts down 3, 2, 1, 0 and the CPU halts with the PC frozen at 5. Each pass through the loop takes 4 clock cycles (`SUB`, `JZ`, `JMP`, plus one flushed cycle, see below).

## Waveforms

### Countdown program
`A` counts down 3, 2, 1, 0 and the CPU halts with the PC frozen at 5.

![Countdown program](docs/waveforms/01_countdown.png)

### Jump and pipeline flush
When a jump is taken, `pc_load` goes high for one cycle and the instruction fetched from the wrong address is replaced by `0000` (a no-op).

![Jump and flush](docs/waveforms/02_jump_flush.png)

### HALT
When `HALT` reaches the instruction register, `pc_enable` drops to 0 and both the PC and IR stay frozen.

![HALT](docs/waveforms/03_halt.png)

## Physical design (Sky130 + OpenLane 2)

The CPU was taken from RTL to a GDSII layout with OpenLane 2 on the open SkyWater 130 nm PDK. DRC, LVS and antenna checks all passed. The run is reproducible from `config.json`.

| Metric | Result |
|---|---|
| Clock target | 25 ns (40 MHz) |
| Standard cells | 226 (including 44 tap cells) |
| Flip-flops | 23 |
| Cell area | 1,713 µm² |
| Die size | 68 µm × 79 µm |
| Utilization | 55.7% |
| Worst setup slack | +17.9 ns (timing met) |
| Total power | about 87 µW (tool estimate) |

![Full layout](docs/05_layout_full.png)
![Layout detail](docs/06_layout_zoom.png)

To reproduce: `openlane config.json`

## How to run

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/) and optionally [GTKWave](https://gtkwave.sourceforge.net/).

```bash
iverilog -o sim src/*.v tb/tb_cpu_top.v
vvp sim
gtkwave dump.vcd
```

You can also paste the files into [EDA Playground](https://www.edaplayground.com/) with Icarus Verilog selected and "Open EPWave after run" ticked.

## Design notes and bugs found

### One-cycle lag between PC and IR
The IR captures the ROM output on the clock edge, so it always holds the instruction from one address behind the PC. The accumulator in turn updates one cycle after an instruction reaches the IR. This is the normal fetch/execute separation, but it drives the two bugs below.

### Bug 1: HALT did not stay halted
**Symptom:** after `HALT`, the PC froze for one cycle and then started counting again.
**Cause:** `pc_enable = 0` froze the PC, but the IR kept loading the next ROM value, replacing `HALT` with a non-HALT instruction, so the control unit re-enabled the PC.
**Fix:** drive the IR's enable from `pc_enable` as well. The IR now holds `HALT`, so the CPU stays halted until reset.

### Bug 2: one extra instruction executed after a jump
**Symptom:** with `LDA 9; JMP 3; ADD 5; HALT`, the CPU ended with `A = 14` instead of 9.
**Cause:** when `JMP` is in the IR, the PC and ROM are already one address ahead, so the instruction after the jump is loaded into the IR on the same edge the PC jumps, and then executes.
**Fix:** flush the IR when a jump is taken. When `pc_load` is 1, the IR loads `00` (a no-op) instead of the ROM value. The cost is one wasted cycle per taken jump.

### Other design decisions
- `JZ` checks the accumulator directly (`acc_out == 0`) rather than the ALU's `zero_flag`. The ALU flag reflects the live computation `A - operand`, which is meaningless while a `JZ` is in the IR.
- The ALU computes into a 9-bit `temp`: the lower 8 bits are the result and bit 8 is the carry. `NOT` is written `{1'b0, ~a}` so it does not falsely set the carry. `zero_flag` checks only the lower 8 bits.
- Sequential logic uses non-blocking assignments (`<=`); combinational logic uses blocking (`=`).
- The control unit sets defaults at the top of its `always @(*)` block so no output can infer a latch.

## Repository structure

```
.
├── README.md
├── src/
│   ├── register_8bit.v
│   ├── alu_8bit.v
│   ├── datapath.v
│   ├── program_counter.v
│   ├── rom.v
│   ├── instruction_register.v
│   ├── control_unit.v
│   └── cpu_top.v
├── tb/
│   └── tb_cpu_top.v
└── docs/
    └── waveforms/        (screenshots from GTKWave / EPWave)
```

## Possible extensions

- RAM with `LOAD` / `STORE` instructions
- More instructions (`AND`, `OR`, conditional jumps on carry)
- Longer test programs, for example multiplication by repeated addition
- Run the design through the open-source RTL-to-GDSII flow (Sky130 + OpenLane)
- Port to an FPGA board with a slowed or push-button clock

## Tools

Verilog (Icarus Verilog), GTKWave / EPWave for waveforms, EDA Playground.

## Author

Kaushick Sankar M · ECE student · [LinkedIn](https://www.linkedin.com/in/kaushick-sankar-357104395?utm_source=share_via&utm_content=profile&utm_medium=member_android)
