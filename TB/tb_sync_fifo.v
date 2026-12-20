`timescale 1ns/1ps
module tb_sync_fifo;
    reg clk=0, rst_n=0, wr_en=0, rd_en=0;
    reg [7:0] din=0;
    wire [7:0] dout;
    wire full, empty, overflow, underflow;
    wire [4:0] count;
    reg [7:0] expected [0:15];
    integer i;

    always #5 clk = ~clk;

    sync_fifo dut(.clk(clk), .rst_n(rst_n), .wr_en(wr_en), .rd_en(rd_en),
        .din(din), .dout(dout), .full(full), .empty(empty),
        .overflow(overflow), .underflow(underflow), .count(count));

    task tick;
        begin @(posedge clk); #1; end
    endtask

    initial begin
        $dumpfile("SIM/sync_fifo.vcd");
        $dumpvars(0, tb_sync_fifo);

        repeat (2) tick();
        rst_n=1; tick();
        if (!empty || full || count !== 0) $fatal(1,"Reset check failed");

        @(negedge clk); rd_en=1; tick(); rd_en=0;
        if (!underflow || count !== 0) $fatal(1,"Underflow check failed");

        for (i=0; i<16; i=i+1) begin
            @(negedge clk);
            wr_en=1; din=8'h40+i; expected[i]=8'h40+i;
            tick();
        end
        @(negedge clk); wr_en=0;
        if (!full || count !== 16) $fatal(1,"Full check failed");

        @(negedge clk); wr_en=1; din=8'hEE; tick(); wr_en=0;
        if (!overflow || count !== 16) $fatal(1,"Overflow check failed");

        for (i=0; i<16; i=i+1) begin
            @(negedge clk); rd_en=1; tick();
            if (dout !== expected[i])
                $fatal(1,"FIFO order error at %0d: got %h expected %h",i,dout,expected[i]);
        end
        @(negedge clk); rd_en=0;
        if (!empty || count !== 0) $fatal(1,"Drain check failed");

        @(negedge clk); wr_en=1; din=8'hA5; tick();
        @(negedge clk); wr_en=1; rd_en=1; din=8'h5A; tick();
        if (count !== 1 || dout !== 8'hA5)
            $fatal(1,"Simultaneous read/write check failed");

        @(negedge clk); wr_en=0; rd_en=0;
        $display("PASS: synchronous FIFO testbench completed successfully");
        $finish;
    end
endmodule
