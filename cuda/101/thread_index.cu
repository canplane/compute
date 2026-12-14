#include <cstdio>
#include <cuda_runtime.h>

__global__ void inspect() {
    int tid = blockIdx.x * blockDim.x + threadIdx.x;

    printf("grid=%d block_size=%d block=%d thread=%d global=%d\n",
        gridDim.x,
        blockDim.x,
        blockIdx.x,
        threadIdx.x,
        tid);
}

int main() {
    inspect<<<3, 8>>>();

    cudaError_t err = cudaGetLastError();

    if (err == cudaSuccess)
        err = cudaDeviceSynchronize();

    if (err != cudaSuccess) {
        fprintf(stderr, "%s\n", cudaGetErrorString(err));
        return 1;
    }

    return 0;
}