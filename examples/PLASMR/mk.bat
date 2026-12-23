@echo off
tools\vasm -nomsg=2050 -nomsg=2054 -nomsg=2052 -devpac -quiet -Fbin -I%XSDK%/human68k/include -o PLASM.R plasmr.asm
if errorlevel 1 goto error
echo UNPACKED EXE:
ls -l PLASM.R
echo -------------------------------------------------------------
echo PLASM.R >AUTOEXEC.BAT
python tools\xdftool.py c PLASM.XDF HUMAN.SYS COMMAND.X PLASM.R AUTOEXEC.BAT
del AUTOEXEC.BAT
echo -------------------------------------------------------------
:error
