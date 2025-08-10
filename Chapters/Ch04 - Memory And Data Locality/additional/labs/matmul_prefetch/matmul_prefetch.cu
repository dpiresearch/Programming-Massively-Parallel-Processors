#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

template<int TILE>
__global__ void matmul_prefetch_kernel(const float* __restrict__ A, const float* __restrict__ B, float* __restrict__ C, int N) {
  __shared__ float sA[2][TILE][TILE];
  __shared__ float sB[2][TILE][TILE];

  int row = blockIdx.y * TILE + threadIdx.y;
  int col = blockIdx.x * TILE + threadIdx.x;

  float acc = 0.f;

  int numTiles = (N + TILE - 1) / TILE;
  int buf = 0;

  int aCol0 = 0 * TILE + threadIdx.x;
  int bRow0 = 0 * TILE + threadIdx.y;

  sA[buf][threadIdx.y][threadIdx.x] = (row < N && aCol0 < N) ? A[row * N + aCol0] : 0.f;
  sB[buf][threadIdx.y][threadIdx.x] = (bRow0 < N && col < N) ? B[bRow0 * N + col] : 0.f;
  __syncthreads();

  for (int t = 0; t < numTiles; ++t) {
    int next = buf ^ 1;
    if (t + 1 < numTiles) {
      int aCol = (t + 1) * TILE + threadIdx.x;
      int bRow = (t + 1) * TILE + threadIdx.y;
      sA[next][threadIdx.y][threadIdx.x] = (row < N && aCol < N) ? A[row * N + aCol] : 0.f;
      sB[next][threadIdx.y][threadIdx.x] = (bRow < N && col < N) ? B[bRow * N + col] : 0.f;
    }

    #pragma unroll
    for (int k = 0; k < TILE; ++k) {
      acc += sA[buf][threadIdx.y][k] * sB[buf][k][threadIdx.x];
    }
    __syncthreads();
    buf = next;
  }

  if (row < N && col < N) C[row * N + col] = acc;
}

int main(int argc, char** argv) {
  int N = (argc > 1) ? atoi(argv[1]) : 1024;
  int TILE = (argc > 2) ? atoi(argv[2]) : 16;

  size_t bytes = (size_t)N * N * sizeof(float);
  float *A, *B, *C;
  cudaMalloc(&A, bytes);
  cudaMalloc(&B, bytes);
  cudaMalloc(&C, bytes);

  float* hA = (float*)malloc(bytes);
  float* hB = (float*)malloc(bytes);
  for (int i = 0; i < N * N; ++i) {
    hA[i] = (i % 7) * 0.25f;
    hB[i] = ((i / N) % 7) * 0.25f;
  }
  cudaMemcpy(A, hA, bytes, cudaMemcpyHostToDevice);
  cudaMemcpy(B, hB, bytes, cudaMemcpyHostToDevice);

  dim3 block(TILE, TILE);
  dim3 grid((N + TILE - 1) / TILE, (N + TILE - 1) / TILE);

  if (TILE == 16)      matmul_prefetch_kernel<16><<<grid, block>>>(A, B, C, N);
  else if (TILE == 32) matmul_prefetch_kernel<32><<<grid, block>>>(A, B, C, N);
  else                 matmul_prefetch_kernel<16><<<grid, dim3(16,16)>>>(A, B, C, N);

  cudaDeviceSynchronize();

  float c00 = 0.f, cNN = 0.f;
  cudaMemcpy(&c00, C, sizeof(float), cudaMemcpyDeviceToHost);
  cudaMemcpy(&cNN, C + (N * N - 1), sizeof(float), cudaMemcpyDeviceToHost);
  printf("N=%d TILE=%d C[0]=%f C[last]=%f\n", N, TILE, c00, cNN);

  cudaFree(A); cudaFree(B); cudaFree(C);
  free(hA); free(hB);
  return 0;
}
