`timescale 1ns/1ps

module tb_pedometer;

    // ------------------------------------------------------------
    // DUT I/O
    // ------------------------------------------------------------
    reg clk;
    reg rst_n;
    reg signed [15:0] acc_x;
    reg signed [15:0] acc_y;
    reg signed [15:0] acc_z;

    wire [15:0] step_count;
    wire        artifact_flag;

    // ------------------------------------------------------------
    // Instantiate DUT
    // ------------------------------------------------------------
    pedometer_top DUT (
        .clk(clk),
        .rst_n(rst_n),
        .acc_x(acc_x),
        .acc_y(acc_y),
        .acc_z(acc_z),
        .step_count(step_count),
        .artifact_flag(artifact_flag)
    );

    // ------------------------------------------------------------
    // 32.768 kHz Clock Generation
    // Period = 30517 ns ? Half period ˜ 15258 ns
    // ------------------------------------------------------------
    always #15258 clk = ~clk;

    // Simulation variables
    integer i;
    real t;
    real rad;

    // ------------------------------------------------------------
    // Testbench Behavior
    // ------------------------------------------------------------
    initial begin
        $display("==========================================================");
        $display("     Smart Pedometer ASIC Verification (NC-Verilog)       ");
        $display("==========================================================");

        // Initialize
        clk   = 1'b0;
        rst_n = 1'b0;

        acc_x = 16'sd0;
        acc_y = 16'sd0;
        acc_z = 16'sd0;

        #100000;     // allow system to settle
        rst_n = 1'b1;

        // --------------------------------------------------------
        // PHASE 1: Regular Walking (clean rhythmic 2 Hz waveform)
        // --------------------------------------------------------
        $display("[%0t] Phase 1: Regular Walking...", $time);

        for (i = 0; i < 120000; i = i + 1) begin
            t = i * 0.01;                    // parametric time
            rad = 2.0 * 3.14159 * 0.1 * t;   // 0.1 Hz ? scaled for step detection
            acc_z = $rtoi(2000.0 * $sin(rad));
            acc_x = 16'sd0;
            acc_y = 16'sd0;
            @(posedge clk);
        end

        $display("[%0t] Steps Counted = %d", $time, step_count);

        // --------------------------------------------------------
        // PHASE 2: Irregular random motion (noise)
        // --------------------------------------------------------
        $display("[%0t] Phase 2: Irregular Noise...", $time);

        for (i = 0; i < 80000; i = i + 1) begin
            acc_z = $random % 3000;   // random noise
            acc_x = 16'sd0;
            acc_y = 16'sd0;
            @(posedge clk);
        end

        $display("[%0t] Final Step Count    = %d", $time, step_count);
        $display("[%0t] Artifact Flag State = %b", $time, artifact_flag);

        $finish;
    end

    // ------------------------------------------------------------
    // VCD Dump for GTKWave
    // ------------------------------------------------------------
    initial begin
        $dumpfile("pedometer.vcd");
        $dumpvars(0, tb_pedometer);
    end

endmodule
