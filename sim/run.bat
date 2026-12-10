@echo off
setlocal

cd /d "%~dp0"
                                                                                    
set TEST=%~1
set SEED=%~2
if "%SEED%"=="" set SEED=1
                                                                                    
call xvlog -sv -L uvm -f filelist.f
call xelab tb_top -debug typical -s top_sim -L uvm
call xsim top_sim -sv_seed %SEED% -testplusarg "UVM_TESTNAME=%TEST%" -R

endlocal