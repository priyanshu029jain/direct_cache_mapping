`timescale 1ns / 1ps

module testbench;
    reg clk, rst;
    reg [6:0] address;
    reg [7:0] data_in;
    wire [7:0] data_out;
    reg write_enable, read_enable;

    // Instantiate Unit Under Test
    direct_mapping uut #(
        .WORD_SIZE(1),
        .BLOCK_SIZE(4),
        .RAM_BLOCKS(32),
        .CACHE_LINES(4)
       ) (
        .clk(clk),
        .rst(rst),
        .address(address),
        .data_in(data_in),
        .data_out(data_out),
        .write_enable(write_enable),
        .read_enable(read_enable)
    );

    // Clock generation: 10ns period
    always #5 clk = ~clk;

    initial begin
        // Initialize signals
        rst = 0;
        clk = 0;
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

        #5 rst = 1; // Assert reset
        #3 rst = 0; // Deassert reset

        // --- PHASE 1: HIT VERIFICATION (Different Cache Lines) ---
        #10 address = 7'd22; data_in = 8'hAA; write_enable = 1; read_enable = 0;
        #10 write_enable = 0; read_enable = 1;
        #10 address = 7'd15; data_in = 8'hBB; write_enable = 1; read_enable = 0;
        #10 write_enable = 0; read_enable = 1;
        #10 address = 7'd22; write_enable = 0; read_enable = 1;


        // --- PHASE 2: CONFLICT MISS VERIFICATION ---
        #10 address = 7'd12; write_enable = 0; read_enable = 1;
        #10 address = 7'd4; write_enable = 0; read_enable = 1;
        #10 read_enable = 0;

        $display("Simulation completed cleanly.");
        $finish;
    end
endmodule