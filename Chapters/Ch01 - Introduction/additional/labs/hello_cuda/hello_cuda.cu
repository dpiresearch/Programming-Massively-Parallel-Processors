#include <cuda_runtime.h>
#include <cstdio>

__global__ void hello() {
  if (threadIdx.x == 0 && blockIdx.x == 0) {
    printf("Hello from CUDA! block=(%d,%d,%d) thread=(%d,%d,%d)\\n",
           blockIdx.x, blockIdx.y, blockIdx.z, threadIdx.x, threadIdx.y, threadIdx.z);
  }
}

int main() {
  hello<<<1, 32>>>();
  cudaDeviceSynchronize();
  return 0;
}
