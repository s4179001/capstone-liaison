#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

python3 - "$REPO_ROOT" <<'PY'
import sys
import re
import difflib
from pathlib import Path
from collections import Counter
from html.parser import HTMLParser

repo_root = Path(sys.argv[1])

TEMPLATES = [
    ("01-coordinator", "prompt-role-1"),
    ("02-grounding-planner", "prompt-role-2"),
    ("03-reviewer", "prompt-role-3"),
    ("04-executor", "prompt-role-4"),
]
PACKET_TEMPLATE_PATH = repo_root / "templates" / "05-handoff-packet.txt"
INDEX_PATH = repo_root / "index.html"

MAX_INIT_CHARS = 6000
MIN_HEADROOM_CHARS = 1000

VOID_TAGS = {
    "area", "base", "br", "col", "embed", "hr", "img", "input",
    "link", "meta", "param", "source", "track", "wbr",
}


def fail(msg: str) -> None:
    print(f"FAIL: {msg}", file=sys.stderr)
    sys.exit(1)


def read_strict_utf8_lf(path: Path) -> bytes:
    if not path.is_file():
        fail(f"Missing required file: {path.relative_to(repo_root)}")
    raw = path.read_bytes()
    if raw.startswith(b"\xef\xbb\xbf"):
        fail(f"UTF-8 BOM detected in {path.relative_to(repo_root)}; BOM is forbidden")
    if b"\r" in raw:
        fail(f"CR/CRLF byte detected in {path.relative_to(repo_root)}; LF line endings required")
    try:
        raw.decode("utf-8", errors="strict")
    except UnicodeDecodeError as exc:
        fail(f"Invalid UTF-8 in {path.relative_to(repo_root)}: {exc}")
    return raw


def find_all_offsets(haystack: bytes, needle: bytes) -> list[int]:
    offsets: list[int] = []
    pos = 0
    while True:
        idx = haystack.find(needle, pos)
        if idx == -1:
            break
        offsets.append(idx)
        pos = idx + len(needle)
    return offsets


# 1. Read and validate UTF-8 + LF across index.html and all templates
index_bytes = read_strict_utf8_lf(INDEX_PATH)
index_text = index_bytes.decode("utf-8")
packet_bytes = read_strict_utf8_lf(PACKET_TEMPLATE_PATH)
if not packet_bytes.endswith(b"\n") or packet_bytes.endswith(b"\n\n"):
    fail("templates/05-handoff-packet.txt must end with a single LF newline")
packet_body_text = packet_bytes[:-1].decode("utf-8")

expected_bodies: dict[str, bytes] = {}
for stem, _ in TEMPLATES:
    tpl_path = repo_root / "templates" / f"{stem}.md"
    tpl_bytes = read_strict_utf8_lf(tpl_path)
    sep = b"\n---\n\n"
    if sep not in tpl_bytes:
        fail(f"templates/{stem}.md missing '\\n---\\n\\n' header separator")
    _, body = tpl_bytes.split(sep, 1)
    if not body.endswith(b"\n"):
        fail(f"templates/{stem}.md must end with a trailing LF newline")
    if body.endswith(b"\n\n"):
        fail(f"templates/{stem}.md has extra trailing blank newline")
    body = body[:-1]
    if b"```" in body:
        fail(f"templates/{stem}.md contains forbidden triple-backtick fence")
    expected_bodies[stem] = body

print("PASS: UTF-8 (no BOM) and LF line endings verified for index.html and templates/01-05.")

# 2. Scan total CANONICAL markers in index.html to detect stray or unknown markers
all_canonical_markers = re.findall(rb"<!--\s*/?CANONICAL:[^>]*-->", index_bytes)
expected_marker_count = len(TEMPLATES) * 2
if len(all_canonical_markers) != expected_marker_count:
    found_list = [m.decode("utf-8", errors="replace") for m in all_canonical_markers]
    fail(
        f"Expected exactly {expected_marker_count} CANONICAL markers in index.html, "
        f"found {len(all_canonical_markers)}: {found_list}"
    )

# 3. Independently extract each canonical block, enforce multiplicity, ordering, and byte parity
extracted_ranges: list[tuple[str, int, int]] = []
for stem, _ in TEMPLATES:
    start_marker = f"<!-- CANONICAL:{stem} -->".encode("utf-8")
    end_marker = f"<!-- /CANONICAL:{stem} -->".encode("utf-8")

    starts = find_all_offsets(index_bytes, start_marker)
    ends = find_all_offsets(index_bytes, end_marker)

    if len(starts) == 0:
        fail(f"Missing opening marker for {stem}: {start_marker.decode('utf-8')}")
    if len(starts) > 1:
        fail(f"Duplicate opening marker for {stem}: found {len(starts)}, expected 1")
    if len(ends) == 0:
        fail(f"Missing closing marker for {stem}: {end_marker.decode('utf-8')}")
    if len(ends) > 1:
        fail(f"Duplicate closing marker for {stem}: found {len(ends)}, expected 1")

    start_pos = starts[0]
    content_start = start_pos + len(start_marker)
    end_pos = ends[0]
    if end_pos < content_start:
        fail(f"Inverted markers for {stem}: closing marker precedes opening marker")

    actual_bytes = index_bytes[content_start:end_pos]
    expected = expected_bodies[stem]

    if actual_bytes != expected:
        diff = "\n".join(
            difflib.unified_diff(
                expected.decode("utf-8").splitlines(),
                actual_bytes.decode("utf-8", errors="replace").splitlines(),
                fromfile=f"templates/{stem}.md (canonical body)",
                tofile=f"index.html (CANONICAL:{stem})",
                lineterm="",
            )
        )
        fail(
            f"Byte-for-byte mismatch for {stem} "
            f"(expected {len(expected)} bytes, got {len(actual_bytes)} bytes):\n{diff}"
        )

    extracted_ranges.append((stem, start_pos, end_pos + len(end_marker)))
    print(f"PASS: CANONICAL:{stem} matches templates/{stem}.md byte-for-byte ({len(expected)} bytes).")

# Verify strict sequential ordering (01 -> 02 -> 03 -> 04) with no overlaps
for i in range(len(extracted_ranges) - 1):
    cur_stem, _, cur_end = extracted_ranges[i]
    nxt_stem, nxt_start, _ = extracted_ranges[i + 1]
    if cur_end > nxt_start:
        fail(
            f"Canonical blocks out of order or overlapping: "
            f"{cur_stem} ends at byte {cur_end}, {nxt_stem} starts at byte {nxt_start}"
        )

print("PASS: Canonical block ordering (01 -> 02 -> 03 -> 04) verified.")


# 4. Parse HTML to check ID uniqueness, data-copy-target resolution, and textContent payloads
class SyncHTMLInspector(HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.id_counts: Counter[str] = Counter()
        self.copy_targets: list[tuple[str, str, str]] = []
        self.tracked_ids = {"prompt-init-all"} | {role_id for _, role_id in TEMPLATES}
        self.captured: dict[str, list[str]] = {tid: [] for tid in self.tracked_ids}
        self.open_stack: list[tuple[str, str | None]] = []

    def _record_attrs(self, tag: str, attrs: list[tuple[str, str | None]]) -> str | None:
        attr_map = {k: (v if v is not None else "") for k, v in attrs}
        elem_id = attr_map.get("id")
        if "id" in attr_map:
            if not elem_id:
                fail(f"Empty id attribute found on <{tag}>")
            self.id_counts[elem_id] += 1
        if "data-copy-target" in attr_map:
            target = attr_map["data-copy-target"]
            if not target:
                fail(f"Empty data-copy-target attribute found on <{tag}>")
            self.copy_targets.append((tag, elem_id or "(no-id)", target))
        return elem_id if elem_id in self.tracked_ids else None

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        tracked_id = self._record_attrs(tag, attrs)
        if tag.lower() not in VOID_TAGS:
            self.open_stack.append((tag.lower(), tracked_id))

    def handle_startendtag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        self._record_attrs(tag, attrs)

    def handle_endtag(self, tag: str) -> None:
        t = tag.lower()
        for idx in range(len(self.open_stack) - 1, -1, -1):
            if self.open_stack[idx][0] == t:
                del self.open_stack[idx:]
                break

    def handle_data(self, data: str) -> None:
        for _, tracked_id in self.open_stack:
            if tracked_id is not None:
                self.captured[tracked_id].append(data)


inspector = SyncHTMLInspector()
inspector.feed(index_text)
inspector.close()

dup_ids = {k: v for k, v in inspector.id_counts.items() if v > 1}
if dup_ids:
    fail(f"Duplicate HTML id attributes detected: {dup_ids}")

if not inspector.copy_targets:
    fail("No [data-copy-target] attributes found in index.html")

for tag, btn_id, target in inspector.copy_targets:
    count = inspector.id_counts.get(target, 0)
    if count != 1:
        fail(
            f"<{tag} id='{btn_id}' data-copy-target='{target}'> "
            f"resolved to {count} elements (expected exactly 1)"
        )

resolved_targets = {target for _, _, target in inspector.copy_targets}
required_targets = {"prompt-init-all"} | {role_id for _, role_id in TEMPLATES}
missing_copy_buttons = sorted(required_targets - resolved_targets)
if missing_copy_buttons:
    fail(f"Missing data-copy-target buttons for: {missing_copy_buttons}")

print(
    f"PASS: All {len(inspector.id_counts)} HTML IDs are unique and all "
    f"{len(inspector.copy_targets)} data-copy-target buttons resolve uniquely."
)

# Verify DOM textContent parity of #prompt-role-1..4 and #prompt-init-all
for stem, role_id in TEMPLATES:
    dom_bytes = "".join(inspector.captured[role_id]).encode("utf-8")
    if dom_bytes != expected_bodies[stem]:
        fail(
            f"DOM textContent of #{role_id} ({len(dom_bytes)} bytes) "
            f"does not match templates/{stem}.md ({len(expected_bodies[stem])} bytes)"
        )

init_text = "".join(inspector.captured["prompt-init-all"])
for stem, _ in TEMPLATES:
    expected_str = expected_bodies[stem].decode("utf-8")
    if expected_str not in init_text:
        fail(f"#{stem} canonical prompt body missing from #prompt-init-all payload")

if packet_body_text not in init_text:
    fail("templates/05-handoff-packet.txt schema missing from #prompt-init-all payload")

char_count = len(init_text)
headroom = MAX_INIT_CHARS - char_count
print(
    f"INFO: First-time-user copy payload (#prompt-init-all): {char_count} chars "
    f"(limit < {MAX_INIT_CHARS}; headroom: {headroom} chars, min required: {MIN_HEADROOM_CHARS})"
)

if char_count >= MAX_INIT_CHARS:
    fail(f"First-time-user copy payload is {char_count} chars (must be strictly < {MAX_INIT_CHARS})")
if headroom < MIN_HEADROOM_CHARS:
    fail(f"First-time-user copy payload headroom is {headroom} chars (minimum required: {MIN_HEADROOM_CHARS})")

print("PASS: Complete first-time-user Copy to Initialize payload verified under limit with required headroom.")
PY
