NVCC ?= nvcc
TARGET := blur_shared
SRCS := image_blur_shared.cu
CFLAGS := -O2

all: $(TARGET)

$(TARGET): $(SRCS)
	$(NVCC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)
