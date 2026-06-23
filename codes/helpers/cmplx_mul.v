module CMPLX_MUL #(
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
    FP_MUL #(.A1(A), .B1(B), .A2(A), .B2(B)) prod_re_re (
        .in1(in1_re),
        .in2(in2_re),
        .product(mul_re_re)
    );
    FP_MUL #(.A1(A), .B1(B), .A2(A), .B2(B)) prod_im_im (
        .in1(in1_im),
        .in2(in2_im),
        .product(mul_im_im)
    );
    FP_ADD #(.A1(A), .B1(B), .A2(A), .B2(B)) sum_re (
        .in1(mul_re_re),
        .in2(~mul_im_im+1'b1),
        .sum(out_re)
    );

    // Imaginary part
    FP_MUL #(.A1(A), .B1(B), .A2(A), .B2(B)) prod_re_im (
        .in1(in1_re),
        .in2(in2_im),
        .product(mul_re_im)
    );
    FP_MUL #(.A1(A), .B1(B), .A2(A), .B2(B)) prod_im_re (
        .in1(in1_im),
        .in2(in2_re),
        .product(mul_im_re)
    );
    FP_ADD #(.A1(A), .B1(B), .A2(A), .B2(B)) sum_im (
        .in1(mul_re_im),
        .in2(mul_im_re),
        .sum(out_im)
    );

    


endmodule