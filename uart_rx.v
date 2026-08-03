module uart_rx(
    input clk_3125,
    input rx,
    output reg [7:0] rx_msg,
    output reg rx_parity,
    output reg rx_complete,
	 output reg [2:0] state
    );

initial begin
    rx_msg = 8'b0;
    rx_parity = 1'b0;
    rx_complete = 1'b0;
end
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE//////////////////

	 localparam BUFFER = 0;
    localparam RX_IDLE = 1;
    localparam RX_START = 2;
    localparam RX_READ_WAIT = 3;
    localparam RX_READ = 4;
    localparam RX_PARITY = 5;
    localparam RX_STOP =6;
	 localparam END_BUFFER=7;
	 
    reg [2:0] bit_count;
    reg [4:0] rx_counter;
    reg [7:0] data_in;
    reg parity_in;

    initial begin
        state = BUFFER;
        bit_count = 0;
        rx_counter = 0;
        data_in = 0;
        parity_in = 0;
    end

    always @(posedge clk_3125) begin
        case(state)
				BUFFER : begin
						state <= RX_IDLE;
					end
		  
            RX_IDLE : begin
				rx_complete <= 0;
                if(rx == 0) begin
                    data_in <= 0;
                    bit_count <= 0;
                    rx_counter <= 0;
                    state <= RX_START;
                end
            end

            RX_START : begin
                    state <= RX_READ_WAIT;
            end

            RX_READ_WAIT : begin
                if(rx_counter == 5'd26) begin
                    state <= RX_READ;
                    rx_counter <= 0;
                end
                else rx_counter <= rx_counter + 1;
            end

            RX_READ : begin
                data_in <= {data_in[6:0], rx};
                bit_count <= bit_count + 1;
                if(bit_count == 3'd7) state <= RX_PARITY;
                else state <= RX_READ_WAIT;
            end

            RX_PARITY : begin
                if(rx_counter == 5'd26) begin
                    parity_in <= rx;
                    state <= RX_STOP;
                    rx_counter <= 0;
                end
                else rx_counter <= rx_counter + 1;
            end

            RX_STOP : begin
                if(rx_counter == 5'd26) begin
                    state <= END_BUFFER;
						  rx_counter <=0;
                end
                else rx_counter <= rx_counter + 1;
            end
				
				END_BUFFER : begin
					if(rx_counter == 5'd16) begin
						rx_msg <= data_in;
                  rx_parity <= parity_in;
						state <= RX_IDLE;
						rx_complete <= 1;
					end
					else rx_counter <= rx_counter + 1;
				end
				
        endcase
    end 

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE//////////////////

endmodule
