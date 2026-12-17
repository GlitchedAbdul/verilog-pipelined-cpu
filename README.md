# 32-Bit Pipelined CPU in Verilog

A 32-bit, 4-stage pipelined CPU with hazard detection and branch flushing, written in Verilog and verified in Icarus Verilog.

Built for ECE 4375 (Microprocessor Architecture) at Texas Tech University, Fall 2026.

![CPU datapath](images/datapath.png)

## At a glance

| | |
|---|---|
| Data width | 32 bits |
| Instruction width | 49 bits, including a full 32-bit literal |
| Pipeline | Fetch, Decode, Execute, Writeback |
| Registers | 32 x 32 bits |
| Instructions | 14 |
| Memory | Separate 64-word instruction ROM and 128-word data RAM |
| Data hazards | Detected in decode, resolved with a one-cycle stall |
| Control hazards | Branches decided in execute, two younger instructions flushed if taken |

## Pipeline

1. **Fetch:** the program counter addresses the ROM, and the instruction is latched.
2. **Decode:** the decoder sets the control signals, the register file is read, and the hazard unit checks for conflicts.
3. **Execute:** the ALU computes, loads and stores access the RAM, and branches are decided.
4. **Writeback:** the result is written to the register file on the falling clock edge.

### Data hazards

If the instruction in decode reads a register that the instruction in execute is about to write, the hazard unit holds fetch and decode for one cycle and sends a NOP into execute.

One cycle is enough because registers are written on the falling edge. The waiting instruction reads the new value in the second half of the same cycle. This also covers load-use hazards.

### Control hazards

BZ, BNZ, and BRA are decided in execute. When a branch is taken, the program counter loads the target, and the two instructions fetched after the branch are replaced with NOPs. A branch that is not taken costs nothing.

![Pipeline during a loop](images/pipeline-loop.png)

This is the test program's counting loop, captured from simulation. Each taken branch is followed by a flushed slot (NOP), and the loop ends when R22 reaches 0.

## Instruction set

| Type | Instructions | Second operand or address |
|---|---|---|
| Load and store | LD, ST | Literal or register (LD only), or RAM address |
| Arithmetic | ADD, SUB | Register or literal |
| Logic | AND, OR, XOR, NOT | Register or literal |
| Shift | SL, SR | Register or literal |
| Branch | BZ, BNZ, BRA | Literal target |
| Other | NOP | |

Instruction format:

| Bits | 48:44 | 43:42 | 41:37 | 36:32 | 31:0 |
|---|---|---|---|---|---|
| Field | Opcode | Mode | Source | Destination | Literal |

The encoding follows the CoolRISC assembler used in the course. The ALU sets Zero, Negative, Carry, and Overflow flags, and each operation updates only the flags it affects.

## Test results

The test program in [`asm/test.asm`](asm/test.asm) has 37 instructions. It covers arithmetic, logic, shifts, loads, stores, back-to-back data hazards, a load-use hazard, a counting loop, and branches that are both taken and not taken.

The self-checking testbench compares 28 registers and 2 RAM words with their expected values:

```text
30 of 30 checks passed
61 cycles, 10 stalls, 4 taken branches
PASS
```

The program executes 40 instructions in 61 cycles, or about 1.5 cycles per instruction. The extra 21 cycles come from 10 stalls, 8 flushed slots (2 for each taken branch), and 3 cycles to fill the pipeline.

## Run it

You need [Icarus Verilog](https://steveicarus.github.io/iverilog/). From the main folder:

```bash
iverilog -I rtl -o check.out tb/CPU_check_tb.v
vvp check.out
```

To create a waveform for GTKWave:

```bash
iverilog -I rtl -o wave.out tb/CPU_tb.v
vvp wave.out
gtkwave CPU_tb.vcd
```

To run a different program, replace the `DATA[...]` lines in `rtl/ROM.v` with new assembled instructions.

## Repository layout

```text
rtl/       CPU, ALU, decoder, register file, hazard unit, ROM, and RAM
tb/        Waveform testbench and self-checking testbench
asm/       Test program with the expected result of each instruction
images/    Datapath and pipeline diagrams
```

## Limitations and next steps

- **Forwarding:** sending the execute result straight back to decode would remove most of the stalls.
- **Branch prediction:** every taken branch costs two cycles. Predicting loop branches would reduce that.
- **FPGA:** the design has only been tested in simulation, not on hardware.

## Author

Abdullah Bin Sharif, Computer Engineering, Texas Tech University
