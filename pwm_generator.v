module pwm_generator(
    input clk_3125KHz,
    input [3:0] duty_cycle,
    output reg pwm_signal,
    output reg clk_195KHz
);

initial begin 
	clk_195KHz=0; pwm_signal =1;
end 


// declaring registers
reg [2:0] counter = 0; // counts 0 to 7


// sensitivity list -> trigger at positive edge of 50MHz clock
always @ (posedge clk_3125KHz) begin
    if (!counter) clk_195KHz = ~clk_195KHz; // toggles clock signal
    counter = counter + 1'b1; // increment counter // after 7 it resets to 0
end



// Counter (consider adding reset if needed)
reg [3:0] store = 0;  // Initial value for simulation


	 
always @(posedge clk_3125KHz) begin
    if(store == 15) begin
        store <= 0;
    end 
	 else begin
        store <= store + 1;
    end
	 
	 if(store < duty_cycle) begin
		pwm_signal <= 1;
	 end
	 
	 else begin
        pwm_signal <= 0;
    end
end

	 

endmodule
