/*
Name: Abdullah Bin Sharif
Course: ECE 4375, Texas Tech University
*/

// Constants shared by every module of the CPU.
// The guard keeps the definitions from being made twice when more than one
// file includes this one.
`ifndef DEFINITIONS_V
`define DEFINITIONS_V

// Bus widths
`define WIDTH           32      // Data path, registers and RAM words
`define INST_WIDTH      49      // Instruction word from the ROM
`define OPCODE_WIDTH    5
`define MODE_WIDTH      2
`define REG_ADDR_WIDTH  5       // 32 registers
`define ROM_ADDR_WIDTH  6       // 64 ROM locations
`define RAM_ADDR_WIDTH  7       // 128 RAM locations

// Instruction fields: [48:44] opcode, [43:42] mode, [41:37] SRC, [36:32] DST, [31:0] literal

// Opcodes (same values as the CoolRISC assembler)
`define NOP     5'h00
`define LD      5'h01
`define ST      5'h02
`define ADD     5'h03
`define SUB     5'h04
`define AND     5'h05
`define OR      5'h06
`define XOR     5'h07
`define NOT     5'h08
`define SL      5'h09
`define SR      5'h0A
`define BZ      5'h10
`define BNZ     5'h11
`define BRA     5'h12

// Addressing modes (same values as the CoolRISC assembler)
`define IMMEDIATE_MODE  2'b00
`define DIRECT_MODE     2'b01
`define REGISTER_MODE   2'b10

// Branch types carried down the pipeline
`define BR_NONE 2'b00
`define BR_Z    2'b01
`define BR_NZ   2'b10
`define BR_ALL  2'b11

`endif
