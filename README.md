# Final Project: Digital Stopwatch & Timer on Basys 3

In this final lab project, we designed, simulated, and implemented a complete digital stopwatch and countdown timer system in Verilog on the Basys 3 FPGA board using a 1 Hz clock divider, LEDs, and a 4-digit seven-segment display.

## Rubric

| Item | Description | Value |
| ---- | ----------- | ----- |
| Simulation & Testbench | Passing all 9 testcases in Vivado behavioral simulation. | 60% |
| Code Quality | Clean, readable, and well-commented Verilog code. | 20% |
| Live Demo & Oral Report | Hardware demonstration and design walkthrough on the Basys 3 board. | 20% |

## Name

[Buraya kendi adınızı / ekip arkadaşınızın adını yazın]

## Summary

In this final project, our team built a fully functional **Digital Stopwatch & Timer** system on the Basys 3 FPGA board. During the first week of development, we initially implemented the `stopwatch` and `timer` modules using behavioral RTL logic (`always` blocks with registers) without instantiating external D flip-flop (`dff`) modules or chaining 6 individual DFFs. We tested this initial version in Vivado simulation and on the Basys 3 board, where it ran smoothly and passed all functional requirements.

Afterwards, in order to strictly meet the structural design requirements outlined in the project specification and appendix, we wrote a custom **D Flip-Flop (`dff`)** module with an asynchronous reset and refactored our counters to use 6 instantiated DFFs alongside explicit combinational next-state logic. We re-simulated and tested this updated structural implementation against `test.v` (passing all 9/9 testcases) and verified it on the physical Basys 3 hardware.

Through this two-stage process, we gained hands-on experience in:
* Comparing behavioral RTL modeling versus structural gate/flip-flop-level digital design in Verilog.
* Managing control signal priorities (`rst` > `load` > `en`) using nested conditional/multiplexer logic so the timer can be safely loaded while paused and halts cleanly at `0` without underflowing.
* Using enable gating (`sw_en = ~mode & run` and `tm_en = mode & run`) to isolate the stopwatch and timer counters so switching modes preserves the inactive counter's state.
* Bridging simulation and hardware synthesis with `` `ifndef SYNTHESIS `` to run fast 100 MHz clock ticks in Vivado while dividing down to a real-time 1 Hz clock on the FPGA.

## Lab Questions / Design Reflections

### Compare behavioral counter design versus structural D-FF instantiation in this project.
* **Behavioral Design:** Uses high-level `always @(posedge clk or posedge rst)` procedural blocks with arithmetic operators (`+ 1`, `- 1`), making the code shorter, faster to write, and easier to read.
* **Structural D-FF Design:** Explicitly instantiates 6 `dff` primitives and computes each flip-flop's `D` input via combinational logic (such as XOR toggle patterns or MUX trees), giving direct visibility into the exact hardware registers and next-state routing synthesized on the FPGA.

### Which method did your team find easier, and why?
Our team found the **behavioral implementation** easier to write and debug initially because control priorities (`rst`, `load`, `en`) and modulo-60 rollover conditions map naturally to `if-else` statements. However, building the **structural 6-DFF version** helped us clearly visualize how each bit's next state is driven into individual flip-flops at every clock edge.

### What key hardware considerations were required to make the system work reliably on the Basys 3 board?
1. **Asynchronous Reset (`posedge rst`):** Since the system runs at 1 Hz (one tick per second), an asynchronous reset ensures pressing `btnC` resets both counters immediately rather than waiting up to a full second for the next rising clock edge.
2. **Enable Gating (`mode` & `run`):** Masking `run` (`sw[1]`) with `mode` (`sw[0]`) prevents both counters from counting simultaneously in the background when the user switches between Stopwatch and Timer modes.
3. **Zero-Lock & Priority Logic:** Placing `load` (`sw[2]`) ahead of `en` in the timer allows setting a new countdown value while paused, while checking `cnt != 6'd0` prevents the down-counter from wrapping around from `0` to `63`.
