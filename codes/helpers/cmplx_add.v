module CMPLX_ADD #(
    parameter A = 3,
    parameter B = 5
)(
    input [A+B-1:0] in1_re,
    input [A+B-1:0] in1_im,
    input [A+B-1:0] in2_re,
    input [A+B-1:0] in2_im,
    output [A+B-1:0] out_re,
    output [A+B-1:0] out_im
);
    wire [A+B-1:0] mul_re_re, mul_im_im, mul_re_im, mul_im_re;

    // Real part
    FP_ADD #(.A1(A), .B1(B), .A2(A), .B2(B)) sum_re (
        .in1(in1_re),
        .in2(in2_re),
        .sum(out_re)
    );

    // Imaginary part
    FP_ADD #(.A1(A), .B1(B), .A2(A), .B2(B)) sum_im (
        .in1(in1_im),
        .in2(in2_im),
        .sum(out_im)
    );

endmodule