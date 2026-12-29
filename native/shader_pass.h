// native/shader_pass.h - fragment shaders run over pictures (shp_): shader layers and live effects
// (TOOLS/SHADER). Plan: PLANS/SHADER-LAYERS.md.
//
// The program's side makes a job: shp_begin; for each picture shp_chain (its size, its pixels), then its
// passes (shp_pass the source, shp_num / shp_image its uniforms); shp_go. The graphics side runs it in
// SUB _GL (shp_drain): each pass draws the picture before it through its shader off-screen and is read
// back; then shp_state is 2 and shp_out gives the pixels. QB64-PE holds the program still while SUB _GL
// runs, so nothing here needs a lock.
//
// Pixels are DRAW's: BGRA, straight alpha, the top row first. A shader sees OpenGL's way up (y grows up).
// What DRAW gives a shader is declared for it when its source does not: SHP_GIVEN. GLSL 1.20, unless the
// source has a #version. A ShaderToy (mainImage, iTime, iResolution, iChannel0, iMouse) runs as it is.
//
// Anti-aliasing (shp_soft on a pass): the source's main() runs for 4 x 4 places in every pixel, vUv and
// gl_FragCoord a little further each time, and the pixel is their mean, each as much as it covers. A place
// that is not moved reads the same source pixel all 16 times, so what stays put stays as it was. The source
// sees DRAW_AA 1 (0 otherwise). Kind 2: it runs once and softens its edges itself. With PALETTE ONLY it
// runs both ways, and a pixel the soft way changed takes a palette color (native/aa_palette.h).
//
// QB64-PE includes glad's OpenGL before this file. (c) 2026 grymmjack - MIT License
#pragma once
#include <math.h>
#include <stdint.h>
#include <string.h>
#include <map>
#include <regex>
#include <string>
#include <vector>
#include "aa_palette.h"

struct shp_uni { std::string n; int kind; float v[4]; }; // kind: 1 float, 2 int / bool, 3 - 5 vec2 - vec4
struct shp_img { std::string n; int w, h; std::vector<uint32_t> px; };
struct shp_one { std::string src; std::vector<shp_uni> u; std::vector<shp_img> im; float mix; int soft, pal; }; // soft: 0 no, 1 sixteen places, 2 the source does it
struct shp_run { int w, h; std::vector<uint32_t> px; std::vector<shp_one> pass; };
struct shp_prog { GLuint id; std::string err; int line; int used; };

static std::vector<shp_run> shp_q;
static std::map<std::string, shp_prog> shp_programs;
static int shp_state_n = 0, shp_clock = 0, shp_err_line = 0; // state: 0 nothing, 1 waits for SUB _GL, 2 done
static std::string shp_err;

static bool shp_is_word(char c) { return isalnum((unsigned char)c) || c == '_'; }
static bool shp_word(const std::string &s, const char *w) { // is w a word in s (comments and all)?
    size_t n = strlen(w);
    for (size_t p = s.find(w); p != std::string::npos; p = s.find(w, p + 1))
        if ((p == 0 || !shp_is_word(s[p - 1])) && (p + n >= s.size() || !shp_is_word(s[p + n]))) return true;
    return false;
}
// is w declared by the source itself ("uniform vec2 w")?
static bool shp_declared(const std::string &s, const char *w) {
    size_t n = strlen(w);
    for (size_t p = s.find(w); p != std::string::npos; p = s.find(w, p + 1)) {
        if ((p && shp_is_word(s[p - 1])) || (p + n < s.size() && shp_is_word(s[p + n]))) continue;
        size_t a = s.find_last_of(";\n}", p ? p - 1 : 0); a = a == std::string::npos ? 0 : a + 1;
        std::string l = s.substr(a, p - a); size_t c = l.find("//");
        if (l.find("uniform") != std::string::npos && (c == std::string::npos || c > l.find("uniform"))) return true;
    }
    return false;
}

static void shp_reword(std::string &s, const char *w, const char *to) { // the word w becomes to, everywhere
    size_t n = strlen(w), m = strlen(to);
    for (size_t p = s.find(w); p != std::string::npos; p = s.find(w, p))
        if ((p == 0 || !shp_is_word(s[p - 1])) && (p + n >= s.size() || !shp_is_word(s[p + n]))) { s.replace(p, n, to); p += m; } else p += n;
}

static const struct { const char *type, *name; } SHP_GIVEN[] = {
    {"vec2", "uResolution"}, {"float", "uTime"}, {"int", "uFrame"}, {"vec4", "uMouse"}, {"sampler2D", "uLayer"},
    {"sampler2D", "uCanvas"}, {"sampler2D", "uPalette"}, {"int", "uPaletteSize"}};

// The source as it is compiled: the version line first, what DRAW gives, then the source with its own
// line numbers. ver: the version. soft: as in shp_one.
static std::string shp_full(const std::string &src, int &ver, int soft) {
    std::string body = src, head; ver = 120; bool es = false;
    size_t p = body.find("#version");
    if (p != std::string::npos) {
        size_t e = body.find('\n', p); if (e == std::string::npos) e = body.size();
        std::string l = body.substr(p, e - p); ver = atoi(l.c_str() + 8); es = l.find("es") != std::string::npos;
        body.replace(p, e - p, ""); // (its line stays, empty)
        if (es) ver = ver >= 300 ? 330 : 120;
        if (ver < 110) ver = 120;
    }
    head = "#version " + std::to_string(ver) + (ver >= 330 ? " compatibility\n" : "\n");
    if (ver < 130 || es) head += "#define lowp\n#define mediump\n#define highp\n";
    for (auto &g : SHP_GIVEN) if (!shp_declared(src, g.name)) head += std::string("uniform ") + g.type + " " + g.name + ";\n";
    head += std::string(ver < 130 ? "varying" : "in") + " vec2 " + (soft == 1 ? "shpUv;\nvec2 vUv;\n" : "vUv;\n") + "#define DRAW_AA " + (soft ? "1\n" : "0\n");
    if (ver < 130 && src.find("texture(") != std::string::npos) head += "#define texture texture2D\n";
    if (shp_word(src, "mainImage") && src.find("void main(") == std::string::npos) {
        head += "#define iResolution vec3(uResolution, 1.0)\n#define iTime uTime\n#define iGlobalTime uTime\n#define iTimeDelta 0.0166667\n#define iFrame uFrame\n#define iMouse uMouse\n#define iChannel0 uLayer\n#define iChannel1 uCanvas\n#define iChannel2 uPalette\n";
        body += shp_word(src, "iChannel0")
            ? "\nvoid main() { vec4 c = vec4(0.0); mainImage(c, gl_FragCoord.xy); gl_FragColor = vec4(c.rgb, texture2D(uLayer, gl_FragCoord.xy / uResolution).a); }\n"
            : "\nvoid main() { vec4 c = vec4(0.0); mainImage(c, gl_FragCoord.xy); gl_FragColor = vec4(c.rgb, 1.0); }\n";
    }
    head += ver >= 330 ? "#line 1\n" : "#line 0\n"; // (before 3.30 it names the line it is on)
    // a "precision ..." line means nothing here
    for (size_t q = body.find("precision "); q != std::string::npos; q = body.find("precision ", q + 1)) {
        size_t b = body.find_last_of('\n', q); b = b == std::string::npos ? 0 : b + 1;
        if (body.find_first_not_of(" \t", b) != q) continue;
        size_t e = body.find(';', q); if (e != std::string::npos) body.replace(q, e - q + 1, "");
    }
    if (soft == 1) {
        std::string out = "gl_FragColor"; std::smatch m;
        if (!shp_word(body, "gl_FragColor") && std::regex_search(body, m, std::regex("\\bout\\s+vec4\\s+(\\w+)\\s*;"))) out = m[1];
        shp_reword(head, "gl_FragCoord", "shpCoord"); shp_reword(body, "gl_FragCoord", "shpCoord"); shp_reword(body, "main", "shpMain");
        size_t l = head.rfind("#line"); head.insert(l, "#define shpCoord vec4(vUv * uResolution, gl_FragCoord.zw)\n");
        body += "\nvoid main() {\n vec4 shpS = vec4(0.0);\n for (int shpJ = 0; shpJ < 4; shpJ++) for (int shpI = 0; shpI < 4; shpI++) {\n"
            "  vUv = shpUv + (vec2(float(shpI), float(shpJ)) * 0.25 - 0.375) / uResolution; " + out + " = vec4(0.0); shpMain();\n"
            "  vec4 shpC = clamp(" + out + ", 0.0, 1.0); shpS += vec4(shpC.rgb * shpC.a, shpC.a);\n }\n"
            " " + out + " = shpS.a > 0.0 ? vec4(shpS.rgb / shpS.a, shpS.a / 16.0) : vec4(0.0);\n}\n";
    }
    return head + body;
}

// The first line number in a driver's message: "0:12(5): error" (Mesa), "0(12) : error" (NVIDIA),
// "ERROR: 0:12: ..." (AMD, Apple)
static int shp_msg_line(const std::string &m) {
    for (size_t p = 0; p + 2 < m.size(); p++) {
        if (m[p] != '0' || (p && isalnum((unsigned char)m[p - 1])) || (m[p + 1] != ':' && m[p + 1] != '(')) continue;
        if (isdigit((unsigned char)m[p + 2])) return atoi(m.c_str() + p + 2);
    }
    return 0;
}

static GLuint shp_compile(GLenum kind, const std::string &s, std::string &err) {
    GLuint h = glCreateShader(kind); const char *c = s.c_str(); GLint ok = 0;
    glShaderSource(h, 1, &c, NULL); glCompileShader(h); glGetShaderiv(h, GL_COMPILE_STATUS, &ok);
    if (ok) return h;
    char b[2048] = ""; glGetShaderInfoLog(h, sizeof b, NULL, b); err = b; if (err.empty()) err = "it does not compile";
    glDeleteShader(h); return 0;
}

static shp_prog &shp_program(const std::string &src, int soft) {
    const std::string key = std::to_string(soft) + src;
    auto it = shp_programs.find(key);
    if (it != shp_programs.end()) { it->second.used = ++shp_clock; return it->second; }
    if (shp_programs.size() >= 48) { // the one not used longest goes
        auto o = shp_programs.begin(); for (auto i = shp_programs.begin(); i != shp_programs.end(); ++i) if (i->second.used < o->second.used) o = i;
        if (o->second.id) glDeleteProgram(o->second.id);
        shp_programs.erase(o);
    }
    shp_prog p = {0, "", 0, ++shp_clock}; int ver; std::string fs = shp_full(src, ver, soft), v = std::to_string(ver);
    std::string vs = "#version " + v + (ver >= 330 ? " compatibility\n" : "\n") + (ver < 130 ? "varying" : "out") +
        " vec2 " + (soft == 1 ? "shpUv;\nvoid main() { shpUv" : "vUv;\nvoid main() { vUv") + " = gl_Vertex.xy * 0.5 + 0.5; gl_Position = vec4(gl_Vertex.xy, 0.0, 1.0); }\n";
    GLuint f = shp_compile(GL_FRAGMENT_SHADER, fs, p.err), t = f ? shp_compile(GL_VERTEX_SHADER, vs, p.err) : 0;
    if (f && t) {
        GLint ok = 0; p.id = glCreateProgram(); glAttachShader(p.id, t); glAttachShader(p.id, f); glLinkProgram(p.id); glGetProgramiv(p.id, GL_LINK_STATUS, &ok);
        if (!ok) { char b[2048] = ""; glGetProgramInfoLog(p.id, sizeof b, NULL, b); p.err = b[0] ? b : "it does not link"; glDeleteProgram(p.id); p.id = 0; }
    }
    if (f) glDeleteShader(f);
    if (t) glDeleteShader(t);
    if (!p.id) p.line = shp_msg_line(p.err);
    return shp_programs[key] = p;
}

static GLuint shp_texture(const uint32_t *px, int w, int h) { // the rows turned: OpenGL's first row is the bottom one
    std::vector<uint32_t> t; GLuint id; glGenTextures(1, &id); glBindTexture(GL_TEXTURE_2D, id);
    if (px) { t.resize((size_t)w * h); for (int y = 0; y < h; y++) memcpy(&t[(size_t)y * w], px + (size_t)(h - 1 - y) * w, (size_t)w * 4); }
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, w, h, 0, GL_BGRA, GL_UNSIGNED_BYTE, px ? t.data() : NULL);
    return id;
}

// from a to b by m, each as much as it covers, so a clear pixel's color does not count
static uint32_t shp_lerp(uint32_t a, uint32_t b, float m) {
    float aa = (a >> 24) * (1 - m), ba = (b >> 24) * m, al = aa + ba; if (al < 0.5f) return 0;
    uint32_t r = (uint32_t)(al + 0.5f) << 24;
    for (int s = 0; s < 24; s += 8) r |= (uint32_t)((((a >> s) & 255) * aa + ((b >> s) & 255) * ba) / al + 0.5f) << s;
    return r;
}

// Pass p of picture r drawn (soft as in shp_one) and read back into t, the bottom row first
static bool shp_draw(shp_run &r, shp_one &p, int soft, std::vector<uint32_t> &t) {
    int w = r.w, h = r.h; shp_prog &g = shp_program(p.src, soft);
    if (!g.id) { shp_err = g.err; shp_err_line = g.line; return false; }
    GLuint fbo, tex = shp_texture(NULL, w, h); std::vector<GLuint> in;
    glGenFramebuffers(1, &fbo); glBindFramebuffer(GL_FRAMEBUFFER, fbo);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, tex, 0);
    bool ok = glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE;
    if (ok) {
        glUseProgram(g.id); glViewport(0, 0, w, h);
        auto at = [&](const char *n) { return glGetUniformLocation(g.id, n); };
        glUniform2f(at("uResolution"), (float)w, (float)h);
        for (auto &u : p.u) {
            GLint l = at(u.n.c_str()); if (l < 0) continue;
            switch (u.kind) {
                case 1: glUniform1f(l, u.v[0]); break;
                case 2: glUniform1i(l, (int)floorf(u.v[0] + 0.5f)); break;
                case 3: glUniform2f(l, u.v[0], u.v[1]); break;
                case 4: glUniform3f(l, u.v[0], u.v[1], u.v[2]); break;
                default: glUniform4f(l, u.v[0], u.v[1], u.v[2], u.v[3]);
            }
        }
        auto put = [&](const char *n, const uint32_t *px, int iw, int ih) {
            GLint l = at(n); if (l < 0 || iw < 1 || ih < 1 || in.size() > 7) return;
            glActiveTexture(GL_TEXTURE0 + (GLenum)in.size()); in.push_back(shp_texture(px, iw, ih)); glUniform1i(l, (GLint)in.size() - 1);
        };
        put("uLayer", r.px.data(), w, h);
        for (auto &i : p.im) put(i.n.c_str(), i.px.data(), i.w, i.h);
        glDisable(GL_BLEND); glDisable(GL_DEPTH_TEST); glDisable(GL_SCISSOR_TEST); glDisable(GL_CULL_FACE); glDisable(GL_ALPHA_TEST); glDisable(GL_STENCIL_TEST);
        glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE); glPolygonMode(GL_FRONT_AND_BACK, GL_FILL);
        glBegin(GL_TRIANGLES); glVertex2f(-1, -1); glVertex2f(3, -1); glVertex2f(-1, 3); glEnd();
        t.resize((size_t)w * h); glReadPixels(0, 0, w, h, GL_BGRA, GL_UNSIGNED_BYTE, t.data());
        glUseProgram(0);
    } else shp_err = "the graphics card cannot draw off the screen";
    glBindFramebuffer(GL_FRAMEBUFFER, 0); glDeleteFramebuffers(1, &fbo); glDeleteTextures(1, &tex);
    if (!in.empty()) glDeleteTextures((GLsizei)in.size(), in.data());
    glActiveTexture(GL_TEXTURE0);
    return ok;
}

// PALETTE ONLY: v the soft way, o the hard way. A small difference is a smooth color, no edge: it stays.
static uint32_t shp_pal(uint32_t v, uint32_t o) {
    int d = 0; for (int s = 0; s < 32; s += 8) { int e = abs((int)((v >> s) & 255) - (int)((o >> s) & 255)); if (e > d) d = e; }
    if (d <= 6 || ((v >> 24) <= 6 && (o >> 24) <= 6)) return o;
    return aap_fit(v, o);
}

static bool shp_do(shp_run &r) {
    int w = r.w, h = r.h; GLint most = 0; glGetIntegerv(GL_MAX_TEXTURE_SIZE, &most);
    if (w > most || h > most) { shp_err = "the graphics card has no pictures that big"; return false; }
    std::vector<uint32_t> t, hard;
    for (auto &p : r.pass) {
        const bool pal = p.soft && p.pal;
        if (!shp_draw(r, p, p.soft, t) || (pal && !shp_draw(r, p, 0, hard))) return false;
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
            size_t q = (size_t)(h - 1 - y) * w + x; uint32_t v = t[q], &o = r.px[(size_t)y * w + x];
            if (pal) v = shp_pal(v, hard[q]);
            if (p.mix < 1) v = shp_lerp(o, v, p.mix);
            o = (v >> 24) ? v : 0;
        }
    }
    return true;
}

// ---- the graphics side: SUB _GL ----
static void shp_drain() {
    if (shp_state_n != 1) return;
    shp_err.clear(); shp_err_line = 0;
    if (glCreateShader == NULL || glGenFramebuffers == NULL) shp_err = "the graphics driver has no shaders";
    else {
        GLint fb = 0; glGetIntegerv(GL_FRAMEBUFFER_BINDING, &fb);
        glPushAttrib(GL_ALL_ATTRIB_BITS); glPushClientAttrib(GL_CLIENT_ALL_ATTRIB_BITS);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 4); glPixelStorei(GL_PACK_ALIGNMENT, 4); glPixelStorei(GL_UNPACK_ROW_LENGTH, 0); glPixelStorei(GL_PACK_ROW_LENGTH, 0);
        for (auto &r : shp_q) if (!shp_do(r)) break;
        glPopClientAttrib(); glPopAttrib(); glBindFramebuffer(GL_FRAMEBUFFER, (GLuint)fb);
        while (glGetError() != GL_NO_ERROR) {}
    }
    shp_state_n = 2;
}

// ---- the program's side ----
static void shp_begin() { shp_q.clear(); shp_state_n = 0; shp_err.clear(); shp_err_line = 0; }
// a picture: w x h cut out of px (rows of stride pixels) at x, y
static void shp_chain(uintptr_t px, int32_t stride, int32_t x, int32_t y, int32_t w, int32_t h) {
    shp_run r; r.w = w; r.h = h; r.px.resize((size_t)w * h); const uint32_t *p = (const uint32_t *)px;
    for (int i = 0; i < h; i++) memcpy(&r.px[(size_t)i * w], p + (size_t)(y + i) * stride + x, (size_t)w * 4);
    shp_q.push_back(r);
}
static void shp_pass(const char *s, int32_t n, float mix) { if (!shp_q.empty()) shp_q.back().pass.push_back({std::string(s, n), {}, {}, mix, 0, 0}); }
// anti-aliasing of the pass added last: soft as in shp_one, pal: PALETTE ONLY
static void shp_soft(int32_t soft, int32_t pal) { if (!shp_q.empty() && !shp_q.back().pass.empty()) { shp_q.back().pass.back().soft = soft; shp_q.back().pass.back().pal = pal; } }
static void shp_num(const char *n, int32_t nn, int32_t kind, float a, float b, float c, float d) {
    if (!shp_q.empty() && !shp_q.back().pass.empty()) shp_q.back().pass.back().u.push_back({std::string(n, nn), kind, {a, b, c, d}});
}
static void shp_image(const char *n, int32_t nn, uintptr_t px, int32_t stride, int32_t x, int32_t y, int32_t w, int32_t h) {
    if (shp_q.empty() || shp_q.back().pass.empty()) return;
    shp_img i; i.n = std::string(n, nn); i.w = w; i.h = h; i.px.resize((size_t)w * h); const uint32_t *p = (const uint32_t *)px;
    for (int r = 0; r < h; r++) memcpy(&i.px[(size_t)r * w], p + (size_t)(y + r) * stride + x, (size_t)w * 4);
    shp_q.back().pass.back().im.push_back(i);
}
static void shp_colors(const char *n, int32_t nn, const char *c, int32_t count) { // colors as a picture 1 high, 4 bytes each
    shp_image(n, nn, (uintptr_t)c, count, 0, 0, count, 1);
}
static void shp_go() { shp_state_n = 1; }
static int32_t shp_state() { return shp_state_n; }
static void shp_drop() { if (shp_state_n == 1) shp_state_n = 0; }
static const char *shp_error() { return shp_err.c_str(); }
static int32_t shp_error_line() { return shp_err_line; }
// picture i's pixels as they are now, put into px at x, y
static void shp_out(int32_t i, uintptr_t px, int32_t stride, int32_t x, int32_t y) {
    if (i < 0 || i >= (int)shp_q.size()) return;
    shp_run &r = shp_q[i]; uint32_t *p = (uint32_t *)px;
    for (int j = 0; j < r.h; j++) memcpy(p + (size_t)(y + j) * stride + x, &r.px[(size_t)j * r.w], (size_t)r.w * 4);
}
// what is in a picture of n pixels, as a number: to see that it changed
static double shp_hash(uintptr_t px, double n) {
    const uint32_t *p = (const uint32_t *)px; uint64_t h = 1469598103934665603ull; size_t c = (size_t)n;
    for (size_t i = 0; i < c; i++) h = (h ^ p[i]) * 1099511628211ull;
    return (double)(h >> 11);
}
// the picture src put over dst at x, y by m (0 - 1): the lerp a pass ends with
static void shp_mix(uintptr_t dst, int32_t stride, int32_t x, int32_t y, uintptr_t src, int32_t w, int32_t h, float m) {
    uint32_t *d = (uint32_t *)dst; const uint32_t *s = (const uint32_t *)src;
    for (int j = 0; j < h; j++) for (int i = 0; i < w; i++) {
        uint32_t &o = d[(size_t)(y + j) * stride + x + i], v = s[(size_t)j * w + i];
        if (m < 1) v = shp_lerp(o, v, m);
        o = (v >> 24) ? v : 0;
    }
}
