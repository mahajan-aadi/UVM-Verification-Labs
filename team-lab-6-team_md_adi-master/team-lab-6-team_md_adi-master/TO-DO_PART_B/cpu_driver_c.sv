//=====================================================================
// Project: 4 core MESI cache design
// File Name: cpu_driver_c.sv
// Description: cpu driver component
// Designers: Venky & Suru
//=====================================================================

`define TIME_OUT_VAL 110

//Extend cpu_driver_c from uvm_driver, and paramterize the class with cpu_transaction_c 
class cpu_driver_c extends uvm_driver #(cpu_transaction_c);

    parameter DATA_WID_LV1           = `DATA_WID_LV1       ;
    parameter ADDR_WID_LV1           = `ADDR_WID_LV1       ;

    // cpu_transaction_c req;

//Declare the utility macro, driver is a component, so component utility macro
    `uvm_component_utils(cpu_driver_c)

//Virtual interface of used to drive and observe CPU-LV1 interface signals
    virtual interface cpu_lv1_interface vi_cpu_lv1_if;

//constructor
    function new (string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

//declare tasks & functions
    extern function void build_phase(uvm_phase phase);
    extern task run_phase(uvm_phase phase);
    extern protected task get_and_drive();
    extern task send_to_dut(cpu_transaction_c transaction);
    extern protected task drv_rd_trans(bit [ADDR_WID_LV1-1:0] addr, bit [DATA_WID_LV1-1:0] exp_data);
//LAB6: TO-DO: Declare write task
    extern protected task drv_wr_trans(bit [ADDR_WID_LV1-1:0] addr,bit [DATA_WID_LV1-1:0] wrt_data);
endclass : cpu_driver_c

//Defining functions & tasks outside the class

//LAB6: TO-DO: Define build_phase()
function void cpu_driver_c::build_phase(uvm_phase phase);
super.build_phase(phase);
//Get Virtual Interface in build_phase method of driver, and throw error if virtual interface is not set
    if (!uvm_config_db#(virtual cpu_lv1_interface)::get(this, "","vif", vi_cpu_lv1_if))
        `uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name(),".vif"});

endfunction: build_phase

//LAB6: TO-DO: Define run_phase()
task cpu_driver_c::run_phase(uvm_phase phase);
    `uvm_info(get_type_name(), "RUN Phase", UVM_LOW)
	get_and_drive();
	`uvm_info(get_type_name(), "Called Drive Task", UVM_LOW)

endtask: run_phase

//LAB6: TO-DO: Define get_and_drive():gets packets from the sequencer and passes them to the driver.
task cpu_driver_c::get_and_drive();
//In forever begin
forever begin
	// Get new item from the sequencer
        seq_item_port.get_next_item(req);
	// Drive the item
        send_to_dut(req);
	// Communicate item done to the sequencer
	seq_item_port.item_done();
end
//     end
endtask: get_and_drive

task cpu_driver_c::send_to_dut(cpu_transaction_c transaction);
    `uvm_info(get_type_name(), $sformatf("Input Data to Send:\n%s", transaction.sprint()),UVM_LOW);

    // wait time before start of the transaction
    repeat(transaction.wait_cycles) @(posedge vi_cpu_lv1_if.clk);

    vi_cpu_lv1_if.data_bus_cpu_lv1_reg  <= {DATA_WID_LV1{1'bz}};
    vi_cpu_lv1_if.addr_bus_cpu_lv1      <= {ADDR_WID_LV1{1'bz}};
    vi_cpu_lv1_if.cpu_rd                <= 1'b0;
    vi_cpu_lv1_if.cpu_wr                <= 1'b0;
    vi_cpu_lv1_if.cpu_rden              <= 1'b0;
    vi_cpu_lv1_if.cpu_wren              <= 1'b0;

//LAB6: TO-DO: Define send_to_dut(): Based on request type, call drv_rd_trans or drv_wr_trans
	if(transaction.request_type== READ_REQ)
		drv_rd_trans(transaction.address, transaction.data);
	else if(transaction.request_type== WRITE_REQ)
		drv_wr_trans(transaction.address, transaction.data);
	else
		`uvm_error(get_type_name(),"Invalid request type")

    `uvm_info(get_type_name(), $sformatf("Ended Driving transaction"), UVM_LOW)

endtask : send_to_dut

//LAB6: TO-DO: Define task to drive a read transaction to the DUT (using cpu_read task from lab5_sol top.sv as a guide)
task cpu_driver_c::drv_rd_trans(bit [ADDR_WID_LV1-1:0] addr, bit [DATA_WID_LV1-1:0] exp_data);
    bit timeout, got;

    timeout = 1'b0;
    got     = 1'b0;

    `uvm_info(get_type_name(),$sformatf("Start CPU read: addr=%h exp_data=%h", addr, exp_data),UVM_LOW)
    @(posedge vi_cpu_lv1_if.clk);
//Drive address and cpu_rd (and cpu_rden 1 cycle later)
    vi_cpu_lv1_if.cpu_rd           <= 1'b1;
    vi_cpu_lv1_if.addr_bus_cpu_lv1 <= addr;

    @(posedge vi_cpu_lv1_if.clk);
    vi_cpu_lv1_if.cpu_rden         <= 1'b1;

//start timer and wait for data_in_bus_cpu_lv1 till TIME_OUT_VAL is hit
    fork : rd_wait_or_timeout
        begin
            @(posedge vi_cpu_lv1_if.data_in_bus_cpu_lv1);
            got = 1'b1;
        end
        begin
            repeat(`TIME_OUT_VAL) begin
                @(posedge vi_cpu_lv1_if.clk);
                if (got) break;
            end
            if (!got) begin
                timeout = 1'b1;
                `uvm_error(get_type_name(), "CPU Read Request Timed Out")
            end
        end
    join_any
// Release the address bus and cpu_rd (and cpu_rden 1 cycle later), (Other internal signals) 
    disable rd_wait_or_timeout;

    @(posedge vi_cpu_lv1_if.clk);
    vi_cpu_lv1_if.cpu_rd               <= 1'b0;
    vi_cpu_lv1_if.data_bus_cpu_lv1_reg <= {DATA_WID_LV1{1'bz}};
    vi_cpu_lv1_if.addr_bus_cpu_lv1     <= {ADDR_WID_LV1{1'bz}};

    @(posedge vi_cpu_lv1_if.clk);
    vi_cpu_lv1_if.cpu_rden             <= 1'b0;

//wait till data_in_bus_cpu_lv1 goes low to indicate end of transaction
//or for another clock if the transaction timed out
    if (timeout) begin 
        @(posedge vi_cpu_lv1_if.clk);
    end    
    else begin
        wait (vi_cpu_lv1_if.data_in_bus_cpu_lv1 == 1'b0);
    end
    @(posedge vi_cpu_lv1_if.clk);

endtask: drv_rd_trans

//LAB6: TO-DO: Define task to drive a write transaction to the DUT (using cpu_write task from lab5_sol top.sv as a guide)
task cpu_driver_c::drv_wr_trans(bit [ADDR_WID_LV1-1:0] addr, bit [DATA_WID_LV1-1:0] wrt_data);
    bit timeout, got;
    timeout = 1'b0;
    got     = 1'b0;

    `uvm_info(get_type_name(),$sformatf("Start CPU write: addr=%h data=%h", addr, wrt_data),UVM_LOW)
    
    vi_cpu_lv1_if.cpu_wr               <= 1'b1;
    vi_cpu_lv1_if.addr_bus_cpu_lv1     <= addr;
    vi_cpu_lv1_if.data_bus_cpu_lv1_reg <= wrt_data;

    @(posedge vi_cpu_lv1_if.clk);
    vi_cpu_lv1_if.cpu_wren             <= 1'b1;
    
    fork : wr_wait_or_timeout
        begin
            @(posedge vi_cpu_lv1_if.cpu_wr_done);
            got = 1'b1;
        end
        begin
            repeat(`TIME_OUT_VAL) begin
                @(posedge vi_cpu_lv1_if.clk);
                if (got) break;
            end
            if (!got) begin
                timeout = 1'b1;
                `uvm_error(get_type_name(), "CPU Write Request Timed Out")
            end
        end
    join_any
    @(posedge vi_cpu_lv1_if.clk);
    vi_cpu_lv1_if.cpu_wr               <= 1'b0;
    vi_cpu_lv1_if.data_bus_cpu_lv1_reg <= {DATA_WID_LV1{1'bz}};
    vi_cpu_lv1_if.addr_bus_cpu_lv1     <= {ADDR_WID_LV1{1'bz}};
    
    @(posedge vi_cpu_lv1_if.clk);
    vi_cpu_lv1_if.cpu_wren             <= 1'b0;

    if (timeout) begin
        @(posedge vi_cpu_lv1_if.clk);
    end
    else begin
        wait (vi_cpu_lv1_if.cpu_wr_done == 1'b0);
    end

    @(posedge vi_cpu_lv1_if.clk);

endtask: drv_wr_trans
