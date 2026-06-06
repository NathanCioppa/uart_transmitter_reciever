`timescale 1ns/1ps

module uart_tb;

localparam T_CLK_FREQ = 50_000_000;
localparam R_CLK_FREQ = 30_000_000;
localparam BAUD = 115_200;

localparam ONE_SEC = 1_000_000_000;
localparam T_ONE_CLK = ONE_SEC / T_CLK_FREQ;
localparam R_ONE_CLK = ONE_SEC / R_CLK_FREQ;
localparam T_LEN = (ONE_SEC/BAUD) * 10; // the length of 1 transmission, transmissions are always 1 byte + start + end markers (8 + 1 + 1 = 10)

reg t_clk;
reg r_clk;
wire tx;
wire t_busy;
wire r_busy;
reg start;
reg [7:0] transmission;
wire [7:0] recieved;
trans #(.CLK_FREQ(T_CLK_FREQ), .BAUD(BAUD)) t_uut (.clk(t_clk), .start(start), .data(transmission), .tx(tx), .busy(t_busy));
reciever #(.CLK_FREQ(R_CLK_FREQ), .BAUD(BAUD)) r_uut  (.clk(r_clk), .tx(tx), .rx(recieved), .busy(r_busy));
initial t_clk = 0;
initial r_clk = 0;

// clocks
always #(T_ONE_CLK/2)
	t_clk = ~t_clk;
always #(R_CLK_FREQ/2)
	r_clk = ~r_clk;

task check_transmission_single;
	input [7:0] data;
	begin
		transmission = data;
		start = 1;

		#100
		start = 0;

		#1_000_000

		if(recieved != data) begin
			$display("FAIL single transmission");
			$display(data);
			$display(recieved);
			$display("---------");
		end
	end
endtask

task check_transmission_3byte;
	input [23:0] data;
	begin
		transmission = data[7:0];
		start = 1;
		#100
		start = 0;
		#1_000_000;

		if(recieved != data[7:0]) begin
			$display("FAIL byte 1");
			$display(data[7:0]);
			$display(recieved);
			$display("---------");
		end
		transmission = data[15:8];
		start = 1;
		#100
		start = 0;
		#1000000;
		if(recieved != data[15:8]) begin
			$display("FAIL byte 2");
			$display(data[15:8]);
			$display(recieved);
			$display("---------");
		end

		transmission = data[23:16];
		start = 1;
		#100
		start = 0;
		#1000000;

		if(recieved != data[23:16]) begin
			$display("FAIL byte 3");
			$display(data[23:16]);
			$display(recieved);
			$display("---------");
		end
	end

	
endtask


task check_transmission_quick_3byte;
	input [23:0] data;
	begin
		transmission = data[7:0];
		start = 1;

		#T_LEN
		transmission = data[15:8];
		if(recieved != data[7:0]) begin
			$display("FAIL quick transmision byte 1");
			$display(data[7:0]);
			$display(recieved);
			$display("----------");
		end
		#T_LEN
		transmission = data[23:16];
		if(recieved != data[15:8]) begin
			$display("FAIL quick transmision byte 2");
			$display(data[15:8]);
			$display(recieved);
			$display("----------");
		end
		#T_LEN
		if(recieved != data[23:16]) begin
			$display("FAIL quick transmision byte 3");
			$display(data[23:16]);
			$display(recieved);
			$display("----------");
		end
	end
endtask

integer i;

initial begin
	$display("Testing all single byte transmissions");
	for(i=0; i<256; i=i+1) 
		check_transmission_single(i);

	$display("Testing a 3 byte transmission");
	check_transmission_3byte(24'b101101100010101000011010);

	$display("Testing a 3 byte transmission");
	check_transmission_3byte(24'b001101100010101011111011);
	
	$display("Testing a 3 byte transmission");
	check_transmission_3byte(24'b001110100100101010111011);
	
	$display("Testing a fast 3 byte transmission");
	check_transmission_quick_3byte(24'b001110100100101010111011);
	$display("DONE");
	$finish;
end

endmodule
