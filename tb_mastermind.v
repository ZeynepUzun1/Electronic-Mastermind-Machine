`timescale 1ns/1ps

module tb_mastermind;

    reg clk;
    reg rst;// active-low

    reg enterA;
    reg enterB;
    reg [2:0] letterIn;

    wire [7:0] LEDX;
    wire [6:0] SSD3, SSD2, SSD1, SSD0;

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

    // CLOCK: 2 Hz SYMBOLIC
    // Period = 10 time units → 4 cycles (#40) ≈ "2 seconds"
    always begin
        #5 clk = ~clk;
    end

    initial begin
        $dumpfile("tb_mastermind.vcd");
        $dumpvars(0, tb_mastermind);

        // Initial values
        clk      = 1'b0;
        rst      = 1'b1;
        enterA   = 1'b0;
        enterB   = 1'b0;
        letterIn = 3'b000;

        // Apply active-low reset pulse
        #2  rst = 1'b0;   // negedge → DUT goes to INIT
        #20 rst = 1'b1;   // release reset

        // Let "A-b" be displayed for a while (not strictly needed)
        #40;               // ~2 seconds

        // 1) PLAYER A STARTS THE GAME (A is code-maker)
        // BTN3 pressed once
        enterA = 1'b1;
        #10;               // ≈ one clock cycle
        enterA = 1'b0;

        // Now DUT should show "0-0" then active player.
        // Wait 4 cycles (= 2 seconds) as required.
        #40;

        // 2) PLAYER A ENTERS THE SECRET CODE
        //    During this state:
        //    - enterB must NOT work
        //    - "-" (000) must NOT be accepted
        //    Secret code: A C E F (001,010,011,100)

        // (a) Try to use "-" → should be ignored
        letterIn = 3'b000; // "-"
        enterA   = 1'b1;
        #10;
        enterA   = 1'b0;

        // short wait
        #10;

        // (b) First real letter: A (001)
        letterIn = 3'b001;
        enterA   = 1'b1;
        #10;
        enterA   = 1'b0;

        #10;

        // (c) While A is code-maker, Player B presses his button
        //     This must have NO EFFECT on secret_code.
        letterIn = 3'b010;  // will be C soon, but press B first
        enterB   = 1'b1;
        #10;
        enterB   = 1'b0;

        #10;

        // Now maker (A) really enters C (010)
        enterA = 1'b1;
        #10;
        enterA = 1'b0;

        #10;

        // (d) Third letter: E (011)
        letterIn = 3'b011;
        enterA   = 1'b1;
        #10;
        enterA   = 1'b0;

        #10;

        // (e) Fourth letter: F (100)
        letterIn = 3'b100;
        enterA   = 1'b1;
        #10;
        enterA   = 1'b0;

        // After 4th enter, DUT will later switch to code-breaker,
        // show active player and "L-3" for about 2 seconds
        #40;  // 2 seconds display window

        // 3) PLAYER B GUESSES THE CORRECT CODE (A C E F)
        // GUESS letter 0: A
        letterIn = 3'b001;
        enterB   = 1'b1;
        #10;
        enterB   = 1'b0;
        #10;

        // GUESS letter 1: C
        letterIn = 3'b010;
        enterB   = 1'b1;
        #10;
        enterB   = 1'b0;
        #10;

        // GUESS letter 2: E
        letterIn = 3'b011;
        enterB   = 1'b1;
        #10;
        enterB   = 1'b0;
        #10;

        // GUESS letter 3: F
        letterIn = 3'b100;
        enterB   = 1'b1;
        #10;
        enterB   = 1'b0;

        // LEDs now show correctness. Let them be visible 2 seconds
        #40;

        // According to proj description, code-breaker presses his enter
        // once more to continue after seeing result
        enterB = 1'b1;
        #10;
        enterB = 1'b0;

        // DUT should show updated score (B gets 1 point) for 2 seconds
        #40;

        // 4) ROLE SWAP: PLAYER B IS NOW CODE-MAKER
        //    B enters secret code; during this:
        //    - enterA must NOT work
        //    - "-" must NOT be accepted
        //    Secret code (round 2): C L A H

        // Wait 2 seconds for "P-b" etc.
        #40;

        // (a) "-" first → must be ignored
        letterIn = 3'b000; // "-"
        enterB   = 1'b1;
        #10;
        enterB   = 1'b0;

        #10;

        // (b) First letter: C (010)
        letterIn = 3'b010;
        enterB   = 1'b1;
        #10;
        enterB   = 1'b0;

        #10;

        // (c) While B is maker, A presses → must have no effect
        letterIn = 3'b110;  // will be L later
        enterA   = 1'b1;
        #10;
        enterA   = 1'b0;

        #10;

        // Now B really enters L (110)
        enterB = 1'b1;
        #10;
        enterB = 1'b0;

        #10;

        // (d) Third letter: A (001)
        letterIn = 3'b001;
        enterB   = 1'b1;
        #10;
        enterB   = 1'b0;

        #10;

        // (e) Fourth letter: H (101)
        letterIn = 3'b101;
        enterB   = 1'b1;
        #10;
        enterB   = 1'b0;

        // After 4th letter, DUT shows active player and "L-3" again.
        #40;

        // 5) PLAYER A FAILS TO GUESS THE CODE IN 3 TRIES (always wrong guesses)

        // GUESS #1 (wrong)
        // A guesses A A A A
        letterIn = 3'b001;
        enterA   = 1'b1; #10; enterA = 1'b0; #10;
        enterA   = 1'b1; #10; enterA = 1'b0; #10;
        enterA   = 1'b1; #10; enterA = 1'b0; #10;
        enterA   = 1'b1; #10; enterA = 1'b0;

        // Show LEDs for 2 seconds
        #40;

        // A presses enter again to start next guess
        enterA = 1'b1; #10; enterA = 1'b0;

        // GUESS #2 (wrong)
        // A guesses E E E E (011)
        #40;  // show L-2 for 2 seconds

        letterIn = 3'b011;
        enterA   = 1'b1; #10; enterA = 1'b0; #10;
        enterA   = 1'b1; #10; enterA = 1'b0; #10;
        enterA   = 1'b1; #10; enterA = 1'b0; #10;
        enterA   = 1'b1; #10; enterA = 1'b0;

        #40;  // show LEDs for 2 seconds
        enterA = 1'b1; #10; enterA = 1'b0; // next guess

        // GUESS #3 (wrong)
        // A guesses F F F F (100)
        #40;  // show L-1 for 2 seconds

        letterIn = 3'b100;
        enterA   = 1'b1; #10; enterA = 1'b0; #10;
        enterA   = 1'b1; #10; enterA = 1'b0; #10;
        enterA   = 1'b1; #10; enterA = 1'b0; #10;
        enterA   = 1'b1; #10; enterA = 1'b0;

        // LEDs show failure; then maker’s score is incremented,
        // DUT displays correct code and updated score for ~2 sec.
        #40;  // one final 2-second window to observe

        $stop; // end of simulation

    end

endmodule
