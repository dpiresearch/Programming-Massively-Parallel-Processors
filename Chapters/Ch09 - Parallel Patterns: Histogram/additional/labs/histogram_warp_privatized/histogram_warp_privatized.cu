#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void histogram_warp_priv(const unsigned char* data, int n, unsigned int* global_hist, int bins) {
  extern __shared__ unsigned int s_hist[];
  int warps_per_block = blockDim.x / 32;
  int warp_id = threadIdx.x / 32;
  unsigned int* my_hist = s_hist + warp_id * bins;

  for (int i = threadIdx.x; i < warps_per_block * bins; i += blockDim.x) s_hist[i] = 0;
  __syncthreads();

  int idx = blockIdx.x * blockDim.x + threadIdx.x;
  for (int i = idx; i < n; i += blockDim.x * gridDim.x) {
    unsigned b = data[i] % bins;
    atomicAdd(&my_hist[b], 1U);
  }
  __syncthreads();

  for (int b = threadIdx.x; b < bins; b += blockDim.x) {
    unsigned int sum = 0;
    for (int w = 0; w < warps_per_block; ++w) sum += s_hist[w * bins + b];
    atomicAdd(&global_hist[b], sum);
  }
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : (1 << 24);
  int bins = (argc > 2) ? atoi(argv[2]) : 256;
  int block = (argc > 3) ? atoi(argv[3]) : 256;
  int grid = (argc > 4) ? atoi(argv[4]) : 120;

  unsigned char* d_data;
  cudaMalloc(&d_data, n);
  unsigned char* h = (unsigned char*)malloc(n);
  for (int i = 0; i < n; ++i) h[i] = (unsigned char)(i * 227u + 101u);
  cudaMemcpy(d_data, h, n, cudaMemcpyHostToDevice);

  unsigned int* d_hist;
  cudaMalloc(&d_hist, bins * sizeof(unsigned int));
  cudaMemset(d_hist, 0, bins * sizeof(unsigned int));

  int warps = block / 32;
  size_t shmem = (size_t)warps * bins * sizeof(unsigned int);
  histogram_warp_priv<<<grid, block, shmem>>>(d_data, n, d_hist, bins);
  cudaDeviceSynchronize();

  unsigned long long total = 0;
  unsigned int* h_hist = (unsigned int*)malloc(bins * sizeof(unsigned int));
  cudaMemcpy(h_hist, d_hist, bins * sizeof(unsigned int), cudaMemcpyDeviceToHost);
  for (int i = 0; i < bins; ++i) total += h_hist[i];
  printf("n=%d bins=%d block=%d grid=%d warps/block=%d total=%llu\n", n, bins, block, grid, warps, total);

  cudaFree(d_data);
  cudaFree(d_hist);
  free(h);
  free(h_hist);
  return 0;
}
