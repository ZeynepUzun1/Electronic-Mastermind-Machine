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

        $display("\n=== TEST START ===");

        #20;

        // =========================
        // Player A starts the game
        // =========================
        $display("\n--- TEST: Player A Starts Game ---");

        #10; enterA = 1;
        #20; enterA = 0;
        #20;

        // Wait 4 clock cycles (2 Hz -> 2 seconds)
        #40;
        #40;

        // =========================
        // Player A enters the code
        // =========================
        $display("\n--- TEST: Player A Enters Code ---");

        // A
        #10; letterIn = 3'b001;
        #10; enterA = 1; #20; enterA = 0; #20;

        // enterB should not work
        enterB = 1;
        #20; enterB = 0; #20;

        // C
        letterIn = 3'b010;
        #10; enterA = 1; #20; enterA = 0; #20;

        // "-" not accepted
        letterIn = 3'b000;
        #10; enterA = 1; #20; enterA = 0; #20;

        // E
        letterIn = 3'b011;
        #10; enterA = 1; #20; enterA = 0; #20;

        // F
        letterIn = 3'b100;
        #10; enterA = 1; #20; enterA = 0; #20;

        #40;

        // Wait 4 clock cycles (lives display delay etc.)
        #40;

        // =========================
        // Player B guesses the correct code
        // =========================
        $display("\n--- TEST: Player B GUESS CORRECT ---");

        // A
        letterIn = 3'b001;
        #10; enterB = 1; #20; enterB = 0; #20;

        // enterA should not work during B guess entry
        enterA = 1;
        #20; enterA = 0; #20;

        // C
        letterIn = 3'b010;
        #10; enterB = 1; #20; enterB = 0; #20;

        // "-" not accepted
        letterIn = 3'b000;
        #10; enterB = 1; #20; enterB = 0; #20;

        // E
        letterIn = 3'b011;
        #10; enterB = 1; #20; enterB = 0; #20;

        // F
        letterIn = 3'b100;
        #10; enterB = 1; #20; enterB = 0; #20;

        #20;

        // acknowledge compare state
        enterB = 1;
        #20; enterB = 0;
        #20;

        // Wait 4 clock cycles (score/player display)
        #40;
        #40;

        // =========================
        // Player B enters the code
        // =========================
        $display("\n--- TEST: Player B Enters Code ---");

        // A
        #10; letterIn = 3'b001;
        #10; enterB = 1; #20; enterB = 0; #20;

        // enterA should not work
        enterA = 1;
        #20; enterA = 0; #20;

        // C
        letterIn = 3'b010;
        #10; enterB = 1; #20; enterB = 0; #20;

        // "-" not accepted
        letterIn = 3'b000;
        #10; enterB = 1; #20; enterB = 0; #20;

        // E
        letterIn = 3'b011;
        #10; enterB = 1; #20; enterB = 0; #20;

        // F
        letterIn = 3'b100;
        #10; enterB = 1; #20; enterB = 0; #20;

        #40;

        // Wait 4 clock cycles (lives display delay etc.)
        #40;

        // =========================
        // Player A does not guess the correct code
        // =========================
        $display("\n--- TEST: Player A GUESS WRONG ---");

        // C
        letterIn = 3'b010;
        #10; enterA = 1; #20; enterA = 0; #20;

        // enterB should not work during A guess entry
        enterB = 1;
        #20; enterB = 0; #20;

        // E
        letterIn = 3'b011;
        #10; enterA = 1; #20; enterA = 0; #20;

        // "-" not accepted
        letterIn = 3'b000;
        #10; enterA = 1; #20; enterA = 0; #20;

        // A
        letterIn = 3'b001;
        #10; enterA = 1; #20; enterA = 0; #20;

        // C
        letterIn = 3'b010;
        #10; enterA = 1; #20; enterA = 0; #20;

        #20;

        // acknowledge compare state
        enterA = 1;
        #20; enterA = 0;
        #20;

        #100;
        $display("\n=== TEST COMPLETE ===");
        #50;
        $finish();
    end

endmodule
