/*
Name: Abdullah Bin Sharif
Course: ECE 4375, Texas Tech University
*/

`include "definitions.v"
`include "ALU.v"
`include "registerFile.v"
`include "DEC.v"
`include "hazardUnit.v"
`timescale 1ns / 1ps

// 32-bit pipelined CPU, 4 stages:
//   IF  Fetch:     PC addresses the ROM, the instruction is latched into IR
//   ID  Decode:    decoder, register file read, A/B multiplexors, hazard check
//   EX  Execute:   ALU, RAM access (LD/ST direct), branch decision
//   WB  Writeback: result written to the register file (falling edge)
// Data hazards: the hazard unit stalls one cycle when decode needs a register
//   that the instruction in execute has not written yet.
// Control hazards: a taken branch is decided in execute. The two instructions
//   fetched after it (in IF and ID) are flushed and replaced with NOPs.
// The ROM and RAM are outside the CPU (in the testbench), as in the project figure.
module CPU(clk, rst, ROMaddr, ROMdata, ROMrst, RAMaddr, CS, OE, WR, RAMdata);
    input clk, rst;             // Clock and reset (active high)
    input [48:0] ROMdata;       // Instruction from the ROM

    output [5:0] ROMaddr;       // Instruction address (PC)
    output ROMrst;              // Reset passed to the ROM, loads the program
    output [6:0] RAMaddr;       // RAM address
    output CS, OE, WR;          // RAM chip select, output enable, write (all active low)

    inout [31:0] RAMdata;       // RAM data bus

    // Fetch stage
    reg [5:0] PC;               // Program counter
    reg [48:0] IR;              // IF/ID register: instruction being decoded

    // Decode stage (outputs of the decoder, register file and multiplexors)
    wire [4:0] aAddr, bAddr, dAddr, Op;
    wire rLoad, aMux, bMux, oMux, memRead, memWrite, usesA, usesB;
    wire [31:0] imm;
    wire [1:0] brType;
    wire [31:0] aBusData, bBusData;     // Register file outputs
    wire [31:0] aMuxOut, bMuxOut;       // Bus A and bus B after the multiplexors
    wire stall;

    // ID/EX pipeline registers
    reg [31:0] aEX, bEX, immEX;
    reg [4:0] dAddrEX, OpEX;
    reg rLoadEX, oMuxEX, memReadEX, memWriteEX;
    reg [1:0] brTypeEX;

    // Execute stage
    wire [31:0] fOut;           // ALU result
    wire Z, N, C, V;            // ALU flags
    wire [31:0] oMuxOut;        // Result to write back (ALU or RAM)
    wire takeBranch;

    // EX/WB pipeline registers
    reg [31:0] dataWB;
    reg [4:0] dAddrWB;
    reg rLoadWB;

    // Modules
    DEC decoder(.inBus(IR), .aAddr(aAddr), .bAddr(bAddr), .dAddr(dAddr), .rLoad(rLoad), .aMux(aMux), .bMux(bMux), .oMux(oMux), .memRead(memRead), .memWrite(memWrite), .Op(Op), .imm(imm), .usesA(usesA), .usesB(usesB), .brType(brType));
    registerFile regFile(.clk(clk), .rst(rst), .RL(rLoadWB), .DA(dAddrWB), .D(dataWB), .AA(aAddr), .BA(bAddr), .busA(aBusData), .busB(bBusData));
    hazardUnit hazard(.aAddrID(aAddr), .bAddrID(bAddr), .usesA(usesA), .usesB(usesB), .dAddrEX(dAddrEX), .rLoadEX(rLoadEX), .stall(stall));
    ALU alu(.clk(clk), .rst(rst), .busA(aEX), .busB(bEX), .opcode(OpEX), .F(fOut), .Z(Z), .N(N), .C(C), .V(V));

    // Fetch
    assign ROMaddr = PC;
    assign ROMrst = rst;

    // Decode: literal or register on each bus
    assign aMuxOut = aMux ? imm : aBusData;
    assign bMuxOut = bMux ? imm : bBusData;

    // Execute: RAM interface
    // The address is bus A (the literal for LD/ST direct), 7 bits for 128 locations.
    // WR goes low for the second half of the clock during a store, so the
    // RAM latches the data on the falling edge of clk.
    assign RAMaddr = aEX[6:0];
    assign CS = ~(memReadEX | memWriteEX);
    assign OE = ~memReadEX;
    assign WR = ~(memWriteEX & ~clk);
    assign RAMdata = memWriteEX ? bEX : 32'hZZZZZZZZ;     // CPU drives the bus only on a store

    // Execute: write back the RAM data for LD direct, otherwise the ALU result
    assign oMuxOut = oMuxEX ? RAMdata : fOut;

    // Execute: branch decision, using the Z flag left by the last instruction that set it
    assign takeBranch = (brTypeEX==`BR_ALL) || (brTypeEX==`BR_Z && Z==1) || (brTypeEX==`BR_NZ && Z==0);

    // Stage 1:2 - Separation - (Fetch to Decode: PC and IF/ID register)
    always @(posedge clk or posedge rst) begin
        if(rst==1) begin
            PC<=0;
            IR<=0;
        end else if(takeBranch==1) begin
            PC<=immEX[5:0];       // Jump to the branch target
            IR<=0;                // Flush the instruction fetched after the branch
        end else if(stall==1) begin
            PC<=PC;               // Hold
            IR<=IR;
        end else begin
            PC<=PC+1;
            IR<=ROMdata;
        end
    end

    // Stage 2:3 - Separation - (Decode to Execute: ID/EX register)
    always @(posedge clk or posedge rst) begin
        if(rst==1 || takeBranch==1 || stall==1) begin
            // Bubble: flush on a taken branch, or hold decode back on a stall
            aEX<=0;
            bEX<=0;
            immEX<=0;
            dAddrEX<=0;
            OpEX<=`NOP;
            rLoadEX<=0;
            oMuxEX<=0;
            memReadEX<=0;
            memWriteEX<=0;
            brTypeEX<=`BR_NONE;
        end else begin
            aEX<=aMuxOut;
            bEX<=bMuxOut;
            immEX<=imm;
            dAddrEX<=dAddr;
            OpEX<=Op;
            rLoadEX<=rLoad;
            oMuxEX<=oMux;
            memReadEX<=memRead;
            memWriteEX<=memWrite;
            brTypeEX<=brType;
        end
    end

    // Stage 3:4 - Separation - (Execute to Writeback: EX/WB register)
    always @(posedge clk or posedge rst) begin
        if(rst==1) begin
            dataWB<=0;
            dAddrWB<=0;
            rLoadWB<=0;
        end else begin
            dataWB<=oMuxOut;
            dAddrWB<=dAddrEX;
            rLoadWB<=rLoadEX;
        end
    end
endmodule
