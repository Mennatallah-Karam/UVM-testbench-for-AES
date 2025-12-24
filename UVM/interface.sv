interface intf #(parameter DATA_WIDTH = 128)(clk);
    input bit clk;
    logic                  rst_n;
    logic [DATA_WIDTH-1:0] data_in;
    logic [DATA_WIDTH-1:0] key_in;
    logic                  flag;      
    logic  [DATA_WIDTH-1:0] data_out;
    logic valid_out;

    modport DUT (input rst_n, data_in, key_in, flag, clk ,output data_out, valid_out);
    modport TEST (input clk ,data_out,valid_out,output rst_n, data_in, key_in, flag);   
endinterface