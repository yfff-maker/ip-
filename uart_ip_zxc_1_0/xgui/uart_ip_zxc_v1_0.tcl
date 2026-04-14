# Definitional proc to organize widgets for parameters.
proc init_gui { IPINST } {
  ipgui::add_param $IPINST -name "Component_Name"
  #Adding Page
  set Page_0 [ipgui::add_page $IPINST -name "Page 0"]
  ipgui::add_param $IPINST -name "C_S00_AXI_DATA_WIDTH" -parent ${Page_0} -widget comboBox
  ipgui::add_param $IPINST -name "C_S00_AXI_ADDR_WIDTH" -parent ${Page_0}
  ipgui::add_param $IPINST -name "C_S00_AXI_BASEADDR" -parent ${Page_0}
  ipgui::add_param $IPINST -name "C_S00_AXI_HIGHADDR" -parent ${Page_0}

  ipgui::add_param $IPINST -name "UART_CLK_FRE"
  ipgui::add_param $IPINST -name "UART_BAUD_RATE"
  ipgui::add_param $IPINST -name "UART_PARITY_TYPE"
  ipgui::add_param $IPINST -name "UART_STOP_BITS"
  ipgui::add_param $IPINST -name "UART_DATA_BITS"
  ipgui::add_param $IPINST -name "UART_TX_BUFFER_SIZE"
  ipgui::add_param $IPINST -name "UART_RX_BUFFER_SIZE"
  ipgui::add_param $IPINST -name "UART_WAIT_BITS"

}

proc update_PARAM_VALUE.UART_BAUD_RATE { PARAM_VALUE.UART_BAUD_RATE } {
	# Procedure called to update UART_BAUD_RATE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.UART_BAUD_RATE { PARAM_VALUE.UART_BAUD_RATE } {
	# Procedure called to validate UART_BAUD_RATE
	return true
}

proc update_PARAM_VALUE.UART_CLK_FRE { PARAM_VALUE.UART_CLK_FRE } {
	# Procedure called to update UART_CLK_FRE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.UART_CLK_FRE { PARAM_VALUE.UART_CLK_FRE } {
	# Procedure called to validate UART_CLK_FRE
	return true
}

proc update_PARAM_VALUE.UART_DATA_BITS { PARAM_VALUE.UART_DATA_BITS } {
	# Procedure called to update UART_DATA_BITS when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.UART_DATA_BITS { PARAM_VALUE.UART_DATA_BITS } {
	# Procedure called to validate UART_DATA_BITS
	return true
}

proc update_PARAM_VALUE.UART_PARITY_TYPE { PARAM_VALUE.UART_PARITY_TYPE } {
	# Procedure called to update UART_PARITY_TYPE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.UART_PARITY_TYPE { PARAM_VALUE.UART_PARITY_TYPE } {
	# Procedure called to validate UART_PARITY_TYPE
	return true
}

proc update_PARAM_VALUE.UART_RX_BUFFER_SIZE { PARAM_VALUE.UART_RX_BUFFER_SIZE } {
	# Procedure called to update UART_RX_BUFFER_SIZE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.UART_RX_BUFFER_SIZE { PARAM_VALUE.UART_RX_BUFFER_SIZE } {
	# Procedure called to validate UART_RX_BUFFER_SIZE
	return true
}

proc update_PARAM_VALUE.UART_STOP_BITS { PARAM_VALUE.UART_STOP_BITS } {
	# Procedure called to update UART_STOP_BITS when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.UART_STOP_BITS { PARAM_VALUE.UART_STOP_BITS } {
	# Procedure called to validate UART_STOP_BITS
	return true
}

proc update_PARAM_VALUE.UART_TX_BUFFER_SIZE { PARAM_VALUE.UART_TX_BUFFER_SIZE } {
	# Procedure called to update UART_TX_BUFFER_SIZE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.UART_TX_BUFFER_SIZE { PARAM_VALUE.UART_TX_BUFFER_SIZE } {
	# Procedure called to validate UART_TX_BUFFER_SIZE
	return true
}

proc update_PARAM_VALUE.UART_WAIT_BITS { PARAM_VALUE.UART_WAIT_BITS } {
	# Procedure called to update UART_WAIT_BITS when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.UART_WAIT_BITS { PARAM_VALUE.UART_WAIT_BITS } {
	# Procedure called to validate UART_WAIT_BITS
	return true
}

proc update_PARAM_VALUE.C_S00_AXI_DATA_WIDTH { PARAM_VALUE.C_S00_AXI_DATA_WIDTH } {
	# Procedure called to update C_S00_AXI_DATA_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_S00_AXI_DATA_WIDTH { PARAM_VALUE.C_S00_AXI_DATA_WIDTH } {
	# Procedure called to validate C_S00_AXI_DATA_WIDTH
	return true
}

proc update_PARAM_VALUE.C_S00_AXI_ADDR_WIDTH { PARAM_VALUE.C_S00_AXI_ADDR_WIDTH } {
	# Procedure called to update C_S00_AXI_ADDR_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_S00_AXI_ADDR_WIDTH { PARAM_VALUE.C_S00_AXI_ADDR_WIDTH } {
	# Procedure called to validate C_S00_AXI_ADDR_WIDTH
	return true
}

proc update_PARAM_VALUE.C_S00_AXI_BASEADDR { PARAM_VALUE.C_S00_AXI_BASEADDR } {
	# Procedure called to update C_S00_AXI_BASEADDR when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_S00_AXI_BASEADDR { PARAM_VALUE.C_S00_AXI_BASEADDR } {
	# Procedure called to validate C_S00_AXI_BASEADDR
	return true
}

proc update_PARAM_VALUE.C_S00_AXI_HIGHADDR { PARAM_VALUE.C_S00_AXI_HIGHADDR } {
	# Procedure called to update C_S00_AXI_HIGHADDR when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_S00_AXI_HIGHADDR { PARAM_VALUE.C_S00_AXI_HIGHADDR } {
	# Procedure called to validate C_S00_AXI_HIGHADDR
	return true
}


proc update_MODELPARAM_VALUE.C_S00_AXI_DATA_WIDTH { MODELPARAM_VALUE.C_S00_AXI_DATA_WIDTH PARAM_VALUE.C_S00_AXI_DATA_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_S00_AXI_DATA_WIDTH}] ${MODELPARAM_VALUE.C_S00_AXI_DATA_WIDTH}
}

proc update_MODELPARAM_VALUE.C_S00_AXI_ADDR_WIDTH { MODELPARAM_VALUE.C_S00_AXI_ADDR_WIDTH PARAM_VALUE.C_S00_AXI_ADDR_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_S00_AXI_ADDR_WIDTH}] ${MODELPARAM_VALUE.C_S00_AXI_ADDR_WIDTH}
}

proc update_MODELPARAM_VALUE.UART_CLK_FRE { MODELPARAM_VALUE.UART_CLK_FRE PARAM_VALUE.UART_CLK_FRE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.UART_CLK_FRE}] ${MODELPARAM_VALUE.UART_CLK_FRE}
}

proc update_MODELPARAM_VALUE.UART_BAUD_RATE { MODELPARAM_VALUE.UART_BAUD_RATE PARAM_VALUE.UART_BAUD_RATE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.UART_BAUD_RATE}] ${MODELPARAM_VALUE.UART_BAUD_RATE}
}

proc update_MODELPARAM_VALUE.UART_PARITY_TYPE { MODELPARAM_VALUE.UART_PARITY_TYPE PARAM_VALUE.UART_PARITY_TYPE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.UART_PARITY_TYPE}] ${MODELPARAM_VALUE.UART_PARITY_TYPE}
}

proc update_MODELPARAM_VALUE.UART_STOP_BITS { MODELPARAM_VALUE.UART_STOP_BITS PARAM_VALUE.UART_STOP_BITS } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.UART_STOP_BITS}] ${MODELPARAM_VALUE.UART_STOP_BITS}
}

proc update_MODELPARAM_VALUE.UART_DATA_BITS { MODELPARAM_VALUE.UART_DATA_BITS PARAM_VALUE.UART_DATA_BITS } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.UART_DATA_BITS}] ${MODELPARAM_VALUE.UART_DATA_BITS}
}

proc update_MODELPARAM_VALUE.UART_TX_BUFFER_SIZE { MODELPARAM_VALUE.UART_TX_BUFFER_SIZE PARAM_VALUE.UART_TX_BUFFER_SIZE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.UART_TX_BUFFER_SIZE}] ${MODELPARAM_VALUE.UART_TX_BUFFER_SIZE}
}

proc update_MODELPARAM_VALUE.UART_RX_BUFFER_SIZE { MODELPARAM_VALUE.UART_RX_BUFFER_SIZE PARAM_VALUE.UART_RX_BUFFER_SIZE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.UART_RX_BUFFER_SIZE}] ${MODELPARAM_VALUE.UART_RX_BUFFER_SIZE}
}

proc update_MODELPARAM_VALUE.UART_WAIT_BITS { MODELPARAM_VALUE.UART_WAIT_BITS PARAM_VALUE.UART_WAIT_BITS } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.UART_WAIT_BITS}] ${MODELPARAM_VALUE.UART_WAIT_BITS}
}

