// How many programs this computer can run at once (at least 1).
#pragma once
#include <cstdint>
#include <thread>

static int32_t gj_cpu_count() {
    const unsigned n = std::thread::hardware_concurrency();
    return n ? (int32_t)n : 1;
}
