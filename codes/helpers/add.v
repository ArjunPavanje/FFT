module FP_ADD #(
    parameter A1 = 3,
    parameter B1 = 14,
    parameter A2 = 5,
    parameter B2 = 12,
    parameter MAX_INT = (A1 > A2) ? A1 : A2,
    parameter MAX_FRAC = (B1 > B2) ? B1 : B2,
    parameter WIDTH = MAX_INT + MAX_FRAC
)(
    // Declaring inputs as 'signed' allows automatic sign-extension
    input signed [A1+B1-1:0] in1,
    input signed [A2+B2-1:0] in2,
    output signed [WIDTH-1:0] sum
);
    // 1. Automatic Sign Extension to the new WIDTH
    wire signed [WIDTH-1:0] in1_ext = in1; 
    wire signed [WIDTH-1:0] in2_ext = in2;
    
    // 2. Arithmetic left shift aligns the fractional parts (no {0{}} bugs!)
    wire signed [WIDTH-1:0] in1_aligned = in1_ext <<< (MAX_FRAC - B1);
    wire signed [WIDTH-1:0] in2_aligned = in2_ext <<< (MAX_FRAC - B2);
    
    // 3. Add
    assign sum = in1_aligned + in2_aligned;

endmodule