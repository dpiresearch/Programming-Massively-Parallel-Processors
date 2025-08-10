NVCC ?= nvcc
TARGET := fp_rounding_error_demo
SRCS := fp_rounding_error_demo.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
