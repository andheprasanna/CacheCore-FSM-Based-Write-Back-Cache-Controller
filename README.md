CacheCore: FSM-Based Write-Back Cache Controller

📌 Project Overview

CacheCore is a Verilog RTL-based write-back cache controller designed to improve memory access efficiency by temporarily storing frequently accessed data in a faster cache memory.

The controller uses an FSM (Finite State Machine) to manage cache read/write operations, detect cache hits and misses, handle memory transactions, and control cache line updates.

The design includes tag, data, valid, and dirty arrays, along with a simulated main memory. Performance monitoring is also incorporated to observe cache behavior.

The complete design was developed and verified using Xilinx Vivado through RTL simulation.

---

🎯 Objectives

- Design and implement a cache controller using Verilog HDL.
- Implement read and write cache operations.
- Detect cache hits and misses.
- Implement an FSM-based control mechanism.
- Implement a write-back cache policy using dirty bits.
- Interface the cache with a simulated main memory.
- Implement tag comparison and address decoding.
- Monitor cache performance using hit/miss information.
- Verify the complete design using Vivado simulation.

---

🏗️ System Architecture

                         CPU / Processor
                              │
                              │ Address / Data
                              ▼
                    ┌─────────────────────┐
                    │   Cache Controller  │
                    │                     │
                    │   FSM Controller    │
                    │                     │
                    │ Hit / Miss Logic    │
                    └──────────┬──────────┘
                               │
              ┌────────────────┼────────────────┐
              │                │                │
              ▼                ▼                ▼
        ┌───────────┐    ┌───────────┐   ┌────────────┐
        │ Data Array│    │ Tag Array │   │Valid Array │
        └───────────┘    └───────────┘   └────────────┘
                               │
                         ┌────────────┐
                         │ Dirty Array│
                         └────────────┘
                               │
                               ▼
                       ┌───────────────┐
                       │ Main Memory   │
                       └───────────────┘

---

🧠 Cache Organization

The cache is organized into multiple cache lines.

For the implemented design:

Cache Lines       : 16
Data Width        : 32 bits
Index Width       : 4 bits
Address Width     : 32 bits

The address is divided into fields used for cache lookup:

31                         8 7        4 3       0
┌───────────────────────────┬──────────┬─────────┐
│            TAG            │  INDEX   │ OFFSET  │
└───────────────────────────┴──────────┴─────────┘

The tag is compared with the tag stored in the selected cache line.

---

🔄 Cache Operation

1. Read Operation

When the processor requests a read:

CPU Read Request
       │
       ▼
Address Decoding
       │
       ▼
Select Cache Index
       │
       ▼
Compare TAG + VALID
       │
   ┌───┴────┐
   │        │
  HIT      MISS
   │        │
   ▼        ▼
Return    Check Dirty
Data         │
             ▼
       Memory Transaction
             │
             ▼
       Fill Cache Line
             │
             ▼
        Return Data

Cache Hit

If the requested tag matches the stored tag and the valid bit is set:

TAG Match + VALID = 1
          ↓
       Cache HIT
          ↓
    Return Cache Data

A cache hit avoids accessing main memory.

Cache Miss

If the tag does not match or the cache line is invalid:

TAG Mismatch / Invalid
          ↓
       Cache MISS
          ↓
     Check Dirty Bit

If the cache line is dirty, its modified data must first be written back to main memory before replacing it.

---

✏️ Write-Back Policy

CacheCore implements a write-back cache policy.

When the processor writes data into a cache line:

CPU Write
    ↓
Update Cache Data
    ↓
Set Dirty Bit

The corresponding main-memory location is not immediately updated.

Instead, the modified cache line is written back to main memory when it needs to be replaced.

Write-Back Flow

CPU Write
    │
    ▼
Update Cache
    │
    ▼
Dirty = 1
    │
    ▼
Cache Line Replacement
    │
    ▼
Write Modified Data
to Main Memory

This reduces unnecessary memory writes and can improve memory performance.

---

🏷️ Cache Arrays

Data Array

Stores the actual data present in each cache line.

Data Array
   │
   ├── Line 0
   ├── Line 1
   ├── Line 2
   ├── ...
   └── Line 15

Each cache line stores 32-bit data.

Tag Array

Stores the tag associated with each cache line.

The stored tag is compared against the tag extracted from the incoming address.

Valid Array

The valid bit indicates whether a cache line contains valid data.

Valid = 0 → Invalid Cache Line
Valid = 1 → Valid Cache Line

Dirty Array

The dirty bit indicates whether the cache line has been modified after being loaded from main memory.

Dirty = 0 → Cache line is clean
Dirty = 1 → Cache line contains modified data

---

⚙️ FSM-Based Controller

The cache controller uses a Finite State Machine to control the sequence of cache operations.

A typical operation flow is:

             ┌────────────┐
             │    IDLE    │
             └─────┬──────┘
                   │
                   ▼
             ┌────────────┐
             │   LOOKUP   │
             └─────┬──────┘
                   │
          ┌────────┴────────┐
          │                 │
        HIT               MISS
          │                 │
          ▼                 ▼
   ┌────────────┐    ┌────────────┐
   │ READ/WRITE │    │ CHECK DIRTY│
   └────────────┘    └─────┬──────┘
                           │
                    ┌──────┴──────┐
                    │             │
                  CLEAN         DIRTY
                    │             │
                    │             ▼
                    │      ┌────────────┐
                    │      │WRITE-BACK  │
                    │      └─────┬──────┘
                    │            │
                    └──────┬─────┘
                           ▼
                    ┌────────────┐
                    │    FILL    │
                    └─────┬──────┘
                          │
                          ▼
                    ┌────────────┐
                    │  COMPLETE  │
                    └────────────┘

The FSM makes multi-cycle cache operations easier to control and provides a structured way to handle cache misses and memory transactions.

---

💾 Main Memory

A simulated main memory is included for functional verification.

The main memory is used when:

- A cache miss occurs.
- A cache line needs to be filled.
- A dirty cache line needs to be written back.

Cache Miss
    ↓
Main Memory Read
    ↓
Cache Line Fill

For a dirty replacement:

Dirty Cache Line
      ↓
Write Back
      ↓
Main Memory

---

📊 Performance Monitoring

The design includes cache performance monitoring through hit/miss information.

Important performance parameters include:

- Cache hits
- Cache misses
- Hit/miss behavior during read operations
- Cache access efficiency

The hit information can be used to evaluate the effectiveness of the cache.

A commonly used metric is:

Hit Rate = Cache Hits / Total Cache Accesses

---

🔌 Module Structure

CacheCore/
│
├── Cache_Controller.v
├── FSM_Controller.v
├── Data_Array.v
├── Tag_Array.v
├── Valid_Array.v
├── Dirty_Array.v
├── Main_Memory.v
├── Performance_Counter.v
├── Cache_Controller_TB.v
│
└── README.md

«Rename the files in this section if your actual Vivado filenames are different.»

---

🛠️ Technologies Used

Technology| Purpose
Verilog HDL| RTL implementation
Xilinx Vivado| Design and simulation
Vivado Simulator| Functional verification
GitHub| Version control and project documentation

---

🧪 Verification

The cache controller was verified using a Verilog testbench in Xilinx Vivado.

The testbench applies different memory access patterns to verify:

- Cache initialization
- Read operations
- Write operations
- Cache hits
- Cache misses
- Tag comparison
- Valid-bit behavior
- Dirty-bit behavior
- Cache line replacement
- Write-back operation
- Main-memory interaction
- FSM state transitions
- Performance monitoring

---

📈 Expected Behavior

First Access

CPU Request
     ↓
Cache Miss
     ↓
Main Memory Access
     ↓
Cache Fill
     ↓
Data Returned

Repeated Access

CPU Request
     ↓
Tag Match
     ↓
Cache Hit
     ↓
Data Returned

Modified Cache Line

CPU Write
     ↓
Cache Updated
     ↓
Dirty = 1
     ↓
Replacement Required
     ↓
Write Back to Memory

---

🚀 Key Features

- ✅ Verilog RTL implementation
- ✅ FSM-based cache control
- ✅ Write-back cache architecture
- ✅ Dirty-bit management
- ✅ Tag comparison
- ✅ Valid-bit management
- ✅ Data array
- ✅ Tag array
- ✅ Main-memory interface
- ✅ Cache hit/miss detection
- ✅ Performance monitoring
- ✅ RTL simulation using Vivado

---

📚 Concepts Demonstrated

This project demonstrates practical knowledge of:

- Digital design
- Verilog HDL
- RTL design
- Cache memory architecture
- Cache hit/miss detection
- Address decoding
- Tag comparison
- FSM design
- Write-back cache policy
- Dirty-bit management
- Memory interfacing
- Sequential logic
- Combinational logic
- Hardware verification
- Performance monitoring

---

🔮 Future Enhancements

The project can be extended with:

- Multi-way set-associative cache
- Fully associative cache
- Configurable cache size
- Configurable block size
- LRU replacement policy
- AXI4-Lite interface
- Burst memory transfers
- Multiple cache levels
- Hardware FPGA implementation
- More detailed performance counters
- Automated verification using SystemVerilog
- Assertions and functional coverage

---

🎓 Project Significance

CacheCore provides practical experience in RTL design and computer architecture by combining cache-memory concepts with hardware control logic.

The project demonstrates how an FSM can coordinate cache operations while valid, tag, data, and dirty arrays maintain the state of cached information.

It is particularly relevant to VLSI RTL Design, Digital Design, Computer Architecture, and Semiconductor Design.

---


B.Tech — Electronics and Communication Engineering

Interests:
VLSI | RTL Design | Verilog | Digital Design | Computer Architecture

---

⭐ If you find this project useful, consider giving the repository a star!
