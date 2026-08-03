/*
Module HC_SR04 Ultrasonic Sensor

This module will detect objects present in front of the range, and give the distance in mm.

Input:  clk_50M - 50 MHz clock
        reset   - reset input signal (Use negative reset)
        echo_rx - receive echo from the sensor

Output: trig    - trigger sensor for the sensor
        op     -  output signal to indicate object is present.
        distance_out - distance in mm, if object is present.
*/

// module Declaration
module t1b_ultrasonic(
    input clk_50M, reset, echo_rx,
    output reg trig,
    output op,
    output wire [15:0] distance_out
);

initial begin
    trig = 0;
end
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////

// FSM States
localparam IDLE          = 3'd0,
           TRIG_PULSE    = 3'd1,
           WAIT_FOR_ECHO = 3'd2,
           MEASURE_ECHO  = 3'd3,
           CALC_DISTANCE = 3'd4,
           WAIT_NEXT     = 3'd5;

reg [2:0] state;
reg [31:0] counter;
reg [31:0] clk_counter;
reg [31:0] echo_time;
// internal registers
reg op_reg;
reg [15:0] distance_reg;

// continuous assignments to wire outputs
assign op = op_reg;
assign distance_out = distance_reg;

// Speed of sound = 340 m/s = 0.340 mm/µs
// Distance = (time_echo / 2) * 0.340 mm
// time_echo (in µs) = echo_time / 50 (since 1µs = 50 clock ticks)
// distance = (echo_time / 50) * 0.340 / 2 = echo_time * 0.00340
// approx distance_out = echo_time * 340 / 100000
// We’ll use integer math for simplicity

initial begin
	 state <= IDLE;
	  trig <= 0;
	  op_reg <= 0;
	  counter <= 0;
	  echo_time <= 0;
	  distance_reg <= 0;
	  clk_counter <= 0;
end



always @(posedge clk_50M or negedge reset) begin
	
    if(!reset) begin
        state <= IDLE;
        trig <= 0;
        op_reg <= 0;
        counter <= 0;
        echo_time <= 0;
        distance_reg <= 0;
    end
    else begin
			clk_counter <= clk_counter + 1;	
        case(state)
				
            // Wait 1µs before triggering
            IDLE: begin
                trig <= 0;
                op_reg <= 0;
                counter <= counter + 1;
                if(counter >= 50) begin // 1 µs delay
                    counter <= 0;
                    state <= TRIG_PULSE;
                end
            end

            // Send 10µs trigger pulse
            TRIG_PULSE: begin
                trig <= 1;
                counter <= counter + 1;
                if(counter >= 500) begin // 10 µs
                    trig <= 0;
                    counter <= 0;
						  echo_time <= 0;
                    state <= MEASURE_ECHO;
                end
            end

            // Measure how long echo stays HIGH
            MEASURE_ECHO: begin
                if(echo_rx == 1) begin
                    echo_time <= echo_time + 1;
                end
                else begin
                    distance_reg <= (((echo_time) * 340) / 100000) ; 
							if(distance_reg <= 70)begin
								op_reg <= 1;
							end
					
                
                counter <= 0;
                state <= WAIT_NEXT;
                end
            end


            // Wait 12 ms before next trigger
            WAIT_NEXT: begin
                
                if(clk_counter >= 600553) begin // 12 ms
                    clk_counter <= 0;
                    state <= IDLE;
                end
            end

        endcase
    end
end



//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule
