# APB-based SPI master verification

[Aman Kumar](https://github.com/Aman4231) · SystemVerilog and UVM

The [testbench](TB/top.sv) connects the SPI master to an [APB agent](APB_AGENT_TOP/) and an [SPI agent](SPI_AGENT_TOP/). The [scoreboard](TB/scoreboard.sv) compares APB data-register transactions with the MOSI and MISO bytes observed by the SPI monitor.

## Verification scope

- [Test library](TEST/test.sv) with CPOL and CPHA combinations for modes 0 through 3, in MSB-first and LSB-first order.
- [APB interface](INTERFACE/apb_interface.sv) with SystemVerilog assertions for transaction timing and control signals.
- Covergroups for APB transactions and SPI data in the scoreboard.

[UVM topology](Documents/SPI_Topology.png) · [Archived coverage screenshot](Documents/SPI_cov1.png) · [Companion RTL](https://github.com/Aman4231/apb-spi-master-rtl)

The archived screenshots reflect prior simulation work. They do not establish coverage for a fresh build of this source.

## Integration note

This repository preserves the original HDL. The top-level testbench uses unsuffixed port names, while the SPI wrapper declares several ports with `_i` or `_o` suffixes. The wrapper also declares a scalar address where the APB interface expects three bits. These connections need to be reconciled before running the integrated simulation.
