#include <stdio.h>
#include <math.h>
#include <complex.h>
#include <stdlib.h>
#include <string.h> 
#include <gmp.h>
#include <flint/flint.h>
#include <flint/fmpz.h>
#include <flint/fmpz_factor.h>
#include <flint/gr.h>
#include <flint/profiler.h>
#include <flint/acb_modular.h>
#include <flint/acb.h>
#include <flint/arb.h>
int main()
{
acb_t T;
acb_init(T);
acb_set_d_d(T, 0.25, 1.0);
acb_ptr Es;
signed long We = 1;
signed long prec = 53;
Es = _acb_vec_init(1);
acb_modular_eisenstein(Es, T, We, prec);

double d_real = arf_get_d(arb_midref(acb_realref(Es)), ARF_RND_NEAR);
double d_imag = arf_get_d(arb_midref(acb_imagref(Es)), ARF_RND_NEAR);
// 2. Now you can use printf
printf("%f\n", d_imag);
acb_printn(Es, 7, ARB_STR_NO_RADIUS);  
acb_clear(T);
_acb_vec_clear(Es, 1);
flint_cleanup_master();
    return 0;
}


//     fmpz_t divSum;
//     fmpz_t N;
//     unsigned long K = 0UL;

//     fmpz_init(divSum);
//     fmpz_init(N);
//     fmpz_set_ui(N, 12);


// fmpz_divisor_sigma(divSum, K, N); 
// fmpz_print(divSum);

// fmpz_clear(divSum);
// fmpz_clear(N);
 // Prints G_4, G_6, etc.

// #define BUFFER 100
// int *fst = NULL;
// static int cnt = 0;

// void factoring(){
// 	FILE *output;
// 	char buffer[BUFFER];
// 	printf("\nSTART\n");
// 	output = popen("powershell.exe -Command \"($output = wsl factor 990)\"", "r");
// 	printf("\nSTOP\n");
// 	if (output == NULL){
// 		fputs("POPEN: Failed to execute command. \n",stderr);
// 	}
// 	else {
// 		int count = 1;
// 		while(fgets(buffer, BUFFER-1,output) != NULL){
// 			char *buffer1= strchr(buffer, ':');
// 			char *buffer11= buffer1 + 1;
// 			char d[] =" ";
// 			char *token = strtok(buffer11, d);
// 			if (fst == NULL) {
// 			fst = malloc(sizeof(int));
// 				}
// 			while (token!=NULL){
// 				if(cnt> 0){
// 					realloc(fst,cnt*sizeof(int));
// 				}
// 				fst[cnt] = atoi(token);
				
// 				cnt++;
// 				token = strtok(NULL,d);
// 			}
// 			pclose(output);
// 			printf("\nOUT\n");
// 			count++;
// 		}
// 	}
// }



// int main() {


// 	factoring();
// 	int factors[cnt];
// 	memcpy(factors,fst,cnt*sizeof(int));
// 	free(fst);
// 	fst=NULL;
// 	int i = 0;
// 	for(i =0;i<cnt-1;i++){
// 		printf("%d",factors[i]);
// 	}

// 	return 0;
// }