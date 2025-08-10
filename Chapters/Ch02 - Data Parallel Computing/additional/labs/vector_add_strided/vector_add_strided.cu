#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void vadd_strided(const float* a, const float* b, float* c, int n, int s) {
  int i = blockIdx.x * blockDim.x + threadIdx.x;
  int idx = i * s;
  if (idx < n) c[idx] = a[idx] + b[idx];
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : (1 << 20);
  int stride = (argc > 2) ? atoi(argv[2]) : 1;
  int block = (argc > 3) ? atoi(argv[3]) : 256;

  int logical_elems = (n + stride - 1) / stride;
  int grid = (logical_elems + block - 1) / block;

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

  vadd_strided<<<grid, block>>>(a, b, c, n, stride);
  cudaDeviceSynchronize();

  float first = 0.f, last = 0.f;
  cudaMemcpy(&first, c, sizeof(float), cudaMemcpyDeviceToHost);
  cudaMemcpy(&last, c + ((logical_elems - 1) * stride), sizeof(float), cudaMemcpyDeviceToHost);

  printf("n=%d stride=%d block=%d grid=%d\n", n, stride, block, grid);
  printf("c[0]=%f c[(logical_last_idx)]=%f\n", first, last);

  cudaFree(a);
  cudaFree(b);
  cudaFree(c);
  free(ha);
  free(hb);
  return 0;
}
