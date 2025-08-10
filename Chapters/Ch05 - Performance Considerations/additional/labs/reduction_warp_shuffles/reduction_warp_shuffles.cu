#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__inline__ __device__ float warp_reduce_sum(float val) {
  for (int offset = 16; offset > 0; offset >>= 1) {
    val += __shfl_down_sync(0xffffffff, val, offset);
  }
  return val;
}

__global__ void reduce_shfl_block(const float* __restrict__ in, float* __restrict__ out, int n) {
  float sum = 0.0f;
  int idx = blockIdx.x * blockDim.x + threadIdx.x;
  for (int i = idx; i < n; i += blockDim.x * gridDim.x) {
    sum += in[i];
  }
  sum = warp_reduce_sum(sum);
  __shared__ float warp_sums[32];
  int lane = threadIdx.x & 31;
  int warp = threadIdx.x >> 5;
  if (lane == 0) warp_sums[warp] = sum;
  __syncthreads();
  float block_sum = 0.0f;
  if (warp == 0) {
    block_sum = (lane < (blockDim.x + 31) / 32) ? warp_sums[lane] : 0.0f;
    block_sum = warp_reduce_sum(block_sum);
    if (lane == 0) out[blockIdx.x] = block_sum;
  }
}

__global__ void reduce_naive_atomic(const float* __restrict__ in, float* __restrict__ out, int n) {
  int idx = blockIdx.x * blockDim.x + threadIdx.x;
  if (idx < n) atomicAdd(out, in[idx]);
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : (1 << 24);
  int block = (argc > 2) ? atoi(argv[2]) : 256;
  int grid = (argc > 3) ? atoi(argv[3]) : 120;
  int mode = (argc > 4) ? atoi(argv[4]) : 0; // 0: shfl, 1: naive atomic

  float* d_in;
  cudaMalloc(&d_in, n * sizeof(float));
  float* h_in = (float*)malloc(n * sizeof(float));
  for (int i = 0; i < n; ++i) h_in[i] = 1.0f;
  cudaMemcpy(d_in, h_in, n * sizeof(float), cudaMemcpyHostToDevice);

  float result = 0.0f;
  if (mode == 0) {
    float* d_partials;
    cudaMalloc(&d_partials, grid * sizeof(float));
    reduce_shfl_block<<<grid, block>>>(d_in, d_partials, n);
    cudaDeviceSynchronize();
    float* h_partials = (float*)malloc(grid * sizeof(float));
    cudaMemcpy(h_partials, d_partials, grid * sizeof(float), cudaMemcpyDeviceToHost);
    for (int i = 0; i < grid; ++i) result += h_partials[i];
    free(h_partials);
    cudaFree(d_partials);
  } else {
    float* d_out;
    cudaMalloc(&d_out, sizeof(float));
    cudaMemset(d_out, 0, sizeof(float));
    int launch_grid = (n + block - 1) / block;
    reduce_naive_atomic<<<launch_grid, block>>>(d_in, d_out, n);
    cudaDeviceSynchronize();
    cudaMemcpy(&result, d_out, sizeof(float), cudaMemcpyDeviceToHost);
    cudaFree(d_out);
  }

  printf("n=%d block=%d grid=%d mode=%d sum=%0.1f expected=%0.1f\n", n, block, grid, mode, result, (double)n);

  cudaFree(d_in);
  free(h_in);
  return 0;
}
