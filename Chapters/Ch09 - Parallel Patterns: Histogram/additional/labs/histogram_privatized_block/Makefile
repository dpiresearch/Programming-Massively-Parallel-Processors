NVCC ?= nvcc
TARGET := histogram_privatized_block
SRCS := histogram_privatized_block.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
