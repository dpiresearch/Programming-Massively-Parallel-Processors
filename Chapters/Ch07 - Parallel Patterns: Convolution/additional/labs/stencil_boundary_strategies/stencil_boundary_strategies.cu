#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__device__ __forceinline__ int clamp(int v, int lo, int hi) {
  return v < lo ? lo : (v > hi ? hi : v);
}
__device__ __forceinline__ int mirror(int v, int lo, int hi) {
  if (v < lo) return lo + (lo - v);
  if (v > hi) return hi - (v - hi);
  return v;
}

__global__ void stencil2d_shared(const unsigned char* in, unsigned char* out, int w, int h, int r, int strategy) {
  extern __shared__ unsigned char tile[];
  int tx = threadIdx.x, ty = threadIdx.y;
  int x = blockIdx.x * blockDim.x + tx;
  int y = blockIdx.y * blockDim.y + ty;

  int TW = blockDim.x + 2 * r;
  int TH = blockDim.y + 2 * r;

  for (int dy = ty; dy < TH; dy += blockDim.y) {
    for (int dx = tx; dx < TW; dx += blockDim.x) {
      int gx = blockIdx.x * blockDim.x + dx - r;
      int gy = blockIdx.y * blockDim.y + dy - r;

      int sx = gx, sy = gy;
      if (strategy == 0) {
        sx = clamp(gx, 0, w - 1);
        sy = clamp(gy, 0, h - 1);
        tile[dy * TW + dx] = in[sy * w + sx];
      } else if (strategy == 1) {
        sx = mirror(gx, 0, w - 1);
        sy = mirror(gy, 0, h - 1);
        tile[dy * TW + dx] = in[sy * w + sx];
      } else {
        if (gx < 0 || gx >= w || gy < 0 || gy >= h) tile[dy * TW + dx] = 0;
        else tile[dy * TW + dx] = in[gy * w + gx];
      }
    }
  }
  __syncthreads();

  if (x < w && y < h) {
    int sum = 0;
    for (int yy = -r; yy <= r; ++yy)
      for (int xx = -r; xx <= r; ++xx)
        sum += tile[(ty + yy + r) * TW + (tx + xx + r)];
    int cnt = (2 * r + 1) * (2 * r + 1);
    out[y * w + x] = (unsigned char)(sum / cnt);
  }
}

int main(int argc, char** argv) {
  int w = (argc > 1) ? atoi(argv[1]) : 2048;
  int h = (argc > 2) ? atoi(argv[2]) : 2048;
  int r = (argc > 3) ? atoi(argv[3]) : 1;
  int bdim = (argc > 4) ? atoi(argv[4]) : 16;
  int strategy = (argc > 5) ? atoi(argv[5]) : 0; // 0=clamp,1=mirror,2=zero

  size_t bytes = (size_t)w * h * sizeof(unsigned char);
  unsigned char *in, *out;
  cudaMalloc(&in, bytes);
  cudaMalloc(&out, bytes);

  unsigned char* hin = (unsigned char*)malloc(bytes);
  for (int i = 0; i < w * h; ++i) hin[i] = (unsigned char)(i % 251);
  cudaMemcpy(in, hin, bytes, cudaMemcpyHostToDevice);

  dim3 block(bdim, bdim);
  dim3 grid((w + block.x - 1) / block.x, (h + block.y - 1) / block.y);
  size_t shmem = (size_t)(bdim + 2 * r) * (bdim + 2 * r) * sizeof(unsigned char);
  stencil2d_shared<<<grid, block, shmem>>>(in, out, w, h, r, strategy);
  cudaDeviceSynchronize();

  unsigned char p0 = 0, pn = 0;
  cudaMemcpy(&p0, out, sizeof(unsigned char), cudaMemcpyDeviceToHost);
  cudaMemcpy(&pn, out + (w * h - 1), sizeof(unsigned char), cudaMemcpyDeviceToHost);
  printf("w=%d h=%d r=%d block=%d strategy=%d out[0]=%u out[last]=%u\n", w, h, r, bdim, strategy, (unsigned)p0, (unsigned)pn);

  cudaFree(in); cudaFree(out);
  free(hin);
  return 0;
}
