// The detector module drives the parking lot counter's sensors. It takes in a clock, reset, signal A, and signal B,
// all of which are single bit values. It outputs a pulse for enter and exit which are as well single bit values.
// If the correct sequence of sensor activations are detected for a car entering, enter outputs a single pulse. Likewise
// for the exit pulse.
module detector (clk, reset, signal_a, signal_b, enter, exit);
	// Declaring the input and output logic.
	input logic clk, reset, signal_a, signal_b;
	output logic enter, exit;
	
	// Enumerating the states for the sensors.
	enum {state00, entered, state01, state11, state10, exited} ps, ns;
	
	// Combining the inputted signal values into one value representing both sensors current activation status.
	logic [1:0] sensors;
	assign sensors = {signal_a, signal_b};
	
	// Values to keep track of the entrance and exit status to handle the edge case of changing directions.
	logic [31:0] enterstage, next_enterstage;
	logic [31:0] exitstage, next_exitstage;
	
	// Cases for selecting the next state based on the current state and inputted values.
	always_comb begin
		// Default values
		next_enterstage = enterstage;
		next_exitstage = exitstage;
		ns = ps;
				
		case (ps)
			// No sensors activated.
			state00:  if (sensors == 2'b10) begin
							next_enterstage = enterstage + 1;  
							ns = state10;
							end
					   else if (sensors == 2'b01) begin
							next_exitstage = exitstage + 1; 
							ns = state01;
							end
					   else 
							ns = state00;
							
			// Sensor A active.
			state10: if (sensors == 2'b11) begin
							next_enterstage = enterstage + 1; 
							next_exitstage = exitstage - 1; 
							ns = state11;
							end
						else if (sensors == 2'b00) begin
							next_enterstage = 0; 
							next_exitstage = 0; 
							ns = state00;
							end
						else 
							ns = state10;
							
			// Both sensors active.
			state11: if (sensors == 2'b01) begin
							next_enterstage = enterstage + 1; 
							next_exitstage = exitstage - 1; 
							ns = state01;
							end
						else if (sensors == 2'b10) begin
							next_enterstage = enterstage - 1; 
							next_exitstage = exitstage + 1;
							ns = state10;
							end
						else 
							ns = state11;
							
			// Sensor B active.		
			state01: if (sensors == 2'b11) begin
							next_enterstage = enterstage - 1; 
							next_exitstage = exitstage + 1;  
							ns = state11;
							end
						else if (sensors == 2'b00) begin
							next_enterstage = 0; 
							next_exitstage = 0; 
							ns = state00;
							end
						else
							ns = state01;
							
		endcase
	end
			
	// Advancing state and setting reset condition.		  
	always_ff @(posedge clk) begin
        if (reset) begin
            ps <= state00;
				enterstage <= 0;
				exitstage <= 0;
				end
				
        else begin
            ps <= ns;
				enterstage <= next_enterstage;
				exitstage <= next_exitstage;
				end
   end
	 
	// Setting output values based on current state and input values.
	always_comb begin
		enter = 0;
		exit = 0;
		if (ps == state01 && sensors == 2'b00 && enterstage == 3) enter = 1;
		else if (ps == state10 && sensors == 2'b00 && exitstage == 3) exit = 1;
	end	  
endmodule

// The detector_testbench module verifies that the detection system functions correctly
// under various sequences of inputs. It verifies that the correct enter and exit pulse
// signal is being sent at the right time based on when the sequence for an entering car
// or exiting car is detected. It also tests the change of direction edge case.
module detector_testbench ();
	// Declaring logic.
	logic clk, reset, signal_a, signal_b, enter, exit;
	
	// Instantiating detector module for testing.
	detector dut (.clk, .reset, .signal_a, .signal_b, .enter, .exit);
	
	// Setting clock period.
	parameter clock_period = 100;
	
	// Initializing and advancing the clock.
	initial begin
       clk = 0;
       forever #(clock_period / 2) clk = ~clk;
   end
	
	// Beginning the sequence of inputs.
	initial begin
		reset = 1; signal_a = 0; signal_b = 0; @(posedge clk);
		reset = 0; 										@(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 1; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 1; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		           signal_a = 0; signal_b = 0; @(posedge clk);
															@(posedge clk);
															@(posedge clk);
		$stop;
	end
endmodule
