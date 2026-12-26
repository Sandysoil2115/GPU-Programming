#include<cuda.h>
#include<stdio.h>

struct node{
	int *dist;
}*head;

__global__ oid check(int *dist){
	printf("check: %d\n", dist[0]);
}

int main()
{
	struct node temp;

}
