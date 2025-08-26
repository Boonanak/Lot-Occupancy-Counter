// Takes in a clock signal, divides the clock cycle and outputs 32
// divided clock signals of varying frequency.
// divided_clocks[0] = 25MHz, [1] = 12.5Mhz, ...
// [23] = 3Hz, [24] = 1.5Hz, [25] = 0.75Hz, ...
module clock_divider (clock, divided_clocks);
	
	input logic clock;
	output logic [31:0] divided_clocks = 32'b0;
	
	always_ff @(posedge clock) begin
		divided_clocks <= divided_clocks + 1;
	end
endmodule

// clock_divider_testbench tests all divided speeds of the default
// clock by repeatedly cycling the clock and displaying the current
// state of each of the clocks. This ensures that all clocks are
// cycling at the correct intervals.
module clock_divider_testbench();
	
	// Declaring the clock logic, and the divided clocks.
	logic clock;
	logic [31:0] divided_clocks;
	
	// Instantiating the clock_divider module to get our divided clocks.
	clock_divider dut (.clock, .divided_clocks);

	// Declaring the clock period value.
	parameter clock_period = 100;

	// Initializing the artificial clock.
   initial begin
       clock = 0;
       forever #(clock_period / 2) clock = ~clock;
   end
	
	// Beginning the cycling of the clock in order to display each
	// divided clock's current values.
	initial begin
		
		logic i;
		
		// For loop to more efficiently advance the clock
		for (i = 0; i < 10000000; i = i + 1) begin
			@(posedge clock);
		end
		
		$stop;
	end
endmodule
