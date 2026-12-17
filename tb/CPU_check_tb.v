/*
Name: Abdullah Bin Sharif
Course: ECE 4375, Texas Tech University
*/

`include "CPU.v"
`include "ROM.v"
`include "RAM.v"
`timescale 1ns / 1ps

// Self-checking testbench
// Runs the program in the ROM, then compares the registers and RAM with the
// expected values listed in asm/test.asm. It also counts the clock cycles,
// stalls and taken branches until the program reaches its last instruction.
module CPU_check_tb;
    reg clk, rst;

    wire [5:0] ROMaddr;
    wire [48:0] ROMdata;
    wire ROMrst;
    wire [6:0] RAMaddr;
    wire CS, OE, WR;
    wire [31:0] RAMdata;

    integer errors, checks, cycles, stalls, branches;
    reg done;

    CPU CPUChip(.clk(clk), .rst(rst), .ROMaddr(ROMaddr), .ROMdata(ROMdata), .ROMrst(ROMrst), .RAMaddr(RAMaddr), .CS(CS), .OE(OE), .WR(WR), .RAMdata(RAMdata));
    ROM ROMChip(.rst(ROMrst), .AD(ROMaddr), .DA(ROMdata));
    RAM RAMChip(.CS(CS), .OE(OE), .WR(WR), .AD(RAMaddr), .D(RAMdata));

    always #10 clk=~clk;

    // Count until R28, the last register in the program, is written
    always @(posedge clk) begin
        if(rst==0 && done==0) begin
            cycles=cycles+1;
            if(CPUChip.rLoadWB==1 && CPUChip.dAddrWB==28) done=1;
            else if(CPUChip.takeBranch==1) branches=branches+1;
            else if(CPUChip.stall==1) stalls=stalls+1;
        end
    end

    task checkReg(input [4:0] r, input [31:0] expected);
        begin
            checks=checks+1;
            if(CPUChip.regFile.registers[r]!==expected) begin
                errors=errors+1;
                $display("FAIL  r%0d = %h, expected %h", r, CPUChip.regFile.registers[r], expected);
            end
        end
    endtask

    task checkRam(input [6:0] a, input [31:0] expected);
        begin
            checks=checks+1;
            if(RAMChip.DATA[a]!==expected) begin
                errors=errors+1;
                $display("FAIL  RAM[%0d] = %h, expected %h", a, RAMChip.DATA[a], expected);
            end
        end
    endtask

    initial begin
        errors=0; checks=0; cycles=0; stalls=0; branches=0; done=0;
        clk=0;
        rst=1;
        #40;
        rst=0;
        #3000;

        checkReg(1,  32'hABCDEF12);     // LD immediate
        checkReg(2,  32'h00000005);
        checkReg(3,  32'h00000003);
        checkReg(4,  32'h00000008);     // ADD register, data hazard
        checkReg(5,  32'h00000009);     // ADD immediate, data hazard
        checkReg(6,  32'h00000004);     // SUB
        checkReg(7,  32'h00000003);
        checkReg(8,  32'hFFFFFFFC);     // NOT
        checkReg(9,  32'h5432EF12);     // XOR
        checkReg(10, 32'hFFFF0000);
        checkReg(11, 32'h0000EF12);     // AND
        checkReg(12, 32'hABCD0000);
        checkReg(13, 32'h00F0EF12);     // OR
        checkReg(14, 32'hABFDEF12);
        checkReg(15, 32'h00000050);     // SL
        checkReg(16, 32'h00000028);
        checkReg(17, 32'h00ABCDEF);     // SR
        checkReg(18, 32'h055E6F78);
        checkReg(19, 32'hABFDEF12);     // LD direct
        checkReg(20, 32'hABCDEF12);
        checkReg(21, 32'hABCDEF13);     // Load-use hazard
        checkReg(22, 32'h00000000);     // Loop counter
        checkReg(23, 32'h00000006);     // Loop total
        checkReg(24, 32'h00000000);     // Skipped by BZ
        checkReg(25, 32'h0000600D);
        checkReg(26, 32'h0000600C);
        checkReg(27, 32'h00000000);     // Skipped by BRA
        checkReg(28, 32'h00000D0E);
        checkRam(0,  32'hABCDEF12);     // ST direct
        checkRam(16, 32'hABFDEF12);

        $display("%0d of %0d checks passed", checks-errors, checks);
        $display("%0d cycles, %0d stalls, %0d taken branches", cycles, stalls, branches);
        if(errors==0 && done==1) $display("PASS");
        else $display("FAIL");
        $finish;
    end
endmodule
