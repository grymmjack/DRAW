// inspect.h - what the INSPECTOR counts (GUI/INSPECTOR).
#ifndef DRAW_INSPECT_H
#define DRAW_INSPECT_H
#include <cstdint>
#include <unordered_set>
// How many colours n pixels have (fully clear ones not counted); past most: most + 1.
inline int32_t insp_colors(uintptr_t px, int32_t n, int32_t most) {
    const uint32_t *p = (const uint32_t *)px; std::unordered_set<uint32_t> s; uint32_t was = 0;
    for (int32_t i = 0; i < n; i++) if (p[i] != was && p[i] >> 24) { was = p[i]; s.insert(was); if ((int32_t)s.size() > most) break; }
    return (int32_t)s.size();
}
#endif
