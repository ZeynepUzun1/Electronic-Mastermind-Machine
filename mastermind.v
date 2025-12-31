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

    // STATES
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

    reg [3:0] current_state, next_state;

    reg [2:0] secret_code0, secret_code1, secret_code2, secret_code3;
    reg [2:0] guess0, guess1, guess2, guess3;

    reg [1:0] scoreA, scoreB;
    reg [1:0] lives;
    reg [1:0] CNT;

    reg active_maker;

    reg start_timer;
    wire time_up;

    reg maker_enter;
    reg breaker_enter;

    wire [2:0] letter = letterIn;
    wire valid_letter = (letterIn != 3'b000);

    reg [1:0] match0, match1, match2, match3;
    reg all_correct;

    // TIMER
    timer T1 (
        .clk(clk),
        .rst(rst),
        .start(start_timer),
        .time_up(time_up)
    );

    // WHO CAN PRESS
    always @(*) begin
        if (active_maker == 1'b0) begin
            maker_enter   = enterA;
            breaker_enter = enterB;
        end
        else begin
            maker_enter   = enterB;
            breaker_enter = enterA;
        end
    end

    // COMPARISON
    always @(*) begin
        match0 = 0; match1 = 0; match2 = 0; match3 = 0;
        all_correct = 1;

        if (guess0 != secret_code0) all_correct = 0;
        if (guess1 != secret_code1) all_correct = 0;
        if (guess2 != secret_code2) all_correct = 0;
        if (guess3 != secret_code3) all_correct = 0;

        if (guess0 == secret_code0) match0 = 2'b11;
        if (guess1 == secret_code1) match1 = 2'b11;
        if (guess2 == secret_code2) match2 = 2'b11;
        if (guess3 == secret_code3) match3 = 2'b11;
    end

    // ============================
    // STATE REGISTER + DEBUG PRINT
    // ============================
    always @(posedge clk or negedge rst) begin
        if (~rst) begin
            current_state <= S0_INIT;

            $display("[%0t] -> RESET -> S0_INIT", $time);
            $display("    MAKER=%0d CNT=%0d LIVES=%0d  A=%0d  B=%0d",
                      active_maker, CNT, lives, scoreA, scoreB);

            scoreA <= 0; scoreB <= 0;
            lives <= 3;
            CNT <= 0;
            active_maker <= 0;

            secret_code0 <= 0; secret_code1 <= 0;
            secret_code2 <= 0; secret_code3 <= 0;
            guess0 <= 0; guess1 <= 0; guess2 <= 0; guess3 <= 0;
        end
        else begin
            current_state <= next_state;

            if (current_state !== next_state) begin
                case(next_state)
                    S0_INIT:           $display("[%0t] STATE -> S0_INIT", $time);
                    S1_ASSIGN_ROLE:    $display("[%0t] STATE -> S1_ASSIGN_ROLE", $time);
                    S2_SHOW_SCORE:     $display("[%0t] STATE -> S2_SHOW_SCORE", $time);
                    S3_SHOW_PLAYER:    $display("[%0t] STATE -> S3_SHOW_PLAYER", $time);
                    S4_ENTER_CODE:     $display("[%0t] STATE -> S4_ENTER_CODE", $time);
                    S5_STORE_SECRET:   $display("[%0t] STATE -> S5_STORE_SECRET", $time);
                    S6_DISPLAY_LIVES:  $display("[%0t] STATE -> S6_DISPLAY_LIVES", $time);
                    S7_STORE_GUESS:    $display("[%0t] STATE -> S7_STORE_GUESS", $time);
                    S8_GUESS_COMPLETE: $display("[%0t] STATE -> S8_GUESS_COMPLETE", $time);
                    S9_COMPARE:        $display("[%0t] STATE -> S9_COMPARE", $time);
                    S10_INC_BREAKER:   $display("[%0t] STATE -> S10_INC_BREAKER", $time);
                    S11_INC_MAKER:     $display("[%0t] STATE -> S11_INC_MAKER", $time);
                    S12_SHOW_CODE:     $display("[%0t] STATE -> S12_SHOW_CODE", $time);
                    S13_ROLE_SWAP:     $display("[%0t] STATE -> S13_ROLE_SWAP", $time);
                    S14_GAME_OVER:     $display("[%0t] STATE -> S14_GAME_OVER", $time);
                    default:           $display("[%0t] STATE -> UNKNOWN", $time);
                endcase

                $display("    MAKER=%0d CNT=%0d LIVES=%0d  A=%0d  B=%0d",
                          active_maker, CNT, lives, scoreA, scoreB);
            end

            case(current_state)

                S0_INIT: begin
                    scoreA <= 0; scoreB <= 0;
                    lives <= 3;
                    CNT <= 0;
                end

                S1_ASSIGN_ROLE: begin
                    if (enterA) active_maker <= 0;
                    else if (enterB) active_maker <= 1;
                end

                S3_SHOW_PLAYER: begin
                    lives <= 3;
                    CNT <= 0;
                end

                S5_STORE_SECRET: begin
                    if (maker_enter && valid_letter) begin
                        case(CNT)
                            0: secret_code0 <= letter;
                            1: secret_code1 <= letter;
                            2: secret_code2 <= letter;
                            3: secret_code3 <= letter;
                        endcase

                        if (CNT != 3)
                            CNT <= CNT + 1;
                    end
                end

                S6_DISPLAY_LIVES: begin
                    CNT <= 0;
                end

                S7_STORE_GUESS: begin
                    if (breaker_enter && valid_letter) begin
                        case(CNT)
                            0: guess0 <= letter;
                            1: guess1 <= letter;
                            2: guess2 <= letter;
                            3: guess3 <= letter;
                        endcase

                        if (CNT != 3)
                            CNT <= CNT + 1;
                    end
                end

                S9_COMPARE: begin
                    if (breaker_enter && (all_correct == 0)) begin
                        if (lives > 1)
                            lives <= lives - 1;
                    end
                end

                S10_INC_BREAKER: begin
                    if (active_maker == 0) scoreB <= scoreB + 1;
                    else scoreA <= scoreA + 1;
                end

                S11_INC_MAKER: begin
                    if (active_maker == 0) scoreA <= scoreA + 1;
                    else scoreB <= scoreB + 1;
                end

                S13_ROLE_SWAP: begin
                    active_maker <= ~active_maker;
                    lives <= 3;
                    CNT <= 0;
                end
            endcase
        end
    end


    // NEXT STATE + OUTPUT
    always @(*) begin
        next_state = current_state;
        start_timer = 0;

        LEDX = 8'h00;
        SSD3 = SEG_OFF; SSD2 = SEG_OFF; SSD1 = SEG_OFF; SSD0 = SEG_OFF;

        case(current_state)

            S0_INIT: begin
                if (enterA || enterB)
                    next_state = S1_ASSIGN_ROLE;
            end

            S1_ASSIGN_ROLE: begin
                if (enterA || enterB)
                    next_state = S2_SHOW_SCORE;
            end

            S2_SHOW_SCORE: begin
                start_timer = 1;
                if (time_up)
                    next_state = S3_SHOW_PLAYER;
            end

            S3_SHOW_PLAYER: begin
                start_timer = 1;
                if (time_up)
                    next_state = S4_ENTER_CODE;
            end

            S4_ENTER_CODE: begin
                if (maker_enter && valid_letter)
                    next_state = S5_STORE_SECRET;
            end

            S5_STORE_SECRET: begin
                if (maker_enter && valid_letter) begin
                    if (CNT == 3)
                        next_state = S6_DISPLAY_LIVES;
                    else
                        next_state = S4_ENTER_CODE;
                end
            end

            S6_DISPLAY_LIVES: begin
                start_timer = 1;
                if (time_up)
                    next_state = S7_STORE_GUESS;
            end

            S7_STORE_GUESS: begin
                if (breaker_enter && valid_letter) begin
                    if (CNT == 3)
                        next_state = S8_GUESS_COMPLETE;
                end
            end

            S8_GUESS_COMPLETE: begin
                next_state = S9_COMPARE;
            end

            S9_COMPARE: begin
                LEDX = {match3, match2, match1, match0};

                if (breaker_enter) begin
                    if (all_correct)
                        next_state = S10_INC_BREAKER;
                    else if (lives == 1)
                        next_state = S11_INC_MAKER;
                    else
                        next_state = S6_DISPLAY_LIVES;
                end
            end

            S10_INC_BREAKER: begin
                next_state = S13_ROLE_SWAP;
            end

            S11_INC_MAKER: begin
                next_state = S12_SHOW_CODE;
            end

            S12_SHOW_CODE: begin
                start_timer = 1;
                if (time_up)
                    next_state = S13_ROLE_SWAP;
            end

            S13_ROLE_SWAP: begin
                next_state = S2_SHOW_SCORE;
            end

            S14_GAME_OVER: begin
                LEDX = 8'hFF;
                if (enterA || enterB)
                    next_state = S0_INIT;
            end
        endcase
    end

endmodule



// =============================
// TIMER
// =============================
module timer (
    input clk,
    input rst,
    input start,
    output reg time_up
);

    reg state;
    reg [7:0] CNT;
    parameter [7:0] LIMIT = 8'd3;
    parameter IDLE  = 1'b0;
    parameter COUNT = 1'b1;

    always @(posedge clk or negedge rst) begin
        if (~rst) begin
            state <= IDLE;
            CNT <= 8'b00000000;
        end
        else begin
            case (state)
                IDLE: begin
                    CNT <= 8'b00000000;
                    if (start)
                        state <= COUNT;
                end

                COUNT: begin
                    if (CNT == LIMIT) begin
                        state <= IDLE;
                        CNT <= 8'b00000000;
                    end
                    else begin
                        CNT <= CNT + 1;
                    end
                end

                default: begin
                    state <= IDLE;
                    CNT <= 8'b00000000;
                end
            endcase
        end
    end

    always @(*) begin
        if ((state == COUNT) && (CNT == LIMIT))
            time_up = 1'b1;
        else
            time_up = 1'b0;
    end

endmodule
