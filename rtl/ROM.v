/*
Name: Abdullah Bin Sharif
Course: ECE 4375, Texas Tech University
*/

`timescale 1ns / 1ps

// 64x49 instruction ROM (Project 4 ROM, resized)
// The program is loaded on reset. Every location is first filled with 0 (NOP),
// then the program is written over it. The program lines come from the
// CoolRISC assembler, so a new program can be pasted in.
module ROM(rst, AD, DA);
    input rst;              // Reset from the CPU (active high), loads the program
    input [5:0] AD;         // Address from the PC, 64 locations

    output [48:0] DA;       // Instruction to the CPU

    reg [48:0] DATA[0:63];  // 64 instructions, 49 bits each

    integer index;

    assign DA = DATA[AD];

    always @(posedge rst) begin
        // Unused locations hold NOP.
        for(index=0; index<64; index=index+1) begin
            DATA[index]=0;
        end

        // Program (assembled with crASM from test.asm)
        DATA[0]<=49'h1001ABCDEF12;
        DATA[1]<=49'h100200000005;
        DATA[2]<=49'h100300000003;
        DATA[3]<=49'h384400000003;
        DATA[4]<=49'h308500000001;
        DATA[5]<=49'h48A600000002;
        DATA[6]<=49'h40C700000001;
        DATA[7]<=49'h88E800000000;
        DATA[8]<=49'h7029FFFF0000;
        DATA[9]<=49'h792A00000001;
        DATA[10]<=49'h502B0000FFFF;
        DATA[11]<=49'h582C0000000A;
        DATA[12]<=49'h616D00F00000;
        DATA[13]<=49'h69AE0000000C;
        DATA[14]<=49'h904F00000004;
        DATA[15]<=49'h985000000003;
        DATA[16]<=49'hA03100000008;
        DATA[17]<=49'hA83200000002;
        DATA[18]<=49'h25C000000010;
        DATA[19]<=49'h242000000200;
        DATA[20]<=49'h141300000010;
        DATA[21]<=49'h141400000200;
        DATA[22]<=49'h329500000001;
        DATA[23]<=49'h101600000003;
        DATA[24]<=49'h101700000000;
        DATA[25]<=49'h32F700000002;
        DATA[26]<=49'h42D600000001;
        DATA[27]<=49'h1100000000019;
        DATA[28]<=49'h100000000001E;
        DATA[29]<=49'h101800000BAD;
        DATA[30]<=49'h10190000600D;
        DATA[31]<=49'h433A00000001;
        DATA[32]<=49'h1000000000022;
        DATA[33]<=49'h1200000000023;
        DATA[34]<=49'h101B00000BAD;
        DATA[35]<=49'h101C00000D0E;
        DATA[36]<=49'h1200000000024;
    end
endmodule
