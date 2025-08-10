NVCC ?= nvcc
TARGET := mat_add_strided
SRCS := matrix_addition_strided.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
