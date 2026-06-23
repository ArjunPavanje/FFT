`timescale 1ns / 1ps

module tb_FFT();

    `include "params.vh"
    parameter A = `A;
    parameter B = `B;

    parameter N = 8;
    localparam WIDTH = A + B;
    localparam MAX_SAMPLES = 16384; 

    reg clk;
    reg rst;
    reg valid_in;
    reg [WIDTH-1:0] in;

    wire [WIDTH-1:0] out_re;
    wire [WIDTH-1:0] out_im;
    wire valid_out;

    FFT #(
        .A(A), .B(B), .N(N)
    ) uut (
        .clk      (clk),
        .rst      (rst),
        .valid_in (valid_in),
        .in       (in),
        .valid_out(valid_out),
        .out_re   (out_re),
        .out_im   (out_im)
    );

    // 10 ns period (100 MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    //  Stream Buffer & File IO Setup 
    reg [WIDTH-1:0] in_buffer [0:MAX_SAMPLES-1];
    integer         file_sizes [1:5];
    integer         out_fds [1:5];
    integer         total_samples;

    integer f, i;
    integer fd_in, status;
    reg [WIDTH-1:0] test_val;
    reg [8*100:1]   filename; 

    initial begin
        total_samples = 0;

        // Read all 5 input CSV files into the streamable buffer
        for (f = 1; f <= 5; f = f + 1) begin
            if (f == 1) filename = "../inputs/input_1.csv";
            else if (f == 2) filename = "../inputs/input_2.csv";
            else if (f == 3) filename = "../inputs/input_3.csv";
            else if (f == 4) filename = "../inputs/input_4.csv";
            else if (f == 5) filename = "../inputs/input_5.csv";

            fd_in = $fopen(filename, "r");
            if (fd_in == 0) begin
                $display("ERROR: Could not open %s", filename);
                $finish;
            end

            file_sizes[f] = 0;
            
            // Read until End Of File
            while (!$feof(fd_in)) begin
                status = $fscanf(fd_in, "%h", test_val);
                if (status == 1) begin
                    in_buffer[total_samples] = test_val;
                    total_samples = total_samples + 1;
                    file_sizes[f] = file_sizes[f] + 1;
                end
            end
            $fclose(fd_in);
            $display("Loaded %0d samples from %s", file_sizes[f], filename);
            
        end

        // Open all 5 output CSV files ahead of time
        for (f = 1; f <= 5; f = f + 1) begin
            if (f == 1) filename = "../outputs/output_1.csv";
            else if (f == 2) filename = "../outputs/output_2.csv";
            else if (f == 3) filename = "../outputs/output_3.csv";
            else if (f == 4) filename = "../outputs/output_4.csv";
            else if (f == 5) filename = "../outputs/output_5.csv";

            out_fds[f] = $fopen(filename, "w");
            if (out_fds[f] == 0) begin
                $display("ERROR: Could not create output file %s", filename);
                $finish;
            end
        end

        // Initialize DUT
        in       = 0;
        valid_in = 0;

        @(posedge clk) rst = 1;
        #20;
        @(posedge clk) rst = 0;

        // Stream the entire buffer back-to-back every cycle 
        $display("\n--- Starting Continuous Stream ---");
        for (i = 0; i < total_samples; i = i + 1) begin
            @(posedge clk);
            in       = in_buffer[i];
            valid_in = 1'b1;
        end

        // Flush the pipeline
        @(posedge clk);
        valid_in = 1'b0;
        in       = 0;

        // Wait enough cycles for all blocks to drain (Latency + Margin)
        for (i = 0; i < 3*N; i = i + 1) begin
            @(posedge clk);
        end

        #50;
        $display("--- Simulation Complete. All outputs written successfully. ---");
        $finish;
    end

    //  Monitors valid_out and writes to the corresponding file 
    integer current_out_file = 1;
    integer current_out_count = 0;

    always @(posedge clk) begin
        if (valid_out && current_out_file <= 5) begin

            $fdisplay(out_fds[current_out_file], "%h,%h", out_re, out_im);
            
            current_out_count = current_out_count + 1;

            // If we've written the exact number of samples that were in the input file:
            if (current_out_count == file_sizes[current_out_file]) begin
                $display("Finished writing %0d samples to output_%0d.csv", current_out_count, current_out_file);
                $fclose(out_fds[current_out_file]);
                current_out_file = current_out_file + 1;
                current_out_count = 0;
            end
        end
    end

    // VCD Dump                                                          //
    initial begin
        $dumpfile("fft_tb.vcd");
        $dumpvars(0, tb_FFT);
    end

endmodule