`define BYTE 8 
`define FILE_PATH "external_storage.mem"

module direct_mapping #(
    parameter WORD_SIZE = 1, // no of bytes in a word
              BLOCK_SIZE = 4, // no of words in a block
              RAM_BLOCKS = 32, // no of blocks in main memory
              CACHE_LINES = 4 // no of lines in cache
    )(
    input wire clk,
    input wire rst,
    input wire [address_bites -1:0] address,
    input wire [data_bites -1:0] data_in,
    output reg [data_bites -1:0] data_out,
    input wire write_enable,
    input wire read_enable
);
    //cache configuration parameters
    localparam word_bites = WORD_SIZE * `BYTE; // 1 byte/word * 8 bits/byte = 8 bits per word
    localparam block_bites = BLOCK_SIZE * word_bites; // 4 words/block * 8 bits/word = 32 bits per block
    localparam address_bites = $clog2(RAM_BLOCKS * BLOCK_SIZE * WORD_SIZE); // 7 bits for 32 blocks * 4 words/block * 1 byte/word = 128 bytes total
    localparam data_bites = word_bites; // 8 bits per data word
    localparam line_bites = block_bites; // 32 bits per cache line

    //calculating the tag, line-index, block-offset bites
    localparam tagBites= $clog2(RAM_BLOCKS / CACHE_LINES); 
    localparam offSetBites = $clog2(BLOCK_SIZE);
    localparam indexBites  = $clog2(CACHE_LINES);

    // Memory and Cache Structures declaration
    reg [block_bites -1:0] memory [0:RAM_BLOCKS -1]; // 32 bytes of main memory
    reg [line_bites -1:0] cache [0:CACHE_LINES -1];   // 4 bytes of cache memory
    reg [tagBites -1:0] tag [0:CACHE_LINES -1];     // 3-bit tags for the 4 cache lines

    //for checking if the cache line is valid or not.
    reg valid [0:CACHE_LINES-1];          

    // Initial boot configuration simulation setup
    initial begin : initialize_memory_and_cache
        $readmemh(`FILE_PATH, memory, 0, RAM_BLOCKS-1); // Load memory from external file

         for (integer i = 0; i < CACHE_LINES; i = i + 1) begin : init_cache
            cache[i] <= {line_bites{1'b0}};             // Clear cache lines
            tag[i]   <= {tagBites{1'b0}};              // Clear tags
            valid[i] <= 1'b0;                         // Mark all lines as invalid
        end

    end

    // Continuous assignment bit-slices for clean mapping
    wire [tagBites -1:0] block_tag = address[(address_bites -1) -: tagBites];
    wire [indexBites -1:0] index    = address[offSetBites +: indexBites]; 
    wire [offSetBites -1:0] block_offset = address[offSetBites -1 :0];
    wire [tagBites + indexBites -1:0] block_no = {block_tag, index}; // For direct memory access during cache miss 

    integer i;
    // Pure Behavioral Execution Logic
    always @(posedge clk or posedge rst) begin : cache_control_logic
        
        if(rst) begin : reset_cache
           for (i = 0; i < 4; i = i + 1) begin : reset_cache_lines
                valid[i] <= 1'b0;
                tag[i]   <=  {tagBites{1'b0}};
                cache[i] <= {line_bites{1'b0}}; 
            end
            data_out <= {data_bites{1'b0}}; 
        end 

        else begin : cache_operations
            
            if (read_enable) begin : read_operation
                
                if (valid[index] && tag[index] == block_tag) begin : read_hit
                    data_out <= cache[index][block_offset*word_bites +: word_bites]; 
                end 
                
                else begin : read_miss
                    data_out <= memory[block_no][block_offset*word_bites +: word_bites]; 
                    cache[index] <= memory[block_no]; 
                    tag[index]   <= block_tag; 
                    valid[index] <= 1'b1; // Mark cache line as valid
                end
            end 
            
            else if (write_enable) begin : write_operation
                memory[block_no][block_offset*word_bites +: word_bites] <= data_in; // Write-through to main memory

                if (valid[index] && tag[index] == block_tag) begin : write_hit
                    cache[index][block_offset*word_bites +: word_bites] <= data_in; 
                end 
                
                else begin : write_miss
                    cache[index][block_offset*word_bites +: word_bites] <= data_in;    // Allocate into cache
                    tag[index]   <= block_tag; 
                    valid[index] <= 1'b1; // Mark cache line as valid
                end
            end 
            
            else begin : idle_state
                data_out <= {data_bites{1'b0}}; // High impedance when inactive
            end

        end

    end

endmodule