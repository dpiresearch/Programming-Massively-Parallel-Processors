NVCC ?= nvcc
TARGET := scan_work_efficient
SRCS := scan_work_efficient.cu
CFLAGS := -O2

all: $(TARGET)
$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<
clean:
	rm -f $(TARGET)
