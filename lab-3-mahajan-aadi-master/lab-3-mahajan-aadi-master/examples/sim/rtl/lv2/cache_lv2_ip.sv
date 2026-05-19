//=====================================================================
// Project : 1 core MESI cache design
// File Name : cache_lv2_ip.sv
// Description : lv2 cache for IP level testing
// Designer : MikeQ
//=====================================================================
// Notable Change History:
// Date By   Version Change Description
// 2024/12/05  1.0     Initial Release
//=====================================================================

module cache_lv2_ip #(
                            parameter ASSOC_LV2              = `ASSOC_LV2          ,
                            parameter ASSOC_WID_LV2          = `ASSOC_WID_LV2      ,
                            parameter DATA_WID_LV2           = `DATA_WID_LV2       ,
                            parameter ADDR_WID_LV2           = `ADDR_WID_LV2       ,
                            parameter INDEX_MSB_LV2          = `INDEX_MSB_LV2      ,
                            parameter INDEX_LSB_LV2          = `INDEX_LSB_LV2      ,
                            parameter TAG_MSB_LV2            = `TAG_MSB_LV2        ,
                            parameter TAG_LSB_LV2            = `TAG_LSB_LV2        ,
                            parameter OFFSET_MSB_LV2         = `OFFSET_MSB_LV2     ,
                            parameter OFFSET_LSB_LV2         = `OFFSET_LSB_LV2     ,
                            parameter CACHE_DATA_WID_LV2     = `CACHE_DATA_WID_LV2 ,
                            parameter CACHE_TAG_MSB_LV2      = `CACHE_TAG_MSB_LV2  ,
                            parameter CACHE_TAG_LSB_LV2      = `CACHE_TAG_LSB_LV2  ,
                            parameter CACHE_DEPTH_LV2        = `CACHE_DEPTH_LV2    ,
                            parameter CACHE_MESI_MSB_LV2     = `CACHE_MESI_MSB_LV2 ,
                            parameter CACHE_MESI_LSB_LV2     = `CACHE_MESI_LSB_LV2 ,
                            parameter CACHE_TAG_MESI_WID_LV2 = `CACHE_TAG_MESI_WID_LV2 ,
                            parameter MESI_WID_LV2           = `MESI_WID_LV2       ,
                            parameter OFFSET_WID_LV2         = `OFFSET_WID_LV2     ,
                            parameter TAG_WID_LV2            = `TAG_WID_LV2
                             )
                             (
                             input                             pclk                    ,
                             input                             presetn                 ,
                             input  [ADDR_WID_LV2 - 1     : 0] paddr                   ,
                             input                             psel                    ,
                             input                             penable                 ,
                             input                             pwrite                  ,
                             input  [DATA_WID_LV2 - 1     : 0] pwdata                  ,
                             output                            pready                  ,
                             output reg [DATA_WID_LV2 - 1 : 0] prdata                  ,
                             output                            pslverr                 
                         );

    // arbiter connections

    wire [           3       : 0] bus_lv1_lv2_gnt_proc  ;
    wire [           3       : 0] bus_lv1_lv2_req_proc  ;
    wire [           3       : 0] bus_lv1_lv2_gnt_snoop ;
    wire [           3       : 0] bus_lv1_lv2_req_snoop ;
    wire                          bus_lv1_lv2_gnt_lv2   ;
    wire                          bus_lv1_lv2_req_lv2   ;

    assign bus_lv1_lv2_req_proc[0] = psel;  // all APB requests look like PROC0 requests

    // memory connections

    wire [DATA_WID_LV2 - 1   : 0] data_bus_lv2_mem    ;
    wire [ADDR_WID_LV2 - 1   : 0] addr_bus_lv2_mem    ;
    wire 			  mem_rd              ;
    wire 			  mem_wr              ;
    wire 			  mem_wr_done         ;
    wire                          data_in_bus_lv2_mem ;

    // instantiate LV2 cache
    cache_wrapper_lv2 #(
                        .ASSOC(ASSOC_LV2),
                        .ASSOC_WID(ASSOC_WID_LV2),
                        .DATA_WID(DATA_WID_LV2),
                        .ADDR_WID(ADDR_WID_LV2),
                        .INDEX_MSB(INDEX_MSB_LV2),
                        .INDEX_LSB(INDEX_LSB_LV2),
                        .TAG_MSB(TAG_MSB_LV2),
                        .TAG_LSB(TAG_LSB_LV2),
                        .OFFSET_MSB(OFFSET_MSB_LV2),
                        .OFFSET_LSB(OFFSET_LSB_LV2),
                        .CACHE_DATA_WID(CACHE_DATA_WID_LV2),
                        .CACHE_TAG_MSB(CACHE_TAG_MSB_LV2),
                        .CACHE_TAG_LSB(CACHE_TAG_LSB_LV2),
                        .CACHE_DEPTH(CACHE_DEPTH_LV2),
                        .CACHE_MESI_MSB(CACHE_MESI_MSB_LV2),
                        .CACHE_MESI_LSB(CACHE_MESI_LSB_LV2),
                        .CACHE_TAG_MESI_WID(CACHE_TAG_MESI_WID_LV2),
                        .MESI_WID(MESI_WID_LV2),
                        .OFFSET_WID(OFFSET_WID_LV2),
                        .TAG_WID(TAG_WID_LV2)
                    )
                     inst_cache_wrapper_lv2 (
                                            .pclk(pclk),
                                            .presetn(presetn),
                                            .paddr(paddr),
                                            .psel(psel),
                                            .penable(penable),
                                            .pwrite(pwrite),
                                            .pwdata(pwdata),
                                            .pready(pready),
                                            .prdata(prdata),
                                            .pslverr(pslverr),
                                            .data_bus_lv2_mem(data_bus_lv2_mem),
                                            .addr_bus_lv2_mem(addr_bus_lv2_mem),
                                            .mem_rd(mem_rd),
                                            .mem_wr(mem_wr),
                                            .mem_wr_done(mem_wr_done),
                                            .bus_lv1_lv2_gnt_lv2(bus_lv1_lv2_gnt_lv2),
                                            .bus_lv1_lv2_req_lv2(bus_lv1_lv2_req_lv2),
                                            .data_in_bus_lv2_mem(data_in_bus_lv2_mem)
                                        );

    // instantiate memory golden model
    memory #(
            .DATA_WID(DATA_WID_LV2),
            .ADDR_WID(ADDR_WID_LV2)
            )
             inst_memory (
                            .clk                (pclk               ),
                            .data_bus_lv2_mem   (data_bus_lv2_mem   ),
                            .addr_bus_lv2_mem   (addr_bus_lv2_mem   ),
                            .mem_rd             (mem_rd             ),
                            .mem_wr             (mem_wr             ),
                            .mem_wr_done        (mem_wr_done        ),
                            .data_in_bus_lv2_mem(data_in_bus_lv2_mem)
                         );

    // instantiate arbiter golden model
    lrs_arbiter  inst_arbiter (
                                    .clk(pclk),
                                    .bus_lv1_lv2_gnt_proc (bus_lv1_lv2_gnt_proc ),
                                    .bus_lv1_lv2_req_proc (bus_lv1_lv2_req_proc ),
                                    .bus_lv1_lv2_gnt_snoop(bus_lv1_lv2_gnt_snoop),
                                    .bus_lv1_lv2_req_snoop(bus_lv1_lv2_req_snoop),
                                    .bus_lv1_lv2_gnt_lv2  (bus_lv1_lv2_gnt_lv2  ),
                                    .bus_lv1_lv2_req_lv2  (bus_lv1_lv2_req_lv2  )
                               );

endmodule
