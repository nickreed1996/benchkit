// memlat: load-to-use latency by random pointer chase, one cache line per step.
// usage: memlat [max_MiB=1024]
// Prints "<size_KiB> <ns per load>" for sizes 16 KiB .. max. The buffer asks for transparent huge pages so that
// the DRAM figure is mostly memory latency, not page walks.
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <time.h>

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

static uint64_t rng = 88172645463325252ULL;
static uint64_t xorshift(void) { rng ^= rng << 13; rng ^= rng >> 7; rng ^= rng << 17; return rng; }

int main(int argc, char **argv) {
    size_t max_bytes = (size_t)(argc > 1 ? atol(argv[1]) : 1024) << 20;
    const size_t line = 64;
    char *buf = mmap(0, max_bytes, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (buf == MAP_FAILED) { perror("mmap"); return 1; }
    madvise(buf, max_bytes, MADV_HUGEPAGE);
    size_t *order = malloc(sizeof(size_t) * (max_bytes / line));
    for (size_t size = 16 << 10; size <= max_bytes; size *= 2) {
        size_t n = size / line;
        for (size_t i = 0; i < n; i++) order[i] = i;
        for (size_t i = n - 1; i > 0; i--) { size_t j = xorshift() % (i + 1); size_t t = order[i]; order[i] = order[j]; order[j] = t; }
        for (size_t i = 0; i < n; i++) *(char **)(buf + order[i] * line) = buf + order[(i + 1) % n] * line;
        char **p = (char **)(buf + order[0] * line);
        size_t steps = 20000000;
        for (size_t i = 0; i < n; i++) p = (char **)*p;  // warm
        double t = now();
        for (size_t i = 0; i < steps; i++) p = (char **)*p;
        t = now() - t;
        printf("%zu %.2f\n", size >> 10, t / steps * 1e9);
        fflush(stdout);
        if (p == 0) return 2;  // keep the chase alive
    }
    return 0;
}
