#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void sum_naive(const float* x, float* out, int n) {
  float s = 0.0f;
  for (int i = threadIdx.x; i < n; i += blockDim.x) s += x[i];
  __shared__ float sh[1024];
  sh[threadIdx.x] = s;
  __syncthreads();
  for (int stride = blockDim.x >> 1; stride > 0; stride >>= 1) {
    if (threadIdx.x < stride) sh[threadIdx.x] += sh[threadIdx.x + stride];
    __syncthreads();
  }
  if (threadIdx.x == 0) *out = sh[0];
}

__global__ void sum_kahan(const float* x, float* out, int n) {
  float sum = 0.0f;
  float c = 0.0f;
  for (int i = threadIdx.x; i < n; i += blockDim.x) {
    float y = x[i] - c;
    float t = sum + y;
    c = (t - sum) - y;
    sum = t;
  }
  __shared__ float sh_sum[1024];
  __shared__ float sh_c[1024];
  sh_sum[threadIdx.x] = sum;
  sh_c[threadIdx.x] = c;
  __syncthreads();
  for (int stride = blockDim.x >> 1; stride > 0; stride >>= 1) {
    if (threadIdx.x < stride) {
      float y = sh_sum[threadIdx.x + stride] - sh_c[threadIdx.x];
      float t = sh_sum[threadIdx.x] + y;
      sh_c[threadIdx.x] = (t - sh_sum[threadIdx.x]) - y;
      sh_sum[threadIdx.x] = t;
    }
    __syncthreads();
  }
  if (threadIdx.x == 0) *out = sh_sum[0];
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : (1 << 24);
  int mode = (argc > 2) ? atoi(argv[2]) : 0; // 0: naive, 1: kahan
  int block = 1024;

  float* h = (float*)malloc(n * sizeof(float));
  for (int i = 0; i < n; ++i) h[i] = 1e-3f;
  float* d; cudaMalloc(&d, n * sizeof(float));
  cudaMemcpy(d, h, n * sizeof(float), cudaMemcpyHostToDevice);

  float* d_out; cudaMalloc(&d_out, sizeof(float));
  if (mode == 0) sum_naive<<<1, block>>>(d, d_out, n);
  else sum_kahan<<<1, block>>>(d, d_out, n);
  cudaDeviceSynchronize();

  float out; cudaMemcpy(&out, d_out, sizeof(float), cudaMemcpyDeviceToHost);
  printf("n=%d mode=%d sum=%0.6f expected=%0.6f\n", n, mode, out, n * 1e-3f);

  cudaFree(d); cudaFree(d_out); free(h);
  return 0;
}
