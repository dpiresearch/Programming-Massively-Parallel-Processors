#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void spmv_csr_kernel(const int* rowPtr, const int* colInd, const float* vals,
                                const float* x, float* y, int numRows) {
  int row = blockIdx.x * blockDim.x + threadIdx.x;
  if (row < numRows) {
    float sum = 0.0f;
    int start = rowPtr[row];
    int end = rowPtr[row + 1];
    for (int jj = start; jj < end; ++jj) {
      sum += vals[jj] * x[colInd[jj]];
    }
    y[row] = sum;
  }
}

static void gen_csr_diag(int n, int nnz_per_row, int*& hRowPtr, int*& hColInd, float*& hVals) {
  int nnz = n * nnz_per_row;
  hRowPtr = (int*)malloc((n + 1) * sizeof(int));
  hColInd = (int*)malloc(nnz * sizeof(int));
  hVals   = (float*)malloc(nnz * sizeof(float));
  int idx = 0;
  for (int i = 0; i <= n; ++i) hRowPtr[i] = (i * nnz_per_row);
  for (int i = 0; i < n; ++i) {
    for (int k = 0; k < nnz_per_row; ++k) {
      int col = (i + k) % n;
      hColInd[idx] = col;
      hVals[idx] = 1.0f;
      ++idx;
    }
  }
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : 1 << 14;
  int nnz_per_row = (argc > 2) ? atoi(argv[2]) : 4;
  int block = (argc > 3) ? atoi(argv[3]) : 256;

  int* hRowPtr; int* hColInd; float* hVals;
  gen_csr_diag(n, nnz_per_row, hRowPtr, hColInd, hVals);

  float* hx = (float*)malloc(n * sizeof(float));
  for (int i = 0; i < n; ++i) hx[i] = 1.0f;
  float* hy = (float*)malloc(n * sizeof(float));

  int nnz = n * nnz_per_row;

  int *dRowPtr, *dColInd;
  float *dVals, *dx, *dy;
  cudaMalloc(&dRowPtr, (n + 1) * sizeof(int));
  cudaMalloc(&dColInd, nnz * sizeof(int));
  cudaMalloc(&dVals, nnz * sizeof(float));
  cudaMalloc(&dx, n * sizeof(float));
  cudaMalloc(&dy, n * sizeof(float));

  cudaMemcpy(dRowPtr, hRowPtr, (n + 1) * sizeof(int), cudaMemcpyHostToDevice);
  cudaMemcpy(dColInd, hColInd, nnz * sizeof(int), cudaMemcpyHostToDevice);
  cudaMemcpy(dVals, hVals, nnz * sizeof(float), cudaMemcpyHostToDevice);
  cudaMemcpy(dx, hx, n * sizeof(float), cudaMemcpyHostToDevice);

  int grid = (n + block - 1) / block;
  spmv_csr_kernel<<<grid, block>>>(dRowPtr, dColInd, dVals, dx, dy, n);
  cudaDeviceSynchronize();

  cudaMemcpy(hy, dy, n * sizeof(float), cudaMemcpyDeviceToHost);
  printf("n=%d nnz/row=%d y[0]=%0.1f y[n-1]=%0.1f\n", n, nnz_per_row, hy[0], hy[n-1]);

  cudaFree(dRowPtr); cudaFree(dColInd); cudaFree(dVals); cudaFree(dx); cudaFree(dy);
  free(hRowPtr); free(hColInd); free(hVals); free(hx); free(hy);
  return 0;
}
