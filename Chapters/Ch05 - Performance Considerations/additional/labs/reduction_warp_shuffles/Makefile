NVCC ?= nvcc
TARGET := reduction_warp_shuffles
SRCS := reduction_warp_shuffles.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
