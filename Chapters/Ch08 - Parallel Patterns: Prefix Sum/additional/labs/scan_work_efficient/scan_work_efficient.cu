#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void scan_blelloch(float* data, int n) {
  extern __shared__ float temp[];
  int tid = threadIdx.x;
  int offset = 1;

  int ai = tid;
  int bi = tid + (n >> 1);
  temp[ai] = data[ai];
  temp[bi] = data[bi];

  for (int d = n >> 1; d > 0; d >>= 1) {
    __syncthreads();
    if (tid < d) {
      int ai2 = offset * ((tid << 1) + 1) - 1;
      int bi2 = offset * ((tid << 1) + 2) - 1;
      temp[bi2] += temp[ai2];
    }
    offset <<= 1;
  }

  if (tid == 0) temp[n - 1] = 0;

  for (int d = 1; d < n; d <<= 1) {
    offset >>= 1;
    __syncthreads();
    if (tid < d) {
      int ai2 = offset * ((tid << 1) + 1) - 1;
      int bi2 = offset * ((tid << 1) + 2) - 1;
      float t = temp[ai2];
      temp[ai2] = temp[bi2];
      temp[bi2] += t;
    }
  }
  __syncthreads();

  data[ai] = temp[ai];
  data[bi] = temp[bi];
}

int main(int argc, char** argv) {
  int n = (argc > 1) ? atoi(argv[1]) : 1024; // must be power of two and <= 1024*2
  if ((n & (n - 1)) != 0) {
    printf("n must be a power of two\n");
    return 1;
  }
  int threads = n / 2;
  if (threads > 1024) {
    printf("n too large for single-block demo\n");
    return 1;
  }

  float* h = (float*)malloc(n * sizeof(float));
  for (int i = 0; i < n; ++i) h[i] = 1.0f;

  float* d;
  cudaMalloc(&d, n * sizeof(float));
  cudaMemcpy(d, h, n * sizeof(float), cudaMemcpyHostToDevice);

  size_t shmem = n * sizeof(float);
  scan_blelloch<<<1, threads, shmem>>>(d, n);
  cudaDeviceSynchronize();

  cudaMemcpy(h, d, n * sizeof(float), cudaMemcpyDeviceToHost);
  printf("scan[0]=%0.1f scan[n-1]=%0.1f (expected n-1=%d)\n", h[0], h[n-1], n-1);

  cudaFree(d);
  free(h);
  return 0;
}
