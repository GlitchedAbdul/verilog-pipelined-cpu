/*
Name: Abdullah Bin Sharif
Course: ECE 4375, Texas Tech University
*/

`include "CPU.v"
`include "ROM.v"
`include "RAM.v"
`timescale 1ns / 1ps

// Testbench ("motherboard")
// Connects the CPU, ROM and RAM as in the project figure, makes the clock,
// and resets the CPU. The CPU passes the reset to the ROM, which loads the
// program. After that the CPU runs the program on its own.
// Results are checked in the waveform (CPU_tb.vcd). Icarus does not save
// arrays by default, so every register and the RAM words used by the test
// program are added to the dump one by one.
module CPU_tb;
    reg clk, rst;

    integer index;

    // CPU to ROM
    wire [5:0] ROMaddr;
    wire [48:0] ROMdata;
    wire ROMrst;

    // CPU to RAM
    wire [6:0] RAMaddr;
    wire CS, OE, WR;
    wire [31:0] RAMdata;

    CPU CPUChip(.clk(clk), .rst(rst), .ROMaddr(ROMaddr), .ROMdata(ROMdata), .ROMrst(ROMrst), .RAMaddr(RAMaddr), .CS(CS), .OE(OE), .WR(WR), .RAMdata(RAMdata));
    ROM ROMChip(.rst(ROMrst), .AD(ROMaddr), .DA(ROMdata));
    RAM RAMChip(.CS(CS), .OE(OE), .WR(WR), .AD(RAMaddr), .D(RAMdata));

    // Clock, 20 ns per period
    always begin
        #10;
        clk=~clk;
    end

    initial begin
        $dumpfile("CPU_tb.vcd");
        $dumpvars(0, CPU_tb);

        // Registers R0 to R31 and the RAM words used by the test program
        for(index=0; index<32; index=index+1) begin
            $dumpvars(0, CPUChip.regFile.registers[index]);
        end
        $dumpvars(0, RAMChip.DATA[0], RAMChip.DATA[16]);

        // Reset for two clocks, then run the program
        clk=0;
        rst=1;
        #40;
        rst=0;

        #3000;
        $finish();
    end
endmodule
