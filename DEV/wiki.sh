#!/usr/bin/env bash
# Sync docs/MANUAL into the GitHub wiki (../DRAW.wiki): rewrite links/images,
# then commit + push the wiki.
#
#   DEV/wiki.sh                    # real sync (git pull, commit, push)
#   DEV/wiki.sh --dry-run DIR      # convert into DIR (a copy of the wiki) - no git at all
set -e

WIKI_DIR="/home/grymmjack/git/DRAW.wiki"
DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then
    DRY_RUN=1
    DRY_DIR="${2:?usage: DEV/wiki.sh --dry-run DIR}"
    mkdir -p "$DRY_DIR"
    # start from the current wiki contents so the result is a true preview
    [ -d "$WIKI_DIR" ] && cp -r "$WIKI_DIR"/. "$DRY_DIR"/ && rm -rf "$DRY_DIR/.git"
    WIKI_DIR="$(cd "$DRY_DIR" && pwd)"
fi
DOCS_DIR="$(cd "$(dirname "$0")/../docs/MANUAL" && pwd)"
REPO="grymmjack/DRAW"
BRANCH="main"
RAW_BASE="https://raw.githubusercontent.com/${REPO}/${BRANCH}/docs/MANUAL/images"
RAW_ASSETS="https://raw.githubusercontent.com/${REPO}/${BRANCH}/ASSETS"
RAW_DOCS="https://raw.githubusercontent.com/${REPO}/${BRANCH}/docs"
BLOB="https://github.com/${REPO}/blob/${BRANCH}" # any other file of the repo
SHORTCUTS_URL="https://github.com/${REPO}/blob/${BRANCH}/SHORTCUTS.md"

APP_VERSION=$(grep -m1 'APP_VERSION\$' "$(dirname "$0")/../_COMMON.BI" | sed 's/.*"\(.*\)".*/\1/')
TODAY=$(date +%Y-%m-%d)

cd "$WIKI_DIR"
[ "$DRY_RUN" = 1 ] || git pull

# Convert filename slug to "01 - Proper Case Title"
# e.g. "03-color-palette" → "03 - Color Palette"
format_title() {
    local name="$1"
    local num="${name%%-*}"
    local rest="${name#*-}"
    local title
    title=$(echo "$rest" | sed 's/-/ /g' | \
        awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) tolower(substr($i,2)); print}')
    echo "${num} - ${title}"
}

# Build sed expressions to rewrite slug-style links to URL-encoded formatted titles.
# Handles both bare slugs (Next/Back links) and MANUAL/-prefixed slugs (Home.md ToC).
# e.g. ](03-color-palette.md)      → ](03%20-%20Color%20Palette)
#      ](MANUAL/03-color-palette.md) → ](03%20-%20Color%20Palette)
build_link_rewrites() {
    for f in "$DOCS_DIR"/[0-9]*.md; do
        local old_slug
        old_slug=$(basename "$f" .md)
        local new_title encoded_title
        new_title=$(format_title "$old_slug")
        encoded_title="${new_title// /%20}"
        # bare slug (with or without .md), and with a #section anchor
        echo "-e s|]($old_slug\\.md)|]($encoded_title)|g"
        echo "-e s|]($old_slug\\.md#|]($encoded_title#|g"
        echo "-e s|]($old_slug)|]($encoded_title)|g"
        # MANUAL/-prefixed slug (Home.md ToC)
        echo "-e s|](MANUAL/$old_slug\\.md)|]($encoded_title)|g"
    done
}

# Collect link-rewrite args into an array
mapfile -t LINK_REWRITES < <(build_link_rewrites)

# The video links' pictures (the play button, one for each playlist) are kept in the wiki itself.
RAW_WIKI="https://raw.githubusercontent.com/wiki/${REPO}/images"
mkdir -p "$WIKI_DIR/images"
cp "$DOCS_DIR"/images/youtube.png "$DOCS_DIR"/images/playlist-*.jpg "$WIKI_DIR/images/"

# Rewrite a source .md for GitHub wiki:
#   - images/foo.png        → raw GitHub URL
#   - MANUAL/images/foo.png → raw GitHub URL (used in MANUAL.md / Home)
#   - ../ASSETS/foo.png     → raw GitHub URL
#   - ../../SHORTCUTS.md   → absolute GitHub URL
#   - ../MANUAL.md          → Home
#   - foo.md links          → foo  (no .md extension in wiki)
#   - old slug links        → new formatted title links
rewrite_for_wiki() {
    local src="$1"
    local dst="$2"
    sed \
        -e "s#src=\"\(MANUAL/\)\{0,1\}images/\(youtube\|playlist-[a-z0-9]*\)\.#src=\"${RAW_WIKI}/\2.#g" \
        -e "s|](images/\([^)]*\))|](${RAW_BASE}/\1)|g" \
        -e "s|src=\"images/\([^\"]*\)\"|src=\"${RAW_BASE}/\1\"|g" \
        -e "s|](MANUAL/images/\([^)]*\))|](${RAW_DOCS}/MANUAL/images/\1)|g" \
        -e "s|src=\"MANUAL/images/\([^\"]*\)\"|src=\"${RAW_DOCS}/MANUAL/images/\1\"|g" \
        -e "s|](../../ASSETS/\([^)]*\.\(png\|gif\|jpg\)\))|](${RAW_ASSETS}/\1)|g" \
        -e "s|src=\"\.\./\.\./ASSETS/\([^\"]*\)\"|src=\"${RAW_ASSETS}/\1\"|g" \
        -e "s|](../ASSETS/\([^)]*\))|](${RAW_ASSETS}/\1)|g" \
        -e "s|src=\"\.\./ASSETS/\([^\"]*\)\"|src=\"${RAW_ASSETS}/\1\"|g" \
        -e "s|](\.\./SHORTCUTS\.md|](${SHORTCUTS_URL}|g" \
        -e "s|](../../SHORTCUTS\.md)|](${SHORTCUTS_URL})|g" \
        -e 's|](../MANUAL\.md)|](Home)|g' \
        "${LINK_REWRITES[@]}" \
        -e "s|](../../\([^)]*\))|](${BLOB}/\1)|g" \
        -e "s|](\.\./\([^)M][^)]*\))|](${BLOB}/docs/\1)|g" \
        -e 's|](\([^):]*\)\.md)|](\1)|g' \
        "$src" | \
    sed \
        -e "s|{{VERSION}}|${APP_VERSION}|g" \
        -e "s|{{DATE}}|${TODAY}|g" \
        > "$dst"
}

# Remove old slug-named chapter files so renamed ones don't accumulate
rm -f "$WIKI_DIR"/[0-9]*.md

# Copy and rewrite chapter files, named with the formatted title
for f in "$DOCS_DIR"/[0-9]*.md; do
    slug=$(basename "$f" .md)
    title=$(format_title "$slug")
    rewrite_for_wiki "$f" "$WIKI_DIR/${title}.md"
done

# Home page from MANUAL.md
rewrite_for_wiki "$(dirname "$DOCS_DIR")/MANUAL.md" "$WIKI_DIR/Home.md"

# Generate _Sidebar.md
{
    echo "## DRAW Manual"
    echo ""
    for f in "$WIKI_DIR"/[0-9]*.md; do
        title=$(basename "$f" .md)
        echo "- [[$title]]"
    done
} > "$WIKI_DIR/_Sidebar.md"

if [ "$DRY_RUN" = 1 ]; then
    echo "wiki.sh: dry run written to $WIKI_DIR (no git pull/commit/push)"
    exit 0
fi

git add -A
git commit -m "Sync manual v${APP_VERSION} from docs/ [${TODAY}]" || echo "Nothing to commit"
git push