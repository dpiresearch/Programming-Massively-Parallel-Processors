NVCC ?= nvcc
TARGET := vec_strided
SRCS := vector_add_strided.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
