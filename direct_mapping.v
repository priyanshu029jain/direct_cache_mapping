// RAM = 32 blocks 
// Block, line = 1 word = 1 byte 
// Cache = 4 lines

module direct_mapping (
    input wire clk,rst,
    input wire [4:0] address,
    input wire [7:0] data_in,
    output reg [7:0] data_out,
    input wire write_enable,
    input wire read_enable
);
    reg [7:0] memory [0:31]; // 32 bytes of main memory
    reg [7:0] cache [0:3];   // 4 bytes of cache memory
    reg [2:0] tag [0:3];     // 3-bit tags for the 4 cache lines

    //for checking if the cache line is valid or not, we can use a valid bit array.
    reg [3:0] valid;          

    // Initial boot configuration simulation setup
    initial begin
        $readmemh("external_storage.mem", memory, 0, 31); 
    end

    // Continuous assignment bit-slices for clean mapping
    wire [1:0] index    = address[1:0]; 
    wire [2:0] block_tag = address[4:2]; 

    integer i;
    // Pure Behavioral Execution Logic
    always @(posedge clk or posedge rst) begin
        if(rst) begin
           for (i = 0; i < 4; i = i + 1) begin
                valid[i] <= 1'b0;
                tag[i]   <= 3'b000;
                cache[i] <= 8'h00;
            end
            data_out <= 8'h00;
        end 
        else begin
            if (read_enable) begin
                if (valid[index] && tag[index] == block_tag) begin
                    data_out <= cache[index]; // Cache hit
                end else begin
                    data_out <= memory[address]; // Cache miss
                    cache[index] <= memory[address]; 
                    tag[index]   <= block_tag; 
                    valid[index] <= 1'b1; // Mark cache line as valid
                end
            end 
            else if (write_enable) begin
                memory[address] <= data_in; // Write-through to main memory
                
                if (valid[index] && tag[index] == block_tag) begin
                    cache[index] <= data_in; // Cache hit write
                end else begin
                    cache[index] <= data_in;    // Allocate into cache
                    tag[index]   <= block_tag; 
                    valid[index] <= 1'b1; // Mark cache line as valid
                end
            end 
            else begin
                data_out <= 8'bz; // High impedance when inactive
            end
        end
    end

endmodule