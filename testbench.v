`timescale 1ns / 1ps

module testbench;
    reg [4:0] address;
    reg [7:0] data_in;
    wire [7:0] data_out;
    reg write_enable, read_enable;

    // Instantiate Unit Under Test
    direct_mapping uut (
        .address(address),
        .data_in(data_in),
        .data_out(data_out),
        .write_enable(write_enable),
        .read_enable(read_enable)
    );

    initial begin
        // Initialize signals
        address = 0;
        data_in = 0;
        write_enable = 0;
        read_enable = 0;
        
        $display("Starting direct mapping cache simulation...");
        $monitor("Time: %0t ns | Addr: %d (Tag: %b, Idx: %b) | Din: %h | Dout: %h | WE: %b | RE: %b", 
                 $time, address, address[4:2], address[1:0], data_in, data_out, write_enable, read_enable);
        
        // Relative paths work perfectly if running from root folder in VS Code
        $dumpfile("direct_mapping.vcd");
        $dumpvars(0, testbench);

        // --- PHASE 1: HIT VERIFICATION (Different Cache Lines) ---
        
        // Write to Address 4  (Binary 00100 -> Index 00, Tag 001)
        #10 address = 4; data_in = 8'hAA; write_enable = 1; read_enable = 0;
        // Read from Address 4 (Should be a CACHE HIT -> Dout = AA)
        #10 write_enable = 0; read_enable = 1;
        
        // Write to Address 5  (Binary 00101 -> Index 01, Tag 001)
        #10 address = 5; data_in = 8'hBB; write_enable = 1; read_enable = 0;
        // Read from Address 5 (Should be a CACHE HIT -> Dout = BB)
        #10 write_enable = 0; read_enable = 1;

        // Read Address 4 again (Should STILL be a CACHE HIT -> Dout = AA because they use different lines!)
        #10 address = 4; write_enable = 0; read_enable = 1;


        // --- PHASE 2: CONFLICT MISS VERIFICATION ---
        
        // Read Address 12 (Binary 01100 -> Index 00, Tag 011)
        // This maps to Index 00, conflicting with Address 4!
        // Should be a CACHE MISS -> fetches initial file data from memory array
        #10 address = 12; write_enable = 0; read_enable = 1;

        // Read Address 4 one more time 
        // Since Address 12 just evicted it, this forces a CACHE MISS!
        #10 address = 4; write_enable = 0; read_enable = 1;

        #10 read_enable = 0;
        $display("Simulation completed cleanly.");
        $finish;
    end
endmodule