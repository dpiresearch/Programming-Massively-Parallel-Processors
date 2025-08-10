#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void spmv_ell_kernel(const int* cols, const float* vals, const float* x, float* y,
                                int numRows, int maxCols) {
  int row = blockIdx.x * blockDim.x + threadIdx.x;
  if (row < numRows) {
    float sum = 0.0f;
    for (int k = 0; k < maxCols; ++k) {
      int col = cols[row * maxCols + k];
      float v = vals[row * maxCols + k];
      if (col >= 0) sum += v * x[col];
    }
    y[row] = sum;
  }
}

static void gen_ell_diag(int n, int nnz_per_row, int*& hCols, float*& hVals, int& maxCols) {
  maxCols = nnz_per_row;
  hCols = (int*)malloc((size_t)n * maxCols * sizeof(int));
  hVals = (float*)malloc((size_t)n * maxCols * sizeof(float));
  for (int i = 0; i < n; ++i) {
    for (int k = 0; k < maxCols; ++k) {
      int col = (i + k) % n;
      hCols[i * maxCols + k] = col;
      hVals[i * maxCols + k] = 1.0f;
    }
  }
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : 1 << 14;
  int nnz_per_row = (argc > 2) ? atoi(argv[2]) : 4;
  int block = (argc > 3) ? atoi(argv[3]) : 256;

  int *hCols; float *hVals; int maxCols;
  gen_ell_diag(n, nnz_per_row, hCols, hVals, maxCols);

  float* hx = (float*)malloc(n * sizeof(float));
  for (int i = 0; i < n; ++i) hx[i] = 1.0f;
  float* hy = (float*)malloc(n * sizeof(float));

  int *dCols; float *dVals, *dx, *dy;
  cudaMalloc(&dCols, (size_t)n * maxCols * sizeof(int));
  cudaMalloc(&dVals, (size_t)n * maxCols * sizeof(float));
  cudaMalloc(&dx, n * sizeof(float));
  cudaMalloc(&dy, n * sizeof(float));

  cudaMemcpy(dCols, hCols, (size_t)n * maxCols * sizeof(int), cudaMemcpyHostToDevice);
  cudaMemcpy(dVals, hVals, (size_t)n * maxCols * sizeof(float), cudaMemcpyHostToDevice);
  cudaMemcpy(dx, hx, n * sizeof(float), cudaMemcpyHostToDevice);

  int grid = (n + block - 1) / block;
  spmv_ell_kernel<<<grid, block>>>(dCols, dVals, dx, dy, n, maxCols);
  cudaDeviceSynchronize();

  cudaMemcpy(hy, dy, n * sizeof(float), cudaMemcpyDeviceToHost);
  printf("ELL n=%d maxCols=%d y[0]=%0.1f y[n-1]=%0.1f\n", n, maxCols, hy[0], hy[n-1]);

  cudaFree(dCols); cudaFree(dVals); cudaFree(dx); cudaFree(dy);
  free(hCols); free(hVals); free(hx); free(hy);
  return 0;
}
