`timescale 1ns/1ps
module bench_source (
    input wire clk, input wire cold, input wire motor_step, input wire reverse,
    input wire camera_request, input wire short_read, input wire downstream_take,
    output wire [1:0] ab, output wire index,
    output wire exposure, output wire camera_ready,
    output reg valid, output reg [7:0] frame, output reg tail,
    output wire [2:0] tail_offset, output wire [7:0] tail_word
);
    reg [3:0] position;
    reg [2:0] remaining;
    reg [7:0] sequence;
    reg current_short;
    reg [2:0] tail_index;
    assign ab = position[1:0] ^ (position[1:0] >> 1);
    assign index = position == 0;
    assign exposure = remaining == 4 || remaining == 3;
    assign camera_ready = remaining == 0 && !valid;
    assign tail_offset = tail_index;
    assign tail_word = {frame[4:0],tail_index} ^ 8'h93;
    always @(posedge clk) begin
        if (cold) begin
            position <= 0;
            remaining <= 0;
            sequence <= 0;
            frame <= 0;
            current_short <= 0;
            valid <= 0;
            tail <= 0;
            tail_index <= 0;
        end else begin
            if (motor_step)
                position <= reverse ? position - 1'b1 : position + 1'b1;
            if (valid && downstream_take) begin
                if (tail && tail_index != 2)
                    tail_index <= tail_index + 1'b1;
                else
                    valid <= 0;
            end
            if (camera_request && camera_ready) begin
                remaining <= 5;
                current_short <= short_read;
                sequence <= sequence + 1'b1;
            end else if (remaining != 0) begin
                remaining <= remaining - 1'b1;
                if (remaining == (current_short ? 2 : 3)) begin
                    remaining <= 0;
                    valid <= 1;
                    frame <= sequence;
                    tail <= !current_short;
                    tail_index <= 0;
                end
            end
        end
    end
endmodule
