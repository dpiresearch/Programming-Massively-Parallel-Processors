NVCC ?= nvcc
TARGET := csr_spmv
SRCS := csr_spmv.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
