/*****************************************************************************
� 2005 Cadence Design Systems, Inc. All rights reserved. 
This work may not be copied, modified, re-published, uploaded, executed, or
distributed in any way, in any medium, whether in whole or in part, without
prior written permission from Cadence Design Systems, Inc.
*****************************************************************************/

/*********************************************************/
// MODULE:      APB Example Top-Level
//
// FILE NAME:   top.v
// VERSION:     1.0
// DATE:        Dec 1, 2011
// AUTHOR:      Cadence Design Systems, Inc.
// 
// CODE TYPE:   RTL
//
// DESCRIPTION: APB Master-Slave verification
//
/*********************************************************/


module top ();

   // TIMEOUT PARAMETER
   parameter READ_WRITE_TIMEOUT = 80;

   parameter ABUS_WIDTH = 32;
   parameter DBUS_WIDTH = 32;
   parameter MAX_WAIT_CYCLES_ON = 0;


   parameter ASSOC_LV2              = `ASSOC_LV2              ;
   parameter ASSOC_WID_LV2          = `ASSOC_WID_LV2          ;
   parameter DATA_WID_LV2           = `DATA_WID_LV2           ;
   parameter ADDR_WID_LV2           = `ADDR_WID_LV2           ;
   parameter INDEX_MSB_LV2          = `INDEX_MSB_LV2          ;
   parameter INDEX_LSB_LV2          = `INDEX_LSB_LV2          ;
   parameter TAG_MSB_LV2            = `TAG_MSB_LV2            ;
   parameter TAG_LSB_LV2            = `TAG_LSB_LV2            ;
   parameter OFFSET_MSB_LV2         = `OFFSET_MSB_LV2         ;
   parameter OFFSET_LSB_LV2         = `OFFSET_LSB_LV2         ;
   parameter CACHE_DATA_WID_LV2     = `CACHE_DATA_WID_LV2     ;
   parameter CACHE_TAG_MSB_LV2      = `CACHE_TAG_MSB_LV2      ;
   parameter CACHE_TAG_LSB_LV2      = `CACHE_TAG_LSB_LV2      ;
   parameter CACHE_DEPTH_LV2        = `CACHE_DEPTH_LV2        ;
   parameter CACHE_MESI_MSB_LV2     = `CACHE_MESI_MSB_LV2     ;
   parameter CACHE_MESI_LSB_LV2     = `CACHE_MESI_LSB_LV2     ;
   parameter CACHE_TAG_MESI_WID_LV2 = `CACHE_TAG_MESI_WID_LV2 ;
   parameter MESI_WID_LV2           = `MESI_WID_LV2           ;
   parameter OFFSET_WID_LV2         = `OFFSET_WID_LV2         ;
   parameter TAG_WID_LV2            = `TAG_WID_LV2            ;
   
   reg                      pclk;      // Clock
   reg                      presetn;   // Reset
   wire                     psel;      // Master select line
   wire                     penable;   // Master enable signal
   wire [ABUS_WIDTH-1:0]    paddr;     // Master address
   wire                     pwrite;    // Master write request
   wire [DBUS_WIDTH-1:0]    pwdata;    // Master write data
   wire [DBUS_WIDTH-1:0]    prdata;    // Slave read data
   reg                      sys_ready_i;     // System Transfer ready for Master
   reg  [ABUS_WIDTH-1:0]    sys_addr_i;      // System Transfer address for Master
   reg  [DBUS_WIDTH-1:0]    sys_data_i;      // System Transfer data for Master write data or read compare data
   reg                      sys_write_i;     // System Transfer type (1=Write 0=Read)


   // Instance of the APB master ; Users can instantiate their own Master RTL design
   apb_master # (
     
   .ABUS_WIDTH(ABUS_WIDTH),
   .DBUS_WIDTH(DBUS_WIDTH)
   )
   apbMaster (
       .pclk_i(pclk),
       .presetn_i(presetn),
       .sys_ready_i(sys_ready_i),
       .sys_addr_i(sys_addr_i),
       .sys_data_i(sys_data_i),
       .sys_write_i(sys_write_i),
       .prdata_i(prdata),
       .pready_i(pready),
       .paddr_o(paddr),
       .pwrite_o(pwrite),
       .pwdata_o(pwdata),
       .penable_o(penable),
       .pslverr_i(pslverr),
       .psel_o(psel)
   );

   
   // Instance of the APB ABVIP Monitor
   apb3_monitor #(
   
   .ABUS_WIDTH(ABUS_WIDTH),
   .DBUS_WIDTH(DBUS_WIDTH),
   .MAX_WAIT_CYCLES_ON(MAX_WAIT_CYCLES_ON),
   .COVERAGE_ON(1),
   .COVERGROUPS_ON(1),
   .RST_CHECKS_ON(0),
   .RECM_CHECKS_ON(1),
   .XCHECKS_ON(0)

   )
   apb_checker ( 
   
   .pclk(pclk),
   .presetn(presetn),
   .paddr(paddr),
   .psel(psel),
   .penable(penable),
   .pwrite(pwrite),
   .pwdata(pwdata),
   .pready(pready),
   .prdata(prdata),
   .pslverr(pslverr)
   );

   // Instance of cache_lv2_ip
   cache_lv2_ip #(
                            .ASSOC_LV2(ASSOC_LV2),
                            .ASSOC_WID_LV2(ASSOC_WID_LV2),
                            .DATA_WID_LV2(DATA_WID_LV2),
                            .ADDR_WID_LV2(ADDR_WID_LV2),
                            .INDEX_MSB_LV2(INDEX_MSB_LV2),
                            .INDEX_LSB_LV2(INDEX_LSB_LV2),
                            .TAG_MSB_LV2(TAG_MSB_LV2),
                            .TAG_LSB_LV2(TAG_LSB_LV2),
                            .OFFSET_MSB_LV2(OFFSET_MSB_LV2),
                            .OFFSET_LSB_LV2(OFFSET_LSB_LV2),
                            .CACHE_DATA_WID_LV2(CACHE_DATA_WID_LV2),
                            .CACHE_TAG_MSB_LV2(CACHE_TAG_MSB_LV2),
                            .CACHE_TAG_LSB_LV2(CACHE_TAG_LSB_LV2),
                            .CACHE_DEPTH_LV2(CACHE_DEPTH_LV2),
                            .CACHE_MESI_MSB_LV2(CACHE_MESI_MSB_LV2),
                            .CACHE_MESI_LSB_LV2(CACHE_MESI_LSB_LV2),
                            .CACHE_TAG_MESI_WID_LV2(CACHE_TAG_MESI_WID_LV2),
                            .MESI_WID_LV2(MESI_WID_LV2),
                            .OFFSET_WID_LV2(OFFSET_WID_LV2),
                            .TAG_WID_LV2(TAG_WID_LV2)
                  )
                    inst_cache_lv2_ip (
                                                    .pclk(pclk),
                                                    .presetn(presetn),
                                                    .paddr(paddr),
                                                    .psel(psel),
                                                    .penable(penable),
                                                    .pwrite(pwrite),
                                                    .pwdata(pwdata),
                                                    .pready(pready),
                                                    .prdata(prdata),
                                                    .pslverr(pslverr)
                                      );



   // PART 1 - Contains the standard Hit and Miss - Write and Read tasks

   // Standard Write Miss Task

   task automatic master_slave_write_miss(reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read );

                 sys_ready_i <= sys_ready_task;
                 sys_addr_i  <= addr_task;
                 sys_data_i  <= data_task;
                 sys_write_i <= write_read;

            #20  sys_ready_i <= 1'b0;

            #40;

   endtask

   // Standard Write Hit Task

   task automatic master_slave_write_hit(reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read );

                 sys_ready_i <= sys_ready_task;
                 sys_addr_i  <= addr_task;
                 sys_data_i  <= data_task;
                 sys_write_i <= write_read;

            #20  sys_ready_i <= 1'b0;

            #20;

   endtask

   // TO-DO: 1.1 - Write a task below which can be used to cover the tran_access_setup coverpoint
   // Standard Write Hit Task  - gives tran_access_setup state coverage


   task automatic master_slave_write_hit_cp(reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read );

                 sys_ready_i <= sys_ready_task;
                 sys_addr_i  <= addr_task;
                 sys_data_i  <= data_task;
                 sys_write_i <= write_read;

            #20  sys_ready_i <= 1'b0;

//            @(posedge pready);
            #5;

   endtask  

   //


   // TO-DO: 1.2 - Write 2 read hit and read miss tasks below with the timing being similar to that of write miss task 
   // Standard Read Miss Task
   
   

   task automatic master_slave_read_miss(reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read );

                 sys_ready_i <= sys_ready_task;
                 sys_addr_i  <= addr_task;
                 sys_data_i  <= data_task;
                 sys_write_i <= write_read;

            #20  sys_ready_i <= 1'b0;
	@(posedge pready);
            #40;

   endtask

   //

   // Standard Read Hit Task
   
   

   task automatic master_slave_read_hit(reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read );

                 sys_ready_i <= sys_ready_task;
                 sys_addr_i  <= addr_task;
                 sys_data_i  <= data_task;
                 sys_write_i <= write_read;

            #20  sys_ready_i <= 1'b0;

            @(posedge pready);
            #20;

   endtask

   //

   // END PART 1


   // PART 2: Single Write and Read task using pready check and TIMEOUT with read data check - doesnt cover tran_access_setup state coverage

   // TO-DO: 2 - Write a Single Task which can perform both write and read op
 
   
task automatic master_slave_write_read (reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read);
                reg got, timeout;
		integer i;
		timeout = 1'b0;
		got = 1'b0; 
		sys_ready_i = sys_ready_task;
                 sys_addr_i = addr_task;
                 sys_data_i = data_task;
                 sys_write_i = write_read;

            for (i = 0; i < READ_WRITE_TIMEOUT; i = i + 1) begin
		    @(posedge pclk);
			if(pready) begin
				got=1;
				break;
			end
	end

    if (!got) begin
        $error("ERROR: Timeout of Read/Write request");
    end
    else begin
        // Read data check
        if (!write_read) begin
            if (prdata !== sys_data_i) begin
                $error("ERROR! Data Read and Data supposed to be read are different");
            end
        end
    end

/*
    fork
        // Process 1: wait for pready
        begin
            @(posedge pready);
            got = 1'b1;
        end

        // Process 2: timeout
        begin
            repeat (READ_WRITE_TIMEOUT) @(posedge pclk)
                if (got) disable fork;
            if (!got) begin
                timeout = 1'b1;
                $error("ERROR: Timeout of Read/Write request");
            end
        end

        // Process 3: data check for reads
        begin
            wait (got || timeout);
            if (!write_read && !timeout) begin
                if (prdata !== sys_data_i)
                    $error("ERROR! Data Read and Data supposed to be read are different");
            end
        end
    join_any
    disable fork;
*/
    // Deassert ready
    sys_ready_i = 1'b0;

    // Small gap before next transaction
    @(posedge pclk);

endtask


   //

   // END PART 2


   // PART 3: Single Write and Read task using pready check and TIMEOUT with read data check - covers tran_access_setup state coverage

   // TO-DO: 3 - Write a Single Task which can perform write and read op and covers all the state transitions.

   task automatic master_slave_write_read_cp (reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read);
      reg got, timeout;
      timeout = 1'b0;
      got = 1'b0;

      sys_ready_i <= sys_ready_task;
      sys_addr_i <= addr_task;
      sys_data_i <= data_task;
      sys_write_i <= write_read;
//@(posedge pready);
#40 sys_ready_i <= 1'b0;

      fork
         // Process 1: When posedge of pready then got must be asserted
         begin
            @(posedge pready);
            got = 1'b1;
        @(posedge pclk);
if (write_read == 1'b0)
	sys_ready_i <= 1'b0;
         end
         // Process 2: Three subprocesses
         begin
            // Subprocess a: Repeat READ_WRITE_TIMEOUT times, break if got
            repeat (READ_WRITE_TIMEOUT) begin
               @(posedge pclk);
	       if (pready) begin
		       got=1;
		       break;
	       end
            end
            // Subprocess b: If got -> check psel, penable, !pwrite -> check prdata
            if (got) begin
//		      #20 sys_ready_i <= 1'b0;
               if (psel && penable && !pwrite && pready) begin
                  if (prdata !== sys_data_i)
                     $error("ERROR! Data Read is not same as expected data");
               end
            end
            // Subprocess c: If !got -> timeout and error
            else begin
               timeout = 1'b1;
               $error("ERROR: Timeout of Read request");
            end
         end
      join_any
      disable fork;
//      @(posedge pclk);
//      sys_ready_i <= 1'b0;


//@(posedge pclk);
if (write_read) begin
	sys_ready_i = 1'b1;
	#5; 
	sys_ready_i = 1'b0;
	#5;
end
else
	@(posedge pclk);
//	@(posedge pready);
//      #5;

   endtask







   //

   // END PART 3


   // Clock Modeling
   initial begin
        pclk      = 1'b1;
        forever
            #5 pclk = ~pclk;
   end

   // Checker for verifying the read data
   initial begin
     forever begin
         @(posedge pclk);
         if(pready) begin
           if(psel && penable && !pwrite) begin
             // Checks whether the read data is the intended data
             if(!(prdata == sys_data_i)) begin
               $error("ERROR! Data Read and Data supposed to be read are different");
             end
           end
         end
      end
   end

   initial begin
         drive();
   end

   task drive();

    presetn     = 1'b0;
    sys_ready_i = 1'b0;
    sys_addr_i  = 32'h00000000;
    sys_data_i  = 32'h00000000;
    sys_write_i = 1'b0;

    #15;
    presetn     = 1'b1;
    sys_ready_i = 1'b0;
    sys_addr_i  = 32'h00000000;
    sys_data_i  = 32'h00000000;
    sys_write_i = 1'b0;

    // PART 1: Write Test cases to test the task written in Part 1 above - 

    `ifdef TEST1


      master_slave_write_miss(1'b1, 32'h87654321, 32'h9abcdef0, 1'b1);
      master_slave_write_miss(1'b1, 32'h9abcdef0, 32'h87654321, 1'b1);

      // TO-DO: 1.2 - Write testcases to do 2 read operations using the task created in PART 1 section
      
  master_slave_read_hit(1'b1, 32'h87654321, 32'h9ABCDEF0, 1'b0);
  master_slave_read_hit(1'b1, 32'h9ABCDEF0, 32'h87654321, 1'b0);

      // TO-DO: 1.1 - Testcase to cover access_setup state coverage
master_slave_write_hit_cp(1'b1, 32'h87654321, 32'hDEADBEEF, 1'b1);
master_slave_read_hit   (1'b1, 32'h87654321, 32'hDEADBEEF, 1'b0);
      
sys_ready_i = 1'b0;
#10;
      //

      $display("LAB3: TO-DO: 1 - Test Case 1 finished at time %t", $time());

    `endif


    // PART 2: Write test cases to test the task written in Part 2 above - 

    `ifdef TEST2

      // TO-DO: 2 - Write test cases to do 2 write and 2 read operations using the task created in PART 2 section
// Two writes
master_slave_write_read(1'b1, 32'h12345678, 32'h9ABCDEF0, 1'b1);
master_slave_write_read(1'b1, 32'h9ABCDEF0, 32'h12345678, 1'b1);

// Two reads
master_slave_write_read(1'b1, 32'h12345678, 32'h9ABCDEF0, 1'b0);
master_slave_write_read(1'b1, 32'h9ABCDEF0, 32'h12345678, 1'b0);
      
      //
sys_ready_i = 1'b0;
#10;
      $display("LAB3: TO-DO: 2 - Test Case 2 finished at time %t", $time());

    `endif


    // PART 3: Write test cases to test Part 3 that is given above -

    `ifdef TEST3

      // TO-DO: 3 Write test cases to do 2 writes and 2 reads, you can use the task created in PART 2 for read opetations
      
      
      // You can test the read data check by changing the data while doing the read request.
      // Create a testcase to test the read data checker
        // Two writes
//sys_ready_i = 1;
  master_slave_write_read_cp(1'b1, 32'h12345678, 32'h9ABCDEF1, 1'b1);
  master_slave_write_read_cp(1'b1, 32'h9ABCDEF1, 32'h12345678, 1'b1);
//  sys_ready_i = 1;
  // Two reads
  master_slave_write_read_cp(1'b1, 32'h12345678, 32'h9ABCDEF1, 1'b0);
  master_slave_write_read_cp(1'b1, 32'h9ABCDEF1, 32'h12345678, 1'b0);
//  sys_ready_i = 1;
  // Intentional read-data mismatch test
  master_slave_write_read    (1'b1, 32'h12345678, 32'hBEEFDEEE, 1'b1); // 
//  master_slave_write_read    (1'b1, 32'h12345678, 32'hBEEFDEAD, 1'b0); // 
  master_slave_write_read    (1'b1, 32'h12345678, 32'hBEEFDEEE, 1'b0); //
sys_ready_i = 1'b0;

      //

      $display("LAB3: TO-DO: 3 - Test Case 3 finished at time %t", $time());

    `endif


    sys_ready_i = 1'b0;
    sys_addr_i  = 32'h00000000;
    sys_data_i  = 32'h00000000;
    sys_write_i = 1'b0;

  endtask

endmodule
