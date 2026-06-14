// RAM = 32 blocks 
// Block, line = 4 word 
// Cache = 4 lines
//word = 1 byte
`define BYTE 8 

module direct_mapping (
    input wire clk,rst,
    input wire [6:0] address,
    input wire [7:0] data_in,
    output reg [7:0] data_out,
    input wire write_enable,
    input wire read_enable
);
    reg [4* `BYTE -1:0] memory [0:31]; // 32 bytes of main memory
    reg [4* `BYTE -1:0] cache [0:3];   // 4 bytes of cache memory
    reg [2:0] tag [0:3];     // 3-bit tags for the 4 cache lines

    //for checking if the cache line is valid or not, we can use a valid bit array.
    reg [3:0] valid;          

    // Initial boot configuration simulation setup
    initial begin
        $readmemh("external_storage.mem", memory, 0, 31); 
    end

    // Continuous assignment bit-slices for clean mapping
    wire [2:0] block_tag = address[6:4];
    wire [1:0] index    = address[3:2]; 
    wire [1:0] block_offset = address[1:0];
    wire [4:0] block_no = address[6:2]; // For direct memory access during cache miss 

    integer i;
    // Pure Behavioral Execution Logic
    always @(posedge clk or posedge rst) begin
        
        if(rst) begin : reset_cache
           for (i = 0; i < 4; i = i + 1) begin
                valid[i] <= 1'b0;
                tag[i]   <= 3'b000;
                cache[i] <= {4* `BYTE{1'b0}}; 
            end
            data_out <= 8'h00;
        end 

        else begin : cache_operations
            
            if (read_enable) begin : read_operation
                
                if (valid[index] && tag[index] == block_tag) begin : read_hit
                    data_out <= cache[index][block_offset*`BYTE +: `BYTE]; // Cache hit
                end 
                
                else begin : read_miss
                    data_out <= memory[block_no][block_offset*`BYTE +: `BYTE]; // Cache miss
                    cache[index] <= memory[block_no]; 
                    tag[index]   <= block_tag; 
                    valid[index] <= 1'b1; // Mark cache line as valid
                end
            end 
            
            else if (write_enable) begin : write_operation
                memory[block_no][block_offset*`BYTE +: `BYTE] <= data_in; // Write-through to main memory

                if (valid[index] && tag[index] == block_tag) begin : write_hit
                    cache[index][block_offset*`BYTE +: `BYTE] <= data_in; // Cache hit write
                end 
                
                else begin : write_miss
                    cache[index][block_offset*`BYTE +: `BYTE] <= data_in;    // Allocate into cache
                    tag[index]   <= block_tag; 
                    valid[index] <= 1'b1; // Mark cache line as valid
                end
            end 
            
            else begin : idle_state
                data_out <= 8'bz; // High impedance when inactive
            end

        end

    end

endmodule