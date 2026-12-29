// native/video_os.h - an .mp4 (H.264) by the encoder Windows and macOS have themselves, for who has no
// ffmpeg. Same way in as native/video_out.h: vdo_open_os, then vdo_frame, vdo_finish, vdo_state, vdo_said.
// Linux has none: vdo_has_os() = 0.
//
// [Windows] Media Foundation's sink writer; its DLLs are asked for by name, so DRAW starts where they
// are missing (Windows N). [macOS] AVAssetWriter through the Objective-C runtime: DRAW is compiled as
// plain C++ and needs no new framework on its command line.
// Everything runs in the thread that writes: what goes wrong shows in vdo_state.
//
// (c) 2026 grymmjack - MIT License
#pragma once
#include "video_out.h"

#if defined(_WIN32)
#include <initguid.h>
#include <mfapi.h>
#include <mfidl.h>
#include <mfreadwrite.h>
namespace vdo {
struct os_sink : sink {
    std::string path; int w, h, fps, rate; bool up = false; IMFSinkWriter *wr = 0; DWORD st = 0, sa = 0; pcm a;
    HMODULE plat = 0, rw = 0, ole = 0;
    os_sink(const char *p, int W, int H, int F, int R, const char *wav) : path(p), w(W), h(H), fps(F), rate(R) { a.load(wav); }
    template <class T> static T fn(HMODULE m, const char *n) { return m ? (T)(void *)GetProcAddress(m, n) : 0; }
    static bool say(const char *what, HRESULT r) { FILE *f = file(logName, "wb"); if (f) { fprintf(f, "%s (0x%08lx)\n", what, (unsigned long)r); fclose(f); } return false; }
    static HRESULT kind(IMFMediaType *t, const GUID &sub, int w, int h, int fps) {
        HRESULT r = t->SetGUID(MF_MT_MAJOR_TYPE, MFMediaType_Video);
        if (SUCCEEDED(r)) r = t->SetGUID(MF_MT_SUBTYPE, sub);
        if (SUCCEEDED(r)) r = t->SetUINT32(MF_MT_INTERLACE_MODE, MFVideoInterlace_Progressive);
        if (SUCCEEDED(r)) r = t->SetUINT64(MF_MT_FRAME_SIZE, (UINT64)w << 32 | (UINT32)h);
        if (SUCCEEDED(r)) r = t->SetUINT64(MF_MT_FRAME_RATE, (UINT64)fps << 32 | 1);
        if (SUCCEEDED(r)) r = t->SetUINT64(MF_MT_PIXEL_ASPECT_RATIO, (UINT64)1 << 32 | 1);
        if (SUCCEEDED(r)) r = t->SetUINT32(MF_MT_VIDEO_PRIMARIES, MFVideoPrimaries_BT709);
        if (SUCCEEDED(r)) r = t->SetUINT32(MF_MT_TRANSFER_FUNCTION, MFVideoTransFunc_709);
        return r;
    }
    HRESULT sound(IMFMediaType *t, const GUID &sub, UINT32 bytes) {
        HRESULT r = t->SetGUID(MF_MT_MAJOR_TYPE, MFMediaType_Audio);
        if (SUCCEEDED(r)) r = t->SetGUID(MF_MT_SUBTYPE, sub);
        if (SUCCEEDED(r)) r = t->SetUINT32(MF_MT_AUDIO_BITS_PER_SAMPLE, 16);
        if (SUCCEEDED(r)) r = t->SetUINT32(MF_MT_AUDIO_SAMPLES_PER_SECOND, a.rate);
        if (SUCCEEDED(r)) r = t->SetUINT32(MF_MT_AUDIO_NUM_CHANNELS, 2);
        if (SUCCEEDED(r)) r = t->SetUINT32(MF_MT_AUDIO_AVG_BYTES_PER_SECOND, bytes);
        return r;
    }
    bool start() {
        plat = LoadLibraryW(L"mfplat.dll"); rw = LoadLibraryW(L"mfreadwrite.dll"); ole = LoadLibraryW(L"ole32.dll");
        auto co = fn<HRESULT(WINAPI *)(void *, DWORD)>(ole, "CoInitializeEx"); auto su = fn<HRESULT(WINAPI *)(ULONG, DWORD)>(plat, "MFStartup");
        auto mk = fn<HRESULT(WINAPI *)(IMFMediaType **)>(plat, "MFCreateMediaType");
        auto sw = fn<HRESULT(WINAPI *)(LPCWSTR, IMFByteStream *, IMFAttributes *, IMFSinkWriter **)>(rw, "MFCreateSinkWriterFromURL");
        if (!co || !su || !mk || !sw) return say("Windows' video encoder is not installed (Media Feature Pack)", 0);
        co(0, 0); HRESULT r = su(MF_VERSION, 1); if (FAILED(r)) return say("Media Foundation did not start", r);
        up = true; DeleteFileW(wide(path).c_str());
        r = sw(wide(path).c_str(), 0, 0, &wr); if (FAILED(r)) return say("the file cannot be written", r);
        IMFMediaType *o = 0, *i = 0; r = mk(&o);
        if (SUCCEEDED(r)) r = kind(o, MFVideoFormat_H264, w, h, fps);
        if (SUCCEEDED(r)) r = o->SetUINT32(MF_MT_AVG_BITRATE, rate);
        if (SUCCEEDED(r)) r = o->SetUINT32(MF_MT_YUV_MATRIX, MFVideoTransferMatrix_BT709); // (as every player reads HD)
        if (SUCCEEDED(r)) r = o->SetUINT32(MF_MT_VIDEO_NOMINAL_RANGE, MFNominalRange_16_235);
        if (SUCCEEDED(r)) r = wr->AddStream(o, &st);
        if (SUCCEEDED(r)) r = mk(&i);
        if (SUCCEEDED(r)) r = kind(i, MFVideoFormat_NV12, w, h, fps);
        if (SUCCEEDED(r)) r = i->SetUINT32(MF_MT_DEFAULT_STRIDE, w);
        if (SUCCEEDED(r)) r = i->SetUINT32(MF_MT_YUV_MATRIX, MFVideoTransferMatrix_BT709);
        if (SUCCEEDED(r)) r = i->SetUINT32(MF_MT_VIDEO_NOMINAL_RANGE, MFNominalRange_16_235);
        if (SUCCEEDED(r)) r = wr->SetInputMediaType(st, i, 0);
        if (o) o->Release();
        if (i) i->Release();
        o = i = 0;
        if (a.rate) { // (AAC, 160 kbit / s)
            if (SUCCEEDED(r)) r = mk(&o);
            if (SUCCEEDED(r)) r = sound(o, MFAudioFormat_AAC, 20000);
            if (SUCCEEDED(r)) r = wr->AddStream(o, &sa);
            if (SUCCEEDED(r)) r = mk(&i);
            if (SUCCEEDED(r)) r = sound(i, MFAudioFormat_PCM, a.rate * 4);
            if (SUCCEEDED(r)) r = i->SetUINT32(MF_MT_AUDIO_BLOCK_ALIGNMENT, 4);
            if (SUCCEEDED(r)) r = wr->SetInputMediaType(sa, i, 0);
            if (o) o->Release();
            if (i) i->Release();
            if (FAILED(r)) return say("Windows' encoder does not take this sound", r);
        }
        if (SUCCEEDED(r)) r = wr->BeginWriting();
        return SUCCEEDED(r) || say("Windows' encoder does not take this size", r);
    }
    // BT.709 by hand: Windows' own converter says 709 and takes 601 (seen on Windows 11), every color a little off.
    void nv12(uint8_t *d, const uint8_t *px) {
        for (int y = 0; y < h; y++) { const uint8_t *p = px + (size_t)y * w * 4; uint8_t *q = d + (size_t)y * w;
            for (int x = 0; x < w; x++, p += 4) q[x] = (uint8_t)((11966 * p[2] + 40254 * p[1] + 4064 * p[0] + (16 << 16) + 32768) >> 16); }
        uint8_t *q = d + (size_t)w * h;
        for (int y = 0; y < h; y += 2) for (int x = 0; x < w; x += 2) { const uint8_t *p = px + ((size_t)y * w + x) * 4, *u = p + (size_t)w * 4;
            int b = p[0] + p[4] + u[0] + u[4], g = p[1] + p[5] + u[1] + u[5], r = p[2] + p[6] + u[2] + u[6];
            *q++ = (uint8_t)((-6596 * r - 22189 * g + 28785 * b + (512 << 16) + 131072) >> 18);
            *q++ = (uint8_t)((28785 * r - 26145 * g - 2640 * b + (512 << 16) + 131072) >> 18); }
    }
    // n bytes, filled by FILL, to a stream: from t on, d long (100 ns)
    template <class F> HRESULT give(DWORD to, DWORD z, LONGLONG t, LONGLONG d, F fill) {
        auto mb = fn<HRESULT(WINAPI *)(DWORD, IMFMediaBuffer **)>(plat, "MFCreateMemoryBuffer"); auto ms = fn<HRESULT(WINAPI *)(IMFSample **)>(plat, "MFCreateSample");
        IMFMediaBuffer *b = 0; IMFSample *s = 0; BYTE *p = 0; HRESULT r = mb && ms ? mb(z, &b) : E_FAIL;
        if (SUCCEEDED(r)) r = b->Lock(&p, 0, 0);
        if (SUCCEEDED(r)) { fill(p); b->Unlock(); r = b->SetCurrentLength(z); }
        if (SUCCEEDED(r)) r = ms(&s);
        if (SUCCEEDED(r)) r = s->AddBuffer(b);
        if (SUCCEEDED(r)) r = s->SetSampleTime(t);
        if (SUCCEEDED(r)) r = s->SetSampleDuration(d);
        if (SUCCEEDED(r)) r = wr->WriteSample(to, s);
        if (s) s->Release();
        if (b) b->Release();
        return r;
    }
    bool put(const uint8_t *px, int, int, int64_t n) override {
        if (!n && !start()) return false;
        LONGLONG t = n * 10000000 / fps; HRESULT r = give(st, (DWORD)w * h * 3 / 2, t, (n + 1) * 10000000 / fps - t, [&](BYTE *d) { nv12(d, px); });
        if (FAILED(r)) return say("a picture could not be written", r);
        if (size_t k = a.rate ? a.left((double)(n + 1) / fps) : 0) {
            r = give(sa, (DWORD)k * 4, (LONGLONG)a.at * 10000000 / a.rate, (LONGLONG)k * 10000000 / a.rate, [&](BYTE *d) { memcpy(d, &a.d[a.at * 2], k * 4); }); a.at += k;
            if (FAILED(r)) return say("the sound could not be written", r);
        }
        return true;
    }
    bool done(bool keep) {
        HRESULT r = E_FAIL; if (wr) { if (keep) r = wr->Finalize(); wr->Release(); wr = 0; }
        if (up) if (auto f = fn<HRESULT(WINAPI *)()>(plat, "MFShutdown")) f();
        up = false; return SUCCEEDED(r);
    }
    bool end() override { return done(true); }
    void stop() override { done(false); }
};
} // namespace vdo
inline int32_t vdo_has_os() { return 1; }

#elif defined(__APPLE__)
#include <dlfcn.h>
#include <objc/message.h>
#include <objc/runtime.h>
namespace vdo {
struct os_sink : sink {
    struct when { int64_t v; int32_t scale; uint32_t flags; int64_t epoch; }; // CMTime
    std::string path; int w, h, fps, rate; id wr = 0, in = 0, ad = 0, ai = 0; void *av = 0, *cv = 0, *cm = 0, *af = 0; pcm a; bool wrong = false, heard = false; double len = 0;
    os_sink(const char *p, int W, int H, int F, int R, const char *wav) : path(p), w(W), h(H), fps(F), rate(R) { a.load(wav); }
    static bool say(const std::string &t) { FILE *f = file(logName, "wb"); if (f) { fprintf(f, "%s\n", t.c_str()); fclose(f); } return false; }
    static SEL sel(const char *n) { return sel_registerName(n); }
    static id cls(const char *n) { return (id)objc_getClass(n); }
    template <class R = id, class... A> static R send(id o, const char *n, A... a) { return ((R(*)(id, SEL, A...))objc_msgSend)(o, sel(n), a...); }
    static id str(const char *t) { return send(cls("NSString"), "stringWithUTF8String:", t); }
    static id num(int v) { return send(cls("NSNumber"), "numberWithInt:", v); }
    static id name(void *lib, const char *n) { id *p = (id *)dlsym(lib, n); return p ? *p : 0; }
    static void set(id d, id k, id v) { if (k && v) send<void>(d, "setObject:forKey:", v, k); }
    std::string why() { id e = send(wr, "error"); id t = e ? send(e, "localizedDescription") : 0; const char *c = t ? send<const char *>(t, "UTF8String") : 0; return c ? c : "macOS' encoder stopped"; }
    bool start() {
        av = dlopen("/System/Library/Frameworks/AVFoundation.framework/AVFoundation", RTLD_NOW); cv = dlopen("/System/Library/Frameworks/CoreVideo.framework/CoreVideo", RTLD_NOW);
        if (!av || !cv || !cls("AVAssetWriter")) return say("macOS' video encoder is not there");
        remove(path.c_str()); id e = 0, url = send(cls("NSURL"), "fileURLWithPath:", str(path.c_str()));
        wr = send(cls("AVAssetWriter"), "assetWriterWithURL:fileType:error:", url, name(av, "AVFileTypeMPEG4"), &e);
        if (!wr) return say("the file cannot be written");
        send(wr, "retain"); id c = send(cls("NSMutableDictionary"), "dictionary"), s = send(cls("NSMutableDictionary"), "dictionary"), a = send(cls("NSMutableDictionary"), "dictionary");
        set(c, name(av, "AVVideoAverageBitRateKey"), num(rate)); set(c, name(av, "AVVideoMaxKeyFrameIntervalKey"), num(fps * 5));
        set(s, name(av, "AVVideoCodecKey"), str("avc1")); set(s, name(av, "AVVideoWidthKey"), num(w)); set(s, name(av, "AVVideoHeightKey"), num(h)); set(s, name(av, "AVVideoCompressionPropertiesKey"), c);
        id k = send(cls("NSMutableDictionary"), "dictionary"); // (BT.709, as every player reads HD)
        set(k, name(av, "AVVideoColorPrimariesKey"), name(av, "AVVideoColorPrimaries_ITU_R_709_2")); set(k, name(av, "AVVideoTransferFunctionKey"), name(av, "AVVideoTransferFunction_ITU_R_709_2")); set(k, name(av, "AVVideoYCbCrMatrixKey"), name(av, "AVVideoYCbCrMatrix_ITU_R_709_2"));
        set(s, name(av, "AVVideoColorPropertiesKey"), k);
        in = send(cls("AVAssetWriterInput"), "assetWriterInputWithMediaType:outputSettings:", name(av, "AVMediaTypeVideo"), s); if (!in) return say("macOS' encoder does not take this size");
        send(in, "retain"); send<void>(in, "setExpectsMediaDataInRealTime:", (BOOL)0);
        set(a, name(cv, "kCVPixelBufferPixelFormatTypeKey"), num(0x42475241)); // 'BGRA'
        ad = send(cls("AVAssetWriterInputPixelBufferAdaptor"), "assetWriterInputPixelBufferAdaptorWithAssetWriterInput:sourcePixelBufferAttributes:", in, a); send(ad, "retain");
        send<void>(wr, "addInput:", in); if (this->a.rate && !sound()) return false;
        if (!send<BOOL>(wr, "startWriting")) return say(why());
        send<void>(wr, "startSessionAtSourceTime:", when{0, fps, 1, 0}); return true;
    }
    // ----- the sound: AAC, 160 kbit / s -----
    struct lpcm { double rate; uint32_t id, flags, perPacket, frames, perFrame, ch, bits, zero; }; // AudioStreamBasicDescription
    template <class F> F cmf(const char *n) { return (F)dlsym(cm, n); }
    static void drop(void *o) { static auto f = (void (*)(void *))dlsym(RTLD_DEFAULT, "CFRelease"); if (o && f) f(o); }
    bool sound() {
        cm = dlopen("/System/Library/Frameworks/CoreMedia.framework/CoreMedia", RTLD_NOW);
        auto mk = cm ? cmf<int (*)(void *, const lpcm *, size_t, const void *, size_t, const void *, void *, void **)>("CMAudioFormatDescriptionCreate") : 0; lpcm f = {(double)a.rate, 0x6c70636d, 12, 4, 1, 4, 2, 16, 0};
        if (!mk || mk(0, &f, 0, 0, 0, 0, 0, &af)) return say("macOS' encoder does not take this sound");
        id s = send(cls("NSMutableDictionary"), "dictionary");
        set(s, str("AVFormatIDKey"), num(0x61616320)); set(s, str("AVSampleRateKey"), num(a.rate)); set(s, str("AVNumberOfChannelsKey"), num(2)); set(s, str("AVEncoderBitRateKey"), num(160000));
        ai = send(cls("AVAssetWriterInput"), "assetWriterInputWithMediaType:outputSettings:", name(av, "AVMediaTypeAudio"), s); if (!ai) return say("macOS' encoder does not take this sound");
        send(ai, "retain"); send<void>(ai, "setExpectsMediaDataInRealTime:", (BOOL)0); send<void>(wr, "addInput:", ai); return true;
    }
    void over() { if (ai && !heard) send<void>(ai, "markAsFinished"); heard = true; }
    // the sound up to that moment, as far as it is taken now. true = some was given
    bool hear(double sec) {
        size_t k = ai && !wrong ? std::min<size_t>(a.left(sec), 8192) : 0; if (!k || !send<BOOL>(ai, "isReadyForMoreMediaData")) return false;
        auto mk = cmf<int (*)(void *, void *, size_t, void *, void *, size_t, size_t, uint32_t, void **)>("CMBlockBufferCreateWithMemoryBlock"); auto fi = cmf<int (*)(const void *, void *, size_t, size_t)>("CMBlockBufferReplaceDataBytes");
        auto sm = cmf<int (*)(void *, void *, void *, long, when, const void *, void **)>("CMAudioSampleBufferCreateReadyWithPacketDescriptions"); void *b = 0, *s = 0;
        wrong = !mk || !fi || !sm || mk(0, 0, k * 4, 0, 0, 0, k * 4, 1, &b) || fi(&a.d[a.at * 2], b, 0, k * 4) || sm(0, b, af, (long)k, when{(int64_t)a.at, a.rate, 1, 0}, 0, &s) || !send<BOOL>(ai, "appendSampleBuffer:", (id)s);
        drop(s); drop(b); a.at += k; if (a.at >= a.d.size() / 2) over(); return !wrong; // (a sound shorter than the video: else the pictures wait for more of it for ever)
    }
    bool put(const uint8_t *px, int, int, int64_t n) override {
        id pool = send(send(cls("NSAutoreleasePool"), "alloc"), "init"); bool r = (n || start()) && add(px, n); len = (double)(n + 1) / fps; send<void>(pool, "drain"); return r;
    }
    bool add(const uint8_t *px, int64_t n) {
        while (hear((double)(n + 1) / fps + .5)) {}
        if (wrong) return say(why());
        while (!send<BOOL>(in, "isReadyForMoreMediaData")) { if (hear((double)(n + 1) / fps + 2)) continue; // (it waits for the sound to keep up)
            if (O->quit || send<long>(wr, "status") != 1) return say(why()); std::this_thread::sleep_for(std::chrono::milliseconds(1)); }
        auto mk = (int (*)(void *, size_t, size_t, uint32_t, void *, void **))dlsym(cv, "CVPixelBufferCreate"); auto lk = (int (*)(void *, uint64_t))dlsym(cv, "CVPixelBufferLockBaseAddress"), un = (int (*)(void *, uint64_t))dlsym(cv, "CVPixelBufferUnlockBaseAddress");
        auto at = (uint8_t * (*)(void *)) dlsym(cv, "CVPixelBufferGetBaseAddress"); auto row = (size_t(*)(void *))dlsym(cv, "CVPixelBufferGetBytesPerRow"); auto rel = (void (*)(void *))dlsym(cv, "CVPixelBufferRelease"); void *b = 0;
        if (!mk || !lk || !un || !at || !row || !rel || mk(0, w, h, 0x42475241, 0, &b)) return say("no memory for a picture");
        lk(b, 0); uint8_t *d = at(b); size_t st = row(b); for (int y = 0; y < h; y++) memcpy(d + y * st, px + (size_t)y * w * 4, (size_t)w * 4); un(b, 0);
        BOOL k = send<BOOL>(ad, "appendPixelBuffer:withPresentationTime:", (id)b, when{n, fps, 1, 0}); rel(b); return k || say(why());
    }
    bool done(bool keep) {
        id pool = send(send(cls("NSAutoreleasePool"), "alloc"), "init"); bool r = false;
        if (wr && in && send<long>(wr, "status") == 1) { if (keep) { send<void>(in, "markAsFinished"); for (int i = 0; i < 5000 && !wrong && ai && a.left(len) && send<long>(wr, "status") == 1; i++) if (!hear(len)) std::this_thread::sleep_for(std::chrono::milliseconds(1));
            over();
            r = send<BOOL>(wr, "finishWriting") && send<long>(wr, "status") == 2; if (!r) say(why()); } else send<void>(wr, "cancelWriting"); }
        drop(af); af = 0; for (id *o : {&ad, &in, &ai, &wr}) { if (*o) send<void>(*o, "release"); *o = 0; }
        send<void>(pool, "drain"); return r;
    }
    bool end() override { return done(true); }
    void stop() override { done(false); }
};
} // namespace vdo
inline int32_t vdo_has_os() { return 1; }

#else
inline int32_t vdo_has_os() { return 0; }
#endif

// path: the .mp4; w x h even; rate = bits a second; wav = vdo_wav's file for under it, "" = none. 1 = it runs.
inline int32_t vdo_open_os(const char *path, const char *logfile, int32_t w, int32_t h, int32_t fps, int32_t rate, const char *wav) {
    using namespace vdo;
    vdo_cancel(); logName = logfile;
#if defined(_WIN32) || defined(__APPLE__)
    return begin(new os_sink(path, w, h, fps, rate, wav), w, h);
#else
    (void)path; (void)w; (void)h; (void)fps; (void)rate; (void)wav; return 0;
#endif
}
