"""Compile the environment and check each mode in a fresh Vivado XSim build."""
from pathlib import Path
import subprocess
import tempfile
import shutil
import re
from itertools import product

ROOT = Path(__file__).resolve().parent


def run(*args):
    exe = shutil.which(args[0])
    if not exe:
        raise SystemExit("Put Vivado on PATH")
    proc = subprocess.run([exe, *args[1:]], cwd=build, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, text=True, errors="replace", timeout=180)
    if proc.returncode:
        raise SystemExit(proc.stdout[-2000:])
    return proc.stdout


with tempfile.TemporaryDirectory() as tmp:
    build = Path(tmp)
    for directory in ("APB_AGENT_TOP","SPI_AGENT_TOP","RTL","INTERFACE","TEST","TB"):
        shutil.copytree(ROOT/directory,build/directory)
    files = [str(p.relative_to(build)) for ext in ("RTL/*.v","INTERFACE/*.sv") for p in build.glob(ext)]
    run("xvlog","-sv","-L","uvm","-i","TB","-i","TEST","-i","APB_AGENT_TOP","-i","SPI_AGENT_TOP",
        *files,"TEST/test_pkg.sv","TB/top.sv")
    run("xelab","-L","uvm","-timescale","1ns/1ps","work.top","-s","uvmsim")
    (build/"sim.tcl").write_text("run 2 ms\nquit\n")
    rows = ["# XSim UVM regression", "", "Test | MOSI checks | MISO checks | UVM errors | UVM fatals",
            "--- | --- | --- | --- | ---"]
    for pol,phase,order in product(range(2),range(2),("lsb","msb")):
        test=f"test_cpol{pol}_cpha{phase}_{order}"
        (build/"args.txt").write_text("-testplusarg UVM_TESTNAME="+test+"\n")
        log=run("xsim","uvmsim","-f","args.txt","-tclbatch","sim.tcl")
        if (f"Running test {test}" not in log or "[CHECKS] MOSI=5 MISO=5" not in log
                or not all(re.search(rf"UVM_{level}\s*:\s*0\b",log) for level in ("ERROR","FATAL","WARNING"))
                or re.search(r"^(Error|Fatal|ERROR):",log,re.M)):
            raise SystemExit(test+" failed\n"+log[-2000:])
        rows.append(f"{test} | 5 | 5 | 0 | 0")
        print(rows[-1],flush=True)
    (ROOT/"RESULTS.md").write_text("\n".join(rows)+"\n")
