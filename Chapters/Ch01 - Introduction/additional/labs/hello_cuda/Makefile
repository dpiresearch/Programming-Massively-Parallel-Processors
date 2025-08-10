NVCC ?= nvcc
TARGET := hello_cuda
SRCS := hello_cuda.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
