module mul_unit_1 #(
    parameter A = 3,
    parameter B = 5 
)(
    input [A+B-1:0] in_re,
    input [A+B-1:0] in_im,
    input clk,
    input rst,
    output reg [A+B-1:0] out_re,   
    output reg [A+B-1:0] out_im    
);
    integer count;
    reg [5:0] LUT_index;           

    wire [A+B-1:0] lut_re, lut_im, prod_re, prod_im;

    always @(posedge clk) begin
        if (rst) begin
            count <= 0;
        end else if (count == 13) begin
            count <= 6;
        end else begin
            count <= count + 1;
        end
    end

    LUT #(
        .A(A),
        .B(B)
    ) lut (
        .index(LUT_index),
        .out_re(lut_re), 
        .out_im(lut_im) 
    );

    CMPLX_MUL #(.A(A), .B(B)) cmplx_mul (
        .in1_re(in_re),
        .in1_im(in_im),
        .in2_re(lut_re), 
        .in2_im(lut_im), 
        .out_re(prod_re),
        .out_im(prod_im)
    );

    always @(*) begin 
        LUT_index = 6'd0;
        out_re = in_re;
        out_im = in_im;

        case (count)
            6, 7, 8, 9, 10: begin 
                out_re = in_re;
                out_im = in_im;
            end
            11: begin
                LUT_index = 6'd1;
                out_re = prod_re; 
                out_im = prod_im;
            end
            12: begin
                LUT_index = 6'd2;
                out_re = prod_re; 
                out_im = prod_im;
            end 
            13: begin
                LUT_index = 6'd3;
                out_re = prod_re; 
                out_im = prod_im;
            end 
            default: begin
                out_re = in_re;
                out_im = in_im;
            end
        endcase
    end
endmodule