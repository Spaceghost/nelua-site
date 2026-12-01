#include "nullable-c.h"
#include <stdio.h>

int main(void)
{
    char with_separator[] = "host:port";
    char without_separator[] = "localhost";

    if (!has_separator(with_separator) || has_separator(without_separator))
        return 1;

    puts("Both C calls passed.");
    return 0;
}
