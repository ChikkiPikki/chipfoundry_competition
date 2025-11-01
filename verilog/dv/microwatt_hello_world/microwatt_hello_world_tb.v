`timescale 1 ns / 1 ps

module microwatt_hello_world_tb;

    // Caravel Testbench signals
    reg clock;
    reg rst_n;
    wire [37:0] mprj_io;
    wire serial_tx;
    
    // Connect UART TX to our wire
    assign serial_tx = mprj_io[6];

    // Instantiate the Caravel chip (the DUT)
    caravel uut (
        .clock  (clock),
        .rst_n  (rst_n),
        .user_clock(clock), 
        .io_in  (mprj_io),
        .io_out (mprj_io)
    );

    // Clock generation
    initial begin
        clock = 0;
        forever #5 clock = ~clock; // 100MHz clock
    end

    // Reset and Load
    initial begin
        // Apply reset
        rst_n = 0;
        #100;
        rst_n = 1;
        #1000; // Wait for things to stabilize

        // Load the "Hello World" program into the SRAM
        // Path to the memory: uut (caravel) -> chip_core (caravel_core) -> soc (mgmt_core_wrapper) -> sram (instance) -> mem (the RAM array)
        $readmemh("hello_world.hex", uut.chip_core.soc.sram.mem);
    end

    // Test: Check for UART output
    integer uart_fd;
    initial begin
        // Open a log file
        uart_fd = $fopen("uart_output.log");
        
        // Wait for reset to finish
        @(posedge rst_n);
        #1100; // Wait a bit more

        // Monitor the UART TX pin (pin 6)
        // A full decoder is complex, so we'll just log activity
        $display("Simulation running... checking for UART activity.");
        
        // Run for 50,000 clock cycles
        #500000; 
        
        $display("Simulation finished. Check uart_output.log for any activity.");
        $fclose(uart_fd);
        $finish;
    end

    // Simple UART logger (monitors the serial_tx pin)
    always @(negedge serial_tx) begin
        // The line idling high and dropping low means a start bit.
        $fdisplay(uart_fd, "UART activity (start bit) detected at %t ns", $time);
    end

endmodule
