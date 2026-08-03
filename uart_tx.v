// MazeSolver Bot: Task 2B - UART Transmitter
/*
Instructions
-------------------
Students are not allowed to make any changes in the Module declaration.

This file is used to generate UART Tx data packet to transmit the messages based on the input data.

Recommended Quartus Version : 20.1
The submitted project file must be 20.1 compatible as the evaluation will be done on Quartus Prime Lite 20.1.

Warning: The error due to compatibility will not be entertained.
-------------------
*/

/*
Module UART Transmitter

Input:  clk_3125 - 3125 KHz clock
        parity_type - even(0)/odd(1) parity type
        tx_start - signal to start the communication.
        data    - 8-bit data line to transmit

Output: tx      - UART Transmission Line
        tx_done - message transmitted flag


        Baudrate : 115200 bps
*/

// module declaration
module uart_tx(
    input clk_3125,
    input parity_type, tx_start,
    input [7:0] data,
    output reg tx, tx_done,
	 output reg [2:0] tx_state
);

initial begin
    tx = 1'b1;
    tx_done = 1'b0;
end

//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE//////////////////

    localparam TX_IDLE = 0;
    localparam TX_START = 1;
    localparam TX_WRITE = 2;
	 localparam TX_PARITY = 3;
    localparam TX_STOP = 4;
    
	 
    reg [4:0] tx_counter;
    reg [2:0] bit_count;

    // removed tx_pin; drive tx directly

    // initialize internal state to avoid Xs in simulation
    initial begin
        tx_state   = TX_IDLE;
        tx_counter = 4'd0;
        bit_count  = 3'd0;
    end

	 
    always @(posedge clk_3125) begin
        case(tx_state)
            TX_IDLE : begin
				    tx_done <= 1'b0;
                if(tx_start) begin
                    tx_state <= TX_START;
                    tx_counter <= 0;
						  tx <= 1'b0;
                end
                else begin
                    tx <= 1'b1;
                end
            end

            TX_START : begin
                if(tx_counter == 5'd26) begin
                    tx_state <= TX_WRITE;
                    bit_count <= 0;
                    tx_counter <= 0;
						  tx <= data[3'd7- bit_count];
                end
                else tx_counter <= tx_counter + 1;
            end

            TX_WRITE : begin
                
                if(tx_counter == 5'd26) begin
                    tx_counter <= 0;
                    if(bit_count == 3'd7) begin
                        bit_count <= 0;
                        tx_state <= TX_PARITY;
								tx <= ( (^data) ^ parity_type );
                    end
                    else begin
                        bit_count <= bit_count + 1;
                        tx_state <= TX_WRITE;
								tx <= data[3'd7- (bit_count + 1)];
								
                    end
                end
                else tx_counter <= tx_counter + 1;
            end

            TX_PARITY : begin
                if(tx_counter == 5'd26) begin
                    tx_counter <= 0;
                    tx_state <= TX_STOP;
						  tx <= 1'b1;
                end
                else tx_counter <= tx_counter + 1;
            end
				
            TX_STOP : begin
                if(tx_counter == 5'd25) begin
                    tx_counter <= 0;
                    tx_state <= TX_IDLE;
                    tx_done <= 1'b1; // indicate end of frame
                end
                else tx_counter <= tx_counter + 1;
            end

        endcase
    end 

 //////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE//////////////////
endmodule
