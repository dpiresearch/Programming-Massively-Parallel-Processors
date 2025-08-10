NVCC ?= nvcc
TARGET := memory_coalescing_patterns
SRCS := memory_coalescing_patterns.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
