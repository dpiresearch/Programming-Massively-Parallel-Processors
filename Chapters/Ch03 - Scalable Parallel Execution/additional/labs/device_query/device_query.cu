#include <cuda_runtime.h>
#include <cstdio>

int main() {
  int count = 0;
  cudaGetDeviceCount(&count);
  printf("device_count=%d\n", count);
  for (int i = 0; i < count; ++i) {
    cudaDeviceProp p;
    cudaGetDeviceProperties(&p, i);
    printf("Device %d: %s\n", i, p.name);
    printf("  warpSize=%d maxThreadsPerBlock=%d\n", p.warpSize, p.maxThreadsPerBlock);
    printf("  sharedMemPerBlock=%zu regsPerBlock=%d\n", p.sharedMemPerBlock, p.regsPerBlock);
    printf("  multiProcessorCount=%d\n", p.multiProcessorCount);
  }
  return 0;
}
