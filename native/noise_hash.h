#ifndef GJ_NOISE_HASH_H
#define GJ_NOISE_HASH_H
// -----------------------------------------------------------------------------
// Noise for the effects (GUI/IMAGE-ADJ): the same x, y, seed always give the same number, and
// neighbours have nothing to do with each other. The old x * A XOR y * B, low 16 bits kept,
// came round again every few rows: bands in ADD NOISE > MONOCHROME, a grid of bricks in every
// texture. DEV/noise/unit.cpp looks for repeats.
//   gj_noise       0..1 at a place         gj_noise_bits  0..1023 at a place
//   gj_noise_value 0..1, smooth between the whole numbers
// -----------------------------------------------------------------------------
#include <stdint.h>
#include <math.h>

static inline uint32_t gj_noise_mix(uint32_t h) {
    h ^= h >> 16; h *= 0x85ebca6bu; h ^= h >> 13; h *= 0xc2b2ae35u; return h ^ (h >> 16);
}
static inline uint32_t gj_noise_u32(int32_t x, int32_t y, int32_t seed) {
    uint32_t h = gj_noise_mix((uint32_t)x * 0x9E3779B1u + 0x7F4A7C15u);
    h = gj_noise_mix(h ^ ((uint32_t)y * 0x85EBCA77u));
    return gj_noise_mix(h ^ ((uint32_t)seed * 0xC2B2AE3Du + 0x165667B1u));
}
static inline float gj_noise(int32_t x, int32_t y, int32_t seed) { return (float)(gj_noise_u32(x, y, seed) >> 8) / 16777215.0f; }
static inline int32_t gj_noise_bits(int32_t x, int32_t y, int32_t seed) { return (int32_t)(gj_noise_u32(x, y, seed) >> 22); }
static inline float gj_noise_value(float fx, float fy, int32_t seed) {
    float gx = floorf(fx), gy = floorf(fy), tx = fx - gx, ty = fy - gy;
    int32_t ix = (int32_t)gx, iy = (int32_t)gy;
    tx = tx * tx * (3.0f - 2.0f * tx); ty = ty * ty * (3.0f - 2.0f * ty);
    float a = gj_noise(ix, iy, seed) * (1.0f - tx) + gj_noise(ix + 1, iy, seed) * tx;
    float b = gj_noise(ix, iy + 1, seed) * (1.0f - tx) + gj_noise(ix + 1, iy + 1, seed) * tx;
    return a * (1.0f - ty) + b * ty;
}
#endif
