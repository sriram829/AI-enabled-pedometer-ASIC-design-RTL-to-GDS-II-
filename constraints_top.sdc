# ============================================================
#   SDC Constraints for pedometer_top
# ============================================================

# --- Clock (32.768 kHz = period 30517 ns) ---
create_clock -name clk -period 30517 [get_ports clk]

# Clock waveform (optional)
set_clock_transition -rise 0.8 [get_clocks clk]
set_clock_transition -fall 0.8 [get_clocks clk]

# --- Uncertainty ---
set_clock_uncertainty 0.01 [get_clocks clk]

# --- Reset input delay (async reset) ---
set_input_delay  -max 1.0 -clock [get_clocks clk] [get_ports rst_n]

# --- Accelerometer inputs ---
set_input_delay  -max 1.0 -clock [get_clocks clk] [get_ports {acc_x acc_y acc_z}]

# --- Outputs ---
set_output_delay -max 1.0 -clock [get_clocks clk] [get_ports {step_count artifact_flag}]
