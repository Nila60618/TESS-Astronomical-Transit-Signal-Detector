module transit_detector (
    input clk,
    input reset,
    input sample_valid,
    input [11:0] brightness,
    input [15:0] sample_index,

    output reg event_valid,
    output reg [15:0] event_start,
    output reg [15:0] event_duration
);

    parameter THRESHOLD = 12'd1898;
    parameter MIN_DURATION = 16'd30;

    reg [15:0] low_count;

    always @(posedge clk) begin

        if (reset) begin
            low_count <= 0;
            event_valid <= 0;
            event_start <= 0;
            event_duration <= 0;
        end

        else begin

            event_valid <= 0;

            if (sample_valid) begin

                if (brightness < THRESHOLD) begin

                    if (low_count == 0)
                        event_start <= sample_index;

                    low_count <= low_count + 1;

                end

                else begin

                    if (low_count >= MIN_DURATION) begin
                        event_valid <= 1;
                        event_duration <= low_count;
                    end

                    low_count <= 0;

                end
            end
        end
    end

endmodule