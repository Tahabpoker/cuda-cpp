#include<cuda_runtime.h>
#include<iostream>
#include<vector>
#include<chrono>
#include<cstdlib>
#include <opencv2/opencv.hpp>

constexpr int WIDTH = 1024;
constexpr int HEIGHT = 1024;
constexpr int CHANNELS = 3;

__global__ void rgbToGray(const unsigned char* input, unsigned char* output, int totalPixels)
{
    int idx = threadIdx.x + blockIdx.x * blockDim.x;
    if (idx < totalPixels)
    {
        int i = idx * 3;
        unsigned char b = input[i];
        unsigned char g = input[i + 1];
        unsigned char r = input[i + 2];
        
        output[idx] = static_cast<unsigned char>(
            0.299f * r + 0.587f * g + 0.114f * b
        );
    }
}

int main()
{
    cv::Mat img = cv::imread("input-output/input.jpg");

    if(img.empty())
    {
        std::cerr << "failed to load image\n";
        return -1;
    }
    int width = img.cols;
    int height  = img.rows;
    int totalPixels = width * height;
    
    cv::Mat gray(height, width, CV_8UC1);
    
    unsigned char *d_input, *d_output;

    cudaMalloc(&d_input, width * height * 3);
    cudaMalloc(&d_output, totalPixels);

    cudaMemcpy(d_input, img.data, width * height * 3, cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocks = (totalPixels + threadsPerBlock -1) / threadsPerBlock;

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);

    rgbToGray<<<blocks, threadsPerBlock>>>(d_input, d_output, totalPixels);
    
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    float gpuTime;
    cudaEventElapsedTime(&gpuTime,start, stop);

    cudaMemcpy(gray.data, d_output, totalPixels, cudaMemcpyDeviceToHost);
    
    cv::imwrite("input-output/output.jpg", gray);

    std::cout << "GPU time: " << gpuTime << "ms\n";

    cudaFree(d_input);
    cudaFree(d_output);

    return 0;
}