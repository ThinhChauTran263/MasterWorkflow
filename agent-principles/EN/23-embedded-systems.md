<!-- @principles-v2 @skill-23-embedded-systems -->
# 23 — Embedded Systems (Firmware / RTOS / Microcontrollers)
- **Experts & Techniques:** Elecia White (*Making Embedded Systems*: layered firmware design with drivers/HAL, careful datasheet reading, state machines, testing on real hardware), Jack Ganssle (reliable firmware engineering: watchdogs, hardware error handling, short ISRs, preventing memory bugs and stack overflow, designing for harsh conditions), ARM's official guides (Cortex-M: NVIC & interrupt priorities, CMSIS, memory map, MPU, low-power modes).
- **Core rules:**
  - **23#1 Limited resources are a hard constraint:** Know the exact Flash/RAM size and timing budget; avoid dynamic allocation (`malloc`) after initialization, avoid recursion, and monitor stack usage and firmware size.
  - **23#2 Short, safe ISRs & correct `volatile`:** An Interrupt Service Routine does only the minimum (clear flags, push data into a buffer/queue) and signals a task to process it; variables shared between ISR and main must be `volatile` and protected from race conditions (critical sections/atomics).
  - **23#3 No unbounded busy-waiting:** Every hardware wait loop must have a timeout; prefer interrupts/DMA over polling where appropriate; always enable the watchdog and never "feed" it when the system is hung.
  - **23#4 Abstract hardware through a HAL & tolerate faults:** Separate drivers/HAL from application logic so it can be tested on the host; correctly handle power loss mid-operation (safe flash writes, CRC), sensor failures, and restart states.
  - **23#5 Use the core's protection features:** set NVIC interrupt priorities deliberately, use CMSIS instead of raw register addresses, enable the MPU to catch stack overflow and stray writes, and enter low-power modes when idle (ARM Cortex-M guides).
- **Mandatory workflow:** Read the datasheet/reference manual and hardware schematics → determine memory, timing, and real-time requirements → design the HAL layer, state machines, and (if any) RTOS task partitioning with priorities → write unit tests for logic on the host (mock HAL) → build, flash, and run on a real board/device or hardware simulator → measure stack, RAM, and response time, and test fault scenarios (power loss, peripheral timeouts) → keep serial/logic analyzer logs as evidence.
- **23#QG Quality gates:** Firmware builds without warnings; runs stably on real hardware for long periods without hangs/unexpected resets; stack and RAM within budget (real measurements); every hardware wait has a timeout; watchdog works; stored data is not corrupted by power loss mid-operation.
- **Anti-patterns:** Long `delay`/busy-wait loops in an ISR or the main loop; omitting `volatile` for variables shared with an ISR; heavy `printf` or dynamic allocation inside an ISR; hardware wait loops without timeouts; disabling the watchdog to "stop resets"; hardcoded register addresses scattered around instead of using the HAL/CMSIS.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
