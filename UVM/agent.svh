class AES_agent extends uvm_agent;
  `uvm_component_utils(AES_agent)

  aes_driver       drv_inst;
  aes_monitor     mon_inst;   
  my_sequencer    seqr_inst;

  virtual interface intf agent_vif;

  uvm_analysis_port #(aes_sequence_item) my_analysis_port;

  function new(string name = "AES_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual intf)::get(this, "", "my_vif", agent_vif))
      `uvm_fatal("build_phase", "AES_agent - Unable to get config interface");

    drv_inst  = aes_driver   ::type_id::create("drv_inst", this);
    mon_inst  = aes_monitor ::type_id::create("mon_inst", this);
    seqr_inst = my_sequencer::type_id::create("seqr_inst", this);

    my_analysis_port = new("my_analysis_port", this);

    uvm_config_db#(virtual intf)::set(this, "drv_inst", "my_vif", agent_vif);
    uvm_config_db#(virtual intf)::set(this, "mon_inst", "my_vif", agent_vif);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    mon_inst.aes_analysis_port.connect(my_analysis_port);
    drv_inst.my_seq_item_port.connect(seqr_inst.my_seq_item_export);
  endfunction

endclass
