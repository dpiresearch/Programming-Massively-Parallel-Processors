#include <cuda_runtime.h>
#include <cstdio>

int main() {
  int count = 0;
  cudaGetDeviceCount(&count);
  printf("CUDA devices: %d\\n", count);
  for (int i = 0; i < count; ++i) {
    cudaDeviceProp p; cudaGetDeviceProperties(&p, i);
    printf("#%d: %s SMs=%d warpSize=%d maxThreadsPerBlock=%d sharedMemPerBlock=%zu\\n",
           i, p.name, p.multiProcessorCount, p.warpSize, p.maxThreadsPerBlock, p.sharedMemPerBlock);
  }
  return 0;
}
