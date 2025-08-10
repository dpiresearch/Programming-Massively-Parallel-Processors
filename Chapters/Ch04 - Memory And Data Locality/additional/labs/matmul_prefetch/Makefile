NVCC ?= nvcc
TARGET := matmul_prefetch
SRCS := matmul_prefetch.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
