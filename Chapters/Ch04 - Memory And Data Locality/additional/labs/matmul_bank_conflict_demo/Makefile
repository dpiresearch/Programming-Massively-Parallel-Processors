NVCC ?= nvcc
TARGET := matmul_bank_conflict_demo
SRCS := matmul_bank_conflict_demo.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
