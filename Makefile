# NASTRAN-95 Modern Makefile
# Built for gfortran with legacy Fortran 77 support
# Generated during modernization project - Phase 1

# Compiler and flags
FC = gfortran
FFLAGS = -std=legacy -O2 -fno-automatic -fno-backslash
FFLAGS += -fno-align-commons -fallow-invalid-boz -fno-range-check
FFLAGS += -I$(BINDIR) -I$(MDSDIR)
ARFLAGS = rcs

# Directories
SRCDIR = .
MDSDIR = $(SRCDIR)/mds
MISDIR = $(SRCDIR)/mis
BDDIR = $(SRCDIR)/bd
BINDIR = $(SRCDIR)/bin
ALTDIR = $(SRCDIR)/alt
UTILDIR = $(SRCDIR)/utility

# Build directory
BUILDDIR = build
OBJDIR = $(BUILDDIR)/obj

# Output files
LIBNAME = nastlib.a
EXENAME = nastrn
LIB = $(BINDIR)/$(LIBNAME)
EXE = $(BINDIR)/$(EXENAME)

# Source files
MDS_SRCS = $(wildcard $(MDSDIR)/*.f)
MIS_SRCS = $(wildcard $(MISDIR)/*.f)
BD_SRCS = $(wildcard $(BDDIR)/*.f)
MAIN_SRC = $(BINDIR)/nastrn.f

# Object files
MDS_OBJS = $(patsubst $(MDSDIR)/%.f,$(OBJDIR)/mds/%.o,$(MDS_SRCS))
MIS_OBJS = $(patsubst $(MISDIR)/%.f,$(OBJDIR)/mis/%.o,$(MIS_SRCS))
BD_OBJS = $(patsubst $(BDDIR)/%.f,$(OBJDIR)/bd/%.o,$(BD_SRCS))
MAIN_OBJ = $(OBJDIR)/nastrn.o

ALL_OBJS = $(MDS_OBJS) $(MIS_OBJS) $(BD_OBJS)

# BD objects needed for linking (from original linknas script)
BD_LINK_OBJS = $(OBJDIR)/bd/semdbd.o $(OBJDIR)/bd/tabfbd.o $(OBJDIR)/bd/gptabd.o \
               $(OBJDIR)/bd/gp3bd.o $(OBJDIR)/bd/ifx1bd.o $(OBJDIR)/bd/ifx2bd.o \
               $(OBJDIR)/bd/ifx3bd.o $(OBJDIR)/bd/ifx4bd.o $(OBJDIR)/bd/ifx5bd.o \
               $(OBJDIR)/bd/ifx6bd.o $(OBJDIR)/bd/ifx7bd.o $(OBJDIR)/bd/ifp3bd.o \
               $(OBJDIR)/bd/plotbd.o $(OBJDIR)/bd/ta1abd.o $(OBJDIR)/bd/sma1bd.o \
               $(OBJDIR)/bd/sma2bd.o $(OBJDIR)/bd/flbbd.o $(OBJDIR)/bd/dpdcbd.o \
               $(OBJDIR)/bd/readbd.o $(OBJDIR)/bd/vdrbd.o $(OBJDIR)/bd/pla4bd.o \
               $(OBJDIR)/bd/sdr2bd.o $(OBJDIR)/bd/of1pbd.o $(OBJDIR)/bd/of2pbd.o \
               $(OBJDIR)/bd/of3pbd.o $(OBJDIR)/bd/of3sbd.o $(OBJDIR)/bd/of4pbd.o \
               $(OBJDIR)/bd/of5pbd.o $(OBJDIR)/bd/of6pbd.o $(OBJDIR)/bd/of7pbd.o \
               $(OBJDIR)/bd/of7sbd.o $(OBJDIR)/bd/of8pbd.o $(OBJDIR)/bd/of9pbd.o \
               $(OBJDIR)/bd/ofp1bd.o $(OBJDIR)/bd/ofp5bd.o $(OBJDIR)/bd/ofsnbd.o \
               $(OBJDIR)/bd/ofssbd.o $(OBJDIR)/bd/exiobd.o $(OBJDIR)/bd/itembd.o

# Default target
.PHONY: all
all: $(EXE)

# Create necessary directories
$(OBJDIR)/mds $(OBJDIR)/mis $(OBJDIR)/bd:
	@mkdir -p $@

# Compile MDS sources
$(OBJDIR)/mds/%.o: $(MDSDIR)/%.f | $(OBJDIR)/mds
	@echo "Compiling MDS: $<"
	@$(FC) $(FFLAGS) -c $< -o $@

# Compile MIS sources
$(OBJDIR)/mis/%.o: $(MISDIR)/%.f | $(OBJDIR)/mis
	@echo "Compiling MIS: $<"
	@$(FC) $(FFLAGS) -c $< -o $@

# Compile BD sources
$(OBJDIR)/bd/%.o: $(BDDIR)/%.f | $(OBJDIR)/bd
	@echo "Compiling BD: $<"
	@$(FC) $(FFLAGS) -c $< -o $@

# Compile main program
$(MAIN_OBJ): $(MAIN_SRC) | $(OBJDIR)
	@echo "Compiling main: $<"
	@$(FC) $(FFLAGS) -c $< -o $@

$(OBJDIR):
	@mkdir -p $(OBJDIR)

# Create static library
$(LIB): $(ALL_OBJS)
	@echo "Creating library: $@"
	@rm -f $@
	@ar $(ARFLAGS) $@ $(ALL_OBJS)
	@echo "Library created with $(words $(ALL_OBJS)) object files"

# Link executable (mimics original linknas approach)
$(EXE): $(MAIN_OBJ) $(LIB)
	@echo "Linking executable: $@"
	@$(FC) -o $@ $(MAIN_OBJ) $(BD_LINK_OBJS) $(LIB) -lm
	@echo "Build complete: $@"

# Clean build artifacts
.PHONY: clean
clean:
	@echo "Cleaning build artifacts..."
	@rm -rf $(BUILDDIR)
	@rm -f $(LIB) $(EXE)
	@echo "Clean complete"

# Clean and rebuild
.PHONY: rebuild
rebuild: clean all

# Display build statistics
.PHONY: stats
stats:
	@echo "NASTRAN-95 Build Statistics:"
	@echo "  MDS sources: $(words $(MDS_SRCS))"
	@echo "  MIS sources: $(words $(MIS_SRCS))"
	@echo "  BD sources:  $(words $(BD_SRCS))"
	@echo "  Total:       $(words $(MDS_SRCS) $(MIS_SRCS) $(BD_SRCS))"
	@echo ""
	@echo "Compiler: $(FC)"
	@echo "Flags: $(FFLAGS)"

# Test compilation of a few files
.PHONY: test-compile
test-compile:
	@echo "Testing compilation of sample files..."
	@$(FC) $(FFLAGS) -c $(MDSDIR)/dsopen.f -o /tmp/test_dsopen.o
	@$(FC) $(FFLAGS) -c $(MISDIR)/bar.f -o /tmp/test_bar.o
	@$(FC) $(FFLAGS) -c $(BDDIR)/plotbd.f -o /tmp/test_plotbd.o
	@echo "Test compilation successful!"

# Help target
.PHONY: help
help:
	@echo "NASTRAN-95 Makefile - Available targets:"
	@echo "  all          - Build NASTRAN executable (default)"
	@echo "  clean        - Remove all build artifacts"
	@echo "  rebuild      - Clean and rebuild from scratch"
	@echo "  stats        - Display build statistics"
	@echo "  test-compile - Test compilation of sample files"
	@echo "  help         - Show this help message"
	@echo ""
	@echo "Build outputs:"
	@echo "  Library:    $(LIB)"
	@echo "  Executable: $(EXE)"
