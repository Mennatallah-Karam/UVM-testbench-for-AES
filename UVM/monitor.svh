class aes_monitor extends uvm_monitor;
    `uvm_component_utils(aes_monitor)

    aes_sequence_item seq_item_inst;
    virtual intf mon_vif;

    // Sends observed transactions to subscribers (scoreboard, coverage, etc.)
    uvm_analysis_port #(aes_sequence_item) aes_analysis_port; 

    function new(string name = "aes_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction 

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual intf)::get(this, "", "my_vif", mon_vif))
            `uvm_fatal("build_phase", "AES MONITOR - Unable to get config interface");

        seq_item_inst = aes_sequence_item::type_id::create("seq_item_inst");
        aes_analysis_port = new("aes_analysis_port", this);

        $display("aes_monitor build");
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);

        forever begin
            repeat (2) @(negedge mon_vif.clk);
            if (mon_vif.flag) begin
                seq_item_inst.flag     = mon_vif.flag;
                seq_item_inst.data_in  = mon_vif.data_in;
                seq_item_inst.key_in   = mon_vif.key_in;
                $display("[AES_MON] Input captured: flag=%0d, data_in=%h, key_in=%h",
                         seq_item_inst.flag, seq_item_inst.data_in, seq_item_inst.key_in);
                //aes_analysis_port.write(seq_item_inst);
            end
            repeat (2) @(negedge mon_vif.clk);

            if (mon_vif.valid_out) begin
                seq_item_inst.valid_out = mon_vif.valid_out;
                seq_item_inst.data_out  = mon_vif.data_out;
                $display("[AES_MON] Output captured: valid_out=%0d, data_out=%h",
                         seq_item_inst.valid_out, seq_item_inst.data_out);
                aes_analysis_port.write(seq_item_inst);
            end
        end
    endtask
endclass
