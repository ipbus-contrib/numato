# Board-level constraints for the Numato Tagus (Artix-7 XC7A200T-2FBG484I)
#
# Pin assignments from the Numato Tagus master XDC (TagusArtix7PCIExpressDevelopmentBoard.xdc)
# and schematic. Expected top-level port names:
#   eth_clk_p/n       125 MHz GTP reference clock (MGTREFCLK1_216 = FMC GBTCLK0_M2C)
#   eth_rx_p/n        SFP1 receive  (GTP quad 216 channel 2)
#   eth_tx_p/n        SFP1 transmit (GTP quad 216 channel 2)
#   eth_sfp_los       SFP1 RX_LOS
#   eth_sfp_tx_dis    SFP1 TX_DSBL
#   leds[2:0]         RGB LED (active low)
#
# NB: FMC banks 15 and 16 are powered from VADJ, which is set by jumper J2
# (no jumper = 3.3V, 1-2 = 2.5V, 3-4 = 1.8V, 5-6 = 1.5V, 7-8 = 1.2V).
# IO standards for FMC signals are set by the mezzanine-specific constraints.

# Configuration: N25Q128 quad-SPI flash, 3.3V configuration banks
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 66 [current_design]

# Ethernet GTP reference clock (125 MHz). Dedicated MGT pins: no IOSTANDARD.
create_clock -period 8.000 -name eth_refclk [get_ports eth_clk_p]
set_property PACKAGE_PIN F10 [get_ports eth_clk_p]
set_property PACKAGE_PIN E10 [get_ports eth_clk_n]

# Ethernet monitor clock (62.5 MHz)
create_clock -period 16.000 -name clk_dc [get_pins infra/eth/dc_buf/O]

# The GTP RXOUTCLK/TXOUTCLK clocks only exist once the IP constraints are loaded
# (not during synthesis), so only add the clock groups that are non-empty.
set clk_grps [list]
foreach c [list \
    [get_clocks -quiet -include_generated_clocks eth_refclk] \
    [get_clocks -quiet -include_generated_clocks [get_clocks -quiet -filter {name =~ infra/eth/phy/*/RXOUTCLK}]] \
    [get_clocks -quiet -include_generated_clocks [get_clocks -quiet -filter {name =~ infra/eth/phy/*/TXOUTCLK}]] \
] {
    if {[llength $c] != 0} {lappend clk_grps -group $c}
}
if {[llength $clk_grps] > 2} {
    set_clock_groups -asynchronous {*}$clk_grps
}

# SFP1 (GTP quad 216 channel 2). Package pins select the GTP channel.
set_property PACKAGE_PIN B10 [get_ports eth_rx_p]
set_property PACKAGE_PIN A10 [get_ports eth_rx_n]
set_property PACKAGE_PIN B6 [get_ports eth_tx_p]
set_property PACKAGE_PIN A6 [get_ports eth_tx_n]

set_property IOSTANDARD LVCMOS33 [get_ports {eth_sfp_los eth_sfp_tx_dis}]
set_property PACKAGE_PIN AB21 [get_ports eth_sfp_los]
set_property PACKAGE_PIN V22 [get_ports eth_sfp_tx_dis]
false_path {eth_sfp_los eth_sfp_tx_dis} eth_refclk

# RGB LED (active low)
set_property IOSTANDARD LVCMOS33 [get_ports {leds[*]}]
set_property PACKAGE_PIN W21 [get_ports {leds[0]}]
set_property PACKAGE_PIN W22 [get_ports {leds[1]}]
set_property PACKAGE_PIN AA20 [get_ports {leds[2]}]
false_path {leds[*]} eth_refclk
