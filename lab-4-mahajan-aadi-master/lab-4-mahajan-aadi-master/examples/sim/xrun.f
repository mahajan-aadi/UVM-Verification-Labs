// To run XRUN with GUI, type: "xrun -f xrun.f +gui"
// To run XRUN with no GUI, type: "xrun -f xrun.f"

// include directories
// tells the tool where to looks for files specified
// using the `include directive
//-incdir ${ABVIP_INST_DIR}/apb3/rtl
-incdir ${example_dir}/sim/rtl
-define ABVIP_SIM

// RTL design files:
// No command line option is required. Just list the path to the files.
${example_dir}/sim/rtl/apb_master.v
${example_dir}/sim/rtl/apb3_monitor.sv
${example_dir}/sim/rtl/lv2_apb_interface.sv
${example_dir}/sim/rtl/lv2_apb3_monitor.sv
//compile design files
${example_dir}/sim/rtl/lv2/def_lv2.sv
${example_dir}/sim/rtl/common/addr_segregator_proc.svp
${example_dir}/sim/rtl/lv2/lru_block_lv2.svp
${example_dir}/sim/rtl/common/blk_hit_proc_md.svp
${example_dir}/sim/rtl/common/access_blk_proc_md.svp
${example_dir}/sim/rtl/common/free_blk_md.svp
${example_dir}/sim/rtl/common/blk_to_be_accessed_md.svp
${example_dir}/sim/rtl/lv2/addr_segregator_proc_lv2.svp
${example_dir}/sim/rtl/lv2/main_func_lv2.svp
${example_dir}/sim/rtl/lv2/cache_block_lv2.svp
${example_dir}/sim/rtl/lv2/cache_controller_lv2.svp
${example_dir}/sim/rtl/lv2/cache_wrapper_lv2.sv
${example_dir}/sim/rtl/lv1/def_lv1.sv
${example_dir}/sim/rtl/lv1/access_blk_snoop_md.svp
${example_dir}/sim/rtl/lv1/addr_segregator_snoop.svp
${example_dir}/sim/rtl/lv1/blk_hit_snoop_md.svp
${example_dir}/sim/rtl/lv1/blk_to_be_accessed_snoop_md.svp
${example_dir}/sim/rtl/lv1/lru_block_lv1.svp
${example_dir}/sim/rtl/lv1/mesi_fsm_lv1.svp
${example_dir}/sim/rtl/lv1/main_func_lv1_il.svp
${example_dir}/sim/rtl/lv1/main_func_lv1_dl.svp
${example_dir}/sim/rtl/lv1/cache_controller_lv1_il.svp
${example_dir}/sim/rtl/lv1/cache_controller_lv1_dl.svp
${example_dir}/sim/rtl/lv1/cache_block_lv1_il.svp
${example_dir}/sim/rtl/lv1/cache_block_lv1_dl.svp
${example_dir}/sim/rtl/lv1/cache_wrapper_lv1_il.svp
${example_dir}/sim/rtl/lv1/cache_wrapper_lv1_dl.svp
${example_dir}/sim/rtl/lv1/cache_lv1_unicore.sv
${example_dir}/sim/rtl/lv1/cache_lv1_ip.sv
${example_dir}/sim/rtl/gold/memory.sv
${example_dir}/sim/rtl/gold/lrs_arbiter.sv
${example_dir}/sim/top.v

// Dynamic ABV Performance Options
// The three options below have been made default in 12.1
// Uncomment the options below, if using XCELIUM 12.1 before releases
// -abvoptrange
// -abvsvfopt
// -abvnovarchange

// Tcl command files:
// Specify the path to the tcl file called *.tcl in this directory
-input ${example_dir}/sim/xrun.tcl
-sv

// Top
-top top

-access rwc
-assert

-coverage A                   // record "all" coverage
-covoverwrite                 // overwrite existing coverage db
-covfile ./cov_conf.ccf     // feed in coverage configuration file
