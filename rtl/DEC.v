/*
Name: Abdullah Bin Sharif
Course: ECE 4375, Texas Tech University
*/

`timescale 1ns / 1ps

`include "definitions.v"

// Instruction decoder
// Takes the 49-bit instruction and produces the control signals for the
// rest of the pipeline. Encoding follows the CoolRISC assembler:
//   [48:44] opcode, [43:42] mode, [41:37] SRC, [36:32] DST, [31:0] literal
//   Register mode, 3 operands: the second source register number is in literal[4:0]
//   ST: the register being stored is in the SRC field
//   Branches: the target address is the literal
module DEC(inBus, aAddr, bAddr, dAddr, rLoad, aMux, bMux, oMux, memRead, memWrite, Op, imm, usesA, usesB, brType);
    input [48:0] inBus;     // Instruction

    output reg [4:0] aAddr;     // Register read on bus A
    output reg [4:0] bAddr;     // Register read on bus B
    output reg [4:0] dAddr;     // Register written in writeback
    output reg rLoad;           // 1 = write the result to register dAddr
    output reg aMux;            // 1 = bus A gets the literal instead of a register
    output reg bMux;            // 1 = bus B gets the literal instead of a register
    output reg oMux;            // 1 = write back RAM data instead of the ALU result
    output reg memRead;         // 1 = read the RAM (LD direct)
    output reg memWrite;        // 1 = write the RAM (ST direct)
    output reg [4:0] Op;        // ALU operation
    output reg [31:0] imm;      // Literal
    output reg usesA;           // 1 = the instruction reads register aAddr
    output reg usesB;           // 1 = the instruction reads register bAddr
    output reg [1:0] brType;    // Branch type (none, BZ, BNZ, BRA)

    // Instruction fields
    wire [4:0] opIn = inBus[48:44];
    wire [1:0] mode = inBus[43:42];
    wire [4:0] srcAddr = inBus[41:37];
    wire [4:0] dstAddr = inBus[36:32];
    wire [31:0] literal = inBus[31:0];

    always @(opIn, mode, srcAddr, dstAddr, literal) begin
        // Defaults: a NOP that changes nothing
        aAddr=srcAddr;
        bAddr=literal[4:0];
        dAddr=dstAddr;
        rLoad=0;
        aMux=0;
        bMux=0;
        oMux=0;
        memRead=0;
        memWrite=0;
        Op=`NOP;
        imm=literal;
        usesA=0;
        usesB=0;
        brType=`BR_NONE;

        case(opIn)
            `LD: begin
                rLoad=1;
                Op=`LD;                   // ALU passes bus A through
                if(mode==`IMMEDIATE_MODE) begin
                    aMux=1;               // Bus A = literal, loaded into DST
                end else if(mode==`DIRECT_MODE) begin
                    aMux=1;               // Bus A = literal, used as the RAM address
                    memRead=1;
                    oMux=1;               // Load the RAM data
                end else begin
                    usesA=1;              // Register mode: copy SRC into DST
                end
            end

            `ST: begin
                if(mode==`DIRECT_MODE) begin
                    aMux=1;               // Bus A = literal, used as the RAM address
                    bAddr=srcAddr;        // Bus B = register being stored
                    usesB=1;
                    memWrite=1;
                end
            end

            `ADD, `SUB, `AND, `OR, `XOR, `SL, `SR: begin
                rLoad=1;
                Op=opIn;
                usesA=1;                  // Bus A = SRC register
                if(mode==`REGISTER_MODE) begin
                    usesB=1;              // Bus B = register in literal[4:0]
                end else begin
                    bMux=1;               // Bus B = literal
                end
            end

            `NOT: begin
                rLoad=1;
                Op=`NOT;
                if(mode==`IMMEDIATE_MODE) begin
                    aMux=1;               // NOT of the literal
                end else begin
                    usesA=1;              // NOT of the SRC register
                end
            end

            `BZ: begin
                brType=`BR_Z;
            end

            `BNZ: begin
                brType=`BR_NZ;
            end

            `BRA: begin
                brType=`BR_ALL;
            end

            default: begin                  // NOP or an unsupported opcode
            end
        endcase
    end
endmodule
