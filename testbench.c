// testbench.c 
// runs on the ARM side of the DE1-SoC
// loads a digit image + pre-trained weights, saves them into FPGA sram,
// waits for the hardware to finish.

// needs these files in the same folder:
//   test.bmp           28x28 grayscale BMP image of digit that need to classify
//   conv1_weight.csv   3x9 floats (3 conv filters, 9 weights each)
//   fc1_weights.csv    10x507 floats (Fully Connected layer)


#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/types.h>
#include <sys/ipc.h>
#include <sys/shm.h>
#include <sys/mman.h>
#include <sys/time.h>
#include <math.h>
#include <time.h>

// pack 1 stops the compiler inserting padding bytes into the bmp header structs
#pragma pack(push, 1)
typedef struct {
    unsigned short type;       
    unsigned int   size;
    unsigned short reserved1;
    unsigned short reserved2;
    unsigned int   offset;     // pixel data starts here
} BITMAPFILEHEADER;

typedef struct {
    unsigned int   size;
    int            width;
    int            height;
    unsigned short planes;
    unsigned short bitCount;
    unsigned int   compression;
    unsigned int   sizeImage;
    int            xPelsPerMeter;
    int            yPelsPerMeter;
    unsigned int   clrUsed;
    unsigned int   clrImportant;
} BITMAPINFOHEADER;
#pragma pack(pop)

#define IMAGE_SIZE   28
#define POOLED_SIZE  13
#define FILTER_SIZE  3
#define NUM_CLASSES  10
#define NUM_FILTERS  3

// Q1.13 fixed point - multiply a float by 2^13 to get the integer value
typedef signed short fix;
#define float2fix(a) ((fix)((a) * 8192.0))
#define fix2float(a) ((float)(a) / 8192.0)

// physical addresses of the three fpga on-chip sram banks
// from the platform designer address map 
#define FPGA_ONCHIP_BASE   0xC8000000
#define FPGA_ONCHIP_BASE_0 0xC9000000
#define FPGA_ONCHIP_BASE_1 0xCa000000
#define FPGA_ONCHIP_SPAN   0x00080000

#define HW_REGS_BASE  0xff200000  
#define HW_REGS_SPAN  0x00005000

#define LOAD_SIGN_OFFET  0x10   // fpga sets this to 1 when conv & pool is done
#define FC_SIGN_OFFSET   0x30   // set this to 1 to tell fpga to start FC

void *h2p_lw_virtual_base;

volatile unsigned short *sram_ptr   = NULL;   // bank 0
volatile unsigned short *sram_ptr_0 = NULL;   // bank 1 (for image goes)
volatile unsigned short *sram_ptr_1 = NULL;   // bank 2 (for conv weights)
void *sram_virtual_base, *sram_virtual_base_0, *sram_virtual_base_1;

volatile unsigned int *load_sign = NULL;
volatile unsigned int *fc_sign   = NULL;

int fd;


// scale pixels from 0-255 to float in [-1, 1]
void normalize_image(unsigned char *input, float *output, int rows, int cols,
                     float mean, float std_dev)
{
    int i, j;
    for (i = 0; i < rows; i++) {
        for (j = 0; j < cols; j++) {
            int idx = i * cols + j;
            output[idx] = (input[idx] / 255.0f - mean) / std_dev;
        }
    }
    printf("image normalized\n");
}


// reads nrow x ncol comma-separated floats from filename into weights[]
// returns 0 on completion
int read_csv(const char *filename, float *weights, int nrow, int ncol)
{
    FILE *fp = fopen(filename, "r");
    if (!fp) {
        printf("can't open %s\n", filename);
        return 1;
    }

    int i, j;
    for (i = 0; i < nrow; i++) {
        for (j = 0; j < ncol; j++) {
            if (fscanf(fp, "%f,", &weights[i * ncol + j]) != 1) {
                printf("read failed at [%d][%d] in %s\n", i, j, filename);
                fclose(fp);
                return 1;
            }
        }
    }

    fclose(fp);
    return 0;
}


// opens a grayscale bmp, flips rows, normalizes
void loadBMP(const char *filename, float *image_converted, int nrow, int ncol)
{
    FILE *file = fopen(filename, "rb");
    if (!file) {
        printf("can't open %s\n", filename);
        return;
    }

    BITMAPFILEHEADER bmpFileHeader;
    BITMAPINFOHEADER bmpInfoHeader;

    fread(&bmpFileHeader, sizeof(BITMAPFILEHEADER), 1, file);
    fread(&bmpInfoHeader, sizeof(BITMAPINFOHEADER), 1, file);

    if (bmpFileHeader.type != 0x4D42) {
        printf("not a bmp file\n");
        fclose(file);
        return;
    }

    int width  = bmpInfoHeader.width;
    int height = bmpInfoHeader.height;

    unsigned char *image      = malloc(width * height);
    unsigned char *image_flip = malloc(width * height);

    fseek(file, bmpFileHeader.offset, SEEK_SET);
    fread(image, 1, width * height, file);

    // bmp rows are stored bottom to top, flip to get normal top to bottom order
    int i, j, k;
    for (i = height - 1, k = 0; i >= 0; i--, k++) {
        for (j = 0; j < width; j++) {
            image_flip[k * width + j] = image[i * width + j];
            printf("%5d", image[i * width + j]);
        }
        printf("\n");
    }
    printf("--------------------------------------------------\n");

    normalize_image(image_flip, image_converted, nrow, ncol, 0.5f, 0.5f);

    free(image);
    free(image_flip);
    fclose(file);
}


int main(void)
{
    float input_image[IMAGE_SIZE * IMAGE_SIZE];
    float weights_conv_fp[NUM_FILTERS * FILTER_SIZE * FILTER_SIZE];   // 27 
    float weights_fc_fp[NUM_CLASSES * (NUM_FILTERS * POOLED_SIZE * POOLED_SIZE)]; // 5070

    fix input_image_fpga[28 * 28];
    fix weights_conv_fpga[27];
    fix weights_fc_fpga[507 * 10];

    loadBMP("./test.bmp", input_image, 28, 28);
    read_csv("./fc1_weights.csv",  weights_fc_fp,   10, 507);
    read_csv("./conv1_weight.csv", weights_conv_fp,  3,   9);

    // map fpga memory regions into cpu address space via /dev/mem
    fd = open("/dev/mem", O_RDWR | O_SYNC);
    if (fd == -1) {
        printf("couldn't open /dev/mem\n");
        return 1;
    }

    h2p_lw_virtual_base = mmap(NULL, HW_REGS_SPAN, PROT_READ | PROT_WRITE,
                               MAP_SHARED, fd, HW_REGS_BASE);
    if (h2p_lw_virtual_base == MAP_FAILED) {
        printf("mmap failed for HW_REGS\n");
        close(fd);
        return 1;
    }

    sram_virtual_base   = mmap(NULL, FPGA_ONCHIP_SPAN, PROT_READ | PROT_WRITE,
                               MAP_SHARED, fd, FPGA_ONCHIP_BASE);
    sram_virtual_base_0 = mmap(NULL, FPGA_ONCHIP_SPAN, PROT_READ | PROT_WRITE,
                               MAP_SHARED, fd, FPGA_ONCHIP_BASE_0);
    sram_virtual_base_1 = mmap(NULL, FPGA_ONCHIP_SPAN, PROT_READ | PROT_WRITE,
                               MAP_SHARED, fd, FPGA_ONCHIP_BASE_1);

    if (sram_virtual_base == MAP_FAILED) {
        printf("mmap failed for SRAM\n");
        close(fd);
        return 1;
    }

    sram_ptr   = (unsigned short *)(sram_virtual_base);
    sram_ptr_0 = (unsigned short *)(sram_virtual_base_0);
    sram_ptr_1 = (unsigned short *)(sram_virtual_base_1);

    load_sign = (unsigned int *)(h2p_lw_virtual_base + LOAD_SIGN_OFFET);
    fc_sign   = (unsigned int *)(h2p_lw_virtual_base + FC_SIGN_OFFSET);

    *fc_sign = 0;   // to check FC does not fire early

    // convert to Q1.13 fixed-point before sending to fpga
    int i;
    for (i = 0; i < 28 * 28; i++)
        input_image_fpga[i] = float2fix(input_image[i]);
    for (i = 0; i < 507 * 10; i++)
        weights_fc_fpga[i] = float2fix(weights_fc_fp[i]);
    for (i = 0; i < 27; i++)
        weights_conv_fpga[i] = float2fix(weights_conv_fp[i]);

    printf("conversion done\n");

    // send image and conv kernel weights to fpga sram
    for (i = 0; i < 28 * 28; i++)
        *(sram_ptr_0 + i) = input_image_fpga[i];
    for (i = 0; i < 27; i++)
        *(sram_ptr_1 + i) = weights_conv_fpga[i];

    printf("image + conv weights loaded\n");
    printf("press KEY[1] on the board to start\n");

    // wait for fpga to signal that conv & pool are done, then dump FC weights
    // the 5070 FC weights are split across two sram banks
    int exit_count = 0;
    while (exit_count != 2535) {
        if (*load_sign == 1) {
            for (i = 0; i < 2535; i++) {
                *(sram_ptr   + i) = weights_fc_fpga[i + 2535];   // digits 5-9
                *(sram_ptr_1 + i) = weights_fc_fpga[i];          // digits 0-4
                exit_count++;
                if (exit_count == 2535)
                    *fc_sign = 1;   // all weights loaded, tell fpga to go
            }
        }
    }

    printf("FC weights sent, result will show on HEX3\n");
    return 0;
}
