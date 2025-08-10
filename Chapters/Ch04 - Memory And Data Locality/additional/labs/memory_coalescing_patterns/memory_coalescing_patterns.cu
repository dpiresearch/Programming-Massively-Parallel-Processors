#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void copy_row_major(const float* __restrict__ in, float* __restrict__ out, int H, int W) {
  int x = blockIdx.x * blockDim.x + threadIdx.x;
  int y = blockIdx.y * blockDim.y + threadIdx.y;
  if (x < W && y < H) {
    int idx = y * W + x;
    out[idx] = in[idx];
  }
}

__global__ void copy_col_major_stride(const float* __restrict__ in, float* __restrict__ out, int H, int W) {
  int x = blockIdx.x * blockDim.x + threadIdx.x;
  int y = blockIdx.y * blockDim.y + threadIdx.y;
  if (x < W && y < H) {
    int idx = x * H + y; // deliberate column-major style indexing
    int r = idx / W;
    int c = idx % W;
    out[r * W + c] = in[r * W + c];
  }
}

int main(int argc, char** argv) {
  int H = (argc > 1) ? atoi(argv[1]) : 4096;
  int W = (argc > 2) ? atoi(argv[2]) : 4096;
  int b = (argc > 3) ? atoi(argv[3]) : 16;

  size_t bytes = (size_t)H * W * sizeof(float);
  float *in, *out;
  cudaMalloc(&in, bytes);
  cudaMalloc(&out, bytes);

  float* hin = (float*)malloc(bytes);
  for (int i = 0; i < H * W; ++i) hin[i] = (float)(i % 123);
  cudaMemcpy(in, hin, bytes, cudaMemcpyHostToDevice);

  dim3 block(b, b);
  dim3 grid((W + block.x - 1) / block.x, (H + block.y - 1) / block.y);

  copy_row_major<<<grid, block>>>(in, out, H, W);
  cudaDeviceSynchronize();
  float r0 = 0.f, rlast = 0.f;
  cudaMemcpy(&r0, out, sizeof(float), cudaMemcpyDeviceToHost);
  cudaMemcpy(&rlast, out + (H * W - 1), sizeof(float), cudaMemcpyDeviceToHost);

  copy_col_major_stride<<<grid, block>>>(in, out, H, W);
  cudaDeviceSynchronize();
  float c0 = 0.f, clast = 0.f;
  cudaMemcpy(&c0, out, sizeof(float), cudaMemcpyDeviceToHost);
  cudaMemcpy(&clast, out + (H * W - 1), sizeof(float), cudaMemcpyDeviceToHost);

  printf("H=%d W=%d block=%d row_major out[0]=%f out[last]=%f | col-major-like out[0]=%f out[last]=%f\n",
         H, W, b, r0, rlast, c0, clast);

  cudaFree(in);
  cudaFree(out);
  free(hin);
  return 0;
}
