NVCC ?= nvcc
TARGET := occupancy_playground
SRCS := occupancy_playground.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
