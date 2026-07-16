#include <sys/ipc.h>
#include <sys/shm.h>
#include <string.h>
#include <stdint.h>
#include <stdlib.h>
#include "SharedMemory.h"

typedef uint8_t  u8;
typedef uint16_t u16;
typedef uint32_t u32;
#define MAP_SIZE_POW2       16      // 2^16 = 65536
#define MAP_SIZE            (1 << MAP_SIZE_POW2) // 975715

u8* trace_bits;                   // The shared memory region for recording the current execution path
u8 virgin_bits[MAP_SIZE];           // The hashmap for recording all uncovered code locations
u8 mc_bits[MAP_SIZE];               // The hashmap for recording the code coverage for the first execution in metamorphic testing

static const u8 count_class[256] = {
    [0]           = 0,
    [1]           = 1,
    [2]           = 2,
    [3]           = 4,
    [4 ... 7]     = 8,
    [8 ... 15]    = 16,
    [16 ... 31]   = 32,
    [32 ... 127]  = 64,
    [128 ... 255] = 128
};

/* Bucketing the hit counts, as implemented in AFL*/
void classify_counts(u8* mem) {
    u32 i = MAP_SIZE;
    while (i--) {
        *mem = count_class[*mem];
        mem++;
    }
}

/* Check if the current execution path brings anything new to the table.
   Update virgin bits to reflect the finds. Returns 1 if the only change is
   the hit-count for a particular tuple; 2 if there are new tuples seen. 
   Updates the map, so subsequent calls will always return 0. */
int has_new_bits() {
    u32* current = (u32*)trace_bits;
    u32* virgin  = (u32*)virgin_bits;
    u32 i = (MAP_SIZE >> 2);
    int ret = 0;
    while (i--) {
        if (*current && *current & *virgin) {
            if (ret < 2) {
                u8* cur = (u8*)current;
                u8* vir = (u8*)virgin;
                /* Looks like we have not found any new bytes yet; see if any non-zero
                bytes in current[] are pristine in virgin[]. */
                if ((cur[0] && vir[0] == 0xff) || (cur[1] && vir[1] == 0xff) ||
                    (cur[2] && vir[2] == 0xff) || (cur[3] && vir[3] == 0xff)) ret = 2;
                    else ret = 1;
            }
            *virgin &= ~*current;
        }
        current++;
        virgin++;
    }
    return ret;
}

int init_shm() {
    memset(virgin_bits, 255, MAP_SIZE);
    char *id_str = getenv("__AFL_SHM_ID");
    if (id_str) {
        u32 shm_id = atoi(id_str);
        trace_bits = (u8*)shmat(shm_id, NULL, 0);
        if (trace_bits < (void*)0) {
            perror("shmget");
            return 1;
        }
    } else {
        perror("Cannot find the ENV variable __AFL_SHM_ID");
        return 1;
    }
}

void metaCov() {
    for (int i = 0; i < MAP_SIZE; i++) {
        if ((trace_bits[i] && !mc_bits[i]) || (!trace_bits[i] && mc_bits[i])) {
            trace_bits[i] = 1;
        } else {
            trace_bits[i] = 0;
        }
    }
}

/* Debug */
void showMemory(void* addr) {
    for (int i = 0; i < MAP_SIZE; i++) {
        printf("%u ", *((char*)addr + i));
    }
    printf("\n");
}

/* Debug */
int countMemory(void* addr) {
    int count = 0;
    for (int i = 0; i < MAP_SIZE; i++) {
        count += *((char*)addr + i);
    }
    return count;
}

JNIEXPORT jint JNICALL Java_sqlancer_SharedMemory_cov_1init(JNIEnv *, jclass) {
    return init_shm();
}

JNIEXPORT jint JNICALL Java_sqlancer_SharedMemory_cov_1clean(JNIEnv *, jclass) {
    memset(trace_bits, 0, MAP_SIZE);
}

JNIEXPORT jint JNICALL Java_sqlancer_SharedMemory_cov_1examine(JNIEnv *, jclass) {
    classify_counts((u8*)trace_bits);
    return has_new_bits();
}

JNIEXPORT jint JNICALL Java_sqlancer_SharedMemory_meta_1cov_1store(JNIEnv *, jclass) {
    memcpy(mc_bits, trace_bits, MAP_SIZE);
}

JNIEXPORT jint JNICALL Java_sqlancer_SharedMemory_meta_1cov_1examine(JNIEnv *, jclass) {
    metaCov();
    return has_new_bits();
}

/* Debug */
int main() {
    init_shm();
    memcpy(mc_bits, trace_bits, MAP_SIZE);
    printf("Before: %d\n", countMemory(trace_bits));
    memset(trace_bits, 0, MAP_SIZE);
    metaCov();
    printf("After: %d\n", countMemory(trace_bits));
    printf("Result: %d\n", has_new_bits());
    shmdt(trace_bits);
    return 0;
}