// OGG Vorbis to samples (DRAW, MIT). QB64-PE decodes an OGG into a chain of pieces and its _MEMSOUND
// gives none of it (DEV/UPSTREAM.md, sound-ogg); this asks the decoder QB64-PE links in anyway
// (extras/stb/stb_vorbis, public domain) for the whole file. TOOLS/ANIM-SOUND.BM: ANIM_SND_ogg_load&.
#ifndef GJ_OGG_PCM_H
#define GJ_OGG_PCM_H
#include <stdint.h>
#include <stdlib.h>

extern "C" int stb_vorbis_decode_memory(const unsigned char *mem, int len, int *channels, int *sample_rate, short **output);

static short *gj_ogg_pcm = NULL;
static int gj_ogg_n = 0, gj_ogg_ch = 0, gj_ogg_sr = 0;

static void gj_ogg_close() { free(gj_ogg_pcm); gj_ogg_pcm = NULL; gj_ogg_n = 0; }

// Decodes the file in memory; how long it is at rate samples a second, 0 when it is no such file.
static int32_t gj_ogg_open(uintptr_t mem, int32_t len, int32_t rate) {
    gj_ogg_close();
    if (!mem || len < 32 || rate < 1) return 0;
    gj_ogg_n = stb_vorbis_decode_memory((const unsigned char *)mem, len, &gj_ogg_ch, &gj_ogg_sr, &gj_ogg_pcm);
    if (gj_ogg_n < 2 || gj_ogg_ch < 1 || gj_ogg_sr < 1) { gj_ogg_close(); return 0; }
    int64_t n = (int64_t)(gj_ogg_n - 1) * rate / gj_ogg_sr + 1;
    return n > 0x7fffffff ? 0 : (int32_t)n;
}

// n stereo 32-bit float frames at rate into dst (between two samples: a straight line).
static void gj_ogg_read(uintptr_t dst, int32_t n, int32_t rate) {
    if (!gj_ogg_pcm || !dst) return;
    float *d = (float *)dst; int c = gj_ogg_ch, r = c > 1 ? 1 : 0;
    for (int64_t j = 0; j < n; j++) {
        double at = (double)j * gj_ogg_sr / rate; int64_t i = (int64_t)at; float f = (float)(at - i);
        if (i > gj_ogg_n - 1) i = gj_ogg_n - 1;
        int64_t k = i + 1 < gj_ogg_n ? i + 1 : i; const short *a = gj_ogg_pcm + i * c, *b = gj_ogg_pcm + k * c;
        d[j * 2] = (a[0] + (b[0] - a[0]) * f) / 32768.f; d[j * 2 + 1] = (a[r] + (b[r] - a[r]) * f) / 32768.f;
    }
}
#endif
