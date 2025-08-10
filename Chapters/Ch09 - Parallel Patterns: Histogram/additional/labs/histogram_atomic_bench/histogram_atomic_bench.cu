#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void histogram_atomic_global(const unsigned char* data, int n, unsigned int* hist, int bins) {
  int idx = blockIdx.x * blockDim.x + threadIdx.x;
  for (int i = idx; i < n; i += blockDim.x * gridDim.x) {
    atomicAdd(&hist[data[i] % bins], 1U);
  }
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : (1 << 24);
  int bins = (argc > 2) ? atoi(argv[2]) : 256;
  int block = (argc > 3) ? atoi(argv[3]) : 256;

  unsigned char* d_data;
  cudaMalloc(&d_data, n);
  unsigned char* h = (unsigned char*)malloc(n);
  for (int i = 0; i < n; ++i) h[i] = (unsigned char)(i * 73u + 5u);
  cudaMemcpy(d_data, h, n, cudaMemcpyHostToDevice);

  unsigned int* d_hist;
  cudaMalloc(&d_hist, bins * sizeof(unsigned int));
  cudaMemset(d_hist, 0, bins * sizeof(unsigned int));

  int grid = (n + block - 1) / block;
  histogram_atomic_global<<<grid, block>>>(d_data, n, d_hist, bins);
  cudaDeviceSynchronize();

  unsigned long long total = 0;
  unsigned int* h_hist = (unsigned int*)malloc(bins * sizeof(unsigned int));
  cudaMemcpy(h_hist, d_hist, bins * sizeof(unsigned int), cudaMemcpyDeviceToHost);
  for (int i = 0; i < bins; ++i) total += h_hist[i];
  printf("n=%d bins=%d block=%d grid=%d total=%llu\n", n, bins, block, grid, total);

  cudaFree(d_data);
  cudaFree(d_hist);
  free(h);
  free(h_hist);
  return 0;
}
