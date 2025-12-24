class my_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(my_scoreboard)
    
    aes_sequence_item seq_item_inst;
    uvm_analysis_imp #(aes_sequence_item, my_scoreboard) my_analysis_imp;
    
    // Counters for tracking results
    int success_count;
    int failure_count;
    int total_transactions;
    int encrypt_count;
    int decrypt_count;
    
    // Expected transaction count
    int expected_transactions = 60;  // 10 directed + 50 random
    
    // Arrays to store failure details for debugging
    string failure_details[$];
    
    function new(string name = "my_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        // Initialize counters
        success_count = 0;
        failure_count = 0;
        total_transactions = 0;
        encrypt_count = 0;
        decrypt_count = 0;
    endfunction
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        seq_item_inst = aes_sequence_item::type_id::create("seq_item_inst");
        my_analysis_imp = new("my_analysis_imp", this);
        `uvm_info("SCOREBOARD", "Scoreboard build phase completed", UVM_MEDIUM)
    endfunction
    
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction
    
    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
    endfunction
    
    function void start_of_simulation_phase(uvm_phase phase);
        super.start_of_simulation_phase(phase);
        `uvm_info("SCOREBOARD", "Starting AES verification with scoreboard", UVM_LOW)
    endfunction
    
    task reset_phase(uvm_phase phase);
        super.reset_phase(phase);
        // Reset counters on reset
        success_count = 0;
        failure_count = 0;
        total_transactions = 0;
        encrypt_count = 0;
        decrypt_count = 0;
        failure_details.delete();
        `uvm_info("SCOREBOARD", "Scoreboard counters reset", UVM_MEDIUM)
    endtask
    
    task configure_phase(uvm_phase phase);
        super.configure_phase(phase);
    endtask
    
    task shutdown_phase(uvm_phase phase);
        super.shutdown_phase(phase);
    endtask
    
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        `uvm_info("SCOREBOARD", "Scoreboard run phase started", UVM_MEDIUM)
    endtask
    
    function void extract_phase(uvm_phase phase);
        super.extract_phase(phase);
    endfunction
    
    function void check_phase(uvm_phase phase);
        super.check_phase(phase);
    endfunction
    
    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        
        // Generate comprehensive test report
        generate_test_report();
    endfunction
    
    function void final_phase(uvm_phase phase);
        super.final_phase(phase);
    endfunction
    
    function void write(aes_sequence_item t);
        integer fd;              // file descriptor
        logic [127:0] exp_out;   // expected output from Python
        string operation_type;
        string failure_msg;
        
        seq_item_inst = t;
        total_transactions++;
        
        // Count operation types
        if (seq_item_inst.flag == 0) begin
            encrypt_count++;
            operation_type = "ENCRYPT";
        end else begin
            decrypt_count++;
            operation_type = "DECRYPT";
        end
        
        `uvm_info("SCOREBOARD", $sformatf("Processing %s operation #%0d (Total: %0d, E:%0d, D:%0d)", 
                  operation_type, total_transactions, total_transactions, encrypt_count, decrypt_count), UVM_HIGH)
        
        // Write input data and key to key.txt
        fd = $fopen("E:/Verification_SH/AES/AES-Verilog-main/key.txt", "w");
        if (fd == 0) begin
            `uvm_fatal("FILE_ERROR", "Failed to open key.txt for writing")
        end
        $fdisplay(fd, "%032h", seq_item_inst.data_in);
        $fdisplay(fd, "%032h", seq_item_inst.key_in);
        $fdisplay(fd, "%0d", seq_item_inst.flag);  // Include flag for Python script
        $fclose(fd);
        
        // Run the python script that reads key.txt and writes output.txt
        // Adjust python interpreter path if needed
        $system("python E:/Verification_SH/AES/AES-Verilog-main/key.py");
        
        // Read the expected output from output.txt
        fd = $fopen("E:/Verification_SH/AES/AES-Verilog-main/output.txt", "r");
        if (fd == 0) begin
            `uvm_fatal("FILE_ERROR", "Failed to open output.txt for reading")
        end
        void'($fscanf(fd, "%032h", exp_out));
        $fclose(fd);
        
        // Compare outputs
        if (exp_out === seq_item_inst.data_out) begin
            success_count++;
            `uvm_info("SCOREBOARD", 
                     $sformatf("[SUCCESS #%0d] %s: OUT=%032h, EXP=%032h", 
                              success_count, operation_type, 
                              seq_item_inst.data_out, exp_out), UVM_LOW)
            $display("[SUCCESS], OUT IS %032h and EXP OUT IS %032h", 
                    seq_item_inst.data_out, exp_out);
        end else begin
            failure_count++;
            
            // Create detailed failure message
            failure_msg = $sformatf("Failure #%0d: %s operation - Data_in=%032h, Key_in=%032h, Actual=%032h, Expected=%032h",
                                   failure_count, operation_type, seq_item_inst.data_in, 
                                   seq_item_inst.key_in, seq_item_inst.data_out, exp_out);
            failure_details.push_back(failure_msg);
            
            `uvm_error("SCOREBOARD", 
                      $sformatf("[FAILURE #%0d] %s: OUT=%032h, EXP=%032h", 
                               failure_count, operation_type, 
                               seq_item_inst.data_out, exp_out))
            $display("[FAILURE], OUT IS %032h and EXP OUT IS %032h", 
                    seq_item_inst.data_out, exp_out);
        end
        
        // Progress reporting every 10 transactions
        if (total_transactions % 10 == 0) begin
            `uvm_info("SCOREBOARD", 
                     $sformatf("Progress: %0d transactions processed (%0d pass, %0d fail) - E:%0d, D:%0d", 
                              total_transactions, success_count, failure_count, encrypt_count, decrypt_count), UVM_MEDIUM)
        end
        
        // Check if we're missing expected transactions
        if (total_transactions == expected_transactions) begin
            `uvm_info("SCOREBOARD", "All expected transactions received!", UVM_LOW)
        end
    endfunction
    
    // Function to generate comprehensive test report
    function void generate_test_report();
        real pass_percentage;
        integer i;
        
        `uvm_info("SCOREBOARD", "=================================================", UVM_LOW)
        `uvm_info("SCOREBOARD", "           AES VERIFICATION TEST REPORT          ", UVM_LOW)
        `uvm_info("SCOREBOARD", "=================================================", UVM_LOW)
        
        if (total_transactions > 0) begin
            pass_percentage = (real'(success_count) / real'(total_transactions)) * 100.0;
        end else begin
            pass_percentage = 0.0;
        end
        
        `uvm_info("SCOREBOARD", $sformatf("Total Transactions    : %0d", total_transactions), UVM_LOW)
        `uvm_info("SCOREBOARD", $sformatf("Successful Tests      : %0d", success_count), UVM_LOW)
        `uvm_info("SCOREBOARD", $sformatf("Failed Tests          : %0d", failure_count), UVM_LOW)
        `uvm_info("SCOREBOARD", $sformatf("Pass Percentage       : %.2f%%", pass_percentage), UVM_LOW)
        
        // Test result summary
        if (failure_count == 0 && total_transactions > 0) begin
            `uvm_info("SCOREBOARD", "TEST RESULT: *** PASS *** All tests passed!", UVM_LOW)
        end else if (total_transactions == 0) begin
            `uvm_warning("SCOREBOARD", "TEST RESULT: *** NO TESTS *** No transactions received")
        end else begin
            `uvm_error("SCOREBOARD", $sformatf("TEST RESULT: *** FAIL *** %0d out of %0d tests failed", 
                                               failure_count, total_transactions))
        end
        
        // Detailed failure report if any failures occurred
        if (failure_count > 0) begin
            `uvm_info("SCOREBOARD", "=================================================", UVM_LOW)
            `uvm_info("SCOREBOARD", "              FAILURE DETAILS                   ", UVM_LOW)
            `uvm_info("SCOREBOARD", "=================================================", UVM_LOW)
            
            for (i = 0; i < failure_details.size(); i++) begin
                `uvm_info("SCOREBOARD", failure_details[i], UVM_LOW)
            end
        end
        
        `uvm_info("SCOREBOARD", "=================================================", UVM_LOW)
        
        // Additional statistics
        if (total_transactions > 0) begin
            `uvm_info("SCOREBOARD", "Additional Statistics:", UVM_MEDIUM)
            `uvm_info("SCOREBOARD", $sformatf("- Average processing: %.2f transactions/test", 
                                             real'(total_transactions)), UVM_MEDIUM)
            if (success_count > 0) begin
                `uvm_info("SCOREBOARD", $sformatf("- Success rate: %0d/%0d", 
                                                 success_count, total_transactions), UVM_MEDIUM)
            end
        end
    endfunction
    
    // Function to get current statistics (can be called from test)
    function void get_stats(output int total, output int pass, output int fail);
        total = total_transactions;
        pass = success_count;
        fail = failure_count;
    endfunction
    
    // Function to print current status (useful for debugging)
    function void print_current_status();
        `uvm_info("SCOREBOARD", $sformatf("Current Status - Total: %0d, Pass: %0d, Fail: %0d", 
                                         total_transactions, success_count, failure_count), UVM_LOW)
    endfunction
    
endclass