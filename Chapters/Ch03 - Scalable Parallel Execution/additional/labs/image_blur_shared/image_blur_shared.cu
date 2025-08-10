#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void blur_shared(const unsigned char* in, unsigned char* out, int w, int h, int k) {
  extern __shared__ unsigned char tile[];
  int tx = threadIdx.x;
  int ty = threadIdx.y;
  int x = blockIdx.x * blockDim.x + tx;
  int y = blockIdx.y * blockDim.y + ty;

  int tileW = blockDim.x + 2 * k;
  int tileH = blockDim.y + 2 * k;

  for (int dy = ty; dy < tileH; dy += blockDim.y) {
    for (int dx = tx; dx < tileW; dx += blockDim.x) {
      int gx = blockIdx.x * blockDim.x + dx - k;
      int gy = blockIdx.y * blockDim.y + dy - k;
      gx = gx < 0 ? 0 : (gx >= w ? w - 1 : gx);
      gy = gy < 0 ? 0 : (gy >= h ? h - 1 : gy);
      tile[dy * tileW + dx] = in[gy * w + gx];
    }
  }
  __syncthreads();

  if (x < w && y < h) {
    int sum = 0;
    for (int yy = -k; yy <= k; ++yy) {
      for (int xx = -k; xx <= k; ++xx) {
        int lx = tx + xx + k;
        int ly = ty + yy + k;
        sum += tile[ly * tileW + lx];
      }
    }
    int count = (2 * k + 1) * (2 * k + 1);
    out[y * w + x] = (unsigned char)(sum / count);
  }
}

int main(int argc, char** argv) {
  int w = (argc > 1) ? atoi(argv[1]) : 2048;
  int h = (argc > 2) ? atoi(argv[2]) : 2048;
  int k = (argc > 3) ? atoi(argv[3]) : 1;
  int bdim = (argc > 4) ? atoi(argv[4]) : 16;

  size_t bytes = (size_t)w * h * sizeof(unsigned char);
  unsigned char *in, *out;
  cudaMalloc(&in, bytes);
  cudaMalloc(&out, bytes);

  unsigned char* hin = (unsigned char*)malloc(bytes);
  for (int i = 0; i < w * h; ++i) hin[i] = (unsigned char)(i % 251);
  cudaMemcpy(in, hin, bytes, cudaMemcpyHostToDevice);

  dim3 block(bdim, bdim);
  dim3 grid((w + block.x - 1) / block.x, (h + block.y - 1) / block.y);
  size_t shmem = (size_t)(bdim + 2 * k) * (bdim + 2 * k) * sizeof(unsigned char);
  blur_shared<<<grid, block, shmem>>>(in, out, w, h, k);
  cudaDeviceSynchronize();

  unsigned char p0 = 0, pn = 0;
  cudaMemcpy(&p0, out, sizeof(unsigned char), cudaMemcpyDeviceToHost);
  cudaMemcpy(&pn, out + (w * h - 1), sizeof(unsigned char), cudaMemcpyDeviceToHost);
  printf("w=%d h=%d k=%d block=%d out[0]=%u out[last]=%u\n", w, h, k, bdim, (unsigned)p0, (unsigned)pn);

  cudaFree(in);
  cudaFree(out);
  free(hin);
  return 0;
}
