// membw: memory bandwidth, STREAM-style kernels (copy, scale, add, triad) with OpenMP.
// usage: membw [elements_per_array=200000000] [repetitions=10]
// Prints one line per kernel: "<kernel> <best GB/s>". Thread count from OMP_NUM_THREADS.
#include <omp.h>
#include <stdio.h>
#include <stdlib.h>

static double now(void) { return omp_get_wtime(); }

int main(int argc, char **argv) {
    size_t n = argc > 1 ? strtoull(argv[1], 0, 10) : 200000000ULL;
    int reps = argc > 2 ? atoi(argv[2]) : 10;
    double *a, *b, *c;
    if (posix_memalign((void **)&a, 4096, n * sizeof(double)) || posix_memalign((void **)&b, 4096, n * sizeof(double)) ||
        posix_memalign((void **)&c, 4096, n * sizeof(double))) {
        fprintf(stderr, "out of memory\n");
        return 1;
    }
#pragma omp parallel for schedule(static)
    for (size_t i = 0; i < n; i++) { a[i] = 1.0; b[i] = 2.0; c[i] = 0.0; }  // first touch per thread

    const char *names[4] = {"copy", "scale", "add", "triad"};
    const double bytes[4] = {2.0 * 8 * n, 2.0 * 8 * n, 3.0 * 8 * n, 3.0 * 8 * n};
    double best[4] = {1e30, 1e30, 1e30, 1e30};
    const double s = 3.0;
    for (int r = 0; r < reps; r++) {
        double t;
        t = now();
#pragma omp parallel for schedule(static)
        for (size_t i = 0; i < n; i++) c[i] = a[i];
        t = now() - t; if (t < best[0]) best[0] = t;
        t = now();
#pragma omp parallel for schedule(static)
        for (size_t i = 0; i < n; i++) b[i] = s * c[i];
        t = now() - t; if (t < best[1]) best[1] = t;
        t = now();
#pragma omp parallel for schedule(static)
        for (size_t i = 0; i < n; i++) c[i] = a[i] + b[i];
        t = now() - t; if (t < best[2]) best[2] = t;
        t = now();
#pragma omp parallel for schedule(static)
        for (size_t i = 0; i < n; i++) a[i] = b[i] + s * c[i];
        t = now() - t; if (t < best[3]) best[3] = t;
    }
    double check = 0;
    for (size_t i = 0; i < n; i += n / 7 + 1) check += a[i];
    fprintf(stderr, "threads=%d n=%zu check=%g\n", omp_get_max_threads(), n, check);
    for (int k = 0; k < 4; k++) printf("%s %.1f\n", names[k], bytes[k] / best[k] / 1e9);
    return 0;
}
