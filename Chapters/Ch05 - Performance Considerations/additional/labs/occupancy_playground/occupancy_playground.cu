#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void occupancy_kernel(float* out, int iters, int shmem_pad) {
  extern __shared__ float s[];
  int tid = threadIdx.x;
  for (int i = tid; i < shmem_pad; i += blockDim.x) {
    s[i] = 0.0f;
  }
  __syncthreads();

  float x = threadIdx.x * 1.0f;
  #pragma unroll 1
  for (int i = 0; i < iters; ++i) {
    x = x * 1.0001f + 0.0001f;
  }
  if (threadIdx.x == 0) out[blockIdx.x] = x;
}

int main(int argc, char** argv) {
  int blocks = (argc > 1) ? atoi(argv[1]) : 80;
  int threads = (argc > 2) ? atoi(argv[2]) : 256;
  int iters = (argc > 3) ? atoi(argv[3]) : 1000;
  int shmem_bytes = (argc > 4) ? atoi(argv[4]) : 0;

  float* d_out;
  cudaMalloc(&d_out, blocks * sizeof(float));

  occupancy_kernel<<<blocks, threads, shmem_bytes>>>(d_out, iters, shmem_bytes / (int)sizeof(float));
  cudaDeviceSynchronize();

  cudaDeviceProp p;
  int dev = 0;
  cudaGetDeviceProperties(&p, dev);
  printf("SMs=%d maxThreadsPerBlock=%d warpSize=%d sharedMemPerBlock=%zu\n",
         p.multiProcessorCount, p.maxThreadsPerBlock, p.warpSize, p.sharedMemPerBlock);
  printf("launched blocks=%d threads=%d iters=%d shmem_bytes=%d\n", blocks, threads, iters, shmem_bytes);

  cudaFree(d_out);
  return 0;
}
