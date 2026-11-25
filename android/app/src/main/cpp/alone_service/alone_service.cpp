#include "flutter_cpp_bridge/service_helpers.h"

#include "../android_log.hpp"

#include <android/log.h>
#include <cstdio>
#include <thread>
#include <unistd.h>

FCB_EXPORT_STANDALONE_NOOP()

FCB_EXPORT void redirect_to_logcat()
{
    int pipefd[2];
    pipe(pipefd);

    dup2(pipefd[1], STDOUT_FILENO);
    dup2(pipefd[1], STDERR_FILENO);
    close(pipefd[1]);

    std::thread([fd = pipefd[0]] {
        char buffer[1024];
        ssize_t n;

        while ((n = read(fd, buffer, sizeof(buffer) - 1)) > 0) {
            buffer[n] = '\0';
            __android_log_write(ANDROID_LOG_INFO, "native", buffer);
        }

        close(fd);
    }).detach();

    setvbuf(stdout, nullptr, _IOLBF, 0);
    setvbuf(stderr, nullptr, _IONBF, 0);
}