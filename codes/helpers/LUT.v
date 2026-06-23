module LUT #(
    parameter A = 3,
    parameter B = 5
)(
    input [5:0] index,
    output reg [A+B-1:0] out_re,
    output reg [A+B-1:0] out_im
);

always @(*) begin
    case(index)
        6'd0: begin
            out_re = 8'h20;
            out_im = 8'h00;
        end
        6'd1: begin
            out_re = 8'h17;
            out_im = 8'he9;
        end
        6'd2: begin
            out_re = 8'h00;
            out_im = 8'he0;
        end
        6'd3: begin
            out_re = 8'he9;
            out_im = 8'he9;
        end
        6'd4: begin
            out_re = 8'he0;
            out_im = 8'h00;
        end
        6'd5: begin
            out_re = 8'he9;
            out_im = 8'h17;
        end
        6'd6: begin
            out_re = 8'h00;
            out_im = 8'h20;
        end
        6'd7: begin
            out_re = 8'h17;
            out_im = 8'h17;
        end
    endcase
end
endmodule
