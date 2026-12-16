## How to run
cd sim

xvlog -sv -L uvm -f filelist.f
xelab tb_top -debug typical -s top_sim -L uvm

xsim.bat --% top_sim -testplusarg "UVM_TESTNAME=base_test" -R   

or .\sim\run.bat base_test 2

