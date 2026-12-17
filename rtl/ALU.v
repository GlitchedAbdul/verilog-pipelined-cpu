/*
Name: Abdullah Bin Sharif
Course: ECE 4375, Texas Tech University
*/

`timescale 1ns / 1ps

// 32-bit ALU/FU (Project 3, unchanged)
// F is combinational. The flags are registers so that flags an operation
// does not affect keep their old value (see the Project 3 appendix).
module ALU(clk, rst, busA, busB, opcode, F, Z, N, C, V);
    input clk;              // Flags update on the rising edge
    input rst;              // Clears the flags
    input [31:0] busA;      // Operand A, passthrough bus for LD
    input [31:0] busB;      // Operand B, shift amount for SL and SR
    input [4:0] opcode;     // Operation select

    output reg [31:0] F;    // Result
    output reg Z;           // Zero
    output reg N;           // Negative
    output reg C;           // Carry
    output reg V;           // Overflow

    reg carryOut;           // Carry from the current operation
    reg overflowOut;        // Overflow from the current operation
    reg [32:0] temp;        // Bit 32 holds the carry out

    // Result logic
    always @(busA, busB, opcode) begin
        temp=0;
        F=0;
        carryOut=0;
        overflowOut=0;

        case(opcode)
            5'h01: begin    // LD
                F=busA;
            end

            5'h03: begin    // ADD
                temp = {1'b0, busA} + {1'b0, busB};
                F=temp[31:0];
                carryOut=temp[32];
                // Overflow: same sign operands, result has the other sign
                overflowOut = (busA[31]==busB[31]) && (F[31]!=busA[31]);
            end

            5'h04: begin    // SUB, done as busA + ~busB + 1 (C = 1 means no borrow)
                temp = {1'b0, busA} + {1'b0, ~busB} + 1;
                F=temp[31:0];
                carryOut=temp[32];
                // Overflow: different sign operands, result sign differs from busA
                overflowOut = (busA[31]!=busB[31]) && (F[31]!=busA[31]);
            end

            5'h05: begin    // AND
                F = busA & busB;
            end

            5'h06: begin    // OR
                F = busA | busB;
            end

            5'h07: begin    // XOR
                F = busA ^ busB;
            end

            5'h08: begin    // NOT
                F=~busA;
            end

            5'h09: begin    // SL, C = last bit shifted out
                temp = {1'b0, busA} << busB;
                F=temp[31:0];
                carryOut=temp[32];
            end

            5'h0A: begin    // SR, 0s shifted in
                F = busA >> busB;
            end

            default: begin  // Not an ALU operation
                F=0;
            end
        endcase
    end

    // Flags: each operation only updates the flags it affects
    always @(posedge clk or posedge rst) begin
        if(rst==1) begin
            Z<=0;
            N<=0;
            C<=0;
            V<=0;
        end else begin
            case(opcode)
                5'h03, 5'h04: begin                         // ADD, SUB: N V C Z
                    Z<=(F==0);
                    N<=F[31];
                    C<=carryOut;
                    V<=overflowOut;
                end

                5'h05, 5'h06, 5'h07, 5'h08, 5'h0A: begin    // AND, OR, XOR, NOT, SR: Z
                    Z<=(F==0);
                end

                5'h09: begin                                // SL: C Z
                    Z<=(F==0);
                    C<=carryOut;
                end

                default: begin                              // LD and others: no flags
                    Z<=Z;
                    N<=N;
                    C<=C;
                    V<=V;
                end
            endcase
        end
    end
endmodule
