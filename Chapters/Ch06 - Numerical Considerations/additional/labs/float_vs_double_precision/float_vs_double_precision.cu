#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void series_float(float* out, int iters) {
  float s = 0.f;
  for (int i = 1; i <= iters; ++i) s += 1.0f / (float)i;
  *out = s;
}
__global__ void series_double(double* out, int iters) {
  double s = 0.0;
  for (int i = 1; i <= iters; ++i) s += 1.0 / (double)i;
  *out = s;
}

int main(int argc, char** argv) {
  int iters = (argc > 1) ? atoi(argv[1]) : 10000000;

  float* d_f; double* d_d;
  cudaMalloc(&d_f, sizeof(float));
  cudaMalloc(&d_d, sizeof(double));

  series_float<<<1,1>>>(d_f, iters);
  series_double<<<1,1>>>(d_d, iters);
  cudaDeviceSynchronize();

  float hf; double hd;
  cudaMemcpy(&hf, d_f, sizeof(float), cudaMemcpyDeviceToHost);
  cudaMemcpy(&hd, d_d, sizeof(double), cudaMemcpyDeviceToHost);
  printf("iters=%d harmonic_sum float=%0.6f double=%0.12f\n", iters, hf, hd);

  cudaFree(d_f); cudaFree(d_d);
  return 0;
}
