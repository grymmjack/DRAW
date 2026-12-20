// [macOS] The cursor on screen now, whichever app set it: "w h hotx hoty hash"
// (x-cursor.py's line without the name). osascript -l JavaScript mac-cursor.js
ObjC.import('AppKit');
function run() {
    const c = $.NSCursor.currentSystemCursor;
    if (c.isNil()) return '';
    const s = c.image.size, p = c.hotSpot;
    const b = ObjC.unwrap(c.image.TIFFRepresentation.base64EncodedStringWithOptions(0));
    let h = 5381;
    for (let i = 0; i < b.length; i++) h = (h * 33 + b.charCodeAt(i)) >>> 0;
    return [s.width, s.height, p.x, p.y, h.toString(16)].join(' ');
}
