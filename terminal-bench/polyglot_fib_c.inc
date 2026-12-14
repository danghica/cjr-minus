#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    if (argc != 2 || argv[1][0] < '0' || argv[1][0] > '9') return 1;
    char *end;
    errno = 0;
    unsigned long long n = strtoull(argv[1], &end, 10);
    if (errno || *end || n > SIZE_MAX - 2) return 1;

    size_t width = (size_t)n + 2;
    unsigned char *a = (unsigned char *)calloc(width, 1);
    unsigned char *b = (unsigned char *)calloc(width, 1);
    unsigned char *next = (unsigned char *)calloc(width, 1);
    if (!a || !b || !next) { free(a); free(b); free(next); return 1; }
    a[0] = FIRST_FIB;
    b[0] = 1;
    for (size_t i = 0; i < n; ++i) {
        unsigned carry = 0;
        for (size_t j = 0; j < width; ++j) {
            unsigned sum = a[j] + b[j] + carry;
            next[j] = sum % 10;
            carry = sum / 10;
        }
        unsigned char *old = a;
        a = b;
        b = next;
        next = old;
    }
    while (width > 1 && a[width - 1] == 0) --width;
    while (width) putchar('0' + a[--width]);
    putchar('\n');
    free(a);
    free(b);
    free(next);
    return 0;
}
