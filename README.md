# numato

IPbus board support for Numato Lab FPGA boards, laid out like
[ipbus-contrib/enclustra](https://github.com/ipbus-contrib/enclustra).

## Boards

### Tagus (`boards/tagus`)

Numato Tagus Artix-7 PCI Express development board (XC7A200T-2FBG484I).

* `cfg/a200.dep` – device settings (xc7a200t / fbg484 / -2)
* `cfg/tagus.dep` – board infrastructure and board-level constraints
* `hdl/tagus_infra.vhd` – clocks, 1000BASE-X Ethernet (GTP, SFP1) and IPbus control
* `ucf/tagus.tcl` – configuration, GTP refclk, SFP1 and LED constraints

The Tagus has no Ethernet PHY. IPbus runs over 1000BASE-X on SFP1 (GTP quad 216
channel 2), the same way as the ATFC board. **The board has no on-board 125 MHz MGT
reference clock**: the infrastructure expects 125 MHz on FMC `GBTCLK0_M2C`
(MGTREFCLK1_216, pins F10/E10) from the mezzanine. All IPbus clocks derive from it.

FMC banks 15 and 16 are powered from VADJ (jumper J2; no jumper = 3.3 V,
1-2 = 2.5 V). Mezzanine constraints must match the chosen VADJ.

Usage from a top-level dep file:

```
include -c numato:boards/tagus/synth a200.dep
include -c numato:boards/tagus/synth tagus.dep
```
