## Clock Signal (125 MHz onboard oscillator -> period = 8.000 ns)
set_property -dict { PACKAGE_PIN H16   IOSTANDARD LVCMOS33 } [get_ports { clk }];
create_clock -add -name sys_clk_pin -period 20.000 -waveform {0 10.000} [get_ports { clk }];

## Slide Switches (SW0, SW1)
set_property -dict { PACKAGE_PIN M20   IOSTANDARD LVCMOS33 } [get_ports { sw0 }];
set_property -dict { PACKAGE_PIN M19   IOSTANDARD LVCMOS33 } [get_ports { sw1 }];

## Standard LEDs (LD0, LD1)
set_property -dict { PACKAGE_PIN R14   IOSTANDARD LVCMOS33 } [get_ports { Led0 }];
set_property -dict { PACKAGE_PIN P14   IOSTANDARD LVCMOS33 } [get_ports { Led1 }];

## Push Button BTN0 as synchronous/asynchronous active-high reset
## (In the Arty Z7 schematic, BTN0..BTN3 connect to 3.3V when pressed)
set_property -dict { PACKAGE_PIN D19   IOSTANDARD LVCMOS33 } [get_ports { reset }];

