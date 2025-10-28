# Architecture Decision Records (ADRs)

This directory contains all architectural decisions made during the NASTRAN-95 modernization project.

## ADR Index

| ADR # | Title | Status | Date | Summary |
|-------|-------|--------|------|---------|
| [0001](./ADR%200001%20Build%20System%20Modernization%20with%20gfortran.md) | Build System Modernization with gfortran | ✅ Accepted | 2025-10-27 | Selected gfortran with `-std=legacy` for modern Linux compilation. Achieved working build in <1 day. |

## Status Legend

- 🟡 **proposed** - Decision under research
- ✅ **accepted** - Decision approved and implemented
- ❌ **rejected** - Decision considered but not chosen
- 🔄 **deprecated** - Decision superseded by newer ADR
- ⏸️ **superseded** - Replaced by another ADR (link provided)

## Creating New ADRs

**Naming Convention**:
```
ADR #### Title With Spaces.md
```

Example: `ADR 0002 Fortran 90 Conversion Strategy.md`

**Template Location**: (TODO: Create template)

**Process**:
1. Create ADR with `proposed` status
2. Research alternatives
3. Update ADR incrementally during research
4. Mark as `accepted` when decided
5. Log to HISTORY.md (mandatory)
6. Update this index
7. Conduct post-implementation review 1-3 months later

## Planned ADRs

- **ADR 0002**: Fortran 77 to 90 Conversion Strategy
- **ADR 0003**: COMMON Block to Module Migration Approach
- **ADR 0004**: GINO I/O System Modernization
- **ADR 0005**: Dynamic Memory Allocation Strategy

---

Last updated: 2025-10-27
