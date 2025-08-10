NVCC ?= nvcc
TARGET := float_vs_double_precision
SRCS := float_vs_double_precision.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
