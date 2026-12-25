`timescale 1ns/1ps

module tb;

    reg clk;
    reg reset;
    reg sample_valid;

    reg [11:0] brightness;
    reg [15:0] sample_index;

    wire event_valid;
    wire [15:0] event_start;
    wire [15:0] event_duration;

    // Updated dataset: 16,171 samples
    reg [11:0] samples [0:16170];

    integer i;
    integer event_count;

    // Instantiate detector
    transit_detector dut (
        .clk(clk),
        .reset(reset),
        .sample_valid(sample_valid),
        .brightness(brightness),
        .sample_index(sample_index),
        .event_valid(event_valid),
        .event_start(event_start),
        .event_duration(event_duration)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        sample_valid = 0;
        brightness = 0;
        sample_index = 0;
        event_count = 0;

        // Load actual MATLAB-generated TESS samples
        $readmemh("tess_samples.mem", samples);

        $display("--------------------------------");
        $display("TESS TRANSIT DETECTOR SIMULATION");
        $display("--------------------------------");

        // Reset detector
        #20;
        reset = 0;

        // Process all 16,171 samples
        for (i = 0; i < 16171; i = i + 1) begin

            @(negedge clk);

            brightness = samples[i];
            sample_index = i;
            sample_valid = 1;

            @(posedge clk);
            #1;

            if (event_valid) begin

                event_count = event_count + 1;

                $display("EVENT DETECTED!");
                $display("Start index: %d", event_start);
                $display("Duration: %d samples",
                         event_duration);

                $display("-------------------------------");

            end

        end

        // Flush a possible event at end of dataset
        @(negedge clk);

        brightness = 12'd4095;
        sample_index = 16'd16171;
        sample_valid = 1;

        @(posedge clk);
        #1;

        if (event_valid) begin

            event_count = event_count + 1;

            $display("EVENT DETECTED!");
            $display("Start index: %d", event_start);
            $display("Duration: %d samples",
                     event_duration);

        end

        // Final results
        $display("--------------------------------");
        $display("SIMULATION SUMMARY");
        $display("Total samples processed: %d", 16171);
        $display("Total events detected: %d", event_count);
        $display("--------------------------------");

        if (event_count == 0)
            $display("No qualifying events detected.");
        else
            $display("Transit-like events detected.");

        $display("Simulation completed.");

        $finish;

    end

endmodule