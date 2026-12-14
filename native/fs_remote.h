#ifndef GJ_FS_REMOTE_H
#define GJ_FS_REMOTE_H
// -----------------------------------------------------------------------------
// gj_fs_remote(path) - 1 when the file lives on a network file system (NFS,
// SMB / CIFS, sshfs and other FUSE mounts, AFS, 9P, Ceph...), 0 when local or
// unknown. Code layers embed such a source in the .draw when Settings > CODE
// (or the file's '$DRAW:EMBED NETWORK) asks (TOOLS/CODE-LAYER-RUN.BM).
// Pass the path NUL-terminated (p$ + CHR$(0)).
// -----------------------------------------------------------------------------
#ifdef _WIN32
#include <windows.h>
#include <string.h>
extern "C" int gj_fs_remote(const char *p) {
    if (!p || !p[0]) return 0;
    if ((p[0] == '\\' || p[0] == '/') && (p[1] == '\\' || p[1] == '/')) return 1; // \\server\share
    if (p[1] != ':') return 0;
    char root[4] = { p[0], ':', '\\', 0 };
    return GetDriveTypeA(root) == DRIVE_REMOTE ? 1 : 0;
}
#elif defined(__APPLE__)
#include <sys/param.h>
#include <sys/mount.h>
extern "C" int gj_fs_remote(const char *p) {
    struct statfs st;
    if (!p || statfs(p, &st) != 0) return 0;
    return (st.f_flags & MNT_LOCAL) ? 0 : 1;
}
#else
#include <sys/vfs.h>
extern "C" int gj_fs_remote(const char *p) {
    struct statfs st;
    if (!p || statfs(p, &st) != 0) return 0;
    switch ((unsigned long)st.f_type) {
        case 0x6969UL:     // NFS
        case 0x517BUL:     // SMB
        case 0xFF534D42UL: // CIFS
        case 0xFE534D42UL: // SMB2
        case 0x65735546UL: // FUSE (sshfs, rclone, gvfs...)
        case 0x5346414FUL: // AFS
        case 0x01021997UL: // 9P (WSL's Windows drives, VM shares)
        case 0x00C36400UL: // Ceph
        case 0x73757245UL: // Coda
        case 0x564CUL:     // NCP
            return 1;
    }
    return 0;
}
#endif
#endif
