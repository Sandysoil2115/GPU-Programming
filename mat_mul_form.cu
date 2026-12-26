#include<stdio.h>
#include<cuda_runtime.h>
#include<stdlib.h>

__global__ void init(int** A, int** B,int **C,int N /*size of matrix*/)
{	int tid = blockDim.x*blockIdx.x + threadIdx.x;
	A[blockIdx.x][threadIdx.x] = tid%N;
	B[threadIdx.x][blockIdx.x] = tid%N;
	C[blockIdx.x][threadIdx.x] = 0;
}

__global__ void multiply(int** A,int**B, int** C)
{
	for(int k = 0;k<blockDim.x;k++)
	{
		C[blockIdx.x][threadIdx.x] += A[blockIdx.x][k] * B[k][threadIdx.x];
	}

}

int main()
{
	
	cudaError_t err;
	int **dev_C;
	int **dev_A;
	int **dev_B;

	int *rows_A[1024];
	int *rows_B[1024];
	int *rows_C[1024];

	if(cudaMalloc((void**)&dev_A,sizeof(int*)*1024) != cudaSuccess)printf("error allocating A\n");
	if(cudaMalloc((void**)&dev_B,sizeof(int*)*1024) != cudaSuccess)printf("error allocating A\n");
	if(cudaMalloc((void**)&dev_C,sizeof(int*)*1024) != cudaSuccess)printf("error allocating A\n");

	for(int i=0;i<1024;i++)
	{
		cudaMalloc((void**)&rows_A[i],sizeof(int)*1024);
		cudaMalloc((void**)&rows_B[i],sizeof(int)*1024);
		cudaMalloc((void**)&rows_C[i],sizeof(int)*1024);
	}
	cudaMemcpy(dev_A, rows_A, 1024*sizeof(int*),cudaMemcpyHostToDevice);
	cudaMemcpy(dev_B, rows_B, 1024*sizeof(int*),cudaMemcpyHostToDevice);
	cudaMemcpy(dev_C, rows_C, 1024*sizeof(int*),cudaMemcpyHostToDevice);

	init<<<1024,1024>>>(dev_A,dev_B,dev_C,1024);
	cudaDeviceSynchronize();

	err = cudaGetLastError();
	if(err!=cudaSuccess){
		printf("Init error launch %s\n",cudaGetErrorString(err));
		return 1;
	}

	cudaEvent_t start,stop;
	cudaEventCreate(&start);
	cudaEventCreate(&stop);
	cudaEventRecord(start);
	multiply<<<1024,1024>>>(dev_A,dev_B,dev_C);
	
	cudaEventRecord(stop);
	cudaEventSynchronize(stop);
	float millisecond = 0.0f;
	cudaEventElapsedTime(&millisecond,start,stop);
	cudaEventDestroy(start);
	cudaEventDestroy(stop);

	printf("Total time elapsed %0.3f\n",millisecond);
	err = cudaGetLastError();
	if(err!=cudaSuccess){
		printf("Multiply error launch %s\n",cudaGetErrorString(err));
		return 1;
	}

	int c = 0;
	cudaMemcpy(&c,&rows_C[0][1],sizeof(int),cudaMemcpyDeviceToHost);

	err = cudaGetLastError();
	if(err!=cudaSuccess)printf("failed return");
	printf("the 0th element is %d\n",c);
	for(int i =1023;i>-1;i--)
	{
		cudaFree(rows_A[i]);
		cudaFree(rows_B[i]);
		cudaFree(rows_C[i]);
	}
	cudaFree(dev_A);
	cudaFree(dev_B);
	cudaFree(dev_C);
	return 0;
}
