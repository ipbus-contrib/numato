-- Top-level design for the ipbus example on a Numato Tagus (Artix-7 XC7A200T)
--
-- IPbus runs over 1000BASE-X on Tagus SFP1. The 125 MHz GTP reference clock
-- must be supplied by the FMC mezzanine on GBTCLK0_M2C (e.g. pc069d).
--
-- The Tagus has no switches or MAC PROM, so the MAC and IP addresses are set
-- by the MAC_ADDR / IP_ADDR generics. Change them for each board.
--
-- Based on top_atfc.vhd (Dave Newbold, 08/01/16)

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

use work.ipbus.all;

entity top is
	generic(
		MAC_ADDR: std_logic_vector(47 downto 0) := X"020ddba11571"; -- Locally administered. Change per board.
		IP_ADDR: std_logic_vector(31 downto 0) := X"c0a8c871" -- 192.168.200.113. Change per board.
	);
	port(
		eth_clk_p: in std_logic; -- 125MHz GTP reference clock (FMC GBTCLK0_M2C)
		eth_clk_n: in std_logic;
		eth_rx_p: in std_logic; -- Ethernet on Tagus SFP1
		eth_rx_n: in std_logic;
		eth_tx_p: out std_logic;
		eth_tx_n: out std_logic;
		eth_sfp_los: in std_logic; -- Tagus SFP1 RX_LOS
		eth_sfp_tx_dis: out std_logic; -- Tagus SFP1 TX_DSBL
		leds: out std_logic_vector(2 downto 0) -- Tagus RGB LED (active low)
	);

end top;

architecture rtl of top is

	signal clk_ipb, rst_ipb, nuke, soft_rst, userled: std_logic;
	signal ipb_out: ipb_wbus;
	signal ipb_in: ipb_rbus;
	signal infra_leds: std_logic_vector(1 downto 0);

begin

-- Infrastructure

	infra: entity work.tagus_infra
		port map(
			eth_clk_p => eth_clk_p,
			eth_clk_n => eth_clk_n,
			eth_rx_p => eth_rx_p,
			eth_rx_n => eth_rx_n,
			eth_tx_p => eth_tx_p,
			eth_tx_n => eth_tx_n,
			sfp_los => eth_sfp_los,
			clk_ipb_o => clk_ipb,
			rst_ipb_o => rst_ipb,
			clk125_o => open,
			rst125_o => open,
			clk_aux_o => open,
			rst_aux_o => open,
			clk200 => open,
			pllclk => open,
			pllrefclk => open,
			nuke => nuke,
			soft_rst => soft_rst,
			leds => infra_leds,
			mac_addr => MAC_ADDR,
			ip_addr => IP_ADDR,
			ipb_in => ipb_in,
			ipb_out => ipb_out
		);

	eth_sfp_tx_dis <= '0';
	leds <= not (userled & infra_leds);

-- ipbus slaves live in the entity below, and can expose top-level ports
-- The ipbus fabric is instantiated within.

	slaves: entity work.ipbus_example
		port map(
			ipb_clk => clk_ipb,
			ipb_rst => rst_ipb,
			ipb_in => ipb_out,
			ipb_out => ipb_in,
			nuke => nuke,
			soft_rst => soft_rst,
			userled => userled
		);

end rtl;
