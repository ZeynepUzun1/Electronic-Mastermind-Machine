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
    wire [1:0] debug_scoreB = dut.scoreB;
    wire [1:0] debug_CNT    = dut.CNT;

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
        $monitor("Time=%0t | State=%d | CNT=%d | EnterA=%b | EnterB=%b | Letter=%b | ScoreB=%d", 
                 $time, debug_state, debug_CNT, enterA, enterB, letterIn, debug_scoreB);
    end

    // TASK: LONG PRESS (2 Cycles) - For S0 and S4
    task press_long_A;
        begin
            @(posedge clk); 
            enterA = 1;
            @(posedge clk); 
            @(posedge clk); 
            enterA = 0;
            @(posedge clk); 
        end
    endtask

    // TASK: SHORT PRESS (1 Cycle) - For S7 and S9
    task press_short_B;
        begin
            @(posedge clk);
            enterB = 1;
            @(posedge clk); 
            enterB = 0;
            @(posedge clk);
        end
    endtask

    // ----------------------------------------------------------------
    // MAIN TEST
    // ----------------------------------------------------------------
    initial begin
        $dumpfile("tb_mastermind.vcd");
        $dumpvars(0, tb_mastermind);

        $display("=== SIMULATION START ===");

        // Init
        clk = 0; rst = 1; enterA = 0; enterB = 0; letterIn = 0;
        
        // Reset
        repeat(5) @(posedge clk);
        rst = 0;
        $display("--- Reset Released ---");

        // --------------------------------------------------------
        // REQ 1: Player A starts the game 
        // --------------------------------------------------------
        wait(debug_state == 0);
        $display("--- Testing: Player A Starts Game ---");
        press_long_A(); 

        // Wait for Timers (S2->S3->S4)
        wait(debug_state == 4);
        $display("--- Reached S4 (Maker Turn) ---");

        // --------------------------------------------------------
        // REQ 2: enter B button should not work 
        // REQ 3: "-" (000) is not accepted as a letter 
        // --------------------------------------------------------
        $display("--- Testing Constraints: Invalid Button (B) & Invalid Letter (000) ---");
        
        // Test 1: Press Wrong Button (B)
        // We expect state to stay 4 and CNT to stay 0
        letterIn = 3'b001; // Valid letter
        enterB = 1;        // Wrong button
        repeat(2) @(posedge clk);
        enterB = 0;
        @(posedge clk);
        
        if (debug_state == 4 && debug_CNT == 0) $display("PASS: Enter B ignored.");
        else $display("FAIL: Enter B affected state!");

        // Test 2: Input 000
        letterIn = 3'b000; // Invalid letter
        enterA = 1;        // Correct button
        repeat(2) @(posedge clk);
        enterA = 0;
        @(posedge clk);

        if (debug_state == 4 && debug_CNT == 0) $display("PASS: 000 input ignored.");
        else $display("FAIL: 000 input accepted!");


        // --------------------------------------------------------
        // REQ 4: Player A enters the code [cite: 91]
        // --------------------------------------------------------
        $display("--- Player A Entering Secret Code (1, 2, 3, 4) ---");
        
        letterIn = 3'b001; press_long_A();
        letterIn = 3'b010; press_long_A();
        letterIn = 3'b011; press_long_A();
        letterIn = 3'b100; press_long_A();

        // Wait for Guess State (S7)
        wait(debug_state == 7);
        $display("--- Reached S7 (Breaker Turn) ---");


        // --------------------------------------------------------
        // REQ 5: enter A button should not work 
        // REQ 6: "-" (000) is not accepted [cite: 97]
        // --------------------------------------------------------
        $display("--- Testing Constraints: Invalid Button (A) & Invalid Letter (000) ---");

        // Test 1: Press Wrong Button (A)
        letterIn = 3'b001; 
        enterA = 1; 
        repeat(2) @(posedge clk);
        enterA = 0;
        @(posedge clk);
        
        if (debug_state == 7 && debug_CNT == 0) $display("PASS: Enter A ignored.");
        else $display("FAIL: Enter A affected state!");

        // Test 2: Input 000
        letterIn = 3'b000;
        enterB = 1; 
        repeat(2) @(posedge clk);
        enterB = 0;
        @(posedge clk);

        if (debug_state == 7 && debug_CNT == 0) $display("PASS: 000 input ignored.");
        else $display("FAIL: 000 input accepted!");


        // --------------------------------------------------------
        // REQ 7: Player B guess the correct code 
        // --------------------------------------------------------
        $display("--- Player B Entering CORRECT Guess (1, 2, 3, 4) ---");
        
        letterIn = 3'b001; press_short_B();
        letterIn = 3'b010; press_short_B();
        letterIn = 3'b011; press_short_B();
        letterIn = 3'b100; press_short_B();

        // --------------------------------------------------------
        // CHECK RESULT
        // --------------------------------------------------------
        wait(debug_state == 9);
        $display("--- Compare State Reached (S9). Checking Score... ---");
        
        repeat(10) @(posedge clk);
        
        // Confirm Result
        press_short_B(); // Acknowledge visual result
        
        repeat(5) @(posedge clk);
        
        // Validating Score Update
        if (debug_scoreB == 1) $display("FINAL RESULT: SUCCESS (ScoreB is 1) - Requirements Met");
        else $display("FINAL RESULT: FAILURE (ScoreB is %d)", debug_scoreB);
        
        $finish;
    end

endmodule
