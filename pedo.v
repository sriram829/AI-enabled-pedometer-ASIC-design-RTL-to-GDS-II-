`timescale 1ns/1ps

module pedometer_top (
    input  wire        clk,
    input  wire        rst_n,
    input  wire signed [15:0] acc_x,
    input  wire signed [15:0] acc_y,
    input  wire signed [15:0] acc_z,
    output reg  [15:0] step_count,
    output reg         artifact_flag
);

    // ------------------------------------------------------------
    // 1) ABS function (NC-Verilog compatible)
    // ------------------------------------------------------------
    function [15:0] abs16;
        input signed [15:0] val;
        begin
            if (val < 0)
                abs16 = -val;
            else
                abs16 = val;
        end
    endfunction

    wire [15:0] x_abs = abs16(acc_x);
    wire [15:0] y_abs = abs16(acc_y);
    wire [15:0] z_abs = abs16(acc_z);

    // ------------------------------------------------------------
    // 2) Magnitude approximation (alpha max + beta min)
    // ------------------------------------------------------------
    reg [15:0] max_xy, min_xy, mag_xy;
    reg [15:0] max_total, min_total, mag_total;

    always @(*) begin
        if (x_abs > y_abs) begin
            max_xy = x_abs; 
            min_xy = y_abs;
        end else begin
            max_xy = y_abs;
            min_xy = x_abs;
        end

        mag_xy = max_xy + (min_xy >> 2) + (min_xy >> 3);
    end

    always @(*) begin
        if (mag_xy > z_abs) begin
            max_total = mag_xy;
            min_total = z_abs;
        end else begin
            max_total = z_abs;
            min_total = mag_xy;
        end

        mag_total = max_total + (min_total >> 2) + (min_total >> 3);
    end

    // ------------------------------------------------------------
    // 3) 8-tap moving average filter (NC-Verilog memory)
    // ------------------------------------------------------------
    reg [15:0] buffer [7:0];    // Verilog-2001 memory OK
    reg [19:0] accumulator;
    reg [2:0]  ptr;

    integer k; // declared at module-level (NC-Verilog requirement)

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            accumulator <= 0;
            ptr <= 0;
            for (k = 0; k < 8; k = k + 1)
                buffer[k] <= 16'd0;
        end else begin
            accumulator <= accumulator + mag_total - buffer[ptr];
            buffer[ptr] <= mag_total;
            ptr <= ptr + 1;
        end
    end

    wire [15:0] smooth_data = accumulator >> 3;

    // ------------------------------------------------------------
    // 4) Step detection with gait regularity filtering
    // ------------------------------------------------------------
    parameter THRESHOLD = 16'd1200;
    parameter MIN_TIME  = 16'd6400;
    parameter VAR_LIMIT = 16'd3200;

    reg [15:0] timer;
    reg [15:0] last_step_interval;
    reg threshold_crossed;

    reg [15:0] deviation;   // must be declared outside always block

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            step_count <= 16'd0;
            timer <= 16'd0;
            last_step_interval <= 16'd0;
            threshold_crossed <= 1'b0;
            artifact_flag <= 1'b0;
        end else begin

            // Timer counts inter-step interval
            if (timer < 16'hFFFF)
                timer <= timer + 1;

            // Rising over-threshold edge
            if (smooth_data > THRESHOLD && !threshold_crossed) begin
                threshold_crossed <= 1'b1;

                if (timer > MIN_TIME) begin

                    // |current - last|
                    if (timer > last_step_interval)
                        deviation = timer - last_step_interval;
                    else
                        deviation = last_step_interval - timer;

                    // Regularity check
                    if (deviation < VAR_LIMIT) begin
                        step_count <= step_count + 1;
                        artifact_flag <= 1'b0;
                    end else begin
                        artifact_flag <= 1'b1;
                    end

                    last_step_interval <= timer;
                    timer <= 0;
                end

            end else if (smooth_data < THRESHOLD) begin
                threshold_crossed <= 1'b0;
            end

        end
    end

endmodule
