#include <cstdio>
#include <cuda_runtime.h>

__global__ void hello() {
    printf("Hello from GPU, thread %d\n", threadIdx.x);
}

int main() {
    hello<<<1, 8>>>();
    return cudaDeviceSynchronize() == cudaSuccess ? 0 : 1;
}