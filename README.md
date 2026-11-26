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

The board package also provides `hdl/top_tagus.vhd`, a generic top level that
connects `tagus_infra` to the ipbus example slaves (used by the example project below).

## Example project

`projects/example/firmware/cfg/top_tagus_a7_pc069d.dep` builds the standard
IPbus example design (`ipbus_example` from ipbus-firmware) for a Tagus A7 with a
**pc069d** FMC mezzanine. The pc069d supplies the 125 MHz LVDS GTP reference clock
on FMC `GBTCLK0_M2C`; no other pc069d signals are used.

* MAC address `02:0d:db:a1:15:71`, IP address `192.168.200.113`. These are set by the
  `MAC_ADDR` / `IP_ADDR` generics in `boards/tagus/synth/firmware/hdl/top_tagus.vhd`.
  Change them for each board.
* RGB LED: one colour blinks at 1 Hz once the clocks are locked, one flashes on IPbus
  packets, and the third is the example's `userled`.
* Connect the IPbus network to **SFP1**.

### Building the example

Tested with ipbb (2025c) and Vivado 2022.2. Run each line in turn from the directory
where you want the work area. Replace the two `<...>` setup paths with your own.

```bash
source <path-to-ipbb>/env.sh
source <path-to-Vivado>/2022.2/settings64.sh
ipbb init tagus_work
cd tagus_work
ipbb add git https://github.com/ipbus/ipbus-firmware.git -b v1.8
ipbb add git <numato-repository-url>
ipbb proj create vivado tagus_a7_pc069d numato:projects/example top_tagus_a7_pc069d.dep
cd proj/tagus_a7_pc069d
ipbb ipbus gendecoders
ipbb vivado generate-project
ipbb vivado synth -j4 impl -j4
ipbb vivado bitfile memcfg package
```

If you have a local clone of this repository, replace the `ipbb add git <numato-repository-url>`
line with:

```bash
ipbb add symlink /path/to/numato
```

The outputs are written to `proj/tagus_a7_pc069d/`:

* `products/tagus_a7_pc069d.bit` – bitstream for JTAG programming
* `products/tagus_a7_pc069d.mcs` – image for the 16 MB quad-SPI configuration flash
* `package/tagus_a7_pc069d_*.tgz` – bitstream, flash image and address tables

Run `memcfg` explicitly: `bitfile` on its own may leave an `.mcs` from an earlier build.

To test, add an entry to your uHAL connections file, for example:

```xml
<connection id="tagus" uri="ipbusudp-2.0://192.168.200.113:50001"
            address_table="file://ipbus_example.xml" />
```

The address table is in the package's `addrtab/` directory.
