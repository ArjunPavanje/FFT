module SDF #(
    parameter A = 4,
    parameter B = 4,
    parameter N = 8,
    parameter DELAY_LINE_SIZE = 4
)(
    input clk,
    input [A+B-1:0] in_re, 
    input [A+B-1:0] in_im,  
    input rst,
    output [A+B-1:0] out_re,
    output [A+B-1:0] out_im
);
    localparam WIDTH = A+B;
    localparam HALF = N/2;
    reg bfly1_enable;
    reg mux1_enable, mux2_enable;
    integer i, count;
    wire [WIDTH-1:0] bfly1_in1_re, bfly1_in1_im;
    wire [WIDTH-1:0] bfly1_out1_re, bfly1_out1_im, bfly1_out2_re, bfly1_out2_im;
    wire [WIDTH-1:0] delay1_in_re, delay1_in_im;
    wire [WIDTH-1:0] stage1_out_re, stage1_out_im;

    SHIFT_REG #(.WIDTH(WIDTH), .SIZE(DELAY_LINE_SIZE)) delay_1 (
        .clk(clk),
        .rst(rst),
        .in_re(delay1_in_re),
        .in_im(delay1_in_im),
        .out_re(bfly1_in1_re),
        .out_im(bfly1_in1_im)
    );
    MUX #(.WIDTH(WIDTH)) mux_1 (
        .in1_re(bfly1_out1_re),
        .in1_im(bfly1_out1_im),
        .in2_re(bfly1_in1_re),
        .in2_im(bfly1_in1_im),
        .sel(mux1_enable),
        .out_re(stage1_out_re),
        .out_im(stage1_out_im) 
    );
    MUX #(.WIDTH(WIDTH)) mux_2 (
        .in1_re(bfly1_out2_re),
        .in1_im(bfly1_out2_im),
        .in2_re(in_re),
        .in2_im(in_im),
        .sel(mux2_enable),
        .out_re(delay1_in_re),
        .out_im(delay1_in_im) 
    );
    butterfly #(.A(A), .B(B)) stage_1 (
        .clk(clk),
        .rst(rst),
        .enable(bfly1_enable),
        .in1_re(bfly1_in1_re),
        .in1_im(bfly1_in1_im),
        .in2_re(in_re),
        .in2_im(in_im),
        .out1_re(bfly1_out1_re),
        .out1_im(bfly1_out1_im),
        .out2_re(bfly1_out2_re),
        .out2_im(bfly1_out2_im)    
    );
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            bfly1_enable <= 1;
            mux1_enable <= 0;
            mux2_enable <= 0;

            count <= 0;
        end
        else begin 
            if (count < DELAY_LINE_SIZE) begin 

                count <= count + 1;
            end
            if (count == DELAY_LINE_SIZE) begin
                // bfly1_enable <= ~bfly1_enable;
                mux1_enable <= ~mux1_enable;
                mux2_enable <= ~mux2_enable;

                count <= 1;
            end
        end
    end
    assign out_re = stage1_out_re;
    assign out_im = stage1_out_im;
endmodule