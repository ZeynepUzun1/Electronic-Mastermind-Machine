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
    
    // Debug Signals
    wire [3:0] debug_state = dut.current_state;
    wire [1:0] debug_lives = dut.lives;
    wire [1:0] debug_scoreA = dut.scoreA;
    wire [1:0] debug_scoreB = dut.scoreB;
    wire [1:0] debug_CNT = dut.CNT;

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

    // Clock (Period = 10 units)
    always #5 clk = ~clk;

    // Monitor
    initial begin
        $monitor("Time=%0t | State=%d | CNT=%d | A=%b | B=%b | Let=%b | ScA=%d | ScB=%d | Lives=%d", 
                 $time, debug_state, debug_CNT, enterA, enterB, letterIn, debug_scoreA, debug_scoreB, debug_lives);
    end

    // ----------------------------------------------------------------
    // MAIN TEST SEQUENCE
    // ----------------------------------------------------------------
    initial begin
        $dumpfile("tb_mastermind.vcd");
        $dumpvars(0, tb_mastermind);

        $display("=== SIMULATION START ===");

        // Init
        clk = 0;
        rst = 0;        // assert reset
        enterA = 0;
        enterB = 0;
        letterIn = 0;

        // keep reset active a few cycles
        repeat(5) @(posedge clk);

        // RELEASE reset
        rst = 1;
        $display("--- Reset Released ---");


        // ============================================================
        // ROUND 1: A is Maker, B Guesses CORRECTLY
        // ============================================================
        
        // 1. Start Game (A Starts)
        wait(debug_state == 0);
        $display("\n--- [ROUND 1] Player A Starts Game ---");

        // press_long_A();
        @(posedge clk); enterA = 1;
        @(posedge clk);
        @(posedge clk);
        enterA = 0;
        @(posedge clk);

        // 2. Wait for Maker Turn (S4)
        wait(debug_state == 4);
        
        // 3. A Enters Secret Code (1, 2, 3, 4)
        $display("--- [ROUND 1] Maker (A) Enters Secret: 1-2-3-4 ---");

        letterIn = 3'b001;
        @(posedge clk); enterA = 1; @(posedge clk); @(posedge clk); enterA = 0; @(posedge clk);

        letterIn = 3'b010;
        @(posedge clk); enterA = 1; @(posedge clk); @(posedge clk); enterA = 0; @(posedge clk);

        letterIn = 3'b011;
        @(posedge clk); enterA = 1; @(posedge clk); @(posedge clk); enterA = 0; @(posedge clk);

        letterIn = 3'b100;
        @(posedge clk); enterA = 1; @(posedge clk); @(posedge clk); enterA = 0; @(posedge clk);

        // 4. Wait for Breaker Turn (S7)
        wait(debug_state == 7);
        
        // 5. B Enters Correct Guess (1, 2, 3, 4)
        $display("--- [ROUND 1] Breaker (B) Enters Correct Guess ---");

        letterIn = 3'b001;
        @(posedge clk); enterB = 1; @(posedge clk); enterB = 0; @(posedge clk);

        letterIn = 3'b010;
        @(posedge clk); enterB = 1; @(posedge clk); enterB = 0; @(posedge clk);

        letterIn = 3'b011;
        @(posedge clk); enterB = 1; @(posedge clk); enterB = 0; @(posedge clk);

        letterIn = 3'b100;
        @(posedge clk); enterB = 1; @(posedge clk); enterB = 0; @(posedge clk);

        // 6. Confirm Result in S9
        wait(debug_state == 9);
        repeat(5) @(posedge clk);

        // press_short_B();
        @(posedge clk); enterB = 1;
        @(posedge clk); enterB = 0;
        @(posedge clk);
        
        // Wait for Score Update (S10 -> S13 -> S2)
        wait(debug_state == 2);
        $display("--- [ROUND 1 COMPLETE] ScoreB: %d (Expected: 1) ---", debug_scoreB);


        // ============================================================
        // ROUND 2: B is Maker, A Fails (WRONG GUESSES)
        // ============================================================
        $display("\n--- [ROUND 2] Roles Swapped. Maker is now B. ---");
        
        wait(debug_state == 4);
        $display("--- [ROUND 2] Maker (B) Enters Secret: 1-1-1-1 ---");
        
        // B enters secret code (Using Long Press B)
        letterIn = 3'b001;
        @(posedge clk); enterB = 1; @(posedge clk); @(posedge clk); enterB = 0; @(posedge clk);

        letterIn = 3'b001;
        @(posedge clk); enterB = 1; @(posedge clk); @(posedge clk); enterB = 0; @(posedge clk);

        letterIn = 3'b001;
        @(posedge clk); enterB = 1; @(posedge clk); @(posedge clk); enterB = 0; @(posedge clk);

        letterIn = 3'b001;
        @(posedge clk); enterB = 1; @(posedge clk); @(posedge clk); enterB = 0; @(posedge clk);

        wait(debug_state == 7);
        $display("--- [ROUND 2] Breaker (A) Starts Guessing (Goal: FAIL) ---");

        repeat(3) begin

            wait(debug_state == 7);
            $display("--- [ROUND 2] A Enters Wrong Guess (2-2-2-2) | Lives: %d ---", debug_lives);
            
            letterIn = 3'b010;
            @(posedge clk); enterA = 1; @(posedge clk); enterA = 0; @(posedge clk);

            letterIn = 3'b010;
            @(posedge clk); enterA = 1; @(posedge clk); enterA = 0; @(posedge clk);

            letterIn = 3'b010;
            @(posedge clk); enterA = 1; @(posedge clk); enterA = 0; @(posedge clk);

            letterIn = 3'b010;
            @(posedge clk); enterA = 1; @(posedge clk); enterA = 0; @(posedge clk);
            
            wait(debug_state == 9);
            repeat(5) @(posedge clk);
            
            // press_short_A();
            @(posedge clk); enterA = 1;
            @(posedge clk); enterA = 0;
            @(posedge clk);

            repeat(5) @(posedge clk);
        end

        wait(debug_state == 12); 
        $display("--- [ROUND 2] Lives Depleted. Showing Correct Code (S12) ---");
        
        wait(debug_state == 2);
        $display("--- [ROUND 2 COMPLETE] checking scores... ---");

        if (debug_scoreB == 2) 
            $display("FINAL RESULT: SUCCESS - Player B has 2 points (1 win + 1 defense).");
        else 
            $display("FINAL RESULT: CHECK SCORES - ScoreB=%d (Expected 2), ScoreA=%d", debug_scoreB, debug_scoreA);

        wait(debug_state == 14);
        $display("--- GAME OVER STATE REACHED (S14) ---");

        $finish;
    end

endmodule
