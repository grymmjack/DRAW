# Mind maps of DRAW (`.xmind`)

Two Node scripts write `.xmind` files into `PLANS/diagrams/`:

```bash
cd DEV
npm install                                       # once: the xmind package
node generate-draw-mindmap.js [output-dir]        # DRAW-feature-mindmap.xmind
node generate-youtube-playlist-mindmap.js
```

**Both are old.** The feature map describes DRAW 0.31: its tree has never been brought up to
today's program. Edit the `featureTree` array before you show it to anyone.

The map has an overview sheet and a sheet for each branch of the tree, linked both ways. A node:

```javascript
{ title: 'Parent', children: [ { title: 'Child' } ] }
```

The theme is set in `applyTheme`: `robust`, `snowbrush` or `business`.

## Notes on the SDK

The npm package is `xmind` ([xmind-sdk-js](https://github.com/xmindltd/xmind-sdk-js)). With more
than one sheet:

- **Use `createSheets()`**, not `createSheet()`: that one overwrites the workbook on each call.
- **Themes:** `wb.theme()` doesn't work with `createSheets()`. Use
  `sheet.changeTheme(new Theme({themeName}).data)`.
- **Links between sheets** go to a **topic** id (`sheet.getRootTopic().getId()`), not a sheet id:
  `xmind:#<topicId>`.
- **Ids:** after `topic.add({title})`, `topic.cid()` is the id of the node just added.
- **The model below:** `sheet.findComponentById(id)` is the `xmind-model` topic, with
  `addHref()`, `addLabel()`, `addMarker()`, `changeCustomWidth()` ...

An `.xmind` file is a ZIP: `content.json` in it holds the sheets.
