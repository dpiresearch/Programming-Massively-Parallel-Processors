NVCC ?= nvcc
TARGET := stencil_boundary_strategies
SRCS := stencil_boundary_strategies.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
