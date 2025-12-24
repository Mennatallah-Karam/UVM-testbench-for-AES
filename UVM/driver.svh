class aes_driver extends uvm_driver #(aes_sequence_item);
    `uvm_component_utils(aes_driver)

    aes_sequence_item seq_item_inst;
    virtual intf drv_vif;
    uvm_seq_item_pull_port #(aes_sequence_item, aes_sequence_item) my_seq_item_port;

    function new(string name = "aes_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction 

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual intf)::get(this, "", "my_vif", drv_vif))
            `uvm_fatal("build_phase", "AES DRIVER - Unable to get config interface");

        seq_item_inst = aes_sequence_item::type_id::create("seq_item_inst");
        my_seq_item_port = new("my_seq_item_port", this);
        $display("aes_driver build");
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        drv_vif.rst_n <= 0;
        repeat (3) @(posedge drv_vif.clk);
        drv_vif.rst_n <= 1;

        forever begin
            my_seq_item_port.get_next_item(seq_item_inst);

            repeat (2) @(posedge drv_vif.clk);
            drv_vif.data_in <= seq_item_inst.data_in;
            drv_vif.key_in  <= seq_item_inst.key_in;
            drv_vif.flag    <= seq_item_inst.flag;

            repeat (2) @(posedge drv_vif.clk);
            my_seq_item_port.item_done(seq_item_inst);
            $display("[aes_driver] Sent: flag=%0d, data_in=%h, key_in=%h",
                     seq_item_inst.flag, seq_item_inst.data_in, seq_item_inst.key_in);
        end
    endtask
endclass
