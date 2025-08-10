NVCC ?= nvcc
TARGET := ell_spmv
SRCS := ell_spmv.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
