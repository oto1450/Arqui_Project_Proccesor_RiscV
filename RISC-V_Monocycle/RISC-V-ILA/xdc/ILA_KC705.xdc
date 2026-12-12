## ==========================================================
## Reloj de sistema 200 MHz diferencial (SYSCLK) - KC705
## El periodo lo define el IP clk_wiz_0 (no duplicar create_clock)
## ==========================================================
set_property PACKAGE_PIN AD12 [get_ports SYSCLK_P]
set_property PACKAGE_PIN AD11 [get_ports SYSCLK_N]
set_property IOSTANDARD LVDS  [get_ports {SYSCLK_P SYSCLK_N}]

## ==========================================================
## Reset: botón central GPIO_SW_C (SW5), activo alto
## ==========================================================
set_property PACKAGE_PIN G12  [get_ports CPU_RESET]
set_property IOSTANDARD LVCMOS25 [get_ports CPU_RESET]
set_false_path -from [get_ports CPU_RESET]

## ==========================================================
## Banco de configuración
## ==========================================================
set_property CFGBVS VCCO        [current_design]
set_property CONFIG_VOLTAGE 2.5 [current_design]

## ==========================================================
## DONT_TOUCH (rutas relativas al top Wrapper_ILA)
## Opcional: solo si la optimización elimina señales que necesitas
## ==========================================================
set_property DONT_TOUCH true [get_cells RISC/datapath_inst]
set_property DONT_TOUCH true [get_cells RISC/control_unit_inst]