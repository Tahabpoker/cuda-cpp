#include<cuda_runtime.h>
#include<stdio.h>
#define N 10000
// #define LOG(x) printf("%x", x);
#include<time.h>

__global__ void gpuIncVecByConst(float* vec, float b)
{
    int idx = threadIdx.x +blockIdx.x * blockDim.x;
    // printf("Gpu: block %d thread %d idx %d\n", blockIdx.x, threadIdx.x, idx);
    if(idx < N)
    {
        vec[idx] += b;
    }
} 

__host__ void initVec(float *vec)
{
    srand(time(NULL));
    for(int i=0; i<N; i++)
    {
        vec[i] = rand() % 100;
    }
}

__host__ void printVec(float *vec)
{
    for(int i=0; i<N; i++)
    {
        printf("vec[%d]=%f\n", i, vec[i]);
    }
}

int main()
{   
    // float *res;
    float *vec;
    int threadsPerBlock = 256;
    int blocks = (N + threadsPerBlock -1) / threadsPerBlock;
    // cudaMallocManaged(&res, N*sizeof(float));
    cudaMallocManaged(&vec, N*sizeof(float));

    printf("Input Vetor\n");
    initVec(vec); 
    // printVec(vec);
    
    gpuIncVecByConst<<<blocks, threadsPerBlock>>>(vec, 6);
    cudaDeviceSynchronize();

    printf("Output Vetor\n");
    // printVec(vec);
    
    // cudaFree(res);
    cudaFree(vec);
    return 0;
}

