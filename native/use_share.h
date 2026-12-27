#pragma once
// CONVERT TO's % sliders (Rick 2026-12-27): how much of the picture each character gets. 0.5 = the
// cells it wins by itself, 0 = none, 1 = every cell, a straight line between them: its cells are
// given up / taken in the order of how well it fits them. Two characters that both want a cell:
// the one that asks more, for its fit, has it. Pure; native/textconv.h and native/unicode_conv.h.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <vector>

struct use_share {
    int nc = 0, nm = 0;
    std::vector<int> at;                 // item -> its row in E, -1 = its use is 0.5
    std::vector<float> mu, E, stay, b1, b2;
    std::vector<int> item, b1i, stayI;
    bool on = false;                     // some use was changed (every one at 0 = as if none was)

    // use: a float an item, < 0 = that item is not in play
    use_share(const float *use, int items, int cells) : nc(cells), at(items, -1) {
        bool some = false;
        for (int i = 0; use && i < items; ++i) {
            if (use[i] < 0) continue;
            const float u = std::min(1.0f, use[i]);
            some |= u > 0;
            if (u != 0.5f) { at[i] = nm++; item.push_back(i); mu.push_back(u); }
        }
        on = some && nm > 0;
        if (!on) return;
        E.assign((size_t)nm * nc, 0.0f);
        stay.assign(nc, 3.4e38f); b1 = b2 = stay;
        b1i.assign(nc, -1); stayI = b1i;
    }
    // item i's error in cell ci (0 up; floor: what counts as nothing)
    void add(int ci, int i, float err, float floor = 1.0f) {
        const float e = std::log(floor + std::max(0.0f, err));
        if (e < b1[ci]) { b2[ci] = b1[ci]; b1[ci] = e; b1i[ci] = i; }
        else if (e < b2[ci]) b2[ci] = e;
        // (a hair of noise: cells that are all alike, a plain sky, are taken bit by bit, not all at once)
        if (at[i] >= 0) E[(size_t)at[i] * nc + ci] = e + 1e-3f * (((uint32_t)ci * 2654435761u + (uint32_t)i * 40503u) * 2246822519u >> 16) / 65536.0f;
        else if (e < stay[ci]) { stay[ci] = e; stayI[ci] = i; }
    }
    // the item each cell gets, -1 = a cell nothing was added for
    std::vector<int> solve() const {
        std::vector<int> r(stayI), cells;
        for (int ci = 0; ci < nc; ++ci) if (b1i[ci] >= 0) cells.push_back(ci);
        const int n = (int)cells.size();
        if (!n) return r;
        std::vector<float> push(nm, 0.0f), lead;
        for (int k = 0; k < nm; ++k) { // the lead it needs to win its share of the cells
            lead.clear();
            int wins = 0;
            for (int ci : cells) {
                const bool w = b1i[ci] == item[k];
                wins += w;
                const float o = w ? b2[ci] : b1[ci];
                lead.push_back(o > 1e30f ? 0.0f : E[(size_t)k * nc + ci] - o);
            }
            std::sort(lead.begin(), lead.end());
            const float u = mu[k];
            const int want = (int)std::lround(u < 0.5f ? wins * 2.0f * u : wins + (n - wins) * (2.0f * u - 1.0f));
            push[k] = want <= 0 ? lead[0] - 1e-5f : lead[std::min(want, n) - 1] + 1e-6f;
        }
        for (int ci : cells) {
            float best = stay[ci];
            for (int k = 0; k < nm; ++k) {
                if (mu[k] <= 0) continue;
                const float e = E[(size_t)k * nc + ci] - push[k];
                if (e < best) { best = e; r[ci] = item[k]; }
            }
        }
        return r;
    }
};
