# Synthesizable Watchdog Timer (WDT) in Verilog HDL

A modular, synthesizable **Watchdog Timer (WDT)** IP core implemented in Verilog HDL and verified in **AMD/Xilinx Vivado**. Designed as a hardware fail-safe mechanism for embedded systems and SoCs, this core monitors system health and generates a deterministic hardware reset (`wdt_rst`) if firmware hangs or fails to service ("kick") the timer within a configurable timeout window.

---

## Key Features

* **Modular RTL Hierarchy:** Partitioned into three dedicated sub-modules (`wdt_sync_edge_det`, `wdt_down_counter`, `wdt_rst_gen`) wrapped inside a top-level module (`watchdog_timer`) so the elaborated RTL schematic matches the architectural block diagram 1:1.
* **Metastability & Stuck-High Fault Protection:** Incorporates a 2-stage flip-flop synchronizer followed by a rising-edge detector (`0 -> 1`), ensuring asynchronous `kick` inputs are safely sampled and a crashed processor holding `kick = 1` cannot suppress a timeout reset.
* **Configurable Timing Parameters:** Parameterized `TIMEOUT_CYCLES` and `RST_PULSE_CYCLES` with automatic counter bit-width calculation via `$clog2`.
* **Reset Pulse Immunity:** Ignores incoming `kick` pulses while `wdt_rst` is asserted, guaranteeing a clean, full-width reset pulse for downstream system recovery.

---

## Repository Structure

```text
Watch_Dog_Timer/
├── rtl/
│   ├── top.v             # Top-level wrapper module (watchdog_timer)
│   ├── edge_detect.v     # Block 1: 2-stage synchronizer & rising-edge detector (wdt_sync_edge_det)
│   ├── down_counter.v    # Block 2: Parameterized down-counter & zero comparator (wdt_down_counter)
│   └── rst_pulse.v       # Block 3: Deterministic reset pulse generator (wdt_rst_gen)
├── tb/
│   └── tb.v              # 5-phase self-checking verification testbench (tb_watchdog_timer)
├── docs/
│   ├── block_diagram.png # Architectural block diagram
│   └── waveform.png      # Vivado behavioral simulation waveform
└── README.md
```

---

## Hardware Architecture

The design is divided into three sequential hardware stages:

1. **2-Stage Synchronizer & Edge Detector (`wdt_sync_edge_det`):**
   Synchronizes the external `kick` input into the `clk` domain using two cascaded flip-flops (`kick_sync_0`, `kick_sync_1`) and compares `kick_sync_1` against a delayed register (`kick_d`) to generate a single-cycle `kick_edge` pulse.
2. **Down-Counter Logic (`wdt_down_counter`):**
   Decrements `timeout_cnt` from `TIMEOUT_CYCLES` on every rising clock edge when `enable = 1`. Reloads to `TIMEOUT_CYCLES` whenever `kick_edge`, `!enable`, or active `wdt_rst` occurs. Asserts `timeout_trig` when `timeout_cnt == 0`.
3. **Reset Pulse Generator (`wdt_rst_gen`):**
   Latches `timeout_trig` and holds `wdt_rst` high for exactly `RST_PULSE_CYCLES` clock cycles using `rst_cnt`, feeding `wdt_rst` back to inhibit the down-counter until the reset pulse completes.

![Watchdog Timer Block Diagram](docs/block_diagram.png)

---

## Module Interface & Parameters

### Parameters (`watchdog_timer`)

| Parameter | Default | Description |
| :--- | :---: | :--- |
| `TIMEOUT_CYCLES` | `1000` | Number of `clk` cycles before timeout expiration |
| `RST_PULSE_CYCLES` | `8` | Duration (in `clk` cycles) for which `wdt_rst` remains asserted |

### Ports (`watchdog_timer`)

| Port | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 | Dedicated watchdog clock |
| `rst_n` | Input | 1 | Active-low asynchronous hardware reset |
| `enable` | Input | 1 | Active-high watchdog enable (`0` holds counter reloaded) |
| `kick` | Input | 1 | Periodic service ("pet") pulse from processor/firmware |
| `wdt_rst` | Output | 1 | Active-high system reset output pulse |

---

## Verification & Simulation

The testbench (`tb_watchdog_timer`) runs with `TIMEOUT_CYCLES = 20`, `RST_PULSE_CYCLES = 4`, and a `100 MHz` clock (`10 ns` period) across five verification phases:

1. **Phase 1 — Disabled State Check:** Verifies `wdt_rst` remains `0` and the timer stays inactive while `enable = 0`.
2. **Phase 2 — Normal Periodic Kicking:** Sends `kick` pulses every 12 clock cycles (prior to the 20-cycle timeout) to confirm continuous counter reloads without false resets.
3. **Phase 3 — Software Hang / Missed Kick:** Halts `kick` pulses, allows `timeout_cnt` to reach `0`, and verifies `wdt_rst` asserts for exactly `4` clock cycles (`40 ns`).
4. **Phase 4 — Stuck-High Fault Tolerance:** Holds `kick = 1` continuously to verify the edge detector triggers only once and still allows timeout recovery.
5. **Phase 5 — Reset Pulse Immunity:** Asserts `kick` mid-reset to confirm `wdt_rst` completes its full `RST_PULSE_CYCLES` width uninterrupted.

![Vivado Simulation Waveform](docs/waveform.png)

---

## How to Run Simulation

### Using AMD/Xilinx Vivado
1. Clone this repository:
   ```bash
   git clone [https://github.com/sandeep-gowravam/Watch_Dog_Timer.git](https://github.com/sandeep-gowravam/Watch_Dog_Timer.git)
   ```
2. Create a new RTL project in Vivado and add `top.v`, `edge_detect.v`, `down_counter.v`, and `rst_pulse.v` as **Design Sources**.
3. Add `tb.v` as a **Simulation Source**.
4. Click **Open Elaborated Design** under *RTL Analysis* to inspect the hierarchical block schematic.
5. Click **Run Simulation -> Run Behavioral Simulation**, then click **Run All (`F3`)** to execute all 5 verification phases through `$finish`.

### Using Icarus Verilog (`iverilog`)
```bash
iverilog -o wdt_sim.vvp rtl/top.v rtl/edge_detect.v rtl/down_counter.v rtl/rst_pulse.v tb/tb.v
vvp wdt_sim.vvp
gtkwave wdt_sim.vcd
```

---

## Author

**Gowravam Sandeep Kumar**  
* B.Tech in Electrical and Electronics Engineering (EEE), RGUKT Srikakulam  
* Focus Areas: Digital VLSI Design, RTL Verification, FPGA Prototyping, and Embedded Systems  
* Portfolio: [sites.google.com/view/sandeepgowravam](https://sites.google.com/view/sandeepgowravam)
