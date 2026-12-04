// Self-checking SystemVerilog testbench for sync_fifo
// Golden reference model: SystemVerilog queue
// Author: Bapanapalle Pranav (24BVD0210)
`timescale 1ns/1ps
module tb_fifo;
    logic       clk, rst, wr_en, rd_en;
    logic [7:0] data_in, data_out;
    logic       full, empty;
    int         error_count;
    bit   [7:0] q [$];          // Golden reference model (SV queue)

    // DUT instantiation
    sync_fifo uut (
        .clk(clk), .rst(rst),
        .wr_en(wr_en), .rd_en(rd_en),
        .data_in(data_in), .data_out(data_out),
        .full(full), .empty(empty)
    );

    always #5 clk = ~clk;       // 10 ns clock period

    // --- Write task ---
    task write_data(input [7:0] din);
        begin
            @(posedge clk);
            if (!full) begin
                wr_en   = 1;
                rd_en   = 0;
                data_in = din;
                q.push_back(din);       // mirror write into reference model
                $display("WROTE: %0d", din);
            end
            else begin
                $display("WRITE BLOCKED: FIFO FULL");
            end
            @(posedge clk);
            wr_en = 0;
        end
    endtask

    // --- Read task (self-checking) ---
    task read_data();
        bit [7:0] exp;
        bit       did_read;
        begin
            did_read = 0;
            @(posedge clk);
            if (!empty) begin
                wr_en    = 0;
                rd_en    = 1;
                exp      = q.pop_front();   // expected value from reference model
                did_read = 1;
            end
            else begin
                $display("READ BLOCKED: FIFO EMPTY");
            end
            @(posedge clk); #1;
            rd_en = 0;
            if (did_read) begin
                if (data_out == exp)
                    $display("READ CORRECT: Got %0d", data_out);
                else begin
                    $display("ERROR: Expected %0d but Got %0d", exp, data_out);
                    error_count++;
                end
            end
        end
    endtask

    // --- SVA: flag assertions ---
    property no_write_when_full;
        @(posedge clk) full |-> !wr_en;
    endproperty
    assert property (no_write_when_full);

    property no_read_when_empty;
        @(posedge clk) empty |-> !rd_en;
    endproperty
    assert property (no_read_when_empty);

    // --- Functional coverage ---
    covergroup fifo_cg @(posedge clk);
        coverpoint full;
        coverpoint empty;
    endgroup
    fifo_cg cg = new();

    // --- Main stimulus ---
    initial begin
        clk = 0; rst = 1;
        wr_en = 0; rd_en = 0;
        data_in = 0; error_count = 0;
        $display("===== FINAL TEST START =====");
        #10 rst = 0;

        // Normal writes and reads
        write_data(10);
        write_data(20);
        write_data(30);
        read_data();
        read_data();
        read_data();
        read_data();    // underflow attempt (FIFO empty)

        // Fill FIFO, then attempt overflow
        write_data(11);
        write_data(22);
        write_data(33);
        write_data(44);
        write_data(55); // overflow attempt (FIFO full, depth = 4)

        // Drain FIFO completely
        read_data();
        read_data();
        read_data();
        read_data();

        // Second round with different data
        write_data(231);
        write_data(124);
        write_data(156);
        write_data(28);
        write_data(77); // overflow attempt

        read_data();
        read_data();
        read_data();
        read_data();
        read_data();    // underflow attempt

        // Final verdict
        if (error_count == 0)
            $display("PASS: FIFO working correctly");
        else
            $display("FAIL: %0d errors found", error_count);

        $display("===== TEST END =====");
        $finish;
    end
endmodule
