#pragma once

#include <cstdio>

#ifdef __ANDROID__
#include <android/log.h>
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, "myservice", __VA_ARGS__)
#else
#include <cstdio>
#define LOGI(...)            \
    do {                     \
        printf(__VA_ARGS__); \
        printf("\n");        \
        fflush(stdout);      \
    } while (0)
#endif