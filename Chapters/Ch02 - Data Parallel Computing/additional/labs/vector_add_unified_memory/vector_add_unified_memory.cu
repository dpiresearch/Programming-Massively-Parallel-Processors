#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void vadd(const float* a, const float* b, float* c, int n) {
  int i = blockIdx.x * blockDim.x + threadIdx.x;
  if (i < n) c[i] = a[i] + b[i];
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : (1 << 20);
  int block = (argc > 2) ? atoi(argv[2]) : 256;
  int grid = (n + block - 1) / block;

  float* a;
  float* b;
  float* c;

  cudaMallocManaged(&a, n * sizeof(float));
  cudaMallocManaged(&b, n * sizeof(float));
  cudaMallocManaged(&c, n * sizeof(float));

  for (int i = 0; i < n; ++i) {
    a[i] = static_cast<float>(i);
    b[i] = static_cast<float>(2 * i);
  }

  vadd<<<grid, block>>>(a, b, c, n);
  cudaDeviceSynchronize();

  printf("n=%d block=%d grid=%d\n", n, block, grid);
  printf("c[0]=%f c[n-1]=%f\n", c[0], c[n - 1]);

  cudaFree(a);
  cudaFree(b);
  cudaFree(c);
  return 0;
}
