`timescale 1ns / 1ps

module FFT #(
    parameter A = 4,
    parameter B = 4,
    parameter N = 8
)(
    input  wire clk,
    input  wire rst,
    input  wire valid_in,        
    input  wire [A+B-1:0] in,
    output wire valid_out,       
    output wire [A+B-1:0] out_re,          
    output wire [A+B-1:0] out_im
);

    localparam WIDTH  = A + B;
    localparam LOG_N  = 3;   


    wire [WIDTH-1:0] sdf1_out_re, sdf1_out_im;
    wire [WIDTH-1:0] sdf2_in_re,  sdf2_in_im;
    wire [WIDTH-1:0] sdf2_out_re, sdf2_out_im;
    wire [WIDTH-1:0] sdf3_in_re,  sdf3_in_im;

    // (bit-reversed) FFT output 
    wire [WIDTH-1:0] raw_re, raw_im;

    integer count;
    wire rst_2 = rst || (count == 3);

    //  Valid-signal shift register                                       
    //  Delays valid_in by N-1 clock cycles to properly align with the    
    //  first valid sample emerging from the SDF pipeline.                
    reg [N-2:0] valid_sr; // Decreased depth by 1
    always @(posedge clk or posedge rst) begin
        if (rst)
            valid_sr <= {(N-1){1'b0}};
        else
            valid_sr <= {valid_sr[N-3:0], valid_in}; 
    end
    wire valid_raw = valid_sr[N-2]; 

    //  SDF pipeline 
    SDF #(
        .A(A), .B(B), .N(N), .DELAY_LINE_SIZE(4)
    ) sdf_1 (
        .clk(clk), .in_re(in), .in_im({WIDTH{1'b0}}), .rst(rst),
        .out_re(sdf1_out_re), .out_im(sdf1_out_im)
    );

    mul_unit_1 #(.A(A), .B(B)) multiplier_1 (
        .in_re(sdf1_out_re), .in_im(sdf1_out_im), .clk(clk), .rst(rst),
        .out_re(sdf2_in_re), .out_im(sdf2_in_im)
    );

    SDF #(
        .A(A), .B(B), .N(N), .DELAY_LINE_SIZE(2)
    ) sdf_2 (
        .clk(clk), .in_re(sdf2_in_re), .in_im(sdf2_in_im), .rst(rst_2),
        .out_re(sdf2_out_re), .out_im(sdf2_out_im)
    );

    mul_unit_2 #(.A(A), .B(B)) multiplier_2 (
        .in_re(sdf2_out_re), .in_im(sdf2_out_im), .clk(clk), .rst(rst),
        .out_re(sdf3_in_re), .out_im(sdf3_in_im)
    );


    SDF #(
        .A(A), .B(B), .N(N), .DELAY_LINE_SIZE(1)
    ) sdf_3 (
        .clk(clk), .in_re(sdf3_in_re), .in_im(sdf3_in_im), .rst(rst_2),
        .out_re(raw_re), .out_im(raw_im)   
    );

    // Reorder buffer                                                    
    reorder_buffer #(
        .WIDTH (WIDTH),
        .N     (N),
        .LOG_N (LOG_N)
    ) u_reorder (
        .clk      (clk),
        .rst      (rst),
        .valid_in (valid_raw),   
        .in_re    (raw_re),
        .in_im    (raw_im),
        .valid_out(valid_out),   
        .out_re   (out_re),
        .out_im   (out_im)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) count <= 0;
        else     count <= count + 1;
    end

endmodule