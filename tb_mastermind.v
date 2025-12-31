`timescale 1ns/1ps

module tb_mastermind();

    // Inputs
    reg clk;
    reg rst;
    reg enterA;
    reg enterB;
    reg [2:0] letterIn;

    // Outputs
    wire [7:0] LEDX;
    wire [6:0] SSD3, SSD2, SSD1, SSD0;

    // Instantiate DUT
    mastermind dut(
        .clk(clk),
        .rst(rst),
        .enterA(enterA),
        .enterB(enterB),
        .letterIn(letterIn),
        .LEDX(LEDX),
        .SSD3(SSD3),
        .SSD2(SSD2),
        .SSD1(SSD1),
        .SSD0(SSD0)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        $dumpfile("tb_mastermind.vcd");
        $dumpvars(0, tb_mastermind);

        

        clk = 0;
        rst = 0;
        enterA = 0;
        enterB = 0;
        letterIn = 3'b000;

        #50;
        rst = 1;

        $display("Simulation started.");

        #20;

        // Player A starts the game

        #10; enterA = 1;
        #20; enterA = 0;
        #20;

        // Wait for S2 -> S3 transition
        #80;
        // Player A enters secret;

        // A
        #10; letterIn = 3'b001;
        #10; enterA = 1; #20; enterA = 0; #20;

        // Wrong player press
        enterB = 1;
        #20; enterB = 0; #20;

        // C
        letterIn = 3'b010;
        #10; enterA = 1; #20; enterA = 0; #20;

        // "-" ignored
        letterIn = 3'b000;
        #10; enterA = 1; #20; enterA = 0; #20;

        // E
        letterIn = 3'b011;
        #10; enterA = 1; #20; enterA = 0; #20;

        // F
        letterIn = 3'b100;
        #10; enterA = 1; #20; enterA = 0; #20;

        #40;

        // Player B guesses correct
        // A
        letterIn = 3'b001;
        #10; enterB = 1; #20; enterB = 0; #20;

        // ignored press by A
        enterA = 1;
        #20; enterA = 0; #20;

        // C
        letterIn = 3'b010;
        #10; enterB = 1; #20; enterB = 0; #20;

        // "-" ignored
        letterIn = 3'b000;
        #10; enterB = 1; #20; enterB = 0; #20;

        // E
        letterIn = 3'b011;
        #10; enterB = 1; #20; enterB = 0; #20;

        // F
        letterIn = 3'b100;
        #10; enterB = 1; #20; enterB = 0; #20;

        #20;

        // Acknowledge LEDs & continue flow
        enterB = 1;
        #20; enterB = 0;
        #20;

        #80;

        // Round 2 — B is maker now
        // B enters
        letterIn = 3'b001;
        #10; enterB = 1; #20; enterB = 0; #20;

        letterIn = 3'b001;
        #10; enterB = 1; #20; enterB = 0; #20;

        letterIn = 3'b001;
        #10; enterB = 1; #20; enterB = 0; #20;

        letterIn = 3'b001;
        #10; enterB = 1; #20; enterB = 0; #20;

        #40;

        // A guesses wrong
        letterIn = 3'b010;
        #10; enterA = 1; #20; enterA = 0; #20;

        letterIn = 3'b010;
        #10; enterA = 1; #20; enterA = 0; #20;

        letterIn = 3'b010;
        #10; enterA = 1; #20; enterA = 0; #20;

        letterIn = 3'b010;
        #10; enterA = 1; #20; enterA = 0; #20;

        #20;

        // acknowledge LEDs / move forward
        enterA = 1;
        #20; enterA = 0;
        #20;

        #100;
        $display("Simulation finished.");
        #50;
        $finish();
    end

endmodule


