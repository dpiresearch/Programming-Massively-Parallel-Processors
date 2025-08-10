NVCC ?= nvcc
TARGET := mvm_shared
SRCS := mat_vec_mul_shared.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
