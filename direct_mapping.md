
# Entity: direct_mapping 
- **File**: direct_mapping.v

## Diagram
![Diagram](direct_mapping.svg "Diagram")
## Generics

| Generic name | Type | Value | Description |
| ------------ | ---- | ----- | ----------- |
| `WORD_SIZE`   | `parameter` | `1`     | Configuration setting defining the size of an individual data word, evaluated in bytes. |
| `BLOCK_SIZE`  | `parameter` | `4`     | Total storage depth specifying the number of data words bundled inside a single cache block. |
| `RAM_BLOCKS`  | `parameter` | `32`    | Total block capacity of the secondary background main memory storage array. |
| `CACHE_LINES` | `parameter` | `4`     | Total line capacity (indexing slots) tracking concurrently active blocks inside the fast cache structure. |


## Interface Ports

| Port name    | Direction | Type | Description |
| ------------ | --------- | ---- | ----------- |
| `clk`          | input     | `wire`                      | Master system clock line driving all internal cache state updates on its rising edge. |
| `rst`          | input     | `wire`                      | Global active-high synchronous system reset string used to completely clear directories and status bits. |
| `address`      | input     | `wire [address_bites -1:0]` | Incoming physical memory address target bus supplied by the CPU (resolves to 7 bits). |
| `data_in`      | input     | `wire [data_bites -1:0]`    | Dedicated CPU data input bus for executing cache write sequences. |
| `data_out`     | output    | `[data_bites -1:0]`         | Driven data output bus returning requested byte values back to the processor data lines. |
| `write_enable` | input     | `wire`                      | Active-high command strobe triggering cache/main-memory storage updates. |
| `read_enable`  | input     | `wire`                      | Active-high command strobe triggering tag-directory matching evaluations. |

## Hardware Internal Signals

| Name | Type | Description |
| --------------------------------------------------- | --------------------------------- | ----------- |
| `memory [0:RAM_BLOCKS -1]`                            | `reg [block_bites -1:0]`            | Primary main memory array representing 32 blocks of simulated external storage (32 bytes total). |
| `cache [0:CACHE_LINES -1]`                             | `reg [line_bites -1:0]`             | High-speed cache data storage blocks hosting mirrored local copies of actively processing paths. |
| `tag [0:CACHE_LINES -1]`                               | `reg [tagBites -1:0]`               | Directory tracking array holding the upper 3-bit identity tag matching the block in that line slot. |
| `valid [0:CACHE_LINES-1]`                             | `reg`                               | Validity verification register array housing cold-boot bitmasks to prevent uninitialized data read triggers. |
| `block_tag = address[(address_bites -1) -: tagBites]` | `wire [tagBites -1:0]`              | Continuous bit-slice extraction tracking the upper 3 tag-matching bits (`address[6:4]`) in real-time. |
| `index    = address[offSetBites +: indexBites]`       | `wire [indexBites -1:0]`            | Continuous bit-slice isolation tracking the middle 2 cache line mapping bits (`address[3:2]`). |
| `block_offset = address[offSetBites -1 :0]`           | `wire [offSetBites -1:0]`           | Continuous bit-slice monitoring isolating the lowest 2 multi-word byte selection bits (`address[1:0]`). |
| `block_no = {block_tag, index}`                       | `wire [tagBites + indexBites -1:0]` | Concatenated 5-bit main memory block lookup pointer used to target root index positions during a miss. |
| `i`                                                   | `integer`                           | Loop iterator restricted to resetting registers sequentially within behavioral always blocks. |

## Synthesis Constants (Localparams)

| Name          | Type | Value | Description |
| ------------- | ---- | ------------------------------------- | ----------- |
| `word_bites`    | `localparam` | `WORD_SIZE * \`BYTE`                  | Total bit scale of an individual data word (evaluates to 8 bits wide). |
| `block_bites`   | `localparam` | `BLOCK_SIZE * word_bites`             | Complete bit weight of a multi-word payload block line (evaluates to 32 bits wide). |
| `address_bites` | `localparam` | `$clog2(RAM_BLOCKS * BLOCK_SIZE * WORD_SIZE)` | Structural address width based on total system bytes (7 bits needed to map 128 bytes). |
| `data_bites`    | `localparam` | `word_bites`                          | Direct configuration constant matching top-level data port width bounds (8 bits). |
| `line_bites`    | `localparam` | `block_bites`                         | Physical storage capacity size allocation for individual cache index nodes (32 bits). |
| `tagBites`      | `localparam` | `$clog2(RAM_BLOCKS / CACHE_LINES)`    | Resolution width needed to safely handle unique tag verification slots (3 bits). |
| `offSetBites`   | `localparam` | `$clog2(BLOCK_SIZE)`                  | Total width needed to step through data bytes inside a block container (2 bits). |
| `indexBites`    | `localparam` | `$clog2(CACHE_LINES)`                 | Total width needed to dynamically select one of the 4 cache line storage rows (2 bits). |

## Processes

### `cache_control_logic`
* **Trigger List:** `@(posedge clk or posedge rst)`
* **Type:** `always` behavioral block
* **Description:** This is the primary synchronous execution driver and state controller for the cache subsystem. It dictates all resetting, reading, and writing operations across the component:
  
  * **Reset State (`rst`):** Forces a synchronous flush across the system by wiping the `tag` and `cache` register rows, and explicitly resetting all positions of the `valid` array to `1'b0`. This isolates the registers from cold-boot transistor garbage hazards before active cycles.
  
  * **Read Stream Operation:** Tracks active processor lookups when `read_enable` is high. It checks the target line validity flag and compares the address tag. 
    * *On a Hit:* It immediately paths the specific target byte lane out to `data_out` using bit-slice multiplier offsets with zero clock latency.
    * *On a Miss:* It fetches the missing 32-bit data block from background main memory, updates the internal `cache` array row, assigns the corresponding reference `tag`, asserts the `valid` bit to active high, and routes the byte out.
  
  * **Write Stream Operation:** Monitors CPU data modification requests when `write_enable` is asserted. It follows a **Write-Through** policy, forcing an immediate, synchronous write down into the master background `memory` array block. 
    * Concurrently, if a write hit is evaluated, it modifies the corresponding byte segment within the local `cache` row array in-place. 
    * If a write miss occurs, it utilizes a **Write-Allocate** mechanism to cleanly capture the updated byte value directly into the corresponding local cache index slot, pairs it with the tracking block tag reference, and asserts the validation flag high (`1'b1`).