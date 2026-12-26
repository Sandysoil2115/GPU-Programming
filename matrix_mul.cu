#include<stdio.h>
#include<cuda_runtime.h>

__global__ void init();

int main()
{
	half* A,B;
	float C,devC;
	//Currently for square matrix we are doing
	int n=0;
	printf("Enter the size of the matrix :");
	scanf("%d",&n);
	cudaMalloc(&A,n*n*sizeof(half));
	cudaMalloc(&B,n*n*sizeof(half));
	cudaMalloc(&devC,n*n*sizeof(float));



	return 0;
}
