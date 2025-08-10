#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void vadd(const float* a, const float* b, float* c, int n) {
  int i = blockIdx.x * blockDim.x + threadIdx.x;
  if (i < n) c[i] = a[i] + b[i];
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : (1 << 20);
  int block = (argc > 2) ? atoi(argv[2]) : 64;

  int grid = (n + block - 1) / block;

  float* a;
  float* b;
  float* c;

  cudaMalloc(&a, n * sizeof(float));
  cudaMalloc(&b, n * sizeof(float));
  cudaMalloc(&c, n * sizeof(float));

  float* ha = (float*)malloc(n * sizeof(float));
  float* hb = (float*)malloc(n * sizeof(float));
  for (int i = 0; i < n; ++i) {
    ha[i] = static_cast<float>(i);
    hb[i] = static_cast<float>(2 * i);
  }
  cudaMemcpy(a, ha, n * sizeof(float), cudaMemcpyHostToDevice);
  cudaMemcpy(b, hb, n * sizeof(float), cudaMemcpyHostToDevice);

  vadd<<<grid, block>>>(a, b, c, n);
  cudaDeviceSynchronize();

  float first = 0.f, last = 0.f;
  cudaMemcpy(&first, c, sizeof(float), cudaMemcpyDeviceToHost);
  cudaMemcpy(&last, c + (n - 1), sizeof(float), cudaMemcpyDeviceToHost);

  printf("n=%d block=%d grid=%d launched_threads=%d idle_threads=%d\n",
         n, block, grid, grid * block, grid * block - n);
  printf("c[0]=%f c[n-1]=%f\n", first, last);

  cudaFree(a);
  cudaFree(b);
  cudaFree(c);
  free(ha);
  free(hb);
  return 0;
}
