## How to run
cd sim

xvlog -sv -L uvm -f filelist.f
xelab tb_top -debug typical -s top_sim -L uvm

xsim top_sim -runall