// The DE1_SoC module takes in a clock, four single bit KEYs, and ten single bit SWITCHES.
// The module outputs to six 7-bit HEX displays, and 10 single bit LEDRs. This module
// facilitates the communication between the physical board and the rest of the modules
// needed for the parking lot counter. Use SW9 to reset the system. KEY1 and KEY0 simulate
// sensors A and B respectively. The current count is displayed on HEX1 and HEX0. "CLEAR" is
// displayed on the rest of the HEX display when the count is 0, and "FULL" is displayed when
// counter reaches the desired max value, currently set to 25. The current activation status
// of the sensors are displayed on the left and right halfs of the LEDRs.
module DE1_SoC (CLOCK_50, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, KEY, LEDR, SW);
	
	// Declaring the input clock.
	input logic CLOCK_50; // 50MHz clock
	
	// Declaring the input and output logic for the HEX displays,
	// the LEDRs, KEYs, and SWs.
	output logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	output logic [9:0] LEDR;
	input logic [3:0] KEY; // Active low property
	input logic [9:0] SW;

	// Generate clk off of CLOCK_50.
	logic [31:0] clk;

	// Instantiating the clock_divider module to generate our clock.
	clock_divider cdiv (CLOCK_50, clk);
	
	// Parameters for the selected clock speed, and the maximum size of the parking lot.
	assign CLOCK = clk[15];
	parameter MAX_SIZE = 25;

	// Declaring the reset logic.
	logic reset;

	// Assigning switch 9 to reset and keys 1 and 0 to the signal A and signal B.
	// Keys are inverted because they are activated on LOW.
	assign reset = SW[9];
	assign input_a = ~KEY[1];
	assign input_b = ~KEY[0];
	
	// Assigning the LEDRs to light up when each signal/input is pressed.
	assign LEDR[9] = input_a; assign LEDR[8] = input_a; assign LEDR[7] = input_a; assign LEDR[6] = input_a; assign LEDR[5] = input_a;
	assign LEDR[4] = input_b; assign LEDR[3] = input_b; assign LEDR[2] = input_b; assign LEDR[1] = input_b; assign LEDR[0] = input_b; 
	
	// Logic for the enter and exit pulse signals.
	logic enter_signal;
	logic exit_signal;
	
	// Instantiating the detector module and inputting necessary connections to receive the enter and exit signals.
	detector car_detector (.clk(CLOCK), .reset(reset), .signal_a(input_a), 
								  .signal_b(input_b), .enter(enter_signal), .exit(exit_signal));
	
	// Instantiating the coutner module and inputting necessary connections to send enter and exit signals for the internal counter,
	// and output the value onto the HEX displays.
	counter car_counter (.clk(CLOCK), .reset(reset), .increment(enter_signal), .decrement(exit_signal), 
								.max_size(MAX_SIZE), .HEX5(HEX5), .HEX4(HEX4), .HEX3(HEX3), .HEX2(HEX2), .HEX1(HEX1), .HEX0(HEX0));

endmodule

// The DE1_SoC_testbench module tests the implementation of the parking lot counter. It tests various sequences
// of inputs to verify that the correct count value is being displayed and that no inputs are missed or incorrectly
// handled. It also test for edgecases of incrementing the count when already at max, decrementing the count when at 0,
// and a car changing directions when within the sensors.
module DE1_SoC_testbench ();
	
	// Declaring the input clock.
	logic CLOCK_50; // 50MHz clock
	
	// Declaring the input and output logic for the HEX displays,
	// the LEDRs, KEYs, and SWs.
	logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	logic [9:0] LEDR;
	logic [3:0] KEY; // Active low property
	logic [9:0] SW;
	
	// Instantiating the DE1_SoC module and assigning all appropriate ports.
	DE1_SoC dut (.CLOCK_50, .HEX0, .HEX1, .HEX2, .HEX3, .HEX4, .HEX5, .KEY, .LEDR, .SW);
	
	// Declaring the clock period value.
	parameter clock_period = 100;

	// Initializing the artificial clock.
   initial begin
       CLOCK_50 = 0;
       forever #(clock_period / 2) CLOCK_50 = ~CLOCK_50;
   end
	
	// Beginning the input of sensor activations.
	initial begin
		SW[9] = 1; SW[1] = 0; SW[0] = 0; 				@(posedge CLOCK_50);
		SW[9] = 0;                       				@(posedge CLOCK_50);
																	@(posedge CLOCK_50);
																	@(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 1; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 1; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		            SW[1] = 0; SW[0] = 0; repeat (3) @(posedge CLOCK_50);
		$stop;
	 end
	
endmodule
	