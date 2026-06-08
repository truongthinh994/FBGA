proc vsimulink {args} {

  lappend sllibarg -foreign \{simlinkserver \{C:/Program Files/MATLAB/R2025a/toolbox/edalink/extensions/modelsim/windows64/liblfmhdls_tmwvs.dll\}
  if {[catch {lsearch -exact $args -socket} idx]==0  && $idx >= 0} {
    set socket [lindex $args [expr {$idx + 1}]]
    set args [lreplace $args $idx [expr {$idx + 1}]]
    append socketarg " \; -socket " "$socket"
    lappend sllibarg $socketarg
  }
  set runmode "GUI"
  if { $runmode == "Batch" || $runmode == "Batch with Xterm"} {
    lappend sllibarg " \; -batch"
  }
  lappend sllibarg \}
  set args [linsert $args 0 vsim]
  lappend args [join $sllibarg]
  uplevel 1 [join $args]
}
proc vsimmatlab {args} {

  lappend mllibarg -foreign \{matlabclient \{C:/Program Files/MATLAB/R2025a/toolbox/edalink/extensions/modelsim/windows64/liblfmhdlc_tmwvs.dll\}
  lappend mllibarg \}
  lappend mlinput 
  lappend mlinput [join $args]
  lappend mlinput [join $mllibarg]
   set mlinput [linsert $mlinput 0 vsim]
  uplevel 1 [join $mlinput]
}
proc vsimmatlabsysobj {args} {

  lappend sllibarg -foreign \{matlabsysobjserver \{C:/Program Files/MATLAB/R2025a/toolbox/edalink/extensions/modelsim/windows64/liblfmhdls_tmwvs.dll\}
  if {[catch {lsearch -exact $args -socket} idx]==0  && $idx >= 0} {
    set socket [lindex $args [expr {$idx + 1}]]
    set args [lreplace $args $idx [expr {$idx + 1}]]
    append socketarg " \; -socket " "$socket"
    lappend sllibarg $socketarg
  }
  set runmode "GUI"
  if { $runmode == "Batch" || $runmode == "Batch with Xterm"} {
    lappend sllibarg " \; -batch"
  }
  lappend sllibarg \}
  set args [linsert $args 0 vsim]
  lappend args [join $sllibarg]
  uplevel 1 [join $args]
}
cd {C:/Users/LENOVO/Desktop/FBGA/Final_V3/CK}
vlib work
vmap work work
vcom -2008 -work work -explicit -vopt -stats=none {adder .vhd} {mux2 .vhd} {program_counter.vhd} {instruction_memory.vhd} {data_memory .vhd} {register_file.vhd} {imm_extend.vhd} {alu.vhd} {main_decoder .vhd} {alu_decoder .vhd} {and_gate .vhd} {control_unit .vhd} {RV32I .vhd}
vsimulink work.rv32i
add wave -r sim:/rv32i/*
