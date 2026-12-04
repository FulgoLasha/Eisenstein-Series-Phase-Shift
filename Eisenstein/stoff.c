#include <stdio.h>
#include <sys/mman.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdlib.h>
int main()
    {
    int res = 10;
    int length = res * sizeof(float);
    int* plength = &length;
    int fd = open("data.bin", O_RDWR);
    float arr[10] = {15,13.22,13,151,231 ,3215,2.33,32.0,113,321.21} ;
    float *shared = mmap(
        /* addr= */ NULL,
        /* length= */ (length)+4 ,
        /* prot= */ PROT_WRITE,
        /* flags= */ MAP_SHARED,
        /* fd= */ fd,
        /* offset= */ 0);
if (shared == MAP_FAILED) {
        perror("mmap");
        return 1;
    }
    int i;
    for(i  = 0; i<10; i++){
        shared[i] = arr[i];
    }
    printf("Paused waiting for further notice:");
    scanf("%*c");
    munmap(shared, length);

    return 0;
    }
