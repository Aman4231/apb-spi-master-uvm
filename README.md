# APB SPI verification | SystemVerilog and UVM

Project maintained by [Aman Kumar](https://github.com/Aman4231).

The [testbench top](TB/top.sv) connects the [APB agent](APB_AGENT_TOP/) and [SPI agent](SPI_AGENT_TOP/) through [virtual interfaces](INTERFACE/). The [scoreboard](TB/scoreboard.sv) checks transactions. A copy of the [RTL](RTL/) is included so the testbench can compile independently.

![UVM component hierarchy](Documents/SPI_Topology.png)

## Reproduce all eight tests

Run `python regress.py` from the repository root with Vivado on PATH. The runner compiles in a temporary directory, applies a time limit, checks the selected test name and rejects missing comparisons, assertion errors and nonzero UVM warning, error or fatal counts.

**[Measured results](RESULTS.md)** | Vivado XSim 2026.2 | 8/8 configurations | 40 MOSI and 40 MISO comparisons

Each test performs an initial transfer followed by 00, FF, 96 and 96 hexadecimal writes with FF, 00, 69 and 69 replies. Each observed serial byte is matched in order with a successful APB data-register access. A read follows the end of chip select. The monitor ignores unselected clock edges.

### A bug the scoreboard caught

With CPHA zero, a transmitted 0x70 appeared as 0x38 LSB-first and 0xE0 MSB-first. Four mode/order combinations failed. The transmitter now preloads the first bit before the leading edge and changes subsequent bits on the opposite edge. A single APB data write starts one transfer, including zero and repeated values.

### Alternate Questa flow

Use a Unix shell with GNU Make and UVM-enabled Questa. From the repository root, run

```sh
cd sim
make help
make run_test
```

The default test uses CPOL = 1, CPHA = 1 and LSB first. The [Makefile](sim/Makefile) selects the following [test classes](TEST/test.sv).

| Mode | CPOL | CPHA | LSB first | MSB first |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | `run_test3` | `run_test7` |
| 1 | 0 | 1 | `run_test2` | `run_test6` |
| 2 | 1 | 0 | `run_test1` | `run_test5` |
| 3 | 1 | 1 | `run_test` | `run_test4` |

## Verification evidence

The [coverage report](Documents/SPI_cov1.png) and [bin hits](Documents/SPI_bins_HIT.png) are historical screenshots. The current regression exercises all eight mode/order combinations at one baud setting. The historical images do not measure closure for this revision. Interrupt behavior, mid-transfer resets, busy writes and low-power transitions need separate tests.

See the [original notes](README.original.md) and [companion RTL repository](https://github.com/Aman4231/apb-spi-master-rtl).
