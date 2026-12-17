/*
Name: Abdullah Bin Sharif
Course: ECE 4375, Texas Tech University
*/

`timescale 1ns / 1ps

// 32x32 Register File (Project 2) with two changes for the CPU:
// 1. Reset clears every register, so the CPU starts from a known state.
// 2. Registers are written on the falling edge of clk. The decode stage reads
//    the registers during the second half of the same cycle, so an instruction
//    in decode always sees a value written by the instruction in writeback.
module registerFile(clk, rst, RL, DA, D, AA, BA, busA, busB);
    input clk, rst;         // Clock (write on the falling edge), reset (clears all registers)
    input RL;               // Register load, 1 = write D into register DA
    input [4:0] DA, AA, BA; // Write address, bus A read address, bus B read address
    input [31:0] D;         // Write data

    output [31:0] busA, busB;   // Read data

    reg [31:0] registers[0:31];     // R0 to R31

    integer index;

    // Read ports
    assign busA = registers[AA];
    assign busB = registers[BA];

    // Write port
    always @(negedge clk or posedge rst) begin
        if(rst==1) begin
            for(index=0; index<32; index=index+1) begin
                registers[index] <= 0;
            end
        end else if(RL==1) begin
            registers[DA] <= D;
        end
    end
endmodule
