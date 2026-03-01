`timescale 1ns/1ps

module tb_fifo();

    // Parameters
    parameter DATA_WIDTH = 8;
    parameter FIFO_DEPTH = 8;
    parameter CLK_PERIOD = 10;
    
    // Signals
    logic                   clk;
    logic                   rst;
    logic                   wr_en;
    logic [DATA_WIDTH-1:0]  wr_data;
    logic                   full;
    logic                   rd_en;
    logic [DATA_WIDTH-1:0]  rd_data;
    logic                   empty;
    
    // Clock generation
    always #(CLK_PERIOD/2) clk = ~clk;
    
    // DUT instantiation
    fifo #(
         .DATA_WIDTH(DATA_WIDTH)
        ,.FIFO_DEPTH(FIFO_DEPTH)
    ) dut (
        .clk_i      (clk)
        ,.rst_i     (rst)
        ,.wr_en_i   (wr_en)
        ,.wr_data_i (wr_data)
        ,.full_o    (full)
        ,.rd_en_i   (rd_en)
        ,.rd_data_o (rd_data)
        ,.empty_o   (empty)
    );
    

    initial begin
        init_signals();
        reset_dut();
        
        write();
        read();
        
        for(int i =0;i<FIFO_DEPTH*2;i=i+1)begin
            write();
        end
        
        for(int i = 0;i<FIFO_DEPTH;i=i+1)begin
            read();
        end
        
        for(int i =0;i<FIFO_DEPTH+1;i=i+1)begin
            write();
        end
        
        for(int i = 0;i<FIFO_DEPTH+2;i=i+1)begin
            read();
        end
        
        #(CLK_PERIOD*2) $finish;
    end
    
    
    // Tasks
    //Initialization all signals
    task init_signals();
        clk     <= 0;
        rst     <= 0;
        wr_en   <= 0;
        wr_data <= 0;
        rd_en   <= 0;
    endtask
    
    //Write random unsigned value
    task write();
        @(posedge clk);
        wr_en   <= 1'b1;
        rd_en   <= 1'b0;
        wr_data <= $urandom;
    endtask
    
    //Read value from FIFO
    task read();
        @(posedge clk);
        wr_en   <= 1'b0;
        rd_en   <= 1'b1;
    endtask
    
    //Reset
    task reset_dut();
        rst <= 1;
        repeat(3) @(negedge clk);
        rst <= 0;
    endtask
    
   //Basic properties
   assert property (@(posedge clk) 
        full && wr_en |=> $stable(dut.wptr)
    ) else begin
        $error("Error at %t. Write when FIFO full", $time() );
    end
    
    assert property (@(posedge clk) 
        empty && rd_en |=> $stable(dut.fifo_mem[dut.rptr])
    ) else begin
        $error("Error at %t. Read when FIFO empty", $time() );
    end
    
    assert property (@(posedge clk) 
        ~(empty && full)
    ) else begin
        $error("Error at %t. Empty and full active at the same time", $time() );
    end
    
endmodule