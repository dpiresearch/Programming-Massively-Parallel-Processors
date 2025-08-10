NVCC ?= nvcc
TARGET := histogram_warp_privatized
SRCS := histogram_warp_privatized.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
