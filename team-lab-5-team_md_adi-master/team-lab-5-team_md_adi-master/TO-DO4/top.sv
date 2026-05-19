//=====================================================================
// Project: 4 core MESI cache design
// File Name: top.sv
// Description: testbench for cache top with environment
// Designers: Venky & Suru
//=====================================================================
// Notable Change History:
// Date By   Version Change Description
// 2016/12/01  1.0     Initial Release
// 2016/12/02  2.0     Added CPU MESI and LRU interface
//=====================================================================

    `define INST_TOP_CORE inst_cache_lv1_multicore
    `define READ_TIMEOUT 80
    `define WRITE_TIMEOUT 90
module top;

//Import the UVM library
    import uvm_pkg::*;
//Include the UVM macros
    `include "uvm_macros.svh"
    
//include the cpu transaction class
    `include "cpu_transaction_c.sv"
    
    parameter DATA_WID_LV1           = `DATA_WID_LV1       ;
    parameter ADDR_WID_LV1           = `ADDR_WID_LV1       ;
    parameter DATA_WID_LV2           = `DATA_WID_LV2       ;
    parameter ADDR_WID_LV2           = `ADDR_WID_LV2       ;

    reg                           clk;
    reg                           resetn;
    reg                           lv2_rd;
    reg                           lv2_rd_reg;
    reg                           lv2_rd_ps;
    reg                           lv2_rd_px;
    reg                           lv2_rd_pe;
    reg                           lv2_wr;
    reg                           lv2_wr_reg;
    reg                           lv2_wren;
    reg                           cp_in_cache;
    reg                           cp_in_cache_reg;
    reg                           cp_in_cacheen;
    wire [DATA_WID_LV2 - 1   : 0] data_bus_lv2_mem;
    wire [ADDR_WID_LV2 - 1   : 0] addr_bus_lv2_mem;
    wire                          data_in_bus_lv2_mem;
    wire                          mem_rd;
    wire                          mem_wr;
    wire                          mem_wr_done;

    wire [3:0]                    cpu_lv1_if_cpu_rd;
    wire [3:0]                    cpu_lv1_if_cpu_wr;
    wire [3:0]                    cpu_lv1_if_cpu_rden;
    wire [3:0]                    cpu_lv1_if_cpu_wren;
    wire [3:0]                    cpu_lv1_if_cpu_wr_done;
    wire [3:0]                    cpu_lv1_if_data_in_bus_cpu_lv1;

    // Instantiate the interfaces
    cpu_lv1_interface       inst_cpu_lv1_if[0:3](clk);
    system_bus_interface    inst_system_bus_if(clk);
    cpu_apb_interface       inst_cpu_apb_if[0:3](clk);
    lv2_apb_interface       inst_lv2_apb_if(clk);

    // Assign internal signals of the interface
    assign inst_system_bus_if.data_bus_lv1_lv2      = inst_cache_top.data_bus_lv1_lv2;
    assign inst_system_bus_if.addr_bus_lv1_lv2      = inst_cache_top.addr_bus_lv1_lv2;
    assign inst_system_bus_if.data_in_bus_lv1_lv2   = inst_cache_top.data_in_bus_lv1_lv2;
    assign inst_system_bus_if.lv2_rd                = inst_cache_top.lv2_rd;
    assign inst_system_bus_if.lv2_wr                = inst_cache_top.lv2_wr;
    assign inst_system_bus_if.lv2_wr_done           = inst_cache_top.lv2_wr_done;
    assign inst_system_bus_if.cp_in_cache           = inst_cache_top.cp_in_cache;
    assign inst_system_bus_if.shared                = inst_cache_top.`INST_TOP_CORE.shared;
    assign inst_system_bus_if.all_invalidation_done = inst_cache_top.`INST_TOP_CORE.all_invalidation_done;
    assign inst_system_bus_if.invalidate            = inst_cache_top.`INST_TOP_CORE.invalidate;
    assign inst_system_bus_if.bus_rd                = inst_cache_top.`INST_TOP_CORE.bus_rd;
    assign inst_system_bus_if.bus_rdx               = inst_cache_top.`INST_TOP_CORE.bus_rdx;

    // LAB5 TO-DO #2 : Assign the 9 internal signals of the LV2 APB interface (inst_lv2_apb_if)
    // Use inst_system_bus_if (above) and inst_cpu_apb_if[3:0] (below) assigns as templates
    // NOTE! The LV2 APB Interface is located in cache_top.sv 
    assign inst_lv2_apb_if.presetn = inst_cache_top.presetn;
    assign inst_lv2_apb_if.paddr   = inst_cache_top.paddr;
    assign inst_lv2_apb_if.psel    = inst_cache_top.psel;
    assign inst_lv2_apb_if.penable = inst_cache_top.penable;
    assign inst_lv2_apb_if.pwrite  = inst_cache_top.pwrite;
    assign inst_lv2_apb_if.pwdata  = inst_cache_top.pwdata;
    assign inst_lv2_apb_if.pready  = inst_cache_top.pready;
    assign inst_lv2_apb_if.prdata  = inst_cache_top.prdata;
    assign inst_lv2_apb_if.pslverr = inst_cache_top.pslverr;






    // Assign internal signals of the CPU0 APB interface
    assign inst_cpu_apb_if[0].presetn      = inst_cache_top.`INST_TOP_CORE.presetn;
    assign inst_cpu_apb_if[0].paddr        = inst_cache_top.`INST_TOP_CORE.paddr_0;
    assign inst_cpu_apb_if[0].psel         = inst_cache_top.`INST_TOP_CORE.psel[0];
    assign inst_cpu_apb_if[0].penable      = inst_cache_top.`INST_TOP_CORE.penable[0];
    assign inst_cpu_apb_if[0].pwrite       = inst_cache_top.`INST_TOP_CORE.pwrite[0];
    assign inst_cpu_apb_if[0].pwdata       = inst_cache_top.`INST_TOP_CORE.pwdata_0;
    assign inst_cpu_apb_if[0].pready       = inst_cache_top.`INST_TOP_CORE.pready[0];
    assign inst_cpu_apb_if[0].prdata       = inst_cache_top.`INST_TOP_CORE.prdata_0;
    assign inst_cpu_apb_if[0].pslverr      = inst_cache_top.`INST_TOP_CORE.pslverr[0];

    // Assign internal signals of the CPU1 APB interface
    assign inst_cpu_apb_if[1].presetn      = inst_cache_top.`INST_TOP_CORE.presetn;
    assign inst_cpu_apb_if[1].paddr        = inst_cache_top.`INST_TOP_CORE.paddr_1;
    assign inst_cpu_apb_if[1].psel         = inst_cache_top.`INST_TOP_CORE.psel[1];
    assign inst_cpu_apb_if[1].penable      = inst_cache_top.`INST_TOP_CORE.penable[1];
    assign inst_cpu_apb_if[1].pwrite       = inst_cache_top.`INST_TOP_CORE.pwrite[1];
    assign inst_cpu_apb_if[1].pwdata       = inst_cache_top.`INST_TOP_CORE.pwdata_1;
    assign inst_cpu_apb_if[1].pready       = inst_cache_top.`INST_TOP_CORE.pready[1];
    assign inst_cpu_apb_if[1].prdata       = inst_cache_top.`INST_TOP_CORE.prdata_1;
    assign inst_cpu_apb_if[1].pslverr      = inst_cache_top.`INST_TOP_CORE.pslverr[1];

    // Assign internal signals of the CPU2 APB interface
    assign inst_cpu_apb_if[2].presetn      = inst_cache_top.`INST_TOP_CORE.presetn;
    assign inst_cpu_apb_if[2].paddr        = inst_cache_top.`INST_TOP_CORE.paddr_2;
    assign inst_cpu_apb_if[2].psel         = inst_cache_top.`INST_TOP_CORE.psel[2];
    assign inst_cpu_apb_if[2].penable      = inst_cache_top.`INST_TOP_CORE.penable[2];
    assign inst_cpu_apb_if[2].pwrite       = inst_cache_top.`INST_TOP_CORE.pwrite[2];
    assign inst_cpu_apb_if[2].pwdata       = inst_cache_top.`INST_TOP_CORE.pwdata_2;
    assign inst_cpu_apb_if[2].pready       = inst_cache_top.`INST_TOP_CORE.pready[2];
    assign inst_cpu_apb_if[2].prdata       = inst_cache_top.`INST_TOP_CORE.prdata_2;
    assign inst_cpu_apb_if[2].pslverr      = inst_cache_top.`INST_TOP_CORE.pslverr[2];

    // Assign internal signals of the CPU3 APB interface
    assign inst_cpu_apb_if[3].presetn      = inst_cache_top.`INST_TOP_CORE.presetn;
    assign inst_cpu_apb_if[3].paddr        = inst_cache_top.`INST_TOP_CORE.paddr_3;
    assign inst_cpu_apb_if[3].psel         = inst_cache_top.`INST_TOP_CORE.psel[3];
    assign inst_cpu_apb_if[3].penable      = inst_cache_top.`INST_TOP_CORE.penable[3];
    assign inst_cpu_apb_if[3].pwrite       = inst_cache_top.`INST_TOP_CORE.pwrite[3];
    assign inst_cpu_apb_if[3].pwdata       = inst_cache_top.`INST_TOP_CORE.pwdata_3;
    assign inst_cpu_apb_if[3].pready       = inst_cache_top.`INST_TOP_CORE.pready[3];
    assign inst_cpu_apb_if[3].prdata       = inst_cache_top.`INST_TOP_CORE.prdata_3;
    assign inst_cpu_apb_if[3].pslverr      = inst_cache_top.`INST_TOP_CORE.pslverr[3];


    // instantiate memory golden model
    memory #(
            .DATA_WID(DATA_WID_LV2),
            .ADDR_WID(ADDR_WID_LV2)
            )
             inst_memory (
                            .clk                (clk                ),
                            .data_bus_lv2_mem   (data_bus_lv2_mem   ),
                            .addr_bus_lv2_mem   (addr_bus_lv2_mem   ),
                            .mem_rd             (mem_rd             ),
                            .mem_wr             (mem_wr             ),
                            .mem_wr_done        (mem_wr_done        ),
                            .data_in_bus_lv2_mem(data_in_bus_lv2_mem)
                         );


    // instantiate arbiter golden model
    lrs_arbiter  inst_arbiter (
                                    .clk(clk),
                                    .bus_lv1_lv2_gnt_proc (inst_system_bus_if.bus_lv1_lv2_gnt_proc ),
                                    .bus_lv1_lv2_req_proc (inst_system_bus_if.bus_lv1_lv2_req_proc ),
                                    .bus_lv1_lv2_gnt_snoop(inst_system_bus_if.bus_lv1_lv2_gnt_snoop),
                                    .bus_lv1_lv2_req_snoop(inst_system_bus_if.bus_lv1_lv2_req_snoop),
                                    .bus_lv1_lv2_gnt_lv2  (inst_system_bus_if.bus_lv1_lv2_gnt_lv2  ),
                                    .bus_lv1_lv2_req_lv2  (inst_system_bus_if.bus_lv1_lv2_req_lv2  )
                               );


    assign cpu_lv1_if_cpu_rd                = {inst_cpu_lv1_if[3].cpu_rd,inst_cpu_lv1_if[2].cpu_rd,
                                               inst_cpu_lv1_if[1].cpu_rd,inst_cpu_lv1_if[0].cpu_rd};
    assign cpu_lv1_if_cpu_wr                = {inst_cpu_lv1_if[3].cpu_wr,inst_cpu_lv1_if[2].cpu_wr,
                                               inst_cpu_lv1_if[1].cpu_wr,inst_cpu_lv1_if[0].cpu_wr};
    assign cpu_lv1_if_cpu_rden              = {inst_cpu_lv1_if[3].cpu_rden,inst_cpu_lv1_if[2].cpu_rden,
                                               inst_cpu_lv1_if[1].cpu_rden,inst_cpu_lv1_if[0].cpu_rden};
    assign cpu_lv1_if_cpu_wren              = {inst_cpu_lv1_if[3].cpu_wren,inst_cpu_lv1_if[2].cpu_wren,
                                               inst_cpu_lv1_if[1].cpu_wren,inst_cpu_lv1_if[0].cpu_wren};

    assign {inst_cpu_lv1_if[3].cpu_wr_done,inst_cpu_lv1_if[2].cpu_wr_done,inst_cpu_lv1_if[1].cpu_wr_done,inst_cpu_lv1_if[0].cpu_wr_done} = cpu_lv1_if_cpu_wr_done;

    assign {inst_cpu_lv1_if[3].data_in_bus_cpu_lv1,inst_cpu_lv1_if[2].data_in_bus_cpu_lv1,inst_cpu_lv1_if[1].data_in_bus_cpu_lv1,inst_cpu_lv1_if[0].data_in_bus_cpu_lv1} = cpu_lv1_if_data_in_bus_cpu_lv1;


    // instantiate DUT (L1 and L2)
    cache_top inst_cache_top (
                                .clk(clk),
                                .resetn(resetn),
                                .lv2_rd_ps(lv2_rd_ps),
                                .lv2_rd_pe(lv2_rd_pe),
                                .lv2_wren(lv2_wren),
                                .cp_in_cacheen(cp_in_cacheen),
                                .data_bus_cpu_lv1_0     (inst_cpu_lv1_if[0].data_bus_cpu_lv1              ),
                                .addr_bus_cpu_lv1_0     (inst_cpu_lv1_if[0].addr_bus_cpu_lv1              ),
                                .data_bus_cpu_lv1_1     (inst_cpu_lv1_if[1].data_bus_cpu_lv1              ),
                                .addr_bus_cpu_lv1_1     (inst_cpu_lv1_if[1].addr_bus_cpu_lv1              ),
                                .data_bus_cpu_lv1_2     (inst_cpu_lv1_if[2].data_bus_cpu_lv1              ),
                                .addr_bus_cpu_lv1_2     (inst_cpu_lv1_if[2].addr_bus_cpu_lv1              ),
                                .data_bus_cpu_lv1_3     (inst_cpu_lv1_if[3].data_bus_cpu_lv1              ),
                                .addr_bus_cpu_lv1_3     (inst_cpu_lv1_if[3].addr_bus_cpu_lv1              ),
                                .cpu_rd                 (cpu_lv1_if_cpu_rd                          ),
                                .cpu_wr                 (cpu_lv1_if_cpu_wr                          ),
                                .cpu_rden               (cpu_lv1_if_cpu_rden                        ),
                                .cpu_wren               (cpu_lv1_if_cpu_wren                        ),
                                .cpu_wr_done            (cpu_lv1_if_cpu_wr_done                     ),
                                .bus_lv1_lv2_gnt_proc   (inst_system_bus_if.bus_lv1_lv2_gnt_proc    ),
                                .bus_lv1_lv2_req_proc   (inst_system_bus_if.bus_lv1_lv2_req_proc    ),
                                .bus_lv1_lv2_gnt_snoop  (inst_system_bus_if.bus_lv1_lv2_gnt_snoop   ),
                                .bus_lv1_lv2_req_snoop  (inst_system_bus_if.bus_lv1_lv2_req_snoop   ),
                                .data_in_bus_cpu_lv1    (cpu_lv1_if_data_in_bus_cpu_lv1             ),
                                .data_bus_lv2_mem       (data_bus_lv2_mem                           ),
                                .addr_bus_lv2_mem       (addr_bus_lv2_mem                           ),
                                .mem_rd                 (mem_rd                                     ),
                                .mem_wr                 (mem_wr                                     ),
                                .mem_wr_done            (mem_wr_done                                ),
                                .bus_lv1_lv2_gnt_lv2    (inst_system_bus_if.bus_lv1_lv2_gnt_lv2     ),
                                .bus_lv1_lv2_req_lv2    (inst_system_bus_if.bus_lv1_lv2_req_lv2     ),
                                .data_in_bus_lv2_mem    (data_in_bus_lv2_mem                        )
                            );

    // System clock generation
    initial begin
        clk = 1'b0;
        forever
            #5 clk = ~clk;
    end

    // System reset generation
    initial begin
        resetn = 1'b0;
        #10 resetn = 1'b1;
    end

    // lv2_rd_ps generation (used by LV2 SysBus to APB Interface logic)
    always @(posedge clk) begin
        lv2_rd_reg = inst_cache_top.lv2_rd;
        lv2_rd_ps = lv2_rd_reg;
    end

    // lv2_rd_pe generation (used by LV2 SysBus to APB Interface logic)
    always @(posedge clk) begin
        lv2_rd_px = inst_cache_top.lv2_rd_ps;
        lv2_rd_pe = lv2_rd_px;
    end

    // lv2_wren generation (used by LV2 SysBus to APB Interface logic)
    always @(posedge clk) begin
        lv2_wr_reg = inst_cache_top.lv2_wr;
        lv2_wren = lv2_wr_reg;
    end

    // cp_in_cacheen generation (used by LV2 SysBus to APB Interface logic)
    always @(posedge clk) begin
        cp_in_cache_reg = inst_cache_top.cp_in_cache;
        cp_in_cacheen = cp_in_cache_reg;
    end

`ifdef TEST0  //begin TEST0
    initial begin
        fork
            drive();
        join_none
    end

    //Definition of drive() task
    task drive();
        inst_cpu_lv1_if[0].addr_bus_cpu_lv1 <= 32'h0;
        inst_cpu_lv1_if[0].data_bus_cpu_lv1_reg <= 32'hz;
        inst_cpu_lv1_if[0].cpu_rd <= 1'b0;
        inst_cpu_lv1_if[0].cpu_wr <= 1'b0;
        inst_cpu_lv1_if[0].cpu_rden <= 1'b0;
        inst_cpu_lv1_if[0].cpu_wren <= 1'b0;
        inst_cpu_lv1_if[1].addr_bus_cpu_lv1 <= 32'h0;
        inst_cpu_lv1_if[1].data_bus_cpu_lv1_reg <= 32'hz;
        inst_cpu_lv1_if[1].cpu_rd <= 1'b0;
        inst_cpu_lv1_if[1].cpu_wr <= 1'b0;
        inst_cpu_lv1_if[1].cpu_rden <= 1'b0;
        inst_cpu_lv1_if[1].cpu_wren <= 1'b0;
        inst_cpu_lv1_if[2].addr_bus_cpu_lv1 <= 32'h0;
        inst_cpu_lv1_if[2].data_bus_cpu_lv1_reg <= 32'hz;
        inst_cpu_lv1_if[2].cpu_rd <= 1'b0;
        inst_cpu_lv1_if[2].cpu_wr <= 1'b0;
        inst_cpu_lv1_if[2].cpu_rden <= 1'b0;
        inst_cpu_lv1_if[2].cpu_wren <= 1'b0;
        inst_cpu_lv1_if[3].addr_bus_cpu_lv1 <= 32'h0;
        inst_cpu_lv1_if[3].data_bus_cpu_lv1_reg <= 32'hz;
        inst_cpu_lv1_if[3].cpu_rd <= 1'b0;
        inst_cpu_lv1_if[3].cpu_wr <= 1'b0;
        inst_cpu_lv1_if[3].cpu_rden <= 1'b0;
        inst_cpu_lv1_if[3].cpu_wren <= 1'b0;

        //Write miss on proc0, write on proc1, read on proc0, read on proc1
        $display("LAB5 TEST0 : Test Case started at time %t", $time());
        cpu_write(32'h4000_5550, 32'hffff_ffff, inst_cpu_lv1_if[0]);
        cpu_write(32'h4000_5550, 32'hcccc_cccc, inst_cpu_lv1_if[1]);
        cpu_read(32'h4000_5550, 32'hcccc_cccc, inst_cpu_lv1_if[0]);
        cpu_read(32'h4000_5550, 32'hcccc_cccc, inst_cpu_lv1_if[1]);
        $display("LAB5 TEST0 : Test Case finished at time %t", $time());

        @(posedge clk);
        $finish;
    endtask
//end TEST0


`elsif TEST1  //begin TEST1
//LAB5 TO-DO #3 : create handles trans1, trans2, trans3
    cpu_transaction_c trans1;
    cpu_transaction_c trans2;
    cpu_transaction_c trans3;
//LAB5 TO-DO #4 : add code below to execute trans1, trans2, trans3 and check results
    initial begin
        bit success1, success2, success3;
        uvm_printer saved_printer;
        `uvm_info("TOP","LAB5 : Starting UVM test", UVM_LOW)
        // randomize and create the 3 transactions here
        trans1 = cpu_transaction_c::type_id::create("trans1");
        success1 = trans1.randomize();


            if (!success1) begin
                `uvm_error("TOP", "LAB5 : trans1 randomization FAILED")
            end
            else begin
                `uvm_info("TOP", "LAB5 : trans1 generated successfully", UVM_LOW)
                // default view with uvm_info()
                `uvm_info("TOP", $sformatf("LAB5 : trans1 (default view)\n%s", trans1.sprint()), UVM_LOW)
            end
            
        trans2 = cpu_transaction_c::type_id::create("trans2");
        success2 = trans2.randomize();
            if (!success2) begin
                `uvm_error("TOP", "LAB5 : trans2 randomization FAILED")
            end
            else begin
                `uvm_info("TOP", "LAB5 : trans2 generated successfully", UVM_LOW)
                //tree view using uvm_default_tree_printer via uvm_info()
                saved_printer = uvm_default_printer;
                uvm_default_printer = uvm_default_tree_printer;
                `uvm_info("TOP", $sformatf("LAB5 : trans2 (tree view) \n%s", trans2.sprint()), UVM_LOW)
                uvm_default_printer = saved_printer;
            end
        trans3 = cpu_transaction_c::type_id::create("trans3");
        success3 = trans3.randomize();
    
            if (!success3) begin
                `uvm_error("TOP", "LAB5 : trans3 randomization FAILED")
            end
            else begin
                `uvm_info("TOP", "LAB5 : trans3 generated successfully", UVM_LOW)
            end

        // check whether trans1 and trans3 are equivalent here
         if (success1 && success3) begin
            if (!trans3.compare(trans1)) begin
                `uvm_info("TOP", "LAB5 : Trans1 and Trans3 are not equivalent", UVM_LOW)
            end
            else begin
                `uvm_info("TOP", "LAB5 : Trans1 and Trans3 are equivalent", UVM_LOW)
            end
        end

        // drive the 3 transactions here
        
        if (success1 && trans1.request_type != 0) begin
            cpu_write(trans1.address, trans1.data, inst_cpu_lv1_if[0]);
        end 
        else begin
            cpu_read(trans1.address, trans1.data, inst_cpu_lv1_if[0]);
        end
        if (success2 && trans2.request_type != 0) begin
            cpu_write (trans2.address, trans2.data, inst_cpu_lv1_if[0]);
        end 
        else begin
              cpu_read (trans2.address, trans2.data, inst_cpu_lv1_if[0]);
        end
        if (success3 && trans3.request_type != 0) begin 
            cpu_write(trans3.address, trans3.data, inst_cpu_lv1_if[0]);
        end 
        else begin
             cpu_read(trans3.address, trans3.data, inst_cpu_lv1_if[0]);
        end

        `uvm_info("TOP", "LAB5 : DONE", UVM_LOW)
        $finish();
    end
//end TEST1

`else
    // if neither TEST is defined then exit
    initial begin
        @(posedge clk);
        $finish;
    end
`endif

    //Definition of cpu_read task using virtual interface
        task automatic cpu_read(bit [ADDR_WID_LV1-1:0] addr_task, bit [DATA_WID_LV1-1:0] data_task, virtual interface cpu_lv1_interface vif);
        reg timeout, got;
        timeout = 1'b0;
        got = 1'b0;
        $info("LAB5 : at time %t start CPU read to addr %h expected data is %h ",$time(),addr_task,data_task);
        @(posedge vif.clk);
        vif.cpu_rd <= 1'b1;
        vif.addr_bus_cpu_lv1 <= addr_task;

        @(posedge vif.clk);
        vif.cpu_rden <= 1'b1;

        fork: timeout_check_0
            begin
                @(posedge vif.data_in_bus_cpu_lv1)
                //disable timeout check
                got = 1'b1;
            end
            begin
                repeat(`READ_TIMEOUT) begin
                    @(posedge vif.clk);
                    if(got == 1) break;
                end
                if(got == 1) begin
                    if(vif.data_bus_cpu_lv1 !== data_task) begin
                        $error("LAB5 : TBCHK: at time %t CPU read to addr %h data is %h : expected %h ",$time(),addr_task,vif.data_bus_cpu_lv1,data_task);
                    end
                end
                if(got == 0) begin
                    timeout = 1;
                    $error("LAB5 : TBCHK: timeout of CPU read request");
                end
            end
        join_any

        @(posedge vif.clk);
        vif.cpu_rd <= 1'b0;
        vif.data_bus_cpu_lv1_reg <= 32'hz;
        vif.addr_bus_cpu_lv1 <= 32'hz;

        @(posedge vif.clk);
        vif.cpu_rden <= 1'b0;
	
    endtask

    //Definition of cpu_write task using virtual interface
        task automatic cpu_write(bit [ADDR_WID_LV1-1:0] addr_task, bit [DATA_WID_LV1-1:0] data_task , virtual interface cpu_lv1_interface vif);
        reg timeout, got;
        timeout = 1'b0;
        got = 1'b0;
        $info("LAB5 : at time %t start CPU write to addr %h data is %h ",$time(),addr_task,data_task);
        @(posedge vif.clk);
        vif.cpu_wr <= 1'b1;
        vif.addr_bus_cpu_lv1 <= addr_task;
        vif.data_bus_cpu_lv1_reg <= data_task;

        @(posedge vif.clk);
        vif.cpu_wren <= 1'b1;

        fork: timeout_check_0
            begin
                @(posedge vif.cpu_wr_done)
                //disable timeout check
                got = 1'b1;
            end
            begin
                repeat(`WRITE_TIMEOUT) begin
                    @(posedge vif.clk);
                    if(got == 1) break;
                end
                if(got == 0) begin
                    timeout = 1;
                    $error("LAB5 : TBCHK: timeout of CPU write request");
                end
            end
        join_any

        @(posedge vif.clk);
        vif.cpu_wr <= 1'b0;
        vif.data_bus_cpu_lv1_reg <= 32'hz;
        vif.addr_bus_cpu_lv1 <= 32'hz;

        @(posedge vif.clk);
        vif.cpu_wren <= 1'b0;

    endtask


endmodule
