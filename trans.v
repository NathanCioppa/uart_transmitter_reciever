module trans #(
	parameter BAUD = 115_200, 
	parameter CLK_FREQ = 50_000_000, 
	parameter CYCLES_PER_BIT = CLK_FREQ / BAUD)(
	input clk, 
	input start, 
	input [7:0] data,
       	output reg tx,
       	output reg busy
);

localparam IDLE = 1'b0;
localparam TRANSMITTING = 1'b1;


reg [15:0] counter;
reg [9:0] shift_reg;
reg state = IDLE;

always @(posedge clk) begin
	case(state)
		IDLE:begin
			if(start) begin
				busy <= 1;
				state <= TRANSMITTING;
				shift_reg <= { 1'b1, data, 1'b0};
				counter <= 0;
			end
			else begin
				tx <= 1;
				busy <= 0;
			end
		end

		TRANSMITTING:begin
			if(counter >= CYCLES_PER_BIT) begin
				counter <= 0;
				shift_reg <= shift_reg >> 1;
				if(shift_reg == 1) begin
					state <= IDLE;
					busy <= 0;
				end
			end
			else begin 
				counter <= counter + 1;
				tx <= shift_reg[0];
			end

		end
	endcase
end

endmodule
