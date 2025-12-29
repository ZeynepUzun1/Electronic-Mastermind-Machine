module mastermind(
    input clk,
    input rst,

    input enterA,
    input enterB,
    input [2:0] letterIn,

    output reg [7:0] LEDX,
    output reg [6:0] SSD3,
    output reg [6:0] SSD2,
    output reg [6:0] SSD1,
    output reg [6:0] SSD0
    );

    // State Encodings
    parameter S0_INIT           = 4'd0;
    parameter S1_ASSIGN_ROLE    = 4'd1;
    parameter S2_SHOW_SCORE     = 4'd2;
    parameter S3_SHOW_PLAYER    = 4'd3;
    parameter S4_ENTER_CODE     = 4'd4;
    parameter S5_STORE_SECRET   = 4'd5;
    parameter S6_DISPLAY_LIVES  = 4'd6;
    parameter S7_STORE_GUESS    = 4'd7;
    parameter S8_GUESS_COMPLETE = 4'd8;
    parameter S9_COMPARE        = 4'd9;
    parameter S10_INC_BREAKER   = 4'd10;
    parameter S11_INC_MAKER     = 4'd11;
    parameter S12_SHOW_CODE     = 4'd12; 
    parameter S13_ROLE_SWAP     = 4'd13;
    parameter S14_GAME_OVER     = 4'd14;

    parameter [6:0] SEG_OFF = 7'b1111111;

    reg [3:0] current_state;
    reg [3:0] next_state;

    // Data Storage
    reg [2:0] secret_code [3:0];
    reg [2:0] guess [3:0];
    reg [1:0] scoreA;
    reg [1:0] scoreB;
    reg [1:0] lives;

    reg active_maker; // 0=A maker, 1=B maker
    reg [1:0] CNT;    // 0..3 for letter index

    // Timer Signals
    reg start_timer;
    wire time_up;

    // Logic Helpers
    reg maker_enter;
    reg breaker_enter;
    wire [2:0] letter = letterIn;
    wire valid_letter = (letterIn != 3'b000);

    // Comparison Logic Variables
    reg [1:0] match_status [3:0]; // 00=none, 01=place wrong, 11=correct
    reg all_correct;
    reg [2:0] secret_temp [3:0];
    reg [2:0] guess_temp [3:0];
    reg secret_used [3:0];
    reg guess_used [3:0];
    integer i, j;

    // Timer Instance
    timer #(.LIMIT(8'd3)) T1 (.clk(clk), .rst(rst), .start(start_timer), .time_up(time_up));


    // 1. COMBINATIONAL: Comparison Logic (Mastermind Algorithm)
    always @(*) begin
        // Defaults
        all_correct = 1'b1;
        
        for (i = 0; i < 4; i = i + 1) begin
            match_status[i] = 2'b00;
            secret_used[i]  = 1'b0;
            guess_used[i]   = 1'b0;
        end
        
        // Pass 1: Exact Matches 
        for (i = 0; i < 4; i = i + 1) begin
            if (guess[i] == secret_code[i]) begin
                match_status[i] = 2'b11; 
                secret_used[i]  = 1'b1;
                guess_used[i]   = 1'b1;
            end else begin
                all_correct = 1'b0; // If any mismatch, not all correct
            end
        end
        
        // Pass 2: Wrong Position 
        for (i = 0; i < 4; i = i + 1) begin
            if (!guess_used[i]) begin // Skip if already matched
                for (j = 0; j < 4; j = j + 1) begin
                    if (!secret_used[j] && (guess[i] == secret_code[j])) begin
                        match_status[i] = 2'b01; 
                        secret_used[j]  = 1'b1; // Mark secret as used
                        j = 4; // Break inner loop
                    end
                end
            end
        end
    end


    // 2. SEQUENTIAL: State Machine & Register Updates
    always @ (posedge clk or negedge rst)
    begin
        if (!rst) begin
            current_state <= S0_INIT;
            scoreA <= 0; scoreB <= 0;
            lives <= 3;  CNT <= 0;
            active_maker <= 0;
            for (i=0; i<4; i=i+1) begin secret_code[i]<=0; guess[i]<=0; end
        end
        else begin
            current_state <= next_state;

            case (current_state)
                S0_INIT: begin
                    scoreA <= 0; scoreB <= 0;
                    lives <= 3; CNT <= 0;
                    for (i=0; i<4; i=i+1) begin secret_code[i]<=0; guess[i]<=0; end
                end

                S1_ASSIGN_ROLE: begin
                    if (enterA)      active_maker <= 0;
                    else if (enterB) active_maker <= 1;
                end

                S3_SHOW_PLAYER: begin
                    lives <= 3;
                    CNT   <= 0;
                end

                S5_STORE_SECRET: begin
                    if (maker_enter && valid_letter) begin
                        secret_code[CNT] <= letter;
                        if (CNT != 3) CNT <= CNT + 1;
                    end
                end

                S6_DISPLAY_LIVES: begin
                    CNT <= 0;
                end

                S7_STORE_GUESS: begin
                    if (breaker_enter && valid_letter) begin
                        guess[CNT] <= letter;
                        if (CNT != 3) CNT <= CNT + 1;
                    end
                end

                S9_COMPARE: begin
                    // If breaker acknowledges result and it was wrong
                    if (breaker_enter && !all_correct) begin
                         if (lives > 1) lives <= lives - 1;
                    end
                end

                S10_INC_BREAKER: begin
                    if (active_maker == 0) scoreB <= scoreB + 1;
                    else                   scoreA <= scoreA + 1;
                end

                S11_INC_MAKER: begin
                    if (active_maker == 0) scoreA <= scoreA + 1;
                    else                   scoreB <= scoreB + 1;
                end

                S13_ROLE_SWAP: begin
                    active_maker <= ~active_maker;
                    lives <= 3;
                    CNT <= 0;
                    for (i=0; i<4; i=i+1) begin secret_code[i]<=0; guess[i]<=0; end
                end

            endcase
        end
    end


    // 3. COMBINATIONAL: Next State Logic
    always @(*) begin
        if (active_maker == 0) begin
            maker_enter = enterA; breaker_enter = enterB;
        end else begin
            maker_enter = enterB; breaker_enter = enterA;
        end
    end

    // Next State Logic
    always @(*) begin
        next_state  = current_state;
        start_timer = 0;
        LEDX = 8'h00;
        
        SSD3=SEG_OFF; SSD2=SEG_OFF; SSD1=SEG_OFF; SSD0=SEG_OFF;

        case (current_state)
            S0_INIT: 
                if (enterA || enterB) next_state = S1_ASSIGN_ROLE;

            S1_ASSIGN_ROLE: 
                if (enterA || enterB) next_state = S2_SHOW_SCORE;
            
            S2_SHOW_SCORE: begin
                start_timer = 1;
                if (time_up) begin
                    if (scoreA == 2 || scoreB == 2) next_state = S14_GAME_OVER;
                    else next_state = S3_SHOW_PLAYER; 
                end
            end

            S3_SHOW_PLAYER: begin
                start_timer = 1;
                if (time_up) next_state = S4_ENTER_CODE;
            end

            S4_ENTER_CODE: 
                if (maker_enter && valid_letter) next_state = S5_STORE_SECRET;

            S5_STORE_SECRET: begin
                if (maker_enter && valid_letter) begin
                    if (CNT == 3) next_state = S6_DISPLAY_LIVES;
                    else          next_state = S4_ENTER_CODE;
                end
            end

            S6_DISPLAY_LIVES: begin
                start_timer = 1;
                if (time_up) next_state = S7_STORE_GUESS;
            end

            S7_STORE_GUESS: begin
                if (breaker_enter && valid_letter) begin
                    if (CNT == 3) next_state = S8_GUESS_COMPLETE;
                    else          next_state = S7_STORE_GUESS;
                end
            end

            S8_GUESS_COMPLETE: 
                next_state = S9_COMPARE;

            S9_COMPARE: begin
                // Display Results on LEDs
                LEDX = {match_status[3], match_status[2], match_status[1], match_status[0]};

                // Wait for player to see LEDs and press button
                if (breaker_enter) begin
                    if (all_correct) begin
                        next_state = S10_INC_BREAKER; // Won round
                    end else if (lives == 1) begin
                        next_state = S11_INC_MAKER;   // Lost round (last life used)
                    end else begin
                        next_state = S6_DISPLAY_LIVES; // Try again
                    end
                end
            end

            S10_INC_BREAKER: 
                next_state = S13_ROLE_SWAP; // Round done, swap roles

            S11_INC_MAKER:
                next_state = S12_SHOW_CODE; // Maker won, show code first

            S12_SHOW_CODE: begin
                start_timer = 1;
                // Show secret code on LEDs/SSD here 
                if (time_up) next_state = S13_ROLE_SWAP;
            end

            S13_ROLE_SWAP:
                next_state = S2_SHOW_SCORE; // Go back to score display

            S14_GAME_OVER: begin
                LEDX = 8'hFF; // Blink/Flash all
                if (enterA || enterB) next_state = S0_INIT;
            end

            default: next_state = S0_INIT;
        endcase
    end

endmodule


// Timer Module
module timer #(
    parameter [7:0] LIMIT = 8'd3
)(
    input clk,
    input rst,
    input start,
    output reg time_up
);

    reg state;
    reg [7:0] CNT;

    parameter IDLE  = 1'b0;
    parameter COUNT = 1'b1;

    always @ (posedge clk or negedge rst)
    begin
        if (!rst)
        begin
            state <= IDLE;
            CNT   <= 0;
        end
        else
        begin
            case (state)
                IDLE:
                begin
                    CNT <= 0;
                    if (start)
                        state <= COUNT;
                end

                COUNT:
                begin
                    if (CNT == LIMIT) begin
                        state <= IDLE;
                        CNT   <= 0;
                    end
                    else begin
                        CNT <= CNT + 1;
                    end
                end

                default:
                begin
                    state <= IDLE;
                    CNT   <= 0;
                end
            endcase
        end
    end

    always @ (*)
    begin
        if (state == COUNT && CNT == LIMIT)
            time_up = 1'b1;
        else
            time_up = 1'b0;
    end

endmodule
