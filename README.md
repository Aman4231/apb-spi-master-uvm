# APB SPI verification | SystemVerilog and UVM

Training project maintained by [Aman Kumar](https://github.com/Aman4231).

The [testbench top](TB/top.sv) connects the [APB agent](APB_AGENT_TOP/) and [SPI agent](SPI_AGENT_TOP/) through [virtual interfaces](INTERFACE/). The [scoreboard](TB/scoreboard.sv) checks transactions. A copy of the [RTL](RTL/) is included so the testbench can compile independently.

![UVM component hierarchy](Documents/SPI_Topology.png)

## Run a test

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

The [coverage report](Documents/SPI_cov1.png) and [bin hits](Documents/SPI_bins_HIT.png) are historical screenshots. The UVM regression has not been rerun for this split repository.

See the [original notes](README.original.md) and [companion RTL repository](https://github.com/Aman4231/APB_SPI_Design).
