NVCC ?= nvcc
TARGET := kahan_summation
SRCS := kahan_summation.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
