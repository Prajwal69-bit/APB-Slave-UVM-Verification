vlib work
vlog -sv +cover=bcestf +incdir+../tb ../rtl/apb_slave_ram.sv ../tb/apb_if.sv ../tb/apb_pkg.sv ../tb/tb_top.sv
vopt +acc tb_top -o tb_top_opt
vsim -coverage tb_top_opt +UVM_TESTNAME=apb_regression_test
add wave -r /*
run -all
coverage save apb_cov.ucdb
vcover report -details apb_cov.ucdb -output apb_cov_report.txt