#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

template<int TILE, bool PADDED>
__global__ void matmul_tiled(const float* __restrict__ A, const float* __restrict__ B, float* __restrict__ C, int N) {
  __shared__ float sA[TILE][PADDED ? TILE+1 : TILE];
  __shared__ float sB[TILE][PADDED ? TILE+1 : TILE];

  int row = blockIdx.y * TILE + threadIdx.y;
  int col = blockIdx.x * TILE + threadIdx.x;

  float acc = 0.f;
  for (int t = 0; t < (N + TILE - 1) / TILE; ++t) {
    int aCol = t * TILE + threadIdx.x;
    int bRow = t * TILE + threadIdx.y;

    sA[threadIdx.y][threadIdx.x] = (row < N && aCol < N) ? A[row * N + aCol] : 0.f;
    sB[threadIdx.y][threadIdx.x] = (bRow < N && col < N) ? B[bRow * N + col] : 0.f;
    __syncthreads();

    #pragma unroll
    for (int k = 0; k < TILE; ++k) {
      acc += sA[threadIdx.y][k] * sB[k][threadIdx.x];
    }
    __syncthreads();
  }

  if (row < N && col < N) C[row * N + col] = acc;
}

int main(int argc, char** argv) {
  int N = (argc > 1) ? atoi(argv[1]) : 1024;
  int TILE = (argc > 2) ? atoi(argv[2]) : 32;
  int padded = (argc > 3) ? atoi(argv[3]) : 0;

  size_t bytes = (size_t)N * N * sizeof(float);
  float *A, *B, *C;
  cudaMalloc(&A, bytes);
  cudaMalloc(&B, bytes);
  cudaMalloc(&C, bytes);

  float* hA = (float*)malloc(bytes);
  float* hB = (float*)malloc(bytes);
  for (int i = 0; i < N * N; ++i) {
    hA[i] = (i % 3) * 1.0f;
    hB[i] = ((i / N) % 5) * 0.5f;
  }
  cudaMemcpy(A, hA, bytes, cudaMemcpyHostToDevice);
  cudaMemcpy(B, hB, bytes, cudaMemcpyHostToDevice);

  dim3 block(TILE, TILE);
  dim3 grid((N + TILE - 1) / TILE, (N + TILE - 1) / TILE);

  if (TILE == 16) {
    if (padded) matmul_tiled<16, true><<<grid, block>>>(A, B, C, N);
    else        matmul_tiled<16, false><<<grid, block>>>(A, B, C, N);
  } else {
    if (padded) matmul_tiled<32, true><<<grid, block>>>(A, B, C, N);
    else        matmul_tiled<32, false><<<grid, block>>>(A, B, C, N);
  }
  cudaDeviceSynchronize();

  float c00 = 0.f, cNN = 0.f;
  cudaMemcpy(&c00, C, sizeof(float), cudaMemcpyDeviceToHost);
  cudaMemcpy(&cNN, C + (N * N - 1), sizeof(float), cudaMemcpyDeviceToHost);
  printf("N=%d TILE=%d padded=%d C[0]=%f C[last]=%f\n", N, TILE, padded, c00, cNN);

  cudaFree(A); cudaFree(B); cudaFree(C);
  free(hA); free(hB);
  return 0;
}
