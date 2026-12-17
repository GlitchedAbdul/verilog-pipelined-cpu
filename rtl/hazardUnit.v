/*
Name: Abdullah Bin Sharif
Course: ECE 4375, Texas Tech University
*/

`timescale 1ns / 1ps

// Data hazard detector
// The instruction in decode reads its registers now. If the instruction in
// execute is going to write one of those registers, the value is not in the
// register file yet. In that case stall = 1: the CPU holds the PC and the
// instruction in decode for one cycle and sends a bubble (NOP) into execute.
// One cycle is enough, because the register file is written on the falling
// edge of the writeback cycle, before decode latches its operands.
module hazardUnit(aAddrID, bAddrID, usesA, usesB, dAddrEX, rLoadEX, stall);
    input [4:0] aAddrID;    // Bus A register of the instruction in decode
    input [4:0] bAddrID;    // Bus B register of the instruction in decode
    input usesA;            // 1 = the instruction in decode reads aAddrID
    input usesB;            // 1 = the instruction in decode reads bAddrID
    input [4:0] dAddrEX;    // Register written by the instruction in execute
    input rLoadEX;          // 1 = the instruction in execute writes a register

    output stall;           // 1 = stall decode and fetch for one cycle

    assign stall = rLoadEX && ((usesA && (aAddrID==dAddrEX)) || (usesB && (bAddrID==dAddrEX)));
endmodule
