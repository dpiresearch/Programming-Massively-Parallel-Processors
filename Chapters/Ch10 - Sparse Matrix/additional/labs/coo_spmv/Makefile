NVCC ?= nvcc
TARGET := coo_spmv
SRCS := coo_spmv.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
