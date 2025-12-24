class my_subscriber extends uvm_subscriber#(aes_sequence_item);
    `uvm_component_utils(my_subscriber)
    
    aes_sequence_item seq_item_inst;
    uvm_analysis_imp #(aes_sequence_item, my_subscriber) my_analysis_imp;
    
    // Coverage variables
    int total_transactions;
    int encrypt_transactions;
    int decrypt_transactions;
    
    // Covergroup for AES functional coverage
    covergroup aes_coverage;
        // Coverage for operation type (encrypt vs decrypt)
        operation_type: coverpoint seq_item_inst.flag {
            bins encrypt = {0};
            bins decrypt = {1};
        }
        
        // Coverage for data input patterns
        data_input: coverpoint seq_item_inst.data_in {
            bins all_zeros    = {128'h0};
            bins all_ones     = {128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF};
            bins low_values   = {[128'h1 : 128'hFFF]};
            bins mid_values   = {[128'h1000 : 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF0]};
            bins high_values  = {[128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF1 : 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFE]};
            bins pattern_5A5A = {128'hA5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5};
            bins pattern_AA55 = {128'hAA55AA55AA55AA55AA55AA55AA55AA55};
        }
        
        // Coverage for key input patterns  
        key_input: coverpoint seq_item_inst.key_in {
            bins all_zeros    = {128'h0};
            bins all_ones     = {128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF};
            bins low_values   = {[128'h1 : 128'hFFF]};
            bins mid_values   = {[128'h1000 : 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF0]};
            bins high_values  = {[128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF1 : 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFE]};
            bins pattern_keys = {128'h5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A,
                               128'h000102030405060708090a0b0c0d0e0f,
                               128'hFEDCBA9876543210FEDCBA9876543210};
        }
        
        // Coverage for output data patterns
        data_output: coverpoint seq_item_inst.data_out {
            bins all_zeros    = {128'h0};
            bins all_ones     = {128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF};
            bins low_values   = {[128'h1 : 128'hFFF]};
            bins mid_values   = {[128'h1000 : 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF0]};
            bins high_values  = {[128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF1 : 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFE]};
        }
        
        // Coverage for valid output
        valid_output: coverpoint seq_item_inst.valid_out {
            bins valid = {1};
            bins invalid = {0};
        }
        
        // Cross coverage between operation type and data patterns
        op_data_cross: cross operation_type, data_input {
            // Ignore certain combinations if needed
            // ignore_bins ignore_decrypt_zeros = binsof(operation_type.decrypt) && binsof(data_input.all_zeros);
        }
        
        // Cross coverage between operation type and key patterns
        op_key_cross: cross operation_type, key_input;
        
        // Cross coverage for data input vs key input relationships
        data_key_cross: cross data_input, key_input {
            // Focus on specific interesting combinations
            bins same_pattern = binsof(data_input.all_zeros) && binsof(key_input.all_zeros) ||
                              binsof(data_input.all_ones) && binsof(key_input.all_ones) ||
                              binsof(data_input.pattern_5A5A) && binsof(key_input) intersect {128'h5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A};
        }
        
        // Coverage for encrypt-decrypt operations with same key
        encrypt_decrypt_sequence: coverpoint {seq_item_inst.flag, seq_item_inst.key_in} {
            wildcard bins encrypt_with_key = {1'b0, 128'h?};
            wildcard bins decrypt_with_key = {1'b1, 128'h?};
        }
        
    endgroup
    
    // Additional covergroup for corner cases
    covergroup aes_corner_cases;
        // Coverage for specific bit patterns in data
        data_bit_patterns: coverpoint seq_item_inst.data_in {
            bins alternating_bits = {128'hAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA,
                                   128'h55555555555555555555555555555555};
            bins boundary_values = {128'h7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF,
                                  128'h80000000000000000000000000000000};
            bins incremental = {128'h0123456789ABCDEF0123456789ABCDEF,
                              128'hFEDCBA9876543210FEDCBA9876543210};
        }
        
        // Coverage for key strength patterns
        key_strength: coverpoint seq_item_inst.key_in {
            bins weak_keys = {128'h0, 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF};
            bins semi_weak = {128'h0101010101010101FEFEFEFEFEFEFEFE,
                            128'h1F1F1F1F0E0E0E0EE1E1E1E1F1F1F1F1};
            bins strong_keys = {[128'h1000 : 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF0]};
        }
        
        // Cross coverage for corner cases
        corner_cross: cross data_bit_patterns, key_strength;
        
    endgroup
    
    function new(string name = "my_subscriber", uvm_component parent = null);
        super.new(name, parent);
        
        // Initialize coverage
        aes_coverage = new();
        aes_corner_cases = new();
        
        // Initialize counters
        total_transactions = 0;
        encrypt_transactions = 0;
        decrypt_transactions = 0;
    endfunction
    
    function void write(aes_sequence_item t);
        seq_item_inst = t;
        
        // Update transaction counters
        total_transactions++;
        if (seq_item_inst.flag == 0) begin
            encrypt_transactions++;
        end else begin
            decrypt_transactions++;
        end
        
        // Sample coverage
        aes_coverage.sample();
        aes_corner_cases.sample();
        
        `uvm_info("COVERAGE", $sformatf("Transaction #%0d: %s operation sampled for coverage", 
                 total_transactions, (seq_item_inst.flag ? "DECRYPT" : "ENCRYPT")), UVM_HIGH)
    endfunction
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        seq_item_inst = aes_sequence_item::type_id::create("seq_item_inst");
        my_analysis_imp = new("my_analysis_imp", this);
        `uvm_info("COVERAGE", "Coverage subscriber build phase completed", UVM_MEDIUM)
    endfunction
    
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction
    
    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
    endfunction
    
    function void start_of_simulation_phase(uvm_phase phase);
        super.start_of_simulation_phase(phase);
        `uvm_info("COVERAGE", "Starting AES functional coverage collection", UVM_LOW)
    endfunction
    
    task reset_phase(uvm_phase phase);
        super.reset_phase(phase);
    endtask
    
    task configure_phase(uvm_phase phase);
        super.configure_phase(phase);
    endtask
    
    task shutdown_phase(uvm_phase phase);
        super.shutdown_phase(phase);
    endtask
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        `uvm_info("COVERAGE", "Coverage subscriber run phase started", UVM_MEDIUM)
    endtask
    
    function void extract_phase(uvm_phase phase);
        super.extract_phase(phase);
    endfunction
    
    function void check_phase(uvm_phase phase);
        super.check_phase(phase);
    endfunction
    
    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        
        // Generate coverage report
        generate_coverage_report();
    endfunction
    
    function void final_phase(uvm_phase phase);
        super.final_phase(phase);
    endfunction
    
    // Function to generate comprehensive coverage report
    function void generate_coverage_report();
        real main_coverage, corner_coverage;
        
        // Get coverage percentages
        main_coverage = aes_coverage.get_inst_coverage();
        corner_coverage = aes_corner_cases.get_inst_coverage();
        
        `uvm_info("COVERAGE", "=================================================", UVM_LOW)
        `uvm_info("COVERAGE", "           AES FUNCTIONAL COVERAGE REPORT       ", UVM_LOW)
        `uvm_info("COVERAGE", "=================================================", UVM_LOW)
        
        `uvm_info("COVERAGE", $sformatf("Total Transactions Sampled: %0d", total_transactions), UVM_LOW)
        `uvm_info("COVERAGE", $sformatf("- Encrypt Operations: %0d (%.1f%%)", 
                 encrypt_transactions, 
                 total_transactions > 0 ? (real'(encrypt_transactions)/real'(total_transactions))*100.0 : 0.0), UVM_LOW)
        `uvm_info("COVERAGE", $sformatf("- Decrypt Operations: %0d (%.1f%%)", 
                 decrypt_transactions, 
                 total_transactions > 0 ? (real'(decrypt_transactions)/real'(total_transactions))*100.0 : 0.0), UVM_LOW)
        
        `uvm_info("COVERAGE", $sformatf("Main Coverage: %.2f%%", main_coverage), UVM_LOW)
        `uvm_info("COVERAGE", $sformatf("Corner Case Coverage: %.2f%%", corner_coverage), UVM_LOW)
        `uvm_info("COVERAGE", $sformatf("Overall Coverage: %.2f%%", (main_coverage + corner_coverage) / 2.0), UVM_LOW)
        
        // Coverage assessment
        if (main_coverage >= 95.0 && corner_coverage >= 85.0) begin
            `uvm_info("COVERAGE", "COVERAGE RESULT: *** EXCELLENT *** - Comprehensive coverage achieved", UVM_LOW)
        end else if (main_coverage >= 85.0 && corner_coverage >= 70.0) begin
            `uvm_info("COVERAGE", "COVERAGE RESULT: *** GOOD *** - Adequate coverage achieved", UVM_LOW)
        end else if (main_coverage >= 70.0) begin
            `uvm_info("COVERAGE", "COVERAGE RESULT: *** FAIR *** - Basic coverage achieved", UVM_LOW)
        end else begin
            `uvm_warning("COVERAGE", "COVERAGE RESULT: *** POOR *** - Insufficient coverage, more tests needed")
        end
        
        // Detailed coverage breakdown
        `uvm_info("COVERAGE", "=================================================", UVM_LOW)
        `uvm_info("COVERAGE", "Coverage Details:", UVM_MEDIUM)
        
        `uvm_info("COVERAGE", "=================================================", UVM_LOW)
        
        // Recommendations based on coverage
        if (main_coverage < 90.0) begin
            `uvm_info("COVERAGE", "RECOMMENDATIONS:", UVM_LOW)
            if (encrypt_transactions < decrypt_transactions * 0.8) begin
                `uvm_info("COVERAGE", "- Add more ENCRYPT test cases", UVM_LOW)
            end
            if (decrypt_transactions < encrypt_transactions * 0.8) begin
                `uvm_info("COVERAGE", "- Add more DECRYPT test cases", UVM_LOW)
            end
            `uvm_info("COVERAGE", "- Consider adding more edge case patterns", UVM_LOW)
            `uvm_info("COVERAGE", "- Increase random test iterations", UVM_LOW)
        end
    endfunction
    
    // Function to get current coverage statistics (for external queries)
    function void get_coverage_stats(output real main_cov, output real corner_cov, 
                                   output int total_trans, output int encrypt_count, output int decrypt_count);
        main_cov = aes_coverage.get_inst_coverage();
        corner_cov = aes_corner_cases.get_inst_coverage();
        total_trans = total_transactions;
        encrypt_count = encrypt_transactions;
        decrypt_count = decrypt_transactions;
    endfunction
    
endclass