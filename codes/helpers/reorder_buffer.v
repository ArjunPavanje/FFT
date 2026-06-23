// reorder_buffer.v
//
// Reorders a block of N samples from bit-reversed order to natural order.
//
// DIF SDF FFT produces output k in position bit_rev(k).  This module
// writes incoming sample i into buf[ bit_rev(i) ] so that a sequential
// read of buf[0..N-1] yields X(0), X(1), ..., X(N-1).
//
// Ping-pong architecture: one buffer is written while the other is read,
// so the reordered block is available immediately after the write phase
// completes (1-cycle pipeline latency to start the first output).
//
// Ports
//   valid_in  – high for exactly N consecutive cycles carrying raw FFT outputs
//   valid_out – high for N consecutive cycles carrying the reordered block

`timescale 1ns / 1ps

module reorder_buffer #(
    parameter WIDTH = 16,
    parameter N     = 8,
    parameter LOG_N = 3     // must equal $clog2(N); hardcoded for N=8
)(
    input  wire             clk,
    input  wire             rst,
    input  wire             valid_in,
    input  wire [WIDTH-1:0] in_re,
    input  wire [WIDTH-1:0] in_im,
    output reg              valid_out,
    output reg  [WIDTH-1:0] out_re,
    output reg  [WIDTH-1:0] out_im
);

    // ------------------------------------------------------------------ //
    //  Ping-pong memory                                                   //
    // ------------------------------------------------------------------ //
    reg [WIDTH-1:0] buf_re [0:1][0:N-1];
    reg [WIDTH-1:0] buf_im [0:1][0:N-1];

    reg             wr_sel;           // which buffer is being written
    reg [LOG_N-1:0] wr_cnt;           // write-address counter (0 → N-1)

    reg             rd_sel;           // which buffer is being read
    reg [LOG_N-1:0] rd_cnt;           // read-address counter  (0 → N-1)
    reg             rd_active;        // read phase in progress

    // ------------------------------------------------------------------ //
    //  Bit-reversal function                                              //
    //  Example (LOG_N=3): bit_rev(3'b001) = 3'b100 (1 → 4)             //
    // ------------------------------------------------------------------ //
    function automatic [LOG_N-1:0] bit_rev;
        input [LOG_N-1:0] x;
        integer j;
        begin
            bit_rev = {LOG_N{1'b0}};
            for (j = 0; j < LOG_N; j = j + 1)
                bit_rev[j] = x[LOG_N - 1 - j];
        end
    endfunction

    integer k;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_sel    <= 1'b0;
            wr_cnt    <= {LOG_N{1'b0}};
            rd_sel    <= 1'b1;          // starts on the "other" buffer (empty)
            rd_cnt    <= {LOG_N{1'b0}};
            rd_active <= 1'b0;
            valid_out <= 1'b0;
            out_re    <= {WIDTH{1'b0}};
            out_im    <= {WIDTH{1'b0}};
            for (k = 0; k < N; k = k + 1) begin
                buf_re[0][k] <= {WIDTH{1'b0}};
                buf_re[1][k] <= {WIDTH{1'b0}};
                buf_im[0][k] <= {WIDTH{1'b0}};
                buf_im[1][k] <= {WIDTH{1'b0}};
            end
        end else begin

            // ==============================================================
            //  READ SIDE — evaluated first so write side can re-assert
            //  rd_active when both sides complete on the same clock edge.
            // ==============================================================
            if (rd_active) begin
                out_re    <= buf_re[rd_sel][rd_cnt];
                out_im    <= buf_im[rd_sel][rd_cnt];
                valid_out <= 1'b1;
                if (rd_cnt == N - 1) begin
                    rd_cnt    <= {LOG_N{1'b0}};
                    rd_active <= 1'b0;   // write side may override this below
                end else begin
                    rd_cnt <= rd_cnt + 1'b1;
                end
            end else begin
                valid_out <= 1'b0;
            end

            // ==============================================================
            //  WRITE SIDE — evaluated second.
            //  Non-blocking assignments here are the LAST ones for rd_active /
            //  rd_sel / rd_cnt so they take precedence over the read side when
            //  a new block completes on the same edge the previous read ends.
            // ==============================================================
            if (valid_in) begin
                // Write at bit-reversed address so sequential read gives
                // natural frequency order.
                buf_re[wr_sel][bit_rev(wr_cnt)] <= in_re;
                buf_im[wr_sel][bit_rev(wr_cnt)] <= in_im;

                if (wr_cnt == N - 1) begin
                    wr_cnt    <= {LOG_N{1'b0}};
                    // Hand the just-completed buffer to the read side.
                    rd_sel    <= wr_sel;
                    rd_cnt    <= {LOG_N{1'b0}};
                    rd_active <= 1'b1;    // overrides any clear from read side
                    wr_sel    <= ~wr_sel; // flip to the other (now idle) buffer
                end else begin
                    wr_cnt <= wr_cnt + 1'b1;
                end
            end

        end // else not rst
    end // always

endmodule