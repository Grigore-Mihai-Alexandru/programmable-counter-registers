onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /testbench/clk
add wave -noupdate /testbench/rst_n
add wave -noupdate /testbench/valid
add wave -noupdate /testbench/rd_wr
add wave -noupdate /testbench/addr
add wave -noupdate /testbench/d_in
add wave -noupdate /testbench/d_out
add wave -noupdate /testbench/counter_value
add wave -noupdate /testbench/overflow_o
add wave -noupdate -expand -group dut /testbench/dut/clk_i
add wave -noupdate -expand -group dut /testbench/dut/rst_ni
add wave -noupdate -expand -group dut /testbench/dut/valid_i
add wave -noupdate -expand -group dut /testbench/dut/rd_wr_i
add wave -noupdate -expand -group dut /testbench/dut/addr_i
add wave -noupdate -expand -group dut /testbench/dut/d_in
add wave -noupdate -expand -group dut /testbench/dut/d_out
add wave -noupdate -expand -group dut -radix unsigned /testbench/dut/count_o
add wave -noupdate -expand -group dut /testbench/dut/overflow_o
add wave -noupdate -expand -group dut /testbench/dut/ctl
add wave -noupdate -expand -group dut -radix unsigned /testbench/dut/counter_value
add wave -noupdate -expand -group dut -radix unsigned /testbench/dut/data_in
add wave -noupdate -expand -group dut -radix unsigned /testbench/dut/limit
add wave -noupdate -expand -group dut /testbench/dut/enable
add wave -noupdate -expand -group dut /testbench/dut/up_down
add wave -noupdate -expand -group dut -radix unsigned /testbench/dut/clk_div
add wave -noupdate -expand -group dut /testbench/dut/continue_at_overflow
add wave -noupdate -expand -group dut /testbench/dut/load
add wave -noupdate -expand -group dut /testbench/dut/cnt_aux
add wave -noupdate -expand -group dut /testbench/dut/aux_en
add wave -noupdate /testbench/dut/start_is_past_limit
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {111 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 252
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {111 ns} {354 ns}
