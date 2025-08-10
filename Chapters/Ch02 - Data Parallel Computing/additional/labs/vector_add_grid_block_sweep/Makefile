NVCC ?= nvcc
TARGET := vec_sweep
SRCS := vector_add_grid_block_sweep.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
