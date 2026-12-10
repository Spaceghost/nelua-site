#include <stdio.h>
extern int shootout_sum(int n);
int main(void) {
    printf("%d\n", shootout_sum(1000));
    return 0;
}
