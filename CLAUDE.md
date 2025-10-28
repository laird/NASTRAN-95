# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

NASTRAN-95 is the NASA Structural Analysis System, a historic finite element analysis (FEA) program completed in the early 1970s. This is the original Fortran 77 codebase released under the NASA Open Source Agreement version 1.3. The codebase contains approximately 414,000 lines of Fortran code.

**Important:** There is no active technical support for this software. This is a legacy codebase from the 1970s.

## Architecture

NASTRAN uses a modular architecture with the following key components:

### Core Directories

- **bin/** - Main program entry point and build artifacts
  - `nastrn.f` - Main NASTRAN program (128 lines)
  - `nastrn.exe` - Compiled executable
  - `nastlib.a` - Static library archive containing all compiled modules
  - `nastran` - Interactive C-shell launcher script
  - `linknas` - Linking script for building the executable
  - `chkfil.exe` - Input file validation utility

- **mis/** - Module Interface Subroutines (~350+ files, largest component)
  - Contains the bulk of NASTRAN's computational modules
  - Implements finite element analysis routines, matrix operations, element formulations
  - Examples: element stiffness matrices (bar.f, cone.f, quad.f), matrix solvers, eigenvalue routines

- **mds/** - Machine Dependent Subroutines (~150 files)
  - I/O operations (dsopen.f, dsread.f, dswrit.f, etc.)
  - Database management (dbm*.f files)
  - Memory management and buffering
  - System utilities (cputim.f, waltim.f, tdate.f)
  - File handling and FORTRAN unit management

- **bd/** - Boundary and Output Processing (~40 files)
  - Output formatting modules (of*bd.f files)
  - Grid point table processing (gptabd.f, gp3bd.f)
  - Interface modules (ifx*.f, ifp3bd.f)
  - Plot generation (plotbd.f, pla4bd.f)
  - Result data extraction (sdr2bd.f, semdbd.f)

- **rf/** - Rigid Formats
  - Pre-defined solution sequences (DISP0-DISP19, AERO9-11, HEAT1/3/9)
  - DMAP (Direct Matrix Abstraction Program) sequences
  - Each file defines a specific analysis type (static, modal, transient, etc.)

- **alt/** - Alternate routines (COS* files)
  - Platform-specific or alternative implementations

- **utility/** - Utility programs
  - `nastplot.f` - Plotting utility
  - `ff.f` - File format utility

### Supporting Directories

- **inp/** - Demonstration input files (d*.txt files)
  - 80+ example problems organized by rigid format
  - Naming: dXXYYYa.txt (XX=rigid format, YYY=problem number, a=variant)

- **demoout/** - Output from demonstration problems

- **um/** - User Manual text files
  - INTR.TXT, EXEC.TXT, CASE.TXT, BULK.TXT, DMAP.TXT, etc.
  - Plain text documentation sections

## Build System

NASTRAN uses a traditional Fortran build approach with static libraries:

### Building the Code

```bash
# Navigate to bin directory
cd bin

# Extract and link (using the linknas script approach)
./linknas

# The linknas script:
# 1. Extracts specific .o files from nastlib.a using 'ar x'
# 2. Links them with f77 compiler into nastrn.exe
```

The build uses the f77 compiler (historically) with flags like `-fast -dn`. Modern builds may require gfortran or ifort with appropriate compatibility flags.

### Running NASTRAN

```bash
# Interactive mode (uses C-shell script)
./nastran <problem_id>

# The script will prompt for:
# - Input file (.inp)
# - Output file (.out)
# - Log file (.log)
# - Memory allocations (DBMEM, OCMEM)
# - Working directory for scratch files
# - Various optional files (punch, plot, checkpoint, restart)

# Direct execution (after setting environment variables)
env DBMEM=12000000 OCMEM=2000000 \
    LOGNM=problem.log DICTNM=problem.dic \
    PUNCHNM=none PLTNM=none \
    DIRCTY=/tmp/nastran_scratch \
    RFDIR=/path/to/rf \
    FTN11=none FTN12=none \
    NPTPNM=problem.nptp OPTPNM=none \
    SOF1=none SOF2=none \
    ./nastrn.exe < problem.inp > problem.out
```

### Key Environment Variables

- `DBMEM` - Database memory allocation in words (e.g., 12000000)
- `OCMEM` - Open core memory allocation in words (e.g., 2000000)
- `RFDIR` - Path to rigid format directory (rf/)
- `DIRCTY` - Scratch file directory for temporary files (scr1-scr90)
- `LOGNM` - Log file path
- `DICTNM` - Dictionary file for checkpoint
- `PUNCHNM` - Punch output file
- `PLTNM` - Plot output file
- `NPTPNM` - New problem tape (checkpoint file)
- `OPTPNM` - Old problem tape (restart file)
- `FTN11-FTN23` - Fortran unit file mappings
- `SOF1`, `SOF2`, `SOF3` - SOF (Sequential Output File) mappings

## Code Conventions

### Fortran 77 Characteristics

- Fixed-form source (columns 1-5 for labels, 6 for continuation, 7-72 for code)
- Comment lines start with 'C' or '$' in column 1
- All uppercase variable names and keywords
- COMMON blocks for shared data between subroutines
- EQUIVALENCE statements for memory aliasing
- Extensive use of GOTO statements (1970s style)
- Integer*4, Real*4, Real*8 (double precision) types
- CHARACTER*80 for strings

### NASTRAN-Specific Patterns

- **GINO I/O**: Files use GINO (General INput/Output) system with logical file numbers
- **COMMON blocks**: Extensive use for inter-module communication
  - /SYSTEM/ - System parameters
  - /ZZZZZZ/ - Main open core array
  - /DBM/ - Database manager parameters
- **Module naming**: Two-character prefixes often indicate function domain
  - gp* - Grid point operations
  - k* - Stiffness matrix operations
  - m* - Mass matrix operations
  - etc.

### Memory Management

NASTRAN uses a single large array (IZ in COMMON/ZZZZZZ/) for dynamic memory allocation. The array size is controlled by LENOPC (length of open core) and split between:
- Open core for computational workspace
- Database buffer memory (DBMEM)

## Testing

Run demonstration problems to validate functionality:

```bash
cd inp
../bin/nastran d01011a  # Example: Delta wing static analysis
```

Expected outputs: .out (results), .log (execution log), .dic (checkpoint dictionary if requested)

## Key Data Structures

- **GINO files**: Binary data blocks containing matrices, tables, and results
- **Data blocks**: Matrices and tables passed between modules
- **Parameters**: Scalar values controlling execution flow
- **Tables**: NASTRAN bulk data (grid points, elements, properties, etc.)

## DMAP (Direct Matrix Abstraction Program)

NASTRAN's solution sequences are defined using DMAP, a high-level language that:
- Calls functional modules
- Manipulates data blocks (matrices and tables)
- Controls solution flow
- Rigid format files (rf/*) contain pre-defined DMAP sequences

## Documentation

- **README.md** - Basic repository information and license
- **NASTRAN Users Manual 2.pdf** - Complete user documentation
- **NASTRAN Programmers Manual.pdf** - Internal architecture and module documentation
- **um/*.TXT** - Plain text user manual sections organized by topic
- **inp/*.txt** - Demonstration problems with embedded documentation

## Platform Notes

Original NASTRAN was designed for CDC, IBM, UNIVAC, and VAX systems. This version appears to target Unix/Linux with SGI IRIX heritage (references to f77 compiler flags like `-fast -dn`).

Modern compilation may require:
- Translating to free-form Fortran 90+ (optional)
- Using gfortran with `-std=legacy` flag
- Adjusting I/O for modern file systems
- Updating platform-specific routines in mds/ and alt/
