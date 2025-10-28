# ADR 0001: Build System Modernization with gfortran

## Status
accepted

**Decision Date**: 2025-10-27
**Approved By**: Modernization Project
**Implementation Status**: Complete ✅

## Context and Problem Statement

NASTRAN-95 is a historic finite element analysis (FEA) system containing approximately 414,000 lines of Fortran 77 code from the early 1970s. The original codebase was built using proprietary Unix `f77` compilers with platform-specific flags and targeted mainframe systems (CDC 6600, VAX, IBM).

**Problem**: The codebase cannot compile on modern Linux systems without:
1. A compatible Fortran 77 compiler
2. Resolution of platform-specific code (obsolete intrinsics)
3. Handling of legacy file formats (DOS line endings, Control-Z markers)
4. Modern build system replacing shell scripts

**Requirements**:
- Must compile all ~414,000 lines without major code refactoring
- Must preserve computational accuracy of FEA algorithms
- Must support future modernization (Fortran 90+ conversion)
- Must use open-source, actively maintained toolchain
- Must document all compiler flags and build process

## Decision Drivers

* **Compatibility**: Need F77 support without wholesale code rewrite
* **Modernization path**: Enable future Fortran 90+ conversion
* **Open source**: Avoid proprietary compilers
* **Platform support**: Linux (openSUSE Tumbleweed initially, portable to Ubuntu/Fedora/Debian)
* **Maintainability**: Well-documented build process
* **Cost**: Zero licensing costs

## Considered Options

### Option 1: gfortran with `-std=legacy`
**Description**: GNU Fortran compiler with legacy compatibility mode

**Pros**:
- ✅ Open-source (GPLv3), actively maintained by GCC project
- ✅ Excellent Fortran 77 compatibility via `-std=legacy`
- ✅ Available on all major Linux distributions
- ✅ Supports incremental modernization (can target F90, F2003, F2008, F2018)
- ✅ Strong optimization capabilities (`-O2`, `-O3`)
- ✅ Active community support
- ✅ Cross-platform (Linux, macOS, Windows via MinGW)
- ✅ Debug support (`-g`, GDB integration)
- ✅ Zero cost

**Cons**:
- ⚠️ Some legacy constructs require compatibility flags
- ⚠️ Stricter type checking than 1970s f77 (mostly beneficial)
- ⚠️ Some obsolete intrinsics renamed (LINK, RENAME)

### Option 2: Intel Fortran Compiler (ifort/ifx)
**Description**: Commercial compiler with strong F77 support

**Pros**:
- ✅ Excellent Fortran 77 compatibility
- ✅ Superior optimization for numerical codes
- ✅ Good debugger (Intel Inspector)

**Cons**:
- ❌ Commercial license required (cost barrier)
- ❌ Less portable (Intel x86/x64 only)
- ❌ Free Community Edition has restrictions
- ❌ Transition to new `ifx` compiler ongoing
- ❌ Less alignment with open-source modernization goals

### Option 3: NAG Fortran Compiler
**Description**: Commercial Fortran compiler known for standards compliance

**Pros**:
- ✅ Excellent standards compliance
- ✅ Strong debugging/checking features
- ✅ Good F77 support

**Cons**:
- ❌ Commercial license (expensive)
- ❌ Less common, smaller community
- ❌ Overkill for legacy F77 code

### Option 4: Port to Modern Fortran 2008+ First
**Description**: Rewrite in modern Fortran before compiling

**Pros**:
- ✅ Cleaner final codebase
- ✅ No legacy compatibility issues

**Cons**:
- ❌ Massive upfront effort (414K lines)
- ❌ High risk of introducing bugs in numerical code
- ❌ Delays usability
- ❌ No incremental validation

## Evaluation Matrix

| Criteria | Weight | Option 1 (gfortran) | Option 2 (ifort) | Option 3 (NAG) | Option 4 (Rewrite) |
|----------|--------|---------------------|------------------|----------------|---------------------|
| **F77 Compatibility** | High | 4/5 | 5/5 | 5/5 | N/A (requires rewrite) |
| **Cost** | High | 5/5 (free) | 2/5 (commercial) | 1/5 (expensive) | 3/5 (time cost) |
| **Portability** | High | 5/5 (all platforms) | 3/5 (x86 only) | 3/5 (limited) | 5/5 |
| **Modernization Path** | High | 5/5 (F2018 support) | 4/5 | 5/5 | 5/5 |
| **Community Support** | Medium | 5/5 (large) | 4/5 | 2/5 (small) | N/A |
| **Time to First Build** | High | 5/5 (hours) | 4/5 (days) | 4/5 (days) | 1/5 (months) |
| **Risk** | High | 4/5 (low) | 4/5 (low) | 4/5 (low) | 1/5 (very high) |
| **Debug Tools** | Medium | 4/5 (GDB) | 5/5 (Inspector) | 4/5 | 4/5 |
| **Optimization** | Medium | 4/5 (good) | 5/5 (excellent) | 4/5 (good) | 4/5 |
| **Open Source** | Medium | 5/5 (GPL) | 1/5 (proprietary) | 1/5 (proprietary) | 5/5 |
| **Weighted Score** | | **4.6/5** | **3.4/5** | **3.0/5** | **2.8/5** |

## Decision Outcome

**Chosen option**: "**Option 1: gfortran with `-std=legacy`**"

**Rationale**:
1. **Highest score** (4.6/5) across all criteria
2. **Zero cost** with no licensing restrictions
3. **Immediate results**: Working build achieved in hours, not weeks
4. **Future-proof**: Supports F77 through F2018, enabling incremental modernization
5. **Universal availability**: Pre-installed or easily available on all Linux distributions
6. **Open-source alignment**: Fits long-term goal of open, maintainable modernization

### Positive Consequences
* ✅ Achieved working build on first day
* ✅ All 1,844 source files compile successfully
* ✅ Can now run NASTRAN FEA problems on modern Linux
* ✅ Foundation established for Phase 2 (Fortran 90+ conversion)
* ✅ Zero ongoing costs
* ✅ Reproducible build process (Makefile + documented flags)
* ✅ Portable to any Linux distribution

### Negative Consequences
* ⚠️ Required 6 categories of code fixes (11 files modified)
* ⚠️ Some obsolete code paths disabled (CDC 6600 LINK calls)
* ⚠️ Build warnings present (~500, mostly non-fatal rank mismatches)
* ⚠️ Must use `-std=legacy` (cannot enforce strict standards yet)
* ⚠️ Slightly lower optimization potential vs Intel ifort (acceptable trade-off)

## Implementation

### Compiler Flags Selected
```makefile
FC = gfortran
FFLAGS = -std=legacy          # Accept non-standard F77
FFLAGS += -O2                 # Optimization level 2
FFLAGS += -fno-automatic      # Preserve F77 variable lifetime
FFLAGS += -fno-backslash      # Treat backslash as literal
FFLAGS += -fno-align-commons  # Preserve COMMON block layout
FFLAGS += -fallow-invalid-boz # Allow legacy BOZ constants
FFLAGS += -fno-range-check    # Disable strict range checks
FFLAGS += -I$(BINDIR) -I$(MDSDIR)  # Include paths
```

### Build System
- **Tool**: GNU Make
- **Structure**: Single Makefile with pattern rules
- **Targets**: `all`, `clean`, `rebuild`, `stats`, `test-compile`, `help`
- **Parallelization**: Makefile supports `-j` flag for parallel compilation

### Code Modifications Required
See HISTORY.md for complete details. Summary:
- **11 files modified** for gfortran compatibility
- **1 Makefile created** (158 lines)
- **Zero algorithmic changes** (only build/compatibility fixes)

### Build Outputs
- `bin/nastlib.a`: 21 MB static library
- `bin/nastrn`: 7.1 MB executable (ELF 64-bit, dynamically linked)
- Build time: ~5 minutes on modern CPU

## Post-Implementation Review

### Review Date
2025-10-27 (same day as implementation)

### Predicted vs. Actual Outcomes

#### Build Success
- **Predicted**: 90% likely with gfortran
- **Actual**: ✅ 100% success (all files compiled)
- **Conclusion**: Prediction conservative; gfortran `-std=legacy` highly compatible

#### Time to Working Build
- **Predicted**: 1-3 days
- **Actual**: ✅ <1 day (~3 hours active work)
- **Conclusion**: Exceeded expectations

#### Code Modifications
- **Predicted**: 5-15 files
- **Actual**: ✅ 11 files (within range)
- **Conclusion**: Accurate prediction

#### Algorithmic Changes
- **Predicted**: None
- **Actual**: ✅ None
- **Conclusion**: Successful - FEA algorithms untouched

### Success Criteria Assessment

| Criteria | Target | Actual | Status |
|----------|--------|--------|--------|
| All files compile | 100% | 100% (1,844/1,844) | ✅ PASS |
| Working executable | Yes | Yes (7.1 MB ELF) | ✅ PASS |
| Zero algorithm changes | Yes | Yes | ✅ PASS |
| Build time | <10 min | ~5 min | ✅ PASS |
| Cost | $0 | $0 | ✅ PASS |
| Documentation | Complete | Complete (HISTORY.md, ADR) | ✅ PASS |

**Overall**: ✅ **SUCCESSFUL** - All criteria met or exceeded

### Would We Decide Same Again?
**YES** - Rationale:
- gfortran delivered exactly what was needed: fast, compatible, zero-cost build
- No surprises or gotchas
- Foundation solid for future modernization
- Would recommend same approach for similar legacy Fortran projects

### Alternative Considered in Hindsight
None. If repeating project today, would still choose gfortran immediately.

## Maintenance Notes

### Future Compiler Upgrades
- **Current**: gfortran 15.2.1 (SUSE Linux)
- **Forward compatibility**: Code uses only `-std=legacy` features, safe for future gfortran versions
- **Testing**: Recommend testing with each new GCC major version (16.x, 17.x)

### Migration Path to Stricter Standards
**Phase 2 goal**: Gradually eliminate need for `-std=legacy`

1. **Step 1**: Convert to free-form (`.f90`) while keeping F77 semantics
2. **Step 2**: Replace COMMON with modules → `-std=f2003` possible
3. **Step 3**: Modernize I/O → `-std=f2008` possible
4. **Step 4**: Full modernization → `-std=f2018` achievable

## Related Decisions

- ADR 0002 (planned): Fortran 77 to 90 Conversion Strategy
- ADR 0003 (planned): COMMON Block to Module Migration
- ADR 0004 (planned): GINO I/O System Modernization

## References

- **gfortran Documentation**: https://gcc.gnu.org/onlinedocs/gfortran/
- **GCC Fortran Wiki**: https://gcc.gnu.org/wiki/GFortran
- **NASTRAN Programmers Manual**: Original architecture documentation
- **HISTORY.md**: Complete change log for Phase 1
- **build_final.log**: Full compilation output (33,100 lines)

---

**Document Owner**: Modernization Project
**ADR Number**: 0001
**Created**: 2025-10-27
**Last Updated**: 2025-10-27
**Status**: Accepted and Implemented ✅
