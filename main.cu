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
    cv::Mat img = cv::imread("input.jpg");

    if(img.empty())
    {
        std::cerr << "failed to load image\n";
        return -1;
    }
    int widht = img.cols;
    int height  = img.rows;
    int totalPixels = widht * height;

    
}