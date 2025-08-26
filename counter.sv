// The counter module takes in a clock, reset, increment and decrement, all of which are single bit values.
// It also takes in a max_size value which is a 32-bit number. It outputs to six 7-bit HEX displays. This module
// is responsible for keeping count of the cars in the parking lot based on the increment and decrement signals 
// that are inputted. It then outputs the count value to HEX5 and 6, and displays the words "CLEAR" or "FULL" on the rest
// of the displays based on the given max size value.
module counter (clk, reset, increment, decrement, max_size, HEX5, HEX4, HEX3, HEX2, HEX1, HEX0);
	// Declaring input and output logic.
	input logic clk, reset, increment, decrement;
	input logic [31:0] max_size;
	output logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	
	// 32-bit value to hold the current count value.
	logic [31:0] current;
	
	// Setting reset condition and scanning for single pulse inputs every clock cycle to update the counter.
	always_ff @(posedge clk) begin
		if (reset) current <= 0;
		else begin
			if (increment && current < max_size) current <= current + 1;
			else if (decrement && current > 0) current <= current - 1;
		end
	end
	
	// Selecting the appropriate output value based on the current count value. 0 and max_size have special cases in order
	// to output the respective words. The rest of the values only output the appropriate number.
	always_comb begin
		HEX5 = 7'b1111111; HEX4 = 7'b1111111; HEX3 = 7'b1111111; HEX2 = 7'b1111111; HEX1 = 7'b1111111; HEX0 = 7'b1111111;
		if (current == 0) begin
			HEX5 = 7'b1000110; HEX4 = 7'b1000111; HEX3 = 7'b0000110; HEX2 = 7'b0001000; HEX1 = 7'b0101111;
		end
		else if (current == max_size) begin
			HEX5 = 7'b0001110; HEX4 = 7'b1000001; HEX3 = 7'b1000111; HEX2 = 7'b1000111;
		end
		
		case (current)
			0: begin
					HEX0 = 7'b1000000;
				end
			1: begin
					HEX1 = 7'b1111111; HEX0 = 7'b1001111;
				end
			2: begin
					HEX1 = 7'b1111111; HEX0 = 7'b0100100;
				end
			3: begin
					HEX1 = 7'b1111111; HEX0 = 7'b0110000;
				end
			4: begin
					HEX1 = 7'b1111111; HEX0 = 7'b0011001;
				end
			5: begin
					HEX1 = 7'b1111111; HEX0 = 7'b0010010;
				end
			6: begin
					HEX1 = 7'b1111111; HEX0 = 7'b0000010;
				end
			7: begin
					HEX1 = 7'b1111111; HEX0 = 7'b1111000;
				end
			8: begin
					HEX1 = 7'b1111111; HEX0 = 7'b0000000;
				end
			9: begin
					HEX1 = 7'b1111111; HEX0 = 7'b0011000;
				end
			10: begin
					HEX1 = 7'b1001111; HEX0 = 7'b1000000;
				end
			11: begin
					HEX1 = 7'b1001111; HEX0 = 7'b1001111;
				end
			12: begin
					HEX1 = 7'b1001111; HEX0 = 7'b0100100;
				end
			13: begin
					HEX1 = 7'b1001111; HEX0 = 7'b0110000;
				end
			14: begin
					HEX1 = 7'b1001111; HEX0 = 7'b0011001;
				end
			15: begin
					HEX1 = 7'b1001111; HEX0 = 7'b0010010;
				end
			16: begin
					HEX1 = 7'b1001111; HEX0 = 7'b0000010;
				end
			17: begin
					HEX1 = 7'b1001111; HEX0 = 7'b1111000;
				end
			18: begin
					HEX1 = 7'b1001111; HEX0 = 7'b0000000;
				end
			19: begin
					HEX1 = 7'b1001111; HEX0 = 7'b0011000;
				end
			20: begin
					HEX1 = 7'b0100100; HEX0 = 7'b1000000;
				end
			21: begin
					HEX1 = 7'b0100100; HEX0 = 7'b1001111;
				end
			22: begin
					HEX1 = 7'b0100100; HEX0 = 7'b0100100;
				end
			23: begin
					HEX1 = 7'b0100100; HEX0 = 7'b0110000;
				end
			24: begin
					HEX1 = 7'b0100100; HEX0 = 7'b0011001;
				end
			25: begin
					HEX1 = 7'b0100100; HEX0 = 7'b0010010;
				 end
		endcase
	end
endmodule

// The counter_testbench ensures that the counter accurately increments and decrements the count when
// provided inputs. It test edge cases such as incrementing when at max, and decrementing when at zero.
// It ensures correct functionality by verifying the output value is correct based on the current value
// that the current value is correct based on the given inputs.
module counter_testbench ();
	// Declaring necessary logic.
	logic clk, reset, increment, decrement;
	logic [31:0] max_size;
	logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	
	// Instantiating the counter module for testing.
	counter dut (clk, reset, increment, decrement, max_size, HEX5, HEX4, HEX3, HEX2, HEX1, HEX0);
	
	// Setting the clock period.
	parameter clock_period = 100;
	
	// Initializing and advancing the clock.
	initial begin
       clk = 0;
       forever #(clock_period / 2) clk = ~clk;
   end
	
	// Beginning the sequence of input values for increment and decrement.
	initial begin
		reset = 1; increment = 0; decrement = 0; @(posedge clk);
		reset = 0;										  @(posedge clk);
															  @(posedge clk);
															  @(posedge clk);
					  increment = 1; decrement = 0; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
					  increment = 1; decrement = 0; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
					  increment = 1; decrement = 0; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
					  increment = 1; decrement = 0; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
					  increment = 1; decrement = 0; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
					  increment = 0; decrement = 1; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
					  increment = 0; decrement = 1; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
					  increment = 0; decrement = 1; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
					  increment = 0; decrement = 1; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
					  increment = 0; decrement = 1; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
					  increment = 0; decrement = 1; @(posedge clk);
					  increment = 0; decrement = 0; @(posedge clk);
															  @(posedge clk);
															  @(posedge clk);
		$stop;
	end
endmodule