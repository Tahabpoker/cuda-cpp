# CUDA RGB to Grayscale

A GPU-accelerated image processing program that converts a color (RGB) JPEG image to grayscale using a custom CUDA kernel. The conversion runs entirely on the GPU, and kernel execution time is measured precisely using CUDA events.

---

## Environment

| Component | Version |
|---|---|
| OS | Ubuntu (WSL2 or native) |
| CUDA Toolkit | 12.1 (V12.1.105) |
| NVCC build | cuda_12.1.r12.1/compiler.32688072_0 |
| Host compiler | g++-12 |
| OpenCV | 4.x |

---

## Project Structure

```
cuda-grayscale/
├── main.cu
├── input-output/
│   ├── input.jpg       # place your input image here before running
│   └── output.jpg      # grayscale result written here after run
└── README.md
```

---

## Full Setup from Scratch

Follow these steps in order on a fresh Ubuntu or WSL2 Ubuntu system.

### 0. Clone the Repository

```bash
git clone https://github.com/Tahabpoker/cuda-rgb2gray.git
cd cuda-rgb2gray
```

Then continue from step 4 (Install OpenCV) if CUDA and GCC 12 are already set up, or from step 1 if starting on a completely fresh system.

### 1. System Update and Build Tools

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install build-essential -y
```

### 2. Install GCC 12

CUDA 12.1 requires g++-12 as the host compiler.

```bash
sudo apt install gcc-12 g++-12 -y
```

Verify:

```bash
gcc-12 --version
g++-12 --version
```

### 3. Install CUDA Toolkit

Check if CUDA is already installed:

```bash
nvcc --version
```

If not found, install CUDA Toolkit 12.1 from the [NVIDIA CUDA Downloads page](https://developer.nvidia.com/cuda-downloads) for your platform and follow the installer instructions. After installation, verify again:

```bash
which nvcc
nvcc --version
```

Check that your GPU is visible (WSL2 and native Linux):

```bash
nvidia-smi
```

### 4. Install OpenCV 4

```bash
sudo apt install libopencv-dev -y
```

Verify that pkg-config can find it:

```bash
pkg-config --modversion opencv4
pkg-config --cflags --libs opencv4
```

The second command should output something like:

```
-I/usr/include/opencv4 -lopencv_core -lopencv_imgcodecs ...
```

---

## Project Setup

### 5. Create Input Directory

The repo does not include the `input-output` directory. Create it manually:

```bash
mkdir input-output
```

### 6. Add Input Image

```bash
cp /path/to/your/image.jpg input-output/input.jpg
```

### 7. Source File

`main.cu` is already present in the cloned repository. No action needed.

---

## Build

### 8. Compile

```bash
nvcc -ccbin g++-12 -diag-suppress=611,177 main.cu -o gpu `pkg-config --cflags --libs opencv4`
```

Flag breakdown:

| Flag | Purpose |
|---|---|
| `-ccbin g++-12` | Use g++-12 as the host compiler |
| `-diag-suppress=611,177` | Suppress known non-critical NVCC warnings |
| `` `pkg-config --cflags --libs opencv4` `` | Automatically link OpenCV 4 headers and libraries |

---

## Run

### 9. Execute

```bash
./gpu
```

The program will:

1. Load `input-output/input.jpg`
2. Allocate GPU memory and copy the image to the device
3. Launch the `rgbToGray` CUDA kernel
4. Measure kernel execution time using CUDA events
5. Copy the result back to host memory
6. Write the grayscale image to `input-output/output.jpg`
7. Print the GPU kernel execution time in milliseconds

Example output:

```
GPU time: 0.25ms
```

### 10. Verify Output

```bash
ls input-output/
```

Expected:

```
input.jpg  output.jpg
```

---

## How It Works

The CUDA kernel `rgbToGray` assigns one thread per pixel. Each thread reads the B, G, R channel values (OpenCV stores pixels in BGR order) and computes the luminance using the standard ITU-R BT.601 weighted formula:

```
Y = 0.299 * R + 0.587 * G + 0.114 * B
```

This produces a perceptually accurate grayscale value that matches human sensitivity to each color channel.

---

## Debug Reference

If something fails, use these commands to isolate the issue.

| Check | Command |
|---|---|
| CUDA compiler present | `which nvcc` |
| CUDA version | `nvcc --version` |
| OpenCV version | `pkg-config --modversion opencv4` |
| OpenCV link flags | `pkg-config --cflags --libs opencv4` |
| GPU visible to system | `nvidia-smi` |
| g++-12 present | `g++-12 --version` |

---

## Notes

- Input image must exist at `input-output/input.jpg` before running. The program exits with an error if the file is missing or unreadable.
- The kernel execution time printed excludes host-device memory transfers. It reflects only the GPU compute time.
- The output is an 8-bit single-channel JPEG written to `input-output/output.jpg`.
