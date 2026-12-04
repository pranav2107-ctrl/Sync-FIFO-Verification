// Parameterized Synchronous FIFO
// Author: Bapanapalle Pranav (24BVD0210)
module sync_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 4
) (
    input                   clk,
    input                   rst,
    input                   wr_en,
    input                   rd_en,
    input  [DATA_WIDTH-1:0] data_in,
    output reg [DATA_WIDTH-1:0] data_out,
    output                  full,
    output                  empty
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [1:0] wr_ptr, rd_ptr;   // 2-bit pointers wrap naturally for DEPTH = 4
    reg [2:0] count;            // number of valid entries

    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_ptr   <= 0;
            rd_ptr   <= 0;
            count    <= 0;
            data_out <= 0;
        end
        else begin
            // Simultaneous read and write
            if (wr_en && !full && rd_en && !empty) begin
                mem[wr_ptr] <= data_in;
                wr_ptr      <= wr_ptr + 1;
                data_out    <= mem[rd_ptr];
                rd_ptr      <= rd_ptr + 1;
                count       <= count;       // count unchanged
            end
            // Write only
            else if (wr_en && !full) begin
                mem[wr_ptr] <= data_in;
                wr_ptr      <= wr_ptr + 1;
                count       <= count + 1;
            end
            // Read only
            else if (rd_en && !empty) begin
                data_out    <= mem[rd_ptr];
                rd_ptr      <= rd_ptr + 1;
                count       <= count - 1;
            end
        end
    end
endmodule
