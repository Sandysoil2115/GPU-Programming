#include<stdio.h>
#include<cuda_runtime.h>
__global__ void kernel()
{
	int var = 0;
	if(threadIdx.x%4 ==0) var+=1;
	__syncthreads();
	int x =0;
	x = __shfl_sync(0xf0,var,4);
	 printf("Before Shuffle ThreadID %d var %d \n",threadIdx.x,var);
	 printf("X;%d ",x);
	if(x!=1) printf("error");
	 printf("After Shuffle ThreadID %d var %d \n",threadIdx.x,var);
}

int main()
{
	printf("Just a test\n");
	kernel<<<1,32>>>();
	cudaDeviceSynchronize();
	return 0;
}
