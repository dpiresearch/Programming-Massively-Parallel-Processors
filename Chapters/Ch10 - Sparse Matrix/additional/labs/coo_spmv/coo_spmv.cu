#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void spmv_coo_kernel(const int* rows, const int* cols, const float* vals,
                                const float* x, float* y, int nnz) {
  int idx = blockIdx.x * blockDim.x + threadIdx.x;
  for (int i = idx; i < nnz; i += blockDim.x * gridDim.x) {
    int r = rows[i];
    atomicAdd(&y[r], vals[i] * x[cols[i]]);
  }
}

static void gen_coo_diag(int n, int nnz_per_row, int*& hRows, int*& hCols, float*& hVals, int& nnz) {
  nnz = n * nnz_per_row;
  hRows = (int*)malloc((size_t)nnz * sizeof(int));
  hCols = (int*)malloc((size_t)nnz * sizeof(int));
  hVals = (float*)malloc((size_t)nnz * sizeof(float));
  int idx = 0;
  for (int i = 0; i < n; ++i) {
    for (int k = 0; k < nnz_per_row; ++k) {
      hRows[idx] = i;
      hCols[idx] = (i + k) % n;
      hVals[idx] = 1.0f;
      ++idx;
    }
  }
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : 1 << 14;
  int nnz_per_row = (argc > 2) ? atoi(argv[2]) : 4;
  int block = (argc > 3) ? atoi(argv[3]) : 256;

  int *hRows, *hCols; float *hVals; int nnz;
  gen_coo_diag(n, nnz_per_row, hRows, hCols, hVals, nnz);

  float* hx = (float*)malloc(n * sizeof(float));
  for (int i = 0; i < n; ++i) hx[i] = 1.0f;
  float* hy = (float*)malloc(n * sizeof(float));
  for (int i = 0; i < n; ++i) hy[i] = 0.0f;

  int *dRows, *dCols;
  float *dVals, *dx, *dy;
  cudaMalloc(&dRows, (size_t)nnz * sizeof(int));
  cudaMalloc(&dCols, (size_t)nnz * sizeof(int));
  cudaMalloc(&dVals, (size_t)nnz * sizeof(float));
  cudaMalloc(&dx, n * sizeof(float));
  cudaMalloc(&dy, n * sizeof(float));
  cudaMemcpy(dRows, hRows, (size_t)nnz * sizeof(int), cudaMemcpyHostToDevice);
  cudaMemcpy(dCols, hCols, (size_t)nnz * sizeof(int), cudaMemcpyHostToDevice);
  cudaMemcpy(dVals, hVals, (size_t)nnz * sizeof(float), cudaMemcpyHostToDevice);
  cudaMemcpy(dx, hx, n * sizeof(float), cudaMemcpyHostToDevice);
  cudaMemcpy(dy, hy, n * sizeof(float), cudaMemcpyHostToDevice);

  int grid = (nnz + block - 1) / block;
  spmv_coo_kernel<<<grid, block>>>(dRows, dCols, dVals, dx, dy, nnz);
  cudaDeviceSynchronize();

  cudaMemcpy(hy, dy, n * sizeof(float), cudaMemcpyDeviceToHost);
  printf("COO n=%d nnz=%d y[0]=%0.1f y[n-1]=%0.1f\n", n, nnz, hy[0], hy[n-1]);

  cudaFree(dRows); cudaFree(dCols); cudaFree(dVals); cudaFree(dx); cudaFree(dy);
  free(hRows); free(hCols); free(hVals); free(hx); free(hy);
  return 0;
}
