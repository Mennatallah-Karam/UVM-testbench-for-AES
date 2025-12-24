module top;
    import uvm_pkg::*;
    import pack1::*;

    bit clk;
    intf #(128) in1(clk);  

    AES_wrapper #(128) dut (.bus(in1.DUT));

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        uvm_config_db#(virtual intf)::set(null, "uvm_test_top", "my_vif", in1);
        run_test("AES_test");
    end
endmodule
