
# Entity: direct_mapping 
- **File**: direct_mapping.v

## Diagram
![Diagram](direct_mapping.svg "Diagram")
## Generics

| Generic name | Type | Value | Description |
| ------------ | ---- | ----- | ----------- |
| WORD_SIZE    |      | 1     |             |
| BLOCK_SIZE   |      | 4     |             |
| RAM_BLOCKS   |      | 32    |             |
| CACHE_LINES  |      | 4     |             |

## Ports

| Port name    | Direction | Type                      | Description |
| ------------ | --------- | ------------------------- | ----------- |
| clk          | input     | wire                      |             |
| rst          | input     | wire                      |             |
| address      | input     | wire [address_bites -1:0] |             |
| data_in      | input     | wire [data_bites -1:0]    |             |
| data_out     | output    | [data_bites -1:0]         |             |
| write_enable | input     | wire                      |             |
| read_enable  | input     | wire                      |             |

## Signals

| Name                                                | Type                              | Description |
| --------------------------------------------------- | --------------------------------- | ----------- |
| memory [0:RAM_BLOCKS -1]                            | reg [block_bites -1:0]            |             |
| cache [0:CACHE_LINES -1]                            | reg [line_bites -1:0]             |             |
| tag [0:CACHE_LINES -1]                              | reg [tagBites -1:0]               |             |
| valid [0:CACHE_LINES-1]                             | reg                               |             |
| block_tag = address[(address_bites -1) -: tagBites] | wire [tagBites -1:0]              |             |
| index    = address[offSetBites +: indexBites]       | wire [indexBites -1:0]            |             |
| block_offset = address[offSetBites -1 :0]           | wire [offSetBites -1:0]           |             |
| block_no = {block_tag, index}                       | wire [tagBites + indexBites -1:0] |             |
| i                                                   | integer                           |             |

## Constants

| Name          | Type | Value                                 | Description |
| ------------- | ---- | ------------------------------------- | ----------- |
| word_bites    |      | WORD_SIZE * `BYTE                     |             |
| block_bites   |      | BLOCK_SIZE * word_bites               |             |
| address_bites |      | (RAM_BLOCKS * BLOCK_SIZE * WORD_SIZE) |             |
| data_bites    |      | word_bites                            |             |
| line_bites    |      | block_bites                           |             |
| tagBites      |      | (RAM_BLOCKS / CACHE_LINES)            |             |
| offSetBites   |      | (BLOCK_SIZE)                          |             |
| indexBites    |      | (CACHE_LINES)                         |             |

## Processes
- cache_control_logic: ( @(posedge clk or posedge rst) )
  - **Type:** always
