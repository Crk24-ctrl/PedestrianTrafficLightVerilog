module tb_PedestrianTrafficLight;

    reg clk, reset, walk_request;
    wire red, green;
    wire [6:0] seg;
    wire an;  // Updated to match the correct port in the module

    // Instantiate DUT (Design Under Test)
    PedestrianTrafficLight dut (
        .clk(clk),
        .reset(reset),
        .walk_request(walk_request),
        .red(red),
        .green(green),
        .seg(seg),
        .an(an)  
    );

    // Clock generation (50 MHz)
    initial clk = 0;
    always #10 clk = ~clk;

    // Test sequence
    initial begin
        reset = 1; walk_request = 0; #100; // Initial reset
        reset = 0; #500;                   // System starts in STOP state
        walk_request = 1; #2000;           // Request WALK state
        walk_request = 0; #2000;           // Back to STOP
        $finish;                           // End simulation
    end

    // Monitor output signals
    initial begin
        $monitor("Time: %0t | Red: %b | Green: %b | Segments: %b | Digit: %b",
                 $time, red, green, seg, an);
    end

endmodule
