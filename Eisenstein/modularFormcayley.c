#include <stdio.h>
#include <pthread.h>
#include <unistd.h>
#include <math.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <fcntl.h>
#include <flint/flint.h>
#include <flint/fmpz.h>
#include <flint/fmpz_factor.h>
#include <flint/gr.h>
#include <flint/profiler.h>
#include <flint/acb_modular.h>
#include <flint/acb.h>
#include <flint/arb.h>
#include <gmp.h>
#include <complex.h>
#define NUM_THREADS 15

void passInfo(int Eres,float Edim1,float Edim2){
	FILE *f = fopen("result.txt", "w");
    
    if (f != NULL) {
        // 2. Format and write the number
        // %f means float, \n means new line
        fprintf(f, "%d\n%d\n%d\n", Eres,(int)Edim1,(int)Edim2);
        
        // 3. Close the file
        fclose(f);
    }
}

int sharedFileFunc(double complex * marray, int arraySz )
    {
    int arraySize = arraySz;
    int length = arraySize * sizeof(double complex);
    int fd = open("zsharedYeah.bin", O_RDWR);
    double complex* arr = marray;
    double complex *shared = mmap(
        /* addr= */ NULL,
        /* length= */ length ,
        /* prot= */ PROT_WRITE,
        /* flags= */ MAP_SHARED,
        /* fd= */ fd,
        /* offset= */ 0);
if (shared == MAP_FAILED) {
        perror("mmap");
        return 1;
    }
    int i;
    for(i  = 0; i<arraySize; i++){
        shared[i] = arr[i];
    }
    
    printf("Paused at SAVE POINT, on stand by:");
    scanf("%*c");
    munmap(shared, length);

    return 0;
    }



/*STRUCT that STORES DELIMination of working-space to threads*/
struct thrDelim {int apos1;int apos2;int bpos1;int bpos2;int Rres;float* dim1;float* dim2;double complex* MArray;};
/*FUNCTION PARTITIONs resolution for each thread, later passed to delim struct*/
void partitionGen(float inrvl, int thrN,int res,int* partition){
    partition[0] = 0;///partition[(2*thrN)]
    partition[(2*thrN)-1] = res;
    int i;
    for(i=1;i<=(thrN-1);i++){
        if(floor(inrvl*i)==inrvl*i){
            partition[(2*i)-1] = (int) (inrvl) * i ;
            partition[(2*i)] = (int)( (inrvl) * i)  ;
        }
        else{
            partition[(2*i)-1] = (int) floor((inrvl) * i) ;
            partition[(2*i)] = (int) ceil( (inrvl) * i)  ;

        }
		

    }
	for(i=0;i<(2*thrN);i++){
		// printf("%d ",partition[i]  );
	}
}
/*FUNCTION DELIM STORE in array of structs*/
void dlimToThr(int res,struct thrDelim* thrds,int thrN,float* ddim1,float* ddim2,double complex* dMArray){///struct thrDelim {int apos1;int apos2;int bpos1;int bpos2;};
	int partition[(2*thrN)];
	partitionGen((float) res/thrN,thrN,res,partition);///(float inrvl, int thrN,int res,int* partition)
    int i;
    int j;
for(j=0;j<thrN;j++){
for(i=0;i<thrN;i++){/// FOR STRUCT:{int apos1;int apos2;int bpos1;int bpos2;float* dim1,float* dim2,float* Array}
	thrds[(j*thrN+i)].apos1 = partition[2*i];
	thrds[(j*thrN+i)].apos2 = partition[(2*i)+1];
	thrds[(j*thrN+i)].bpos1 = partition[2*j];
	thrds[(j*thrN+i)].bpos2 = partition[(2*j)+1];
	thrds[(j*thrN+i)].Rres = res ;
	thrds[(j*thrN+i)].dim1 = ddim1 ;
	thrds[(j*thrN+i)].dim2 = ddim2;
	thrds[(j*thrN+i)].MArray = dMArray;
}
}
	// for(i=0;i<(thrN*thrN);i++){
		// printf("\n%d  %d  %d  %d  ",    thrds[i].apos1 ,thrds[i].apos2 ,thrds[i].bpos1, thrds[i].bpos2 );
	// }

}
/*FUNCTION divides outline of domain by resolution*/
void makeDimArr(int res,float dimL, float* dimAr){
    int i;
    float ivlDim =(float) 2*dimL/res;
    for(i=0; i <=res;i++){
        dimAr[i]=-(dimL - (i*ivlDim));
   
    }
}
void makeDimArr2(int res,float dimL, float* dimAr){
    int i;
    float ivlDim =(float) 2*dimL/res;
    for(i=0; i <=res;i++){
		dimAr[i]=(0.01+ (i*ivlDim));
    }
}
/*DESIRED FUNCTION consists of sum of squares*/
double complex desFunc(float A, float B,acb_t T, acb_ptr Es,signed long We,signed long prec){
	double complex W = A + B*I;
	double complex Zcay = I*(1+W)/(1-W);
	acb_set_d_d(T, creal(Zcay), cimag(Zcay));
	acb_modular_eisenstein(Es, T, We, prec);
	double 	re  = arf_get_d(arb_midref(acb_realref(Es+1)), ARF_RND_NEAR);
	double  im  = arf_get_d(arb_midref(acb_imagref(Es+1)), ARF_RND_NEAR);
	double complex z = re+im*I;
    return z;
}


void* ThreadsFunc(void * arg){


	acb_t T;
	acb_init(T);
	acb_ptr Es;
	signed long We =2;
	signed long prec = 108;
	Es = _acb_vec_init(2);

	struct thrDelim *data = (struct thrDelim *)arg;
	int a1 = data->apos1;
	int a2 = data->apos2;
	int b1 = data->bpos1;
	int b2 = data->bpos2;
	int res = (data->Rres)+1;
	float* dim1 = data->dim1;
	float* dim2 = data->dim2;
	double complex* MArray = data->MArray;
	int i = a1;
	int j = b1;
	// int gap = a2-a1;
	while(j<=b2){
		i = a1;
		while(i<= a2){
			MArray[(i+(j*(res)))]=desFunc(dim1[i],dim2[j],T,Es,We,prec);
			if(i == 0 && j ==res){
			
			}
			// printf("(%f) ",MArray[(i+(j*res))]);
			// printf("((%f)(%f)) ",dim1[i],dim2[j]);
			i++;
		}
		// printf("\n");
	j++;
	}
	acb_clear(T);
	_acb_vec_clear(Es, 2);
	// printf("A Thread Finished\n");
	return NULL;
}


/*MAIN / THREAD 1*/
int main()
{///prominent data declarations START
	int res = 5000;///resolution

	int thrN =4;///each dimension divided by 4, thus domain divided in 16=4^2, each delegated to a thread
	float dim1p = 1;///length of first dimension
	float dim2p = 1;///length of second dimension
	passInfo(res,dim1p,dim2p);
	float dim1Arr[res+1];///sample of dim1
	float dim2Arr[res+1];///sample of dim2
	struct thrDelim thrds[thrN*thrN];///array, holds delim data for each thread
///filling arrays
	makeDimArr(res,dim1p,dim1Arr);///(int res,int dimL, float* dimAr)
	makeDimArr(res,dim2p,dim2Arr);
	// makeDimArr2(res,dim2p,dim2Arr);
	
	
///main array and malloc setup
	double complex* valArr = malloc((res+1)*(res+1)*sizeof(double complex));///MALLOC for main array
///malloc end
	dlimToThr(res,thrds,thrN,dim1Arr,dim2Arr,valArr); ///(struct thrDelim* thrds,int thrN,int* partition)  FOR STRUCT:{int apos1;int apos2;int bpos1;int bpos2;float* dim1,float* dim2,float* Array}
	///threads setup
	pthread_t threads[NUM_THREADS];
	for (int i = 0; i < NUM_THREADS; i++) {
    pthread_create(&threads[i], NULL, ThreadsFunc, (void*)&thrds[i]);
}
	ThreadsFunc((void*)&thrds[NUM_THREADS]);
	
	for (int i = 0; i <NUM_THREADS; i++) {
		pthread_join(threads[i], NULL);
}
///SAVE TO SHARED MEMORY
	sharedFileFunc(valArr, (res+1)*(res+1) );
	flint_cleanup_master();
///ENDSAVE TO SHARED MEMORY
	///give SIGNAL to FREE MEMORY
	printf("Paused waiting for further notice:");
	
	scanf("%*c");
	free(valArr);///FREE of malloc main array
	valArr=NULL;///RESET pointer of malloc main array

    return 0;
}

