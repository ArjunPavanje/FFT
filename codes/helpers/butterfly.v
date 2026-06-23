module butterfly #(
    parameter A = 3,
    parameter B = 5
)(
    input clk, 
    input rst,
    input enable,
    input [A+B-1:0] in1_re,
    input [A+B-1:0] in1_im,
    input [A+B-1:0] in2_re,
    input [A+B-1:0] in2_im,
    output reg [A+B-1:0] out1_re,
    output reg [A+B-1:0] out1_im,
    output reg [A+B-1:0] out2_re,
    output reg [A+B-1:0] out2_im
);
    
    wire [A+B-1:0] sum_re, sum_im;
    wire [A+B-1:0] diff_re, diff_im;

    CMPLX_ADD #(.A(A), .B(B)) output_1(
        .in1_re(in1_re),
        .in1_im(in1_im),
        .in2_re(in2_re),
        .in2_im(in2_im),
        .out_re(sum_re),   
        .out_im(sum_im)
    );
    
    CMPLX_ADD #(.A(A), .B(B)) output_2(
        .in1_re(in1_re),
        .in1_im(in1_im),
        .in2_re(~in2_re+1'b1),
        .in2_im(~in2_im+1'b1),
        .out_re(diff_re),  
        .out_im(diff_im)
    );

    always @(*) begin
        if (rst) begin
            out1_re = 0;
            out1_im = 0;
            out2_re = 0;
            out2_im = 0;
        end else if (enable) begin
            out1_re = sum_re;
            out1_im = sum_im;
            out2_re = diff_re;
            out2_im = diff_im;
        end
    end

endmodule