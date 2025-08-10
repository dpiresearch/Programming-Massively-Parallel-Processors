NVCC ?= nvcc
TARGET := histogram_atomic_bench
SRCS := histogram_atomic_bench.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
