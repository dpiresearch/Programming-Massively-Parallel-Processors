#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void add_order(float* out, int n, int mode) {
  float s = 0.f;
  if (mode == 0) {
    for (int i = 1; i <= n; ++i) s += 1.0f / (float)i;
  } else {
    for (int i = n; i >= 1; --i) s += 1.0f / (float)i;
  }
  *out = s;
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : 10000000;
  float *d0, *d1;
  cudaMalloc(&d0, sizeof(float));
  cudaMalloc(&d1, sizeof(float));
  add_order<<<1,1>>>(d0, n, 0);
  add_order<<<1,1>>>(d1, n, 1);
  cudaDeviceSynchronize();
  float a, b;
  cudaMemcpy(&a, d0, sizeof(float), cudaMemcpyDeviceToHost);
  cudaMemcpy(&b, d1, sizeof(float), cudaMemcpyDeviceToHost);
  printf("n=%d sum_inc=%0.6f sum_dec=%0.6f diff=%0.6f\n", n, a, b, a-b);
  cudaFree(d0); cudaFree(d1);
  return 0;
}
