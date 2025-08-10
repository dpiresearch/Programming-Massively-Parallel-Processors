NVCC ?= nvcc
TARGET := vec_um
SRCS := vector_add_unified_memory.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
