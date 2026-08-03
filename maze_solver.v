// Task 2C - MazeSolver Bot

module t2c_maze_solver (
    input clk,
    input rst_n,
    input left, mid, right, // 0 - no wall, 1 - wall
    output reg [2:0] move

);

/*

| cmd | move  | meaning   |
|-----|-------|-----------|
| 000 | 0     | STOP      |
| 001 | 1     | FORWARD   |
| 010 | 2     | LEFT      |
| 011 | 3     | RIGHT     | 
| 100 | 4     | U_TURN    |

START POS   : 4,0
EXIT POS    : 4,8
DEADENDS    : 9

*/
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////

    localparam STOP = 0;
    localparam FORWARD = 1;
    localparam LEFT = 2;
    localparam RIGHT = 3;
    localparam U_TURN = 4;

    reg [2:0] state;

    initial begin
        state = STOP;
    end

    always @(*) begin
        move = state;
    end

    always @(posedge clk) begin
        if(~rst_n) begin
            state <= STOP;
        end
        else begin
            if({left, mid, right} == 3'b111) begin
                state <= U_TURN;
                end
            else begin 
                if(~left) begin
                    state <= LEFT;
                end
                else if(~mid) begin
                    state <= FORWARD;
                end
                else if(~right) begin
                    state <= RIGHT;
                end
            end

        end
    end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule
