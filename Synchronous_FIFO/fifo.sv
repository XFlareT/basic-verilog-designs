`timescale 1ns / 1ps

module fifo#(
    parameter DATA_WIDTH = 8,
    parameter FIFO_DEPTH = 8
)(
     input logic                   clk_i
    ,input logic                   rst_i
    
    ,input  logic                  wr_en_i
    ,input  logic [DATA_WIDTH-1:0] wr_data_i
    ,output logic                  full_o
    
    ,input  logic                  rd_en_i
    ,output logic [DATA_WIDTH-1:0] rd_data_o
    ,output logic                  empty_o
);

    localparam ADDRES_WIDTH = $clog2(FIFO_DEPTH);
    
    logic [DATA_WIDTH-1:0] fifo_mem [FIFO_DEPTH];
    
    logic [FIFO_DEPTH-1:0]   counter;
    logic [ADDRES_WIDTH-1:0] wptr, rptr;
    
    assign full_o  = (counter == FIFO_DEPTH);
    assign empty_o = (counter == 1'b0);
    
    initial begin
        wptr  = '0; rptr  = '0;
    end
    
    //Reset the write pointer to 0 if active high reset
    //When write enable is 1 and the FIFO is not full 
    //the carryout the write and increment write pointer
    always_ff @(posedge clk_i or posedge rst_i) begin
        if(rst_i)
            wptr <= 1'b0;
        else begin
            if(wr_en_i && ~full_o) begin
                fifo_mem[wptr] <= wr_data_i;
                wptr           <= wptr + 1'b1;
            end
        end
    end
    
    //Reset the read pointer to 0 if active high reset
    //When read enable is 1 and the FIFO is not full 
    //the carryout the read and increment read pointer
    always_ff @(posedge clk_i or posedge rst_i) begin
        if(rst_i)
            rptr <= 1'b0;
        else begin
            if(rd_en_i && ~empty_o) begin
                rd_data_o <= fifo_mem[rptr];
                rptr      <= rptr + 1'b1;
            end
        end
    end
    
    //Reset the counter to 0 if active high reset
    //When write enable = 1 and read enable = 0 then count is incremented 
    //When write enable = 0 and read enable = 1 then count is decremented
    always_ff @(posedge clk_i or posedge rst_i) begin
        if(rst_i)
            counter <= 1'b0;
        else begin
            case({wr_en_i, rd_en_i})
                2'b01:  if(!empty_o) counter <= counter - 1'b1;
                2'b10:  if(!full_o)  counter <= counter + 1'b1;
                default:             counter <= counter;
            endcase
        end 
    end
    
endmodule
