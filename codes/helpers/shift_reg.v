module SHIFT_REG #(
    parameter WIDTH = 8, 
    parameter SIZE = 4
)(
    input clk,
    input rst,
    input [WIDTH-1:0] in_re,
    input [WIDTH-1:0] in_im,
    output [WIDTH-1:0] out_re,
    output [WIDTH-1:0] out_im
);
    
reg [WIDTH-1:0] delay_buffer_re [0:SIZE];
reg [WIDTH-1:0] delay_buffer_im [0:SIZE];
integer i;
always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < SIZE; i = i + 1) begin
                delay_buffer_re[i] <= 0;
                delay_buffer_im[i] <= 0;
            end
            // out_re <= 0;
            // out_im <= 0;
        end else begin
            // out_re <= delay_buffer_re[SIZE-1];
            // out_im <= delay_buffer_im[SIZE-1];
            for (i = SIZE-1; i > 0; i = i - 1) begin
                delay_buffer_re[i] <= delay_buffer_re[i-1];
                delay_buffer_im[i] <= delay_buffer_im[i-1];
            end
            delay_buffer_re[0] <= in_re;
            delay_buffer_im[0] <= in_im;
        end
    end
    assign out_re = delay_buffer_re[SIZE-1];
    assign out_im = delay_buffer_im[SIZE-1];
endmodule