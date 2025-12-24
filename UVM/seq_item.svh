class aes_sequence_item extends uvm_sequence_item;
    `uvm_object_utils(aes_sequence_item)

    function new(string name = "aes_sequence_item");
        super.new(name);
    endfunction 

    rand  logic                   rst_n;      
    rand  logic [127:0]           data_in;    
    rand  logic [127:0]           key_in;     
    rand  logic                   flag;       
    logic [127:0]                 data_out; 
    logic                         valid_out;  

    constraint flag_values      { flag inside {0, 1}; }

endclass
