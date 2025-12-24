class aes_sequence_1 extends uvm_sequence #(aes_sequence_item);
    `uvm_object_utils(aes_sequence_1)
    
    aes_sequence_item seq_item;
    uvm_sequence_item rsp;
    
    int num_directed_items = 10;
    int num_random_items = 50;
    
    function new(string name = "aes_sequence_1");
        super.new(name);
    endfunction
    
    task pre_body;
        seq_item = aes_sequence_item::type_id::create("seq_item");
    endtask
    
    task body;
        `uvm_info("AES_SEQ", "Starting AES sequence with directed and random items", UVM_MEDIUM)
        
        #100;
        send_directed_items(); 
        send_random_items();
        `uvm_info("AES_SEQ", "AES sequence completed", UVM_MEDIUM)
    endtask
    
    // Task for directed test cases
    task send_directed_items();
        `uvm_info("AES_SEQ", "Sending directed test items", UVM_MEDIUM)
        
        // Test case 1: Start with decrypt to verify monitor is working
        send_directed_item(128'h69c4e0d86a7b0430d8cdb78070b4c55a, 
                          128'h000102030405060708090a0b0c0d0e0f, 1, "Initial decrypt test");
        
        // Test case 2: Try encrypt with same known values
        send_directed_item(128'h00112233445566778899aabbccddeeff, 
                          128'h000102030405060708090a0b0c0d0e0f, 0, "NIST encrypt test");
        
        // Test case 3: Another decrypt to confirm pattern
        send_directed_item(128'h7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF, 
                          128'h7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF, 1, "Boundary decrypt test");
        
        // Test case 4: Another encrypt to confirm issue
        send_directed_item(128'hA5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5, 
                          128'h5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A, 0, "Pattern encrypt test");
        
        // Test case 5: All zeros decrypt
        send_directed_item(128'h0, 128'h0, 1, "All zeros decrypt");
        
        // Test case 6: All zeros encrypt  
        send_directed_item(128'h0, 128'h0, 0, "All zeros encrypt");
        
        // Test case 7: All ones decrypt
        send_directed_item(128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF, 
                          128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF, 1, "All ones decrypt");
        
        // Test case 8: All ones encrypt
        send_directed_item(128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF, 
                          128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF, 0, "All ones encrypt");
        
        // Test case 9: Walking 1s decrypt
        send_directed_item(128'h80000000000000000000000000000000, 
                          128'h0123456789ABCDEF0123456789ABCDEF, 1, "Walking 1 decrypt");
        
        // Test case 10: Walking 1s encrypt
        send_directed_item(128'h80000000000000000000000000000000, 
                          128'h0123456789ABCDEF0123456789ABCDEF, 0, "Walking 1 encrypt");
        
        // Test case 11: Sequential pattern decrypt
        send_directed_item(128'h0123456789ABCDEF0123456789ABCDEF, 
                          128'hFEDCBA9876543210FEDCBA9876543210, 1, "Sequential decrypt");
    endtask
    
    // Task for random test cases
    task send_random_items();
        `uvm_info("AES_SEQ", "Sending randomized test items", UVM_MEDIUM)
        
        repeat (num_random_items) begin
            start_item(seq_item);
            
            if (!seq_item.randomize() with {
                data_in dist { 
                    [128'h0 : 128'h00000000000000000000000000000FFF] := 20,
                    [128'h1000 : 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF] := 80 
                };
                
                key_in dist {
                    [128'h0 : 128'h00000000000000000000000000000FFF] := 30,
                    [128'h1000 : 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFF000] := 50,
                    [128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFF001 : 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF] := 20
                };
                
                flag dist { 0 := 50, 1 := 50 };
                
                if ($urandom_range(1,10) == 1) {
                    key_in == ~data_in;
                }
            }) begin
                `uvm_error("RANDOMIZE", "Randomization failed in aes_sequence_1 random phase");
            end
            
            $display("[aes_sequence_1] Random AES %s: data_in = %h, key_in = %h", 
                    (seq_item.flag ? "DECRYPT" : "ENCRYPT"), 
                    seq_item.data_in, seq_item.key_in);
            
            finish_item(seq_item);
            get_response(rsp);
        end
    endtask
    
    task send_directed_item(bit [127:0] data, bit [127:0] key, bit operation, string description);
        start_item(seq_item);
        
        seq_item.data_in = data;
        seq_item.key_in = key;  
        seq_item.flag = operation;
        
        $display("[aes_sequence_1] Directed AES %s (%s): data_in = %h, key_in = %h", 
                (seq_item.flag ? "DECRYPT" : "ENCRYPT"), 
                description,
                seq_item.data_in, seq_item.key_in);
        
        finish_item(seq_item);
        get_response(rsp);
        #50;
    endtask
    
endclass