#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void mvm_shared(const float* __restrict__ A, const float* __restrict__ x, float* __restrict__ y, int n, int TILE) {
  extern __shared__ float svec[];
  int row = blockIdx.x * blockDim.x + threadIdx.x;
  float acc = 0.f;
  for (int tile = 0; tile < (n + TILE - 1) / TILE; ++tile) {
    int base = tile * TILE;
    int col = base + threadIdx.x;
    if (threadIdx.x < TILE) {
      if (col < n) svec[threadIdx.x] = x[col];
      else svec[threadIdx.x] = 0.f;
    }
    __syncthreads();
    if (row < n) {
      int maxk = (base + TILE < n) ? TILE : (n - base);
      for (int k = 0; k < maxk; ++k) {
        acc += A[row * n + base + k] * svec[k];
      }
    }
    __syncthreads();
  }
  if (row < n) y[row] = acc;
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : 2048;
  int TILE = (argc > 2) ? atoi(argv[2]) : 256;
  int block = (argc > 3) ? atoi(argv[3]) : 256;

  size_t bytesA = (size_t)n * n * sizeof(float);
  size_t bytesv = (size_t)n * sizeof(float);
  float *A, *x, *y;
  cudaMalloc(&A, bytesA);
  cudaMalloc(&x, bytesv);
  cudaMalloc(&y, bytesv);

  float* hA = (float*)malloc(bytesA);
  float* hx = (float*)malloc(bytesv);
  for (int i = 0; i < n; ++i) {
    hx[i] = 1.f;
    for (int j = 0; j < n; ++j) hA[i * n + j] = (i + j) % 3;
  }
  cudaMemcpy(A, hA, bytesA, cudaMemcpyHostToDevice);
  cudaMemcpy(x, hx, bytesv, cudaMemcpyHostToDevice);

  int grid = (n + block - 1) / block;
  size_t shmem = TILE * sizeof(float);
  mvm_shared<<<grid, block, shmem>>>(A, x, y, n, TILE);
  cudaDeviceSynchronize();

  float y0 = 0.f, ylast = 0.f;
  cudaMemcpy(&y0, y, sizeof(float), cudaMemcpyDeviceToHost);
  cudaMemcpy(&ylast, y + (n - 1), sizeof(float), cudaMemcpyDeviceToHost);
  printf("n=%d TILE=%d block=%d grid=%d y[0]=%f y[n-1]=%f\n", n, TILE, block, grid, y0, ylast);

  cudaFree(A);
  cudaFree(x);
  cudaFree(y);
  free(hA);
  free(hx);
  return 0;
}
