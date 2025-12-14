# =============================================================
# Clock Tree Synthesis Script — Pedometer ASIC (90nm)
# =============================================================

# --- 2W2S Non-Default Routing Rule for Clock Nets ---
add_ndr \
    -width  {Metal1 0.24 Metal2 0.28 Metal3 0.28 Metal4 0.28 Metal5 0.28 Metal6 0.28 Metal7 0.28 Metal8 0.88 Metal9 0.88} \
    -spacing {Metal1 0.24 Metal2 0.28 Metal3 0.28 Metal4 0.28 Metal5 0.28 Metal6 0.28 Metal7 0.28 Metal8 0.8 Metal9 0.8} \
    -name 2w2s

# --- Routing Type for Clock Tree ---
create_route_type \
    -name clkroute \
    -non_default_rule 2w2s \
    -bottom_preferred_layer Metal5 \
    -top_preferred_layer    Metal6

# --- Apply to Trunk and Leaf Nets ---
set_ccopt_property route_type clkroute -net_type trunk
set_ccopt_property route_type clkroute -net_type leaf

# --- Allowed Clock Cells ---
set_ccopt_property buffer_cells   {CLKBUFX6 CLKBUFX8 CLKBUFX12}
set_ccopt_property inverter_cells {CLKINVX6 CLKINVX8 CLKINVX12}
set_ccopt_property clock_gating_cells {TLATNTSCA*}

# --- Generate CCOpt Spec ---
create_ccopt_clock_tree_spec -file ccopt.spec
source ccopt.spec

# --- Build Clock Tree ---
ccopt_design -cts

# --- Reports ---
report_ccopt_clock_trees -file clk_trees.rpt
report_ccopt_skew_groups -file skew_groups.rpt

# --- Save the Design ---
saveDesign DBS/cts.enc