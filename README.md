# UVM Testbench for AES

A comprehensive Universal Verification Methodology (UVM) testbench for verifying Advanced Encryption Standard (AES) implementations in SystemVerilog.

## Overview

This repository provides a complete UVM-based verification environment for AES encryption/decryption designs. The testbench follows industry-standard UVM methodology to ensure robust verification of AES implementations, offering reusable verification components and comprehensive test coverage.

## Repository Structure

```
UVM-testbench-for-AES/
├── AES-Verilog-main/     # AES RTL design files
├── UVM/                   # UVM testbench components
└── Python/                # Python utilities and reference models
```

### Directory Breakdown

- **AES-Verilog-main**: Contains the Verilog/SystemVerilog implementation of the AES design under test (DUT)
- **UVM**: Houses all UVM testbench components including agents, sequences, monitors, drivers, and scoreboards
- **Python**: Python scripts for golden reference models, test vector generation, and result comparison

## Features

- **Complete UVM Architecture**: Full UVM testbench with all standard components
- **Modular Design**: Reusable verification components (UVCs)
- **Comprehensive Coverage**: Functional coverage groups for AES operations
- **Layered Testing**: Multiple test scenarios from basic to advanced
- **Reference Model**: Python-based reference model for result verification
- **Constrained Random Testing**: Advanced test generation with constraints
- **Scoreboard**: Automatic result checking and comparison

## UVM Components

The testbench implements standard UVM components:

- **Agent**: Contains driver, monitor, and sequencer
- **Driver**: Drives stimulus to the DUT
- **Monitor**: Observes DUT interface and collects transactions
- **Sequencer**: Manages sequence execution
- **Sequences**: Various test sequences for different scenarios
- **Scoreboard**: Compares DUT output with reference model
- **Environment**: Top-level container for all components
- **Tests**: Different test cases extending base test

## Prerequisites

### Required Tools

- SystemVerilog simulator (one of the following):
  - Synopsys VCS
  - Cadence Xcelium
  - Mentor Graphics Questa/ModelSim
  - Aldec Riviera-PRO
- UVM library (typically bundled with simulator)
- Python 3.x (for reference model and utilities)

### Python Dependencies

```bash
pip install numpy
pip install pycryptodome  # For AES reference implementation
```

## Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/Mennatallah-Karam/UVM-testbench-for-AES.git
cd UVM-testbench-for-AES
```

### 2. Set Up Environment

Ensure your simulator is properly installed and UVM library paths are set:

```bash
# For Synopsys VCS
export VCS_HOME=/path/to/vcs
export UVM_HOME=$VCS_HOME/etc/uvm-1.2

# For Cadence Xcelium
export XCELIUM_HOME=/path/to/xcelium
export UVM_HOME=$XCELIUM_HOME/tools/uvm-1.2

# For Questa
export QUESTA_HOME=/path/to/questasim
export UVM_HOME=$QUESTA_HOME/verilog_src/uvm-1.2
```

### 3. Compile and Run

#### Using VCS (Synopsys)

```bash
cd UVM
vcs -sverilog -ntb_opts uvm-1.2 \
    -timescale=1ns/1ps \
    +incdir+../AES-Verilog-main \
    +incdir+. \
    -full64 \
    -debug_all \
    ../AES-Verilog-main/*.v \
    *.sv \
    -o simv

./simv +UVM_TESTNAME=base_test +UVM_VERBOSITY=UVM_MEDIUM
```

#### Using Xcelium (Cadence)

```bash
cd UVM
xrun -uvm \
     -access +rwc \
     -timescale 1ns/1ps \
     +incdir+../AES-Verilog-main \
     +incdir+. \
     ../AES-Verilog-main/*.v \
     *.sv \
     +UVM_TESTNAME=base_test \
     +UVM_VERBOSITY=UVM_MEDIUM
```

#### Using Questa (Mentor Graphics)

```bash
cd UVM
vlog -sv \
     +incdir+../AES-Verilog-main \
     +incdir+. \
     ../AES-Verilog-main/*.v \
     *.sv

vsim -voptargs=+acc \
     -sv_seed random \
     +UVM_TESTNAME=base_test \
     +UVM_VERBOSITY=UVM_MEDIUM \
     -do "run -all"
```

## Test Execution

### Running Different Tests

The testbench supports multiple test scenarios:

```bash
# Run base test
./simv +UVM_TESTNAME=base_test

# Run random test
./simv +UVM_TESTNAME=random_test

# Run directed test
./simv +UVM_TESTNAME=directed_test

# Run corner case test
./simv +UVM_TESTNAME=corner_case_test
```

### Adjusting Verbosity

Control the amount of simulation output:

```bash
# Low verbosity
./simv +UVM_VERBOSITY=UVM_LOW

# Medium verbosity (default)
./simv +UVM_VERBOSITY=UVM_MEDIUM

# High verbosity
./simv +UVM_VERBOSITY=UVM_HIGH

# Debug level
./simv +UVM_VERBOSITY=UVM_DEBUG
```

## Verification Strategy

### Test Scenarios

1. **Basic Functionality Tests**
   - Single block encryption/decryption
   - Known answer tests (KAT)
   - Zero key and data tests

2. **Random Testing**
   - Constrained random stimulus generation
   - Back-to-back transactions
   - Random key lengths (128/192/256-bit)

3. **Corner Cases**
   - All zeros input
   - All ones input
   - Maximum/minimum values
   - Key scheduling edge cases

4. **Stress Testing**
   - Continuous operation
   - Rapid mode switching
   - Buffer full/empty conditions

### Coverage Goals

- **Functional Coverage**: >95%
  - All encryption rounds covered
  - Key expansion paths
  - Control signal combinations
  - Mode of operation transitions

- **Code Coverage**: >90%
  - Line coverage
  - Branch coverage
  - FSM state coverage
  - Toggle coverage

## Python Reference Model

The Python directory contains utilities for:

- AES reference implementation for result comparison
- Test vector generation
- Result analysis and reporting
- Coverage data processing

### Using the Reference Model

```bash
cd Python
python aes_reference_model.py --key <hex_key> --input <hex_input>
```

## Project Configuration

### Testbench Parameters

Key parameters can be configured in the test or via plusargs:

```systemverilog
// In test file
parameter DATA_WIDTH = 128;
parameter KEY_WIDTH = 128;  // Options: 128, 192, 256
parameter NUM_ROUNDS = 10;   // Depends on key width
```

### Command Line Options

```bash
+NUM_TRANSACTIONS=100    # Number of test transactions
+KEY_SIZE=128           # AES key size
+TIMEOUT=10000          # Simulation timeout in cycles
+SEED=12345            # Random seed for reproducibility
```

## Debugging

### Waveform Viewing

Generate waveforms for debugging:

```bash
# VCS
./simv +UVM_TESTNAME=base_test -debug_all +vcs+dumpvars+aes_waves.vpd

# Questa
vsim -voptargs=+acc -do "log -r /*; run -all"

# Xcelium
xrun -access +rwc -input debug.tcl
```

### UVM Debugging

Enable UVM debug features:

```bash
./simv +UVM_TESTNAME=base_test \
       +UVM_VERBOSITY=UVM_HIGH \
       +UVM_PHASE_TRACE \
       +UVM_OBJECTION_TRACE
```

## Troubleshooting

### Common Issues

1. **UVM Library Not Found**
   ```
   Solution: Set UVM_HOME environment variable correctly
   export UVM_HOME=/path/to/uvm-1.2
   ```

2. **Compilation Errors**
   ```
   Solution: Check include paths and file list
   Add +incdir+ for all necessary directories
   ```

3. **Simulation Hangs**
   ```
   Solution: Add timeout mechanism
   Use +TIMEOUT=<cycles> plusarg
   ```

4. **Miscompare Errors**
   ```
   Solution: Enable detailed logging
   Use +UVM_VERBOSITY=UVM_DEBUG to see transaction details
   ```

## Performance Optimization

- Use compiled UVM library for faster compilation
- Enable incremental compilation when available
- Use appropriate optimization levels (-O3)
- Disable unnecessary assertions in regression runs

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Follow UVM coding standards
4. Add tests for new features
5. Ensure all tests pass
6. Submit a pull request with detailed description

### Coding Standards

- Follow IEEE 1800.2 UVM standard
- Use meaningful naming conventions
- Add comments for complex logic
- Maintain consistent indentation (2 or 4 spaces)
- Document all verification components

## Documentation

### Additional Resources

- [UVM 1.2 User Guide](https://www.accellera.org/downloads/standards/uvm)
- [AES Specification (FIPS 197)](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.197.pdf)
- [SystemVerilog LRM](https://ieeexplore.ieee.org/document/8299595)

### Reference Papers

- FIPS 197: Advanced Encryption Standard (AES)
- IEEE 1800.2: Universal Verification Methodology (UVM)

## License

This project is available under standard open-source licensing. Please check individual source files for specific license information.

## Authors

- **Mennatallah Karam** - *Initial work* - [Mennatallah-Karam](https://github.com/Mennatallah-Karam)

## Acknowledgments

- Universal Verification Methodology (UVM) community
- AES Verilog implementation contributors
- Open-source verification community

## Contact

For questions, issues, or suggestions:
- Open an issue on GitHub
- Contact repository maintainers

## Project Status

**Active Development** - This project is actively maintained and accepting contributions.

---

## Quick Reference

### File Extensions
- `.sv` - SystemVerilog source files
- `.v` - Verilog source files
- `.svh` - SystemVerilog header files
- `.py` - Python scripts

### Key Commands

```bash
# Compile
vcs -sverilog -ntb_opts uvm-1.2 <files>

# Simulate
./simv +UVM_TESTNAME=<test_name>

# View waves
dve -vpd <waveform_file>

# Clean
rm -rf simv* csrc *.vpd *.log
```

### Environment Variables

```bash
export VCS_HOME=/path/to/vcs
export UVM_HOME=$VCS_HOME/etc/uvm-1.2
export PYTHONPATH=$PWD/Python:$PYTHONPATH
```

---

**Last Updated**: December 2024

For the latest updates and releases, visit the [GitHub repository](https://github.com/Mennatallah-Karam/UVM-testbench-for-AES).
