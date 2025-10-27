# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

NASTRAN-95 is the NASA Structural Analysis System, a finite element analysis (FEA) program completed in the early 1970s. This is a legacy Fortran codebase (~1,850 source files, 417,500 lines) originally compiled for Sun SPARC Unix systems. Released under the NASA Open Source Agreement v1.3 with no technical support available.

## Building and Running

### Build Process

The build uses a legacy Fortran 77 toolchain. The `/bin/linknas` script shows the original build process:

```bash
# Extract objects from static library and link
f77 -fast -dn [object files...] nastlib.a -o nastrn.exe
```

**Note**: Pre-compiled SPARC binaries are included (`nastrn.exe`, `chkfil.exe`, `nastlib.a`). Modern rebuilding requires a compatible Fortran compiler and may need platform-specific adjustments.

### Running NASTRAN

Interactive mode via C shell launcher:
```bash
./bin/nastran
# Follow prompts for input file, output file, memory allocation, etc.
```

Or specify problem directly:
```bash
./bin/nastran [problem_id]
```

### Running Tests

Test suite in `/inp/` directory (215 test cases):
```bash
# Example test cases
./bin/nastran d01011a  # Delta wing problem
./bin/nastran d02032a  # Various structural tests
```

Expected outputs are in `/demoout/` for comparison.

### Input Validation

Check input file syntax before running:
```bash
./bin/chkfil.exe [input_file]
```

## Architecture Overview

### Module Organization

The codebase is organized into highly modular Fortran files with 3-5 character prefixes indicating functionality:

- **mis/** (1,676 files) - Main source code core
  - `mma*` - Matrix manipulation/arithmetic
  - `alg*` - Algorithm implementations
  - `ifp*` - Input file processing
  - `ofp*` - Output file processing
  - `str*` - Structural analysis
  - `sdr*`, `fbs*`, `gfs*` - Solver/decomposition routines
  - `smc*`, `ssg*` - Sparse matrix operations

- **mds/** (136 files) - Module and data structures
- **bd/** (40 files) - Boundary data processing

### Execution Control System

**DMAP (Direct Matrix Abstraction Program)** - High-level sequence control language that defines the flow of module execution. DMAP directives specify:
- Which modules to execute and in what order
- Data flow between modules
- Conditional execution paths
- Loop structures

The main executable (`nastrn.exe`) reads DMAP sequences and dispatches to appropriate Fortran modules.

### Memory Architecture

Three-tier memory management system configured via environment variables:

```bash
DBMEM=12000000    # Database memory allocation (words)
OCMEM=2000000     # Open core scratch memory (words)
```

Key shared memory areas defined in COMMON blocks:
- `ZZZZZZ.COM` - Large work array (~14M words)
- `NASNAMES.COM` - Data set name definitions
- `GINOX.COM` - GINO file I/O system
- `SMCOMX.COM` - Sparse matrix operations

### File I/O System

**GINO (General I/O)** provides unified file access through Fortran units FT01-FT23. Environment variables control file assignments:

```bash
DIRCTY=/path     # Working directory for temporary files
RFDIR=/path      # Reference data directory
LOGNM=file       # Log output
PUNCHNM=file     # Punch output
PLTNM=file       # Plot file
```

## Documentation

Comprehensive embedded documentation in `/um/` directory (91,655 lines total):

- **BULK.TXT** (18,978 lines) - Bulk data card reference (FEA model structure)
- **RFMT.TXT** (25,425 lines) - Report/results formatting
- **INTR.TXT** (13,672 lines) - Introduction and overview
- **DMAP.TXT** (9,521 lines) - DMAP language reference
- **CASE.TXT** (3,533 lines) - Case control documentation
- **MSSG.TXT** (6,042 lines) - Error messages and status codes
- **EXEC.TXT** (1,811 lines) - Execution instructions

PDF manuals in root: `NASTRAN Programmers Manual.pdf` (61MB), `NASTRAN Users Manual 2.pdf` (14MB)

## Key Development Considerations

### Legacy Fortran Characteristics

- FORTRAN 77 with vendor extensions
- Fixed-form source format (columns 1-72 significant)
- COMMON blocks for shared data (no modules)
- Implicit typing conventions (I-N prefix = INTEGER)
- Heavy use of GOTO and computed GOTO statements
- Extensive use of EQUIVALENCE for memory overlay

### Typical Execution Flow

```
nastran (shell launcher)
  ↓
nastrn.exe (XSEM00 main routine)
  ↓
BTSTRP (bootstrap/initialize)
  ↓
DMAP interpreter
  ↓
Module dispatcher → Functional modules (IFP, STR, SDR, OFP, etc.)
  ↓
Output formatting
```

### Module Interactions

Modules communicate through:
1. **Data blocks** - Matrix and table data passed via GINO
2. **Parameters** - Scalar values and flags
3. **COMMON blocks** - Shared memory areas
4. **Scratch files** - Temporary storage in DIRCTY

### Analysis Capabilities

NASTRAN supports multiple analysis types, selectable via bulk data cards:
- Static analysis (concentrated/distributed loads, thermal expansion)
- Normal modes (eigenvalue analysis)
- Dynamic response (transient and frequency response)
- Complex eigenvalues (flutter, dynamic stability)
- Random excitation

## Reference Files

The `/rf/` directory contains reference data files (AERO9, DISP1-19, HEAT1/3/9) used by certain analysis types for baseline configurations or material properties.

## Utilities

- **ff.f** - Free-field to fixed-field input converter
- **nastplot.f** - General-purpose plotter file interpreter
- **nasthelp.exe** - Interactive help system for NASTRAN commands
