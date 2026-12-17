/*
Name: Abdullah Bin Sharif
Course: ECE 4375, Texas Tech University
*/

`timescale 1ns / 1ps

// 128x32 data RAM
// CS, OE and WR are active low.
// Read:  CS = 0 and OE = 0 drive the stored word onto D.
// Write: D is latched on the falling edge of WR when CS = 0 and OE = 1.
// The bus is high-Z whenever CS = 1 or OE = 1.
module RAM(CS, OE, WR, AD, D);
    input CS;               // Chip select (active low)
    input OE;               // Output enable (active low)
    input WR;               // Write (active low), latches on the falling edge
    input [6:0] AD;         // Address, 128 locations

    inout [31:0] D;         // Bidirectional data bus

    reg [31:0] DATA[0:127]; // 128 words, 32 bits each

    // Drive the bus only when selected and output enabled
    assign D = (CS==0 && OE==0) ? DATA[AD] : 32'hZZZZZZZZ;

    // Write on the falling edge of WR
    always @(negedge WR) begin
        if(CS==0 && OE==1) begin
            DATA[AD]<=D;
        end
    end
endmodule
