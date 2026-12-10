int shootout_sum(int n) {
    int result = 0;
    for (int i = 0; i < n; ++i) result += (i * 3 + 1) & 255;
    return result;
}
