#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void mat_add_strided(const float* A, const float* B, float* C, int n, int stride_dim) {
  int row = blockIdx.y * blockDim.y + threadIdx.y;
  int col = blockIdx.x * blockDim.x + threadIdx.x;
  if (row < n && col < n) {
    if (stride_dim == 0) {
      int idx = row * n + col;
      C[idx] = A[idx] + B[idx];
    } else if (stride_dim == 1) {
      int idx = col * n + row;
      int r2 = idx / n;
      int c2 = idx % n;
      C[r2 * n + c2] = A[r2 * n + c2] + B[r2 * n + c2];
    }
  }
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : 1024;
  int stride_dim = (argc > 2) ? atoi(argv[2]) : 0;
  int block_dim = (argc > 3) ? atoi(argv[3]) : 16;

  size_t bytes = n * n * sizeof(float);
  float *A, *B, *C;
  cudaMalloc(&A, bytes);
  cudaMalloc(&B, bytes);
  cudaMalloc(&C, bytes);

  float* hA = (float*)malloc(bytes);
  float* hB = (float*)malloc(bytes);
  for (int i = 0; i < n * n; ++i) {
    hA[i] = i % 100;
    hB[i] = (i % 100) * 2;
  }
  cudaMemcpy(A, hA, bytes, cudaMemcpyHostToDevice);
  cudaMemcpy(B, hB, bytes, cudaMemcpyHostToDevice);

  dim3 block(block_dim, block_dim);
  dim3 grid((n + block.x - 1) / block.x, (n + block.y - 1) / block.y);
  mat_add_strided<<<grid, block>>>(A, B, C, n, stride_dim);
  cudaDeviceSynchronize();

  float first = 0.f, last = 0.f;
  cudaMemcpy(&first, C, sizeof(float), cudaMemcpyDeviceToHost);
  cudaMemcpy(&last, C + (n * n - 1), sizeof(float), cudaMemcpyDeviceToHost);
  printf("n=%d block=%d stride_dim=%d\n", n, block_dim, stride_dim);
  printf("C[0]=%f C[n*n-1]=%f\n", first, last);

  cudaFree(A);
  cudaFree(B);
  cudaFree(C);
  free(hA);
  free(hB);
  return 0;
}
