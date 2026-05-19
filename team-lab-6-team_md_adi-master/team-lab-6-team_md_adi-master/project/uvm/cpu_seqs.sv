//=====================================================================
// Project: 4 core MESI cache design
// File Name: cpu_seqs_c.sv
// Description: cpu sequences for a single core cpu component
// Designers: Venky & Suru
//=====================================================================

class cpu_base_seq extends uvm_sequence #(cpu_transaction_c);
    `uvm_object_utils(cpu_base_seq)
    
    function new (string name = "cpu_base_seq");
        super.new(name);
    endfunction

    virtual task body();
        `uvm_info(get_type_name(), "executing a few cpu transactions", UVM_LOW)
//LAB6: TO-DO: Complete this sequence to do a few read and write operations
    //ICACHE Read
    `uvm_do_with(req, {
            request_type      == READ_REQ;
            access_cache_type == ICACHE_ACC;
            address           == 32'h0000_0010;
            
        })

        //DCACHE Read
    `uvm_do_with(req, {
            request_type      == READ_REQ;
            access_cache_type == DCACHE_ACC;
            address           == 32'h4000_0008;
            
        })

        //multiple writes to same DCACHE address
    `uvm_do_with(req, {
            request_type      == WRITE_REQ;
            access_cache_type == DCACHE_ACC;
            address           == 32'h4000_0100;
            data              == 32'h1111_AAAA;
            
        })
        //read for each DCACHE write
    `uvm_do_with(req, {
            request_type      == READ_REQ;
            access_cache_type == DCACHE_ACC;
            address           == 32'h4000_0100;
            data              == 32'h1111_AAAA;
            
        })

    `uvm_do_with(req, {
            request_type      == WRITE_REQ;
            access_cache_type == DCACHE_ACC;
            address           == 32'h4000_0100;
            data              == 32'h2222_BBBB;
            
        })
        //read for second DCACHE write
    `uvm_do_with(req, {
            request_type      == READ_REQ;
            access_cache_type == DCACHE_ACC;
            address           == 32'h4000_0100;
            data              == 32'h2222_BBBB;
            
        })

    `uvm_do_with(req, {
            request_type      == WRITE_REQ;
            access_cache_type == DCACHE_ACC;
            address           == 32'h4000_0100;
            data              == 32'h3333_CCCC;
            
        })

        //one read at the end to that same DCACHE address
        `uvm_do_with(req, {
            request_type      == READ_REQ;
            access_cache_type == DCACHE_ACC;
            address           == 32'h4000_0100;
            data              == 32'h3333_CCCC;
            
        })
    endtask

    task pre_body();
        if(starting_phase != null) begin
            starting_phase.raise_objection(this, get_type_name());
            `uvm_info(get_type_name(), "raise_objection", UVM_LOW)
        end
    endtask : pre_body

    task post_body();
        if(starting_phase != null) begin
            starting_phase.drop_objection(this, get_type_name());
            `uvm_info(get_type_name(), "drop_objection", UVM_LOW)
        end
    endtask : post_body

endclass : cpu_base_seq

class five_trans_seq extends uvm_sequence #(cpu_transaction_c);
//LAB6: TO-DO: Write a new sequence to do 5 read transactions
      `uvm_object_utils(five_trans_seq)
    
    function new (string name = "five_trans_seq");
        super.new(name);
    endfunction

    virtual task body();
    `uvm_info(get_type_name(), "executing 5 read transactions", UVM_LOW)  
        repeat (5) begin
            `uvm_do_with(req, {
                request_type      == READ_REQ;
                access_cache_type == ICACHE_ACC;
                address[31:30]    == 2'b00;
            })
        end
    endtask
    
    task pre_body();
        if(starting_phase != null) begin
            starting_phase.raise_objection(this, get_type_name());
            `uvm_info(get_type_name(), "raise_objection", UVM_LOW)
        end
    endtask : pre_body
    
    task post_body();
        if(starting_phase != null) begin
            starting_phase.drop_objection(this, get_type_name());
            `uvm_info(get_type_name(), "drop_objection", UVM_LOW)
        end
    endtask : post_body
endclass : five_trans_seq
