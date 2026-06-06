
module reciever #(
	parameter BAUD = 115_200,
	parameter CLK_FREQ = 50_000_000, 
	parameter CYCLES_PER_BIT = CLK_FREQ / BAUD) (
	input clk, 
	input tx, 
	output reg [7:0] rx,
	output reg busy
);

localparam WAITING = 0;
localparam RECIEVING = 1;
localparam FINISHING = 2;
reg [1:0] state = WAITING;
reg delay;
reg [7:0] shift_buffer;
reg [15:0] clk_counter;
reg [2:0] bit_counter;


always @ (posedge clk) begin
	case (state)

		WAITING:begin
			if(!tx) begin
				state <= RECIEVING;
				clk_counter <= 0;
				delay <= 1;
				bit_counter <= 0;
				busy <= 1;
			end
		end

		RECIEVING:begin
			if(delay && clk_counter >= CYCLES_PER_BIT / 2) begin
				delay <= 0;
				clk_counter <= 0;
			end
			else if (!delay && clk_counter >= CYCLES_PER_BIT) begin 
				clk_counter <= 0;
				bit_counter <= bit_counter + 1;
				shift_buffer <= {tx, shift_buffer[7:1]};
				if(bit_counter == 7)
					state <= FINISHING;
			end
			else
				clk_counter = clk_counter + 1;
		end

		FINISHING:begin
			clk_counter = clk_counter + 1;
			if(clk_counter >= CYCLES_PER_BIT) begin
				state <= WAITING;
				busy <= 0;
				rx <= shift_buffer;
			end
		end
	endcase
end

endmodule
