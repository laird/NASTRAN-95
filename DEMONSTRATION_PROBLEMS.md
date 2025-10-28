# NASTRAN-95 Demonstration Problems Catalog

**Total**: 83 demonstration problems covering all analysis types
**Location**: `inp/` directory (`.txt` files)

---

## Overview by Rigid Format (Analysis Type)

NASTRAN uses "Rigid Formats" as pre-defined solution sequences for different types of structural analysis:

| Rigid Format | Analysis Type | Problem Count | Examples |
|--------------|---------------|---------------|----------|
| **RF 1** | Static Analysis | ~17 | d01011a - d01171a |
| **RF 2** | Normal Modes (Eigenvalues) | ~12 | d02011a - d02124a |
| **RF 3** | Frequency Response | ~9 | d03011a - d03091a |
| **RF 4** | Transient Response | ~8 | d04011a - d04081a |
| **RF 5** | Buckling | ~5 | d05011a - d05051a |
| **RF 6** | Piecewise Linear Analysis | ~3 | d06011a - d06031a |
| **RF 7** | Direct Complex Eigenvalues | ~4 | d07011a - d07041a |
| **RF 8** | Frequency Response (Modal) | ~6 | d08011a - d08061a |
| **RF 9** | Transient Response (Modal) | ~7 | d09011a - d09071a |
| **RF 10** | Modal Complex Eigenvalues | ~3 | d10011a - d10031a |
| **RF 11** | Modal Aeroelastic Response | ~5 | d11011a - d11051a |
| **RF 12** | Direct Frequency & Random | ~4 | d12011a - d12041a |

---

## Rigid Format 1: Static Analysis (17 problems)

**Purpose**: Static stress, displacement, and force analysis under loads

### Problems:
- **d01011a-c**: Delta Wing with Biconvex Cross Section
  - Membrane (QDMEM) elements, shear panels, rods
  - Symmetric/antisymmetric boundary conditions
  - Restart capability demonstration

- **d01012a**: Delta Wing (QDMEM1/QDMEM2 variations)

- **d01013a**: Delta Wing (QDMEM1 only)

- **d01014a**: Delta Wing (QDMEM2 only)

- **d01021a-b**: Spherical Shell with Pressure Loading
  - Triangular plate elements
  - Spherical coordinate system
  - Symmetric boundaries
  - Membrane vs clamped support

- **d01031a-c**: Free Rectangular Plate with Thermal Loading
  - QDMEM elements
  - Thermal expansion analysis

- **d01041a**: Long Narrow Orthotropic Plate (5 x 100)

- **d01051a**: Conical Shell Element Application

- **d01061a**: (General static analysis)

- **d01071a**: Shallow Spherical Shell - External Pressure

- **d01081a**: Beam Fabricated from HEXA1 Solid Elements

- **d01091a-b**: Cantilever Beam Static Analysis

- **d01101a**: Thermal Bending of a Beam

- **d01111a-b**: Simply-Supported Rectangular Plate - Thermal Gradient

- **d01121a-b**: (Static analysis variations)

- **d01131a-c**: (Static analysis variations)

- **d01141a**: Static Analysis using General Elements

- **d01151a**: Axisymmetric Cylindrical Thick Shell - Asymmetric Loading

- **d01161a**: Fully Stressed Design - Plate with Reinforced Hole

- **d01171a**: Rectangular Plate - Variable Moduli of Elasticity

---

## Rigid Format 2: Normal Modes / Eigenvalue Analysis (12 problems)

**Purpose**: Natural frequencies and mode shapes (vibration analysis)

### Problems:
- **d02011a**: (Normal modes analysis)

- **d02021a-g**: Plate problems (7 variations)
  - Thickness t = 0.1 in
  - Different boundary conditions and methods

- **d02031a-b**: (Modal analysis variations)

- **d02124a**: (Advanced modal analysis)

---

## Rigid Format 3: Frequency Response (9 problems)

**Purpose**: Steady-state response to harmonic excitation

### Problems:
- **d03011a-d**: Frequency response of beam/plate structures (4 variations)

- **d03021a-c**: (Frequency response variations - 3 problems)

- **d03091a**: (Advanced frequency response)

---

## Rigid Format 4: Transient Response (8 problems)

**Purpose**: Time-domain response to time-varying loads

### Problems:
- **d04011a-c**: Transient analysis (3 variations)

- **d04021a-b**: (Transient response - 2 problems)

- **d04031a-c**: (Transient analysis variations - 3 problems)

---

## Rigid Format 5: Buckling Analysis (5 problems)

**Purpose**: Buckling loads and buckling modes

### Problems:
- **d05011a-b**: Buckling analysis (2 variations)

- **d05021a-c**: (Buckling problems - 3 variations)

---

## Rigid Format 6: Piecewise Linear Analysis (3 problems)

**Purpose**: Nonlinear static analysis with gap/friction elements

### Problems:
- **d06011a**: Piecewise linear static analysis

- **d06021a-b**: (Nonlinear variations - 2 problems)

---

## Rigid Format 7: Direct Complex Eigenvalues (4 problems)

**Purpose**: Stability analysis with damping

### Problems:
- **d07011a-d**: Complex eigenvalue analysis (4 variations)

---

## Rigid Format 8: Modal Frequency Response (6 problems)

**Purpose**: Frequency response using modal superposition

### Problems:
- **d08011a-c**: Modal frequency response (3 variations)

- **d08021a-c**: (Modal methods - 3 variations)

---

## Rigid Format 9: Modal Transient Response (7 problems)

**Purpose**: Transient response using modal methods

### Problems:
- **d09011a-d**: Modal transient analysis (4 variations)

- **d09021a-c**: (Modal transient variations - 3 problems)

---

## Rigid Format 10: Modal Complex Eigenvalues (3 problems)

**Purpose**: Flutter and dynamic stability (modal approach)

### Problems:
- **d10011a-c**: Modal complex eigenvalue analysis (3 variations)

---

## Rigid Format 11: Modal Aeroelastic Response (5 problems)

**Purpose**: Flutter, divergence, and aeroelastic response

### Problems:
- **d11011a-b**: Aeroelastic analysis (2 variations)

- **d11021a-c**: (Aeroelastic variations - 3 problems)

---

## Rigid Format 12: Direct Frequency & Random Response (4 problems)

**Purpose**: Random vibration and PSD analysis

### Problems:
- **d12011a-d**: Random response analysis (4 variations)

---

## File Naming Convention

**Format**: `dXXYYYa.txt`
- `d` = Demo
- `XX` = Rigid Format number (01-12)
- `YYY` = Problem sequence number
- `a/b/c` = Variation letter (different boundary conditions, restart, etc.)

**Examples**:
- `d01011a.txt` = Rigid Format 1, Problem 1-1, Variation A
- `d02021c.txt` = Rigid Format 2, Problem 2-2, Variation C

---

## Element Types Demonstrated

The demonstration problems cover all NASTRAN element types:

**Membrane Elements**:
- QDMEM, QDMEM1, QDMEM2 (quadrilateral membranes)
- TRMEM (triangular membranes)

**Plate/Shell Elements**:
- QUAD1, QUAD2, QDPLT (quadrilateral plates)
- TRIA1, TRIA2, TRPLT (triangular plates)
- SHEAR (shear panels)

**Beam Elements**:
- BAR, BEAM
- ROD, TUBE

**Solid Elements**:
- HEXA1, HEXA2 (hexahedral solids)
- WEDGE
- TETRA

**Special Elements**:
- CONROD (concentrated rod)
- CELAS (scalar springs)
- CMASS (concentrated mass)
- Gap elements
- Dampers

**Aeroelastic Elements**:
- Aerodynamic panels
- Splines

---

## Testing Strategy

### Recommended Test Sequence

**Phase 1 - Basic Functionality** (Quick tests):
1. `d01021a.txt` - Spherical shell (simple, fast)
2. `d01091a.txt` - Cantilever beam (classical problem)
3. `d01101a.txt` - Thermal bending (thermal capability)

**Phase 2 - Comprehensive Coverage** (One per RF):
1. RF1: `d01011a.txt` - Delta wing (static)
2. RF2: `d02021a.txt` - Plate normal modes
3. RF3: `d03011a.txt` - Frequency response
4. RF4: `d04011a.txt` - Transient response
5. RF5: `d05011a.txt` - Buckling
6. RF6: `d06011a.txt` - Piecewise linear
7. RF7: `d07011a.txt` - Complex eigenvalues
8. RF8: `d08011a.txt` - Modal frequency response
9. RF9: `d09011a.txt` - Modal transient
10. RF10: `d10011a.txt` - Modal complex eigenvalues
11. RF11: `d11011a.txt` - Aeroelastic
12. RF12: `d12011a.txt` - Random response

**Phase 3 - Full Validation**:
- Run all 83 problems
- Compare outputs to expected results (if available)
- Performance benchmarking

---

## Expected Output Files

For each demonstration problem, NASTRAN produces:

**Required**:
- `.out` - Main output file (results, tables, stresses, displacements)
- `.log` - Execution log (timing, memory, warnings)

**Optional** (depends on problem):
- `.dic` - Checkpoint dictionary
- `.nptp` - New problem tape (checkpoint)
- `.plt` - Plot file (unformatted graphics data)
- `.pch` - Punch file (bulk data output)

---

## File Formats: .txt vs .inp

**IMPORTANT DISCOVERY** (2025-10-28):

The demonstration problems exist in TWO formats:

### .txt files (83 files)
- **Format**: Documentation and comments only (lines start with `$`)
- **Purpose**: Human-readable problem descriptions
- **Executable**: No - missing CEND card, no uncommented bulk data
- **Use case**: Reference material, problem understanding

### .inp files (93 files)
- **Format**: Actual NASTRAN input decks
- **Structure**: ID, SOL, TIME, CEND, case control, BEGIN BULK, bulk data, ENDDATA
- **Executable**: Yes - proper NASTRAN format
- **Use case**: Running actual FEA analyses
- **Note**: Originally had DOS (CRLF) line endings - now converted to Unix (LF)

**Test Results** (2025-10-28):
- Quick validation: **3/3 PASS (100%)**
  - d01001a.inp: Static Analysis - Basic Test ✅
  - d01011a.inp: Delta Wing - Static Analysis ✅
  - d01021a.inp: Spherical Shell - Static Analysis ✅

**Recommendation**: Always use `.inp` files for testing and execution. Use `.txt` files for documentation and problem understanding.

---

## Documentation References

Each demonstration problem includes:
- **Description** of the physical problem
- **Input** model definition and assumptions
- **Expected results** (analytical/experimental comparison)
- **References** to published papers/reports

See individual `.txt` files for detailed problem descriptions.

---

## Creating Custom Tests

**Minimal NASTRAN Input Deck**:
```nastran
ID SIMPLE,TEST
SOL 1             $ Rigid Format 1 (Static)
TIME 5            $ CPU time limit (minutes)
CEND
TITLE = Simple Beam Test
SUBCASE 1
  LOAD = 100
  SPC = 1
BEGIN BULK
$ Grid points, elements, properties, materials, loads, constraints...
ENDDATA
```

---

## Output Validation

**Success Indicators**:
- ✅ Normal termination message
- ✅ No FATAL errors
- ✅ Displacement results printed
- ✅ Stress results (if requested)
- ✅ Execution time reported

**Failure Indicators**:
- ❌ FATAL MESSAGE errors
- ❌ Premature termination
- ❌ Singular matrix warnings
- ❌ Excessive warnings

---

**Total Demonstration Coverage**: 83 problems across 12 analysis types
**Last Updated**: 2025-10-28
