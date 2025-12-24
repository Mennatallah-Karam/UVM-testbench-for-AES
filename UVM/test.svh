class AES_test extends uvm_test;
  `uvm_component_utils(AES_test)

  AES_env        env;
  aes_sequence_1 aes_seq;

  virtual interface intf config_virtual;

  function new(string name = "AES_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction  

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    env     = AES_env       ::type_id::create("env", this);
    aes_seq = aes_sequence_1::type_id::create("aes_seq");

    if (!uvm_config_db#(virtual intf)::get(this, "", "my_vif", config_virtual))
      `uvm_fatal("build_phase", "TEST - Unable to get config");

    uvm_config_db#(virtual intf)::set(this, "env.aes_agent_inst", "my_vif", config_virtual);

    $display("AES_test build");
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);

    phase.raise_objection(this);
    fork
     aes_seq.start(env.aes_agent_inst.seqr_inst);  
     @(posedge config_virtual.clk); 
    join
    phase.drop_objection(this);

    $display("AES_test run");
  endtask

endclass
