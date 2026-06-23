// 2x1 mux with a select line 
module MUX #(
    parameter WIDTH = 8
)(
    input wire [WIDTH-1:0] in1_re,
    input wire [WIDTH-1:0] in1_im,
    input wire [WIDTH-1:0] in2_re,
    input wire [WIDTH-1:0] in2_im,
    input wire sel,
    output wire [WIDTH-1:0] out_re,
    output wire [WIDTH-1:0] out_im
);
    assign out_re = sel ? in1_re : in2_re;
    assign out_im = sel ? in1_im : in2_im;
endmodule