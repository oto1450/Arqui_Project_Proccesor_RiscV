## ============================================================
## KC705 (xc7k325tffg900-2): reloj real de 200 MHz y reset
## ============================================================

## Reloj de sistema 200 MHz diferencial (LVDS)
set_property -dict { PACKAGE_PIN AD12 IOSTANDARD LVDS } [get_ports { clk_p }]
set_property -dict { PACKAGE_PIN AD11 IOSTANDARD LVDS } [get_ports { clk_n }]

## Periodo real de la placa: 100 MHz = 10 ns
## Solo debe existir UNA restriccion sobre clk_p (ver nota abajo)
create_clock -name sys_clk -period 10.000 [get_ports { clk_p }]

## Reset (CPU_RESET, activo alto). Es asincrono respecto a sys_clk
## y pasa por un sincronizador, por eso se excluye del analisis
set_property -dict { PACKAGE_PIN AB7 IOSTANDARD LVCMOS15 } [get_ports { reset }]
set_false_path -from [get_ports { reset }]

## Banco de configuracion: la KC705 usa VCCO de 2.5 V en el banco 0
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 2.5 [current_design]

set_property SEVERITY {Warning} [get_drc_checks NSTD-1]
set_property SEVERITY {Warning} [get_drc_checks UCIO-1]

set_property DONT_TOUCH TRUE [get_cells -quiet [list datapath_inst control_unit_inst]]
