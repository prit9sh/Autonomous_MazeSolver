module t2a_dht(
    input clk_50M,
    input reset,
    inout sensor,
    output reg [7:0] T_integral,
    output reg [7:0] RH_integral,
    output reg [7:0] T_decimal,
    output reg [7:0] RH_decimal,
    output reg [7:0] Checksum,
    output reg data_valid
);

    initial begin
        T_integral = 0;
        RH_integral = 0;
        T_decimal = 0;
        RH_decimal = 0;
        Checksum = 0;
        data_valid = 0;
    end
//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////

    reg [3:0] state;
    reg [19:0] delay_reg;

    localparam IDLE = 0;
    localparam INITIATE_COMMS = 1;
    localparam DRIVE_HIGH = 2;
    localparam SENSOR_WAIT = 3;
    localparam DATA_WAIT_LOW = 4;
    localparam DATA_WAIT_HIGH = 5;
    localparam DATA_COMPUTE = 6;

    reg drive_enable;
    wire sensor_in;
    reg sensor_out;
    reg [5:0] bit_count;
    reg [39:0] data_in;

    initial begin
        state = 0;
        drive_enable = 0;
        sensor_out = 0;
        bit_count = 0;
        data_in = 0;
    end

    assign sensor_in = sensor;
    assign sensor = (drive_enable == 1) ? sensor_out : 1'bz;

    always @(posedge clk_50M) begin
        if(~reset) begin
            state <= IDLE;
            delay_reg <= 0;
            T_integral <= 0;
            RH_integral <= 0;
            T_decimal <= 0;
            RH_decimal <= 0;
            Checksum <= 0;
            data_valid <= 0;
        end

        else begin
            case(state)
                IDLE : begin
                    data_valid <= 0;
                    if(delay_reg == 20'd5) begin 
                        state <= INITIATE_COMMS;
                        drive_enable <= 1;
                        sensor_out <= 0;
                    end
                    else delay_reg <= delay_reg + 1;
                end

                INITIATE_COMMS : begin
                    if(delay_reg == 20'd900004) begin
                        state <= DRIVE_HIGH;
                        sensor_out <= 1;
                        delay_reg <= 0;
                    end
                    else delay_reg <= delay_reg + 1;
                end

                DRIVE_HIGH : begin
                    if(delay_reg == 20'd1999) begin
                        state <= SENSOR_WAIT;
                        drive_enable <= 0;
                        delay_reg <= 0;
                    end
                    else delay_reg <= delay_reg + 1;
                end

                SENSOR_WAIT : begin
                    if(delay_reg == 20'd7999) begin
                        state <= DATA_WAIT_LOW;
                        delay_reg <= 0;
                    end
                    else delay_reg <= delay_reg + 1;
                end

                DATA_WAIT_LOW : begin
                    if(delay_reg == 20'd2499) begin
                        state <= DATA_WAIT_HIGH;
                        delay_reg <= 0;
                    end
                    else delay_reg <= delay_reg + 1;
                end

                DATA_WAIT_HIGH : begin
                    if(sensor_in == 1'b0 || sensor_in === 1'bz) begin
                        if(delay_reg == 20'd3499) data_in <= {data_in[38:0], 1'b1};
                        else data_in <= {data_in[38:0], 1'b0};
                        bit_count <= bit_count + 1;
                        if(bit_count == 6'd39) state <= DATA_COMPUTE;
                        else state <= DATA_WAIT_LOW;
                        delay_reg <= 0;
                    end
                    else delay_reg <= delay_reg + 1;
                end

                DATA_COMPUTE : begin
                    bit_count <= 0;
                    if(delay_reg == 20'd2) begin
                        if(data_in[7:0] == (data_in[39:32] + data_in[31:24] + data_in[23:16] + data_in[15:8])) begin
                            RH_integral <= data_in[39:32];
                            RH_decimal <= data_in[31:24];
                            T_integral <= data_in[23:16];
                            T_decimal <= data_in[15:8];
                            Checksum <= data_in[7:0];
                            data_valid <= 1;
                            state <= IDLE;
                            delay_reg <= 0;
                        end
                    end
                    else delay_reg <= delay_reg + 1;
                end
            endcase
        end
    end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////
  
endmodule
