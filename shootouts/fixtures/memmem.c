#define _GNU_SOURCE
#include <stdio.h>
#include <string.h>

int main(void) {
    char haystack[65536];
    for (size_t i = 0; i < sizeof(haystack); ++i) haystack[i] = (i & 1) ? 'b' : 'a';
    const char needle[] = "aa";
    void *(*volatile search)(const void *, size_t, const void *, size_t) = memmem;
    unsigned long found = 0;
    for (unsigned long i = 0; i < 100000; ++i)
        found += search(haystack, sizeof(haystack), needle, 2) != NULL;
    printf("%lu\n", found);
    return 0;
}
